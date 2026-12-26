"use client";

import { useMemo, useState } from "react";
import { ColumnDef, flexRender, getCoreRowModel, useReactTable } from "@tanstack/react-table";
import { CheckCircle2, FileDown, X } from "lucide-react";
import { AdminJob, formatINR } from "@/lib/margly-data";
import { useAdmin } from "@/components/admin/admin-context";

export default function AdminJobsLedgerPage() {
  const { jobs } = useAdmin();
  const [statusFilter, setStatusFilter] = useState("all");
  const [priorityFilter, setPriorityFilter] = useState("all");
  const [drawerJob, setDrawerJob] = useState<AdminJob | null>(null);

  const filtered = useMemo(
    () =>
      jobs.filter(
        (j) =>
          (statusFilter === "all" || j.status === statusFilter) &&
          (priorityFilter === "all" || j.priority === priorityFilter),
      ),
    [jobs, statusFilter, priorityFilter],
  );

  const columns = useMemo<ColumnDef<AdminJob>[]>(
    () => [
      { accessorKey: "jobCode", header: "Job ID", cell: (c) => <span className="font-medium text-[var(--margly-royal-blue)]">{c.getValue<string>()}</span> },
      { accessorKey: "truckNo", header: "Truck no." },
      { accessorKey: "issue", header: "Issue" },
      { accessorKey: "driverName", header: "Driver" },
      { accessorKey: "mechanicName", header: "Mechanic", cell: (c) => c.getValue<string | null>() ?? "Unassigned" },
      { accessorKey: "totalBill", header: "Total bill", cell: (c) => <span className="tabular-nums font-medium">{formatINR(c.getValue<number>())}</span> },
      { accessorKey: "commission", header: "Commission", cell: (c) => <span className="tabular-nums">{formatINR(c.getValue<number>())}</span> },
      {
        accessorKey: "status",
        header: "Status",
        cell: (c) => {
          const val = c.getValue<string>();
          return (
            <span className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${val === "searching" ? "bg-red-50 text-[var(--margly-danger)]" : val === "completed" ? "bg-emerald-50 text-[var(--margly-emerald-ink)]" : "bg-blue-50 text-[var(--margly-royal-blue)]"}`}>
              {val.replace("_", " ")}
            </span>
          );
        },
      },
    ],
    [],
  );

  const table = useReactTable({ data: filtered, columns, getCoreRowModel: getCoreRowModel() });

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl font-semibold tracking-tight">Jobs & breakdowns ledger</h1>
          <p className="text-sm text-[var(--margly-text-secondary)]">Click any row to open full audit timeline & GST invoice</p>
        </div>
        <div className="flex gap-2">
          <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className="rounded-lg border border-[var(--margly-border)] bg-white px-3 py-1.5 text-sm">
            <option value="all">All statuses</option>
            <option value="searching">Searching</option>
            <option value="accepted">Accepted</option>
            <option value="in_progress">In progress</option>
            <option value="completed">Completed</option>
          </select>
          <select value={priorityFilter} onChange={(e) => setPriorityFilter(e.target.value)} className="rounded-lg border border-[var(--margly-border)] bg-white px-3 py-1.5 text-sm">
            <option value="all">All priorities</option>
            <option value="emergency">Emergency</option>
            <option value="standard">Standard</option>
          </select>
        </div>
      </div>

      <div className="overflow-x-auto rounded-xl border border-[var(--margly-border)] bg-white">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] text-xs font-medium text-[var(--margly-text-secondary)]">
            {table.getHeaderGroups().map((hg) => (
              <tr key={hg.id}>
                {hg.headers.map((h) => (
                  <th key={h.id} className="px-4 py-3">{flexRender(h.column.columnDef.header, h.getContext())}</th>
                ))}
              </tr>
            ))}
          </thead>
          <tbody className="divide-y divide-[var(--margly-border)]">
            {table.getRowModel().rows.map((row) => (
              <tr
                key={row.id}
                onClick={() => setDrawerJob(row.original)}
                className="cursor-pointer transition-colors hover:bg-[var(--margly-pearl-canvas)]"
              >
                {row.getVisibleCells().map((cell) => (
                  <td key={cell.id} className="px-4 py-3">{flexRender(cell.column.columnDef.cell, cell.getContext())}</td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Audit Timeline Drawer */}
      {drawerJob && (
        <div className="fixed inset-0 z-40 flex justify-end bg-slate-900/30">
          <div className="h-full w-full max-w-md overflow-y-auto border-l border-[var(--margly-border)] bg-white p-6">
            <div className="flex items-start justify-between">
              <div>
                <p className="text-xs text-[var(--margly-text-muted)]">Job audit timeline</p>
                <h2 className="text-lg font-semibold text-[var(--margly-royal-blue)]">{drawerJob.jobCode}</h2>
              </div>
              <button type="button" onClick={() => setDrawerJob(null)} className="rounded p-1 hover:bg-[var(--margly-pearl-canvas)]">
                <X className="h-4 w-4" strokeWidth={1.6} />
              </button>
            </div>
            <div className="mt-4 rounded-xl bg-[var(--margly-pearl-canvas)] p-4 text-sm">
              <p className="font-medium">{drawerJob.truckNo} · {drawerJob.truckType}</p>
              <p className="text-[var(--margly-text-secondary)]">{drawerJob.landmark}</p>
            </div>
            <div className="mt-5 space-y-3">
              {drawerJob.timeline.map((step) => (
                <div key={step.label} className="flex items-center justify-between text-sm">
                  <span className="flex items-center gap-2">
                    <CheckCircle2 className={`h-4 w-4 ${step.done ? "text-[var(--margly-emerald)]" : "text-slate-300"}`} strokeWidth={1.75} />
                    {step.label}
                  </span>
                  <span className="text-xs tabular-nums text-[var(--margly-text-muted)]">{step.time}</span>
                </div>
              ))}
            </div>
            <div className="mt-6 space-y-1.5 border-t border-[var(--margly-border)] pt-4 text-sm">
              <div className="flex justify-between"><span>Inspection fee</span><span className="tabular-nums">{formatINR(drawerJob.inspectionFee)}</span></div>
              <div className="flex justify-between"><span>Emergency surge</span><span className="tabular-nums">{formatINR(drawerJob.emergencyFee)}</span></div>
              <div className="flex justify-between"><span>Parts (0% comm.)</span><span className="tabular-nums">{formatINR(drawerJob.partsAmount)}</span></div>
              <div className="flex justify-between"><span>Labour</span><span className="tabular-nums">{formatINR(drawerJob.labourAmount)}</span></div>
              <div className="flex justify-between border-t border-[var(--margly-border)] pt-2 font-semibold">
                <span>Total bill</span><span className="tabular-nums text-[var(--margly-royal-blue)]">{formatINR(drawerJob.totalBill)}</span>
              </div>
            </div>
            <button
              type="button"
              onClick={() => window.print()}
              className="mt-6 inline-flex w-full items-center justify-center gap-2 rounded-lg bg-[var(--margly-royal-blue)] py-2.5 text-sm font-medium text-white"
            >
              <FileDown className="h-4 w-4" strokeWidth={1.6} />
              Download GST invoice (PDF)
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
