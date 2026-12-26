# Margly — On-Demand Highway Truck Mechanic Marketplace (MVP Blueprint)

> **Tagline:** "Highway Breakdowns, Fixed Fast." / "हर मार्ग का भरोसेमंद मैकेनिक।"

## 1. Product Vision
**Margly** भारत में हाइवे पर होने वाले ट्रक ब्रेकडाउन के लिए **Swiggy/Zomato जैसा ऑन-डिमांड मैकेनिक डिस्पैच प्लेटफ़ॉर्म** है।
- **ड्राइवर / फ़्लीट ओनर** लाइव GPS लोकेशन और प्रॉब्लम (फ़ोटो/वॉइस नोट के साथ) शेयर करता है।
- **नज़दीकी verified मैकेनिक** को तुरंत loud alert/notification जाता है।
- **Accept होते ही** ड्राइवर/ओनर को मैकेनिक का **मोबाइल नंबर, दूरी, लाइव ETA, Verified Rating, Base Inspection Charges, और Emergency Surcharge** दिख जाता है।
- **OTP + In-App Quote Approval** से पारदर्शी बिलिंग और भरोसेमंद रिपेयर सुनिश्चित होता है।

---

## 2. Brand Identity & Design System
- **Brand Name:** Margly (`margly.in`)
- **Primary Color (Action / SOS):** Highway Orange `#FF5722`
- **Secondary Color (Trust / Dark UI):** Midnight Slate `#0F172A`
- **Accent Color (Verified / Success):** Emerald Green `#10B981`
- **Typography:** Inter / Plus Jakarta Sans (English) + Noto Sans Devanagari (Hindi)
- **UX Philosophy:** High-contrast, large touch targets (हाइवे पर धूप और रात दोनों में ड्राइवर के लिए आसान), और 1-tap Hindi/English toggle।

---

## 3. User Roles & Permissions
1. **Driver / Individual Truck Owner** (`driver`)
   - Live GPS pin + highway milestone / problem tag + photo/voice note।
   - Standard vs Emergency/Night SOS toggle।
   - Mechanic accept होते ही Live Tracking, Direct Call, WhatsApp, ETA, Rating, Charges देखें।
   - Start OTP / End OTP शेयर करना और Parts+Labour Quote approve करना।
   - Job complete होने पर payment और 1–5 star rating।
2. **Mechanic / Garage Partner** (`mechanic`)
   - Online / Offline availability toggle।
   - Loud incoming SOS alert (radius-based) with problem summary, truck type, distance, और estimated payout।
   - Accept / Reject।
   - Arrival पर Start OTP verify करना, फिर Inspection के बाद Parts + Labour Quote सबमिट करना।
   - Completion पर End OTP verify करना और डिजिटल इनवॉइस जेनरेट करना।
   - Subscription tier management (`free` vs `pro`)।
3. **Fleet Owner** (`fleet_owner`)
   - Multiple trucks manage करना और Monthly Fleet Plan active करना।
   - अपने ट्रकों के लाइव ब्रेकडाउन और इनवॉइस एक जगह (Web Dashboard) पर देखना।
   - ₹0 Emergency fee और priority dispatch।
4. **Admin** (`admin`)
   - Mechanic KYC verification (Aadhaar / Shop Photo)।
   - Live breakdown map & dispute monitoring।
   - Revenue analytics (Commission, Emergency Surge, Subscriptions, Fleet Plans)।

---

## 4. Core End-to-End Flow
1. **Request Creation:** Driver selects Truck Type → Problem Category → Voice Note/Photo → Auto GPS Location → Standard / Emergency Priority → Submit।
2. **Smart Radius Dispatch:**
   - Phase 1 (0–90s): `0–15 km` online verified mechanics को alert।
   - Phase 2 (90–180s): `15–35 km` तक expand।
   - Phase 3 (180s+): `35–60 km` तक expand।
3. **Mechanic Accept Screen (Instant Transparency):**
   - Name, Shop Name, Photo, Verified Badge।
   - Mobile Number (`tel:` Direct Call + WhatsApp)।
   - Distance (`km`) और Live ETA (`min`) + Live Map Marker।
   - Verified Rating (e.g., `4.7 ★`, Total Jobs)।
   - Transparent Cost Preview: Base Inspection Fee + Emergency Charge (यदि लागू हो)।
4. **On-Site Repair & Billing:**
   - Mechanic reaches location → enters **Start OTP**।
   - Mechanic submits **Parts + Labour Quote** → Driver/Fleet Owner taps **Approve**।
   - Repair complete → Mechanic enters **End OTP** → Payment (UPI / Cash) → Invoice generated → Mutual Rating।

---

