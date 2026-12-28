"use client";

import Link from "next/link";
import { useState } from "react";
import {
  AlertTriangle,
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  Clock,
  ExternalLink,
  Image as ImageIcon,
  Layers,
  MapPin,
  Mic,
  Phone,
  ShieldAlert,
  ShieldCheck,
  Star,
  Wrench,
} from "lucide-react";
import { AdminJob, formatINR } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

type MapFilter = "all" | "searching" | "assigned";

// Ordered Kotputli (KM 165, West) -> Gurugram (KM 30, East) along NH-48
const KM_NODES = [
  { km: "KM 165", town: "Kotputli", x: 9 },
  { km: "KM 134", town: "Behror", x: 26 },
  { km: "KM 104", town: "Neemrana", x: 44 },
  { km: "KM 78", town: "Dharuhera", x: 61 },
  { km: "KM 46", town: "Manesar", x: 78 },
  { km: "KM 30", town: "Gurugram", x: 92 },
];

function laneForJob(j: AdminJob): "jpr_to_del" | "del_to_jpr" {
  const dir = j.direction.toLowerCase();
  if (dir.includes("jaipur to delhi")) return "jpr_to_del";
  return "del_to_jpr";
}

function laneXForJob(j: AdminJob): number {
  const text = `${j.landmark} ${j.jobCode}`.toLowerCase();
  if (text.includes("behror") || text.includes("134")) return 26;
  if (text.includes("neemrana") || text.includes("104") || text.includes("122")) return 44;
  if (text.includes("dharuhera") || text.includes("78")) return 61;
  if (text.includes("manesar") || text.includes("46")) return 78;
  return Math.max(12, Math.min(88, j.mapX));
}

function xForMechanic(corridor: string, fallback: number): number {
  const c = corridor.toLowerCase();
  if (c.includes("kotputli")) return 15;
  if (c.includes("behror")) return 31;
  if (c.includes("neemrana")) return 49;
  if (c.includes("dharuhera")) return 65;
  if (c.includes("manesar")) return 81;
  if (c.includes("gurugram")) return 89;
  return Math.max(12, Math.min(88, fallback));
}

