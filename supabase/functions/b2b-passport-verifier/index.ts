// Edge Function: b2b-passport-verifier (v2.42.0 — API Gateway Institucional B2B & Rebate Fiscal)
//
// Barramento serverless para Imobiliárias, Condomínios e Seguradoras:
//   1. `action = "verify_certificate"` (padrão):
//      Verifica em tempo real a autenticidade criptográfica SHA-256 de laudos
//      do Passaporte Oficial de Manutenção do Imóvel (`ABNT NBR 5674` / `Lei 8.245/1991`)
//      via RPC `public.verify_abnt_passport_certificate`, com resposta 100% Zero-PII
//      (LGPD) e piso temporal anti-enumeração (>= 120ms).
//   2. `action = "settle_supplier_rebate"`:
//      Operação interna autenticada em tempo constante por `x-webhook-secret`
//      para apurar o rebate comercial B2B de Home Centers parceiros sobre NF-e
//      de 44 dígitos, mantendo 0,0% de taxa para o trabalhador.

import { createClient } from "@supabase/supabase-js";

const SUPABASE_URL = (Deno.env.get("SUPABASE_URL") ?? "").trim();
const SERVICE_ROLE_KEY = (Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "").trim();

const INTERNAL_SECRETS = [
  Deno.env.get("WEBHOOK_SECRET") ?? "",
  Deno.env.get("SEFAZ_AUDITOR_SECRET") ?? "",
  Deno.env.get("B2B_GATEWAY_API_SECRET") ?? "",
].map((s) => s.trim()).filter((s) => s.length > 0);

const MIN_RESPONSE_FLOOR_MS = 120;

const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-b2b-api-key, x-webhook-secret",
};

const JSON_HEADERS: Record<string, string> = {
  ...CORS_HEADERS,
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store, no-cache, must-revalidate, max-age=0",
  "X-Content-Type-Options": "nosniff",
};

const supabaseAdmin = SUPABASE_URL && SERVICE_ROLE_KEY
  ? createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  })
  : null;

function constantTimeEquals(a: string, b: string): boolean {
  const enc = new TextEncoder();
  const ba = enc.encode(a);
  const bb = enc.encode(b);
  const len = Math.max(ba.length, bb.length);
  let diff = ba.length ^ bb.length;
  for (let i = 0; i < len; i++) {
    diff |= (ba[i] ?? 0) ^ (bb[i] ?? 0);
  }
  return diff === 0;
}

function isAuthorizedInternalCall(req: Request): boolean {
  const candidate = (req.headers.get("x-webhook-secret") ?? "").trim();
  if (!candidate) return false;
  let matched = false;
  for (const sec of INTERNAL_SECRETS) {
    if (constantTimeEquals(candidate, sec)) matched = true;
  }
  if (SERVICE_ROLE_KEY && constantTimeEquals(candidate, SERVICE_ROLE_KEY)) {
    matched = true;
  }
  return matched;
}

async function enforceTimingFloor(startedAtMs: number): Promise<void> {
  const elapsed = Date.now() - startedAtMs;
  if (elapsed < MIN_RESPONSE_FLOOR_MS) {
    await new Promise((resolve) => setTimeout(resolve, MIN_RESPONSE_FLOOR_MS - elapsed));
  }
}

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: JSON_HEADERS });
}

interface B2bRequestPayload {
  action?: string;
  certificate_code?: string;
  sha256_seal?: string;
  fiscal_document_id?: string;
}

Deno.serve(async (req: Request): Promise<Response> => {
  const startedAt = Date.now();

  if (req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }

  if (req.method !== "POST") {
    await enforceTimingFloor(startedAt);
    return jsonResponse({ ok: false, error: "METHOD_NOT_ALLOWED" }, 405);
  }

  if (!supabaseAdmin) {
    await enforceTimingFloor(startedAt);
    return jsonResponse({ ok: false, error: "SERVICE_UNCONFIGURED" }, 503);
  }

  let payload: B2bRequestPayload;
  try {
    payload = (await req.json()) as B2bRequestPayload;
  } catch {
    await enforceTimingFloor(startedAt);
    return jsonResponse({ ok: false, error: "INVALID_JSON_PAYLOAD" }, 400);
  }

  const action = (payload.action ?? "verify_certificate").trim().toLowerCase();

  if (action === "settle_supplier_rebate") {
    if (!isAuthorizedInternalCall(req)) {
      await enforceTimingFloor(startedAt);
      return jsonResponse({ ok: false, error: "FORBIDDEN_INTERNAL_ACTION" }, 403);
    }

    const fiscalDocId = (payload.fiscal_document_id ?? "").trim();
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(fiscalDocId)) {
      await enforceTimingFloor(startedAt);
      return jsonResponse({ ok: false, error: "INVALID_FISCAL_DOCUMENT_ID" }, 400);
    }

    const { data, error } = await supabaseAdmin.rpc(
      "settle_b2b_supplier_rebate_for_fiscal_doc",
      { p_fiscal_document_id: fiscalDocId },
    );

    await enforceTimingFloor(startedAt);
    if (error) {
      return jsonResponse({ ok: false, error: "REBATE_SETTLEMENT_FAILED" }, 500);
    }
    return jsonResponse({ ok: true, result: data }, 200);
  }

  if (action !== "verify_certificate") {
    await enforceTimingFloor(startedAt);
    return jsonResponse({ ok: false, error: "UNSUPPORTED_ACTION" }, 400);
  }

  const certificateCode = (payload.certificate_code ?? "").trim().toUpperCase();
  const sha256Seal = (payload.sha256_seal ?? "").trim().toLowerCase();

  if (certificateCode.length < 4 || certificateCode.length > 64) {
    await enforceTimingFloor(startedAt);
    return jsonResponse({
      ok: false,
      verified: false,
      verdict: "INVALID_CERTIFICATE_CODE",
      standard: "ABNT NBR 5674 / Lei 8.245/1991",
    }, 400);
  }

  if (sha256Seal && !/^[0-9a-f]{16,64}$/.test(sha256Seal)) {
    await enforceTimingFloor(startedAt);
    return jsonResponse({
      ok: false,
      verified: false,
      verdict: "INVALID_SHA256_FORMAT",
      standard: "ABNT NBR 5674 / Lei 8.245/1991",
    }, 400);
  }

  const { data, error } = await supabaseAdmin.rpc(
    "verify_abnt_passport_certificate",
    {
      p_certificate_code: certificateCode,
      p_sha256_seal: sha256Seal || null,
    },
  );

  await enforceTimingFloor(startedAt);
  if (error) {
    return jsonResponse({ ok: false, error: "VERIFICATION_UNAVAILABLE" }, 500);
  }

  return jsonResponse({
    ok: true,
    gateway: "Desperrengue B2B Property Passport Verifier v2.42.0",
    audit: data,
  }, 200);
});
