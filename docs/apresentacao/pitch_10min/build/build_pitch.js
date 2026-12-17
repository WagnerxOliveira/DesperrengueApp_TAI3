/* eslint-disable no-console */
// =============================================================================
// Desperrengue — Pitch Deck 10 min (gerador reprodutível)
// Uso:  node build_pitch.js            -> gera ../Desperrengue_Pitch_10min.pptx
// Fonte única de números: scratch/fatos_pitch.md (Tabela de Fatos) — ver comentários F##/E##.
// =============================================================================
const fs = require('fs');
const path = require('path');
const PptxGenJS = require('pptxgenjs');
const JSZip = require('jszip');

const A = (...p) => path.resolve(__dirname, '../assets', ...p);
const ICON = (name) => A('icons', `${name}.png`);
const SCR = (name) => A('screens', `${name}.png`);
const OUT = path.resolve(__dirname, '../Desperrengue_Pitch_10min.pptx');

// ---------------------------------------------------------------- Design tokens (app_tokens.dart)
const C = {
  bg: 'FAFBFD', surface: 'F2F4F8', card: 'FFFFFF', text: '111827', muted: '58606E', border: 'E6EAF0',
  brand: '003366', pro: '1B3A78', client: '0F766E', success: '127E50', warning: 'B87B00', danger: 'C0262D',
  successSoft: 'ECFDF5', successInk: '0E6440', clientSoft: 'E2F5F2', proSoft: 'E8EEFA', dangerSoft: 'FDE8EA',
  dBg: '0E1218', d1: '141A22', d2: '1A212B', d3: '232C39', dText: 'EAEFF6', dMuted: 'A3ADBB',
  teal2: '2DD4BF', blue2: '8FB0FF', orange: 'E07A1F', gold: 'F5B942',
};
const F = { body: 'Segoe UI', semi: 'Segoe UI Semibold', black: 'Segoe UI Black' };
const W = 13.333, H = 7.5, M = 0.5, CW = W - 2 * M; // 12,333 in de área útil
const PHONE_RATIO = 844 / 390;

const pptx = new PptxGenJS();
pptx.defineLayout({ name: 'WIDE169', width: W, height: H });
pptx.layout = 'WIDE169';
pptx.author = 'Equipe Desperrengue — Alex · Gabriel Araújo · Wagner Oliveira · Washington Freitas';
pptx.company = 'Desperrengue';
pptx.title = 'Desperrengue — Pitch para a banca (10 minutos)';
pptx.subject = 'Proposta, Solução, Valuation, Geração de Receita e Produto';
pptx.lang = 'pt-BR';
pptx.theme = { headFontFace: F.semi, bodyFontFace: F.body };

// ---------------------------------------------------------------- Slide masters
const footer = (color) => ({ text: { text: 'Desperrengue · Pitch 2026', options: { x: M, y: 7.05, w: 4, h: 0.3, fontFace: F.body, fontSize: 9, color } } });
pptx.defineSlideMaster({
  title: 'LIGHT', background: { color: C.bg },
  objects: [footer(C.muted), { rect: { x: 0, y: 0, w: W, h: 0.06, fill: { color: C.brand } } }],
  slideNumber: { x: W - M - 0.6, y: 7.05, w: 0.6, h: 0.3, fontFace: F.body, fontSize: 9, color: C.muted, align: 'right' },
});
pptx.defineSlideMaster({
  title: 'DARK', background: { color: C.dBg },
  objects: [footer(C.dMuted), { rect: { x: 0, y: 0, w: W, h: 0.06, fill: { color: C.teal2 } } }],
  slideNumber: { x: W - M - 0.6, y: 7.05, w: 0.6, h: 0.3, fontFace: F.body, fontSize: 9, color: C.dMuted, align: 'right' },
});
pptx.defineSlideMaster({ title: 'COVER', background: { color: C.dBg }, objects: [] });

// ---------------------------------------------------------------- Helpers
const shadow = (op = 0.10) => ({ type: 'outer', color: '0F172A', opacity: op, blur: 8, offset: 2, angle: 90 });

function section(slide, label, dark = false) {
  const w = 0.42 + label.length * 0.098;
  slide.addText(label, {
    objectName: 'section-pill', x: M, y: 0.36, w, h: 0.34, shape: pptx.ShapeType.roundRect, rectRadius: 0.17,
    fill: { color: dark ? C.d2 : C.brand }, line: { color: dark ? C.d3 : C.brand, width: 0.75 },
    fontFace: F.semi, fontSize: 11, bold: true, charSpacing: 1.5, color: dark ? C.teal2 : 'FFFFFF', align: 'center', valign: 'middle', margin: 0,
  });
}
function title(slide, text, dark = false, opts = {}) {
  slide.addText(text, { objectName: 'slide-title', x: M, y: 0.78, w: CW, h: 0.78, fontFace: F.semi, fontSize: 36, color: dark ? C.dText : C.text, valign: 'middle', margin: 0, fit: 'shrink', ...opts });
}
function lead(slide, text, dark = false, opts = {}) {
  slide.addText(text, { x: M, y: 1.55, w: CW, h: 0.45, fontFace: F.body, fontSize: 18, color: dark ? C.dMuted : C.muted, valign: 'top', margin: 0, ...opts });
}
function footnote(slide, text, dark = false) {
  slide.addText(text, { x: M, y: 6.66, w: CW - 0.7, h: 0.36, fontFace: F.body, fontSize: 9, color: dark ? C.dMuted : C.muted, valign: 'bottom', margin: 0 });
}
function card(slide, x, y, w, h, o = {}) {
  slide.addShape(pptx.ShapeType.roundRect, {
    x, y, w, h, rectRadius: o.r ?? 0.14, fill: { color: o.fill ?? C.card, transparency: o.transparency ?? 0 },
    line: { color: o.line ?? C.border, width: o.lineW ?? 0.75 }, shadow: o.shadow === false ? undefined : shadow(o.shadowOp ?? 0.08),
    objectName: o.name,
  });
}
function icon(slide, name, x, y, s, alt) { slide.addImage({ path: ICON(name), x, y, w: s, h: s, altText: alt || '' }); }
function iconBadge(slide, name, x, y, d, bg, alt) {
  slide.addShape(pptx.ShapeType.ellipse, { x, y, w: d, h: d, fill: { color: bg }, line: { color: bg, width: 0 } });
  icon(slide, name, x + d * 0.22, y + d * 0.22, d * 0.56, alt);
}
function phone(slide, img, x, y, w, alt, o = {}) {
  const h = w * PHONE_RATIO, b = 0.06;
  slide.addShape(pptx.ShapeType.roundRect, { x: x - b, y: y - b, w: w + 2 * b, h: h + 2 * b, rectRadius: 0.2, fill: { color: o.frame ?? '0B0F14' }, line: { color: o.frameLine ?? C.d3, width: 1 }, shadow: { type: 'outer', color: '000000', opacity: o.shadowOp ?? 0.25, blur: 14, offset: 5, angle: 90 } });
  slide.addImage({ path: SCR(img), x, y, w, h, altText: alt });
  return h;
}
function pill(slide, text, x, y, w, fill, color, o = {}) {
  slide.addText(text, { x, y, w, h: o.h ?? 0.3, shape: pptx.ShapeType.roundRect, rectRadius: (o.h ?? 0.3) / 2, fill: { color: fill }, line: { color: o.line ?? fill, width: 0.75 }, fontFace: F.semi, fontSize: o.fs ?? 11, bold: true, color, align: 'center', valign: 'middle', margin: 0 });
}
function notes(slide, n) {
  slide.addNotes([
    `[${n.t}] [Orador: ${n.who}]`, '', n.script, '',
    `TRANSIÇÃO → ${n.next}`, '', `SE PERGUNTAREM: ${n.qa}`,
    n.extra ? `\n${n.extra}` : '',
  ].join('\n'));
}

// =============================================================================
// SLIDE 01 — CAPA
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'COVER' });
  s.addShape(pptx.ShapeType.ellipse, { x: 7.2, y: -1.6, w: 7.6, h: 7.6, fill: { color: C.client, transparency: 86 }, line: { color: C.client, transparency: 100 } });
  s.addShape(pptx.ShapeType.ellipse, { x: 9.6, y: 3.2, w: 5.4, h: 5.4, fill: { color: C.pro, transparency: 80 }, line: { color: C.pro, transparency: 100 } });
  s.addImage({ path: A('logo_app_512.png'), x: 0.62, y: 0.6, w: 0.95, h: 0.95, altText: 'Logotipo do Desperrengue: casa com marca de verificação laranja' });
  s.addText('PITCH PARA A BANCA · 10 MIN', { x: 1.75, y: 0.82, w: 4.5, h: 0.4, fontFace: F.semi, fontSize: 12, bold: true, charSpacing: 2, color: C.teal2, margin: 0 });
  s.addText('Desperrengue', { x: 0.6, y: 1.95, w: 7.4, h: 1.15, fontFace: F.black, fontSize: 66, color: C.dText, margin: 0 });
  s.addText([
    { text: 'Serviços para a casa com ', options: {} },
    { text: 'profissional verificado', options: { color: C.teal2, bold: true } },
    { text: ', ', options: {} },
    { text: 'pagamento protegido', options: { color: C.teal2, bold: true } },
    { text: ' e ', options: {} },
    { text: 'taxa zero sobre peças', options: { color: C.teal2, bold: true } },
    { text: '.', options: {} },
  ], { x: 0.6, y: 3.2, w: 6.9, h: 1.25, fontFace: F.body, fontSize: 22, color: 'C9D2DE', valign: 'top', margin: 0 });
  const chips = ['MVP funcional · v2.41.0', '33 categorias', 'Poços de Caldas/MG'];
  let cx = 0.6;
  for (const c of chips) { const w = 0.4 + c.length * 0.092; pill(s, c, cx, 4.72, w, C.d2, C.teal2, { line: C.d3, h: 0.38, fs: 12 }); cx += w + 0.15; }
  s.addText('Alex · Gabriel Araújo · Wagner Oliveira · Washington Freitas', { x: 0.6, y: 6.05, w: 7.2, h: 0.4, fontFace: F.semi, fontSize: 15, color: C.dText, margin: 0 });
  s.addText('Dezembro de 2026', { x: 0.6, y: 6.45, w: 7.2, h: 0.35, fontFace: F.body, fontSize: 12, color: C.dMuted, margin: 0 });
  pill(s, 'MODO CLIENTE', 8.35, 0.52, 2.0, C.client, 'FFFFFF', { h: 0.32 });
  phone(s, 'categorias', 8.35, 1.0, 2.0, 'Tela real do app: as 33 categorias de serviço no modo Cliente');
  pill(s, 'MODO PROFISSIONAL', 10.75, 1.12, 2.0, C.pro, 'FFFFFF', { h: 0.32 });
  phone(s, 'orcamento_split', 10.75, 1.6, 2.0, 'Tela real do app: profissional monta orçamento separando mão de obra e peças');
  notes(s, {
    t: '0:20', who: 'Alex',
    script: 'Boa noite, professores. Somos Alex, Gabriel, Wagner e Washington. Este é o Desperrengue: serviços para a casa com profissional verificado, pagamento protegido até o fim do serviço e taxa zero sobre peças. Em dez minutos: problema, solução, valuation, receita e produto.',
    next: '“E tudo começa com uma pergunta simples: quem você deixa entrar na sua casa?”',
    qa: 'Por que o nome? “Desperrengue” é tirar o morador do perrengue — a emergência doméstica — com segurança.',
    extra: 'ORÇAMENTO DE TEMPO (soma = 10:00): 01 0:20 · 02 1:00 · 03 0:50 · 04 1:00 · 05 0:50 · 06 1:10 · 07 0:50 · 08 0:50 · 09 0:50 · 10 1:10 · 11 0:50 · 12 0:20 = 600 s. Oradores: Alex 01–03 (2:10) · Washington 04–05 (1:50) · Gabriel 06–08 (2:50) · Wagner 09–12 (3:10).',
  });
}

