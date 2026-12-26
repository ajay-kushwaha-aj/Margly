"use client";

import { useState } from "react";
import { Image as ImageIcon, Mic, Phone, Wrench } from "lucide-react";
import { AdminJob } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

export default function LiveMapWarRoomPage() {
  const { jobs, mechanics, forceAssignJob } = useAdmin();
  const [selectedJob, setSelectedJob] = useState<AdminJob | null>(jobs[0] ?? null);
  const [chosenMech, setChosenMech] = useState<string>(mechanics.find((m) => m.kycStatus === "verified")?.id ?? "");
  const [reason, setReason] = useState("Manual NH-48 highway dispatch override");

  const activeJobs = jobs.filter((j) => j.status !== "cancelled" && j.status !== "completed");
  const freeMechanics = mechanics.filter((m) => m.status === "online" || m.status === "busy");

  const handleAssign = () => {
    if (!selectedJob || !chosenMech) return;
    forceAssignJob(selectedJob.id, chosenMech, reason);
    const updatedMech = mechanics.find((m) => m.id === chosenMech);
    setSelectedJob((prev) =>
      prev ? { ...prev, status: "accepted", mechanicId: chosenMech, mechanicName: updatedMech?.name ?? null } : null,
    );
  };

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Live dispatch command center</h1>
          <p className="text-sm text-[var(--margly-text-secondary)]">
            Interactive NH-48 war room map · Ready for Google Maps JS API (@vis.gl/react-google-maps) key
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-4 text-xs font-medium text-[var(--margly-text-secondary)]">
          <span className="flex items-center gap-1.5"><span className="h-2.5 w-2.5 rounded-full bg-red-600" /> Searching</span>
          <span className="flex items-center gap-1.5"><span className="h-2.5 w-2.5 rounded-full bg-blue-600" /> En route</span>
          <span className="flex items-center gap-1.5"><span className="h-2.5 w-2.5 rounded-full bg-[var(--margly-highway-orange)]" /> In progress</span>
          <span className="flex items-center gap-1.5"><span className="h-2.5 w-2.5 rounded-full bg-[var(--margly-emerald)]" /> Online mechanic</span>
        </div>
      </div>

      <div className="grid gap-5 lg:grid-cols-12">
        {/* Interactive War Room Map Surface */}
        <div className="relative h-[540px] overflow-hidden rounded-2xl border border-[var(--margly-border)] bg-[var(--margly-midnight-slate)] lg:col-span-8">
          <svg className="absolute inset-0 h-full w-full opacity-20" viewBox="0 0 800 540" preserveAspectRatio="none">
            {Array.from({ length: 16 }).map((_, i) => (
              <line key={`v-${i}`} x1={i * 55} y1="0" x2={i * 55} y2="540" stroke="#94a3b8" strokeWidth="1" />
            ))}
            {Array.from({ length: 10 }).map((_, i) => (
              <line key={`h-${i}`} x1="0" y1={i * 58} x2="800" y2={i * 58} stroke="#94a3b8" strokeWidth="1" />
            ))}
            <path d="M 80 480 Q 380 300 720 80" stroke="#ff5722" strokeWidth="10" fill="none" strokeLinecap="round" opacity="0.8" />
          </svg>

          <div className="absolute left-4 top-4 rounded-lg bg-slate-900/80 px-3 py-1.5 text-xs font-medium text-slate-200">
            NH-48 Corridor: Kotputli — Behror — Neemrana — Manesar — Gurugram
          </div>

          {/* Free/Busy Mechanics */}
          {freeMechanics.map((m) => (
            <div
              key={m.id}
              style={{ left: `${m.mapX}%`, top: `${m.mapY}%` }}
              className="absolute -translate-x-1/2 -translate-y-1/2"
              title={`${m.name} (${m.status})`}
            >
              <div className={`flex h-7 w-7 items-center justify-center rounded-full border-2 border-white text-white shadow ${m.status === "online" ? "bg-[var(--margly-emerald)]" : "bg-blue-600"}`}>
                <Wrench className="h-3.5 w-3.5" strokeWidth={2} />
              </div>
              <span className="mt-0.5 block whitespace-nowrap rounded bg-slate-900/85 px-1.5 py-0.5 text-[10px] text-white">
                {m.name.split(" ")[0]}
              </span>
            </div>
          ))}

          {/* Breakdown Job Pins */}
          {activeJobs.map((j) => {
            const pinColor =
              j.status === "searching"
                ? "bg-red-600"
                : j.status === "accepted"
                  ? "bg-blue-600"
                  : "bg-[var(--margly-highway-orange)]";
            const selected = selectedJob?.id === j.id;
            return (
              <button
                key={j.id}
                type="button"
                onClick={() => setSelectedJob(j)}
                style={{ left: `${j.mapX}%`, top: `${j.mapY}%` }}
                className="absolute -translate-x-1/2 -translate-y-1/2 focus-visible:outline-none"
              >
                {j.status === "searching" && (
                  <span className="absolute inset-0 h-9 w-9 -translate-x-0.5 -translate-y-0.5 animate-ping rounded-full bg-red-500 opacity-55" />
                )}
                <div
                  className={`relative flex h-8 w-8 items-center justify-center rounded-full border-2 text-[10px] font-semibold text-white ${pinColor} ${
                    selected ? "border-yellow-300 ring-4 ring-white/30" : "border-white"
                  }`}
                >
                  SOS
                </div>
                <span className="mt-1 block whitespace-nowrap rounded bg-white px-1.5 py-0.5 text-[10px] font-semibold text-[var(--margly-midnight-slate)]">
                  {j.jobCode}
                </span>
              </button>
            );
          })}
        </div>

        {/* Side Drawer: Selected Breakdown + Force Assign */}
        <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-5 lg:col-span-4">
          {selectedJob ? (
            <div className="space-y-4">
              <div className="flex items-start justify-between">
                <div>
                  <p className="text-xs text-[var(--margly-text-muted)]">{selectedJob.highway} · {selectedJob.direction}</p>
                  <h2 className="text-lg font-semibold text-[var(--margly-royal-blue)]">{selectedJob.jobCode}</h2>
                </div>
                <span
                  className={`rounded-full px-2.5 py-1 text-xs font-medium ${
                    selectedJob.status === "searching"
                      ? "bg-red-50 text-[var(--margly-danger)]"
                      : "bg-emerald-50 text-[var(--margly-emerald-ink)]"
                  }`}
                >
                  {selectedJob.status.replace("_", " ")}
                </span>
              </div>

              <div className="rounded-xl bg-[var(--margly-pearl-canvas)] p-3.5 text-sm">
                <p className="font-medium">{selectedJob.truckNo} · {selectedJob.truckType}</p>
                <p className="text-[var(--margly-highway-orange)]">{selectedJob.issue}</p>
                <p className="mt-1 text-xs text-[var(--margly-text-secondary)]">{selectedJob.landmark}</p>
              </div>

              <div className="flex items-center justify-between text-sm">
                <div>
                  <p className="text-xs text-[var(--margly-text-muted)]">Driver</p>
                  <p className="font-medium">{selectedJob.driverName}</p>
                </div>
                <a href={`tel:${selectedJob.driverPhone}`} className="inline-flex items-center gap-1 rounded-lg border border-[var(--margly-border)] px-2.5 py-1.5 text-xs font-medium text-[var(--margly-royal-blue)]">
                  <Phone className="h-3.5 w-3.5" strokeWidth={1.6} /> Call driver
                </a>
              </div>

              <div className="flex gap-2">
                {selectedJob.hasVoiceNote && (
                  <span className="inline-flex items-center gap-1.5 rounded-lg bg-[var(--margly-pearl-canvas)] px-3 py-2 text-xs font-medium">
                    <Mic className="h-3.5 w-3.5 text-[var(--margly-emerald)]" strokeWidth={1.6} /> Voice note (18s)
                  </span>
                )}
                {selectedJob.photosCount > 0 && (
                  <span className="inline-flex items-center gap-1.5 rounded-lg bg-[var(--margly-pearl-canvas)] px-3 py-2 text-xs font-medium">
                    <ImageIcon className="h-3.5 w-3.5 text-[var(--margly-royal-blue)]" strokeWidth={1.6} /> {selectedJob.photosCount} photos
                  </span>
                )}
              </div>

              <div className="border-t border-[var(--margly-border)] pt-4">
                <h3 className="text-xs font-semibold text-[var(--margly-text-primary)]">Manual override / force assign</h3>
                <select
                  value={chosenMech}
                  onChange={(e) => setChosenMech(e.target.value)}
                  className="mt-2 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-sm"
                >
                  {mechanics
                    .filter((m) => m.kycStatus === "verified")
                    .map((m) => (
                      <option key={m.id} value={m.id}>
                        {m.name} ({m.corridor} · {m.tier.toUpperCase()})
                      </option>
                    ))}
                </select>
                <input
                  value={reason}
                  onChange={(e) => setReason(e.target.value)}
                  placeholder="Reason for audit log"
                  className="mt-2 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2 text-xs"
                />
                <button
                  type="button"
                  onClick={handleAssign}
                  className="mt-3 w-full rounded-lg bg-[var(--margly-highway-orange)] py-2.5 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
                >
                  Force assign mechanic
                </button>
              </div>
            </div>
          ) : (
            <p className="text-sm text-[var(--margly-text-muted)]">Select a breakdown pin on the map to inspect details and override dispatch.</p>
          )}
        </div>
      </div>
    </div>
  );
}
