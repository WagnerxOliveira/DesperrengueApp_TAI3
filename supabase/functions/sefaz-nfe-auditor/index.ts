// Edge Function: sefaz-nfe-auditor (PR-02 — Auditoria Assíncrona SEFAZ Fase 1 & Fase 2 > 26h)
//
// Worker autenticado para execução via `pg_cron` (a cada 30 min / 1h):
//   1. Autentica chamadas exclusivamente via `x-webhook-secret` / `Authorization: Bearer`
//      em tempo constante (`WEBHOOK_SECRET`, `SEFAZ_AUDITOR_SECRET`, `KYC_WEBHOOK_SECRET`,
//      `SUPABASE_KYC_WEBHOOK_SECRET` ou `SUPABASE_SERVICE_ROLE_KEY`).
//   2. Seleciona comprovantes fiscais eletrônicos em `public.job_fiscal_documents`:
//      - Fase 1: `verification_status = 'PENDING_SEFAZ'` com `access_key_44` preenchida;
//      - Fase 2 (Anti-Estorno de Balcão): notas com `created_at <= now() - interval '26 hours'`
//        e `clawback_triggered = false`, verificando se houve cancelamento extemporâneo na SEFAZ
//        após o prazo regulamentar de 24h da NF-e.
//   3. Invoca `public.audit_sefaz_phase2_cancellation_and_clawback(p_document_id, p_sefaz_status_recheck)`
//      passando o código numérico `cStat` (`100` autorizada, `101` cancelada, `110` denegada,
//      `217` inexistente, `999` chave inválida Mod-11), debitando atomicamente o Clawback de 15%
//      do prestador infrator e gravando prova WORM.

import { createClient } from "@supabase/supabase-js";

const SUPABASE_URL = (Deno.env.get("SUPABASE_URL") ?? "").trim();
const SERVICE_ROLE_KEY = (Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "").trim();
const SEFAZ_CONSULTA_URL = (
  Deno.env.get("SEFAZ_CONSULTA_NFE_URL") ??
  Deno.env.get("SEFAZ_API_URL") ??
  ""
).trim();
const SEFAZ_BEARER_TOKEN = (
  Deno.env.get("SEFAZ_SERPRO_BEARER_TOKEN") ??
  Deno.env.get("SEFAZ_API_TOKEN") ??
  ""
).trim();

const CONFIGURED_SECRETS = [
  Deno.env.get("WEBHOOK_SECRET") ?? "",
  Deno.env.get("SEFAZ_AUDITOR_SECRET") ?? "",
  Deno.env.get("KYC_WEBHOOK_SECRET") ?? "",
  Deno.env.get("SUPABASE_KYC_WEBHOOK_SECRET") ?? "",
].map((s) => s.trim()).filter((s) => s.length > 0);

const HTTP_TIMEOUT_MS = 15_000;

const HEADERS: Record<string, string> = {
  "Content-Type": "application/json; charset=utf-8",
  "Cache-Control": "no-store, no-cache, must-revalidate, max-age=0",
  "X-Content-Type-Options": "nosniff",
};

const supabaseAdmin = SUPABASE_URL && SERVICE_ROLE_KEY
  ? createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  })
  : null;

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: HEADERS });
}

function safeEqual(a: string, b: string): boolean {
  const enc = new TextEncoder();
  const x = enc.encode(a);
  const y = enc.encode(b);
  let diff = x.length ^ y.length;
  for (let i = 0; i < Math.max(x.length, y.length); i++) {
    diff |= (x[i] ?? 0) ^ (y[i] ?? 0);
  }
  return diff === 0;
}

export function validateNfeKey44Mod11(rawKey: string | null | undefined): boolean {
  const digits = (rawKey ?? "").replace(/\D/g, "");
  if (digits.length !== 44 || /^(\d)\1{43}$/.test(digits)) return false;
  let sum = 0;
  let weight = 2;
  for (let i = 42; i >= 0; i--) {
    sum += Number(digits[i]) * weight;
    weight = weight === 9 ? 2 : weight + 1;
  }
  const rem = sum % 11;
  const dv = rem === 0 || rem === 1 ? 0 : 11 - rem;
  return Number(digits[43]) === dv;
}

