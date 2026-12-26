"use client";

import Link from "next/link";
import { AlertTriangle } from "lucide-react";

export default function AdminError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  return (
    <div className="mx-auto max-w-lg rounded-2xl border border-red-200 bg-white p-8 text-center">
      <AlertTriangle className="mx-auto h-8 w-8 text-[var(--margly-danger)]" strokeWidth={1.75} />
      <h2 className="mt-3 text-lg font-semibold">Admin view encountered an error</h2>
      <p className="mt-2 text-sm text-[var(--margly-text-secondary)]">{error.message}</p>
      <div className="mt-6 flex justify-center gap-3">
        <button
          type="button"
          onClick={reset}
          className="rounded-lg bg-[var(--margly-royal-blue)] px-4 py-2 text-sm font-medium text-white"
        >
          Retry
        </button>
        <Link href="/" className="rounded-lg border border-[var(--margly-border)] px-4 py-2 text-sm font-medium">
          Back home
        </Link>
      </div>
    </div>
  );
}
