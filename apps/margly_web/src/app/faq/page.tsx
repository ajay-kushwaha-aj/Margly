"use client";

import Link from "next/link";
import { useState } from "react";
import { ChevronDown, Search } from "lucide-react";
import { SiteFooter, SiteHeader } from "@/components/site/site-chrome";

type Category = "All" | "Drivers" | "Mechanics" | "Pricing & GST" | "Safety & DPDP";

const CATEGORIES: Category[] = ["All", "Drivers", "Mechanics", "Pricing & GST", "Safety & DPDP"];

const FAQS: { category: Exclude<Category, "All">; q: string; a: string; qHi: string; aHi: string }[] = [
  {
    category: "Drivers",
    q: "How fast does a mechanic get notified after SOS?",
    a: "Wave 1 immediately alerts verified mechanics within 15 km. If nobody accepts in 90 seconds, alerts expand to 35 km and then 60 km automatically.",
    qHi: "SOS भेजने के कितनी देर बाद मैकेनिक को अलर्ट जाता है?",
    aHi: "Wave 1 तुरंत 15 km के अंदर वेरिफ़ाइड मैकेनिकों को अलर्ट भेजता है। 90 सेकंड में कोई स्वीकार न करे तो दायरा 35 km और फिर 60 km हो जाता है।",
  },
  {
    category: "Drivers",
    q: "Can I cancel a request after a mechanic accepts?",
    a: "Yes, before arrival you can cancel with a reason and the partner gets an instant cancellation alert. Repeated abuse (>3 cancels in 24h) triggers a cooldown.",
    qHi: "क्या मैकेनिक के स्वीकार करने के बाद रिक्वेस्ट रद्द की जा सकती है?",
    aHi: "हाँ, पहुँचने से पहले कारण चुनकर रद्द किया जा सकता है। 24 घंटे में 3 से ज़्यादा बार रद्द करने पर कूलडाउन लागू हो सकता है।",
  },
  {
    category: "Mechanics",
    q: "How much commission does Margly charge on spare parts?",
    a: "0%. Commission applies strictly to labour and base inspection fees (10% free plan, 5% Mechanic Pro).",
    qHi: "स्पेयर पार्ट्स पर Margly कितना कमीशन लेता है?",
    aHi: "0%। कमीशन केवल लेबर और बेस इंस्पेक्शन चार्ज पर लगता है (फ्री प्लान 10%, Pro प्लान 5%)।",
  },
  {
    category: "Mechanics",
    q: "What happens if cash commission due exceeds ₹1,000?",
    a: "New incoming SOS alerts pause until the pending cash commission is settled via UPI inside the Partner Earnings tab.",
    qHi: "कैश कमीशन ड्यू ₹1,000 से अधिक होने पर क्या होता है?",
    aHi: "पेंडिंग कैश कमीशन UPI से जमा करने तक नए SOS अलर्ट अस्थायी रूप से रुक जाते हैं।",
  },
  {
    category: "Pricing & GST",
    q: "Do I get a proper A4 GST invoice?",
    a: "Yes. Completed jobs generate an itemized A4 GST PDF showing payment mode (UPI, Cash, or Razorpay), parts, labour, and tax breakdown.",
    qHi: "क्या पक्का A4 GST इनवॉइस मिलता है?",
    aHi: "हाँ। पूरा हुए हर काम का A4 GST PDF इनवॉइस पेमेंट मोड (UPI/Cash/Razorpay) और टैक्स विवरण के साथ डाउनलोड किया जा सकता है।",
  },
  {
    category: "Pricing & GST",
    q: "When does the ₹299 night / emergency surge apply?",
    a: "Between 22:00 and 06:00 IST or priority emergency requests. Fleet monthly plan holders (₹199/truck) pay ₹0 emergency surge.",
    qHi: "₹299 नाइट / इमरजेंसी चार्ज कब लागू होता है?",
    aHi: "रात 10 बजे से सुबह 6 बजे (IST) या प्राथमिकता वाले इमरजेंसी अनुरोध पर। सक्रिय फ़्लीट प्लान वालों के लिए यह ₹0 है।",
  },
  {
    category: "Safety & DPDP",
    q: "Is my full 12-digit Aadhaar stored in plain text?",
    a: "Never. Only the masked format (XXXX-XXXX-1234) is stored, and KYC photos live inside private encrypted storage buckets.",
    qHi: "क्या मेरा पूरा 12-डिजिट आधार नंबर स्टोर होता है?",
    aHi: "बिल्कुल नहीं। केवल मास्क्ड रूप (XXXX-XXXX-1234) स्टोर होता है और KYC फ़ोटो प्राइवेट एन्क्रिप्टेड बकेट में रहते हैं।",
  },
  {
    category: "Safety & DPDP",
    q: "How can I delete my account and personal data?",
    a: "Open App Settings → Data & Privacy → 'Delete my account & data'. Personal fields are anonymized immediately and local secure tokens are wiped.",
    qHi: "मैं अपना अकाउंट और डेटा कैसे हटा सकता हूँ?",
    aHi: "ऐप Settings → Data & Privacy → 'मेरा अकाउंट और डेटा हटाएँ' से तुरंत अनुरोध दर्ज किया जा सकता है।",
  },
];

