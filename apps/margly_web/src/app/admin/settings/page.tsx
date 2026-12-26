"use client";

import { useAdmin } from "@/components/admin/admin-context";

const MATRIX = [
  { module: "Executive overview KPIs", super_admin: "Full", ops_dispatcher: "Ops only", kyc_officer: "KYC counts", finance_manager: "Finance only" },
  { module: "Live map & force assign", super_admin: "Yes", ops_dispatcher: "Yes", kyc_officer: "No", finance_manager: "No" },
  { module: "Mechanic KYC workspace", super_admin: "Yes", ops_dispatcher: "No", kyc_officer: "Yes", finance_manager: "No" },
  { module: "Finance, payouts & GST", super_admin: "Yes", ops_dispatcher: "No", kyc_officer: "No", finance_manager: "Yes" },
  { module: "Pricing engine", super_admin: "Yes", ops_dispatcher: "No", kyc_officer: "No", finance_manager: "No" },
  { module: "Team RBAC & audit logs", super_admin: "Yes", ops_dispatcher: "No", kyc_officer: "No", finance_manager: "No" },
];

export default function AdminSettingsPage() {
  const { auditLogs } = useAdmin();

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Team, RBAC & immutable audit logs</h1>
        <p className="text-sm text-[var(--margly-text-secondary)]">Switch your active role in the top bar to preview live RBAC sidebar filtering</p>
      </div>

      {/* RBAC Matrix */}
      <div className="overflow-x-auto rounded-xl border border-[var(--margly-border)] bg-white">
        <div className="border-b border-[var(--margly-border)] px-5 py-3.5">
          <h2 className="text-sm font-semibold">Role-based access matrix</h2>
        </div>
        <table className="w-full text-left text-sm">
          <thead className="bg-[var(--margly-pearl-canvas)] text-xs font-medium text-[var(--margly-text-secondary)]">
            <tr>
              <th className="px-4 py-3">Module</th>
              <th className="px-4 py-3">Super Admin</th>
              <th className="px-4 py-3">Ops Dispatcher</th>
              <th className="px-4 py-3">KYC Officer</th>
              <th className="px-4 py-3">Finance Manager</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--margly-border)]">
            {MATRIX.map((r) => (
              <tr key={r.module}>
                <td className="px-4 py-3 font-medium">{r.module}</td>
                <td className="px-4 py-3 text-[var(--margly-emerald-ink)]">{r.super_admin}</td>
                <td className="px-4 py-3">{r.ops_dispatcher}</td>
                <td className="px-4 py-3">{r.kyc_officer}</td>
                <td className="px-4 py-3">{r.finance_manager}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Immutable Audit Logs */}
      <div className="overflow-x-auto rounded-xl border border-[var(--margly-border)] bg-white">
        <div className="border-b border-[var(--margly-border)] px-5 py-3.5">
          <h2 className="text-sm font-semibold">Immutable admin audit logs</h2>
        </div>
        <table className="w-full text-left text-sm">
          <thead className="bg-[var(--margly-pearl-canvas)] text-xs font-medium text-[var(--margly-text-secondary)]">
            <tr>
              <th className="px-4 py-3">Timestamp</th>
              <th className="px-4 py-3">Actor</th>
              <th className="px-4 py-3">Action</th>
              <th className="px-4 py-3">Target</th>
              <th className="px-4 py-3">Reason</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--margly-border)]">
            {auditLogs.map((l) => (
              <tr key={l.id}>
                <td className="px-4 py-3 text-xs tabular-nums text-[var(--margly-text-muted)]">{l.timestamp}</td>
                <td className="px-4 py-3">{l.actor} <span className="text-xs text-[var(--margly-text-muted)]">({l.role})</span></td>
                <td className="px-4 py-3 font-medium text-[var(--margly-royal-blue)]">{l.action}</td>
                <td className="px-4 py-3">{l.target}</td>
                <td className="px-4 py-3 text-[var(--margly-text-secondary)]">{l.reason}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
