import { NextRequest, NextResponse } from "next/server";
import { canAccessModule, isAdminRole, moduleForAdminPath } from "@/lib/rbac";

// Edge-safe sliding window rate limiter (use Redis/Upstash in multi-region prod)
const ipBuckets = new Map<string, { count: number; resetAt: number }>();
const WINDOW_MS = 60_000;
const MAX_REQUESTS_PER_MIN = 120;

function checkEdgeRateLimit(ip: string): { allowed: boolean; remaining: number } {
  const now = Date.now();
  const entry = ipBuckets.get(ip);
  if (!entry || entry.resetAt <= now) {
    ipBuckets.set(ip, { count: 1, resetAt: now + WINDOW_MS });
    return { allowed: true, remaining: MAX_REQUESTS_PER_MIN - 1 };
  }
  entry.count += 1;
  const remaining = Math.max(0, MAX_REQUESTS_PER_MIN - entry.count);
  return { allowed: entry.count <= MAX_REQUESTS_PER_MIN, remaining };
}

export function middleware(req: NextRequest) {
  const requestId = crypto.randomUUID();
  const ip = req.headers.get("x-forwarded-for")?.split(",")[0]?.trim() ?? "local";
  const rl = checkEdgeRateLimit(ip);

  if (!rl.allowed) {
    return new NextResponse("Too many requests", {
      status: 429,
      headers: {
        "Retry-After": "60",
        "X-Request-Id": requestId,
        "X-RateLimit-Remaining": "0",
      },
    });
  }

  // Enforce server-side session cookie gate on /admin & /fleet when live Supabase auth is enabled
  const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? "";
  const liveAuthEnabled = Boolean(
    supabaseUrl && !supabaseUrl.includes("your-project-ref") && process.env.MARGLY_REQUIRE_AUTH !== "false",
  );
  const { pathname } = req.nextUrl;
  const isProtected = pathname.startsWith("/admin") || pathname.startsWith("/fleet");

  if (liveAuthEnabled && isProtected) {
    const hasAuthCookie = req.cookies.getAll().some((c) => c.name.includes("sb-") && c.name.includes("auth-token"));
    if (!hasAuthCookie) {
      const loginUrl = new URL("/login", req.url);
      loginUrl.searchParams.set("next", pathname);
      return NextResponse.redirect(loginUrl);
    }

    // Strict RBAC gate for /admin/* modules (reads role cookie set by server login)
    const moduleKey = moduleForAdminPath(pathname);
    const roleCookie = req.cookies.get("margly_admin_role")?.value;
    if (moduleKey && roleCookie && isAdminRole(roleCookie) && !canAccessModule(roleCookie, moduleKey)) {
      return new NextResponse("Forbidden: insufficient admin role for this module", {
        status: 403,
        headers: { "X-Request-Id": requestId },
      });
    }
  }

  const res = NextResponse.next();
  res.headers.set("X-Request-Id", requestId);
  res.headers.set("X-RateLimit-Limit", String(MAX_REQUESTS_PER_MIN));
  res.headers.set("X-RateLimit-Remaining", String(rl.remaining));
  if (isProtected) {
    res.headers.set("Cache-Control", "no-store, max-age=0");
  }
  return res;
}

export const config = {
  matcher: ["/((?!_next/static|_next/image|brand/|favicon.ico).*)"],
};
