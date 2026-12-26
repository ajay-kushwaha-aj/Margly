-- ============================================================================
-- Margly Platform — Migration 004: Reference Corridor Seed Notes (NH-48 Pilot)
-- NOTE: Because public.users references auth.users(id), create demo auth users
-- via Supabase Auth / Dashboard before inserting profile rows. This script
-- provides safe app_config verification & sample SQL snippet for local seeding.
-- ============================================================================

-- Verify default pilot corridor config exists
INSERT INTO public.app_config (key, value, description) VALUES
  ('pilot_corridor', '{"name":"NH-48 Delhi–Gurugram–Neemrana–Jaipur","helpline":"1033","support_phone":"+919876543210"}'::jsonb, 'Active launch corridor metadata')
ON CONFLICT (key) DO NOTHING;

/*
-- Sample local test users after creating Auth accounts with these UUIDs:
INSERT INTO public.users (id, role, name, phone, language, kyc_status) VALUES
  ('11111111-1111-1111-1111-111111111111', 'admin', 'Vikram Rathore', '+919900000001', 'en', 'verified'),
  ('22222222-2222-2222-2222-222222222222', 'driver', 'Ramesh Yadav', '+919900000002', 'hi', 'verified'),
  ('33333333-3333-3333-3333-333333333333', 'mechanic', 'Rajesh Sharma', '+919900000003', 'hi', 'verified'),
  ('44444444-4444-4444-4444-444444444444', 'mechanic', 'Harish Patel', '+919900000004', 'hi', 'verified'),
  ('55555555-5555-5555-5555-555555555555', 'fleet_owner', 'Bharat Cargo Logistics', '+919900000005', 'en', 'verified');

INSERT INTO public.admin_profiles (user_id, admin_role, department) VALUES
  ('11111111-1111-1111-1111-111111111111', 'super_admin', 'Command Center');

INSERT INTO public.mechanics (user_id, shop_name, location, highway_corridor, is_online, specializations, base_inspection_fee, rating_avg, total_jobs, subscription_tier) VALUES
  ('33333333-3333-3333-3333-333333333333', 'Sharma Highway Truck Care', ST_SetSRID(ST_MakePoint(76.3820, 27.9889), 4326)::geography, 'NH-48 Neemrana', true, ARRAY['air_brake','engine','tyre'], 300, 4.80, 142, 'pro'),
  ('44444444-4444-4444-4444-444444444444', 'Patel Diesel & Axle Works', ST_SetSRID(ST_MakePoint(76.6214, 28.0972), 4326)::geography, 'NH-48 Behror', true, ARRAY['engine','clutch','battery'], 300, 4.55, 68, 'free');
*/
