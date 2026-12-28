-- ============================================================================
-- Margly Platform — Phase 1: 003_atomic_dispatch.sql
-- Zero-Distraction, Anti-Double-Booking & Duplicate-SOS-Shield RPCs
--
-- Fully idempotent (safe to run alongside migrations 001..008).
-- Enforces:
--   1. No Duplicate SOS Requests (same driver_id OR same active truck_registration)
--   2. Atomic Job Acceptance (SELECT ... FOR UPDATE prevents double booking)
--   3. Zero-Distraction Mechanic State Machine (offline | available | busy)
--   4. Atomic Complete (End OTP check + release back to available)
--   5. Atomic Cancel (cancel + instant release back to available + spam shield)
-- ============================================================================

SET search_path TO public, extensions;

-- ----------------------------------------------------------------------------
-- 0. Ensure required columns & indexes exist (idempotent)
-- ----------------------------------------------------------------------------
ALTER TABLE public.mechanics
  ADD COLUMN IF NOT EXISTS availability_status TEXT NOT NULL DEFAULT 'offline'
    CHECK (availability_status IN ('offline', 'available', 'busy')),
  ADD COLUMN IF NOT EXISTS active_job_id UUID REFERENCES public.jobs(id) ON DELETE SET NULL;

ALTER TABLE public.jobs
  ADD COLUMN IF NOT EXISTS otp_locked_until TIMESTAMPTZ;

-- Sync existing online rows cleanly
UPDATE public.mechanics
SET availability_status = 'available'
WHERE availability_status = 'offline'
  AND is_online = true
  AND is_suspended = false
  AND active_job_id IS NULL;

-- Partial unique index: DB-level guarantee of max 1 active SOS per driver
CREATE UNIQUE INDEX IF NOT EXISTS idx_jobs_one_active_per_driver
  ON public.jobs (driver_id)
  WHERE status IN (
    'searching', 'dispatching', 'accepted', 'arrived',
    'quote_submitted', 'quote_approved'
  );

-- Partial unique index: DB-level guarantee of max 1 active SOS per truck reg
CREATE UNIQUE INDEX IF NOT EXISTS idx_jobs_one_active_per_truck
  ON public.jobs (upper(truck_registration))
  WHERE truck_registration IS NOT NULL
    AND trim(truck_registration) <> ''
    AND status IN (
      'searching', 'dispatching', 'accepted', 'arrived',
      'quote_submitted', 'quote_approved'
    );

-- Fast PostGIS index strictly on available mechanics
CREATE INDEX IF NOT EXISTS idx_mechanics_available_gist
  ON public.mechanics USING GIST (location)
  WHERE availability_status = 'available'
    AND is_online = true
    AND is_suspended = false;

-- Internal CSPRNG 4-digit OTP helper (standalone-safe)
CREATE OR REPLACE FUNCTION public._margly_csprng_otp4()
RETURNS TEXT LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_bytes BYTEA := gen_random_bytes(4);
  v_num BIGINT;
BEGIN
  v_num := (get_byte(v_bytes, 0)::bigint << 24)
         | (get_byte(v_bytes, 1)::bigint << 16)
         | (get_byte(v_bytes, 2)::bigint << 8)
         |  get_byte(v_bytes, 3)::bigint;
  RETURN lpad(((v_num % 9000) + 1000)::text, 4, '0');
END;
$$;

