import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";
import webpush from "npm:web-push@3.6.7";

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://bistohasto-ak27.github.io",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Vary": "Origin",
};
function response(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return response({ error: "Method not allowed" }, 405);
  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) return response({ error: "Authentication required" }, 401);

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  let anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!anonKey) {
    try { anonKey = JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS") || "{}").default; } catch { /* invalid config */ }
  }
  if (!supabaseUrl || !anonKey) return response({ error: "Supabase function configuration is incomplete" }, 500);

  const supabase = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: userData, error: userError } = await supabase.auth.getUser();
  if (userError || !userData.user) return response({ error: "Invalid or expired session" }, 401);
  const userId = userData.user.id;

  let body: Record<string, unknown>;
  try { body = await req.json(); } catch { return response({ error: "Invalid JSON body" }, 400); }

  if (body.action === "subscribe") {
    const sub = body.subscription as Record<string, unknown> | undefined;
    const keys = sub?.keys as Record<string, unknown> | undefined;
    const endpoint = sub?.endpoint, p256dh = keys?.p256dh, auth = keys?.auth;
    if (typeof endpoint !== "string" || !endpoint.startsWith("https://") ||
        typeof p256dh !== "string" || typeof auth !== "string" ||
        endpoint.length > 2048 || p256dh.length > 200 || auth.length > 100) {
      return response({ error: "Invalid push subscription" }, 400);
    }
    // A browser push endpoint is unique per browser profile. When the same
    // device switches AK27 accounts, transfer that endpoint to the currently
    // authenticated user rather than attempting a duplicate insert.
    let secretKey = "";
    try {
      secretKey = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") || "{}").default || "";
    } catch { /* invalid secret-key configuration */ }
    if (!secretKey) secretKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
    if (!secretKey) return response({ error: "Server device-registration key is not configured" }, 500);

    // This privileged client is used only after the caller's JWT was validated
    // above and only for this endpoint's ownership transfer/upsert.
    const admin = createClient(supabaseUrl, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: existing, error: findError } = await admin.from("ak27_push_subscriptions")
      .select("id").eq("endpoint", endpoint).maybeSingle();
    if (findError) return response({ error: "Could not check device registration" }, 500);
    const record = {
      user_id: userId, endpoint, p256dh, auth_secret: auth,
      user_agent: (req.headers.get("user-agent") || "").slice(0, 500),
      is_active: true, updated_at: new Date().toISOString(), last_seen_at: new Date().toISOString(),
    };
    const result = existing
      ? await admin.from("ak27_push_subscriptions").update(record).eq("id", existing.id).select("id").single()
      : await admin.from("ak27_push_subscriptions").insert(record).select("id").single();
    if (result.error) {
      console.error("AK27 push registration failed:", result.error.message);
      return response({ error: "Device registration failed" }, 500);
    }
    return response({ ok: true, device_id: result.data.id });
  }

  if (body.action === "unsubscribe") {
    const endpoint = body.endpoint;
    if (typeof endpoint !== "string" || endpoint.length > 2048) return response({ error: "Invalid endpoint" }, 400);
    const { error } = await supabase.from("ak27_push_subscriptions")
      .update({ is_active: false, updated_at: new Date().toISOString() })
      .eq("endpoint", endpoint).eq("user_id", userId);
    if (error) return response({ error: "Could not disable device" }, 500);
    return response({ ok: true });
  }

  if (body.action === "send-test") {
    const publicKey = Deno.env.get("VAPID_PUBLIC_KEY");
    const privateKey = Deno.env.get("VAPID_PRIVATE_KEY");
    const subject = Deno.env.get("VAPID_SUBJECT");
    if (!publicKey || !privateKey || !subject) return response({ error: "VAPID keys are not configured yet" }, 503);
    const { data: devices, error } = await supabase.from("ak27_push_subscriptions")
      .select("id, endpoint, p256dh, auth_secret").eq("user_id", userId).eq("is_active", true);
    if (error) return response({ error: "Could not load registered devices" }, 500);
    if (!devices?.length) return response({ error: "No active device is registered for this account" }, 404);
    webpush.setVapidDetails(subject, publicKey, privateKey);
    const payload = JSON.stringify({ title: "AK27 test notification", body: "Push notifications are connected to this device.", tag: "ak27-test", entity_type: "test" });
    const results = await Promise.all(devices.map(async (device) => {
      try {
        await webpush.sendNotification({ endpoint: device.endpoint, keys: { p256dh: device.p256dh, auth: device.auth_secret } }, payload, { TTL: 60 });
        return { id: device.id, ok: true };
      } catch (err) {
        const statusCode = (err as { statusCode?: number }).statusCode;
        if (statusCode === 404 || statusCode === 410) {
          await supabase.from("ak27_push_subscriptions").update({ is_active: false, updated_at: new Date().toISOString() }).eq("id", device.id);
        }
        return { id: device.id, ok: false, status: statusCode || 0 };
      }
    }));
    return response({ ok: results.some(x => x.ok), results });
  }
  return response({ error: "Unsupported action" }, 400);
});
