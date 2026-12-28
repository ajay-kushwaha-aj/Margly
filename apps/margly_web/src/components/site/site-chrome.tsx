"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState } from "react";
import { Globe, Mail, Menu, PhoneCall, ShieldCheck, X } from "lucide-react";
import { MarglyBackBar } from "@/components/site/nav-history";

const NAV_LINKS = [
  { href: "/how-it-works", label: "How it works" },
  { href: "/pricing", label: "Pricing" },
  { href: "/mechanics", label: "Mechanics" },
  { href: "/track", label: "Track job" },
  { href: "/fleet", label: "Fleet portal" },
  { href: "/safety", label: "Safety" },
];

const FOOTER_COLUMNS = [
  {
    heading: "Product",
    links: [
      { href: "/how-it-works", label: "How it works" },
      { href: "/sos", label: "Request SOS" },
      { href: "/track", label: "Track live job" },
      { href: "/pricing", label: "Pricing calculator" },
      { href: "/hi", label: "हिंदी में देखें" },
    ],
  },
  {
    heading: "Partners & business",
    links: [
      { href: "/mechanics", label: "Join as mechanic" },
      { href: "/fleet", label: "Fleet owner portal" },
      { href: "/admin/dashboard", label: "Admin ops console" },
      { href: "/login", label: "Sign in" },
    ],
  },
  {
    heading: "Support & company",
    links: [
      { href: "/safety", label: "Highway safety" },
      { href: "/faq", label: "FAQs" },
      { href: "/contact", label: "Contact & grievance" },
      { href: "/about", label: "About Margly" },
    ],
  },
  {
    heading: "Legal & privacy",
    links: [
      { href: "/privacy", label: "Privacy policy" },
      { href: "/terms", label: "Terms of service" },
      { href: "/refund", label: "Refund & cancellation" },
      { href: "/dpdp", label: "DPDP Act 2023 notice" },
    ],
  },
];

export function SiteHeader({ dark = true }: { dark?: boolean }) {
  const pathname = usePathname();
  const [menuOpen, setMenuOpen] = useState(false);

  // Explicit hex colors (Tailwind v3 ignores opacity modifiers on arbitrary CSS var classes)
  const shellClass = dark
    ? "sticky top-0 z-40 border-b border-white/15 bg-[#0A193A] shadow-md"
    : "sticky top-0 z-40 border-b border-[#E2E8F0] bg-white shadow-sm";

  return (
    <>
      <header className={shellClass}>
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-6">
        <Link
          href="/"
          className="flex shrink-0 items-center gap-2 focus-visible:outline-white"
          aria-label="Margly Home"
        >
          {dark ? (
            <img
              src="/brand/margly_logo_horizontal_white.png"
              alt="Margly"
              className="h-7 w-auto object-contain sm:h-8"
            />
          ) : (
            <span className="flex items-center gap-2">
              <img
                src="/brand/margly_emblem.png"
                alt=""
                className="h-7 w-auto object-contain"
              />
              <img
                src="/brand/margly_wordmark.png"
                alt="Margly"
                className="h-5 w-auto object-contain"
              />
            </span>
          )}
        </Link>

        <nav className="hidden items-center gap-1 text-sm lg:flex" aria-label="Main navigation">
          {NAV_LINKS.map((item) => {
            const active =
              pathname === item.href ||
              (item.href !== "/" && pathname.startsWith(item.href));
            return (
              <Link
                key={item.href}
                href={item.href}
                aria-current={active ? "page" : undefined}
                className={`rounded-lg px-3 py-1.5 transition-colors ${
                  dark
                    ? active
                      ? "bg-white/15 font-semibold text-white"
                      : "text-slate-200 hover:bg-white/10 hover:text-white"
                    : active
                      ? "bg-[#EEF2FF] font-semibold text-[#0A2463]"
                      : "text-[#475569] hover:bg-[#F1F5F9] hover:text-[#0A2463]"
                }`}
              >
                {item.label}
              </Link>
            );
          })}
        </nav>

        <div className="hidden items-center gap-3 lg:flex">
          <Link
            href={pathname === "/hi" ? "/" : "/hi"}
            className={`inline-flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-sm transition-colors ${
              dark
                ? pathname === "/hi"
                  ? "bg-white/15 font-semibold text-white"
                  : "text-slate-200 hover:bg-white/10 hover:text-white"
                : pathname === "/hi"
                  ? "bg-[#EEF2FF] font-semibold text-[#0A2463]"
                  : "text-[#475569] hover:bg-[#F1F5F9] hover:text-[#0A2463]"
            }`}
          >
            <Globe className="h-4 w-4" strokeWidth={1.6} />
            {pathname === "/hi" ? "English" : "हिंदी"}
          </Link>
          <Link
            href="/login"
            className={`rounded-lg px-2.5 py-1.5 text-sm font-medium transition-colors ${
              dark
                ? "text-slate-100 hover:bg-white/10 hover:text-white"
                : "text-[#475569] hover:bg-[#F1F5F9] hover:text-[#0A2463]"
            }`}
          >
            Sign in
          </Link>
          <Link
            href="/sos"
            className="rounded-lg bg-[#FF5722] px-4 py-2 text-sm font-semibold text-white shadow-sm transition-colors hover:bg-[#E64A19]"
          >
            Request SOS
          </Link>
        </div>

        <button
          type="button"
          onClick={() => setMenuOpen((v) => !v)}
          className={`flex h-9 w-9 items-center justify-center rounded-lg border lg:hidden ${
            dark
              ? "border-white/25 text-white"
              : "border-[#CBD5E1] text-[#0A2463]"
          }`}
          aria-label="Toggle navigation menu"
          aria-expanded={menuOpen}
        >
          {menuOpen ? (
            <X className="h-4 w-4" strokeWidth={1.75} />
          ) : (
            <Menu className="h-4 w-4" strokeWidth={1.75} />
          )}
        </button>
      </div>

      {menuOpen && (
        <div
          className={`border-t px-6 py-4 lg:hidden ${
            dark
              ? "border-white/10 bg-[#0A193A] text-slate-200"
              : "border-[#E2E8F0] bg-white text-[#475569]"
          }`}
        >
          <div className="flex flex-col gap-1.5 text-sm">
            {NAV_LINKS.map((item) => {
              const active =
                pathname === item.href ||
                (item.href !== "/" && pathname.startsWith(item.href));
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={() => setMenuOpen(false)}
                  aria-current={active ? "page" : undefined}
                  className={`rounded-lg px-3 py-2 ${
                    active
                      ? dark
                        ? "bg-white/15 font-semibold text-white"
                        : "bg-[#EEF2FF] font-semibold text-[#0A2463]"
                      : dark
                        ? "hover:bg-white/10"
                        : "hover:bg-[#F1F5F9]"
                  }`}
                >
                  {item.label}
                </Link>
              );
            })}
            <div className="mt-2 flex flex-col gap-2 border-t border-white/10 pt-3">
              <div className="grid grid-cols-2 gap-2">
                <Link
                  href="/hi"
                  onClick={() => setMenuOpen(false)}
                  className={`rounded-lg border px-4 py-2 text-center font-medium ${
                    dark
                      ? "border-white/25 text-white"
                      : "border-[#CBD5E1] text-[#0A2463]"
                  }`}
                >
                  हिंदी
                </Link>
                <Link
                  href="/login"
                  onClick={() => setMenuOpen(false)}
                  className={`rounded-lg border px-4 py-2 text-center font-medium ${
                    dark
                      ? "border-white/25 text-white"
                      : "border-[#CBD5E1] text-[#0A2463]"
                  }`}
                >
                  Sign in
                </Link>
              </div>
              <Link
                href="/sos"
                onClick={() => setMenuOpen(false)}
                className="rounded-lg bg-[#FF5722] px-4 py-2.5 text-center font-semibold text-white"
              >
                Request SOS
              </Link>
            </div>
          </div>
        </div>
      )}
    </header>
    <MarglyBackBar />
    </>
  );
}

