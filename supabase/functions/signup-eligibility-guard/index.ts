// Edge Function: signup-eligibility-guard
//
// Escudo Zero-Trust de Elegibilidade de Cadastro & Cerimônia Anti-Takeover Sombra
// (Anti-GoTrue Silent Obfuscation & Anti-Enumeration Side-Channel Guard):
//   1. `precheck` (padrão retrocompatível): recebe `POST { email: string, client_nonce?: string }`,
//      extrai IP real (`x-forwarded-for` -> `cf-connecting-ip` -> `'unknown'`) combinado com
//      `client_nonce` via `SHA-256`, invoca `public.service_evaluate_signup_email_guard` via
//      `service_role`, aplica piso temporal constante `>= 180ms` e retorna `{ status }` sem PII.
//   2. `initiate_shadow_signup` / `resend_shadow_signup_otp` / `verify_shadow_signup_otp`:
//      orquestra o cadastro público em `CEO_SHADOW_ONLY` sem jamais gravar `encrypted_password`
//      ou `public.profiles` antes da verificação criptográfica em tempo constante do OTP de
//      6 dígitos enviado com o template público padrão do Marketplace Desperrengue.

import { createClient } from "@supabase/supabase-js";

const SUPABASE_URL = (Deno.env.get("SUPABASE_URL") ?? "").trim();
const SUPABASE_SERVICE_ROLE_KEY = (Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "").trim();
const SUPABASE_ANON_KEY = (Deno.env.get("SUPABASE_ANON_KEY") ?? "").trim();
const RESEND_API_KEY = (Deno.env.get("RESEND_API_KEY") ?? "").trim();
const EMAIL_FROM =
  (Deno.env.get("EMAIL_FROM") ?? "").trim() ||
  "Desperrengue <onboarding@desperrengue.tech>";

const TIMING_FLOOR_MS = 180;
const UUID_V4_RE = /^[0-9a-fA-F-]{36}$/;

const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Cache-Control": "no-store, no-cache, must-revalidate, private, max-age=0",
  "X-Content-Type-Options": "nosniff",
  "Content-Type": "application/json; charset=utf-8",
};

type SignupEligibilityStatus =
  | "AVAILABLE"
  | "ALREADY_REGISTERED_CONFIRMED"
  | "PENDING_EMAIL_VERIFICATION"
  | "RATE_LIMITED";

const ALLOWED_STATUSES = new Set<SignupEligibilityStatus>([
  "AVAILABLE",
  "ALREADY_REGISTERED_CONFIRMED",
  "PENDING_EMAIL_VERIFICATION",
  "RATE_LIMITED",
]);

const supabaseAdmin =
  SUPABASE_URL.length > 0 && SUPABASE_SERVICE_ROLE_KEY.length > 0
    ? createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
        auth: {
          persistSession: false,
          autoRefreshToken: false,
          detectSessionInUrl: false,
        },
      })
    : null;

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: CORS_HEADERS,
  });
}

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

function bytesToHex(bytes: Uint8Array): string {
  let out = "";
  for (let i = 0; i < bytes.length; i++) {
    out += bytes[i]!.toString(16).padStart(2, "0");
  }
  return out;
}

async function sha256HexUtf8(input: string): Promise<string> {
  const encoded = new TextEncoder().encode(input);
  try {
    const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", encoded));
    const hex = bytesToHex(digest);
    digest.fill(0);
    return hex;
  } finally {
    encoded.fill(0);
  }
}

/** Gera código numérico de 6 dígitos via CSPRNG sem viés modular (rejection sampling). */
function generateCsprngSixDigitCode(): string {
  const buf = new Uint32Array(1);
  const limit = 4_294_000_000;
  while (true) {
    crypto.getRandomValues(buf);
    const val = buf[0]!;
    if (val < limit) {
      buf[0] = 0;
      return String(val % 1_000_000).padStart(6, "0");
    }
  }
}

function extractClientIp(req: Request): string {
  const xff = req.headers.get("x-forwarded-for");
  if (xff && xff.trim().length > 0) {
    const firstIp = xff.split(",")[0]?.trim();
    if (firstIp && firstIp.length <= 64) {
      return firstIp;
    }
  }
  const cfIp = req.headers.get("cf-connecting-ip")?.trim();
  if (cfIp && cfIp.length > 0 && cfIp.length <= 64) {
    return cfIp;
  }
  return "unknown";
}

