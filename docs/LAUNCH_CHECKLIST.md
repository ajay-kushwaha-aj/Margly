# Phase 8 — NH-48 Pilot Launch Checklist

## Supply First (Golden Marketplace Rule)
- [ ] Onboard **15–20 Aadhaar + workshop photo KYC-verified mechanics** along the chosen 80–100 km corridor (e.g., NH-48 Gurugram–Manesar–Dharuhera–Neemrana–Behror–Kotputli) **before** running any driver marketing.
- [ ] Verify every pilot mechanic has tested the `Margly Partner` locked-screen siren alert and battery optimization exclusion ("Unrestricted").

## Backend & Security
- [ ] Apply `supabase/migrations/001` → `004` to production Supabase project.
- [ ] Run `supabase/tests/verify_security.sql` and confirm `ALL MARGLY SECURITY & DOMAIN ASSERTIONS PASSED`.
- [ ] Deploy Edge Functions: `dispatch-worker`, `send-sos-push`, `razorpay-webhook`, `generate-invoice`.
- [ ] Schedule `dispatch-worker` every 30s (Supabase `pg_cron` or external scheduler).
- [ ] Enable daily database backups / PITR.

## Web & Mobile Deployment
- [ ] Deploy `apps/margly_web` to Vercel with custom domain `margly.in` and production env vars.
- [ ] Verify `/privacy`, `/terms`, `/refund` are live (required for Play Store & Razorpay review).
- [ ] Build signed Release AABs:
  - `apps/margly_driver`: `in.margly.margly_driver` (Internal Testing → Production)
  - `apps/margly_partner`: `in.margly.margly_partner` (Internal Testing → Production)
- [ ] Deploy `apps/margly_driver/build/web` to `sos.margly.in`.

## Day-1 Ops War Room Drill
- [ ] Assign at least 1 `ops_dispatcher` and 1 `kyc_officer` role in `/admin/settings`.
- [ ] Run live 2-phone breakdown drill: Driver SOS → Partner Siren Accept → Start OTP → Quote Approve (Driver & Fleet Web!) → End OTP → UPI/Cash → GST Invoice → Admin Ledger check.
