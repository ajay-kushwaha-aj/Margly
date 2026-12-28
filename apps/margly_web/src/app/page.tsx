import Link from "next/link";
import {
  ArrowRight,
  ChevronRight,
  Clock,
  KeyRound,
  MapPin,
  PhoneCall,
  ShieldCheck,
  Smartphone,
  Truck,
  Wrench,
} from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

const ISSUE_CATEGORIES = [
  { img: "/issues/issue_tyre.png", title: "Tyre & puncture", hi: "टायर / पंचर" },
  { img: "/issues/issue_engine.png", title: "Engine & smoke", hi: "इंजन / हीटिंग" },
  { img: "/issues/issue_air_brake.png", title: "Air brake jam", hi: "एयर ब्रेक" },
  { img: "/issues/issue_battery.png", title: "Battery jump", hi: "बैटरी डाउन" },
  { img: "/issues/issue_clutch.png", title: "Clutch & gear", hi: "क्लच / गियर" },
  { img: "/issues/issue_electrical.png", title: "Electrical fault", hi: "इलेक्ट्रिकल" },
  { img: "/issues/issue_fuel.png", title: "Diesel empty", hi: "डीज़ल ख़त्म" },
  { img: "/issues/issue_towing.png", title: "Highway towing", hi: "टोइंग सेवा" },
];

const WORKFLOW_STEPS = [
  {
    step: "01",
    title: "Share GPS, lane & issue",
    desc: "Pick vehicle, carriageway direction, problem icon, voice note, and a compressed photo built for low-2G highway stretches.",
    img: "/onboarding/onboarding_1_sos.jpg",
  },
  {
    step: "02",
    title: "Verified partner accepts",
    desc: "Wave alerts expand automatically from 15 km to 35 km and 60 km. Call or WhatsApp your mechanic directly with live ETA.",
    img: "/onboarding/onboarding_2_dispatch.jpg",
  },
  {
    step: "03",
    title: "Dual OTP & itemized quote",
    desc: "Start OTP verifies arrival. Approve parts (0% commission) and labour separately before work starts. End OTP closes the job.",
    img: "/onboarding/onboarding_3_quote_otp.jpg",
  },
];

const PRICING_PILLARS = [
  {
    label: "Booking commission",
    value: "10% / 5%",
    detail: "Applied on labour and inspection only; 0% on spare parts",
  },
  {
    label: "Emergency / night SOS",
    value: "₹299",
    detail: "22:00–06:00 IST priority dispatch; ₹0 on active fleet plans",
  },
  {
    label: "Mechanic Pro plan",
    value: "₹399 / mo",
    detail: "Verified badge, 5% commission and wider alert priority",
  },
  {
    label: "Fleet monthly plan",
    value: "₹199 / truck",
    detail: "Zero emergency surge, remote approvals and GST invoices",
  },
];

const CORRIDORS = [
  { code: "NH-48", stretch: "Delhi – Jaipur – Gurugram", status: "Pilot active" },
  { code: "NH-44", stretch: "North–South Freight Corridor", status: "Expansion queue" },
  { code: "NH-19", stretch: "Delhi – Kanpur – Kolkata", status: "Expansion queue" },
  { code: "NH-16", stretch: "East Coast Industrial Belt", status: "Planned" },
];

const HOME_FAQS = [
  {
    q: "How does Margly prevent hidden charges on the highway?",
    a: "Every repair beyond base inspection requires an itemized parts-and-labour quote approved by the driver or fleet owner before work begins.",
  },
  {
    q: "Do mechanics pay commission on spare parts?",
    a: "No. Margly charges 0% commission on spare parts so workshops share fair prices without platform bypass pressure.",
  },
  {
    q: "What happens if the mechanic tries to mark arrival remotely?",
    a: "Arrival is locked behind a 4-digit Start OTP shown only to the driver or fleet manager. End OTP closes completion.",
  },
];

