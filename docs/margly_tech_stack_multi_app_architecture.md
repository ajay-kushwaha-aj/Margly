# Margly — Tech Stack & Multi-App Architecture

## 1. Separate Apps Strategy (Industry Best Practice)
**Driver App (`Margly`)** और **Mechanic App (`Margly Partner`)** को अलग-अलग रखना बिल्कुल सही और प्रोफेशनल निर्णय है (बिल्कुल Uber/Uber Driver या Swiggy/Swiggy Partner की तरह):
- **Small App Size:** ड्राइवरों के पास अक्सर कम स्टोरेज वाले बजट Android फ़ोन होते हैं; अलग ऐप होने से APK हल्का और तेज़ रहता है।
- **Permissions & Play Store Compliance:** मैकेनिक ऐप को `Background Location` और `Full-Screen Siren Alert` जैसी सख़्त परमिशन्स चाहिए होती हैं, जिनकी ड्राइवर ऐप को ज़रूरत नहीं।
- **Independent Releases:** आप ड्राइवर ऐप को बिना डिस्टर्ब किए मैकेनिक ऐप में नए फ़ीचर्स या बग फ़िक्स पुश कर सकते हैं।

---

## 2. Unbiased Tech Stack Evaluation

### A. Mobile Apps (`Margly` & `Margly Partner`) — **Flutter (Dart)**
*क्या Flutter सिर्फ़ आपके अनुभव की वजह से सही है, या वाकई सबसे बेस्ट है?*
**निष्पक्ष जवाब:** इस प्रोजेक्ट के लिए **Flutter वाकई #1 चॉइस है**, क्योंकि:
1. **Budget Android Performance:** भारत के हाइवे ड्राइवर और मैकेनिक मुख्य रूप से ₹8,000–₹15,000 के Android फ़ोन इस्तेमाल करते हैं। Flutter का Impeller/Skia इंजन इन डिवाइसेज़ पर React Native की तुलना में ज़्यादा स्मूथ (60fps) और क्रैश-फ़्री चलता है।
2. **Monorepo Shared Codebase (Melos):** आप एक ही रिपॉज़िटरी में `packages/margly_core` बनाकर दोनों ऐप्स के बीच **Models, Auth Logic, Supabase Client, और Brand Theme (Royal Blue `#0A2463` + Highway Orange `#FF5722`)** शेयर कर सकते हैं—जिससे डेवलपमेंट टाइम 40% कम हो जाता है।
3. **Offline & Background Services:** Flutter में `geolocator`, `flutter_background_service`, और `flutter_local_notifications` (कस्टम सायरन रिंगटोन के लिए) बेहद परिपक्व हैं।

### B. Web Applications (Admin Panel, Fleet Portal & Landing Page) — **Next.js + TypeScript + Tailwind CSS**
- **UI Component Library:** **shadcn/ui** + **TanStack Table** (टॉप 1% कंपनियों जैसे Vercel, Stripe और Linear जैसा क्लीन, हाई-डेंसिटी डैशबोर्ड बनाने के लिए)।
- **Charts & Analytics:** Recharts या Tremor।
- **Maps on Web:** Google Maps JavaScript API (`@vis.gl/react-google-maps`) — लाइव वार-रूम मैप के लिए।

### C. Backend & Database — **Supabase (PostgreSQL + PostGIS)**
- **PostGIS:** हाइवे पर `15km → 35km → 60km` रेडियस के अंदर सबसे नज़दीकी ऑनलाइन मैकेनिक ढूँढने के लिए PostGIS सबसे तेज़ और सटीक है।
- **Supabase Realtime:** बिना अलग WebSocket सर्वर बनाए, मैकेनिक की लाइव लोकेशन और जॉब स्टेटस (`searching → accepted → arrived → completed`) को मिलीसेकंड्स में सिंक करता है।
- **Edge Functions (Deno/TypeScript):** डायनामिक प्राइसिंग, कमीशन कैलकुलेशन, और Razorpay webhooks के लिए।

### D. Core Third-Party Services
| Category | Recommended Service | Why |
| :--- | :--- | :--- |
| **Push & Siren Alerts** | Firebase Cloud Messaging (FCM) | Android पर लॉक-स्क्रीन के ऊपर भी हाई-प्रायोरिटी सायरन अलर्ट भेजने के लिए अनिवार्य। |
| **Maps & ETA** | Google Maps Platform | भारत के नेशनल और स्टेट हाइवेज़ (NH/SH) पर सबसे सटीक रोड डेटा और Distance Matrix ETA। |
| **Auth (OTP)** | Supabase Phone Auth + MSG91 / Twilio | भारतीय मोबाइल नंबर्स पर 99%+ तेज़ OTP डिलीवरी के लिए MSG91 सबसे किफ़ायती और भरोसेमंद है। |
| **Payments & Payouts** | Razorpay (Checkout + Subscriptions + Route) | UPI, मंथली सब्सक्रिप्शन और मैकेनिक को ऑटोमैटिक कमीशन काटकर पेआउट करने के लिए। |
| **Error & Crash Monitoring** | Sentry | हाइवे पर कम नेटवर्क में आने वाले क्रैश को रीयल-टाइम में पकड़ने के लिए। |

---

## 3. Recommended Monorepo Folder Structure
```text
margly-platform/
├── apps/
│   ├── margly_driver/          # Flutter App (Drivers & Individual Owners)
│   ├── margly_partner/         # Flutter App (Highway Mechanics & Garages)
│   └── margly_web/             # Next.js App (Admin Panel + Fleet B2B Portal)
├── packages/
│   └── margly_core/            # Shared Dart models, theme, API & localization (hi/en)
└── supabase/
    ├── migrations/             # PostGIS schema & RLS policies
    └── functions/              # Edge functions (dispatch, pricing, webhooks)
```