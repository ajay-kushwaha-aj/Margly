"use client";

import React, { useEffect, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  Activity,
  Bell,
  Building2,
  CreditCard,
  HeadphonesIcon,
  LayoutDashboard,
  Map,
  PanelLeftClose,
  PanelLeftOpen,
  ReceiptText,
  Search,
  Settings,
  ShieldCheck,
  SlidersHorizontal,
  Users,
  Wallet,
  Wrench,
  X,
} from "lucide-react";
import { ADMIN_ROLE_LABELS, AdminModuleKey, AdminRole, canAccessModule } from "@/lib/rbac";
import { useAdmin } from "./admin-context";

interface NavItem {
  key: AdminModuleKey;
  href: string;
  label: string;
  icon: React.ComponentType<{ className?: string; strokeWidth?: number }>;
}

const NAV_SECTIONS: Array<{ title: string; items: NavItem[] }> = [
  {
    title: "Operations",
    items: [
      { key: "dashboard", href: "/admin/dashboard", label: "Executive overview", icon: LayoutDashboard },
      { key: "live-map", href: "/admin/live-map", label: "Live dispatch map", icon: Map },
      { key: "jobs", href: "/admin/jobs", label: "Jobs ledger", icon: ReceiptText },
    ],
  },
  {
    title: "Network",
    items: [
      { key: "mechanics", href: "/admin/mechanics", label: "Mechanic partners", icon: Wrench },
      { key: "drivers", href: "/admin/drivers", label: "Drivers & owners", icon: Users },
    ],
  },
  {
    title: "B2B & growth",
    items: [
      { key: "fleets", href: "/admin/fleets", label: "Fleet accounts", icon: Building2 },
      { key: "subscriptions", href: "/admin/subscriptions", label: "Subscriptions", icon: CreditCard },
    ],
  },
  {
    title: "Finance",
    items: [{ key: "finance", href: "/admin/finance", label: "Revenue & settlements", icon: Wallet }],
  },
  {
    title: "Platform & controls",
    items: [
      { key: "pricing-engine", href: "/admin/pricing-engine", label: "Pricing & dispatch", icon: SlidersHorizontal },
      { key: "support", href: "/admin/support", label: "Disputes & SOS", icon: HeadphonesIcon },
      { key: "settings", href: "/admin/settings", label: "Team, RBAC & logs", icon: Settings },
    ],
  },
];