// =============================================================================
// SLIDE 02 — PROBLEMA (01 · PROPOSTA)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '01 · PROPOSTA');
  title(s, 'Contratar um reparo ainda é um ato de fé');
  lead(s, 'Ouvimos 46 pessoas dos dois lados do serviço — e as mesmas três dores apareceram.');
  const pains = [
    ['lock_white', C.danger, 'Insegurança na porta', 'Desconhecidos entram em casa sem verificação de identidade.'],
    ['coins_white', C.warning, 'Taxas que expulsam o bom profissional', 'Apps cobram 20–30% sobre o total — até 50% da mão de obra.'],
    ['shieldAlert_white', C.pro, 'Desamparo depois do serviço', 'Se o defeito volta, não há garantia nem histórico do imóvel.'],
  ];
  pains.forEach(([ic, col, t, b], i) => {
    const y = 2.2 + i * 1.47;
    card(s, M, y, 6.25, 1.32);
    s.addShape(pptx.ShapeType.rect, { x: M, y: y + 0.18, w: 0.07, h: 0.96, fill: { color: col }, line: { color: col, width: 0 } });
    iconBadge(s, ic, M + 0.3, y + 0.33, 0.66, col, t);
    s.addText(t, { x: M + 1.18, y: y + 0.14, w: 4.95, h: 0.42, fontFace: F.semi, fontSize: 19, color: C.text, margin: 0, valign: 'middle' });
    s.addText(b, { x: M + 1.18, y: y + 0.56, w: 4.95, h: 0.66, fontFace: F.body, fontSize: 16, color: C.muted, margin: 0, valign: 'top' });
  });
  // Lado direito: evidência
  card(s, 7.0, 2.2, 5.83, 4.26);
  s.addText('96,4%', { x: 7.3, y: 2.32, w: 2.6, h: 1.0, fontFace: F.black, fontSize: 60, color: C.client, margin: 0, valign: 'middle' });
  s.addText('dos moradores contratam por indicação ou WhatsApp — só 3,6% usam apps.', { x: 9.85, y: 2.45, w: 2.8, h: 0.8, fontFace: F.body, fontSize: 14, color: C.text, margin: 0, valign: 'middle' });
  s.addChart(pptx.ChartType.bar, [{
    name: 'Pesquisa N = 46',
    labels: ['Prestadores que rejeitam pagar por contato — 100%', 'Moradores que contratam na informalidade — 96,4%', 'Aderem com biometria + garantia — 91,3%', 'Moradores com medo de desconhecidos — 60,7%'],
    values: [100, 96.4, 91.3, 60.7],
  }], {
    x: 7.15, y: 3.4, w: 5.55, h: 2.95, barDir: 'bar', chartColors: [C.client], catAxisOrientation: 'maxMin',
    catAxisLabelFontFace: F.body, catAxisLabelFontSize: 12, catAxisLabelColor: C.text, catAxisLineShow: false,
    valAxisHidden: true, valAxisMinVal: 0, valAxisMaxVal: 100, valGridLine: { style: 'none' }, showLegend: false, showValue: false, barGapWidthPct: 55,
    altText: 'Gráfico de barras da pesquisa de campo N = 46',
  });
  footnote(s, 'Fonte: pesquisa de campo da equipe (Customer Discovery / The Mom Test), N = 46 — 28 moradores e 18 prestadores MEI em Poços de Caldas/MG. Taxas legadas: Documento de Contexto.');
  notes(s, {
    t: '1:00', who: 'Alex',
    script: 'Antes de escrever uma linha de código, fomos a campo e entrevistamos 46 pessoas: 28 moradores e 18 prestadores. Três dores se repetiram. Primeira, insegurança: 96,4% dos moradores só contratam por indicação ou WhatsApp, e 60,7% têm medo de receber um desconhecido sem nenhuma verificação. Segunda, taxas injustas: os apps atuais cobram de 20 a 30% sobre o valor total — inclusive sobre as peças que o técnico comprou —, o que pode levar metade da mão de obra. Por isso 100% dos prestadores rejeitam pagar por contatos. Terceira, desamparo: se o defeito volta no dia seguinte, o morador não tem garantia e o imóvel não tem histórico. Quando apresentamos a proposta, 91,3% disseram que adeririam.',
    next: '“Mas quem exatamente sente essas dores — e qual o tamanho desse mercado?”',
    qa: 'A amostra é pequena? Sim, é exploratória (Mom Test) e serviu para validar hipóteses; o próximo passo é o piloto com dados reais de uso em Poços de Caldas.',
  });
}

// =============================================================================
// SLIDE 03 — PÚBLICO + TAM/SAM/SOM (01 · PROPOSTA)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '01 · PROPOSTA');
  title(s, 'Para quem construímos');
  lead(s, 'Os dois lados da porta — e quem precisa provar que a casa foi bem cuidada.');
  const ps = [
    ['home_white', C.client, 'Moradores · B2C', 'Mariana, 34, analista em apartamento urbano: quer segurança, preço justo e garantia.'],
    ['wrench_white', C.pro, 'Profissionais · 33 categorias', 'Carlos, 38, eletricista NR-10 e MEI: quer orçar de graça e receber garantido.'],
    ['building_white', C.brand, 'Imobiliárias, condomínios e seguradoras · B2B', 'Precisam de histórico técnico verificável do imóvel (Lei 8.245/91, ABNT NBR 5674).'],
  ];
  ps.forEach(([ic, col, t, b], i) => {
    const y = 2.2 + i * 1.47;
    card(s, M, y, 7.3, 1.32);
    s.addShape(pptx.ShapeType.rect, { x: M, y: y + 0.18, w: 0.07, h: 0.96, fill: { color: col }, line: { color: col, width: 0 } });
    iconBadge(s, ic, M + 0.3, y + 0.33, 0.66, col, t);
    s.addText(t, { x: M + 1.18, y: y + 0.14, w: 5.95, h: 0.42, fontFace: F.semi, fontSize: 19, color: C.text, margin: 0, valign: 'middle' });
    s.addText(b, { x: M + 1.18, y: y + 0.56, w: 5.95, h: 0.66, fontFace: F.body, fontSize: 16, color: C.muted, margin: 0, valign: 'top' });
  });
  // Funil TAM/SAM/SOM (formas nativas editáveis)
  const fx = 8.1, fw = 4.73;
  const levels = [
    { w: fw, col: C.brand, k: 'TAM', v: 'R$ 142,8 bi/ano', d: '42 mi domicílios × R$ 3.400/ano' },
    { w: fw * 0.9, col: C.pro, k: 'SAM', v: 'R$ 38,4 bi/ano', d: '19,2 mi domicílios em cidades >150 mil hab.' },
    { w: fw * 0.8, col: C.client, k: 'SOM 36m', v: 'R$ 45,6 mi/ano', d: '25 clusters · 142,5 mil OS/ano' },
  ];
  levels.forEach((l, i) => {
    const y = 2.2 + i * 1.1, x = fx + (fw - l.w) / 2;
    s.addShape(pptx.ShapeType.roundRect, { x, y, w: l.w, h: 0.98, rectRadius: 0.12, fill: { color: l.col }, line: { color: l.col, width: 0 }, shadow: shadow(0.12) });
    s.addText([{ text: `${l.k}  `, options: { fontFace: F.semi, fontSize: 12, color: 'D6E4F0', bold: true } }, { text: l.v, options: { fontFace: F.semi, fontSize: 20, color: 'FFFFFF', bold: true } }], { x, y: y + 0.08, w: l.w, h: 0.48, align: 'center', valign: 'middle', margin: 0 });
    s.addText(l.d, { x, y: y + 0.54, w: l.w, h: 0.34, fontFace: F.body, fontSize: 12, color: 'EAF2F8', align: 'center', valign: 'middle', margin: 0 });
  });
  s.addText([{ text: '15,7 mi ', options: { bold: true, color: C.pro } }, { text: 'MEIs ativos no Brasil: a oferta de profissionais já existe — falta confiança.', options: {} }], { x: fx, y: 5.55, w: fw, h: 0.85, fontFace: F.body, fontSize: 15, color: C.text, margin: 0, valign: 'top' });
  footnote(s, 'Estimativas da equipe com base em IBGE, SEBRAE e ANAMACO (deck da banca v2.36). TAM/SAM em gasto anual com manutenção; SOM em volume transacionado (GMV) ao fim de 36 meses.');
  notes(s, {
    t: '0:50', who: 'Alex',
    script: 'Construímos para três públicos. A Mariana, moradora, que quer segurança, preço justo e garantia. O Carlos, eletricista MEI, que quer orçar de graça e receber garantido. E, na expansão, imobiliárias, condomínios e seguradoras, que precisam provar como o imóvel foi mantido. O mercado é enorme: são 142,8 bilhões de reais por ano em manutenção residencial no Brasil, 38,4 bilhões nas cidades médias e grandes com Pix. Nossa meta realista é capturar 45,6 milhões em volume transacionado em 36 meses, com 25 clusters urbanos.',
    next: '“Diante disso, eu passo para o Washington, que vai mostrar como o Desperrengue resolve essas dores.”',
    qa: 'Como chegaram ao SOM? Bottom-up: 142,5 mil ordens de serviço por ano × ticket médio de R$ 320, em 25 clusters — 0,12% do SAM.',
  });
}