export function SiteFooter() {
  return (
    <footer className="border-t border-white/10 bg-[#0A193A] text-slate-300">
      <div className="mx-auto max-w-6xl px-6 py-14">
        <div className="grid gap-10 lg:grid-cols-12">
          <div className="space-y-5 lg:col-span-4">
            <Link href="/" className="inline-flex items-center">
              <img
                src="/brand/margly_logo_horizontal_white.png"
                alt="Margly"
                className="h-8 w-auto object-contain"
              />
            </Link>
            <p className="max-w-xs text-sm leading-relaxed text-slate-300">
              हर मार्ग का भरोसेमंद मैकेनिक — On-demand, KYC-verified commercial
              vehicle mechanics across India&apos;s national highway corridors.
            </p>
            <div className="flex flex-col gap-2 text-sm">
              <a
                href="tel:1033"
                className="inline-flex w-fit items-center gap-2 rounded-lg border border-red-400/35 bg-red-500/15 px-3 py-1.5 font-medium text-red-100 transition-colors hover:bg-red-500/25"
              >
                <PhoneCall className="h-4 w-4" strokeWidth={1.6} />
                NHAI highway helpline 1033
              </a>
              <a
                href="mailto:support@margly.in"
                className="inline-flex w-fit items-center gap-2 text-slate-200 transition-colors hover:text-white"
              >
                <Mail className="h-4 w-4" strokeWidth={1.6} />
                support@margly.in
              </a>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-8 sm:grid-cols-4 lg:col-span-8">
            {FOOTER_COLUMNS.map((col) => (
              <div key={col.heading} className="space-y-3">
                <h2 className="text-sm font-semibold text-white">
                  {col.heading}
                </h2>
                <ul className="space-y-2.5 text-sm">
                  {col.links.map((link) => (
                    <li key={link.href}>
                      <Link
                        href={link.href}
                        className="text-slate-300 transition-colors hover:text-white"
                      >
                        {link.label}
                      </Link>
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
        </div>

        <div className="mt-12 flex flex-col items-start justify-between gap-4 border-t border-white/10 pt-6 text-xs text-slate-300 md:flex-row md:items-center">
          <div className="flex items-center gap-2">
            <ShieldCheck
              className="h-4 w-4 text-[#10B981]"
              strokeWidth={1.6}
            />
            <span>
              DPDP Act 2023 aligned · Masked Aadhaar KYC · GST-ready billing
            </span>
          </div>
          <p>© {new Date().getFullYear()} Margly Logistics Tech. Built for Indian highways.</p>
        </div>
      </div>
    </footer>
  );
}
