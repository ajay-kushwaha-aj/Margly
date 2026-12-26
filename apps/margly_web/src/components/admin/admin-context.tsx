"use client";

import React, { createContext, useContext, useState } from "react";
import {
  AdminDriver,
  AdminJob,
  AdminMechanic,
  AuditLogEntry,
  DisputeRecord,
  FleetAccount,
  INITIAL_AUDIT_LOGS,
  INITIAL_DISPUTES,
  INITIAL_DRIVERS,
  INITIAL_FLEETS,
  INITIAL_JOBS,
  INITIAL_MECHANICS,
  INITIAL_PAYOUTS,
  INITIAL_PRICING,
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
  forceAssignJob: (jobId: string, mechanicId: string, reason: string) => void;
  reviewKyc: (mechanicId: string, decision: "verified" | "rejected", reason: string) => void;
  toggleMechanicTier: (mechanicId: string) => void;
  toggleMechanicSuspend: (mechanicId: string) => void;
  setDriverTrust: (driverId: string, status: "active" | "flagged" | "blocked") => void;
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

  const setDriverTrust = (driverId: string, status: "active" | "flagged" | "blocked") => {
    const drv = drivers.find((d) => d.id === driverId);
    setDrivers((prev) => prev.map((d) => (d.id === driverId ? { ...d, trustStatus: status } : d)));
    pushLog("driver_trust_update", drv?.name ?? driverId, `Trust status set to ${status}`);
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
        forceAssignJob,
        reviewKyc,
        toggleMechanicTier,
        toggleMechanicSuspend,
        setDriverTrust,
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
