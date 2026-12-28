import type { Metadata } from "next";
import { MarglyNavHistoryProvider } from "@/components/site/nav-history";
import "./globals.css";

export const metadata: Metadata = {
  title: "Margly — Highway Truck Mechanic Dispatch & Operations Platform",
  description: "On-demand verified highway truck mechanics across India. Dispatch, track, approve quotes, and manage fleet breakdowns.",
  icons: { icon: "/brand/favicon.png" },
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link
          href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600&family=Noto+Sans+Devanagari:wght@400;500;600;700&display=swap"
          rel="stylesheet"
        />
      </head>
      <body className="font-sans antialiased">
        <MarglyNavHistoryProvider>{children}</MarglyNavHistoryProvider>
      </body>
    </html>
  );
}
