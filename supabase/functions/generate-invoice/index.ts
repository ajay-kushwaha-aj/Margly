// Supabase Edge Function: generate-invoice
// Requires valid Bearer JWT + strict allowlisted CORS
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { buildCorsHeaders } from "../_shared/security.ts";

Deno.serve(async (req) => {
  const corsHeaders = buildCorsHeaders(req);
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  const authHeader = req.headers.get("Authorization") ?? "";
  if (!authHeader.startsWith("Bearer ")) {
    return new Response(JSON.stringify({ ok: false, error: "unauthorized" }), {
      status: 401,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const { job_id } = await req.json();
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      { global: { headers: { Authorization: authHeader } } },
    );

    const { data: authUser } = await supabase.auth.getUser();
    if (!authUser?.user) {
      return new Response(JSON.stringify({ ok: false, error: "invalid_token" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: job, error } = await supabase
      .from("jobs")
      .select("job_code, created_at, completed_at, truck_registration, truck_type, issue_category, landmark_text, inspection_fee, emergency_fee, parts_amount, labour_amount, discount_amount, total_amount, payment_method, payment_status, driver_id, mechanic_id")
      .eq("id", job_id)
      .single();

    if (error || !job) {
      return new Response(JSON.stringify({ ok: false, error: "job_not_found_or_forbidden" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const gstRate = 0.18;
    const serviceTaxable = (job.inspection_fee ?? 0) + (job.emergency_fee ?? 0) + (job.labour_amount ?? 0);
    const gstIncluded = Math.round(serviceTaxable - serviceTaxable / (1 + gstRate));

    return new Response(
      JSON.stringify({
        ok: true,
        invoice: {
          invoice_number: `INV-${job.job_code}`,
          issued_at: job.completed_at ?? new Date().toISOString(),
          seller: { name: "Margly Logistics Tech Pvt. Ltd.", support: "support@margly.in", helpline: "1033" },
          job,
          tax_summary: {
            parts_total_inr: job.parts_amount ?? 0,
            service_taxable_inr: serviceTaxable,
            gst_rate_pct: 18,
            gst_included_inr: gstIncluded,
            grand_total_inr: job.total_amount ?? 0,
          },
        },
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch {
    return new Response(JSON.stringify({ ok: false, error: "invoice_generation_failed" }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
