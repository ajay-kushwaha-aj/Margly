-- ============================================================================
-- Margly Platform — Migration 002: Strict RLS, RBAC & Private KYC Storage
-- ============================================================================

-- Helper functions for clean RLS policies
CREATE OR REPLACE FUNCTION public.current_admin_role()
RETURNS TEXT LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT admin_role FROM public.admin_profiles
  WHERE user_id = auth.uid() AND is_active = true;
$$;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT public.current_admin_role() IS NOT NULL;
$$;

CREATE OR REPLACE FUNCTION public.has_admin_role(allowed_roles TEXT[])
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE(public.current_admin_role() = ANY(allowed_roles), false);
$$;

-- Enable RLS on ALL tables
ALTER TABLE public.app_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mechanics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mechanic_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mechanic_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fleet_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_dispatches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quote_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.commission_ledger ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mechanic_payouts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.disputes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_audit_logs ENABLE ROW LEVEL SECURITY;

-- app_config: Readable by authenticated users, writable only by super_admin (via RPC)
CREATE POLICY app_config_read ON public.app_config FOR SELECT TO authenticated USING (true);
CREATE POLICY app_config_write ON public.app_config FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin']));

-- users
CREATE POLICY users_self_read ON public.users FOR SELECT TO authenticated
  USING (id = auth.uid() OR public.is_admin());
CREATE POLICY users_self_insert ON public.users FOR INSERT TO authenticated
  WITH CHECK (id = auth.uid() AND role IN ('driver', 'fleet_owner', 'mechanic'));
CREATE POLICY users_self_update ON public.users FOR UPDATE TO authenticated
  USING (id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher', 'kyc_officer']))
  WITH CHECK (id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher', 'kyc_officer']));

-- admin_profiles: only super_admin can manage; self can read own role
CREATE POLICY admin_profiles_read ON public.admin_profiles FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin']));
CREATE POLICY admin_profiles_manage ON public.admin_profiles FOR ALL TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin']))
  WITH CHECK (public.has_admin_role(ARRAY['super_admin']));

-- mechanics
CREATE POLICY mechanics_read ON public.mechanics FOR SELECT TO authenticated
  USING (
    user_id = auth.uid()
    OR public.is_admin()
    OR EXISTS (
      SELECT 1 FROM public.jobs j
      WHERE j.mechanic_id = mechanics.user_id
        AND (j.driver_id = auth.uid() OR j.fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid()))
    )
  );
CREATE POLICY mechanics_self_upsert ON public.mechanics FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid());
CREATE POLICY mechanics_self_update ON public.mechanics FOR UPDATE TO authenticated
  USING (user_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'kyc_officer', 'ops_dispatcher']))
  WITH CHECK (user_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'kyc_officer', 'ops_dispatcher']));

-- mechanic_documents (STRICT KYC privacy: owner + super_admin + kyc_officer only)
CREATE POLICY kyc_docs_read ON public.mechanic_documents FOR SELECT TO authenticated
  USING (mechanic_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'kyc_officer']));
CREATE POLICY kyc_docs_insert ON public.mechanic_documents FOR INSERT TO authenticated
  WITH CHECK (mechanic_id = auth.uid());
CREATE POLICY kyc_docs_admin_update ON public.mechanic_documents FOR UPDATE TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'kyc_officer']));

-- mechanic_locations
CREATE POLICY mech_loc_insert ON public.mechanic_locations FOR INSERT TO authenticated
  WITH CHECK (mechanic_id = auth.uid());
CREATE POLICY mech_loc_read ON public.mechanic_locations FOR SELECT TO authenticated
  USING (
    mechanic_id = auth.uid()
    OR public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher'])
    OR EXISTS (
      SELECT 1 FROM public.jobs j
      WHERE j.mechanic_id = mechanic_locations.mechanic_id
        AND j.status IN ('accepted', 'en_route', 'arrived', 'quote_submitted', 'quote_approved', 'repairing')
        AND (j.driver_id = auth.uid() OR j.fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid()))
    )
  );

