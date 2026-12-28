import Link from "next/link";
import { ArrowRight, MapPin, ShieldCheck, Truck, Wrench } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

const PRINCIPLES = [
  {
    icon: ShieldCheck,
    title: "Trust before speed",
    desc: "Every workshop passes masked Aadhaar and garage photo verification before receiving a single highway alert.",
  },
  {
    icon: Wrench,
    title: "0% commission on spare parts",
    desc: "Mechanics keep full margin on parts so drivers get fair itemized quotes instead of hidden markups.",
  },
  {
    icon: Truck,
    title: "Built for real highway conditions",
    desc: "Low-2G image compression, Hindi/English screens, loud alarm-stream sirens, and opposite-lane direction capture.",
  },
];

export default function AboutPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-6xl flex-1 space-y-16 px-6 py-14">
        <section className="grid items-center gap-10 lg:grid-cols-12">
          <div className="lg:col-span-7">
            <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-5xl">
              Reliable repair infrastructure for India&apos;s freight highways
            </h1>
            <p className="mt-4 max-w-xl text-base leading-relaxed text-[var(--margly-text-secondary)]">
              Every highway breakdown leaves drivers guessing prices and fleet owners waiting in the dark. Margly brings verified workshops, live ETA tracking, dual OTP handshakes, and GST billing into one calm platform.
            </p>
            <div className="mt-8 flex flex-wrap gap-3">
              <Link
                href="/mechanics"
                className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-highway-orange)] px-5 py-3 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
              >
                Partner with Margly
                <ArrowRight className="h-4 w-4" strokeWidth={1.75} />
              </Link>
              <Link
                href="/contact"
                className="rounded-lg border border-[var(--margly-border)] bg-white px-5 py-3 text-sm font-medium text-[var(--margly-royal-blue)] transition-colors hover:bg-[var(--margly-pearl-canvas)]"
              >
                Contact our team
              </Link>
            </div>
          </div>
          <div className="lg:col-span-5">
            <div className="overflow-hidden rounded-2xl border border-[var(--margly-border)] bg-white shadow-sm">
              <div className="bg-[#0E1624]">
                <img
                  src="/onboarding/onboarding_4_fleet_map.jpg"
                  alt="Margly corridor operations overview"
                  className="mx-auto h-72 w-full object-contain"
                />
              </div>
              <div className="flex items-center justify-between border-t border-[var(--margly-border)] px-6 py-4 text-xs text-[var(--margly-text-muted)]">
                <span className="inline-flex items-center gap-1.5">
                  <MapPin className="h-3.5 w-3.5 text-[var(--margly-highway-orange)]" />
                  Pilot corridor: NH-48
                </span>
                <span>हर मार्ग का भरोसेमंद मैकेनिक</span>
              </div>
            </div>
          </div>
        </section>

        <section className="grid gap-6 md:grid-cols-3">
          {PRINCIPLES.map((p) => (
            <div
              key={p.title}
              className="rounded-2xl border border-[var(--margly-border)] bg-white p-6"
            >
              <p.icon className="h-5 w-5 text-[var(--margly-royal-blue)]" strokeWidth={1.75} />
              <h2 className="mt-4 text-lg font-semibold text-[var(--margly-midnight-slate)]">
                {p.title}
              </h2>
              <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
                {p.desc}
              </p>
            </div>
          ))}
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
