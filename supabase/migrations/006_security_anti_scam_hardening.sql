-- ============================================================================
-- Margly Platform — Migration 006: Anti-Scam, UIDAI, DPDP, CERT-In & Idempotency
-- Builds on 001..005 without breaking existing RPC signatures or RLS policies.
-- ============================================================================

SET search_path TO public, extensions;

-- ----------------------------------------------------------------------------
-- 1. UIDAI Aadhaar Masking + DPDP Act 2023 Consent & Deletion Columns
-- ----------------------------------------------------------------------------
ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS aadhaar_masked TEXT
    CHECK (aadhaar_masked IS NULL OR aadhaar_masked ~ '^XXXX-XXXX-[0-9]{4}$'),
  ADD COLUMN IF NOT EXISTS dpdp_consent_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS dpdp_consent_version TEXT DEFAULT '2026-12',
  ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS cooldown_until TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS advance_fee_required BOOLEAN NOT NULL DEFAULT false;

-- ----------------------------------------------------------------------------
-- 2. Anti-Tampering / Fake GPS Flagging Columns on Mechanics
-- ----------------------------------------------------------------------------
ALTER TABLE public.mechanics
  ADD COLUMN IF NOT EXISTS is_flagged_mock_gps BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS mock_gps_reports INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS last_mock_gps_at TIMESTAMPTZ;

-- ----------------------------------------------------------------------------
-- 3. OTP Lockout & Expiry Columns on Jobs
-- ----------------------------------------------------------------------------
ALTER TABLE public.jobs
  ADD COLUMN IF NOT EXISTS otp_locked_until TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS start_otp_window_attempts INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS end_otp_window_attempts INT NOT NULL DEFAULT 0;

-- ----------------------------------------------------------------------------
-- 4. CERT-In IP Logging on Immutable Audit Logs (180-day UTC retention ready)
-- ----------------------------------------------------------------------------
ALTER TABLE public.admin_audit_logs
  ADD COLUMN IF NOT EXISTS ip_address INET;

CREATE INDEX IF NOT EXISTS idx_audit_logs_created_utc
  ON public.admin_audit_logs (created_at DESC);

CREATE OR REPLACE FUNCTION public.write_audit_log(
  p_action TEXT, p_entity_type TEXT, p_entity_id TEXT,
  p_before JSONB, p_after JSONB, p_reason TEXT DEFAULT NULL,
  p_ip INET DEFAULT NULL
) RETURNS VOID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE v_role TEXT := COALESCE(public.current_admin_role(), 'system');
BEGIN
  INSERT INTO public.admin_audit_logs(
    actor_id, actor_role, action, entity_type, entity_id,
    before_state, after_state, reason, ip_address
  ) VALUES (
    auth.uid(), v_role, p_action, p_entity_type, p_entity_id,
    p_before, p_after, p_reason, p_ip
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 5. Razorpay Webhook Idempotency & Duplicate Payout Prevention
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.webhook_events (
  provider TEXT NOT NULL,
  event_id TEXT NOT NULL,
  event_type TEXT NOT NULL,
  processed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (provider, event_id)
);

ALTER TABLE public.webhook_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.webhook_events FROM PUBLIC, anon, authenticated;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mechanic_payouts_unique_job
  ON public.mechanic_payouts (job_id)
  WHERE job_id IS NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS idx_payments_unique_razorpay_id
  ON public.payments (razorpay_payment_id)
  WHERE razorpay_payment_id IS NOT NULL;

-- ----------------------------------------------------------------------------
-- 6. CRITICAL FIX: Tighten Storage Read Policy for `job-media`
--    Previously ANY authenticated user could read ANY driver's photos/audio.
-- ----------------------------------------------------------------------------
DROP POLICY IF EXISTS job_media_read ON storage.objects;
CREATE POLICY job_media_read ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'job-media'
    AND (
      auth.uid()::text = (storage.foldername(name))[1]
      OR public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher', 'kyc_officer'])
      OR EXISTS (
        SELECT 1 FROM public.jobs j
        WHERE j.driver_id::text = (storage.foldername(name))[1]
          AND (
            j.mechanic_id = auth.uid()
            OR j.fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid())
          )
      )
    )
  );

