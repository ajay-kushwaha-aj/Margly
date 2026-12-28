-- ============================================================================
-- Margly Platform — Migration 003: Atomic RPCs, Geo Search, Quote & Admin Ops
-- ============================================================================

SET search_path TO public, extensions;

-- Helper: read numeric config safely
CREATE OR REPLACE FUNCTION public.get_config_int(p_key TEXT, p_default INT)
RETURNS INT LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, extensions AS $$
  SELECT COALESCE((value)::text::int, p_default) FROM public.app_config WHERE key = p_key;
$$;

-- Helper: log immutable admin audit event
CREATE OR REPLACE FUNCTION public.write_audit_log(
  p_action TEXT, p_entity_type TEXT, p_entity_id TEXT,
  p_before JSONB, p_after JSONB, p_reason TEXT DEFAULT NULL
) RETURNS VOID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_role TEXT := COALESCE(public.current_admin_role(), 'system');
BEGIN
  INSERT INTO public.admin_audit_logs(actor_id, actor_role, action, entity_type, entity_id, before_state, after_state, reason)
  VALUES (auth.uid(), v_role, p_action, p_entity_type, p_entity_id, p_before, p_after, p_reason);
END;
$$;

-- Helper: check IST night surge window (22:00 - 06:00 default)
CREATE OR REPLACE FUNCTION public.is_night_surge_ist(p_ts TIMESTAMPTZ DEFAULT now())
RETURNS BOOLEAN LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE
  v_hour INT := EXTRACT(HOUR FROM (p_ts AT TIME ZONE 'Asia/Kolkata'));
  v_start INT := 22;
  v_end INT := 6;
  v_cfg JSONB;
BEGIN
  SELECT value INTO v_cfg FROM public.app_config WHERE key = 'night_window_ist';
  IF v_cfg IS NOT NULL THEN
    v_start := COALESCE((v_cfg->>'start_hour')::int, 22);
    v_end := COALESCE((v_cfg->>'end_hour')::int, 6);
  END IF;
  IF v_start > v_end THEN
    RETURN v_hour >= v_start OR v_hour < v_end;
  ELSE
    RETURN v_hour >= v_start AND v_hour < v_end;
  END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- 1. SMART RADIUS GEO SEARCH (PostGIS ST_DWithin + Pro Priority + Heartbeat)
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
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, extensions AS $$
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
  WHERE m.is_online = true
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
-- 2. CREATE JOB (Server-side surge, fleet ₹0 override, OTPs, Wave 1 dispatch)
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
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE
  v_driver_id UUID := auth.uid();
  v_trust TEXT;
  v_inspection INT := public.get_config_int('base_inspection_fee', 300);
  v_emergency INT := 0;
  v_surge_cfg INT := public.get_config_int('emergency_surge_fee', 299);
  v_has_active_fleet BOOLEAN := false;
  v_is_night BOOLEAN := public.is_night_surge_ist(now());
  v_effective_priority TEXT := COALESCE(p_priority, 'standard');
  v_start_otp TEXT := lpad((floor(random() * 9000) + 1000)::int::text, 4, '0');
  v_end_otp TEXT := lpad((floor(random() * 9000) + 1000)::int::text, 4, '0');
  v_job public.jobs%ROWTYPE;
  v_dispatched INT := 0;
BEGIN
  IF v_driver_id IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  SELECT trust_status INTO v_trust FROM public.users WHERE id = v_driver_id;
  IF v_trust = 'blocked' THEN RAISE EXCEPTION 'Account blocked due to repeated cancellations'; END IF;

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
    ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography, p_lat, p_lng, p_landmark, p_highway_code, p_highway_direction,
    p_truck_type, p_issue_category, p_issue_notes, v_effective_priority, 'searching', 1,
    v_start_otp, v_end_otp, v_inspection, v_emergency, v_inspection + v_emergency
  ) RETURNING * INTO v_job;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (v_job.id, 'created', v_driver_id, 'driver', jsonb_build_object('priority', v_effective_priority, 'emergency_fee', v_emergency, 'is_night', v_is_night));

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
    'mechanics_alerted', v_dispatched
  );
