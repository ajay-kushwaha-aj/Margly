// Supabase Edge Function: send-sos-push
// Sends high-priority Android full-screen siren alert via FCM HTTP v1
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface PushPayload {
  tokens: string[];
  jobId: string;
  jobCode: string;
  truckType: string;
  issueCategory: string;
  priority: "standard" | "emergency";
  distanceKm?: number;
  estimatedPayout?: number;
  wave?: number;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const body = (await req.json()) as PushPayload;
    const projectId = Deno.env.get("FCM_PROJECT_ID");
    const accessToken = Deno.env.get("FCM_ACCESS_TOKEN"); // Rotate via Google OAuth service account in prod

    if (!projectId || !accessToken) {
      // Dev mode safe mock response
      return new Response(
        JSON.stringify({ ok: true, mode: "mock", queued: body.tokens?.length ?? 0, jobId: body.jobId }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const results = await Promise.allSettled(
      (body.tokens ?? []).map((token) =>
        fetch(`https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`, {
          method: "POST",
          headers: { Authorization: `Bearer ${accessToken}`, "Content-Type": "application/json" },
          body: JSON.stringify({
            message: {
              token,
              android: {
                priority: "HIGH",
                ttl: "60s",
                notification: {
                  channel_id: "margly_sos_channel",
                  sound: "sos_siren",
                  title: body.priority === "emergency" ? "🚨 EMERGENCY TRUCK SOS" : "🔧 New Truck Breakdown",
                  body: `${body.truckType} • ${body.issueCategory} • ${body.distanceKm ?? "?"} km away`,
                },
              },
              data: {
                type: "SOS_JOB_ALERT",
                job_id: body.jobId,
                job_code: body.jobCode,
                truck_type: body.truckType,
                issue_category: body.issueCategory,
                priority: body.priority,
                distance_km: String(body.distanceKm ?? ""),
                estimated_payout: String(body.estimatedPayout ?? ""),
                wave: String(body.wave ?? 1),
              },
            },
          }),
        }),
      ),
    );

    const sent = results.filter((r) => r.status === "fulfilled").length;
    return new Response(JSON.stringify({ ok: true, sent, total: body.tokens.length }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(JSON.stringify({ ok: false, error: String(err) }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
