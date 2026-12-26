"use client";

import Link from "next/link";
import { useState } from "react";
import { LockKeyhole, ShieldCheck } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";
import { normalizeIndianPhone, safeInternalRedirect } from "@/lib/security";
import { isSupabaseConfigured, supabase } from "@/lib/supabase";

export default function SecureLoginPage() {
  const [phone, setPhone] = useState("");
  const [otp, setOtp] = useState("");
  const [step, setStep] = useState<"phone" | "otp">("phone");
  const [error, setError] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);

  const handleSendOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const normalized = normalizeIndianPhone(phone);
    if (!normalized) {
      setError("Enter a valid 10-digit Indian mobile number.");
      return;
    }
    if (isSupabaseConfigured && supabase) {
      const { error: authErr } = await supabase.auth.signInWithOtp({ phone: normalized });
      if (authErr) {
        setError(authErr.message);
        return;
      }
      setMessage(`OTP sent to ${normalized}`);
    } else {
      setMessage("Demo mode: use OTP 123456 to preview protected portals.");
    }
    setStep("otp");
  };

  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const normalized = normalizeIndianPhone(phone);
    if (!normalized || !/^\d{6}$/.test(otp.trim())) {
      setError("Enter a valid 6-digit OTP.");
      return;
    }
    const params = new URLSearchParams(window.location.search);
    const nextUrl = safeInternalRedirect(params.get("next"), "/admin/dashboard");

    if (isSupabaseConfigured && supabase) {
      const { error: verifyErr } = await supabase.auth.verifyOtp({
        phone: normalized,
        token: otp.trim(),
        type: "sms",
      });
      if (verifyErr) {
        setError(verifyErr.message);
        return;
      }
    } else if (otp.trim() !== "123456") {
      setError("Invalid demo OTP. Enter 123456.");
      return;
    }
    window.location.href = nextUrl;
  };

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />
      <main className="mx-auto flex w-full max-w-md flex-1 items-center px-6 py-12">
        <div className="w-full rounded-2xl border border-[var(--margly-border)] bg-white p-7">
          <div className="flex items-center gap-2.5">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[var(--margly-royal-blue)] text-white">
              <LockKeyhole className="h-5 w-5" strokeWidth={1.75} />
            </div>
            <div>
              <h1 className="text-lg font-semibold">Secure portal sign in</h1>
              <p className="text-xs text-[var(--margly-text-muted)]">Admin ops & Fleet B2B access</p>
            </div>
          </div>

          {step === "phone" ? (
            <form onSubmit={handleSendOtp} className="mt-6 space-y-4">
              <label className="block text-xs font-medium text-[var(--margly-text-secondary)]">
                Registered mobile number (+91)
                <input
                  required
                  type="tel"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                  placeholder="9811223344"
                  autoComplete="tel"
                  className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm tabular-nums text-slate-900"
                />
              </label>
              {error && <p className="text-xs font-medium text-[var(--margly-danger)]">{error}</p>}
              <button type="submit" className="w-full rounded-lg bg-[var(--margly-royal-blue)] py-2.5 text-sm font-medium text-white">
                Send OTP
              </button>
            </form>
          ) : (
            <form onSubmit={handleVerifyOtp} className="mt-6 space-y-4">
              <label className="block text-xs font-medium text-[var(--margly-text-secondary)]">
                6-digit verification OTP
                <input
                  required
                  type="text"
                  inputMode="numeric"
                  maxLength={6}
                  value={otp}
                  onChange={(e) => setOtp(e.target.value.replace(/\D/g, ""))}
                  placeholder="123456"
                  className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm tracking-widest tabular-nums text-slate-900"
                />
              </label>
              {message && <p className="text-xs text-[var(--margly-emerald-ink)]">{message}</p>}
              {error && <p className="text-xs font-medium text-[var(--margly-danger)]">{error}</p>}
              <button type="submit" className="w-full rounded-lg bg-[var(--margly-emerald)] py-2.5 text-sm font-medium text-white">
                Verify & continue
              </button>
            </form>
          )}

          <div className="mt-5 flex items-center justify-between border-t border-[var(--margly-border)] pt-4 text-xs text-[var(--margly-text-muted)]">
            <span className="inline-flex items-center gap-1">
              <ShieldCheck className="h-3.5 w-3.5 text-[var(--margly-emerald)]" strokeWidth={1.75} />
              TLS + RBAC + Audit logged
            </span>
            <Link href="/" className="hover:text-[var(--margly-royal-blue)]">Back home</Link>
          </div>
        </div>
      </main>
      <SiteFooter />
    </div>
  );
}
