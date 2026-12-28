import { isSupabaseConfigured, supabase } from "./supabase";

/**
 * Live Supabase RPC bindings for Enterprise Admin Command Center.
 * Automatically falls back cleanly in demo mode when env keys are not set.
 */
export async function rpcAdminGlobalSearch(query: string) {
  if (!isSupabaseConfigured || !supabase) return null;
  const { data, error } = await supabase.rpc("admin_global_search", { p_query: query });
  if (error) throw error;
  return data;
}

export async function rpcAdminForceAssign(jobId: string, mechanicId: string, reason: string) {
  if (!isSupabaseConfigured || !supabase) return { ok: true, mode: "mock" };
  const { data, error } = await supabase.rpc("admin_force_assign_job", {
    p_job_id: jobId,
    p_mechanic_id: mechanicId,
    p_reason: reason,
  });
  if (error) throw error;
  return data;
}

export async function rpcAdminReviewKyc(mechanicId: string, decision: "verified" | "rejected", reason: string) {
  if (!isSupabaseConfigured || !supabase) return { ok: true, mode: "mock" };
  const { data, error } = await supabase.rpc("admin_review_kyc", {
    p_mechanic_id: mechanicId,
    p_decision: decision,
    p_reason: reason,
  });
  if (error) throw error;
  return data;
}

export async function rpcAdminSettlePayout(payoutId: string, razorpayPayoutId?: string, note?: string) {
  if (!isSupabaseConfigured || !supabase) return { ok: true, mode: "mock" };
  const { data, error } = await supabase.rpc("admin_settle_payout", {
    p_payout_id: payoutId,
    p_razorpay_payout_id: razorpayPayoutId ?? null,
    p_note: note ?? null,
  });
  if (error) throw error;
  return data;
}

export async function rpcAdminUpdateConfig(key: string, value: unknown, reason?: string) {
  if (!isSupabaseConfigured || !supabase) return { ok: true, mode: "mock" };
  const { data, error } = await supabase.rpc("admin_update_app_config", {
    p_key: key,
    p_value: value,
    p_reason: reason ?? "Updated via Admin Pricing Engine",
  });
  if (error) throw error;
  return data;
}

export async function rpcAdminRequestKycReupload(userId: string, docTypes: string[], note: string) {
  if (!isSupabaseConfigured || !supabase) return { ok: true, mode: "mock" };
  const { data, error } = await supabase.rpc("admin_request_kyc_reupload", {
    p_user_id: userId,
    p_doc_types: docTypes,
    p_note: note,
  });
  if (error) throw error;
  return data;
}

export async function rpcSetMechanicAvailability(online: boolean) {
  if (!isSupabaseConfigured || !supabase) return { ok: true, mode: "mock" };
  const { data, error } = await supabase.rpc("set_mechanic_availability", {
    p_online: online,
  });
  if (error) throw error;
  return data;
}

export async function rpcDriverActiveJob() {
  if (!isSupabaseConfigured || !supabase) return null;
  const { data, error } = await supabase.rpc("get_driver_active_job");
  if (error) throw error;
  return data;
}
