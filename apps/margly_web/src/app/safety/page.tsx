import Link from "next/link";
import { KeyRound, MapPin, PhoneCall, ShieldCheck } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

const PILLARS = [
  { icon: ShieldCheck, title: "Verified workshop KYC", desc: "Every partner uploads Aadhaar and shop photo into a private encrypted bucket reviewed by Margly KYC officers before receiving live SOS jobs." },
  { icon: KeyRound, title: "Dual OTP protection", desc: "Start OTP prevents remote false arrivals and End OTP guarantees repair completion before closing any job or invoice." },
  { icon: MapPin, title: "Opposite-lane awareness", desc: "Carriageway direction is captured alongside GPS coordinates to prevent costly highway U-turn delays on dual expressways." },
  { icon: PhoneCall, title: "24×7 panic & 1033 helpline", desc: "Drivers can trigger an Admin War Room Panic SOS alert or dial NHAI 1033 directly when stuck on low-network highway stretches." },
];

export default function SafetyPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-5xl flex-1 space-y-10 px-6 py-12">
        <div className="max-w-2xl">
          <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-4xl">
            Safety built for Indian highways
          </h1>
          <p className="mt-3 text-base text-[var(--margly-text-secondary)]">
            Trust, verified identity, and transparent pricing protect both drivers stranded at night and honest mechanics responding to calls.
          </p>
        </div>

        <div className="grid gap-5 md:grid-cols-2">
          {PILLARS.map((p) => (
            <div key={p.title} className="rounded-xl border border-[var(--margly-border)] bg-white p-6">
              <p.icon className="h-5 w-5 text-[var(--margly-royal-blue)]" strokeWidth={1.75} />
              <h2 className="mt-4 text-base font-semibold">{p.title}</h2>
              <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">{p.desc}</p>
            </div>
          ))}
        </div>

        <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-red-200 bg-red-50 p-6">
          <div>
            <h2 className="text-base font-semibold text-[var(--margly-danger)]">Stranded in an unsafe highway spot?</h2>
            <p className="mt-1 text-sm text-red-900/80">Dial the national highway emergency helpline 1033 immediately or share your live Margly tracking link.</p>
          </div>
          <div className="flex gap-3">
            <a href="tel:1033" className="rounded-lg bg-[var(--margly-danger)] px-4 py-2 text-sm font-medium text-white">Call 1033</a>
            <Link href="/sos" className="rounded-lg border border-red-200 bg-white px-4 py-2 text-sm font-medium text-[var(--margly-danger)]">Open SOS form</Link>
          </div>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
