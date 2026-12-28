-- ============================================================================
-- Margly Platform — Migration 001: Core + Enterprise Admin Schema (PostGIS)
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA extensions;
SET search_path TO public, extensions;

-- ----------------------------------------------------------------------------
-- 1. DYNAMIC APP CONFIG (Single Source of Truth for Pricing & Dispatch Rules)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.app_config (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL,
  description TEXT,
  updated_by UUID,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO public.app_config (key, value, description) VALUES
  ('base_inspection_fee', '300'::jsonb, 'Default base inspection charge in INR'),
  ('emergency_surge_fee', '299'::jsonb, 'Emergency / Night SOS charge in INR (0 for active fleet plan)'),
  ('night_window_ist', '{"start_hour": 22, "end_hour": 6}'::jsonb, 'IST night surge hours (22:00 - 06:00)'),
  ('commission_free_pct', '10'::jsonb, 'Booking commission % for free mechanics (labour + inspection only)'),
  ('commission_pro_pct', '5'::jsonb, 'Booking commission % for Pro mechanics (labour + inspection only)'),
  ('commission_parts_pct', '0'::jsonb, 'Commission % on spare parts (kept 0 to reduce bypass)'),
  ('mechanic_pro_monthly_inr', '399'::jsonb, 'Mechanic Pro subscription fee per month'),
  ('fleet_truck_monthly_inr', '199'::jsonb, 'Fleet plan fee per truck per month'),
  ('dispatch_waves', '[{"wave":1,"min_km":0,"max_km":15,"timeout_sec":90},{"wave":2,"min_km":15,"max_km":35,"timeout_sec":90},{"wave":3,"min_km":35,"max_km":60,"timeout_sec":120}]'::jsonb, 'Smart radius wave escalation rules'),
  ('cash_commission_block_limit_inr', '1000'::jsonb, 'Pause new alerts if mechanic cash commission due exceeds this amount'),
  ('mechanic_heartbeat_minutes', '10'::jsonb, 'Max staleness of mechanic online heartbeat')
ON CONFLICT (key) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 2. USERS & RBAC ADMIN PROFILES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('driver', 'fleet_owner', 'mechanic', 'admin')),
  name TEXT NOT NULL,
  phone TEXT UNIQUE NOT NULL,
  avatar_url TEXT,
  language TEXT NOT NULL DEFAULT 'hi' CHECK (language IN ('hi', 'en')),
  kyc_status TEXT NOT NULL DEFAULT 'pending' CHECK (kyc_status IN ('pending', 'verified', 'rejected')),
  trust_status TEXT NOT NULL DEFAULT 'active' CHECK (trust_status IN ('active', 'flagged', 'blocked')),
  cancel_count INT NOT NULL DEFAULT 0,
  fcm_token TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.admin_profiles (
  user_id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
  admin_role TEXT NOT NULL CHECK (admin_role IN ('super_admin', 'ops_dispatcher', 'kyc_officer', 'finance_manager')),
  department TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- 3. MECHANICS, KYC DOCUMENTS & HIGH-FREQUENCY LIVE LOCATIONS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.mechanics (
  user_id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
  shop_name TEXT NOT NULL,
  location GEOGRAPHY(POINT, 4326) NOT NULL,
  address_text TEXT,
  highway_corridor TEXT,
  is_online BOOLEAN NOT NULL DEFAULT false,
  is_suspended BOOLEAN NOT NULL DEFAULT false,
  specializations TEXT[] NOT NULL DEFAULT '{}',
  base_inspection_fee INT NOT NULL DEFAULT 300 CHECK (base_inspection_fee >= 0),
  rating_avg NUMERIC(3,2) NOT NULL DEFAULT 0.00,
  total_jobs INT NOT NULL DEFAULT 0,
  accepted_jobs_count INT NOT NULL DEFAULT 0,
  dispatched_jobs_count INT NOT NULL DEFAULT 0,
  cancelled_jobs_count INT NOT NULL DEFAULT 0,
  subscription_tier TEXT NOT NULL DEFAULT 'free' CHECK (subscription_tier IN ('free', 'pro')),
  subscription_expiry TIMESTAMPTZ,
  cash_commission_due_inr INT NOT NULL DEFAULT 0,
  total_earnings_inr INT NOT NULL DEFAULT 0,
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  kyc_reviewed_by UUID REFERENCES public.users(id),
  kyc_reviewed_at TIMESTAMPTZ,
  kyc_rejection_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_mechanics_location ON public.mechanics USING GIST (location);
CREATE INDEX IF NOT EXISTS idx_mechanics_online ON public.mechanics (is_online, is_suspended, last_seen_at);

CREATE TABLE IF NOT EXISTS public.mechanic_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mechanic_id UUID NOT NULL REFERENCES public.mechanics(user_id) ON DELETE CASCADE,
  doc_type TEXT NOT NULL CHECK (doc_type IN ('aadhaar_front', 'aadhaar_back', 'shop_photo', 'pan_card', 'other')),
  storage_path TEXT NOT NULL,
  verified BOOLEAN NOT NULL DEFAULT false,
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mechanic_locations (
  id BIGSERIAL PRIMARY KEY,
  mechanic_id UUID NOT NULL REFERENCES public.mechanics(user_id) ON DELETE CASCADE,
  location GEOGRAPHY(POINT, 4326) NOT NULL,
  heading NUMERIC(5,2),
  speed_kmph NUMERIC(5,2),
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_mechanic_locations_recent ON public.mechanic_locations (mechanic_id, recorded_at DESC);

-- ----------------------------------------------------------------------------
-- 4. FLEET B2B ACCOUNTS & VEHICLES
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.fleet_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  company_name TEXT NOT NULL,
  gstin TEXT,
  billing_email TEXT,
  plan_tier TEXT NOT NULL DEFAULT 'basic' CHECK (plan_tier IN ('basic', 'enterprise')),
  zero_emergency_surge BOOLEAN NOT NULL DEFAULT true,
  active_trucks_count INT NOT NULL DEFAULT 0,
  monthly_rate_per_truck INT NOT NULL DEFAULT 199,
  valid_till TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.vehicles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  fleet_id UUID REFERENCES public.fleet_accounts(id) ON DELETE SET NULL,
  registration_number TEXT NOT NULL,
  truck_type TEXT NOT NULL,
  brand_model TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (owner_id, registration_number)
);

CREATE INDEX IF NOT EXISTS idx_vehicles_reg ON public.vehicles (upper(registration_number));

-- ----------------------------------------------------------------------------
-- 5. JOBS, DISPATCH WAVES & AUDIT TIMELINE
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_code TEXT UNIQUE NOT NULL DEFAULT ('MRG-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6))),
  driver_id UUID NOT NULL REFERENCES public.users(id),
  fleet_id UUID REFERENCES public.fleet_accounts(id),
  vehicle_id UUID REFERENCES public.vehicles(id),
  truck_registration TEXT,
  mechanic_id UUID REFERENCES public.mechanics(user_id),
  pickup_location GEOGRAPHY(POINT, 4326) NOT NULL,
  pickup_lat NUMERIC(9,6) NOT NULL,
  pickup_lng NUMERIC(9,6) NOT NULL,
  landmark_text TEXT,
  highway_code TEXT,
  highway_direction TEXT,
  truck_type TEXT NOT NULL,
  issue_category TEXT NOT NULL,
  issue_notes TEXT,
  voice_note_url TEXT,
  photo_urls TEXT[] NOT NULL DEFAULT '{}',
  priority TEXT NOT NULL DEFAULT 'standard' CHECK (priority IN ('standard', 'emergency')),
  is_panic BOOLEAN NOT NULL DEFAULT false,
  status TEXT NOT NULL DEFAULT 'searching' CHECK (status IN (
    'searching', 'dispatching', 'accepted', 'en_route', 'arrived',
    'quote_submitted', 'quote_approved', 'repairing',
    'completed', 'inspection_only', 'cancelled', 'no_mechanic_found'
  )),
  current_wave INT NOT NULL DEFAULT 1,
  -- OTP columns are protected from mechanic direct SELECT via RLS-safe RPCs/views
  start_otp TEXT,
  end_otp TEXT,
  start_otp_attempts INT NOT NULL DEFAULT 0,
  end_otp_attempts INT NOT NULL DEFAULT 0,
  start_otp_verified_at TIMESTAMPTZ,
  end_otp_verified_at TIMESTAMPTZ,
  tracking_token UUID UNIQUE NOT NULL DEFAULT gen_random_uuid(),
  distance_km NUMERIC(6,2),
  eta_minutes INT,
  inspection_fee INT NOT NULL DEFAULT 0,
  emergency_fee INT NOT NULL DEFAULT 0,
  parts_amount INT NOT NULL DEFAULT 0,
  labour_amount INT NOT NULL DEFAULT 0,
  discount_amount INT NOT NULL DEFAULT 0,
  commission_rate_pct NUMERIC(4,2) NOT NULL DEFAULT 10.00,
  commission_amount INT NOT NULL DEFAULT 0,
  total_amount INT NOT NULL DEFAULT 0,
  mechanic_net_payout INT NOT NULL DEFAULT 0,
  payment_method TEXT CHECK (payment_method IN ('upi', 'cash', 'razorpay', 'fleet_invoice')),
  payment_status TEXT NOT NULL DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'refunded', 'partially_refunded')),
  accepted_at TIMESTAMPTZ,
  arrived_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  cancelled_at TIMESTAMPTZ,
  cancel_reason TEXT,
  cancelled_by UUID REFERENCES public.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_jobs_pickup ON public.jobs USING GIST (pickup_location);
CREATE INDEX IF NOT EXISTS idx_jobs_status ON public.jobs (status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_driver ON public.jobs (driver_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_mechanic ON public.jobs (mechanic_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_fleet ON public.jobs (fleet_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_tracking_token ON public.jobs (tracking_token);

CREATE TABLE IF NOT EXISTS public.job_dispatches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  mechanic_id UUID NOT NULL REFERENCES public.mechanics(user_id) ON DELETE CASCADE,
  wave INT NOT NULL,
  distance_km NUMERIC(6,2),
  status TEXT NOT NULL DEFAULT 'sent' CHECK (status IN ('sent', 'accepted', 'declined', 'expired', 'taken_by_other')),
  sent_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  responded_at TIMESTAMPTZ,
  UNIQUE (job_id, mechanic_id)
);

CREATE TABLE IF NOT EXISTS public.job_events (
  id BIGSERIAL PRIMARY KEY,
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  event_type TEXT NOT NULL,
  actor_id UUID REFERENCES public.users(id),
  actor_role TEXT,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_job_events_job ON public.job_events (job_id, created_at ASC);

-- ----------------------------------------------------------------------------
-- 6. ITEMIZED QUOTES (Separate Parts 0% Commission vs Labour 10%/5%)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.quotes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  mechanic_id UUID NOT NULL REFERENCES public.mechanics(user_id),
  version INT NOT NULL DEFAULT 1,
  parts_total INT NOT NULL DEFAULT 0,
  labour_total INT NOT NULL DEFAULT 0,
  inspection_fee INT NOT NULL DEFAULT 0,
  emergency_fee INT NOT NULL DEFAULT 0,
  commission_amount INT NOT NULL DEFAULT 0,
  grand_total INT NOT NULL DEFAULT 0,
  notes TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'superseded')),
  responded_by UUID REFERENCES public.users(id),
  responded_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.quote_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quote_id UUID NOT NULL REFERENCES public.quotes(id) ON DELETE CASCADE,
  item_type TEXT NOT NULL CHECK (item_type IN ('parts', 'labour')),
  title TEXT NOT NULL,
  quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
  unit_price INT NOT NULL CHECK (unit_price >= 0),
  line_total INT NOT NULL GENERATED ALWAYS AS (quantity * unit_price) STORED
);

-- ----------------------------------------------------------------------------
-- 7. PAYMENTS, COMMISSION LEDGER, PAYOUTS & SUBSCRIPTIONS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  payer_id UUID REFERENCES public.users(id),
  method TEXT NOT NULL CHECK (method IN ('upi', 'cash', 'razorpay', 'fleet_invoice')),
  amount_inr INT NOT NULL CHECK (amount_inr >= 0),
  razorpay_order_id TEXT,
  razorpay_payment_id TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'captured', 'failed', 'refunded')),
  paid_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.commission_ledger (
  id BIGSERIAL PRIMARY KEY,
  mechanic_id UUID NOT NULL REFERENCES public.mechanics(user_id) ON DELETE CASCADE,
  job_id UUID REFERENCES public.jobs(id) ON DELETE SET NULL,
  entry_type TEXT NOT NULL CHECK (entry_type IN ('cash_commission_due', 'commission_paid', 'online_earning_credit', 'payout_settled', 'dispute_adjustment')),
  amount_inr INT NOT NULL, -- positive adds credit to mechanic, negative adds due to platform
  note TEXT,
  created_by UUID REFERENCES public.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.mechanic_payouts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  mechanic_id UUID NOT NULL REFERENCES public.mechanics(user_id) ON DELETE CASCADE,
  job_id UUID REFERENCES public.jobs(id) ON DELETE SET NULL,
  gross_amount_inr INT NOT NULL,
  commission_deducted_inr INT NOT NULL,
  net_payout_inr INT NOT NULL,
  razorpay_payout_id TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'settled', 'failed')),
  settled_by UUID REFERENCES public.users(id),
  settled_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  fleet_id UUID REFERENCES public.fleet_accounts(id) ON DELETE SET NULL,
  plan_type TEXT NOT NULL CHECK (plan_type IN ('mechanic_pro', 'fleet_monthly')),
  amount_inr INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  razorpay_subscription_id TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'past_due', 'cancelled', 'expired')),
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- 8. REVIEWS, DISPUTES & IMMUTABLE ADMIN AUDIT LOGS
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  from_user_id UUID NOT NULL REFERENCES public.users(id),
  to_user_id UUID NOT NULL REFERENCES public.users(id),
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  tags TEXT[] NOT NULL DEFAULT '{}',
  comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (job_id, from_user_id)
);

