"use client";

import Link from "next/link";
import { useState } from "react";
import { CheckCircle2, ShieldCheck, Wrench } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

export default function MechanicsPartnerPage() {
  const [name, setName] = useState("");
  const [shop, setShop] = useState("");
  const [phone, setPhone] = useState("");
  const [corridor, setCorridor] = useState("NH-48 Delhi–Jaipur");
  const [submitted, setSubmitted] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim() || !shop.trim() || phone.trim().length < 10) return;
    setSubmitted(true);
  };

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-6xl flex-1 px-6 py-12">
        <div className="grid gap-10 lg:grid-cols-12">
          <div className="space-y-6 lg:col-span-6">
            <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-4xl">
              Join Margly Partner and grow your highway workshop
            </h1>
            <p className="text-base leading-relaxed text-[var(--margly-text-secondary)]">
              Receive verified truck breakdown jobs on your mobile with loud SOS alerts, direct Google Maps navigation, and 0% commission on spare parts.
            </p>
            <div className="space-y-3 rounded-2xl border border-[var(--margly-border)] bg-white p-6 text-sm">
              {[
                "Keep 100% of spare parts revenue (0% platform commission)",
                "Start free at 10% labour commission, or upgrade to Pro ₹399/mo for 5%",
                "Verified badge after quick Aadhaar and workshop photo KYC",
                "Direct UPI, Razorpay payouts, or cash ledger tracking",
              ].map((benefit) => (
                <div key={benefit} className="flex items-start gap-2.5">
                  <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-[var(--margly-emerald)]" strokeWidth={1.75} />
                  <span>{benefit}</span>
                </div>
              ))}
            </div>
            <div className="flex items-center gap-3 text-xs text-[var(--margly-text-muted)]">
              <ShieldCheck className="h-4 w-4 text-[var(--margly-royal-blue)]" strokeWidth={1.75} />
              Separate Margly Partner Android app (lightweight & built for locked-screen SOS alerts)
            </div>
          </div>

          <div className="lg:col-span-6">
            <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-7">
              {submitted ? (
                <div className="space-y-4 py-8 text-center">
                  <CheckCircle2 className="mx-auto h-12 w-12 text-[var(--margly-emerald)]" strokeWidth={1.75} />
                  <h2 className="text-xl font-semibold">Application received for KYC review</h2>
                  <p className="text-sm text-[var(--margly-text-secondary)]">
                    Our onboarding team will verify <strong>{shop}</strong> on {corridor} and call {phone}.
                  </p>
                  <div className="flex justify-center gap-3 pt-2">
                    <Link href="/admin/mechanics" className="rounded-lg bg-[var(--margly-royal-blue)] px-4 py-2 text-sm font-medium text-white">
                      Preview KYC queue in Admin
                    </Link>
                    <button type="button" onClick={() => setSubmitted(false)} className="rounded-lg border border-[var(--margly-border)] px-4 py-2 text-sm font-medium">
                      Register another
                    </button>
                  </div>
                </div>
              ) : (
                <form onSubmit={handleSubmit} className="space-y-4">
                  <div className="flex items-center gap-2 pb-1">
                    <Wrench className="h-5 w-5 text-[var(--margly-royal-blue)]" strokeWidth={1.6} />
                    <h2 className="text-lg font-semibold">Partner onboarding request</h2>
                  </div>
                  <label className="block text-xs font-medium text-[var(--margly-text-secondary)]">
                    Mechanic name
                    <input required value={name} onChange={(e) => setName(e.target.value)} placeholder="Rajesh Sharma" className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm text-slate-900" />
                  </label>
                  <label className="block text-xs font-medium text-[var(--margly-text-secondary)]">
                    Garage / workshop name
                    <input required value={shop} onChange={(e) => setShop(e.target.value)} placeholder="Sharma Highway Truck Care" className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm text-slate-900" />
                  </label>
                  <label className="block text-xs font-medium text-[var(--margly-text-secondary)]">
                    Mobile number (+91)
                    <input required type="tel" value={phone} onChange={(e) => setPhone(e.target.value)} placeholder="9811223344" className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm tabular-nums text-slate-900" />
                  </label>
                  <label className="block text-xs font-medium text-[var(--margly-text-secondary)]">
                    Primary highway corridor
                    <select value={corridor} onChange={(e) => setCorridor(e.target.value)} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm text-slate-900">
                      <option>NH-48 Delhi–Jaipur</option>
                      <option>NH-44 Agra–Nagpur</option>
                      <option>NH-19 Delhi–Kanpur</option>
                      <option>NH-66 Mumbai–Goa</option>
                    </select>
                  </label>
                  <button
                    type="submit"
                    className="w-full rounded-lg bg-[var(--margly-emerald)] py-3 text-sm font-medium text-white transition-colors hover:bg-emerald-600"
                  >
                    Submit partner application
                  </button>
                </form>
              )}
            </div>
          </div>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