// =============================================================================
// SLIDE 04 — SOLUÇÃO: 3 PILARES (02 · SOLUÇÃO)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '02 · SOLUÇÃO');
  title(s, 'Confiança verificada do pedido à garantia');
  lead(s, 'Três pilares que atacam as três dores — no mesmo app, para os dois lados.');
  const cols = [
    { ic: 'percent_white', col: C.pro, tag: 'Resolve: taxas injustas', big: '0%', lbl: 'de taxa sobre peças', body: 'Cobramos 12–15% só da mão de obra. Orçar é grátis — sem comprar moedas.' },
    { ic: 'shieldCheck_white', col: C.client, tag: 'Resolve: desamparo', big: '90 dias', lbl: 'de garantia em 3 camadas', body: 'O pagamento fica em custódia e só é liberado com o PIN do cliente. Falhou? Retorno em 6h/24h ou 2º especialista pago pelo fundo.' },
    { ic: 'face_white', col: C.brand, tag: 'Resolve: insegurança', big: 'R$ 0', lbl: 'por verificação de identidade', body: 'Prova de vida e leitura do documento no próprio celular. Cada serviço vira o Passaporte do Imóvel.' },
  ];
  const cw = 3.95, gap = (CW - 3 * cw) / 2;
  cols.forEach((c, i) => {
    const x = M + i * (cw + gap), y = 2.2;
    card(s, x, y, cw, 3.78);
    iconBadge(s, c.ic, x + 0.3, y + 0.3, 0.72, c.col, c.lbl);
    s.addText(c.tag, { x: x + 1.15, y: y + 0.48, w: cw - 1.35, h: 0.36, fontFace: F.semi, fontSize: 12, bold: true, color: c.col, margin: 0, valign: 'middle' });
    s.addText(c.big, { x: x + 0.3, y: y + 1.12, w: cw - 0.6, h: 0.9, fontFace: F.black, fontSize: 50, color: c.col, margin: 0, valign: 'middle' });
    s.addText(c.lbl, { x: x + 0.3, y: y + 2.0, w: cw - 0.6, h: 0.4, fontFace: F.semi, fontSize: 18, color: C.text, margin: 0, valign: 'middle' });
    s.addText(c.body, { x: x + 0.3, y: y + 2.45, w: cw - 0.55, h: 1.22, fontFace: F.body, fontSize: 15, color: C.muted, margin: 0, valign: 'top' });
  });
  s.addText([
    { text: 'Insegurança', options: { bold: true } }, { text: ' → identidade verificada     ·     ', options: {} },
    { text: 'Taxas', options: { bold: true } }, { text: ' → Smart Split     ·     ', options: {} },
    { text: 'Desamparo', options: { bold: true } }, { text: ' → custódia + garantia + Passaporte', options: {} },
  ], { x: M, y: 6.1, w: CW, h: 0.46, shape: pptx.ShapeType.roundRect, rectRadius: 0.23, fill: { color: C.clientSoft }, line: { color: C.clientSoft, width: 0 }, fontFace: F.body, fontSize: 15, color: C.successInk, align: 'center', valign: 'middle', margin: 0 });
  footnote(s, 'Verificação básica (Tier-0) executada no aparelho: custo marginal R$ 0 contra R$ 2,50–6,80 por consulta em bureaus (Planos de Negócio). Passaporte do Imóvel: laudo PDF com selo SHA-256 (ABNT NBR 5674).');
  notes(s, {
    t: '1:00', who: 'Washington',
    script: 'O Desperrengue resolve as três dores com três pilares. Contra as taxas injustas, o Smart Split: cobramos de 12 a 15% apenas sobre a mão de obra e zero sobre as peças, e enviar orçamento é gratuito — ninguém paga para tentar trabalhar. Contra o desamparo, o dinheiro do cliente fica em custódia e só é liberado quando ele digita um PIN de quatro dígitos; se algo falhar em 90 dias, o técnico volta em até 6 horas para responder e 24 para reparar, ou um segundo especialista é enviado e pago por um fundo de garantia. Contra a insegurança, os dois lados fazem prova de vida e leitura de documento no próprio celular, a custo zero por usuário, e cada serviço vira o Passaporte do Imóvel, um laudo oficial em PDF.',
    next: '“E por que isso é melhor do que o que já existe hoje?”',
    qa: 'Como o fundo se sustenta? 1,5% de cada serviço vai para o fundo; com 67 serviços ele paga um retrabalho integral, e o histórico esperado de acionamento fica abaixo disso.',
  });
}

// =============================================================================
// SLIDE 05 — DIFERENCIAIS (02 · SOLUÇÃO)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '02 · SOLUÇÃO');
  title(s, 'Ficar no app vale mais do que fechar por fora');
  lead(s, 'Comparação com as alternativas que moradores e profissionais usam hoje.');
  const ok = (t) => ({ text: `✓  ${t}`, options: { color: C.successInk, bold: true, fill: { color: 'F1FBF6' } } });
  const no = (t) => ({ text: `✕  ${t}`, options: { color: C.danger } });
  const mid = (t) => ({ text: `–  ${t}`, options: { color: C.muted } });
  const hdr = (t, fill, color = 'FFFFFF') => ({ text: t, options: { bold: true, color, fill: { color: fill }, fontFace: F.semi } });
  const crit = (t) => ({ text: t, options: { bold: true, color: C.text, fontFace: F.semi } });
  const rows = [
    [hdr('Critério', C.surface, C.text), hdr('Desperrengue', C.client), hdr('Apps de leads', '6B7280'), hdr('WhatsApp / indicação', '6B7280')],
    [crit('Custo para orçar'), ok('Grátis'), no('Paga por contato'), mid('Grátis, sem demanda')],
    [crit('Taxa sobre peças'), ok('0% com nota fiscal'), no('20–30% sobre o total'), mid('0%, sem proteção')],
    [crit('Identidade verificada'), ok('Prova de vida + documento'), no('Cadastro simples'), no('Nenhuma')],
    [crit('Pagamento protegido'), ok('Custódia + PIN'), no('Direto, sem custódia'), no('Direto')],
    [crit('Garantia pós-serviço'), ok('90 dias, 3 camadas'), no('Inexistente'), no('Nenhuma')],
    [crit('Histórico do imóvel'), ok('Passaporte PDF'), no('Não'), no('Não')],
  ];
  s.addTable(rows, {
    x: M, y: 2.15, w: 8.65, colW: [2.15, 2.4, 2.05, 2.05], rowH: 0.6, fontFace: F.body, fontSize: 13, color: C.text, valign: 'middle',
    border: { type: 'solid', pt: 0.75, color: C.border }, fill: { color: 'FFFFFF' }, margin: [0, 0.1, 0, 0.12],
  });
  card(s, 9.4, 2.15, 3.43, 4.2, { fill: C.brand, line: C.brand, shadowOp: 0.18 });
  s.addText('+R$ 55', { x: 9.65, y: 2.35, w: 3.0, h: 0.95, fontFace: F.black, fontSize: 50, color: 'FFFFFF', margin: 0, valign: 'middle' });
  s.addText('a mais por serviço para o profissional', { x: 9.65, y: 3.3, w: 3.0, h: 0.62, fontFace: F.semi, fontSize: 16, color: 'D6E4F0', margin: 0, valign: 'top' });
  s.addShape(pptx.ShapeType.line, { x: 9.65, y: 4.05, w: 2.95, h: 0, line: { color: '33557A', width: 1 } });
  s.addText([
    { text: 'Desperrengue: ', options: { color: C.teal2, bold: true } }, { text: 'R$ 455 de R$ 500 (91%)', options: { color: 'FFFFFF', breakLine: true } },
    { text: 'Modelo legado: ', options: { color: 'F2A9AE', bold: true } }, { text: 'R$ 400 (80%)', options: { color: 'FFFFFF', breakLine: true } },
    { text: ' ', options: { breakLine: true, fontSize: 6 } },
    { text: 'Peças pagas 100%. Taxa só sobre a mão de obra.', options: { color: 'D6E4F0' } },
  ], { x: 9.65, y: 4.15, w: 3.0, h: 2.05, fontFace: F.body, fontSize: 14, margin: 0, valign: 'top', paraSpaceAfter: 4 });
  footnote(s, 'Apps de leads: cobrança por contato desbloqueado (ex.: GetNinjas e similares), conforme Documento de Contexto. Exemplo: OS de R$ 500 = R$ 300 de mão de obra + R$ 200 de peças com nota.');
  notes(s, {
    t: '0:50', who: 'Washington',
    script: 'Aqui está o diferencial em uma tabela. Nos apps de leads, o profissional paga para ver o contato, mesmo sem fechar o serviço, e a taxa incide sobre o total, inclusive sobre as peças. No WhatsApp não há custo, mas também não há verificação, custódia nem garantia. O Desperrengue é o único que junta orçamento gratuito, zero por cento sobre peças, identidade verificada, pagamento em custódia, garantia de 90 dias e histórico do imóvel. Num serviço de 500 reais, o profissional recebe 455 — 55 reais a mais do que no modelo legado. Isso é o que torna irracional fechar por fora.',
    next: '“Isso nos leva à pergunta que todo investidor faz: quanto vale essa empresa? Com a palavra, o Gabriel.”',
    qa: 'E os apps de agendamento/franquias? Eles cobram taxa sobre o total e não oferecem custódia por PIN nem histórico técnico do imóvel; nosso diferencial estrutural é o Smart Split + garantia autossustentável.',
  });
}

