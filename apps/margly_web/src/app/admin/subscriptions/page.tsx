"use client";

import { useState } from "react";
import { BellRing } from "lucide-react";
import { useAdmin } from "@/components/admin/admin-context";

export default function AdminSubscriptionsPage() {
  const { mechanics, toggleMechanicTier } = useAdmin();
  const [reminded, setReminded] = useState<string[]>([]);
  const proMechanics = mechanics.filter((m) => m.tier === "pro");

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Subscriptions & plans</h1>
        <p className="text-sm text-[var(--margly-text-secondary)]">Active Mechanic Pro subscribers (₹399/mo · 5% commission) and renewal triggers</p>
      </div>

      <div className="grid gap-4 sm:grid-cols-3">
        <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
          <p className="text-xs text-[var(--margly-text-muted)]">Active Pro mechanics</p>
          <p className="mt-1 text-2xl font-semibold tabular-nums text-[var(--margly-royal-blue)]">{proMechanics.length}</p>
        </div>
        <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
          <p className="text-xs text-[var(--margly-text-muted)]">Monthly recurring (Pro)</p>
          <p className="mt-1 text-2xl font-semibold tabular-nums">₹{(proMechanics.length * 399).toLocaleString("en-IN")}</p>
        </div>
        <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
          <p className="text-xs text-[var(--margly-text-muted)]">Renewal reminders sent</p>
          <p className="mt-1 text-2xl font-semibold tabular-nums">{reminded.length}</p>
        </div>
      </div>

      <div className="overflow-x-auto rounded-xl border border-[var(--margly-border)] bg-white">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] text-xs font-medium text-[var(--margly-text-secondary)]">
            <tr>
              <th className="px-4 py-3">Partner</th>
              <th className="px-4 py-3">Corridor</th>
              <th className="px-4 py-3">Current tier</th>
              <th className="px-4 py-3 text-right">Controls</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--margly-border)]">
            {mechanics.map((m) => (
              <tr key={m.id}>
                <td className="px-4 py-3 font-medium">{m.name} · <span className="text-xs text-[var(--margly-text-muted)]">{m.shopName}</span></td>
                <td className="px-4 py-3">{m.corridor}</td>
                <td className="px-4 py-3">
                  <span className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${m.tier === "pro" ? "bg-[var(--margly-royal-blue)] text-white" : "bg-slate-100 text-[var(--margly-text-secondary)]"}`}>
                    {m.tier === "pro" ? "Pro ₹399/mo" : "Free (10%)"}
                  </span>
                </td>
                <td className="px-4 py-3 text-right space-x-2">
                  <button
                    type="button"
                    onClick={() => setReminded((r) => (r.includes(m.id) ? r : [...r, m.id]))}
                    className="inline-flex items-center gap-1 rounded-lg border border-[var(--margly-border)] px-2.5 py-1 text-xs font-medium"
                  >
                    <BellRing className="h-3.5 w-3.5" strokeWidth={1.6} />
                    {reminded.includes(m.id) ? "Reminder sent" : "WhatsApp reminder"}
                  </button>
                  <button
                    type="button"
                    onClick={() => toggleMechanicTier(m.id)}
                    className="rounded-lg bg-[var(--margly-royal-blue)] px-2.5 py-1 text-xs font-medium text-white"
                  >
                    {m.tier === "pro" ? "Downgrade" : "Grant Pro"}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