-- fleet_accounts
CREATE POLICY fleet_read ON public.fleet_accounts FOR SELECT TO authenticated
  USING (owner_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager', 'ops_dispatcher']));
CREATE POLICY fleet_manage ON public.fleet_accounts FOR ALL TO authenticated
  USING (owner_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager']))
  WITH CHECK (owner_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager']));

-- vehicles
CREATE POLICY vehicles_read ON public.vehicles FOR SELECT TO authenticated
  USING (
    owner_id = auth.uid()
    OR fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid())
    OR public.is_admin()
  );
CREATE POLICY vehicles_manage ON public.vehicles FOR ALL TO authenticated
  USING (owner_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager']))
  WITH CHECK (owner_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager']));

-- jobs: Drivers see own; Fleet owners see fleet jobs; Mechanics see assigned/dispatched (OTP masked via RPC/view!)
CREATE POLICY jobs_read ON public.jobs FOR SELECT TO authenticated
  USING (
    driver_id = auth.uid()
    OR mechanic_id = auth.uid()
    OR fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid())
    OR public.is_admin()
  );
-- Direct insert/update locked to driver owner or ops admins; state transitions should use RPCs
CREATE POLICY jobs_driver_insert ON public.jobs FOR INSERT TO authenticated
  WITH CHECK (driver_id = auth.uid());
CREATE POLICY jobs_admin_update ON public.jobs FOR UPDATE TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher']));

-- NOTE: Revoke direct SELECT on sensitive OTP columns from authenticated role so mechanics can never peek!
REVOKE SELECT (start_otp, end_otp) ON public.jobs FROM authenticated, anon;

-- Helper RPC for driver/fleet owner to fetch ONLY their own job OTPs
CREATE OR REPLACE FUNCTION public.get_job_otps(p_job_id UUID)
RETURNS TABLE(start_otp TEXT, end_otp TEXT)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  RETURN QUERY
  SELECT j.start_otp, j.end_otp
  FROM public.jobs j
  WHERE j.id = p_job_id
    AND (
      j.driver_id = auth.uid()
      OR j.fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid())
      OR public.has_admin_role(ARRAY['super_admin'])
    );
END;
$$;

-- job_dispatches
CREATE POLICY dispatches_read ON public.job_dispatches FOR SELECT TO authenticated
  USING (mechanic_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher']));

-- job_events
CREATE POLICY job_events_read ON public.job_events FOR SELECT TO authenticated
  USING (
    public.is_admin()
    OR EXISTS (
      SELECT 1 FROM public.jobs j
      WHERE j.id = job_events.job_id
        AND (j.driver_id = auth.uid() OR j.mechanic_id = auth.uid()
          OR j.fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid()))
    )
  );

-- quotes & quote_items
CREATE POLICY quotes_read ON public.quotes FOR SELECT TO authenticated
  USING (
    mechanic_id = auth.uid()
    OR public.is_admin()
    OR EXISTS (
      SELECT 1 FROM public.jobs j
      WHERE j.id = quotes.job_id
        AND (j.driver_id = auth.uid() OR j.fleet_id IN (SELECT id FROM public.fleet_accounts WHERE owner_id = auth.uid()))
    )
  );
CREATE POLICY quote_items_read ON public.quote_items FOR SELECT TO authenticated
  USING (EXISTS (SELECT 1 FROM public.quotes q WHERE q.id = quote_items.quote_id));

-- payments, commission_ledger, mechanic_payouts (strict Finance RBAC!)
CREATE POLICY payments_read ON public.payments FOR SELECT TO authenticated
  USING (
    payer_id = auth.uid()
    OR public.has_admin_role(ARRAY['super_admin', 'finance_manager'])
    OR EXISTS (SELECT 1 FROM public.jobs j WHERE j.id = payments.job_id AND j.mechanic_id = auth.uid())
  );

CREATE POLICY ledger_read ON public.commission_ledger FOR SELECT TO authenticated
  USING (mechanic_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager']));

CREATE POLICY payouts_read ON public.mechanic_payouts FOR SELECT TO authenticated
  USING (mechanic_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager']));

CREATE POLICY subscriptions_read ON public.subscriptions FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.has_admin_role(ARRAY['super_admin', 'finance_manager']));

-- reviews
CREATE POLICY reviews_read ON public.reviews FOR SELECT TO authenticated USING (true);
CREATE POLICY reviews_insert ON public.reviews FOR INSERT TO authenticated
  WITH CHECK (from_user_id = auth.uid());

-- disputes
CREATE POLICY disputes_read ON public.disputes FOR SELECT TO authenticated
  USING (
    raised_by = auth.uid()
    OR public.has_admin_role(ARRAY['super_admin', 'ops_dispatcher', 'finance_manager'])
    OR EXISTS (SELECT 1 FROM public.jobs j WHERE j.id = disputes.job_id AND (j.driver_id = auth.uid() OR j.mechanic_id = auth.uid()))
  );
CREATE POLICY disputes_insert ON public.disputes FOR INSERT TO authenticated
  WITH CHECK (raised_by = auth.uid());

-- admin_audit_logs: IMMUTABLE! Only super_admin can read; NO direct UPDATE/DELETE ever.
CREATE POLICY audit_logs_read ON public.admin_audit_logs FOR SELECT TO authenticated
  USING (public.has_admin_role(ARRAY['super_admin']));

-- Storage buckets (media + private KYC)
INSERT INTO storage.buckets (id, name, public) VALUES ('job-media', 'job-media', false) ON CONFLICT (id) DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('mechanic-kyc', 'mechanic-kyc', false) ON CONFLICT (id) DO NOTHING;

CREATE POLICY job_media_upload ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'job-media' AND auth.uid()::text = (storage.foldername(name))[1]);
CREATE POLICY job_media_read ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'job-media');

CREATE POLICY kyc_storage_upload ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'mechanic-kyc' AND auth.uid()::text = (storage.foldername(name))[1]);
CREATE POLICY kyc_storage_read ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'mechanic-kyc'
    AND (
      auth.uid()::text = (storage.foldername(name))[1]
      OR public.has_admin_role(ARRAY['super_admin', 'kyc_officer'])
    )
  );