// =============================================================================
// SLIDE 06 — VALUATION (03 · VALOR DA EMPRESA) — "boss fight"
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'DARK' });
  section(s, '03 · VALOR DA EMPRESA', true);
  title(s, 'Quanto vale o Desperrengue hoje', true);
  s.addText('VALUATION PRÉ-MONEY (ÂNCORA)', { x: M, y: 1.68, w: 6.4, h: 0.3, fontFace: F.semi, fontSize: 12, bold: true, charSpacing: 1.5, color: C.teal2, margin: 0 });
  s.addText('R$ 2,83 mi', { objectName: 'valuation-hero', x: M, y: 1.98, w: 6.6, h: 1.25, fontFace: F.black, fontSize: 74, color: C.dText, margin: 0, valign: 'middle' });
  s.addText('Faixa defensável de R$ 2,6 mi a R$ 3,2 mi — média de três métodos independentes.', { x: M, y: 3.25, w: 6.4, h: 0.62, fontFace: F.body, fontSize: 16, color: C.dMuted, margin: 0, valign: 'top' });
  // Régua de faixa
  const rx0 = M, rw = 6.3, vmin = 2.4, vmax = 3.4, X = (v) => rx0 + ((v - vmin) / (vmax - vmin)) * rw, ry = 4.25;
  s.addShape(pptx.ShapeType.roundRect, { x: rx0, y: ry, w: rw, h: 0.16, rectRadius: 0.08, fill: { color: C.d3 }, line: { color: C.d3, width: 0 } });
  s.addShape(pptx.ShapeType.roundRect, { x: X(2.6), y: ry, w: X(3.19) - X(2.6), h: 0.16, rectRadius: 0.08, fill: { color: C.client }, line: { color: C.client, width: 0 } });
  [[2.6, 'Berkus e VC · 2,60'], [3.19, 'Scorecard · 3,19']].forEach(([v, l]) => {
    s.addShape(pptx.ShapeType.ellipse, { x: X(v) - 0.11, y: ry - 0.03, w: 0.22, h: 0.22, fill: { color: C.teal2 }, line: { color: C.dBg, width: 1.5 } });
    s.addText(l, { x: X(v) - 1.0, y: ry + 0.26, w: 2.0, h: 0.3, fontFace: F.body, fontSize: 11, color: C.dMuted, align: 'center', margin: 0 });
  });
  s.addShape(pptx.ShapeType.diamond, { x: X(2.833) - 0.16, y: ry - 0.08, w: 0.32, h: 0.32, fill: { color: C.gold }, line: { color: C.dBg, width: 1.5 } });
  s.addText('Âncora 2,83', { x: X(2.833) - 0.8, y: ry - 0.45, w: 1.6, h: 0.3, fontFace: F.semi, fontSize: 11, bold: true, color: C.gold, align: 'center', margin: 0 });
  s.addText([
    { text: 'Por que este valor é honesto', options: { bold: true, color: C.dText, breakLine: true, fontFace: F.semi } },
    { text: 'Produto completo: 2.852 testes, 46 migrações, 14 Edge Functions.', options: { bullet: true, breakLine: true } },
    { text: 'Demanda validada: 91,3% de adesão declarada (N = 46).', options: { bullet: true, breakLine: true } },
    { text: 'Ainda sem receita: vendas e parcerias pesam pouco na conta.', options: { bullet: true } },
  ], { x: M, y: 4.95, w: 6.4, h: 1.6, fontFace: F.body, fontSize: 14, color: C.dMuted, margin: 0, valign: 'top', paraSpaceAfter: 3 });
  // Cartões dos métodos
  const meth = [
    ['Berkus · 5 fatores de risco', 'R$ 2,60 mi', 'Teto de R$ 1 mi por fator (ajuste Brasil). Ideia e produto fortes; vendas e parcerias ainda iniciais.'],
    ['Scorecard · Bill Payne', 'R$ 3,19 mi', 'Pré-money típico de pré-seed no Brasil (R$ 3,0 mi) × 1,06: mercado e tecnologia acima da média.'],
    ['Método VC', 'R$ 2,60 mi', 'Receita líquida do Ano 3 (R$ 4,23 mi) × 3,0 ÷ 1,6³ (TIR 60%) = R$ 3,10 mi pós-money − aporte.'],
  ];
  meth.forEach(([n, v, d], i) => {
    const y = 1.68 + i * 1.62;
    card(s, 7.35, y, 5.48, 1.48, { fill: C.d1, line: C.d3, shadow: false });
    s.addText(n, { x: 7.6, y: y + 0.14, w: 3.3, h: 0.4, fontFace: F.semi, fontSize: 15, bold: true, color: C.teal2, margin: 0, valign: 'middle' });
    s.addText(v, { x: 10.6, y: y + 0.1, w: 2.03, h: 0.48, fontFace: F.semi, fontSize: 24, bold: true, color: C.dText, align: 'right', margin: 0, valign: 'middle' });
    s.addText(d, { x: 7.6, y: y + 0.6, w: 5.03, h: 0.8, fontFace: F.body, fontSize: 13, color: C.dMuted, margin: 0, valign: 'top' });
  });
  footnote(s, 'Estimativa da equipe; premissas no Apêndice A. Fontes: Berkus/Equidam; Bill Payne; pré-seed BR R$ 2–4 mi (Corelab, 2025); marketplaces 3–6× receita (Aventis/Dealroom, 2025); TIR 50–70% (Damodaran).', true);
  notes(s, {
    t: '1:10', who: 'Gabriel',
    script: 'Estimamos o valor pré-money do Desperrengue em 2 milhões e 830 mil reais. Não é um número tirado do ar: usamos três métodos reconhecidos para startups sem receita. Pelo método Berkus, que pontua cinco riscos, chegamos a 2,6 milhões: ideia e produto são fortes, mas vendas e parcerias ainda são iniciais. Pelo Scorecard, comparando com o valor típico de uma pré-seed brasileira, de 3 milhões, ficamos 6% acima da média por causa do mercado e da tecnologia: 3,19 milhões. Pelo Método VC, partimos da receita líquida do Ano 3, que vamos detalhar no bloco de receita, aplicamos um múltiplo conservador de 3 vezes e descontamos a 60% ao ano: 2,6 milhões. A média é 2,8 milhões; nossa âncora é 2,83.',
    next: '“Com esse valor, o que estamos pedindo?”',
    qa: 'Por que não o custo de reconstruir o software? Ele superestimaria o valor em código desenvolvido com apoio de IA; preferimos métodos que o investidor usa.',
    extra: 'FRASE-PONTE OBRIGATÓRIA: “o Método VC se apoia nos motores de receita que mostraremos no bloco 04”. Conta: (2,60 + 3,19 + 2,60) ÷ 3 = 2,80 → âncora 2,83 (equivale a 15% por R$ 500 mil).',
  });
}

// =============================================================================
// SLIDE 07 — THE ASK (03 · VALOR DA EMPRESA)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'DARK' });
  section(s, '03 · VALOR DA EMPRESA', true);
  title(s, 'Pedimos R$ 500 mil por 15% da empresa', true);
  const eq = [['Pré-money', 'R$ 2,83 mi', C.d2, C.dText], ['Aporte solicitado', 'R$ 500 mil', C.client, 'FFFFFF'], ['Pós-money', 'R$ 3,33 mi', C.d2, C.dText]];
  const bw = 3.35, ops = ['+', '='];
  eq.forEach(([k, v, fill, col], i) => {
    const x = M + i * (bw + 0.68);
    card(s, x, 1.72, bw, 1.18, { fill, line: fill === C.d2 ? C.d3 : fill, shadow: false });
    s.addText(k.toUpperCase(), { x, y: 1.8, w: bw, h: 0.32, fontFace: F.semi, fontSize: 11, bold: true, charSpacing: 1.5, color: fill === C.d2 ? C.dMuted : 'D7F5F0', align: 'center', margin: 0 });
    s.addText(v, { x, y: 2.1, w: bw, h: 0.7, fontFace: F.black, fontSize: 32, color: col, align: 'center', valign: 'middle', margin: 0 });
    if (i < 2) s.addText(ops[i], { x: x + bw, y: 1.9, w: 0.68, h: 0.8, fontFace: F.semi, fontSize: 30, color: C.dMuted, align: 'center', valign: 'middle', margin: 0 });
  });
  s.addText([
    { text: 'Participação oferecida: ', options: { color: C.dMuted } },
    { text: 'R$ 500 mil ÷ R$ 3,33 mi = ', options: { color: C.dText } },
    { text: '15%', options: { color: C.gold, bold: true, fontFace: F.black } },
  ], { x: M, y: 3.0, w: CW, h: 0.45, fontFace: F.body, fontSize: 18, align: 'center', margin: 0, valign: 'middle' });
  // Donut nativo — uso dos recursos
  s.addText('Uso dos recursos · 18 meses', { x: M, y: 3.62, w: 5.9, h: 0.34, fontFace: F.semi, fontSize: 15, bold: true, color: C.dText, margin: 0 });
  const funds = [
    ['Produto e engenharia', '35%', 'R$ 175 mil', 'KYC Tier-2, lojas, squad mínima', C.blue2],
    ['Aquisição e growth', '30%', 'R$ 150 mil', '≈ 3.570 clientes a CAC R$ 42', C.teal2],
    ['Operação/compliance', '20%', 'R$ 100 mil', 'SLU, contabilidade, gateway, mediação', C.gold],
    ['Reserva de caixa', '15%', 'R$ 75 mil', 'colchão de segurança', '6B7A8F'],
  ];
  s.addChart(pptx.ChartType.doughnut, [{ name: 'Uso dos recursos', labels: funds.map((f) => f[0]), values: [35, 30, 20, 15] }], {
    x: 0.4, y: 3.98, w: 2.6, h: 2.6, holeSize: 58, chartColors: funds.map((f) => f[4]), showLegend: false,
    showValue: false, showPercent: false, showLabel: false, dataBorder: { pt: 1.5, color: C.dBg }, altText: 'Gráfico de rosca do uso dos recursos do aporte',
  });
  s.addText('R$ 500 mil', { x: 0.4, y: 5.0, w: 2.6, h: 0.56, fontFace: F.semi, fontSize: 14, bold: true, color: C.dText, align: 'center', valign: 'middle', margin: 0 });
  funds.forEach(([n, p, v, d, col], i) => {
    const y = 4.08 + i * 0.6;
    s.addShape(pptx.ShapeType.roundRect, { x: 3.2, y: y + 0.07, w: 0.2, h: 0.2, rectRadius: 0.04, fill: { color: col }, line: { color: col, width: 0 } });
    s.addText([{ text: `${n} · ${p}`, options: { bold: true, color: C.dText, fontFace: F.semi } }, { text: `  ${v}`, options: { color: col, bold: true } }], { x: 3.5, y, w: 3.15, h: 0.3, fontFace: F.body, fontSize: 12, margin: 0, valign: 'middle' });
    s.addText(d, { x: 3.5, y: y + 0.28, w: 3.15, h: 0.25, fontFace: F.body, fontSize: 10.5, color: C.dMuted, margin: 0, valign: 'middle' });
  });
  // Marcos
  s.addText('Marcos que o aporte compra', { x: 6.95, y: 3.62, w: 5.88, h: 0.34, fontFace: F.semi, fontSize: 15, bold: true, color: C.dText, margin: 0 });
  const ms = [
    ['M3', 'Empresa formal (SLU) e pagamentos reais com split bancário'],
    ['M9', '1º contrato B2B piloto do Passaporte (imobiliária)'],
    ['M12', '3 clusters urbanos no Sul de Minas'],
    ['M18', '1.000 OS/mês ≈ R$ 25 mil de receita/mês → rodada seed'],
  ];
  s.addShape(pptx.ShapeType.line, { x: 7.27, y: 4.18, w: 0, h: 2.25, line: { color: C.d3, width: 2 } });
  ms.forEach(([m, t], i) => {
    const y = 4.05 + i * 0.64;
    s.addText(m, { x: 6.95, y, w: 0.64, h: 0.36, shape: pptx.ShapeType.roundRect, rectRadius: 0.18, fill: { color: i === 3 ? C.gold : C.d2 }, line: { color: i === 3 ? C.gold : C.teal2, width: 1 }, fontFace: F.semi, fontSize: 11, bold: true, color: i === 3 ? C.dBg : C.teal2, align: 'center', valign: 'middle', margin: 0 });
    s.addText(t, { x: 7.75, y: y - 0.04, w: 5.08, h: 0.46, fontFace: F.body, fontSize: 14, color: C.dText, margin: 0, valign: 'middle' });
  });
  footnote(s, 'Diluição de 15%, dentro da faixa usual de pré-seed (10–20%, Corelab 2025). Runway ≈ 18 meses (≈ R$ 28 mil/mês). Aquisição: ~3.570 clientes a CAC de R$ 42. Receita por OS no Ano 1: R$ 25,20 (Fluxo de Caixa).', true);
  notes(s, {
    t: '0:50', who: 'Gabriel',
    script: 'Pedimos 500 mil reais por 15% da empresa. A conta é direta: 2,83 milhões pré-money mais 500 mil de aporte dá 3,33 milhões pós-money, e 500 mil dividido por 3,33 milhões são 15%, dentro da faixa usual de uma pré-seed. O dinheiro tem destino e prazo: 35% em produto e engenharia, 30% em aquisição — cerca de 3.500 clientes ao nosso custo de aquisição de 42 reais —, 20% em operação e compliance, e 15% de reserva. Em 18 meses entregamos a empresa formalizada com pagamentos reais, o primeiro contrato B2B, três cidades e mil serviços por mês, prontos para uma rodada seed.',
    next: '“E como essa empresa ganha dinheiro? É o que mostro agora.”',
    qa: 'Por que não fazer só bootstrapping? Já provamos que o modelo fecha com R$ 2.500 em uma cidade; o aporte compra velocidade para ocupar o mercado antes de concorrentes copiarem o modelo.',
  });
}

