// Edge Function: enviar-email-aprovacao
//
// Envia o e-mail oficial de aprovação (via Resend) para Clientes e Profissionais.
// O botão do e-mail "Confirmar e Ativar Minha Conta" aponta para a função
// `confirmar-email-aprovacao` com um TOKEN de uso único (256 bits, 72 h). O app só
// libera a conta depois que esse botão é tocado — nunca por ação do próprio app.
//
// Formas de invocação autorizadas:
//  1. Trigger/Webhook do banco com `x-webhook-secret` (APPROVED_PENDING_EMAIL);
//  2. App autenticado (`Authorization: Bearer <jwt>`) ao concluir o cadastro ou ao
//     tocar em "Reenviar e-mail de aprovação".
//
// Proteções: reserva atômica de envio (30 s, sem e-mails duplicados), só envia para
// quem realmente aguarda confirmação, token guardado apenas como hash SHA-256.
import { createClient } from "npm:@supabase/supabase-js@2";

const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY") ?? "";
const CONFIGURED_WEBHOOK_SECRETS = [
  Deno.env.get("WEBHOOK_SECRET") ?? "",
  Deno.env.get("KYC_WEBHOOK_SECRET") ?? "",
  Deno.env.get("SUPABASE_KYC_WEBHOOK_SECRET") ?? "",
].map((s) => s.trim()).filter((s) => s.length > 0);
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SERVICE_ROLE_KEY = (Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "").trim();
const FROM = (Deno.env.get("EMAIL_FROM") ?? "").trim() ||
  "Desperrengue <onboarding@desperrengue.tech>";
const TOKEN_TTL_HOURS = 72;
const MIN_INTERVAL_SECONDS = 30;

const supabaseAdmin = createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-webhook-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", ...CORS_HEADERS },
  });

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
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

function base64Url(bytes: Uint8Array): string {
  let bin = "";
  for (const b of bytes) bin += String.fromCharCode(b);
  return btoa(bin).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
}

async function sha256Hex(value: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(value),
  );
  return Array.from(new Uint8Array(digest))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

function formatDateBr(iso: string | null | undefined): string {
  const target = iso ? new Date(iso) : new Date(Date.now() + 90 * 86400000);
  const safe = Number.isNaN(target.getTime())
    ? new Date(Date.now() + 90 * 86400000)
    : target;
  return safe.toLocaleDateString("pt-BR", { timeZone: "America/Sao_Paulo" });
}