type SefazVerdict =
  | { kind: "AUTHORIZED"; cStat: 100 }
  | { kind: "CANCELLED"; cStat: 101 }
  | { kind: "DENIED"; cStat: 110 }
  | { kind: "NOT_FOUND"; cStat: 217 }
  | { kind: "UNAVAILABLE"; cStat: 0 };

function mapSefazCodeToVerdict(cStatRaw: unknown, situacaoRaw: unknown): SefazVerdict {
  const cStat = String(cStatRaw ?? "").trim();
  const sit = String(situacaoRaw ?? "").trim().toUpperCase();
  if (cStat === "100" || cStat === "150" || sit === "AUTORIZADA" || sit === "AUTHORIZED") {
    return { kind: "AUTHORIZED", cStat: 100 };
  }
  if (
    cStat === "101" ||
    cStat === "151" ||
    cStat === "155" ||
    sit === "CANCELADA" ||
    sit === "CANCELLED"
  ) {
    return { kind: "CANCELLED", cStat: 101 };
  }
  if (
    cStat === "110" ||
    cStat === "301" ||
    cStat === "302" ||
    sit === "DENEGADA" ||
    sit === "DENIED"
  ) {
    return { kind: "DENIED", cStat: 110 };
  }
  if (cStat === "217" || sit === "INEXISTENTE" || sit === "NOT_FOUND") {
    return { kind: "NOT_FOUND", cStat: 217 };
  }
  return { kind: "UNAVAILABLE", cStat: 0 };
}

async function queryExternalSefazStatus(accessKey44: string): Promise<SefazVerdict> {
  if (!SEFAZ_CONSULTA_URL || !SEFAZ_BEARER_TOKEN) {
    return { kind: "UNAVAILABLE", cStat: 0 };
  }
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), HTTP_TIMEOUT_MS);
  try {
    const base = SEFAZ_CONSULTA_URL.replace(/\/+$/, "");
    const resp = await fetch(`${base}/${encodeURIComponent(accessKey44)}`, {
      method: "GET",
      headers: {
        "Accept": "application/json",
        "Authorization": `Bearer ${SEFAZ_BEARER_TOKEN}`,
      },
      signal: controller.signal,
    });
    if (resp.status === 404) return { kind: "NOT_FOUND", cStat: 217 };
    if (!resp.ok) return { kind: "UNAVAILABLE", cStat: 0 };
    const data = await resp.json().catch(() => ({})) as Record<string, unknown>;
    const prot = (data.protNFe && typeof data.protNFe === "object"
      ? (data.protNFe as Record<string, unknown>).infProt
      : null) as Record<string, unknown> | null;
    return mapSefazCodeToVerdict(
      prot?.cStat ?? data.cStat ?? data.codigo_status,
      data.situacao ?? data.status,
    );
  } catch {
    return { kind: "UNAVAILABLE", cStat: 0 };
  } finally {
    clearTimeout(timer);
  }
}

