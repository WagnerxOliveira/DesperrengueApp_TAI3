// Edge Function: asaas-pix-bridge (PR-01 — Conta Mestre Única SLU + Mandato Art. 653 CC / CPC 47)
//
// Ponte de Liquidação PIX Real sobre Conta Mestre única da SLU no Asaas (`/v3/payments` + `/v3/transfers`):
//   1. `action = "create_pix_charge"` (JWT do cliente): emite cobrança PIX dinâmica em `/v3/payments`,
//      obtém `payload` (Copia e Cola) + `encodedImage` (QR Code) em `/v3/payments/{id}/pixQrCode` e
//      vincula atomicamente em `public.pix_topups` (`client_id`) via `service_bind_asaas_topup_charge`.
//   2. Webhook Inbound Asaas (`asaas-access-token` validado em tempo constante): processa de forma
//      idempotente `PAYMENT_RECEIVED` / `PAYMENT_CONFIRMED` invocando `public.confirm_topup`, e
//      `TRANSFER_DONE` / `TRANSFER_FAILED` / `TRANSFER_CANCELLED` invocando
//      `public.service_finalize_withdrawal_transfer`.
//   3. `action = "dispatch_provider_withdrawal"` (JWT do prestador ou worker autenticado): recupera
//      via `service_get_withdrawal_dispatch_context` o documento destino CPF (11 dígitos) ou CNPJ MEI
//      (14 dígitos) validado no cofre privado `private.withdrawal_settlement_targets`, confere ausência
//      de disputas abertas e dispara `/v3/transfers` com `externalReference = "WD:<withdrawal_id>"` —
//      autorizado de forma síncrona em < 50ms por `asaas-webhook-guard`.

import { createClient } from "@supabase/supabase-js";

const SUPABASE_URL = (Deno.env.get("SUPABASE_URL") ?? "").trim();
const SERVICE_ROLE_KEY = (Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "").trim();
const ASAAS_ENV = (Deno.env.get("ASAAS_ENV") ?? "production").trim().toLowerCase();
const ASAAS_PROD_KEY = (Deno.env.get("ASAAS_PRODUCTION_API_KEY") ?? "").trim();
const ASAAS_SANDBOX_KEY = (Deno.env.get("ASAAS_SANDBOX_API_KEY") ?? "").trim();
const ASAAS_WEBHOOK_TOKEN = (Deno.env.get("ASAAS_WEBHOOK_ACCESS_TOKEN") ?? "").trim();
const PIX_WEBHOOK_SECRET = (Deno.env.get("PIX_WEBHOOK_SECRET") ?? "").trim();
const INTERNAL_WEBHOOK_SECRET = (Deno.env.get("WEBHOOK_SECRET") ?? "").trim();

const ASAAS_BASE_URL = ASAAS_ENV === "sandbox"
  ? "https://sandbox.asaas.com/v3"
  : "https://api.asaas.com/v3";

const ACTIVE_ASAAS_KEY = ASAAS_ENV === "sandbox" ? ASAAS_SANDBOX_KEY : ASAAS_PROD_KEY;
const HTTP_TIMEOUT_MS = 20_000;

const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, asaas-access-token, x-webhook-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Cache-Control": "no-store, no-cache, must-revalidate, max-age=0",
  "X-Content-Type-Options": "nosniff",
  "Content-Type": "application/json; charset=utf-8",
};

const supabaseAdmin = SUPABASE_URL && SERVICE_ROLE_KEY
  ? createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  })
  : null;

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: CORS_HEADERS });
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

function digitsOnly(raw: string | null | undefined): string {
  return (raw ?? "").replace(/\D/g, "");
}

function validateCpfMod11(raw: string): boolean {
  const d = digitsOnly(raw);
  if (d.length !== 11 || /^(\d)\1{10}$/.test(d)) return false;
  for (const idx of [9, 10]) {
    let sum = 0;
    for (let i = 0; i < idx; i++) sum += Number(d[i]) * (idx + 1 - i);
    const rem = (sum * 10) % 11;
    const dv = rem === 10 ? 0 : rem;
    if (Number(d[idx]) !== dv) return false;
  }
  return true;
}

