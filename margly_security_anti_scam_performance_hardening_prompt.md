# Antigravity IDE — Master Security, Anti-Scam & Performance Hardening Prompt (Margly)

तुम एक **Principal Cybersecurity Architect & Senior Full-Stack Engineer** हो। तुम्हें **Margly** के पूरे इकोसिस्टम — **Driver App (`margly_driver`)**, **Mechanic App (`margly_partner`)**, **Admin & Fleet Web Dashboard (`margly_web`)**, और **Supabase Backend (`supabase`)** — में **Zero-Trust Security, Anti-Scam Protection, Indian Legal Compliance (DPDP Act 2023), और Anti-Lag Performance Optimization** को step-by-step इम्प्लीमेंट करना है।

> **CRITICAL RULE:** कोई भी मौजूदा वर्किंग फ़ीचर टूटना नहीं चाहिए। हर बदलाव को मॉड्यूलर, टेस्टेड और प्रोडक्शन-रेडी रखो। कोई भी API Key या Secret कोड में हार्डकोड मत करो।

---

## LAYER 1: Database & Backend Zero-Trust Security (Supabase)

1. **Strict Row Level Security (RLS) on ALL Tables:**
   - `users`, `mechanics`, `fleet_accounts`, `jobs`, `reviews`, `payments`, `audit_logs` — हर टेबल पर `ENABLE ROW LEVEL SECURITY` अनिवार्य करो।
   - **Rule:** कोई भी `driver` केवल अपनी खुद की `jobs` और `profile` देख/अपडेट कर सके। कोई भी `mechanic` केवल अपने assigned या nearby `searching` jobs देख सके।
   - `admin` रोल के अलावा कोई भी यूज़र किसी दूसरे का फोन नंबर, KYC डॉक्यूमेंट या पेमेंट हिस्ट्री नहीं पढ़ सकता।
2. **Never Trust the Client (Server-Side Calculations Only):**
   - `inspection_fee`, `emergency_fee`, `commission_amount`, `total_amount`, और `start_otp`/`end_otp` कभी भी Flutter ऐप से कैलकुलेट या जनरेट मत करवाओ।
   - इन सभी के लिए **Supabase Edge Functions** बनाओ ताकि कोई हैकर ऐप को मॉडिफाई करके ₹0 बिल या फ़र्ज़ी कमीशन न भेज सके।
3. **Private Storage Buckets & Signed URLs:**
   - Aadhaar KYC, Shop Photos, Breakdown Photos और Voice Notes को **Private Buckets** में रखो (Public URLs बंद करो)।
   - केवल अधिकृत यूज़र (या KYC Admin) के लिए 5-मिनट एक्सपायरी वाले **Signed URLs** जनरेट करो।
4. **Database Indexes (Anti-Lag):**
   - `mechanics(location)` पर `GIST` इंडेक्स और `jobs(status, driver_id, mechanic_id, created_at)` पर `B-Tree` इंडेक्स सुनिश्चित करो ताकि 1 लाख+ रिकॉर्ड्स पर भी ऐप लैग न करे।

---

## LAYER 2: Mobile App Security (Flutter — Driver & Partner)

1. **Secure Local Storage:**
   - Auth Tokens, Session Data और Sensitive User Info को कभी `SharedPreferences` में मत रखो। केवल **`flutter_secure_storage`** (Android Keystore / iOS Keychain) का इस्तेमाल करो।
2. **API Key & Secret Protection:**
   - सभी keys को `--dart-define` या `.env` से लोड करो।
   - `.gitignore` में `.env`, `google-services.json`, `key.properties`, और `*.jks` को ब्लॉक करो।
   - Google Maps API Key के लिए Android Package Name + SHA-1 Restriction की गाइडलाइन `SECURITY_SETUP.md` में लिखो।
3. **Code Obfuscation & Anti-Reverse Engineering:**
   - Release build स्क्रिप्ट में `--obfuscate --split-debug-info=build/debug-info` जोड़ो ताकि कोई APK डीकंपाइल करके कोड न पढ़ सके।
4. **Anti-Tampering & Fake GPS Detection (CRITICAL for Mechanics):**
   - `margly_partner` ऐप में **Mock Location / Fake GPS Detection** लगाओ (`geolocator` का `position.isMocked` चेक)। अगर कोई मैकेनिक फ़र्ज़ी GPS ऐप से लोकेशन बदलकर जॉब हथियाने की कोशिश करे, तो उसे ब्लॉक करो और एडमिन को फ्लैग भेजो।
   - Rooted/Jailbroken डिवाइस पर संवेदनशील पेमेंट/KYC एक्शन को वार्निंग या ब्लॉक करने का चेक जोड़ो।

---

## LAYER 3: Anti-Scam, Anti-Fraud & Payment Security

1. **OTP & Brute-Force Rate Limiting:**
   - लॉगिन OTP और Start/End Job OTP पर रेट लिमिट लगाओ (अधिकतम 3 प्रयास प्रति 15 मिनट; 5 गलत प्रयास पर 30 मिनट का लॉकआउट)।
   - `start_otp` और `end_otp` को 4-डिजिट रैंडम क्रिप्टोग्राफिक नंबर रखो जो केवल जॉब स्टेटस बदलने पर एक्सपायर हों।
2. **Razorpay Payment & Webhook Verification:**
   - पेमेंट सफल होने का भरोसा कभी भी ऐप के फ्रंटएंड से मत करो।
   - Supabase Edge Function में **Razorpay Webhook (`HMAC SHA-256` signature verification)** इम्प्लीमेंट करो।
   - डबल-चार्जिंग रोकने के लिए हर पेमेंट में **Idempotency Key** यूज़ करो।
