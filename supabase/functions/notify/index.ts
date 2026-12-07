// Envía el aviso genérico por Firebase Cloud Messaging. Solo la llama la base de datos (ver la migración push).
// Necesita el secreto FCM_SERVICE_ACCOUNT con el JSON de la cuenta de servicio de Firebase.
import { createClient } from "npm:@supabase/supabase-js@2";

const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

const body = (locale: string) => locale.startsWith("en") ? "You have something new" : "Tienes una novedad";

const b64url = (data: ArrayBuffer | string) => {
  const bytes = typeof data === "string" ? new TextEncoder().encode(data) : new Uint8Array(data);
  return btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
};

let cached: { token: string; until: number } | null = null;

async function accessToken(account: { client_email: string; private_key: string }): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  if (cached && cached.until > now + 60) return cached.token;
  const pem = account.private_key.replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
  const key = await crypto.subtle.importKey(
    "pkcs8",
    Uint8Array.from(atob(pem), (c) => c.charCodeAt(0)),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const unsigned = `${b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }))}.${
    b64url(JSON.stringify({
      iss: account.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      iat: now,
      exp: now + 3600,
    }))
  }`;
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(unsigned));
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${unsigned}.${b64url(signature)}`,
    }),
  });
  if (!res.ok) throw new Error(`google auth ${res.status}`);
  const json = await res.json();
  cached = { token: json.access_token, until: now + json.expires_in };
  return cached.token;
}

Deno.serve(async (req) => {
  const { data: secret } = await db.rpc("push_secret");
  if (!secret || req.headers.get("x-push-secret") !== secret) return new Response("forbidden", { status: 403 });

  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!raw) return Response.json({ skipped: "FCM_SERVICE_ACCOUNT is not set" });

  const { targets = [] } = await req.json() as { targets?: { token: string; locale: string }[] };
  const account = JSON.parse(raw);
  const bearer = await accessToken(account);
  let sent = 0;
  for (const t of targets) {
    const res = await fetch(`https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`, {
      method: "POST",
      headers: { Authorization: `Bearer ${bearer}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        message: {
          token: t.token,
          notification: { title: "YouAndMe", body: body(t.locale) },
          android: {
            priority: "HIGH",
            collapse_key: "news",
            notification: { tag: "news", color: "#C19DE6", visibility: "PRIVATE" },
          },
        },
      }),
    });
    if (res.ok) sent++;
    else if (res.status === 404) await db.rpc("drop_push_token", { p_token: t.token }); // app desinstalada
    else console.error("fcm", res.status, await res.text());
  }
  return Response.json({ sent });
});
