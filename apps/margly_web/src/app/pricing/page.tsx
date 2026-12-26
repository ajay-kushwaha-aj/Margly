"use client";

import Link from "next/link";
import { useState } from "react";
import { Calculator, CheckCircle2 } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";
import { formatINR } from "@/lib/margly-data";

const PLANS = [
  {
    name: "Standard Driver SOS",
    price: "₹300",
    sub: "Base inspection fee per job",
    features: ["Auto GPS + highway landmark pin", "Live ETA, rating, call & WhatsApp", "Dual OTP & itemized quote approval", "GST invoice history"],
    cta: { href: "/sos", label: "Request SOS" },
  },
  {
    name: "Emergency / Night SOS",
    price: "+₹299",
    sub: "22:00 – 06:00 IST or priority",
    features: ["Priority Wave 1 radius alert", "Admin SOS bell escalation > 3 min", "NHAI 1033 safety support", "₹0 automatically on active fleet plans"],
    cta: { href: "/sos", label: "Book priority SOS" },
  },
  {
    name: "Mechanic Pro Partner",
    price: "₹399/mo",
    sub: "5% commission (vs 10% free)",
    features: ["0% commission on spare parts", "Verified PRO badge on driver app", "Wider 45 km priority alert radius", "Monthly GST & payout ledger"],
    cta: { href: "/mechanics", label: "Join as partner" },
  },
  {
    name: "Fleet B2B Monthly",
    price: "₹199/truck",
    sub: "Centralized fleet protection",
    features: ["₹0 emergency / night surge fee", "Remote office quote approval", "Bulk CSV truck onboarding", "Monthly consolidated GST invoice"],
    cta: { href: "/fleet", label: "Open fleet portal" },
  },
];