## 5. 4-Pillar Monetization Model
| Stream | Paid By | Logic | Pilot Default |
| :--- | :--- | :--- | :--- |
| **1. Booking Commission** | Mechanic | Labour + Inspection bill पर % कट (parts पर 0% ताकि off-platform bypass कम हो) | `10%` |
| **2. Emergency / Night Surge** | Driver / Owner | `10 PM – 6 AM` या Priority SOS पर fixed surge (Fleet Plan पर ₹0) | `₹299` |
| **3. Mechanic Subscription** | Mechanic | `pro` tier: Verified badge, priority dispatch, कम कमीशन (`5%`), ज़्यादा radius | `₹399 / month` |
| **4. Fleet Monthly Plan** | Fleet Owner | Bulk trucks के लिए ₹0 emergency fee, priority support, centralized GST billing | `₹199 / truck / month` |

---

## 6. Tech Stack (Recommended)
- **Mobile App (Driver + Mechanic):** Flutter (single codebase, role-based routing)
- **Web Dashboard (Fleet Owner + Admin):** Next.js (App Router) + Tailwind CSS
- **Backend & Database:** Supabase (PostgreSQL + **PostGIS** for radius geo-queries + Realtime + Storage)
- **Push Alerts / Siren:** Firebase Cloud Messaging (FCM)
- **Maps & Routing:** Google Maps Platform (Maps SDK + Distance Matrix API)
- **Auth:** Phone OTP Auth (Supabase Auth / Firebase Auth)
- **Payments:** Razorpay (UPI, Subscriptions, Webhooks)

---

## 7. Database Schema (Supabase / PostgreSQL + PostGIS)

```sql
-- Enable PostGIS for fast radius search
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  role TEXT CHECK (role IN ('driver', 'fleet_owner', 'mechanic', 'admin')) NOT NULL,
  name TEXT NOT NULL,
  phone TEXT UNIQUE NOT NULL,
  language TEXT DEFAULT 'hi', -- 'hi' | 'en'
  kyc_status TEXT DEFAULT 'pending', -- 'pending' | 'verified' | 'rejected'
  fcm_token TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE mechanics (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  shop_name TEXT NOT NULL,
  location GEOGRAPHY(POINT, 4326) NOT NULL,
  is_online BOOLEAN DEFAULT false,
  specializations TEXT[] DEFAULT '{}',
  base_inspection_fee INT DEFAULT 300,
  rating_avg NUMERIC(3,2) DEFAULT 0.0,
  total_jobs INT DEFAULT 0,
  subscription_tier TEXT DEFAULT 'free', -- 'free' | 'pro'
  subscription_expiry TIMESTAMPTZ
);

CREATE INDEX idx_mechanics_location ON mechanics USING GIST (location);

CREATE TABLE fleet_accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID REFERENCES users(id) ON DELETE CASCADE,
  company_name TEXT NOT NULL,
  plan_tier TEXT DEFAULT 'basic',
  active_trucks_count INT DEFAULT 0,
  valid_till TIMESTAMPTZ
);

CREATE TABLE jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id UUID REFERENCES users(id) NOT NULL,
  fleet_id UUID REFERENCES fleet_accounts(id),
  mechanic_id UUID REFERENCES users(id),
  pickup_location GEOGRAPHY(POINT, 4326) NOT NULL,
  landmark_text TEXT,
  truck_type TEXT NOT NULL,
  issue_category TEXT NOT NULL,
  voice_note_url TEXT,
  photo_urls TEXT[] DEFAULT '{}',
  priority TEXT DEFAULT 'standard', -- 'standard' | 'emergency'
  status TEXT DEFAULT 'searching', -- 'searching' | 'accepted' | 'arrived' | 'quote_approved' | 'completed' | 'cancelled'
  start_otp TEXT,
  end_otp TEXT,
  distance_km NUMERIC(6,2),
  eta_minutes INT,
  inspection_fee INT DEFAULT 0,
  emergency_fee INT DEFAULT 0,
  parts_labour_quote INT DEFAULT 0,
  commission_amount INT DEFAULT 0,
  total_amount INT DEFAULT 0,
  payment_status TEXT DEFAULT 'pending', -- 'pending' | 'paid'
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID REFERENCES jobs(id) ON DELETE CASCADE,
  from_user_id UUID REFERENCES users(id),
  to_user_id UUID REFERENCES users(id),
  rating INT CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);
```

---

## 8. Non-Functional & UX Requirements
- **Hindi + English Toggle** पूरे ऐप में।
- **High-Contrast, Large Touch Targets** (हाइवे पर धूप और रात दोनों में ड्राइवर के लिए आसान)।
- **Low-Bandwidth Resilience:** Images upload से पहले compress हों; GPS fail होने पर manual landmark / WhatsApp fallback।
- **MVP Exclusions (Skip for v1):** Spare-parts e-commerce, AI fault diagnosis, complex wallet/escrow disputes।