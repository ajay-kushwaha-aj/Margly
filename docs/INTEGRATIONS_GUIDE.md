# Phase 6 — Cloud Integrations Guide (FCM, Maps, MSG91, Razorpay, Sentry)

## 1. Firebase Cloud Messaging (Locked-Screen Siren on `margly_partner`)
1. Create a Firebase project and register Android package `in.margly.margly_partner` (and `in.margly.margly_driver`).
2. Place `google-services.json` inside each app's `android/app/` folder (gitignored).
3. Add a custom audio clip `sos_siren.mp3` (10–25s, clear high-contrast alert) inside `apps/margly_partner/android/app/src/main/res/raw/sos_siren.mp3`.
4. Register Android notification channel ID **`margly_sos_channel`** with `Importance.max`, `playSound: true`, `fullScreenIntent: true`, matching `supabase/functions/send-sos-push/index.ts`.
5. Set `FCM_PROJECT_ID` and rotated OAuth `FCM_ACCESS_TOKEN` secrets on Supabase Edge Functions.

## 2. Google Maps Platform (Bill-Safe Configuration)
- Create **3 separate restricted keys**:
  1. Android Key (restricted to SHA-1 + `in.margly.margly_driver` / `in.margly.margly_partner`)
  2. iOS Key (restricted to bundle IDs)
  3. Web Key (restricted to `https://margly.in/*` and `http://localhost:3000/*`)
- Turn-by-turn navigation uses free Google Maps Intent (`ExternalLauncher.openGoogleMapsDirections`), saving ~90% of Navigation SDK fees.
- Set a daily billing quota cap in Google Cloud Console before going live.

## 3. MSG91 India DLT Phone OTP (~₹0.15–₹0.25/SMS)
1. Register entity & sender ID `MARGLY` on DLT portal.
2. Approve SMS template: `Your Margly verification OTP is ##OTP##. Do not share it with anyone.`
3. Configure Supabase Auth SMS provider / hook with `MSG91_AUTH_KEY` and `MSG91_TEMPLATE_ID`.

## 4. Razorpay (Checkout + Subscriptions + Route)
- Enable UPI Intent, QR, and Subscriptions (`mechanic_pro` ₹399/mo, `fleet_monthly` ₹199/truck/mo).
- Point Razorpay webhook to `https://<project-ref>.supabase.co/functions/v1/razorpay-webhook` with events:
  - `payment.captured`
  - `subscription.activated`, `subscription.charged`
  - `payout.processed`
- Start pilot with **Manual `Mark settled`** on `/admin/finance`; enable **Razorpay Route** auto-split once linked account KYC clears.

## 5. Sentry Crash Monitoring
- Pass `--dart-define=SENTRY_DSN=...` for mobile release builds and set `NEXT_PUBLIC_SENTRY_DSN` in Vercel.
