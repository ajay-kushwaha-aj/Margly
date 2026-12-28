import Link from "next/link";
import { ArrowRight, KeyRound, PhoneCall, ShieldCheck, Wrench } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

const ISSUES_HI = [
  { img: "/issues/issue_tyre.png", title: "टायर / पंचर" },
  { img: "/issues/issue_engine.png", title: "इंजन / धुआँ" },
  { img: "/issues/issue_air_brake.png", title: "एयर ब्रेक जाम" },
  { img: "/issues/issue_battery.png", title: "बैटरी डाउन" },
  { img: "/issues/issue_clutch.png", title: "क्लच / गियरबॉक्स" },
  { img: "/issues/issue_electrical.png", title: "इलेक्ट्रिकल फ़ॉल्ट" },
  { img: "/issues/issue_fuel.png", title: "डीज़ल ख़त्म" },
  { img: "/issues/issue_towing.png", title: "टोइंग सेवा" },
];

export default function HindiLandingPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader dark />

      <main className="flex-1">
        <section className="relative overflow-hidden bg-[var(--margly-midnight-slate)] py-20 text-white">
          <div
            className="absolute inset-0"
            style={{
              background:
                "radial-gradient(circle at 80% 45%, rgba(255, 87, 34, 0.22) 0%, rgba(10, 36, 99, 0.6) 44%, rgba(11, 21, 43, 1) 80%)",
            }}
            aria-hidden="true"
          />
          <div className="relative mx-auto max-w-6xl px-6">
            <div className="max-w-2xl">
              <h1 className="text-4xl font-semibold leading-tight tracking-tight md:text-5xl">
                हाइवे पर ट्रक ख़राब? अब हर मार्ग पर भरोसेमंद मैकेनिक
              </h1>
              <p className="mt-4 text-base leading-relaxed text-slate-200 md:text-lg">
                लाइव लोकेशन, 4-डिजिट Start/End OTP सुरक्षा, पारदर्शी पार्ट्स-लेबर कोटेशन और A4 GST बिल के साथ तुरंत मैकेनिक बुलाएँ।
              </p>
              <div className="mt-8 flex flex-wrap gap-3">
                <Link
                  href="/sos"
                  className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-highway-orange)] px-6 py-3.5 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-highway-orange-hover)]"
                >
                  तुरंत SOS मैकेनिक बुलाएँ
                  <ArrowRight className="h-4 w-4" strokeWidth={1.75} />
                </Link>
                <Link
                  href="/mechanics"
                  className="rounded-lg border border-white/25 bg-white/10 px-6 py-3.5 text-sm font-medium text-white transition-colors hover:bg-white/20"
                >
                  मैकेनिक पार्टनर बनें
                </Link>
              </div>
              <div className="mt-10 flex flex-wrap gap-x-6 gap-y-2 border-t border-white/15 pt-6 text-sm text-slate-300">
                <span className="inline-flex items-center gap-1.5">
                  <ShieldCheck className="h-4 w-4 text-[var(--margly-emerald)]" /> वेरिफ़ाइड KYC मैकेनिक
                </span>
                <span className="inline-flex items-center gap-1.5">
                  <KeyRound className="h-4 w-4 text-[var(--margly-emerald)]" /> ड्यूल OTP सुरक्षा
                </span>
                <a href="tel:1033" className="inline-flex items-center gap-1.5 text-red-200 hover:text-white">
                  <PhoneCall className="h-4 w-4" /> NHAI हेल्पलाइन 1033
                </a>
              </div>
            </div>
          </div>
        </section>

        <section className="mx-auto max-w-6xl px-6 py-16">
          <h2 className="text-2xl font-semibold tracking-tight text-[var(--margly-midnight-slate)]">
            हर तरह की ट्रक ख़राबी के लिए
          </h2>
          <div className="mt-8 grid grid-cols-2 gap-4 sm:grid-cols-4">
            {ISSUES_HI.map((item) => (
              <Link
                key={item.title}
                href="/sos"
                className="flex flex-col items-center rounded-2xl border border-[var(--margly-border)] bg-white p-5 text-center transition-colors hover:border-[var(--margly-royal-blue)]"
              >
                <img src={item.img} alt={item.title} className="h-16 w-16 object-contain" />
                <p className="mt-3 text-sm font-semibold text-[var(--margly-midnight-slate)]">
                  {item.title}
                </p>
              </Link>
            ))}
          </div>
        </section>

        <section className="border-t border-[var(--margly-border)] bg-white py-16">
          <div className="mx-auto grid max-w-6xl gap-6 px-6 md:grid-cols-3">
            {[
              { icon: Wrench, title: "स्पेयर पार्ट्स पर 0% कमीशन", desc: "कमीशन केवल लेबर और इंस्पेक्शन चार्ज पर लगता है — फ्री 10%, Pro 5%।" },
              { icon: ShieldCheck, title: "मास्क्ड आधार और DPDP सुरक्षा", desc: "कभी भी पूरा 12-डिजिट आधार नंबर प्लेन-टेक्स्ट में स्टोर नहीं होता।" },
              { icon: KeyRound, title: "पक्का A4 GST बिल", desc: "हर पूरे काम का PDF बिल पेमेंट माध्यम (UPI / Cash / Razorpay) के साथ मिलता है।" },
            ].map((card) => (
              <div key={card.title} className="rounded-2xl border border-[var(--margly-border)] bg-[var(--margly-pearl-canvas)] p-6">
                <card.icon className="h-5 w-5 text-[var(--margly-royal-blue)]" strokeWidth={1.75} />
                <h3 className="mt-4 text-base font-semibold text-[var(--margly-midnight-slate)]">
                  {card.title}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
                  {card.desc}
                </p>
              </div>
            ))}
          </div>
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