END;
$$;

-- ----------------------------------------------------------------------------
-- 3. ATOMIC JOB ACCEPT (Row-locked — prevents double acceptance race condition)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_job(p_job_id UUID)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE
  v_mech_id UUID := auth.uid();
  v_job public.jobs%ROWTYPE;
  v_mech public.mechanics%ROWTYPE;
  v_dist_km NUMERIC(6,2);
  v_eta INT;
  v_comm_pct NUMERIC(4,2);
BEGIN
  SELECT * INTO v_mech FROM public.mechanics WHERE user_id = v_mech_id AND is_suspended = false;
  IF NOT FOUND THEN RAISE EXCEPTION 'Verified mechanic profile required'; END IF;

  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Job not found'; END IF;

  IF v_job.status NOT IN ('searching', 'dispatching') OR v_job.mechanic_id IS NOT NULL THEN
    RETURN jsonb_build_object('ok', false, 'error', 'already_taken', 'message', 'This job was already accepted by another mechanic');
  END IF;

  v_dist_km := ROUND((ST_Distance(v_mech.location, v_job.pickup_location) / 1000.0)::numeric, 2);
  v_eta := GREATEST(8, CEIL(v_dist_km * 2.1)::int); -- ~28 km/h average highway approach estimate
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

  UPDATE public.job_dispatches SET
    status = CASE WHEN mechanic_id = v_mech_id THEN 'accepted' ELSE 'taken_by_other' END,
    responded_at = now()
  WHERE job_id = p_job_id AND status = 'sent';

  UPDATE public.mechanics SET accepted_jobs_count = accepted_jobs_count + 1 WHERE user_id = v_mech_id;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (p_job_id, 'accepted', v_mech_id, 'mechanic', jsonb_build_object('distance_km', v_dist_km, 'eta_minutes', v_eta));

  RETURN jsonb_build_object('ok', true, 'job_id', p_job_id, 'distance_km', v_dist_km, 'eta_minutes', v_eta, 'commission_rate_pct', v_comm_pct);
END;
$$;

-- ----------------------------------------------------------------------------
-- 4. OTP VERIFICATION (Mechanic never reads OTP — submits for check)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.verify_start_otp(p_job_id UUID, p_otp TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_job public.jobs%ROWTYPE;
BEGIN
  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id AND mechanic_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Assigned job not found'; END IF;
  IF v_job.start_otp_attempts >= 5 THEN RETURN jsonb_build_object('ok', false, 'error', 'too_many_attempts'); END IF;

  IF v_job.start_otp <> trim(p_otp) THEN
    UPDATE public.jobs SET start_otp_attempts = start_otp_attempts + 1 WHERE id = p_job_id;
    RETURN jsonb_build_object('ok', false, 'error', 'invalid_otp');
  END IF;

  UPDATE public.jobs SET status = 'arrived', arrived_at = now(), start_otp_verified_at = now() WHERE id = p_job_id;
  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role) VALUES (p_job_id, 'start_otp_verified', auth.uid(), 'mechanic');
  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.verify_end_otp(p_job_id UUID, p_otp TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_job public.jobs%ROWTYPE;
BEGIN
  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id AND mechanic_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Assigned job not found'; END IF;
  IF v_job.end_otp_attempts >= 5 THEN RETURN jsonb_build_object('ok', false, 'error', 'too_many_attempts'); END IF;

  IF v_job.end_otp <> trim(p_otp) THEN
    UPDATE public.jobs SET end_otp_attempts = end_otp_attempts + 1 WHERE id = p_job_id;
    RETURN jsonb_build_object('ok', false, 'error', 'invalid_otp');
  END IF;

  UPDATE public.jobs SET status = 'completed', completed_at = now(), end_otp_verified_at = now() WHERE id = p_job_id;
  UPDATE public.mechanics SET total_jobs = total_jobs + 1 WHERE user_id = auth.uid();
  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role) VALUES (p_job_id, 'end_otp_verified', auth.uid(), 'mechanic');
  RETURN jsonb_build_object('ok', true);
