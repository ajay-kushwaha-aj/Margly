"use client";

import { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import {
  AlertTriangle,
  Ban,
  CheckCircle2,
  Minus,
  Plus,
  ShieldAlert,
  ShieldCheck,
} from "lucide-react";
import { useAdmin } from "@/components/admin/admin-context";

type DriverTab = "all" | "flagged" | "active" | "blocked";

function AdminDriversContent() {
  const {
    drivers,
    pricing,
    setDriverTrust,
    recordDriverCancellation,
    updateCancelThreshold,
  } = useAdmin();
  const searchParams = useSearchParams();
  const [tab, setTab] = useState<DriverTab>("all");
  const [thresholdInput, setThresholdInput] = useState<number>(pricing.cancelFlagThreshold);
  const [savedNotice, setSavedNotice] = useState(false);

  useEffect(() => {
    const t = searchParams.get("tab");
    if (t === "flagged" || t === "active" || t === "blocked" || t === "all") {
      setTab(t);
    }
  }, [searchParams]);

  useEffect(() => {
    setThresholdInput(pricing.cancelFlagThreshold);
  }, [pricing.cancelFlagThreshold]);

  const flaggedDrivers = drivers.filter((d) => d.trustStatus === "flagged");
  const activeDrivers = drivers.filter((d) => d.trustStatus === "active");
  const blockedDrivers = drivers.filter((d) => d.trustStatus === "blocked");

  const visibleDrivers =
    tab === "flagged"
      ? flaggedDrivers
      : tab === "active"
        ? activeDrivers
        : tab === "blocked"
          ? blockedDrivers
          : drivers;

  function handleSaveThreshold() {
    updateCancelThreshold(thresholdInput);
    setSavedNotice(true);
    setTimeout(() => setSavedNotice(false), 2200);
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-[#141E30]">
            Drivers & anti-fraud flagging
          </h1>
          <p className="mt-0.5 text-sm text-[#55657D]">
            Drivers who repeatedly request and cancel mechanics are automatically flagged for Admin review
          </p>
        </div>
        <div className="inline-flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-semibold text-[#DC2626] tabular-nums">
          <AlertTriangle className="h-4 w-4" strokeWidth={1.75} />
          {flaggedDrivers.length} flagged for review
        </div>
      </div>

      {/* Auto-Flag Threshold Control Card */}
      <section className="flex flex-col justify-between gap-5 rounded-2xl border border-[#D1D9E6] bg-white p-5 lg:flex-row lg:items-center">
        <div className="flex items-start gap-3.5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-orange-50 text-[#FF5722]">
            <ShieldAlert className="h-5 w-5" strokeWidth={1.75} />
          </div>
          <div>
            <h2 className="text-sm font-semibold text-[#141E30]">
              Automatic cancellation flag threshold
            </h2>
            <p className="mt-0.5 text-xs text-[#55657D]">
              When a driver reaches{" "}
              <span className="font-mono font-semibold text-[#141E30]">
                {pricing.cancelFlagThreshold} cancellations
              </span>{" "}
              within {pricing.cancelFlagWindowHours} hours, they automatically move into the{" "}
              <span className="font-semibold text-[#DC2626]">Flagged</span> section and are logged in audit logs.
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <div className="inline-flex items-center rounded-lg border border-[#D1D9E6] bg-[#E8EEF5] p-1">
            <button
              type="button"
              onClick={() => setThresholdInput((v) => Math.max(1, v - 1))}
              className="flex h-8 w-8 items-center justify-center rounded-md bg-white text-[#141E30] hover:bg-[#F2F5FA]"
              aria-label="Decrease cancellation threshold"
            >
              <Minus className="h-3.5 w-3.5" />
            </button>
            <span className="w-12 text-center font-mono text-sm font-semibold tabular-nums text-[#0A2463]">
              {thresholdInput}
            </span>
            <button
              type="button"
              onClick={() => setThresholdInput((v) => Math.min(10, v + 1))}
              className="flex h-8 w-8 items-center justify-center rounded-md bg-white text-[#141E30] hover:bg-[#F2F5FA]"
              aria-label="Increase cancellation threshold"
            >
              <Plus className="h-3.5 w-3.5" />
            </button>
          </div>

          <button
            type="button"
            onClick={handleSaveThreshold}
            className="rounded-lg bg-[#0A2463] px-4 py-2 text-xs font-semibold text-white hover:bg-[#0B152B]"
          >
            {savedNotice ? "Threshold saved ✓" : "Save threshold"}
          </button>
        </div>
      </section>

      {/* Filter Tabs (Dedicated Flagged Section) */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="inline-flex flex-wrap rounded-xl border border-[#D1D9E6] bg-white p-1 text-xs font-medium">
          {(
            [
              { key: "all", label: "All drivers", count: drivers.length },
              { key: "flagged", label: "Flagged", count: flaggedDrivers.length },
              { key: "active", label: "Active", count: activeDrivers.length },
              { key: "blocked", label: "Blocked", count: blockedDrivers.length },
            ] as const
          ).map((item) => {
            const active = tab === item.key;
            return (
              <button
                key={item.key}
                type="button"
                onClick={() => setTab(item.key)}
                className={`inline-flex items-center gap-1.5 rounded-lg px-3.5 py-2 transition-colors ${
                  active
                    ? item.key === "flagged"
                      ? "bg-[#DC2626] text-white"
                      : "bg-[#0A2463] text-white"
                    : "text-[#3B4A62] hover:bg-[#E8EEF5]"
                }`}
              >
                <span>{item.label}</span>
                <span
                  className={`rounded-md px-1.5 py-0.5 font-mono text-[10px] tabular-nums ${
                    active
                      ? "bg-white/20 text-white"
                      : item.key === "flagged" && item.count > 0
                        ? "bg-red-100 text-[#DC2626]"
                        : "bg-[#E8EEF5] text-[#55657D]"
                  }`}
                >
                  {item.count}
                </span>
              </button>
            );
          })}
        </div>

        <p className="text-xs text-[#55657D]">
          Tip: Click <span className="font-mono font-semibold text-[#141E30]">+1 Cancel</span> to test automatic flagging live
        </p>
      </div>

      {/* Dedicated Flagged Alert Summary when viewing Flagged */}
      {tab === "flagged" && flaggedDrivers.length > 0 && (
        <div className="rounded-xl border border-red-200 bg-red-50/80 px-5 py-3.5 text-xs text-red-900">
          Showing drivers automatically or manually flagged for repeated cancellations (threshold:{" "}
          <span className="font-mono font-semibold">{pricing.cancelFlagThreshold}</span> /{" "}
          {pricing.cancelFlagWindowHours}h). Review and either clear the flag or block the account.
        </div>
      )}

      {/* Clean Data Table */}
      <div className="overflow-x-auto rounded-2xl border border-[#D1D9E6] bg-white">
        <table className="w-full min-w-[780px] text-left text-sm">
          <thead className="border-b border-[#D1D9E6] bg-[#E8EEF5] text-xs font-medium text-[#3B4A62]">
            <tr>
              <th className="px-4 py-3">Driver</th>
              <th className="px-4 py-3">Phone</th>
              <th className="px-4 py-3">Last corridor</th>
              <th className="px-4 py-3">Jobs</th>
              <th className="px-4 py-3">Cancellations / Limit</th>
              <th className="px-4 py-3">Status & reason</th>
              <th className="px-4 py-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#D1D9E6]">
            {visibleDrivers.map((d) => {
              const overLimit = d.cancelCount >= pricing.cancelFlagThreshold;
              return (
                <tr key={d.id} className="hover:bg-[#E8EEF5]/45">
                  <td className="px-4 py-3.5 font-semibold text-[#141E30]">{d.name}</td>
                  <td className="px-4 py-3.5 font-mono text-xs text-[#3B4A62]">{d.phone}</td>
                  <td className="px-4 py-3.5 text-xs text-[#3B4A62]">{d.lastCorridor}</td>
                  <td className="px-4 py-3.5 font-mono text-xs tabular-nums">{d.totalJobs}</td>
                  <td className="px-4 py-3.5">
                    <span
                      className={`inline-flex items-center gap-1 rounded-md px-2 py-0.5 font-mono text-xs font-semibold tabular-nums ${
                        overLimit
                          ? "bg-red-100 text-[#DC2626]"
                          : d.cancelCount > 0
                            ? "bg-amber-50 text-[#B45309]"
                            : "bg-emerald-50 text-[#059669]"
                      }`}
                    >
                      {d.cancelCount} / {pricing.cancelFlagThreshold}
                    </span>
                  </td>
                  <td className="px-4 py-3.5">
                    <div className="space-y-0.5">
                      <span
                        className={`inline-flex items-center gap-1 rounded-md px-2.5 py-0.5 text-xs font-medium capitalize ${
                          d.trustStatus === "active"
                            ? "bg-emerald-50 text-[#059669]"
                            : d.trustStatus === "flagged"
                              ? "bg-red-100 text-[#DC2626]"
                              : "bg-slate-200 text-[#334155]"
                        }`}
                      >
                        {d.trustStatus === "flagged" && <AlertTriangle className="h-3 w-3" />}
                        {d.trustStatus === "active" && <ShieldCheck className="h-3 w-3" />}
                        {d.trustStatus === "blocked" && <Ban className="h-3 w-3" />}
                        {d.trustStatus}
                      </span>
                      {d.flaggedReason && (
                        <p className="text-[11px] text-[#DC2626]">{d.flaggedReason}</p>
                      )}
                      {d.flaggedAt && (
                        <p className="font-mono text-[10px] text-[#55657D]">{d.flaggedAt}</p>
                      )}
                    </div>
                  </td>
                  <td className="px-4 py-3.5 text-right">
                    <div className="inline-flex flex-wrap justify-end gap-1.5">
                      <button
                        type="button"
                        onClick={() => recordDriverCancellation(d.id)}
                        className="rounded-lg border border-[#D1D9E6] bg-white px-2.5 py-1 text-xs font-medium text-[#3B4A62] hover:border-[#FF5722] hover:text-[#FF5722]"
                      >
                        +1 Cancel
                      </button>
                      {d.trustStatus === "flagged" && (
                        <button
                          type="button"
                          onClick={() =>
                            setDriverTrust(d.id, "active", "Cleared manually by Admin")
                          }
                          className="inline-flex items-center gap-1 rounded-lg bg-emerald-600 px-2.5 py-1 text-xs font-medium text-white hover:bg-emerald-700"
                        >
                          <CheckCircle2 className="h-3 w-3" /> Clear flag
                        </button>
                      )}
                      {d.trustStatus !== "blocked" ? (
                        <button
                          type="button"
                          onClick={() =>
                            setDriverTrust(d.id, "blocked", "Blocked due to repeated cancellations")
                          }
                          className="rounded-lg bg-[#DC2626] px-2.5 py-1 text-xs font-medium text-white hover:bg-red-700"
                        >
                          Block
                        </button>
                      ) : (
                        <button
                          type="button"
                          onClick={() => setDriverTrust(d.id, "active", "Restored by Admin")}
                          className="rounded-lg bg-[#0A2463] px-2.5 py-1 text-xs font-medium text-white hover:bg-[#0B152B]"
                        >
                          Restore
                        </button>
                      )}
                    </div>
                  </td>
                </tr>
              );
            })}
            {visibleDrivers.length === 0 && (
              <tr>
                <td colSpan={7} className="px-4 py-10 text-center text-sm text-[#55657D]">
                  No drivers in this section.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}

export default function AdminDriversPage() {
  return (
    <Suspense
      fallback={
        <div className="rounded-2xl border border-[#D1D9E6] bg-white p-8 text-center text-sm text-[#55657D]">
          Loading drivers queue...
        </div>
      }
    >
      <AdminDriversContent />
    </Suspense>
  );
}
