"use client";

import Link from "next/link";
import { useState } from "react";
import { CheckCircle2, MapPin, PhoneCall } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

const ISSUES = [
  "Tyre / Puncture",
  "Air Brake",
  "Engine",
  "Battery",
  "Clutch / Gearbox",
  "Electrical",
  "Diesel Empty",
  "Towing",
];

export default function WebSosBookingPage() {
  const [truckNo, setTruckNo] = useState("HR55AB1234");
  const [truckType, setTruckType] = useState("12-Wheeler");
  const [issue, setIssue] = useState("Air Brake");
  const [landmark, setLandmark] = useState("Near Neemrana Flyover, KM 122, NH-48");
  const [direction, setDirection] = useState("Delhi to Jaipur");
  const [phone, setPhone] = useState("9876543210");
  const [isEmergency, setIsEmergency] = useState(true);
  const [createdCode, setCreatedCode] = useState<string | null>(null);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setCreatedCode("MRG-7B19E4");
  };

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-3xl flex-1 px-6 py-12">
        <div className="mb-6 flex flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)]">
              Instant web SOS dispatch
            </h1>
            <p className="mt-1 text-sm text-[var(--margly-text-secondary)]">
              Send a breakdown request directly from your browser without installing the mobile app.
            </p>
          </div>
          <a href="tel:1033" className="inline-flex items-center gap-1.5 rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-xs font-medium text-[var(--margly-danger)]">
            <PhoneCall className="h-3.5 w-3.5" strokeWidth={1.75} /> NHAI 1033
          </a>
        </div>

        <div className="rounded-2xl border border-[var(--margly-border)] bg-white p-7">
          {createdCode ? (
            <div className="space-y-4 py-6 text-center">
              <CheckCircle2 className="mx-auto h-12 w-12 text-[var(--margly-emerald)]" strokeWidth={1.75} />
              <h2 className="text-xl font-semibold">SOS alert sent to nearby verified garages</h2>
              <p className="text-sm text-[var(--margly-text-secondary)]">
                Ticket <strong className="text-[var(--margly-royal-blue)]">{createdCode}</strong> created for {truckNo} ({issue}). Wave 1 alerts active within 15 km.
              </p>
              <div className="flex flex-wrap justify-center gap-3 pt-2">
                <Link href="/track/track-7b19e4" className="rounded-lg bg-[var(--margly-royal-blue)] px-5 py-2.5 text-sm font-medium text-white">
                  Open live tracker
                </Link>
                <Link href="/admin/live-map" className="rounded-lg border border-[var(--margly-border)] px-5 py-2.5 text-sm font-medium">
                  View on Admin war room
                </Link>
              </div>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="space-y-5">
              <div>
                <p className="text-xs font-medium text-[var(--margly-text-secondary)]">What happened?</p>
                <div className="mt-2 flex flex-wrap gap-2">
                  {ISSUES.map((item) => (
                    <button
                      key={item}
                      type="button"
                      onClick={() => setIssue(item)}
                      className={`rounded-lg px-3 py-2 text-xs font-medium transition-colors ${
                        issue === item
                          ? "bg-[var(--margly-highway-orange)] text-white"
                          : "border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] text-[var(--margly-text-primary)]"
                      }`}
                    >
                      {item}
                    </button>
                  ))}
                </div>
              </div>

              <div className="grid gap-4 sm:grid-cols-2">
                <label className="text-xs font-medium text-[var(--margly-text-secondary)]">
                  Truck number
                  <input value={truckNo} onChange={(e) => setTruckNo(e.target.value)} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm text-slate-900" />
                </label>
                <label className="text-xs font-medium text-[var(--margly-text-secondary)]">
                  Truck type
                  <select value={truckType} onChange={(e) => setTruckType(e.target.value)} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm text-slate-900">
                    <option>Mini / Pickup</option>
                    <option>6-Wheeler</option>
                    <option>10-Wheeler</option>
                    <option>12-Wheeler</option>
                    <option>14-Wheeler</option>
                    <option>Trailer / Container</option>
                  </select>
                </label>
              </div>

              <label className="block text-xs font-medium text-[var(--margly-text-secondary)]">
                Landmark / KM stone / Dhaba
                <div className="mt-1 flex items-center gap-2 rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3">
                  <MapPin className="h-4 w-4 text-[var(--margly-highway-orange)]" strokeWidth={1.6} />
                  <input value={landmark} onChange={(e) => setLandmark(e.target.value)} className="w-full bg-transparent py-2.5 text-sm text-slate-900 outline-none" />
                </div>
              </label>

              <div className="grid gap-4 sm:grid-cols-2">
                <label className="text-xs font-medium text-[var(--margly-text-secondary)]">
                  Highway direction (side)
                  <select value={direction} onChange={(e) => setDirection(e.target.value)} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm text-slate-900">
                    <option>Delhi to Jaipur</option>
                    <option>Jaipur to Delhi</option>
                    <option>Service road / Dhaba</option>
                  </select>
                </label>
                <label className="text-xs font-medium text-[var(--margly-text-secondary)]">
                  Driver mobile number
                  <input type="tel" value={phone} onChange={(e) => setPhone(e.target.value)} className="mt-1 w-full rounded-lg border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] px-3 py-2.5 text-sm tabular-nums text-slate-900" />
                </label>
              </div>

              <div className="flex items-center justify-between rounded-xl bg-[var(--margly-pearl-canvas)] p-4 text-sm">
                <div>
                  <p className="font-medium">Emergency / night SOS priority</p>
                  <p className="text-xs text-[var(--margly-text-muted)]">Base inspection ₹300 + ₹299 emergency surge (₹0 for fleet plans)</p>
                </div>
                <button
                  type="button"
                  onClick={() => setIsEmergency((v) => !v)}
                  className={`rounded-full px-3.5 py-1 text-xs font-medium ${isEmergency ? "bg-[var(--margly-highway-orange)] text-white" : "bg-slate-200 text-slate-700"}`}
                >
                  {isEmergency ? "Enabled" : "Standard"}
                </button>
              </div>

              <div className="flex items-center justify-between border-t border-[var(--margly-border)] pt-4 text-sm font-semibold">
                <span>Estimated upfront charge</span>
                <span className="tabular-nums text-[var(--margly-royal-blue)]">₹{isEmergency ? 599 : 300}</span>
              </div>

              <button
                type="submit"
                className="w-full rounded-lg bg-[var(--margly-highway-orange)] py-3 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
              >
                Find nearest verified mechanic
              </button>
            </form>
          )}
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
