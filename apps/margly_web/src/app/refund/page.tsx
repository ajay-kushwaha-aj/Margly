import { LegalDocLayout, type LegalSection } from "@/components/site/legal-doc-layout";

const SECTIONS: LegalSection[] = [
  {
    id: "before-arrival",
    heading: "1. Cancellation before mechanic arrival",
    paragraphs: [
      "Drivers or fleet owners may cancel a breakdown SOS request with zero penalty before the assigned mechanic arrives on site and verifies the Start OTP.",
      "When cancelled post-acceptance, the mechanic receives an immediate real-time cancellation alert so they do not waste travel distance.",
    ],
  },
  {
    id: "after-arrival",
    heading: "2. Cancellation after arrival (Inspection-only jobs)",
    paragraphs: [
      "Once a mechanic reaches your GPS location and verifies the Start OTP, the base inspection fee (plus any applicable non-fleet night/emergency surge fee) becomes payable even if you decline the itemized repair quote.",
    ],
  },
  {
    id: "abuse-shield",
    heading: "3. Repeated cancellation shield",
    paragraphs: [
      "Accounts with more than 3 cancellations inside 24 hours are temporarily flagged with a 30-minute cooldown and may be required to pre-pay the inspection fee on their next SOS request.",
    ],
  },
  {
    id: "refunds",
    heading: "4. Refund timeline & Razorpay settlement",
    paragraphs: [
      "Approved refunds or dispute adjustments reviewed by Margly Finance & Support are processed back to the original payment source (UPI/card/Razorpay) within 5–7 business days.",
    ],
    bullets: [
      "Double-charged online transactions are prevented via idempotency keys and auto-reconciled within 48 hours.",
      "Subscription plans (Mechanic Pro / Fleet Monthly) can be cancelled before the next billing cycle with no surprise renewal charges.",
    ],
  },
];

export default function RefundPage() {
  return (
    <LegalDocLayout
      title="Cancellation & Refund Policy"
      subtitle="Fair protection for stranded drivers, fleet managers, and mechanics travelling on highway calls."
      effectiveDate="27 December 2026"
      activeHref="/refund"
      sections={SECTIONS}
    />
  );
}
