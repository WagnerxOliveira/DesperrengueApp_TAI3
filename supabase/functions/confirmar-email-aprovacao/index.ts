// Edge Function: confirmar-email-aprovacao
//
// Destino do botão "Confirmar e Ativar Minha Conta" do e-mail de aprovação.
// É o ÚNICO caminho que libera uma conta nova (Cliente ou Profissional): o app
// nunca confirma sozinho. O link carrega um token aleatório de 256 bits, de uso
// único e 72 h de validade; no banco existe apenas o hash SHA-256 do token.
//
// Blindagem Anti-Scanner e Compatibilidade Mobile/Web (ENG-04):
//   1. `GET ?t=<token>` é 100% IDEMPOTENTE: JAMAIS consome o token no banco.
//      Renderiza uma página HTML leve e acessível em PT-BR com botão de ação
//      `POST` ("Confirmar e Ativar Minha Conta"), impedindo que antivírus,
//      SafeLinks, Mimecast ou pré-visualizadores de link esgotem o token.
//   2. `POST` consome atomicamente o token (`consume_approval_email_token`) e
//      renderiza página HTML pós-confirmação (`HTTP 200`) com botão explícito
//      "Abrir o aplicativo Desperrengue" (`intent://` no Android, deep link no
//      iOS/Desktop) e instruções claras, eliminando o `302` cru quebrado no iOS.
import { createClient } from "npm:@supabase/supabase-js@2";

const SUPABASE_URL = (Deno.env.get("SUPABASE_URL") ?? "").trim();
const SERVICE_ROLE_KEY = (Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "").trim();
const APP_SCHEME = (Deno.env.get("ONBOARDING_APP_SCHEME") ?? "desperrengue").trim();
const ANDROID_PACKAGE = (
  Deno.env.get("ANDROID_APP_PACKAGE") ?? "br.com.desperrengue.app"
).trim();

const supabaseAdmin = createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

const BASE_HEADERS: Record<string, string> = {
  "Cache-Control": "no-store, no-cache, must-revalidate, private, max-age=0",
  "Pragma": "no-cache",
  "Referrer-Policy": "no-referrer",
  "X-Robots-Tag": "noindex, nofollow, noarchive",
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "DENY",
};

const TOKEN_RE = /^[A-Za-z0-9_-]{43}$/;

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

