# Margly — Enterprise Admin Dashboard (Top 1% Ops Blueprint)

> **Design Philosophy:** Inspired by **Uber Command Center, Porter Ops, and Stripe Dashboard**.
> **Brand Theme:** Pearl Grey Canvas (`#F4F6F9`), Pure White Cards (`#FFFFFF`), Royal Blue Primary (`#0A2463`), Highway Orange Alerts (`#FF5722`), Emerald Success (`#10B981`).

---

## 1. Global Layout & Top Bar
- **Left Collapsible Sidebar:** 5 स्पष्ट सेक्शन्स में बँटा हुआ नेविगेशन (Operations, Network, B2B & Growth, Finance, System)।
- **Global Top Bar:**
  - **Universal Search (`Cmd + K`):** Job ID, Truck Number (e.g., `HR55AB1234`), Mechanic Phone, या Fleet Name से तुरंत सर्च।
  - **Live Status Pill:** `🟢 System Online | 42 Active Mechanics | 6 Live Breakdowns`
  - **SOS Notification Bell:** अगर कोई ब्रेकडाउन 3 मिनट से ज़्यादा समय से `searching` में है या किसी ड्राइवर ने Panic बटन दबाया है, तो यहाँ रेड बैज ब्लिंक करेगा।
  - **Admin Profile & Role Badge:** (e.g., *Super Admin* / *Ops Dispatcher*).

---

## 2. Complete Sidebar Navigation & Module Specifications

### SECTION A: OPERATIONS (दैनिक नियंत्रण)

#### 1. Executive Overview (`/admin/dashboard`)
*एक नज़र में पूरे बिज़नेस की सेहत:*
- **Top KPI Cards (Today / 7D / 30D filter):**
  - Active Breakdowns (Live)
  - Avg. Mechanic Dispatch Time (Target: `< 3 mins`)
  - Avg. Mechanic Arrival ETA (Target: `< 25 mins`)
  - Job Completion Rate (`%`)
  - Today's GMV & Net Platform Revenue (`₹`)
- **Visual Charts:**
  - Hourly Breakdown Demand vs Available Mechanics (Line Chart)
  - Revenue Split: Commission vs Emergency Surge vs Subscriptions vs Fleet Plans (Donut Chart)
- **Action Required Queue:** Unassigned SOS jobs, Pending KYC approvals, Open quote disputes।

#### 2. Live Dispatch Command Center (`/admin/live-map`) — *The War Room*
*टॉप 1% लॉजिस्टिक्स कंपनियों का सबसे ज़रूरी फ़ीचर:*
- **Full-Screen Interactive Map:**
  - 🔴 **Red Pulsing Pin:** Breakdown `searching` (कोई मैकेनिक अभी तक accept नहीं किया)।
  - 🔵 **Blue Moving Pin:** Mechanic `en-route` (ट्रक की तरफ़ जा रहा है)।
  - 🟠 **Orange Wrench Pin:** Repair `in-progress`।
  - 🟢 **Green Dot:** Online & Free Mechanics।
- **Side Drawer (Click any Breakdown Pin):**
  - Driver & Truck details, Voice Note audio player, Uploaded photos।
  - **Manual Override / Force Assign:** अगर सुनसान हाइवे पर ऑटो-डिस्पैच फेल हो जाए, तो एडमिन नज़दीकी मैकेनिक को कॉल करके सीधे डैशबोर्ड से **Force Assign** कर सकता है।

#### 3. Jobs & Breakdowns Ledger (`/admin/jobs`)
- **Advanced Filters:** Status, Priority (`Standard` / `Emergency`), Highway/City, Date Range, Payment Status।
- **Data Table:** Job ID, Truck No., Issue Category, Driver, Assigned Mechanic, Total Bill, Commission, Status।
- **Job Detail Drawer (Audit Timeline):**
  - हर इवेंट का सटीक टाइमस्टैम्प: `Created → Dispatched → Accepted → Start OTP Verified → Quote Submitted → Quote Approved → End OTP Verified → Paid`।
  - Parts + Labour Quote की कॉपी और **Download GST Invoice (PDF)** बटन।

---

### SECTION B: NETWORK (सप्लाई और डिमांड)

