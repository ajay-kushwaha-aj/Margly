"use client";

import { FileDown, Upload } from "lucide-react";
import { formatINR } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

export default function AdminFleetsPage() {
  const { fleets, toggleFleetSurge, addFleetTrucks } = useAdmin();

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Fleet B2B accounts</h1>
          <p className="text-sm text-[var(--margly-text-secondary)]">Bulk truck management, ₹0 emergency surge benefit and consolidated GST billing</p>
        </div>
      </div>

      <div className="grid gap-4 lg:grid-cols-3">
        {fleets.map((f) => (
          <div key={f.id} className="rounded-xl border border-[var(--margly-border)] bg-white p-5 space-y-4">
            <div className="flex items-start justify-between">
              <div>
                <h2 className="text-base font-semibold">{f.companyName}</h2>
                <p className="text-xs text-[var(--margly-text-muted)]">{f.ownerName} · {f.phone}</p>
                <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">GSTIN: {f.gstin}</p>
              </div>
              <span className="rounded-full bg-blue-50 px-2.5 py-0.5 text-xs font-medium text-[var(--margly-royal-blue)] tabular-nums">
                {f.activeTrucks} trucks
              </span>
            </div>

            <div className="grid grid-cols-2 gap-3 rounded-lg bg-[var(--margly-pearl-canvas)] p-3 text-xs">
              <div>
                <p className="text-[var(--margly-text-muted)]">Monthly bill</p>
                <p className="mt-0.5 text-sm font-semibold tabular-nums">{formatINR(f.activeTrucks * f.ratePerTruck)}</p>
              </div>
              <div>
                <p className="text-[var(--margly-text-muted)]">Plan valid till</p>
                <p className="mt-0.5 text-sm font-semibold tabular-nums">{f.planExpiry}</p>
              </div>
            </div>

            <div className="flex items-center justify-between text-xs">
              <span className="font-medium">₹0 emergency surge benefit</span>
              <button
                type="button"
                onClick={() => toggleFleetSurge(f.id)}
                className={`rounded-full px-3 py-1 font-medium transition-colors ${f.zeroEmergencySurge ? "bg-emerald-50 text-[var(--margly-emerald-ink)]" : "bg-slate-100 text-[var(--margly-text-secondary)]"}`}
              >
                {f.zeroEmergencySurge ? "Enabled" : "Disabled"}
              </button>
            </div>

            <div className="flex gap-2 pt-1">
              <button
                type="button"
                onClick={() => addFleetTrucks(f.id, 5)}
                className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border border-[var(--margly-border)] py-2 text-xs font-medium text-[var(--margly-royal-blue)] hover:bg-[var(--margly-pearl-canvas)]"
              >
                <Upload className="h-3.5 w-3.5" strokeWidth={1.6} /> CSV +5 trucks
              </button>
              <button
                type="button"
                onClick={() => window.print()}
                className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg bg-[var(--margly-royal-blue)] py-2 text-xs font-medium text-white"
              >
                <FileDown className="h-3.5 w-3.5" strokeWidth={1.6} /> GST invoice
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
