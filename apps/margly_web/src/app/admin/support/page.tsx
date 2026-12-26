"use client";

import { useState } from "react";
import { formatINR } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

export default function AdminSupportPage() {
  const { disputes, resolveDispute } = useAdmin();
  const [note, setNote] = useState("Approved ₹250 partial adjustment after bill check");

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Disputes & SOS support</h1>
        <p className="text-sm text-[var(--margly-text-secondary)]">Review quote disputes, issue partial adjustments and record resolution notes</p>
      </div>

      <div className="space-y-3">
        {disputes.map((d) => (
          <div key={d.id} className="rounded-xl border border-[var(--margly-border)] bg-white p-5 space-y-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <span className="text-sm font-semibold text-[var(--margly-royal-blue)]">{d.jobCode}</span>
                <span className="ml-2 text-xs text-[var(--margly-text-muted)]">{d.category} · Claimed {formatINR(d.claimedAmount)}</span>
              </div>
              <span className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${d.status === "resolved" ? "bg-emerald-50 text-[var(--margly-emerald-ink)]" : "bg-orange-50 text-[var(--margly-highway-orange)]"}`}>
                {d.status}
              </span>
            </div>
            <p className="text-sm text-[var(--margly-text-secondary)]">{d.summary}</p>
            <p className="text-xs text-[var(--margly-text-muted)]">Driver: {d.driverName} · Mechanic: {d.mechanicName}</p>
            {d.status !== "resolved" && (
              <div className="flex flex-wrap gap-2 pt-1">
                <input value={note} onChange={(e) => setNote(e.target.value)} className="flex-1 rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-xs" />
                <button
                  type="button"
                  onClick={() => resolveDispute(d.id, note)}
                  className="rounded-lg bg-[var(--margly-emerald)] px-4 py-2 text-xs font-medium text-white"
                >
                  Resolve & adjust bill
                </button>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}
