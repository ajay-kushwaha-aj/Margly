import { LegalDocLayout, type LegalSection } from "@/components/site/legal-doc-layout";

const SECTIONS: LegalSection[] = [
  {
    id: "marketplace",
    heading: "1. Role of Margly",
    paragraphs: [
      "Margly operates as a digital dispatch and coordination marketplace connecting commercial truck drivers and fleet owners with independent, KYC-verified roadside mechanics and towing operators.",
      "Repair execution, spare-part warranties, and physical workmanship remain the responsibility of the attending independent workshop unless explicitly covered by a written Margly program.",
    ],
  },
  {
    id: "quotes-otp",
    heading: "2. Mandatory dual OTP & itemized quote approval",
    paragraphs: [
      "Every roadside repair beyond the base inspection fee requires an itemized quote separating spare parts (0% platform commission) and labour charges. Work beyond inspection must not begin until approved by the driver or authorized fleet owner.",
      "Start OTP confirms physical arrival on the highway; End OTP confirms repair completion. Sharing OTPs prematurely waives arrival/completion dispute protection.",
    ],
  },
  {
    id: "pricing",
    heading: "3. Fees, night surge & commissions",
    paragraphs: [
      "Standard commission applies strictly to labour and base inspection charges (10% free tier / 5% Mechanic Pro). Emergency or night dispatch charges (22:00–06:00 IST) are displayed before booking and waived on active fleet monthly subscriptions.",
    ],
  },
  {
    id: "conduct",
    heading: "4. Anti-fraud & acceptable use",
    paragraphs: ["To protect drivers and honest workshops, the following result in flagging or suspension:"],
    bullets: [
      "More than 3 repeated breakdown cancellations within 24 hours (automatic cooldown and advance inspection fee requirement).",
      "Fake GPS / mock location spoofing by partner mechanics to capture nearby jobs.",
      "Demanding unapproved off-platform payments or bypassing itemized digital quotes.",
    ],
  },
  {
    id: "disputes",
    heading: "5. Disputes & Indian law",
    paragraphs: [
      "Disputes raised through Contact Us or My Tickets generate a tracked grievance ticket ID (GRV/TKT). Terms are governed by the laws of India.",
    ],
  },
];

export default function TermsPage() {
  return (
    <LegalDocLayout
      title="Terms of Service"
      subtitle="Clear operating rules for drivers, fleet owners, and independent workshop partners on Margly."
      effectiveDate="27 December 2026"
      activeHref="/terms"
      sections={SECTIONS}
    />
  );
}