// =============================================================================
// SLIDE 08 — MODELO DE RECEITA (04 · GERAÇÃO DE RECEITA)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '04 · GERAÇÃO DE RECEITA');
  title(s, 'Ganhamos quando o serviço acontece');
  lead(s, 'Taxa só sobre a mão de obra — nunca sobre peças, nunca vendendo contatos ou anúncios.');
  card(s, M, 2.12, CW, 1.92);
  s.addText('Para onde vão R$ 500 de um serviço (R$ 300 de mão de obra + R$ 200 de peças)', { x: M + 0.25, y: 2.2, w: CW - 0.5, h: 0.36, fontFace: F.semi, fontSize: 14, bold: true, color: C.text, margin: 0 });
  s.addChart(pptx.ChartType.bar, [
    { name: 'Profissional · mão de obra líquida — R$ 255,00', labels: ['OS de R$ 500'], values: [255] },
    { name: 'Profissional · peças, taxa 0% — R$ 200,00', labels: ['OS de R$ 500'], values: [200] },
    { name: 'Desperrengue · 13,5% da mão de obra — R$ 40,50', labels: ['OS de R$ 500'], values: [40.5] },
    { name: 'Fundo de garantia · 1,5% — R$ 4,50', labels: ['OS de R$ 500'], values: [4.5] },
  ], {
    x: M + 0.1, y: 2.5, w: CW - 0.2, h: 1.5, barDir: 'bar', barGrouping: 'percentStacked', chartColors: [C.pro, '7C9BE0', C.orange, C.success],
    catAxisHidden: true, valAxisHidden: true, valGridLine: { style: 'none' }, showLegend: true, legendPos: 'b', legendFontFace: F.body, legendFontSize: 12, legendColor: C.text,
    barGapWidthPct: 25, showValue: false, altText: 'Barra 100% empilhada: divisão de uma OS de R$ 500 no Smart Split',
  });
  const motors = [
    { tag: 'HOJE', col: C.client, n: 'Motor 1 · Intermediação', big: '12–15%', body: 'sobre a mão de obra (13,5% receita + 1,5% fundo) + adicional de urgência SOS.' },
    { tag: '2027', col: C.pro, n: 'Motor 2 · Assinatura B2B', big: 'Passaporte', body: 'Imobiliárias, condomínios e seguradoras assinam o acesso ao histórico verificado dos imóveis.' },
    { tag: 'ESCALA', col: C.brand, n: 'Motor 3 · Financeiro', big: 'Float', body: 'Rendimento do saldo em custódia (100% CDI) e antecipação opcional de recebíveis.' },
  ];
  const cw = 3.95, gap = (CW - 3 * cw) / 2;
  motors.forEach((m, i) => {
    const x = M + i * (cw + gap), y = 4.2;
    card(s, x, y, cw, 2.38);
    s.addShape(pptx.ShapeType.rect, { x, y, w: cw, h: 0.07, fill: { color: m.col }, line: { color: m.col, width: 0 } });
    s.addText(m.n, { x: x + 0.25, y: y + 0.2, w: cw - 1.35, h: 0.4, fontFace: F.semi, fontSize: 15, bold: true, color: C.text, margin: 0, valign: 'middle' });
    pill(s, m.tag, x + cw - 1.08, y + 0.25, 0.85, m.col, 'FFFFFF', { h: 0.3, fs: 10 });
    s.addText(m.big, { x: x + 0.25, y: y + 0.68, w: cw - 0.5, h: 0.62, fontFace: F.black, fontSize: 30, color: m.col, margin: 0, valign: 'middle' });
    s.addText(m.body, { x: x + 0.25, y: y + 1.33, w: cw - 0.45, h: 0.98, fontFace: F.body, fontSize: 14, color: C.muted, margin: 0, valign: 'top' });
  });
  footnote(s, 'Planos de Negócio e Tributação. Tributação só sobre a comissão (CPC 47 / IFRS 15 — agente): base tributável 91% menor do que tributar o valor total do serviço.');
  notes(s, {
    t: '0:50', who: 'Gabriel',
    script: 'O Desperrengue só ganha quando o serviço acontece. Num serviço de 500 reais, 455 vão para o profissional — toda a peça e 85% da mão de obra —, 40,50 são nossa receita e 4,50 alimentam o fundo de garantia. Temos três motores. O primeiro, que já funciona no app, é a taxa de intermediação de 12 a 15% sobre a mão de obra, mais um adicional nos chamados urgentes. O segundo é assinatura B2B: imobiliárias e seguradoras pagam para consultar o histórico técnico verificado dos imóveis. O terceiro é financeiro: o rendimento do saldo em custódia e a antecipação de recebíveis. Não vendemos contatos nem anúncios, porque isso quebraria a confiança que é o nosso produto.',
    next: '“E esses motores fecham a conta? Passo ao Wagner.”',
    qa: 'Por que não publicidade? Anúncios pagos colocariam quem paga mais à frente de quem é mais confiável — o oposto do nosso ranking por reputação.',
  });
}

