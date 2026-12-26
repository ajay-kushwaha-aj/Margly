import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft, CheckCircle2, MapPin, Phone, ShieldCheck, Truck } from "lucide-react";
import { formatINR, INITIAL_JOBS } from "@/lib/margly-data";
import { isValidTrackingToken } from "@/lib/security";

export default async function PublicTrackPage({ params }: { params: Promise<{ token: string }> }) {
  const { token } = await params;
  if (!isValidTrackingToken(token)) notFound();
  const job = INITIAL_JOBS.find((j) => j.trackingToken === token) ?? INITIAL_JOBS[1];

  return (
    <div className="min-h-screen bg-[var(--margly-pearl-canvas)] p-6">
      <div className="mx-auto max-w-2xl space-y-4">
        <div className="flex items-center justify-between">
          <Link href="/track" className="inline-flex items-center gap-1.5 text-sm font-medium text-[var(--margly-royal-blue)]">
            <ArrowLeft className="h-4 w-4" strokeWidth={1.6} />
            All tracked jobs
          </Link>
          <span className="text-xs font-medium text-[var(--margly-text-muted)]">Public read-only tracking link</span>
        </div>

        <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <p className="text-xs text-[var(--margly-text-muted)]">Breakdown ticket</p>
              <h1 className="text-xl font-semibold text-[var(--margly-royal-blue)]">{job.jobCode}</h1>
            </div>
            <span className="rounded-full bg-emerald-50 px-3 py-1 text-xs font-medium text-[var(--margly-emerald-ink)]">
              {job.status.replace("_", " ")}
            </span>
          </div>

          <div className="mt-5 grid gap-3 sm:grid-cols-2">
            <div className="rounded-xl bg-[var(--margly-pearl-canvas)] p-4">
              <div className="flex items-center gap-1.5 text-xs text-[var(--margly-text-muted)]">
                <Truck className="h-3.5 w-3.5" strokeWidth={1.6} /> Vehicle & problem
              </div>
              <p className="mt-1 text-sm font-medium">{job.truckNo} ({job.truckType})</p>
              <p className="text-sm text-[var(--margly-highway-orange)]">{job.issue}</p>
            </div>
            <div className="rounded-xl bg-[var(--margly-pearl-canvas)] p-4">
              <div className="flex items-center gap-1.5 text-xs text-[var(--margly-text-muted)]">
                <MapPin className="h-3.5 w-3.5" strokeWidth={1.6} /> Location
              </div>
              <p className="mt-1 text-sm font-medium">{job.landmark}</p>
              <p className="text-xs text-[var(--margly-text-secondary)]">{job.highway} · {job.direction}</p>
            </div>
          </div>

          {job.mechanicName && (
            <div className="mt-4 flex flex-wrap items-center justify-between gap-4 rounded-xl border border-[var(--margly-border)] p-4">
              <div className="flex items-center gap-3">
                <ShieldCheck className="h-5 w-5 text-[var(--margly-emerald)]" strokeWidth={1.75} />
                <div>
                  <p className="text-sm font-medium">{job.mechanicName}</p>
                  <p className="text-xs text-[var(--margly-text-muted)]">Verified Margly partner · ETA 14 mins</p>
                </div>
              </div>
              <a
                href={`tel:${job.driverPhone}`}
                className="inline-flex items-center gap-1.5 rounded-lg bg-[var(--margly-royal-blue)] px-3.5 py-2 text-xs font-medium text-white"
              >
                <Phone className="h-3.5 w-3.5" strokeWidth={1.75} />
                Call partner
              </a>
            </div>
          )}

          <div className="mt-6 space-y-2 border-t border-[var(--margly-border)] pt-4">
            {job.timeline.map((step) => (
              <div key={step.label} className="flex items-center justify-between text-sm">
                <div className="flex items-center gap-2">
                  <CheckCircle2
                    className={`h-4 w-4 ${step.done ? "text-[var(--margly-emerald)]" : "text-slate-300"}`}
                    strokeWidth={1.75}
                  />
                  <span className={step.done ? "text-[var(--margly-text-primary)]" : "text-[var(--margly-text-muted)]"}>
                    {step.label}
                  </span>
                </div>
                <span className="text-xs tabular-nums text-[var(--margly-text-muted)]">{step.time}</span>
              </div>
            ))}
          </div>

          <div className="mt-5 flex items-center justify-between border-t border-[var(--margly-border)] pt-4 text-sm font-semibold">
            <span>Estimated bill</span>
            <span className="tabular-nums text-[var(--margly-royal-blue)]">{formatINR(job.totalBill)}</span>
          </div>
        </div>
      </div>
    </div>
  );
}
