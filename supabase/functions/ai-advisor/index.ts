// MIZAN AI advisor (PRD §11, D8, D12).
//
// - Provider keys live only in this function's secrets; the mobile app
//   never holds them. GEMINI_API_KEY (Google, free tier) is used when set;
//   otherwise ANTHROPIC_API_KEY.
// - Google may use free-tier Gemini data to improve its products; the app
//   tells the person this before anything is sent.
// - The app sends a question plus aggregated numbers the user previewed and
//   approved. No account names, card numbers, receipts or SMS (PRD §11).
// - Nothing is stored here except a per-device daily counter.
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import Anthropic from "npm:@anthropic-ai/sdk@1.20.0";
import { createClient } from "npm:@supabase/supabase-js@2.120.0";

const GEMINI_MODEL = Deno.env.get("GEMINI_MODEL") ?? "gemini-3.1-flash-lite";
const ANTHROPIC_MODEL = Deno.env.get("AI_MODEL") ?? "claude-haiku-5-5";
const MAX_QUESTION = 600;
const MAX_FACTS = 12_000;
const MAX_OUTPUT = 2000;
const MAX_BODY_BYTES = 16_384;
const LANGUAGES = new Set(["ar", "en"]);

const SYSTEM = `You are the financial assistant inside MIZAN, a personal finance app.
Rules:
- Use only the numbers in the FACTS block. Never invent, estimate from memory, or round numbers into new ones. If a needed number is missing, say what is missing.
- When you use a number, say which fact and period it comes from.
- Forecasts in FACTS are estimates with stated assumptions; present them as uncertain, never as guaranteed balances.
- You cannot record, edit or delete anything. Suggest steps the user can take in the app.
- Do not give religious rulings (fatwa) about zakat or anything else; refer the user to a qualified scholar.
- Do not give investment, legal or tax advice as if it were professional advice.
- Reply in the user's language (Arabic or English), briefly, with short paragraphs or bullets.`;

type Outcome =
  | { kind: "answer"; text: string }
  | { kind: "refused" }
  | { kind: "busy" }
  | { kind: "error" };

// Security headers on every response. Answers are personal: never cached.
const HEADERS = {
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store",
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "DENY",
  "Referrer-Policy": "no-referrer",
  "Content-Security-Policy": "default-src 'none'; frame-ancestors 'none'",
  "Strict-Transport-Security": "max-age=63072000; includeSubDomains",
};

// Only a fixed error code reaches the app; details stay in the function logs.
const json = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers: HEADERS });

const isPlainObject = (v: unknown): v is Record<string, unknown> =>
  typeof v === "object" && v !== null && !Array.isArray(v);

async function askGemini(key: string, prompt: string): Promise<Outcome> {
  const url = `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent`;
  let res: Response;
  try {
    res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": key },
      body: JSON.stringify({
        system_instruction: { parts: [{ text: SYSTEM }] },
        contents: [{ role: "user", parts: [{ text: prompt }] }],
        generationConfig: { maxOutputTokens: MAX_OUTPUT },
      }),
    });
  } catch {
    return { kind: "error" };
  }
  if (res.status === 429 || res.status === 503) return { kind: "busy" };
  if (!res.ok) {
    console.error("gemini error", res.status);
    return { kind: "error" };
  }
  // deno-lint-ignore no-explicit-any
  const data: any = await res.json().catch(() => null);
  if (!data || data.promptFeedback?.blockReason) return { kind: "refused" };
  const candidate = data.candidates?.[0];
  const text = (candidate?.content?.parts ?? [])
    .map((p: { text?: string }) => p.text ?? "")
    .join("")
    .trim();
  if (!text) return candidate?.finishReason === "SAFETY" ? { kind: "refused" } : { kind: "error" };
  return { kind: "answer", text };
}

async function askAnthropic(key: string, prompt: string): Promise<Outcome> {
  const client = new Anthropic({ apiKey: key });
  try {
    const response = await client.messages.create({
      model: ANTHROPIC_MODEL,
      max_tokens: MAX_OUTPUT,
      output_config: { effort: "low" },
      system: SYSTEM,
      messages: [{ role: "user", content: prompt }],
    });
    if (response.stop_reason === "refusal") return { kind: "refused" };
    const text = response.content
      .filter((b) => b.type === "text")
      .map((b) => (b as { text: string }).text)
      .join("\n")
      .trim();
    return { kind: "answer", text };
  } catch (e) {
    if (e instanceof Anthropic.RateLimitError) return { kind: "busy" };
    console.error("anthropic error", e instanceof Anthropic.APIError ? e.status : "network");
    return { kind: "error" };
  }
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  const geminiKey = Deno.env.get("GEMINI_API_KEY");
  const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY");
  if (!geminiKey && !anthropicKey) return json(503, { error: "not_configured" });

  const auth = req.headers.get("Authorization") ?? "";
  // Publishable key (the legacy anon key stops working at the end of 2026).
  const publishable =
    JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS") ?? "{}")["default"] ??
    Deno.env.get("SUPABASE_ANON_KEY");
  if (!publishable) return json(503, { error: "not_configured" });
  const supabase = createClient(Deno.env.get("SUPABASE_URL")!, publishable, {
    global: { headers: { Authorization: auth } },
  });
  const { data: user } = await supabase.auth.getUser();
  if (!user?.user) return json(401, { error: "unauthorized" });

  // Validate everything before spending quota: size, JSON shape, types.
  if (!(req.headers.get("Content-Type") ?? "").startsWith("application/json")) {
    return json(415, { error: "bad_request" });
  }
  const raw = await req.text();
  if (new TextEncoder().encode(raw).length > MAX_BODY_BYTES) return json(413, { error: "bad_request" });
  let body: unknown;
  try {
    body = JSON.parse(raw);
  } catch {
    return json(400, { error: "bad_request" });
  }
  if (!isPlainObject(body)) return json(400, { error: "bad_request" });
  // Control characters are removed; the text is only ever sent as plain text.
  const question = typeof body.question === "string"
    ? body.question.replace(/[\u0000-\u0008\u000B-\u001F\u007F]/g, "").trim()
    : "";
  const language = body.language ?? "ar";
  if (!isPlainObject(body.facts ?? {}) || typeof language !== "string" || !LANGUAGES.has(language)) {
    return json(400, { error: "bad_request" });
  }
  const facts = JSON.stringify(body.facts ?? {});
  if (!question || question.length > MAX_QUESTION || facts.length > MAX_FACTS) {
    return json(400, { error: "bad_request" });
  }

  const { data: left, error: quotaError } = await supabase.rpc("ai_take_quota", { daily_limit: 20 });
  if (quotaError) {
    console.error("quota error", quotaError.code);
    return json(500, { error: "quota_unavailable" });
  }
  if (left < 0) return json(429, { error: "daily_limit" });

  const prompt = `FACTS (JSON):\n${facts}\n\nQUESTION:\n${question}`;
  const outcome = geminiKey ? await askGemini(geminiKey, prompt) : await askAnthropic(anthropicKey!, prompt);
  switch (outcome.kind) {
    case "answer":
      return json(200, { answer: outcome.text, left });
    case "refused":
      return json(200, { answer: null, refused: true, left });
    case "busy":
      return json(503, { error: "busy" });
    default:
      return json(502, { error: "provider_error" });
  }
});
