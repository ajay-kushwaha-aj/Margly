"use client";

import Link from "next/link";
import { AlertTriangle, RefreshCw } from "lucide-react";

export default function AdminError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  const isChunkError =
    /Loading chunk|ChunkLoadError|Failed to fetch dynamically imported module/i.test(
      error.message || "",
    );

  return (
    <div className="mx-auto mt-10 max-w-lg rounded-2xl border border-[#E2E8F0] bg-white p-8 text-center shadow-sm">
      <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-xl bg-red-50 text-[#DC2626]">
        <AlertTriangle className="h-6 w-6" strokeWidth={1.75} />
      </div>
      <h2 className="mt-4 text-lg font-semibold text-[#0F172A]">
        {isChunkError
          ? "A newer version of Margly Ops is live"
          : "Admin view encountered an error"}
      </h2>
      <p className="mt-2 text-sm leading-relaxed text-[#64748B]">
        {isChunkError
          ? "Your browser tab tried to load an older cached script chunk. Reload once to fetch the latest bundle cleanly."
          : error.message}
      </p>
      <div className="mt-6 flex flex-wrap justify-center gap-3">
        {isChunkError ? (
          <button
            type="button"
            onClick={() => window.location.reload()}
            className="inline-flex items-center gap-2 rounded-lg bg-[#0A2463] px-5 py-2.5 text-sm font-medium text-white hover:bg-[#0B152B]"
          >
            <RefreshCw className="h-4 w-4" strokeWidth={1.75} />
            Reload latest version
          </button>
        ) : (
          <button
            type="button"
            onClick={reset}
            className="rounded-lg bg-[#0A2463] px-5 py-2.5 text-sm font-medium text-white hover:bg-[#0B152B]"
          >
            Retry view
          </button>
        )}
        <Link
          href="/admin/dashboard"
          className="rounded-lg border border-[#CBD5E1] bg-white px-5 py-2.5 text-sm font-medium text-[#0F172A] hover:bg-[#F8FAFC]"
        >
          Back to overview
        </Link>
      </div>
    </div>
  );
}
