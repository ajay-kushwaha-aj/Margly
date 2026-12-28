"use client";

import Link from "next/link";
import { useState } from "react";
import { ArrowRight, MapPin, Search, ShieldCheck } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";
import { INITIAL_JOBS } from "@/lib/margly-data";

const STATUS_FILTERS = ["all", "searching", "accepted", "quote_submitted", "completed"] as const;

export default function TrackSearchPage() {
  const [query, setQuery] = useState("");
  const [statusFilter, setStatusFilter] = useState<(typeof STATUS_FILTERS)[number]>("all");

  const q = query.trim().toLowerCase();
  const matches = INITIAL_JOBS.filter((j) => {
    const matchesStatus = statusFilter === "all" || j.status === statusFilter;
    const matchesQuery =
      !q ||
      `${j.jobCode} ${j.truckNo} ${j.trackingToken} ${j.landmark}`
        .toLowerCase()
        .includes(q);
    return matchesStatus && matchesQuery;
  });

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader dark />

      <section className="bg-[var(--margly-midnight-slate)] py-14 text-white">
        <div className="mx-auto max-w-5xl px-6">
          <h1 className="text-3xl font-semibold tracking-tight md:text-4xl">
            Track live breakdown job
          </h1>
          <p className="mt-2 max-w-xl text-sm text-slate-300 md:text-base">
            Enter a Job ID (e.g. MRG-7B19E4) or Truck Number (e.g. RJ14GC8890) to open the read-only live tracker. Phone numbers mask automatically after completion.
          </p>

          <div className="mt-6 flex items-center gap-3 rounded-xl border border-white/15 bg-white px-4 py-3 text-[var(--margly-text-primary)]">
            <Search className="h-4 w-4 text-[var(--margly-text-muted)]" strokeWidth={1.75} />
            <input
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search Job ID, truck number, or highway landmark"
              className="w-full bg-transparent text-sm outline-none"
            />
          </div>
        </div>
      </section>

      <main className="mx-auto w-full max-w-5xl flex-1 space-y-6 px-6 py-10">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div className="flex flex-wrap gap-2">
            {STATUS_FILTERS.map((s) => (
              <button
                key={s}
                type="button"
                onClick={() => setStatusFilter(s)}
                className={`rounded-lg border px-3 py-1.5 text-xs font-medium capitalize transition-colors ${
                  statusFilter === s
                    ? "border-[var(--margly-royal-blue)] bg-[var(--margly-royal-blue)] text-white"
                    : "border-[var(--margly-border)] bg-white text-[var(--margly-text-secondary)] hover:border-[var(--margly-royal-blue)]"
                }`}
              >
                {s.replace("_", " ")}
              </button>
            ))}
          </div>
          <span className="inline-flex items-center gap-1.5 text-xs text-[var(--margly-text-muted)]">
            <ShieldCheck className="h-4 w-4 text-[var(--margly-emerald-ink)]" />
            7-day link expiry & OTP hidden
          </span>
        </div>

        <div className="space-y-3">
          {matches.map((job) => (
            <Link
              key={job.id}
              href={`/track/${job.trackingToken}`}
              className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-[var(--margly-border)] bg-white p-5 transition-colors hover:border-[var(--margly-royal-blue)]"
            >
              <div className="space-y-1">
                <div className="flex items-center gap-2.5">
                  <span className="font-semibold tabular-nums text-[var(--margly-royal-blue)]">
                    {job.jobCode}
                  </span>
                  <span className="rounded-md bg-[var(--margly-pearl-canvas)] px-2.5 py-0.5 text-xs font-medium capitalize text-[var(--margly-text-secondary)]">
                    {job.status.replace("_", " ")}
                  </span>
                </div>
                <p className="text-sm font-medium text-[var(--margly-midnight-slate)]">
                  {job.truckNo} · {job.issue}
                </p>
                <p className="flex items-center gap-1.5 text-xs text-[var(--margly-text-muted)]">
                  <MapPin className="h-3.5 w-3.5" strokeWidth={1.6} /> {job.landmark} ({job.direction})
                </p>
              </div>
              <span className="inline-flex items-center gap-1.5 rounded-lg bg-[var(--margly-pearl-canvas)] px-3.5 py-2 text-xs font-semibold text-[var(--margly-highway-orange)]">
                Open live tracker
                <ArrowRight className="h-3.5 w-3.5" strokeWidth={1.75} />
              </span>
            </Link>
          ))}
          {matches.length === 0 && (
            <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-10 text-center text-sm text-[var(--margly-text-muted)]">
              No matching job found. Try MRG-7B19E4 or clear the status filter.
            </div>
          )}
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
