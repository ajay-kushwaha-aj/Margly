"use client";

import { useState } from "react";
import { Check } from "lucide-react";
import { useAdmin } from "@/components/admin/admin-context";

export default function AdminPricingEnginePage() {
  const { pricing, updatePricing } = useAdmin();
  const [draft, setDraft] = useState(pricing);
  const [saved, setSaved] = useState(false);

  const save = () => {
    updatePricing(draft);
    setSaved(true);
    setTimeout(() => setSaved(false), 2500);
  };

  return (
    <div className="max-w-3xl space-y-5">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Dynamic pricing & dispatch rules</h1>
        <p className="text-sm text-[var(--margly-text-secondary)]">Update platform commissions, surge windows and radius waves without releasing app updates</p>
      </div>

      <div className="rounded-xl border border-[var(--margly-border)] bg-white p-6 space-y-6">
        <div>
          <h2 className="text-sm font-semibold">Commission rules</h2>
          <div className="mt-3 grid gap-4 sm:grid-cols-3">
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Free mechanic (%)
              <input type="number" value={draft.commissionFreePct} onChange={(e) => setDraft({ ...draft, commissionFreePct: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Pro mechanic (%)
              <input type="number" value={draft.commissionProPct} onChange={(e) => setDraft({ ...draft, commissionProPct: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Spare parts (%)
              <input type="number" value={draft.commissionPartsPct} onChange={(e) => setDraft({ ...draft, commissionPartsPct: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
          </div>
        </div>

        <div className="border-t border-[var(--margly-border)] pt-5">
          <h2 className="text-sm font-semibold">Emergency & night surge (IST)</h2>
          <div className="mt-3 grid gap-4 sm:grid-cols-3">
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Surge amount (INR)
              <input type="number" value={draft.emergencySurgeFee} onChange={(e) => setDraft({ ...draft, emergencySurgeFee: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Start hour (24h)
              <input type="number" value={draft.nightStartHour} onChange={(e) => setDraft({ ...draft, nightStartHour: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
            <label className="text-xs text-[var(--margly-text-secondary)]">
              End hour (24h)
              <input type="number" value={draft.nightEndHour} onChange={(e) => setDraft({ ...draft, nightEndHour: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
          </div>
        </div>

        <div className="border-t border-[var(--margly-border)] pt-5">
          <h2 className="text-sm font-semibold">Wave radius expansion logic</h2>
          <div className="mt-3 grid gap-4 sm:grid-cols-3">
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Wave 1 radius (km)
              <input type="number" value={draft.wave1Km} onChange={(e) => setDraft({ ...draft, wave1Km: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Wave 2 radius (km)
              <input type="number" value={draft.wave2Km} onChange={(e) => setDraft({ ...draft, wave2Km: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
            <label className="text-xs text-[var(--margly-text-secondary)]">
              Wave 3 max (km)
              <input type="number" value={draft.wave3Km} onChange={(e) => setDraft({ ...draft, wave3Km: Number(e.target.value) })} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm tabular-nums text-slate-900" />
            </label>
          </div>
        </div>

        <button
          type="button"
          onClick={save}
          className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-royal-blue)] px-5 py-2.5 text-sm font-medium text-white"
        >
          {saved && <Check className="h-4 w-4" strokeWidth={2} />}
          {saved ? "Saved to audit log" : "Save rules to app_config"}
        </button>
      </div>
    </div>
  );
}
