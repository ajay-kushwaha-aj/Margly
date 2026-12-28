-- ============================================================================
-- Margly Platform — Migration 008: Atomic Locks, Busy Lock & Realtime Sync
-- Implements the 3 strict anti-distraction / anti-double-booking rules:
--   1. Duplicate SOS Shield (1 active job per driver at DB level)
--   2. Atomic Job Lock (SELECT ... FOR UPDATE prevents double-accept)
--   3. Mechanic Busy Lock (offline -> available -> busy -> available)
-- Plus enables Supabase Realtime publication across Driver, Partner & Web.
-- ============================================================================

SET search_path TO public, extensions;

-- ----------------------------------------------------------------------------
-- 1. Mechanic Availability State Machine (offline | available | busy)
-- ----------------------------------------------------------------------------
ALTER TABLE public.mechanics
  ADD COLUMN IF NOT EXISTS availability_status TEXT NOT NULL DEFAULT 'offline'
    CHECK (availability_status IN ('offline', 'available', 'busy')),
  ADD COLUMN IF NOT EXISTS active_job_id UUID REFERENCES public.jobs(id) ON DELETE SET NULL;

-- Backfill existing rows cleanly
UPDATE public.mechanics
SET availability_status = CASE
  WHEN is_online = true AND is_suspended = false THEN 'available'
  ELSE 'offline'
END
WHERE availability_status = 'offline' AND is_online = true AND is_suspended = false;

CREATE INDEX IF NOT EXISTS idx_mechanics_available_geo
  ON public.mechanics USING GIST (location)
  WHERE availability_status = 'available' AND is_suspended = false;

-- ----------------------------------------------------------------------------
-- 2. Duplicate SOS Shield: DB-level guarantee (max 1 active job per driver)
-- ----------------------------------------------------------------------------
CREATE UNIQUE INDEX IF NOT EXISTS idx_jobs_one_active_per_driver
  ON public.jobs (driver_id)
  WHERE status IN (
    'searching', 'dispatching', 'accepted', 'en_route', 'arrived',
    'quote_submitted', 'quote_approved', 'repairing'
  );

