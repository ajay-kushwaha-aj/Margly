"use client";

import { useAdmin } from "@/components/admin/admin-context";

export default function AdminDriversPage() {
  const { drivers, setDriverTrust } = useAdmin();

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Drivers & individual owners</h1>
        <p className="text-sm text-[var(--margly-text-secondary)]">Monitor repeat cancellations and apply anti-fraud flags</p>
      </div>

      <div className="overflow-x-auto rounded-xl border border-[var(--margly-border)] bg-white">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] text-xs font-medium text-[var(--margly-text-secondary)]">
            <tr>
              <th className="px-4 py-3">Driver</th>
              <th className="px-4 py-3">Phone</th>
              <th className="px-4 py-3">Corridor</th>
              <th className="px-4 py-3">Jobs</th>
              <th className="px-4 py-3">Cancellations</th>
              <th className="px-4 py-3">Trust status</th>
              <th className="px-4 py-3 text-right">Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--margly-border)]">
            {drivers.map((d) => (
              <tr key={d.id}>
                <td className="px-4 py-3 font-medium">{d.name}</td>
                <td className="px-4 py-3 tabular-nums text-[var(--margly-text-secondary)]">{d.phone}</td>
                <td className="px-4 py-3">{d.lastCorridor}</td>
                <td className="px-4 py-3 tabular-nums">{d.totalJobs}</td>
                <td className={`px-4 py-3 tabular-nums font-medium ${d.cancelCount >= 3 ? "text-[var(--margly-danger)]" : ""}`}>{d.cancelCount}</td>
                <td className="px-4 py-3">
                  <span className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${d.trustStatus === "active" ? "bg-emerald-50 text-[var(--margly-emerald-ink)]" : d.trustStatus === "flagged" ? "bg-orange-50 text-[var(--margly-highway-orange)]" : "bg-red-50 text-[var(--margly-danger)]"}`}>
                    {d.trustStatus}
                  </span>
                </td>
                <td className="px-4 py-3 text-right">
                  <select
                    value={d.trustStatus}
                    onChange={(e) => setDriverTrust(d.id, e.target.value as "active" | "flagged" | "blocked")}
                    className="rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-2.5 py-1 text-xs"
                  >
                    <option value="active">Active</option>
                    <option value="flagged">Flagged</option>
                    <option value="blocked">Blocked</option>
                  </select>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
