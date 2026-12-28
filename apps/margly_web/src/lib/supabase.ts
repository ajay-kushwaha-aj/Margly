import { createClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const publishableKey =
  process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

export const isSupabaseConfigured = Boolean(
  url &&
    publishableKey &&
    !url.includes("your-project-ref") &&
    !publishableKey.includes("your-publishable-key"),
);

export const supabase = isSupabaseConfigured
  ? createClient(url!, publishableKey!)
  : null;
