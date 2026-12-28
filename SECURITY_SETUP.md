# Margly Production Security Setup Checklist

Use this checklist before shipping **Margly Driver**, **Margly Partner**, **Margly Web/Admin**, and **Supabase** to production.

## 1. Secrets & Environment Hygiene
- Never commit `.env`, `key.properties`, `*.jks`, `*.keystore`, `google-services.json`, or `GoogleService-Info.plist` (already blocked in `.gitignore`).
- Pass mobile keys strictly via `--dart-define` using `scripts\build_secure_release.ps1`.
- Rotate immediately if any secret is ever pasted into chat, logs, or git history.

## 2. Supabase Database & Edge Functions
1. Apply migrations in order: `001` → `002` → `003` → `004` (skip demo seed in prod) → `005` → `006_security_anti_scam_hardening.sql`.
2. Run `supabase/tests/verify_security.sql` and confirm `ALL MARGLY SECURITY & DOMAIN ASSERTIONS PASSED`.
3. Set Edge Function secrets:
   - `RAZORPAY_WEBHOOK_SECRET` (webhook fails closed with `503`/`401` without it)
   - `ALLOWED_CORS_ORIGINS` (comma-separated prod origins)
4. Enable **PITR / automated daily backups** and configure **180-day UTC retention** on `admin_audit_logs` for CERT-In compliance.
5. Verify Storage buckets `job-media` and `mechanic-kyc` remain **Private** (`public = false`) and serve files only via 5-minute Signed URLs.

## 3. Google Maps API Key Restrictions
In Google Cloud Console → APIs & Services → Credentials:
- **Android Key (Driver):** Restrict to package `in.margly.margly_driver` + release/upload **SHA-1** fingerprint.
- **Android Key (Partner):** Restrict to package `in.margly.margly_partner` + release/upload **SHA-1** fingerprint.
- **Web Key (`margly_web`):** Restrict by HTTP referrer (`https://margly.in/*`, `https://www.margly.in/*`, `https://sos.margly.in/*`).
- Enable only required APIs (Maps SDK for Android, Maps JavaScript API, Geocoding/Places if needed).

## 4. Mobile App Release Hardening
- Build release APKs/AABs with obfuscation:
  ```powershell
  .\scripts\build_secure_release.ps1 -App both
  ```
- Keep `build\debug-info\*` symbols private for Sentry/Play Console crash symbolication.
- Verify `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, and `network_security_config` remain enabled in both `AndroidManifest.xml` files.
- When integrating live `geolocator`, reject positions where `position.isMocked == true` (or `MarglyDeviceIntegrityService.isFakeGpsFix(...)`) and report via Supabase RPC `report_mock_gps`.
- Never store auth tokens in `SharedPreferences`; use `MarglySecureStorage` (Android Keystore / iOS Keychain handler to be backed by `EncryptedSharedPreferences` / Keychain when native plugin is added).

## 5. Next.js Admin & Fleet Security
- Set `NEXT_PUBLIC_SUPABASE_URL` & `MARGLY_REQUIRE_AUTH=true` in production hosting so `middleware.ts` enforces auth cookies + RBAC module checks on `/admin/*`.
- Set `TURNSTILE_SECRET_KEY` (and matching site key on login/fleet signup) to activate `verifyTurnstileToken(...)` fail-closed anti-bot checks.
- Note: replace the in-memory `ipBuckets` Map in `src/middleware.ts` with Redis / Upstash Rate Limit for multi-region production.

## 6. Indian Legal & Play Store Compliance
- **DPDP Act 2023:** Keep explicit bilingual consent checkbox on auth/signup + active **"Delete my account & data"** button in App Settings calling `delete_my_account_dpdp`.
- **UIDAI Aadhaar Privacy:** Store only `XXXX-XXXX-1234` (`users.aadhaar_masked`); never store 12-digit plaintext Aadhaar.
- **Play Store Data Safety:** Declare Location, Phone, Photos/Audio (breakdown evidence), and Account Deletion URL in Play Console.
- **Before Launch:** Replace `[PLACEHOLDER]` company entity details in `docs/LEGAL_PRIVACY_TERMS_DPDP_DRAFT.md`.