export default function FaqPage() {
  const [query, setQuery] = useState("");
  const [category, setCategory] = useState<Category>("All");
  const [lang, setLang] = useState<"en" | "hi">("en");
  const [openIdx, setOpenIdx] = useState<number | null>(0);

  const filtered = FAQS.filter((item) => {
    const matchesCat = category === "All" || item.category === category;
    const text = `${item.q} ${item.a} ${item.qHi} ${item.aHi}`.toLowerCase();
    return matchesCat && (!query.trim() || text.includes(query.trim().toLowerCase()));
  });

  return (
    <div className="flex min-h-screen flex-col bg-[var(--margly-pearl-canvas)]">
      <SiteHeader />

      <main className="mx-auto w-full max-w-4xl flex-1 space-y-8 px-6 py-14">
        <div className="flex flex-wrap items-end justify-between gap-4">
          <div className="max-w-xl">
            <h1 className="text-3xl font-semibold tracking-tight text-[var(--margly-midnight-slate)] md:text-4xl">
              {lang === "hi" ? "सामान्य सवाल (FAQs)" : "Frequently asked questions"}
            </h1>
            <p className="mt-2 text-sm text-[var(--margly-text-secondary)]">
              {lang === "hi"
                ? "ड्राइवर, मैकेनिक, प्राइसिंग, GST और DPDP से जुड़े सभी मुख्य उत्तर।"
                : "Everything drivers, fleet owners, and workshop partners ask before hitting the highway."}
            </p>
          </div>
          <div className="inline-flex rounded-lg border border-[var(--margly-border)] bg-white p-1 text-xs font-medium">
            <button
              type="button"
              onClick={() => setLang("en")}
              className={`rounded-md px-3 py-1.5 transition-colors ${
                lang === "en" ? "bg-[var(--margly-royal-blue)] text-white" : "text-[var(--margly-text-secondary)]"
              }`}
            >
              English
            </button>
            <button
              type="button"
              onClick={() => setLang("hi")}
              className={`rounded-md px-3 py-1.5 transition-colors ${
                lang === "hi" ? "bg-[var(--margly-royal-blue)] text-white" : "text-[var(--margly-text-secondary)]"
              }`}
            >
              हिंदी
            </button>
          </div>
        </div>

        <div className="flex items-center gap-3 rounded-xl border border-[var(--margly-border)] bg-white px-4 py-3">
          <Search className="h-4 w-4 text-[var(--margly-text-muted)]" strokeWidth={1.75} />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={lang === "hi" ? "सवाल खोजें..." : "Search questions (e.g. OTP, GST, Aadhaar, commission)"}
            className="w-full bg-transparent text-sm outline-none"
          />
        </div>

        <div className="flex flex-wrap gap-2">
          {CATEGORIES.map((c) => (
            <button
              key={c}
              type="button"
              onClick={() => {
                setCategory(c);
                setOpenIdx(0);
              }}
              className={`rounded-lg border px-3.5 py-1.5 text-xs font-medium transition-colors ${
                category === c
                  ? "border-[var(--margly-royal-blue)] bg-[var(--margly-royal-blue)] text-white"
                  : "border-[var(--margly-border)] bg-white text-[var(--margly-text-secondary)] hover:border-[var(--margly-royal-blue)]"
              }`}
            >
              {c}
            </button>
          ))}
        </div>

        <div className="divide-y divide-[var(--margly-border)] overflow-hidden rounded-2xl border border-[var(--margly-border)] bg-white">
          {filtered.map((item, idx) => {
            const isOpen = openIdx === idx;
            return (
              <div key={item.q}>
                <button
                  type="button"
                  onClick={() => setOpenIdx(isOpen ? null : idx)}
                  className="flex w-full items-center justify-between gap-4 px-6 py-5 text-left transition-colors hover:bg-[#F5F7FA]"
                  aria-expanded={isOpen}
                >
                  <div>
                    <p className="text-xs font-medium text-[var(--margly-highway-orange)]">
                      {item.category}
                    </p>
                    <p className="mt-1 text-sm font-semibold text-[var(--margly-midnight-slate)] md:text-base">
                      {lang === "hi" ? item.qHi : item.q}
                    </p>
                  </div>
                  <ChevronDown
                    className={`h-4 w-4 shrink-0 text-[var(--margly-text-muted)] transition-transform ${
                      isOpen ? "rotate-180" : ""
                    }`}
                  />
                </button>
                {isOpen && (
                  <div className="border-t border-[var(--margly-border)] bg-[#F5F7FA] px-6 py-4 text-sm leading-relaxed text-[var(--margly-text-secondary)]">
                    {lang === "hi" ? item.aHi : item.a}
                  </div>
                )}
              </div>
            );
          })}
          {filtered.length === 0 && (
            <div className="p-10 text-center text-sm text-[var(--margly-text-muted)]">
              No matching answers found. Try clearing your search or contact support.
            </div>
          )}
        </div>

        <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-[var(--margly-border)] bg-white p-6">
          <div>
            <h2 className="text-base font-semibold text-[var(--margly-midnight-slate)]">
              {lang === "hi" ? "अभी भी सवाल बाकी है?" : "Still need an answer?"}
            </h2>
            <p className="mt-1 text-sm text-[var(--margly-text-secondary)]">
              {lang === "hi"
                ? "टिकट नंबर के साथ हमारी सहायता टीम को लिखें।"
                : "Open a tracked grievance or support ticket with our operations desk."}
            </p>
          </div>
          <Link
            href="/contact"
            className="rounded-lg bg-[var(--margly-royal-blue)] px-5 py-2.5 text-sm font-medium text-white transition-colors hover:bg-[var(--margly-midnight-slate)]"
          >
            {lang === "hi" ? "संपर्क करें" : "Contact support"}
          </Link>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