function validateCnpjMod11(raw: string): boolean {
  const d = digitsOnly(raw);
  if (d.length !== 14 || /^(\d)\1{13}$/.test(d)) return false;
  const w1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  const w2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  let s1 = 0;
  for (let i = 0; i < 12; i++) s1 += Number(d[i]) * w1[i];
  const r1 = s1 % 11;
  if (Number(d[12]) !== (r1 < 2 ? 0 : 11 - r1)) return false;
  let s2 = 0;
  for (let i = 0; i < 13; i++) s2 += Number(d[i]) * w2[i];
  const r2 = s2 % 11;
  return Number(d[13]) === (r2 < 2 ? 0 : 11 - r2);
}

async function callAsaasApi(
  path: string,
  init: { method: "GET" | "POST"; body?: Record<string, unknown> },
): Promise<{ ok: boolean; status: number; data: Record<string, unknown> }> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), HTTP_TIMEOUT_MS);
  try {
    const resp = await fetch(`${ASAAS_BASE_URL}${path}`, {
      method: init.method,
      headers: {
        "Content-Type": "application/json",
        "accept": "application/json",
        "access_token": ACTIVE_ASAAS_KEY,
        "User-Agent": "Desperrengue-SLU-Treasury/2.41.0",
      },
      body: init.body ? JSON.stringify(init.body) : undefined,
      signal: controller.signal,
    });
    const parsed = await resp.json().catch(() => ({}));
    return {
      ok: resp.ok,
      status: resp.status,
      data: parsed && typeof parsed === "object" ? (parsed as Record<string, unknown>) : {},
    };
  } finally {
    clearTimeout(timer);
  }
}

