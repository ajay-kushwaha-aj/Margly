import Link from "next/link";
import { ArrowRight, MapPin, ShieldCheck, Wrench } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

export default function HindiLandingPage() {
  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />
      <main className="mx-auto w-full max-w-6xl flex-1 space-y-12 px-6 py-16">
        <div className="grid items-center gap-10 lg:grid-cols-12">
          <div className="lg:col-span-7">
            <h1 className="text-4xl font-semibold leading-tight tracking-tight text-[var(--margly-midnight-slate)] md:text-5xl">
              हर मार्ग का भरोसेमंद ट्रक मैकेनिक
            </h1>
            <p className="mt-4 max-w-xl text-base leading-relaxed text-[var(--margly-text-secondary)]">
              नेशनल हाइवे पर ट्रक ख़राब होते ही लाइव GPS लोकेशन भेजें। नज़दीकी वेरिफ़ाइड मैकेनिक तुरंत कॉल, लाइव ETA, OTP और पारदर्शी कोट के साथ पहुँचते हैं।
            </p>
            <div className="mt-8 flex flex-wrap gap-3">
              <Link href="/sos" className="inline-flex items-center gap-2 rounded-lg bg-[var(--margly-highway-orange)] px-5 py-3 text-sm font-medium text-white">
                तुरंत मैकेनिक बुलाएँ <ArrowRight className="h-4 w-4" strokeWidth={1.75} />
              </Link>
              <Link href="/mechanics" className="rounded-lg border border-[var(--margly-border)] bg-white px-5 py-3 text-sm font-medium text-[var(--margly-royal-blue)]">
                मैकेनिक पार्टनर बनें
              </Link>
              <Link href="/" className="px-3 py-3 text-sm font-medium text-[var(--margly-text-muted)] hover:text-[var(--margly-royal-blue)]">
                English
              </Link>
            </div>
          </div>
          <div className="grid gap-4 lg:col-span-5">
            {[
              { icon: MapPin, title: "ऑटो GPS + हाइवे दिशा", desc: "KM पत्थर और किस साइड ट्रक खड़ा है — सही लोकेशन सीधे मैकेनिक के पास।" },
              { icon: Wrench, title: "वेरिफ़ाइड मैकेनिक नेटवर्क", desc: "आधार व गैराज फ़ोटो KYC के बाद ही मैकेनिक को SOS अलर्ट मिलता है।" },
              { icon: ShieldCheck, title: "0% पार्ट्स कमीशन व OTP", desc: "Start/End OTP से भरोसेमंद रिपेयर और पारदर्शी GST बिलिंग।" },
            ].map((item) => (
              <div key={item.title} className="flex gap-3 rounded-xl border border-[var(--margly-border)] bg-white p-4">
                <item.icon className="mt-0.5 h-5 w-5 shrink-0 text-[var(--margly-royal-blue)]" strokeWidth={1.6} />
                <div>
                  <h2 className="text-sm font-semibold">{item.title}</h2>
                  <p className="mt-1 text-xs leading-relaxed text-[var(--margly-text-secondary)]">{item.desc}</p>
                </div>
              </div>
            ))}
          </div>
        </div>
      </main>
      <SiteFooter />
    </div>
  );
}
