# Margly — Complete Database & Real-Time Sync Integration Guide (Supabase)

यह गाइड **Margly Driver App (`margly_driver`)**, **Margly Partner App (`margly_partner`)**, और **Margly Web / Admin Dashboard (`margly_web`)** — तीनों को **एक ही Supabase (PostgreSQL + PostGIS + Realtime)** प्रोजेक्ट से जोड़ने का पूरा step-by-step तरीका बताती है।

---

## 1. Supabase ही क्यों चुना गया?
| ज़रूरत | Supabase फ़ायदा |
| :--- | :--- |
| **हाइवे रेडियस सर्च (15–60 km)** | इनबिल्ट **PostGIS (`ST_DWithin`) + GIST इंडेक्स** — लाखों रिकॉर्ड पर भी मिलीसेकंड में नज़दीकी मैकेनिक मिलते हैं। |
| **डबल-बुकिंग रोकना (Atomic Lock)** | PostgreSQL `FOR UPDATE` लॉक और पार्शियल यूनिक इंडेक्स से 100% गारंटी कि एक जॉब सिर्फ़ एक मैकेनिक को मिले। |
| **रियल-टाइम सिंक (तीनों ऐप एक साथ)** | **Supabase Realtime (`postgres_changes`)** — ड्राइवर, मैकेनिक और एडमिन पर स्टेटस, कैंसल, पैनिक SOS और KYC अपडेट सेकंड भर में सिंक होते हैं। |
| **कम व साफ़ बिलिंग** | फ्री टियर से शुरू, फिर फिक्स **$25/माह** (अचानक AWS बिल का डर नहीं)। |

---

## 2. डेटाबेस के अंदर जुड़े 3 सख़्त लॉकिंग नियम (`008_realtime_and_atomic_locks.sql`)

ये तीनों नियम कोड में नहीं, बल्कि **सीधे PostgreSQL डेटाबेस** में लागू किए गए हैं:

1. **Duplicate SOS Shield (`idx_jobs_one_active_per_driver`):**
   - एक ड्राइवर की पहले से `searching`, `dispatching`, `accepted`, `arrived`, `quote_submitted`, या `quote_approved` जॉब चालू है तो वह दूसरी डुप्लीकेट SOS नहीं बना सकता।
   - `get_driver_active_job()` RPC सीधे उसे पुरानी लाइव स्क्रीन पर लौटा देती है।
2. **Atomic Job Lock (`accept_job` with `FOR UPDATE`):**
   - दो मैकेनिक एक ही सेकंड में **Accept** दबाएँ, तो केवल पहला जीतता है और दूसरे को तुरंत `"यह जॉब किसी और मैकेनिक ने ले ली है"` (`already_taken`) मिलता है।
3. **Mechanic Busy Lock (`offline` → `available` → `busy` → `available`):**
   - मैकेनिक के जॉब Accept करते ही `availability_status` अपने आप **`busy`** हो जाता है।
   - `find_nearby_mechanics()` केवल **`availability_status = 'available'`** मैकेनिकों को अलर्ट भेजता है — इसलिए काम के दौरान उसे कोई नई डिस्ट्रैक्टिंग SOS नहीं जाती।
   - काम पूरा (`completed`), रद्द (`cancelled`), या `inspection_only` होते ही डेटाबेस ट्रिगर (`trg_jobs_release_mechanic`) उसे वापस **`available`** कर देता है।

---

## 3. स्टेप-बाय-स्टेप सेटअप (सिर्फ़ 5 आसान स्टेप्स)

