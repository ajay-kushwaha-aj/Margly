"use client";

import Link from "next/link";
import { useState } from "react";
import {
  ArrowRight,
  Calculator,
  Check,
  FileText,
  Lock,
  Minus,
  ShieldCheck,
  Sparkles,
  XCircle,
} from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";
import { formatINR } from "@/lib/margly-data";

type Audience = "fleet" | "mechanic";

interface PlanDef {
  id: string;
  name: string;
  badge?: string;
  price: string;
  unit: string;
  desc: string;
  highlight?: boolean;
  features: string[];
  ctaLabel: string;
  ctaHref: string;
}

const FLEET_PLANS: PlanDef[] = [
  {
    id: "pay-per-sos",
    name: "Pay-per-SOS",
    price: "₹300",
    unit: "base inspection / job",
    desc: "Ideal for owner-drivers and occasional highway breakdowns with zero monthly commitment.",
    features: [
      "Auto GPS + opposite-lane carriageway capture",
      "Live ETA, verified mechanic call & WhatsApp",
      "4-digit Start & End OTP arrival protection",
      "Itemized parts (0% markup fee) & labour quote",
      "Downloadable A4 GST invoice PDF",
      "+₹299 night / priority surge (22:00–06:00 IST)",
    ],
    ctaLabel: "Request SOS dispatch",
    ctaHref: "/sos",
  },
  {
    id: "fleet-b2b",
    name: "Fleet B2B Monthly",
    badge: "Best for transport fleets",
    price: "₹199",
    unit: "/ truck / month",
    desc: "Predictable highway protection for 5+ commercial trucks with centralized control and zero surge fees.",
    highlight: true,
    features: [
      "₹0 emergency & night surge fee on every breakdown",
      "Remote office quote approval before work starts",
      "Bulk truck onboarding via CSV upload",
      "Live shareable tracking links with call masking",
      "Monthly consolidated GST billing & CSV export",
      "Dedicated escalation via Ops War Room",
    ],
    ctaLabel: "Open fleet portal",
    ctaHref: "/fleet",
  },
];

const MECHANIC_PLANS: PlanDef[] = [
  {
    id: "partner-free",
    name: "Partner Free",
    price: "₹0",
    unit: "/ month",
    desc: "Start accepting verified highway breakdown requests immediately with zero upfront subscription.",
    features: [
      "0% platform commission on all spare parts",
      "10% commission on labour & inspection only",
      "Loud alarm-stream SOS siren alerts",
      "Direct Google Maps navigation to driver pin",
      "Digital quote builder & UPI/cash ledger",
      "Standard 15 km dispatch alert radius",
    ],
    ctaLabel: "Join as partner",
    ctaHref: "/mechanics",
  },
  {
    id: "mechanic-pro",
    name: "Mechanic Pro",
    badge: "Most popular for workshops",
    price: "₹399",
    unit: "/ month",
    desc: "Cut your labour commission in half and win higher-value fleet breakdowns across wider corridors.",
    highlight: true,
    features: [
      "0% platform commission on all spare parts",
      "Only 5% commission on labour & inspection",
      "Verified PRO badge on driver selection card",
      "Priority dispatch across a wider 45 km radius",
      "Monthly GST statement & payout breakdown",
      "Pays for itself after just 8 average repairs",
    ],
    ctaLabel: "Upgrade to Pro",
    ctaHref: "/mechanics",
  },
];

const COMPARISON_ROWS: Array<{
  label: string;
  driver: string | boolean;
  fleet: string | boolean;
  free: string | boolean;
  pro: string | boolean;
}> = [
  { label: "Commission on spare parts", driver: "0%", fleet: "0%", free: "0%", pro: "0%" },
  { label: "Commission on labour + inspection", driver: "—", fleet: "—", free: "10%", pro: "5%" },
  { label: "Emergency / night surge (22:00–06:00)", driver: "₹299", fleet: "₹0 waived", free: "—", pro: "—" },
  { label: "Dual OTP arrival & close protection", driver: true, fleet: true, free: true, pro: true },
  { label: "Downloadable A4 GST invoice PDF", driver: true, fleet: true, free: true, pro: true },
  { label: "Remote office quote approval", driver: false, fleet: true, free: false, pro: false },
  { label: "Priority 45 km SOS alert radius", driver: false, fleet: false, free: false, pro: true },
  { label: "Verified PRO badge", driver: false, fleet: false, free: false, pro: true },
];

