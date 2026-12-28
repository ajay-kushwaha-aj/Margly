import { createClient } from "@supabase/supabase-js";

/**
 * SERVER-SIDE ONLY Supabase Admin client using `SUPABASE_SECRET_KEY`.
 * NEVER import this file into a `"use client"` component or expose via `NEXT_PUBLIC_*`.
 */
export function getSupabaseAdmin() {
  if (typeof window !== "undefined") {
    throw new Error("SECURITY: getSupabaseAdmin() must only run on the server.");
  }
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const secretKey =
    process.env.SUPABASE_SECRET_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!url || !secretKey) {
    return null;
  }

  return createClient(url, secretKey, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
    },
  });
}