-- Restrict anonymous access to public mechanic view & mask phone numbers
DROP VIEW IF EXISTS public.mechanic_public_cards;

CREATE VIEW public.mechanic_public_cards AS
SELECT
  m.user_id,
  u.name,
  CASE
    WHEN length(u.phone) >= 6 THEN left(u.phone, 3) || '****' || right(u.phone, 4)
    ELSE '******'
  END AS phone_masked,
  u.avatar_url,
  u.kyc_status,
  m.shop_name,
  m.address_text,
  m.highway_corridor,
  m.specializations,
  m.base_inspection_fee,
  m.rating_avg,
  m.total_jobs,
  m.subscription_tier,
  m.is_online,
  ST_Y(m.location::geometry) AS lat,
  ST_X(m.location::geometry) AS lng,
  m.last_seen_at
FROM public.mechanics m
JOIN public.users u ON u.id = m.user_id
WHERE m.is_suspended = false
  AND u.deleted_at IS NULL;

REVOKE ALL ON public.mechanic_public_cards FROM anon;

-- ----------------------------------------------------------------------------
-- 7. Upgrade `create_job`: CSPRNG OTPs + Spam Cooldown Shield + Rate Limit
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_job(
  p_lat DOUBLE PRECISION,
  p_lng DOUBLE PRECISION,
  p_landmark TEXT,
  p_highway_code TEXT,
  p_highway_direction TEXT,
  p_truck_type TEXT,
  p_truck_registration TEXT,
  p_issue_category TEXT,
  p_issue_notes TEXT,
  p_priority TEXT DEFAULT 'standard',
  p_fleet_id UUID DEFAULT NULL,
  p_vehicle_id UUID DEFAULT NULL
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_driver_id UUID := auth.uid();
  v_user public.users%ROWTYPE;
  v_inspection INT := public.get_config_int('base_inspection_fee', 300);
  v_emergency INT := 0;
  v_surge_cfg INT := public.get_config_int('emergency_surge_fee', 299);
  v_has_active_fleet BOOLEAN := false;
  v_is_night BOOLEAN := public.is_night_surge_ist(now());
  v_effective_priority TEXT := COALESCE(p_priority, 'standard');
  v_start_otp TEXT := public.generate_secure_otp();
  v_end_otp TEXT := public.generate_secure_otp();
  v_job public.jobs%ROWTYPE;
  v_dispatched INT := 0;
BEGIN
  IF v_driver_id IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  SELECT * INTO v_user FROM public.users WHERE id = v_driver_id;
  IF NOT FOUND OR v_user.deleted_at IS NOT NULL THEN RAISE EXCEPTION 'Account unavailable'; END IF;
  IF v_user.trust_status = 'blocked' THEN RAISE EXCEPTION 'Account blocked due to repeated cancellations'; END IF;
  IF v_user.cooldown_until IS NOT NULL AND v_user.cooldown_until > now() THEN
    RAISE EXCEPTION 'Booking cooldown active until %', v_user.cooldown_until;
  END IF;
  IF NOT public.check_rate_limit('create_job', v_driver_id::text, 5, 900) THEN
    RAISE EXCEPTION 'Too many SOS requests. Please wait before trying again.';
  END IF;

  IF p_fleet_id IS NOT NULL THEN
    SELECT (valid_till > now() AND zero_emergency_surge = true)
    INTO v_has_active_fleet
    FROM public.fleet_accounts WHERE id = p_fleet_id;
  END IF;

  IF v_is_night THEN v_effective_priority := 'emergency'; END IF;
  IF v_effective_priority = 'emergency' AND NOT COALESCE(v_has_active_fleet, false) THEN
    v_emergency := v_surge_cfg;
  END IF;

  INSERT INTO public.jobs (
    driver_id, fleet_id, vehicle_id, truck_registration,
    pickup_location, pickup_lat, pickup_lng, landmark_text, highway_code, highway_direction,
    truck_type, issue_category, issue_notes, priority, status, current_wave,
    start_otp, end_otp, inspection_fee, emergency_fee, total_amount
  ) VALUES (
    v_driver_id, p_fleet_id, p_vehicle_id, upper(trim(COALESCE(p_truck_registration, ''))),
    ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography, p_lat, p_lng,
    left(COALESCE(p_landmark, ''), 200), left(COALESCE(p_highway_code, ''), 40), left(COALESCE(p_highway_direction, ''), 60),
    p_truck_type, p_issue_category, left(COALESCE(p_issue_notes, ''), 500), v_effective_priority, 'searching', 1,
    v_start_otp, v_end_otp, v_inspection, v_emergency, v_inspection + v_emergency
  ) RETURNING * INTO v_job;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (v_job.id, 'created', v_driver_id, 'driver', jsonb_build_object(
    'priority', v_effective_priority,
    'emergency_fee', v_emergency,
    'is_night', v_is_night,
    'advance_fee_required', v_user.advance_fee_required
  ));

  -- Wave 1 dispatch (0-15 km)
  INSERT INTO public.job_dispatches (job_id, mechanic_id, wave, distance_km, status)
  SELECT v_job.id, f.mechanic_id, 1, f.distance_km, 'sent'
  FROM public.find_nearby_mechanics(p_lat, p_lng, 0, 15, p_issue_category, 15) f
  ON CONFLICT (job_id, mechanic_id) DO NOTHING;

  GET DIAGNOSTICS v_dispatched = ROW_COUNT;

  UPDATE public.mechanics m
  SET dispatched_jobs_count = dispatched_jobs_count + 1
  WHERE m.user_id IN (SELECT mechanic_id FROM public.job_dispatches WHERE job_id = v_job.id);

  IF v_dispatched > 0 THEN
    UPDATE public.jobs SET status = 'dispatching' WHERE id = v_job.id;
    INSERT INTO public.job_events (job_id, event_type, actor_role, metadata)
    VALUES (v_job.id, 'dispatched', 'system', jsonb_build_object('wave', 1, 'radius_km', 15, 'mechanics_alerted', v_dispatched));
  END IF;

  RETURN jsonb_build_object(
    'job_id', v_job.id,
    'job_code', v_job.job_code,
    'tracking_token', v_job.tracking_token,
    'status', CASE WHEN v_dispatched > 0 THEN 'dispatching' ELSE 'searching' END,
    'priority', v_effective_priority,
    'inspection_fee', v_inspection,
    'emergency_fee', v_emergency,
    'advance_fee_required', v_user.advance_fee_required,
    'mechanics_alerted', v_dispatched
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 8. Upgrade OTP Verification: 3/15m Rate Limit + 5 Failures -> 30m Lockout
--    & Automatic Expiry After Job Completes / Cancels
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.verify_start_otp(p_job_id UUID, p_otp TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE v_job public.jobs%ROWTYPE;
BEGIN
  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id AND mechanic_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Assigned job not found'; END IF;
  IF v_job.status IN ('completed', 'cancelled', 'inspection_only') THEN
    RETURN jsonb_build_object('ok', false, 'error', 'otp_expired');
  END IF;
  IF v_job.otp_locked_until IS NOT NULL AND v_job.otp_locked_until > now() THEN
    RETURN jsonb_build_object('ok', false, 'error', 'locked_out', 'locked_until', v_job.otp_locked_until);
  END IF;
  IF NOT public.check_rate_limit('verify_start_otp', auth.uid()::text || ':' || p_job_id::text, 3, 900) THEN
    UPDATE public.jobs SET otp_locked_until = now() + interval '30 minutes' WHERE id = p_job_id;
    RETURN jsonb_build_object('ok', false, 'error', 'rate_limited');
  END IF;

  IF v_job.start_otp <> trim(p_otp) THEN
    UPDATE public.jobs SET
      start_otp_attempts = start_otp_attempts + 1,
      otp_locked_until = CASE WHEN start_otp_attempts + 1 >= 5 THEN now() + interval '30 minutes' ELSE otp_locked_until END
    WHERE id = p_job_id;
    RETURN jsonb_build_object('ok', false, 'error', 'invalid_otp');
  END IF;

  UPDATE public.jobs SET
    status = 'arrived',
    arrived_at = now(),
    start_otp_verified_at = now(),
    otp_locked_until = NULL
  WHERE id = p_job_id;
  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role)
  VALUES (p_job_id, 'start_otp_verified', auth.uid(), 'mechanic');
  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.verify_end_otp(p_job_id UUID, p_otp TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE v_job public.jobs%ROWTYPE;
BEGIN
  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id AND mechanic_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Assigned job not found'; END IF;
  IF v_job.status IN ('completed', 'cancelled', 'inspection_only') THEN
    RETURN jsonb_build_object('ok', false, 'error', 'otp_expired');
  END IF;
  IF v_job.otp_locked_until IS NOT NULL AND v_job.otp_locked_until > now() THEN
    RETURN jsonb_build_object('ok', false, 'error', 'locked_out', 'locked_until', v_job.otp_locked_until);
  END IF;
  IF NOT public.check_rate_limit('verify_end_otp', auth.uid()::text || ':' || p_job_id::text, 3, 900) THEN
    UPDATE public.jobs SET otp_locked_until = now() + interval '30 minutes' WHERE id = p_job_id;
    RETURN jsonb_build_object('ok', false, 'error', 'rate_limited');
  END IF;

  IF v_job.end_otp <> trim(p_otp) THEN
    UPDATE public.jobs SET
      end_otp_attempts = end_otp_attempts + 1,
      otp_locked_until = CASE WHEN end_otp_attempts + 1 >= 5 THEN now() + interval '30 minutes' ELSE otp_locked_until END
    WHERE id = p_job_id;
    RETURN jsonb_build_object('ok', false, 'error', 'invalid_otp');
  END IF;

  UPDATE public.jobs SET
    status = 'completed',
    completed_at = now(),
    end_otp_verified_at = now(),
    start_otp = NULL,
    end_otp = NULL,
    otp_locked_until = NULL
  WHERE id = p_job_id;
  UPDATE public.mechanics SET total_jobs = total_jobs + 1 WHERE user_id = auth.uid();
  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role)
  VALUES (p_job_id, 'end_otp_verified', auth.uid(), 'mechanic');
  RETURN jsonb_build_object('ok', true);
END;
$$;

-- ----------------------------------------------------------------------------
-- 9. Call Masking on Public Tracking Link (Hide phone after complete/cancel)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_public_tracking(p_token UUID)
RETURNS JSONB LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
  SELECT jsonb_build_object(
    'job_code', j.job_code,
    'status', j.status,
    'priority', j.priority,
    'truck_type', j.truck_type,
    'truck_registration', j.truck_registration,
    'issue_category', j.issue_category,
    'landmark_text', j.landmark_text,
    'pickup_lat', j.pickup_lat,
    'pickup_lng', j.pickup_lng,
    'distance_km', j.distance_km,
    'eta_minutes', j.eta_minutes,
    'inspection_fee', j.inspection_fee,
    'emergency_fee', j.emergency_fee,
    'total_amount', j.total_amount,
    'updated_at', j.updated_at,
    'mechanic', CASE WHEN m.user_id IS NULL THEN NULL ELSE jsonb_build_object(
      'name', u.name,
      'shop_name', m.shop_name,
      'phone', CASE
        WHEN j.status IN ('accepted', 'en_route', 'arrived', 'quote_submitted', 'quote_approved', 'repairing')
          THEN u.phone
        ELSE NULL
      END,
      'rating_avg', m.rating_avg,
      'total_jobs', m.total_jobs,
      'verified', (u.kyc_status = 'verified'),
      'lat', ST_Y(m.location::geometry),
      'lng', ST_X(m.location::geometry)
    ) END
  )
  FROM public.jobs j
  LEFT JOIN public.mechanics m ON m.user_id = j.mechanic_id
  LEFT JOIN public.users u ON u.id = m.user_id
  WHERE j.tracking_token = p_token
    AND (
      j.status NOT IN ('completed', 'cancelled')
      OR j.updated_at >= now() - interval '7 days'
    );
$$;

-- ----------------------------------------------------------------------------
-- 10. Spam SOS & Cancellation Fraud Shield (`driver_cancel_job`)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.driver_cancel_job(p_job_id UUID, p_reason TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_driver_id UUID := auth.uid();
  v_job public.jobs%ROWTYPE;
  v_cancels_24h INT;
  v_flagged BOOLEAN := false;
BEGIN
  IF v_driver_id IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  SELECT * INTO v_job FROM public.jobs
  WHERE id = p_job_id AND driver_id = v_driver_id
  FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Job not found'; END IF;
  IF v_job.status IN ('completed', 'inspection_only', 'cancelled') THEN
    RETURN jsonb_build_object('ok', false, 'error', 'cannot_cancel');
  END IF;

  UPDATE public.jobs SET
    status = 'cancelled',
    cancelled_at = now(),
    cancel_reason = left(COALESCE(p_reason, ''), 200),
    cancelled_by = v_driver_id,
    start_otp = NULL,
    end_otp = NULL
  WHERE id = p_job_id;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (p_job_id, 'cancelled', v_driver_id, 'driver', jsonb_build_object('reason', left(COALESCE(p_reason, ''), 200)));

  SELECT COUNT(*) INTO v_cancels_24h
  FROM public.jobs
  WHERE driver_id = v_driver_id
    AND status = 'cancelled'
    AND cancelled_at >= now() - interval '24 hours';

  IF v_cancels_24h > 3 THEN
    v_flagged := true;
    UPDATE public.users SET
      cancel_count = cancel_count + 1,
      trust_status = 'flagged',
      cooldown_until = now() + interval '30 minutes',
      advance_fee_required = true
    WHERE id = v_driver_id;
  ELSE
    UPDATE public.users SET cancel_count = cancel_count + 1 WHERE id = v_driver_id;
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'cancels_24h', v_cancels_24h,
    'flagged', v_flagged,
    'advance_fee_required', v_flagged
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 11. Mock GPS / Fake Location Reporting RPC (Blocks Mechanic Abuse)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.report_mock_gps(
  p_lat DOUBLE PRECISION,
  p_lng DOUBLE PRECISION,
  p_reason TEXT DEFAULT 'mock_location_detected'
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_mech_id UUID := auth.uid();
  v_reports INT;
BEGIN
  IF v_mech_id IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  UPDATE public.mechanics SET
    is_flagged_mock_gps = true,
    mock_gps_reports = mock_gps_reports + 1,
    last_mock_gps_at = now(),
    is_online = false
  WHERE user_id = v_mech_id
  RETURNING mock_gps_reports INTO v_reports;

  IF NOT FOUND THEN RAISE EXCEPTION 'Mechanic profile not found'; END IF;

  IF v_reports >= 3 THEN
    UPDATE public.mechanics SET is_suspended = true WHERE user_id = v_mech_id;
  END IF;

  PERFORM public.write_audit_log(
    'mock_gps_detected', 'mechanic', v_mech_id::text,
    NULL,
    jsonb_build_object('lat', p_lat, 'lng', p_lng, 'reports', v_reports),
    left(COALESCE(p_reason, 'mock_location_detected'), 160),
    NULL
  );

  RETURN jsonb_build_object('ok', true, 'reports', v_reports, 'suspended', v_reports >= 3);
END;
$$;

-- ----------------------------------------------------------------------------
-- 12. DPDP Act 2023 + Google Play Mandatory Account Deletion & Anonymization
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.delete_my_account_dpdp(p_reason TEXT DEFAULT 'user_requested')
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_anon_phone TEXT;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  v_anon_phone := '+00' || substr(replace(v_uid::text, '-', ''), 1, 10);

  UPDATE public.users SET
    name = 'Deleted User',
    phone = v_anon_phone,
    avatar_url = NULL,
    fcm_token = NULL,
    aadhaar_masked = NULL,
    deleted_at = now(),
    trust_status = 'blocked'
  WHERE id = v_uid;

  UPDATE public.mechanics SET
    is_online = false,
    is_suspended = true,
    shop_name = 'Removed Workshop',
    address_text = NULL
  WHERE user_id = v_uid;

  PERFORM public.write_audit_log(
    'dpdp_account_deletion', 'user', v_uid::text,
    NULL,
    jsonb_build_object('deleted_at', now()),
    left(COALESCE(p_reason, 'user_requested'), 160),
    NULL
  );

  RETURN jsonb_build_object('ok', true, 'anonymized', true);
END;
$$;
