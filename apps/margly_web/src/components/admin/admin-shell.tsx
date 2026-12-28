"use client";

import React, { useEffect, useRef, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  Activity,
  Bell,
  Building2,
  Check,
  ChevronDown,
  CreditCard,
  ExternalLink,
  HeadphonesIcon,
  LayoutDashboard,
  LogOut,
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
import {
  ADMIN_ROLE_LABELS,
  AdminModuleKey,
  AdminRole,
  canAccessModule,
  moduleForAdminPath,
} from "@/lib/rbac";
import { isSupabaseConfigured, supabase } from "@/lib/supabase";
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
      { key: "kyc", href: "/admin/kyc", label: "KYC verification", icon: ShieldCheck },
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
  const { role, setRole, jobs, mechanics, drivers, kycSubmissions, panicAlerts, fleets } = useAdmin();
  const [collapsed, setCollapsed] = useState(false);
  const [cmdOpen, setCmdOpen] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);
  const [query, setQuery] = useState("");
  const profileRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        setCmdOpen((v) => !v);
      } else if (e.key === "Escape") {
        setCmdOpen(false);
        setProfileOpen(false);
      }
    };
    const onClickOutside = (e: MouseEvent) => {
      if (profileRef.current && !profileRef.current.contains(e.target as Node)) {
        setProfileOpen(false);
      }
    };
    window.addEventListener("keydown", onKey);
    window.addEventListener("mousedown", onClickOutside);
    return () => {
      window.removeEventListener("keydown", onKey);
      window.removeEventListener("mousedown", onClickOutside);
    };
  }, []);

  const urgentJobs = jobs.filter((j) => j.status === "searching" && j.waitingMinutes >= 3);
  const activeMechanicsCount = mechanics.filter((m) => m.status === "online" || m.status === "busy").length;
  const liveBreakdownsCount = jobs.filter((j) => j.status !== "completed" && j.status !== "cancelled").length;
  const pendingKycCount = kycSubmissions.filter((k) => k.status === "pending").length;
  const flaggedDriversCount = drivers.filter((d) => d.trustStatus === "flagged").length;
  const activePanicCount = panicAlerts.filter((p) => p.status !== "resolved").length;
  const activeModule = moduleForAdminPath(pathname);
  const isRoleAllowed = !activeModule || canAccessModule(role, activeModule);

  const q = query.trim().toLowerCase();
  const searchJobs = q
    ? jobs.filter((j) => `${j.jobCode} ${j.truckNo} ${j.driverName} ${j.issue}`.toLowerCase().includes(q))
    : jobs.slice(0, 3);
  const searchMechs = q
    ? mechanics.filter((m) => `${m.name} ${m.phone} ${m.shopName}`.toLowerCase().includes(q))
    : mechanics.slice(0, 2);
  const searchFleets = q ? fleets.filter((f) => f.companyName.toLowerCase().includes(q)) : [];

  return (
    <div className="flex min-h-screen bg-[#E8EEF5] text-[#141E30]">
      {/* Collapsible Left Sidebar */}
      <aside
        className={`sticky top-0 flex h-screen shrink-0 flex-col border-r border-[#D1D9E6] bg-[#F2F5FA] transition-[width] duration-200 ${
          collapsed ? "w-[72px]" : "w-64"
        }`}
      >
        <div className="flex h-16 items-center justify-between border-b border-[#E2E8F0] px-4">
          <Link href="/admin/dashboard" className="flex items-center gap-2.5 overflow-hidden">
            <img src="/brand/margly_emblem.png" alt="Margly" className="h-7 w-auto shrink-0" />
            {!collapsed && (
              <div className="min-w-0 leading-tight">
                <p className="truncate text-sm font-semibold text-[#0A2463]">Margly Ops</p>
                <p className="truncate text-[11px] text-[#64748B]">Command center</p>
              </div>
            )}
          </Link>
          <button
            type="button"
            onClick={() => setCollapsed((c) => !c)}
            className="rounded-lg p-1.5 text-[#64748B] hover:bg-[#F1F5F9] hover:text-[#0A2463]"
            aria-label="Toggle sidebar"
          >
            {collapsed ? (
              <PanelLeftOpen className="h-4 w-4" strokeWidth={1.6} />
            ) : (
              <PanelLeftClose className="h-4 w-4" strokeWidth={1.6} />
            )}
          </button>
        </div>

        <nav className="flex-1 overflow-y-auto px-3 py-4" aria-label="Admin navigation">
          {NAV_SECTIONS.map((section, idx) => {
            const visibleItems = section.items.filter((it) => canAccessModule(role, it.key));
            if (visibleItems.length === 0) return null;
            return (
              <div key={section.title} className={idx > 0 ? "mt-6" : ""}>
                {!collapsed && (
                  <p className="mb-1.5 px-2.5 text-[11px] font-medium text-[#64748B]">
                    {section.title}
                  </p>
                )}
                <div className="space-y-0.5">
                  {visibleItems.map((item) => {
                    const active = pathname === item.href;
                    const Icon = item.icon;
                    return (
                      <Link
                        key={item.key}
                        href={item.href}
                        aria-current={active ? "page" : undefined}
                        title={collapsed ? item.label : undefined}
                        className={`flex h-9 items-center gap-2.5 rounded-lg px-2.5 text-[13.5px] transition-colors ${
                          active
                            ? "bg-[#0A2463] font-medium text-white shadow-sm"
                            : "text-[#475569] hover:bg-[#F1F5F9] hover:text-[#0F172A]"
                        }`}
                      >
                        <Icon className="h-4 w-4 shrink-0" strokeWidth={1.7} />
                        {!collapsed && <span className="flex-1 truncate">{item.label}</span>}
                        {!collapsed && item.key === "kyc" && pendingKycCount > 0 && (
                          <span
                            className={`rounded-md px-1.5 py-0.5 font-mono text-[11px] font-medium tabular-nums ${
                              active ? "bg-white/20 text-white" : "bg-orange-50 text-[#C2410C]"
                            }`}
                          >
                            {pendingKycCount}
                          </span>
                        )}
                        {!collapsed && item.key === "support" && activePanicCount > 0 && (
                          <span
                            className={`rounded-md px-1.5 py-0.5 font-mono text-[11px] font-medium tabular-nums ${
                              active ? "bg-white/20 text-white" : "bg-red-100 text-[#DC2626]"
                            }`}
                          >
                            {activePanicCount}
                          </span>
                        )}
                        {!collapsed && item.key === "drivers" && flaggedDriversCount > 0 && (
                          <span
                            className={`rounded-md px-1.5 py-0.5 font-mono text-[11px] font-medium tabular-nums ${
                              active ? "bg-white/20 text-white" : "bg-red-50 text-[#DC2626]"
                            }`}
                          >
                            {flaggedDriversCount}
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
          <div className="border-t border-[#E2E8F0] p-3">
            <Link
              href="/"
              className="flex items-center justify-between rounded-lg px-2.5 py-2 text-xs font-medium text-[#475569] hover:bg-[#F1F5F9] hover:text-[#0A2463]"
            >
              <span className="inline-flex items-center gap-2">
                <ShieldCheck className="h-4 w-4 text-[#059669]" strokeWidth={1.75} />
                {isSupabaseConfigured ? "Live Supabase · RBAC" : "RBAC active · Demo"}
              </span>
              <ExternalLink className="h-3.5 w-3.5 text-[#94A3B8]" />
            </Link>
          </div>
        )}
      </aside>

      {/* Main Viewport */}
      <div className="flex min-w-0 flex-1 flex-col">
        {/* Clean Global Top Bar */}
        <header className="sticky top-0 z-20 flex h-16 items-center justify-between gap-4 border-b border-[#D1D9E6] bg-[#F2F5FA] px-6">
          <button
            type="button"
            onClick={() => setCmdOpen(true)}
            className="flex h-9 w-full max-w-md items-center justify-between rounded-lg border border-[#E2E8F0] bg-[#F8FAFC] px-3 text-[13px] text-[#64748B] hover:border-[#CBD5E1] hover:bg-white"
          >
            <span className="flex items-center gap-2 truncate">
              <Search className="h-4 w-4 shrink-0" strokeWidth={1.6} />
              Search job ID, truck no, mechanic or fleet
            </span>
            <kbd className="hidden rounded border border-[#E2E8F0] bg-white px-1.5 py-0.5 font-mono text-[10px] font-medium text-[#475569] sm:inline">
              Ctrl K
            </kbd>
          </button>

          <div className="flex items-center gap-3">
            {/* Quiet Operational Telemetry Pill */}
            <div className="hidden items-center gap-2 rounded-lg border border-[#E2E8F0] bg-[#F8FAFC] px-3 py-1.5 text-xs font-medium text-[#475569] xl:flex">
              <Activity className="h-3.5 w-3.5 text-[#059669]" strokeWidth={2} />
              <span className="tabular-nums">
                {activeMechanicsCount} online · {liveBreakdownsCount} live jobs
              </span>
            </div>

            {/* SOS Escalation Bell (No distracting looping ping) */}
            <Link
              href="/admin/live-map"
              className={`relative flex h-9 w-9 items-center justify-center rounded-lg border ${
                urgentJobs.length > 0
                  ? "border-red-200 bg-red-50 text-[#DC2626] hover:bg-red-100"
                  : "border-[#E2E8F0] bg-white text-[#475569] hover:bg-[#F8FAFC]"
              }`}
              title={urgentJobs.length > 0 ? `${urgentJobs.length} job waiting > 3 min` : "No urgent SOS alerts"}
            >
              <Bell className="h-4 w-4" strokeWidth={1.75} />
              {urgentJobs.length > 0 && (
                <span className="absolute -right-1 -top-1 flex h-4 min-w-[16px] items-center justify-center rounded-full bg-[#DC2626] px-1 font-mono text-[10px] font-semibold text-white tabular-nums">
                  {urgentJobs.length}
                </span>
              )}
            </Link>

            {/* Clean Stacked Profile & Role Dropdown */}
            <div ref={profileRef} className="relative">
              <button
                type="button"
                onClick={() => setProfileOpen((v) => !v)}
                aria-expanded={profileOpen}
                className="flex items-center gap-2.5 rounded-lg border border-[#E2E8F0] bg-white py-1 pl-1.5 pr-2.5 text-left hover:border-[#CBD5E1] hover:bg-[#F8FAFC]"
              >
                <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-md bg-[#0A2463] text-[11px] font-semibold text-white">
                  VR
                </span>
                <span className="hidden leading-tight sm:block">
                  <span className="block text-[12.5px] font-semibold text-[#0F172A]">
                    Vikram Rathore
                  </span>
                  <span className="block text-[11px] text-[#64748B]">
                    {ADMIN_ROLE_LABELS[role]}
                  </span>
                </span>
                <ChevronDown
                  className={`h-3.5 w-3.5 text-[#64748B] transition-transform ${
                    profileOpen ? "rotate-180" : ""
                  }`}
                />
              </button>

              {profileOpen && (
                <div className="absolute right-0 mt-2 w-64 overflow-hidden rounded-xl border border-[#E2E8F0] bg-white shadow-lg">
                  <div className="border-b border-[#E2E8F0] bg-[#F8FAFC] px-4 py-3">
                    <p className="text-sm font-semibold text-[#0F172A]">Vikram Rathore</p>
                    <p className="text-xs text-[#64748B]">ops@margly.in · {ADMIN_ROLE_LABELS[role]}</p>
                  </div>

                  <div className="p-2">
                    <p className="px-2 pb-1 pt-1 text-[11px] font-medium text-[#64748B]">
                      Preview RBAC role
                    </p>
                    {(Object.keys(ADMIN_ROLE_LABELS) as AdminRole[]).map((r) => {
                      const selected = role === r;
                      return (
                        <button
                          key={r}
                          type="button"
                          onClick={() => {
                            setRole(r);
                            setProfileOpen(false);
                          }}
                          className={`flex w-full items-center justify-between rounded-lg px-2.5 py-2 text-left text-xs ${
                            selected
                              ? "bg-[#EEF2FF] font-semibold text-[#0A2463]"
                              : "text-[#334155] hover:bg-[#F8FAFC]"
                          }`}
                        >
                          <span>{ADMIN_ROLE_LABELS[r]}</span>
                          {selected && <Check className="h-3.5 w-3.5 text-[#0A2463]" />}
                        </button>
                      );
                    })}
                  </div>

                  <div className="border-t border-[#E2E8F0] p-2 text-xs">
                    <Link
                      href="/admin/settings"
                      onClick={() => setProfileOpen(false)}
                      className="flex items-center gap-2 rounded-lg px-2.5 py-2 text-[#334155] hover:bg-[#F8FAFC]"
                    >
                      <Settings className="h-3.5 w-3.5" /> Team, RBAC & audit logs
                    </Link>
                    <button
                      type="button"
                      onClick={async () => {
                        setProfileOpen(false);
                        try {
                          if (supabase) await supabase.auth.signOut();
                          await fetch("/api/auth/session", { method: "DELETE" });
                        } catch {}
                        window.location.href = "/login";
                      }}
                      className="flex w-full items-center gap-2 rounded-lg px-2.5 py-2 text-left text-[#DC2626] hover:bg-red-50"
                    >
                      <LogOut className="h-3.5 w-3.5" /> Sign out
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        </header>

        <main className="mx-auto w-full max-w-[1480px] flex-1 p-6">
          {isRoleAllowed ? (
            children
          ) : (
            <div className="mx-auto mt-10 max-w-md rounded-2xl border border-[#E2E8F0] bg-white p-8 text-center shadow-sm">
              <ShieldCheck className="mx-auto h-8 w-8 text-[#0A2463]" strokeWidth={1.6} />
              <h2 className="mt-3 text-base font-semibold text-[#0F172A]">
                Restricted module
              </h2>
              <p className="mt-1.5 text-sm text-[#64748B]">
                Your current role ({ADMIN_ROLE_LABELS[role]}) does not have permission to view this section. Switch role in the top-right profile menu or return to overview.
              </p>
              <Link
                href="/admin/dashboard"
                className="mt-5 inline-flex rounded-lg bg-[#0A2463] px-4 py-2 text-sm font-medium text-white hover:bg-[#0B152B]"
              >
                Back to overview
              </Link>
            </div>
          )}
        </main>
      </div>

      {/* Cmd+K Universal Search Palette */}
      {cmdOpen && (
        <div
          className="fixed inset-0 z-50 flex items-start justify-center bg-slate-900/40 p-4 pt-20"
          onClick={() => setCmdOpen(false)}
        >
          <div
            className="w-full max-w-xl overflow-hidden rounded-xl border border-[#E2E8F0] bg-white shadow-2xl"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-center gap-2 border-b border-[#E2E8F0] px-4 py-3">
              <Search className="h-4 w-4 text-[#64748B]" strokeWidth={1.6} />
              <input
                autoFocus
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="Search Job ID, truck number (HR55AB1234), mechanic phone, or fleet"
                className="w-full bg-transparent text-sm outline-none"
              />
              <button
                type="button"
                onClick={() => setCmdOpen(false)}
                className="rounded p-1 text-[#64748B] hover:bg-[#F1F5F9] hover:text-[#0F172A]"
              >
                <X className="h-4 w-4" strokeWidth={1.6} />
              </button>
            </div>
            <div className="max-h-80 overflow-y-auto p-3 text-sm">
              <p className="px-2 pb-1 text-[11px] font-medium text-[#64748B]">Jobs</p>
              {searchJobs.map((j) => (
                <button
                  key={j.id}
                  type="button"
                  onClick={() => {
                    setCmdOpen(false);
                    router.push("/admin/jobs");
                  }}
                  className="flex w-full items-center justify-between rounded-lg px-2.5 py-2 text-left hover:bg-[#F8FAFC]"
                >
                  <span>
                    <span className="font-mono font-medium text-[#0A2463]">{j.jobCode}</span> · {j.truckNo} · {j.issue}
                  </span>
                  <span className="text-xs text-[#64748B]">{j.status}</span>
                </button>
              ))}
              <p className="px-2 pb-1 pt-3 text-[11px] font-medium text-[#64748B]">Mechanics</p>
              {searchMechs.map((m) => (
                <button
                  key={m.id}
                  type="button"
                  onClick={() => {
                    setCmdOpen(false);
                    router.push("/admin/mechanics");
                  }}
                  className="flex w-full items-center justify-between rounded-lg px-2.5 py-2 text-left hover:bg-[#F8FAFC]"
                >
                  <span>
                    <span className="font-medium">{m.name}</span> · {m.shopName}
                  </span>
                  <span className="font-mono text-xs text-[#64748B]">{m.phone}</span>
                </button>
              ))}
              {searchFleets.length > 0 && (
                <>
                  <p className="px-2 pb-1 pt-3 text-[11px] font-medium text-[#64748B]">Fleets</p>
                  {searchFleets.map((f) => (
                    <button
                      key={f.id}
                      type="button"
                      onClick={() => {
                        setCmdOpen(false);
                        router.push("/admin/fleets");
                      }}
                      className="flex w-full items-center justify-between rounded-lg px-2.5 py-2 text-left hover:bg-[#F8FAFC]"
                    >
                      <span className="font-medium">{f.companyName}</span>
                      <span className="text-xs tabular-nums text-[#64748B]">{f.activeTrucks} trucks</span>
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
