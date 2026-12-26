import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

export default function PrivacyPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />
      <main className="mx-auto w-full max-w-3xl flex-1 px-6 py-12">
        <div className="space-y-4 rounded-2xl border border-[var(--margly-border)] bg-white p-8 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
          <h1 className="text-2xl font-semibold text-[var(--margly-midnight-slate)]">Privacy Policy</h1>
          <p>Margly collects GPS location, phone number, truck details, and optional breakdown photos or voice notes strictly to dispatch nearby verified mechanics and maintain GST billing records.</p>
          <p>Mechanic KYC documents (Aadhaar and garage photographs) are stored in private encrypted storage buckets accessible only to the partner and authorized KYC officers under RBAC.</p>
          <p>Public tracking links (`/track/[token]`) expose only limited job progress and assigned partner contact details without revealing OTPs or private records.</p>
          <p className="text-xs text-[var(--margly-text-muted)]">Contact: support@margly.in</p>
        </div>
      </main>
      <SiteFooter />
    </div>
  );
}
