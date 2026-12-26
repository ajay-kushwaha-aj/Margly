"use client";

import Link from "next/link";
import { useState } from "react";
import { ArrowRight, CheckCircle2, MapPin, ShieldCheck, Truck, Wrench } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

type RoleTab = "driver" | "mechanic" | "fleet";

const FLOW_STEPS: Record<RoleTab, Array<{ title: string; detail: string; meta: string }>> = {
  driver: [
    { title: "Pin truck location & side", detail: "Auto GPS captures exact latitude/longitude while you add NH landmark, KM stone, and carriageway side.", meta: "Step 1 · 15 sec" },
    { title: "Pick issue & record voice note", detail: "Select tyre, engine, air brake, battery or towing; add a short Hindi/English voice note and compressed photo.", meta: "Step 2 · Low 2G friendly" },
    { title: "Instant mechanic card & OTP", detail: "As soon as a partner accepts, see mobile number (Call + WhatsApp), ETA, rating, base fee, and Start OTP.", meta: "Step 3 · Transparent" },
    { title: "Approve quote & pay", detail: "Verify itemized parts (0% commission) and labour, share End OTP after repair, pay via UPI/cash, get GST invoice.", meta: "Step 4 · Protected" },
  ],
  mechanic: [
    { title: "Go online on Margly Partner", detail: "Toggle availability online; background GPS heartbeat ensures you receive accurate nearby SOS alerts.", meta: "Step 1 · Verified KYC" },
    { title: "Accept high-urgency SOS", detail: "Full-screen alert shows truck type, issue, voice note, distance and payout preview with Accept/Decline.", meta: "Step 2 · Atomic lock" },
    { title: "Navigate & verify Start OTP", detail: "Open free Google Maps directions to the truck and enter the driver's 4-digit Start OTP on arrival.", meta: "Step 3 · Free maps" },
    { title: "Quote, repair & earn", detail: "Send itemized parts + labour quote, complete repair, verify End OTP, and track net payout or Pro 5% savings.", meta: "Step 4 · 0% on parts" },
  ],
  fleet: [
    { title: "Register trucks in bulk", detail: "Add your fleet once via CSV upload and activate the ₹199/truck/month plan for ₹0 emergency surge fees.", meta: "Step 1 · Centralized" },
    { title: "Live breakdown visibility", detail: "Watch active breakdowns, assigned mechanics, live ETA and driver tracking links from one web dashboard.", meta: "Step 2 · Real-time" },
    { title: "Remote quote approval", detail: "Approve or reject mechanic repair quotes directly from your office before work begins on the highway.", meta: "Step 3 · Cost control" },
    { title: "Consolidated GST invoicing", detail: "Download compliant monthly GST invoices and repair histories for every vehicle registration number.", meta: "Step 4 · Audit ready" },
  ],
};

const WAVES = [
  { wave: "Wave 1", radius: "0 – 15 km", timing: "0 – 90 sec", note: "Alerts nearest online, KYC-verified mechanics with fresh GPS heartbeat." },
  { wave: "Wave 2", radius: "15 – 35 km", timing: "90 – 180 sec", note: "Expands radius automatically if no mechanic accepts in Wave 1." },
  { wave: "Wave 3", radius: "35 – 60 km", timing: "180+ sec", note: "Expands to highway corridor workshops and alerts the Admin Ops bell for manual override." },
];

export default function HowItWorksPage() {
  const [role, setRole] = useState<RoleTab>("driver");

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-6xl flex-1 space-y-12 px-6 py-12">
        <div className="max-w-2xl">
          <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-4xl">
            How Margly dispatches highway truck mechanics
          </h1>
          <p className="mt-3 text-base leading-relaxed text-[var(--margly-text-secondary)]">
            Every breakdown moves through smart radius expansion, atomic job acceptance, dual OTP verification, and itemized billing.
          </p>
        </div>

        {/* Role Tabs */}
        <div className="space-y-6">
          <div className="inline-flex rounded-xl border border-[var(--margly-border)] bg-white p-1 text-sm font-medium">
            {([
              { id: "driver", label: "For drivers", icon: MapPin },
              { id: "mechanic", label: "For mechanics", icon: Wrench },
              { id: "fleet", label: "For fleet owners", icon: Truck },
            ] as const).map((tab) => (
              <button
                key={tab.id}
                type="button"
                onClick={() => setRole(tab.id)}
                className={`inline-flex items-center gap-2 rounded-lg px-4 py-2 transition-colors ${
                  role === tab.id
                    ? "bg-[var(--margly-royal-blue)] text-white"
                    : "text-[var(--margly-text-secondary)] hover:bg-[var(--margly-pearl-canvas)]"
                }`}
              >
                <tab.icon className="h-4 w-4" strokeWidth={1.6} />
                {tab.label}
              </button>
            ))}
          </div>

          <div className="grid gap-4 md:grid-cols-2">
            {FLOW_STEPS[role].map((step) => (
              <div key={step.title} className="rounded-xl border border-[var(--margly-border)] bg-white p-6">
                <p className="text-xs font-medium text-[var(--margly-highway-orange)]">{step.meta}</p>
                <h2 className="mt-2 text-lg font-semibold">{step.title}</h2>
                <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">{step.detail}</p>
              </div>
            ))}
          </div>
        </div>

        {/* Smart Radius Waves */}
        <section className="rounded-2xl border border-[var(--margly-border)] bg-white p-8">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="text-xl font-semibold">Smart radius escalation (PostGIS)</h2>
              <p className="mt-1 text-sm text-[var(--margly-text-secondary)]">Pro mechanics get priority inside every dispatch wave.</p>
            </div>
            <ShieldCheck className="h-6 w-6 text-[var(--margly-emerald)]" strokeWidth={1.75} />
          </div>
          <div className="mt-6 grid gap-4 md:grid-cols-3">
            {WAVES.map((w) => (
              <div key={w.wave} className="rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-5">
                <p className="text-xs font-medium text-[var(--margly-royal-blue)]">{w.wave} · {w.timing}</p>
                <p className="mt-1 text-2xl font-semibold tabular-nums">{w.radius}</p>
                <p className="mt-2 text-xs leading-relaxed text-[var(--margly-text-secondary)]">{w.note}</p>
              </div>
            ))}
          </div>
        </section>

        <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl bg-[var(--margly-midnight-slate)] p-8 text-white">
          <div className="space-y-1">
            <h2 className="text-xl font-semibold">Ready to test the full workflow?</h2>
            <p className="flex items-center gap-2 text-sm text-slate-300">
              <CheckCircle2 className="h-4 w-4 text-[var(--margly-emerald)]" strokeWidth={1.75} />
              Try an SOS booking or inspect live dispatch inside Admin Ops.
            </p>
          </div>
          <div className="flex flex-wrap gap-3">
            <Link href="/sos" className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-highway-orange)] px-5 py-2.5 text-sm font-medium text-white">
              Request SOS <ArrowRight className="h-4 w-4" strokeWidth={1.75} />
            </Link>
            <Link href="/admin/live-map" className="rounded-lg border border-white/20 px-5 py-2.5 text-sm font-medium text-white hover:bg-white/10">
              Open war room map
            </Link>
          </div>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
