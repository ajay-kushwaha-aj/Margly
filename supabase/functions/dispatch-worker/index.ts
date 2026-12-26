// Supabase Edge Function: dispatch-worker
// Escalates unaccepted jobs across smart radius waves: 1 (0-15km) -> 2 (15-35km) -> 3 (35-60km)
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    const { data: openJobs, error } = await supabase
      .from("jobs")
      .select("id, job_code, pickup_lat, pickup_lng, issue_category, truck_type, priority, current_wave, created_at, emergency_fee")
      .in("status", ["searching", "dispatching"])
      .is("mechanic_id", null)
      .order("created_at", { ascending: true })
      .limit(50);

    if (error) throw error;
    const escalated: Array<{ job_id: string; wave: number; alerted: number }> = [];

    for (const job of openJobs ?? []) {
      const ageSec = (Date.now() - new Date(job.created_at).getTime()) / 1000;
      let targetWave = job.current_wave;
      let minKm = 0;
      let maxKm = 15;

      if (ageSec >= 180 && job.current_wave < 3) {
        targetWave = 3; minKm = 35; maxKm = 60;
      } else if (ageSec >= 90 && job.current_wave < 2) {
        targetWave = 2; minKm = 15; maxKm = 35;
      } else if (ageSec >= 360 && job.current_wave === 3) {
        await supabase.from("jobs").update({ status: "no_mechanic_found" }).eq("id", job.id);
        await supabase.from("job_events").insert({
          job_id: job.id, event_type: "no_mechanic_found", actor_role: "system",
          metadata: { age_sec: Math.round(ageSec) },
        });
        continue;
      } else {
        continue;
      }

      const { data: candidates } = await supabase.rpc("find_nearby_mechanics", {
        p_lat: job.pickup_lat,
        p_lng: job.pickup_lng,
        p_min_km: minKm,
        p_max_km: maxKm,
        p_issue: job.issue_category,
        p_limit: 20,
      });

      const list = candidates ?? [];
      if (list.length > 0) {
        await supabase.from("job_dispatches").upsert(
          list.map((m: { mechanic_id: string; distance_km: number }) => ({
            job_id: job.id, mechanic_id: m.mechanic_id, wave: targetWave, distance_km: m.distance_km, status: "sent",
          })),
          { onConflict: "job_id,mechanic_id", ignoreDuplicates: true },
        );

        const tokens = list.map((m: { fcm_token: string | null }) => m.fcm_token).filter(Boolean);
        if (tokens.length > 0) {
          await supabase.functions.invoke("send-sos-push", {
            body: {
              tokens,
              jobId: job.id,
              jobCode: job.job_code,
              truckType: job.truck_type,
              issueCategory: job.issue_category,
              priority: job.priority,
              wave: targetWave,
            },
          });
        }
      }

      await supabase.from("jobs").update({ current_wave: targetWave, status: "dispatching" }).eq("id", job.id);
      await supabase.from("job_events").insert({
        job_id: job.id, event_type: "wave_escalated", actor_role: "system",
        metadata: { wave: targetWave, min_km: minKm, max_km: maxKm, mechanics_alerted: list.length },
      });

      escalated.push({ job_id: job.id, wave: targetWave, alerted: list.length });
    }

    return new Response(JSON.stringify({ ok: true, escalated }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(JSON.stringify({ ok: false, error: String(err) }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