#### 4. Mechanic Partners (`/admin/mechanics`)
- **Tabs:** `All Mechanics` | `Online Now` | `Pending KYC (Badge)` | `Suspended`
- **KYC Verification Workspace (Split Screen):**
  - बाईं ओर: Aadhaar Card, Garage/Shop Photo, Specialization Tags, Base Inspection Fee।
  - दाईं ओर: **Approve (Verified Badge)** या **Reject (with mandatory reason)**।
- **Mechanic Scorecard:** Acceptance Rate (`%`), Cancellation Rate (`%`), Average Rating (`★`), Total Earnings, Subscription Tier (`Free` / `Pro`)।
- **Quick Controls:** Toggle Online/Offline, Upgrade/Downgrade Tier, Suspend Account।

#### 5. Drivers & Individual Owners (`/admin/drivers`)
- ड्राइवर प्रोफ़ाइल, कुल ब्रेकडाउन हिस्ट्री, एवरेज रेटिंग।
- **Anti-Fraud Flag:** अगर कोई ड्राइवर बार-बार फेक रिक्वेस्ट डालकर कैंसिल करता है, तो उसे `Flagged` या `Blocked` मार्क करने का ऑप्शन।

---

### SECTION C: B2B & GROWTH

#### 6. Fleet B2B Accounts (`/admin/fleets`)
- **Fleet Directory:** Transport Company Name, Owner Contact, Active Trucks Count, Monthly Plan (`₹199/truck`), Plan Expiry Date।
- **Controls:**
  - Add/Remove Trucks in Bulk (CSV Upload)।
  - Toggle `₹0 Emergency Surge` benefit।
  - Monthly Consolidated Invoice generate करना।

#### 7. Subscriptions & Plans (`/admin/subscriptions`)
- Active Mechanic Pro Subscribers (`₹399/mo`) और expiring-soon की लिस्ट।
- Renewal reminders (WhatsApp/SMS trigger) और Trial extension कंट्रोल।

---

### SECTION D: FINANCE (पैसा और हिसाब)

#### 8. Revenue & Settlements (`/admin/finance`)
- **4-Pillar Revenue Tracker:** Booking Commission, Emergency Surge, Mechanic Subscriptions, Fleet Plans का अलग-अलग हिसाब।
- **Mechanic Payout Ledger:**
  - जो जॉब्स ऑनलाइन/UPI से पे हुईं, उनमें से प्लेटफ़ॉर्म कमीशन काटकर मैकेनिक को कितना देना है (`Pending Payouts` → `Mark as Settled` / Razorpay Payout Trigger)।
  - जो जॉब्स Cash में हुईं, उनमें मैकेनिक के वॉलेट में कितना कमीशन बकाया (Negative Balance) है।
- **Export:** Accountant के लिए 1-click CSV/Excel और GST Report export।

---

### SECTION E: PLATFORM & CONTROLS

#### 9. Dynamic Pricing & Dispatch Rules (`/admin/pricing-engine`)
*बिना कोड बदले बिज़नेस रूल्स कंट्रोल करने का पैनल:*
- **Commission Rules:** Free Mechanic (`10%`), Pro Mechanic (`5%`), Parts Commission (`0%`)।
- **Emergency & Night Surge:** Amount (`₹299`), Night Window (`22:00 – 06:00`)।
- **Radius Expansion Logic:** Phase 1 (`15 km`, `90 sec`) → Phase 2 (`35 km`, `90 sec`) → Phase 3 (`60 km`)।

#### 10. Disputes & SOS Support (`/admin/support`)
- **Quote Disputes:** अगर ड्राइवर कहे कि मैकेनिक ज़्यादा पैसे माँग रहा है, तो एडमिन यहाँ से दोनों की चैट/कोट्स देखकर विवाद सुलझा सकता है और आंशिक रिफ़ंड या बिल एडजस्टमेंट कर सकता है।

#### 11. Team, RBAC & Audit Logs (`/admin/settings`)
- **Role-Based Access Control (RBAC):**
  - `Super Admin` (Full Access)
  - `Ops Dispatcher` (Live Map, Jobs, Force Assign — No Finance access)
  - `KYC Officer` (Only Mechanic Verification)
  - `Finance Manager` (Only Payouts, Invoices & Reports)
- **Immutable Audit Logs:** किस एडमिन ने कब किसका KYC अप्रूव किया, किसकी प्राइसिंग बदली या किसे रिफ़ंड दिया—उसका पूरा रिकॉर्ड।