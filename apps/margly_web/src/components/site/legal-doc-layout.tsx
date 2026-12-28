import Link from "next/link";
import { ShieldCheck } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

export interface LegalSection {
  id: string;
  heading: string;
  paragraphs: string[];
  bullets?: string[];
}

export function LegalDocLayout({
  title,
  subtitle,
  effectiveDate,
  sections,
  activeHref,
}: {
  title: string;
  subtitle: string;
  effectiveDate: string;
  sections: LegalSection[];
  activeHref: string;
}) {
  const nav = [
    { href: "/privacy", label: "Privacy policy" },
    { href: "/terms", label: "Terms of service" },
    { href: "/refund", label: "Refund & cancellation" },
    { href: "/dpdp", label: "DPDP Act 2023 notice" },
    { href: "/contact", label: "Grievance officer" },
  ];

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-6xl flex-1 px-6 py-10">
        <div className="grid gap-8 lg:grid-cols-12">
          <aside className="space-y-6 lg:col-span-3">
            <div className="rounded-xl border border-[var(--margly-border)] bg-white p-4">
              <p className="px-2 pb-2 text-xs font-medium text-[var(--margly-text-muted)]">
                Legal documents
              </p>
              <nav className="flex flex-col gap-1 text-sm">
                {nav.map((item) => (
                  <Link
                    key={item.href}
                    href={item.href}
                    className={`rounded-lg px-3 py-2 transition-colors ${
                      activeHref === item.href
                        ? "bg-[var(--margly-royal-blue)] font-medium text-white"
                        : "text-[var(--margly-text-secondary)] hover:bg-[var(--margly-pearl-canvas)] hover:text-[var(--margly-royal-blue)]"
                    }`}
                  >
                    {item.label}
                  </Link>
                ))}
              </nav>
            </div>

            <div className="rounded-xl border border-[var(--margly-border)] bg-white p-4 text-xs leading-relaxed text-[var(--margly-text-secondary)]">
              <p className="mb-1.5 text-sm font-medium text-[var(--margly-midnight-slate)]">
                On this page
              </p>
              <ul className="space-y-1.5">
                {sections.map((s) => (
                  <li key={s.id}>
                    <a
                      href={`#${s.id}`}
                      className="transition-colors hover:text-[var(--margly-royal-blue)]"
                    >
                      {s.heading}
                    </a>
                  </li>
                ))}
              </ul>
            </div>
          </aside>

          <article className="rounded-2xl border border-[var(--margly-border)] bg-white p-8 md:p-10 lg:col-span-9">
            <div className="border-b border-[var(--margly-border)] pb-6">
              <div className="inline-flex items-center gap-2 rounded-lg bg-emerald-50 px-3 py-1 text-xs font-medium text-[var(--margly-emerald-ink)]">
                <ShieldCheck className="h-3.5 w-3.5" strokeWidth={1.75} />
                Draft dated {effectiveDate}
              </div>
              <h1 className="mt-4 text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)]">
                {title}
              </h1>
              <p className="mt-2 max-w-2xl text-sm leading-relaxed text-[var(--margly-text-secondary)]">
                {subtitle}
              </p>
            </div>

            <div className="mt-8 space-y-8 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
              {sections.map((section) => (
                <section key={section.id} id={section.id} className="scroll-mt-24 space-y-3">
                  <h2 className="text-lg font-semibold text-[var(--margly-midnight-slate)]">
                    {section.heading}
                  </h2>
                  {section.paragraphs.map((p, idx) => (
                    <p key={idx}>{p}</p>
                  ))}
                  {section.bullets && (
                    <ul className="list-disc space-y-1.5 pl-5">
                      {section.bullets.map((b, idx) => (
                        <li key={idx}>{b}</li>
                      ))}
                    </ul>
                  )}
                </section>
              ))}
            </div>

            <div className="mt-10 rounded-xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-5 text-xs leading-relaxed text-[var(--margly-text-secondary)]">
              <p className="font-medium text-[var(--margly-midnight-slate)]">
                Need help or want to exercise your data rights?
              </p>
              <p className="mt-1">
                Email{" "}
                <a
                  href="mailto:support@margly.in"
                  className="font-medium text-[var(--margly-royal-blue)] underline"
                >
                  support@margly.in
                </a>{" "}
                or visit{" "}
                <Link
                  href="/contact"
                  className="font-medium text-[var(--margly-royal-blue)] underline"
                >
                  Contact & grievance desk
                </Link>
                . This draft is ready for final legal entity verification before
                production launch.
              </p>
            </div>
          </article>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