export default function LiveMapWarRoomPage() {
  const { jobs, mechanics, forceAssignJob } = useAdmin();
  const [filter, setFilter] = useState<MapFilter>("all");
  const [showMechanics, setShowMechanics] = useState(true);
  const [selectedKind, setSelectedKind] = useState<"job" | "mechanic">("job");
  const [selectedId, setSelectedId] = useState<string>(jobs[0]?.id ?? "");
  const [chosenMech, setChosenMech] = useState<string>(
    mechanics.find((m) => m.kycStatus === "verified")?.id ?? "",
  );
  const [chosenJobForMech, setChosenJobForMech] = useState<string>(
    jobs.find((j) => j.status === "searching")?.id ?? jobs[0]?.id ?? "",
  );
  const [reason, setReason] = useState("NH-48 manual dispatch override");
  const [toast, setToast] = useState<string | null>(null);

  const activeJobs = jobs.filter(
    (j) => j.status !== "cancelled" && j.status !== "completed",
  );
  const visibleJobs = activeJobs.filter((j) => {
    if (filter === "searching") return j.status === "searching";
    if (filter === "assigned") return j.status !== "searching";
    return true;
  });
  const liveMechanics = mechanics.filter(
    (m) => m.status === "online" || m.status === "busy",
  );
  const urgentCount = activeJobs.filter(
    (j) => j.status === "searching" && j.waitingMinutes >= 3,
  ).length;
  const onlineCount = mechanics.filter((m) => m.status === "online").length;
  const busyCount = mechanics.filter((m) => m.status === "busy").length;

  const selectedJob =
    selectedKind === "job"
      ? jobs.find((j) => j.id === selectedId) ?? activeJobs[0] ?? null
      : null;
  const selectedMechanic =
    selectedKind === "mechanic"
      ? mechanics.find((m) => m.id === selectedId) ?? liveMechanics[0] ?? null
      : null;

  function showToast(msg: string) {
    setToast(msg);
    setTimeout(() => setToast(null), 2800);
  }

  function handleForceAssign(jobId: string, mechId: string, note: string) {
    if (!jobId || !mechId) return;
    forceAssignJob(jobId, mechId, note);
    const m = mechanics.find((x) => x.id === mechId);
    const j = jobs.find((x) => x.id === jobId);
    showToast(`Assigned ${m?.name ?? "mechanic"} to ${j?.jobCode ?? "job"} ✓`);
  }

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-[#141E30]">
            Live dispatch command center
          </h1>
          <p className="mt-0.5 text-sm text-[#55657D]">
            Opposite-lane NH-48 strip view separating Jaipur → Delhi and Delhi → Jaipur carriageways
          </p>
        </div>

        <div className="inline-flex items-center gap-2 rounded-lg border border-[#D1D9E6] bg-white px-3 py-1.5 text-xs font-medium text-[#3B4A62]">
          <Layers className="h-3.5 w-3.5 text-[#0A2463]" />
          Schematic mode · Ready for MapLibre / Google Maps tiles
        </div>
      </div>

      {/* Compact KPI Row */}
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        <div className="rounded-xl border border-[#D1D9E6] bg-white px-4 py-3">
          <p className="text-[11px] text-[#55657D]">Active SOS</p>
          <p className="mt-0.5 font-mono text-lg font-semibold tabular-nums text-[#141E30]">
            {activeJobs.length}
          </p>
        </div>
        <div className="rounded-xl border border-red-200 bg-red-50/75 px-4 py-3">
          <p className="text-[11px] text-[#DC2626]">Escalated (&gt;3 min)</p>
          <p className="mt-0.5 font-mono text-lg font-semibold tabular-nums text-[#DC2626]">
            {urgentCount}
          </p>
        </div>
        <div className="rounded-xl border border-emerald-200 bg-emerald-50/70 px-4 py-3">
          <p className="text-[11px] text-[#047857]">Online mechanics</p>
          <p className="mt-0.5 font-mono text-lg font-semibold tabular-nums text-[#047857]">
            {onlineCount}
          </p>
        </div>
        <div className="rounded-xl border border-[#D1D9E6] bg-white px-4 py-3">
          <p className="text-[11px] text-[#55657D]">On active job</p>
          <p className="mt-0.5 font-mono text-lg font-semibold tabular-nums text-[#0A2463]">
            {busyCount}
          </p>
        </div>
      </div>

      {/* Filter Controls */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="inline-flex rounded-xl border border-[#D1D9E6] bg-white p-1 text-xs font-medium">
          {(
            [
              { key: "all", label: `All active (${activeJobs.length})` },
              {
                key: "searching",
                label: `Searching (${activeJobs.filter((j) => j.status === "searching").length})`,
              },
              {
                key: "assigned",
                label: `Assigned (${activeJobs.filter((j) => j.status !== "searching").length})`,
              },
            ] as const
          ).map((f) => (
            <button
              key={f.key}
              type="button"
              onClick={() => setFilter(f.key)}
              className={`rounded-lg px-3.5 py-1.5 ${
                filter === f.key
                  ? "bg-[#0A2463] text-white"
                  : "text-[#3B4A62] hover:bg-[#E8EEF5]"
              }`}
            >
              {f.label}
            </button>
          ))}
        </div>

        <div className="flex flex-wrap items-center gap-4 text-xs text-[#3B4A62]">
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-[#DC2626]" /> Searching
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-[#2563EB]" /> En route
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-[#FF5722]" /> In progress
          </span>
          <label className="inline-flex cursor-pointer items-center gap-2 rounded-lg border border-[#D1D9E6] bg-white px-3 py-1.5 font-medium">
            <input
              type="checkbox"
              checked={showMechanics}
              onChange={(e) => setShowMechanics(e.target.checked)}
              className="h-3.5 w-3.5 accent-[#0A2463]"
            />
            Mechanics ({liveMechanics.length})
          </label>
        </div>
      </div>

      {toast && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-2.5 text-xs font-semibold text-[#047857]">
          <CheckCircle2 className="h-4 w-4" />
          {toast}
        </div>
      )}

      {/* Main Split View: Clean Dual-Carriageway Strip + Organized Inspector */}
      <div className="grid gap-5 lg:grid-cols-12">
        {/* Dual-Carriageway NH-48 Highway Schematic */}
        <div className="flex flex-col justify-between overflow-hidden rounded-2xl border border-[#1E293B] bg-[#0B152B] p-5 text-white lg:col-span-8">
          <div className="mb-4 flex flex-wrap items-center justify-between gap-2 text-xs">
            <span className="font-semibold text-white">NH-48 Dual Carriageway</span>
            <span className="inline-flex items-center gap-1.5 font-mono text-[11px] text-slate-300">
              West (Jaipur / Kotputli) <ArrowRight className="h-3 w-3 text-[#FF5722]" /> East (Gurugram / Delhi)
            </span>
          </div>

          <div className="space-y-2.5">
            {/* LANE 1: Jaipur -> Delhi (Northbound / Upper Carriageway) */}
            <div className="relative h-36 rounded-xl border border-sky-400/20 bg-[#112040] px-3 pt-2.5">
              <div className="flex items-center justify-between text-[11px] font-medium text-sky-300">
                <span className="inline-flex items-center gap-1.5">
                  <ArrowRight className="h-3.5 w-3.5" />
                  Lane A · Jaipur to Delhi (Northbound)
                </span>
                <span className="font-mono text-[10px] text-sky-300/75">
                  Service road side ↑
                </span>
              </div>

              <div className="pointer-events-none absolute inset-x-0 bottom-7 border-t border-dashed border-white/15" />

              {visibleJobs
                .filter((j) => laneForJob(j) === "jpr_to_del")
                .map((j) => {
                  const x = laneXForJob(j);
                  const isSelected = selectedKind === "job" && selectedJob?.id === j.id;
                  const pinBg =
                    j.status === "searching"
                      ? "bg-[#DC2626]"
                      : j.status === "accepted"
                        ? "bg-[#2563EB]"
                        : "bg-[#FF5722]";
                  return (
                    <button
                      key={j.id}
                      type="button"
                      onClick={() => {
                        setSelectedKind("job");
                        setSelectedId(j.id);
                      }}
                      style={{ left: `${x}%` }}
                      className="group absolute bottom-3 -translate-x-1/2 focus-visible:outline-none"
                    >
                      <div
                        className={`mx-auto flex h-9 w-9 items-center justify-center rounded-full border-2 text-[10px] font-bold text-white shadow-lg transition-transform group-hover:scale-105 ${pinBg} ${
                          isSelected ? "border-yellow-300 ring-4 ring-yellow-300/30" : "border-white"
                        }`}
                      >
                        SOS
                      </div>
                      <span
                        className={`mt-1 block whitespace-nowrap rounded px-1.5 py-0.5 font-mono text-[10px] font-semibold ${
                          isSelected ? "bg-yellow-300 text-[#0B152B]" : "bg-white text-[#0B152B]"
                        }`}
                      >
                        {j.jobCode}
                      </span>
                    </button>
                  );
                })}
            </div>

            {/* CENTER MEDIAN WITH ZERO-COLLISION KM MILESTONES */}
            <div className="relative h-12 rounded-lg border border-orange-500/30 bg-[#1B2434]">
              <div className="pointer-events-none absolute inset-x-4 top-1/2 border-t-2 border-dashed border-[#FF5722]/70" />
              {KM_NODES.map((node) => (
                <div
                  key={node.km}
                  style={{ left: `${node.x}%` }}
                  className="pointer-events-none absolute top-1/2 -translate-x-1/2 -translate-y-1/2 rounded-md border border-slate-600 bg-[#0B152B] px-2 py-0.5 text-center leading-tight"
                >
                  <p className="font-mono text-[9.5px] font-semibold text-orange-300">
                    {node.km}
                  </p>
                  <p className="text-[9px] text-slate-300">{node.town}</p>
                </div>
              ))}
            </div>

            {/* LANE 2: Delhi -> Jaipur (Southbound / Lower Carriageway) */}
            <div className="relative h-36 rounded-xl border border-indigo-400/20 bg-[#13223D] px-3 pt-2.5">
              <div className="flex items-center justify-between text-[11px] font-medium text-indigo-300">
                <span className="inline-flex items-center gap-1.5">
                  <ArrowLeft className="h-3.5 w-3.5" />
                  Lane B · Delhi to Jaipur (Southbound)
                </span>
                <span className="font-mono text-[10px] text-indigo-300/75">
                  Service road side ↓
                </span>
              </div>

              <div className="pointer-events-none absolute inset-x-0 bottom-7 border-t border-dashed border-white/15" />

              {visibleJobs
                .filter((j) => laneForJob(j) === "del_to_jpr")
                .map((j) => {
                  const x = laneXForJob(j);
                  const isSelected = selectedKind === "job" && selectedJob?.id === j.id;
                  const pinBg =
                    j.status === "searching"
                      ? "bg-[#DC2626]"
                      : j.status === "accepted"
                        ? "bg-[#2563EB]"
                        : "bg-[#FF5722]";
                  return (
                    <button
                      key={j.id}
                      type="button"
                      onClick={() => {
                        setSelectedKind("job");
                        setSelectedId(j.id);
                      }}
                      style={{ left: `${x}%` }}
                      className="group absolute bottom-3 -translate-x-1/2 focus-visible:outline-none"
                    >
                      <div
                        className={`mx-auto flex h-9 w-9 items-center justify-center rounded-full border-2 text-[10px] font-bold text-white shadow-lg transition-transform group-hover:scale-105 ${pinBg} ${
                          isSelected ? "border-yellow-300 ring-4 ring-yellow-300/30" : "border-white"
                        }`}
                      >
                        SOS
                      </div>
                      <span
                        className={`mt-1 block whitespace-nowrap rounded px-1.5 py-0.5 font-mono text-[10px] font-semibold ${
                          isSelected ? "bg-yellow-300 text-[#0B152B]" : "bg-white text-[#0B152B]"
                        }`}
                      >
                        {j.jobCode}
                      </span>
                    </button>
                  );
                })}
            </div>

            {/* DEDICATED MECHANIC SERVICE-ROAD STRIP (ZERO OVERLAP!) */}
            {showMechanics && (
              <div className="relative h-24 rounded-xl border border-emerald-500/25 bg-[#0E1E2B] px-3 pt-2">
                <p className="text-[11px] font-medium text-emerald-300">
                  Nearby mechanics along NH-48 (click wrench to inspect or dispatch)
                </p>
                {liveMechanics.map((m) => {
                  const x = xForMechanic(m.corridor, m.mapX);
                  const isSelected =
                    selectedKind === "mechanic" && selectedMechanic?.id === m.id;
                  return (
                    <button
                      key={m.id}
                      type="button"
                      onClick={() => {
                        setSelectedKind("mechanic");
                        setSelectedId(m.id);
                      }}
                      style={{ left: `${x}%` }}
                      className="group absolute bottom-2.5 -translate-x-1/2 focus-visible:outline-none"
                    >
                      <div
                        className={`mx-auto flex h-8 w-8 items-center justify-center rounded-full border-2 text-white shadow transition-transform group-hover:scale-105 ${
                          m.status === "online" ? "bg-[#10B981]" : "bg-[#2563EB]"
                        } ${isSelected ? "border-yellow-300 ring-4 ring-emerald-400/35" : "border-white"}`}
                      >
                        <Wrench className="h-3.5 w-3.5" strokeWidth={2.2} />
                      </div>
                      <span
                        className={`mt-1 block whitespace-nowrap rounded px-1.5 py-0.5 text-[10px] font-medium ${
                          isSelected
                            ? "bg-yellow-300 text-[#0B152B]"
                            : "bg-[#0B152B] text-emerald-200"
                        }`}
                      >
                        {m.name.split(" ")[0]} · {m.status === "online" ? "Free" : "Busy"}
                      </span>
                    </button>
                  );
                })}
              </div>
            )}
          </div>
        </div>

        {/* Clean, De-cluttered 3-Block Inspector Drawer */}
        <div className="flex flex-col rounded-2xl border border-[#D1D9E6] bg-white lg:col-span-4">
          {selectedKind === "job" && selectedJob ? (
            <div className="flex h-full flex-col divide-y divide-[#D1D9E6]">
              {/* Block 1: Identity & Carriageway */}
              <div className="p-5">
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <h2 className="font-mono text-lg font-semibold text-[#0A2463]">
                      {selectedJob.jobCode}
                    </h2>
                    <span className="mt-1 inline-flex items-center gap-1 rounded-md bg-[#E8EEF5] px-2 py-0.5 text-[11px] font-semibold text-[#0A2463]">
                      {selectedJob.direction}
                    </span>
                  </div>
                  <span
                    className={`rounded-md px-2.5 py-1 text-xs font-medium capitalize ${
                      selectedJob.status === "searching"
                        ? "bg-red-100 text-[#DC2626]"
                        : "bg-emerald-50 text-[#047857]"
                    }`}
                  >
                    {selectedJob.status.replace("_", " ")}
                  </span>
                </div>

                <div className="mt-4 space-y-1 text-sm">
                  <p className="font-semibold text-[#141E30]">
                    <span className="font-mono">{selectedJob.truckNo}</span> · {selectedJob.truckType}
                  </p>
                  <p className="font-medium text-[#FF5722]">{selectedJob.issue}</p>
                  <p className="flex items-center gap-1.5 text-xs text-[#55657D]">
                    <MapPin className="h-3.5 w-3.5 shrink-0" />
                    {selectedJob.landmark}
                  </p>
                  {selectedJob.waitingMinutes > 0 && (
                    <p className="flex items-center gap-1.5 pt-0.5 text-xs font-semibold text-[#DC2626] tabular-nums">
                      <Clock className="h-3.5 w-3.5" /> Waiting {selectedJob.waitingMinutes} min
                    </p>
                  )}
                </div>
              </div>

              {/* Block 2: Driver & Media */}
              <div className="space-y-3 p-5">
                <div className="flex items-center justify-between gap-3">
                  <div>
                    <p className="text-[11px] text-[#55657D]">Driver</p>
                    <p className="text-sm font-semibold text-[#141E30]">
                      {selectedJob.driverName}
                    </p>
                    <p className="font-mono text-xs text-[#55657D]">
                      {selectedJob.driverPhone}
                    </p>
                  </div>
                  <div className="flex gap-1.5">
                    <a
                      href={`tel:${selectedJob.driverPhone.replace(/\s+/g, "")}`}
                      className="inline-flex h-9 items-center gap-1 rounded-lg border border-[#D1D9E6] px-3 text-xs font-semibold text-[#0A2463] hover:bg-[#E8EEF5]"
                    >
                      <Phone className="h-3.5 w-3.5" /> Call
                    </a>
                    <Link
                      href={`/track/${selectedJob.trackingToken}`}
                      className="inline-flex h-9 items-center gap-1 rounded-lg border border-[#D1D9E6] px-2.5 text-xs font-medium text-[#3B4A62] hover:bg-[#E8EEF5]"
                      title="Open live tracker"
                    >
                      <ExternalLink className="h-3.5 w-3.5" />
                    </Link>
                  </div>
                </div>

                {(selectedJob.hasVoiceNote || selectedJob.photosCount > 0) && (
                  <div className="flex flex-wrap gap-2 text-xs">
                    {selectedJob.hasVoiceNote && (
                      <span className="inline-flex items-center gap-1 rounded-md bg-[#E8EEF5] px-2.5 py-1 font-medium text-[#3B4A62]">
                        <Mic className="h-3 w-3 text-[#059669]" /> Voice 18s
                      </span>
                    )}
                    {selectedJob.photosCount > 0 && (
                      <span className="inline-flex items-center gap-1 rounded-md bg-[#E8EEF5] px-2.5 py-1 font-medium text-[#3B4A62]">
                        <ImageIcon className="h-3 w-3 text-[#0A2463]" /> {selectedJob.photosCount} photos
                      </span>
                    )}
                  </div>
                )}
              </div>

              {/* Block 3: Dispatch Override */}
              <div className="mt-auto space-y-2.5 p-5">
                <p className="text-xs font-semibold text-[#141E30]">
                  Force assign mechanic
                </p>
                <select
                  value={chosenMech}
                  onChange={(e) => setChosenMech(e.target.value)}
                  className="w-full rounded-lg border border-[#D1D9E6] bg-[#E8EEF5] px-3 py-2 text-xs text-[#141E30]"
                >
                  {mechanics
                    .filter((m) => m.kycStatus === "verified")
                    .map((m) => (
                      <option key={m.id} value={m.id}>
                        {m.name} · {m.tier.toUpperCase()} ({m.corridor})
                      </option>
                    ))}
                </select>
                <input
                  value={reason}
                  onChange={(e) => setReason(e.target.value)}
                  placeholder="Audit reason"
                  className="w-full rounded-lg border border-[#D1D9E6] bg-[#E8EEF5] px-3 py-2 text-xs text-[#141E30]"
                />
                <div className="grid grid-cols-3 gap-2 pt-1">
                  <button
                    type="button"
                    onClick={() => handleForceAssign(selectedJob.id, chosenMech, reason)}
                    className="col-span-2 rounded-lg bg-[#FF5722] py-2.5 text-xs font-semibold text-white hover:bg-[#E64A19]"
                  >
                    Force assign
                  </button>
                  <a
                    href="tel:1033"
                    className="inline-flex items-center justify-center gap-1 rounded-lg border border-red-200 bg-red-50 py-2.5 text-xs font-semibold text-[#DC2626]"
                  >
                    <ShieldAlert className="h-3.5 w-3.5" /> 1033
                  </a>
                </div>
              </div>
            </div>
          ) : selectedKind === "mechanic" && selectedMechanic ? (
            <div className="flex h-full flex-col divide-y divide-[#D1D9E6]">
              {/* Block 1 */}
              <div className="p-5">
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <h2 className="text-lg font-semibold text-[#141E30]">
                      {selectedMechanic.name}
                    </h2>
                    <p className="text-xs text-[#55657D]">{selectedMechanic.shopName}</p>
                  </div>
                  <span
                    className={`rounded-md px-2.5 py-1 text-xs font-medium capitalize ${
                      selectedMechanic.status === "online"
                        ? "bg-emerald-100 text-[#047857]"
                        : "bg-blue-100 text-[#1D4ED8]"
                    }`}
                  >
                    {selectedMechanic.status}
                  </span>
                </div>
                <div className="mt-3 flex flex-wrap gap-2 text-[11px] font-medium">
                  <span className="inline-flex items-center gap-1 rounded-md bg-[#E8EEF5] px-2 py-0.5 text-[#0A2463]">
                    <ShieldCheck className="h-3 w-3 text-[#059669]" /> KYC {selectedMechanic.kycStatus}
                  </span>
                  <span className="rounded-md bg-[#0A2463] px-2 py-0.5 uppercase text-white">
                    {selectedMechanic.tier}
                  </span>
                  <span className="inline-flex items-center gap-1 rounded-md bg-amber-50 px-2 py-0.5 text-[#B45309]">
                    <Star className="h-3 w-3" /> {selectedMechanic.rating}
                  </span>
                </div>
              </div>

              {/* Block 2 */}
              <div className="grid grid-cols-2 gap-3 p-5 text-xs">
                <div>
                  <p className="text-[#55657D]">Acceptance</p>
                  <p className="mt-0.5 font-mono text-base font-semibold tabular-nums text-[#141E30]">
                    {selectedMechanic.acceptanceRate}%
                  </p>
                </div>
                <div>
                  <p className="text-[#55657D]">Cash comm. due</p>
                  <p className="mt-0.5 font-mono text-base font-semibold tabular-nums text-[#FF5722]">
                    {formatINR(selectedMechanic.cashCommissionDue)}
                  </p>
                </div>
                <div className="col-span-2 flex gap-2 pt-1">
                  <a
                    href={`tel:${selectedMechanic.phone.replace(/\s+/g, "")}`}
                    className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border border-[#D1D9E6] py-2 font-semibold text-[#0A2463] hover:bg-[#E8EEF5]"
                  >
                    <Phone className="h-3.5 w-3.5" /> Call partner
                  </a>
                  <Link
                    href="/admin/mechanics"
                    className="inline-flex flex-1 items-center justify-center rounded-lg border border-[#D1D9E6] py-2 font-medium text-[#3B4A62] hover:bg-[#E8EEF5]"
                  >
                    Full profile
                  </Link>
                </div>
              </div>

              {/* Block 3 */}
              <div className="mt-auto space-y-2.5 p-5">
                <p className="text-xs font-semibold text-[#141E30]">
                  Quick assign to SOS
                </p>
                <select
                  value={chosenJobForMech}
                  onChange={(e) => setChosenJobForMech(e.target.value)}
                  className="w-full rounded-lg border border-[#D1D9E6] bg-[#E8EEF5] px-3 py-2 text-xs text-[#141E30]"
                >
                  {activeJobs.map((j) => (
                    <option key={j.id} value={j.id}>
                      {j.jobCode} · {j.issue} ({j.direction})
                    </option>
                  ))}
                </select>
                <button
                  type="button"
                  disabled={selectedMechanic.kycStatus !== "verified"}
                  onClick={() =>
                    handleForceAssign(
                      chosenJobForMech,
                      selectedMechanic.id,
                      `Assigned from live corridor strip (${selectedMechanic.name})`,
                    )
                  }
                  className="w-full rounded-lg bg-[#0A2463] py-2.5 text-xs font-semibold text-white hover:bg-[#0B152B] disabled:opacity-45"
                >
                  Assign to selected SOS
                </button>
              </div>
            </div>
          ) : (
            <div className="p-10 text-center text-sm text-[#55657D]">
              Select any SOS marker or mechanic icon on NH-48 to inspect details.
            </div>
          )}
        </div>
      </div>

      {/* Bottom Quick-Focus Queue */}
      <div className="flex flex-wrap gap-2 rounded-xl border border-[#D1D9E6] bg-white p-4">
        <span className="mr-1 self-center text-xs font-semibold text-[#55657D]">
          Quick focus:
        </span>
        {activeJobs.map((j) => (
          <button
            key={j.id}
            type="button"
            onClick={() => {
              setSelectedKind("job");
              setSelectedId(j.id);
            }}
            className={`inline-flex items-center gap-1.5 rounded-lg border px-3 py-1.5 text-xs font-medium ${
              selectedKind === "job" && selectedJob?.id === j.id
                ? "border-[#0A2463] bg-[#0A2463] text-white"
                : "border-[#D1D9E6] bg-[#E8EEF5] text-[#141E30] hover:border-[#0A2463]"
            }`}
          >
            {j.status === "searching" && <AlertTriangle className="h-3 w-3 text-[#DC2626]" />}
            <span className="font-mono">{j.jobCode}</span>
          </button>
        ))}
      </div>
    </div>
  );
}
