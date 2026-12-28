"use client";

import Link from "next/link";
import { useState } from "react";
import {
  AlertOctagon,
  CheckCircle2,
  MapPin,
  MessageSquare,
  PhoneCall,
  Plus,
  Send,
  ShieldAlert,
} from "lucide-react";
import { formatINR } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

type SupportTab = "panic" | "grievances" | "disputes";

export default function AdminSupportPage() {
  const {
    panicAlerts,
    grievances,
    disputes,
    acknowledgePanic,
    resolvePanic,
    simulatePanicAlert,
    replyGrievance,
    resolveGrievance,
    resolveDispute,
  } = useAdmin();

  const [tab, setTab] = useState<SupportTab>("panic");
  const [selectedTicketId, setSelectedTicketId] = useState<string>(grievances[0]?.id ?? "");
  const [replyText, setReplyText] = useState("");
  const [disputeNote, setDisputeNote] = useState("Approved ₹250 partial adjustment after bill check");

  const activePanics = panicAlerts.filter((a) => a.status !== "resolved");
  const openGrievances = grievances.filter((g) => g.status !== "resolved");
  const openDisputes = disputes.filter((d) => d.status !== "resolved");

  const activeTicket = grievances.find((g) => g.id === selectedTicketId) ?? grievances[0] ?? null;

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-[#141E30]">
            Grievance, Help & Panic SOS Desk
          </h1>
          <p className="mt-0.5 text-sm text-[#55657D]">
            Respond immediately to driver Panic SOS alerts, tracked GRV/TKT tickets, and quote disputes
          </p>
        </div>

        <button
          type="button"
          onClick={simulatePanicAlert}
          className="inline-flex items-center gap-1.5 rounded-lg border border-red-300 bg-red-50 px-3.5 py-2 text-xs font-semibold text-[#DC2626] hover:bg-red-100"
        >
          <Plus className="h-3.5 w-3.5" /> Simulate Panic SOS
        </button>
      </div>

      {/* Unified Support Tabs */}
      <div className="inline-flex flex-wrap rounded-xl border border-[#D1D9E6] bg-white p-1 text-xs font-medium">
        {(
          [
            { key: "panic", label: "Panic SOS alerts", count: activePanics.length, danger: true },
            { key: "grievances", label: "Grievances & tickets", count: openGrievances.length, danger: false },
            { key: "disputes", label: "Quote disputes", count: openDisputes.length, danger: false },
          ] as const
        ).map((item) => {
          const active = tab === item.key;
          return (
            <button
              key={item.key}
              type="button"
              onClick={() => setTab(item.key)}
              className={`inline-flex items-center gap-2 rounded-lg px-4 py-2 transition-colors ${
                active
                  ? item.danger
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
                    : item.danger && item.count > 0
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

      {/* PANIC SOS PANEL */}
      {tab === "panic" && (
        <div className="space-y-4">
          {panicAlerts.map((alert) => {
            const isActive = alert.status === "active";
            const isResolved = alert.status === "resolved";
            return (
              <div
                key={alert.id}
                className={`rounded-2xl border p-6 ${
                  isActive
                    ? "border-red-300 bg-red-50/75"
                    : isResolved
                      ? "border-[#D1D9E6] bg-white"
                      : "border-amber-300 bg-amber-50/70"
                }`}
              >
                <div className="flex flex-wrap items-start justify-between gap-4">
                  <div className="space-y-1">
                    <div className="flex flex-wrap items-center gap-2">
                      <span
                        className={`inline-flex items-center gap-1 rounded-md px-2.5 py-0.5 text-xs font-semibold ${
                          isActive
                            ? "bg-[#DC2626] text-white"
                            : isResolved
                              ? "bg-emerald-100 text-[#047857]"
                              : "bg-amber-200 text-amber-950"
                        }`}
                      >
                        <AlertOctagon className="h-3.5 w-3.5" />
                        {isActive ? "PANIC ACTIVE" : isResolved ? "Resolved" : "Acknowledged"}
                      </span>
                      <span className="font-mono text-sm font-semibold text-[#0A2463]">
                        {alert.jobCode}
                      </span>
                      <span className="font-mono text-xs text-[#55657D]">
                        {alert.truckNo}
                      </span>
                    </div>
                    <h2 className="text-base font-semibold text-[#141E30]">
                      {alert.driverName} · <span className="font-mono text-sm">{alert.phone}</span>
                    </h2>
                    <p className="flex items-center gap-1.5 text-xs text-[#3B4A62]">
                      <MapPin className="h-3.5 w-3.5 text-[#DC2626]" />
                      {alert.highway} — {alert.landmark}
                    </p>
                    <p className="pt-1 text-xs font-medium text-[#141E30]">{alert.note}</p>
                  </div>

                  <div className="text-right text-xs text-[#55657D]">
                    <p className="font-mono">{alert.triggeredAt}</p>
                    {!isResolved && (
                      <p className="mt-1 font-semibold text-[#DC2626] tabular-nums">
                        Waiting {alert.waitingMinutes} min
                      </p>
                    )}
                  </div>
                </div>

                <div className="mt-5 flex flex-wrap items-center gap-2.5 border-t border-black/10 pt-4">
                  <a
                    href={`tel:${alert.phone.replace(/\s+/g, "")}`}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#0A2463] px-4 py-2 text-xs font-semibold text-white hover:bg-[#0B152B]"
                  >
                    <PhoneCall className="h-3.5 w-3.5" /> Call driver
                  </a>
                  <a
                    href="tel:1033"
                    className="inline-flex items-center gap-1.5 rounded-lg border border-red-300 bg-white px-4 py-2 text-xs font-semibold text-[#DC2626] hover:bg-red-50"
                  >
                    <ShieldAlert className="h-3.5 w-3.5" /> Escalate NHAI 1033
                  </a>
                  <Link
                    href={`/track/${alert.trackingToken}`}
                    className="rounded-lg border border-[#D1D9E6] bg-white px-3.5 py-2 text-xs font-medium text-[#0A2463] hover:bg-[#E8EEF5]"
                  >
                    Open live tracker
                  </Link>
                  {isActive && (
                    <button
                      type="button"
                      onClick={() => acknowledgePanic(alert.id)}
                      className="rounded-lg bg-[#B45309] px-4 py-2 text-xs font-semibold text-white hover:bg-amber-800"
                    >
                      Acknowledge
                    </button>
                  )}
                  {!isResolved && (
                    <button
                      type="button"
                      onClick={() => resolvePanic(alert.id)}
                      className="inline-flex items-center gap-1.5 rounded-lg bg-[#059669] px-4 py-2 text-xs font-semibold text-white hover:bg-emerald-700"
                    >
                      <CheckCircle2 className="h-3.5 w-3.5" /> Mark safe & resolve
                    </button>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* GRIEVANCES & SUPPORT TICKETS PANEL */}
      {tab === "grievances" && (
        <div className="grid gap-6 lg:grid-cols-12">
          <div className="space-y-3 lg:col-span-5">
            {grievances.map((tkt) => {
              const active = activeTicket?.id === tkt.id;
              return (
                <button
                  key={tkt.id}
                  type="button"
                  onClick={() => setSelectedTicketId(tkt.id)}
                  className={`w-full rounded-2xl border p-4 text-left transition-colors ${
                    active
                      ? "border-[#0A2463] bg-white shadow-sm"
                      : "border-[#D1D9E6] bg-[#F5F7FB] hover:border-[#94A3B8]"
                  }`}
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-mono text-xs font-semibold text-[#0A2463]">
                      {tkt.ticketCode}
                    </span>
                    <span
                      className={`rounded-md px-2 py-0.5 text-[11px] font-medium capitalize ${
                        tkt.status === "resolved"
                          ? "bg-emerald-50 text-[#059669]"
                          : tkt.status === "investigating"
                            ? "bg-amber-50 text-[#B45309]"
                            : "bg-orange-50 text-[#C2410C]"
                      }`}
                    >
                      {tkt.status}
                    </span>
                  </div>
                  <p className="mt-1.5 text-sm font-semibold text-[#141E30]">
                    {tkt.subject}
                  </p>
                  <p className="mt-1 text-xs text-[#55657D]">
                    {tkt.userName} ({tkt.userRole.replace("_", " ")}) · {tkt.category}
                  </p>
                </button>
              );
            })}
          </div>

          <div className="lg:col-span-7">
            {activeTicket ? (
              <div className="flex h-full flex-col rounded-2xl border border-[#D1D9E6] bg-white p-6">
                <div className="flex flex-wrap items-start justify-between gap-3 border-b border-[#D1D9E6] pb-4">
                  <div>
                    <div className="flex items-center gap-2">
                      <MessageSquare className="h-4 w-4 text-[#0A2463]" />
                      <span className="font-mono text-sm font-semibold text-[#0A2463]">
                        {activeTicket.ticketCode}
                      </span>
                      {activeTicket.jobCode && (
                        <span className="rounded bg-[#E8EEF5] px-2 py-0.5 font-mono text-[11px] text-[#3B4A62]">
                          Job {activeTicket.jobCode}
                        </span>
                      )}
                    </div>
                    <h2 className="mt-1.5 text-base font-semibold text-[#141E30]">
                      {activeTicket.subject}
                    </h2>
                    <p className="text-xs text-[#55657D]">
                      {activeTicket.userName} · <span className="font-mono">{activeTicket.phone}</span> · {activeTicket.createdAt}
                    </p>
                  </div>
                  {activeTicket.status !== "resolved" && (
                    <button
                      type="button"
                      onClick={() => resolveGrievance(activeTicket.id)}
                      className="inline-flex items-center gap-1 rounded-lg bg-[#059669] px-3.5 py-2 text-xs font-semibold text-white hover:bg-emerald-700"
                    >
                      <CheckCircle2 className="h-3.5 w-3.5" /> Close ticket
                    </button>
                  )}
                </div>

                <div className="my-5 flex-1 space-y-3">
                  {activeTicket.messages.map((m, idx) => (
                    <div
                      key={idx}
                      className={`max-w-[85%] rounded-xl px-4 py-3 text-xs leading-relaxed ${
                        m.sender === "support"
                          ? "ml-auto bg-[#0A2463] text-white"
                          : "bg-[#E8EEF5] text-[#141E30]"
                      }`}
                    >
                      <p>{m.text}</p>
                      <p
                        className={`mt-1 font-mono text-[10px] ${
                          m.sender === "support" ? "text-slate-300" : "text-[#55657D]"
                        }`}
                      >
                        {m.sender === "support" ? "Margly Support" : activeTicket.userName} · {m.time}
                      </p>
                    </div>
                  ))}
                </div>

                {activeTicket.status !== "resolved" && (
                  <form
                    onSubmit={(e) => {
                      e.preventDefault();
                      replyGrievance(activeTicket.id, replyText);
                      setReplyText("");
                    }}
                    className="flex gap-2 border-t border-[#D1D9E6] pt-4"
                  >
                    <input
                      value={replyText}
                      onChange={(e) => setReplyText(e.target.value)}
                      placeholder="Write reply to user..."
                      className="flex-1 rounded-lg border border-[#D1D9E6] bg-[#F5F7FB] px-3.5 py-2 text-xs outline-none focus:border-[#0A2463]"
                    />
                    <button
                      type="submit"
                      className="inline-flex items-center gap-1.5 rounded-lg bg-[#0A2463] px-4 py-2 text-xs font-semibold text-white hover:bg-[#0B152B]"
                    >
                      <Send className="h-3.5 w-3.5" /> Send
                    </button>
                  </form>
                )}
              </div>
            ) : null}
          </div>
        </div>
      )}

      {/* QUOTE DISPUTES PANEL */}
      {tab === "disputes" && (
        <div className="space-y-3">
          {disputes.map((d) => (
            <div key={d.id} className="space-y-3 rounded-2xl border border-[#D1D9E6] bg-white p-5">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <span className="font-mono text-sm font-semibold text-[#0A2463]">
                    {d.jobCode}
                  </span>
                  <span className="ml-2 text-xs text-[#55657D]">
                    {d.category} · Claimed {formatINR(d.claimedAmount)}
                  </span>
                </div>
                <span
                  className={`rounded-md px-2.5 py-0.5 text-xs font-medium capitalize ${
                    d.status === "resolved"
                      ? "bg-emerald-50 text-[#059669]"
                      : "bg-orange-50 text-[#C2410C]"
                  }`}
                >
                  {d.status}
                </span>
              </div>
              <p className="text-sm text-[#3B4A62]">{d.summary}</p>
              <p className="text-xs text-[#55657D]">
                Driver: {d.driverName} · Mechanic: {d.mechanicName}
              </p>
              {d.status !== "resolved" && (
                <div className="flex flex-wrap gap-2 pt-1">
                  <input
                    value={disputeNote}
                    onChange={(e) => setDisputeNote(e.target.value)}
                    className="flex-1 rounded-lg border border-[#D1D9E6] bg-[#F5F7FB] px-3 py-2 text-xs outline-none focus:border-[#0A2463]"
                  />
                  <button
                    type="button"
                    onClick={() => resolveDispute(d.id, disputeNote)}
                    className="rounded-lg bg-[#059669] px-4 py-2 text-xs font-semibold text-white hover:bg-emerald-700"
                  >
                    Resolve & adjust bill
                  </button>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