function buildHtml(params: {
  nome: string;
  roleMode: "client" | "provider";
  validUntilBr: string;
  confirmUrl: string;
}): string {
  const safeName = escapeHtml(params.nome);
  const safeDate = escapeHtml(params.validUntilBr);
  const safeUrl = escapeHtml(params.confirmUrl);
  const isProvider = params.roleMode === "provider";
  const badgeLabel = isProvider
    ? "CONTA DE PROFISSIONAL APROVADA"
    : "CONTA DE CLIENTE APROVADA";
  const leadParagraph = isProvider
    ? "Concluímos a verificação da sua identidade, documento oficial e Certidão Negativa da Polícia Federal. Seu cadastro de <strong>Profissional foi aprovado</strong>!"
    : "Concluímos a verificação da sua identidade, documento oficial e Certidão Negativa da Polícia Federal. Seu cadastro de <strong>Cliente foi aprovado</strong>!";
  const actionParagraph = isProvider
    ? "Falta só um passo: toque no botão abaixo para confirmar este e-mail. Sua conta de Profissional <strong>só é liberada depois dessa confirmação</strong>."
    : "Falta só um passo: toque no botão abaixo para confirmar este e-mail. Sua conta <strong>só é liberada depois dessa confirmação</strong>.";

  return `<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Confirme sua conta Desperrengue</title>
</head>
<body style="margin:0;padding:0;background:#F4F7FC;font-family:Inter,-apple-system,Segoe UI,Roboto,Helvetica,Arial,sans-serif;color:#0F172A;">
  <div style="max-width:600px;margin:32px auto;background:#FFFFFF;border-radius:20px;overflow:hidden;border:1px solid #DCE5F2;box-shadow:0 8px 30px rgba(15,23,42,0.06);">
    <div style="background:linear-gradient(135deg,#0B1F4D 0%,#1D4ED8 100%);padding:36px 28px;text-align:center;">
      <div style="display:inline-block;padding:6px 14px;border-radius:999px;background:rgba(16,185,129,0.2);border:1px solid rgba(52,211,153,0.45);color:#A7F3D0;font-size:12px;font-weight:700;letter-spacing:0.6px;margin-bottom:14px;">
        ✓ ${badgeLabel}
      </div>
      <h1 style="color:#FFFFFF;margin:0;font-size:26px;font-weight:800;letter-spacing:-0.4px;">Desperrengue</h1>
      <p style="color:#CBD5E1;margin:6px 0 0;font-size:14px;">Comunidade verificada · Segurança real em cada atendimento</p>
    </div>
    <div style="padding:32px 28px;">
      <h2 style="margin:0 0 14px;font-size:22px;color:#0F172A;letter-spacing:-0.3px;">Tudo pronto, ${safeName}!</h2>
      <p style="font-size:15px;line-height:1.65;color:#334155;margin:0 0 14px;">${leadParagraph}</p>
      <p style="font-size:15px;line-height:1.65;color:#334155;margin:0 0 24px;">${actionParagraph}</p>
      <div style="text-align:center;margin:28px 0;">
        <a href="${safeUrl}"
           style="background:#1D4ED8;color:#FFFFFF;text-decoration:none;padding:16px 32px;border-radius:14px;font-size:16px;font-weight:700;display:inline-block;box-shadow:0 6px 18px rgba(29,78,216,0.28);">
          Confirmar e Ativar Minha Conta
        </a>
      </div>
      <div style="background:#F0FDF4;border:1px solid #BBF7D0;border-radius:14px;padding:16px 18px;margin:24px 0;">
        <p style="margin:0 0 6px;font-size:13px;font-weight:700;color:#065F46;">
          🛡️ Validade oficial de segurança: 90 dias (até ${safeDate})
        </p>
        <p style="margin:0;font-size:13px;line-height:1.55;color:#047857;">
          Alinhada ao prazo da Certidão da Polícia Federal. Enviaremos lembretes por e-mail 15 e 5 dias antes do vencimento.
        </p>
      </div>
      <p style="font-size:13px;line-height:1.6;color:#64748B;margin:0 0 10px;">
        Este botão é pessoal, vale por ${TOKEN_TTL_HOURS} horas e só pode ser usado uma vez. Depois de tocar, volte ao aplicativo
        <strong>Desperrengue</strong>: ele libera sua conta automaticamente.
      </p>
      <p style="font-size:12px;line-height:1.6;color:#94A3B8;margin:0;word-break:break-all;">
        Se o botão não funcionar, copie e cole este endereço no navegador:<br />${safeUrl}
      </p>
    </div>
    <div style="text-align:center;padding:22px 24px;font-size:12px;color:#94A3B8;background:#F8FAFC;border-top:1px solid #E2E8F0;">
      Se você não solicitou este cadastro, ignore este e-mail ou fale com privacidade@desperrengue.com.br.<br />
      © 2026 Desperrengue. Todos os direitos reservados.
    </div>
  </div>
</body>
</html>`;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: CORS_HEADERS });
  }
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  try {
    const payload = await req.json().catch(() => ({}));
    const providedSecret = (req.headers.get("x-webhook-secret") ?? "").trim();
    const authHeader = (req.headers.get("authorization") ?? "").trim();
    const bearerCandidate = authHeader.toLowerCase().startsWith("bearer ")
      ? authHeader.slice(7).trim()
      : "";

    const matchesConfiguredWebhookSecret = (candidate: string): boolean => {
      if (!candidate) return false;
      let matched = false;
      for (const sec of CONFIGURED_WEBHOOK_SECRETS) {
        if (safeEqual(candidate, sec)) matched = true;
      }
      if (SERVICE_ROLE_KEY && safeEqual(candidate, SERVICE_ROLE_KEY)) {
        matched = true;
      }
      return matched;
    };

    const isWebhookOrServiceCall = matchesConfiguredWebhookSecret(providedSecret) ||
      (Boolean(payload?.record?.id) && matchesConfiguredWebhookSecret(bearerCandidate));

    let targetUserId: string | null = null;
    let requestedMode: "client" | "provider" | null = null;

    if (isWebhookOrServiceCall) {
      // Modo 1: trigger/webhook do banco (só o `id` do payload é usado)
      const record = payload?.record;
      if (!record || typeof record.id !== "string") {
        return json({ error: "Payload inválido." }, 400);
      }
      targetUserId = record.id;
      requestedMode = payload?.target_mode === "provider" ? "provider" : null;
    } else if (bearerCandidate) {
      // Modo 2: usuário autenticado no app
      const { data: userRes, error: userErr } = await supabaseAdmin.auth.getUser(bearerCandidate);
      if (userErr || !userRes?.user?.id) return json({ error: "Unauthorized" }, 401);
      targetUserId = userRes.user.id;
      requestedMode = payload?.target_mode === "provider" ? "provider" : "client";
    } else {
      return json({ error: "Unauthorized" }, 401);
    }

    const { data: profile, error: profErr } = await supabaseAdmin
      .from("profiles")
      .select(
        "id, full_name, verified_full_name, is_client, is_provider, client_kyc_status, liveness_verified, verification_status, approval_email_confirmed, kyc_expires_at, criminal_record_expires_at",
      )
      .eq("id", targetUserId)
      .maybeSingle();

    if (profErr || !profile) return json({ error: "Perfil não encontrado." }, 404);

    // Só envia para quem realmente aguarda confirmação (evita spam e reenvio indevido).
    const awaitingConfirmation = profile.approval_email_confirmed === false ||
      profile.verification_status === "APPROVED_PENDING_EMAIL";
    if (!awaitingConfirmation) {
      return json({ sent: false, reason: "already_confirmed" });
    }

    const isApproved = profile.client_kyc_status === "APPROVED" ||
      profile.liveness_verified === true ||
      profile.verification_status === "APPROVED_PENDING_EMAIL" ||
      profile.verification_status === "ACTIVE";
    if (!isApproved) {
      return json({ sent: false, reason: "not_approved" }, 409);
    }

    const { data: authData, error: authErr } = await supabaseAdmin.auth.admin.getUserById(
      targetUserId!,
    );
    if (authErr || !authData?.user?.email) {
      return json({ error: "E-mail do usuário não encontrado." }, 404);
    }

    if (!RESEND_API_KEY) {
      return json({ sent: false, error: "RESEND_API_KEY não configurada." }, 500);
    }

    // Reserva atômica: apenas UMA chamada dentro da janela envia o e-mail.
    const { data: claimed, error: claimErr } = await supabaseAdmin.rpc(
      "claim_approval_email_send_slot",
      { p_user_id: targetUserId, p_min_interval_seconds: MIN_INTERVAL_SECONDS },
    );
    if (claimErr) {
      console.error("claim_approval_email_send_slot", claimErr);
      return json({ sent: false, error: "Falha ao reservar o envio." }, 500);
    }
    if (claimed !== true) {
      return json({ sent: false, reason: "cooldown" });
    }

    const roleMode: "client" | "provider" = requestedMode ??
      (profile.is_provider && !profile.is_client ? "provider" : "client");

    const rawToken = base64Url(crypto.getRandomValues(new Uint8Array(32)));
    const { error: issueErr } = await supabaseAdmin.rpc("issue_approval_email_token", {
      p_user_id: targetUserId,
      p_token_hash: await sha256Hex(rawToken),
      p_target_mode: roleMode,
      p_ttl_hours: TOKEN_TTL_HOURS,
    });
    if (issueErr) {
      console.error("issue_approval_email_token", issueErr);
      await supabaseAdmin.from("profiles").update({ approval_email_sent_at: null }).eq("id", targetUserId);
      return json({ sent: false, error: "Falha ao gerar o link de ativação." }, 500);
    }

    const confirmUrl = `${SUPABASE_URL}/functions/v1/confirmar-email-aprovacao?t=${rawToken}`;

    const rawName = (profile.verified_full_name || profile.full_name || "").trim();
    const firstName = rawName && !rawName.includes("@")
      ? rawName.split(/\s+/)[0]
      : (roleMode === "provider" ? "Profissional" : "Cliente");
    const niceName = firstName.length > 1
      ? firstName.charAt(0).toUpperCase() + firstName.slice(1).toLowerCase()
      : firstName;

    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${RESEND_API_KEY}`,
      },
      body: JSON.stringify({
        from: FROM,
        to: [authData.user.email],
        subject: "Confirme seu e-mail para ativar sua conta Desperrengue",
        html: buildHtml({
          nome: niceName,
          roleMode,
          validUntilBr: formatDateBr(profile.kyc_expires_at || profile.criminal_record_expires_at),
          confirmUrl,
        }),
      }),
    });

    const result = await res.json().catch(() => ({}));
    if (!res.ok) {
      console.error("Resend error", res.status, result);
      await supabaseAdmin.from("profiles").update({ approval_email_sent_at: null }).eq("id", targetUserId);
      return json({ sent: false, success: false, error: "Falha ao enviar e-mail." }, 502);
    }

    return json({ sent: true, success: true, id: result?.id, roleMode });
  } catch (error) {
    console.error("enviar-email-aprovacao", error);
    const message = error instanceof Error ? error.message : "Erro desconhecido";
    return json({ sent: false, error: message }, 400);
  }
});
