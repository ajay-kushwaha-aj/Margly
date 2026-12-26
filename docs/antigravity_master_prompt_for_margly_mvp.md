# Antigravity IDE — Master Prompt (Margly MVP)

तुम एक Senior Full-Stack & Mobile Architect हो। तुम्हें `TRUCK_SOS_MVP.md` में दिए गए Blueprint के अनुसार **Margly** नाम का On-Demand Highway Truck Mechanic Marketplace MVP बनाना है।

## Brand & Design Guidelines
- **App Name:** Margly
- **Tagline:** "Highway Breakdowns, Fixed Fast." / "हर मार्ग का भरोसेमंद मैकेनिक।"
- **Color Palette:** Primary Highway Orange (`#FF5722`), Dark Midnight Slate (`#0F172A`), Verified Emerald (`#10B981`), Clean White (`#F8FAFC`).
- **Typography:** Plus Jakarta Sans / Inter (English) + Noto Sans Devanagari (Hindi).

## Objective
एक production-ready, clean, scalable MVP तैयार करो जिसमें:
1. **Flutter Mobile App (`margly_app`)** — Role-based: `driver` और `mechanic` एक ही codebase में।
2. **Next.js Web Dashboard (`margly_web`)** — App Router + Tailwind CSS (`fleet_owner` और `admin` के लिए)।
3. **Supabase Backend (`supabase`)** — PostgreSQL + PostGIS schema, RLS policies, और nearest-mechanic radius search RPC function।

## Strict Engineering Instructions
1. **Step-by-Step Build:** पहले database schema + RLS + PostGIS RPC बनाओ, फिर Flutter folder structure और core screens, उसके बाद Next.js dashboard। हर step के बाद code clean और runnable रखो।
2. **Core Driver Flow (`driver`):**
   - Auto-GPS location pin + manual landmark/highway milestone।
   - Truck type selector, Issue category chips, Voice Note recorder, Photo uploader।
   - `Standard` vs `Emergency / Night SOS` toggle (dynamic ₹299 emergency surge preview; Fleet Plan पर ₹0)।
   - **Mechanic Accepted Screen:** जैसे ही मैकेनिक जॉब accept करे, स्क्रीन पर तुरंत दिखे:
     - Mechanic Name, Shop Name, Verified Badge, Photo
     - Mobile Number (Direct Call + WhatsApp buttons)
     - Distance (`km`) और Live ETA (`minutes`) + Live Map
     - Verified Rating (`★`) और completed jobs count
     - Transparent Cost Breakdown (Base Inspection Charge + Emergency Charge)
   - Start OTP & End OTP display, Parts+Labour Quote approval button, और 1–5 star rating screen।
3. **Core Mechanic Flow (`mechanic`):**
   - Online / Offline switch + live location updater।
   - Incoming SOS job modal/screen with issue details, distance, truck type, और Accept/Reject buttons।
   - Start OTP verification → Submit Parts+Labour Quote → End OTP verification → Commission deduction summary।
   - Subscription screen (`free` 10% commission vs `pro` ₹399/mo with 5% commission & priority badge)।
4. **Localization & UX:**
   - पूरे ऐप में **Hindi (`hi`) और English (`en`)** toggle शामिल करो।
   - Large buttons, high-contrast colors, और low-network friendly image compression।
5. **Monetization Logic:**
   - Booking Commission (`10%` free / `5%` pro on labour + inspection only)
   - Emergency/Night Charge (`₹299` default, ₹0 for active `fleet_owner` plans)
   - Mechanic Subscription (`₹399/month`)
   - Fleet Monthly Plan (`₹199/truck/month`)
   - Pricing constants को एक single config file में रखो ताकि बाद में आसानी से बदला जा सके।
6. **Code Quality:**
   - कोई placeholder TODOs मत छोड़ो जहां mock/working state देना संभव हो।
   - `.env.example` फ़ाइल दो जिसमें Supabase, Google Maps, Firebase (FCM), और Razorpay keys के नाम हों।

अब **Phase 1** से शुरू करो: पूरा प्रोजेक्ट folder structure दिखाओ, और `supabase/migrations/001_init.sql` बनाओ जिसमें PostGIS tables, RLS policies, और `find_nearby_mechanics(lat, lng, radius_km)` RPC function शामिल हो।