// =============================================================================
// SLIDE 09 — UNIT ECONOMICS + PROJEÇÃO (04 · GERAÇÃO DE RECEITA)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '04 · GERAÇÃO DE RECEITA');
  title(s, 'A conta fecha desde o primeiro cluster');
  const k = [['9,65×', 'LTV / CAC', 'LTV R$ 405 · CAC R$ 42'], ['Mês 3', 'Ponto de equilíbrio', '40 serviços por mês'], ['1,2 OS', 'Payback do CAC', '≈ 3,4 meses'], ['78,6%', 'Margem pós-impostos', 'imposto só sobre a comissão']];
  const kw = 2.9, kg = (CW - 4 * kw) / 3;
  k.forEach(([v, l, d], i) => {
    const x = M + i * (kw + kg);
    card(s, x, 1.68, kw, 1.2);
    s.addText(v, { x: x + 0.2, y: 1.74, w: kw - 0.4, h: 0.62, fontFace: F.black, fontSize: 32, color: C.brand, margin: 0, valign: 'middle' });
    s.addText([{ text: l, options: { bold: true, color: C.text, breakLine: true, fontFace: F.semi } }, { text: d, options: { color: C.muted } }], { x: x + 0.2, y: 2.34, w: kw - 0.4, h: 0.5, fontFace: F.body, fontSize: 12, margin: 0, valign: 'top' });
  });
  card(s, M, 3.05, 8.25, 3.5);
  s.addText('Ano 1 conservador · aporte de R$ 2.500 (valores em R$)', { x: M + 0.25, y: 3.13, w: 7.8, h: 0.34, fontFace: F.semi, fontSize: 14, bold: true, color: C.text, margin: 0 });
  const MM = ['M1', 'M2', 'M3', 'M4', 'M5', 'M6', 'M7', 'M8', 'M9', 'M10', 'M11', 'M12'];
  s.addChart([
    { type: pptx.ChartType.bar, data: [{ name: 'Receita bruta mensal', labels: MM, values: [324, 540, 864, 1188, 1620, 2052, 3024, 3780, 4536, 5292, 5796, 6300] }], options: { chartColors: [C.client], barGapWidthPct: 45 } },
    { type: pptx.ChartType.line, data: [{ name: 'Saldo de caixa acumulado', labels: MM, values: [1474, 1314, 1418, 1587, 2107, 2979, 2348, 2346, 2674, 3431, 4309, 5606] }], options: { chartColors: [C.orange], lineSize: 3, lineDataSymbol: 'circle', lineDataSymbolSize: 6 } },
  ], {
    x: M + 0.1, y: 3.45, w: 8.05, h: 3.05, showLegend: true, legendPos: 't', legendFontFace: F.body, legendFontSize: 12, legendColor: C.text,
    catAxisLabelFontFace: F.body, catAxisLabelFontSize: 11, catAxisLabelColor: C.muted, valAxisLabelFontFace: F.body, valAxisLabelFontSize: 11, valAxisLabelColor: C.muted,
    valAxisLabelFormatCode: '#,##0', valGridLine: { color: C.border, style: 'solid', size: 0.5 }, valAxisMinVal: 0, valAxisMaxVal: 7000, valAxisMajorUnit: 1000,
    altText: 'Gráfico combinado: receita bruta mensal (barras) e saldo de caixa acumulado (linha), M1 a M12',
  });
  card(s, 8.98, 3.05, 3.85, 3.5, { fill: C.brand, line: C.brand, shadowOp: 0.18 });
  s.addText('ESCALA EM 36 MESES', { x: 9.23, y: 3.22, w: 3.4, h: 0.3, fontFace: F.semi, fontSize: 12, bold: true, charSpacing: 1.5, color: C.teal2, margin: 0 });
  s.addText('25 clusters', { x: 9.23, y: 3.55, w: 3.4, h: 0.62, fontFace: F.black, fontSize: 30, color: 'FFFFFF', margin: 0, valign: 'middle' });
  s.addText([
    { text: 'R$ 45,6 mi', options: { bold: true, color: 'FFFFFF', fontSize: 20, fontFace: F.semi } }, { text: '  em GMV por ano', options: { color: 'D6E4F0', breakLine: true } },
    { text: 'R$ 4,23 mi', options: { bold: true, color: 'FFFFFF', fontSize: 20, fontFace: F.semi } }, { text: '  de receita líquida', options: { color: 'D6E4F0', breakLine: true } },
    { text: ' ', options: { breakLine: true, fontSize: 6 } },
    { text: 'Ano 1: ROI de +124,2% e caixa de R$ 5.605 no M12.', options: { color: 'D6E4F0', fontSize: 13 } },
  ], { x: 9.23, y: 4.25, w: 3.4, h: 2.15, fontFace: F.body, fontSize: 14, margin: 0, valign: 'top', paraSpaceAfter: 4 });
  footnote(s, 'Fluxo de Caixa (Ano 1: ticket R$ 180, 1.445 OS, GMV R$ 260,1 mil). LTV/CAC em base madura (ticket R$ 380; 4,2 pedidos/ano; 3,5 anos). Projeções, não resultados realizados.');
  notes(s, {
    t: '0:50', who: 'Wagner',
    script: 'E a conta fecha. Cada cliente vale 405 reais ao longo da vida e custa 42 para conquistar: quase dez vezes o custo, contra três vezes da referência de mercado. No cenário conservador do primeiro ano, só com 2.500 reais de capital próprio e uma cidade, atingimos o ponto de equilíbrio no terceiro mês, com 40 serviços, e fechamos o ano com mais de 5.600 reais em caixa — retorno de 124%. Como só pagamos imposto sobre a comissão, a margem pós-impostos é de 78,6%. Em escala, 25 clusters geram 45,6 milhões em volume e 4,23 milhões de receita líquida por ano — exatamente o número usado no valuation.',
    next: '“Mas números só importam se o produto funcionar. Vamos ver o produto.”',
    qa: 'Por que o saldo cai no M7? É quando começam custos fixos maiores (contabilidade, mídia e infraestrutura) previstos na rampa; o caixa nunca fica negativo.',
  });
}

// =============================================================================
// SLIDE 10 — PRODUTO: JORNADA DO CLIENTE (05 · PRODUTO)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '05 · PRODUTO');
  title(s, 'Mariana resolve em 5 passos');
  lead(s, 'Telas reais do app (v2.41.0) — modo Cliente.');
  const steps = [
    ['triagem_foto', 'Descreve o problema por foto e voz', 'Tela de triagem: cliente descreve o defeito com foto e texto ditado'],
    ['propostas_comparar', 'Compara até 3 orçamentos verificados', 'Tela de propostas recebidas de profissionais verificados'],
    ['carteira_custodia', 'Paga em custódia protegida', 'Tela da carteira mostrando valor em custódia garantida'],
    ['pin_cliente', 'Libera o pagamento com PIN', 'Tela com o código de confirmação de 4 dígitos do cliente'],
    ['passaporte_pdf', 'Recebe o Passaporte do Imóvel', 'Tela do Passaporte do Imóvel em PDF com selo de autenticidade'],
  ];
  const pw = 1.84, ph = pw * PHONE_RATIO, gap = (CW - 5 * pw - 0.24) / 4;
  steps.forEach(([img, cap, alt], i) => {
    const x = M + 0.12 + i * (pw + gap), y = 2.12;
    phone(s, img, x, y, pw, alt, { shadowOp: 0.18 });
    s.addText(String(i + 1), { x: x - 0.2, y: y - 0.2, w: 0.46, h: 0.46, shape: pptx.ShapeType.ellipse, fill: { color: C.client }, line: { color: 'FFFFFF', width: 2 }, fontFace: F.semi, fontSize: 15, bold: true, color: 'FFFFFF', align: 'center', valign: 'middle', margin: 0 });
    s.addText(cap, { x: x - 0.22, y: y + ph + 0.12, w: pw + 0.44, h: 0.56, fontFace: F.semi, fontSize: 13, color: C.text, align: 'center', valign: 'top', margin: 0 });
    if (i < 4) s.addShape(pptx.ShapeType.chevron, { x: x + pw + gap / 2 - 0.11, y: y + ph / 2 - 0.15, w: 0.22, h: 0.3, fill: { color: C.client }, line: { color: C.client, width: 0 } });
  });
  footnote(s, 'Telas capturadas do vídeo oficial de demonstração. Pagamentos em ambiente sandbox até a abertura da empresa (SLU) em Poços de Caldas/MG.');
  notes(s, {
    t: '1:10', who: 'Wagner',
    script: 'Estas são telas reais do aplicativo. Passo um: a Mariana tira uma foto do quadro de luz e explica com a própria voz o que aconteceu; a inteligência artificial organiza o pedido e mostra cuidados de segurança imediatos. Passo dois: ela recebe até três orçamentos de profissionais verificados e compara nota, serviços concluídos e preço. Passo três: paga, mas o dinheiro fica em custódia — o profissional sabe que vai receber e ela sabe que só libera quando estiver satisfeita. Passo quatro: com o serviço pronto, ela entrega um PIN de quatro dígitos e o pagamento é liberado na hora. Passo cinco: o serviço vira o Passaporte do Imóvel, um PDF com selo de autenticidade e garantia de 90 dias registrada.',
    next: '“E do outro lado do balcão, o Carlos?”',
    qa: 'E se ela não digitar o PIN? Sem contestação, o pagamento é liberado automaticamente em 24 horas; com contestação, abre a mediação com comparação das fotos de antes e depois.',
  });
}

// =============================================================================
// SLIDE 11 — PRODUTO: PROFISSIONAL + CORE LOOP (05 · PRODUTO)
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, '05 · PRODUTO');
  title(s, 'Carlos trabalha protegido e evolui');
  lead(s, 'O core loop do profissional: cada serviço bem feito vira reputação — e dinheiro mais rápido.');
  // Core loop circular
  const cx = 4.55, cy = 4.22, R = 1.4, nd = 0.56;
  s.addShape(pptx.ShapeType.ellipse, { x: cx - R, y: cy - R, w: 2 * R, h: 2 * R, fill: { color: C.bg, transparency: 100 }, line: { color: '9DB3DC', width: 2, dashType: 'dash' } });
  s.addShape(pptx.ShapeType.ellipse, { x: cx - 0.92, y: cy - 0.92, w: 1.84, h: 1.84, fill: { color: C.pro }, line: { color: C.pro, width: 0 }, shadow: shadow(0.18) });
  s.addText([
    { text: 'CORE LOOP', options: { fontSize: 10, bold: true, color: C.blue2, charSpacing: 1.5, breakLine: true, fontFace: F.semi } },
    { text: 'RTS 0→100', options: { fontSize: 18, bold: true, color: 'FFFFFF', breakLine: true, fontFace: F.black } },
    { text: 'Bronze → Diamante', options: { fontSize: 11, color: 'D6E4F0', breakLine: true } },
    { text: 'saque D+7 → D+2', options: { fontSize: 11, color: 'D6E4F0' } },
  ], { x: cx - 0.92, y: cy - 0.92, w: 1.84, h: 1.84, fontFace: F.body, align: 'center', valign: 'middle', margin: 0 });
  const loop = [
    'Chamado na região, com endereço protegido', 'Orçamento grátis, 0% em peças', 'Cliente paga em custódia',
    'Check-in com GPS e fotos na hora', 'PIN libera R$ 455 na hora', 'Avaliação cega: o RTS sobe',
  ];
  loop.forEach((t, i) => {
    const a = (-90 + i * 60) * Math.PI / 180, nx = cx + R * Math.cos(a), ny = cy + R * Math.sin(a);
    s.addText(String(i + 1), { x: nx - nd / 2, y: ny - nd / 2, w: nd, h: nd, shape: pptx.ShapeType.ellipse, fill: { color: 'FFFFFF' }, line: { color: C.pro, width: 2 }, fontFace: F.semi, fontSize: 14, bold: true, color: C.pro, align: 'center', valign: 'middle', margin: 0 });
    const lw = i === 0 || i === 3 ? 4.4 : 2.4, lh = i === 0 || i === 3 ? 0.36 : 0.56;
    let lx, ly, al;
    if (i === 0) { lx = nx - lw / 2; ly = ny - nd / 2 - lh - 0.02; al = 'center'; }
    else if (i === 3) { lx = nx - lw / 2; ly = ny + nd / 2 + 0.02; al = 'center'; }
    else if (i < 3) { lx = nx + nd / 2 + 0.1; ly = ny - lh / 2; al = 'left'; }
    else { lx = nx - nd / 2 - 0.1 - lw; ly = ny - lh / 2; al = 'right'; }
    s.addText(t, { x: lx, y: ly, w: lw, h: lh, fontFace: F.body, fontSize: 13, color: C.text, align: al, valign: 'middle', margin: 0 });
  });
  // Telas do profissional
  const scr = [['orcamento_split', 'Orçamento com Smart Split', 'Tela de orçamento separando mão de obra e peças'], ['carteira_455', 'R$ 455 na carteira, Pix no próprio CPF', 'Tela da carteira do profissional com R$ 455 disponíveis']];
  const pw = 1.6, ph = pw * PHONE_RATIO, pg = 0.5, x0 = W - M - 2 * pw - pg - 0.06;
  scr.forEach(([img, cap, alt], i) => {
    const x = x0 + i * (pw + pg);
    phone(s, img, x, 2.12, pw, alt, { shadowOp: 0.18 });
    s.addText(cap, { x: x - 0.22, y: 2.12 + ph + 0.1, w: pw + 0.44, h: 0.48, fontFace: F.semi, fontSize: 12, color: C.text, align: 'center', valign: 'top', margin: 0 });
  });
  s.addText([
    { text: 'PROVA DE ENGENHARIA', options: { bold: true, color: C.teal2, fontFace: F.semi, charSpacing: 1, breakLine: true } },
    { text: '2.852 testes Flutter · 68 testes Python · 46 migrações · 14 Edge Functions · 23 ADRs', options: { color: 'FFFFFF' } },
  ], { x: x0 - 0.75, y: 6.17, w: W - M - x0 + 0.75, h: 0.58, shape: pptx.ShapeType.roundRect, rectRadius: 0.1, fill: { color: C.dBg }, line: { color: C.dBg, width: 0 }, fontFace: F.body, fontSize: 10.5, align: 'center', valign: 'middle', margin: [0, 0.1, 0, 0.1] });
  footnote(s, 'RTS (0–100): +30 identidade verificada, +20 MEI ≥ 6 meses, +20 certificação, +6 por serviço (até 30); −50 por garantia abandonada. Engenharia: README/CI v2.41.0.');
  notes(s, {
    t: '0:50', who: 'Wagner',
    script: 'Do lado do Carlos, o app funciona como o core loop de um jogo. Ele recebe o chamado na região, mas só vê o endereço exato no dia do serviço, o que protege a moradora. Envia orçamento de graça, separando peças com taxa zero. Quando a cliente paga em custódia, ele tem certeza de que vai receber. Faz check-in com GPS e fotos tiradas na hora, o PIN libera 455 reais e ele saca por Pix na própria conta. Cada avaliação aumenta o RTS, a pontuação de confiança: ele sobe de Bronze a Diamante, recebe mais chamados e saca mais rápido, de sete para dois dias. Por trás disso há engenharia de verdade: quase três mil testes automatizados.',
    next: '“Para fechar…”',
    qa: 'Isso já está em produção? O app é funcional e testado (v2.41.0); os pagamentos rodam em sandbox até a abertura da SLU, que é o primeiro marco do aporte.',
  });
}

