"use client";

import Link from "next/link";
import { useState } from "react";
import { CheckCircle2, FileDown, ShieldCheck, Truck } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";
import { formatINR, INITIAL_FLEETS, INITIAL_JOBS } from "@/lib/margly-data";
import { sanitizeCsvCell } from "@/lib/security";

export default function FleetPortalPage() {
  const fleet = INITIAL_FLEETS[0];
  const [approvedIds, setApprovedIds] = useState<string[]>([]);
  const fleetJobs = INITIAL_JOBS.slice(0, 3);

  function handleDownloadCsv() {
    const headers = ["Job Code", "Truck No", "Issue", "Driver", "Landmark", "Total INR", "Status"];
    const rows = fleetJobs.map((j) => [
      sanitizeCsvCell(j.jobCode),
      sanitizeCsvCell(j.truckNo),
      sanitizeCsvCell(j.issue),
      sanitizeCsvCell(j.driverName),
      sanitizeCsvCell(j.landmark),
      sanitizeCsvCell(j.totalBill),
      sanitizeCsvCell(approvedIds.includes(j.id) ? "Quote approved" : j.status),
    ]);
    const csv = [headers.map(sanitizeCsvCell).join(","), ...rows.map((r) => r.join(","))].join("\n");
    const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `margly-fleet-gst-summary-${fleet.companyName.toLowerCase().replace(/\s+/g, "-")}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  }

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader dark />

      <section className="bg-[var(--margly-midnight-slate)] py-14 text-white">
        <div className="mx-auto flex max-w-6xl flex-wrap items-end justify-between gap-6 px-6">
          <div>
            <p className="text-xs font-medium text-emerald-300">
              Fleet B2B portal · GST {fleet.gstin}
            </p>
            <h1 className="mt-1.5 text-3xl font-semibold tracking-tight md:text-4xl">
              {fleet.companyName}
            </h1>
            <p className="mt-2 max-w-xl text-sm text-slate-300">
              Monitor live highway breakdowns, approve itemized repair quotes remotely from the office, and export GST-ready summaries.
            </p>
          </div>
          <div className="flex flex-wrap gap-3">
            <Link
              href="/sos"
              className="rounded-lg bg-[var(--margly-highway-orange)] px-4 py-2.5 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
            >
              Request fleet SOS
            </Link>
            <button
              type="button"
              onClick={handleDownloadCsv}
              className="inline-flex items-center gap-2 rounded-lg border border-white/25 bg-white/10 px-4 py-2.5 text-sm font-medium text-white transition-colors hover:bg-white/20"
            >
              <FileDown className="h-4 w-4" strokeWidth={1.75} />
              Export GST CSV
            </button>
          </div>
        </div>
      </section>

      <main className="mx-auto w-full max-w-6xl flex-1 space-y-6 px-6 py-10">
        <div className="grid gap-4 md:grid-cols-3">
          <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6">
            <p className="text-xs text-[var(--margly-text-muted)]">Active fleet trucks</p>
            <p className="mt-2 text-3xl font-semibold tabular-nums text-[var(--margly-midnight-slate)]">
              {fleet.activeTrucks}
            </p>
            <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">
              Plan rate: ₹{fleet.ratePerTruck}/truck/mo
            </p>
          </div>
          <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6">
            <p className="text-xs text-[var(--margly-text-muted)]">Emergency surge benefit</p>
            <div className="mt-2 flex items-center gap-2 text-3xl font-semibold text-[var(--margly-emerald-ink)]">
              <ShieldCheck className="h-7 w-7" strokeWidth={1.75} /> ₹0 fee
            </div>
            <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">
              Valid till {fleet.planExpiry}
            </p>
          </div>
          <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6">
            <p className="text-xs text-[var(--margly-text-muted)]">Monthly plan billing</p>
            <p className="mt-2 text-3xl font-semibold tabular-nums text-[var(--margly-royal-blue)]">
              {formatINR(fleet.activeTrucks * fleet.ratePerTruck)}
            </p>
            <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">
              Consolidated GST invoice
            </p>
          </div>
        </div>

        <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6">
          <div className="flex flex-wrap items-center justify-between gap-2 pb-4">
            <h2 className="text-base font-semibold text-[var(--margly-midnight-slate)]">
              Live fleet breakdowns & remote quote approval
            </h2>
            <span className="text-xs text-[var(--margly-text-muted)]">
              {fleetJobs.length} sample jobs
            </span>
          </div>
          <div className="divide-y divide-[var(--margly-border)]">
            {fleetJobs.map((j) => {
              const approved = approvedIds.includes(j.id);
              return (
                <div
                  key={j.id}
                  className="flex flex-wrap items-center justify-between gap-4 py-4 text-sm"
                >
                  <div className="flex items-start gap-3">
                    <div className="mt-0.5 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[var(--margly-pearl-canvas)] text-[var(--margly-royal-blue)]">
                      <Truck className="h-4 w-4" strokeWidth={1.6} />
                    </div>
                    <div>
                      <p className="font-semibold text-[var(--margly-midnight-slate)]">
                        {j.truckNo} · {j.issue} ({j.jobCode})
                      </p>
                      <p className="text-xs text-[var(--margly-text-muted)]">
                        {j.landmark} · {j.driverName}
                      </p>
                    </div>
                  </div>
                  <div className="flex flex-wrap items-center gap-3">
                    <span className="font-semibold tabular-nums text-[var(--margly-midnight-slate)]">
                      {formatINR(j.totalBill)}
                    </span>
                    {approved ? (
                      <span className="inline-flex items-center gap-1 rounded-md bg-emerald-50 px-2.5 py-1 text-xs font-medium text-[var(--margly-emerald-ink)]">
                        <CheckCircle2 className="h-3.5 w-3.5" strokeWidth={1.75} />
                        Approved remotely
                      </span>
                    ) : (
                      <button
                        type="button"
                        onClick={() => setApprovedIds((prev) => [...prev, j.id])}
                        className="rounded-lg bg-[var(--margly-royal-blue)] px-3.5 py-1.5 text-xs font-medium text-white transition-colors hover:bg-[var(--margly-midnight-slate)]"
                      >
                        Approve quote
                      </button>
                    )}
                    <Link
                      href={`/track/${j.trackingToken}`}
                      className="text-xs font-semibold text-[var(--margly-highway-orange)] hover:underline"
                    >
                      Track
                    </Link>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
