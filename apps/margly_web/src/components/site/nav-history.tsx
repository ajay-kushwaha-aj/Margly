"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { ArrowLeft, ChevronRight } from "lucide-react";

const STORAGE_KEY = "margly_nav_history_v1";
const MAX_STACK = 20;

const ROUTE_LABELS: Record<string, string> = {
  "/": "Home",
  "/hi": "हिंदी",
  "/how-it-works": "How it works",
  "/pricing": "Pricing",
  "/mechanics": "Mechanics",
  "/track": "Track job",
  "/fleet": "Fleet portal",
  "/safety": "Safety",
  "/sos": "Request SOS",
  "/login": "Sign in",
  "/faq": "FAQs",
  "/contact": "Contact & grievance",
  "/about": "About Margly",
  "/privacy": "Privacy policy",
  "/terms": "Terms of service",
  "/refund": "Refund policy",
  "/dpdp": "DPDP Act 2023",
  "/admin": "Admin",
  "/admin/dashboard": "Admin dashboard",
  "/admin/jobs": "Admin jobs",
  "/admin/live-map": "Live map",
  "/admin/mechanics": "Admin mechanics",
  "/admin/drivers": "Drivers",
  "/admin/fleets": "Fleets",
  "/admin/subscriptions": "Subscriptions",
  "/admin/finance": "Finance",
  "/admin/pricing-engine": "Pricing engine",
  "/admin/support": "Support",
  "/admin/settings": "Settings",
};

export function labelForPath(path: string): string {
  if (ROUTE_LABELS[path]) return ROUTE_LABELS[path];
  if (path.startsWith("/track/")) {
    const token = path.slice("/track/".length);
    return token ? `Job ${token.slice(0, 8)}` : "Live tracking";
  }
  const last = path.split("/").filter(Boolean).pop() ?? "Home";
  return last.replace(/-/g, " ").replace(/^\w/, (c) => c.toUpperCase());
}

interface NavHistoryContextValue {
  stack: string[];
  previousPath: string | null;
  goBack: () => void;
  jumpToIndex: (index: number) => void;
}

const NavHistoryContext = createContext<NavHistoryContextValue>({
  stack: ["/"],
  previousPath: null,
  goBack: () => {},
  jumpToIndex: () => {},
});

function readStoredStack(): string[] {
  if (typeof window === "undefined") return [];
  try {
    const raw = window.sessionStorage.getItem(STORAGE_KEY);
    if (!raw) return [];
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed)
      ? parsed.filter((x): x is string => typeof x === "string" && x.startsWith("/"))
      : [];
  } catch {
    return [];
  }
}

function writeStoredStack(stack: string[]) {
  if (typeof window === "undefined") return;
  try {
    window.sessionStorage.setItem(STORAGE_KEY, JSON.stringify(stack.slice(-MAX_STACK)));
  } catch {
    // Ignore private-mode storage errors
  }
}

export function MarglyNavHistoryProvider({
  children,
}: {
  children: React.ReactNode;
}) {
  const pathname = usePathname() || "/";
  const router = useRouter();
  const [stack, setStack] = useState<string[]>([pathname]);
  const initializedRef = useRef(false);
  const poppingRef = useRef(false);

  useEffect(() => {
    if (poppingRef.current) {
      poppingRef.current = false;
      return;
    }

    setStack((prev) => {
      const base = initializedRef.current ? prev : readStoredStack();
      initializedRef.current = true;
      const seeded = base.length > 0 ? base : [pathname];

      if (seeded[seeded.length - 1] === pathname) {
        writeStoredStack(seeded);
        return seeded;
      }

      // Deduplicate older occurrence so going back never creates loops
      const next = [...seeded.filter((p) => p !== pathname), pathname].slice(-MAX_STACK);
      writeStoredStack(next);
      return next;
    });
  }, [pathname]);

  const goBack = useCallback(() => {
    setStack((prev) => {
      if (prev.length <= 1) {
        writeStoredStack(["/"]);
        router.push("/");
        return ["/"];
      }
      const next = prev.slice(0, -1);
      const target = next[next.length - 1] || "/";
      poppingRef.current = true;
      writeStoredStack(next);
      router.push(target);
      return next;
    });
  }, [router]);

  const jumpToIndex = useCallback(
    (index: number) => {
      setStack((prev) => {
        if (index < 0 || index >= prev.length) return prev;
        const next = prev.slice(0, index + 1);
        const target = next[next.length - 1] || "/";
        poppingRef.current = true;
        writeStoredStack(next);
        router.push(target);
        return next;
      });
    },
    [router],
  );

  const previousPath = stack.length > 1 ? stack[stack.length - 2] : null;

  const value = useMemo(
    () => ({ stack, previousPath, goBack, jumpToIndex }),
    [stack, previousPath, goBack, jumpToIndex],
  );

  return (
    <NavHistoryContext.Provider value={value}>
      {children}
    </NavHistoryContext.Provider>
  );
}

export function useMarglyNavHistory() {
  return useContext(NavHistoryContext);
}

/**
 * Clean Back Navigation & Exact Visit-Path Breadcrumb Strip shown below the
 * header on inner pages. Clicking Back always returns to the exact previous
 * page you navigated forward from (stored in session history stack).
 */
export function MarglyBackBar() {
  const pathname = usePathname() || "/";
  const { stack, previousPath, goBack, jumpToIndex } = useMarglyNavHistory();

  if (pathname === "/" || pathname.startsWith("/admin")) return null;

  const backTarget = previousPath ?? "/";
  const backLabel = labelForPath(backTarget);
  const trailStart = Math.max(0, stack.length - 4);
  const visibleTrail = stack.slice(trailStart);

  return (
    <div className="border-b border-[#CFD8E5] bg-[#E1E8F2]">
      <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-3 px-6 py-2.5 text-xs">
        <button
          type="button"
          onClick={goBack}
          className="inline-flex items-center gap-1.5 rounded-lg border border-[#BCC7D8] bg-[#F5F7FB] px-3 py-1.5 font-semibold text-[#0A2463] shadow-sm hover:border-[#0A2463] hover:bg-[#E8EEF9]"
        >
          <ArrowLeft className="h-3.5 w-3.5" strokeWidth={2} />
          Back to {backLabel}
        </button>

        <nav
          aria-label="Visited path trail"
          className="flex flex-wrap items-center gap-1 text-[#64748B]"
        >
          {visibleTrail.map((p, idx) => {
            const actualIndex = trailStart + idx;
            const isCurrent = actualIndex === stack.length - 1;
            return (
              <span key={`${p}-${actualIndex}`} className="inline-flex items-center gap-1">
                {idx > 0 && <ChevronRight className="h-3 w-3 text-[#94A3B8]" />}
                {isCurrent ? (
                  <span className="font-semibold text-[#0A2463]">
                    {labelForPath(p)}
                  </span>
                ) : (
                  <Link
                    href={p}
                    onClick={(e) => {
                      e.preventDefault();
                      jumpToIndex(actualIndex);
                    }}
                    className="rounded px-1.5 py-0.5 hover:bg-[#E2E8F0]/70 hover:text-[#0A2463]"
                  >
                    {labelForPath(p)}
                  </Link>
                )}
              </span>
            );
          })}
        </nav>
      </div>
    </div>
  );
}
