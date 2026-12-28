-- ============================================================================
-- Margly Phase 1 Verification Script: test_atomic_dispatch.sql
-- Run in Supabase SQL Editor after applying 001 -> 002 -> 003_atomic_dispatch.sql.
-- ============================================================================

DO $$
DECLARE
  v_fn_count INT;
  v_idx_count INT;
BEGIN
  -- 1. Confirm all 5 atomic RPCs exist and are SECURITY DEFINER
  SELECT COUNT(*) INTO v_fn_count
  FROM pg_proc p
  JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE n.nspname = 'public'
    AND p.proname IN (
      'create_sos_job',
      'find_available_mechanics',
      'accept_job_atomic',
      'complete_job_atomic',
      'cancel_job_atomic'
    )
    AND p.prosecdef = true;

  IF v_fn_count <> 5 THEN
    RAISE EXCEPTION 'FAIL: Expected 5 SECURITY DEFINER atomic RPCs, found %', v_fn_count;
  END IF;

  -- 2. Confirm duplicate-SOS partial unique indexes exist
  SELECT COUNT(*) INTO v_idx_count
  FROM pg_indexes
  WHERE schemaname = 'public'
    AND indexname IN (
      'idx_jobs_one_active_per_driver',
      'idx_jobs_one_active_per_truck',
      'idx_mechanics_available_gist'
    );

  IF v_idx_count <> 3 THEN
    RAISE EXCEPTION 'FAIL: Expected 3 atomic dispatch indexes, found %', v_idx_count;
  END IF;

  -- 3. Confirm anon cannot execute atomic dispatch RPCs
  IF has_function_privilege('anon', 'public.accept_job_atomic(uuid, uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.complete_job_atomic(uuid, uuid, text)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.cancel_job_atomic(uuid, uuid, text)', 'EXECUTE') THEN
    RAISE EXCEPTION 'SECURITY FAIL: anon role must not execute atomic dispatch RPCs';
  END IF;

  -- 4. Confirm mechanics.availability_status column exists
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'mechanics'
      AND column_name = 'availability_status'
  ) THEN
    RAISE EXCEPTION 'FAIL: mechanics.availability_status column missing';
  END IF;

  RAISE NOTICE 'PHASE 1 ATOMIC DISPATCH VERIFICATION PASSED (5/5 RPCs, 3/3 indexes, anon locked)';
END $$;