const PRICING_FAQS = [
  {
    q: "Are there any hidden charges on spare parts?",
    a: "No. Margly charges 0% commission on spare parts across every plan so mechanics share genuine market rates.",
  },
  {
    q: "When is the ₹299 emergency charge waived?",
    a: "Every truck registered under an active Fleet B2B Monthly plan (₹199/truck) automatically pays ₹0 emergency and night surge.",
  },
  {
    q: "Can I cancel Mechanic Pro or Fleet plans anytime?",
    a: "Yes. Subscriptions carry no lock-in contract. Cancel before your next billing cycle with zero surprise renewals.",
  },
];

function CellValue({ val }: { val: string | boolean }) {
  if (val === true) {
    return (
      <span className="inline-flex h-6 w-6 items-center justify-center rounded-full bg-emerald-50 text-[#059669]">
        <Check className="h-3.5 w-3.5" strokeWidth={2.5} />
      </span>
    );
  }
  if (val === false) {
    return (
      <span className="inline-flex h-6 w-6 items-center justify-center text-[#CBD5E1]">
        <Minus className="h-4 w-4" strokeWidth={2} />
      </span>
    );
  }
  return <span className="font-mono text-xs font-medium tabular-nums text-[#0F172A]">{val}</span>;
}

export default function PricingPage() {
  const [audience, setAudience] = useState<Audience>("fleet");
  const [jobsPerMonth, setJobsPerMonth] = useState(14);
  const [avgLabour, setAvgLabour] = useState(1200);
  const [fleetTrucks, setFleetTrucks] = useState(20);
  const [monthlyNightCalls, setMonthlyNightCalls] = useState(18);

  const plans = audience === "fleet" ? FLEET_PLANS : MECHANIC_PLANS;

  const freeComm = Math.round(jobsPerMonth * avgLabour * 0.1);
  const proComm = Math.round(jobsPerMonth * avgLabour * 0.05) + 399;
  const mechSavings = Math.max(0, freeComm - proComm);
  const maxMechBar = Math.max(freeComm, proComm, 1);

  const payPerSurge = monthlyNightCalls * 299;
  const fleetPlanCost = fleetTrucks * 199;
  const fleetDiff = payPerSurge - fleetPlanCost;
  const maxFleetBar = Math.max(payPerSurge, fleetPlanCost, 1);

  return (
    <div className="flex min-h-screen flex-col bg-[#F8FAFC]">
      <SiteHeader dark />

      <main className="flex-1">
        {/* Clean Editorial Dark Hero */}
        <section className="relative overflow-hidden bg-[#0A193A] pb-28 pt-16 text-white">
          <div
            className="pointer-events-none absolute inset-0"
            style={{
              background:
                "radial-gradient(circle at 50% 0%, rgba(255, 87, 34, 0.16) 0%, rgba(10, 25, 58, 0) 60%)",
            }}
            aria-hidden="true"
          />
          <div className="relative mx-auto max-w-4xl px-6 text-center">
            <h1 className="text-3xl font-semibold tracking-tight md:text-5xl">
              Simple, transparent pricing
            </h1>
            <p className="mx-auto mt-4 max-w-2xl text-base leading-relaxed text-slate-300">
              Built for Indian freight operators and independent highway workshops. Every plan includes{" "}
              <span className="font-semibold text-white">0% commission on spare parts</span>, dual OTP protection, and GST-ready invoices.
            </p>

            {/* Clean Audience Switcher */}
            <div className="mx-auto mt-8 inline-flex rounded-xl border border-white/15 bg-white/10 p-1 backdrop-blur-sm">
              <button
                type="button"
                onClick={() => setAudience("fleet")}
                className={`rounded-lg px-5 py-2.5 text-sm font-medium transition-colors ${
                  audience === "fleet"
                    ? "bg-white text-[#0A193A] shadow-sm"
                    : "text-slate-200 hover:text-white"
                }`}
              >
                Drivers & fleets
              </button>
              <button
                type="button"
                onClick={() => setAudience("mechanic")}
                className={`rounded-lg px-5 py-2.5 text-sm font-medium transition-colors ${
                  audience === "mechanic"
                    ? "bg-white text-[#0A193A] shadow-sm"
                    : "text-slate-200 hover:text-white"
                }`}
              >
                Workshop mechanics
              </button>
            </div>
          </div>
        </section>

        {/* Elevated Two-Card Pricing Grid (Overlapping Hero Cleanly) */}
        <section className="mx-auto -mt-16 max-w-5xl px-6">
          <div className="grid gap-6 md:grid-cols-2">
            {plans.map((plan) => {
              const isDark = Boolean(plan.highlight);
              return (
                <div
                  key={plan.id}
                  className={`relative flex flex-col rounded-2xl border p-8 transition-shadow ${
                    isDark
                      ? "border-[#0A193A] bg-[#0A193A] text-white shadow-xl"
                      : "border-[#E2E8F0] bg-white text-[#0F172A] shadow-sm"
                  }`}
                >
                  <div className="flex min-h-[28px] items-center justify-between gap-3">
                    <h2 className="text-lg font-semibold tracking-tight">
                      {plan.name}
                    </h2>
                    {plan.badge && (
                      <span className="inline-flex items-center gap-1 rounded-md bg-[#FF5722]/15 px-2.5 py-1 text-xs font-medium text-[#FF8A65]">
                        <Sparkles className="h-3 w-3" strokeWidth={1.75} />
                        {plan.badge}
                      </span>
                    )}
                  </div>

                  <p
                    className={`mt-2 min-h-[40px] text-sm leading-relaxed ${
                      isDark ? "text-slate-300" : "text-[#475569]"
                    }`}
                  >
                    {plan.desc}
                  </p>

                  <div
                    className={`mt-6 flex items-baseline gap-2 border-y py-5 ${
                      isDark ? "border-white/10" : "border-[#E2E8F0]"
                    }`}
                  >
                    <span className="text-4xl font-semibold tracking-tight tabular-nums">
                      {plan.price}
                    </span>
                    <span
                      className={`text-sm ${
                        isDark ? "text-slate-300" : "text-[#64748B]"
                      }`}
                    >
                      {plan.unit}
                    </span>
                  </div>

                  <ul className="mt-6 flex-1 space-y-3.5 text-sm">
                    {plan.features.map((feat) => (
                      <li key={feat} className="flex items-start gap-3">
                        <span
                          className={`mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded-full ${
                            isDark
                              ? "bg-emerald-500/20 text-emerald-300"
                              : "bg-emerald-50 text-[#059669]"
                          }`}
                        >
                          <Check className="h-3.5 w-3.5" strokeWidth={2.5} />
                        </span>
                        <span className={isDark ? "text-slate-200" : "text-[#334155]"}>
                          {feat}
                        </span>
                      </li>
                    ))}
                  </ul>

                  <Link
                    href={plan.ctaHref}
                    className={`mt-8 inline-flex w-full items-center justify-center gap-2 rounded-xl px-5 py-3.5 text-sm font-semibold transition-colors ${
                      isDark
                        ? "bg-[#FF5722] text-white hover:bg-[#E64A19]"
                        : "border border-[#CBD5E1] bg-white text-[#0A2463] hover:border-[#0A2463] hover:bg-[#F8FAFC]"
                    }`}
                  >
                    {plan.ctaLabel}
                    <ArrowRight className="h-4 w-4" strokeWidth={2} />
                  </Link>
                </div>
              );
            })}
          </div>

          {/* Quiet Trust Strip */}
          <div className="mt-8 grid gap-4 rounded-2xl border border-[#E2E8F0] bg-white px-6 py-5 text-xs font-medium text-[#475569] sm:grid-cols-2 lg:grid-cols-4">
            <div className="flex items-center gap-2.5">
              <ShieldCheck className="h-4 w-4 shrink-0 text-[#059669]" strokeWidth={1.75} />
              0% commission on spare parts
            </div>
            <div className="flex items-center gap-2.5">
              <FileText className="h-4 w-4 shrink-0 text-[#0A2463]" strokeWidth={1.75} />
              A4 GST invoice included
            </div>
            <div className="flex items-center gap-2.5">
              <XCircle className="h-4 w-4 shrink-0 text-[#0A2463]" strokeWidth={1.75} />
              No lock-in · Cancel anytime
            </div>
            <div className="flex items-center gap-2.5">
              <Lock className="h-4 w-4 shrink-0 text-[#059669]" strokeWidth={1.75} />
              DPDP Act 2023 & Razorpay safe
            </div>
          </div>
        </section>

        {/* Refined Interactive Cost & Savings Estimator */}
        <section className="mx-auto max-w-5xl px-6 py-16">
          <div className="mb-8 flex flex-wrap items-end justify-between gap-4">
            <div>
              <h2 className="text-2xl font-semibold tracking-tight text-[#0F172A]">
                Estimate your monthly savings
              </h2>
              <p className="mt-1 text-sm text-[#64748B]">
                Adjust sliders below to compare pay-as-you-go vs subscription economics in real time.
              </p>
            </div>
          </div>

          <div className="grid gap-6 lg:grid-cols-2">
            {/* Mechanic Savings Card */}
            <div className="flex flex-col rounded-2xl border border-[#E2E8F0] bg-white p-7 shadow-sm">
              <div className="flex items-center justify-between gap-3">
                <div className="flex items-center gap-2.5">
                  <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-[#EEF2FF] text-[#0A2463]">
                    <Calculator className="h-4 w-4" strokeWidth={1.75} />
                  </span>
                  <div>
                    <h3 className="text-base font-semibold text-[#0F172A]">
                      Mechanic Pro savings
                    </h3>
                    <p className="text-xs text-[#64748B]">Free (10%) vs Pro (5% + ₹399)</p>
                  </div>
                </div>
                <span className="rounded-md bg-emerald-50 px-2.5 py-1 font-mono text-xs font-semibold tabular-nums text-[#059669]">
                  Save {formatINR(mechSavings)}/mo
                </span>
              </div>

              <div className="mt-6 space-y-5 text-sm">
                <div>
                  <div className="mb-2 flex items-center justify-between">
                    <span className="text-[#475569]">Completed jobs / month</span>
                    <span className="rounded-md border border-[#E2E8F0] bg-[#F8FAFC] px-2.5 py-0.5 font-mono text-xs font-semibold tabular-nums text-[#0F172A]">
                      {jobsPerMonth}
                    </span>
                  </div>
                  <input
                    type="range"
                    min={2}
                    max={40}
                    value={jobsPerMonth}
                    onChange={(e) => setJobsPerMonth(Number(e.target.value))}
                    className="h-2 w-full cursor-pointer appearance-none rounded-full bg-[#E2E8F0] accent-[#0A2463]"
                  />
                </div>
                <div>
                  <div className="mb-2 flex items-center justify-between">
                    <span className="text-[#475569]">Avg. labour + inspection</span>
                    <span className="rounded-md border border-[#E2E8F0] bg-[#F8FAFC] px-2.5 py-0.5 font-mono text-xs font-semibold tabular-nums text-[#0F172A]">
                      {formatINR(avgLabour)}
                    </span>
                  </div>
                  <input
                    type="range"
                    min={500}
                    max={3500}
                    step={100}
                    value={avgLabour}
                    onChange={(e) => setAvgLabour(Number(e.target.value))}
                    className="h-2 w-full cursor-pointer appearance-none rounded-full bg-[#E2E8F0] accent-[#0A2463]"
                  />
                </div>
              </div>

              <div className="mt-6 space-y-3 rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] p-4">
                <div>
                  <div className="mb-1 flex justify-between text-xs">
                    <span className="text-[#475569]">Free plan cost (10%)</span>
                    <span className="font-mono font-semibold tabular-nums text-[#0F172A]">
                      {formatINR(freeComm)}
                    </span>
                  </div>
                  <div className="h-2 w-full overflow-hidden rounded-full bg-[#E2E8F0]">
                    <div
                      className="h-full rounded-full bg-[#94A3B8] transition-[width] duration-200"
                      style={{ width: `${Math.round((freeComm / maxMechBar) * 100)}%` }}
                    />
                  </div>
                </div>
                <div>
                  <div className="mb-1 flex justify-between text-xs">
                    <span className="font-medium text-[#0A2463]">Pro plan cost (5% + ₹399)</span>
                    <span className="font-mono font-semibold tabular-nums text-[#0A2463]">
                      {formatINR(proComm)}
                    </span>
                  </div>
                  <div className="h-2 w-full overflow-hidden rounded-full bg-[#E2E8F0]">
                    <div
                      className="h-full rounded-full bg-[#0A2463] transition-[width] duration-200"
                      style={{ width: `${Math.round((proComm / maxMechBar) * 100)}%` }}
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Fleet Surge Calculator */}
            <div className="flex flex-col rounded-2xl border border-[#E2E8F0] bg-white p-7 shadow-sm">
              <div className="flex items-center justify-between gap-3">
                <div className="flex items-center gap-2.5">
                  <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-orange-50 text-[#FF5722]">
                    <Calculator className="h-4 w-4" strokeWidth={1.75} />
                  </span>
                  <div>
                    <h3 className="text-base font-semibold text-[#0F172A]">
                      Fleet surge comparison
                    </h3>
                    <p className="text-xs text-[#64748B]">Pay-per-surge vs ₹199/truck</p>
                  </div>
                </div>
                <span
                  className={`rounded-md px-2.5 py-1 font-mono text-xs font-semibold tabular-nums ${
                    fleetDiff >= 0
                      ? "bg-emerald-50 text-[#059669]"
                      : "bg-[#F1F5F9] text-[#475569]"
                  }`}
                >
                  {fleetDiff >= 0
                    ? `Save ${formatINR(fleetDiff)}/mo`
                    : `${formatINR(Math.abs(fleetDiff))} delta`}
                </span>
              </div>

              <div className="mt-6 space-y-5 text-sm">
                <div>
                  <div className="mb-2 flex items-center justify-between">
                    <span className="text-[#475569]">Active trucks in fleet</span>
                    <span className="rounded-md border border-[#E2E8F0] bg-[#F8FAFC] px-2.5 py-0.5 font-mono text-xs font-semibold tabular-nums text-[#0F172A]">
                      {fleetTrucks}
                    </span>
                  </div>
                  <input
                    type="range"
                    min={5}
                    max={150}
                    value={fleetTrucks}
                    onChange={(e) => setFleetTrucks(Number(e.target.value))}
                    className="h-2 w-full cursor-pointer appearance-none rounded-full bg-[#E2E8F0] accent-[#FF5722]"
                  />
                </div>
                <div>
                  <div className="mb-2 flex items-center justify-between">
                    <span className="text-[#475569]">Night / emergency calls / mo</span>
                    <span className="rounded-md border border-[#E2E8F0] bg-[#F8FAFC] px-2.5 py-0.5 font-mono text-xs font-semibold tabular-nums text-[#0F172A]">
                      {monthlyNightCalls}
                    </span>
                  </div>
                  <input
                    type="range"
                    min={2}
                    max={60}
                    value={monthlyNightCalls}
                    onChange={(e) => setMonthlyNightCalls(Number(e.target.value))}
                    className="h-2 w-full cursor-pointer appearance-none rounded-full bg-[#E2E8F0] accent-[#FF5722]"
                  />
                </div>
              </div>

              <div className="mt-6 space-y-3 rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] p-4">
                <div>
                  <div className="mb-1 flex justify-between text-xs">
                    <span className="text-[#475569]">Pay-per-surge (₹299/call)</span>
                    <span className="font-mono font-semibold tabular-nums text-[#0F172A]">
                      {formatINR(payPerSurge)}
                    </span>
                  </div>
                  <div className="h-2 w-full overflow-hidden rounded-full bg-[#E2E8F0]">
                    <div
                      className="h-full rounded-full bg-[#94A3B8] transition-[width] duration-200"
                      style={{ width: `${Math.round((payPerSurge / maxFleetBar) * 100)}%` }}
                    />
                  </div>
                </div>
                <div>
                  <div className="mb-1 flex justify-between text-xs">
                    <span className="font-medium text-[#FF5722]">Fleet plan (₹199/truck)</span>
                    <span className="font-mono font-semibold tabular-nums text-[#0F172A]">
                      {formatINR(fleetPlanCost)}
                    </span>
                  </div>
                  <div className="h-2 w-full overflow-hidden rounded-full bg-[#E2E8F0]">
                    <div
                      className="h-full rounded-full bg-[#FF5722] transition-[width] duration-200"
                      style={{ width: `${Math.round((fleetPlanCost / maxFleetBar) * 100)}%` }}
                    />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Clean Feature Comparison Table */}
        <section className="border-y border-[#E2E8F0] bg-white py-16">
          <div className="mx-auto max-w-5xl px-6">
            <h2 className="text-2xl font-semibold tracking-tight text-[#0F172A]">
              Compare every plan side by side
            </h2>
            <p className="mt-1 text-sm text-[#64748B]">
              Clear pricing rules with no fine-print platform markups.
            </p>

            <div className="mt-8 overflow-x-auto rounded-2xl border border-[#E2E8F0]">
              <table className="w-full min-w-[640px] text-left text-sm">
                <thead className="border-b border-[#E2E8F0] bg-[#F8FAFC] text-xs font-semibold text-[#475569]">
                  <tr>
                    <th className="px-5 py-4">Feature</th>
                    <th className="px-4 py-4 text-center">Pay-per-SOS</th>
                    <th className="bg-[#EEF2FF] px-4 py-4 text-center text-[#0A2463]">
                      Fleet Monthly
                    </th>
                    <th className="px-4 py-4 text-center">Partner Free</th>
                    <th className="bg-[#EEF2FF] px-4 py-4 text-center text-[#0A2463]">
                      Mechanic Pro
                    </th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#E2E8F0]">
                  {COMPARISON_ROWS.map((row) => (
                    <tr key={row.label} className="hover:bg-[#F8FAFC]/60">
                      <td className="px-5 py-3.5 font-medium text-[#334155]">
                        {row.label}
                      </td>
                      <td className="px-4 py-3.5 text-center">
                        <CellValue val={row.driver} />
                      </td>
                      <td className="bg-[#EEF2FF]/40 px-4 py-3.5 text-center">
                        <CellValue val={row.fleet} />
                      </td>
                      <td className="px-4 py-3.5 text-center">
                        <CellValue val={row.free} />
                      </td>
                      <td className="bg-[#EEF2FF]/40 px-4 py-3.5 text-center">
                        <CellValue val={row.pro} />
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </section>

        {/* Billing FAQ Strip */}
        <section className="mx-auto max-w-5xl px-6 py-16">
          <div className="flex flex-wrap items-end justify-between gap-4">
            <h2 className="text-2xl font-semibold tracking-tight text-[#0F172A]">
              Billing questions
            </h2>
            <Link
              href="/faq"
              className="text-sm font-medium text-[#0A2463] hover:text-[#FF5722] hover:underline"
            >
              Read all FAQs
            </Link>
          </div>
          <div className="mt-6 grid gap-5 md:grid-cols-3">
            {PRICING_FAQS.map((f) => (
              <div
                key={f.q}
                className="rounded-2xl border border-[#E2E8F0] bg-white p-6"
              >
                <h3 className="text-sm font-semibold text-[#0F172A]">{f.q}</h3>
                <p className="mt-2 text-sm leading-relaxed text-[#64748B]">
                  {f.a}
                </p>
              </div>
            ))}
          </div>
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
