import { LegalDocLayout, type LegalSection } from "@/components/site/legal-doc-layout";

const SECTIONS: LegalSection[] = [
  {
    id: "overview",
    heading: "1. Overview & scope",
    paragraphs: [
      "This Privacy Policy explains how Margly Logistics Tech ('Margly', 'we', 'us') collects, stores, uses, and protects personal data across the Margly Driver App, Margly Partner Mechanic App, Fleet Portal, and margly.in web platform.",
      "Our practices are structured in alignment with India's Digital Personal Data Protection (DPDP) Act, 2023, the Information Technology Act, 2000, and applicable UIDAI masking guidelines.",
    ],
  },
  {
    id: "data-collected",
    heading: "2. Personal data we collect",
    paragraphs: ["We collect only data strictly needed to dispatch verified roadside assistance safely:"],
    bullets: [
      "Identity & contact details: Name, mobile number (+91), preferred language (Hindi/English), and emergency contacts you add.",
      "Vehicle & breakdown context: Vehicle registration number, truck class, color/photo, issue category, optional voice note, and breakdown photos.",
      "Location data: Live GPS coordinates during active SOS dispatch and carriageway direction to avoid opposite-lane U-turn delays.",
      "Partner KYC records: Driving Licence / shop proof, workshop front photo, live selfie, and masked Aadhaar reference (XXXX-XXXX-1234 only — never full 12-digit plaintext Aadhaar).",
      "Billing & payment records: Itemized quotes, GST invoice data, payment mode (UPI/cash/Razorpay), and webhook reference IDs.",
    ],
  },
  {
    id: "storage-security",
    heading: "3. Security & private storage",
    paragraphs: [
      "All sensitive files including KYC proofs, breakdown photographs, and voice notes are stored in private encrypted Supabase Storage buckets accessible only through short-lived Signed URLs under strict Row Level Security (RLS).",
      "Call-masking rules hide raw mechanic phone numbers on public tracking links once a job is completed, cancelled, or closed as inspection-only.",
    ],
  },
  {
    id: "retention",
    heading: "4. Retention & account deletion",
    paragraphs: [
      "Security and audit logs carry UTC timestamps to support CERT-In 180-day log retention readiness. GST invoices are retained only for periods mandated by Indian tax law.",
      "Drivers and mechanics can delete their account and anonymize personal data at any time directly inside App Settings ('Delete my account & data') or by emailing support@margly.in.",
    ],
  },
  {
    id: "sharing",
    heading: "5. Controlled data sharing",
    paragraphs: [
      "We do not sell personal data. Information is shared strictly with the assigned mechanic/fleet owner for an active repair, payment processors (Razorpay), SMS/OTP providers, or lawful government requests.",
    ],
  },
];

export default function PrivacyPage() {
  return (
    <LegalDocLayout
      title="Privacy Policy"
      subtitle="How Margly protects driver, fleet owner, and mechanic data across Indian highway dispatch operations."
      effectiveDate="27 December 2026"
      activeHref="/privacy"
      sections={SECTIONS}
    />
  );
}