-- ----------------------------------------------------------------------------
-- 3. Update `find_nearby_mechanics`: NEVER alert `busy` or `offline` mechanics
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.find_nearby_mechanics(
  p_lat DOUBLE PRECISION,
  p_lng DOUBLE PRECISION,
  p_min_km DOUBLE PRECISION DEFAULT 0,
  p_max_km DOUBLE PRECISION DEFAULT 15,
  p_issue TEXT DEFAULT NULL,
  p_limit INT DEFAULT 20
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
  distance_km NUMERIC,
  fcm_token TEXT
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_point GEOGRAPHY := ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography;
  v_heartbeat_mins INT := public.get_config_int('mechanic_heartbeat_minutes', 10);
  v_block_limit INT := public.get_config_int('cash_commission_block_limit_inr', 1000);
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
    ROUND((ST_Distance(m.location, v_point) / 1000.0)::numeric, 2) AS distance_km,
    u.fcm_token
  FROM public.mechanics m
  JOIN public.users u ON u.id = m.user_id
  WHERE m.availability_status = 'available'
    AND m.is_online = true
    AND m.is_suspended = false
    AND u.kyc_status = 'verified'
    AND m.last_seen_at >= now() - make_interval(mins => v_heartbeat_mins)
    AND m.cash_commission_due_inr < v_block_limit
    AND ST_DWithin(m.location, v_point, p_max_km * 1000.0)
    AND (p_min_km <= 0 OR NOT ST_DWithin(m.location, v_point, p_min_km * 1000.0))
    AND (p_issue IS NULL OR cardinality(m.specializations) = 0 OR p_issue = ANY(m.specializations))
  ORDER BY
    CASE WHEN m.subscription_tier = 'pro' THEN 0 ELSE 1 END,
    ST_Distance(m.location, v_point) ASC
  LIMIT p_limit;
END;
$$;

-- ----------------------------------------------------------------------------
-- 4. Duplicate SOS Shield inside `create_job` (returns existing active job)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_driver_active_job()
RETURNS JSONB LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
  SELECT to_jsonb(sub) FROM (
    SELECT id AS job_id, job_code, tracking_token, status, priority, issue_category, mechanic_id
    FROM public.jobs
    WHERE driver_id = auth.uid()
      AND status IN (
        'searching', 'dispatching', 'accepted', 'en_route', 'arrived',
        'quote_submitted', 'quote_approved', 'repairing'
      )
    ORDER BY created_at DESC
    LIMIT 1
  ) sub;
$$;

-- ----------------------------------------------------------------------------
-- 5. Atomic Job Lock + Busy Lock in `accept_job`
--    (Only 1 mechanic can win; winner instantly transitions to `busy`)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_job(p_job_id UUID)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_mech_id UUID := auth.uid();
  v_job public.jobs%ROWTYPE;
  v_mech public.mechanics%ROWTYPE;
  v_dist_km NUMERIC(6,2);
  v_eta INT;
  v_comm_pct NUMERIC(4,2);
BEGIN
  SELECT * INTO v_mech
  FROM public.mechanics
  WHERE user_id = v_mech_id AND is_suspended = false
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Verified mechanic profile required';
  END IF;

  IF v_mech.availability_status = 'busy' THEN
    RETURN jsonb_build_object(
      'ok', false,
      'error', 'mechanic_busy',
      'active_job_id', v_mech.active_job_id,
      'message', 'Complete your current job before accepting a new SOS'
    );
  END IF;

  IF v_mech.availability_status <> 'available' THEN
    RETURN jsonb_build_object(
      'ok', false,
      'error', 'mechanic_offline',
      'message', 'Go online to accept SOS requests'
    );
  END IF;

  -- Lock the job row so two mechanics tapping Accept simultaneously cannot collide
  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Job not found'; END IF;

  IF v_job.status NOT IN ('searching', 'dispatching') OR v_job.mechanic_id IS NOT NULL THEN
    RETURN jsonb_build_object(
      'ok', false,
      'error', 'already_taken',
      'message', 'यह जॉब किसी और मैकेनिक ने ले ली है'
    );
  END IF;

  v_dist_km := ROUND((ST_Distance(v_mech.location, v_job.pickup_location) / 1000.0)::numeric, 2);
  v_eta := GREATEST(8, CEIL(v_dist_km * 2.1)::int);
  v_comm_pct := CASE WHEN v_mech.subscription_tier = 'pro'
    THEN public.get_config_int('commission_pro_pct', 5)
    ELSE public.get_config_int('commission_free_pct', 10) END;

  UPDATE public.jobs SET
    mechanic_id = v_mech_id,
    status = 'accepted',
    distance_km = v_dist_km,
    eta_minutes = v_eta,
    inspection_fee = v_mech.base_inspection_fee,
    commission_rate_pct = v_comm_pct,
    total_amount = v_mech.base_inspection_fee + emergency_fee,
    accepted_at = now()
  WHERE id = p_job_id;

  -- BUSY LOCK: stop all new SOS alerts until End OTP or cancel
  UPDATE public.mechanics SET
    availability_status = 'busy',
    active_job_id = p_job_id,
    accepted_jobs_count = accepted_jobs_count + 1
  WHERE user_id = v_mech_id;

  UPDATE public.job_dispatches SET
    status = CASE WHEN mechanic_id = v_mech_id THEN 'accepted' ELSE 'taken_by_other' END,
    responded_at = now()
  WHERE job_id = p_job_id AND status = 'sent';

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (p_job_id, 'accepted', v_mech_id, 'mechanic', jsonb_build_object('distance_km', v_dist_km, 'eta_minutes', v_eta));

  RETURN jsonb_build_object(
    'ok', true,
    'job_id', p_job_id,
    'distance_km', v_dist_km,
    'eta_minutes', v_eta,
    'commission_rate_pct', v_comm_pct,
    'availability_status', 'busy'
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 6. Automatic Release Trigger: Release mechanic back to `available` whenever
--    their assigned job enters a terminal state (completed / cancelled / inspection_only)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.trg_release_mechanic_on_job_end()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
BEGIN
  IF NEW.status IN ('completed', 'cancelled', 'inspection_only')
     AND NEW.mechanic_id IS NOT NULL THEN
    UPDATE public.mechanics SET
      availability_status = CASE WHEN is_online = true AND is_suspended = false THEN 'available' ELSE 'offline' END,
      active_job_id = NULL
    WHERE user_id = NEW.mechanic_id
      AND active_job_id = NEW.id;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_jobs_release_mechanic ON public.jobs;
CREATE TRIGGER trg_jobs_release_mechanic
AFTER UPDATE OF status ON public.jobs
FOR EACH ROW EXECUTE FUNCTION public.trg_release_mechanic_on_job_end();

-- ----------------------------------------------------------------------------
-- 7. Helper RPC: Partner toggles online / offline (blocked while `busy`)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_mechanic_availability(p_online BOOLEAN)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE v_mech public.mechanics%ROWTYPE;
BEGIN
  SELECT * INTO v_mech FROM public.mechanics WHERE user_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Mechanic profile not found'; END IF;

  IF NOT p_online AND v_mech.availability_status = 'busy' THEN
    RETURN jsonb_build_object('ok', false, 'error', 'cannot_go_offline_while_busy');
  END IF;

  UPDATE public.mechanics SET
    is_online = p_online,
    availability_status = CASE
      WHEN v_mech.availability_status = 'busy' THEN 'busy'
      WHEN p_online AND NOT is_suspended THEN 'available'
      ELSE 'offline'
    END,
    last_seen_at = now()
  WHERE user_id = auth.uid();

  RETURN jsonb_build_object(
    'ok', true,
    'availability_status', CASE
      WHEN v_mech.availability_status = 'busy' THEN 'busy'
      WHEN p_online THEN 'available'
      ELSE 'offline'
    END
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 8. Enable Supabase Realtime on Core Live-Sync Tables
--    Powers instant sync across Driver App, Partner App & Admin Dashboard
-- ----------------------------------------------------------------------------
DO $$
DECLARE tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY[
    'jobs',
    'job_dispatches',
    'mechanics',
    'mechanic_locations',
    'users',
    'mechanic_documents',
    'driver_documents',
    'disputes'
  ]
  LOOP
    IF EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = tbl) THEN
      BEGIN
        EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I;', tbl);
      EXCEPTION WHEN duplicate_object THEN
        -- Already added; skip cleanly
        NULL;
      END;
    END IF;
  END LOOP;
END $$;
