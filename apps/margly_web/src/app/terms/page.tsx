import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

export default function TermsPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />
      <main className="mx-auto w-full max-w-3xl flex-1 px-6 py-12">
        <div className="space-y-4 rounded-2xl border border-[var(--margly-border)] bg-white p-8 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
          <h1 className="text-2xl font-semibold text-[var(--margly-midnight-slate)]">Terms of Service</h1>
          <p>Margly operates as a marketplace connecting commercial truck drivers and fleet owners with independent, KYC-verified roadside mechanics.</p>
          <p>All repair work beyond the base inspection charge requires explicit quote approval by the driver or authorized fleet owner before commencement. Repeated fraudulent cancellations may result in account flagging or blocking.</p>
          <p className="text-xs text-[var(--margly-text-muted)]">Contact: support@margly.in</p>
        </div>
      </main>
      <SiteFooter />
    </div>
  );
}
