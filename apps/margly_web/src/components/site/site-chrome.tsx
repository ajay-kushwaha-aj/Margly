"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState } from "react";
import { CheckCircle2, Menu, PhoneCall, X } from "lucide-react";

const NAV_LINKS = [
  { href: "/how-it-works", label: "How it works" },
  { href: "/pricing", label: "Pricing" },
  { href: "/mechanics", label: "Mechanics" },
  { href: "/track", label: "Track job" },
  { href: "/fleet", label: "Fleet portal" },
  { href: "/safety", label: "Safety" },
];

export function SiteHeader() {
  const pathname = usePathname();
  const [menuOpen, setMenuOpen] = useState(false);

  return (
    <header className="sticky top-0 z-30 border-b border-[var(--margly-border)] bg-white/95 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-6">
        <Link href="/" className="flex shrink-0 items-center gap-2">
          <img src="/brand/margly_emblem.png" alt="Margly" className="h-8 w-auto" />
          <span className="text-lg font-semibold tracking-tight text-[var(--margly-royal-blue)]">
            Margly
          </span>
        </Link>

        <nav className="hidden items-center gap-5 text-sm md:flex">
          {NAV_LINKS.map((item) => {
            const active = pathname === item.href || (item.href !== "/" && pathname.startsWith(item.href));
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`transition-colors ${
                  active
                    ? "font-semibold text-[var(--margly-royal-blue)]"
                    : "text-[var(--margly-text-secondary)] hover:text-[var(--margly-royal-blue)]"
                }`}
              >
                {item.label}
              </Link>
            );
          })}
        </nav>

        <div className="hidden items-center gap-3 md:flex">
          <Link
            href="/admin/dashboard"
            className="text-sm font-medium text-[var(--margly-text-secondary)] transition-colors hover:text-[var(--margly-royal-blue)]"
          >
            Admin ops
          </Link>
          <Link
            href="/sos"
            className="rounded-lg bg-[var(--margly-highway-orange)] px-4 py-2 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
          >
            Request SOS
          </Link>
        </div>

        <button
          type="button"
          onClick={() => setMenuOpen((v) => !v)}
          className="flex h-9 w-9 items-center justify-center rounded-lg border border-[var(--margly-border)] text-[var(--margly-royal-blue)] md:hidden"
          aria-label="Toggle navigation menu"
        >
          {menuOpen ? <X className="h-4 w-4" strokeWidth={1.75} /> : <Menu className="h-4 w-4" strokeWidth={1.75} />}
        </button>
      </div>

      {menuOpen && (
        <div className="border-t border-[var(--margly-border)] bg-white px-6 py-4 md:hidden">
          <div className="flex flex-col gap-3 text-sm">
            {NAV_LINKS.map((item) => (
              <Link
                key={item.href}
                href={item.href}
                onClick={() => setMenuOpen(false)}
                className={`py-1 ${
                  pathname === item.href
                    ? "font-semibold text-[var(--margly-royal-blue)]"
                    : "text-[var(--margly-text-secondary)]"
                }`}
              >
                {item.label}
              </Link>
            ))}
            <div className="mt-2 flex flex-col gap-2 border-t border-[var(--margly-border)] pt-3">
              <Link
                href="/admin/dashboard"
                onClick={() => setMenuOpen(false)}
                className="rounded-lg border border-[var(--margly-border)] px-4 py-2 text-center font-medium text-[var(--margly-royal-blue)]"
              >
                Admin ops
              </Link>
              <Link
                href="/sos"
                onClick={() => setMenuOpen(false)}
                className="rounded-lg bg-[var(--margly-highway-orange)] px-4 py-2 text-center font-medium text-white"
              >
                Request SOS
              </Link>
            </div>
          </div>
        </div>
      )}
    </header>
  );
}

export function SiteFooter() {
  return (
    <footer className="border-t border-[var(--margly-border)] bg-white py-10">
      <div className="mx-auto flex max-w-6xl flex-col gap-6 px-6 text-sm text-[var(--margly-text-muted)]">
        <div className="flex flex-col items-start justify-between gap-4 md:flex-row md:items-center">
          <div className="flex items-center gap-2">
            <CheckCircle2 className="h-4 w-4 text-[var(--margly-emerald)]" strokeWidth={1.75} />
            <span>Margly Logistics Tech — हर मार्ग का भरोसेमंद मैकेनिक</span>
          </div>
          <a href="tel:1033" className="inline-flex items-center gap-1.5 font-medium text-[var(--margly-danger)]">
            <PhoneCall className="h-3.5 w-3.5" strokeWidth={1.75} />
            NHAI helpline 1033
          </a>
        </div>
        <div className="flex flex-wrap items-center gap-x-6 gap-y-2 border-t border-[var(--margly-border)] pt-5 text-xs">
          <Link href="/how-it-works" className="hover:text-[var(--margly-royal-blue)]">How it works</Link>
          <Link href="/pricing" className="hover:text-[var(--margly-royal-blue)]">Pricing</Link>
          <Link href="/mechanics" className="hover:text-[var(--margly-royal-blue)]">Join as mechanic</Link>
          <Link href="/track" className="hover:text-[var(--margly-royal-blue)]">Track job</Link>
          <Link href="/fleet" className="hover:text-[var(--margly-royal-blue)]">Fleet portal</Link>
          <Link href="/admin/dashboard" className="hover:text-[var(--margly-royal-blue)]">Admin ops</Link>
          <Link href="/safety" className="hover:text-[var(--margly-royal-blue)]">Safety</Link>
          <Link href="/privacy" className="hover:text-[var(--margly-royal-blue)]">Privacy</Link>
          <Link href="/terms" className="hover:text-[var(--margly-royal-blue)]">Terms</Link>
          <Link href="/refund" className="hover:text-[var(--margly-royal-blue)]">Refund policy</Link>
        </div>
      </div>
    </footer>
  );
}
