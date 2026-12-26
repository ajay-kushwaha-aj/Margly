"use client";

import Link from "next/link";
import { useState } from "react";
import { ArrowRight, MapPin, Search } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";
import { INITIAL_JOBS } from "@/lib/margly-data";

export default function TrackSearchPage() {
  const [query, setQuery] = useState("");
  const q = query.trim().toLowerCase();
  const matches = q
    ? INITIAL_JOBS.filter((j) =>
        `${j.jobCode} ${j.truckNo} ${j.trackingToken} ${j.landmark}`.toLowerCase().includes(q),
      )
    : INITIAL_JOBS;

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-4xl flex-1 space-y-6 px-6 py-12">
        <div>
          <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)]">
            Track live breakdown job
          </h1>
          <p className="mt-2 text-sm text-[var(--margly-text-secondary)]">
            Enter a Job ID (e.g. MRG-7B19E4) or Truck Number (e.g. RJ14GC8890) to open the live read-only tracker.
          </p>
        </div>

        <div className="flex items-center gap-3 rounded-xl border border-[var(--margly-border)] bg-white px-4 py-3">
          <Search className="h-4 w-4 text-[var(--margly-text-muted)]" strokeWidth={1.75} />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search Job ID, truck number, or highway landmark"
            className="w-full bg-transparent text-sm outline-none"
          />
        </div>

        <div className="space-y-3">
          {matches.map((job) => (
            <Link
              key={job.id}
              href={`/track/${job.trackingToken}`}
              className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-[var(--margly-border)] bg-white p-5 transition-colors hover:border-[var(--margly-royal-blue)]"
            >
              <div className="space-y-1">
                <div className="flex items-center gap-2">
                  <span className="font-semibold text-[var(--margly-royal-blue)]">{job.jobCode}</span>
                  <span className="rounded-full bg-[var(--margly-pearl-canvas)] px-2.5 py-0.5 text-xs font-medium text-[var(--margly-text-secondary)]">
                    {job.status.replace("_", " ")}
                  </span>
                </div>
                <p className="text-sm font-medium">{job.truckNo} · {job.issue}</p>
                <p className="flex items-center gap-1 text-xs text-[var(--margly-text-muted)]">
                  <MapPin className="h-3.5 w-3.5" strokeWidth={1.6} /> {job.landmark} ({job.direction})
                </p>
              </div>
              <span className="inline-flex items-center gap-1 text-sm font-medium text-[var(--margly-highway-orange)]">
                Open tracker <ArrowRight className="h-4 w-4" strokeWidth={1.75} />
              </span>
            </Link>
          ))}
          {matches.length === 0 && (
            <div className="rounded-xl border border-[var(--margly-border)] bg-white p-8 text-center text-sm text-[var(--margly-text-muted)]">
              No matching job found. Try MRG-7B19E4 or HR55AB1234.
            </div>
          )}
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
