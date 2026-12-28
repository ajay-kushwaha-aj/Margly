import { LegalDocLayout, type LegalSection } from "@/components/site/legal-doc-layout";

const SECTIONS: LegalSection[] = [
  {
    id: "dpdp-status",
    heading: "1. DPDP Act 2023 alignment notice",
    paragraphs: [
      "Margly is engineered around India's Digital Personal Data Protection (DPDP) Act, 2023 principles: purpose limitation, data minimization, clear affirmative consent, reasonable security safeguards, and grievance redressal.",
      "Note: Final statutory entity identifiers (Registered Legal Name, CIN, and Grievance Officer name) will be populated before public commercial launch.",
    ],
  },
  {
    id: "consent",
    heading: "2. Explicit bilingual consent",
    paragraphs: [
      "At login and sign-up, users actively check an un-ticked consent box agreeing to share mobile number and GPS location solely for breakdown dispatch, OTP verification, and GST invoicing.",
    ],
  },
  {
    id: "rights",
    heading: "3. Your rights as a Data Principal",
    paragraphs: ["Under DPDP Act 2023, you may exercise the following rights at any time:"],
    bullets: [
      "Right to access a summary of your personal data and active job history.",
      "Right to correction and updating of name, vehicles, or emergency contacts.",
      "Right to erasure ('Delete my account & data' directly inside App Settings).",
      "Right to grievance redressal via a tracked GRV ticket ID.",
      "Right to nominate an individual in the event of death or incapacity.",
    ],
  },
  {
    id: "aadhaar-masking",
    heading: "4. UIDAI Aadhaar masking commitment",
    paragraphs: [
      "Margly databases enforce a strict constraint permitting only masked Aadhaar values (XXXX-XXXX-1234). Full 12-digit plaintext Aadhaar numbers are never stored in application tables.",
    ],
  },
  {
    id: "cert-in",
    heading: "5. CERT-In log retention readiness",
    paragraphs: [
      "Immutable admin audit logs record actor ID, role, IP address, before/after state, and UTC timestamps to align with CERT-In 180-day security log retention expectations.",
    ],
  },
];

export default function DpdpPage() {
  return (
    <LegalDocLayout
      title="DPDP Act 2023 Data Notice"
      subtitle="Clear summary of how Margly honours consent, masked Aadhaar privacy, erasure rights, and Indian data protection standards."
      effectiveDate="27 December 2026"
      activeHref="/dpdp"
      sections={SECTIONS}
    />
  );
}
