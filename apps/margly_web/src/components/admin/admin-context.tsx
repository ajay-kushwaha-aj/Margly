"use client";

import React, { createContext, useContext, useState } from "react";
import {
  AdminDriver,
  AdminJob,
  AdminMechanic,
  AuditLogEntry,
  DisputeRecord,
  FleetAccount,
  GrievanceTicket,
  INITIAL_AUDIT_LOGS,
  INITIAL_DISPUTES,
  INITIAL_DRIVERS,
  INITIAL_FLEETS,
  INITIAL_GRIEVANCES,
  INITIAL_JOBS,
  INITIAL_KYC_SUBMISSIONS,
  INITIAL_MECHANICS,
  INITIAL_PANIC_ALERTS,
  INITIAL_PAYOUTS,
  INITIAL_PRICING,
  KycReviewStatus,
  KycSubmission,
  PanicSosAlert,
  PayoutRecord,
  PricingEngineState,
} from "@/lib/margly-data";
import { AdminRole } from "@/lib/rbac";

interface AdminContextValue {
  role: AdminRole;
  setRole: (role: AdminRole) => void;
  jobs: AdminJob[];
  mechanics: AdminMechanic[];
  drivers: AdminDriver[];
  fleets: FleetAccount[];
  disputes: DisputeRecord[];
  payouts: PayoutRecord[];
  auditLogs: AuditLogEntry[];
  pricing: PricingEngineState;
  kycSubmissions: KycSubmission[];
  panicAlerts: PanicSosAlert[];
  grievances: GrievanceTicket[];
  reviewKycSubmission: (
    id: string,
    status: KycReviewStatus,
    note: string,
    flaggedDocIds?: string[],
  ) => void;
  toggleKycDocVerified: (submissionId: string, docId: string) => void;
  acknowledgePanic: (alertId: string) => void;
  resolvePanic: (alertId: string) => void;
  simulatePanicAlert: () => void;
  replyGrievance: (ticketId: string, text: string) => void;
  resolveGrievance: (ticketId: string) => void;
  forceAssignJob: (jobId: string, mechanicId: string, reason: string) => void;
  reviewKyc: (mechanicId: string, decision: "verified" | "rejected", reason: string) => void;
  toggleMechanicTier: (mechanicId: string) => void;
  toggleMechanicSuspend: (mechanicId: string) => void;
  setDriverTrust: (driverId: string, status: "active" | "flagged" | "blocked", reason?: string) => void;
  recordDriverCancellation: (driverId: string) => void;
  updateCancelThreshold: (nextThreshold: number) => void;
  toggleFleetSurge: (fleetId: string) => void;
  addFleetTrucks: (fleetId: string, count: number) => void;
  settlePayout: (payoutId: string) => void;
  resolveDispute: (disputeId: string, note: string) => void;
  updatePricing: (next: PricingEngineState) => void;
}

const AdminContext = createContext<AdminContextValue | null>(null);

function nowStamp(): string {
  const d = new Date();
  return `${d.toISOString().slice(0, 10)} ${d.toTimeString().slice(0, 5)} IST`;
}