export default function LandingPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)] text-[var(--margly-text-primary)]">
      <SiteHeader dark />

      <main className="flex-1">
        {/* Cinematic Highway Hero */}
        <section className="relative overflow-hidden bg-[var(--margly-midnight-slate)]">
          <div
            className="absolute inset-0"
            style={{
              background:
                "radial-gradient(circle at 82% 45%, rgba(255, 87, 34, 0.22) 0%, rgba(10, 36, 99, 0.65) 42%, rgba(11, 21, 43, 1) 78%)",
            }}
            aria-hidden="true"
          />
          <svg
            className="pointer-events-none absolute inset-0 h-full w-full opacity-[0.14]"
            viewBox="0 0 1440 700"
            fill="none"
            preserveAspectRatio="xMidYMid slice"
            aria-hidden="true"
          >
            <path d="M980 700 L1180 0" stroke="#ffffff" strokeWidth="1.5" />
            <path d="M1380 700 L1220 0" stroke="#ffffff" strokeWidth="1.5" />
            <path d="M1180 700 L1200 0" stroke="#FF5722" strokeWidth="2" strokeDasharray="18 18" />
            <circle cx="1192" cy="240" r="140" stroke="#ffffff" strokeWidth="1" strokeDasharray="4 8" />
            <circle cx="1192" cy="240" r="240" stroke="#ffffff" strokeWidth="0.8" strokeDasharray="4 10" />
            <path d="M0 540 H1440" stroke="#94A3B8" strokeWidth="0.7" />
            <path d="M0 420 H1440" stroke="#94A3B8" strokeWidth="0.5" />
            <path d="M0 300 H1440" stroke="#94A3B8" strokeWidth="0.4" />
          </svg>
          <div className="margly-hero-scrim absolute inset-0" aria-hidden="true" />

          <div className="relative mx-auto flex min-h-[600px] max-w-6xl items-center px-6 py-20 lg:min-h-[660px]">
            <div className="grid w-full items-center gap-12 lg:grid-cols-12">
              <div className="margly-fade-in lg:col-span-7">
                <h1 className="max-w-xl text-4xl font-semibold leading-[1.1] tracking-tight text-white md:text-5xl lg:text-[56px]">
                  Highway breakdowns, fixed fast across India
                </h1>
                <p className="mt-5 max-w-lg text-base leading-relaxed text-slate-200 md:text-lg">
                  Dispatch KYC-verified truck mechanics with live ETA, dual OTP
                  protection, and itemized parts-plus-labour quotes.
                </p>

                <div className="mt-8 flex flex-wrap items-center gap-3">
                  <Link
                    href="/sos"
                    className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-highway-orange)] px-6 py-3.5 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
                  >
                    Request emergency mechanic
                    <ArrowRight className="h-4 w-4" strokeWidth={1.75} />
                  </Link>
                  <Link
                    href="/track/track-7b19e4"
                    className="inline-flex items-center gap-2 rounded-lg border border-white/25 bg-white/10 px-6 py-3.5 text-sm font-medium text-white backdrop-blur-sm transition-colors hover:bg-white/20"
                  >
                    View live tracking demo
                  </Link>
                </div>

                <div className="mt-10 flex flex-wrap items-center gap-x-6 gap-y-3 border-t border-white/15 pt-6 text-sm text-slate-300">
                  <span className="inline-flex items-center gap-2">
                    <ShieldCheck className="h-4 w-4 text-[var(--margly-emerald)]" strokeWidth={1.75} />
                    Verified mechanic KYC
                  </span>
                  <span className="inline-flex items-center gap-2">
                    <KeyRound className="h-4 w-4 text-[var(--margly-emerald)]" strokeWidth={1.75} />
                    Dual OTP arrival & close
                  </span>
                  <a
                    href="tel:1033"
                    className="inline-flex items-center gap-2 text-red-200 transition-colors hover:text-white"
                  >
                    <PhoneCall className="h-4 w-4" strokeWidth={1.75} />
                    NHAI helpline 1033
                  </a>
                </div>
              </div>

              {/* Compact Floating Dispatch Status Card */}
              <div className="lg:col-span-5">
                <Link
                  href="/track/track-7b19e4"
                  className="block rounded-2xl border border-white/20 bg-[#0B152B]/85 p-6 text-white shadow-xl backdrop-blur-md transition-colors hover:border-[#FF5722]"
                >
                  <div className="flex items-center justify-between border-b border-white/10 pb-4">
                    <div className="flex items-center gap-2.5">
                      <img
                        src="/brand/margly_emblem_white.png"
                        alt="Margly"
                        className="h-6 w-auto"
                      />
                      <span className="text-sm font-medium">
                        Sample job MRG-7B19E4
                      </span>
                    </div>
                    <span className="rounded-md bg-emerald-500/20 px-2.5 py-1 text-xs font-medium text-emerald-300">
                      Accepted
                    </span>
                  </div>

                  <div className="mt-5 grid grid-cols-2 gap-4 text-sm">
                    <div>
                      <p className="text-xs text-slate-400">Vehicle & problem</p>
                      <p className="mt-1 font-medium tabular-nums">RJ14GC8890</p>
                      <p className="mt-0.5 text-xs text-orange-300">
                        Tyre burst · NH-48 KM 122
                      </p>
                    </div>
                    <div>
                      <p className="text-xs text-slate-400">Assigned partner</p>
                      <p className="mt-1 font-medium">Rajesh Sharma</p>
                      <p className="mt-0.5 text-xs text-emerald-300 tabular-nums">
                        8.4 km away · ETA 14 min
                      </p>
                    </div>
                  </div>

                  <div className="mt-5 flex items-center justify-between rounded-xl border border-white/10 bg-white/5 px-4 py-3 text-sm">
                    <span className="text-slate-300">Inspection + night surge</span>
                    <span className="font-semibold tabular-nums">₹300 + ₹0</span>
                  </div>
                </Link>
              </div>
            </div>
          </div>
        </section>

        {/* Breakdown Issue Grid (Real 3D Renders) */}
        <section className="mx-auto max-w-6xl px-6 py-20">
          <div className="flex flex-wrap items-end justify-between gap-4">
            <div className="max-w-xl">
              <h2 className="text-2xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-3xl">
                Every commercial breakdown covered
              </h2>
              <p className="mt-2 text-sm text-[var(--margly-text-secondary)]">
                Clear visual categories so drivers can request the right specialist in seconds, even at night.
              </p>
            </div>
            <Link
              href="/sos"
              className="inline-flex items-center gap-1.5 text-sm font-medium text-[var(--margly-royal-blue)] transition-colors hover:text-[var(--margly-highway-orange)]"
            >
              Start a breakdown request
              <ChevronRight className="h-4 w-4" strokeWidth={1.75} />
            </Link>
          </div>

          <div className="mt-10 grid grid-cols-2 gap-4 sm:grid-cols-4">
            {ISSUE_CATEGORIES.map((item) => (
              <Link
                key={item.title}
                href="/sos"
                className="group flex flex-col items-center rounded-2xl border border-[var(--margly-border)] bg-white p-6 text-center transition-colors hover:border-[var(--margly-royal-blue)]"
              >
                <div className="flex h-20 w-20 items-center justify-center rounded-2xl bg-[var(--margly-pearl-canvas)]">
                  <img
                    src={item.img}
                    alt={item.title}
                    className="h-16 w-16 object-contain transition-transform duration-200 group-hover:-translate-y-0.5"
                  />
                </div>
                <p className="mt-4 text-sm font-semibold text-[var(--margly-midnight-slate)]">
                  {item.title}
                </p>
                <p className="mt-0.5 text-xs text-[var(--margly-text-muted)]">
                  {item.hi}
                </p>
              </Link>
            ))}
          </div>
        </section>

        {/* Three-Step Dispatch Workflow with Product Visuals */}
        <section className="border-y border-[var(--margly-border)] bg-white py-20">
          <div className="mx-auto max-w-6xl px-6">
            <div className="flex flex-wrap items-end justify-between gap-4">
              <div className="max-w-xl">
                <h2 className="text-2xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-3xl">
                  From roadside SOS to verified close
                </h2>
                <p className="mt-2 text-sm text-[var(--margly-text-secondary)]">
                  Built around dual OTP handshakes and opposite-lane carriageway awareness.
                </p>
              </div>
              <Link
                href="/how-it-works"
                className="inline-flex items-center gap-1.5 text-sm font-medium text-[var(--margly-royal-blue)] transition-colors hover:text-[var(--margly-highway-orange)]"
              >
                Explore full dispatch flow
                <ChevronRight className="h-4 w-4" strokeWidth={1.75} />
              </Link>
            </div>

            <div className="mt-12 grid gap-8 md:grid-cols-3">
              {WORKFLOW_STEPS.map((s) => (
                <div
                  key={s.step}
                  className="flex flex-col overflow-hidden rounded-2xl border border-[var(--margly-border)] bg-white shadow-sm"
                >
                  <div className="flex h-60 items-center justify-center overflow-hidden bg-[#0E1624]">
                    <img
                      src={s.img}
                      alt={s.title}
                      className="h-full w-full object-contain"
                    />
                  </div>
                  <div className="flex-1 p-6">
                    <p className="text-xs font-semibold tabular-nums text-[var(--margly-highway-orange)]">
                      Step {s.step}
                    </p>
                    <h3 className="mt-2 text-lg font-semibold text-[var(--margly-midnight-slate)]">
                      {s.title}
                    </h3>
                    <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
                      {s.desc}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Dual App Ecosystem Showcase (Driver & Partner) */}
        <section className="mx-auto max-w-6xl px-6 py-20">
          <div className="max-w-xl">
            <h2 className="text-2xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-3xl">
              Two purpose-built apps, one dispatch network
            </h2>
            <p className="mt-2 text-sm text-[var(--margly-text-secondary)]">
              Dedicated mobile experiences for drivers, fleet owners, and highway repair workshops.
            </p>
          </div>

          <div className="mt-10 grid gap-8 lg:grid-cols-2">
            <div className="flex flex-col overflow-hidden rounded-2xl border border-[var(--margly-border)] bg-white shadow-sm">
              <div className="overflow-hidden border-b border-[var(--margly-border)] bg-[#EEF2F7]">
                <img
                  src="/showcase/driver_app_3d.jpg"
                  alt="Margly Driver & Fleet App 3D preview"
                  className="aspect-[16/9] w-full object-cover"
                />
              </div>
              <div className="flex flex-1 flex-col p-7">
                <div className="flex items-center gap-2 text-sm font-semibold text-[#0A2463]">
                  <Smartphone className="h-4 w-4" strokeWidth={1.75} />
                  Margly Driver & Fleet App
                </div>
                <h3 className="mt-2 text-xl font-semibold tracking-tight text-[#0F172A]">
                  One-tap SOS built for highway drivers & owners
                </h3>
                <p className="mt-2 flex-1 text-sm leading-relaxed text-[#475569]">
                  Bilingual Hindi/English requests, saved vehicle dropdown with color and photo, live tracking link sharing, and downloadable A4 GST invoices.
                </p>
                <div className="mt-6 flex flex-wrap gap-3">
                  <Link
                    href="/sos"
                    className="rounded-lg bg-[#0A2463] px-5 py-2.5 text-sm font-medium text-white hover:bg-[#0B152B]"
                  >
                    Try web SOS
                  </Link>
                  <Link
                    href="/fleet"
                    className="rounded-lg border border-[#CBD5E1] px-5 py-2.5 text-sm font-medium text-[#0A2463] hover:bg-[#F5F7FA]"
                  >
                    Fleet portal
                  </Link>
                </div>
              </div>
            </div>

            <div className="flex flex-col overflow-hidden rounded-2xl border border-[var(--margly-border)] bg-white shadow-sm">
              <div className="overflow-hidden border-b border-[var(--margly-border)] bg-[#EEF2F7]">
                <img
                  src="/showcase/partner_app_3d.jpg"
                  alt="Margly Partner Mechanic App 3D preview"
                  className="aspect-[16/9] w-full object-cover"
                />
              </div>
              <div className="flex flex-1 flex-col p-7">
                <div className="flex items-center gap-2 text-sm font-semibold text-[#FF5722]">
                  <Wrench className="h-4 w-4" strokeWidth={1.75} />
                  Margly Partner Mechanic App
                </div>
                <h3 className="mt-2 text-xl font-semibold tracking-tight text-[#0F172A]">
                  Verified workshop jobs with 0% parts commission
                </h3>
                <p className="mt-2 flex-1 text-sm leading-relaxed text-[#475569]">
                  Loud alarm-stream SOS siren alerts, itemized quote builder, job-by-job payout ledger, fake-GPS shield, and Pro priority dispatch.
                </p>
                <div className="mt-6 flex flex-wrap gap-3">
                  <Link
                    href="/mechanics"
                    className="rounded-lg bg-[#FF5722] px-5 py-2.5 text-sm font-medium text-white hover:bg-[#E64A19]"
                  >
                    Join as mechanic
                  </Link>
                  <Link
                    href="/pricing"
                    className="rounded-lg border border-[#CBD5E1] px-5 py-2.5 text-sm font-medium text-[#0A2463] hover:bg-[#F5F7FA]"
                  >
                    Commission math
                  </Link>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Transparent Pricing & Corridor Coverage Split */}
        <section className="border-y border-[var(--margly-border)] bg-white py-20">
          <div className="mx-auto max-w-6xl px-6">
            <div className="grid gap-12 lg:grid-cols-12">
              <div className="lg:col-span-7">
                <div className="flex flex-wrap items-end justify-between gap-3">
                  <h2 className="text-2xl font-semibold tracking-tight text-[var(--margly-midnight-slate)]">
                    Transparent four-pillar pricing
                  </h2>
                  <Link
                    href="/pricing"
                    className="inline-flex items-center gap-1 text-sm font-medium text-[var(--margly-royal-blue)] hover:underline"
                  >
                    <Truck className="h-4 w-4" strokeWidth={1.6} />
                    Open calculator
                  </Link>
                </div>
                <div className="mt-6 grid gap-4 sm:grid-cols-2">
                  {PRICING_PILLARS.map((item) => (
                    <div
                      key={item.label}
                      className="rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-5"
                    >
                      <p className="text-sm text-[var(--margly-text-secondary)]">
                        {item.label}
                      </p>
                      <p className="mt-2 text-2xl font-semibold tabular-nums text-[var(--margly-royal-blue)]">
                        {item.value}
                      </p>
                      <p className="mt-2 text-xs leading-relaxed text-[var(--margly-text-muted)]">
                        {item.detail}
                      </p>
                    </div>
                  ))}
                </div>
              </div>

              <div className="lg:col-span-5">
                <div className="flex items-end justify-between gap-3">
                  <h2 className="text-2xl font-semibold tracking-tight text-[var(--margly-midnight-slate)]">
                    Corridor rollout
                  </h2>
                  <Link
                    href="/about"
                    className="text-sm font-medium text-[var(--margly-royal-blue)] hover:underline"
                  >
                    About Margly
                  </Link>
                </div>
                <div className="mt-6 divide-y divide-[var(--margly-border)] rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)]">
                  {CORRIDORS.map((c) => (
                    <div
                      key={c.code}
                      className="flex items-center justify-between gap-4 px-5 py-4"
                    >
                      <div>
                        <p className="text-sm font-semibold text-[var(--margly-midnight-slate)]">
                          {c.code}
                        </p>
                        <p className="text-xs text-[var(--margly-text-muted)]">
                          {c.stretch}
                        </p>
                      </div>
                      <span
                        className={`rounded-md px-2.5 py-1 text-xs font-medium ${
                          c.status === "Pilot active"
                            ? "bg-emerald-100 text-[var(--margly-emerald-ink)]"
                            : "bg-slate-200/80 text-[var(--margly-text-secondary)]"
                        }`}
                      >
                        {c.status}
                      </span>
                    </div>
                  ))}
                </div>
                <p className="mt-3 flex items-center gap-1.5 text-xs text-[var(--margly-text-muted)]">
                  <Clock className="h-3.5 w-3.5" strokeWidth={1.6} />
                  Live dispatch availability expands wave by wave as workshops complete KYC.
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Compact FAQ Preview */}
        <section className="mx-auto max-w-6xl px-6 py-20">
          <div className="flex flex-wrap items-end justify-between gap-4">
            <h2 className="text-2xl font-semibold tracking-tight text-[var(--margly-midnight-slate)]">
              Common questions
            </h2>
            <Link
              href="/faq"
              className="inline-flex items-center gap-1 text-sm font-medium text-[var(--margly-royal-blue)] hover:underline"
            >
              Read all FAQs
              <ChevronRight className="h-4 w-4" strokeWidth={1.75} />
            </Link>
          </div>
          <div className="mt-8 grid gap-5 md:grid-cols-3">
            {HOME_FAQS.map((item) => (
              <div
                key={item.q}
                className="rounded-xl border border-[var(--margly-border)] bg-white p-6"
              >
                <h3 className="text-base font-semibold text-[var(--margly-midnight-slate)]">
                  {item.q}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
                  {item.a}
                </p>
              </div>
            ))}
          </div>
        </section>

        {/* Final Call to Action */}
        <section className="mx-auto max-w-6xl px-6 pb-20">
          <div className="flex flex-col items-start justify-between gap-6 rounded-2xl bg-[var(--margly-royal-blue)] p-8 text-white md:flex-row md:items-center md:p-12">
            <div className="max-w-xl">
              <h2 className="text-2xl font-semibold tracking-tight md:text-3xl">
                Ready to keep your fleet moving?
              </h2>
              <p className="mt-2 text-sm leading-relaxed text-slate-200">
                Raise an instant SOS dispatch, onboard your workshop, or explore the RBAC-secured Admin Command Center.
              </p>
            </div>
            <div className="flex flex-wrap gap-3">
              <Link
                href="/sos"
                className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-highway-orange)] px-5 py-3 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
              >
                <MapPin className="h-4 w-4" strokeWidth={1.75} />
                Request SOS
              </Link>
              <Link
                href="/admin/dashboard"
                className="rounded-lg border border-white/25 bg-white/10 px-5 py-3 text-sm font-medium text-white transition-colors hover:bg-white/20"
              >
                Admin ops
              </Link>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
