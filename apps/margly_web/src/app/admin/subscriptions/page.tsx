"use client";

import { useState } from "react";
import { BellRing, Download, Search } from "lucide-react";
import { useAdmin } from "@/components/admin/admin-context";
import { formatINR } from "@/lib/margly-data";
import { sanitizeCsvCell } from "@/lib/security";

export default function AdminSubscriptionsPage() {
  const { mechanics, fleets, toggleMechanicTier } = useAdmin();
  const [reminded, setReminded] = useState<string[]>([]);
  const [tierFilter, setTierFilter] = useState<"all" | "pro" | "free">("all");
  const [query, setQuery] = useState("");

  const proMechanics = mechanics.filter((m) => m.tier === "pro");
  const mechanicMrr = proMechanics.length * 399;
  const fleetMrr = fleets.reduce((sum, f) => sum + f.activeTrucks * f.ratePerTruck, 0);

  const q = query.trim().toLowerCase();
  const filteredMechanics = mechanics.filter((m) => {
    const matchesTier = tierFilter === "all" || m.tier === tierFilter;
    const matchesQuery =
      !q || `${m.name} ${m.shopName} ${m.corridor} ${m.phone}`.toLowerCase().includes(q);
    return matchesTier && matchesQuery;
  });

  function exportCsv() {
    const header = ["Partner", "Shop", "Phone", "Corridor", "Tier", "Monthly Rate INR", "KYC Status"];
    const rows = filteredMechanics.map((m) => [
      sanitizeCsvCell(m.name),
      sanitizeCsvCell(m.shopName),
      sanitizeCsvCell(m.phone),
      sanitizeCsvCell(m.corridor),
      sanitizeCsvCell(m.tier.toUpperCase()),
      sanitizeCsvCell(m.tier === "pro" ? 399 : 0),
      sanitizeCsvCell(m.kycStatus),
    ]);
    const csv = [header.map(sanitizeCsvCell).join(","), ...rows.map((r) => r.join(","))].join("\n");
    const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "margly-subscriptions.csv";
    a.click();
    URL.revokeObjectURL(url);
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-[#0F172A]">
            Subscriptions & recurring revenue
          </h1>
          <p className="mt-0.5 text-sm text-[#64748B]">
            Track Mechanic Pro (₹399/mo · 5% commission) and Fleet B2B (₹199/truck) plans
          </p>
        </div>
        <button
          type="button"
          onClick={exportCsv}
          className="inline-flex items-center gap-2 rounded-lg border border-[#CBD5E1] bg-white px-3.5 py-2 text-xs font-medium text-[#0A2463] hover:bg-[#F8FAFC]"
        >
          <Download className="h-3.5 w-3.5" strokeWidth={1.75} />
          Export CSV
        </button>
      </div>

      {/* High-density KPI Row */}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <div className="rounded-xl border border-[#E2E8F0] bg-white p-5">
          <p className="text-xs text-[#64748B]">Combined MRR</p>
          <p className="mt-1.5 text-2xl font-semibold tabular-nums text-[#0A2463]">
            {formatINR(mechanicMrr + fleetMrr)}
          </p>
          <p className="mt-1 text-xs text-[#64748B]">Pro + Fleet active</p>
        </div>
        <div className="rounded-xl border border-[#E2E8F0] bg-white p-5">
          <p className="text-xs text-[#64748B]">Active Pro mechanics</p>
          <p className="mt-1.5 text-2xl font-semibold tabular-nums text-[#0F172A]">
            {proMechanics.length}
            <span className="ml-1.5 text-sm font-normal text-[#64748B]">
              / {mechanics.length}
            </span>
          </p>
          <p className="mt-1 text-xs text-[#059669]">
            {formatINR(mechanicMrr)} / month
          </p>
        </div>
        <div className="rounded-xl border border-[#E2E8F0] bg-white p-5">
          <p className="text-xs text-[#64748B]">Fleet plans MRR</p>
          <p className="mt-1.5 text-2xl font-semibold tabular-nums text-[#0F172A]">
            {formatINR(fleetMrr)}
          </p>
          <p className="mt-1 text-xs text-[#64748B]">
            {fleets.length} corporate accounts
          </p>
        </div>
        <div className="rounded-xl border border-[#E2E8F0] bg-white p-5">
          <p className="text-xs text-[#64748B]">Renewal reminders sent</p>
          <p className="mt-1.5 text-2xl font-semibold tabular-nums text-[#0F172A]">
            {reminded.length}
          </p>
          <p className="mt-1 text-xs text-[#64748B]">This session</p>
        </div>
      </div>

      {/* Filters & Search */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-2 rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 sm:w-80">
          <Search className="h-4 w-4 text-[#64748B]" strokeWidth={1.6} />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Filter by partner, shop, or corridor"
            className="w-full bg-transparent text-xs outline-none"
          />
        </div>

        <div className="flex rounded-lg border border-[#E2E8F0] bg-white p-1 text-xs font-medium">
          {(["all", "pro", "free"] as const).map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => setTierFilter(t)}
              className={`rounded-md px-3 py-1.5 capitalize ${
                tierFilter === t
                  ? "bg-[#0A2463] text-white"
                  : "text-[#475569] hover:bg-[#F8FAFC]"
              }`}
            >
              {t}
            </button>
          ))}
        </div>
      </div>

      {/* Clean Data Table */}
      <div className="overflow-x-auto rounded-xl border border-[#E2E8F0] bg-white">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-[#E2E8F0] bg-[#F8FAFC] text-xs font-medium text-[#475569]">
            <tr>
              <th className="px-4 py-3">Partner & shop</th>
              <th className="px-4 py-3">Corridor</th>
              <th className="px-4 py-3">Phone</th>
              <th className="px-4 py-3">Tier & rate</th>
              <th className="px-4 py-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#E2E8F0]">
            {filteredMechanics.map((m) => (
              <tr key={m.id} className="hover:bg-[#F8FAFC]/80">
                <td className="px-4 py-3.5">
                  <p className="font-medium text-[#0F172A]">{m.name}</p>
                  <p className="text-xs text-[#64748B]">{m.shopName}</p>
                </td>
                <td className="px-4 py-3.5 text-[#334155]">{m.corridor}</td>
                <td className="px-4 py-3.5 font-mono text-xs text-[#475569]">{m.phone}</td>
                <td className="px-4 py-3.5">
                  <span
                    className={`inline-flex rounded-md px-2.5 py-1 text-xs font-medium ${
                      m.tier === "pro"
                        ? "bg-[#0A2463] text-white"
                        : "bg-[#F1F5F9] text-[#475569]"
                    }`}
                  >
                    {m.tier === "pro" ? "Pro · ₹399/mo" : "Free · 10%"}
                  </span>
                </td>
                <td className="px-4 py-3.5 text-right">
                  <div className="inline-flex items-center gap-2">
                    <button
                      type="button"
                      onClick={() =>
                        setReminded((r) => (r.includes(m.id) ? r : [...r, m.id]))
                      }
                      className="inline-flex items-center gap-1 rounded-lg border border-[#CBD5E1] bg-white px-2.5 py-1.5 text-xs font-medium text-[#334155] hover:bg-[#F8FAFC]"
                    >
                      <BellRing className="h-3.5 w-3.5" strokeWidth={1.6} />
                      {reminded.includes(m.id) ? "Sent" : "Remind"}
                    </button>
                    <button
                      type="button"
                      onClick={() => toggleMechanicTier(m.id)}
                      className="rounded-lg bg-[#0A2463] px-3 py-1.5 text-xs font-medium text-white hover:bg-[#0B152B]"
                    >
                      {m.tier === "pro" ? "Downgrade" : "Grant Pro"}
                    </button>
                  </div>
                </td>
              </tr>
            ))}
            {filteredMechanics.length === 0 && (
              <tr>
                <td colSpan={5} className="px-4 py-8 text-center text-sm text-[#64748B]">
                  No partners match the current filter.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
