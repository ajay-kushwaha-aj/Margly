"use client";

import { useState } from "react";
import { CheckCircle2, Mail, MessageSquare, PhoneCall, ShieldCheck } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

export default function ContactPage() {
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [jobCode, setJobCode] = useState("");
  const [category, setCategory] = useState("Billing / Quote dispute");
  const [message, setMessage] = useState("");
  const [ticketId, setTicketId] = useState<string | null>(null);

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (!name.trim() || !phone.trim() || !message.trim()) return;
    const suffix = Math.random().toString(36).slice(2, 8).toUpperCase();
    setTicketId(`GRV-${new Date().getFullYear()}-${suffix}`);
  }

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-6xl flex-1 px-6 py-14">
        <div className="max-w-2xl">
          <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-4xl">
            Contact & grievance desk
          </h1>
          <p className="mt-3 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
            Report a breakdown issue, GST billing discrepancy, or DPDP data request. Every submission generates a tracked grievance ticket number.
          </p>
        </div>

        <div className="mt-10 grid gap-8 lg:grid-cols-12">
          <div className="space-y-4 lg:col-span-4">
            <a
              href="tel:1033"
              className="block rounded-2xl border border-red-200 bg-red-50 p-5 transition-colors hover:border-red-300"
            >
              <PhoneCall className="h-5 w-5 text-[var(--margly-danger)]" strokeWidth={1.75} />
              <p className="mt-3 text-sm font-semibold text-[var(--margly-danger)]">
                NHAI highway helpline 1033
              </p>
              <p className="mt-1 text-xs text-red-900/80">
                Immediate toll-free emergency rescue on national highways across India.
              </p>
            </a>

            <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-5">
              <Mail className="h-5 w-5 text-[var(--margly-royal-blue)]" strokeWidth={1.75} />
              <p className="mt-3 text-sm font-semibold text-[var(--margly-midnight-slate)]">
                Support & escalation email
              </p>
              <a
                href="mailto:support@margly.in"
                className="mt-1 block text-sm font-medium text-[var(--margly-royal-blue)] hover:underline"
              >
                support@margly.in
              </a>
              <p className="mt-2 text-xs text-[var(--margly-text-muted)]">
                Demo helpline: +91 75100 66167
              </p>
            </div>

            <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-5">
              <ShieldCheck className="h-5 w-5 text-[var(--margly-emerald-ink)]" strokeWidth={1.75} />
              <p className="mt-3 text-sm font-semibold text-[var(--margly-midnight-slate)]">
                DPDP Grievance Officer
              </p>
              <p className="mt-1 text-xs leading-relaxed text-[var(--margly-text-secondary)]">
                Data access, correction, and deletion requests are acknowledged within 48 hours and resolved within statutory timelines.
              </p>
            </div>
          </div>

          <div className="lg:col-span-8">
            <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-6 md:p-8">
              {ticketId ? (
                <div className="space-y-4 py-8 text-center">
                  <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-emerald-100 text-[var(--margly-emerald-ink)]">
                    <CheckCircle2 className="h-6 w-6" strokeWidth={1.75} />
                  </div>
                  <h2 className="text-xl font-semibold text-[var(--margly-midnight-slate)]">
                    Grievance ticket created
                  </h2>
                  <p className="text-sm text-[var(--margly-text-secondary)]">
                    Save this reference number for live follow-ups with Margly Support:
                  </p>
                  <p className="mx-auto w-fit rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-5 py-2.5 text-lg font-semibold tabular-nums text-[var(--margly-royal-blue)]">
                    {ticketId}
                  </p>
                  <button
                    type="button"
                    onClick={() => {
                      setTicketId(null);
                      setMessage("");
                    }}
                    className="mt-4 rounded-lg border border-[var(--margly-border)] px-4 py-2 text-sm font-medium text-[var(--margly-royal-blue)] hover:bg-[var(--margly-pearl-canvas)]"
                  >
                    Submit another ticket
                  </button>
                </div>
              ) : (
                <form onSubmit={handleSubmit} className="space-y-5">
                  <div className="flex items-center gap-2 border-b border-[var(--margly-border)] pb-4">
                    <MessageSquare className="h-4 w-4 text-[var(--margly-royal-blue)]" strokeWidth={1.75} />
                    <h2 className="text-base font-semibold text-[var(--margly-midnight-slate)]">
                      Raise a support or grievance ticket
                    </h2>
                  </div>

                  <div className="grid gap-4 sm:grid-cols-2">
                    <label className="block space-y-1.5 text-sm">
                      <span className="font-medium text-[var(--margly-midnight-slate)]">Full name</span>
                      <input
                        required
                        value={name}
                        onChange={(e) => setName(e.target.value)}
                        placeholder="e.g. Rajesh Kumar"
                        className="w-full rounded-lg border border-[var(--margly-border)] px-3.5 py-2.5 text-sm outline-none focus:border-[var(--margly-royal-blue)]"
                      />
                    </label>
                    <label className="block space-y-1.5 text-sm">
                      <span className="font-medium text-[var(--margly-midnight-slate)]">Mobile number</span>
                      <input
                        required
                        value={phone}
                        onChange={(e) => setPhone(e.target.value)}
                        placeholder="+91 98XXXXXXXX"
                        className="w-full rounded-lg border border-[var(--margly-border)] px-3.5 py-2.5 text-sm outline-none focus:border-[var(--margly-royal-blue)]"
                      />
                    </label>
                  </div>

                  <div className="grid gap-4 sm:grid-cols-2">
                    <label className="block space-y-1.5 text-sm">
                      <span className="font-medium text-[var(--margly-midnight-slate)]">Category</span>
                      <select
                        value={category}
                        onChange={(e) => setCategory(e.target.value)}
                        className="w-full rounded-lg border border-[var(--margly-border)] bg-white px-3.5 py-2.5 text-sm outline-none focus:border-[var(--margly-royal-blue)]"
                      >
                        <option>Billing / Quote dispute</option>
                        <option>Mechanic arrival / delay</option>
                        <option>Partner KYC & onboarding</option>
                        <option>DPDP privacy / deletion request</option>
                        <option>Fleet partnership</option>
                      </select>
                    </label>
                    <label className="block space-y-1.5 text-sm">
                      <span className="font-medium text-[var(--margly-midnight-slate)]">Job ID (optional)</span>
                      <input
                        value={jobCode}
                        onChange={(e) => setJobCode(e.target.value)}
                        placeholder="e.g. MRG-7B19E4"
                        className="w-full rounded-lg border border-[var(--margly-border)] px-3.5 py-2.5 text-sm outline-none focus:border-[var(--margly-royal-blue)]"
                      />
                    </label>
                  </div>

                  <label className="block space-y-1.5 text-sm">
                    <span className="font-medium text-[var(--margly-midnight-slate)]">Describe your issue</span>
                    <textarea
                      required
                      rows={4}
                      value={message}
                      onChange={(e) => setMessage(e.target.value)}
                      placeholder="Share highway landmark, job details, or privacy request..."
                      className="w-full rounded-lg border border-[var(--margly-border)] px-3.5 py-2.5 text-sm outline-none focus:border-[var(--margly-royal-blue)]"
                    />
                  </label>

                  <button
                    type="submit"
                    className="rounded-lg bg-[var(--margly-highway-orange)] px-6 py-3 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
                  >
                    Create grievance ticket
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
