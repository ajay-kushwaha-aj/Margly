import Link from "next/link";
import { ArrowRight, MapPin, ShieldCheck, Truck, Wrench } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

const PILLARS = [
  { title: "Booking commission", price: "10% / 5%", note: "Charged on labour and inspection only; 0% on spare parts" },
  { title: "Emergency / night SOS", price: "₹299", note: "22:00 to 06:00 IST or priority dispatch; ₹0 on fleet plans" },
  { title: "Mechanic Pro plan", price: "₹399 / mo", note: "Verified badge, 5% commission and wider dispatch radius" },
  { title: "Fleet monthly plan", price: "₹199 / truck", note: "₹0 emergency fee, remote quote approval and GST invoices" },
];

export default function LandingPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)] text-[var(--margly-text-primary)]">
      <SiteHeader />

      <main className="flex-1">
        {/* Hero Section */}
        <section className="mx-auto max-w-6xl px-6 py-16 md:py-20">
          <div className="grid items-center gap-12 lg:grid-cols-12">
            <div className="lg:col-span-6">
              <h1 className="max-w-xl text-4xl font-semibold leading-tight tracking-tight text-[var(--margly-midnight-slate)] md:text-5xl">
                Highway breakdowns, fixed fast across India
              </h1>
              <p className="mt-4 max-w-lg text-base leading-relaxed text-[var(--margly-text-secondary)]">
                Dispatch verified truck mechanics on NH corridors with live ETA, OTP verification, and itemized parts-plus-labour quotes.
              </p>
              <div className="mt-8 flex flex-wrap items-center gap-3">
                <Link
                  href="/sos"
                  className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-highway-orange)] px-5 py-3 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
                >
                  Request emergency mechanic
                  <ArrowRight className="h-4 w-4" strokeWidth={1.75} />
                </Link>
                <Link
                  href="/admin/dashboard"
                  className="inline-flex items-center gap-2 rounded-lg border border-[var(--margly-border)] bg-white px-5 py-3 text-sm font-medium text-[var(--margly-royal-blue)] transition-colors hover:bg-[var(--margly-pearl-canvas)]"
                >
                  Open admin ops
                </Link>
              </div>
              <p className="mt-6 text-sm text-[var(--margly-text-muted)]">
                हर मार्ग का भरोसेमंद मैकेनिक — NH-48 pilot corridor active with 1033 highway helpline support
              </p>
            </div>

            {/* Live Dispatch Preview Card */}
            <div className="lg:col-span-6">
              <Link
                href="/track/track-7b19e4"
                className="block rounded-2xl border border-[var(--margly-border)] bg-[var(--margly-midnight-slate)] p-6 text-white transition-colors hover:border-[var(--margly-highway-orange)]"
              >
                <div className="flex items-center justify-between border-b border-white/10 pb-4">
                  <div className="flex items-center gap-2">
                    <img src="/brand/margly_emblem_white.png" alt="Margly" className="h-6 w-auto" />
                    <span className="text-sm font-medium">NH-48 live job MRG-7B19E4</span>
                  </div>
                  <span className="rounded-full bg-emerald-500/20 px-2.5 py-1 text-xs font-medium text-emerald-300">
                    Mechanic accepted
                  </span>
                </div>
                <div className="mt-5 grid grid-cols-2 gap-4">
                  <div className="rounded-xl bg-white/5 p-4">
                    <p className="text-xs text-slate-400">Truck & issue</p>
                    <p className="mt-1 text-sm font-medium">RJ14GC8890 · 14-Wheeler</p>
                    <p className="mt-0.5 text-sm text-[var(--margly-highway-orange)]">Tyre burst · KM 122</p>
                  </div>
                  <div className="rounded-xl bg-white/5 p-4">
                    <p className="text-xs text-slate-400">Assigned partner</p>
                    <p className="mt-1 text-sm font-medium">Rajesh Sharma (4.8)</p>
                    <p className="mt-0.5 text-sm text-emerald-300 tabular-nums">8.4 km · ETA 14 min</p>
                  </div>
                </div>
                <div className="mt-4 flex items-center justify-between rounded-xl bg-white/5 px-4 py-3 text-sm">
                  <span className="text-slate-300">Base inspection + fleet emergency surge</span>
                  <span className="font-semibold tabular-nums">₹300 + ₹0</span>
                </div>
              </Link>
            </div>
          </div>
        </section>

        {/* How It Works Preview */}
        <section className="border-y border-[var(--margly-border)] bg-white py-16">
          <div className="mx-auto max-w-6xl px-6">
            <div className="flex flex-wrap items-end justify-between gap-4">
              <h2 className="text-2xl font-semibold tracking-tight">Three-step highway dispatch</h2>
              <Link href="/how-it-works" className="text-sm font-medium text-[var(--margly-royal-blue)] hover:underline">
                View full dispatch flow
              </Link>
            </div>
            <div className="mt-8 grid gap-6 md:grid-cols-3">
              {[
                { icon: MapPin, title: "Share GPS & issue", desc: "Driver selects truck type, issue chip, landmark side, voice note, and compressed photo." },
                { icon: Wrench, title: "Verified mechanic accepts", desc: "Wave alerts expand from 15 km to 60 km. Instant phone, WhatsApp, rating, and ETA." },
                { icon: ShieldCheck, title: "OTP & itemized quote", desc: "Start OTP confirms arrival, quote splits parts (0% commission) and labour, End OTP closes job." },
              ].map((step) => (
                <div key={step.title} className="rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-6">
                  <step.icon className="h-5 w-5 text-[var(--margly-royal-blue)]" strokeWidth={1.6} />
                  <h3 className="mt-4 text-base font-semibold">{step.title}</h3>
                  <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">{step.desc}</p>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Pricing Preview */}
        <section className="mx-auto max-w-6xl px-6 py-16">
          <div className="flex flex-wrap items-end justify-between gap-4">
            <div>
              <h2 className="text-2xl font-semibold tracking-tight">Transparent four-pillar pricing</h2>
              <p className="mt-1 text-sm text-[var(--margly-text-secondary)]">Built for Indian transport operators and independent mechanics.</p>
            </div>
            <Link href="/pricing" className="inline-flex items-center gap-2 text-sm font-medium text-[var(--margly-royal-blue)] hover:underline">
              <Truck className="h-4 w-4" strokeWidth={1.6} />
              Open commission & fleet calculator
            </Link>
          </div>
          <div className="mt-8 grid gap-4 md:grid-cols-2 lg:grid-cols-4">
            {PILLARS.map((item) => (
              <div key={item.title} className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
                <p className="text-sm text-[var(--margly-text-secondary)]">{item.title}</p>
                <p className="mt-2 text-2xl font-semibold tabular-nums text-[var(--margly-royal-blue)]">{item.price}</p>
                <p className="mt-2 text-xs leading-relaxed text-[var(--margly-text-muted)]">{item.note}</p>
              </div>
            ))}
          </div>
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