function htmlResponse(status: number, title: string, bodyInnerHtml: string): Response {
  const doc = `<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${escapeHtml(title)} — Desperrengue</title>
  <style>
    :root { color-scheme: light; }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 20px;
      background: #F4F7FA;
      color: #0F172A;
      font-family: Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
    }
    main {
      width: 100%;
      max-width: 460px;
      background: #FFFFFF;
      border-radius: 20px;
      border: 1px solid #DCE5EE;
      box-shadow: 0 12px 32px rgba(15, 23, 42, 0.08);
      overflow: hidden;
    }
    .header {
      background: linear-gradient(135deg, #0B3B38 0%, #0F766E 100%);
      padding: 28px 24px;
      text-align: center;
      color: #FFFFFF;
    }
    .badge {
      display: inline-block;
      padding: 5px 12px;
      border-radius: 999px;
      background: rgba(255, 255, 255, 0.16);
      font-size: 12px;
      font-weight: 700;
      letter-spacing: 0.4px;
      margin-bottom: 10px;
    }
    .header h1 {
      margin: 0;
      font-size: 23px;
      font-weight: 800;
      letter-spacing: -0.3px;
    }
    .content {
      padding: 28px 24px;
    }
    h2 {
      margin: 0 0 12px;
      font-size: 20px;
      line-height: 1.3;
      color: #0F172A;
    }
    p {
      margin: 0 0 16px;
      font-size: 15px;
      line-height: 1.6;
      color: #334155;
    }
    .btn {
      display: block;
      width: 100%;
      border: 0;
      cursor: pointer;
      text-align: center;
      text-decoration: none;
      background: #0F766E;
      color: #FFFFFF;
      font-size: 16px;
      font-weight: 700;
      padding: 16px 20px;
      border-radius: 14px;
      box-shadow: 0 6px 18px rgba(15, 118, 110, 0.24);
    }
    .btn:focus-visible {
      outline: 3px solid #14B8A6;
      outline-offset: 2px;
    }
    .hint {
      margin-top: 18px;
      padding: 14px 16px;
      background: #F0FDFA;
      border: 1px solid #99F6E4;
      border-radius: 12px;
      font-size: 14px;
      line-height: 1.55;
      color: #115E59;
    }
    .footer {
      padding: 16px 24px;
      text-align: center;
      font-size: 12px;
      color: #64748B;
      background: #F8FAFC;
      border-top: 1px solid #E2E8F0;
    }
  </style>
</head>
<body>
  <main role="main">
    <div class="header">
      <div class="badge">SEGURANÇA DESPERRENGUE</div>
      <h1>Desperrengue</h1>
    </div>
    <div class="content">
      ${bodyInnerHtml}
    </div>
    <div class="footer">
      Proteção contra leitura automática de links · LGPD<br />
      © 2026 Desperrengue Tecnologia Ltda.
    </div>
  </main>
</body>
</html>`;

  return new Response(doc, {
    status,
    headers: { ...BASE_HEADERS, "Content-Type": "text/html; charset=utf-8" },
  });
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

function buildOpenAppHref(userAgent: string, doneUrl: string): string {
  const deepLink = `${APP_SCHEME}://onboarding/ativado`;
  if (/android/i.test(userAgent)) {
    return (
      `intent://onboarding/ativado#Intent;scheme=${APP_SCHEME};package=${ANDROID_PACKAGE};` +
      `S.browser_fallback_url=${encodeURIComponent(doneUrl)};end`
    );
  }
  return deepLink;
}

function renderConfirmedSuccessPage(userAgent: string, doneUrl: string): Response {
  const openHref = buildOpenAppHref(userAgent, doneUrl);
  const isIos = /iphone|ipad|ipod/i.test(userAgent);
  const isAndroid = /android/i.test(userAgent);

  const platformInstruction = isIos
    ? "No iPhone ou iPad: toque no botão acima para abrir o aplicativo. Se ele já estiver aberto em segundo plano na tela \"Verifique seu e-mail\", basta voltar para o aplicativo — sua conta já está liberada automaticamente."
    : isAndroid
    ? "No Android: toque no botão acima para voltar direto ao aplicativo Desperrengue com sua conta ativada."
    : "No computador ou navegador Web: volte para a aba ou para o aplicativo Desperrengue no seu celular — sua conta já está liberada automaticamente.";

  return htmlResponse(
    200,
    "Conta confirmada com sucesso",
    `<h2>Conta confirmada com sucesso!</h2>
     <p>Seu e-mail foi validado e seu cadastro já está liberado para uso imediato no <strong>Desperrengue</strong>.</p>
     <a class="btn" href="${escapeHtml(openHref)}">Abrir o aplicativo Desperrengue</a>
     <div class="hint">${escapeHtml(platformInstruction)}</div>`,
  );
}

async function extractPostedToken(req: Request, url: URL): Promise<string> {
  const contentType = (req.headers.get("content-type") ?? "").toLowerCase();
  if (contentType.includes("application/x-www-form-urlencoded")) {
    const raw = await req.text().catch(() => "");
    return (new URLSearchParams(raw).get("t") ?? "").trim();
  }
  if (contentType.includes("multipart/form-data")) {
    const form = await req.formData().catch(() => null);
    const val = form?.get("t");
    return typeof val === "string" ? val.trim() : "";
  }
  if (contentType.includes("application/json")) {
    const body = await req.json().catch(() => null);
    return typeof body?.t === "string" ? body.t.trim() : "";
  }
  return (url.searchParams.get("t") ?? "").trim();
}

Deno.serve(async (req: Request) => {
  if (req.method === "HEAD" || req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: BASE_HEADERS });
  }

  const url = new URL(req.url);
  const userAgent = req.headers.get("user-agent") ?? "";
  const selfActionUrl = `${SUPABASE_URL || url.origin}/functions/v1/confirmar-email-aprovacao`;
  const doneUrl = `${selfActionUrl}?done=1`;

  if (req.method === "GET") {
    if (url.searchParams.get("done") === "1") {
      return renderConfirmedSuccessPage(userAgent, doneUrl);
    }

    const token = (url.searchParams.get("t") ?? "").trim();
    if (!TOKEN_RE.test(token)) {
      return htmlResponse(
        400,
        "Link inválido",
        `<h2>Link de confirmação inválido</h2>
         <p>Não foi possível validar este endereço. Abra o aplicativo <strong>Desperrengue</strong> e toque em <strong>"Reenviar e-mail de aprovação"</strong>.</p>`,
      );
    }

    return htmlResponse(
      200,
      "Confirmar ativação da conta",
      `<h2>Falta apenas um toque!</h2>
       <p>Confirme abaixo que foi você quem abriu este e-mail para liberar imediatamente sua conta no <strong>Desperrengue</strong>.</p>
       <form method="POST" action="${escapeHtml(selfActionUrl)}">
         <input type="hidden" name="t" value="${escapeHtml(token)}" />
         <button class="btn" type="submit">Confirmar e Ativar Minha Conta</button>
       </form>
       <div class="hint">Esta etapa protege seu link de uso único contra verificadores automáticos de e-mail corporativo e antivírus.</div>`,
    );
  }

  if (req.method !== "POST") {
    return htmlResponse(
      405,
      "Método não permitido",
      `<h2>Método não permitido</h2><p>Abra o link original enviado para o seu e-mail.</p>`,
    );
  }

  const token = await extractPostedToken(req, url);
  if (!TOKEN_RE.test(token)) {
    return htmlResponse(
      400,
      "Link inválido",
      `<h2>Link de confirmação inválido</h2>
       <p>Abra o aplicativo <strong>Desperrengue</strong> e toque em <strong>"Reenviar e-mail de aprovação"</strong> para gerar um novo link.</p>`,
    );
  }

  let result: { ok?: boolean; reason?: string } | null = null;
  try {
    const { data, error } = await supabaseAdmin.rpc("consume_approval_email_token", {
      p_token_hash: await sha256Hex(token),
    });
    if (error) throw error;
    result = data as { ok?: boolean; reason?: string };
  } catch (err) {
    console.error("confirmar-email-aprovacao", err);
    return htmlResponse(
      500,
      "Falha temporária na confirmação",
      `<h2>Não foi possível confirmar agora</h2>
       <p>Houve uma oscilação momentânea. Volte ao e-mail e toque novamente no botão de confirmação em alguns instantes.</p>`,
    );
  }

  if (!result?.ok) {
    const expired = result?.reason === "expired";
    return htmlResponse(
      410,
      expired ? "Link expirado" : "Link já utilizado",
      `<h2>${expired ? "Este link expirou (72 horas)" : "Este link já foi utilizado ou substituído"}</h2>
       <p>Se sua conta já estiver liberada, basta abrir o aplicativo <strong>Desperrengue</strong>. Caso contrário, toque em <strong>"Reenviar e-mail de aprovação"</strong> na tela de verificação do aplicativo.</p>
       <a class="btn" href="${escapeHtml(buildOpenAppHref(userAgent, doneUrl))}">Abrir o aplicativo Desperrengue</a>`,
    );
  }

  return renderConfirmedSuccessPage(userAgent, doneUrl);
});