// =============================================================================
// SLIDE 12 — FECHAMENTO
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'COVER' });
  s.addShape(pptx.ShapeType.ellipse, { x: -2.2, y: 3.6, w: 6.6, h: 6.6, fill: { color: C.client, transparency: 86 }, line: { color: C.client, transparency: 100 } });
  s.addShape(pptx.ShapeType.ellipse, { x: 9.8, y: -2.6, w: 6.2, h: 6.2, fill: { color: C.pro, transparency: 80 }, line: { color: C.pro, transparency: 100 } });
  s.addImage({ path: A('logo_app_512.png'), x: 0.62, y: 0.55, w: 0.8, h: 0.8, altText: 'Logotipo do Desperrengue' });
  s.addText('Confiança verificada\nem cada porta aberta.', { x: 0.6, y: 1.45, w: 12.1, h: 1.45, fontFace: F.black, fontSize: 44, color: C.dText, margin: 0, valign: 'middle', lineSpacingMultiple: 0.95 });
  const nums = [['96,4%', 'contratam na informalidade hoje', C.teal2], ['0%', 'de taxa sobre peças', C.teal2], ['R$ 0', 'por verificação de identidade', C.teal2], ['R$ 500 mil', 'por 15%: o próximo passo', C.gold]];
  const nw = 2.9, ng = (CW - 4 * nw) / 3;
  nums.forEach(([v, l, col], i) => {
    const x = M + i * (nw + ng);
    card(s, x, 3.12, nw, 1.6, { fill: C.d1, line: C.d3, shadow: false });
    s.addText(v, { x: x + 0.2, y: 3.22, w: nw - 0.4, h: 0.72, fontFace: F.black, fontSize: 30, color: col, margin: 0, valign: 'middle' });
    s.addText(l, { x: x + 0.2, y: 3.95, w: nw - 0.4, h: 0.62, fontFace: F.body, fontSize: 15, color: C.dText, margin: 0, valign: 'top' });
  });
  s.addText('Convidamos vocês para esta rodada — e para ver o app funcionando agora.', { x: 0.6, y: 5.0, w: 12.1, h: 0.6, fontFace: F.semi, fontSize: 22, color: C.teal2, margin: 0, valign: 'middle' });
  s.addText('Alex · Gabriel Araújo · Wagner Oliveira · Washington Freitas', { x: 0.6, y: 6.05, w: 8, h: 0.4, fontFace: F.semi, fontSize: 15, color: C.dText, margin: 0 });
  s.addText('Desperrengue · Poços de Caldas/MG · Obrigado!', { x: 0.6, y: 6.45, w: 8, h: 0.35, fontFace: F.body, fontSize: 12, color: C.dMuted, margin: 0 });
  notes(s, {
    t: '0:20', who: 'Wagner',
    script: 'Resumindo: 96,4% ainda contratam na informalidade porque falta confiança. Entregamos essa confiança com taxa zero sobre peças, verificação a custo zero e garantia real. Pedimos 500 mil reais por 15% para chegar a três cidades em 18 meses. Obrigado — vamos ao app.',
    next: 'Demonstração ao vivo (fora dos 10 min) ou perguntas da banca — ver Apêndices A, B e C.',
    qa: 'Use os apêndices: A (valuation), B (fluxo de caixa e tributação), C (perguntas difíceis).',
    extra: 'CONTA DO TEMPO: 20+60+50+60+50+70+50+50+50+70+50+20 = 600 s = 10:00.',
  });
}

// =============================================================================
// APÊNDICE A — MEMORIAL DO VALUATION
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, 'APÊNDICE A · FORA DOS 10 MIN');
  title(s, 'Memorial de cálculo do valuation', false, { fontSize: 30 });
  const th = (t) => ({ text: t, options: { bold: true, color: 'FFFFFF', fill: { color: C.brand }, fontFace: F.semi } });
  const tot = (t) => ({ text: t, options: { bold: true, fill: { color: C.clientSoft }, color: C.successInk, fontFace: F.semi } });
  const base = { fontFace: F.body, fontSize: 11, color: C.text, valign: 'middle', border: { type: 'solid', pt: 0.5, color: C.border }, fill: { color: 'FFFFFF' }, margin: [0, 0.06, 0, 0.08] };
  s.addText('Berkus (teto R$ 1,0 mi/fator)', { x: M, y: 1.65, w: 3.9, h: 0.32, fontFace: F.semi, fontSize: 13, bold: true, color: C.brand, margin: 0 });
  s.addTable([
    [th('Fator de risco'), th('Nota'), th('R$ mi')],
    ['Ideia sólida (validada N = 46)', '80%', '0,80'], ['Protótipo / tecnologia (MVP)', '90%', '0,90'], ['Qualidade da equipe', '60%', '0,60'],
    ['Relações estratégicas', '20%', '0,20'], ['Lançamento / vendas', '10%', '0,10'], [tot('Total'), tot(''), tot('2,60')],
  ], { ...base, x: M, y: 2.0, w: 3.9, colW: [2.3, 0.7, 0.9], rowH: 0.42 });
  s.addText('Scorecard (base R$ 3,0 mi)', { x: 4.72, y: 1.65, w: 3.9, h: 0.32, fontFace: F.semi, fontSize: 13, bold: true, color: C.brand, margin: 0 });
  s.addTable([
    [th('Fator (peso)'), th('Nota'), th('Pond.')],
    ['Equipe (30%)', '90%', '0,270'], ['Mercado (25%)', '125%', '0,313'], ['Produto/tecnologia (15%)', '140%', '0,210'],
    ['Concorrência (10%)', '100%', '0,100'], ['Canais/vendas (10%)', '70%', '0,070'], ['Novo investimento (5%)', '100%', '0,050'],
    ['Outros (5%)', '100%', '0,050'], [tot('1,063 × 3,0'), tot(''), tot('3,19')],
  ], { ...base, x: 4.72, y: 2.0, w: 3.9, colW: [2.2, 0.8, 0.9], rowH: 0.36 });
  s.addText('Método VC (horizonte 3 anos)', { x: 8.93, y: 1.65, w: 3.9, h: 0.32, fontFace: F.semi, fontSize: 13, bold: true, color: C.brand, margin: 0 });
  s.addTable([
    [th('Etapa'), th('Valor')],
    ['Receita líquida Ano 3 (SOM)', 'R$ 4,23 mi'], ['Múltiplo de receita', '3,0×'], ['Valor de saída', 'R$ 12,69 mi'],
    ['TIR-alvo 60% a.a. → ÷ 1,6³', '÷ 4,096'], ['Pós-money', 'R$ 3,10 mi'], ['(−) Aporte', 'R$ 0,50 mi'], [tot('Pré-money'), tot('R$ 2,60 mi')],
  ], { ...base, x: 8.93, y: 2.0, w: 3.9, colW: [2.4, 1.5], rowH: 0.4 });
  card(s, M, 5.5, CW, 1.05, { fill: C.surface, line: C.border, shadow: false });
  s.addText([
    { text: 'Triangulação: ', options: { bold: true, color: C.text, fontFace: F.semi } },
    { text: '(2,60 + 3,19 + 2,60) ÷ 3 = R$ 2,80 mi → âncora R$ 2,83 mi (R$ 500 mil = 15% de R$ 3,33 mi pós-money). ', options: {} },
    { text: 'Não usado: ', options: { bold: true, color: C.text, fontFace: F.semi } },
    { text: 'custo de reposição do software — superestima o valor de código desenvolvido com apoio de IA. Notas atribuídas pela equipe; sujeitas à revisão do investidor.', options: {} },
  ], { x: M + 0.25, y: 5.55, w: CW - 0.5, h: 0.95, fontFace: F.body, fontSize: 12, color: C.muted, margin: 0, valign: 'middle' });
  footnote(s, 'Fontes: Dave Berkus/Equidam (teto US$ 500 mil/fator, ajustado para R$ 1,0 mi); Bill Payne (pesos do Scorecard); Corelab 2025 (pré-seed BR R$ 2–4 mi); Aventis Advisors/Dealroom 2025 (3–6× receita); Damodaran (TIR 50–70%). SOM: Tabela de Fatos F19.');
  notes(s, { t: 'fora do tempo', who: 'Gabriel', script: 'Slide de apoio para perguntas sobre o valuation. Mostre que cada nota é justificável e que o resultado é consistente entre os três métodos.', next: 'Voltar às perguntas.', qa: 'Por que múltiplo 3×? É o piso da faixa de marketplaces tradicionais (3–6× receita líquida); escolhemos o conservador por sermos pré-receita.' });
}

