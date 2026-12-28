"use client";

import Link from "next/link";
import { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { Eye, EyeOff, LockKeyhole, Mail, Phone, ShieldCheck } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";
import { normalizeIndianPhone, safeInternalRedirect } from "@/lib/security";
import { isSupabaseConfigured, supabase } from "@/lib/supabase";

type LoginMode = "email" | "phone";

function LoginFormContent() {
  const searchParams = useSearchParams();
  const nextParam = searchParams.get("next");
  const isAdminIntent = !nextParam || nextParam.startsWith("/admin");

  const [mode, setMode] = useState<LoginMode>(isAdminIntent ? "email" : "phone");

  // Email + Password state (Super Admin / Staff / Fleet)
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);

  // Mobile OTP state (Phone Auth / Test Numbers)
  const [phone, setPhone] = useState("");
  const [otp, setOtp] = useState("");
  const [step, setStep] = useState<"phone" | "otp">("phone");

  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);

  useEffect(() => {
    setError(null);
    setMessage(null);
  }, [mode]);

  const establishServerSession = async (accessToken: string, requestedNext: string) => {
    const sessionRes = await fetch("/api/auth/session", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ access_token: accessToken, next: requestedNext }),
    });
    const payload = (await sessionRes.json().catch(() => ({}))) as {
      ok?: boolean;
      adminRole?: string | null;
      error?: string;
    };
    if (!sessionRes.ok) {
      throw new Error(payload.error ?? "Unable to establish secure session.");
    }
    if (payload.adminRole) {
      return requestedNext.startsWith("/admin") ? requestedNext : "/admin/dashboard";
    }
    return requestedNext.startsWith("/admin") ? "/fleet" : requestedNext;
  };

  const handleEmailSignIn = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setMessage(null);

    if (!email.trim() || !password) {
      setError("Please enter both email address and password.");
      return;
    }

    const requestedNext = safeInternalRedirect(nextParam, "/admin/dashboard");
    setLoading(true);
    try {
      if (!isSupabaseConfigured || !supabase) {
        if (password.length < 4) {
          throw new Error("Demo mode: enter any password (4+ chars) to preview.");
        }
        window.location.href = requestedNext;
        return;
      }

      const { data, error: authErr } = await supabase.auth.signInWithPassword({
        email: email.trim().toLowerCase(),
        password,
      });
      if (authErr) {
        throw new Error(authErr.message);
      }
      const accessToken = data.session?.access_token;
      if (!accessToken) {
        throw new Error("No active session returned. Please try again.");
      }
      const target = await establishServerSession(accessToken, requestedNext);
      setMessage("Authenticated! Opening portal...");
      window.location.href = target;
    } catch (err) {
      setError(err instanceof Error ? err.message : "Sign in failed.");
    } finally {
      setLoading(false);
    }
  };

  const handleSendOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setMessage(null);
    const normalized = normalizeIndianPhone(phone);
    if (!normalized) {
      setError("Enter a valid 10-digit Indian mobile number.");
      return;
    }
    setLoading(true);
    try {
      if (isSupabaseConfigured && supabase) {
        const { error: authErr } = await supabase.auth.signInWithOtp({ phone: normalized });
        if (authErr) throw new Error(authErr.message);
        setMessage(`OTP sent to ${normalized}`);
      } else {
        setMessage("Demo mode: use OTP 123456 to preview protected portals.");
      }
      setStep("otp");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Unable to send OTP.");
    } finally {
      setLoading(false);
    }
  };

  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const normalized = normalizeIndianPhone(phone);
    if (!normalized || !/^\d{6}$/.test(otp.trim())) {
      setError("Enter a valid 6-digit OTP.");
      return;
    }
    const requestedNext = safeInternalRedirect(nextParam, "/admin/dashboard");
    setLoading(true);
    try {
      if (isSupabaseConfigured && supabase) {
        const { data: verifyData, error: verifyErr } = await supabase.auth.verifyOtp({
          phone: normalized,
          token: otp.trim(),
          type: "sms",
        });
        if (verifyErr) throw new Error(verifyErr.message);
        const accessToken = verifyData.session?.access_token;
        if (!accessToken) throw new Error("No session returned after OTP check.");
        const target = await establishServerSession(accessToken, requestedNext);
        window.location.href = target;
      } else {
        if (otp.trim() !== "123456") throw new Error("Invalid demo OTP. Enter 123456.");
        window.location.href = requestedNext;
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : "OTP verification failed.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="w-full rounded-2xl border border-[#D1D9E6] bg-white p-7 shadow-sm">
      <div className="flex items-center gap-3">
        <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#0A2463] text-white">
          <LockKeyhole className="h-5 w-5" strokeWidth={1.75} />
        </div>
        <div>
          <h1 className="text-lg font-semibold text-[#0F172A]">Margly Portal Sign In</h1>
          <p className="text-xs text-[#64748B]">
            {isAdminIntent
              ? "Super Admin & Ops Console access"
              : "Admin Ops & Fleet B2B portal"}
          </p>
        </div>
      </div>

      {/* Mode Switcher: Admin Email vs Mobile OTP */}
      <div
        role="tablist"
        aria-label="Sign in method"
        className="mt-5 grid grid-cols-2 gap-1 rounded-xl bg-[#EEF2F8] p-1"
      >
        <button
          type="button"
          role="tab"
          aria-selected={mode === "email"}
          onClick={() => setMode("email")}
          className={`flex items-center justify-center gap-1.5 rounded-lg py-2 text-xs font-semibold transition-all ${
            mode === "email"
              ? "bg-white text-[#0A2463] shadow-sm"
              : "text-[#64748B] hover:text-[#0F172A]"
          }`}
        >
          <Mail className="h-3.5 w-3.5" strokeWidth={1.8} />
          Admin Email
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={mode === "phone"}
          onClick={() => setMode("phone")}
          className={`flex items-center justify-center gap-1.5 rounded-lg py-2 text-xs font-semibold transition-all ${
            mode === "phone"
              ? "bg-white text-[#0A2463] shadow-sm"
              : "text-[#64748B] hover:text-[#0F172A]"
          }`}
        >
          <Phone className="h-3.5 w-3.5" strokeWidth={1.8} />
          Mobile OTP
        </button>
      </div>

      {mode === "email" ? (
        <form onSubmit={handleEmailSignIn} className="mt-5 space-y-4">
          <label className="block text-xs font-medium text-[#334155]">
            Admin email address
            <input
              required
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="name@company.com"
              autoComplete="email"
              className="mt-1 w-full rounded-lg border border-[#D1D9E6] bg-[#F5F7FB] px-3 py-2.5 text-sm text-[#0F172A] outline-none focus:border-[#0A2463] focus:bg-white"
            />
          </label>
          <label className="block text-xs font-medium text-[#334155]">
            Password
            <div className="relative mt-1">
              <input
                required
                type={showPassword ? "text" : "password"}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Enter password"
                autoComplete="current-password"
                className="w-full rounded-lg border border-[#D1D9E6] bg-[#F5F7FB] px-3 py-2.5 pr-10 text-sm text-[#0F172A] outline-none focus:border-[#0A2463] focus:bg-white"
              />
              <button
                type="button"
                aria-label={showPassword ? "Hide password" : "Show password"}
                onClick={() => setShowPassword((v) => !v)}
                className="absolute inset-y-0 right-2 flex items-center px-1 text-[#64748B] hover:text-[#0A2463]"
              >
                {showPassword ? (
                  <EyeOff className="h-4 w-4" strokeWidth={1.75} />
                ) : (
                  <Eye className="h-4 w-4" strokeWidth={1.75} />
                )}
              </button>
            </div>
          </label>
          {message && (
            <p className="rounded-lg bg-[#ECFDF5] px-3 py-2 text-xs font-medium text-[#047857]">
              {message}
            </p>
          )}
          {error && (
            <p className="rounded-lg bg-[#FEF2F2] px-3 py-2 text-xs font-medium text-[#DC2626]">
              {error}
            </p>
          )}
          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-lg bg-[#0A2463] py-2.5 text-sm font-semibold text-white transition hover:bg-[#13327D] disabled:opacity-60"
          >
            {loading ? "Signing in..." : "Sign in to Admin Console"}
          </button>
        </form>
      ) : step === "phone" ? (
        <form onSubmit={handleSendOtp} className="mt-5 space-y-4">
          <label className="block text-xs font-medium text-[#334155]">
            Registered mobile number (+91)
            <input
              required
              type="tel"
              value={phone}
              onChange={(e) => setPhone(e.target.value)}
              placeholder="9811223344"
              autoComplete="tel"
              className="mt-1 w-full rounded-lg border border-[#D1D9E6] bg-[#F5F7FB] px-3 py-2.5 text-sm tabular-nums text-[#0F172A] outline-none focus:border-[#0A2463] focus:bg-white"
            />
          </label>
          {error && (
            <p className="rounded-lg bg-[#FEF2F2] px-3 py-2 text-xs font-medium text-[#DC2626]">
              {error}
            </p>
          )}
          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-lg bg-[#0A2463] py-2.5 text-sm font-semibold text-white transition hover:bg-[#13327D] disabled:opacity-60"
          >
            {loading ? "Sending OTP..." : "Send OTP"}
          </button>
        </form>
      ) : (
        <form onSubmit={handleVerifyOtp} className="mt-5 space-y-4">
          <label className="block text-xs font-medium text-[#334155]">
            6-digit verification OTP
            <input
              required
              type="text"
              inputMode="numeric"
              maxLength={6}
              value={otp}
              onChange={(e) => setOtp(e.target.value.replace(/\D/g, ""))}
              placeholder="123456"
              className="mt-1 w-full rounded-lg border border-[#D1D9E6] bg-[#F5F7FB] px-3 py-2.5 text-sm tracking-widest tabular-nums text-[#0F172A] outline-none focus:border-[#0A2463] focus:bg-white"
            />
          </label>
          {message && (
            <p className="rounded-lg bg-[#ECFDF5] px-3 py-2 text-xs font-medium text-[#047857]">
              {message}
            </p>
          )}
          {error && (
            <p className="rounded-lg bg-[#FEF2F2] px-3 py-2 text-xs font-medium text-[#DC2626]">
              {error}
            </p>
          )}
          <div className="flex gap-2">
            <button
              type="button"
              onClick={() => {
                setStep("phone");
                setOtp("");
                setError(null);
              }}
              className="rounded-lg border border-[#D1D9E6] px-4 py-2.5 text-xs font-semibold text-[#334155] hover:bg-[#F5F7FB]"
            >
              Change
            </button>
            <button
              type="submit"
              disabled={loading}
              className="flex-1 rounded-lg bg-[#059669] py-2.5 text-sm font-semibold text-white transition hover:bg-[#047857] disabled:opacity-60"
            >
              {loading ? "Verifying..." : "Verify & continue"}
            </button>
          </div>
        </form>
      )}

      <div className="mt-5 flex items-center justify-between border-t border-[#E2E8F0] pt-4 text-xs text-[#64748B]">
        <span className="inline-flex items-center gap-1">
          <ShieldCheck className="h-3.5 w-3.5 text-[#059669]" strokeWidth={1.75} />
          {isSupabaseConfigured ? "Live Supabase Auth · RBAC" : "Demo Mode · RBAC"}
        </span>
        <Link href="/" className="hover:text-[#0A2463]">
          Back home
        </Link>
      </div>
    </div>
  );
}

export default function SecureLoginPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[#E8EEF5]">
      <SiteHeader />
      <main className="mx-auto flex w-full max-w-md flex-1 items-center px-6 py-12">
        <Suspense
          fallback={
            <div className="w-full rounded-2xl border border-[#D1D9E6] bg-white p-7 text-center text-sm text-[#64748B]">
              Loading sign in...
            </div>
          }
        >
          <LoginFormContent />
        </Suspense>
      </main>
      <SiteFooter />
    </div>
  );
}