function sanitizeClientNonce(rawNonce: unknown): string {
  if (typeof rawNonce !== "string") return "";
  return rawNonce.trim().replace(/[^A-Za-z0-9_\-:.]/g, "").slice(0, 64);
}

async function enforceConstantTimingFloor(startedAtMs: number, floorMs = TIMING_FLOOR_MS): Promise<void> {
  const elapsed = Date.now() - startedAtMs;
  const waitMs = Math.max(0, floorMs - elapsed);
  if (waitMs > 0) {
    await new Promise((resolve) => setTimeout(resolve, waitMs));
  }
}

function buildMarketplaceSignupOtpHtml(params: {
  firstName: string;
  otpCode: string;
}): string {
  const safeName = escapeHtml(params.firstName || "Olá");
  const safeOtp = escapeHtml(params.otpCode.replace(/\D/g, "").slice(0, 6));
  return `<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Confirme seu e-mail no Desperrengue</title>
</head>
<body style="margin:0;padding:0;background:#F4F7FC;font-family:Inter,-apple-system,Segoe UI,Roboto,Helvetica,Arial,sans-serif;color:#0F172A;">
  <div style="max-width:560px;margin:28px auto;background:#FFFFFF;border-radius:20px;overflow:hidden;border:1px solid #DCE5F2;box-shadow:0 8px 30px rgba(15,23,42,0.06);">
    <div style="background:linear-gradient(135deg,#0B1F4D 0%,#1D4ED8 100%);padding:32px 24px;text-align:center;">
      <h1 style="color:#FFFFFF;margin:0;font-size:24px;font-weight:800;letter-spacing:-0.3px;">Desperrengue</h1>
      <p style="color:#CBD5E1;margin:6px 0 0;font-size:13.5px;">Confirmação de e-mail para ativar seu cadastro</p>
    </div>
    <div style="padding:28px 24px;">
      <h2 style="margin:0 0 12px;font-size:20px;color:#0F172A;">Olá, ${safeName}!</h2>
      <p style="font-size:15px;line-height:1.6;color:#334155;margin:0 0 20px;">
        Use o código de 6 dígitos abaixo no aplicativo <strong>Desperrengue</strong> para confirmar seu e-mail e concluir a criação da sua conta:
      </p>
      <div style="margin:22px 0;padding:20px 16px;background:#F8FAFC;border:1.5px solid #BFDBFE;border-radius:16px;text-align:center;">
        <div style="display:inline-block;white-space:nowrap;word-break:keep-all;font-family:'SFMono-Regular',Consolas,'Roboto Mono',monospace;font-size:32px;font-weight:800;letter-spacing:6px;padding-left:6px;color:#1D4ED8;user-select:all;-webkit-user-select:all;">${safeOtp}</div>
        <div style="margin-top:10px;font-size:12.5px;color:#64748B;">
          Este código expira em <strong>10 minutos</strong> e vale para uma única verificação.
        </div>
      </div>
      <p style="font-size:13px;line-height:1.6;color:#64748B;margin:0;">
        Se você não solicitou este cadastro no Desperrengue, basta ignorar esta mensagem — nenhuma conta será ativada sem a confirmação deste código.
      </p>
    </div>
    <div style="text-align:center;padding:18px 24px;font-size:12px;color:#94A3B8;background:#F8FAFC;border-top:1px solid #E2E8F0;">
      © 2026 Desperrengue. Todos os direitos reservados.
    </div>
  </div>
</body>
</html>`;
}

