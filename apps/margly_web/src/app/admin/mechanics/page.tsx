"use client";

import { useState } from "react";
import { CheckCircle2, FileCheck2, XCircle } from "lucide-react";
import { AdminMechanic, formatINR } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

type Tab = "all" | "online" | "pending" | "suspended";

export default function AdminMechanicsPage() {
  const { mechanics, reviewKyc, toggleMechanicTier, toggleMechanicSuspend } = useAdmin();
  const [tab, setTab] = useState<Tab>("all");
  const [selected, setSelected] = useState<AdminMechanic | null>(mechanics.find((m) => m.kycStatus === "pending") ?? mechanics[0]);
  const [reason, setReason] = useState("");

  const list = mechanics.filter((m) => {
    if (tab === "online") return m.status === "online" || m.status === "busy";
    if (tab === "pending") return m.kycStatus === "pending";
    if (tab === "suspended") return m.status === "suspended";
    return true;
  });

  const pendingCount = mechanics.filter((m) => m.kycStatus === "pending").length;

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Mechanic partners</h1>
          <p className="text-sm text-[var(--margly-text-secondary)]">Split-screen KYC verification workspace & partner scorecards</p>
        </div>
        <div className="flex rounded-lg border border-[var(--margly-border)] bg-white p-1 text-xs font-medium">
          {(["all", "online", "pending", "suspended"] as Tab[]).map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => setTab(t)}
              className={`rounded-md px-3 py-1.5 transition-colors ${
                tab === t ? "bg-[var(--margly-royal-blue)] text-white" : "text-[var(--margly-text-secondary)] hover:bg-[var(--margly-pearl-canvas)]"
              }`}
            >
              {t === "all" ? "All mechanics" : t === "online" ? "Online now" : t === "pending" ? `Pending KYC (${pendingCount})` : "Suspended"}
            </button>
          ))}
        </div>
      </div>

      <div className="grid gap-5 lg:grid-cols-12">
        {/* Left List */}
        <div className="space-y-2 lg:col-span-5">
          {list.map((m) => (
            <button
              key={m.id}
              type="button"
              onClick={() => setSelected(m)}
              className={`w-full rounded-xl border p-4 text-left transition-colors ${
                selected?.id === m.id
                  ? "border-[var(--margly-royal-blue)] bg-white"
                  : "border-[var(--margly-border)] bg-white hover:bg-[var(--margly-pearl-canvas)]"
              }`}
            >
              <div className="flex items-start justify-between gap-2">
                <div>
                  <p className="text-sm font-semibold">{m.name}</p>
                  <p className="text-xs text-[var(--margly-text-secondary)]">{m.shopName} · {m.corridor}</p>
                </div>
                <span className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${m.kycStatus === "verified" ? "bg-emerald-50 text-[var(--margly-emerald-ink)]" : m.kycStatus === "pending" ? "bg-orange-50 text-[var(--margly-highway-orange)]" : "bg-red-50 text-[var(--margly-danger)]"}`}>
                  {m.kycStatus}
                </span>
              </div>
              <div className="mt-2 flex items-center gap-4 text-xs tabular-nums text-[var(--margly-text-muted)]">
                <span>Tier: {m.tier.toUpperCase()}</span>
                <span>Rating: {m.rating > 0 ? m.rating : "New"}</span>
                <span>Jobs: {m.totalJobs}</span>
              </div>
            </button>
          ))}
        </div>

        {/* Right Split-Screen KYC Workspace & Scorecard */}
        <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6 lg:col-span-7">
          {selected ? (
            <div className="space-y-5">
              <div className="flex flex-wrap items-start justify-between gap-3 border-b border-[var(--margly-border)] pb-4">
                <div>
                  <h2 className="text-lg font-semibold">{selected.name}</h2>
                  <p className="text-sm text-[var(--margly-text-secondary)]">{selected.shopName} · {selected.phone}</p>
                </div>
                <div className="flex gap-2">
                  <button
                    type="button"
                    onClick={() => toggleMechanicTier(selected.id)}
                    className="rounded-lg border border-[var(--margly-border)] px-3 py-1.5 text-xs font-medium text-[var(--margly-royal-blue)]"
                  >
                    Switch to {selected.tier === "pro" ? "Free" : "Pro"}
                  </button>
                  <button
                    type="button"
                    onClick={() => toggleMechanicSuspend(selected.id)}
                    className="rounded-lg border border-red-200 px-3 py-1.5 text-xs font-medium text-[var(--margly-danger)]"
                  >
                    {selected.status === "suspended" ? "Reinstate" : "Suspend"}
                  </button>
                </div>
              </div>

              <div className="grid gap-3 sm:grid-cols-2">
                <div className="rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-4">
                  <div className="flex items-center gap-2 text-xs font-medium text-[var(--margly-text-muted)]">
                    <FileCheck2 className="h-4 w-4 text-[var(--margly-royal-blue)]" strokeWidth={1.6} /> Aadhaar document
                  </div>
                  <p className="mt-2 text-sm font-medium tabular-nums">{selected.aadhaarRef}</p>
                  <p className="mt-1 text-xs text-[var(--margly-text-muted)]">Private Supabase bucket (signed URL)</p>
                </div>
                <div className="rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-4">
                  <p className="text-xs font-medium text-[var(--margly-text-muted)]">Workshop & fee</p>
                  <p className="mt-2 text-sm font-medium">Base inspection: {formatINR(selected.baseFee)}</p>
                  <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">{selected.specializations.join(", ")}</p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                <div className="rounded-lg bg-[var(--margly-pearl-canvas)] p-3">
                  <p className="text-xs text-[var(--margly-text-muted)]">Acceptance</p>
                  <p className="text-base font-semibold tabular-nums">{selected.acceptanceRate}%</p>
                </div>
                <div className="rounded-lg bg-[var(--margly-pearl-canvas)] p-3">
                  <p className="text-xs text-[var(--margly-text-muted)]">Cancellation</p>
                  <p className="text-base font-semibold tabular-nums">{selected.cancellationRate}%</p>
                </div>
                <div className="rounded-lg bg-[var(--margly-pearl-canvas)] p-3">
                  <p className="text-xs text-[var(--margly-text-muted)]">Total earnings</p>
                  <p className="text-base font-semibold tabular-nums">{formatINR(selected.totalEarnings)}</p>
                </div>
                <div className="rounded-lg bg-[var(--margly-pearl-canvas)] p-3">
                  <p className="text-xs text-[var(--margly-text-muted)]">Cash due</p>
                  <p className="text-base font-semibold tabular-nums text-[var(--margly-highway-orange)]">{formatINR(selected.cashCommissionDue)}</p>
                </div>
              </div>

              <div className="space-y-3 border-t border-[var(--margly-border)] pt-4">
                <input
                  value={reason}
                  onChange={(e) => setReason(e.target.value)}
                  placeholder="Verification note / mandatory rejection reason"
                  className="w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm"
                />
                <div className="flex gap-3">
                  <button
                    type="button"
                    onClick={() => {
                      reviewKyc(selected.id, "verified", reason || "Documents verified");
                      setSelected((s) => (s ? { ...s, kycStatus: "verified", status: "online" } : null));
                    }}
                    className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg bg-[var(--margly-emerald)] py-2.5 text-sm font-medium text-white"
                  >
                    <CheckCircle2 className="h-4 w-4" strokeWidth={1.75} /> Approve (verified badge)
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      if (!reason.trim()) return;
                      reviewKyc(selected.id, "rejected", reason);
                      setSelected((s) => (s ? { ...s, kycStatus: "rejected", status: "offline" } : null));
                    }}
                    className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border border-red-200 bg-red-50 py-2.5 text-sm font-medium text-[var(--margly-danger)]"
                  >
                    <XCircle className="h-4 w-4" strokeWidth={1.75} /> Reject
                  </button>
                </div>
              </div>
            </div>
          ) : null}
        </div>
      </div>
    </div>
  );
}