3. **Spam SOS & Cancellation Fraud Shield:**
   - अगर कोई ड्राइवर 24 घंटे में 3 से ज़्यादा बार रिक्वेस्ट डालकर कैंसिल करता है, तो उसे ऑटोमैटिक `flagged` मार्क करो और अगली बुकिंग से पहले कूलडाउन (या एडवांस इंस्पेक्शन फ़ीस) अनिवार्य करो।
   - **Call Masking Ready:** ड्राइवर और मैकेनिक के असली नंबर केवल `accepted` स्टेटस में ही दिखें; जॉब `completed` या `cancelled` होते ही नंबर UI से हाइड हो जाएँ।

---

## LAYER 4: Web & Admin Dashboard Security (Next.js)

1. **Strict RBAC Middleware (`middleware.ts`):**
   - हर `/admin/*` रूट और API एंडपॉइंट पर सर्वर-साइड सेशन और रोल (`super_admin`, `ops_dispatcher`, `kyc_officer`, `finance_manager`) वेरिफाई करो।
   - कोई `ops_dispatcher` कभी `/admin/finance` या `/admin/pricing-engine` को API के ज़रिए भी एक्सेस न कर सके।
2. **HTTP Security Headers (`next.config.js`):**
   - `Content-Security-Policy (CSP)`, `Strict-Transport-Security (HSTS)`, `X-Frame-Options: DENY` (Clickjacking से बचाव), `X-Content-Type-Options: nosniff`, और `Referrer-Policy` ऐड करो।
3. **Anti-DDoS & Bot Protection:**
   - सभी पब्लिक API रूट्स और लॉगिन फॉर्म पर Rate Limiting लगाओ।
   - Admin Login और Fleet Signup पर **Cloudflare Turnstile** (या CAPTCHA) के लिए हुक तैयार करो।
4. **Immutable Admin Audit Logs:**
   - जब भी कोई एडमिन KYC अप्रूव करे, प्राइसिंग बदले, फोर्स असाइन करे या पेआउट मार्क करे — तो `audit_logs` टेबल में `admin_id`, `action`, `target_id`, `old_value`, `new_value`, `ip_address`, और `timestamp` रिकॉर्ड हो (इस टेबल पर `DELETE` और `UPDATE` परमिशन किसी के पास न हो)।

---

## LAYER 5: Indian Legal & Play Store Compliance (Mandatory)

1. **DPDP Act 2023 (India Data Privacy):**
   - साइनअप स्क्रीन पर स्पष्ट **Consent Checkbox** (Hindi + English में): *"मैं Margly की Privacy Policy और Terms के तहत अपना लोकेशन और मोबाइल नंबर शेयर करने की सहमति देता हूँ।"*
   - ऐप सेटिंग्स में **"Delete My Account & Data"** बटन जोड़ो (यह Google Play Store और भारतीय कानून दोनों के लिए अनिवार्य है), जो यूज़र का PII डेटा एनोनिमाइज़/डिलीट करे।
2. **Aadhaar KYC Privacy (UIDAI Compliant):**
   - डेटाबेस में कभी भी पूरा 12-डिजिट आधार नंबर प्लेन-टेक्स्ट में स्टोर मत करो। केवल **Masked Aadhaar** (`XXXX-XXXX-1234`) स्टोर करो।
3. **CERT-In Log Retention Ready:**
   - सभी सिक्योरिटी और ऑडिट लॉग्स में UTC (NTP-synced) टाइमस्टैम्प रखो ताकि 180-दिन के लॉग रिटेंशन नियम का पालन हो सके।

---

## LAYER 6: Anti-Lag & Smooth Performance (Budget Android Ready)

1. **Image & Audio Optimization:**
   - अपलोड से पहले हर फ़ोटो को क्लाइंट-साइड पर कंप्रेस करो (`maxWidth: 1080px`, `quality: 70`, `< 200KB`) ताकि 3G/4G हाइवे नेटवर्क पर भी ऐप हैंग न हो।
2. **Smart GPS Throttling:**
   - मैकेनिक की लाइव लोकेशन हर 1 सेकंड में भेजने के बजाय **हर 10–15 सेकंड या 50 मीटर मूवमेंट** पर अपडेट करो (इससे बैटरी, डेटा और सर्वर कॉस्ट 80% बचेंगे)।
3. **Pagination Everywhere:**
   - एडमिन डैशबोर्ड और जॉब हिस्ट्री में हर लिस्ट पर सर्वर-साइड Pagination (20 items per page) लगाओ।

---

## EXECUTION PLAN (Step-by-Step)
एक साथ सारा कोड मत बदलो। नीचे दिए गए **4 Phases** में काम करो और हर Phase के बाद मुझे बताओ कि क्या बदलाव हुए और अगला Phase शुरू करने की अनुमति माँगो:

- **Phase 1:** Supabase RLS Policies, Private Storage Buckets, Database Indexes, और `audit_logs` टेबल का SQL Migration (`002_security_hardening.sql`)।
- **Phase 2:** Supabase Edge Functions (Server-side Pricing/Commission, OTP Rate Limiting, और Razorpay HMAC Webhook Verification)।
- **Phase 3:** Flutter Apps (`margly_driver` & `margly_partner`) में Secure Storage, Mock GPS Detection, Image Compression, Consent Checkbox, और Account Deletion।
- **Phase 4:** Next.js Admin Dashboard में RBAC Middleware, Security Headers, Rate Limiting, और `SECURITY_SETUP.md` (Production Checklist)।

अब **Phase 1** से शुरू करो।