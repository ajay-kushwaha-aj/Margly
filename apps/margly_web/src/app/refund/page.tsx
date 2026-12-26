import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

export default function RefundPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />
      <main className="mx-auto w-full max-w-3xl flex-1 px-6 py-12">
        <div className="space-y-4 rounded-2xl border border-[var(--margly-border)] bg-white p-8 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
          <h1 className="text-2xl font-semibold text-[var(--margly-midnight-slate)]">Cancellation & Refund Policy</h1>
          <p>Drivers may cancel a breakdown request at no penalty before a mechanic arrives on site. Once a mechanic arrives and verifies Start OTP, the base inspection fee applies if the customer declines the repair quote.</p>
          <p>Disputed quotes reviewed under `/admin/support` may receive partial adjustments or Razorpay refunds within 5–7 business days.</p>
          <p className="text-xs text-[var(--margly-text-muted)]">Contact: support@margly.in</p>
        </div>
      </main>
      <SiteFooter />
    </div>
  );
}
