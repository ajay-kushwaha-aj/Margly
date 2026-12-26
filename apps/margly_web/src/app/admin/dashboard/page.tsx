"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import {
  CartesianGrid,
  Cell,
  Line,
  LineChart,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { AlertTriangle, ArrowRight } from "lucide-react";
import { formatINR, HOURLY_DEMAND_DATA, REVENUE_SPLIT_DATA } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

type Range = "today" | "7d" | "30d";

export default function AdminDashboardPage() {
  const { jobs, mechanics, disputes } = useAdmin();
  const [range, setRange] = useState<Range>("today");
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
  }, []);

  const multiplier = range === "today" ? 1 : range === "7d" ? 6.4 : 26;
  const activeBreakdowns = jobs.filter((j) => j.status !== "completed" && j.status !== "cancelled").length;
  const unassignedSos = jobs.filter((j) => j.status === "searching");
  const pendingKyc = mechanics.filter((m) => m.kycStatus === "pending");
  const openDisputes = disputes.filter((d) => d.status !== "resolved");

  const kpis = [
    { label: "Active breakdowns", value: `${activeBreakdowns}`, compare: "live right now" },
    { label: "Avg. dispatch time", value: "2.4 min", compare: "target < 3 mins" },
    { label: "Avg. arrival ETA", value: "21 min", compare: "target < 25 mins" },
    { label: "Completion rate", value: "94.2%", compare: "+2.1% vs last period" },
    { label: "GMV", value: formatINR(Math.round(18400 * multiplier)), compare: "+14% vs prior" },
    { label: "Net platform revenue", value: formatINR(Math.round(5260 * multiplier)), compare: "4-pillar combined" },
  ];

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Executive overview</h1>
          <p className="text-sm text-[var(--margly-text-secondary)]">NH-48 pilot corridor live operations</p>
        </div>
        <div className="flex rounded-lg border border-[var(--margly-border)] bg-white p-1 text-xs font-medium">
          {(["today", "7d", "30d"] as Range[]).map((r) => (
            <button
              key={r}
              type="button"
              onClick={() => setRange(r)}
              className={`rounded-md px-3 py-1.5 transition-colors ${
                range === r ? "bg-[var(--margly-royal-blue)] text-white" : "text-[var(--margly-text-secondary)] hover:bg-[var(--margly-pearl-canvas)]"
              }`}
            >
              {r === "today" ? "Today" : r === "7d" ? "7 days" : "30 days"}
            </button>
          ))}
        </div>
      </div>

      {/* Top KPI Cards */}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-6">
        {kpis.map((k) => (
          <div key={k.label} className="rounded-xl border border-[var(--margly-border)] bg-white p-4">
            <p className="text-xs text-[var(--margly-text-muted)]">{k.label}</p>
            <p className="mt-1.5 text-xl font-semibold tabular-nums text-[var(--margly-midnight-slate)]">{k.value}</p>
            <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">{k.compare}</p>
          </div>
        ))}
      </div>

      {/* Asymmetric Chart Row */}
      <div className="grid gap-6 lg:grid-cols-12">
        <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5 lg:col-span-8">
          <h2 className="text-sm font-semibold">Hourly breakdown demand vs available mechanics</h2>
          <p className="mt-0.5 text-xs text-[var(--margly-text-muted)]">Royal blue shows online verified supply; orange shows SOS demand</p>
          <div className="mt-4 h-72 w-full">
            {mounted ? (
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={HOURLY_DEMAND_DATA}>
                  <CartesianGrid stroke="#e2e8f0" strokeDasharray="3 3" vertical={false} />
                  <XAxis dataKey="hour" tick={{ fill: "#64748b", fontSize: 12 }} axisLine={false} tickLine={false} />
                  <YAxis tick={{ fill: "#64748b", fontSize: 12 }} axisLine={false} tickLine={false} />
                  <Tooltip />
                  <Line type="monotone" dataKey="mechanics" name="Available mechanics" stroke="#0a2463" strokeWidth={2.5} dot={false} />
                  <Line type="monotone" dataKey="breakdowns" name="Breakdowns" stroke="#ff5722" strokeWidth={2.5} dot={{ r: 3 }} />
                </LineChart>
              </ResponsiveContainer>
            ) : (
              <div className="flex h-full items-center justify-center rounded-lg bg-[var(--margly-pearl-canvas)] text-xs text-[var(--margly-text-muted)]">
                Loading demand chart
              </div>
            )}
          </div>
        </div>

        <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5 lg:col-span-4">
          <h2 className="text-sm font-semibold">Four-pillar revenue split</h2>
          <div className="mt-2 h-52 w-full">
            {mounted ? (
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie data={REVENUE_SPLIT_DATA} dataKey="value" innerRadius={52} outerRadius={78} paddingAngle={2}>
                    {REVENUE_SPLIT_DATA.map((entry) => (
                      <Cell key={entry.name} fill={entry.color} />
                    ))}
                  </Pie>
                  <Tooltip formatter={(v: number) => formatINR(v)} />
                </PieChart>
              </ResponsiveContainer>
            ) : (
              <div className="flex h-full items-center justify-center rounded-lg bg-[var(--margly-pearl-canvas)] text-xs text-[var(--margly-text-muted)]">
                Loading revenue chart
              </div>
            )}
          </div>
          <div className="space-y-1.5 text-xs">
            {REVENUE_SPLIT_DATA.map((item) => (
              <div key={item.name} className="flex items-center justify-between">
                <span className="flex items-center gap-2 text-[var(--margly-text-secondary)]">
                  <span className="h-2.5 w-2.5 rounded-sm" style={{ backgroundColor: item.color }} />
                  {item.name}
                </span>
                <span className="font-medium tabular-nums">{formatINR(item.value)}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Action Required Queue */}
      <div className="rounded-xl border border-[var(--margly-border)] bg-white p-5">
        <div className="flex items-center justify-between pb-3">
          <h2 className="text-sm font-semibold">Action required queue</h2>
          <span className="text-xs text-[var(--margly-text-muted)] tabular-nums">
            {unassignedSos.length + pendingKyc.length + openDisputes.length} items pending
          </span>
        </div>
        <div className="grid gap-3 md:grid-cols-3">
          <Link href="/admin/live-map" className="flex items-center justify-between rounded-lg border border-red-200 bg-red-50/70 p-4 transition-colors hover:bg-red-50">
            <div>
              <div className="flex items-center gap-1.5 text-xs font-medium text-[var(--margly-danger)]">
                <AlertTriangle className="h-3.5 w-3.5" strokeWidth={1.75} /> Unassigned SOS jobs
              </div>
              <p className="mt-1 text-xl font-semibold tabular-nums text-[var(--margly-midnight-slate)]">{unassignedSos.length}</p>
            </div>
            <ArrowRight className="h-4 w-4 text-[var(--margly-danger)]" strokeWidth={1.75} />
          </Link>

          <Link href="/admin/mechanics" className="flex items-center justify-between rounded-lg border border-orange-200 bg-orange-50/70 p-4 transition-colors hover:bg-orange-50">
            <div>
              <p className="text-xs font-medium text-[var(--margly-highway-orange)]">Pending KYC approvals</p>
              <p className="mt-1 text-xl font-semibold tabular-nums text-[var(--margly-midnight-slate)]">{pendingKyc.length}</p>
            </div>
            <ArrowRight className="h-4 w-4 text-[var(--margly-highway-orange)]" strokeWidth={1.75} />
          </Link>

          <Link href="/admin/support" className="flex items-center justify-between rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-4 transition-colors hover:bg-slate-100">
            <div>
              <p className="text-xs font-medium text-[var(--margly-royal-blue)]">Open quote disputes</p>
              <p className="mt-1 text-xl font-semibold tabular-nums text-[var(--margly-midnight-slate)]">{openDisputes.length}</p>
            </div>
            <ArrowRight className="h-4 w-4 text-[var(--margly-royal-blue)]" strokeWidth={1.75} />
          </Link>
        </div>
      </div>
    </div>
  );
}
