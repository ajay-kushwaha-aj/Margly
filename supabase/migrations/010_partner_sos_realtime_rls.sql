-- ============================================================================
-- Margly Platform — Migration 010: Partner Realtime Incoming SOS RLS Policy
-- Allows online, available, KYC-verified, unsuspended mechanics to receive
-- unassigned `searching` / `dispatching` SOS jobs over Supabase Realtime.
-- Note: `start_otp` and `end_otp` remain strictly REVOKED at column level.
-- ============================================================================

SET search_path TO public, extensions;

DROP POLICY IF EXISTS jobs_read ON public.jobs;
CREATE POLICY jobs_read ON public.jobs FOR SELECT TO authenticated
  USING (
    driver_id = auth.uid()
    OR mechanic_id = auth.uid()
    OR fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid())
    OR public.is_admin()
    OR (
      status IN ('searching', 'dispatching')
      AND mechanic_id IS NULL
      AND EXISTS (
        SELECT 1
        FROM public.mechanics m
        JOIN public.users u ON u.id = m.user_id
        WHERE m.user_id = auth.uid()
          AND m.is_online = true
          AND m.availability_status = 'available'
          AND m.is_suspended = false
          AND u.kyc_status = 'verified'
      )
    )
  );
