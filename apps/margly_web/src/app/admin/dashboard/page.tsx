"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import {
  Area,
  AreaChart,
  CartesianGrid,
  Cell,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { AlertTriangle, ArrowRight, ShieldAlert } from "lucide-react";
import { formatINR, HOURLY_DEMAND_DATA, REVENUE_SPLIT_DATA } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";
import {
  AdminDateRangePicker,
  CustomDateRange,
  formatRangeLabel,
  rangeDaysCount,
} from "@/components/admin/date-range-picker";

type Range = "today" | "7d" | "30d" | "custom";

function SmoothDemandTooltip({
  active,
  payload,
  label,
}: {
  active?: boolean;
  payload?: Array<{ name?: string; value?: number; color?: string }>;
  label?: string;
}) {
  if (!active || !payload || payload.length === 0) return null;
  return (
    <div className="min-w-[175px] rounded-xl border border-[#CBD5E1] bg-[#F8FAFC]/95 p-3 shadow-lg backdrop-blur-sm">
      <p className="mb-2 border-b border-[#D1D9E6] pb-1.5 font-mono text-[11px] font-semibold text-[#3B4A62]">
        Time window · {label}
      </p>
      <div className="space-y-1.5 text-xs">
        {payload.map((entry) => (
          <div key={entry.name} className="flex items-center justify-between gap-4">
            <span className="flex items-center gap-2 text-[#3B4A62]">
              <span
                className="h-2 w-2 rounded-full"
                style={{ backgroundColor: entry.color }}
              />
              {entry.name}
            </span>
            <span className="font-mono font-semibold tabular-nums text-[#141E30]">
              {entry.value}
            </span>
          </div>
        ))}
      </div>
    </div>
  );
}