-- ----------------------------------------------------------------------------
-- 1. create_sos_job
--    Checks for an existing active job by driver_id OR truck_registration.
--    If found, returns the existing job instead of creating a duplicate.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_sos_job(
  p_driver_id UUID,
  p_lat DOUBLE PRECISION,
  p_lng DOUBLE PRECISION,
  p_truck_type TEXT,
  p_issue TEXT,
  p_priority TEXT DEFAULT 'standard',
  p_landmark TEXT DEFAULT NULL,
  p_truck_registration TEXT DEFAULT NULL
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_existing public.jobs%ROWTYPE;
  v_clean_reg TEXT := NULLIF(upper(trim(COALESCE(p_truck_registration, ''))), '');
  v_priority TEXT := CASE WHEN p_priority = 'emergency' THEN 'emergency' ELSE 'standard' END;
  v_inspection INT := 300;
  v_emergency INT := 0;
  v_start_otp TEXT;
  v_end_otp TEXT;
  v_new public.jobs%ROWTYPE;
BEGIN
  -- Strict caller ownership check (blocks spoofing another driver)
  IF auth.uid() IS NOT NULL AND auth.uid() <> p_driver_id AND NOT public.is_admin() THEN
    RAISE EXCEPTION 'Forbidden: cannot create SOS job for another driver';
  END IF;

  -- Check Duplicate SOS Shield (same driver OR same active truck)
  SELECT * INTO v_existing
  FROM public.jobs j
  WHERE j.status IN (
      'searching', 'dispatching', 'accepted', 'arrived',
      'quote_submitted', 'quote_approved'
    )
    AND (
      j.driver_id = p_driver_id
      OR (v_clean_reg IS NOT NULL AND upper(COALESCE(j.truck_registration, '')) = v_clean_reg)
    )
  ORDER BY j.created_at DESC
  LIMIT 1;

  IF FOUND THEN
    RETURN jsonb_build_object(
      'ok', true,
      'duplicate', true,
      'message', 'An active SOS request already exists. Redirecting to live job.',
      'job_id', v_existing.id,
      'job_code', v_existing.job_code,
      'status', v_existing.status,
      'tracking_token', v_existing.tracking_token,
      'mechanic_id', v_existing.mechanic_id
    );
  END IF;

  -- Server-side pricing (never trust client-sent totals)
  SELECT COALESCE((value)::text::int, 300) INTO v_inspection
  FROM public.app_config WHERE key = 'base_inspection_fee';
  IF v_priority = 'emergency' THEN
    SELECT COALESCE((value)::text::int, 299) INTO v_emergency
    FROM public.app_config WHERE key = 'emergency_surge_fee';
  END IF;

  v_start_otp := public._margly_csprng_otp4();
  v_end_otp := public._margly_csprng_otp4();

  INSERT INTO public.jobs (
    driver_id, truck_registration,
    pickup_location, pickup_lat, pickup_lng, landmark_text,
    truck_type, issue_category, priority, status, current_wave,
    start_otp, end_otp, inspection_fee, emergency_fee, total_amount
  ) VALUES (
    p_driver_id, v_clean_reg,
    ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography, p_lat, p_lng,
    left(COALESCE(p_landmark, ''), 200),
    p_truck_type, p_issue, v_priority, 'searching', 1,
    v_start_otp, v_end_otp, v_inspection, v_emergency, v_inspection + v_emergency
  ) RETURNING * INTO v_new;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (
    v_new.id, 'created', p_driver_id, 'driver',
    jsonb_build_object('priority', v_priority, 'issue', p_issue, 'truck_reg', v_clean_reg)
  );

  RETURN jsonb_build_object(
    'ok', true,
    'duplicate', false,
    'job_id', v_new.id,
    'job_code', v_new.job_code,
    'status', v_new.status,
    'tracking_token', v_new.tracking_token,
    'start_otp', v_start_otp,
    'end_otp', v_end_otp,
    'inspection_fee', v_inspection,
    'emergency_fee', v_emergency,
    'total_amount', v_inspection + v_emergency
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 2. find_available_mechanics
--    Rule A: Strictly returns ONLY online + available + verified + unsuspended
--    mechanics within p_radius_km, sorted nearest-first by distance_km.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.find_available_mechanics(
  p_lat DOUBLE PRECISION,
  p_lng DOUBLE PRECISION,
  p_radius_km DOUBLE PRECISION DEFAULT 15
)
RETURNS TABLE(
  mechanic_id UUID,
  name TEXT,
  shop_name TEXT,
  phone TEXT,
  rating_avg NUMERIC,
  total_jobs INT,
  subscription_tier TEXT,
  base_inspection_fee INT,
  availability_status TEXT,
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  distance_km NUMERIC
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_point GEOGRAPHY := ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography;
BEGIN
  RETURN QUERY
  SELECT
    m.user_id,
    u.name,
    m.shop_name,
    u.phone,
    m.rating_avg,
    m.total_jobs,
    m.subscription_tier,
    m.base_inspection_fee,
    m.availability_status,
    ST_Y(m.location::geometry) AS lat,
    ST_X(m.location::geometry) AS lng,
    ROUND((ST_Distance(m.location, v_point) / 1000.0)::numeric, 2) AS distance_km
  FROM public.mechanics m
  JOIN public.users u ON u.id = m.user_id
  WHERE m.is_online = true
    AND m.availability_status = 'available'
    AND m.is_suspended = false
    AND u.kyc_status = 'verified'
    AND ST_DWithin(m.location, v_point, GREATEST(p_radius_km, 1) * 1000.0)
  ORDER BY ST_Distance(m.location, v_point) ASC;
END;
$$;

-- ----------------------------------------------------------------------------
-- 3. accept_job_atomic
--    Rule B: Row-level lock (FOR UPDATE) prevents double-booking race condition.
--    Atomically sets jobs.status='accepted' AND mechanics.availability_status='busy'.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_job_atomic(
  p_job_id UUID,
  p_mechanic_id UUID
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_job public.jobs%ROWTYPE;
  v_mech public.mechanics%ROWTYPE;
  v_kyc TEXT;
  v_dist_km NUMERIC(6,2);
  v_eta INT;
  v_comm_pct NUMERIC(4,2);
BEGIN
  IF auth.uid() IS NOT NULL AND auth.uid() <> p_mechanic_id AND NOT public.is_admin() THEN
    RAISE EXCEPTION 'Forbidden: cannot accept job as another mechanic';
  END IF;

  -- Consistent lock order (jobs -> mechanics) prevents deadlocks under concurrency
  SELECT * INTO v_job
  FROM public.jobs
  WHERE id = p_job_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'job_not_found', 'message', 'Job not found.');
  END IF;

  IF v_job.status NOT IN ('searching', 'dispatching') OR v_job.mechanic_id IS NOT NULL THEN
    RETURN jsonb_build_object(
      'ok', false,
      'error', 'already_taken',
      'message', 'Job already accepted by another mechanic.'
    );
  END IF;

  SELECT * INTO v_mech
  FROM public.mechanics
  WHERE user_id = p_mechanic_id
  FOR UPDATE;

  IF NOT FOUND OR v_mech.is_suspended = true THEN
    RETURN jsonb_build_object('ok', false, 'error', 'invalid_mechanic', 'message', 'Verified active mechanic profile required.');
  END IF;

  SELECT kyc_status INTO v_kyc FROM public.users WHERE id = p_mechanic_id;
  IF v_kyc <> 'verified' THEN
    RETURN jsonb_build_object('ok', false, 'error', 'kyc_not_verified', 'message', 'Complete KYC verification before accepting jobs.');
  END IF;

  IF v_mech.availability_status = 'busy' THEN
    RETURN jsonb_build_object(
      'ok', false,
      'error', 'mechanic_busy',
      'active_job_id', v_mech.active_job_id,
      'message', 'Finish your current active job before accepting another request.'
    );
  END IF;

  IF NOT v_mech.is_online OR v_mech.availability_status <> 'available' THEN
    RETURN jsonb_build_object(
      'ok', false,
      'error', 'mechanic_offline',
      'message', 'Switch your status to Online & Available first.'
    );
  END IF;

  v_dist_km := ROUND((ST_Distance(v_mech.location, v_job.pickup_location) / 1000.0)::numeric, 2);
  v_eta := GREATEST(8, CEIL(v_dist_km * 2.1)::int);
  v_comm_pct := CASE WHEN v_mech.subscription_tier = 'pro' THEN 5.0 ELSE 10.0 END;

  UPDATE public.jobs SET
    mechanic_id = p_mechanic_id,
    status = 'accepted',
    distance_km = v_dist_km,
    eta_minutes = v_eta,
    inspection_fee = v_mech.base_inspection_fee,
    commission_rate_pct = v_comm_pct,
    total_amount = v_mech.base_inspection_fee + emergency_fee,
    accepted_at = now()
  WHERE id = p_job_id;

  -- Instant BUSY LOCK so no other SOS alerts distract this mechanic
  UPDATE public.mechanics SET
    availability_status = 'busy',
    active_job_id = p_job_id,
    accepted_jobs_count = accepted_jobs_count + 1
  WHERE user_id = p_mechanic_id;

  UPDATE public.job_dispatches SET
    status = CASE WHEN mechanic_id = p_mechanic_id THEN 'accepted' ELSE 'taken_by_other' END,
    responded_at = now()
  WHERE job_id = p_job_id AND status = 'sent';

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (
    p_job_id, 'accepted_atomic', p_mechanic_id, 'mechanic',
    jsonb_build_object('distance_km', v_dist_km, 'eta_minutes', v_eta)
  );

  RETURN jsonb_build_object(
    'ok', true,
    'message', 'Job accepted successfully.',
    'availability_status', 'busy',
    'job', jsonb_build_object(
      'id', v_job.id,
      'job_code', v_job.job_code,
      'status', 'accepted',
      'driver_id', v_job.driver_id,
      'truck_type', v_job.truck_type,
      'truck_registration', v_job.truck_registration,
      'issue_category', v_job.issue_category,
      'landmark_text', v_job.landmark_text,
      'pickup_lat', v_job.pickup_lat,
      'pickup_lng', v_job.pickup_lng,
      'distance_km', v_dist_km,
      'eta_minutes', v_eta,
      'inspection_fee', v_mech.base_inspection_fee,
      'emergency_fee', v_job.emergency_fee,
      'total_amount', v_mech.base_inspection_fee + v_job.emergency_fee
    )
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 4. complete_job_atomic
--    Rule C: Verifies End OTP (with brute-force lockout), marks job completed,
--    clears OTPs, and resets mechanic back to 'available' in the same transaction.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.complete_job_atomic(
  p_job_id UUID,
  p_mechanic_id UUID,
  p_end_otp TEXT
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_job public.jobs%ROWTYPE;
  v_next_avail TEXT;
BEGIN
  IF auth.uid() IS NOT NULL AND auth.uid() <> p_mechanic_id AND NOT public.is_admin() THEN
    RAISE EXCEPTION 'Forbidden: only assigned mechanic can complete job';
  END IF;

  SELECT * INTO v_job
  FROM public.jobs
  WHERE id = p_job_id AND mechanic_id = p_mechanic_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'job_not_found', 'message', 'Assigned job not found.');
  END IF;

  IF v_job.status IN ('completed', 'cancelled', 'inspection_only') THEN
    RETURN jsonb_build_object('ok', false, 'error', 'already_closed', 'message', 'This job is already closed.');
  END IF;

  IF v_job.otp_locked_until IS NOT NULL AND v_job.otp_locked_until > now() THEN
    RETURN jsonb_build_object(
      'ok', false,
      'error', 'otp_locked',
      'locked_until', v_job.otp_locked_until,
      'message', 'Too many wrong OTP attempts. Try again after lockout expires.'
    );
  END IF;

  IF v_job.end_otp IS NULL OR v_job.end_otp <> trim(COALESCE(p_end_otp, '')) THEN
    UPDATE public.jobs SET
      end_otp_attempts = end_otp_attempts + 1,
      otp_locked_until = CASE
        WHEN end_otp_attempts + 1 >= 5 THEN now() + interval '30 minutes'
        ELSE otp_locked_until
      END
    WHERE id = p_job_id;
    RETURN jsonb_build_object('ok', false, 'error', 'invalid_otp', 'message', 'Invalid End OTP.');
  END IF;

  UPDATE public.jobs SET
    status = 'completed',
    completed_at = now(),
    end_otp_verified_at = now(),
    start_otp = NULL,
    end_otp = NULL,
    otp_locked_until = NULL
  WHERE id = p_job_id;

  -- Release mechanic back to available (if still online & unsuspended)
  UPDATE public.mechanics SET
    total_jobs = total_jobs + 1,
    active_job_id = NULL,
    availability_status = CASE WHEN is_online = true AND is_suspended = false THEN 'available' ELSE 'offline' END
  WHERE user_id = p_mechanic_id
  RETURNING availability_status INTO v_next_avail;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role)
  VALUES (p_job_id, 'completed_atomic', p_mechanic_id, 'mechanic');

  RETURN jsonb_build_object(
    'ok', true,
    'status', 'completed',
    'availability_status', v_next_avail,
    'message', 'Job completed. You are now Online & Available for new jobs.'
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 5. cancel_job_atomic (Bonus)
--    Cancels job, clears OTPs, releases assigned mechanic back to 'available',
--    and flags driver after >3 cancellations in 24h.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.cancel_job_atomic(
  p_job_id UUID,
  p_user_id UUID,
  p_reason TEXT DEFAULT 'user_cancelled'
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_job public.jobs%ROWTYPE;
  v_cancels_24h INT := 0;
  v_flagged BOOLEAN := false;
  v_released_status TEXT := NULL;
BEGIN
  IF auth.uid() IS NOT NULL AND auth.uid() <> p_user_id AND NOT public.is_admin() THEN
    RAISE EXCEPTION 'Forbidden: cannot cancel another user''s job';
  END IF;

  SELECT * INTO v_job
  FROM public.jobs
  WHERE id = p_job_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'job_not_found', 'message', 'Job not found.');
  END IF;

  IF v_job.driver_id <> p_user_id
     AND COALESCE(v_job.mechanic_id, '00000000-0000-0000-0000-000000000000'::uuid) <> p_user_id
     AND NOT public.is_admin() THEN
    RETURN jsonb_build_object('ok', false, 'error', 'unauthorized', 'message', 'Not authorized to cancel this job.');
  END IF;

  IF v_job.status IN ('completed', 'cancelled', 'inspection_only') THEN
    RETURN jsonb_build_object('ok', false, 'error', 'cannot_cancel', 'message', 'Job is already closed.');
  END IF;

  UPDATE public.jobs SET
    status = 'cancelled',
    cancelled_at = now(),
    cancelled_by = p_user_id,
    cancel_reason = left(COALESCE(p_reason, 'user_cancelled'), 200),
    start_otp = NULL,
    end_otp = NULL,
    otp_locked_until = NULL
  WHERE id = p_job_id;

  -- Immediately release mechanic back to 'available' in the same transaction
  IF v_job.mechanic_id IS NOT NULL THEN
    UPDATE public.mechanics SET
      active_job_id = NULL,
      availability_status = CASE WHEN is_online = true AND is_suspended = false THEN 'available' ELSE 'offline' END
    WHERE user_id = v_job.mechanic_id
    RETURNING availability_status INTO v_released_status;
  END IF;

  -- Track repeat cancellations & auto-flag driver (>3 cancels in 24h)
  IF p_user_id = v_job.driver_id THEN
    SELECT COUNT(*) INTO v_cancels_24h
    FROM public.jobs
    WHERE driver_id = p_user_id
      AND status = 'cancelled'
      AND cancelled_at >= now() - interval '24 hours';

    v_flagged := v_cancels_24h > 3;
    UPDATE public.users SET
      cancel_count = cancel_count + 1,
      trust_status = CASE WHEN v_flagged THEN 'flagged' ELSE trust_status END
    WHERE id = p_user_id;
  END IF;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (
    p_job_id, 'cancelled_atomic', p_user_id,
    CASE WHEN p_user_id = v_job.driver_id THEN 'driver' ELSE 'mechanic' END,
    jsonb_build_object('reason', left(COALESCE(p_reason, 'user_cancelled'), 200), 'driver_flagged', v_flagged)
  );

  RETURN jsonb_build_object(
    'ok', true,
    'status', 'cancelled',
    'mechanic_released_to', v_released_status,
    'driver_cancels_24h', v_cancels_24h,
    'driver_flagged', v_flagged
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 6. Lock RPC execution strictly to authenticated users (block anon)
-- ----------------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.create_sos_job(UUID, DOUBLE PRECISION, DOUBLE PRECISION, TEXT, TEXT, TEXT, TEXT, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.find_available_mechanics(DOUBLE PRECISION, DOUBLE PRECISION, DOUBLE PRECISION) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.accept_job_atomic(UUID, UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.complete_job_atomic(UUID, UUID, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.cancel_job_atomic(UUID, UUID, TEXT) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.create_sos_job(UUID, DOUBLE PRECISION, DOUBLE PRECISION, TEXT, TEXT, TEXT, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.find_available_mechanics(DOUBLE PRECISION, DOUBLE PRECISION, DOUBLE PRECISION) TO authenticated;
GRANT EXECUTE ON FUNCTION public.accept_job_atomic(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.complete_job_atomic(UUID, UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cancel_job_atomic(UUID, UUID, TEXT) TO authenticated;

-- ----------------------------------------------------------------------------
-- 7. Ensure Realtime Publication includes jobs & mechanics (idempotent)
-- ----------------------------------------------------------------------------
DO $$
DECLARE tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY['jobs', 'mechanics', 'job_dispatches', 'mechanic_locations']
  LOOP
    IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = tbl) THEN
      BEGIN
        EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I;', tbl);
      EXCEPTION WHEN duplicate_object THEN NULL;
      END;
    END IF;
  END LOOP;
END $$;