async function ensureAsaasCustomerId(params: {
  name: string;
  email?: string;
  cpfCnpjDigits?: string;
  externalRef: string;
}): Promise<string> {
  if (params.cpfCnpjDigits) {
    const lookup = await callAsaasApi(
      `/customers?cpfCnpj=${encodeURIComponent(params.cpfCnpjDigits)}&limit=1`,
      { method: "GET" },
    );
    const list = Array.isArray(lookup.data.data)
      ? (lookup.data.data as Array<Record<string, unknown>>)
      : [];
    const existingId = typeof list[0]?.id === "string" ? list[0].id.trim() : "";
    if (existingId) return existingId;
  }

  const created = await callAsaasApi("/customers", {
    method: "POST",
    body: {
      name: params.name || "Cliente Desperrengue",
      ...(params.email ? { email: params.email } : {}),
      ...(params.cpfCnpjDigits ? { cpfCnpj: params.cpfCnpjDigits } : {}),
      externalReference: params.externalRef,
      notificationDisabled: true,
    },
  });
  const customerId = typeof created.data.id === "string" ? created.data.id.trim() : "";
  if (!created.ok || !customerId) {
    throw new Error("ERR_ASAAS_CUSTOMER_CREATE_FAILED");
  }
  return customerId;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }
  if (req.method !== "POST") {
    return json({ error: "Method not allowed" }, 405);
  }
  if (!supabaseAdmin) {
    return json({ error: "Serviço de liquidação temporariamente indisponível." }, 503);
  }

  const incomingAsaasToken = (req.headers.get("asaas-access-token") ?? "").trim();
  const incomingWebhookSecret = (req.headers.get("x-webhook-secret") ?? "").trim();

  const bodyRaw = await req.json().catch(() => null);
  if (!bodyRaw || typeof bodyRaw !== "object" || Array.isArray(bodyRaw)) {
    return json({ error: "JSON inválido." }, 400);
  }
  const body = bodyRaw as Record<string, unknown>;
  const action = typeof body.action === "string" ? body.action.trim() : "";
  const eventType = typeof body.event === "string" ? body.event.trim().toUpperCase() : "";

  // ===========================================================================
  // 1. MODO WEBHOOK INBOUND ASAAS (Confirmação Idempotente de Cobrança / Saque)
  //    Roteado apenas quando vier `asaas-access-token` ou payload de evento
  //    de gateway sem `action` (impedindo colisão com workers internos que
  //    usam `x-webhook-secret: WEBHOOK_SECRET` + `action`).
  // ===========================================================================
  if (Boolean(incomingAsaasToken) || (Boolean(eventType) && !action)) {
    const validAsaas = ASAAS_WEBHOOK_TOKEN.length >= 32 &&
      Boolean(incomingAsaasToken) &&
      (!ASAAS_PROD_KEY || !safeEqual(ASAAS_WEBHOOK_TOKEN, ASAAS_PROD_KEY)) &&
      (!ASAAS_SANDBOX_KEY || !safeEqual(ASAAS_WEBHOOK_TOKEN, ASAAS_SANDBOX_KEY)) &&
      safeEqual(incomingAsaasToken, ASAAS_WEBHOOK_TOKEN);
    const validPixSecret = PIX_WEBHOOK_SECRET.length >= 16 &&
      Boolean(incomingWebhookSecret) &&
      safeEqual(incomingWebhookSecret, PIX_WEBHOOK_SECRET);

    if (!validAsaas && !validPixSecret) {
      return json({ error: "Credencial de webhook inválida." }, 401);
    }

    if (eventType === "PAYMENT_RECEIVED" || eventType === "PAYMENT_CONFIRMED") {
      const payment = (body.payment && typeof body.payment === "object"
        ? body.payment
        : {}) as Record<string, unknown>;
      const paymentId = String(payment.id ?? "").trim();
      const rawValue = Number(payment.value ?? 0);
      const amountCents = Number.isFinite(rawValue) && rawValue > 0
        ? Math.round(rawValue * 100)
        : 0;
      let txid = String(payment.externalReference ?? "").trim();

      if (!/^DSP[0-9A-F]{22}$/.test(txid) && paymentId) {
        const { data: topupRow } = await supabaseAdmin
          .from("pix_topups")
          .select("txid")
          .eq("asaas_payment_id", paymentId)
          .maybeSingle();
        txid = String(topupRow?.txid ?? "").trim();
      }

      if (!/^DSP[0-9A-F]{22}$/.test(txid) || amountCents <= 0) {
        return json({ ok: true, ignored: "unrelated_or_missing_txid" });
      }

      const { data, error } = await supabaseAdmin.rpc("confirm_topup", {
        p_txid: txid,
        p_amount_cents: amountCents,
        p_provider_ref: (paymentId || "asaas_pix").slice(0, 80),
      });
      if (error) {
        console.error("[asaas-pix-bridge] confirm_topup error", error.code);
        return json({ error: "Não foi possível confirmar a recarga." }, 409);
      }
      return json({ ok: true, event: eventType, confirmed: data });
    }

    if (
      eventType === "TRANSFER_DONE" ||
      eventType === "TRANSFER_FAILED" ||
      eventType === "TRANSFER_CANCELLED"
    ) {
      const transfer = (body.transfer && typeof body.transfer === "object"
        ? body.transfer
        : {}) as Record<string, unknown>;
      const extRef = String(transfer.externalReference ?? "").trim();
      const transferId = String(transfer.id ?? "").trim();
      if (
        extRef.toUpperCase().startsWith("WD:") &&
        /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(extRef.slice(3))
      ) {
        const withdrawalId = extRef.slice(3);
        const succeeded = eventType === "TRANSFER_DONE";
        const failReason = String(transfer.failReason ?? eventType).slice(0, 240);
        const { data, error } = await supabaseAdmin.rpc("service_finalize_withdrawal_transfer", {
          p_withdrawal_id: withdrawalId,
          p_succeeded: succeeded,
          p_asaas_transfer_id: transferId || null,
          p_failure_reason: succeeded ? null : failReason,
        });
        if (error) {
          console.error("[asaas-pix-bridge] finalize_withdrawal error", error.code);
          return json({ error: "Falha ao atualizar status do saque." }, 409);
        }
        return json({ ok: true, event: eventType, withdrawal: data });
      }
      return json({ ok: true, ignored: "non_provider_transfer" });
    }

    return json({ ok: true, ignored: eventType || "unknown_event" });
  }

  // ===========================================================================
  // 2. AÇÕES AUTENTICADAS (Criação de Cobrança PIX / Disparo de Saque D+N)
  // ===========================================================================
  if (!ACTIVE_ASAAS_KEY) {
    return json(
      {
        error: "Integração bancária Asaas ainda não habilitada neste ambiente.",
        code: "ERR_ASAAS_KEY_MISSING",
      },
      503,
    );
  }

  const authHeader = (req.headers.get("authorization") ?? "").trim();
  const bearer = authHeader.toLowerCase().startsWith("bearer ")
    ? authHeader.slice(7).trim()
    : "";
  const isInternalWorker = (Boolean(INTERNAL_WEBHOOK_SECRET && incomingWebhookSecret) &&
      safeEqual(incomingWebhookSecret, INTERNAL_WEBHOOK_SECRET)) ||
    (Boolean(INTERNAL_WEBHOOK_SECRET && bearer) &&
      safeEqual(bearer, INTERNAL_WEBHOOK_SECRET)) ||
    (Boolean(SERVICE_ROLE_KEY && bearer) && safeEqual(bearer, SERVICE_ROLE_KEY));

  let callerUserId: string | null = null;
  let callerEmail: string | undefined;
  if (!isInternalWorker) {
    if (!bearer) return json({ error: "Sessão expirada." }, 401);
    const { data: authRes, error: authErr } = await supabaseAdmin.auth.getUser(bearer);
    if (authErr || !authRes?.user?.id) {
      return json({ error: "Sessão inválida." }, 401);
    }
    callerUserId = authRes.user.id;
    callerEmail = authRes.user.email ?? undefined;
  }

  if (action === "create_pix_charge") {
    if (!callerUserId) {
      return json({ error: "Autenticação do titular obrigatória." }, 401);
    }
    const topupId = String(body.topup_id ?? "").trim();
    const cpfRaw = digitsOnly(String(body.payer_cpf_cnpj ?? ""));
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(topupId)) {
      return json({ error: "Identificador de recarga inválido." }, 400);
    }
    if (
      cpfRaw &&
      !(cpfRaw.length === 11 ? validateCpfMod11(cpfRaw) : validateCnpjMod11(cpfRaw))
    ) {
      return json({ error: "CPF/CNPJ do pagador inválido." }, 400);
    }

    const { data: topup, error: topupErr } = await supabaseAdmin
      .from("pix_topups")
      .select(
        "id, client_id, amount_cents, txid, status, asaas_payment_id, brcode, qr_code_base64",
      )
      .eq("id", topupId)
      .eq("client_id", callerUserId)
      .maybeSingle();

    if (topupErr || !topup) {
      return json({ error: "Cobrança PIX não encontrada." }, 404);
    }
    if (topup.status !== "pending") {
      return json({ error: "Esta cobrança PIX não está mais pendente." }, 409);
    }
    if (topup.asaas_payment_id && topup.brcode) {
      return json({
        ok: true,
        topup_id: topup.id,
        asaas_payment_id: topup.asaas_payment_id,
        brcode: topup.brcode,
        qr_code_base64: topup.qr_code_base64 ?? null,
      });
    }

    const { data: prof } = await supabaseAdmin
      .from("profiles")
      .select("full_name, verified_full_name")
      .eq("id", callerUserId)
      .maybeSingle();

    try {
      const customerId = await ensureAsaasCustomerId({
        name: String(prof?.verified_full_name || prof?.full_name || "Cliente Desperrengue"),
        email: callerEmail,
        cpfCnpjDigits: cpfRaw || undefined,
        externalRef: `USR:${callerUserId}`,
      });

      const dueDateIso = new Date(Date.now() + 86_400_000).toISOString().slice(0, 10);
      const valueBrl = Number((Number(topup.amount_cents) / 100).toFixed(2));

      const paymentRes = await callAsaasApi("/payments", {
        method: "POST",
        body: {
          customer: customerId,
          billingType: "PIX",
          value: valueBrl,
          dueDate: dueDateIso,
          externalReference: topup.txid,
          description:
            `Custodia Vinculada Desperrengue (${topup.txid}) - Mandato Art. 653 CC`,
        },
      });

      const asaasPaymentId = typeof paymentRes.data.id === "string"
        ? paymentRes.data.id.trim()
        : "";
      if (!paymentRes.ok || !asaasPaymentId) {
        return json({ error: "Não foi possível gerar o QR Code PIX no gateway." }, 502);
      }

      const qrRes = await callAsaasApi(`/payments/${asaasPaymentId}/pixQrCode`, {
        method: "GET",
      });
      const payloadBrcode = typeof qrRes.data.payload === "string"
        ? qrRes.data.payload.trim()
        : "";
      const encodedImage = typeof qrRes.data.encodedImage === "string"
        ? qrRes.data.encodedImage.trim()
        : null;
      if (!qrRes.ok || !payloadBrcode) {
        return json({ error: "Não foi possível obter o código PIX Copia e Cola." }, 502);
      }

      const { data: updatedTopup, error: bindErr } = await supabaseAdmin.rpc(
        "service_bind_asaas_topup_charge",
        {
          p_topup_id: topup.id,
          p_asaas_payment_id: asaasPaymentId,
          p_brcode: payloadBrcode,
          p_qr_code_base64: encodedImage,
          p_invoice_url: typeof paymentRes.data.invoiceUrl === "string"
            ? paymentRes.data.invoiceUrl
            : null,
        },
      );
      if (bindErr) {
        return json({ error: "Falha ao registrar cobrança PIX no livro-razão." }, 500);
      }

      return json({
        ok: true,
        topup: updatedTopup,
        asaas_payment_id: asaasPaymentId,
        brcode: payloadBrcode,
        qr_code_base64: encodedImage,
      });
    } catch (err) {
      console.error(
        "[asaas-pix-bridge] create_pix_charge",
        err instanceof Error ? err.message : "err",
      );
      return json({ error: "Falha temporária na comunicação com o liquidante PIX." }, 502);
    }
  }

  if (action === "dispatch_provider_withdrawal") {
    const withdrawalId = String(body.withdrawal_id ?? "").trim();
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(withdrawalId)) {
      return json({ error: "Identificador de saque inválido." }, 400);
    }

    const fallbackKeyRaw = typeof body.pix_key === "string" ? body.pix_key.trim() : null;
    const { data: ctxRaw, error: ctxErr } = await supabaseAdmin.rpc(
      "service_get_withdrawal_dispatch_context",
      {
        p_withdrawal_id: withdrawalId,
        p_fallback_key: fallbackKeyRaw,
      },
    );

    if (ctxErr || !ctxRaw || typeof ctxRaw !== "object") {
      if (ctxErr?.code === "P0002") {
        return json({ error: "Solicitação de saque não encontrada." }, 404);
      }
      if (ctxErr?.code === "42501" || ctxErr?.code === "P0001") {
        return json(
          { error: "Chave PIX ausente ou divergente da titularidade CPF/CNPJ validada." },
          422,
        );
      }
      return json({ error: "Não foi possível carregar o contexto do saque." }, 500);
    }

    const wd = ctxRaw as Record<string, unknown>;
    const providerId = String(wd.provider_id ?? "");
    const wdStatus = String(wd.status ?? "");
    const existingTransferId = typeof wd.asaas_transfer_id === "string"
      ? wd.asaas_transfer_id.trim()
      : "";

    if (!isInternalWorker && providerId !== callerUserId) {
      return json({ error: "Acesso negado a este saque." }, 403);
    }
    if (wdStatus !== "pending") {
      return json({ ok: true, already_processed: true, status: wdStatus });
    }
    if (existingTransferId) {
      return json({ ok: true, asaas_transfer_id: existingTransferId, status: wdStatus });
    }
    if (wd.has_open_dispute === true) {
      return json({ error: "Repasse bloqueado por mediação em aberto (Circuit Breaker)." }, 409);
    }

    const keyType = String(wd.pix_key_type ?? "").toLowerCase();
    const keyDigits = digitsOnly(String(wd.target_doc_digits ?? ""));
    const validHolderDoc =
      (keyType === "cpf" && validateCpfMod11(keyDigits)) ||
      (keyType === "cnpj" && validateCnpjMod11(keyDigits));
    if (!validHolderDoc) {
      return json(
        {
          error:
            "Saque permitido exclusivamente para chave PIX CPF ou CNPJ MEI validada do mesmo titular.",
        },
        422,
      );
    }

    const transferRes = await callAsaasApi("/transfers", {
      method: "POST",
      body: {
        value: Number(Number(wd.amount).toFixed(2)),
        operationType: "PIX",
        pixAddressKey: keyDigits,
        pixAddressKeyType: keyType === "cnpj" ? "CNPJ" : "CPF",
        externalReference: `WD:${withdrawalId}`,
        description: "Repasse Liquido Prestador Desperrengue - Mandato Art. 653 CC",
      },
    });

    const transferId = typeof transferRes.data.id === "string"
      ? transferRes.data.id.trim()
      : "";
    if (!transferRes.ok || !transferId) {
      return json({ error: "Transferência PIX recusada ou pendente de conciliação." }, 502);
    }

    const asaasStatus = String(transferRes.data.status ?? "PENDING").toUpperCase();
    if (asaasStatus === "DONE") {
      await supabaseAdmin.rpc("service_finalize_withdrawal_transfer", {
        p_withdrawal_id: withdrawalId,
        p_succeeded: true,
        p_asaas_transfer_id: transferId,
      });
    } else {
      await supabaseAdmin
        .from("withdrawals")
        .update({ asaas_transfer_id: transferId })
        .eq("id", withdrawalId)
        .eq("status", "pending");
    }

    return json({
      ok: true,
      withdrawal_id: withdrawalId,
      asaas_transfer_id: transferId,
      transfer_status: asaasStatus,
    });
  }

  return json({ error: "Ação desconhecida." }, 400);
});