export default function AdminDashboardPage() {
  const { jobs, mechanics, drivers, disputes, kycSubmissions, panicAlerts, pricing } = useAdmin();
  const [range, setRange] = useState<Range>("today");
  const [customRange, setCustomRange] = useState<CustomDateRange | null>(null);
  const [activeSlice, setActiveSlice] = useState<number | null>(null);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
  }, []);

  const customDays = customRange ? rangeDaysCount(customRange) : 1;
  const multiplier =
    range === "today"
      ? 1
      : range === "7d"
        ? 6.4
        : range === "30d"
          ? 26
          : Math.max(1, Number((customDays * 0.92).toFixed(2)));

  const rangeSubtitle =
    range === "today"
      ? "Today · live view"
      : range === "7d"
        ? "Last 7 days"
        : range === "30d"
          ? "Last 30 days"
          : customRange
            ? `${formatRangeLabel(customRange)} (${customDays} ${customDays === 1 ? "day" : "days"})`
            : "Custom date range";

  const activeBreakdowns = jobs.filter(
    (j) => j.status !== "completed" && j.status !== "cancelled",
  ).length;
  const unassignedSos = jobs.filter((j) => j.status === "searching");
  const pendingKyc = kycSubmissions.filter((k) => k.status === "pending");
  const activePanics = panicAlerts.filter((p) => p.status !== "resolved");
  const flaggedDrivers = drivers.filter((d) => d.trustStatus === "flagged");
  const openDisputes = disputes.filter((d) => d.status !== "resolved");

  const demandSeries = HOURLY_DEMAND_DATA.map((pt) => ({
    ...pt,
    breakdowns: Math.max(1, Math.round(pt.breakdowns * (multiplier > 1 ? Math.min(multiplier, 4) * 0.65 : 1))),
  }));

  const kpis = [
    { label: "Active breakdowns", value: `${activeBreakdowns}`, compare: "live right now" },
    { label: "Avg. dispatch time", value: "2.4 min", compare: "target < 3 mins" },
    { label: "Avg. arrival ETA", value: "21 min", compare: "target < 25 mins" },
    { label: "Completion rate", value: "94.2%", compare: "+2.1% vs last period" },
    { label: "GMV", value: formatINR(Math.round(18400 * multiplier)), compare: rangeSubtitle },
    { label: "Net platform revenue", value: formatINR(Math.round(5260 * multiplier)), compare: "4-pillar combined" },
  ];

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-[#141E30]">
            Executive overview
          </h1>
          <p className="text-sm text-[#55657D]">
            NH-48 pilot corridor · {rangeSubtitle}
          </p>
        </div>

        {/* Date Preset + Hotel-Style Custom Calendar Picker */}
        <div className="flex flex-wrap items-center rounded-xl border border-[#D1D9E6] bg-white p-1 text-xs font-medium">
          {(["today", "7d", "30d"] as const).map((r) => (
            <button
              key={r}
              type="button"
              onClick={() => setRange(r)}
              className={`rounded-md px-3 py-1.5 transition-colors ${
                range === r
                  ? "bg-[#0A2463] text-white"
                  : "text-[#3B4A62] hover:bg-[#E8EEF5]"
              }`}
            >
              {r === "today" ? "Today" : r === "7d" ? "7 days" : "30 days"}
            </button>
          ))}
          <AdminDateRangePicker
            active={range === "custom" && customRange !== null}
            value={customRange}
            onSelectCustom={() => {
              if (customRange) setRange("custom");
            }}
            onApply={(selected) => {
              setCustomRange(selected);
              setRange("custom");
            }}
            onClear={() => {
              setCustomRange(null);
              setRange("today");
            }}
          />
        </div>
      </div>

      {/* Top KPI Cards */}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-6">
        {kpis.map((k) => (
          <div
            key={k.label}
            className="rounded-xl border border-[#D1D9E6] bg-white p-4"
          >
            <p className="text-xs text-[#55657D]">{k.label}</p>
            <p className="mt-1.5 text-xl font-semibold tabular-nums text-[#141E30]">
              {k.value}
            </p>
            <p className="mt-1 truncate text-xs text-[#3B4A62]">{k.compare}</p>
          </div>
        ))}
      </div>

      {/* Asymmetric Chart Row */}
      <div className="grid gap-6 lg:grid-cols-12">
        <div className="rounded-xl border border-[#D1D9E6] bg-white p-5 lg:col-span-8">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <h2 className="text-sm font-semibold text-[#141E30]">
                Breakdown demand vs available mechanics
              </h2>
              <p className="mt-0.5 text-xs text-[#55657D]">
                Royal blue shows online verified supply; orange shows SOS demand ({rangeSubtitle})
              </p>
            </div>
          </div>
          <div className="mt-4 h-72 w-full">
            {mounted ? (
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart
                  data={demandSeries}
                  margin={{ top: 10, right: 12, left: -12, bottom: 0 }}
                >
                  <defs>
                    <linearGradient id="marglyMechFill" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" stopColor="#0A2463" stopOpacity={0.18} />
                      <stop offset="100%" stopColor="#0A2463" stopOpacity={0.01} />
                    </linearGradient>
                    <linearGradient id="marglySosFill" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" stopColor="#FF5722" stopOpacity={0.22} />
                      <stop offset="100%" stopColor="#FF5722" stopOpacity={0.01} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid stroke="#d1d9e6" strokeDasharray="3 3" vertical={false} />
                  <XAxis
                    dataKey="hour"
                    tick={{ fill: "#55657d", fontSize: 12 }}
                    axisLine={false}
                    tickLine={false}
                  />
                  <YAxis
                    tick={{ fill: "#55657d", fontSize: 12 }}
                    axisLine={false}
                    tickLine={false}
                  />
                  <Tooltip
                    content={<SmoothDemandTooltip />}
                    cursor={{
                      stroke: "#94A3B8",
                      strokeWidth: 1,
                      strokeDasharray: "4 4",
                    }}
                    wrapperStyle={{
                      outline: "none",
                      pointerEvents: "none",
                      transition:
                        "transform 170ms cubic-bezier(0.22, 1, 0.36, 1), opacity 160ms ease",
                    }}
                  />
                  <Area
                    type="monotone"
                    dataKey="mechanics"
                    name="Available mechanics"
                    stroke="#0A2463"
                    strokeWidth={2.5}
                    fill="url(#marglyMechFill)"
                    isAnimationActive
                    animationDuration={650}
                    animationEasing="ease-out"
                    activeDot={{
                      r: 5,
                      fill: "#0A2463",
                      stroke: "#F5F7FB",
                      strokeWidth: 2,
                    }}
                  />
                  <Area
                    type="monotone"
                    dataKey="breakdowns"
                    name="Breakdowns"
                    stroke="#FF5722"
                    strokeWidth={2.5}
                    fill="url(#marglySosFill)"
                    isAnimationActive
                    animationDuration={650}
                    animationEasing="ease-out"
                    dot={{ r: 3, fill: "#FF5722", strokeWidth: 0 }}
                    activeDot={{
                      r: 5.5,
                      fill: "#FF5722",
                      stroke: "#F5F7FB",
                      strokeWidth: 2,
                    }}
                  />
                </AreaChart>
              </ResponsiveContainer>
            ) : (
              <div className="flex h-full items-center justify-center rounded-lg bg-[#E8EEF5] text-xs text-[#55657D]">
                Loading demand chart
              </div>
            )}
          </div>
        </div>

        <div className="rounded-xl border border-[#D1D9E6] bg-white p-5 lg:col-span-4">
          <div className="flex items-center justify-between gap-2">
            <h2 className="text-sm font-semibold text-[#141E30]">
              Four-pillar revenue split
            </h2>
            <span className="text-[11px] text-[#55657D]">Hover slice or row</span>
          </div>
          {(() => {
            const totalRev = REVENUE_SPLIT_DATA.reduce(
              (sum, item) => sum + Math.round(item.value * multiplier),
              0,
            );
            const focused =
              activeSlice !== null ? REVENUE_SPLIT_DATA[activeSlice] : null;
            const focusedVal = focused
              ? Math.round(focused.value * multiplier)
              : totalRev;
            const focusedPct =
              totalRev > 0 ? Math.round((focusedVal / totalRev) * 100) : 0;

            return (
              <>
                <div className="relative mt-2 h-52 w-full">
                  {mounted ? (
                    <>
                      <ResponsiveContainer width="100%" height="100%">
                        <PieChart>
                          <Pie
                            data={REVENUE_SPLIT_DATA}
                            dataKey="value"
                            innerRadius={60}
                            outerRadius={84}
                            paddingAngle={2.5}
                            strokeWidth={0}
                            onMouseEnter={(_, idx) => setActiveSlice(idx)}
                            onMouseLeave={() => setActiveSlice(null)}
                          >
                            {REVENUE_SPLIT_DATA.map((entry, idx) => (
                              <Cell
                                key={entry.name}
                                fill={entry.color}
                                opacity={
                                  activeSlice === null || activeSlice === idx
                                    ? 1
                                    : 0.35
                                }
                                style={{
                                  cursor: "pointer",
                                  transition: "opacity 160ms ease",
                                }}
                              />
                            ))}
                          </Pie>
                        </PieChart>
                      </ResponsiveContainer>

                      {/* Clean centered readout inside donut hole (never covers slices!) */}
                      <div className="pointer-events-none absolute inset-0 flex flex-col items-center justify-center px-10 text-center">
                        <span className="max-w-[110px] truncate text-[10.5px] font-medium text-[#55657D]">
                          {focused ? focused.name : "Total revenue"}
                        </span>
                        <span className="mt-0.5 font-mono text-[15px] font-semibold tabular-nums text-[#141E30]">
                          {formatINR(focusedVal)}
                        </span>
                        {focused && (
                          <span
                            className="mt-0.5 rounded-full px-2 py-0.5 font-mono text-[10px] font-semibold text-white tabular-nums"
                            style={{ backgroundColor: focused.color }}
                          >
                            {focusedPct}%
                          </span>
                        )}
                      </div>
                    </>
                  ) : (
                    <div className="flex h-full items-center justify-center rounded-lg bg-[#E8EEF5] text-xs text-[#55657D]">
                      Loading revenue chart
                    </div>
                  )}
                </div>

                {/* Interactive Legend Rows synced with donut slices */}
                <div className="mt-2 space-y-1 text-xs">
                  {REVENUE_SPLIT_DATA.map((item, idx) => {
                    const val = Math.round(item.value * multiplier);
                    const pct = totalRev > 0 ? Math.round((val / totalRev) * 100) : 0;
                    const isActive = activeSlice === idx;
                    return (
                      <div
                        key={item.name}
                        onMouseEnter={() => setActiveSlice(idx)}
                        onMouseLeave={() => setActiveSlice(null)}
                        className={`flex cursor-pointer items-center justify-between rounded-lg px-2.5 py-1.5 transition-colors ${
                          isActive ? "bg-[#E8EEF5]" : "hover:bg-[#E8EEF5]/60"
                        }`}
                      >
                        <span className="flex items-center gap-2 text-[#3B4A62]">
                          <span
                            className="h-2.5 w-2.5 shrink-0 rounded-sm"
                            style={{ backgroundColor: item.color }}
                          />
                          <span className={isActive ? "font-semibold text-[#141E30]" : ""}>
                            {item.name}
                          </span>
                        </span>
                        <span className="flex items-center gap-2 font-mono tabular-nums">
                          <span className="text-[11px] text-[#55657D]">{pct}%</span>
                          <span className="font-semibold text-[#141E30]">
                            {formatINR(val)}
                          </span>
                        </span>
                      </div>
                    );
                  })}
                </div>
              </>
            );
          })()}
        </div>
      </div>

      {/* Action Required Queue (Now includes Flagged Drivers!) */}
      <div className="rounded-xl border border-[#D1D9E6] bg-white p-5">
        <div className="flex items-center justify-between pb-3">
          <h2 className="text-sm font-semibold text-[#141E30]">Action required queue</h2>
          <span className="font-mono text-xs text-[#55657D] tabular-nums">
            {unassignedSos.length + pendingKyc.length + flaggedDrivers.length + activePanics.length + openDisputes.length} items pending
          </span>
        </div>
        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          <Link href="/admin/support" className="flex items-center justify-between rounded-xl border border-red-200 bg-red-50/80 p-4 hover:bg-red-50">
            <div>
              <div className="flex items-center gap-1.5 text-xs font-medium text-[#DC2626]">
                <AlertTriangle className="h-3.5 w-3.5" strokeWidth={1.75} /> Panic SOS / alerts
              </div>
              <p className="mt-1 text-xl font-semibold tabular-nums text-[#141E30]">
                {activePanics.length}
                <span className="ml-1.5 text-[11px] font-normal text-[#55657D]">
                  · {unassignedSos.length} SOS
                </span>
              </p>
            </div>
            <ArrowRight className="h-4 w-4 text-[#DC2626]" strokeWidth={1.75} />
          </Link>

          <Link href="/admin/drivers?tab=flagged" className="flex items-center justify-between rounded-xl border border-red-200 bg-rose-50/80 p-4 hover:bg-rose-50">
            <div>
              <div className="flex items-center gap-1.5 text-xs font-medium text-[#BE123C]">
                <ShieldAlert className="h-3.5 w-3.5" strokeWidth={1.75} /> Flagged drivers
              </div>
              <p className="mt-1 text-xl font-semibold tabular-nums text-[#141E30]">
                {flaggedDrivers.length}
                <span className="ml-1.5 text-[11px] font-normal text-[#55657D]">
                  ≥{pricing.cancelFlagThreshold} cancels
                </span>
              </p>
            </div>
            <ArrowRight className="h-4 w-4 text-[#BE123C]" strokeWidth={1.75} />
          </Link>

          <Link href="/admin/kyc" className="flex items-center justify-between rounded-xl border border-orange-200 bg-orange-50/80 p-4 hover:bg-orange-50">
            <div>
              <p className="text-xs font-medium text-[#C2410C]">Pending KYC</p>
              <p className="mt-1 text-xl font-semibold tabular-nums text-[#141E30]">{pendingKyc.length}</p>
            </div>
            <ArrowRight className="h-4 w-4 text-[#C2410C]" strokeWidth={1.75} />
          </Link>

          <Link href="/admin/support" className="flex items-center justify-between rounded-xl border border-[#D1D9E6] bg-[#E8EEF5] p-4 hover:bg-[#DDE5F0]">
            <div>
              <p className="text-xs font-medium text-[#0A2463]">Open disputes</p>
              <p className="mt-1 text-xl font-semibold tabular-nums text-[#141E30]">{openDisputes.length}</p>
            </div>
            <ArrowRight className="h-4 w-4 text-[#0A2463]" strokeWidth={1.75} />
          </Link>
        </div>
      </div>
    </div>
  );
}
