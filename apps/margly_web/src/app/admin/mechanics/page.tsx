"use client";

import Link from "next/link";
import { useState } from "react";
import {
  CheckCircle2,
  ExternalLink,
  FileCheck2,
  RotateCcw,
  ShieldCheck,
  XCircle,
} from "lucide-react";
import { formatINR } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

type Tab = "all" | "online" | "pending" | "suspended";

export default function AdminMechanicsPage() {
  const { mechanics, reviewKyc, toggleMechanicTier, toggleMechanicSuspend } = useAdmin();
  const [tab, setTab] = useState<Tab>("all");
  const [selectedId, setSelectedId] = useState<string>(
    mechanics.find((m) => m.kycStatus === "pending")?.id ?? mechanics[0]?.id ?? "",
  );
  const [reason, setReason] = useState("");
  const [feedback, setFeedback] = useState<string | null>(null);

  const list = mechanics.filter((m) => {
    if (tab === "online") return m.status === "online" || m.status === "busy";
    if (tab === "pending") return m.kycStatus === "pending";
    if (tab === "suspended") return m.status === "suspended";
    return true;
  });

  // Always derive selected from live context state (never stale local copy)
  const selected = mechanics.find((m) => m.id === selectedId) ?? list[0] ?? null;
  const pendingCount = mechanics.filter((m) => m.kycStatus === "pending").length;

  function notify(msg: string) {
    setFeedback(msg);
    setTimeout(() => setFeedback(null), 2600);
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-[#141E30]">
            Mechanic partners
          </h1>
          <p className="text-sm text-[#55657D]">
            Partner scorecards, tier controls, and KYC verification status
          </p>
        </div>
        <div className="flex flex-wrap rounded-xl border border-[#D1D9E6] bg-white p-1 text-xs font-medium">
          {(["all", "online", "pending", "suspended"] as Tab[]).map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => setTab(t)}
              className={`rounded-lg px-3 py-1.5 transition-colors ${
                tab === t
                  ? "bg-[#0A2463] text-white"
                  : "text-[#3B4A62] hover:bg-[#E8EEF5]"
              }`}
            >
              {t === "all"
                ? "All mechanics"
                : t === "online"
                  ? "Online now"
                  : t === "pending"
                    ? `Pending KYC (${pendingCount})`
                    : "Suspended"}
            </button>
          ))}
        </div>
      </div>

      {feedback && (
        <div className="rounded-xl border border-[#0A2463]/20 bg-[#EEF2FF] px-4 py-2.5 text-xs font-semibold text-[#0A2463]">
          {feedback}
        </div>
      )}

      <div className="grid gap-5 lg:grid-cols-12">
        {/* Left List */}
        <div className="space-y-2.5 lg:col-span-5">
          {list.map((m) => (
            <button
              key={m.id}
              type="button"
              onClick={() => {
                setSelectedId(m.id);
                setReason("");
              }}
              className={`w-full rounded-xl border p-4 text-left transition-colors ${
                selected?.id === m.id
                  ? "border-[#0A2463] bg-white shadow-sm"
                  : "border-[#D1D9E6] bg-[#F5F7FB] hover:border-[#94A3B8]"
              }`}
            >
              <div className="flex items-start justify-between gap-2">
                <div>
                  <p className="text-sm font-semibold text-[#141E30]">{m.name}</p>
                  <p className="text-xs text-[#55657D]">
                    {m.shopName} · {m.corridor}
                  </p>
                </div>
                <span
                  className={`inline-flex items-center gap-1 rounded-md px-2 py-0.5 text-[11px] font-medium capitalize ${
                    m.kycStatus === "verified"
                      ? "bg-emerald-50 text-[#047857]"
                      : m.kycStatus === "pending"
                        ? "bg-orange-50 text-[#C2410C]"
                        : "bg-red-50 text-[#DC2626]"
                  }`}
                >
                  {m.kycStatus === "verified" && <CheckCircle2 className="h-3 w-3" />}
                  {m.kycStatus}
                </span>
              </div>
              <div className="mt-2.5 flex items-center gap-4 font-mono text-xs tabular-nums text-[#55657D]">
                <span>Tier: {m.tier.toUpperCase()}</span>
                <span>Rating: {m.rating > 0 ? m.rating : "New"}</span>
                <span>Jobs: {m.totalJobs}</span>
              </div>
            </button>
          ))}
        </div>

        {/* Right Scorecard & Smart KYC Panel */}
        <div className="rounded-2xl border border-[#D1D9E6] bg-white p-6 lg:col-span-7">
          {selected ? (
            <div className="space-y-5">
              <div className="flex flex-wrap items-start justify-between gap-3 border-b border-[#D1D9E6] pb-4">
                <div>
                  <div className="flex flex-wrap items-center gap-2">
                    <h2 className="text-lg font-semibold text-[#141E30]">
                      {selected.name}
                    </h2>
                    {selected.kycStatus === "verified" && (
                      <span className="inline-flex items-center gap-1 rounded-md bg-emerald-50 px-2 py-0.5 text-xs font-semibold text-[#047857]">
                        <ShieldCheck className="h-3.5 w-3.5" /> Verified
                      </span>
                    )}
                  </div>
                  <p className="text-sm text-[#55657D]">
                    {selected.shopName} · <span className="font-mono">{selected.phone}</span>
                  </p>
                </div>
                <div className="flex gap-2">
                  <button
                    type="button"
                    onClick={() => toggleMechanicTier(selected.id)}
                    className="rounded-lg border border-[#D1D9E6] px-3 py-1.5 text-xs font-medium text-[#0A2463] hover:bg-[#E8EEF5]"
                  >
                    Switch to {selected.tier === "pro" ? "Free" : "Pro"}
                  </button>
                  <button
                    type="button"
                    onClick={() => toggleMechanicSuspend(selected.id)}
                    className="rounded-lg border border-red-200 px-3 py-1.5 text-xs font-medium text-[#DC2626] hover:bg-red-50"
                  >
                    {selected.status === "suspended" ? "Reinstate" : "Suspend"}
                  </button>
                </div>
              </div>

              <div className="grid gap-3 sm:grid-cols-2">
                <div className="rounded-xl border border-[#D1D9E6] bg-[#E8EEF5] p-4">
                  <div className="flex items-center gap-2 text-xs font-medium text-[#55657D]">
                    <FileCheck2 className="h-4 w-4 text-[#0A2463]" strokeWidth={1.6} /> Aadhaar document
                  </div>
                  <p className="mt-2 font-mono text-sm font-semibold tabular-nums text-[#141E30]">
                    {selected.aadhaarRef}
                  </p>
                  <p className="mt-1 text-xs text-[#55657D]">
                    Private bucket · 5-min signed URL
                  </p>
                </div>
                <div className="rounded-xl border border-[#D1D9E6] bg-[#E8EEF5] p-4">
                  <p className="text-xs font-medium text-[#55657D]">Workshop & fee</p>
                  <p className="mt-2 text-sm font-semibold text-[#141E30]">
                    Base inspection: {formatINR(selected.baseFee)}
                  </p>
                  <p className="mt-1 text-xs text-[#3B4A62]">
                    {selected.specializations.join(", ")}
                  </p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                <div className="rounded-xl bg-[#E8EEF5] p-3">
                  <p className="text-xs text-[#55657D]">Acceptance</p>
                  <p className="mt-0.5 font-mono text-base font-semibold tabular-nums text-[#141E30]">
                    {selected.acceptanceRate}%
                  </p>
                </div>
                <div className="rounded-xl bg-[#E8EEF5] p-3">
                  <p className="text-xs text-[#55657D]">Cancellation</p>
                  <p className="mt-0.5 font-mono text-base font-semibold tabular-nums text-[#141E30]">
                    {selected.cancellationRate}%
                  </p>
                </div>
                <div className="rounded-xl bg-[#E8EEF5] p-3">
                  <p className="text-xs text-[#55657D]">Total earnings</p>
                  <p className="mt-0.5 font-mono text-base font-semibold tabular-nums text-[#141E30]">
                    {formatINR(selected.totalEarnings)}
                  </p>
                </div>
                <div className="rounded-xl bg-[#E8EEF5] p-3">
                  <p className="text-xs text-[#55657D]">Cash due</p>
                  <p className="mt-0.5 font-mono text-base font-semibold tabular-nums text-[#FF5722]">
                    {formatINR(selected.cashCommissionDue)}
                  </p>
                </div>
              </div>

              {/* Status-aware KYC section (no confusing Approve button once already Verified!) */}
              <div className="border-t border-[#D1D9E6] pt-4">
                {selected.kycStatus === "verified" ? (
                  <div className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-emerald-200 bg-emerald-50/75 p-4">
                    <div className="flex items-start gap-2.5">
                      <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-[#059669]" />
                      <div>
                        <p className="text-sm font-semibold text-[#047857]">
                          Already verified & approved
                        </p>
                        <p className="text-xs text-emerald-900/80">
                          This mechanic carries the Verified badge and receives live SOS alerts.
                        </p>
                      </div>
                    </div>
                    <div className="flex flex-wrap gap-2">
                      <Link
                        href="/admin/kyc"
                        className="inline-flex items-center gap-1 rounded-lg border border-emerald-300 bg-white px-3 py-1.5 text-xs font-semibold text-[#047857] hover:bg-emerald-50"
                      >
                        <ExternalLink className="h-3.5 w-3.5" /> View KYC docs
                      </Link>
                      <button
                        type="button"
                        onClick={() => {
                          reviewKyc(selected.id, "rejected", "Re-verification requested by Admin");
                          notify(`Re-verification opened for ${selected.name}.`);
                        }}
                        className="inline-flex items-center gap-1 rounded-lg border border-[#D1D9E6] bg-white px-3 py-1.5 text-xs font-medium text-[#3B4A62] hover:border-[#DC2626] hover:text-[#DC2626]"
                      >
                        <RotateCcw className="h-3.5 w-3.5" /> Revoke / re-verify
                      </button>
                    </div>
                  </div>
                ) : selected.kycStatus === "rejected" ? (
                  <div className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-red-200 bg-red-50/75 p-4">
                    <div className="flex items-start gap-2.5">
                      <XCircle className="mt-0.5 h-5 w-5 shrink-0 text-[#DC2626]" />
                      <div>
                        <p className="text-sm font-semibold text-[#DC2626]">
                          KYC rejected / needs re-verification
                        </p>
                        <p className="text-xs text-red-900/80">
                          Partner cannot receive live SOS jobs until re-verified.
                        </p>
                      </div>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        reviewKyc(selected.id, "verified", "Re-approved after document check");
                        notify(`${selected.name} is now Verified ✓`);
                      }}
                      className="inline-flex items-center gap-1 rounded-lg bg-[#059669] px-4 py-2 text-xs font-semibold text-white hover:bg-emerald-700"
                    >
                      <CheckCircle2 className="h-3.5 w-3.5" /> Re-approve partner
                    </button>
                  </div>
                ) : (
                  <div className="space-y-3">
                    <div className="flex items-center justify-between">
                      <p className="text-xs font-semibold text-[#C2410C]">
                        Action required: Pending KYC verification
                      </p>
                      <Link
                        href="/admin/kyc"
                        className="text-xs font-medium text-[#0A2463] hover:underline"
                      >
                        Open full document inspector
                      </Link>
                    </div>
                    <input
                      value={reason}
                      onChange={(e) => setReason(e.target.value)}
                      placeholder="Verification note / mandatory rejection reason"
                      className="w-full rounded-lg border border-[#D1D9E6] bg-[#E8EEF5] px-3 py-2 text-sm outline-none focus:border-[#0A2463]"
                    />
                    <div className="flex gap-3">
                      <button
                        type="button"
                        onClick={() => {
                          reviewKyc(selected.id, "verified", reason || "Documents verified");
                          setReason("");
                          notify(`${selected.name} approved & Verified ✓`);
                        }}
                        className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg bg-[#059669] py-2.5 text-sm font-semibold text-white hover:bg-emerald-700"
                      >
                        <CheckCircle2 className="h-4 w-4" strokeWidth={1.75} /> Approve partner
                      </button>
                      <button
                        type="button"
                        onClick={() => {
                          if (!reason.trim()) {
                            notify("Please enter a rejection reason first.");
                            return;
                          }
                          reviewKyc(selected.id, "rejected", reason);
                          setReason("");
                          notify(`${selected.name} KYC rejected.`);
                        }}
                        className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border border-red-200 bg-red-50 py-2.5 text-sm font-semibold text-[#DC2626] hover:bg-red-100"
                      >
                        <XCircle className="h-4 w-4" strokeWidth={1.75} /> Reject
                      </button>
                    </div>
                  </div>
                )}
              </div>
            </div>
          ) : null}
        </div>
      </div>
    </div>
  );
}