END;
$$;

-- ----------------------------------------------------------------------------
-- 5. ITEMIZED QUOTE SUBMISSION & APPROVAL (0% on parts, 10%/5% on labour+insp)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.submit_quote(p_job_id UUID, p_items JSONB, p_notes TEXT DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE
  v_job public.jobs%ROWTYPE;
  v_parts INT := 0;
  v_labour INT := 0;
  v_comm INT := 0;
  v_grand INT := 0;
  v_quote_id UUID;
  v_ver INT;
  v_item JSONB;
BEGIN
  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id AND mechanic_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Assigned job not found'; END IF;

  UPDATE public.quotes SET status = 'superseded' WHERE job_id = p_job_id AND status = 'pending';
  SELECT COALESCE(MAX(version), 0) + 1 INTO v_ver FROM public.quotes WHERE job_id = p_job_id;

  INSERT INTO public.quotes (job_id, mechanic_id, version, inspection_fee, emergency_fee, notes, status)
  VALUES (p_job_id, auth.uid(), v_ver, v_job.inspection_fee, v_job.emergency_fee, p_notes, 'pending')
  RETURNING id INTO v_quote_id;

  FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    INSERT INTO public.quote_items (quote_id, item_type, title, quantity, unit_price)
    VALUES (
      v_quote_id,
      v_item->>'item_type',
      v_item->>'title',
      COALESCE((v_item->>'quantity')::int, 1),
      COALESCE((v_item->>'unit_price')::int, 0)
    );
    IF (v_item->>'item_type') = 'parts' THEN
      v_parts := v_parts + COALESCE((v_item->>'quantity')::int, 1) * COALESCE((v_item->>'unit_price')::int, 0);
    ELSE
      v_labour := v_labour + COALESCE((v_item->>'quantity')::int, 1) * COALESCE((v_item->>'unit_price')::int, 0);
    END IF;
  END LOOP;

  -- EXACT monetization rule: commission applies to labour + inspection ONLY (0% on parts)
  v_comm := ROUND(((v_labour + v_job.inspection_fee) * v_job.commission_rate_pct) / 100.0)::int;
  v_grand := v_parts + v_labour + v_job.inspection_fee + v_job.emergency_fee;

  UPDATE public.quotes SET
    parts_total = v_parts, labour_total = v_labour,
    commission_amount = v_comm, grand_total = v_grand
  WHERE id = v_quote_id;

  UPDATE public.jobs SET
    status = 'quote_submitted',
    parts_amount = v_parts, labour_amount = v_labour,
    commission_amount = v_comm, total_amount = v_grand,
    mechanic_net_payout = v_parts + v_labour + v_job.inspection_fee - v_comm
  WHERE id = p_job_id;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (p_job_id, 'quote_submitted', auth.uid(), 'mechanic', jsonb_build_object('quote_id', v_quote_id, 'grand_total', v_grand, 'commission', v_comm));

  RETURN jsonb_build_object('ok', true, 'quote_id', v_quote_id, 'parts_total', v_parts, 'labour_total', v_labour, 'commission', v_comm, 'grand_total', v_grand);
END;
$$;

CREATE OR REPLACE FUNCTION public.respond_quote(p_quote_id UUID, p_approve BOOLEAN)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_q public.quotes%ROWTYPE; v_job public.jobs%ROWTYPE;
BEGIN
  SELECT * INTO v_q FROM public.quotes WHERE id = p_quote_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Quote not found'; END IF;
  SELECT * INTO v_job FROM public.jobs WHERE id = v_q.job_id FOR UPDATE;

  IF NOT (v_job.driver_id = auth.uid()
    OR v_job.fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid())
    OR public.has_admin_role(ARRAY['super_admin'])) THEN
    RAISE EXCEPTION 'Not authorized to respond to this quote';
  END IF;

  IF p_approve THEN
    UPDATE public.quotes SET status = 'approved', responded_by = auth.uid(), responded_at = now() WHERE id = p_quote_id;
    UPDATE public.jobs SET status = 'quote_approved' WHERE id = v_q.job_id;
    INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role) VALUES (v_q.job_id, 'quote_approved', auth.uid(), 'customer');
  ELSE
    UPDATE public.quotes SET status = 'rejected', responded_by = auth.uid(), responded_at = now() WHERE id = p_quote_id;
    UPDATE public.jobs SET
      status = 'inspection_only',
      parts_amount = 0, labour_amount = 0,
      commission_amount = ROUND((inspection_fee * commission_rate_pct) / 100.0)::int,
      total_amount = inspection_fee + emergency_fee
    WHERE id = v_q.job_id;
    INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role) VALUES (v_q.job_id, 'quote_rejected', auth.uid(), 'customer');
  END IF;

  RETURN jsonb_build_object('ok', true, 'approved', p_approve);