export default function PricingPage() {
  const [jobsPerMonth, setJobsPerMonth] = useState(12);
  const [avgLabour, setAvgLabour] = useState(1100);
  const [fleetTrucks, setFleetTrucks] = useState(25);
  const [monthlyNightCalls, setMonthlyNightCalls] = useState(18);

  const freeComm = Math.round(jobsPerMonth * avgLabour * 0.1);
  const proComm = Math.round(jobsPerMonth * avgLabour * 0.05) + 399;
  const mechSavings = Math.max(0, freeComm - proComm);

  const payPerSurge = monthlyNightCalls * 299;
  const fleetPlanCost = fleetTrucks * 199;

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-6xl flex-1 space-y-12 px-6 py-12">
        <div className="max-w-2xl">
          <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-4xl">
            Transparent four-pillar pricing
          </h1>
          <p className="mt-3 text-base text-[var(--margly-text-secondary)]">
            Spare parts always carry 0% platform commission so mechanics never bypass the platform.
          </p>
        </div>

        <div className="grid gap-5 md:grid-cols-2 lg:grid-cols-4">
          {PLANS.map((plan) => (
            <div key={plan.name} className="flex flex-col rounded-xl border border-[var(--margly-border)] bg-white p-6">
              <p className="text-sm font-medium text-[var(--margly-text-secondary)]">{plan.name}</p>
              <p className="mt-2 text-3xl font-semibold tabular-nums text-[var(--margly-royal-blue)]">{plan.price}</p>
              <p className="mt-1 text-xs text-[var(--margly-text-muted)]">{plan.sub}</p>
              <ul className="mt-5 flex-1 space-y-2.5 text-sm text-[var(--margly-text-secondary)]">
                {plan.features.map((f) => (
                  <li key={f} className="flex items-start gap-2">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-[var(--margly-emerald)]" strokeWidth={1.75} />
                    <span>{f}</span>
                  </li>
                ))}
              </ul>
              <Link
                href={plan.cta.href}
                className="mt-6 rounded-lg bg-[var(--margly-royal-blue)] py-2.5 text-center text-sm font-medium text-white transition-colors hover:bg-[#081d52]"
              >
                {plan.cta.label}
              </Link>
            </div>
          ))}
        </div>

        {/* Interactive Calculators */}
        <section className="grid gap-6 lg:grid-cols-2">
          <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6">
            <div className="flex items-center gap-2">
              <Calculator className="h-5 w-5 text-[var(--margly-royal-blue)]" strokeWidth={1.6} />
              <h2 className="text-lg font-semibold">Mechanic Pro savings estimator</h2>
            </div>
            <div className="mt-5 space-y-4 text-sm">
              <label className="block">
                <span className="flex justify-between">
                  <span>Jobs completed per month</span>
                  <span className="font-semibold tabular-nums">{jobsPerMonth}</span>
                </span>
                <input type="range" min={2} max={40} value={jobsPerMonth} onChange={(e) => setJobsPerMonth(Number(e.target.value))} className="mt-2 w-full accent-[#0a2463]" />
              </label>
              <label className="block">
                <span className="flex justify-between">
                  <span>Avg. labour + inspection per job</span>
                  <span className="font-semibold tabular-nums">{formatINR(avgLabour)}</span>
                </span>
                <input type="range" min={500} max={3500} step={100} value={avgLabour} onChange={(e) => setAvgLabour(Number(e.target.value))} className="mt-2 w-full accent-[#0a2463]" />
              </label>
            </div>
            <div className="mt-6 grid grid-cols-3 gap-3 rounded-xl bg-[var(--margly-pearl-canvas)] p-4 text-center">
              <div>
                <p className="text-xs text-[var(--margly-text-muted)]">Free (10%)</p>
                <p className="mt-1 text-base font-semibold tabular-nums">{formatINR(freeComm)}</p>
              </div>
              <div>
                <p className="text-xs text-[var(--margly-text-muted)]">Pro (5% + ₹399)</p>
                <p className="mt-1 text-base font-semibold tabular-nums">{formatINR(proComm)}</p>
              </div>
              <div>
                <p className="text-xs text-[var(--margly-emerald-ink)]">Net savings</p>
                <p className="mt-1 text-base font-semibold tabular-nums text-[var(--margly-emerald-ink)]">{formatINR(mechSavings)}</p>
              </div>
            </div>
          </div>

          <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6">
            <div className="flex items-center gap-2">
              <Calculator className="h-5 w-5 text-[var(--margly-highway-orange)]" strokeWidth={1.6} />
              <h2 className="text-lg font-semibold">Fleet plan cost preview</h2>
            </div>
            <div className="mt-5 space-y-4 text-sm">
              <label className="block">
                <span className="flex justify-between">
                  <span>Active trucks in fleet</span>
                  <span className="font-semibold tabular-nums">{fleetTrucks}</span>
                </span>
                <input type="range" min={5} max={150} value={fleetTrucks} onChange={(e) => setFleetTrucks(Number(e.target.value))} className="mt-2 w-full accent-[#ff5722]" />
              </label>
              <label className="block">
                <span className="flex justify-between">
                  <span>Night / emergency breakdowns per month</span>
                  <span className="font-semibold tabular-nums">{monthlyNightCalls}</span>
                </span>
                <input type="range" min={2} max={60} value={monthlyNightCalls} onChange={(e) => setMonthlyNightCalls(Number(e.target.value))} className="mt-2 w-full accent-[#ff5722]" />
              </label>
            </div>
            <div className="mt-6 grid grid-cols-2 gap-3 rounded-xl bg-[var(--margly-pearl-canvas)] p-4 text-center">
              <div>
                <p className="text-xs text-[var(--margly-text-muted)]">Fleet plan (₹199/truck)</p>
                <p className="mt-1 text-lg font-semibold tabular-nums text-[var(--margly-royal-blue)]">{formatINR(fleetPlanCost)}</p>
              </div>
              <div>
                <p className="text-xs text-[var(--margly-text-muted)]">Surge fee waived</p>
                <p className="mt-1 text-lg font-semibold tabular-nums text-[var(--margly-emerald-ink)]">{formatINR(payPerSurge)}</p>
              </div>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
