-- ============================================================================
-- Margly Platform — Migration 005: Defense-in-Depth Security Hardening
-- CSPRNG OTPs, immutable audit-log trigger, server rate-limits, strict storage
-- MIME/size limits, and public tracking token expiry.
-- ============================================================================

-- 1. Cryptographically secure 4-digit OTP generator (replaces weak random())
CREATE OR REPLACE FUNCTION public.generate_secure_otp()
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

-- 2. Immutable database trigger on admin_audit_logs (blocks UPDATE/DELETE even for service roles)
CREATE OR REPLACE FUNCTION public.prevent_audit_log_mutation()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'admin_audit_logs is append-only and cannot be modified or deleted';
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_logs_immutable ON public.admin_audit_logs;
CREATE TRIGGER trg_audit_logs_immutable
BEFORE UPDATE OR DELETE ON public.admin_audit_logs
FOR EACH ROW EXECUTE FUNCTION public.prevent_audit_log_mutation();

REVOKE UPDATE, DELETE, TRUNCATE ON public.admin_audit_logs FROM PUBLIC, anon, authenticated;

-- 3. Server-side sliding-window API rate limiter table
CREATE TABLE IF NOT EXISTS public.api_rate_limits (
  bucket TEXT NOT NULL,
  subject_key TEXT NOT NULL,
  window_start TIMESTAMPTZ NOT NULL,
  hits INT NOT NULL DEFAULT 1,
  PRIMARY KEY (bucket, subject_key, window_start)
);

ALTER TABLE public.api_rate_limits ENABLE ROW LEVEL SECURITY;
-- No direct client access; managed strictly via SECURITY DEFINER RPC
REVOKE ALL ON public.api_rate_limits FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.check_rate_limit(
  p_bucket TEXT,
  p_subject_key TEXT,
  p_max_hits INT,
  p_window_seconds INT
) RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions, pg_temp AS $$
DECLARE
  v_window TIMESTAMPTZ := to_timestamp(floor(extract(epoch FROM now()) / p_window_seconds) * p_window_seconds);
  v_hits INT;
BEGIN
  INSERT INTO public.api_rate_limits (bucket, subject_key, window_start, hits)
  VALUES (p_bucket, p_subject_key, v_window, 1)
  ON CONFLICT (bucket, subject_key, window_start)
  DO UPDATE SET hits = public.api_rate_limits.hits + 1
  RETURNING hits INTO v_hits;

  RETURN v_hits <= p_max_hits;
END;
$$;

-- 4. Restrict Storage bucket file sizes & allowed MIME types
UPDATE storage.buckets
SET file_size_limit = 5242880, -- 5 MB max
    allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/webp', 'audio/mp4', 'audio/aac', 'audio/ogg']
WHERE id = 'job-media';

UPDATE storage.buckets
SET file_size_limit = 5242880, -- 5 MB max
    allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'application/pdf']
WHERE id = 'mechanic-kyc';

-- 5. Enforce 7-day expiry on public tracking token lookups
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
  WHERE j.tracking_token = p_token
    AND (
      j.status NOT IN ('completed', 'cancelled')
      OR j.updated_at >= now() - interval '7 days'
    );
$$;

-- 6. Remove anonymous direct write privileges on core tables
REVOKE ALL ON public.jobs, public.mechanics, public.mechanic_documents, public.payments,
  public.commission_ledger, public.mechanic_payouts, public.admin_profiles,
  public.subscriptions, public.app_config FROM anon;