async function sendMarketplaceSignupOtpEmail(params: {
  toEmail: string;
  fullName: string;
  otpCode: string;
  entityRefId: string;
}): Promise<boolean> {
  if (!RESEND_API_KEY) return false;
  const firstName = params.fullName.trim().split(/\s+/)[0] || "usuário";
  const html = buildMarketplaceSignupOtpHtml({
    firstName,
    otpCode: params.otpCode,
  });
  const text =
    `Desperrengue — Seu código de 6 dígitos para confirmar seu cadastro é: ${params.otpCode}. Este código expira em 10 minutos.`;
  const resp = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${RESEND_API_KEY}`,
      "Idempotency-Key": params.entityRefId,
    },
    body: JSON.stringify({
      from: EMAIL_FROM,
      to: [params.toEmail],
      subject: `Seu código de confirmação Desperrengue: ${params.otpCode}`,
      html,
      text,
      headers: {
        "X-Entity-Ref-ID": params.entityRefId,
      },
    }),
  });
  return resp.ok;
}

async function mintMarketplaceJwtSession(params: {
  email: string;
  password: string;
}): Promise<{ accessToken: string; refreshToken: string; expiresIn: number } | null> {
  if (!supabaseAdmin) return null;

  const clientKey = SUPABASE_ANON_KEY.length > 0 ? SUPABASE_ANON_KEY : SUPABASE_SERVICE_ROLE_KEY;
  const ephemeralClient = createClient(SUPABASE_URL, clientKey, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
      detectSessionInUrl: false,
    },
  });

  if (params.password.length > 0) {
    const { data: pwSignIn, error: pwErr } = await ephemeralClient.auth.signInWithPassword({
      email: params.email,
      password: params.password,
    });

    if (
      !pwErr &&
      pwSignIn?.session?.access_token &&
      pwSignIn?.session?.refresh_token
    ) {
      return {
        accessToken: pwSignIn.session.access_token,
        refreshToken: pwSignIn.session.refresh_token,
        expiresIn: pwSignIn.session.expires_in ?? 3600,
      };
    }
  }

  const { data: linkData, error: linkErr } = await supabaseAdmin.auth.admin.generateLink({
    type: "magiclink",
    email: params.email,
  });
  const tokenHash = linkData?.properties?.hashed_token ?? "";
  if (linkErr || !tokenHash) {
    return null;
  }

  const { data: verified, error: verifyErr } = await ephemeralClient.auth.verifyOtp({
    token_hash: tokenHash,
    type: "magiclink",
  });

  if (
    verifyErr ||
    !verified?.session?.access_token ||
    !verified?.session?.refresh_token
  ) {
    return null;
  }

  return {
    accessToken: verified.session.access_token,
    refreshToken: verified.session.refresh_token,
    expiresIn: verified.session.expires_in ?? 3600,
  };
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { status: 200, headers: CORS_HEADERS });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method Not Allowed" }, 405);
  }

  const startedAtMs = Date.now();

  try {
    if (!supabaseAdmin) {
      await enforceConstantTimingFloor(startedAtMs);
      return jsonResponse({ error: "Service unavailable" }, 503);
    }

    const rawText = await req.text();
    if (rawText.length > 4096) {
      await enforceConstantTimingFloor(startedAtMs);
      return jsonResponse({ status: "AVAILABLE" }, 200);
    }

    let payload: Record<string, unknown> = {};
    if (rawText.trim().length > 0) {
      try {
        const parsed = JSON.parse(rawText);
        if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
          payload = parsed as Record<string, unknown>;
        }
      } catch {
        await enforceConstantTimingFloor(startedAtMs);
        return jsonResponse({ status: "AVAILABLE" }, 200);
      }
    }

    const action = typeof payload.action === "string" && payload.action.trim().length > 0
      ? payload.action.trim().toLowerCase()
      : "precheck";

    const email = typeof payload.email === "string"
      ? payload.email.trim().toLowerCase().slice(0, 254)
      : "";
    const clientNonce = sanitizeClientNonce(payload.client_nonce);
    const clientIp = extractClientIp(req);
    const sessionKey = await sha256HexUtf8(`DSP_SIGNUP_GUARD_V1|${clientIp}|${clientNonce}`);
    const ipKey = await sha256HexUtf8(`DSP_SIGNUP_GUARD_IP_V1|${clientIp}`);
    const rateKey = `${sessionKey}.${ipKey}`;

    // -------------------------------------------------------------------------
    // Ação 1 (padrão retrocompatível): `precheck`
    // -------------------------------------------------------------------------
    if (action === "precheck") {
      const { data, error } = await supabaseAdmin.rpc("service_evaluate_signup_email_guard", {
        p_email: email,
        p_rate_key: rateKey,
      });

      await enforceConstantTimingFloor(startedAtMs);

      if (error) {
        return jsonResponse({ error: "Guard evaluation unavailable" }, 503);
      }

      const rawStatus =
        data && typeof data === "object" && "status" in (data as Record<string, unknown>)
          ? String((data as Record<string, unknown>).status ?? "")
          : "";

      const safeStatus: SignupEligibilityStatus = ALLOWED_STATUSES.has(rawStatus as SignupEligibilityStatus)
        ? (rawStatus as SignupEligibilityStatus)
        : "AVAILABLE";

      if (safeStatus === "RATE_LIMITED") {
        return jsonResponse({ status: "RATE_LIMITED" }, 429);
      }

      return jsonResponse({ status: safeStatus }, 200);
    }

    // -------------------------------------------------------------------------
    // Ação 2: `initiate_shadow_signup`
    // -------------------------------------------------------------------------
    if (action === "initiate_shadow_signup") {
      if (!RESEND_API_KEY) {
        await enforceConstantTimingFloor(startedAtMs, 240);
        return jsonResponse({ ok: false, error_code: "ERR_EMAIL_GATEWAY_NOT_CONFIGURED" }, 503);
      }

      const fullName = typeof payload.full_name === "string" ? payload.full_name.trim().slice(0, 120) : "";
      const password = typeof payload.password === "string" ? payload.password : "";
      const otpCode = generateCsprngSixDigitCode();

      const { data: initData, error: initErr } = await supabaseAdmin.rpc(
        "service_initiate_marketplace_shadow_signup",
        {
          p_email: email,
          p_full_name: fullName,
          p_password: password,
          p_otp_code: otpCode,
          p_rate_key: rateKey,
        },
      );

      if (initErr || !initData) {
        await enforceConstantTimingFloor(startedAtMs, 240);
        return jsonResponse({ ok: false, error_code: "ERR_SHADOW_SIGNUP_UNAVAILABLE" }, 503);
      }

      const initJson = initData as Record<string, unknown>;
      if (initJson.ok !== true) {
        const errCode = String(initJson.error_code ?? "NOT_SHADOW_ELIGIBLE");
        await enforceConstantTimingFloor(startedAtMs, 240);
        if (errCode === "RATE_LIMITED") {
          return jsonResponse({ ok: false, status: "RATE_LIMITED", error_code: "RATE_LIMITED" }, 429);
        }
        return jsonResponse({ ok: false, error_code: errCode }, 200);
      }

      const challengeId = String(initJson.challenge_id ?? "");
      const sanitizedName = String(initJson.full_name ?? fullName);
      const delivered = await sendMarketplaceSignupOtpEmail({
        toEmail: email,
        fullName: sanitizedName,
        otpCode,
        entityRefId: challengeId || crypto.randomUUID(),
      });

      await enforceConstantTimingFloor(startedAtMs, 260);

      if (!delivered) {
        return jsonResponse({ ok: false, error_code: "ERR_EMAIL_DELIVERY_FAILED" }, 502);
      }

      return jsonResponse({
        ok: true,
        status: "CHALLENGE_SENT",
        challenge_id: challengeId,
        expires_at: initJson.expires_at ?? null,
      });
    }

    // -------------------------------------------------------------------------
    // Ação 3: `resend_shadow_signup_otp`
    // -------------------------------------------------------------------------
    if (action === "resend_shadow_signup_otp") {
      if (!RESEND_API_KEY) {
        await enforceConstantTimingFloor(startedAtMs, 240);
        return jsonResponse({ ok: false, error_code: "ERR_EMAIL_GATEWAY_NOT_CONFIGURED" }, 503);
      }

      const rawChallengeId = typeof payload.challenge_id === "string" ? payload.challenge_id.trim() : "";
      const challengeId = UUID_V4_RE.test(rawChallengeId) ? rawChallengeId : null;
      const otpCode = generateCsprngSixDigitCode();

      const { data: resendData, error: resendErr } = await supabaseAdmin.rpc(
        "service_resend_marketplace_shadow_signup_otp",
        {
          p_email: email,
          p_challenge_id: challengeId,
          p_otp_code: otpCode,
          p_rate_key: rateKey,
        },
      );

      if (resendErr || !resendData) {
        await enforceConstantTimingFloor(startedAtMs, 240);
        return jsonResponse({ ok: false, error_code: "ERR_SHADOW_RESEND_UNAVAILABLE" }, 503);
      }

      const resendJson = resendData as Record<string, unknown>;
      if (resendJson.ok !== true) {
        const errCode = String(resendJson.error_code ?? "ERR_CHALLENGE_EXPIRED_OR_INVALID");
        await enforceConstantTimingFloor(startedAtMs, 240);
        if (errCode === "RATE_LIMITED") {
          return jsonResponse({ ok: false, status: "RATE_LIMITED", error_code: "RATE_LIMITED" }, 429);
        }
        return jsonResponse({ ok: false, error_code: errCode }, 200);
      }

      const activeChallengeId = String(resendJson.challenge_id ?? challengeId ?? "");
      const sanitizedName = String(resendJson.full_name ?? "");
      const delivered = await sendMarketplaceSignupOtpEmail({
        toEmail: email,
        fullName: sanitizedName,
        otpCode,
        entityRefId: `${activeChallengeId || "resend"}-${crypto.randomUUID().slice(0, 8)}`,
      });

      await enforceConstantTimingFloor(startedAtMs, 260);

      if (!delivered) {
        return jsonResponse({ ok: false, error_code: "ERR_EMAIL_DELIVERY_FAILED" }, 502);
      }

      return jsonResponse({
        ok: true,
        status: "CHALLENGE_RESENT",
        challenge_id: activeChallengeId,
        expires_at: resendJson.expires_at ?? null,
      });
    }

    // -------------------------------------------------------------------------
    // Ação 4: `verify_shadow_signup_otp`
    // -------------------------------------------------------------------------
    if (action === "verify_shadow_signup_otp") {
      const rawChallengeId = typeof payload.challenge_id === "string" ? payload.challenge_id.trim() : "";
      const challengeId = UUID_V4_RE.test(rawChallengeId) ? rawChallengeId : null;
      const otpCode = typeof payload.code === "string"
        ? payload.code.replace(/\D/g, "").slice(0, 6)
        : "";

      const { data: verifyData, error: verifyErr } = await supabaseAdmin.rpc(
        "service_verify_marketplace_shadow_signup_otp",
        {
          p_email: email,
          p_challenge_id: challengeId,
          p_otp_code: otpCode,
          p_rate_key: rateKey,
        },
      );

      if (verifyErr || !verifyData) {
        await enforceConstantTimingFloor(startedAtMs, 260);
        return jsonResponse({ ok: false, error_code: "ERR_SHADOW_VERIFY_UNAVAILABLE" }, 503);
      }

      const verifyJson = verifyData as Record<string, unknown>;
      if (verifyJson.ok !== true) {
        const errCode = String(verifyJson.error_code ?? "ERR_OTP_CODE_INCORRECT");
        await enforceConstantTimingFloor(startedAtMs, 260);
        if (errCode === "RATE_LIMITED") {
          return jsonResponse({ ok: false, status: "RATE_LIMITED", error_code: "RATE_LIMITED" }, 429);
        }
        return jsonResponse(
          {
            ok: false,
            error_code: errCode,
            remaining_attempts: verifyJson.remaining_attempts ?? null,
          },
          200,
        );
      }

      const userId = String(verifyJson.user_id ?? "");
      const verifiedEmail = String(verifyJson.email ?? email);
      const sanitizedFullName = String(verifyJson.full_name ?? "Usuário");
      const ephemeralPassword = String(verifyJson.ephemeral_password ?? "");

      if (ephemeralPassword.length > 0) {
        try {
          const { data: existingAuth } = await supabaseAdmin.auth.admin.getUserById(userId);
          const existingMeta =
            existingAuth?.user?.user_metadata && typeof existingAuth.user.user_metadata === "object"
              ? (existingAuth.user.user_metadata as Record<string, unknown>)
              : {};

          await supabaseAdmin.auth.admin.updateUserById(userId, {
            password: ephemeralPassword,
            email_confirm: true,
            user_metadata: {
              ...existingMeta,
              full_name: sanitizedFullName,
              marketplace_registered: true,
            },
          });
        } catch {
          // `service_verify_marketplace_shadow_signup_otp` já gravou atomicamente `encrypted_password`,
          // `email_confirmed_at`, `raw_user_meta_data`, `auth.identities` e `public.profiles` no PostgreSQL;
          // não abortamos a emissão de sessão por oscilação transitória da API Admin HTTP.
        }
      }

      const session = await mintMarketplaceJwtSession({
        email: verifiedEmail,
        password: ephemeralPassword,
      });

      await enforceConstantTimingFloor(startedAtMs, 260);

      if (!session) {
        return jsonResponse({ ok: false, error_code: "ERR_SESSION_MINT_FAILED" }, 500);
      }

      return jsonResponse({
        ok: true,
        status: "VERIFIED",
        user_id: userId,
        access_token: session.accessToken,
        refresh_token: session.refreshToken,
        expires_in: session.expiresIn,
      });
    }

    await enforceConstantTimingFloor(startedAtMs);
    return jsonResponse({ error: "Unsupported action" }, 400);
  } catch {
    await enforceConstantTimingFloor(startedAtMs);
    return jsonResponse({ error: "Internal guard error" }, 503);
  }
});