### Step 1: Supabase प्रोजेक्ट बनाएँ
1. [supabase.com](https://supabase.com) पर लॉगिन करें → **New Project** पर क्लिक करें।
2. **Name:** `margly-prod` (टेस्ट के लिए `margly-staging`)
3. **Region:** **`ap-south-1 (Mumbai)`** चुनें (भारत में सबसे तेज़ स्पीड)।
4. एक मजबूत Database Password सेव कर लें (कभी Git या चैट में शेयर न करें)।

### Step 2: सारी SQL Migrations क्रम से चलाएँ
Supabase Dashboard → **SQL Editor → New Query** में नीचे दी गई फ़ाइलें **ठीक इसी क्रम (001 → 008)** में कॉपी-पेस्ट करके **Run** करें:

1. `supabase/migrations/001_init_schema.sql` — मुख्य टेबल्स (PostGIS सहित)
2. `supabase/migrations/002_rls_policies.sql` — Strict Row Level Security & Private Storage Buckets
3. `supabase/migrations/003_rpcs_and_triggers.sql` — Geo-search, Quote, Admin RPCs
4. `supabase/migrations/004_seed_demo.sql` — *(केवल टेस्ट/डेमो के लिए; प्रोडक्शन में छोड़ दें)*
5. `supabase/migrations/005_security_hardening.sql` — CSPRNG OTP, Immutable Audit Trigger, Rate Limits
6. `supabase/migrations/006_security_anti_scam_hardening.sql` — Masked Aadhaar, DPDP Delete, Cancel Fraud Shield, Mock GPS Flag, Webhook Idempotency
7. `supabase/migrations/007_kyc_lifecycle.sql` — पूरा KYC Lifecycle (`pending → changes_requested → resubmitted → verified | rejected`)
8. `supabase/migrations/008_realtime_and_atomic_locks.sql` — **Duplicate SOS Shield, Atomic Lock, Busy Lock और Realtime Publication**

इसके बाद वेरिफ़ाई करने के लिए `supabase/tests/verify_security.sql` चलाएँ — स्क्रीन पर यह दिखना चाहिए:
```text
ALL MARGLY SECURITY & DOMAIN ASSERTIONS PASSED
```

### Step 3: API Keys कॉपी करें
Supabase Dashboard → **Project Settings → API** से यह 2 वैल्यू कॉपी करें:
- **`Project URL`** (उदा. `https://abcd1234.supabase.co`)
- **`anon public key`** (केवल `anon` key ऐप/वेब में जाती है — `service_role` key कभी क्लाइंट में **नहीं** डाली जाती!)

### Step 4: तीनों प्रोजेक्ट्स में यही सेम Keys डालें

#### A. Web & Admin Dashboard (`apps/margly_web/.env.local`)
```env
NEXT_PUBLIC_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=YOUR_ANON_PUBLIC_KEY
MARGLY_REQUIRE_AUTH=true
```
फिर `apps/margly_web` में `npm run build` और `npm run start` करें।
> `src/lib/realtime-sync.ts` अपने आप `jobs`, `mechanics`, `users`, `mechanic_documents`, `driver_documents`, और `disputes` से रियल-टाइम जुड़ जाता है।

#### B. Driver App (`margly_driver`) व Partner App (`margly_partner`)
बिल्ड करते समय एक ही `--dart-define` से दोनों ऐप्स को जोड़ें (`scripts/build_secure_release.ps1` पहले से तैयार है!):
```powershell
$env:SUPABASE_URL = "https://YOUR_PROJECT_REF.supabase.co"
$env:SUPABASE_ANON_KEY = "YOUR_ANON_PUBLIC_KEY"
$env:USE_MOCK_DATA = "false"

.\scripts\build_secure_release.ps1 -App both
```
> दोनों ऐप्स `packages/margly_core/lib/src/config/env_config.dart` से यही सेम Keys पढ़ते हैं।

### Step 5: Edge Functions & Secrets (Webhook / Push / Invoice के लिए)
```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase secrets set RAZORPAY_WEBHOOK_SECRET="whsec_..." ALLOWED_CORS_ORIGINS="https://margly.in,https://sos.margly.in"
supabase functions deploy razorpay-webhook
supabase functions deploy dispatch-worker
supabase functions deploy send-sos-push
supabase functions deploy generate-invoice
```

---

## 4. तीनों ऐप्स रियल-टाइम में कैसे सिंक रहते हैं?

```text
Driver App ──(create_job / cancel / re-upload KYC)──┐
                                                     ▼
Partner App ──(accept_job / OTP / location)──► Supabase PostgreSQL + PostGIS
                                                     │
Admin Web   ◄──(Realtime: jobs, kyc, panic)──────────┘
```

| घटना (Event) | किस ऐप से होती है? | बाकी दोनों जगह तुरंत क्या होता है? |
| :--- | :--- | :--- |
| **नया SOS रिक्वेस्ट** | Driver App | 15 km में केवल `available` मैकेनिकों को अलर्ट + Admin Live Map पर पिन दिखता है |
| **मैकेनिक ने Accept किया** | Partner App | मैकेनिक `busy` लॉक; ड्राइवर को लाइव ETA + OTP स्क्रीन; Admin Map पर `accepted` |
| **ड्राइवर ने Cancel किया** | Driver App | मैकेनिक को तुरंत कैंसल अलर्ट + वापस `available`; 3+ कैंसल पर Admin Flagged में ऑटो-एंट्री |
| **Admin ने Re-upload माँगा** | Admin `/admin/kyc` | यूज़र के ऐप के `KYC स्थिति` पेज पर ठीक वही डॉक्यूमेंट + संदेश दिखता है |
| **End OTP वेरिफ़ाई हुआ** | Partner App | जॉब `completed`, मैकेनिक फिर से `available`, A4 GST इनवॉइस रेडी, फ़ोन नंबर मास्क |

---

## 5. लॉन्च से पहले सुरक्षा चेकलिस्ट
- [ ] `.env.local` कभी Git में कमिट न करें (`.gitignore` में पहले से ब्लॉक है)।
- [ ] `service_role` key केवल Supabase Edge Functions में रखें, किसी मोबाइल ऐप या `margly_web` फ़्रंटएंड में नहीं।
- [ ] `job-media` और `mechanic-kyc` दोनों Storage Buckets **`Private`** रखें।
- [ ] `verify_security.sql` का पास होना कन्फ़र्म करें।
- [ ] अन्य सुरक्षा स्टेप्स के लिए [SECURITY_SETUP.md](./SECURITY_SETUP.md) देखें।
