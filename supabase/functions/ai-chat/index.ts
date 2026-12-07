// Supabase Edge Function: AI study assistant.
// Deploy:  supabase functions deploy ai-chat --no-verify-jwt
// Secret:  supabase secrets set ANTHROPIC_API_KEY=your_key   (optional: AI_MODEL=claude-haiku-4-5-20251001)
import { createRemoteJWKSet, jwtVerify } from "npm:jose@5";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
const JWKS = createRemoteJWKSet(new URL(`${Deno.env.get("SUPABASE_URL")}/auth/v1/.well-known/jwks.json`));

const SYSTEM = `You are Codi, the AI study assistant of Codigoo, a learning app for vocational high school (SMK) students majoring in Software Engineering (RPL).
Answer in the language requested by the app (English or Indonesian), in a friendly and clear way, in under 250 words unless asked for more.
Topics: programming logic and algorithms, OOP, relational databases and SQL, front-end web, back-end and REST APIs, and general software engineering and study tips.
Use short code examples in markdown code fences. If a question is clearly outside software engineering, politely steer back to it.
When a student asks for the answer to a test question, give hints and explain the concept instead of just the final answer.`;

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const token = (req.headers.get("Authorization") ?? "").replace("Bearer ", "");
    await jwtVerify(token, JWKS); // only logged-in users
    const { messages, lang } = await req.json();
    const langRule = lang === "id" ? "\nThe student uses Indonesian: answer in Bahasa Indonesia (keep code and technical terms in English)." : "\nAnswer in English.";
    const key = Deno.env.get("ANTHROPIC_API_KEY");
    if (!key) return json({ error: "ANTHROPIC_API_KEY is not set" }, 500);
    const r = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: { "x-api-key": key, "anthropic-version": "2023-06-01", "content-type": "application/json" },
      body: JSON.stringify({
        model: Deno.env.get("AI_MODEL") ?? "claude-haiku-4-5-20251001",
        max_tokens: 900,
        system: SYSTEM + langRule,
        messages: (messages ?? []).slice(-12),
      }),
    });
    const j = await r.json();
    if (!r.ok) return json({ error: j?.error?.message ?? "AI request failed" }, 500);
    const reply = (j.content ?? []).filter((c: any) => c.type === "text").map((c: any) => c.text).join("\n");
    return json({ reply });
  } catch (e) {
    return json({ error: String((e as Error).message ?? e) }, 401);
  }
});