END;
$$;

-- ----------------------------------------------------------------------------
-- 6. PUBLIC LIVE TRACKING LINK (No login required — strictly masked output)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_public_tracking(p_token UUID)
RETURNS JSONB LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public, extensions AS $$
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
      'phone', u.phone,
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
  WHERE j.tracking_token = p_token;
$$;

-- ----------------------------------------------------------------------------
-- 7. ENTERPRISE ADMIN COMMAND CENTER RPCS (RBAC + Immutable Audit Logging)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.admin_global_search(p_query TEXT)
RETURNS JSONB LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_q TEXT := '%' || trim(p_query) || '%';
BEGIN
  IF NOT public.is_admin() THEN RAISE EXCEPTION 'Admin access required'; END IF;
  RETURN jsonb_build_object(
    'jobs', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('id', id, 'job_code', job_code, 'truck_registration', truck_registration, 'status', status, 'issue_category', issue_category))
      FROM public.jobs WHERE job_code ILIKE v_q OR truck_registration ILIKE v_q LIMIT 8
    ), '[]'::jsonb),
    'mechanics', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('user_id', m.user_id, 'name', u.name, 'phone', u.phone, 'shop_name', m.shop_name, 'kyc_status', u.kyc_status))
      FROM public.mechanics m JOIN public.users u ON u.id = m.user_id
      WHERE u.name ILIKE v_q OR u.phone ILIKE v_q OR m.shop_name ILIKE v_q LIMIT 8
    ), '[]'::jsonb),
    'fleets', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('id', id, 'company_name', company_name, 'active_trucks_count', active_trucks_count))
      FROM public.fleet_accounts WHERE company_name ILIKE v_q LIMIT 5
    ), '[]'::jsonb)
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_force_assign_job(p_job_id UUID, p_mechanic_id UUID, p_reason TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_job public.jobs%ROWTYPE; v_mech public.mechanics%ROWTYPE;
BEGIN
  IF NOT public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher']) THEN RAISE EXCEPTION 'Forbidden'; END IF;
  SELECT * INTO v_job FROM public.jobs WHERE id = p_job_id FOR UPDATE;
  SELECT * INTO v_mech FROM public.mechanics WHERE user_id = p_mechanic_id;
  IF v_job.id IS NULL OR v_mech.user_id IS NULL THEN RAISE EXCEPTION 'Invalid job or mechanic'; END IF;

  UPDATE public.jobs SET
    mechanic_id = p_mechanic_id,
    status = 'accepted',
    distance_km = ROUND((ST_Distance(v_mech.location, v_job.pickup_location) / 1000.0)::numeric, 2),
    eta_minutes = GREATEST(8, CEIL((ST_Distance(v_mech.location, v_job.pickup_location) / 1000.0) * 2.1)::int),
    accepted_at = now()
  WHERE id = p_job_id;

  INSERT INTO public.job_events (job_id, event_type, actor_id, actor_role, metadata)
  VALUES (p_job_id, 'admin_force_assigned', auth.uid(), public.current_admin_role(), jsonb_build_object('mechanic_id', p_mechanic_id, 'reason', p_reason));

  PERFORM public.write_audit_log('force_assign_job', 'job', p_job_id::text, to_jsonb(v_job), jsonb_build_object('mechanic_id', p_mechanic_id), p_reason);
  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_review_kyc(p_mechanic_id UUID, p_decision TEXT, p_reason TEXT DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_before TEXT;
BEGIN
  IF NOT public.has_admin_role(ARRAY['super_admin', 'kyc_officer']) THEN RAISE EXCEPTION 'Forbidden'; END IF;
  IF p_decision NOT IN ('verified', 'rejected') THEN RAISE EXCEPTION 'Invalid decision'; END IF;
  IF p_decision = 'rejected' AND COALESCE(trim(p_reason), '') = '' THEN RAISE EXCEPTION 'Rejection reason is mandatory'; END IF;

  SELECT kyc_status INTO v_before FROM public.users WHERE id = p_mechanic_id;
  UPDATE public.users SET kyc_status = p_decision WHERE id = p_mechanic_id;
  UPDATE public.mechanics SET
    kyc_reviewed_by = auth.uid(),
    kyc_reviewed_at = now(),
    kyc_rejection_reason = CASE WHEN p_decision = 'rejected' THEN p_reason ELSE NULL END
  WHERE user_id = p_mechanic_id;

  PERFORM public.write_audit_log('review_kyc', 'mechanic', p_mechanic_id::text, jsonb_build_object('kyc_status', v_before), jsonb_build_object('kyc_status', p_decision), p_reason);
  RETURN jsonb_build_object('ok', true, 'kyc_status', p_decision);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_update_app_config(p_key TEXT, p_value JSONB, p_reason TEXT DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_before JSONB;
BEGIN
  IF NOT public.has_admin_role(ARRAY['super_admin']) THEN RAISE EXCEPTION 'Super admin access required'; END IF;
  SELECT value INTO v_before FROM public.app_config WHERE key = p_key;
  INSERT INTO public.app_config(key, value, updated_by, updated_at)
  VALUES (p_key, p_value, auth.uid(), now())
  ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value, updated_by = auth.uid(), updated_at = now();

  PERFORM public.write_audit_log('update_app_config', 'app_config', p_key, v_before, p_value, p_reason);
  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_settle_payout(p_payout_id UUID, p_razorpay_payout_id TEXT DEFAULT NULL, p_note TEXT DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
DECLARE v_p public.mechanic_payouts%ROWTYPE;
BEGIN
  IF NOT public.has_admin_role(ARRAY['super_admin', 'finance_manager']) THEN RAISE EXCEPTION 'Finance access required'; END IF;
  SELECT * INTO v_p FROM public.mechanic_payouts WHERE id = p_payout_id FOR UPDATE;
  UPDATE public.mechanic_payouts SET status = 'settled', razorpay_payout_id = p_razorpay_payout_id, settled_by = auth.uid(), settled_at = now() WHERE id = p_payout_id;
  INSERT INTO public.commission_ledger (mechanic_id, job_id, entry_type, amount_inr, note, created_by)
  VALUES (v_p.mechanic_id, v_p.job_id, 'payout_settled', -v_p.net_payout_inr, COALESCE(p_note, 'Settled by finance'), auth.uid());
  PERFORM public.write_audit_log('settle_payout', 'mechanic_payout', p_payout_id::text, to_jsonb(v_p), jsonb_build_object('status', 'settled'), p_note);
  RETURN jsonb_build_object('ok', true);
END;
$$;

-- Trigger: refresh mechanic rating average on every new review
CREATE OR REPLACE FUNCTION public.refresh_mechanic_rating()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
BEGIN
  UPDATE public.mechanics
  SET rating_avg = COALESCE((SELECT ROUND(AVG(rating)::numeric, 2) FROM public.reviews WHERE to_user_id = NEW.to_user_id), 0)
  WHERE user_id = NEW.to_user_id;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_reviews_refresh_rating ON public.reviews;
CREATE TRIGGER trg_reviews_refresh_rating
AFTER INSERT ON public.reviews
FOR EACH ROW EXECUTE FUNCTION public.refresh_mechanic_rating();