export function AdminProvider({ children }: { children: React.ReactNode }) {
  const [role, setRole] = useState<AdminRole>("super_admin");
  const [jobs, setJobs] = useState<AdminJob[]>(INITIAL_JOBS);
  const [mechanics, setMechanics] = useState<AdminMechanic[]>(INITIAL_MECHANICS);
  const [drivers, setDrivers] = useState<AdminDriver[]>(INITIAL_DRIVERS);
  const [fleets, setFleets] = useState<FleetAccount[]>(INITIAL_FLEETS);
  const [disputes, setDisputes] = useState<DisputeRecord[]>(INITIAL_DISPUTES);
  const [payouts, setPayouts] = useState<PayoutRecord[]>(INITIAL_PAYOUTS);
  const [auditLogs, setAuditLogs] = useState<AuditLogEntry[]>(INITIAL_AUDIT_LOGS);
  const [pricing, setPricing] = useState<PricingEngineState>(INITIAL_PRICING);
  const [kycSubmissions, setKycSubmissions] = useState<KycSubmission[]>(INITIAL_KYC_SUBMISSIONS);
  const [panicAlerts, setPanicAlerts] = useState<PanicSosAlert[]>(INITIAL_PANIC_ALERTS);
  const [grievances, setGrievances] = useState<GrievanceTicket[]>(INITIAL_GRIEVANCES);

  const pushLog = (action: string, target: string, reason: string) => {
    setAuditLogs((prev) => [
      {
        id: `al-${Date.now()}`,
        actor: "Vikram Rathore",
        role,
        action,
        target,
        reason,
        timestamp: nowStamp(),
      },
      ...prev,
    ]);
  };

  const forceAssignJob = (jobId: string, mechanicId: string, reason: string) => {
    const mech = mechanics.find((m) => m.id === mechanicId);
    if (!mech) return;
    setJobs((prev) =>
      prev.map((j) =>
        j.id === jobId
          ? {
              ...j,
              mechanicId: mech.id,
              mechanicName: mech.name,
              status: "accepted",
              waitingMinutes: 0,
              timeline: j.timeline.map((t) =>
                t.label === "Accepted" ? { label: `Force-assigned to ${mech.name}`, time: "Just now", done: true } : t,
              ),
            }
          : j,
      ),
    );
    pushLog("force_assign_job", `${jobId} -> ${mech.name}`, reason || "Manual War Room dispatch");
  };

  const reviewKyc = (mechanicId: string, decision: "verified" | "rejected", reason: string) => {
    const mech = mechanics.find((m) => m.id === mechanicId);
    setMechanics((prev) =>
      prev.map((m) =>
        m.id === mechanicId
          ? { ...m, kycStatus: decision, status: decision === "verified" ? "online" : "offline" }
          : m,
      ),
    );
    pushLog(`kyc_${decision}`, mech?.name ?? mechanicId, reason);
  };

  const toggleMechanicTier = (mechanicId: string) => {
    const mech = mechanics.find((m) => m.id === mechanicId);
    if (!mech) return;
    const nextTier = mech.tier === "pro" ? "free" : "pro";
    setMechanics((prev) => prev.map((m) => (m.id === mechanicId ? { ...m, tier: nextTier } : m)));
    pushLog("change_tier", mech.name, `Changed tier to ${nextTier.toUpperCase()}`);
  };

  const toggleMechanicSuspend = (mechanicId: string) => {
    const mech = mechanics.find((m) => m.id === mechanicId);
    if (!mech) return;
    const nextStatus = mech.status === "suspended" ? "offline" : "suspended";
    setMechanics((prev) => prev.map((m) => (m.id === mechanicId ? { ...m, status: nextStatus } : m)));
    pushLog("toggle_suspend", mech.name, `Status updated to ${nextStatus}`);
  };

  const setDriverTrust = (
    driverId: string,
    status: "active" | "flagged" | "blocked",
    reason?: string,
  ) => {
    const drv = drivers.find((d) => d.id === driverId);
    setDrivers((prev) =>
      prev.map((d) =>
        d.id === driverId
          ? {
              ...d,
              trustStatus: status,
              flaggedReason:
                status === "flagged"
                  ? reason ?? `${d.cancelCount} cancellations in ${pricing.cancelFlagWindowHours}h`
                  : undefined,
              flaggedAt: status === "flagged" ? nowStamp() : undefined,
            }
          : d,
      ),
    );
    pushLog("driver_trust_update", drv?.name ?? driverId, reason ?? `Trust status set to ${status}`);
  };

  const recordDriverCancellation = (driverId: string) => {
    const threshold = pricing.cancelFlagThreshold;
    const windowHrs = pricing.cancelFlagWindowHours;
    const target = drivers.find((d) => d.id === driverId);
    if (!target) return;
    const nextCount = target.cancelCount + 1;
    const shouldAutoFlag = target.trustStatus !== "blocked" && nextCount >= threshold;
    const stamp = nowStamp();
    setDrivers((prev) =>
      prev.map((d) =>
        d.id === driverId
          ? {
              ...d,
              cancelCount: nextCount,
              trustStatus: shouldAutoFlag ? "flagged" : d.trustStatus,
              flaggedReason: shouldAutoFlag
                ? `Auto-flagged: ${nextCount} cancellations in ${windowHrs}h (threshold: ${threshold})`
                : d.flaggedReason,
              flaggedAt: shouldAutoFlag ? stamp : d.flaggedAt,
            }
          : d,
      ),
    );
    if (shouldAutoFlag) {
      pushLog(
        "auto_flag_driver",
        target.name,
        `Auto-flagged after ${nextCount} cancellations (threshold ${threshold} / ${windowHrs}h)`,
      );
    } else {
      pushLog("driver_cancel_recorded", target.name, `Cancellation count updated to ${nextCount}`);
    }
  };

  const updateCancelThreshold = (nextThreshold: number) => {
    const safe = Math.max(1, Math.min(10, Math.round(nextThreshold)));
    const windowHrs = pricing.cancelFlagWindowHours;
    const stamp = nowStamp();
    let newlyFlagged = 0;
    setPricing((prev) => ({ ...prev, cancelFlagThreshold: safe }));
    setDrivers((prev) =>
      prev.map((d) => {
        if (d.trustStatus === "active" && d.cancelCount >= safe) {
          newlyFlagged += 1;
          return {
            ...d,
            trustStatus: "flagged" as const,
            flaggedReason: `Auto-flagged: ${d.cancelCount} cancellations in ${windowHrs}h (threshold: ${safe})`,
            flaggedAt: stamp,
          };
        }
        return d;
      }),
    );
    pushLog(
      "update_cancel_threshold",
      "anti_fraud_policy",
      `Set auto-flag threshold to ${safe} cancels/${windowHrs}h (${newlyFlagged} newly flagged)`,
    );
  };

  const toggleFleetSurge = (fleetId: string) => {
    const fl = fleets.find((f) => f.id === fleetId);
    setFleets((prev) => prev.map((f) => (f.id === fleetId ? { ...f, zeroEmergencySurge: !f.zeroEmergencySurge } : f)));
    pushLog("toggle_fleet_surge", fl?.companyName ?? fleetId, "Updated ₹0 emergency surge benefit");
  };

  const addFleetTrucks = (fleetId: string, count: number) => {
    const fl = fleets.find((f) => f.id === fleetId);
    setFleets((prev) => prev.map((f) => (f.id === fleetId ? { ...f, activeTrucks: f.activeTrucks + count } : f)));
    pushLog("bulk_add_trucks", fl?.companyName ?? fleetId, `Added ${count} trucks via CSV import`);
  };

  const settlePayout = (payoutId: string) => {
    const po = payouts.find((p) => p.id === payoutId);
    setPayouts((prev) => prev.map((p) => (p.id === payoutId ? { ...p, status: "settled" } : p)));
    pushLog("settle_payout", po?.jobCode ?? payoutId, `Marked ₹${po?.netPayout ?? 0} settled`);
  };

  const resolveDispute = (disputeId: string, note: string) => {
    const dp = disputes.find((d) => d.id === disputeId);
    setDisputes((prev) => prev.map((d) => (d.id === disputeId ? { ...d, status: "resolved" } : d)));
    pushLog("resolve_dispute", dp?.jobCode ?? disputeId, note);
  };

  const updatePricing = (next: PricingEngineState) => {
    setPricing(next);
    pushLog("update_pricing_engine", "app_config", `Comm ${next.commissionFreePct}%/${next.commissionProPct}%, Surge ₹${next.emergencySurgeFee}`);
  };

  const reviewKycSubmission = (
    id: string,
    status: KycReviewStatus,
    note: string,
    flaggedDocIds?: string[],
  ) => {
    const sub = kycSubmissions.find((s) => s.id === id);
    setKycSubmissions((prev) =>
      prev.map((s) =>
        s.id === id
          ? {
              ...s,
              status,
              reviewerNote: note.trim() || undefined,
              documents: s.documents.map((d) => {
                if (status === "verified") {
                  return { ...d, verified: true, issueNote: undefined };
                }
                if (
                  status === "changes_requested" &&
                  flaggedDocIds &&
                  flaggedDocIds.includes(d.id)
                ) {
                  return { ...d, verified: false, issueNote: note.trim() };
                }
                if (
                  status === "changes_requested" &&
                  (!flaggedDocIds || flaggedDocIds.length === 0) &&
                  !d.verified
                ) {
                  return { ...d, issueNote: note.trim() };
                }
                return d;
              }),
            }
          : s,
      ),
    );
    pushLog(
      `kyc_${status}`,
      sub?.applicantName ?? id,
      flaggedDocIds && flaggedDocIds.length > 0
        ? `${note} (docs: ${flaggedDocIds.length})`
        : note || `KYC status updated to ${status}`,
    );
  };

  const toggleKycDocVerified = (submissionId: string, docId: string) => {
    setKycSubmissions((prev) =>
      prev.map((s) =>
        s.id !== submissionId
          ? s
          : {
              ...s,
              documents: s.documents.map((d) =>
                d.id === docId ? { ...d, verified: !d.verified } : d,
              ),
            },
      ),
    );
  };

  const acknowledgePanic = (alertId: string) => {
    const p = panicAlerts.find((a) => a.id === alertId);
    setPanicAlerts((prev) => prev.map((a) => (a.id === alertId ? { ...a, status: "acknowledged" } : a)));
    pushLog("panic_acknowledged", p?.jobCode ?? alertId, "Ops desk acknowledged Panic SOS alert");
  };

  const resolvePanic = (alertId: string) => {
    const p = panicAlerts.find((a) => a.id === alertId);
    setPanicAlerts((prev) => prev.map((a) => (a.id === alertId ? { ...a, status: "resolved" } : a)));
    pushLog("panic_resolved", p?.jobCode ?? alertId, "Driver confirmed safe / patrol assisted");
  };

  const simulatePanicAlert = () => {
    const stamp = nowStamp();
    const id = `pan-${Date.now()}`;
    const alert: PanicSosAlert = {
      id,
      jobCode: "MRG-9P44X2",
      trackingToken: "track-7b19e4",
      driverName: "Suresh Gurjar",
      phone: "+91 99887 76655",
      truckNo: "HR55AB1234",
      highway: "NH-48",
      landmark: "KM 88 Near Dharuhera Toll (Delhi side)",
      waitingMinutes: 1,
      status: "active",
      triggeredAt: stamp,
      note: "Simulated Panic SOS — driver requested immediate safety callback.",
    };
    setPanicAlerts((prev) => [alert, ...prev]);
    pushLog("panic_triggered", alert.jobCode, "Live Panic SOS test alert added to support desk");
  };

  const replyGrievance = (ticketId: string, text: string) => {
    const clean = text.trim();
    if (!clean) return;
    const tkt = grievances.find((g) => g.id === ticketId);
    const time = new Date().toTimeString().slice(0, 5) + " IST";
    setGrievances((prev) =>
      prev.map((g) =>
        g.id === ticketId
          ? {
              ...g,
              status: g.status === "open" ? "investigating" : g.status,
              messages: [...g.messages, { sender: "support", text: clean, time }],
            }
          : g,
      ),
    );
    pushLog("grievance_reply", tkt?.ticketCode ?? ticketId, clean.slice(0, 80));
  };

  const resolveGrievance = (ticketId: string) => {
    const tkt = grievances.find((g) => g.id === ticketId);
    setGrievances((prev) => prev.map((g) => (g.id === ticketId ? { ...g, status: "resolved" } : g)));
    pushLog("grievance_resolved", tkt?.ticketCode ?? ticketId, "Ticket closed after resolution");
  };

  return (
    <AdminContext.Provider
      value={{
        role,
        setRole,
        jobs,
        mechanics,
        drivers,
        fleets,
        disputes,
        payouts,
        auditLogs,
        pricing,
        kycSubmissions,
        panicAlerts,
        grievances,
        reviewKycSubmission,
        toggleKycDocVerified,
        acknowledgePanic,
        resolvePanic,
        simulatePanicAlert,
        replyGrievance,
        resolveGrievance,
        forceAssignJob,
        reviewKyc,
        toggleMechanicTier,
        toggleMechanicSuspend,
        setDriverTrust,
        recordDriverCancellation,
        updateCancelThreshold,
        toggleFleetSurge,
        addFleetTrucks,
        settlePayout,
        resolveDispute,
        updatePricing,
      }}
    >
      {children}
    </AdminContext.Provider>
  );
}

export function useAdmin() {
  const ctx = useContext(AdminContext);
  if (!ctx) throw new Error("useAdmin must be used inside AdminProvider");
  return ctx;
}
