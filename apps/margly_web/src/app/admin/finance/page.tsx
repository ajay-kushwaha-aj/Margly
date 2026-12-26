"use client";

import { Download } from "lucide-react";
import { formatINR, REVENUE_SPLIT_DATA } from "@/lib/margly-data";
import { sanitizeCsvCell } from "@/lib/security";
import { useAdmin } from "@/components/admin/admin-context";

export default function AdminFinancePage() {
  const { payouts, mechanics, settlePayout } = useAdmin();

  const exportCsv = () => {
    const header = "JobCode,Mechanic,GrossINR,CommissionINR,NetPayoutINR,Mode,Status,Date\n";
    const rows = payouts
      .map((p) =>
        [p.jobCode, p.mechanicName, p.grossAmount, p.commissionDeducted, p.netPayout, p.mode, p.status, p.date]
          .map(sanitizeCsvCell)
          .join(","),
      )
      .join("\n");
    const blob = new Blob([header + rows], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "margly-gst-settlements.csv";
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Revenue & settlements</h1>
          <p className="text-sm text-[var(--margly-text-secondary)]">Four-pillar revenue tracker, UPI payouts and cash commission negative-balance ledger</p>
        </div>
        <button
          type="button"
          onClick={exportCsv}
          className="inline-flex items-center gap-1.5 rounded-lg bg-[var(--margly-royal-blue)] px-4 py-2 text-xs font-medium text-white"
        >
          <Download className="h-3.5 w-3.5" strokeWidth={1.75} /> Export CSV / GST report
        </button>
      </div>

      {/* Four-Pillar Cards */}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {REVENUE_SPLIT_DATA.map((r) => (
          <div key={r.name} className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
            <p className="text-xs text-[var(--margly-text-muted)]">{r.name}</p>
            <p className="mt-1.5 text-2xl font-semibold tabular-nums text-[var(--margly-midnight-slate)]">{formatINR(r.value)}</p>
          </div>
        ))}
      </div>

      {/* Pending UPI / Route Payouts */}
      <div className="overflow-x-auto rounded-xl border border-[var(--margly-border)] bg-white">
        <div className="border-b border-[var(--margly-border)] px-5 py-3.5">
          <h2 className="text-sm font-semibold">Mechanic payout ledger (online / Razorpay Route)</h2>
        </div>
        <table className="w-full text-left text-sm">
          <thead className="bg-[var(--margly-pearl-canvas)] text-xs font-medium text-[var(--margly-text-secondary)]">
            <tr>
              <th className="px-4 py-3">Job ID</th>
              <th className="px-4 py-3">Mechanic</th>
              <th className="px-4 py-3">Gross</th>
              <th className="px-4 py-3">Commission</th>
              <th className="px-4 py-3">Net payout</th>
              <th className="px-4 py-3">Status</th>
              <th className="px-4 py-3 text-right">Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--margly-border)]">
            {payouts.map((p) => (
              <tr key={p.id}>
                <td className="px-4 py-3 font-medium text-[var(--margly-royal-blue)]">{p.jobCode}</td>
                <td className="px-4 py-3">{p.mechanicName}</td>
                <td className="px-4 py-3 tabular-nums">{formatINR(p.grossAmount)}</td>
                <td className="px-4 py-3 tabular-nums text-[var(--margly-danger)]">-{formatINR(p.commissionDeducted)}</td>
                <td className="px-4 py-3 tabular-nums font-semibold">{formatINR(p.netPayout)}</td>
                <td className="px-4 py-3">
                  <span className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${p.status === "settled" ? "bg-emerald-50 text-[var(--margly-emerald-ink)]" : "bg-orange-50 text-[var(--margly-highway-orange)]"}`}>
                    {p.status}
                  </span>
                </td>
                <td className="px-4 py-3 text-right">
                  {p.status === "pending" ? (
                    <button
                      type="button"
                      onClick={() => settlePayout(p.id)}
                      className="rounded-lg bg-[var(--margly-emerald)] px-3 py-1 text-xs font-medium text-white"
                    >
                      Mark settled
                    </button>
                  ) : (
                    <span className="text-xs text-[var(--margly-text-muted)]">Done</span>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Cash Commission Due */}
      <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
        <h2 className="text-sm font-semibold">Cash-collected commission dues (negative balance)</h2>
        <div className="mt-3 grid gap-3 sm:grid-cols-3">
          {mechanics.filter((m) => m.cashCommissionDue > 0).map((m) => (
            <div key={m.id} className="flex items-center justify-between rounded-lg bg-[var(--margly-pearl-canvas)] p-3.5 text-sm">
              <div>
                <p className="font-medium">{m.name}</p>
                <p className="text-xs text-[var(--margly-text-muted)]">Pause limit: ₹1,000</p>
              </div>
              <span className="font-semibold tabular-nums text-[var(--margly-highway-orange)]">{formatINR(m.cashCommissionDue)}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
