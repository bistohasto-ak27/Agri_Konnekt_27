import webpush from "npm:web-push@3.6.7";

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://bistohasto-ak27.github.io",
  "Access-Control-Allow-Headers": "content-type, x-ak27-dispatch-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Vary": "Origin",
};

function reply(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return reply({ error: "Method not allowed" }, 405);

  const expectedSecret = Deno.env.get("AK27_DISPATCH_SECRET");
  const suppliedSecret = req.headers.get("x-ak27-dispatch-secret");
  if (!expectedSecret || !suppliedSecret || suppliedSecret !== expectedSecret) {
    return reply({ error: "Unauthorized dispatch request" }, 401);
  }

  const publicKey = Deno.env.get("VAPID_PUBLIC_KEY");
  const privateKey = Deno.env.get("VAPID_PRIVATE_KEY");
  const subject = Deno.env.get("VAPID_SUBJECT");
  if (!publicKey || !privateKey || !subject) return reply({ error: "VAPID keys are not configured" }, 503);

  let payload: Record<string, unknown>;
  try { payload = await req.json(); } catch { return reply({ error: "Invalid JSON payload" }, 400); }

  const notification = payload.notification as Record<string, unknown> | undefined;
  const subscriptions = payload.subscriptions as Array<Record<string, unknown>> | undefined;
  if (!notification || !Array.isArray(subscriptions) || subscriptions.length === 0 || subscriptions.length > 100) {
    return reply({ error: "Invalid notification or subscription list" }, 400);
  }

  const title = typeof notification.title === "string" ? notification.title.slice(0, 100) : "AK27 update";
  const body = typeof notification.body === "string" ? notification.body.slice(0, 180) : "You have a new update in Agri_Konnekt 27.";
  const eventType = typeof notification.event_type === "string" ? notification.event_type : "update";
  const entityType = typeof notification.entity_type === "string" ? notification.entity_type : "";
  const entityId = typeof notification.entity_id === "string" ? notification.entity_id : "";
  const id = typeof notification.id === "string" ? notification.id : crypto.randomUUID();

  webpush.setVapidDetails(subject, publicKey, privateKey);
  const message = JSON.stringify({
    title, body,
    tag: `ak27-${eventType}-${id}`,
    entity_type: entityType,
    entity_id: entityId,
  });

  const results = await Promise.all(subscriptions.map(async (item) => {
    const keys = item.keys as Record<string, unknown> | undefined;
    const endpoint = item.endpoint, p256dh = keys?.p256dh, auth = keys?.auth;
    if (typeof endpoint !== "string" || !endpoint.startsWith("https://") ||
        typeof p256dh !== "string" || typeof auth !== "string") return { ok: false, status: 400 };
    try {
      await webpush.sendNotification({ endpoint, keys: { p256dh, auth } }, message, { TTL: 60 });
      return { ok: true };
    } catch (error) {
      const status = (error as { statusCode?: number }).statusCode || 0;
      console.error("AK27 push delivery failed:", status);
      return { ok: false, status };
    }
  }));

  const delivered = results.filter((item) => item.ok).length;
  return reply({ ok: delivered > 0, attempted: results.length, delivered, failed: results.length - delivered });
});