// =============================================================================
// APÊNDICE B — FLUXO DE CAIXA ANO 1 + TRIBUTAÇÃO
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, 'APÊNDICE B · FORA DOS 10 MIN');
  title(s, 'Fluxo de caixa projetado do Ano 1 e eficiência tributária', false, { fontSize: 30 });
  const th = (t) => ({ text: t, options: { bold: true, color: 'FFFFFF', fill: { color: C.brand }, fontFace: F.semi, align: 'center' } });
  const rl = (t, b) => ({ text: t, options: { bold: !!b, fontFace: b ? F.semi : F.body, align: 'left' } });
  const n = (arr, b) => arr.map((v) => ({ text: v, options: { bold: !!b, align: 'right' } }));
  const rows = [
    [th('R$'), ...['M1', 'M2', 'M3', 'M4', 'M5', 'M6', 'M7', 'M8', 'M9', 'M10', 'M11', 'M12'].map(th), th('Ano 1')],
    [rl('Serviços (OS)'), ...n(['15', '25', '40', '55', '75', '95', '120', '150', '180', '210', '230', '250', '1.445'])],
    [rl('GMV'), ...n(['2.700', '4.500', '7.200', '9.900', '13.500', '17.100', '21.600', '27.000', '32.400', '37.800', '41.400', '45.000', '260.100'])],
    [rl('Receita bruta', true), ...n(['324', '540', '864', '1.188', '1.620', '2.052', '3.024', '3.780', '4.536', '5.292', '5.796', '6.300', '35.316'], true)],
    [rl('Margem de contribuição'), ...n(['264', '440', '704', '968', '1.320', '1.672', '2.519', '3.148', '3.778', '4.407', '4.827', '5.247', '29.296'])],
    [rl('Custos fixos'), ...n(['(1.290)', '(600)', '(600)', '(800)', '(800)', '(800)', '(3.150)', '(3.150)', '(3.450)', '(3.650)', '(3.950)', '(3.950)', '(26.190)'])],
    [rl('Fluxo líquido'), ...n(['(1.026)', '(160)', '104', '168', '520', '872', '(631)', '(2)', '328', '757', '877', '1.297', '3.106'])],
    [rl('Saldo acumulado', true), ...n(['1.474', '1.314', '1.418', '1.587', '2.107', '2.979', '2.348', '2.346', '2.674', '3.431', '4.309', '5.606', '5.606'], true)],
  ];
  s.addTable(rows, { x: M, y: 1.7, w: CW, colW: [1.85, ...Array(12).fill(0.78), 1.12], rowH: 0.38, fontFace: F.body, fontSize: 10.5, color: C.text, valign: 'middle', border: { type: 'solid', pt: 0.5, color: C.border }, fill: { color: 'FFFFFF' }, margin: [0, 0.05, 0, 0.05] });
  s.addText('Tributação por OS de R$ 500 (Simples Nacional, Anexo III)', { x: M, y: 4.95, w: 6.6, h: 0.32, fontFace: F.semi, fontSize: 13, bold: true, color: C.brand, margin: 0 });
  const t2h = (t) => ({ text: t, options: { bold: true, color: 'FFFFFF', fill: { color: C.brand }, fontFace: F.semi } });
  s.addTable([
    [t2h('Métrica'), t2h('Tributar o total'), t2h('Smart Split (CPC 47)')],
    ['Base tributável', 'R$ 500,00', 'R$ 45,00 (−91%)'], ['Tributos (11,33%)', 'R$ 56,65', 'R$ 5,10'],
    [{ text: 'Resultado por OS', options: { bold: true } }, { text: '−R$ 16,15', options: { color: C.danger, bold: true } }, { text: '+R$ 35,40 (78,6%)', options: { color: C.successInk, bold: true } }],
  ], { x: M, y: 5.3, w: 6.6, colW: [2.2, 2.0, 2.4], rowH: 0.32, fontFace: F.body, fontSize: 11, color: C.text, valign: 'middle', border: { type: 'solid', pt: 0.5, color: C.border }, fill: { color: 'FFFFFF' }, margin: [0, 0.06, 0, 0.08] });
  card(s, 7.4, 4.95, 5.43, 1.62, { fill: C.surface, line: C.border, shadow: false });
  s.addText([
    { text: 'Leitura: ', options: { bold: true, color: C.text, fontFace: F.semi } },
    { text: 'equilíbrio no M3 (40 OS), retorno do aporte no M6 e ROI de +124,2% no M12. O saldo nunca fica negativo; a queda no M7 reflete a entrada de custos fixos planejados (contabilidade, mídia, infraestrutura).', options: {} },
  ], { x: 7.6, y: 5.02, w: 5.05, h: 1.48, fontFace: F.body, fontSize: 12, color: C.muted, margin: 0, valign: 'middle' });
  footnote(s, 'Fonte: docs/Fluxo de Caixa.md §7 (valores arredondados ao real) e Planos de Negócio e Tributação §2. Cenário conservador: ticket R$ 180; receita = 12% do GMV.');
  notes(s, { t: 'fora do tempo', who: 'Gabriel / Wagner', script: 'Slide de apoio para perguntas sobre caixa e impostos.', next: 'Voltar às perguntas.', qa: 'O que muda com o aporte? A rampa acelera para três clusters; o modelo unitário (receita por OS, CAC) é o mesmo.' });
}

// =============================================================================
// APÊNDICE C — PERGUNTAS DIFÍCEIS
// =============================================================================
{
  const s = pptx.addSlide({ masterName: 'LIGHT' });
  section(s, 'APÊNDICE C · FORA DOS 10 MIN');
  title(s, 'Respostas às perguntas mais difíceis', false, { fontSize: 30 });
  const qa = [
    ['E se cliente e profissional fecharem por fora?', 'Atacamos a causa: 0% sobre peças e taxa só sobre a mão de obra. Fora do app eles perdem a garantia de 90 dias, a custódia, a reputação (RTS) e o Passaporte do Imóvel.'],
    ['Um conluio pode drenar o fundo de garantia de 1,5%?', 'Não compensa: o cliente não escolhe o 2º profissional (despacho cego que exclui vínculos), o repasse retido do infrator é confiscado primeiro e a taxa de 15% já ficou retida — prejuízo esperado de −15%.'],
    ['Selfie e CNH violam a LGPD?', 'Minimização: a verificação roda no aparelho, guardamos só hashes e metadados com consentimento, removemos EXIF/GPS das fotos e oferecemos exclusão de conta pelo próprio app.'],
    ['Existe risco de vínculo trabalhista?', 'O profissional define preço, agenda, raio e aceite, sem metas nem exclusividade; a plataforma atua como intermediadora (cláusula-mandato, art. 653 do Código Civil).'],
    ['O Fisco não vai tributar o valor total?', 'Atuamos como agente (CPC 47 / IFRS 15): o split na fonte segrega 85% da mão de obra e 100% das peças, e a NFS-e é emitida só sobre a comissão — base tributável 91% menor.'],
  ];
  qa.forEach(([q, a], i) => {
    const y = 1.68 + i * 0.97;
    card(s, M, y, CW, 0.86, { shadow: false });
    s.addText(`${i + 1}`, { x: M + 0.18, y: y + 0.2, w: 0.46, h: 0.46, shape: pptx.ShapeType.ellipse, fill: { color: C.brand }, line: { color: C.brand, width: 0 }, fontFace: F.semi, fontSize: 13, bold: true, color: 'FFFFFF', align: 'center', valign: 'middle', margin: 0 });
    s.addText(q, { x: M + 0.85, y: y + 0.06, w: 3.6, h: 0.74, fontFace: F.semi, fontSize: 13, bold: true, color: C.text, margin: 0, valign: 'middle' });
    s.addText(a, { x: M + 4.6, y: y + 0.06, w: CW - 4.8, h: 0.74, fontFace: F.body, fontSize: 12, color: C.muted, margin: 0, valign: 'middle' });
  });
  footnote(s, 'Base: docs/apresentacao/ROTEIRO_COMO_APRESENTAR_BANCA.md §5, README §4 (Teoria dos Jogos do conluio), ADR-0013 (exclusão LGPD) e docs/juridico_e_contabil_slu.');
  notes(s, { t: 'fora do tempo', who: 'Equipe', script: 'Slide de apoio para a arguição.', next: '—', qa: 'Responda em até 20 segundos e devolva com uma pergunta: “isso responde à sua dúvida?”' });
}

// =============================================================================
// Pós-processamento: transições (Fade em todos; Morph em 06→07 e 10→11)
// =============================================================================
const FADE = '<p:transition spd="med"><p:fade/></p:transition>';
const MORPH = '<mc:AlternateContent xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"><mc:Choice xmlns:p159="http://schemas.microsoft.com/office/powerpoint/2015/09/main" Requires="p159"><p:transition spd="slow"><p159:morph option="byObject"/></p:transition></mc:Choice><mc:Fallback><p:transition spd="slow"><p:fade/></p:transition></mc:Fallback></mc:AlternateContent>';
const MORPH_SLIDES = new Set([7, 11]);

(async () => {
  const buf = await pptx.write({ outputType: 'nodebuffer' });
  const zip = await JSZip.loadAsync(buf);
  const slides = Object.keys(zip.files).filter((f) => /^ppt\/slides\/slide\d+\.xml$/.test(f));
  for (const f of slides) {
    const n = Number(f.match(/slide(\d+)\.xml/)[1]);
    let xml = await zip.file(f).async('string');
    const tr = MORPH_SLIDES.has(n) ? MORPH : FADE;
    if (xml.includes('</p:clrMapOvr>')) xml = xml.replace('</p:clrMapOvr>', `</p:clrMapOvr>${tr}`);
    else xml = xml.replace('</p:sld>', `${tr}</p:sld>`);
    zip.file(f, xml);
  }
  const out = await zip.generateAsync({ type: 'nodebuffer', compression: 'DEFLATE' });
  fs.writeFileSync(OUT, out);
  console.log('OK', OUT, (out.length / 1024 / 1024).toFixed(2), 'MB', slides.length, 'slides');
})();