CREATE TABLE IF NOT EXISTS public.disputes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.jobs(id) ON DELETE CASCADE,
  raised_by UUID NOT NULL REFERENCES public.users(id),
  category TEXT NOT NULL CHECK (category IN ('overcharging', 'poor_repair', 'no_show', 'payment_issue', 'behavior', 'other')),
  description TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'investigating', 'resolved', 'dismissed')),
  adjustment_amount_inr INT NOT NULL DEFAULT 0,
  resolution_note TEXT,
  resolved_by UUID REFERENCES public.users(id),
  resolved_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.admin_audit_logs (
  id BIGSERIAL PRIMARY KEY,
  actor_id UUID NOT NULL REFERENCES public.users(id),
  actor_role TEXT NOT NULL,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  before_state JSONB,
  after_state JSONB,
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ----------------------------------------------------------------------------
-- 9. SAFE PUBLIC-FACING MECHANIC VIEW (Excludes private/financial internals)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.mechanic_public_cards AS
SELECT
  m.user_id,
  u.name,
  u.phone,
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
WHERE m.is_suspended = false;

-- Updated_at helper trigger
CREATE OR REPLACE FUNCTION public.touch_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DO $$
DECLARE tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY['users','admin_profiles','mechanics','fleet_accounts','jobs']
  LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS trg_%s_updated_at ON public.%I;', tbl, tbl);
    EXECUTE format('CREATE TRIGGER trg_%s_updated_at BEFORE UPDATE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();', tbl, tbl);
  END LOOP;
END $$;
