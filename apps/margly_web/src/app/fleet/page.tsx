"use client";

import Link from "next/link";
import { useState } from "react";
import { ArrowLeft, CheckCircle2, FileDown, ShieldCheck, Truck } from "lucide-react";
import { formatINR, INITIAL_FLEETS, INITIAL_JOBS } from "@/lib/margly-data";

export default function FleetPortalPage() {
  const fleet = INITIAL_FLEETS[0];
  const [approvedIds, setApprovedIds] = useState<string[]>([]);
  const fleetJobs = INITIAL_JOBS.slice(0, 3);

  return (
    <div className="min-h-screen bg-[var(--margly-pearl-canvas)]">
      <header className="border-b border-[var(--margly-border)] bg-white">
        <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-6">
          <div className="flex items-center gap-3">
            <img src="/brand/margly_emblem.png" alt="Margly" className="h-7 w-auto" />
            <div>
              <h1 className="text-sm font-semibold">{fleet.companyName}</h1>
              <p className="text-xs text-[var(--margly-text-muted)]">Fleet B2B portal · GST {fleet.gstin}</p>
            </div>
          </div>
          <div className="flex items-center gap-4 text-sm">
            <Link href="/sos" className="rounded-lg bg-[var(--margly-highway-orange)] px-3 py-1.5 text-xs font-medium text-white">Request SOS</Link>
            <Link href="/admin/dashboard" className="text-[var(--margly-text-secondary)] hover:text-[var(--margly-royal-blue)]">Admin ops</Link>
            <Link href="/" className="inline-flex items-center gap-1 text-[var(--margly-royal-blue)]">
              <ArrowLeft className="h-4 w-4" strokeWidth={1.6} /> Home
            </Link>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-6xl space-y-6 px-6 py-8">
        <div className="grid gap-4 md:grid-cols-3">
          <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
            <p className="text-xs text-[var(--margly-text-muted)]">Active fleet trucks</p>
            <p className="mt-1 text-2xl font-semibold tabular-nums">{fleet.activeTrucks}</p>
            <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">Plan rate: ₹{fleet.ratePerTruck}/truck/mo</p>
          </div>
          <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
            <p className="text-xs text-[var(--margly-text-muted)]">Emergency surge benefit</p>
            <div className="mt-1 flex items-center gap-2 text-2xl font-semibold text-[var(--margly-emerald-ink)]">
              <ShieldCheck className="h-6 w-6" strokeWidth={1.75} /> ₹0 fee
            </div>
            <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">Valid till {fleet.planExpiry}</p>
          </div>
          <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
            <p className="text-xs text-[var(--margly-text-muted)]">Monthly plan billing</p>
            <p className="mt-1 text-2xl font-semibold tabular-nums text-[var(--margly-royal-blue)]">
              {formatINR(fleet.activeTrucks * fleet.ratePerTruck)}
            </p>
            <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">Consolidated GST invoice</p>
          </div>
        </div>

        <div className="rounded-xl border border-[var(--margly-border)] bg-white p-6">
          <div className="flex flex-wrap items-center justify-between gap-2 pb-4">
            <h2 className="text-base font-semibold">Live fleet breakdowns & remote quote approval</h2>
            <button
              type="button"
              className="inline-flex items-center gap-1.5 rounded-lg border border-[var(--margly-border)] px-3 py-1.5 text-xs font-medium text-[var(--margly-royal-blue)]"
            >
              <FileDown className="h-3.5 w-3.5" strokeWidth={1.75} />
              Download GST summary
            </button>
          </div>
          <div className="divide-y divide-[var(--margly-border)]">
            {fleetJobs.map((j) => {
              const approved = approvedIds.includes(j.id);
              return (
                <div key={j.id} className="flex flex-wrap items-center justify-between gap-4 py-4 text-sm">
                  <div className="flex items-start gap-3">
                    <Truck className="mt-0.5 h-4 w-4 text-[var(--margly-royal-blue)]" strokeWidth={1.6} />
                    <div>
                      <p className="font-medium">{j.truckNo} · {j.issue} ({j.jobCode})</p>
                      <p className="text-xs text-[var(--margly-text-muted)]">{j.landmark} · {j.driverName}</p>
                    </div>
                  </div>
                  <div className="flex items-center gap-3">
                    <span className="font-semibold tabular-nums">{formatINR(j.totalBill)}</span>
                    {approved ? (
                      <span className="inline-flex items-center gap-1 rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-medium text-[var(--margly-emerald-ink)]">
                        <CheckCircle2 className="h-3.5 w-3.5" strokeWidth={1.75} /> Approved remotely
                      </span>
                    ) : (
                      <button
                        type="button"
                        onClick={() => setApprovedIds((prev) => [...prev, j.id])}
                        className="rounded-lg bg-[var(--margly-royal-blue)] px-3 py-1.5 text-xs font-medium text-white transition-colors hover:bg-[#081d52]"
                      >
                        Approve quote
                      </button>
                    )}
                    <Link href={`/track/${j.trackingToken}`} className="text-xs font-medium text-[var(--margly-highway-orange)]">
                      Track
                    </Link>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </main>
    </div>
  );
}
