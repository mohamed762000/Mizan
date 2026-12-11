// MIZAN AI advisor (PRD §11, D8, D12).
//
// - The provider key lives only in this function's secrets
//   (ANTHROPIC_API_KEY); the mobile app never holds it.
// - The app sends a question plus aggregated numbers the user previewed and
//   approved. No account names, card numbers, receipts or SMS (PRD §11).
// - Nothing is stored here except a per-device daily counter.
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import Anthropic from "npm:@anthropic-ai/sdk";
import { createClient } from "npm:@supabase/supabase-js@2";

const MODEL = Deno.env.get("AI_MODEL") ?? "claude-haiku-5-5";
const MAX_QUESTION = 600;
const MAX_FACTS = 12_000;

const SYSTEM = `You are the financial assistant inside MIZAN, a personal finance app.
Rules:
- Use only the numbers in the FACTS block. Never invent, estimate from memory, or round numbers into new ones. If a needed number is missing, say what is missing.
- When you use a number, say which fact and period it comes from.
- Forecasts in FACTS are estimates with stated assumptions; present them as uncertain, never as guaranteed balances.
- You cannot record, edit or delete anything. Suggest steps the user can take in the app.
- Do not give religious rulings (fatwa) about zakat or anything else; refer the user to a qualified scholar.
- Do not give investment, legal or tax advice as if it were professional advice.
- Reply in the user's language (Arabic or English), briefly, with short paragraphs or bullets.`;

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { error: "method_not_allowed" });
  const apiKey = Deno.env.get("ANTHROPIC_API_KEY");
  if (!apiKey) return json(503, { error: "not_configured" });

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

  let body: { question?: unknown; facts?: unknown; language?: unknown };
  try {
    body = await req.json();
  } catch {
    return json(400, { error: "bad_request" });
  }
  const question = typeof body.question === "string" ? body.question.trim() : "";
  const facts = JSON.stringify(body.facts ?? {});
  if (!question || question.length > MAX_QUESTION || facts.length > MAX_FACTS) {
    return json(400, { error: "bad_request" });
  }

  const { data: left, error: quotaError } = await supabase.rpc("ai_take_quota", { daily_limit: 20 });
  if (quotaError) return json(500, { error: "quota_unavailable" });
  if (left < 0) return json(429, { error: "daily_limit" });

  const client = new Anthropic({ apiKey });
  try {
    const response = await client.messages.create({
      model: MODEL,
      max_tokens: 2000,
      output_config: { effort: "low" },
      system: SYSTEM,
      messages: [{ role: "user", content: `FACTS (JSON):\n${facts}\n\nQUESTION:\n${question}` }],
    });
    if (response.stop_reason === "refusal") return json(200, { answer: null, refused: true, left });
    const answer = response.content
      .filter((b) => b.type === "text")
      .map((b) => (b as { text: string }).text)
      .join("\n")
      .trim();
    return json(200, { answer, left });
  } catch (e) {
    if (e instanceof Anthropic.RateLimitError) return json(503, { error: "busy" });
    if (e instanceof Anthropic.APIError) return json(502, { error: "provider_error", status: e.status });
    return json(502, { error: "provider_error" });
  }
});