export function AdminShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const { role, setRole, jobs, mechanics, fleets } = useAdmin();
  const [collapsed, setCollapsed] = useState(false);
  const [cmdOpen, setCmdOpen] = useState(false);
  const [query, setQuery] = useState("");

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        setCmdOpen((v) => !v);
      } else if (e.key === "Escape") {
        setCmdOpen(false);
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);

  const urgentJobs = jobs.filter((j) => j.status === "searching" && j.waitingMinutes >= 3);
  const activeMechanicsCount = mechanics.filter((m) => m.status === "online" || m.status === "busy").length;
  const liveBreakdownsCount = jobs.filter((j) => j.status !== "completed" && j.status !== "cancelled").length;
  const pendingKycCount = mechanics.filter((m) => m.kycStatus === "pending").length;

  const q = query.trim().toLowerCase();
  const searchJobs = q ? jobs.filter((j) => `${j.jobCode} ${j.truckNo} ${j.driverName} ${j.issue}`.toLowerCase().includes(q)) : jobs.slice(0, 3);
  const searchMechs = q ? mechanics.filter((m) => `${m.name} ${m.phone} ${m.shopName}`.toLowerCase().includes(q)) : mechanics.slice(0, 2);
  const searchFleets = q ? fleets.filter((f) => f.companyName.toLowerCase().includes(q)) : [];

  return (
    <div className="flex min-h-screen bg-[var(--margly-pearl-canvas)] text-[var(--margly-text-primary)]">
      {/* Collapsible Left Sidebar */}
      <aside
        className={`sticky top-0 flex h-screen shrink-0 flex-col border-r border-[var(--margly-border)] bg-white transition-[width] duration-200 ${
          collapsed ? "w-16" : "w-64"
        }`}
      >
        <div className="flex h-16 items-center justify-between border-b border-[var(--margly-border)] px-4">
          <Link href="/" className="flex items-center gap-2 overflow-hidden">
            <img src="/brand/margly_emblem.png" alt="Margly" className="h-7 w-auto shrink-0" />
            {!collapsed && (
              <span className="truncate text-base font-semibold tracking-tight text-[var(--margly-royal-blue)]">
                Margly Ops
              </span>
            )}
          </Link>
          <button
            type="button"
            onClick={() => setCollapsed((c) => !c)}
            className="rounded-md p-1.5 text-[var(--margly-text-muted)] transition-colors hover:bg-[var(--margly-pearl-canvas)] hover:text-[var(--margly-royal-blue)]"
            aria-label="Toggle sidebar"
          >
            {collapsed ? <PanelLeftOpen className="h-4 w-4" strokeWidth={1.6} /> : <PanelLeftClose className="h-4 w-4" strokeWidth={1.6} />}
          </button>
        </div>

        <nav className="flex-1 overflow-y-auto px-3 py-4">
          {NAV_SECTIONS.map((section, idx) => {
            const visibleItems = section.items.filter((it) => canAccessModule(role, it.key));
            if (visibleItems.length === 0) return null;
            return (
              <div key={section.title} className={idx > 0 ? "mt-6" : ""}>
                {!collapsed && (
                  <p className="mb-2 px-2 text-xs font-medium text-[var(--margly-text-muted)]">
                    {section.title}
                  </p>
                )}
                <div className="space-y-1">
                  {visibleItems.map((item) => {
                    const active = pathname === item.href;
                    const Icon = item.icon;
                    return (
                      <Link
                        key={item.key}
                        href={item.href}
                        className={`flex h-9 items-center gap-2.5 rounded-lg px-2.5 text-sm transition-colors ${
                          active
                            ? "bg-[var(--margly-royal-blue)] font-medium text-white"
                            : "text-[var(--margly-text-secondary)] hover:bg-[var(--margly-pearl-canvas)] hover:text-[var(--margly-text-primary)]"
                        }`}
                      >
                        <Icon className="h-4 w-4 shrink-0" strokeWidth={1.6} />
                        {!collapsed && <span className="flex-1 truncate">{item.label}</span>}
                        {!collapsed && item.key === "mechanics" && pendingKycCount > 0 && (
                          <span
                            className={`rounded-full px-1.5 py-0.5 text-[11px] font-medium tabular-nums ${
                              active ? "bg-white/20 text-white" : "bg-orange-50 text-[var(--margly-highway-orange)]"
                            }`}
                          >
                            {pendingKycCount}
                          </span>
                        )}
                      </Link>
                    );
                  })}
                </div>
              </div>
            );
          })}
        </nav>

        {!collapsed && (
          <div className="border-t border-[var(--margly-border)] p-4">
            <div className="flex items-center gap-2 text-xs text-[var(--margly-text-muted)]">
              <ShieldCheck className="h-4 w-4 text-[var(--margly-emerald)]" strokeWidth={1.75} />
              <span>RBAC enforced · Demo mode</span>
            </div>
          </div>
        )}
      </aside>

      {/* Main Viewport */}
      <div className="flex min-w-0 flex-1 flex-col">
        {/* Global Top Bar */}
        <header className="sticky top-0 z-20 flex h-16 items-center justify-between gap-4 border-b border-[var(--margly-border)] bg-white px-6">
          <button
            type="button"
            onClick={() => setCmdOpen(true)}
            className="flex h-9 w-full max-w-sm items-center justify-between rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 text-sm text-[var(--margly-text-muted)] transition-colors hover:border-slate-300"
          >
            <span className="flex items-center gap-2 truncate">
              <Search className="h-4 w-4" strokeWidth={1.6} />
              Search job, truck no, phone or fleet
            </span>
            <kbd className="hidden rounded border border-[var(--margly-border)] bg-white px-1.5 py-0.5 text-[11px] font-medium text-[var(--margly-text-secondary)] sm:inline">
              Cmd+K
            </kbd>
          </button>

          <div className="flex items-center gap-3">
            {/* Live Status Pill */}
            <div className="hidden items-center gap-2 rounded-full border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-1.5 text-xs font-medium text-[var(--margly-text-secondary)] xl:flex">
              <Activity className="h-3.5 w-3.5 text-[var(--margly-emerald)]" strokeWidth={2} />
              <span className="tabular-nums">
                System online | {activeMechanicsCount} active mechanics | {liveBreakdownsCount} live breakdowns
              </span>
            </div>

            {/* SOS Notification Bell */}
            <Link
              href="/admin/live-map"
              className={`relative flex h-9 w-9 items-center justify-center rounded-lg border transition-colors ${
                urgentJobs.length > 0
                  ? "border-red-200 bg-red-50 text-[var(--margly-danger)]"
                  : "border-[var(--margly-border)] bg-white text-[var(--margly-text-secondary)]"
              }`}
              title={urgentJobs.length > 0 ? `${urgentJobs.length} job waiting > 3 min` : "No urgent SOS alerts"}
            >
              <Bell className="h-4 w-4" strokeWidth={1.75} />
              {urgentJobs.length > 0 && (
                <span className="absolute -right-1 -top-1 flex h-4 w-4 animate-ping rounded-full bg-[var(--margly-danger)] opacity-60" />
              )}
              {urgentJobs.length > 0 && (
                <span className="absolute -right-1 -top-1 flex h-4 w-4 items-center justify-center rounded-full bg-[var(--margly-danger)] text-[10px] font-semibold text-white tabular-nums">
                  {urgentJobs.length}
                </span>
              )}
            </Link>

            {/* Role Badge / RBAC Preview Switcher */}
            <div className="flex items-center gap-2 rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-2.5 py-1.5">
              <span className="hidden text-xs font-medium text-[var(--margly-text-primary)] sm:inline">
                Vikram Rathore
              </span>
              <select
                value={role}
                onChange={(e) => setRole(e.target.value as AdminRole)}
                aria-label="Admin role selector"
                className="rounded bg-[var(--margly-royal-blue)] px-2 py-0.5 text-xs font-medium text-white outline-none"
              >
                {(Object.keys(ADMIN_ROLE_LABELS) as AdminRole[]).map((r) => (
                  <option key={r} value={r}>
                    {ADMIN_ROLE_LABELS[r]}
                  </option>
                ))}
              </select>
            </div>
          </div>
        </header>

        <main className="mx-auto w-full max-w-[1480px] flex-1 p-6">{children}</main>
      </div>

      {/* Cmd+K Universal Search Palette */}
      {cmdOpen && (
        <div className="fixed inset-0 z-50 flex items-start justify-center bg-slate-900/40 pt-20 p-4">
          <div className="w-full max-w-xl rounded-xl border border-[var(--margly-border)] bg-white shadow-xl">
            <div className="flex items-center gap-2 border-b border-[var(--margly-border)] px-4 py-3">
              <Search className="h-4 w-4 text-[var(--margly-text-muted)]" strokeWidth={1.6} />
              <input
                autoFocus
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="Search Job ID, truck number (HR55AB1234), mechanic phone, or fleet"
                className="w-full bg-transparent text-sm outline-none"
              />
              <button type="button" onClick={() => setCmdOpen(false)} className="text-[var(--margly-text-muted)] hover:text-slate-900">
                <X className="h-4 w-4" strokeWidth={1.6} />
              </button>
            </div>
            <div className="max-h-80 overflow-y-auto p-3 text-sm">
              <p className="px-2 pb-1 text-xs font-medium text-[var(--margly-text-muted)]">Jobs</p>
              {searchJobs.map((j) => (
                <button
                  key={j.id}
                  type="button"
                  onClick={() => { setCmdOpen(false); router.push("/admin/jobs"); }}
                  className="flex w-full items-center justify-between rounded-lg px-2 py-2 text-left hover:bg-[var(--margly-pearl-canvas)]"
                >
                  <span><span className="font-medium text-[var(--margly-royal-blue)]">{j.jobCode}</span> · {j.truckNo} · {j.issue}</span>
                  <span className="text-xs text-[var(--margly-text-muted)]">{j.status}</span>
                </button>
              ))}
              <p className="px-2 pb-1 pt-3 text-xs font-medium text-[var(--margly-text-muted)]">Mechanics</p>
              {searchMechs.map((m) => (
                <button
                  key={m.id}
                  type="button"
                  onClick={() => { setCmdOpen(false); router.push("/admin/mechanics"); }}
                  className="flex w-full items-center justify-between rounded-lg px-2 py-2 text-left hover:bg-[var(--margly-pearl-canvas)]"
                >
                  <span><span className="font-medium">{m.name}</span> · {m.shopName}</span>
                  <span className="text-xs text-[var(--margly-text-muted)]">{m.phone}</span>
                </button>
              ))}
              {searchFleets.length > 0 && (
                <>
                  <p className="px-2 pb-1 pt-3 text-xs font-medium text-[var(--margly-text-muted)]">Fleets</p>
                  {searchFleets.map((f) => (
                    <button
                      key={f.id}
                      type="button"
                      onClick={() => { setCmdOpen(false); router.push("/admin/fleets"); }}
                      className="flex w-full items-center justify-between rounded-lg px-2 py-2 text-left hover:bg-[var(--margly-pearl-canvas)]"
                    >
                      <span className="font-medium">{f.companyName}</span>
                      <span className="text-xs text-[var(--margly-text-muted)]">{f.activeTrucks} trucks</span>
                    </button>
                  ))}
                </>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