interface FiscalDocRow {
  id: string;
  job_id: string;
  fiscal_document_mode: string;
  access_key_44: string | null;
  verification_status: string;
  clawback_triggered: boolean;
  created_at: string;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== "POST") {
    return json({ error: "Method not allowed" }, 405);
  }
  if (!supabaseAdmin) {
    return json({ error: "Auditor fiscal indisponível." }, 503);
  }

  const providedSecret = (req.headers.get("x-webhook-secret") ?? "").trim();
  const authHeader = (req.headers.get("authorization") ?? "").trim();
  const bearer = authHeader.toLowerCase().startsWith("bearer ")
    ? authHeader.slice(7).trim()
    : "";

  let authorized = Boolean(SERVICE_ROLE_KEY && bearer) && safeEqual(bearer, SERVICE_ROLE_KEY);
  for (const sec of CONFIGURED_SECRETS) {
    if (providedSecret && safeEqual(providedSecret, sec)) authorized = true;
    if (bearer && safeEqual(bearer, sec)) authorized = true;
  }
  if (!authorized) {
    return json({ error: "Unauthorized" }, 401);
  }

  const body = await req.json().catch(() => ({}));
  const rawLimit = Number(body?.limit ?? body?.batch_limit ?? 40);
  const batchLimit = Math.min(100, Math.max(1, Number.isFinite(rawLimit) ? rawLimit : 40));
  const threshold26hIso = new Date(Date.now() - 26 * 3_600_000).toISOString();

  const { data: pendingPhase1, error: err1 } = await supabaseAdmin
    .from("job_fiscal_documents")
    .select(
      "id, job_id, fiscal_document_mode, access_key_44, verification_status, clawback_triggered, created_at",
    )
    .eq("verification_status", "PENDING_SEFAZ")
    .eq("clawback_triggered", false)
    .not("access_key_44", "is", null)
    .order("created_at", { ascending: true })
    .limit(batchLimit);

  const { data: duePhase2, error: err2 } = await supabaseAdmin
    .from("job_fiscal_documents")
    .select(
      "id, job_id, fiscal_document_mode, access_key_44, verification_status, clawback_triggered, created_at",
    )
    .in("verification_status", ["VERIFIED_SEFAZ", "PENDING_SEFAZ"])
    .eq("clawback_triggered", false)
    .not("access_key_44", "is", null)
    .lte("created_at", threshold26hIso)
    .order("created_at", { ascending: true })
    .limit(batchLimit);

  if (err1 || err2) {
    console.error("[sefaz-nfe-auditor] query error", err1?.code ?? err2?.code);
    return json({ error: "Falha ao consultar fila de auditoria fiscal." }, 500);
  }

  const mergedMap = new Map<string, FiscalDocRow>();
  for (const row of [...(pendingPhase1 ?? []), ...(duePhase2 ?? [])]) {
    const r = row as FiscalDocRow;
    if (r?.id) mergedMap.set(r.id, r);
  }

  let authorizedCount = 0;
  let clawbackCount = 0;
  let deferredCount = 0;

  for (const doc of mergedMap.values()) {
    const keyClean = (doc.access_key_44 ?? "").replace(/\D/g, "");
    if (!validateNfeKey44Mod11(keyClean)) {
      const { error: cbErr } = await supabaseAdmin.rpc(
        "audit_sefaz_phase2_cancellation_and_clawback",
        {
          p_document_id: doc.id,
          p_sefaz_status_recheck: 999,
        },
      );
      if (!cbErr) clawbackCount++;
      continue;
    }

    const verdict = await queryExternalSefazStatus(keyClean);
    if (verdict.kind === "UNAVAILABLE") {
      deferredCount++;
      continue;
    }

    if (verdict.kind === "AUTHORIZED") {
      const { error: okErr } = await supabaseAdmin.rpc(
        "audit_sefaz_phase2_cancellation_and_clawback",
        {
          p_document_id: doc.id,
          p_sefaz_status_recheck: 100,
        },
      );
      if (!okErr) authorizedCount++;
      continue;
    }

    const { error: clawErr } = await supabaseAdmin.rpc(
      "audit_sefaz_phase2_cancellation_and_clawback",
      {
        p_document_id: doc.id,
        p_sefaz_status_recheck: verdict.cStat,
      },
    );
    if (!clawErr) {
      clawbackCount++;
    }
  }

  return json({
    ok: true,
    gateway_configured: Boolean(SEFAZ_CONSULTA_URL && SEFAZ_BEARER_TOKEN),
    scanned: mergedMap.size,
    authorized: authorizedCount,
    clawbacks_triggered: clawbackCount,
    deferred_pending_gateway: deferredCount,
  });
});
