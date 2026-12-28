import { NextRequest, NextResponse } from "next/server";
import { getSupabaseAdmin } from "@/lib/supabase-admin";

const AUTH_COOKIE = "sb-margly-auth-token";
const ROLE_COOKIE = "margly_admin_role";

/**
 * Verifies a Supabase Auth access token on the server, looks up the user's real
 * `admin_profiles` role via server-only `SUPABASE_SECRET_KEY`, and sets
 * HttpOnly session cookies for Next.js middleware RBAC gating.
 */
export async function POST(req: NextRequest) {
  try {
    const body = (await req.json()) as { access_token?: string; next?: string };
    const token = body.access_token?.trim();
    if (!token) {
      return NextResponse.json({ error: "Missing access token." }, { status: 400 });
    }

    const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
    const pubKey =
      process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
    if (!url || !pubKey) {
      return NextResponse.json(
        { error: "Supabase environment variables are not configured." },
        { status: 500 },
      );
    }

    // Verify JWT directly against Supabase Auth
    const authRes = await fetch(`${url}/auth/v1/user`, {
      headers: {
        apikey: pubKey,
        Authorization: `Bearer ${token}`,
      },
      cache: "no-store",
    });

    if (!authRes.ok) {
      return NextResponse.json({ error: "Invalid or expired session token." }, { status: 401 });
    }

    const user = (await authRes.json()) as { id?: string; phone?: string; email?: string };
    if (!user.id) {
      return NextResponse.json({ error: "Authenticated user ID missing." }, { status: 401 });
    }

    const adminClient = getSupabaseAdmin();
    let adminRole: string | null = null;
    if (adminClient) {
      const { data: profile } = await adminClient
        .from("admin_profiles")
        .select("admin_role, is_active")
        .eq("user_id", user.id)
        .maybeSingle();

      if (profile && profile.is_active) {
        adminRole = String(profile.admin_role);
      }
    }

    const wantsAdmin = (body.next ?? "").startsWith("/admin");
    if (wantsAdmin && !adminRole) {
      return NextResponse.json(
        {
          error:
            "This account is verified, but it does not have an active Admin Ops role in public.admin_profiles.",
        },
        { status: 403 },
      );
    }

    const isHttps =
      req.headers.get("x-forwarded-proto") === "https" ||
      req.nextUrl.protocol === "https:";
    const res = NextResponse.json({
      ok: true,
      userId: user.id,
      adminRole,
    });

    res.cookies.set(AUTH_COOKIE, token, {
      httpOnly: true,
      sameSite: "lax",
      secure: isHttps,
      path: "/",
      maxAge: 60 * 60 * 12,
    });

    if (adminRole) {
      res.cookies.set(ROLE_COOKIE, adminRole, {
        httpOnly: true,
        sameSite: "lax",
        secure: isHttps,
        path: "/",
        maxAge: 60 * 60 * 12,
      });
    } else {
      res.cookies.delete(ROLE_COOKIE);
    }

    return res;
  } catch (err) {
    return NextResponse.json(
      { error: err instanceof Error ? err.message : "Session sync failed." },
      { status: 500 },
    );
  }
}

export async function DELETE() {
  const res = NextResponse.json({ ok: true });
  res.cookies.delete(AUTH_COOKIE);
  res.cookies.delete(ROLE_COOKIE);
  return res;
}
