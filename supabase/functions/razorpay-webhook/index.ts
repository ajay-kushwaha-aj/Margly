// Supabase Edge Function: razorpay-webhook
// FAIL-CLOSED security: requires RAZORPAY_WEBHOOK_SECRET + timing-safe HMAC verification
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { verifyHmacSha256Hex } from "../_shared/security.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("Method Not Allowed", { status: 405 });

  try {
    const secret = Deno.env.get("RAZORPAY_WEBHOOK_SECRET");
    if (!secret) {
      return new Response(JSON.stringify({ ok: false, error: "webhook_secret_not_configured" }), {
        status: 503,
        headers: { "Content-Type": "application/json" },
      });
    }

    const rawBody = await req.text();
    const signature = req.headers.get("x-razorpay-signature") ?? "";
    if (!signature || !(await verifyHmacSha256Hex(rawBody, signature, secret))) {
      return new Response(JSON.stringify({ ok: false, error: "invalid_signature" }), {
        status: 401,
        headers: { "Content-Type": "application/json" },
      });
    }

    const event = JSON.parse(rawBody);
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    // Idempotency guard: ignore duplicate webhook deliveries from Razorpay retries
    const eventId =
      req.headers.get("x-razorpay-event-id") ??
      `${event.event}:${event.payload?.payment?.entity?.id ?? event.payload?.subscription?.entity?.id ?? event.payload?.payout?.entity?.id ?? ""}`;
    if (eventId && !eventId.endsWith(":")) {
      const { error: dupErr } = await supabase.from("webhook_events").insert({
        provider: "razorpay",
        event_id: eventId,
        event_type: String(event.event ?? "unknown"),
      });
      if (dupErr?.code === "23505") {
        return new Response(JSON.stringify({ ok: true, duplicate: true }), {
          headers: { "Content-Type": "application/json" },
        });
      }
    }

    if (event.event === "payment.captured") {
      const entity = event.payload.payment.entity;
      const jobId = entity.notes?.job_id;
      if (jobId) {
        await supabase.from("payments").update({
          status: "captured",
          razorpay_payment_id: entity.id,
          paid_at: new Date().toISOString(),
        }).eq("job_id", jobId);

        const { data: job } = await supabase.from("jobs").update({
          payment_status: "paid",
          payment_method: "razorpay",
        }).eq("id", jobId).select("mechanic_id, total_amount, commission_amount, mechanic_net_payout").single();

        if (job?.mechanic_id) {
          await supabase.from("mechanic_payouts").upsert({
            mechanic_id: job.mechanic_id,
            job_id: jobId,
            gross_amount_inr: job.total_amount,
            commission_deducted_inr: job.commission_amount,
            net_payout_inr: job.mechanic_net_payout,
            status: "pending",
          }, { onConflict: "job_id", ignoreDuplicates: true });
        }
      }
    } else if (event.event === "subscription.activated" || event.event === "subscription.charged") {
      const sub = event.payload.subscription.entity;
      const userId = sub.notes?.user_id;
      const planType = sub.notes?.plan_type;
      const expiresAt = new Date(Date.now() + 30 * 24 * 3600 * 1000).toISOString();

      if (userId && planType === "mechanic_pro") {
        await supabase.from("mechanics").update({
          subscription_tier: "pro",
          subscription_expiry: expiresAt,
        }).eq("user_id", userId);
      } else if (sub.notes?.fleet_id && planType === "fleet_monthly") {
        await supabase.from("fleet_accounts").update({ valid_till: expiresAt }).eq("id", sub.notes.fleet_id);
      }
    } else if (event.event === "payout.processed") {
      const payout = event.payload.payout.entity;
      await supabase.from("mechanic_payouts").update({
        status: "settled",
        settled_at: new Date().toISOString(),
      }).eq("razorpay_payout_id", payout.id);
    }

    return new Response(JSON.stringify({ ok: true }), { headers: { "Content-Type": "application/json" } });
  } catch (err) {
    return new Response(JSON.stringify({ ok: false, error: "webhook_error" }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }
});
