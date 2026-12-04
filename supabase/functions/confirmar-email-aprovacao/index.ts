// Edge Function: confirmar-email-aprovacao
//
// Destino do botão "Confirmar e Ativar Minha Conta" do e-mail de aprovação.
// É o ÚNICO caminho que libera uma conta nova (Cliente ou Profissional): o app
// nunca confirma sozinho. O link carrega um token aleatório de 256 bits, de uso
// único e 72 h de validade; no banco existe apenas o hash SHA-256 do token.
//
// Blindagem Anti-Scanner e Compatibilidade Gateway Supabase (`*.supabase.co`):
//   1. `HEAD`, `OPTIONS`, cabeçalhos de prefetch (`Purpose`/`Sec-Purpose`) e bots
//      conhecidos de pré-visualização/antivírus (`SafeLinks`, `Mimecast`, `Slackbot`,
//      `WhatsApp`, `Outlook-iOS-Android`, `curl`, etc.) JAMAIS consomem o token.
//   2. Como o gateway gerenciado `*.supabase.co/functions/v1` reescreve respostas
//      `200 text/html` para `text/plain` + `CSP: sandbox` (impedindo `<form method="POST">`
//      inline quando não há Custom Domain pago), cliques reais de navegador validam
//      atomicamente `consume_approval_email_token` (idempotente no PostgreSQL) e:
//      - no Android: redirecionam via `HTTP 303 See Other` nativo (`Location: intent://...`
//        fixado a `br.com.desperrengue.app` com fallback seguro `?done=1`);
//      - no iOS/Desktop: exibem confirmação UTF-8 limpa em português enquanto
//        `VerifyApprovalEmailScreen` libera a sessão automaticamente em <= 4s.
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
  "Content-Security-Policy": "default-src 'none'; frame-ancestors 'none'; sandbox",
};

const TOKEN_RE = /^[A-Za-z0-9_-]{43}$/;

const SCANNER_UA_RE =
  /SafeLinks|URLDefense|Mimecast|Proofpoint|Barracuda|TrendMicro|Symantec|Sophos|FireEye|Slackbot|WhatsApp|TelegramBot|Discordbot|facebookexternalhit|Facebot|Twitterbot|LinkedInBot|GoogleImageProxy|Google-Safety|YahooMailProxy|Microsoft Office|ms-office|Outlook-iOS-Android|Thunderbird|curl\/|Wget\/|python-requests|Go-http-client|okhttp/i;

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

function isAutomatedScannerOrPrefetch(req: Request): boolean {
  const purpose = (
    req.headers.get("purpose") ??
    req.headers.get("sec-purpose") ??
    req.headers.get("x-purpose") ??
    req.headers.get("x-moz") ??
    ""
  ).toLowerCase();
  if (purpose.includes("prefetch") || purpose.includes("preview")) {
    return true;
  }
  const secDest = (req.headers.get("sec-fetch-dest") ?? "").toLowerCase();
  if (secDest.length > 0 && secDest !== "document" && secDest !== "empty") {
    return true;
  }
  const ua = req.headers.get("user-agent") ?? "";
  return SCANNER_UA_RE.test(ua);
}

function htmlResponse(status: number, title: string, bodyInnerHtml: string): Response {
  const doc = `<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${escapeHtml(title)} — Desperrengue</title>
</head>
<body>
  <main role="main">
    <h1>Desperrengue</h1>
    ${bodyInnerHtml}
  </main>
</body>
</html>`;

  return new Response(doc, {
    status,
    headers: { ...BASE_HEADERS, "Content-Type": "text/html; charset=utf-8" },
  });
}

function plainUtf8Response(status: number, lines: string[]): Response {
  return new Response(lines.join("\n") + "\n", {
    status,
    headers: { ...BASE_HEADERS, "Content-Type": "text/plain; charset=utf-8" },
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

function buildAndroidIntentHref(doneUrl: string): string {
  return (
    `intent://onboarding/ativado#Intent;scheme=${APP_SCHEME};package=${ANDROID_PACKAGE};` +
    `S.browser_fallback_url=${encodeURIComponent(doneUrl)};end`
  );
}

function renderConfirmedSuccessResponse(
  userAgent: string,
  doneUrl: string,
  allowAndroidRedirect: boolean,
): Response {
  const isAndroid = /android/i.test(userAgent);
  const isIos = /iphone|ipad|ipod/i.test(userAgent);

  if (allowAndroidRedirect && isAndroid) {
    return new Response(
      "DESPERRENGUE — Conta confirmada com sucesso! Abrindo o aplicativo...\n",
      {
        status: 303,
        headers: {
          ...BASE_HEADERS,
          "Location": buildAndroidIntentHref(doneUrl),
          "Content-Type": "text/plain; charset=utf-8",
        },
      },
    );
  }

  const instruction = isIos
    ? "No iPhone ou iPad: volte para o aplicativo Desperrengue aberto em segundo plano — sua conta já está liberada automaticamente."
    : isAndroid
    ? "No Android: abra o aplicativo Desperrengue no seu celular — sua conta já está liberada para uso imediato."
    : "Volte para o aplicativo Desperrengue no seu celular ou navegador — sua conta já está liberada automaticamente.";

  return plainUtf8Response(200, [
    "============================================================",
    "  ✓ CONTA CONFIRMADA COM SUCESSO — DESPERRENGUE",
    "============================================================",
    "",
    "Seu e-mail foi validado e seu cadastro já está liberado!",
    "",
    instruction,
    "",
    "Você já pode fechar esta aba com segurança.",
  ]);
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

async function consumeAndRespond(
  token: string,
  userAgent: string,
  doneUrl: string,
): Promise<Response> {
  let result: { ok?: boolean; reason?: string } | null = null;
  try {
    const { data, error } = await supabaseAdmin.rpc("consume_approval_email_token", {
      p_token_hash: await sha256Hex(token),
    });
    if (error) throw error;
    result = data as { ok?: boolean; reason?: string };
  } catch (err) {
    console.error("confirmar-email-aprovacao", err);
    return plainUtf8Response(500, [
      "DESPERRENGUE — Falha temporária na confirmação",
      "",
      "Houve uma oscilação momentânea. Volte ao e-mail e toque novamente no botão \"Confirmar e Ativar Minha Conta\" em alguns instantes.",
    ]);
  }

  if (!result?.ok) {
    const expired = result?.reason === "expired";
    return plainUtf8Response(410, [
      expired
        ? "DESPERRENGUE — Este link expirou (validade de 72 horas)"
        : "DESPERRENGUE — Este link não está mais ativo",
      "",
      "Se sua conta já estiver liberada, basta abrir o aplicativo Desperrengue.",
      "Caso contrário, toque em \"Reenviar e-mail de aprovação\" na tela de verificação do aplicativo.",
    ]);
  }

  return renderConfirmedSuccessResponse(userAgent, doneUrl, true);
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
      return renderConfirmedSuccessResponse(userAgent, doneUrl, false);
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

    if (isAutomatedScannerOrPrefetch(req)) {
      return plainUtf8Response(202, [
        "DESPERRENGUE — Proteção contra verificação automática de links ativa.",
        "Abra este link diretamente no navegador do seu celular ou computador para confirmar sua conta.",
      ]);
    }

    return await consumeAndRespond(token, userAgent, doneUrl);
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

  return await consumeAndRespond(token, userAgent, doneUrl);
});
