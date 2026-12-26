# Margly (मार्गली) — Complete MVP Implementation Plan (v2)

> **"Highway Breakdowns, Fixed Fast." / "हर मार्ग का भरोसेमंद मैकेनिक।"**
>
> यह **v2 इम्प्लीमेंटेशन प्लान** आपके फ़ोल्डर के **सभी 7 इनपुट्स** को एक साथ मिलाकर अपडेट किया गया है:
> - [margly_tech_stack_multi_app_architecture.md](file:///d:/Margly/margly/margly_tech_stack_multi_app_architecture.md) *(नया — Tech Stack & Multi-App Architecture)*
> - [margly_top_1_admin_dashboard_mvp_blueprint.md](file:///d:/Margly/margly/margly_top_1_admin_dashboard_mvp_blueprint.md) *(नया — Top 1% Enterprise Admin Dashboard Blueprint)*
> - [margly_on_demand_highway_truck_mechanic_mvp.md](file:///d:/Margly/margly/margly_on_demand_highway_truck_mechanic_mvp.md) *(MVP Product & Monetization Blueprint)*
> - [antigravity_master_prompt_for_margly_mvp.md](file:///d:/Margly/margly/antigravity_master_prompt_for_margly_mvp.md) *(Master Engineering Instructions)*
> - [margly_logo_app_icon_ui_design_prompts.md](file:///d:/Margly/margly/margly_logo_app_icon_ui_design_prompts.md), [Logo.png](file:///d:/Margly/margly/Logo.png), [logo_Transparent.png](file:///d:/Margly/margly/logo_Transparent.png) *(Brand Assets)*

---

## Goal Description

**Margly** भारत के नेशनल व स्टेट हाइवेज़ (NH/SH) पर ट्रक ब्रेकडाउन के लिए एक **ऑन-डिमांड मैकेनिक डिस्पैच प्लेटफ़ॉर्म** है जिसमें 3 अलग-अलग, समर्पित एप्लिकेशन्स, 1 साझा कोर पैकेज, और 1 Supabase PostGIS बैकएंड होगा:

1. **`apps/margly_driver` — Flutter App (`Margly`):** ड्राइवरों व ट्रक मालिकों के लिए हल्का मोबाइल ऐप (Android + iOS + Flutter Web SOS पोर्टल) — लाइव GPS, वॉइस नोट, फ़ोटो, मैकेनिक ट्रैकिंग, Call/WhatsApp, OTP, Quote अप्रूवल, पेमेंट और रेटिंग।
2. **`apps/margly_partner` — Flutter App (`Margly Partner`):** हाइवे मैकेनिक्स व गैराज पार्टनर्स के लिए अलग मोबाइल ऐप (Android + iOS) — Online/Offline, Background GPS, लॉक-स्क्रीन पर फुल-स्क्रीन **Loud SOS Siren**, Google Maps नेविगेशन, OTP वेरिफ़िकेशन, itemized कोट बिल्डर, कमाई/कमीशन और Pro (`₹399/mo`) सब्सक्रिप्शन।
3. **`apps/margly_web` — Enterprise Web Platform:** पब्लिक वेबसाइट (`margly.in`), लाइव ट्रैकिंग लिंक (`/track/[token]`), **Fleet B2B Portal** (`/fleet`), और **Top 1% Enterprise Admin Command Center** (`/admin/*` — 5 सेक्शन्स, 11 मॉड्यूल्स, Live War Room मैप, `Cmd+K` सर्च, RBAC, और Immutable Audit Logs)।
4. **`packages/margly_core` — Shared Dart Package (Melos / Dart 3.14 Workspace):** दोनों Flutter ऐप्स के लिए साझा Models, Theme Tokens, Hindi/English Localization, Supabase Repository, Pricing Engine, और Widgets (~40% समय बचत)।
5. **`supabase/` — Backend & Database:** PostgreSQL + PostGIS, Strict RBAC RLS, Atomic RPCs, Private KYC Storage, और Edge Functions (Dispatch Waves, FCM Siren, Pricing/Commission, Razorpay Webhooks & Route Payouts)।

### Local Environment & Brand Asset Audit (Verified)

| Check | Status / Finding | Action in Phase 0 |
| :--- | :--- | :--- |
| **Flutter & Dart** | **Flutter `3.50.1` (stable)**, **Dart `3.14.0`** (`D:\src\flutter`) | Native Dart Pub Workspaces / Melos के लिए तैयार। |
| **Other SDKs** | Node.js, npm, Git, JDK 21 & 25, Python 3.13 सभी मौजूद हैं | `margly_web`, Android release builds और asset scripts चलेंगे। |
| **Logo Audit** | [logo_Transparent.png](file:///d:/Margly/margly/logo_Transparent.png) (`2048×2048`, `5.46 MB`, true alpha) के निचले-दाएँ कोने `(1904,1904)–(1950,1950)` पर छोटा वॉटरमार्क है | वॉटरमार्क हटाकर `<60 KB` WebP/PNG, emblem-only icon, dark-bg white lockup, और दोनों ऐप्स के अलग लॉन्चर आइकन बनाएँगे। |
| **Unified Brand Palette** | लोगो से मिला **Navy `#0D2864`** + नए ब्लूप्रिंट का **Royal Blue `#0A2463`** + **Highway Orange `#FF5722`/`#FF6000`** + **Emerald `#10B981`** + **Midnight Slate `#0F172A`** (Dark SOS) + **Pearl Grey `#F4F6F9` / White `#FFFFFF`** (Admin Canvas) | मोबाइल ऐप्स व एडमिन डैशबोर्ड दोनों में 100% एकसमान ब्रांडिंग टोकन लॉक होंगे। |

---

## User Review Required

> [!WARNING]
> **कृपया 1 फ़ाइनल निर्णय कन्फ़र्म करें (`Option B` कमेंट बनाम नया Tech Stack Blueprint):**
> - आपने पिछले प्लान पर **`"Option B"` (100% Pure Flutter)** कमेंट किया था।
> - **उसी के साथ** आपने [margly_tech_stack_multi_app_architecture.md](file:///d:/Margly/margly/margly_tech_stack_multi_app_architecture.md) जोड़ा और कहा *"टेक स्टैक का MVP है, उसके अकॉर्डिंग इम्प्लीमेंटेशन प्लान में चेंजेस करो"* — जिसमें **`apps/margly_web` के लिए Next.js + TypeScript + Tailwind CSS + shadcn/ui + TanStack Table + Recharts + `@vis.gl/react-google-maps`** साफ़ तौर पर चुना गया है!
>
> इस v2 प्लान को मैंने आपके **नए Tech Stack MVP (`Next.js` for `margly_web` + `Flutter` for `margly_driver` & `margly_partner`)** के अनुसार अपडेट किया है — साथ ही नीचे दोनों विकल्पों का अंतर साफ़ लिखा है ताकि आप 1 लाइन में फ़ाइनल लॉक कर सकें:
>
> | Aspect | Tech Stack Blueprint (`Next.js` Web) *(Recommended & Current Plan)* | Pure Flutter (`Option B` Alternative) |
> | :--- | :--- | :--- |
> | **Mobile Apps (`margly_driver`, `margly_partner`)** | **Flutter (Dart)** — Best 60fps on ₹8k–₹15k Android phones | **Flutter (Dart)** |
> | **Public Website (`margly.in`)** | **Next.js** — फास्ट लोड & Strong Google SEO | Flutter Web — भारी (~2–4 MB JS/WASM) व कमज़ोर SEO |
> | **Admin Command Center (11 Modules)** | **shadcn/ui + TanStack Table + Recharts + `@vis.gl/react-google-maps`** — Vercel/Stripe/Linear जैसा हाई-डेंसिटी UI & `Cmd+K` | Flutter Web (`data_table_2` / `fl_chart`) — सिंगल Dart भाषा, पर `Cmd+K` / बड़े CSV टेबल्स / ब्राउज़र सेलेक्ट-कॉपी कम सहज |
> | **Web Driver SOS (`sos.margly.in`)** | `apps/margly_driver` का **Flutter Web build** शामिल रहेगा! | `apps/margly_driver` Flutter Web |

> [!IMPORTANT]
> **Monorepo Naming Aligned to Tech Stack Blueprint:**
> अब प्रोजेक्ट नामकरण [margly_tech_stack_multi_app_architecture.md](file:///d:/Margly/margly/margly_tech_stack_multi_app_architecture.md) के अनुसार 100% मैच करेगा:
> - `apps/margly_driver` *(पहले `margly_user` था)*
> - `apps/margly_partner` *(पहले `margly_mechanic` था)*
> - `apps/margly_web` *(Next.js — Admin Panel + Fleet B2B Portal + Public Site)*
> - `packages/margly_core` *(Shared Dart package)*
> - `supabase/` *(Migrations + Edge Functions)*

> [!CAUTION]
> **External Accounts & Keys (Required Only From Phase 6):**
> Phases 0–5 **Mock/Dev Mode + Supabase Free Tier** पर ₹0 खर्च में बनेंगे और टेस्ट होंगे। लाइव लॉन्च से पहले चाहिए होंगे:
> 1. **Supabase** प्रोजेक्ट (PostgreSQL + PostGIS)
> 2. **Firebase** प्रोजेक्ट (FCM High-Priority Siren Push)
> 3. **Google Maps Platform** Key (Maps SDK, Distance Matrix, Web Maps JS API) — *turn-by-turn navigation के लिए मुफ़्त Google Maps intent से ~90% बिल बचेगा*
> 4. **MSG91** (DLT-registered India SMS OTP — ~₹0.15–₹0.25/SMS)
> 5. **Razorpay** (Checkout + Subscriptions + **Razorpay Route** auto-split mechanic payouts + Webhooks)
> 6. **Sentry** (Mobile + Web real-time crash monitoring)

---

## Open Questions

> [!IMPORTANT]
> Phase 0 शुरू करने से पहले कृपया ये **3 छोटी चीज़ें** फ़ाइनल कर दें:
> 1. **`apps/margly_web` के लिए फ़ाइनल लॉक:** नया Tech Stack Blueprint (`Next.js + shadcn/ui + TanStack Table`) लॉक करें **(Recommended)**, या `Option B` (`100% Pure Flutter` वेब सहित)?
> 2. **पायलट कॉरिडोर & भाषा:** पहला लॉन्च किस हाइवे/राज्य पर होगा (जैसे NH-48 दिल्ली–जयपुर) और भाषाएँ अभी केवल **हिंदी + अंग्रेज़ी (`hi`/`en`)** रखें?
> 3. **Razorpay Route (Auto-Split Payouts):** v1 पायलट में **Manual `Mark as Settled` + Ledger** रखें और Razorpay Route को ऑनबोर्डिंग पूरा होने के बाद चालू करें *(Recommended — KYC अनुमोदन में समय लगता है)*, या पहले दिन से Route API तार दें?

---

## System Architecture (v2 — Aligned With Tech Stack Blueprint)

```mermaid
flowchart TD
    subgraph Mobile["Flutter Monorepo (Melos / Dart 3.14 Workspace)"]
        D["apps/margly_driver (Margly)\nAndroid + iOS + Web SOS"]
        P["apps/margly_partner (Margly Partner)\nAndroid + iOS (BG GPS + Siren)"]
        C["packages/margly_core (Shared Dart)\nModels, Theme, l10n, Pricing, Repo"]
        D --> C
        P --> C
    end

    subgraph Web["Web Platform (apps/margly_web)"]
        PUB["Public Site (margly.in)\nSEO + /track/token"]
        FLT["Fleet B2B Portal (/fleet)\nTrucks, Remote Quote, GST"]
        ADM["Enterprise Admin (/admin/*)\n11 Modules, War Room, RBAC"]
    end

    subgraph Backend["Supabase Platform"]
        PG[("PostgreSQL + PostGIS\nGIST, RLS, Atomic RPCs, Audit Logs")]
        RT["Supabase Realtime\nLive Job & GPS Sync"]
        ST["Supabase Storage\nCompressed Media + Private KYC"]
        EF["Edge Functions (Deno/TS)\nWave Dispatch, Pricing, Webhooks"]
    end

    subgraph Cloud["Third-Party Services"]
        FCM["FCM Siren Push\nAndroid Full-Screen Intent"]
        GM["Google Maps Platform\nMobile SDK + @vis.gl/react-google-maps"]
        MSG["MSG91 Phone OTP\nIndia DLT Compliant"]
        RZ["Razorpay\nCheckout + Subscriptions + Route"]
        SN["Sentry\nCrash & Perf Monitoring"]
    end

    C --> PG
    C --> RT
    C --> ST
    PUB --> PG
    FLT --> PG
    ADM --> PG
    ADM --> RT
    EF --> PG
    EF --> FCM
    EF --> RZ
    FCM --> P
    D -.->|"Free Maps Intent / Call"| GM
    P -.->|"Free Navigation Intent"| GM
    ADM --> GM
    MSG --> PG
    D -.-> SN
    P -.-> SN
    ADM -.-> SN
```

### Complete Tech Stack Table

| Layer | Chosen Technology | Key Role in Margly |
| :--- | :--- | :--- |
| **Driver App (`Margly`)** | **Flutter `3.50.1` (Dart `3.14`)** + Riverpod + GoRouter | बजट Android (₹8k–₹15k) पर 60fps; हल्का APK; कम नेटवर्क में भी भरोसेमंद। |
| **Mechanic App (`Margly Partner`)** | **Flutter** + `geolocator` + `flutter_background_service` + `flutter_local_notifications` | बैकग्राउंड लोकेशन + लॉक-स्क्रीन पर फुल-स्क्रीन कस्टम सायरन अलर्ट। |
| **Shared Mobile Core** | **`packages/margly_core`** (Melos / Dart Pub Workspace) | Models, Auth, Supabase Client, Theme (`#0A2463` / `#FF5722`), `hi`/`en` l10n (~40% dev speed boost)। |
| **Web (Admin, Fleet, Marketing)** | **Next.js (App Router) + TypeScript + Tailwind CSS** | Fast SEO website + Stripe/Uber-grade Operations Command Center। *(Alternate: Pure Flutter Web if Option B locked.)* |
| **Admin UI Kit** | **shadcn/ui + TanStack Table + Recharts/Tremor** | हाई-डेंसिटी फ़िल्टरेबल टेबल्स, `Cmd+K` कमांड पैलेट, KPI & Revenue चार्ट्स। |
| **Web Live Map** | **Google Maps JS API (`@vis.gl/react-google-maps`)** | `/admin/live-map` वार-रूम में pulsing red/blue/orange/green पिन और Side Drawer। |
| **Backend & Realtime** | **Supabase (PostgreSQL + PostGIS + Realtime + Storage + Edge Functions)** | `15km → 35km → 60km` रेडियस सर्च, atomic job-accept lock, मिलीसेकंड GPS सिंक। |
| **Push / Siren** | **Firebase Cloud Messaging (FCM)** | Android `fullScreenIntent` + custom `sos_siren.mp3` चैनल। |
| **OTP Auth** | **Supabase Phone Auth + MSG91** (Twilio fallback / Dev mock OTP) | भारतीय नंबरों पर 99%+ तेज़ व सस्ता OTP (~₹0.15–₹0.25/SMS)। |
| **Payments & Payouts** | **Razorpay** (Checkout + Subscriptions + **Route** + Webhooks) | UPI/QR, Pro/Fleet सब्सक्रिप्शन, और कमीशन काटकर मैकेनिक पेआउट। |
| **Monitoring** | **Sentry** (Flutter + Next.js) | हाइवे पर लो-नेटवर्क क्रैश, GPS टाइमआउट और API एरर ट्रैकिंग। |

---

## Core Job Lifecycle & Smart Radius Dispatch

```mermaid
sequenceDiagram
    actor Driver as Driver (margly_driver)
    participant DB as Supabase (PostGIS + Edge Fn)
    participant Mech as Mechanic (margly_partner)
    actor Admin as Admin War Room (/admin/live-map)
    actor Owner as Fleet Owner (/fleet)

    Driver->>DB: create_job (GPS, landmark, NH direction, truck, issue, priority)
    Note over DB: Job created < 2s; media uploads async
    DB->>DB: Wave 1 (0-90s): 0-15 km online + KYC-verified + fresh heartbeat
    DB->>Mech: FCM High-Priority Siren Push
    opt No accept in 90s
        DB->>DB: Wave 2 (90-180s): Expand 15-35 km
    end
    opt No accept in 180s
        DB->>DB: Wave 3 (180s+): Expand 35-60 km + Blink Admin SOS Bell
        Admin-->>DB: Optional: Manual Override / force_assign_job(mechanic_id, reason)
    end
    Mech->>DB: accept_job(job_id) [Atomic Row Lock FOR UPDATE]
    DB-->>Driver: Card: Name, Photo, Shop, Call/WA, Distance, ETA, Rating, Fees
    DB-->>Owner: Live update on /fleet + Shareable /track/[token]
    Mech->>Mech: Free Google Maps Turn-by-Turn Intent
    Driver->>Mech: Share 4-digit Start OTP on arrival
    Mech->>DB: verify_start_otp(job_id, otp)
    Mech->>DB: submit_quote(parts_items [0% comm], labour_items [10%/5% comm])
    alt Approved by Driver OR Fleet Owner
        Driver->>DB: approve_quote(quote_id)
        Mech->>DB: Repair completes -> verify_end_otp(job_id, end_otp)
        Driver->>DB: Pay UPI (Razorpay) / Cash -> GST Invoice PDF + Rating
    else Quote Rejected / Dispute Raised
        Admin->>DB: /admin/support -> Adjust bill / Partial refund + Audit Log
    end
```

### Real-World Highway & Security Safeguards
- **Double-Accept Lock:** Postgres `accept_job()` में `FOR UPDATE` लॉक — 2 मैकेनिक एकसाथ दबाएँ तो सिर्फ़ 1 जीतेगा।
- **Stale Heartbeat Filter:** `last_seen_at > now() - interval '10 minutes'` से ऑफ़लाइन/डेड फ़ोन फ़िल्टर।
- **Expressway Opposite Lane:** `highway_direction` (e.g., *"Jaipur → Delhi side"*, *"After Toll Plaza"*) ताकि 12 km U-turn की गलती न हो।
- **Low-2G Resilience:** जॉब पहले टेक्स्ट+GPS से बनेगी, वॉइस नोट/फ़ोटो (`<200 KB` कम्प्रेस्ड) बैकग्राउंड में अपलोड होंगे; `tel:`, WhatsApp लोकेशन लिंक, और **NHAI `1033`** हेल्पलाइन हमेशा मौजूद।
- **OTP Privacy:** मैकेनिक `jobs` से `start_otp`/`end_otp` नहीं पढ़ पाएगा (RLS कॉलम सुरक्षा) — केवल RPC में डालकर वेरिफ़ाई करेगा।
- **Anti-Fraud & Panic:** ड्राइवर बार-बार फ़ेक कैंसल करे तो `flagged`/`blocked`; ड्राइवर के **Panic Button** या `searching > 3 min` पर Admin Top Bar की **SOS Bell** रेड ब्लिंक करेगी।
- **Cash vs Online Ledger:** कैश जॉब पर कमीशन मैकेनिक के `commission_due` (Negative Balance) में जुड़ेगा; ऑनलाइन UPI जॉब पर प्लेटफ़ॉर्म कमीशन काटकर `Pending Payout` → `Mark as Settled / Razorpay Route`।

---

## Upgraded Database Schema (Supports Both Blueprints + All 11 Admin Modules)

```mermaid
erDiagram
    USERS ||--o| MECHANICS : "partner profile"
    USERS ||--o| ADMIN_PROFILES : "RBAC role"
    USERS ||--o{ VEHICLES : "owns"
    USERS ||--o{ FLEET_ACCOUNTS : "manages"
    FLEET_ACCOUNTS ||--o{ VEHICLES : "covers"
    USERS ||--o{ JOBS : "requests"
    MECHANICS ||--o{ JOBS : "fulfills"
    JOBS ||--o{ JOB_DISPATCHES : "waves 1-3"
    JOBS ||--o{ JOB_EVENTS : "audit timeline"
    JOBS ||--o{ QUOTES : "itemized quote"
    JOBS ||--o| PAYMENTS : "paid via"
    JOBS ||--o{ DISPUTES : "support disputes"
    JOBS ||--o{ REVIEWS : "mutual rating"
    MECHANICS ||--o{ MECHANIC_LOCATIONS : "live GPS"
    MECHANICS ||--o{ MECHANIC_DOCUMENTS : "private KYC"
    MECHANICS ||--o{ COMMISSION_LEDGER : "cash dues"
    MECHANICS ||--o{ MECHANIC_PAYOUTS : "UPI/Route payouts"
    ADMIN_PROFILES ||--o{ ADMIN_AUDIT_LOGS : "immutable log"
```

### Key Tables & Admin RPCs
- **Core:** `users` (`trust_status`: `active|flagged|blocked`, `cancel_count`), `mechanics`, `mechanic_documents` (private bucket), `mechanic_locations`, `fleet_accounts`, `vehicles`, `jobs` (`tracking_token`, `is_panic`, `highway_direction`, `start_otp`, `end_otp`), `job_dispatches`, `job_events`, `quotes`, `quote_items` (`item_type`: `parts|labour`), `payments`, `subscriptions`, `reviews`, `app_config`.
- **New for Enterprise Admin Blueprint:**
  - `admin_profiles` (`role`: `'super_admin' | 'ops_dispatcher' | 'kyc_officer' | 'finance_manager'`, `is_active`).
  - `admin_audit_logs` (**immutable** — `INSERT` only, NO `UPDATE`/`DELETE` RLS policy!).
  - `disputes` (`job_id`, `raised_by`, `reason`, `status`, `resolution_note`, `adjustment_amount`, `resolved_by`).
  - `mechanic_payouts` (`mechanic_id`, `amount`, `razorpay_payout_id`, `status`: `pending|processing|settled|failed`, `settled_by`).
  - `commission_ledger` (tracks cash job negative balances & online fee credits).
- **Critical Server RPCs:**
  - `find_nearby_mechanics(p_lat, p_lng, p_min_km, p_max_km, p_issue, p_limit)`
  - `create_job(...)`, `accept_job(p_job_id)`, `verify_start_otp(p_job_id, p_otp)`, `verify_end_otp(p_job_id, p_otp)`
  - `submit_quote(p_job_id, p_items_json)`, `approve_quote(p_quote_id)`, `reject_quote(p_quote_id)`
  - `get_public_tracking(p_token)` *(no login required, strictly masked fields)*
  - `admin_global_search(p_query)` *(powers `Cmd+K` across Job ID, Truck No., Mechanic Phone, Fleet Name)*
  - `admin_get_overview_kpis(p_range)` *(Today / 7D / 30D + hourly demand/supply + 4-pillar revenue split)*
  - `admin_force_assign_job(p_job_id, p_mechanic_id, p_reason)` *(RBAC: `super_admin` | `ops_dispatcher` + audit log)*
  - `admin_review_kyc(p_mechanic_id, p_decision, p_reason)` *(RBAC: `super_admin` | `kyc_officer` + audit log)*
  - `admin_resolve_dispute(p_dispute_id, p_adjustment, p_note)` & `admin_settle_payout(...)` *(audit logged)*
  - `admin_update_app_config(p_key, p_value)` *(RBAC: `super_admin` only + audit log)*

---

## Enterprise Admin Dashboard Spec (`apps/margly_web` — All 11 Modules)

> **Design Philosophy:** Inspired by **Uber Command Center, Porter Ops, and Stripe Dashboard**.
> **Palette:** Pearl Grey Canvas (`#F4F6F9`), Pure White Cards (`#FFFFFF`), Royal Blue Primary (`#0A2463`), Highway Orange Alerts (`#FF5722`), Emerald Success (`#10B981`).

- **Global Shell (Every `/admin/*` Page):**
  - Left Collapsible Sidebar (5 स्पष्ट सेक्शन्स)
  - Universal Search **`Cmd+K` / `Ctrl+K`** (Job ID, Truck No., Mechanic Phone, Fleet Name)
  - Live Status Pill (`🟢 System Online | X Active Mechanics | Y Live Breakdowns`)
  - Blinking Red **SOS Notification Bell** (searching `> 3 mins` या Panic button)
  - Admin Profile + RBAC Role Badge

| Section | Route | Module & Key Capabilities |
| :--- | :--- | :--- |
| **A. Operations** | `/admin/dashboard` | **Executive Overview:** Today/7D/30D KPI cards (Active Breakdowns, Avg Dispatch `<3 min`, Avg ETA `<25 min`, Completion `%`, GMV & Net Revenue), Hourly Demand vs Supply Line Chart, 4-Pillar Revenue Donut Chart, Action Required Queue. |
| **A. Operations** | `/admin/live-map` | **War Room Live Dispatch:** Full-screen `@vis.gl/react-google-maps` (🔴 pulsing `searching`, 🔵 moving `en-route`, 🟠 wrench `in-progress`, 🟢 green online & free), Side Drawer with Driver/Truck, Voice Note Player, Photos, और **Force Assign**. |
| **A. Operations** | `/admin/jobs` | **Jobs Ledger:** Advanced TanStack Table filters (Status, Priority, Highway/City, Date, Payment), Job Detail Drawer with exact timestamp Audit Timeline, Quote Copy, **Download GST Invoice (PDF)**. |
| **B. Network** | `/admin/mechanics` | **Mechanic Partners:** Tabs (`All \| Online Now \| Pending KYC \| Suspended`), **Split-Screen KYC Workspace** (Aadhaar, Garage Photo, Specializations, Base Fee vs Approve/Reject with mandatory reason), Scorecard (Acceptance %, Cancellation %, ★, Earnings, Free/Pro), Quick Controls. |
| **B. Network** | `/admin/drivers` | **Drivers & Owners:** Breakdown history, avg rating, **Anti-Fraud Flag (`Flagged` / `Blocked`)**. |
| **C. B2B & Growth** | `/admin/fleets` | **Fleet B2B Accounts:** Directory, **Bulk CSV Truck Upload**, `₹0 Emergency Surge` toggle, Monthly Consolidated GST Invoice. |
| **C. B2B & Growth** | `/admin/subscriptions` | **Subscriptions & Plans:** Active Mechanic Pro (`₹399/mo`), expiring-soon list, WhatsApp/SMS renewal trigger, trial extension. |
| **D. Finance** | `/admin/finance` | **Revenue & Settlements:** 4-Pillar Revenue Tracker, UPI/Online Pending Payouts (`Mark as Settled` / **Razorpay Route** trigger), Cash Negative-Balance Commission Ledger, 1-click CSV/Excel & GST Report export. |
| **E. Platform** | `/admin/pricing-engine` | **Dynamic Pricing & Dispatch Rules:** Live editor — Commission (`10%` Free / `5%` Pro / `0%` Parts), Emergency/Night Surge (`₹299`, `22:00–06:00`), Wave Radius (`15 km / 90s → 35 km / 90s → 60 km`). |
| **E. Platform** | `/admin/support` | **Disputes & SOS Support:** Quote disputes viewer, chat/quotes comparison, partial refund / bill adjustment. |
| **E. Platform** | `/admin/settings` | **Team, RBAC & Audit Logs:** `Super Admin` / `Ops Dispatcher` / `KYC Officer` / `Finance Manager` matrix + immutable audit log table. |

### RBAC Permission Matrix

| Module | `super_admin` | `ops_dispatcher` | `kyc_officer` | `finance_manager` |
| :--- | :---: | :---: | :---: | :---: |
| Overview KPIs | ✅ Full | Ops only | KYC counts | Finance only |
| Live Map & Force Assign | ✅ | ✅ | ❌ | ❌ |
| Jobs Ledger & Timeline | ✅ | ✅ | Read-only | Read + Invoice |
| Mechanic KYC Approve/Reject | ✅ | ❌ | ✅ | ❌ |
| Drivers & Anti-Fraud Flag | ✅ | ✅ | ❌ | ❌ |
| Fleet B2B & Subscriptions | ✅ | Read-only | ❌ | ✅ Billing |
| Finance, Payouts & GST | ✅ | ❌ | ❌ | ✅ |
| Pricing Engine | ✅ | ❌ | ❌ | ❌ |
| Disputes & Refunds | ✅ | Support notes | ❌ | Refund adjust |
| Team RBAC & Audit Logs | ✅ | ❌ | ❌ | ❌ |

---

## Proposed Monorepo Structure (`margly-platform` inside `d:\Margly\margly`)

```text
d:\Margly\margly\
├── pubspec.yaml                        # Dart 3.14 Pub Workspace + Melos config
├── melos.yaml                          # Monorepo scripts (analyze, test, build)
├── .env.example                        # Supabase, Maps, FCM, MSG91, Razorpay, Sentry keys
├── docs/                               # Existing blueprint docs & original master logos
├── assets_brand/                       # Watermark-cleaned PNG/WebP, emblem, white lockup, launcher icons
├── packages/
│   └── margly_core/                    # Shared Dart: models, theme, hi/en l10n, repo, pricing, widgets
├── apps/
│   ├── margly_driver/                  # Flutter App #1: Margly (Android + iOS + Web SOS)
│   ├── margly_partner/                 # Flutter App #2: Margly Partner (Android + iOS)
│   └── margly_web/                     # Next.js (App Router + Tailwind + shadcn/ui): Site + Fleet + Admin + /track
└── supabase/
    ├── config.toml
    ├── migrations/
    │   ├── 001_init_schema.sql         # PostGIS, core + admin/dispute/payout/audit tables
    │   ├── 002_rls_policies.sql        # Role + RBAC RLS + immutable audit + private KYC storage
    │   ├── 003_rpcs_and_triggers.sql   # Geo search, atomic accept, OTP, quote math, admin RPCs
    │   └── 004_seed_demo.sql           # NH-48 demo mechanics, jobs, disputes, fleet & admin user
    └── functions/
        ├── dispatch-worker/            # Wave 1->2->3 radius escalation & SOS bell alert
        ├── send-sos-push/              # FCM high-priority siren data push
        ├── razorpay-webhook/           # Checkout + Subscriptions + Route payout webhooks
        └── generate-invoice/           # GST invoice summary & PDF
```

---

## Phase-Wise Implementation Roadmap

### Phase 0: Monorepo Foundation & Brand Asset Pipeline
- Setup Dart Pub Workspace (`pubspec.yaml` + `melos.yaml`), `.env.example`, `.gitignore`, and move original docs/logos cleanly into `docs/`.
- Run image pipeline script on [logo_Transparent.png](file:///d:/Margly/margly/logo_Transparent.png) to remove the `(1904,1904)–(1950,1950)` watermark and export `<60 KB` WebP/PNG logo, emblem-only icon, dark-bg white lockup, and distinct launcher icons for **`Margly`** vs **`Margly Partner`**.
- **Exit Gate:** Clean workspace, watermark-free assets ready.

### Phase 1: Supabase Backend (PostGIS, RBAC RLS, RPCs & Edge Functions)
- Build migrations `001`–`004` covering core marketplace tables **plus** `admin_profiles`, `admin_audit_logs` (immutable), `disputes`, `mechanic_payouts`, `commission_ledger`, and `app_config`.
- Implement all core + admin RPCs (`find_nearby_mechanics`, `accept_job` atomic lock, `verify_start_otp`/`verify_end_otp`, `submit_quote`/`approve_quote`, `get_public_tracking`, `admin_global_search`, `admin_get_overview_kpis`, `admin_force_assign_job`, `admin_review_kyc`, `admin_resolve_dispute`, `admin_settle_payout`, `admin_update_app_config`).
- Build Edge Functions: `dispatch-worker`, `send-sos-push`, `razorpay-webhook`, `generate-invoice`.
- **Exit Gate:** SQL tests prove atomic `accept_job` (no double-accept), zero OTP leakage, and strict 4-role Admin RBAC isolation.

### Phase 2: Shared Core Package (`packages/margly_core`)
- Unified Brand Theme (`#0A2463` Royal Blue / `#0D2864` Logo Navy, `#0F172A` Midnight Slate, `#FF5722` Highway Orange, `#10B981` Emerald, `#F8FAFC` Mobile Surface, `Plus Jakarta Sans` + `Noto Sans Devanagari`).
- Complete Hindi (`hi`) + English (`en`) localization bundle & Riverpod switcher.
- Typed models, `PricingConfig`, `MarglyRepository` (`Supabase` + `Mock` mode for ₹0 UI dev), `MediaCompressService`, `ExternalLauncher` (`tel:`, `wa.me`, Google Maps Intent, `1033` NHAI Helpline), and reusable high-contrast widgets.
- **Exit Gate:** `dart analyze` & `dart test` pass (IST night surge, `0%` parts / `10%` free / `5%` pro commission, fleet `₹0` override).

### Phase 3: Driver App (`apps/margly_driver` — Android, iOS & Flutter Web SOS)
- **8 Screens:** Splash & Language Picker → Phone OTP Auth → SOS Home (Live GPS, Landmark, NH Direction, Truck Type, Issue Chips, Voice Note, Compressed Photo, Standard/Emergency Toggle + **Panic Button**) → Wave Dispatch Searching (`15→35→60 km`, Cancel, `1033`) → **Mechanic Accepted** (Live Map, ETA, Verified Badge, `4.7 ★`, Call/WhatsApp, Transparent Fee Breakdown, Share `/track/[token]`) → Start OTP / Itemized Quote Approve / End OTP → Payment (UPI/Razorpay/Cash) + Invoice + Rating → My Trucks, History & Support.
- Sentry integration & responsive Flutter Web shell (`sos.margly.in`).
- **Exit Gate:** Full end-to-end flow runs on Android + Chrome Web in both Mock and Supabase modes.

### Phase 4: Mechanic Partner App (`apps/margly_partner` — Android & iOS)
- **8 Screens:** Splash/Lang/OTP → Onboarding & Private KYC Upload → KYC Pending/Rejected Gate → Online/Offline Home (60s Heartbeat GPS, Today's Earnings, `commission_due`, Battery Optimization prompt) → **Full-Screen Loud SOS Alert** (dark urgent theme, custom siren, 45s timer, truck/issue/voice/photo, payout preview, ACCEPT/DECLINE) → Active Job Stepper (Google Maps Intent → Start OTP → Itemized Quote Builder with live net earnings → End OTP → Collect & Commission Summary) → Earnings/Ledger/Payout History → Pro Subscription (`₹399/mo`).
- Background location service (`flutter_background_service`) + FCM high-priority siren channel (`flutter_local_notifications`).
- **Exit Gate:** 2-device test confirms locked-screen alert, atomic accept sync, OTP verify, and commission math.

### Phase 5: Web Platform (`apps/margly_web` — Next.js + shadcn/ui + TanStack Table)
- **Phase 5A — Public Marketing Website & Tracker:** `/`, `/hi`, `/mechanics`, `/fleets`, `/safety`, legal pages (Privacy/Terms/Refund), and login-free **`/track/[token]`** live tracker.
- **Phase 5B — Fleet B2B Portal (`/fleet`):** Multi-truck directory, CSV Bulk Upload, live breakdown board, remote quote approval, GST invoices, `₹199/truck/mo` plan management.
- **Phase 5C — Enterprise Admin Command Center (`/admin/*`):** Global shell (`Cmd+K`, Live Status Pill, Blinking SOS Bell, Collapsible 5-Section Sidebar, Role Badge) + **ALL 11 modules** (`dashboard`, `live-map`, `jobs`, `mechanics` split-screen KYC, `drivers` anti-fraud, `fleets`, `subscriptions`, `finance` payouts/ledger/GST export, `pricing-engine`, `support` disputes, `settings` RBAC & immutable audit logs).
- Designed with crisp, high-craft **Hallmark / Unslop** visual discipline (`#F4F6F9` Pearl Grey canvas, `#FFFFFF` cards, `#0A2463` Royal Blue, `#FF5722` Highway Orange alerts, `#10B981` Emerald).
- **Exit Gate:** `npm run lint`, `tsc --noEmit`, and `npm run build` pass cleanly; RBAC hides unauthorized routes and blocks backend queries.

### Phase 6: External Cloud Integrations & Security Hardening
- Firebase FCM siren channel (`WAKE_LOCK`, `USE_FULL_SCREEN_INTENT`), MSG91 DLT OTP hook, Google Maps API key restrictions (SHA-1/Bundle ID/HTTP referrer + daily quota alerts), Razorpay Checkout + Subscriptions + Route + HMAC webhook verification, Sentry DSN wiring.

### Phase 7: Automated Testing, Field QA & Performance Audit
- Dart unit/widget tests, SQL RLS/RBAC/concurrency tests, Next.js build + typecheck + E2E smoke tests.
- Manual 2-device highway simulation: locked-screen siren, slow 3G throttling, GPS-off landmark fallback, sunlight contrast (`>=48dp`), Hindi/English overflow check, APK size check (`margly_driver` target lightweight!).

### Phase 8: Pilot Launch & Deployment
- Supabase prod migrations + daily backups, Vercel deploy (`margly.in` + `/admin` + `/fleet`), Flutter Web deploy (`sos.margly.in`), Play Store dual listings (`in.margly.driver` & `in.margly.partner`), TestFlight (optional macOS CI), NH pilot corridor onboarding (**15–20 verified mechanics before ads**).

---

## Verification Plan

### Automated Commands
```powershell
# Monorepo Dart / Flutter checks
melos run analyze
melos run test
# (Or direct Dart Workspace commands)
dart analyze packages/margly_core apps/margly_driver apps/margly_partner
dart test packages/margly_core
flutter test apps/margly_driver
flutter test apps/margly_partner
flutter build web --release --base-href=/ # inside apps/margly_driver

# Next.js Admin + Fleet + Marketing Web
npm run lint         # inside apps/margly_web
npx tsc --noEmit     # inside apps/margly_web
npm run build        # inside apps/margly_web
```

### Manual Verification Gates
1. **End-to-End 3-Screen Demo:** Driver SOS (`margly_driver`) → Mechanic Siren Accept (`margly_partner`) → Live War Room pin moves (`/admin/live-map`) → Start OTP → Itemized Quote → Driver/Fleet Approve → End OTP → UPI/Cash Payment → Commission & GST Invoice visible on `/admin/finance` & `/admin/jobs`.
2. **War Room Override Test:** Hold job unaccepted `> 3 mins` → verify blinking red SOS Bell in Admin top bar → Force Assign from Side Drawer → verify immutable entry in `/admin/settings` Audit Logs.
3. **RBAC Isolation Test:** Log in as `ops_dispatcher`, `kyc_officer`, and `finance_manager` → confirm each can access **only** their allowed modules and API calls.
4. **Concurrency Test:** Two mechanics tap Accept simultaneously → only 1 succeeds; the second gets a clean `already_taken` toast.

---

## MVP Exclusions (Deferred to v2)
- Spare-parts e-commerce marketplace
- AI fault/sound diagnosis
- In-app turn-by-turn navigation SDK (free Google Maps Intent handles v1 perfectly)
- Complex multi-currency / global regions beyond pilot scope
