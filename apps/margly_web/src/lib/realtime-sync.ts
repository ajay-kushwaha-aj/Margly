"use client";

import { useEffect, useState } from "react";
import { isSupabaseConfigured, supabase } from "@/lib/supabase";

export type RealtimeSyncState = "demo" | "connecting" | "live" | "error";

/**
 * Lightweight Supabase Realtime subscription hook for Margly Admin Ops.
 * - When NEXT_PUBLIC_SUPABASE_URL & ANON_KEY are NOT set, stays quietly in `"demo"` mode.
 * - Once keys are added, automatically subscribes to `jobs`, `mechanics`, `users`,
 *   `disputes`, and KYC document tables and triggers `onChange` on any live event.
 */
export function useSupabaseRealtimeSync(onChange: (table: string, eventType: string) => void) {
  const [status, setStatus] = useState<RealtimeSyncState>(
    isSupabaseConfigured ? "connecting" : "demo",
  );

  useEffect(() => {
    if (!isSupabaseConfigured || !supabase) {
      setStatus("demo");
      return;
    }

    const channel = supabase
      .channel("margly-admin-live-sync")
      .on(
        "postgres_changes",
        { event: "*", schema: "public", table: "jobs" },
        (payload) => onChange("jobs", payload.eventType),
      )
      .on(
        "postgres_changes",
        { event: "*", schema: "public", table: "mechanics" },
        (payload) => onChange("mechanics", payload.eventType),
      )
      .on(
        "postgres_changes",
        { event: "*", schema: "public", table: "users" },
        (payload) => onChange("users", payload.eventType),
      )
      .on(
        "postgres_changes",
        { event: "*", schema: "public", table: "mechanic_documents" },
        (payload) => onChange("mechanic_documents", payload.eventType),
      )
      .on(
        "postgres_changes",
        { event: "*", schema: "public", table: "driver_documents" },
        (payload) => onChange("driver_documents", payload.eventType),
      )
      .on(
        "postgres_changes",
        { event: "*", schema: "public", table: "disputes" },
        (payload) => onChange("disputes", payload.eventType),
      )
      .subscribe((subStatus) => {
        if (subStatus === "SUBSCRIBED") setStatus("live");
        else if (subStatus === "CHANNEL_ERROR" || subStatus === "TIMED_OUT") {
          setStatus("error");
        }
      });

    return () => {
      supabase?.removeChannel(channel);
    };
  }, [onChange]);

  return status;
}
