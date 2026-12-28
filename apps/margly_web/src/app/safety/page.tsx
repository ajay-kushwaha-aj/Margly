import Link from "next/link";
import {
  EyeOff,
  KeyRound,
  Lock,
  MapPin,
  PhoneCall,
  ShieldAlert,
  ShieldCheck,
} from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

const PILLARS = [
  {
    icon: ShieldCheck,
    title: "Verified workshop KYC",
    desc: "Every partner uploads shop proof, live selfie, and masked Aadhaar (XXXX-XXXX-1234 only) into private encrypted storage reviewed by KYC officers.",
  },
  {
    icon: KeyRound,
    title: "Dual OTP protection",
    desc: "CSPRNG 4-digit Start OTP prevents remote false arrivals and End OTP guarantees repair completion. Brute-force attempts lock after 5 tries for 30 minutes.",
  },
  {
    icon: EyeOff,
    title: "Post-job call masking",
    desc: "Raw mechanic phone numbers are visible only while a job is actively assigned and are hidden on public tracking links after completion or cancellation.",
  },
  {
    icon: ShieldAlert,
    title: "Fake GPS & spam shield",
    desc: "Partner location checks detect mock GPS spoofing, while drivers cancelling more than 3 times in 24 hours enter an automatic cooldown.",
  },
  {
    icon: MapPin,
    title: "Opposite-lane awareness",
    desc: "Carriageway direction is captured alongside GPS coordinates so mechanics approach on the right side without costly highway U-turn delays.",
  },
  {
    icon: Lock,
    title: "DPDP Act 2023 & deletion",
    desc: "Users grant explicit bilingual consent at sign-up and can anonymize/delete personal data directly inside App Settings at any time.",
  },
];

export default function SafetyPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader dark />

      <main className="flex-1">
        <section className="bg-[var(--margly-midnight-slate)] py-16 text-white">
          <div className="mx-auto max-w-6xl px-6">
            <h1 className="max-w-2xl text-3xl font-semibold tracking-tight md:text-5xl">
              Safety built for Indian highways
            </h1>
            <p className="mt-4 max-w-xl text-base leading-relaxed text-slate-300">
              Verified identities, cryptographic OTP handshakes, masked phone numbers, and anti-scam protections for drivers stranded at night and honest mechanics responding to calls.
            </p>
          </div>
        </section>

        <section className="mx-auto max-w-6xl space-y-10 px-6 py-16">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {PILLARS.map((p) => (
              <div
                key={p.title}
                className="rounded-2xl border border-[var(--margly-border)] bg-white p-6"
              >
                <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[var(--margly-pearl-canvas)] text-[var(--margly-royal-blue)]">
                  <p.icon className="h-5 w-5" strokeWidth={1.75} />
                </div>
                <h2 className="mt-4 text-base font-semibold text-[var(--margly-midnight-slate)]">
                  {p.title}
                </h2>
                <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
                  {p.desc}
                </p>
              </div>
            ))}
          </div>

          <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-red-200 bg-red-50 p-6 md:p-8">
            <div className="max-w-xl">
              <h2 className="text-lg font-semibold text-[var(--margly-danger)]">
                Stranded in an unsafe highway spot?
              </h2>
              <p className="mt-1 text-sm text-red-900/80">
                Dial the national highway emergency helpline 1033 immediately or share your live Margly tracking link with your fleet manager.
              </p>
            </div>
            <div className="flex flex-wrap gap-3">
              <a
                href="tel:1033"
                className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-danger)] px-5 py-2.5 text-sm font-medium text-white"
              >
                <PhoneCall className="h-4 w-4" strokeWidth={1.75} />
                Call 1033
              </a>
              <Link
                href="/dpdp"
                className="rounded-lg border border-red-200 bg-white px-5 py-2.5 text-sm font-medium text-[var(--margly-danger)]"
              >
                Read DPDP notice
              </Link>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
