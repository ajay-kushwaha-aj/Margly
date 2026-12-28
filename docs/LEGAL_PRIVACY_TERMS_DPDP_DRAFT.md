# Margly — Legal Drafts: Privacy Policy, Terms & Conditions, and DPDP Act, 2023 Compliance Assessment

> **Document Status:** `DRAFT v1.0 — Pending Founder Inputs & Legal Counsel Review`  
> **Draft Date:** **27 December 2026**  
> **Applies To:** Margly Driver App (`margly_driver`), Margly Partner App (`margly_partner`), Margly Web & Fleet Portal (`margly_web`), Public Live Tracking Links (`/track/[token]`), and Margly Admin Ops Console.  
> **Jurisdiction:** Republic of India  
> **Important Note:** This draft contains bracketed placeholders (`[TO BE CONFIRMED]`) where your actual legal entity, address, GST/CIN, and appointed officer details must be inserted before publishing live. This is a product/compliance draft prepared from your codebase and current Indian law — have a qualified Indian advocate review the finalized version prior to commercial launch.

---

## Table of Contents
1. [Part A — Privacy Policy (Detailed Draft)](#part-a--privacy-policy-detailed-draft)
2. [Part B — Terms & Conditions (Detailed Draft)](#part-b--terms--conditions-detailed-draft)
3. [Part C — Cancellation & Refund Policy Summary](#part-c--cancellation--refund-policy-summary)
4. [Part D — DPDP Act, 2023 & DPDP Rules, 2025 Compliance Notice & Honest Gap Assessment](#part-d--dpdp-act-2023--dpdp-rules-2025-compliance-notice--honest-gap-assessment)
5. [Part E — Information Required from Founder to Finalize](#part-e--information-required-from-founder-to-finalize)

---

## Part A — Privacy Policy (Detailed Draft)

**Effective Date / Draft Date:** 27 December 2026 (Version 1.0 Draft)  
**Data Fiduciary:** `[LEGAL ENTITY NAME — e.g., Margly Logistics Tech Pvt. Ltd. / Proprietorship / LLP]` (“**Margly**”, “**we**”, “**us**”, “**our**”)  
**Registered Office:** `[FULL REGISTERED OFFICE ADDRESS, CITY, STATE, PIN CODE, INDIA]`  
**CIN / Registration No.:** `[CIN / LLPIN / UDYAM NO. — IF APPLICABLE]`  
**GSTIN:** `[GSTIN — IF REGISTERED]`  
**Contact Email:** `[SUPPORT EMAIL — e.g., support@margly.in]`  
**Grievance Email:** `[GRIEVANCE EMAIL — e.g., grievance@margly.in]`

### 1. Overview & Scope
Margly operates a digital marketplace connecting commercial truck drivers and fleet owners with independent, verified roadside mechanics along Indian highways (starting with the NH-48 corridor). This Privacy Policy explains how we collect, use, store, share, protect, and delete your personal data across our mobile applications, web portal, fleet dashboard, and public live-tracking links (`/track/[token]`).

### 2. Categories of Personal Data We Collect
We follow the principle of **data minimization** and collect only what is strictly necessary:

| User Category | Data Collected | Purpose |
| :--- | :--- | :--- |
| **Drivers & Truck Owners** | Name, mobile number (`+91`), OTP verification status, truck registration number, truck type (Mini to Trailer), breakdown issue category, highway direction/landmark, live/precise GPS coordinates (`pickup_lat`, `pickup_lng`), optional voice notes, optional breakdown photos (compressed `<200 KB`), ratings & feedback | SOS dispatch, ETA routing, Start/End OTP verification, safety support, billing |
| **Fleet Owners (B2B)** | Company/fleet name, authorized contact name & phone, GSTIN, billing address, linked vehicle list, remote quote approvals, subscription/invoice records | Fleet SOS waiver (`₹0` emergency fee), remote quote approval, consolidated GST invoicing |
| **Mechanic Partners** | Name, mobile number, garage/shop name, workshop location & service radius, online/offline duty status, Aadhaar (masked/last 4 digits recommended) & shop/garage KYC verification photos, bank/UPI payout details (`[IF ENABLED]`), job history, ratings, commission ledger, Pro plan status | Partner onboarding/KYC verification, wave dispatch alerts, payouts, fraud prevention, tax compliance |
| **Technical & Security Logs** | Device platform/OS version, app version, push notification token (FCM), IP address (web/API), timestamped consent logs, immutable audit logs for sensitive admin actions | Push/siren SOS alerts, rate limiting, fraud/abuse prevention, DPDP audit trail |
| **Public Tracking Viewers (`/track/[token]`)** | No account required; token access only | Limited read-only view exposing job stage, ETA, truck registration (masked if configured), and assigned partner name/contact — **never OTPs, KYC docs, or payment details** |

> **Sensitive Identity Data (Aadhaar / KYC):** We do **not** publish or display raw Aadhaar numbers. Raw Aadhaar, OTPs, and passwords are redacted from application logs. KYC documents are stored in private encrypted buckets accessible strictly to the partner and authorized KYC officers under role-based access control (RBAC). *(Before live launch, confirm whether you will use DigiLocker / offline XML / masked Aadhaar only in line with UIDAI rules.)*

### 3. Location Data (Foreground & Background)
- **Drivers:** Precise GPS is requested when creating or tracking an active SOS request so mechanics can locate the correct carriageway side on highways.
- **Mechanic Partners:** Location is used while the mechanic is marked **ONLINE** (duty active) to dispatch nearby breakdown alerts within the 15–60 km search radius and calculate live ETA. Mechanics can pause location-based dispatch anytime by switching **OFFLINE**.

### 4. How We Use Personal Data
1. **Core Service Delivery:** Authenticate users via OTP, match breakdowns with nearby verified mechanics, enable call/WhatsApp/Google Maps navigation, and manage dual OTP verification (`Start OTP` & `End OTP`).
2. **Billing & GST Compliance:** Calculate itemized spare parts (`0%` commission), labour, base inspection fee, emergency/night surge, mechanic payouts, and generate GST-compliant invoices.
3. **Safety, Trust & Anti-Fraud:** Verify garage KYC, detect fake SOS requests or repeated cancellations, maintain incident audit logs, and support highway emergency escalation (`NHAI 1033`).
4. **Optional Communications (Separate Opt-in):** Promotional offers, referral campaigns, or Pro/Fleet marketing notifications are **OFF by default** and sent only with explicit opt-in consent.
5. **Service Improvement & Tutorials:** Aggregated, non-identifying analytics (`[CONFIRM IF ANY ANALYTICS SDK WILL BE ADDED]`) to improve response time and app reliability.

### 5. Legal Basis & Consent
We process your personal data based on:
- **Free, specific, informed, unconditional, and unambiguous consent** under Sections 5 and 6 of the **Digital Personal Data Protection Act, 2023 (DPDP Act)**;
- **Voluntary provision for specified purposes** (e.g., SOS dispatch, quotes, invoices) where applicable; and
- **Compliance with Indian legal obligations** (GST Act, Income Tax Act, IT Act, law enforcement requests).

You may withdraw optional consents at any time in **App → Profile → DPDP Consent & Data Rights**. Withdrawing essential dispatch/OTP consent may prevent you from creating or accepting breakdown jobs.

### 6. Data Sharing & Third-Party Processors
We **never sell** your personal phone number, GPS trail, or KYC documents to advertisers or data brokers. We share data strictly with trusted service providers/processors required to run Margly:
- **Cloud Database, Auth & Storage:** `[Supabase Inc. — CONFIRM HOSTING REGION, e.g., Mumbai ap-south-1]`
- **Payment Processing:** `[Razorpay Software Pvt. Ltd. — UPI/Cards/Subscriptions; Margly does not store card CVVs or UPI PINs]`
- **SMS / OTP & WhatsApp Providers:** `[CONFIRM OTP/SMS PROVIDER & WHATSAPP BSP]`
- **Push Notifications & Maps:** Google Firebase Cloud Messaging (FCM) / Google Maps Directions (via external deep-link)
- **Authorized Parties in a Job:** Driver and assigned Mechanic Partner receive only the minimum contact & location details needed to complete the active job; Fleet Owners see vehicles linked to their fleet plan.
- **Legal Authorities:** When required by applicable Indian law, court order, or valid law-enforcement notice.

### 7. Data Storage, Security Safeguards & Cross-Border Transfers
- All API and web traffic is encrypted in transit (**HTTPS / TLS 1.2+**).
- Database rows are protected by **Row-Level Security (RLS)** and admin actions are gated by **RBAC** (`Super Admin`, `Ops`, `KYC`, `Finance`, `Support`).
- Mechanic KYC files reside inside private, non-public storage buckets with signed URL access.
- Logs redact sensitive fields (OTPs, raw Aadhaar, tokens, secrets).
- **Server Region:** `[CONFIRM EXACT REGION — recommended: India (Mumbai / ap-south-1) to minimize cross-border transfer risks under DPDP Act Sec. 16.]`

### 8. Data Retention & Erasure
| Data Type | Retention Period (Draft — Confirm with CA/Lawyer) |
| :--- | :--- |
| Active account profile & truck details | Until account deletion request (or `[24 months]` of inactivity after notice) |
| Voice notes & breakdown photos | Auto-purge `[90 days]` after job completion (unless job is under dispute) |
| Public live-tracking tokens (`/track/[token]`) | Expire automatically `[24–72 hours]` after job completion |
| Mechanic KYC documents (rejected/inactive) | `[6–12 months]` after closure/rejection, unless required for dispute/fraud investigation |
| Completed GST invoices & financial/tax ledgers | **Minimum 8 years** (or as required under the CGST Act, 2017 & Income Tax Act, 1961) — *Statutory Retention Exception under DPDP Sec. 8(7)* |
| Security & admin audit logs | `[1–3 years]` (or per CERT-In Directions, 2022 minimum `180 days` rolling logs in India) |

When you request account erasure, your profile and non-statutory media are deleted or irreversibly anonymized within **30 days** (subject only to legal/tax retention exceptions listed above).

### 9. Your Rights (Data Principal Rights — DPDP Act, Sec. 11–14)
1. **Right to Access Information (Sec. 11):** View a summary of personal data processed and sharing categories.
2. **Right to Correction & Erasure (Sec. 12):** Update inaccurate name/profile details in-app and request deletion of non-statutory data.
3. **Right to Withdraw Consent (Sec. 6(4)):** Toggle off optional consents anytime inside the DPDP Consent Hub.
4. **Right of Grievance Redressal (Sec. 13):** Contact our Grievance Officer below for resolution within our published SLA.
5. **Right to Nominate (Sec. 14):** Nominate another individual to exercise your rights in the event of death or incapacity (`[CONFIRM EMAIL WORKFLOW FOR NOMINATIONS]`).

### 10. Children’s Privacy (DPDP Act, Sec. 9)
Margly is strictly intended for **adults aged 18 years and older** (licensed commercial drivers, fleet owners, and adult workshop mechanics). We do not knowingly collect personal data from individuals under 18. If we learn an account belongs to a minor, we will suspend and delete it promptly.

### 11. Personal Data Breach Notification
In the event of a personal data breach impacting your personal data, Margly will notify:
- **Affected users** without delay with practical safety steps, and
- The **Data Protection Board of India (DPBI)** without delay, followed by a detailed report within **72 hours** (per **Rule 7, DPDP Rules, 2025** — mandatory from May 13, 2027, adopted as our target SOP immediately).
- Cyber incidents will also be handled in accordance with **CERT-In Directions, 2022** where applicable.

### 12. Grievance Officer & Contact Details
- **Name / Designation:** `[NAME OF GRIEVANCE OFFICER — TO BE CONFIRMED]`
- **Email:** `[grievance@margly.in]`
- **Support Phone / WhatsApp:** `[SUPPORT NUMBER — TO BE CONFIRMED]`
- **Postal Address:** `[REGISTERED OFFICE ADDRESS — TO BE CONFIRMED]`
- **Response SLA:** Acknowledgement within **48 hours**; target resolution within **30 days** (well within the statutory **90-day maximum cap** under Rule 14(3), DPDP Rules, 2025).
- *Note:* Under DPDP Act Sec. 13(3), users must first exhaust Margly’s internal grievance redressal channel before escalating a complaint to the **Data Protection Board of India (DPBI)**.

### 13. Changes to This Policy
We may update this policy as Margly adds features or as Indian privacy laws evolve. Material changes will be notified inside the app or via SMS/WhatsApp with an updated effective date.

---

## Part B — Terms & Conditions (Detailed Draft)

**Effective Date / Draft Date:** 27 December 2026 (Version 1.0 Draft)  
**Platform Operator:** `[LEGAL ENTITY NAME]` (“**Margly**”)

### 1. Acceptance & Eligibility
By registering, accessing, or using Margly Driver, Margly Partner, or Margly Web, you agree to these Terms & Conditions, our Privacy Policy, and Cancellation & Refund Policy. You confirm that you are at least **18 years old** and legally capable of entering into a binding contract under the Indian Contract Act, 1872.

### 2. Platform Role (Marketplace Intermediary)
Margly is a **technology marketplace platform / intermediary** (within the meaning of the Information Technology Act, 2000, Section 79) that connects commercial truck drivers and fleet owners with **independent, third-party roadside mechanics and workshops**.
- Margly does **not** employ Mechanic Partners as employees, agents, or representatives.
- Mechanics are solely responsible for repair quality, tools, spare part authenticity, workshop safety, valid trade/motor licenses, and applicable taxes on their independent services.

### 3. Account Registration & OTP Security
- Access is authenticated via your Indian mobile number (`+91`) and a 6-digit One-Time Password (OTP).
- You are responsible for keeping your device and OTPs confidential. Never share login OTPs with anyone.
- **Start OTP** (4 digits) verifies the mechanic has physically arrived at the breakdown site. **End OTP** (4 digits) confirms the repair has been completed to your satisfaction.

### 4. Pricing, Commissions & Subscriptions (Transparent Structure)
All figures below are subject to applicable **GST** and may be updated with prior notice inside the app:

| Fee / Plan | Amount (Draft / MVP Config) | Details |
| :--- | :--- | :--- |
| **Base Inspection Fee** | `₹300` *(or dynamic per corridor)* | Payable when mechanic verifies Start OTP on site, even if repair quote is later declined |
| **Emergency / Night SOS Surge** | `₹299` | Applied for priority SOS or night hours (**22:00 – 06:00 IST**); **`₹0` for active Fleet Plan vehicles** |
| **Spare Parts Commission** | **`0%`** | No platform commission charged on spare parts |
| **Platform Commission (Free Mechanic)** | **`10%`** | Charged only on **labour + base inspection fee** |
| **Margly Pro Plan (Mechanic)** | **`₹399 / month`** | Reduced **`5%`** commission on labour + inspection, Verified PRO badge, expanded `45 km` Wave-1 radius |
| **Margly Fleet Plan (B2B)** | **`₹199 / truck / month`** | `₹0` emergency surge, remote quote approval, consolidated monthly GST invoices |
| **Cash Commission Pause Threshold** | **`₹1,000` due** | Mechanic SOS alerts may pause automatically until outstanding cash commission dues are settled via UPI |

*(Confirm exact GST treatment—e.g. 18% GST on platform fee/subscriptions, TCS/TDS obligations if applicable—with your Chartered Accountant before launch.)*

### 5. Repair Quotes, Approval & Work Execution
- Before performing any repair beyond basic inspection, the mechanic must submit an **itemized digital quote** separating spare parts and labour.
- Repair work must proceed **only after explicit approval** by the driver or authorized fleet owner inside the app.
- Margly is not liable for unauthorized off-platform repairs, verbal price agreements outside the quote flow, or bypassing OTP verification.

### 6. Payments & Settlements
- Payments may be made via integrated digital methods (UPI/Razorpay) or directly in cash to the mechanic where permitted.
- Digital payments are routed through licensed payment aggregators (`[Razorpay]`). Margly does not store card CVVs or UPI PINs.
- For cash jobs, the mechanic owes Margly’s applicable platform commission into their settlement ledger.

### 7. Mechanic Partner Conduct & KYC Obligations
Mechanic Partners agree to:
- Submit truthful identity, mobile, and workshop/garage details for KYC verification.
- Carry appropriate safety gear (reflective vest, warning cones/triangles) when working on highways.
- Maintain fair, honest spare-parts pricing and treat drivers respectfully.
- Accept that Margly may suspend, downgrade, or deactivate accounts for fake documents, repeated no-shows, harassment, overcharging, safety violations, or unpaid commission dues.

### 8. Prohibited Conduct & Anti-Fraud
Users must NOT:
- Create fake/prank SOS requests or repeatedly cancel jobs without valid cause;
- Harass, threaten, or abuse any driver, fleet staff, mechanic, or Margly support agent;
- Circumvent OTP safeguards, tamper with GPS/location spoofing, scrape platform data, or reverse-engineer Margly software;
- Upload illegal, obscene, or unrelated images/audio notes.

Repeated violations may lead to account flagging, temporary suspension, or permanent ban.

### 9. Highway Safety & Emergency Disclaimer (NHAI 1033)
Highway breakdowns are inherently dangerous. Drivers must pull onto the shoulder/service lane where possible, turn on hazard lights, place warning triangles, and stay safely away from live traffic lanes.
- **Margly is NOT an emergency police, ambulance, fire, or highway rescue authority.** For life-threatening emergencies, accidents, or crime, immediately dial **112 (Emergency)** or **1033 (NHAI Highway Helpline)**.

### 10. Intellectual Property
The **Margly** name, `M`-road-wrench logo, **Margly** wordmark, app designs, software, and tutorial content are the exclusive property of `[LEGAL ENTITY NAME]`. You may not copy, reproduce, resell, or use Margly branding without written permission.

### 11. Limitation of Liability & Indemnity
- To the maximum extent permitted by Indian law, Margly’s total aggregate liability arising from any single booking shall not exceed the **platform fee/commission actually earned by Margly on that booking** (`[CONFIRM CAP WITH ADVOCATE]`).
- Margly is not liable for indirect/consequential losses (missed delivery deadlines, perishable cargo spoilage, highway traffic delays, or third-party mechanic negligence).
- Users agree to indemnify Margly against claims arising from their breach of these Terms, unlawful conduct, or misrepresentation.

### 12. Force Majeure
Margly shall not be liable for dispatch delays or service interruptions caused by weather, floods, highway closures, network/telecom outages, strikes, government orders, or events beyond reasonable control.

### 13. Governing Law & Dispute Resolution
These Terms are governed by the laws of the **Republic of India**. Any dispute not resolved amicably through Margly Support/Grievance Desk within 30 days shall be subject to the exclusive jurisdiction of the competent courts at **`[CITY, STATE — e.g., Gurugram, Haryana / Jaipur, Rajasthan / New Delhi — TO BE CONFIRMED]`**.

---

## Part C — Cancellation & Refund Policy Summary
- **Before Start OTP Verification (Before Mechanic Arrival):** Free cancellation; any pre-paid digital charge is refunded to the original source within **5–7 business days**.
- **After Start OTP Verification (Mechanic Has Arrived):** If the driver rejects the repair quote on site, only the agreed **Base Inspection Fee** (plus applicable **Emergency/Night Surge** if not on Fleet Plan) is payable.
- **Quote / Quality Disputes:** Raise inside the app or via `[support@margly.in]` within **48 hours** of job completion with photos/bill proof for review and eligible adjustment/refund.
- **Subscription Refunds (Mechanic Pro / Fleet Plan):** `[CONFIRM POLICY — e.g., non-refundable for current active billing cycle; cancel anytime before next renewal.]`

---

## Part D — DPDP Act, 2023 & DPDP Rules, 2025 Compliance Notice & Honest Gap Assessment

### 1. Official Legal Status & Timeline (As of 27 December 2026)
India’s **Digital Personal Data Protection Act, 2023** and the **DPDP Rules, 2025** (notified by MeitY on **13–14 November 2025**) follow a **3-phase staggered rollout**:

| Phase | Effective Date | What Is / Becomes Legally Active | Status Today (27 Dec 2026) |
| :--- | :--- | :--- | :--- |
| **Phase 1** | **13 Nov 2025** | Definitions, rule-making powers & formal establishment of the **Data Protection Board of India (DPBI)** (Rules 1, 2, 17–21) | **IN FORCE** |
| **Phase 2** | **13 Nov 2026** | **Consent Manager** registration & obligations (Sec. 6(9), 27(1)(d), Rule 4, First Schedule) | **IN FORCE** |
| **Phase 3** | **13 May 2027** | **Full substantive compliance & penalties** — Notice & Consent (Sec. 5–6), Security Safeguards (Sec. 8(5)), **72-hr Breach Reporting (Rule 7)**, Data Principal Rights (Sec. 11–14), **Grievance Redressal (Sec. 13 & Rule 14, max 90-day cap)**, Children’s Data (Sec. 9), Cross-border rules (Sec. 16) | **~4.5 MONTHS AWAY** |

### 2. Where Margly Stands Today (Honest Assessment)
- **Role Classification:** Margly acts as a **Data Fiduciary**; drivers, truck owners, and mechanics are **Data Principals**; Supabase, Razorpay, SMS/OTP providers, and FCM act as **Data Processors**. At MVP scale, Margly is **not** currently a Significant Data Fiduciary (SDF) unless later notified by the Central Government.
- **Overall Posture:** **`DPDP-Ready Draft / Pre-Phase-3 Transitional Alignment`**. The MVP already implements strong **privacy-by-design** foundations, **but** calling it "100% legally certified DPDP compliant" is **not accurate yet** until the operational items below are completed before **live commercial launch / 13 May 2027**.

### 3. Section-by-Section Gap Analysis

| DPDP Provision | Requirement | Current Status in Margly | Action Needed Before Launch / 13 May 2027 |
| :--- | :--- | :--- | :--- |
| **Sec. 5 — Privacy Notice** | Clear, standalone itemized notice in English & 8th Schedule languages (incl. Hindi) | **Partially Built** (`MarglyLegalDocScreen` + login links in Hindi & English) | Replace placeholders, publish matching full text on web (`/privacy`, `/terms`), ensure notice shows *before* first personal data collection |
| **Sec. 6 — Valid Consent** | Free, specific, affirmative opt-in; marketing OFF by default; easy withdrawal | **Built in UI** (`DpdpLoginConsentRow`, `MarglyDpdpConsentScreen`, marketing defaults `false`) | Persist timestamped consent ledger rows in **Supabase DB** (`user_consents` table) instead of local demo state; default `DpdpLoginConsentRow` checkbox to **unchecked (`false`)** for strict affirmative opt-in! |
| **Sec. 8(5) — Security Safeguards** | Encryption, access control, RBAC, log redaction, backup & monitoring | **Strong Foundation** (RLS SQL, RBAC admin roles, `MarglySecurity` masking/redaction) | Enable real Supabase Auth, verify private KYC buckets + signed URLs, turn on automated DB backups & MFA for all admins |
| **Sec. 8(6) & Rule 7 — Breach Reporting** | Notify affected users "without delay"; notify DPBI "without delay" + full report within **72 hrs** | **Not Yet Documented Operationally** | Adopt written Incident Response SOP + designate breach response owner & email templates before May 13, 2027 |
| **Sec. 8(7) — Erasure & Retention** | Purge personal data when purpose ends / consent withdrawn (except statutory tax retention) | **UI Flow Built** (erasure confirmation + 30-day policy text) | Build actual backend Edge Function to purge Auth profile, voice/photos, tracking tokens & anonymize completed job records while preserving GST invoices |
| **Sec. 9 — Children’s Data** | No tracking/behavioral ads on minors; verifiable parental consent for <18 | **Policy Only** (platform intended for 18+ adults) | Add explicit `18+` declaration checkbox/statement during onboarding & login terms |
| **Sec. 11–14 & Rule 14 — Rights & Grievance** | Access summary, correction, erasure, nomination, Grievance Officer (max **90 days** cap) | **Partially Built** (Data Summary modal, Edit Name, Grievance screen) | Appoint real Grievance Officer with working email/phone, add **Right to Nominate (Sec. 14)** workflow, set ticket SLA tracker (48h ack / 30d resolve) |
| **Sec. 16 — Cross-Border Transfers** | Follow Central Government restrictions on offshore transfers | **Pending Infra Choice** | Host Supabase in **India (`ap-south-1` Mumbai)** and sign DPAs with all processors (Supabase, Razorpay, SMS/WhatsApp BSP) |
| **Aadhaar / UIDAI Alignment** | Do not store raw unmasked Aadhaar insecurely | **Masked Helper Ready** (`maskAadhaar`) | Use **DigiLocker / Offline XML / Masked Aadhaar** only during live Mechanic KYC |

> **Small Product Improvement Flagged:** In `login_screen.dart` / `MarglyAuthScreen`, `_dpdpAccepted` currently defaults to `true` (pre-checked) to keep demo testing quick. **Before live production launch**, change `_dpdpAccepted` default to **`false`** (unchecked) so consent is strictly **affirmative opt-in** under DPDP Act Sec. 6!

---

## Part E — Information Required from Founder to Finalize

Please share the following details so I can replace every `[PLACEHOLDER]` and publish final synchronized versions in both the **mobile apps** and **website (`/privacy`, `/terms`, `/refund`)**:

1. **Legal Entity Name & Type** (e.g., Pvt. Ltd. / LLP / Sole Proprietorship / unregistered yet?)
2. **Registered Office Address** (city, state, PIN code)
3. **CIN / LLPIN / Udyam & GSTIN** (if already registered)
4. **Grievance Officer Name, Official Email & Support Phone/WhatsApp**
5. **Preferred Jurisdiction City & State** (e.g., Gurugram, Haryana / Jaipur, Rajasthan / New Delhi)
6. **Live Infrastructure Choices:** Supabase hosting region (`ap-south-1` Mumbai?), SMS/OTP provider, WhatsApp BSP, Razorpay status, and whether any analytics SDK (e.g. Firebase Analytics/Crashlytics) will be enabled
7. **KYC Verification Method:** Masked Aadhaar photo upload vs DigiLocker API vs physical verification
8. **Subscription Refund Rule:** Non-refundable mid-cycle OR pro-rata refund?
9. **Business Model Confirmation:** Are the MVP fees (`₹300` inspection, `₹299` emergency/night, `0%` parts, `10%`/`5%` labour+insp, `₹399/mo` Pro, `₹199/truck/mo` Fleet, `₹1,000` cash commission threshold) final for launch?
