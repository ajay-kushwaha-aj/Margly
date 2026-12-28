-- ============================================================================
-- Margly Platform — Automated SQL Security & Domain Verification Script
-- Run in Supabase SQL Editor or psql after applying migrations 001 -> 005.
-- ============================================================================

DO $$
DECLARE
  v_unprotected_tables INT;
  v_otp_exposed BOOLEAN;
  v_night_true BOOLEAN;
  v_night_false BOOLEAN;
  v_audit_deletable BOOLEAN;
  v_audit_trigger_exists BOOLEAN;
  v_rate_limit_rls BOOLEAN;
  v_otp_sample TEXT;
BEGIN
  -- 1. Verify RLS is enabled on ALL public Margly tables
  SELECT COUNT(*) INTO v_unprotected_tables
  FROM pg_tables
  WHERE schemaname = 'public'
    AND tablename IN (
      'app_config','users','admin_profiles','mechanics','mechanic_documents',
      'mechanic_locations','fleet_accounts','vehicles','jobs','job_dispatches',
      'job_events','quotes','quote_items','payments','commission_ledger',
      'mechanic_payouts','subscriptions','reviews','disputes','admin_audit_logs',
      'api_rate_limits'
    )
    AND rowsecurity = false;

  IF v_unprotected_tables > 0 THEN
    RAISE EXCEPTION 'SECURITY FAIL: % public tables do not have RLS enabled', v_unprotected_tables;
  END IF;

  -- 2. Verify OTP columns are revoked from authenticated & anon roles
  SELECT has_column_privilege('authenticated', 'public.jobs', 'start_otp', 'SELECT')
      OR has_column_privilege('authenticated', 'public.jobs', 'end_otp', 'SELECT')
      OR has_column_privilege('anon', 'public.jobs', 'start_otp', 'SELECT')
  INTO v_otp_exposed;

  IF v_otp_exposed THEN
    RAISE EXCEPTION 'SECURITY FAIL: start_otp or end_otp is directly selectable';
  END IF;

  -- 3. Verify IST night surge window (22:00 - 05:59 IST)
  SELECT public.is_night_surge_ist('2026-12-27 16:30:00+00'::timestamptz) INTO v_night_true;
  SELECT public.is_night_surge_ist('2026-12-27 16:29:00+00'::timestamptz) INTO v_night_false;
  IF NOT v_night_true OR v_night_false THEN
    RAISE EXCEPTION 'LOGIC FAIL: IST night surge boundary check failed';
  END IF;

  -- 4. Verify admin_audit_logs is strictly immutable (no UPDATE/DELETE policies + trigger exists)
  SELECT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'admin_audit_logs'
      AND cmd IN ('UPDATE', 'DELETE', 'ALL')
  ) INTO v_audit_deletable;

  SELECT EXISTS (
    SELECT 1 FROM pg_trigger WHERE tgname = 'trg_audit_logs_immutable'
  ) INTO v_audit_trigger_exists;

  IF v_audit_deletable OR NOT v_audit_trigger_exists THEN
    RAISE EXCEPTION 'SECURITY FAIL: admin_audit_logs immutability protection incomplete';
  END IF;

  -- 5. Verify CSPRNG OTP generator produces 4 digits
  SELECT public.generate_secure_otp() INTO v_otp_sample;
  IF length(v_otp_sample) <> 4 OR v_otp_sample !~ '^[0-9]{4}$' THEN
    RAISE EXCEPTION 'SECURITY FAIL: CSPRNG OTP generator returned invalid format: %', v_otp_sample;
  END IF;

  -- 6. Verify api_rate_limits & webhook_events RLS active
  SELECT rowsecurity INTO v_rate_limit_rls
  FROM pg_tables WHERE schemaname = 'public' AND tablename = 'api_rate_limits';
  IF NOT COALESCE(v_rate_limit_rls, false) THEN
    RAISE EXCEPTION 'SECURITY FAIL: api_rate_limits RLS is disabled';
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_tables
    WHERE schemaname = 'public' AND tablename = 'webhook_events' AND rowsecurity = false
  ) THEN
    RAISE EXCEPTION 'SECURITY FAIL: webhook_events RLS is disabled';
  END IF;

  -- 7. Verify critical 006 hardening columns & RPCs exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'users' AND column_name = 'aadhaar_masked'
  ) THEN
    RAISE EXCEPTION 'SECURITY FAIL: users.aadhaar_masked column missing (run migration 006)';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'admin_audit_logs' AND column_name = 'ip_address'
  ) THEN
    RAISE EXCEPTION 'SECURITY FAIL: admin_audit_logs.ip_address column missing (run migration 006)';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'mechanics' AND column_name = 'is_flagged_mock_gps'
  ) THEN
    RAISE EXCEPTION 'SECURITY FAIL: mechanics.is_flagged_mock_gps column missing (run migration 006)';
  END IF;

  -- 8. Verify 008 atomic locks & mechanic busy lock exist
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'mechanics' AND column_name = 'availability_status'
  ) THEN
    RAISE EXCEPTION 'SECURITY FAIL: mechanics.availability_status column missing (run migration 008)';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_indexes
    WHERE schemaname = 'public' AND indexname = 'idx_jobs_one_active_per_driver'
  ) THEN
    RAISE EXCEPTION 'SECURITY FAIL: duplicate SOS shield unique index missing (run migration 008)';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger WHERE tgname = 'trg_jobs_release_mechanic'
  ) THEN
    RAISE EXCEPTION 'SECURITY FAIL: mechanic busy-lock release trigger missing (run migration 008)';
  END IF;

  RAISE NOTICE 'ALL MARGLY SECURITY & DOMAIN ASSERTIONS PASSED';
END $$;
