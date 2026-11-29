import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);

const WORKSPACE_ROOT = path.resolve('c:/00_Desperrengue');
const OUT_DIR = path.join(WORKSPACE_ROOT, 'docs', 'apresentacao');
const AUDIT_DIR = path.resolve(
  'C:/Users/Wagner Oliveira/.gemini/antigravity/brain/6c36ac07-7911-4b00-a2b4-9cef8c1b53cd/scratch/slide_audit_v2'
);
const FONTS_DIR = path.join(WORKSPACE_ROOT, 'app', 'assets', 'fonts');
const LOGO_SVG_PATH = path.join(WORKSPACE_ROOT, 'app', 'assets', 'icons', 'desperrengue_logo.svg');
const LOGO_PNG_PATH = path.join(WORKSPACE_ROOT, 'app', 'assets', 'icons', 'play_store_512.png');

const TEAM_MEMBERS = [
  { init: 'AL', name: 'Alex', color: '#38BDF8' },
  { init: 'GA', name: 'Gabriel Araújo', color: '#10B981' },
  { init: 'WO', name: 'Wagner Oliveira', color: '#FF6B00' },
  { init: 'WF', name: 'Washington Freitas', color: '#A78BFA' },
];
const TEAM_INLINE = 'Alex • Gabriel Araújo • Wagner Oliveira • Washington Freitas';

function ensureTools() {
  const toolDir = path.join(os.tmpdir(), 'desperrengue-slides-tools');
  const pptxEntry = path.join(toolDir, 'node_modules', 'pptxgenjs', 'dist', 'pptxgen.cjs.js');
  const pdfLibEntry = path.join(toolDir, 'node_modules', 'pdf-lib', 'cjs', 'index.js');
  if (!fs.existsSync(pptxEntry) || !fs.existsSync(pdfLibEntry)) {
    fs.mkdirSync(toolDir, { recursive: true });
    execFileSync(
      process.platform === 'win32' ? 'npm.cmd' : 'npm',
      ['install', '--no-save', 'pptxgenjs@3.12.0', 'pdf-lib@1.17.1'],
      { cwd: toolDir, stdio: 'inherit', shell: process.platform === 'win32' }
    );
  }
  return { PptxGenJS: require(pptxEntry), pdfLib: require(pdfLibEntry) };
}

function findBrowser() {
  const candidates = [
    'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
  ];
  const exe = candidates.find((p) => fs.existsSync(p));
  if (!exe) throw new Error('Chrome/Edge não encontrado.');
  return exe;
}

function esc(str) {
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function buildEmbeddedFontsCss() {
  const specs = [
    { file: 'Inter-Regular.ttf', family: 'Inter', weight: 400 },
    { file: 'Inter-Medium.ttf', family: 'Inter', weight: 500 },
    { file: 'Inter-SemiBold.ttf', family: 'Inter', weight: 600 },
    { file: 'Inter-Bold.ttf', family: 'Inter', weight: 700 },
    { file: 'PlusJakartaSans-SemiBold.ttf', family: 'Plus Jakarta Sans', weight: 600 },
    { file: 'PlusJakartaSans-Bold.ttf', family: 'Plus Jakarta Sans', weight: 700 },
    { file: 'PlusJakartaSans-ExtraBold.ttf', family: 'Plus Jakarta Sans', weight: 800 },
  ];
  return specs
    .map((f) => {
      const p = path.join(FONTS_DIR, f.file);
      if (!fs.existsSync(p)) return '';
      const b64 = fs.readFileSync(p).toString('base64');
      return `@font-face{font-family:'${f.family}';src:url('data:font/ttf;base64,${b64}') format('truetype');font-weight:${f.weight};font-style:normal;font-display:swap;}`;
    })
    .join('\n');
}

// ============================================================================
// MICRO-ÍCONES SVG MINIMALISTAS (ESTILO LINEAR / STRIPE) & LOGOTIPO OFICIAL
// ============================================================================

let _svgUid = 0;
function getLogoInlineSvg(size = 40) {
  const uid = ++_svgUid;
  return fs
    .readFileSync(LOGO_SVG_PATH, 'utf8')
    .replace(/<\?xml[^?]*\?>\s*/g, '')
    .replace(/width="1024"/, `width="${size}"`)
    .replace(/height="1024"/, `height="${size}"`)
    .replace(/navyBg/g, `navyBg_${uid}`)
    .replace(/orangeAccent/g, `orangeAccent_${uid}`);
}

function iconSvg(name, color = '#FF6B00', size = 16) {
  const paths = {
    shield: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/>',
    zap: '<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>',
    lock: '<rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
    split: '<path d="M16 3h5v5"/><path d="M8 3H3v5"/><path d="M12 22v-8.3a4 4 0 0 0-1.17-2.83L3 3"/><path d="m15 9 6-6"/>',
    doc: '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/>',
    users: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
    cpu: '<rect x="4" y="4" width="16" height="16" rx="2"/><rect x="9" y="9" width="6" height="6"/><path d="M15 2v2M15 20v2M2 15h2M2 9h2M20 15h2M20 9h2M9 2v2M9 20v2"/>',
    layers: '<polygon points="12 2 2 7 12 12 22 7 12 2"/><polyline points="2 17 12 22 22 17"/><polyline points="2 12 12 17 22 12"/>',
    radar: '<circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="6"/><circle cx="12" cy="12" r="2"/>',
    award: '<circle cx="12" cy="8" r="6"/><path d="M15.477 12.89 17 22l-5-3-5 3 1.523-9.11"/>',
    check: '<polyline points="20 6 9 17 4 12"/>',
    x: '<line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/>',
    building: '<rect x="4" y="2" width="16" height="20" rx="2"/><path d="M9 22v-4h6v4M8 6h.01M16 6h.01M12 6h.01M12 10h.01M12 14h.01M16 10h.01M16 14h.01M8 10h.01M8 14h.01"/>',
    alert: '<path d="M10.29 3.86 1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/>',
  };
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="${color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${paths[name] || paths.zap}</svg>`;
}

// ============================================================================
// SVGs DE DADOS & DIAGRAMAS (ESTILO LINEAR / PITCH / APPLE KEYNOTE)
// ============================================================================

function svgSurveyChart() {
  const uid = ++_svgUid;
  const rows = [
    { label: 'Rejeição a pagar moedas/leads antecipados (Prestadores, n₂=18)', pct: 100.0, c1: '#FF6B00', c2: '#FB923C', note: '18 / 18' },
    { label: 'Contratação informal: boca a boca ou WhatsApp (Moradores, n₁=28)', pct: 96.4, c1: '#0284C7', c2: '#38BDF8', note: '27 / 28' },
    { label: 'Adesão validada c/ biometria + garantia real (Total N=46)', pct: 91.3, c1: '#059669', c2: '#34D399', note: '42 / 46' },
    { label: 'Medo de receber desconhecidos sem triagem KYC (Moradores, n₁=28)', pct: 60.7, c1: '#D97706', c2: '#FBBF24', note: '17 / 28' },
    { label: 'Ofício como renda principal da família (Prestadores, n₂=18)', pct: 55.6, c1: '#7C3AED', c2: '#A78BFA', note: '10 / 18' },
    { label: 'Uso atual de apps tradicionais de classificados (Moradores, n₁=28)', pct: 3.6, c1: '#DC2626', c2: '#F87171', note: '1 / 28' },
  ];
  const w = 640;
  const h = 358;
  let defs = '';
  let bars = '';
  rows.forEach((r, idx) => {
    const gId = `sb_${uid}_${idx}`;
    defs += `<linearGradient id="${gId}" x1="0%" y1="0%" x2="100%" y2="0%"><stop offset="0%" stop-color="${r.c1}"/><stop offset="100%" stop-color="${r.c2}"/></linearGradient>`;
    const y = 24 + idx * 54;
    const barW = Math.max(10, (r.pct / 100) * 435);
    bars += `
      <text x="6" y="${y}" fill="#E2E8F0" font-size="12.5" font-weight="600" font-family="Inter, Segoe UI, sans-serif">${esc(r.label)}</text>
      <rect x="6" y="${y + 8}" width="435" height="20" rx="6" fill="rgba(255,255,255,0.03)" stroke="rgba(255,255,255,0.08)" stroke-width="1"/>
      <rect x="6" y="${y + 8}" width="${barW.toFixed(1)}" height="20" rx="6" fill="url(#${gId})"/>
      <text x="456" y="${y + 23}" fill="${r.c2}" font-size="14.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">${r.pct.toFixed(1)}%</text>
      <text x="526" y="${y + 22}" fill="#64748B" font-size="12" font-family="Cascadia Mono, Consolas, monospace">(${r.note})</text>
    `;
  });
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" width="100%" height="${h}"><defs>${defs}</defs>${bars}</svg>`;
}

function svgTamSamSom() {
  const uid = ++_svgUid;
  return `
  <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 560 358" width="100%" height="358">
    <defs>
      <radialGradient id="tamG_${uid}" cx="50%" cy="45%" r="55%">
        <stop offset="0%" stop-color="#38BDF8" stop-opacity="0.22"/>
        <stop offset="100%" stop-color="#38BDF8" stop-opacity="0.04"/>
      </radialGradient>
      <radialGradient id="samG_${uid}" cx="50%" cy="45%" r="55%">
        <stop offset="0%" stop-color="#10B981" stop-opacity="0.28"/>
        <stop offset="100%" stop-color="#10B981" stop-opacity="0.06"/>
      </radialGradient>
      <radialGradient id="somG_${uid}" cx="50%" cy="45%" r="55%">
        <stop offset="0%" stop-color="#FF6B00" stop-opacity="0.45"/>
        <stop offset="100%" stop-color="#FF6B00" stop-opacity="0.14"/>
      </radialGradient>
    </defs>

    <circle cx="192" cy="182" r="158" fill="url(#tamG_${uid})" stroke="#38BDF8" stroke-opacity="0.65" stroke-width="1.8"/>
    <circle cx="192" cy="212" r="113" fill="url(#samG_${uid})" stroke="#10B981" stroke-opacity="0.8" stroke-width="1.8"/>
    <circle cx="192" cy="248" r="65" fill="url(#somG_${uid})" stroke="#FF6B00" stroke-width="2.2"/>

    <text x="192" y="54" text-anchor="middle" fill="#7DD3FC" font-size="11.5" font-weight="700" letter-spacing="1.2" font-family="Inter, Segoe UI, sans-serif">TAM BRASIL</text>
    <text x="192" y="76" text-anchor="middle" fill="#FFFFFF" font-size="17" font-weight="800" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">R$ 142,8 Bi / ano</text>

    <text x="192" y="131" text-anchor="middle" fill="#34D399" font-size="11.5" font-weight="700" letter-spacing="1.1" font-family="Inter, Segoe UI, sans-serif">SAM DIGITAL PIX</text>
    <text x="192" y="153" text-anchor="middle" fill="#FFFFFF" font-size="16" font-weight="800" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">R$ 38,4 Bi / ano</text>

    <text x="192" y="238" text-anchor="middle" fill="#FDBA74" font-size="11" font-weight="700" letter-spacing="1" font-family="Inter, Segoe UI, sans-serif">SOM (36M)</text>
    <text x="192" y="259" text-anchor="middle" fill="#FFFFFF" font-size="16" font-weight="800" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">R$ 45,6 Mi</text>
    <text x="192" y="277" text-anchor="middle" fill="#E2E8F0" font-size="10.5" font-family="Inter, Segoe UI, sans-serif">142,5 mil OS/ano</text>

    <!-- Callouts -->
    <line x1="330" y1="80" x2="372" y2="68" stroke="#38BDF8" stroke-opacity="0.6" stroke-width="1.4" stroke-dasharray="4 3"/>
    <rect x="372" y="22" width="182" height="86" rx="10" fill="rgba(255,255,255,0.04)" stroke="rgba(56,189,248,0.35)"/>
    <text x="384" y="43" fill="#7DD3FC" font-size="11.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">TAM • 42,0M Domicílios</text>
    <text x="384" y="62" fill="#CBD5E1" font-size="11" font-family="Inter, Segoe UI, sans-serif">Gasto médio R$ 3.400/ano</text>
    <text x="384" y="79" fill="#94A3B8" font-size="11" font-family="Inter, Segoe UI, sans-serif">Receita Pot.: R$ 13,26 Bi</text>
    <text x="384" y="96" fill="#64748B" font-size="10" font-family="Inter, Segoe UI, sans-serif">IBGE Censo • ANAMACO</text>

    <line x1="298" y1="168" x2="372" y2="168" stroke="#10B981" stroke-opacity="0.7" stroke-width="1.4" stroke-dasharray="4 3"/>
    <rect x="372" y="124" width="182" height="86" rx="10" fill="rgba(255,255,255,0.04)" stroke="rgba(16,185,129,0.4)"/>
    <text x="384" y="145" fill="#34D399" font-size="11.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">SAM • 19,2M Domicílios</text>
    <text x="384" y="164" fill="#CBD5E1" font-size="11" font-family="Inter, Segoe UI, sans-serif">Cidades &gt;150k hab. + Pix</text>
    <text x="384" y="181" fill="#94A3B8" font-size="11" font-family="Inter, Segoe UI, sans-serif">Receita Pot.: R$ 3,56 Bi</text>
    <text x="384" y="198" fill="#64748B" font-size="10" font-family="Inter, Segoe UI, sans-serif">Ticket R$ 320 × 6,25 OS/ano</text>

    <line x1="256" y1="262" x2="372" y2="270" stroke="#FF6B00" stroke-opacity="0.8" stroke-width="1.4" stroke-dasharray="4 3"/>
    <rect x="372" y="226" width="182" height="96" rx="10" fill="rgba(255,107,0,0.08)" stroke="rgba(255,107,0,0.55)"/>
    <text x="384" y="247" fill="#FF8A3D" font-size="11.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">SOM • 0,12% do SAM</text>
    <text x="384" y="266" fill="#CBD5E1" font-size="11" font-family="Inter, Segoe UI, sans-serif">25 clusters urbanos (36m)</text>
    <text x="384" y="284" fill="#34D399" font-size="11.5" font-weight="700" font-family="Inter, Segoe UI, sans-serif">Receita Líq.: R$ 4,23 Mi/ano</text>
    <text x="384" y="303" fill="#94A3B8" font-size="10.5" font-family="Inter, Segoe UI, sans-serif">Ano 1 Lean: 1.445 OS (R$ 260k)</text>
  </svg>`;
}

function svgCashFlowChart() {
  const uid = ++_svgUid;
  const months = ['M1', 'M2', 'M3', 'M4', 'M5', 'M6', 'M7', 'M8', 'M9', 'M10', 'M11', 'M12'];
  const rev = [324, 540, 864, 1188, 1620, 2052, 3024, 3780, 4536, 5292, 5796, 6300];
  const cash = [1474, 1314, 1418, 1587, 2107, 2979, 2348, 2346, 2674, 3431, 4309, 5606];
  const maxVal = 6600;
  const chartX = 56;
  const chartY = 26;
  const chartW = 552;
  const chartH = 205;

  let grid = '';
  [0, 1500, 3000, 4500, 6000].forEach((v) => {
    const py = chartY + chartH - (v / maxVal) * chartH;
    grid += `<line x1="${chartX}" y1="${py.toFixed(1)}" x2="${chartX + chartW}" y2="${py.toFixed(1)}" stroke="rgba(255,255,255,0.07)" stroke-width="1" stroke-dasharray="3 3"/>`;
    grid += `<text x="${chartX - 8}" y="${(py + 4).toFixed(1)}" text-anchor="end" fill="#64748B" font-size="10" font-family="Cascadia Mono, Consolas, monospace">R$${(v / 1000).toFixed(1)}k</text>`;
  });

  let bars = '';
  const pts = [];
  let dots = '';
  months.forEach((m, i) => {
    const step = chartW / 12;
    const cx = chartX + step * i + step / 2;
    const bh = (rev[i] / maxVal) * chartH;
    const by = chartY + chartH - bh;
    const barFill = i === 2 ? `url(#barOr_${uid})` : `url(#barBl_${uid})`;
    bars += `<rect x="${(cx - 11).toFixed(1)}" y="${by.toFixed(1)}" width="22" height="${bh.toFixed(1)}" rx="5" fill="${barFill}"/>`;
    bars += `<text x="${cx.toFixed(1)}" y="${chartY + chartH + 16}" text-anchor="middle" fill="${i === 2 ? '#FF8A3D' : '#94A3B8'}" font-size="10.5" font-weight="${i === 2 ? '700' : '600'}" font-family="Inter, Segoe UI, sans-serif">${m}</text>`;

    const ly = chartY + chartH - (cash[i] / maxVal) * chartH;
    pts.push(`${cx.toFixed(1)},${ly.toFixed(1)}`);
    dots += `<circle cx="${cx.toFixed(1)}" cy="${ly.toFixed(1)}" r="4" fill="#34D399" stroke="#070A12" stroke-width="1.6"/>`;
  });

  const firstX = (chartX + chartW / 24).toFixed(1);
  const lastX = (chartX + chartW - chartW / 24).toFixed(1);
  const baseY = (chartY + chartH).toFixed(1);
  const areaPts = `${firstX},${baseY} ${pts.join(' ')} ${lastX},${baseY}`;

  const m3x = chartX + (chartW / 12) * 2.5;
  const m6x = chartX + (chartW / 12) * 5.5;

  return `
  <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 630 278" width="100%" height="278">
    <defs>
      <linearGradient id="barBl_${uid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#38BDF8" stop-opacity="0.95"/><stop offset="100%" stop-color="#0284C7" stop-opacity="0.45"/></linearGradient>
      <linearGradient id="barOr_${uid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#FF8A3D"/><stop offset="100%" stop-color="#EA580C" stop-opacity="0.7"/></linearGradient>
      <linearGradient id="cashAr_${uid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#10B981" stop-opacity="0.28"/><stop offset="100%" stop-color="#10B981" stop-opacity="0.0"/></linearGradient>
    </defs>
    ${grid}
    ${bars}
    <polygon fill="url(#cashAr_${uid})" points="${areaPts}"/>
    <polyline fill="none" stroke="#34D399" stroke-width="2.6" points="${pts.join(' ')}"/>
    ${dots}
    <rect x="${(m3x - 62).toFixed(1)}" y="2" width="124" height="19" rx="9" fill="rgba(255,107,0,0.16)" stroke="rgba(255,107,0,0.45)"/>
    <text x="${m3x.toFixed(1)}" y="15" text-anchor="middle" fill="#FF8A3D" font-size="10" font-weight="700" font-family="Inter, Segoe UI, sans-serif">Break-Even (M3: 40 OS)</text>
    <rect x="${(m6x - 56).toFixed(1)}" y="2" width="112" height="19" rx="9" fill="rgba(16,185,129,0.15)" stroke="rgba(16,185,129,0.45)"/>
    <text x="${m6x.toFixed(1)}" y="15" text-anchor="middle" fill="#34D399" font-size="10" font-weight="700" font-family="Inter, Segoe UI, sans-serif">Payback Seed (M6)</text>

    <rect x="112" y="259" width="12" height="10" rx="2.5" fill="#38BDF8"/>
    <text x="130" y="268" fill="#CBD5E1" font-size="11" font-family="Inter, Segoe UI, sans-serif">Receita Bruta (Ano 1: R$ 35.316)</text>
    <line x1="362" y1="264" x2="384" y2="264" stroke="#34D399" stroke-width="2.5"/>
    <circle cx="373" cy="264" r="3.5" fill="#34D399"/>
    <text x="392" y="268" fill="#CBD5E1" font-size="11" font-family="Inter, Segoe UI, sans-serif">Saldo Caixa (M12: R$ 5.605,54)</text>
  </svg>`;
}

function svgSmartSplitBar() {
  const uid = ++_svgUid;
  return `
  <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 156" width="100%" height="156">
    <defs>
      <linearGradient id="spEm_${uid}" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="#059669"/><stop offset="100%" stop-color="#10B981"/></linearGradient>
      <linearGradient id="spBl_${uid}" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="#0284C7"/><stop offset="100%" stop-color="#38BDF8"/></linearGradient>
      <linearGradient id="spOr_${uid}" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="#EA580C"/><stop offset="100%" stop-color="#FF6B00"/></linearGradient>
      <linearGradient id="spRd_${uid}" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="#B91C1C"/><stop offset="100%" stop-color="#EF4444"/></linearGradient>
    </defs>

    <text x="0" y="20" fill="#34D399" font-size="12.5" font-weight="700" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">DESPERRENGUE SMART SPLIT (OS R$ 500 = R$ 300 Mão de Obra + R$ 200 Peças NF-e)</text>
    <text x="1120" y="20" text-anchor="end" fill="#FBBF24" font-size="12" font-weight="700" font-family="Inter, Segoe UI, sans-serif">Prestador recebe R$ 455,00 (91,0% GMV) • +R$ 55/OS frente ao legado • Fundo 1,5%: R$ 4,50</text>

    <rect x="0" y="30" width="571" height="38" rx="7" fill="url(#spEm_${uid})"/>
    <text x="285" y="54" text-anchor="middle" fill="#031C14" font-size="13" font-weight="800" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Mão de Obra Líq. Prestador: R$ 255,00 (85% MO)</text>
    <rect x="575" y="30" width="445" height="38" rx="7" fill="url(#spBl_${uid})"/>
    <text x="797" y="54" text-anchor="middle" fill="#061829" font-size="13" font-weight="800" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Peças 0% Taxa: R$ 200,00 (100%)</text>
    <rect x="1024" y="30" width="84" height="38" rx="6" fill="url(#spOr_${uid})"/>
    <text x="1066" y="53" text-anchor="middle" fill="#FFFFFF" font-size="11.5" font-weight="800" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">R$ 40,50</text>
    <rect x="1111" y="30" width="9" height="38" rx="2.5" fill="#F59E0B"/>

    <text x="0" y="100" fill="#F87171" font-size="12.5" font-weight="700" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">APPS LEGADOS (Taxa Linear 20% sobre Total + Compra Prévia de Moedas)</text>
    <rect x="0" y="110" width="896" height="35" rx="7" fill="rgba(255,255,255,0.08)" stroke="rgba(255,255,255,0.1)"/>
    <text x="448" y="132" text-anchor="middle" fill="#E2E8F0" font-size="12.5" font-weight="600" font-family="Inter, Segoe UI, sans-serif">Prestador recebe R$ 400,00 (R$ 200 Peças + R$ 200 MO — confisco efetivo de 33,3% a 50% da MO)</text>
    <rect x="900" y="110" width="220" height="35" rx="7" fill="url(#spRd_${uid})"/>
    <text x="1010" y="132" text-anchor="middle" fill="#FFFFFF" font-size="13" font-weight="800" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Retenção Legada: R$ 100,00</text>
  </svg>`;
}

function svgUmlUseCase() {
  const uid = ++_svgUid;
  const stick = (cx, cy, label, sub, color) => `
    <g>
      <circle cx="${cx}" cy="${cy}" r="13.5" fill="rgba(255,255,255,0.03)" stroke="${color}" stroke-width="2.2"/>
      <line x1="${cx}" y1="${cy + 13.5}" x2="${cx}" y2="${cy + 44}" stroke="${color}" stroke-width="2.2"/>
      <line x1="${cx - 17}" y1="${cy + 25}" x2="${cx + 17}" y2="${cy + 25}" stroke="${color}" stroke-width="2.2"/>
      <line x1="${cx}" y1="${cy + 44}" x2="${cx - 13}" y2="${cy + 65}" stroke="${color}" stroke-width="2.2"/>
      <line x1="${cx}" y1="${cy + 44}" x2="${cx + 13}" y2="${cy + 65}" stroke="${color}" stroke-width="2.2"/>
      <text x="${cx}" y="${cy + 83}" text-anchor="middle" fill="${color}" font-size="12.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">${esc(label)}</text>
      ${sub ? `<text x="${cx}" y="${cy + 98}" text-anchor="middle" fill="#94A3B8" font-size="10.2" font-family="Inter, Segoe UI, sans-serif">${esc(sub)}</text>` : ''}
    </g>`;

  const uc = (cx, cy, rx, ry, t1, t2, stroke) => `
    <g>
      <ellipse cx="${cx}" cy="${cy}" rx="${rx}" ry="${ry}" fill="rgba(255,255,255,0.04)" stroke="${stroke}" stroke-width="1.6"/>
      <text x="${cx}" y="${t2 ? cy - 4 : cy + 4}" text-anchor="middle" fill="#F8FAFC" font-size="11.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">${esc(t1)}</text>
      ${t2 ? `<text x="${cx}" y="${cy + 12}" text-anchor="middle" fill="#94A3B8" font-size="10.2" font-family="Inter, Segoe UI, sans-serif">${esc(t2)}</text>` : ''}
    </g>`;

  return `
  <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1160 500" width="100%" height="500">
    <defs>
      <marker id="umlArr_${uid}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto">
        <path d="M 0 1 L 10 5 L 0 9 z" fill="#94A3B8"/>
      </marker>
      <marker id="umlGen_${uid}" viewBox="0 0 12 12" refX="10" refY="6" markerWidth="9" markerHeight="9" orient="auto">
        <path d="M 0 1 L 11 6 L 0 11 z" fill="#070A12" stroke="#CBD5E1" stroke-width="1.5"/>
      </marker>
    </defs>

    <rect x="200" y="10" width="760" height="480" rx="16" fill="rgba(255,255,255,0.02)" stroke="rgba(255,255,255,0.14)" stroke-width="1.6"/>
    <text x="580" y="33" text-anchor="middle" fill="#E2E8F0" font-size="13.5" font-weight="800" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">«system» Ecossistema Desperrengue (Dual-Role + Cofre CEO + Motor KYC/Escrow)</text>

    ${stick(92, 32, 'Usuário Unificado', '(Dual-Role Auth)', '#E2E8F0')}
    ${stick(92, 183, 'Cliente / Morador', '(Demanda B2C)', '#FF8A3D')}
    ${stick(92, 353, 'Profissional MEI', '(33 Categorias)', '#38BDF8')}

    <line x1="92" y1="173" x2="92" y2="140" stroke="#CBD5E1" stroke-width="1.5" marker-end="url(#umlGen_${uid})"/>
    <path d="M 48 388 L 22 388 L 22 88 L 66 88" fill="none" stroke="#CBD5E1" stroke-width="1.5" marker-end="url(#umlGen_${uid})"/>

    ${stick(1068, 50, 'Gateway & Gov', '(PIX / SEFAZ / SERPRO)', '#34D399')}
    ${stick(1068, 210, 'Motor Antifraude', '(Escrow / Skip Locked)', '#A78BFA')}
    ${stick(1068, 370, 'CEO Soberano', '(Dual-APK / Tesouraria)', '#FBBF24')}

    ${uc(355, 74, 122, 26, 'UC01: Onboarding & KYC 3D', 'Liveness Oval + ISO ID-1 + OCR', '#10B981')}
    ${uc(355, 144, 122, 26, 'UC02: Abrir OS (Voz/SOS)', 'Strip EXIF + 33 Categorias', '#FF6B00')}
    ${uc(355, 214, 122, 26, 'UC03: Contratar & Smart Escrow', 'PIX Custódia + Taxa 0% Peças', '#FF6B00')}
    ${uc(355, 284, 122, 26, 'UC04: Validar PIN 4 Dígitos', 'Check-out ou Silent Duress', '#10B981')}
    ${uc(355, 354, 122, 26, 'UC05: Enviar Orçamento Grátis', 'Smart Split (V_MO vs V_Mat)', '#38BDF8')}
    ${uc(355, 424, 122, 26, 'UC06: Check-in/Out Forense', 'GPS ≤ 150m + dHash 64-bit', '#38BDF8')}

    ${uc(735, 74, 130, 26, 'UC07: Auditar VIO / NF-e 44d', 'PKCS#7 / SEFAZ / Anti-Swap 180s', '#10B981')}
    ${uc(735, 144, 130, 26, 'UC08: Geo-Privacy Lock HMAC', 'Raio 500–800m até 00:00 SP', '#A78BFA')}
    ${uc(735, 214, 130, 26, 'UC09: Passaporte ABNT 5674', 'PDF Vetorial + Selo SHA-256', '#10B981')}
    ${uc(735, 284, 130, 26, 'UC10: Mediação 3 Camadas', 'SLA 6h/24h + Clawback + Pool', '#EF4444')}
    ${uc(735, 354, 130, 26, 'UC11: Maturação D+N & PIX', 'Carve-Out 1,5% + Same-Holder', '#38BDF8')}
    ${uc(735, 424, 130, 26, 'UC12: Cockpit CEO & DRE CPC47', 'Cofre Monocrático + DP + Pacote', '#F59E0B')}

    <line x1="115" y1="66" x2="233" y2="74" stroke="#CBD5E1" stroke-width="1.35"/>
    <line x1="115" y1="203" x2="233" y2="146" stroke="#FF8A3D" stroke-width="1.35"/>
    <line x1="115" y1="214" x2="233" y2="214" stroke="#FF8A3D" stroke-width="1.35"/>
    <line x1="115" y1="226" x2="233" y2="280" stroke="#FF8A3D" stroke-width="1.35"/>
    <path d="M 115 242 C 195 344, 495 342, 606 291" fill="none" stroke="#F87171" stroke-width="1.45" opacity="0.85"/>
    <line x1="115" y1="373" x2="233" y2="354" stroke="#38BDF8" stroke-width="1.35"/>
    <line x1="115" y1="393" x2="233" y2="424" stroke="#38BDF8" stroke-width="1.35"/>

    <line x1="865" y1="74" x2="1044" y2="74" stroke="#34D399" stroke-width="1.35"/>
    <line x1="865" y1="354" x2="1044" y2="104" stroke="#34D399" stroke-width="1.2" opacity="0.7"/>
    <line x1="865" y1="144" x2="1044" y2="228" stroke="#A78BFA" stroke-width="1.3"/>
    <line x1="865" y1="284" x2="1044" y2="248" stroke="#A78BFA" stroke-width="1.35"/>
    <line x1="865" y1="354" x2="1044" y2="263" stroke="#A78BFA" stroke-width="1.3"/>
    <line x1="865" y1="424" x2="1044" y2="403" stroke="#FBBF24" stroke-width="1.45"/>

    <line x1="477" y1="74" x2="601" y2="74" stroke="#94A3B8" stroke-width="1.35" stroke-dasharray="5 4" marker-end="url(#umlArr_${uid})"/>
    <text x="539" y="67" text-anchor="middle" fill="#34D399" font-size="10.2" font-weight="700" font-family="Cascadia Mono, Consolas, monospace">&lt;&lt;include&gt;&gt;</text>

    <line x1="477" y1="144" x2="601" y2="144" stroke="#94A3B8" stroke-width="1.35" stroke-dasharray="5 4" marker-end="url(#umlArr_${uid})"/>
    <text x="539" y="137" text-anchor="middle" fill="#A78BFA" font-size="10.2" font-weight="700" font-family="Cascadia Mono, Consolas, monospace">&lt;&lt;include&gt;&gt;</text>

    <line x1="477" y1="214" x2="601" y2="214" stroke="#94A3B8" stroke-width="1.35" stroke-dasharray="5 4" marker-end="url(#umlArr_${uid})"/>
    <text x="539" y="207" text-anchor="middle" fill="#34D399" font-size="10.2" font-weight="700" font-family="Cascadia Mono, Consolas, monospace">&lt;&lt;include&gt;&gt;</text>

    <line x1="605" y1="284" x2="481" y2="284" stroke="#F87171" stroke-width="1.35" stroke-dasharray="5 4" marker-end="url(#umlArr_${uid})"/>
    <text x="543" y="277" text-anchor="middle" fill="#F87171" font-size="10.2" font-weight="700" font-family="Cascadia Mono, Consolas, monospace">&lt;&lt;extend&gt;&gt;</text>

    <line x1="477" y1="354" x2="601" y2="354" stroke="#94A3B8" stroke-width="1.35" stroke-dasharray="5 4" marker-end="url(#umlArr_${uid})"/>
    <text x="539" y="347" text-anchor="middle" fill="#38BDF8" font-size="10.2" font-weight="700" font-family="Cascadia Mono, Consolas, monospace">&lt;&lt;include&gt;&gt;</text>
  </svg>`;
}

function svgArchitectureLayers() {
  const uid = ++_svgUid;
  return `
  <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1160 492" width="100%" height="492">
    <defs>
      <marker id="archA_${uid}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6.5" markerHeight="6.5" orient="auto">
        <path d="M 0 1 L 10 5 L 0 9 z" fill="#38BDF8"/>
      </marker>
    </defs>

    <!-- LAYER 1 -->
    <rect x="14" y="8" width="1132" height="104" rx="14" fill="rgba(255,255,255,0.03)" stroke="rgba(255,107,0,0.65)" stroke-width="1.8"/>
    <text x="32" y="31" fill="#FF8A3D" font-size="12.5" font-weight="800" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">CAMADA 1 — FRONTEND PRESENTATION (Flutter 3.47 / Dart 3.13 • Android, iOS &amp; Web PWA • 120 FPS / 8,33ms)</text>

    <rect x="32" y="43" width="256" height="56" rx="9" fill="rgba(7,10,18,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="160" y="66" text-anchor="middle" fill="#F8FAFC" font-size="12.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">App Público Dual-Role (main.dart)</text>
    <text x="160" y="85" text-anchor="middle" fill="#94A3B8" font-size="11" font-family="Inter, Segoe UI, sans-serif">ClientShell + ProviderShell (480px)</text>

    <rect x="306" y="43" width="256" height="56" rx="9" fill="rgba(245,158,11,0.07)" stroke="rgba(245,158,11,0.55)"/>
    <text x="434" y="66" text-anchor="middle" fill="#FBBF24" font-size="12.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">APK CEO Isolado (main_founder.dart)</text>
    <text x="434" y="85" text-anchor="middle" fill="#94A3B8" font-size="11" font-family="Inter, Segoe UI, sans-serif">Zero-Footprint + Ofuscado + FLAG_SECURE</text>

    <rect x="580" y="43" width="272" height="56" rx="9" fill="rgba(7,10,18,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="716" y="66" text-anchor="middle" fill="#F8FAFC" font-size="12.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Visão &amp; Mapas In-App</text>
    <text x="716" y="85" text-anchor="middle" fill="#94A3B8" font-size="11" font-family="Inter, Segoe UI, sans-serif">Liveness Oval + ISO ID-1 + FlutterMap 100%</text>

    <rect x="870" y="43" width="258" height="56" rx="9" fill="rgba(7,10,18,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="999" y="66" text-anchor="middle" fill="#F8FAFC" font-size="12.5" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">IHC &amp; Estado 120 Hz</text>
    <text x="999" y="85" text-anchor="middle" fill="#94A3B8" font-size="11" font-family="Inter, Segoe UI, sans-serif">Riverpod + GoRouter + RepaintBoundary</text>

    <line x1="290" y1="112" x2="290" y2="134" stroke="#38BDF8" stroke-width="1.8" marker-end="url(#archA_${uid})"/>
    <line x1="870" y1="112" x2="870" y2="134" stroke="#38BDF8" stroke-width="1.8" marker-end="url(#archA_${uid})"/>

    <!-- LAYER 2 & 3 -->
    <rect x="14" y="136" width="1132" height="98" rx="14" fill="rgba(255,255,255,0.03)" stroke="rgba(56,189,248,0.65)" stroke-width="1.8"/>
    <text x="32" y="159" fill="#7DD3FC" font-size="12.5" font-weight="800" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">CAMADA 2 &amp; 3 — APPLICATION STATE, SPECULATIVE PIPELINE &amp; WORKER ISOLATES (Off-Main Thread)</text>

    <rect x="32" y="170" width="265" height="52" rx="9" fill="rgba(7,10,18,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="164" y="192" text-anchor="middle" fill="#F8FAFC" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">SpeculativePipeline &amp; Cache 0 ms</text>
    <text x="164" y="210" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">GPS Warm-up + RAM L1 (96 MiB) + Badges O(1)</text>

    <rect x="312" y="170" width="268" height="52" rx="9" fill="rgba(16,185,129,0.07)" stroke="rgba(16,185,129,0.55)"/>
    <text x="446" y="192" text-anchor="middle" fill="#34D399" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Guardas Forenses (Isolate.run)</text>
    <text x="446" y="210" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">dHash 64b + MAD + Strip EXIF + Laplaciano</text>

    <rect x="595" y="170" width="265" height="52" rx="9" fill="rgba(7,10,18,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="727" y="192" text-anchor="middle" fill="#F8FAFC" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">KYC On-Device Tier-0 (R$ 0,00)</text>
    <text x="727" y="210" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">ML Kit Face/OCR/Barcode + Match 128-D</text>

    <rect x="875" y="170" width="253" height="52" rx="9" fill="rgba(7,10,18,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="1001" y="192" text-anchor="middle" fill="#F8FAFC" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Motor PDF &amp; DP Financeira</text>
    <text x="1001" y="210" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">Passaporte ABNT + 5 DPs + Monte Carlo</text>

    <line x1="290" y1="234" x2="290" y2="260" stroke="#38BDF8" stroke-width="1.8" marker-end="url(#archA_${uid})"/>
    <line x1="870" y1="234" x2="870" y2="260" stroke="#38BDF8" stroke-width="1.8" marker-end="url(#archA_${uid})"/>

    <!-- SERVERLESS & PYTHON -->
    <rect x="14" y="262" width="675" height="96" rx="14" fill="rgba(255,255,255,0.03)" stroke="rgba(167,139,250,0.65)" stroke-width="1.8"/>
    <text x="32" y="284" fill="#C4B5FD" font-size="12" font-weight="800" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">CAMADA 3B — 11 EDGE FUNCTIONS (Deno / TypeScript • TLS 1.3)</text>
    <text x="32" y="306" fill="#E2E8F0" font-size="11.2" font-family="Cascadia Mono, Consolas, monospace">• asaas-webhook-guard | pix-webhook | kyc-argon-vision-gate</text>
    <text x="32" y="326" fill="#E2E8F0" font-size="11.2" font-family="Cascadia Mono, Consolas, monospace">• kyc-carbon-webhook | ceo-treasury-authority | ceo-vault-authority</text>
    <text x="32" y="346" fill="#94A3B8" font-size="11.2" font-family="Cascadia Mono, Consolas, monospace">• voice-triage-structurer | enviar-email-aprovacao | excluir-conta | ...</text>

    <rect x="705" y="262" width="441" height="96" rx="14" fill="rgba(255,255,255,0.03)" stroke="rgba(16,185,129,0.65)" stroke-width="1.8"/>
    <text x="723" y="284" fill="#34D399" font-size="12" font-weight="800" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">MICROSSERVIÇO kyc_engine (Python 3.12 + FastAPI)</text>
    <text x="723" y="306" fill="#E2E8F0" font-size="11.2" font-family="Inter, Segoe UI, sans-serif">• Argon Vision (Gemini) + Grounding 2D + NF-e 44d</text>
    <text x="723" y="326" fill="#E2E8F0" font-size="11.2" font-family="Inter, Segoe UI, sans-serif">• Carbon Crypto: VIO PKCS#7, EF.SOD, SERPRO mTLS</text>
    <text x="723" y="346" fill="#94A3B8" font-size="11.2" font-family="Inter, Segoe UI, sans-serif">• WORM AES-256-GCM + SHAP (LGPD Art. 20)</text>

    <line x1="350" y1="358" x2="350" y2="384" stroke="#38BDF8" stroke-width="1.8" marker-end="url(#archA_${uid})"/>
    <line x1="925" y1="358" x2="925" y2="384" stroke="#38BDF8" stroke-width="1.8" marker-end="url(#archA_${uid})"/>

    <!-- LAYER 4 -->
    <rect x="14" y="386" width="1132" height="98" rx="14" fill="rgba(16,185,129,0.04)" stroke="rgba(16,185,129,0.7)" stroke-width="2"/>
    <text x="32" y="409" fill="#34D399" font-size="12.5" font-weight="800" letter-spacing="0.4" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">CAMADA 4 — DATA &amp; IMMUTABLE LEDGER (Supabase Cloud: PostgreSQL 17 • 42 Migrações SQL • Auth GoTrue • Realtime WSS • Storage RLS)</text>

    <rect x="32" y="421" width="265" height="51" rx="9" fill="rgba(15,23,42,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="164" y="442" text-anchor="middle" fill="#F8FAFC" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Ledgers Append-Only &amp; BIGINT</text>
    <text x="164" y="460" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">warranty_pool_ledger + escrow_maturation</text>

    <rect x="312" y="421" width="268" height="51" rx="9" fill="rgba(15,23,42,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="446" y="442" text-anchor="middle" fill="#F8FAFC" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">RPCs SECURITY DEFINER &amp; DAG</text>
    <text x="446" y="460" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">Locks R1&lt;R2&lt;R3&lt;R4 (Zero Deadlock)</text>

    <rect x="595" y="421" width="265" height="51" rx="9" fill="rgba(15,23,42,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="727" y="442" text-anchor="middle" fill="#F8FAFC" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">Cofres private.* &amp; RLS Forçado</text>
    <text x="727" y="460" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">Geo-Privacy HMAC + Vault CEO SHA-256</text>

    <rect x="875" y="421" width="253" height="51" rx="9" fill="rgba(15,23,42,0.85)" stroke="rgba(255,255,255,0.1)"/>
    <text x="1001" y="442" text-anchor="middle" fill="#F8FAFC" font-size="12" font-weight="700" font-family="Plus Jakarta Sans, Segoe UI, sans-serif">9 Índices + Realtime WSS</text>
    <text x="1001" y="460" text-anchor="middle" fill="#94A3B8" font-size="10.8" font-family="Inter, Segoe UI, sans-serif">BBox O(log N+K) + SKIP LOCKED</text>
  </svg>`;
}

// ============================================================================
// DEFINIÇÃO EDITORIAL DOS 24 SLIDES (EQUIPE DE 4 + DESIGN LINEAR / APPLE)
// ============================================================================

function teamChipsHtml() {
  return TEAM_MEMBERS.map(
    (m) => `
    <div class="team-chip">
      <span class="team-av" style="background:${m.color}22;color:${m.color};border-color:${m.color}55">${m.init}</span>
      <span class="team-nm">${esc(m.name)}</span>
    </div>`
  ).join('');
}

function buildSlidesData() {
  return [
    // SLIDE 01: CAPA CINEMATOGRÁFICA
    {
      num: 1,
      theme: 'theme-cover',
      act: 'DEFESA ACADÊMICA',
      title: 'Capa Executiva — Desperrengue',
      footerTag: 'v2.36.0',
      isCover: true,
      notes: `ABERTURA (0:00–0:45): Cumprimentem a banca em nome dos quatro integrantes (Alex, Gabriel Araújo, Wagner Oliveira e Washington Freitas). "Bom dia/Boa noite professores. Apresentamos o Desperrengue — um ecossistema distribuído multi-modo que resolve matematicamente a insegurança residencial, o confisco sobre peças e a cobrança injusta por moedas."`,
      html: `
        <div class="cover-wrap">
          <div class="cover-top">
            <div class="eyebrow-pill pill-orange">DEFESA ACADÊMICA &amp; ARQUITETURA DE NEGÓCIOS • POÇOS DE CALDAS / MG • 2026</div>
            <div class="eyebrow-pill pill-glass">VERSÃO AUDITADA v2.36.0</div>
          </div>

          <div class="cover-hero">
            <div class="cover-logo-halo">
              <div class="cover-logo-box">${getLogoInlineSvg(82)}</div>
            </div>
            <div>
              <h1 class="cover-title">DESPERRENGUE</h1>
              <p class="cover-sub">Ecossistema Multi-Modo de Serviços Residenciais com <span class="hl-emerald">Smart Split (0% Peças)</span>, <span class="hl-orange">Custódia em 3 Camadas</span> e <span class="hl-blue">KYC Biométrico Zero-Trust</span></p>
              <div class="team-bar">
                <span class="team-lbl">EQUIPE</span>
                ${teamChipsHtml()}
              </div>
            </div>
          </div>

          <div class="kpi-strip kpi-4">
            <div class="glass-card top-emerald">
              <div class="kpi-val hl-emerald">R$ 0,00</div>
              <div class="kpi-lbl">Custo Marginal KYC On-Device</div>
              <div class="kpi-sub">Liveness 3D + OCR + dHash local</div>
            </div>
            <div class="glass-card top-orange">
              <div class="kpi-val hl-orange">0% Peças</div>
              <div class="kpi-lbl">Anti-Bypass Smart Split</div>
              <div class="kpi-sub">12%–15% apenas s/ Mão de Obra</div>
            </div>
            <div class="glass-card top-blue">
              <div class="kpi-val hl-blue">9,65×</div>
              <div class="kpi-lbl">Relação LTV / CAC</div>
              <div class="kpi-sub">Break-Even Mês 3 • ROI +124,2%</div>
            </div>
            <div class="glass-card top-amber">
              <div class="kpi-val hl-amber">826+</div>
              <div class="kpi-lbl">Testes Automatizados</div>
              <div class="kpi-sub">762+ Flutter • 64 Python • 622 SQL</div>
            </div>
          </div>
        </div>`,
    },

    // SLIDE 02: AGENDA TIMELINE
    {
      num: 2,
      theme: 'theme-act1',
      act: 'ROTEIRO DA DEFESA',
      title: 'Estrutura Lógica da Apresentação (5 Atos)',
      subtitle: 'Da dor empírica comprovada à arquitetura distribuída em produção — 18 tópicos organizados',
      footerTag: 'Roteiro de Banca • 20 Minutos (4 Apresentadores) + Live Demo',
      notes: `SLIDE 02: Expliquem a narrativa de 5 Atos com clareza: Contexto & Mercado → Proposta de Valor & Negócios → Finanças, Cenários & Tributação → Engenharia de Requisitos & UML → Arquitetura Real & Prova de Qualidade.`,
      html: `
        <div class="timeline-track">
          <div class="timeline-beam"></div>
          <div class="tl-node">
            <div class="tl-dot" style="border-color:#FF6B00;color:#FF8A3D">01</div>
            <div class="glass-card top-orange tl-card">
              <div class="badge badge-orange">SLIDES 03–07</div>
              <h3>Contexto &amp; Propósito</h3>
              <ul>
                <li>Introdução (3 Patologias)</li>
                <li>Motivação (Pesquisa N=46)</li>
                <li>Objetivos Geral &amp; Específicos</li>
                <li>Público-Alvo &amp; TAM/SAM/SOM</li>
                <li>Missão, Visão e Valores</li>
              </ul>
            </div>
          </div>
          <div class="tl-node">
            <div class="tl-dot" style="border-color:#10B981;color:#34D399">02</div>
            <div class="glass-card top-emerald tl-card">
              <div class="badge badge-emerald">SLIDES 08–10</div>
              <h3>Valor &amp; Negócios</h3>
              <ul>
                <li>Proposta de Valor Bilateral</li>
                <li>Lean Canvas (9 Blocos)</li>
                <li>Unit Economics (9,65×)</li>
                <li>Fluxo de Caixa Ano 1</li>
                <li>Balanced Scorecard (BSC)</li>
              </ul>
            </div>
          </div>
          <div class="tl-node">
            <div class="tl-dot" style="border-color:#F59E0B;color:#FBBF24">03</div>
            <div class="glass-card top-amber tl-card">
              <div class="badge badge-amber">SLIDES 11–14</div>
              <h3>Finanças &amp; Tributo</h3>
              <ul>
                <li>Modelo de Precificação</li>
                <li>Cenário Lean (MVP)</li>
                <li>Cenário Ideal (Escala)</li>
                <li>Enquadramento Tributário</li>
                <li>CPC 47 &amp; Anexo III (6%)</li>
              </ul>
            </div>
          </div>
          <div class="tl-node">
            <div class="tl-dot" style="border-color:#38BDF8;color:#7DD3FC">04</div>
            <div class="glass-card top-blue tl-card">
              <div class="badge badge-blue">SLIDES 15–20</div>
              <h3>Especificação &amp; UML</h3>
              <ul>
                <li>Especificação do Projeto</li>
                <li>Personas (3 Arquetípicas)</li>
                <li>Histórias do Usuário (US)</li>
                <li>Requisitos RF &amp; RNF (ISO)</li>
                <li>Diagrama de Caso de Uso</li>
              </ul>
            </div>
          </div>
          <div class="tl-node">
            <div class="tl-dot" style="border-color:#A78BFA;color:#C4B5FD">05</div>
            <div class="glass-card top-purple tl-card">
              <div class="badge badge-purple">SLIDES 21–24</div>
              <h3>Arquitetura &amp; Prova</h3>
              <ul>
                <li>Arquitetura 4 Camadas</li>
                <li>Backend, Frontend &amp; APIs</li>
                <li>Ferramentas &amp; Red Team</li>
                <li>Qualidade &amp; Roadmap</li>
                <li>Live Demo &amp; Arguição</li>
              </ul>
            </div>
          </div>
        </div>
        <div class="callout-glass mt-16">
          <strong>Tese da Apresentação:</strong> Cada conceito de negócio deste trabalho está ligado a uma <em>invariante matemática/fiscal</em> e a um <em>módulo auditável em código real</em>.
        </div>`,
    },

    // SLIDE 03: INTRODUÇÃO
    {
      num: 3,
      theme: 'theme-act1',
      act: 'ATO I • CONTEXTO E MERCADO',
      title: 'Introdução: A Crise de Confiança nos Serviços Residenciais',
      subtitle: 'Por que um setor de demanda inelástica (72,4M domicílios) ainda opera na informalidade analógica',
      footerTag: 'Referencial: Akerlof (1970) • Lei nº 8.245/91 • ABNT NBR 5674',
      notes: `SLIDE 03: Baseado em George Akerlof (O Mercado dos Limões, 1970). Sem triagem biométrica, os bons profissionais saem dos aplicativos e resta insegurança doméstica + evasão por fora.`,
      html: `
        <div class="grid-3 gap-18">
          <div class="glass-card top-crimson">
            <div class="well-row">
              <div class="icon-well well-crimson">${iconSvg('alert', '#F87171')}</div>
              <span class="badge badge-crimson">PATOLOGIA 1 • PRÉ-CONTRATO</span>
            </div>
            <h3>Seleção Adversa (Akerlof)</h3>
            <p class="card-p">Ausência de verificação biométrica e documental bilateral impede distinguir bons especialistas de agentes oportunistas — gerando risco físico dentro do lar.</p>
            <div class="mini-stat hl-crimson">Venda predatória de moedas pune quem trabalha</div>
          </div>
          <div class="glass-card top-amber">
            <div class="well-row">
              <div class="icon-well well-amber">${iconSvg('split', '#FBBF24')}</div>
              <span class="badge badge-amber">PATOLOGIA 2 • TRANSAÇÃO</span>
            </div>
            <h3>Evasão por Bitributação</h3>
            <p class="card-p">Apps legados cobram 20%–30% sobre o valor bruto total, incluindo peças compradas pelo técnico, confiscando até <strong>50% da mão de obra</strong> e induzindo ao <em>bypass</em>.</p>
            <div class="mini-stat hl-amber">Inviabilidade econômica para serviços com insumos</div>
          </div>
          <div class="glass-card top-purple">
            <div class="well-row">
              <div class="icon-well well-purple">${iconSvg('doc', '#C4B5FD')}</div>
              <span class="badge badge-purple">PATOLOGIA 3 • PÓS-SERVIÇO</span>
            </div>
            <h3>Risco Moral &amp; Apagão Técnico</h3>
            <p class="card-p">Pagamento direto sem custódia desampara o morador diante de vícios ocultos após a saída do técnico e não gera prontuário técnico para vistorias.</p>
            <div class="mini-stat hl-purple">Zero memória predial (ABNT NBR 5674)</div>
          </div>
        </div>
        <div class="glass-card top-emerald mt-18">
          <div class="badge badge-emerald">TESE CENTRAL DO DESPERRENGUE — 3 PILARES ARQUITETURAIS INTEGRADOS</div>
          <div class="wide-cols">
            <div class="pillar-item">
              <div class="icon-well well-emerald">${iconSvg('split', '#34D399')}</div>
              <div><strong class="hl-emerald">1. Smart Split Assimétrico</strong><br/><span>0% de taxa sobre peças com NF-e e orçamento 100% gratuito.</span></div>
            </div>
            <div class="pillar-item">
              <div class="icon-well well-blue">${iconSvg('shield', '#7DD3FC')}</div>
              <div><strong class="hl-blue">2. Garantia em 3 Camadas</strong><br/><span>Custódia PIN + SLA 6h/24h + 2º especialista via Pool 1,5% e Clawback.</span></div>
            </div>
            <div class="pillar-item">
              <div class="icon-well well-orange">${iconSvg('lock', '#FF8A3D')}</div>
              <div><strong class="hl-orange">3. KYC 3D &amp; Passaporte</strong><br/><span>Liveness/OCR a R$ 0,00 + Laudo predial SHA-256 (ABNT NBR 5674).</span></div>
            </div>
          </div>
        </div>`,
    },

    // SLIDE 04: MOTIVAÇÃO (N = 46)
    {
      num: 4,
      theme: 'theme-act1',
      act: 'ATO I • CONTEXTO E MERCADO',
      title: 'Motivação: Evidência Empírica Bilateral (N = 46)',
      subtitle: 'Pesquisa de campo estratificada (The Mom Test / Customer Discovery): 28 moradores + 18 prestadores MEIs',
      footerTag: 'Pesquisa Aplicada • Estrato A (n₁=28) & Estrato B (n₂=18)',
      notes: `SLIDE 04: Mostre os números da pesquisa de campo: 96,4% na informalidade, 100% de rejeição dos profissionais a moedas e 91,3% de adesão ao modelo do Desperrengue.`,
      html: `
        <div class="grid-2-asym">
          <div class="glass-card">
            <div class="card-head">Dados Auditados de Campo (N = 46 Entrevistados)</div>
            ${svgSurveyChart()}
          </div>
          <div class="col-stack">
            <div class="glass-card top-crimson">
              <div class="kpi-inline"><span class="hl-crimson big-num">96,4%</span><span>Informalidade</span></div>
              <p class="card-p">27 de 28 moradores contratam apenas por indicação (78,6%) ou grupos de WhatsApp (17,9%) — apenas <strong>3,6%</strong> usam apps atuais.</p>
            </div>
            <div class="glass-card top-orange">
              <div class="kpi-inline"><span class="hl-orange big-num">100%</span><span>Rejeição a Moedas</span></div>
              <p class="card-p">Todos os 18 prestadores rejeitam pagar antecipado por contatos frios; <strong>55,6%</strong> dependem do ofício como sustento familiar.</p>
            </div>
            <div class="glass-card top-emerald">
              <div class="kpi-inline"><span class="hl-emerald big-num">91,3%</span><span>Adoção Projetada</span></div>
              <p class="card-p">42 de 46 respondentes validaram adesão imediata mediante biometria prévia, custódia por PIN e taxa 0% em peças.</p>
            </div>
          </div>
        </div>`,
    },

    // SLIDE 05: OBJETIVOS
    {
      num: 5,
      theme: 'theme-act1',
      act: 'ATO I • CONTEXTO E MERCADO',
      title: 'Objetivos: Geral e Específicos',
      subtitle: 'Metas tecnológicas, econômicas e regulatórias verificáveis no sistema entregue',
      footerTag: 'Engenharia Orientada a Evidências • LGPD • CDC • ABNT',
      notes: `SLIDE 05: Leia o Objetivo Geral e destaque os 5 objetivos específicos mensuráveis que viraram módulos reais no código.`,
      html: `
        <div class="glass-card top-orange hero-obj mb-16">
          <div class="badge badge-orange">OBJETIVO GERAL</div>
          <p class="hero-statement">Desenvolver e validar uma plataforma digital multi-modo segura, financeiramente justa e atuarialmente autossustentável para intermediação de serviços residenciais e emergenciais, erradicando a venda de leads, a evasão por bitributação de peças e o risco moral pós-serviço.</p>
        </div>
        <div class="grid-5-objs">
          <div class="glass-card top-emerald">
            <div class="well-row"><div class="icon-well well-emerald">${iconSvg('users', '#34D399')}</div><span class="obj-idx hl-emerald">OE-01</span></div>
            <h4>KYC Bilateral R$ 0</h4>
            <p>Validar CPF (Mód. 11), Liveness 3D e OCR ISO ID-1 <em>on-device</em> para cliente e técnico sem custo por bureau.</p>
          </div>
          <div class="glass-card top-blue">
            <div class="well-row"><div class="icon-well well-blue">${iconSvg('split', '#7DD3FC')}</div><span class="obj-idx hl-blue">OE-02</span></div>
            <h4>Smart Split Anti-Bypass</h4>
            <p>Segregar Mão de Obra (12%–15%) de Peças fiscais (0%), tornando permanecer no app mais vantajoso que sair.</p>
          </div>
          <div class="glass-card top-amber">
            <div class="well-row"><div class="icon-well well-amber">${iconSvg('shield', '#FBBF24')}</div><span class="obj-idx hl-amber">OE-03</span></div>
            <h4>Garantia 3 Camadas</h4>
            <p>Custodiar pagamentos via PIN de 4 dígitos, maturação D+2/D+5/D+7 e Fundo 1,5% com <em>Clawback</em> e SLA 6h/24h.</p>
          </div>
          <div class="glass-card top-purple">
            <div class="well-row"><div class="icon-well well-purple">${iconSvg('lock', '#C4B5FD')}</div><span class="obj-idx hl-purple">OE-04</span></div>
            <h4>Privacidade Zero-Trust</h4>
            <p>Ocultar endereço exato em raio HMAC 500–800m até 00:00 do dia agendado e expurgar EXIF/GPS das fotos.</p>
          </div>
          <div class="glass-card top-orange">
            <div class="well-row"><div class="icon-well well-orange">${iconSvg('doc', '#FF8A3D')}</div><span class="obj-idx hl-orange">OE-05</span></div>
            <h4>Passaporte &amp; CEO</h4>
            <p>Emitir laudos PDF SHA-256 (ABNT NBR 5674) e isolar governança fiscal CPC 47 em aplicativo CEO dedicado.</p>
          </div>
        </div>`,
    },

    // SLIDE 06: PÚBLICO-ALVO & MERCADO
    {
      num: 6,
      theme: 'theme-act1',
      act: 'ATO I • CONTEXTO E MERCADO',
      title: 'Público-Alvo & Dimensionamento de Mercado (TAM / SAM / SOM)',
      subtitle: 'Três polos de demanda e oferta lastreados em dados oficiais do IBGE, SEBRAE e ANAMACO',
      footerTag: '72,4M Domicílios • 15,7M MEIs Ativos • Expansão Hiperlocal em Ondas',
      notes: `SLIDE 06: Apresente os 3 segmentos de público-alvo e o dimensionamento realista Top-Down/Bottom-Up (TAM 142,8 Bi -> SAM 38,4 Bi -> SOM 45,6 Mi; Ano 1 Lean com 1.445 OS).`,
      html: `
        <div class="grid-2-market">
          <div class="col-stack">
            <div class="glass-card top-orange">
              <div class="well-row"><div class="icon-well well-orange">${iconSvg('users', '#FF8A3D')}</div><span class="badge badge-orange">1. DEMANDA B2C — CONTRATANTES</span></div>
              <p class="card-p">Proprietários e locatários urbanos (25–55 anos), síndicos e famílias com alta bancarização Pix que buscam reparos de urgência (&lt;60s) ou preventivos com garantia real.</p>
            </div>
            <div class="glass-card top-blue">
              <div class="well-row"><div class="icon-well well-blue">${iconSvg('zap', '#7DD3FC')}</div><span class="badge badge-blue">2. OFERTA B2C — ESPECIALISTAS (33 CATEGORIAS)</span></div>
              <p class="card-p">Eletricistas NR-10, encanadores, técnicos HVAC, chaveiros, serralheiros e montadores MEI/autônomos (15,7M MEIs no Brasil) saturados da compra de moedas.</p>
            </div>
            <div class="glass-card top-emerald">
              <div class="well-row"><div class="icon-well well-emerald">${iconSvg('building', '#34D399')}</div><span class="badge badge-emerald">3. INSTITUCIONAL B2B — EXPANSÃO</span></div>
              <p class="card-p">Imobiliárias (laudos de vistoria sob Lei nº 8.245/91), administradoras de condomínios (portaria biométrica) e seguradoras residenciais.</p>
            </div>
          </div>
          <div class="glass-card">
            <div class="card-head">Dimensionamento Econométrico Top-Down &amp; Bottom-Up</div>
            ${svgTamSamSom()}
          </div>
        </div>`,
    },

    // SLIDE 07: MISSÃO, VISÃO E VALORES
    {
      num: 7,
      theme: 'theme-act1',
      act: 'ATO I • CONTEXTO E MERCADO',
      title: 'Missão, Visão, Valores & Alinhamento ODS (ONU)',
      subtitle: 'Norteadores estratégicos traduzidos diretamente em invariantes de software e modelo financeiro',
      footerTag: 'Governança Institucional • Agenda 2030 ONU (ODS 8, 9, 11 e 16)',
      notes: `SLIDE 07: Mostre como Missão, Visão e Valores governam o código — cada valor vira uma regra concreta no sistema (Justiça = 0% peças; Zero-Trust = Liveness/PIN; Solvência = BIGINT).`,
      html: `
        <div class="grid-2 gap-18">
          <div class="glass-card top-orange">
            <div class="badge badge-orange">MISSÃO INSTITUCIONAL</div>
            <h3 class="quote-h">“Proteger o patrimônio das famílias e dignificar o trabalhador autônomo.”</h3>
            <p class="card-p big-p">Democratizar e blindar a contratação de serviços residenciais no Brasil por meio de custódia financeira, biometria ativa e certificação técnica <strong>ABNT NBR 5674</strong>, com relações econômicas justas — sem venda de leads nem taxa sobre insumos.</p>
          </div>
          <div class="glass-card top-blue">
            <div class="badge badge-blue">VISÃO DE FUTURO</div>
            <h3 class="quote-h">“Infraestrutura padrão de manutenção residencial na América Latina.”</h3>
            <p class="card-p big-p">Consolidar-se como o padrão tecnológico e financeiro do setor, reconhecido pela erradicação do modelo predatório de moedas, pela solvência da Garantia em 3 Camadas e pela validade do Passaporte do Imóvel em imobiliárias e seguradoras.</p>
          </div>
        </div>
        <div class="grid-4 mt-18">
          <div class="glass-card top-emerald">
            <div class="well-row"><span class="val-tag hl-emerald">VALOR 01</span><span class="ods-chip">ODS 8</span></div>
            <h4>Justiça Econômica</h4>
            <p class="card-p">Orçamento grátis, 0% em peças e pagamento garantido em custódia.</p>
          </div>
          <div class="glass-card top-blue">
            <div class="well-row"><span class="val-tag hl-blue">VALOR 02</span><span class="ods-chip">ODS 16</span></div>
            <h4>Segurança Zero-Trust</h4>
            <p class="card-p">KYC 3D bilateral, Geo-Lock HMAC e proteção anti-coação no lar.</p>
          </div>
          <div class="glass-card top-amber">
            <div class="well-row"><span class="val-tag hl-amber">VALOR 03</span><span class="ods-chip">ODS 9</span></div>
            <h4>Solvência Contábil</h4>
            <p class="card-p">Livros-razão <em>append-only</em> em centavos BIGINT e reserva 1,5%.</p>
          </div>
          <div class="glass-card top-purple">
            <div class="well-row"><span class="val-tag hl-purple">VALOR 04</span><span class="ods-chip">ODS 11</span></div>
            <h4>Memória &amp; Fluidez</h4>
            <p class="card-p">Prontuário ABNT NBR 5674 + UX 120 FPS acessível por ditado de voz.</p>
          </div>
        </div>`,
    },

    // SLIDE 08: PROPOSTA DE VALOR
    {
      num: 8,
      theme: 'theme-act2',
      act: 'ATO II • PROPOSTA DE VALOR & PLANO DE NEGÓCIOS',
      title: 'Proposta de Valor Bilateral (UVP) & Diferenciação',
      subtitle: 'Equilíbrio de incentivos onde permanecer no app gera utilidade estritamente maior que o bypass',
      footerTag: 'Compatibilidade de Incentivos: U(In-App) > U(Bypass)',
      notes: `SLIDE 08: Destaque o ganho líquido bilateral: segurança máxima ao morador e proteção total de margem para o técnico. A tabela comparativa prova a superioridade contra apps de moedas e WhatsApp.`,
      html: `
        <div class="grid-2 gap-18">
          <div class="glass-card top-orange">
            <div class="badge badge-orange">PARA O CLIENTE RESIDENCIAL (MORADOR)</div>
            <ul class="clean-list">
              <li><strong>Segurança Auditada na Porta:</strong> Técnico com KYC biométrico 3D, documento validado e histórico RTS visível.</li>
              <li><strong>Triagem por Voz em &lt; 60s:</strong> Ditado estruturado, guia de contenção imediata e endereço protegido até 00:00 SP.</li>
              <li><strong>Risco Zero pós-Serviço:</strong> Pagamento só libera com <strong>PIN de 4 dígitos</strong> (ou 24h) + Garantia 90d com retrabalho gratuito.</li>
              <li><strong>Valorização Patrimonial:</strong> Passaporte Oficial do Imóvel em PDF SHA-256 (ABNT NBR 5674).</li>
            </ul>
          </div>
          <div class="glass-card top-blue">
            <div class="badge badge-blue">PARA O PROFISSIONAL TÉCNICO (33 CATEGORIAS)</div>
            <ul class="clean-list">
              <li><strong>Zero Compra de Moedas:</strong> Receber chamados, visitar escopo e enviar orçamentos é <strong>100% gratuito</strong>.</li>
              <li><strong>0,0% de Taxa sobre Peças:</strong> Reembolso integral (100%) de materiais com NF-e ou recibo fiscal, preservando a margem.</li>
              <li><strong>Recebimento Garantido (Escrow):</strong> Serviço só inicia com 100% do valor custodiado em conta — zero calote.</li>
              <li><strong>Mérito que vira Liquidez:</strong> Score RTS ≥ 85 libera saque PIX D+0/D+2 e prioridade na cascata de chamados.</li>
            </ul>
          </div>
        </div>
        <table class="glass-table mt-14">
          <thead>
            <tr>
              <th>Critério Estratégico</th>
              <th class="hl-emerald">Desperrengue (v2.36)</th>
              <th>Apps de Moedas (Legado)</th>
              <th>WhatsApp / Boca a Boca</th>
            </tr>
          </thead>
          <tbody>
            <tr><td><strong>Custo para Enviar Orçamento</strong></td><td class="hl-emerald">${iconSvg('check', '#34D399', 14)} <strong>R$ 0,00 (Grátis)</strong></td><td class="hl-crimson">${iconSvg('x', '#F87171', 14)} Pago por lead sem garantia</td><td>Grátis (sem demanda ativa)</td></tr>
            <tr><td><strong>Taxa sobre Materiais / Peças</strong></td><td class="hl-emerald">${iconSvg('check', '#34D399', 14)} <strong>0,0% (Isento c/ NF)</strong></td><td class="hl-crimson">${iconSvg('x', '#F87171', 14)} 20%–30% s/ valor total</td><td>0% (sem custódia)</td></tr>
            <tr><td><strong>Garantia Real &amp; Biometria 3D</strong></td><td class="hl-emerald">${iconSvg('check', '#34D399', 14)} <strong>90d (3 Camadas) + KYC</strong></td><td class="hl-crimson">${iconSvg('x', '#F87171', 14)} Inexistente após o contato</td><td class="hl-crimson">${iconSvg('x', '#F87171', 14)} Nenhuma proteção jurídica</td></tr>
          </tbody>
        </table>`,
    },

    // SLIDE 09: LEAN CANVAS
    {
      num: 9,
      theme: 'theme-act2',
      act: 'ATO II • PROPOSTA DE VALOR & PLANO DE NEGÓCIOS',
      title: 'Plano de Negócios: Lean Canvas (Ash Maurya — 9 Blocos)',
      subtitle: 'Modelo estratégico integrado conectando dor empírica, vantagem injusta on-device e economia unitária',
      footerTag: 'Lean Canvas • Running Lean • Rastreabilidade direta ao código',
      notes: `SLIDE 09: Percorra o Lean Canvas em 30 segundos destacando o Bloco 9 (Vantagem Injusta): KYC on-device a R$ 0,00 e Pool autossustentável de 1,5%.`,
      html: `
        <div class="lc-grid">
          <div class="glass-card top-crimson lc-box">
            <div class="lc-hdr hl-crimson">1. PROBLEMA</div>
            <p>• Venda de moedas sem garantia de fechamento.<br/>• Risco físico sem KYC 3D.<br/>• Taxa linear (20–30%) s/ peças força <em>bypass</em>.<br/>• Zero garantia em vícios ocultos e zero laudo ABNT.</p>
          </div>
          <div class="lc-col">
            <div class="glass-card top-blue lc-box">
              <div class="lc-hdr hl-blue">4. SOLUÇÃO</div>
              <p>• Despacho O(log N+K) &lt;60s.<br/>• KYC Liveness 3D + ID-1.<br/>• Smart Escrow + PIN 4 díg.<br/>• Passaporte ABNT SHA-256.</p>
            </div>
            <div class="glass-card top-purple lc-box">
              <div class="lc-hdr hl-purple">8. MÉTRICAS-CHAVE</div>
              <p>• GMV (MO vs Peças) &amp; ICA ≥ 1,5×.<br/>• SLA SOS &lt;60s | Cam.1 ≥ 75%.<br/>• <strong>LTV/CAC 9,65×</strong> | Payback 1,2 OS.</p>
            </div>
          </div>
          <div class="glass-card top-emerald lc-box">
            <div class="lc-hdr hl-emerald">3. PROPOSTA ÚNICA DE VALOR</div>
            <p><strong>Cliente:</strong> Especialista auditado 3D em &lt;60s, pago via PIN com Garantia de 3 Camadas e Passaporte ABNT.<br/><br/><strong>Técnico:</strong> Orçamento R$ 0, taxa 0% em peças e PIX garantido em custódia.</p>
          </div>
          <div class="lc-col">
            <div class="glass-card top-amber lc-box">
              <div class="lc-hdr hl-amber">9. VANTAGEM INJUSTA</div>
              <p>• KYC/OCR a <strong>R$ 0,00</strong> (Edge).<br/>• Fundo 1,5% autossustentável.<br/>• 14 travas + dHash O(1).<br/>• Lock-in histórico do imóvel.</p>
            </div>
            <div class="glass-card top-blue lc-box">
              <div class="lc-hdr hl-blue">5. CANAIS</div>
              <p>• Loop viral do Passaporte PDF.<br/>• Condomínios e Imobiliárias.<br/>• Play/App Store, PWA &amp; Ads CEP.</p>
            </div>
          </div>
          <div class="glass-card top-orange lc-box">
            <div class="lc-hdr hl-orange">2. SEGMENTOS</div>
            <p>• <strong>B2C Demanda:</strong> Moradores e síndicos urbanos.<br/>• <strong>B2C Oferta:</strong> Técnicos MEI (33 categorias).<br/>• <strong>B2B:</strong> Imobiliárias (Lei 8.245/91) e Seguradoras.</p>
          </div>
        </div>
        <div class="lc-bottom mt-10">
          <div class="glass-card top-amber lc-box">
            <div class="lc-hdr hl-amber">7. ESTRUTURA DE CUSTOS (UNIT ECONOMICS)</div>
            <p><strong>KYC/Biometria: R$ 0,00/usuário</strong> (economiza R$ 2,50–6,80 vs bureaus) • Supabase + Resend (R$ 140/mês) • Gateway PIX (1,5% GMV) • Simples Anexo III (6%) s/ comissão • CAC: R$ 42,00 • <strong>Break-Even: Mês 3 (40 OS)</strong>.</p>
          </div>
          <div class="glass-card top-emerald lc-box">
            <div class="lc-hdr hl-emerald">6. FONTES DE RECEITA (SMART SPLIT)</div>
            <p><strong>1) Take Rate 12%–15% só s/ Mão de Obra</strong> (0% peças; 13,5% líq. + 1,5% Fundo) • <strong>2) Prêmio SOS &lt;60s</strong> • <strong>3) SaaS B2B</strong> (Imobiliárias/Seguradoras via Passaporte ABNT) + <strong>Float</strong> 100% CDI sobre custódia D+5/D+7.</p>
          </div>
        </div>`,
    },

    // SLIDE 10: UNIT ECONOMICS, FLUXO 12M & BSC
    {
      num: 10,
      theme: 'theme-act2',
      act: 'ATO II • PROPOSTA DE VALOR & PLANO DE NEGÓCIOS',
      title: 'Plano de Negócios: Unit Economics, Fluxo Ano 1 & BSC',
      subtitle: 'Projeção conservadora (Seed R$ 2.500, ticket R$ 180) vs. Base Madura + Governança BSC',
      footerTag: 'fluxo_de_caixa_12m.csv • Balanced Scorecard (Kaplan & Norton)',
      notes: `SLIDE 10: Mostre a solidez financeira: Break-Even no Mês 3 (40 OS), Payback do aporte no Mês 6, caixa final M12 de R$ 5.605,54 (ROI +124,2%) e LTV/CAC 9,65x na base madura.`,
      html: `
        <div class="kpi-strip kpi-4 mb-12">
          <div class="glass-card top-emerald"><div class="kpi-val hl-emerald">9,65×</div><div class="kpi-lbl">LTV / CAC (Base Madura)</div><div class="kpi-sub">LTV R$ 405,40 • CAC R$ 42 • Payback 1,2 OS</div></div>
          <div class="glass-card top-orange"><div class="kpi-val hl-orange">Mês 3</div><div class="kpi-lbl">Break-Even Operacional</div><div class="kpi-sub">40 OS/mês • Saldo Mês 3: +R$ 104,16</div></div>
          <div class="glass-card top-blue"><div class="kpi-val hl-blue">+124,2%</div><div class="kpi-lbl">ROI Ano 1 (Conservador)</div><div class="kpi-sub">Seed R$ 2.500 → Caixa M12 R$ 5.605,54</div></div>
          <div class="glass-card top-amber"><div class="kpi-val hl-amber">78,6%</div><div class="kpi-lbl">Margem Pós-Impostos</div><div class="kpi-sub">1.445 OS Ano 1 • GMV R$ 260.100,00</div></div>
        </div>
        <div class="grid-2-chart">
          <div class="glass-card">
            <div class="card-head">Fluxo de Caixa M1–M12 (Cenário Conservador de Entrada)</div>
            ${svgCashFlowChart()}
          </div>
          <div class="glass-card top-blue">
            <div class="card-head hl-blue">Balanced Scorecard (BSC — 4 Perspectivas)</div>
            <div class="bsc-list">
              <div class="bsc-item"><strong class="hl-emerald">1. Financeira:</strong> Cobertura Pool ICA ≥ 1,50×; Perda líquida ≤ 0,25%; Margem líq. 13,5% MO.</div>
              <div class="bsc-item"><strong class="hl-orange">2. Clientes:</strong> SLA SOS &lt;60s; Resolução Camada 1 ≥ 75%; Liquidação PIN ≥ 80%.</div>
              <div class="bsc-item"><strong class="hl-blue">3. Processos:</strong> Busca BBox &lt;12ms; Bloqueio foto falsa 100%; 0 Deadlocks / 0 Conluio.</div>
              <div class="bsc-item"><strong class="hl-purple">4. Aprendizado:</strong> KYC Edge R$ 0,00; Frame UI ≤ 8,33ms (120Hz); 826+ testes CI/CD.</div>
            </div>
          </div>
        </div>`,
    },

    // SLIDE 11: MODELO DE PRECIFICAÇÃO
    {
      num: 11,
      theme: 'theme-act3',
      act: 'ATO III • PRECIFICAÇÃO, CENÁRIOS & TRIBUTAÇÃO',
      title: 'Modelo de Precificação: Anti-Bypass Smart Split & 3 Motores',
      subtitle: 'Zero pedágio por orçamento, 0% sobre materiais fiscais e 12%–15% exclusivamente sobre mão de obra',
      footerTag: 'Invariante: Σ Partes = GMV_Total (BIGINT centavos) • Break-Even Pool: 67 OS',
      notes: `SLIDE 11: Explique a barra do Smart Split na OS de R$ 500: o prestador recebe R$ 455 (91%), contra R$ 400 nos apps legados. E o Carve-Out de 1,5% atinge equilíbrio exato em 67 serviços por sinistro.`,
      html: `
        <div class="glass-card mb-16">
          ${svgSmartSplitBar()}
        </div>
        <div class="grid-3 gap-16">
          <div class="glass-card top-emerald">
            <div class="badge badge-emerald">MOTOR 1 • TRANSACIONAL B2C</div>
            <h4>Take Rate Assimétrico + SOS</h4>
            <p class="card-p"><strong>12% a 15% sobre Mão de Obra</strong> (padrão: <strong>13,5%</strong> Receita App + <strong>1,5%</strong> Fundo Garantia). <strong>0,0% sobre peças</strong> c/ NF-e 44d (teto recibo MEI R$ 150) + Prêmio conveniência SOS (&lt;60s).</p>
          </div>
          <div class="glass-card top-blue">
            <div class="badge badge-blue">MOTOR 2 • SAAS B2B PATRIMONIAL</div>
            <h4>Passaporte ABNT NBR 5674</h4>
            <p class="card-p">Licenciamento recorrente para <strong>imobiliárias</strong> (vistorias de locação Lei 8.245/91) e convênios com <strong>seguradoras</strong> para auditoria de Score de Vistoria (0–100) e redução de sinistros.</p>
          </div>
          <div class="glass-card top-amber">
            <div class="badge badge-amber">MOTOR 3 • EMBEDDED FINANCE</div>
            <h4>Float em Custódia &amp; Equilíbrio Pool</h4>
            <p class="card-p">Rendimento de <strong>100% CDI</strong> sobre o float em Escrow (24h) e Reserva D+2/D+5/D+7 + antecipação opcional. <strong>Equilíbrio do Fundo:</strong> 1 / 0,015 = <strong>67 OS</strong> por sinistro integral.</p>
          </div>
        </div>`,
    },

    // SLIDE 12: CENÁRIO LEAN
    {
      num: 12,
      theme: 'theme-act3',
      act: 'ATO III • PRECIFICAÇÃO, CENÁRIOS & TRIBUTAÇÃO',
      title: 'Cenário Lean: MVP, Validação & Operação Enxuta',
      subtitle: 'Estratégia de entrada sem queima de caixa: custo fixo R$ 0,00 pré-CNPJ e break-even no Mês 3',
      footerTag: 'Bootstrapping • SANDBOX_PRE_CNPJ → Produção SLU • Poços de Caldas / MG',
      notes: `SLIDE 12: Destaque a disciplina Lean com os 4 integrantes atuando em Sweat Equity + IA, custo fixo R$ 0 no pré-CNPJ, OPEX inicial R$ 400–800/mês e Break-Even já no Mês 3.`,
      html: `
        <div class="grid-2 gap-18">
          <div class="glass-card top-emerald">
            <div class="badge badge-emerald">ESTRUTURA DE CUSTOS &amp; EQUIPE LEAN</div>
            <ul class="clean-list">
              <li><strong>Equipe (Sweat Equity):</strong> 4 fundadores (<strong>Alex, Gabriel Araújo, Wagner Oliveira e Washington Freitas</strong>) + IA, sem pró-labore inicial.</li>
              <li><strong>Fase Pré-CNPJ (Atual):</strong> Operação <code>SANDBOX_PRE_CNPJ</code> a custo fixo <strong>R$ 0,00</strong> até cumprir os 4 sinais verdes no app CEO.</li>
              <li><strong>OPEX Inicial (M1–M6):</strong> <strong>R$ 400 a R$ 800/mês</strong> (Supabase + Resend R$ 140 • Contabilidade R$ 160 • Ads R$ 300–500; lojas R$ 690 no M1).</li>
              <li><strong>KYC Edge Tier-0:</strong> 100% <em>on-device</em> (<strong>R$ 0,00</strong>/usuário, poupando R$ 2,50–6,80 por cadastro vs bureaus).</li>
              <li><strong>Pagamentos sem Mensalidade:</strong> Asaas / Banco Inter PJ API (taxa variável ~1,5% GMV apenas quando transaciona).</li>
            </ul>
          </div>
          <div class="glass-card top-orange">
            <div class="badge badge-orange">EXPERIMENTOS LEAN &amp; RAMPA ANO 1</div>
            <div class="step-cards">
              <div class="step-row"><span class="step-pill">1</span><div><strong>Customer Discovery (N=46):</strong> Validação estatística das 2 pontas antes de investir em mídia paga.</div></div>
              <div class="step-row"><span class="step-pill">2</span><div><strong>Smoke Test + Concierge / Mágico de Oz:</strong> Captação local em condomínios de Poços de Caldas/MG com verificação assistida.</div></div>
              <div class="step-row"><span class="step-pill">3</span><div><strong>Protótipo Real em Produção (v2.36.0):</strong> App Flutter + PostgreSQL + kyc_engine 100% funcionais testados em campo.</div></div>
              <div class="step-row"><span class="step-pill">4</span><div><strong>Rampa Conservadora:</strong> Aporte Seed <strong>R$ 2.500</strong> → Break-Even <strong>Mês 3 (40 OS)</strong> → Payback <strong>Mês 6</strong> → Caixa M12 <strong>R$ 5.605,54</strong>.</div></div>
            </div>
          </div>
        </div>`,
    },

    // SLIDE 13: CENÁRIO IDEAL
    {
      num: 13,
      theme: 'theme-act3',
      act: 'ATO III • PRECIFICAÇÃO, CENÁRIOS & TRIBUTAÇÃO',
      title: 'Cenário Ideal: Escala Nacional & Comparativo Lean × Ideal',
      subtitle: 'Transição estruturada rumo a 25 clusters urbanos e SOM de R$ 45,6 Milhões/ano em GMV',
      footerTag: 'Escala B2C + B2B • KYC Híbrido 3 Níveis • Open Finance & mTLS',
      notes: `SLIDE 13: Compare o Cenário Lean (Ano 1 enxuto) com o Cenário Ideal em escala nacional (Squad dedicada, nuvem Enterprise, KYC 3 níveis Argon+SERPRO e Open Finance).`,
      html: `
        <div class="grid-3 gap-14 mb-14">
          <div class="glass-card top-blue">
            <div class="badge badge-blue">SQUAD MULTIDISCIPLINAR</div>
            <p class="card-p">Engenharia Mobile/Backend/IA, Sucesso do Cliente &amp; Mediação, Segurança/KYC e Growth B2C/B2B.</p>
          </div>
          <div class="glass-card top-emerald">
            <div class="badge badge-emerald">STACK ENTERPRISE &amp; GOV</div>
            <p class="card-p">Supabase Enterprise / AWS multi-região + Pipeline 3 Níveis (Edge → Gemini Argon → SERPRO mTLS + VIO ICP-Brasil).</p>
          </div>
          <div class="glass-card top-amber">
            <div class="badge badge-amber">EXPANSÃO &amp; META SOM</div>
            <p class="card-p">Licenciamento SaaS B2B (imobiliárias/seguradoras) + Open Finance PIX Automático → <strong>25 clusters / R$ 45,6 Mi GMV</strong>.</p>
          </div>
        </div>
        <table class="glass-table">
          <thead>
            <tr>
              <th>Dimensão Operacional</th>
              <th class="hl-emerald">Cenário Lean (Validação / Ano 1)</th>
              <th class="hl-blue">Cenário Ideal (Tração &amp; Escala Nacional)</th>
            </tr>
          </thead>
          <tbody>
            <tr><td><strong>Equipe &amp; Governança</strong></td><td>4 Fundadores (Sweat Equity + IA), sem pró-labore inicial</td><td>Squad completa (Mobile, Backend, CS/Mediação, Fraude, Growth)</td></tr>
            <tr><td><strong>Infraestrutura &amp; Nuvem</strong></td><td>Supabase Pro + Resend (R$ 140/mês) • Pré-CNPJ R$ 0</td><td>Supabase Enterprise / AWS alta disponibilidade + Observabilidade 24/7</td></tr>
            <tr><td><strong>KYC &amp; Antifraude</strong></td><td>100% On-Device Tier-0 (R$ 0,00/usuário) + travas SQL</td><td>Funil 3 Níveis: Edge → Gemini Argon → SERPRO mTLS &amp; VIO ICP-Brasil</td></tr>
            <tr><td><strong>Pagamentos &amp; Split</strong></td><td>Sandbox → Asaas / Banco Inter PJ API (sem mensalidade)</td><td>Split bancário em tempo real + Open Finance / PIX Automático Bacen</td></tr>
            <tr><td><strong>Custo Fixo Mensal (OPEX)</strong></td><td class="hl-emerald"><strong>R$ 400 a R$ 800/mês</strong> (M7–M12 até R$ 3.950/mês)</td><td class="hl-blue"><strong>R$ 50.000 a R$ 150.000+/mês</strong> (custeado pelo volume)</td></tr>
            <tr><td><strong>Escala Alvo</strong></td><td>Poços de Caldas/MG • 1.445 OS/ano (GMV R$ 260,1k)</td><td>25 clusters urbanos • 142.500 OS/ano (GMV R$ 45,6 Mi)</td></tr>
          </tbody>
        </table>`,
    },

    // SLIDE 14: ENQUADRAMENTO TRIBUTÁRIO
    {
      num: 14,
      theme: 'theme-act3',
      act: 'ATO III • PRECIFICAÇÃO, CENÁRIOS & TRIBUTAÇÃO',
      title: 'Enquadramento Tributário: SLU Anexo III & CPC 47',
      subtitle: 'Blindagem jurídica e contábil que evita bitributação sobre o GMV e reduz a base tributável em 91%',
      footerTag: 'LC 123/2006 (Anexo III) • LC 116/2003 (10.05) • CPC 47 / IFRS 15 • Art. 653 CC',
      notes: `SLIDE 14: Mostre a tabela de simulação fiscal: tributar o GMV daria prejuízo de -R$ 16,15 por serviço. Com SLU (206-2), Simples Anexo III (6%) e CPC 47 (Agente vs Principal), a base cai 91% e gera 78,6% de margem líquida.`,
      html: `
        <div class="grid-2 gap-16 mb-14">
          <div class="glass-card top-amber">
            <div class="badge badge-amber">ESTRUTURA SOCIETÁRIA &amp; FISCAL</div>
            <ul class="clean-list compact">
              <li><strong>Natureza Jurídica:</strong> <strong>SLU (206-2)</strong> — Sociedade Limitada Unipessoal (ME), capital R$ 2.000, proteção patrimonial (Art. 49-A CC; vedado MEI/EI).</li>
              <li><strong>CNAEs Estratégicos:</strong> Principal <code>6319-4/00</code> (Portais na Internet) + <code>8211-3/00</code> (Apoio Adm.). <em>Proibidos</em> CNAEs de obras ou banco.</li>
              <li><strong>Simples Anexo III (6,00%):</strong> 1ª faixa até R$ 180k/ano de comissões (= até <strong>R$ 1,33 Mi GMV</strong>), blindado pelo <strong>Fator R ≥ 28%</strong>.</li>
              <li><strong>ISSQN (LC 116/03, 10.05):</strong> Intermediação com NFS-e municipal (Poços de Caldas/MG) emitida estritamente sobre a comissão.</li>
            </ul>
          </div>
          <div class="glass-card top-emerald">
            <div class="badge badge-emerald">SEGREGAÇÃO CPC 47 / IFRS 15 (AGENTE VS. PRINCIPAL)</div>
            <ul class="clean-list compact">
              <li><strong>85% Mão de Obra do Técnico:</strong> Passivo de repasse por mandato (Art. 653 CC) → <strong>0% DAS na plataforma</strong>.</li>
              <li><strong>100% Peças com NF-e 44d:</strong> Reembolso de insumos por conta e ordem → <strong>0% DAS</strong> (evita bitributar ICMS).</li>
              <li><strong>1,5% Fundo Garantidor (90d):</strong> Provisão fiduciária de garantia legal (CDC art. 26) → <strong>segregada</strong>.</li>
              <li><strong>13,5% Comissão Desperrengue:</strong> <strong>Única Receita Bruta Tributável</strong>; lucros líquidos distribuídos com isenção de IRPF.</li>
            </ul>
          </div>
        </div>
        <table class="glass-table">
          <thead>
            <tr>
              <th>Simulação Fiscal (Ordem R$ 500 = R$ 300 MO + R$ 200 Peças)</th>
              <th class="hl-crimson">Modelo Ingênuo (Tributa GMV R$ 500)</th>
              <th class="hl-emerald">Smart Split + CPC 47 (Tributa R$ 45)</th>
              <th>Ganho Real</th>
            </tr>
          </thead>
          <tbody>
            <tr><td><strong>Base de Cálculo Tributável da Plataforma</strong></td><td>R$ 500,00 (100% GMV)</td><td class="hl-emerald"><strong>R$ 45,00 (Comissão MO)</strong></td><td class="hl-emerald"><strong>-91,0% na Base</strong></td></tr>
            <tr><td><strong>Imposto DAS Simples Anexo III (ref. 11,33% / 6% init.)</strong></td><td>R$ 56,65 (11,33%)</td><td class="hl-emerald"><strong>R$ 5,10 (ou R$ 2,70 a 6%)</strong></td><td class="hl-emerald"><strong>Economia R$ 51,55/OS</strong></td></tr>
            <tr><td><strong>Resultado Pós-Impostos e Pós-Fundo (1,5%)</strong></td><td class="hl-crimson"><strong>-R$ 16,15 (PREJUÍZO)</strong></td><td class="hl-emerald"><strong>+R$ 35,40 (78,6% margem)</strong></td><td class="hl-emerald"><strong>Viabiliza o negócio</strong></td></tr>
          </tbody>
        </table>`,
    },

    // SLIDE 15: ESPECIFICAÇÃO DO PROJETO
    {
      num: 15,
      theme: 'theme-act4',
      act: 'ATO IV • ESPECIFICAÇÃO DO PROJETO & REQUISITOS',
      title: 'Especificação do Projeto: Escopo Funcional & 32 Regras',
      subtitle: 'Visão sistêmica dos módulos implementados, Dual-Role, Dual-APK CEO e regras normativas',
      footerTag: '42 Migrações SQL • 32 Regras Normativas (RN-CAM / AF / MZ / KYC / GEO)',
      notes: `SLIDE 15: Faça a transição de Negócios para Engenharia. Mostre o escopo funcional completo e o catálogo das 32 Regras de Negócio Normativas codificadas.`,
      html: `
        <div class="grid-3 gap-16 mb-14">
          <div class="glass-card top-orange">
            <div class="well-row"><div class="icon-well well-orange">${iconSvg('radar', '#FF8A3D')}</div><span class="badge badge-orange">NÚCLEO OPERACIONAL</span></div>
            <ul class="clean-list compact">
              <li><strong>Perfil Dual-Role Unificado:</strong> 1 conta (<code>public.profiles</code>) alterna Cliente ↔ Profissional herdando KYC (+30 pts RTS).</li>
              <li><strong>33 Categorias &amp; Voz &lt;60s:</strong> Triagem falada estruturada + guia de contenção imediata.</li>
              <li><strong>Radar O(log N + K):</strong> Podagem axial + mapa full-screen + Cascata 5 degraus (1º, 2º, 3º).</li>
            </ul>
          </div>
          <div class="glass-card top-emerald">
            <div class="well-row"><div class="icon-well well-emerald">${iconSvg('shield', '#34D399')}</div><span class="badge badge-emerald">CUSTÓDIA &amp; GARANTIA 90D</span></div>
            <ul class="clean-list compact">
              <li><strong>Camada 1 (Escrow):</strong> 100% custodiado; libera c/ <strong>PIN 4 dígitos</strong> ou 24h → maturação D+2 / D+5 / D+7.</li>
              <li><strong>Camada 2 (SLA 6h/24h):</strong> 4ª aba <em>Em Mediação</em> com comparador triplo e congelamento D+N.</li>
              <li><strong>Camada 3 (Resgate Cego):</strong> Pool 1,5% + 2º especialista Zero-Vínculo + <em>Clawback First</em>.</li>
            </ul>
          </div>
          <div class="glass-card top-blue">
            <div class="well-row"><div class="icon-well well-blue">${iconSvg('lock', '#7DD3FC')}</div><span class="badge badge-blue">PATRIMÔNIO, GEO &amp; CEO</span></div>
            <ul class="clean-list compact">
              <li><strong>Geo-Privacy Lock:</strong> HMAC-SHA256 (raio 500–800m) até 00:00 SP do dia do serviço.</li>
              <li><strong>Passaporte ABNT NBR 5674:</strong> PDF vetorial SHA-256 + 112 Medalhas de Gamificação.</li>
              <li><strong>Dual-APK Soberano CEO:</strong> Binário separado, cofre monocrático e pacote contábil CPC 47.</li>
            </ul>
          </div>
        </div>
        <div class="glass-card top-purple">
          <div class="card-head hl-purple">Catálogo das 32 Regras de Negócio Normativas Auditadas</div>
          <div class="rn-grid">
            <div><span class="rn-code hl-emerald">RN-CAM-01..03</span> Custódia 3 Camadas, Carve-Out 1,5% &amp; Clawback</div>
            <div><span class="rn-code hl-crimson">RN-AF-01..14</span> Bloqueio 6 vetores fraude (dHash &lt;5, Grafo, -15% conluio)</div>
            <div><span class="rn-code hl-amber">RN-MZ-01..05</span> Cold-Start: D+7 Trainee, Score RTS O(1), Cooldown 24h</div>
            <div><span class="rn-code hl-blue">RN-KYC-01..06</span> Mod-11 CPF, Liveness Oval, Scanner ID-1, Match 128-D</div>
            <div><span class="rn-code hl-purple">RN-GEO-01..04</span> 4 fases temporais (America/Sao_Paulo) &amp; Strip EXIF</div>
          </div>
        </div>`,
    },

    // SLIDE 16: PERSONAS
    {
      num: 16,
      theme: 'theme-act4',
      act: 'ATO IV • ESPECIFICAÇÃO DO PROJETO & REQUISITOS',
      title: 'Personas do Ecossistema Desperrengue',
      subtitle: 'Modelagem comportamental baseada nos estratos da pesquisa empírica (N = 46)',
      footerTag: 'Design Centrado no Usuário • P-01 Cliente • P-02 Profissional • P-03 Governança/CEO',
      notes: `SLIDE 16: Apresente as 3 personas conectando os achados de campo às soluções do software.`,
      html: `
        <div class="grid-3 gap-18">
          <div class="glass-card top-orange">
            <div class="persona-hdr">
              <div class="avatar-badge" style="background:rgba(255,107,0,0.18);color:#FF8A3D;border:1px solid rgba(255,107,0,0.45)">P-01</div>
              <div>
                <div class="badge badge-orange">CLIENTE / MORADORA</div>
                <h3>Mariana, 34 anos</h3>
              </div>
            </div>
            <p class="persona-sub">Analista sênior, trabalho híbrido, mora em apartamento urbano (proprietária ou locatária).</p>
            <div class="persona-sec">
              <strong class="hl-crimson">Dores Críticas:</strong>
              <ul>
                <li>Medo de abrir a porta a desconhecidos sem verificação real.</li>
                <li>Desamparo se o defeito voltar após o pagamento via Pix.</li>
                <li>Falta de laudos técnicos para vistoria imobiliária (Lei 8.245/91).</li>
              </ul>
            </div>
            <div class="persona-sec">
              <strong class="hl-emerald">Ganhos no App:</strong>
              <p>Abertura por voz &lt;60s, endereço protegido, pagamento via PIN 4 dígitos e Passaporte ABNT.</p>
            </div>
          </div>

          <div class="glass-card top-blue">
            <div class="persona-hdr">
              <div class="avatar-badge" style="background:rgba(56,189,248,0.18);color:#7DD3FC;border:1px solid rgba(56,189,248,0.45)">P-02</div>
              <div>
                <div class="badge badge-blue">PROFISSIONAL TÉCNICO</div>
                <h3>Carlos Eduardo, 38 anos</h3>
              </div>
            </div>
            <p class="persona-sub">Eletricista NR-10 e técnico HVAC, 12 anos de experiência, MEI regularizado.</p>
            <div class="persona-sec">
              <strong class="hl-crimson">Dores Críticas:</strong>
              <ul>
                <li>Comprar "moedas" sem saber se o cliente responderá.</li>
                <li>Pagar 20%–30% de taxa sobre peças que apenas repassa.</li>
                <li>Deslocar sem garantia de que o cliente tem saldo para pagar.</li>
              </ul>
            </div>
            <div class="persona-sec">
              <strong class="hl-emerald">Ganhos no App:</strong>
              <p>Orçamento R$ 0, 0% taxa em peças com NF-e, Escrow 100% garantido e PIX D+0 por mérito RTS.</p>
            </div>
          </div>

          <div class="glass-card top-amber">
            <div class="persona-hdr">
              <div class="avatar-badge" style="background:rgba(245,158,11,0.18);color:#FBBF24;border:1px solid rgba(245,158,11,0.45)">P-03</div>
              <div>
                <div class="badge badge-amber">GOVERNANÇA &amp; CEO</div>
                <h3>Motor Autônomo + CEO</h3>
              </div>
            </div>
            <p class="persona-sub">Subsistema de auditoria zero-trust + Cockpit Soberano do sócio único em app isolado.</p>
            <div class="persona-sec">
              <strong class="hl-crimson">Desafios Críticos:</strong>
              <ul>
                <li>Escalar KYC sem custo de R$ 2,50–6,80/cadastro por bureau.</li>
                <li>Neutralizar conluio triplo, foto reciclada e <em>spoofing</em> de GPS.</li>
                <li>Evitar erro contábil CPC 47 entre GMV e receita tributável.</li>
              </ul>
            </div>
            <div class="persona-sec">
              <strong class="hl-emerald">Ganhos no Sistema:</strong>
              <p>KYC Edge R$ 0, dHash O(1), Grafo Zero-Vínculo, SKIP LOCKED e pacote mensal SHA-256.</p>
            </div>
          </div>
        </div>`,
    },

    // SLIDE 17: HISTÓRIAS DO USUÁRIO
    {
      num: 17,
      theme: 'theme-act4',
      act: 'ATO IV • ESPECIFICAÇÃO DO PROJETO & REQUISITOS',
      title: 'Histórias do Usuário (User Stories)',
      subtitle: 'Backlog comportamental rastreável aos critérios Gherkin BDD e regras de negócio',
      footerTag: 'Product Backlog Building (PBB) • Priorização MoSCoW + WSJF',
      notes: `SLIDE 17: Mostre o formato canônico das histórias de usuário (Quem -> Ação -> Valor) com rastreabilidade exata às regras de negócio e testes BDD.`,
      html: `
        <table class="glass-table us-table">
          <thead>
            <tr>
              <th style="width:74px">ID</th>
              <th style="width:142px">Persona</th>
              <th>Eu quero... (Ação Sistêmica)</th>
              <th>Para que... (Valor Entregue)</th>
              <th style="width:154px">Regra / Épico</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td class="hl-emerald"><strong>US-01</strong></td>
              <td><span class="role-pill rp-em">Usuário Unif.</span></td>
              <td>Fazer onboarding c/ CPF Mod-11, Liveness 3D, Scanner ID-1 e alternar Cliente ↔ Profissional</td>
              <td>Contratar ou trabalhar em uma única conta com selo verificado sem refazer KYC</td>
              <td><code>RN-KYC-01..06</code></td>
            </tr>
            <tr>
              <td class="hl-orange"><strong>US-02</strong></td>
              <td><span class="role-pill rp-or">Cliente</span></td>
              <td>Abrir chamado por voz (&lt;60s) com remoção automática de EXIF/GPS e máscara espacial HMAC</td>
              <td>Receber socorro rápido sem expor endereço exato antes do dia agendado (00:00 SP)</td>
              <td><code>RF-06 / RN-GEO</code></td>
            </tr>
            <tr>
              <td class="hl-blue"><strong>US-03</strong></td>
              <td><span class="role-pill rp-bl">Profissional</span></td>
              <td>Enviar orçamentos gratuitos segregando Mão de Obra de Peças fiscais (0% de comissão)</td>
              <td>Não perder dinheiro com moedas nem ter margem confiscada sobre materiais</td>
              <td><code>RF-13 / RF-17</code></td>
            </tr>
            <tr>
              <td class="hl-blue"><strong>US-04</strong></td>
              <td><span class="role-pill rp-bl">Profissional</span></td>
              <td>Registrar fotos Antes/Depois via câmera traseira com validação instantânea de GPS e dHash</td>
              <td>Provar execução real no local e acelerar a liberação do pagamento</td>
              <td><code>RN-AF-03 / 04</code></td>
            </tr>
            <tr>
              <td class="hl-orange"><strong>US-05</strong></td>
              <td><span class="role-pill rp-or">Cliente</span></td>
              <td>Aprovar via PIN de 4 dígitos (ou acionar 4ª aba Mediação em 24h / 90 dias de garantia)</td>
              <td>Liberar custódia com segurança ou obter reparo prioritário/2º especialista grátis</td>
              <td><code>RN-CAM-01..03</code></td>
            </tr>
            <tr>
              <td class="hl-emerald"><strong>US-06</strong></td>
              <td><span class="role-pill rp-em">Cliente</span></td>
              <td>Exportar Passaporte ABNT NBR 5674 em PDF SHA-256 ou solicitar exclusão granular LGPD</td>
              <td>Comprovar histórico técnico do imóvel ou exercer controle total de dados pessoais</td>
              <td><code>RF-04 / RF-29</code></td>
            </tr>
            <tr>
              <td class="hl-amber"><strong>US-07</strong></td>
              <td><span class="role-pill rp-am">CEO / Admin</span></td>
              <td>Auditar DRE CPC 47, tesouraria bivalente e alertas antifraude no app isolado CEO</td>
              <td>Gerir o negócio em tempo real sem expor superfície administrativa no APK público</td>
              <td><code>ADR-0023 / RF-35</code></td>
            </tr>
          </tbody>
        </table>`,
    },

    // SLIDE 18: REQUISITOS FUNCIONAIS
    {
      num: 18,
      theme: 'theme-act4',
      act: 'ATO IV • ESPECIFICAÇÃO DO PROJETO & REQUISITOS',
      title: 'Requisitos Funcionais (RF-01 a RF-42)',
      subtitle: 'Especificação formal segundo ISO/IEC/IEEE 29148:2018 organizada nos 8 domínios do ecossistema',
      footerTag: '42 Requisitos Funcionais • 100% Mapeados em Código & Testes',
      notes: `SLIDE 18: Apresente os 8 domínios que organizam todos os 42 Requisitos Funcionais (RF-01 a RF-42) de ponta a ponta.`,
      html: `
        <div class="grid-4-rf">
          <div class="glass-card top-emerald">
            <div class="well-row"><div class="icon-well well-emerald">${iconSvg('users', '#34D399')}</div><span class="rf-code hl-emerald">RF-01 a RF-05</span></div>
            <h4>Identidade &amp; LGPD</h4>
            <p>Auth PKCE + OTP; Perfil Dual-Mode c/ herança KYC; Exclusão seletiva (Cliente, Pro ou total) com dossiê PDF prévio.</p>
          </div>
          <div class="glass-card top-orange">
            <div class="well-row"><div class="icon-well well-orange">${iconSvg('zap', '#FF8A3D')}</div><span class="rf-code hl-orange">RF-06 a RF-11</span></div>
            <h4>Jornada Cliente</h4>
            <p>Abertura por Voz/SOS (&lt;60s); 33 Categorias Duotone; Strip EXIF/GPS; Comparação de orçamentos; Mapa 100% + rota OSRM.</p>
          </div>
          <div class="glass-card top-blue">
            <div class="well-row"><div class="icon-well well-blue">${iconSvg('radar', '#7DD3FC')}</div><span class="rf-code hl-blue">RF-12 a RF-16</span></div>
            <h4>Jornada Profissional</h4>
            <p>Radar por especialidade + Cascata 5 degraus; Orçamento gratuito; Agenda protegida; Carteira bipartida PIX; Vitrine RTS.</p>
          </div>
          <div class="glass-card top-amber">
            <div class="well-row"><div class="icon-well well-amber">${iconSvg('split', '#FBBF24')}</div><span class="rf-code hl-amber">RF-17 a RF-20</span></div>
            <h4>Smart Split &amp; SEFAZ</h4>
            <p>Segregação Mão de Obra vs. Peças (0%); Leitura Chave NF-e 44d (Mód. 11) anti-replay; Re-checagem 26h; Teto R$ 150 MEI.</p>
          </div>
          <div class="glass-card top-emerald">
            <div class="well-row"><div class="icon-well well-emerald">${iconSvg('lock', '#34D399')}</div><span class="rf-code hl-emerald">RF-21 a RF-24</span></div>
            <h4>Smart Escrow &amp; PIN</h4>
            <p>Retenção 100% antes da execução; Check-in/Out GPS ≤150m; PIN 4 dígitos; Auto-release 24h (<code>SKIP LOCKED</code>); D+2/5/7.</p>
          </div>
          <div class="glass-card top-crimson">
            <div class="well-row"><div class="icon-well well-crimson">${iconSvg('shield', '#F87171')}</div><span class="rf-code hl-crimson">RF-25 a RF-28</span></div>
            <h4>Mediação 3 Camadas</h4>
            <p>4ª aba <em>Em Mediação</em>; Comparador Antes/Depois/Defeito; SLA 6h/24h 1º técnico; Despacho cego 2º especialista + <em>Clawback</em>.</p>
          </div>
          <div class="glass-card top-purple">
            <div class="well-row"><div class="icon-well well-purple">${iconSvg('doc', '#C4B5FD')}</div><span class="rf-code hl-purple">RF-29 a RF-38</span></div>
            <h4>Patrimônio, KYC &amp; Geo</h4>
            <p>Passaporte ABNT NBR 5674 PDF SHA-256; Liveness Oval + ISO ID-1; VIO PKCS#7; Silent Duress PIN; Geo-Lock HMAC até 00:00 SP.</p>
          </div>
          <div class="glass-card top-amber">
            <div class="well-row"><div class="icon-well well-amber">${iconSvg('award', '#FBBF24')}</div><span class="rf-code hl-amber">RF-39 a RF-42</span></div>
            <h4>Gamificação, OTA &amp; CEO</h4>
            <p>112 Medalhas (#CBD5E1 vs vibrantes); Avaliações duplo-cegas 48h; OTA APK segura; Cockpit CEO Dual-APK &amp; Pacote Contábil.</p>
          </div>
        </div>`,
    },

    // SLIDE 19: REQUISITOS NÃO FUNCIONAIS (MONOLITOS DE MÉTRICA)
    {
      num: 19,
      theme: 'theme-act4',
      act: 'ATO IV • ESPECIFICAÇÃO DO PROJETO & REQUISITOS',
      title: 'Requisitos Não Funcionais (RNF-01 a RNF-25 — ISO/IEC 25010)',
      subtitle: 'Atributos quantificados de qualidade, desempenho assintótico, confiabilidade e segurança Zero-Trust',
      footerTag: 'ISO/IEC 25010:2023 • Complexidade O(log N+K) e O(1) • Zero Deadlocks',
      notes: `SLIDE 19: Mostre os 5 monolitos quantificados segundo a ISO/IEC 25010: WCAG AAA, 120 FPS (O(log N+K) / O(1)), 0 Deadlocks + BIGINT, HMAC/AES-256-GCM e Clean Architecture 4 Camadas.`,
      html: `
        <div class="grid-5-rnf">
          <div class="glass-card top-orange">
            <div class="badge badge-orange">USABILIDADE</div>
            <div class="mono-stat hl-orange">WCAG AA/AAA</div>
            <div class="rnf-id">RNF-01 a RNF-05</div>
            <ul>
              <li>Contraste <strong>≥ 4,5:1</strong> (15,6:1 texto AAA).</li>
              <li>Zero <em>overflow</em> de 320px (@1.4×) a 480px.</li>
              <li>Abertura por voz <strong>&lt; 60s</strong>.</li>
              <li>0 jargões técnicos no KYC.</li>
            </ul>
          </div>
          <div class="glass-card top-blue">
            <div class="badge badge-blue">DESEMPENHO</div>
            <div class="mono-stat hl-blue">120 FPS</div>
            <div class="rnf-id">RNF-06 a RNF-10</div>
            <ul>
              <li>Frame ≤ <strong>8,33 ms</strong> + <code>Isolate.run</code>.</li>
              <li>Cache RAM L1 <strong>0 ms</strong> (96 MiB).</li>
              <li>Busca BBox <strong>O(log N + K)</strong> (&lt;12 ms).</li>
              <li>dHash Hamming &amp; Badges <strong>O(1)</strong>.</li>
            </ul>
          </div>
          <div class="glass-card top-emerald">
            <div class="badge badge-emerald">CONFIABILIDADE</div>
            <div class="mono-stat hl-emerald">0 Deadlocks</div>
            <div class="rnf-id">RNF-11 a RNF-15</div>
            <ul>
              <li>DAG locks <code>R1&lt;R2&lt;R3&lt;R4</code>.</li>
              <li>Moeda <strong>BIGINT centavos</strong> (erro float = 0).</li>
              <li>Idempotência <code>UUID v4</code> em PIX.</li>
              <li>Fallback rota curva <em>C∞</em> offline.</li>
            </ul>
          </div>
          <div class="glass-card top-crimson">
            <div class="badge badge-crimson">SEGURANÇA</div>
            <div class="mono-stat hl-crimson">Zero-Trust</div>
            <div class="rnf-id">RNF-16 a RNF-20</div>
            <ul>
              <li><strong>RLS forçado</strong> + <code>SECURITY DEFINER</code>.</li>
              <li>Geo-Lock <strong>HMAC-SHA256</strong> (500–800m).</li>
              <li>100% Strip EXIF + <strong>AES-256-GCM</strong>.</li>
              <li>PKI VIO PKCS#7 + <strong>SERPRO mTLS</strong>.</li>
            </ul>
          </div>
          <div class="glass-card top-purple">
            <div class="badge badge-purple">MANUTENÇÃO</div>
            <div class="mono-stat hl-purple">Clean 4L</div>
            <div class="rnf-id">RNF-21 a RNF-25</div>
            <ul>
              <li>4 camadas estritamente desacopladas.</li>
              <li><strong>0 warnings</strong> no <code>flutter analyze</code>.</li>
              <li>Dual-APK zero footprint no público.</li>
              <li>OTA estrita via Releases HTTPS.</li>
            </ul>
          </div>
        </div>
        <div class="callout-glass mt-16">
          <strong>Eficiência Econômica em Nuvem:</strong> Indexação B-Tree + processamento em <em>Worker Isolates</em> mantêm o custo de servidor em <strong>~R$ 0,034 por Ordem de Serviço</strong>.
        </div>`,
    },

    // SLIDE 20: DIAGRAMA DE CASO DE USO (UML 2.5)
    {
      num: 20,
      theme: 'theme-act4',
      act: 'ATO IV • ESPECIFICAÇÃO DO PROJETO & REQUISITOS',
      title: 'Diagrama de Caso de Uso (UML 2.5)',
      subtitle: 'Atores principais, sistemas externos, fronteira do sistema e relacionamentos <<include>> e <<extend>>',
      footerTag: 'UML 2.5 • Herança de Atores (Dual-Role) • Governança & Custódia',
      notes: `SLIDE 20: Leiam o diagrama da esquerda para a direita: Herança Cliente/Profissional -> Usuário Unificado, fronteira Desperrengue com 12 Casos de Uso, <<include>> / <<extend>> e atores externos à direita.`,
      html: `<div class="diagram-frame">${svgUmlUseCase()}</div>`,
    },

    // SLIDE 21: ARQUITETURA DA APLICAÇÃO
    {
      num: 21,
      theme: 'theme-act5',
      act: 'ATO V • ARQUITETURA DA APLICAÇÃO & CONCLUSÃO',
      title: 'Arquitetura para Montagem da Aplicação (Backend & Frontend)',
      subtitle: 'Clean Architecture em 4 camadas concêntricas, isolamento Dual-APK e backend distribuído zero-trust',
      footerTag: 'ISO/IEC/IEEE 42010 • Clean Architecture • 242 Arquivos Dart • 42 Migrações SQL',
      notes: `SLIDE 21: Expliquem as 4 camadas de cima para baixo: Frontend Flutter 3.47 (Público + APK CEO), Worker Isolates & Speculative Pipeline, Serverless Deno + FastAPI kyc_engine, e PostgreSQL 17 com RLS e ledgers imutáveis.`,
      html: `<div class="diagram-frame">${svgArchitectureLayers()}</div>`,
    },

    // SLIDE 22: APIS, INTEGRAÇÕES E FERRAMENTAS (TECH PILLS BENTO)
    {
      num: 22,
      theme: 'theme-act5',
      act: 'ATO V • ARQUITETURA DA APLICAÇÃO & CONCLUSÃO',
      title: 'APIs, Integrações & Ferramentas Necessárias',
      subtitle: 'Inventário técnico exato utilizado para construir, integrar, testar e publicar o ecossistema',
      footerTag: 'Stack Auditada em pubspec.yaml, kyc_engine/requirements.txt & supabase/functions',
      notes: `SLIDE 22: Detalhem todas as APIs, SDKs, ferramentas de engenharia e esteira de QA/DevOps necessárias para montar e operar a aplicação.`,
      html: `
        <div class="grid-4-tools">
          <div class="glass-card top-orange">
            <div class="well-row"><div class="icon-well well-orange">${iconSvg('zap', '#FF8A3D')}</div><span class="badge badge-orange">1. APIS &amp; INTEGRAÇÕES</span></div>
            <div class="pill-cloud">
              <span class="tech-pill">Asaas IP</span><span class="tech-pill">Efí Bank</span><span class="tech-pill">Banco Inter mTLS</span>
              <span class="tech-pill">SEFAZ NF-e 44d</span><span class="tech-pill">VIO ICP-Brasil</span><span class="tech-pill">SERPRO Datavalid</span>
              <span class="tech-pill">OSRM Cascata</span><span class="tech-pill">OpenStreetMap</span><span class="tech-pill">ViaCEP</span>
              <span class="tech-pill">Gemini Argon</span><span class="tech-pill">Resend DKIM/SPF</span>
            </div>
            <p class="card-p mt-auto">Split PIX, validação fiscal/governamental mTLS 1.3, roteamento geográfico e SMTP transacional.</p>
          </div>

          <div class="glass-card top-blue">
            <div class="well-row"><div class="icon-well well-blue">${iconSvg('cpu', '#7DD3FC')}</div><span class="badge badge-blue">2. SDKs FRONT &amp; BACKEND</span></div>
            <div class="pill-cloud">
              <span class="tech-pill">Flutter 3.47</span><span class="tech-pill">Dart 3.13</span><span class="tech-pill">Riverpod 3.4</span>
              <span class="tech-pill">GoRouter 18</span><span class="tech-pill">FlutterMap 8.3</span><span class="tech-pill">Google ML Kit</span>
              <span class="tech-pill">Speech-to-Text</span><span class="tech-pill">PostgreSQL 17</span><span class="tech-pill">Deno Edge</span>
              <span class="tech-pill">Python 3.12 FastAPI</span><span class="tech-pill">OpenCV / zxing</span>
            </div>
            <p class="card-p mt-auto">Interface multiplataforma 120 FPS, visão on-device, BaaS relacional e microsserviço criptográfico.</p>
          </div>

          <div class="glass-card top-emerald">
            <div class="well-row"><div class="icon-well well-emerald">${iconSvg('layers', '#34D399')}</div><span class="badge badge-emerald">3. ENGENHARIA &amp; BUILD</span></div>
            <div class="pill-cloud">
              <span class="tech-pill">VS Code</span><span class="tech-pill">Android Studio</span><span class="tech-pill">Gradle Kotlin</span>
              <span class="tech-pill">Git / GitHub</span><span class="tech-pill">Figma Hi-Fi</span><span class="tech-pill">Node.js 24</span>
              <span class="tech-pill">pdf-lib / %PDF-1.4</span><span class="tech-pill">e-CNPJ A1 (.pfx)</span><span class="tech-pill">AOT --obfuscate</span>
              <span class="tech-pill">ProGuard / R8</span>
            </div>
            <p class="card-p mt-auto">Prototipação UI/UX, geração vetorial de laudos ABNT, certificação digital A1 e compilação Dual-APK.</p>
          </div>

          <div class="glass-card top-purple">
            <div class="well-row"><div class="icon-well well-purple">${iconSvg('shield', '#C4B5FD')}</div><span class="badge badge-purple">4. TESTES &amp; DEVOPS CI/CD</span></div>
            <div class="pill-cloud">
              <span class="tech-pill">flutter test</span><span class="tech-pill">flutter analyze</span><span class="tech-pill">Static Guards</span>
              <span class="tech-pill">PGlite + pgcrypto</span><span class="tech-pill">16 Smoke SQL</span><span class="tech-pill">Pytest Async</span>
              <span class="tech-pill">GitHub Actions</span><span class="tech-pill">ci.yml</span><span class="tech-pill">beta-release.yml</span>
              <span class="tech-pill">OTA HTTPS</span>
            </div>
            <p class="card-p mt-auto">Regressão automatizada multi-camada (Dart, SQL real, Python Red Team) com entrega contínua OTA.</p>
          </div>
        </div>`,
    },

    // SLIDE 23: QUALIDADE COMPROVADA & ROADMAP
    {
      num: 23,
      theme: 'theme-act5',
      act: 'ATO V • ARQUITETURA DA APLICAÇÃO & CONCLUSÃO',
      title: 'Comprovação Empírica: Qualidade, Red Team & Roadmap',
      subtitle: 'Evidências verificáveis no repositório atual e próximas etapas até a operação comercial',
      footerTag: 'Engenharia de Qualidade & Segurança Ofensiva • 23 ADRs Documentados',
      notes: `SLIDE 23: Fechem a argumentação técnica com números reais de verificação (762+ testes Flutter, 64 Python, 622+ SQL, 0 warnings, 23 ADRs) e o Roadmap para Poços de Caldas e expansão B2B.`,
      html: `
        <div class="kpi-strip kpi-4 mb-14">
          <div class="glass-card top-emerald"><div class="kpi-val hl-emerald">762+</div><div class="kpi-lbl">Testes Flutter/Dart</div><div class="kpi-sub">75 arquivos • 0 warnings analyze</div></div>
          <div class="glass-card top-blue"><div class="kpi-val hl-blue">622+</div><div class="kpi-lbl">Asserções SQL Reais</div><div class="kpi-sub">42 migrações • 16 suítes PGlite</div></div>
          <div class="glass-card top-purple"><div class="kpi-val hl-purple">64 / 64</div><div class="kpi-lbl">Testes Python KYC</div><div class="kpi-sub">Argon OCR + Carbon PKI + E2E</div></div>
          <div class="glass-card top-amber"><div class="kpi-val hl-amber">23 ADRs</div><div class="kpi-lbl">Decisões Auditadas</div><div class="kpi-sub">9 blindagens Red Team [SEC-01..09]</div></div>
        </div>
        <div class="grid-2 gap-18">
          <div class="glass-card top-emerald">
            <div class="badge badge-emerald">ENTREGUE &amp; AUDITADO (FASES 1 A 4 — 100%)</div>
            <ul class="clean-list compact">
              <li><strong>Fase 1 — Fundação:</strong> Perfil Dual-Role, RLS estrito, shell 480px e exclusão LGPD.</li>
              <li><strong>Fase 2 — UX &amp; Patrimônio:</strong> 33 categorias, voz &lt;60s e Passaporte ABNT SHA-256.</li>
              <li><strong>Fase 3 — Fintech &amp; Geo:</strong> Smart Split, 3 Camadas, Geo-Lock HMAC e Blindagens Red Team.</li>
              <li><strong>Fase 4 — Biometria &amp; CEO:</strong> Liveness 3D + Scanner ID-1 + <code>kyc_engine</code> + Dual-APK CEO.</li>
            </ul>
          </div>
          <div class="glass-card top-orange">
            <div class="badge badge-orange">PRÓXIMOS MARCOS (FASE 5 — LANÇAMENTO &amp; B2B)</div>
            <ul class="clean-list compact">
              <li><strong>D-30 a D+0 (Poços de Caldas):</strong> Registro SLU JUCEMG (6% Anexo III), e-CNPJ A1, Inter/Asaas produção e piloto com 15–25 especialistas âncora.</li>
              <li><strong>API Gateway B2B (2027):</strong> Verificação mTLS do Passaporte ABNT para imobiliárias e seguradoras.</li>
              <li><strong>NPU &amp; Open Finance:</strong> Pré-diagnóstico visual de patologias no celular + PIX Automático Bacen.</li>
            </ul>
          </div>
        </div>`,
    },

    // SLIDE 24: ENCERRAMENTO CINEMATOGRÁFICO
    {
      num: 24,
      theme: 'theme-closing',
      act: 'ENCERRAMENTO & DEMONSTRAÇÃO AO VIVO',
      title: 'Síntese Executiva & Transição para Live Demo',
      subtitle: 'De um problema real do cotidiano brasileiro a um sistema auditado, justo e pronto para operar',
      footerTag: 'Desperrengue • 2026',
      isCover: true,
      notes: `FECHAMENTO (últimos 45s): Reforcem os 4 números-âncora, agradeçam aos professores em nome de Alex, Gabriel Araújo, Wagner Oliveira e Washington Freitas e iniciem a Live Demo Dual-Device.`,
      html: `
        <div class="closing-wrap">
          <div class="cover-logo-halo small-halo">
            <div class="cover-logo-box small-box">${getLogoInlineSvg(64)}</div>
          </div>
          <h2 class="closing-quote">“Justiça econômica para quem trabalha. Segurança criptográfica e garantia real para quem abre a porta de casa.”</h2>
          <div class="kpi-strip kpi-4 mt-20 mb-20">
            <div class="glass-card top-orange"><div class="kpi-val hl-orange">0%</div><div class="kpi-lbl">Taxa s/ Peças &amp; Orçamento</div></div>
            <div class="glass-card top-emerald"><div class="kpi-val hl-emerald">3 Camadas</div><div class="kpi-lbl">Garantia Real (90 Dias)</div></div>
            <div class="glass-card top-blue"><div class="kpi-val hl-blue">-91%</div><div class="kpi-lbl">Base Fiscal via CPC 47</div></div>
            <div class="glass-card top-amber"><div class="kpi-val hl-amber">9,65×</div><div class="kpi-lbl">LTV/CAC &amp; Break-Even M3</div></div>
          </div>
          <div class="eyebrow-pill pill-emerald">PRONTO PARA LIVE DEMO DUAL-DEVICE (CLIENTE ↔ PROFISSIONAL + PASSAPORTE ABNT + COCKPIT CEO)</div>
          <div class="team-bar mt-14">
            <span class="team-lbl">EQUIPE</span>
            ${teamChipsHtml()}
          </div>
        </div>`,
    },
  ];
}

// ============================================================================
// CSS GLOBAL DO DESIGN SYSTEM (INSTITUTIONAL STEALTH • APPLE × LINEAR × STRIPE)
// ============================================================================

function getMasterCss(fontsCss) {
  return `
  ${fontsCss}
  :root {
    --bg: #070A12;
    --bg2: #0C1222;
    --border: rgba(255, 255, 255, 0.09);
    --text: #F8FAFC;
    --body: #CBD5E1;
    --muted: #94A3B8;
    --orange: #FF6B00;
    --emerald: #10B981;
    --blue: #38BDF8;
    --amber: #F59E0B;
    --crimson: #EF4444;
    --purple: #A78BFA;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    background: #04060B;
    color: var(--text);
    font-family: 'Inter', 'Segoe UI', -apple-system, sans-serif;
    font-variant-numeric: tabular-nums;
    -webkit-font-smoothing: antialiased;
  }
  h1, h2, h3, h4, .kpi-val, .big-num, .mono-stat {
    font-family: 'Plus Jakarta Sans', 'Inter', 'Segoe UI', sans-serif;
  }

  /* Interactive Chrome */
  .deck-toolbar {
    position: fixed; bottom: 8px; left: 50%; transform: translateX(-50%);
    display: flex; align-items: center; gap: 8px; z-index: 9999;
    background: rgba(12, 18, 34, 0.90); backdrop-filter: blur(12px);
    border: 1px solid rgba(255,255,255,0.12); border-radius: 999px; padding: 5px 12px;
    box-shadow: 0 12px 32px rgba(0,0,0,0.6); opacity: 0.32; transition: opacity 0.2s;
  }
  .deck-toolbar:hover { opacity: 1; }
  .deck-toolbar button {
    background: rgba(255,255,255,0.06); color: var(--text); border: 1px solid rgba(255,255,255,0.12);
    border-radius: 999px; padding: 4px 11px; font-size: 11.5px; font-weight: 600;
    cursor: pointer; transition: 0.15s; font-family: 'Inter', 'Segoe UI', sans-serif;
  }
  .deck-toolbar button:hover { background: var(--orange); border-color: var(--orange); color: #fff; }
  .deck-toolbar .tb-info { font-size: 11.5px; color: var(--muted); padding: 0 5px; font-weight: 600; }

  .notes-drawer {
    position: fixed; right: 20px; bottom: 64px; width: 450px; max-height: 240px;
    background: rgba(12, 18, 34, 0.96); border: 1px solid rgba(255,107,0,0.55);
    backdrop-filter: blur(16px); border-radius: 14px; padding: 14px 16px; z-index: 9998;
    display: none; box-shadow: 0 20px 44px rgba(0,0,0,0.7); overflow-y: auto;
  }
  .notes-drawer.open { display: block; }
  .notes-drawer h4 { font-size: 11.5px; color: #FF8A3D; text-transform: uppercase; letter-spacing: 0.08em; margin-bottom: 6px; }
  .notes-drawer p { font-size: 13px; line-height: 1.5; color: var(--body); }

  .slides-stage {
    min-height: 100vh; display: flex; flex-direction: column; align-items: center;
    justify-content: center; padding: 14px 14px 62px 14px;
  }

  /* Slide Canvas & Atmospheric Blueprint Backgrounds */
  .slide {
    width: 1280px; height: 720px; overflow: hidden;
    background-color: var(--bg);
    border: 1px solid rgba(255,255,255,0.1); border-radius: 14px;
    padding: 28px 44px 22px 44px;
    display: none; flex-direction: column; position: relative;
    box-shadow: 0 28px 70px rgba(0,0,0,0.75);
  }
  .slide::before {
    content: ''; position: absolute; inset: 0; pointer-events: none; z-index: 0;
    background-image:
      linear-gradient(to right, rgba(255,255,255,0.022) 1px, transparent 1px),
      linear-gradient(to bottom, rgba(255,255,255,0.022) 1px, transparent 1px);
    background-size: 48px 48px;
  }
  .slide > * { position: relative; z-index: 1; }
  .slide.active { display: flex; }

  .theme-cover {
    background-image:
      radial-gradient(circle at 18% 36%, rgba(255,107,0,0.18) 0%, transparent 45%),
      radial-gradient(circle at 86% 18%, rgba(56,189,248,0.16) 0%, transparent 42%),
      radial-gradient(circle at 75% 88%, rgba(16,185,129,0.12) 0%, transparent 45%),
      linear-gradient(155deg, #090E1A 0%, #070A12 100%);
  }
  .theme-act1 {
    background-image:
      radial-gradient(circle at 90% 10%, rgba(255,107,0,0.14) 0%, transparent 44%),
      radial-gradient(circle at 10% 90%, rgba(16,185,129,0.10) 0%, transparent 42%),
      linear-gradient(160deg, #0A0F1D 0%, #070A12 100%);
  }
  .theme-act2 {
    background-image:
      radial-gradient(circle at 88% 12%, rgba(16,185,129,0.15) 0%, transparent 44%),
      radial-gradient(circle at 12% 88%, rgba(56,189,248,0.11) 0%, transparent 42%),
      linear-gradient(160deg, #09111B 0%, #070A12 100%);
  }
  .theme-act3 {
    background-image:
      radial-gradient(circle at 88% 12%, rgba(245,158,11,0.14) 0%, transparent 44%),
      radial-gradient(circle at 12% 88%, rgba(16,185,129,0.10) 0%, transparent 42%),
      linear-gradient(160deg, #0C101C 0%, #070A12 100%);
  }
  .theme-act4 {
    background-image:
      radial-gradient(circle at 88% 12%, rgba(56,189,248,0.15) 0%, transparent 44%),
      radial-gradient(circle at 14% 88%, rgba(167,139,250,0.12) 0%, transparent 44%),
      linear-gradient(160deg, #09101E 0%, #070A12 100%);
  }
  .theme-act5 {
    background-image:
      radial-gradient(circle at 86% 14%, rgba(167,139,250,0.16) 0%, transparent 44%),
      radial-gradient(circle at 14% 86%, rgba(255,107,0,0.11) 0%, transparent 42%),
      linear-gradient(160deg, #0A0E1B 0%, #070A12 100%);
  }
  .theme-closing {
    background-image:
      radial-gradient(circle at 50% 28%, rgba(16,185,129,0.18) 0%, transparent 48%),
      radial-gradient(circle at 18% 82%, rgba(255,107,0,0.13) 0%, transparent 44%),
      linear-gradient(160deg, #090F1A 0%, #060910 100%);
  }

  body.grid-mode .slides-stage {
    display: grid; grid-template-columns: repeat(auto-fill, minmax(420px, 1fr));
    gap: 20px; padding: 24px 24px 86px 24px; align-items: start;
  }
  body.grid-mode .slide {
    display: flex; transform: scale(0.32); transform-origin: top left;
    margin-bottom: -480px; margin-right: -860px; cursor: pointer;
  }

  @page { size: 1280px 720px; margin: 0; }
  @media print {
    html, body { background: #070A12 !important; width: 1280px; height: 720px; margin: 0; padding: 0; }
    .deck-toolbar, .notes-drawer { display: none !important; }
    .slides-stage { display: block !important; padding: 0 !important; margin: 0 !important; }
    .slide {
      display: flex !important; border: none !important; border-radius: 0 !important;
      box-shadow: none !important; page-break-after: always !important; break-after: page !important;
      margin: 0 !important;
    }
    .slide:last-child { page-break-after: auto !important; break-after: auto !important; }
    * { -webkit-print-color-adjust: exact !important; print-color-adjust: exact !important; }
  }

  /* Header & Footer */
  .s-hdr {
    display: flex; justify-content: space-between; align-items: flex-start;
    padding-bottom: 11px; border-bottom: 1px solid rgba(255,255,255,0.08); margin-bottom: 15px;
    flex-shrink: 0;
  }
  .s-act { font-size: 10.5px; font-weight: 700; letter-spacing: 0.11em; color: #FF8A3D; margin-bottom: 3px; text-transform: uppercase; }
  .s-title {
    font-size: 24.5px; font-weight: 800; letter-spacing: -0.025em; line-height: 1.15;
    background: linear-gradient(180deg, #FFFFFF 0%, #D8E2F0 100%);
    -webkit-background-clip: text; -webkit-text-fill-color: transparent;
  }
  .s-sub { font-size: 13px; color: var(--muted); margin-top: 3px; }
  .s-hdr-right { display: flex; align-items: center; gap: 10px; flex-shrink: 0; }
  .mini-logo { width: 32px; height: 32px; display: flex; align-items: center; justify-content: center; }
  .s-num {
    background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.11); border-radius: 8px;
    padding: 5px 11px; font-size: 12.5px; font-weight: 700; color: var(--text);
    font-family: 'Cascadia Mono', Consolas, monospace;
  }
  .s-body { flex: 1; display: flex; flex-direction: column; justify-content: center; min-height: 0; }
  .s-body-cover { justify-content: center; }
  .s-ftr {
    display: flex; justify-content: space-between; align-items: center;
    padding-top: 9px; border-top: 1px solid rgba(255,255,255,0.07); margin-top: 11px;
    font-size: 11px; color: #64748B; flex-shrink: 0;
  }

  /* Colors */
  .hl-orange { color: #FF8A3D; } .hl-emerald { color: #34D399; }
  .hl-blue { color: #7DD3FC; } .hl-amber { color: #FBBF24; }
  .hl-crimson { color: #F87171; } .hl-purple { color: #C4B5FD; }

  /* Sober Glassmorphism Cards + 2px Top Accent Strip */
  .glass-card {
    background: linear-gradient(180deg, rgba(255,255,255,0.048) 0%, rgba(12,18,34,0.78) 100%);
    border: 1px solid rgba(255,255,255,0.09);
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.09), 0 10px 28px rgba(0,0,0,0.28);
    border-radius: 13px; padding: 15px 18px; display: flex; flex-direction: column; position: relative;
  }
  .top-orange { border-top: 2.5px solid #FF6B00; }
  .top-emerald { border-top: 2.5px solid #10B981; }
  .top-blue { border-top: 2.5px solid #38BDF8; }
  .top-amber { border-top: 2.5px solid #F59E0B; }
  .top-crimson { border-top: 2.5px solid #EF4444; }
  .top-purple { border-top: 2.5px solid #A78BFA; }

  .glass-card h3 { font-size: 17px; font-weight: 700; margin-bottom: 7px; color: var(--text); letter-spacing: -0.015em; }
  .glass-card h4 { font-size: 14px; font-weight: 700; margin-bottom: 6px; color: var(--text); }
  .card-head { font-size: 11.5px; font-weight: 700; color: #CBD5E1; text-transform: uppercase; letter-spacing: 0.08em; margin-bottom: 10px; }
  .card-p { font-size: 13px; line-height: 1.48; color: var(--body); }
  .big-p { font-size: 13.8px; line-height: 1.54; }
  .quote-h { font-size: 16.5px; font-weight: 700; color: #FFFFFF; line-height: 1.3; margin-bottom: 8px; }
  .mini-stat { margin-top: auto; padding-top: 9px; font-size: 12px; font-weight: 700; border-top: 1px dashed rgba(255,255,255,0.1); }

  /* Icon Wells & Badges */
  .well-row { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 8px; }
  .icon-well {
    width: 30px; height: 30px; border-radius: 8px; display: flex; align-items: center; justify-content: center; flex-shrink: 0;
    border: 1px solid rgba(255,255,255,0.1);
  }
  .well-orange { background: rgba(255,107,0,0.14); } .well-emerald { background: rgba(16,185,129,0.14); }
  .well-blue { background: rgba(56,189,248,0.14); } .well-amber { background: rgba(245,158,11,0.14); }
  .well-crimson { background: rgba(239,68,68,0.14); } .well-purple { background: rgba(167,139,250,0.14); }

  .eyebrow-pill, .badge {
    display: inline-block; align-self: flex-start; width: fit-content;
    font-size: 10px; font-weight: 700; letter-spacing: 0.08em;
    padding: 4px 10px; border-radius: 999px; text-transform: uppercase;
  }
  .badge { margin-bottom: 6px; }
  .well-row .badge { margin-bottom: 0; }
  .pill-orange, .badge-orange { background: rgba(255,107,0,0.15); color: #FF9F5A; border: 1px solid rgba(255,107,0,0.35); }
  .pill-emerald, .badge-emerald { background: rgba(16,185,129,0.15); color: #34D399; border: 1px solid rgba(16,185,129,0.35); }
  .pill-blue, .badge-blue { background: rgba(56,189,248,0.15); color: #7DD3FC; border: 1px solid rgba(56,189,248,0.35); }
  .pill-amber, .badge-amber { background: rgba(245,158,11,0.15); color: #FBBF24; border: 1px solid rgba(245,158,11,0.35); }
  .pill-crimson, .badge-crimson { background: rgba(239,68,68,0.15); color: #F87171; border: 1px solid rgba(239,68,68,0.35); }
  .pill-purple, .badge-purple { background: rgba(167,139,250,0.15); color: #C4B5FD; border: 1px solid rgba(167,139,250,0.35); }
  .pill-glass { background: rgba(255,255,255,0.05); color: #CBD5E1; border: 1px solid rgba(255,255,255,0.12); }

  /* Cover & Team Bar */
  .cover-wrap { display: flex; flex-direction: column; justify-content: space-between; height: 100%; padding: 6px 0 34px 0; }
  .cover-top { display: flex; justify-content: space-between; align-items: center; }
  .cover-hero { display: flex; align-items: center; gap: 30px; margin: 8px 0; }
  .cover-logo-halo {
    padding: 8px; border-radius: 28px;
    background: radial-gradient(circle, rgba(255,107,0,0.22) 0%, rgba(56,189,248,0.10) 60%, transparent 80%);
  }
  .cover-logo-box {
    width: 112px; height: 112px; border-radius: 24px;
    background: rgba(15,23,42,0.85); border: 1px solid rgba(255,255,255,0.14);
    box-shadow: inset 0 1px 0 rgba(255,255,255,0.15), 0 18px 40px rgba(0,0,0,0.5);
    display: flex; align-items: center; justify-content: center; flex-shrink: 0;
  }
  .small-halo { padding: 6px; margin-bottom: 14px; }
  .small-box { width: 88px; height: 88px; border-radius: 20px; }
  .cover-title {
    font-size: 58px; font-weight: 800; letter-spacing: -0.035em; line-height: 1.02;
    background: linear-gradient(180deg, #FFFFFF 15%, #B8C7DC 100%);
    -webkit-background-clip: text; -webkit-text-fill-color: transparent;
  }
  .cover-sub { font-size: 19px; color: var(--body); line-height: 1.4; margin-top: 10px; max-width: 960px; font-weight: 500; }

  .team-bar {
    display: inline-flex; flex-wrap: wrap; align-items: center; gap: 10px; margin-top: 18px;
    background: rgba(255,255,255,0.035); border: 1px solid rgba(255,255,255,0.1);
    border-radius: 999px; padding: 6px 14px 6px 14px;
  }
  .team-lbl { font-size: 10px; font-weight: 700; letter-spacing: 0.1em; color: #94A3B8; margin-right: 2px; }
  .team-chip { display: inline-flex; align-items: center; gap: 7px; }
  .team-av {
    width: 24px; height: 24px; border-radius: 50%; border: 1px solid;
    font-size: 10px; font-weight: 800; display: inline-flex; align-items: center; justify-content: center;
    font-family: 'Plus Jakarta Sans', 'Segoe UI', sans-serif;
  }
  .team-nm { font-size: 13px; font-weight: 600; color: #F1F5F9; }

  .closing-wrap { text-align: center; display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 6px 24px 34px 24px; }
  .closing-quote {
    font-size: 27px; font-weight: 800; line-height: 1.28; max-width: 950px; letter-spacing: -0.02em;
    background: linear-gradient(180deg, #FFFFFF 0%, #CBD5E1 100%);
    -webkit-background-clip: text; -webkit-text-fill-color: transparent;
  }

  /* Grids */
  .grid-2 { display: grid; grid-template-columns: 1fr 1fr; }
  .grid-3 { display: grid; grid-template-columns: repeat(3, 1fr); }
  .grid-4 { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; }
  .grid-5-objs { display: grid; grid-template-columns: repeat(5, 1fr); gap: 12px; }
  .grid-5-rnf { display: grid; grid-template-columns: repeat(5, 1fr); gap: 12px; }
  .grid-4-rf { display: grid; grid-template-columns: repeat(4, 1fr); gap: 13px; }
  .grid-4-tools { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; }
  .grid-2-asym { display: grid; grid-template-columns: 1.56fr 1fr; gap: 18px; align-items: stretch; }
  .grid-2-market { display: grid; grid-template-columns: 1.02fr 1.28fr; gap: 18px; align-items: stretch; }
  .grid-2-chart { display: grid; grid-template-columns: 1.38fr 1fr; gap: 16px; align-items: stretch; }
  .col-stack { display: flex; flex-direction: column; gap: 12px; }
  .gap-14 { gap: 14px; } .gap-16 { gap: 16px; } .gap-18 { gap: 18px; }
  .mt-10 { margin-top: 10px; } .mt-14 { margin-top: 14px; } .mt-16 { margin-top: 16px; } .mt-18 { margin-top: 18px; } .mt-20 { margin-top: 20px; } .mt-auto { margin-top: auto; }
  .mb-12 { margin-bottom: 12px; } .mb-14 { margin-bottom: 14px; } .mb-16 { margin-bottom: 16px; } .mb-20 { margin-bottom: 20px; }

  /* Timeline (Slide 02) */
  .timeline-track { display: grid; grid-template-columns: repeat(5, 1fr); gap: 14px; position: relative; padding-top: 8px; }
  .timeline-beam {
    position: absolute; top: 26px; left: 9%; right: 9%; height: 2px; z-index: 0;
    background: linear-gradient(90deg, #FF6B00, #10B981, #F59E0B, #38BDF8, #A78BFA); opacity: 0.55;
  }
  .tl-node { display: flex; flex-direction: column; align-items: center; gap: 12px; position: relative; z-index: 1; }
  .tl-dot {
    width: 36px; height: 36px; border-radius: 50%; background: #0B1120; border: 2px solid;
    display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 13px;
    font-family: 'Plus Jakarta Sans', 'Segoe UI', sans-serif; box-shadow: 0 0 18px rgba(0,0,0,0.6);
  }
  .tl-card { width: 100%; height: 100%; }
  .tl-card ul { list-style: none; display: flex; flex-direction: column; gap: 7px; font-size: 12.6px; color: var(--body); }
  .tl-card li::before { content: "› "; color: #FF8A3D; font-weight: 800; }

  /* KPI Strip & Special Elements */
  .kpi-strip { display: grid; gap: 14px; width: 100%; }
  .kpi-4 { grid-template-columns: repeat(4, 1fr); }
  .kpi-val { font-size: 30px; font-weight: 800; line-height: 1.08; letter-spacing: -0.02em; }
  .kpi-lbl { font-size: 13px; font-weight: 700; color: var(--text); margin-top: 5px; }
  .kpi-sub { font-size: 11.5px; color: var(--muted); margin-top: 3px; }
  .kpi-inline { display: flex; align-items: baseline; gap: 10px; margin-bottom: 4px; }
  .big-num { font-size: 28px; font-weight: 800; letter-spacing: -0.02em; }
  .kpi-inline span:last-child { font-size: 14px; font-weight: 700; color: var(--text); }

  .callout-glass {
    background: rgba(255,255,255,0.035); border: 1px solid rgba(255,255,255,0.1);
    border-left: 3px solid #FF6B00; border-radius: 10px; padding: 11px 16px;
    font-size: 13px; color: var(--body);
  }
  .wide-cols { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; font-size: 13px; color: var(--body); line-height: 1.45; margin-top: 4px; }
  .pillar-item { display: flex; gap: 12px; align-items: flex-start; }

  .hero-obj { padding: 16px 22px; }
  .hero-statement { font-size: 16px; font-weight: 600; line-height: 1.46; color: #FFFFFF; }
  .obj-idx { font-size: 12px; font-weight: 800; font-family: 'Cascadia Mono', Consolas, monospace; }
  .grid-5-objs p { font-size: 12.5px; line-height: 1.45; color: var(--body); }
  .val-tag { font-size: 10.5px; font-weight: 700; letter-spacing: 0.08em; }
  .ods-chip {
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.14); color: #F8FAFC;
    font-size: 10px; font-weight: 700; padding: 2px 7px; border-radius: 999px;
  }

  .clean-list { list-style: none; display: flex; flex-direction: column; gap: 8px; font-size: 13px; color: var(--body); line-height: 1.42; }
  .clean-list.compact { gap: 6px; font-size: 12.4px; line-height: 1.38; }
  .clean-list li::before { content: "▪ "; color: #FF8A3D; font-weight: 900; }

  /* Tables */
  .glass-table {
    width: 100%; border-collapse: collapse;
    background: rgba(15,23,42,0.72); border-radius: 12px; overflow: hidden;
    border: 1px solid rgba(255,255,255,0.1);
  }
  .glass-table th {
    background: rgba(255,255,255,0.05); text-align: left; padding: 8px 12px; font-size: 11.2px;
    font-weight: 700; color: #E2E8F0; border-bottom: 1px solid rgba(255,255,255,0.1); text-transform: uppercase; letter-spacing: 0.05em;
  }
  .glass-table td {
    padding: 7.5px 12px; font-size: 12.2px; color: var(--body); border-bottom: 1px solid rgba(255,255,255,0.06);
    vertical-align: middle; line-height: 1.35;
  }
  .glass-table td svg { vertical-align: -2px; margin-right: 4px; }
  .glass-table tr:last-child td { border-bottom: none; }
  .us-table td { padding: 7.5px 11px; font-size: 12px; }
  code {
    background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.12);
    padding: 1.5px 6px; border-radius: 5px; font-family: 'Cascadia Mono', Consolas, monospace;
    font-size: 11px; color: #7DD3FC; white-space: nowrap;
  }
  .role-pill {
    display: inline-block; padding: 2px 8px; border-radius: 999px; font-size: 11px; font-weight: 700; white-space: nowrap;
  }
  .rp-em { background: rgba(16,185,129,0.15); color: #34D399; border: 1px solid rgba(16,185,129,0.35); }
  .rp-or { background: rgba(255,107,0,0.15); color: #FF9F5A; border: 1px solid rgba(255,107,0,0.35); }
  .rp-bl { background: rgba(56,189,248,0.15); color: #7DD3FC; border: 1px solid rgba(56,189,248,0.35); }
  .rp-am { background: rgba(245,158,11,0.15); color: #FBBF24; border: 1px solid rgba(245,158,11,0.35); }

  /* Lean Canvas */
  .lc-grid { display: grid; grid-template-columns: 1fr 1fr 1.05fr 1fr 1fr; gap: 10px; height: 325px; }
  .lc-col { display: flex; flex-direction: column; gap: 10px; }
  .lc-col .lc-box { flex: 1; }
  .lc-box { padding: 10px 12px; }
  .lc-box p { font-size: 11.8px; line-height: 1.38; color: var(--body); }
  .lc-hdr { font-size: 10.5px; font-weight: 800; letter-spacing: 0.06em; margin-bottom: 5px; }
  .lc-bottom { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }

  /* BSC, Step Cards, Personas, RNFs, Tech Pills */
  .bsc-list { display: flex; flex-direction: column; gap: 9px; }
  .bsc-item { background: rgba(255,255,255,0.03); border: 1px solid rgba(255,255,255,0.08); border-radius: 9px; padding: 9px 12px; font-size: 12.5px; color: var(--body); line-height: 1.4; }
  .step-cards { display: flex; flex-direction: column; gap: 9px; }
  .step-row { display: flex; gap: 10px; align-items: flex-start; background: rgba(255,255,255,0.03); border: 1px solid rgba(255,255,255,0.08); border-radius: 9px; padding: 8px 11px; font-size: 12.5px; color: var(--body); line-height: 1.38; }
  .step-pill { width: 22px; height: 22px; border-radius: 50%; background: #FF6B00; color: #fff; font-weight: 800; font-size: 11.5px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-top: 2px; }

  .rn-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 7px 18px; font-size: 12.4px; color: var(--body); }
  .rn-code { font-family: 'Cascadia Mono', Consolas, monospace; font-weight: 800; margin-right: 6px; }
  .persona-hdr { display: flex; align-items: center; gap: 12px; margin-bottom: 10px; }
  .avatar-badge { width: 44px; height: 44px; border-radius: 12px; font-weight: 800; font-size: 14px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; font-family: 'Plus Jakarta Sans', sans-serif; }
  .persona-sub { font-size: 12.2px; color: var(--muted); margin-bottom: 9px; line-height: 1.4; }
  .persona-sec { background: rgba(255,255,255,0.03); border: 1px solid rgba(255,255,255,0.07); border-radius: 9px; padding: 8px 11px; margin-top: 8px; font-size: 12.2px; color: var(--body); line-height: 1.4; }
  .persona-sec ul { margin-left: 15px; margin-top: 4px; display: flex; flex-direction: column; gap: 3px; }

  .rf-code { font-family: 'Cascadia Mono', Consolas, monospace; font-size: 11.5px; font-weight: 800; }
  .grid-4-rf p { font-size: 12.2px; line-height: 1.4; color: var(--body); }

  .mono-stat { font-size: 23px; font-weight: 800; letter-spacing: -0.02em; margin: 2px 0 4px 0; }
  .rnf-id { font-family: 'Cascadia Mono', Consolas, monospace; font-size: 11.5px; font-weight: 700; color: var(--muted); margin-bottom: 9px; padding-bottom: 7px; border-bottom: 1px solid rgba(255,255,255,0.08); }
  .grid-5-rnf ul { margin-left: 14px; display: flex; flex-direction: column; gap: 6px; font-size: 12px; color: var(--body); line-height: 1.38; }

  .pill-cloud { display: flex; flex-wrap: wrap; gap: 6px; margin: 4px 0 10px 0; }
  .tech-pill {
    background: rgba(255,255,255,0.055); border: 1px solid rgba(255,255,255,0.12);
    color: #F1F5F9; font-size: 11px; font-weight: 600; padding: 4px 8px; border-radius: 7px;
  }

  .diagram-frame {
    background: rgba(12,18,34,0.65); border: 1px solid rgba(255,255,255,0.1);
    border-radius: 14px; padding: 8px 10px; display: flex; align-items: center; justify-content: center;
  }`;
}

function generateHtmlDeck(slides, fontsCss) {
  const slidesHtml = slides
    .map(
      (s) => `
      <section class="slide ${s.theme}" data-slide="${s.num}" data-notes="${esc(s.notes)}">
        ${
          s.isCover
            ? ''
            : `<header class="s-hdr">
                <div class="s-hdr-left">
                  <div class="s-act">${esc(s.act)}</div>
                  <h2 class="s-title">${esc(s.title)}</h2>
                  ${s.subtitle ? `<p class="s-sub">${esc(s.subtitle)}</p>` : ''}
                </div>
                <div class="s-hdr-right">
                  <div class="mini-logo">${getLogoInlineSvg(30)}</div>
                  <div class="s-num">${String(s.num).padStart(2, '0')} / ${slides.length}</div>
                </div>
              </header>`
        }
        <main class="s-body ${s.isCover ? 's-body-cover' : ''}">${s.html}</main>
        ${
          s.isCover
            ? ''
            : `<footer class="s-ftr">
                <span>Desperrengue (v2.36.0) • ${TEAM_INLINE}</span>
                <span>${esc(s.footerTag)}</span>
              </footer>`
        }
      </section>`
    )
    .join('\n');

  return `<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>Desperrengue — Apresentação Acadêmica de Banca (24 Slides)</title>
<style>${getMasterCss(fontsCss)}</style>
</head>
<body>
  <div class="slides-stage" id="stage">${slidesHtml}</div>
  <div class="notes-drawer" id="notesDrawer">
    <h4>Notas do Apresentador (Slide <span id="noteSlideNum">1</span>)</h4>
    <p id="notesText"></p>
  </div>
  <div class="deck-toolbar">
    <button id="prevBtn" title="Anterior (←)">← Anterior</button>
    <span class="tb-info" id="counterLabel">Slide 01 / ${slides.length}</span>
    <button id="nextBtn" title="Próximo (→ / Espaço)">Próximo →</button>
    <button id="notesBtn" title="Notas (N)">Notas (N)</button>
    <button id="gridBtn" title="Grade (G)">Grade (G)</button>
    <button id="fsBtn" title="Tela Cheia (F)">Tela Cheia (F)</button>
  </div>
<script>
  const slides = Array.from(document.querySelectorAll('.slide'));
  const counterLabel = document.getElementById('counterLabel');
  const notesDrawer = document.getElementById('notesDrawer');
  const notesText = document.getElementById('notesText');
  const noteSlideNum = document.getElementById('noteSlideNum');
  let idx = 0;
  function show(i) {
    idx = Math.max(0, Math.min(slides.length - 1, i));
    slides.forEach((s, k) => s.classList.toggle('active', k === idx));
    const n = String(idx + 1).padStart(2, '0');
    counterLabel.textContent = 'Slide ' + n + ' / ' + slides.length;
    noteSlideNum.textContent = n;
    notesText.textContent = slides[idx].dataset.notes || '';
  }
  document.getElementById('prevBtn').onclick = () => show(idx - 1);
  document.getElementById('nextBtn').onclick = () => show(idx + 1);
  document.getElementById('notesBtn').onclick = () => notesDrawer.classList.toggle('open');
  document.getElementById('gridBtn').onclick = () => document.body.classList.toggle('grid-mode');
  document.getElementById('fsBtn').onclick = () => {
    if (!document.fullscreenElement) document.documentElement.requestFullscreen().catch(() => {});
    else document.exitFullscreen().catch(() => {});
  };
  slides.forEach((s, k) => s.addEventListener('click', () => {
    if (document.body.classList.contains('grid-mode')) { document.body.classList.remove('grid-mode'); show(k); }
  }));
  window.addEventListener('keydown', (e) => {
    if (e.key === 'ArrowRight' || e.key === ' ' || e.key === 'PageDown') { e.preventDefault(); show(idx + 1); }
    else if (e.key === 'ArrowLeft' || e.key === 'PageUp') { e.preventDefault(); show(idx - 1); }
    else if (e.key === 'Home') { e.preventDefault(); show(0); }
    else if (e.key === 'End') { e.preventDefault(); show(slides.length - 1); }
    else if (e.key.toLowerCase() === 'n') { notesDrawer.classList.toggle('open'); }
    else if (e.key.toLowerCase() === 'g') { document.body.classList.toggle('grid-mode'); }
    else if (e.key.toLowerCase() === 'f') { document.getElementById('fsBtn').click(); }
  });
  // INIT_SHOW_MARKER
  show(0);
</script>
</body>
</html>`;
}

// ============================================================================
// RENDERIZADORES CHROME HEADLESS (FUNDOS ATMOSFÉRICOS, SVGs 2x, PDF, AUDITORIA)
// ============================================================================

function renderSvgWithFontsToPng(browserExe, fontsCss, svgHtml, width, height, outPng, bg = '#0C1222') {
  const doc = `<!DOCTYPE html><html><head><style>${fontsCss}*{margin:0;padding:0;box-sizing:border-box;}body{background:${bg};overflow:hidden;}</style></head><body>${svgHtml}</body></html>`;
  const tmpHtml = path.join(os.tmpdir(), `svg_${path.basename(outPng)}.html`);
  fs.writeFileSync(tmpHtml, doc, 'utf8');
  execFileSync(browserExe, [
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--force-device-scale-factor=2',
    `--window-size=${width},${height}`,
    `--screenshot=${outPng}`,
    'file:///' + tmpHtml.replace(/\\/g, '/'),
  ]);
}

function renderAtmosphereBgPng(browserExe, fontsCss, themeClass, outPng) {
  const doc = `<!DOCTYPE html><html><head><style>${getMasterCss(fontsCss)}body{background:#070A12;overflow:hidden;}.slide{display:flex;border:none;border-radius:0;}</style></head><body><section class="slide ${themeClass}"></section></body></html>`;
  const tmpHtml = path.join(os.tmpdir(), `bg_${themeClass}.html`);
  fs.writeFileSync(tmpHtml, doc, 'utf8');
  execFileSync(browserExe, [
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--window-size=1280,720',
    `--screenshot=${outPng}`,
    'file:///' + tmpHtml.replace(/\\/g, '/'),
  ]);
}

function renderHtmlToPdf(browserExe, htmlPath, pdfPath) {
  execFileSync(browserExe, [
    '--headless=new',
    '--disable-gpu',
    '--no-pdf-header-footer',
    `--print-to-pdf=${pdfPath}`,
    'file:///' + htmlPath.replace(/\\/g, '/'),
  ]);
}

function captureSlideAuditScreenshots(browserExe, slides, fontsCss, outDir) {
  fs.mkdirSync(outDir, { recursive: true });
  const targetNums = [1, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 14, 16, 17, 19, 20, 21, 22, 23, 24];
  const rawFull = generateHtmlDeck(slides, fontsCss);
  const captured = [];

  for (const n of targetNums) {
    const auditHtml = rawFull.replace(
      '// INIT_SHOW_MARKER\n  show(0);',
      `show(${n - 1}); document.querySelector('.deck-toolbar').style.display='none'; document.querySelector('.slides-stage').style.padding='0'; document.querySelectorAll('.slide').forEach(el => { el.style.border='none'; el.style.borderRadius='0'; });`
    );
    const tmpHtml = path.join(os.tmpdir(), `audit_v2_${n}.html`);
    const outPng = path.join(outDir, `slide_${String(n).padStart(2, '0')}.png`);
    fs.writeFileSync(tmpHtml, auditHtml, 'utf8');
    execFileSync(browserExe, [
      '--headless=new',
      '--disable-gpu',
      '--hide-scrollbars',
      '--window-size=1280,720',
      `--screenshot=${outPng}`,
      'file:///' + tmpHtml.replace(/\\/g, '/'),
    ]);
    captured.push(outPng);
  }
  return captured;
}

// ============================================================================
// GERADOR PPTX PREMIUM SINCRONIZADO (FUNDOS ATMOSFÉRICOS + ELEMENTOS EDITÁVEIS)
// ============================================================================

async function generatePptxDeck(PptxGenJS, slidesData, outPptxPath, bgMap, imgMap) {
  const pptx = new PptxGenJS();
  pptx.layout = 'LAYOUT_WIDE';
  pptx.author = TEAM_INLINE;
  pptx.company = 'Desperrengue Tecnologia';
  pptx.title = 'Desperrengue — Apresentação Acadêmica de Banca';

  const C = {
    bg: '070A12',
    card: '101727',
    inset: '0B101B',
    border: '243047',
    text: 'F8FAFC',
    body: 'CBD5E1',
    muted: '94A3B8',
    orange: 'FF6B00',
    emerald: '10B981',
    blue: '38BDF8',
    amber: 'F59E0B',
    crimson: 'EF4444',
    purple: 'A78BFA',
    white: 'FFFFFF',
  };

  function addChrome(slide, meta) {
    slide.background = { path: bgMap[meta.theme] || bgMap['theme-act1'] };
    if (!meta.isCover) {
      slide.addText(meta.act, { x: 0.55, y: 0.24, w: 9.5, h: 0.24, fontSize: 9, bold: true, color: 'FF8A3D', fontFace: 'Inter' });
      slide.addText(meta.title, { x: 0.55, y: 0.45, w: 10.6, h: 0.42, fontSize: 20, bold: true, color: C.text, fontFace: 'Plus Jakarta Sans' });
      if (meta.subtitle) {
        slide.addText(meta.subtitle, { x: 0.55, y: 0.87, w: 10.6, h: 0.28, fontSize: 10.5, color: C.muted, fontFace: 'Inter' });
      }
      if (fs.existsSync(LOGO_PNG_PATH)) {
        slide.addImage({ path: LOGO_PNG_PATH, x: 11.45, y: 0.34, w: 0.42, h: 0.42 });
      }
      slide.addShape(pptx.ShapeType.roundRect, { x: 11.98, y: 0.36, w: 0.82, h: 0.38, fill: { color: C.card }, line: { color: C.border, width: 1 }, rectRadius: 0.08 });
      slide.addText(`${String(meta.num).padStart(2, '0')} / 24`, { x: 11.98, y: 0.38, w: 0.82, h: 0.34, fontSize: 10.5, bold: true, color: C.text, align: 'center', fontFace: 'Consolas' });
      slide.addShape(pptx.ShapeType.line, { x: 0.55, y: 1.18, w: 12.23, h: 0, line: { color: C.border, width: 0.8 } });

      slide.addShape(pptx.ShapeType.line, { x: 0.55, y: 7.05, w: 12.23, h: 0, line: { color: '1B2538', width: 0.8 } });
      slide.addText(`Desperrengue (v2.36.0) • ${TEAM_INLINE}`, { x: 0.55, y: 7.1, w: 7.5, h: 0.28, fontSize: 8.8, color: '64748B', fontFace: 'Inter' });
      slide.addText(meta.footerTag, { x: 8.1, y: 7.1, w: 4.68, h: 0.28, fontSize: 8.8, color: '64748B', align: 'right', fontFace: 'Inter' });
    }
    slide.addNotes(meta.notes);
  }

  function addGlassCard(slide, x, y, w, h, title, body, opts = {}) {
    const accent = opts.accent || C.border;
    slide.addShape(pptx.ShapeType.roundRect, {
      x, y, w, h, fill: { color: opts.fill || C.card }, line: { color: C.border, width: 1 }, rectRadius: 0.08,
    });
    if (opts.accent) {
      slide.addShape(pptx.ShapeType.rect, { x: x + 0.05, y, w: w - 0.1, h: 0.04, fill: { color: accent } });
    }
    if (opts.badge) {
      slide.addText(opts.badge, { x: x + 0.16, y: y + 0.12, w: w - 0.32, h: 0.24, fontSize: 8.8, bold: true, color: accent, fontFace: 'Inter' });
    }
    if (title) {
      slide.addText(title, { x: x + 0.16, y: y + (opts.badge ? 0.36 : 0.14), w: w - 0.32, h: 0.34, fontSize: opts.titleSize || 13, bold: true, color: opts.titleColor || C.text, fontFace: 'Plus Jakarta Sans' });
    }
    if (body) {
      const topOff = opts.badge ? (title ? 0.72 : 0.4) : (title ? 0.5 : 0.16);
      slide.addText(body, { x: x + 0.16, y: y + topOff, w: w - 0.32, h: h - topOff - 0.12, fontSize: opts.fontSize || 10.2, color: C.body, valign: 'top', fontFace: 'Inter', lineSpacingMultiple: 1.15 });
    }
  }

  function addKpiRow(slide, y, items) {
    const gap = 0.2;
    const w = (12.23 - gap * (items.length - 1)) / items.length;
    items.forEach((it, i) => {
      const x = 0.55 + i * (w + gap);
      slide.addShape(pptx.ShapeType.roundRect, { x, y, w, h: 1.25, fill: { color: C.card }, line: { color: C.border, width: 1 }, rectRadius: 0.08 });
      slide.addShape(pptx.ShapeType.rect, { x: x + 0.05, y, w: w - 0.1, h: 0.04, fill: { color: it.color } });
      slide.addText(it.val, { x: x + 0.16, y: y + 0.12, w: w - 0.32, h: 0.48, fontSize: 22, bold: true, color: it.color, fontFace: 'Plus Jakarta Sans' });
      slide.addText(it.lbl, { x: x + 0.16, y: y + 0.62, w: w - 0.32, h: 0.28, fontSize: 10.5, bold: true, color: C.text, fontFace: 'Inter' });
      if (it.sub) {
        slide.addText(it.sub, { x: x + 0.16, y: y + 0.9, w: w - 0.32, h: 0.25, fontSize: 9, color: C.muted, fontFace: 'Inter' });
      }
    });
  }

  function addStyledTable(slide, x, y, w, rows, colW, fontSize = 9.8) {
    const formatted = rows.map((r, rIdx) =>
      r.map((cell) => ({
        text: String(cell.text ?? cell),
        options: {
          fill: { color: rIdx === 0 ? C.inset : rIdx % 2 === 1 ? C.card : '0D1322' },
          color: cell.color || (rIdx === 0 ? C.text : C.body),
          bold: rIdx === 0 || !!cell.bold,
          fontSize,
          fontFace: 'Inter',
          valign: 'middle',
          margin: [4, 6, 4, 6],
        },
      }))
    );
    slide.addTable(formatted, { x, y, w, colW, border: { type: 'solid', color: C.border, pt: 0.75 }, autoPage: false });
  }

  function addTeamPills(slide, x, y) {
    slide.addShape(pptx.ShapeType.roundRect, { x, y, w: 9.8, h: 0.5, fill: { color: C.card }, line: { color: C.border, width: 1 }, rectRadius: 0.25 });
    slide.addText('EQUIPE:', { x: x + 0.18, y: y + 0.12, w: 0.85, h: 0.26, fontSize: 8.8, bold: true, color: C.muted, fontFace: 'Inter' });
    const cols = ['38BDF8', '10B981', 'FF6B00', 'A78BFA'];
    TEAM_MEMBERS.forEach((m, i) => {
      const mx = x + 1.08 + i * 2.18;
      slide.addShape(pptx.ShapeType.ellipse, { x: mx, y: y + 0.1, w: 0.29, h: 0.29, fill: { color: C.inset }, line: { color: cols[i], width: 1.2 } });
      slide.addText(m.init, { x: mx, y: y + 0.11, w: 0.29, h: 0.26, fontSize: 8, bold: true, color: cols[i], align: 'center', fontFace: 'Plus Jakarta Sans' });
      slide.addText(m.name, { x: mx + 0.34, y: y + 0.11, w: 1.78, h: 0.26, fontSize: 10.5, bold: true, color: C.text, fontFace: 'Inter' });
    });
  }

  // Slide 01
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[0]);
    s.addText('DEFESA ACADÊMICA & ARQUITETURA DE NEGÓCIOS • POÇOS DE CALDAS / MG • 2026', { x: 0.6, y: 0.55, w: 9.5, h: 0.3, fontSize: 9.5, bold: true, color: 'FF8A3D', fontFace: 'Inter' });
    s.addText('VERSÃO AUDITADA v2.36.0', { x: 10.6, y: 0.55, w: 2.1, h: 0.3, fontSize: 9.5, bold: true, color: C.muted, align: 'right', fontFace: 'Consolas' });
    if (fs.existsSync(LOGO_PNG_PATH)) s.addImage({ path: LOGO_PNG_PATH, x: 0.6, y: 1.45, w: 1.6, h: 1.6 });
    s.addText('DESPERRENGUE', { x: 2.5, y: 1.38, w: 10.2, h: 0.85, fontSize: 44, bold: true, color: C.white, fontFace: 'Plus Jakarta Sans' });
    s.addText('Ecossistema Multi-Modo de Serviços Residenciais com Smart Split (0% Peças), Custódia em 3 Camadas e KYC Biométrico Zero-Trust', { x: 2.5, y: 2.24, w: 10.1, h: 0.85, fontSize: 16, color: C.body, fontFace: 'Inter' });
    addTeamPills(s, 2.5, 3.22);
    addKpiRow(s, 4.95, [
      { val: 'R$ 0,00', lbl: 'Custo Marginal KYC On-Device', sub: 'Liveness 3D + OCR + dHash local', color: C.emerald },
      { val: '0% Peças', lbl: 'Anti-Bypass Smart Split', sub: '12%–15% apenas s/ Mão de Obra', color: C.orange },
      { val: '9,65×', lbl: 'Relação LTV / CAC', sub: 'Break-Even M3 • ROI +124,2%', color: C.blue },
      { val: '826+', lbl: 'Testes Automatizados', sub: '762+ Flutter • 64 Python • 622 SQL', color: C.amber },
    ]);
  }

  // Slide 02
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[1]);
    const acts = [
      { n: '01', t: 'SLIDES 03–07', h: 'Contexto & Propósito', c: C.orange, b: '› Introdução (3 Patologias)\n› Motivação (Pesquisa N=46)\n› Objetivos Geral & Específicos\n› Público-Alvo & TAM/SAM/SOM\n› Missão, Visão e Valores' },
      { n: '02', t: 'SLIDES 08–10', h: 'Valor & Negócios', c: C.emerald, b: '› Proposta de Valor Bilateral\n› Lean Canvas (9 Blocos)\n› Unit Economics (9,65×)\n› Fluxo de Caixa Ano 1\n› Balanced Scorecard (BSC)' },
      { n: '03', t: 'SLIDES 11–14', h: 'Finanças & Tributo', c: C.amber, b: '› Modelo de Precificação\n› Cenário Lean (MVP)\n› Cenário Ideal (Escala)\n› Enquadramento Tributário\n› CPC 47 & Anexo III (6%)' },
      { n: '04', t: 'SLIDES 15–20', h: 'Especificação & UML', c: C.blue, b: '› Especificação do Projeto\n› Personas (3 Arquetípicas)\n› Histórias do Usuário (US)\n› Requisitos RF & RNF (ISO)\n› Diagrama de Caso de Uso' },
      { n: '05', t: 'SLIDES 21–24', h: 'Arquitetura & Prova', c: C.purple, b: '› Arquitetura 4 Camadas\n› Backend, Frontend & APIs\n› Ferramentas & Red Team\n› Qualidade & Roadmap\n› Live Demo & Arguição' },
    ];
    s.addShape(pptx.ShapeType.line, { x: 1.6, y: 1.62, w: 10.1, h: 0, line: { color: C.border, width: 1.8 } });
    acts.forEach((a, i) => {
      const cx = 0.55 + i * 2.48;
      s.addShape(pptx.ShapeType.ellipse, { x: cx + 0.92, y: 1.38, w: 0.48, h: 0.48, fill: { color: C.inset }, line: { color: a.c, width: 2 } });
      s.addText(a.n, { x: cx + 0.92, y: 1.43, w: 0.48, h: 0.36, fontSize: 11, bold: true, color: a.c, align: 'center', fontFace: 'Plus Jakarta Sans' });
      addGlassCard(s, cx, 2.02, 2.31, 3.85, a.h, a.b, { badge: a.t, accent: a.c, fontSize: 10.2 });
    });
    addGlassCard(s, 0.55, 6.06, 12.23, 0.78, null, 'Tese da Apresentação: Cada conceito de negócio deste trabalho está ligado a uma invariante matemática/fiscal e a um módulo auditável em código real.', { accent: C.orange, fontSize: 11 });
  }

  // Slide 03
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[2]);
    addGlassCard(s, 0.55, 1.4, 3.92, 3.12, 'Seleção Adversa (Akerlof)', 'Ausência de verificação biométrica e documental bilateral impede distinguir bons técnicos de agentes oportunistas.\n\nVenda de moedas pune quem trabalha.', { badge: 'PATOLOGIA 1 • PRÉ-CONTRATO', accent: C.crimson, fontSize: 10.8 });
    addGlassCard(s, 4.70, 1.4, 3.92, 3.12, 'Evasão por Bitributação', 'Apps legados cobram 20%–30% sobre o valor bruto total, incluindo peças compradas pelo técnico.\n\nConfisca até 50% da mão de obra e força o bypass.', { badge: 'PATOLOGIA 2 • TRANSAÇÃO', accent: C.amber, fontSize: 10.8 });
    addGlassCard(s, 8.85, 1.4, 3.93, 3.12, 'Risco Moral & Apagão', 'Pagamento direto sem custódia desampara o morador diante de vícios ocultos após a saída do técnico.\n\nZero memória predial (ABNT NBR 5674).', { badge: 'PATOLOGIA 3 • PÓS-SERVIÇO', accent: C.purple, fontSize: 10.8 });
    addGlassCard(s, 0.55, 4.76, 12.23, 2.05, 'Tese Central: 3 Pilares Arquiteturais Integrados', '1. Smart Split Assimétrico: 0% de taxa sobre peças fiscais e orçamento 100% gratuito.\n2. Garantia em 3 Camadas: Custódia PIN 4 dígitos + SLA 6h/24h + 2º especialista via Pool 1,5% e Clawback.\n3. KYC 3D & Passaporte ABNT NBR 5674: Liveness/OCR a R$ 0,00 + Laudo predial SHA-256.', { badge: 'SOLUÇÃO DESPERRENGUE', accent: C.emerald, fontSize: 11 });
  }

  // Slide 04 (SVG 2x Chart + 3 Cards)
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[3]);
    addGlassCard(s, 0.55, 1.38, 7.6, 5.45, 'Dados Auditados de Campo (N = 46 Entrevistados)', null);
    s.addImage({ path: imgMap.survey, x: 0.72, y: 1.92, w: 7.26, h: 4.68 });
    addGlassCard(s, 8.38, 1.38, 4.4, 1.7, '96,4% na Informalidade', '27 de 28 moradores usam indicação (78,6%) ou WhatsApp (17,9%). Apenas 3,6% usam apps legados.', { accent: C.crimson, titleColor: 'F87171', fontSize: 10.5 });
    addGlassCard(s, 8.38, 3.25, 4.4, 1.7, '100% Rejeitam Moedas', '18 de 18 técnicos recusam pagar adiantado por leads sem garantia de fechamento (55,6% renda principal).', { accent: C.orange, titleColor: 'FF8A3D', fontSize: 10.5 });
    addGlassCard(s, 8.38, 5.12, 4.4, 1.7, '91,3% Adesão Validada', '42 de 46 respondentes validaram o app mediante KYC biométrico, Escrow PIN e taxa 0% sobre peças.', { accent: C.emerald, titleColor: '34D399', fontSize: 10.5 });
  }

  // Slide 05
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[4]);
    addGlassCard(s, 0.55, 1.38, 12.23, 1.5, null, 'Desenvolver e validar uma plataforma digital multi-modo segura, financeiramente justa e atuarialmente autossustentável para intermediação de serviços residenciais e emergenciais, erradicando a venda de leads, a evasão por bitributação de peças e o risco moral pós-serviço.', { badge: 'OBJETIVO GERAL', accent: C.orange, fontSize: 12.2 });
    const oes = [
      { id: 'OE-01', t: 'KYC Bilateral R$ 0', d: 'Validar CPF Mod-11, Liveness 3D e OCR ID-1 on-device sem bureaus.', c: C.emerald },
      { id: 'OE-02', t: 'Smart Split Anti-Bypass', d: '0% sobre peças fiscais e 12%–15% apenas sobre mão de obra.', c: C.blue },
      { id: 'OE-03', t: 'Garantia 3 Camadas', d: 'Custódia PIN, reserva D+2/5/7, Fundo 1,5% e Clawback SLA 6h/24h.', c: C.amber },
      { id: 'OE-04', t: 'Privacidade Zero-Trust', d: 'Geo-Lock HMAC 500–800m até 00:00 SP + strip EXIF automático.', c: C.purple },
      { id: 'OE-05', t: 'Passaporte & CEO', d: 'PDF SHA-256 (NBR 5674) e governança CPC 47 em app CEO isolado.', c: C.orange },
    ];
    oes.forEach((o, i) => addGlassCard(s, 0.55 + i * 2.48, 3.12, 2.31, 3.65, o.t, o.d, { badge: o.id, accent: o.c, fontSize: 10.8 }));
  }

  // Slide 06 (SVG 2x TAM/SAM/SOM)
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[5]);
    addGlassCard(s, 0.55, 1.38, 5.55, 1.72, 'Moradores e Síndicos (Demanda B2C)', 'Proprietários e locatários urbanos (25–55 anos) com Pix e smartphone que buscam reparos de urgência (<60s) ou preventivos com garantia real.', { badge: '1. DEMANDA B2C', accent: C.orange, fontSize: 10.3 });
    addGlassCard(s, 0.55, 3.25, 5.55, 1.72, 'Técnicos Autônomos & MEIs (33 Categorias)', 'Eletricistas NR-10, encanadores, HVAC, chaveiros e montadores (base de 15,7M MEIs no Brasil) saturados de comprar moedas.', { badge: '2. OFERTA B2C', accent: C.blue, fontSize: 10.3 });
    addGlassCard(s, 0.55, 5.12, 5.55, 1.72, 'Imobiliárias, Condomínios & Seguradoras (B2B)', 'Vistorias de locação (Lei 8.245/91), portaria biométrica e auditoria preventiva via Passaporte ABNT NBR 5674.', { badge: '3. INSTITUCIONAL B2B', accent: C.emerald, fontSize: 10.3 });
    addGlassCard(s, 6.32, 1.38, 6.46, 5.46, 'Dimensionamento Econométrico Top-Down & Bottom-Up', null);
    s.addImage({ path: imgMap.tam, x: 6.48, y: 1.92, w: 6.14, h: 4.65 });
  }

  // Slide 07
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[6]);
    addGlassCard(s, 0.55, 1.38, 6.0, 2.75, '“Proteger o patrimônio das famílias e dignificar o autônomo.”', 'Democratizar e blindar a contratação de serviços residenciais no Brasil por custódia financeira, biometria ativa e certificação ABNT NBR 5674, sem venda de leads nem taxa sobre peças.', { badge: 'MISSÃO INSTITUCIONAL', accent: C.orange, fontSize: 11 });
    addGlassCard(s, 6.78, 1.38, 6.0, 2.75, '“Infraestrutura padrão de manutenção na América Latina.”', 'Consolidar-se como padrão tecnológico e financeiro do setor, erradicando a venda de moedas e consolidando o Passaporte do Imóvel em imobiliárias e seguradoras.', { badge: 'VISÃO DE FUTURO', accent: C.blue, fontSize: 11 });
    [
      { id: 'VALOR 01 • ODS 8', t: 'Justiça Econômica', d: 'Orçamento grátis, 0% em peças e pagamento garantido por custódia.', c: C.emerald },
      { id: 'VALOR 02 • ODS 16', t: 'Segurança Zero-Trust', d: 'KYC 3D bilateral, Geo-Lock HMAC e proteção anti-coação no lar.', c: C.blue },
      { id: 'VALOR 03 • ODS 9', t: 'Solvência Contábil', d: 'Livros-razão append-only em centavos BIGINT e reserva 1,5%.', c: C.amber },
      { id: 'VALOR 04 • ODS 11', t: 'Memória & Fluidez', d: 'Prontuário ABNT NBR 5674 + UX 120 FPS acessível por voz.', c: C.purple },
    ].forEach((v, i) => addGlassCard(s, 0.55 + i * 3.1, 4.35, 2.93, 2.48, v.t, v.d, { badge: v.id, accent: v.c, fontSize: 10.3 }));
  }

  // Slide 08
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[7]);
    addGlassCard(s, 0.55, 1.38, 6.0, 3.25, 'Para o Cliente Residencial (Morador)', '• Segurança Auditada na Porta: KYC 3D bilateral e Score RTS.\n• Triagem por Voz <60s + Endereço oculto até 00:00 SP.\n• Risco Zero pós-Serviço: PIN 4 dígitos + Garantia 90d (3 Camadas).\n• Passaporte Oficial do Imóvel em PDF SHA-256 (ABNT NBR 5674).', { badge: 'VALOR B2C — DEMANDA', accent: C.orange, fontSize: 10.6 });
    addGlassCard(s, 6.78, 1.38, 6.0, 3.25, 'Para o Profissional Técnico (33 Categorias)', '• Zero Compra de Moedas: Orçamentos e visitas 100% gratuitos.\n• 0,0% de Taxa sobre Peças: Reembolso integral de materiais c/ NF-e.\n• Recebimento Garantido (Escrow): Zero risco de calote.\n• Mérito vira Liquidez: RTS ≥ 85 libera saque PIX D+0 / D+2.', { badge: 'VALOR B2C — OFERTA', accent: C.blue, fontSize: 10.6 });
    addStyledTable(s, 0.55, 4.82, 12.23, [
      ['Critério Estratégico', { text: 'Desperrengue (v2.36)', color: '34D399' }, 'Apps de Moedas (Legado)', 'WhatsApp / Boca a Boca'],
      ['Custo por Orçamento', { text: '✓ R$ 0,00 (Grátis)', color: '34D399', bold: true }, { text: '✕ Pago por lead sem garantia', color: 'F87171' }, 'Grátis (sem demanda ativa)'],
      ['Taxa s/ Peças & Materiais', { text: '✓ 0,0% (Isento c/ NF-e)', color: '34D399', bold: true }, { text: '✕ 20%–30% s/ valor total', color: 'F87171' }, '0% (sem custódia)'],
      ['Garantia & Biometria 3D', { text: '✓ 90d (3 Camadas) + KYC', color: '34D399', bold: true }, { text: '✕ Inexistente pós-contato', color: 'F87171' }, { text: '✕ Nenhuma proteção', color: 'F87171' }],
    ], [3.0, 3.1, 3.1, 3.03], 10);
  }

  // Slide 09
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[8]);
    addGlassCard(s, 0.55, 1.35, 2.32, 3.6, '1. PROBLEMA', '• Moedas sem garantia.\n• Risco domiciliar s/ KYC.\n• Taxa linear s/ peças força bypass.\n• Sem garantia oculta nem laudo ABNT.', { accent: C.crimson, titleColor: 'F87171', fontSize: 9.7 });
    addGlassCard(s, 3.02, 1.35, 2.32, 1.74, '4. SOLUÇÃO', '• Radar O(log N+K) <60s.\n• Liveness 3D + ISO ID-1.\n• Smart Escrow + PIN 4d.\n• Passaporte SHA-256.', { accent: C.blue, titleColor: '7DD3FC', fontSize: 9.4 });
    addGlassCard(s, 3.02, 3.21, 2.32, 1.74, '8. MÉTRICAS-CHAVE', '• GMV & ICA ≥ 1,5×.\n• SLA SOS <60s.\n• LTV/CAC 9,65× | 1,2 OS.', { accent: C.purple, titleColor: 'C4B5FD', fontSize: 9.4 });
    addGlassCard(s, 5.49, 1.35, 2.35, 3.6, '3. PROPOSTA ÚNICA', 'Cliente: Técnico 3D em <60s, PIN 4d, Garantia 3 Camadas e ABNT.\n\nTécnico: Orçamento R$ 0, 0% peças e PIX em custódia.', { accent: C.emerald, titleColor: '34D399', fontSize: 9.7 });
    addGlassCard(s, 7.99, 1.35, 2.32, 1.74, '9. VANTAGEM INJUSTA', '• KYC R$ 0,00 (Edge).\n• Pool 1,5% (67 OS).\n• 14 travas + dHash O(1).\n• Lock-in histórico imóvel.', { accent: C.amber, titleColor: 'FBBF24', fontSize: 9.4 });
    addGlassCard(s, 7.99, 3.21, 2.32, 1.74, '5. CANAIS', '• Loop viral Passaporte.\n• Condomínios & Imob.\n• Play/App Store & PWA.', { accent: C.blue, titleColor: '7DD3FC', fontSize: 9.4 });
    addGlassCard(s, 10.46, 1.35, 2.32, 3.6, '2. SEGMENTOS', '• B2C Demanda: Moradores e síndicos.\n• B2C Oferta: MEIs (33 cat.).\n• B2B: Imobiliárias e Seguradoras.', { accent: C.orange, titleColor: 'FF8A3D', fontSize: 9.7 });
    addGlassCard(s, 0.55, 5.12, 6.0, 1.72, '7. ESTRUTURA DE CUSTOS', 'KYC/OCR R$ 0,00 (economiza R$ 2,50–6,80/usuário) • Supabase + Resend R$ 140/mês • Gateway 1,5% GMV • Simples Anexo III (6%) • CAC R$ 42 • Break-Even Mês 3 (40 OS).', { accent: C.amber, titleColor: 'FBBF24', fontSize: 9.8 });
    addGlassCard(s, 6.78, 5.12, 6.0, 1.72, '6. FONTES DE RECEITA', '1) Take Rate 12%–15% só s/ Mão de Obra (0% peças; 13,5% líq. + 1,5% Fundo) • 2) Prêmio SOS <60s • 3) SaaS B2B Passaporte ABNT + Float 100% CDI (Escrow D+5/D+7).', { accent: C.emerald, titleColor: '34D399', fontSize: 9.8 });
  }

  // Slide 10 (SVG 2x Cash Flow)
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[9]);
    addKpiRow(s, 1.34, [
      { val: '9,65×', lbl: 'LTV / CAC (Base Madura)', sub: 'LTV R$ 405,40 • CAC R$ 42', color: C.emerald },
      { val: 'Mês 3', lbl: 'Break-Even Operacional', sub: '40 OS/mês (+R$ 104,16)', color: C.orange },
      { val: '+124,2%', lbl: 'ROI Ano 1 (Conservador)', sub: 'Seed R$ 2,5k → M12 R$ 5.605', color: C.blue },
      { val: '78,6%', lbl: 'Margem Pós-Impostos', sub: '1.445 OS • GMV R$ 260,1k', color: C.amber },
    ]);
    addGlassCard(s, 0.55, 2.78, 7.35, 4.08, 'Fluxo de Caixa Mensal M1–M12 (Cenário Conservador)', null);
    s.addImage({ path: imgMap.cashflow, x: 0.72, y: 3.28, w: 7.02, h: 3.4 });
    addGlassCard(s, 8.12, 2.78, 4.66, 4.08, 'Balanced Scorecard (BSC)', '1. Financeira: Cobertura Pool ICA ≥ 1,50×; Perda líq. ≤ 0,25%; Margem 13,5% MO.\n\n2. Clientes: SLA SOS <60s; Resolução Camada 1 ≥ 75%; PIN ≥ 80%.\n\n3. Processos: Busca BBox <12ms; Bloqueio foto falsa 100%; 0 Deadlocks.\n\n4. Aprendizado: KYC R$ 0,00; UI 120 Hz (≤8,33ms); 826+ testes CI/CD.', { accent: C.blue, titleColor: '7DD3FC', fontSize: 10.3 });
  }

  // Slide 11 (SVG 2x Smart Split)
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[10]);
    addGlassCard(s, 0.55, 1.38, 12.23, 2.2, null, null);
    s.addImage({ path: imgMap.split, x: 0.72, y: 1.5, w: 11.88, h: 1.94 });
    addGlassCard(s, 0.55, 3.78, 3.92, 3.04, 'Take Rate Assimétrico + SOS', '12% a 15% apenas sobre Mão de Obra (13,5% Receita + 1,5% Fundo).\n\n0,0% sobre peças c/ NF-e 44d (teto recibo MEI R$ 150) + Prêmio conveniência SOS (<60s).', { badge: 'MOTOR 1 • B2C', accent: C.emerald, fontSize: 10.6 });
    addGlassCard(s, 4.70, 3.78, 3.92, 3.04, 'Passaporte ABNT NBR 5674', 'Licenciamento B2B para imobiliárias (vistoria de locação Lei 8.245/91) e convênios com seguradoras.\n\nAuditoria de Score de Vistoria (0–100) e redução de sinistralidade.', { badge: 'MOTOR 2 • SAAS B2B', accent: C.blue, fontSize: 10.6 });
    addGlassCard(s, 8.85, 3.78, 3.93, 3.04, 'Float & Equilíbrio Atuarial', 'Rendimento 100% CDI sobre custódia Escrow (24h) e Reserva D+2/5/7 + antecipação opcional.\n\nPonto de equilíbrio do Fundo (1,5%): 1 / 0,015 = 67 OS por sinistro integral.', { badge: 'MOTOR 3 • FINTECH', accent: C.amber, fontSize: 10.6 });
  }

  // Slide 12: Cenário Lean (c/ os 4 integrantes)
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[11]);
    addGlassCard(s, 0.55, 1.38, 6.0, 5.42, 'Estrutura de Custos & Equipe Enxuta', `• Equipe (Sweat Equity): 4 fundadores (${TEAM_INLINE}) + IA, sem pró-labore inicial.\n\n• Pré-CNPJ (Hoje): Operação SANDBOX_PRE_CNPJ a custo fixo R$ 0,00.\n\n• OPEX Inicial (M1–M6): R$ 400 a R$ 800/mês (Supabase + Resend R$ 140 • Contabilidade R$ 160 • Ads R$ 300–500; taxa lojas R$ 690 M1).\n\n• KYC Edge Tier-0: 100% on-device (R$ 0,00/usuário; economiza R$ 2,50–6,80/cadastro).\n\n• Pagamentos: Asaas / Inter API PJ sem mensalidade fixa.`, { badge: 'CENÁRIO LEAN (MVP)', accent: C.emerald, fontSize: 10.7 });
    addGlassCard(s, 6.78, 1.38, 6.0, 5.42, 'Experimentos Lean & Tração Ano 1', '1. Customer Discovery (N=46): Validação bilateral das dores reais antes de gastar verba.\n\n2. Smoke Test + Concierge / Mágico de Oz: Captação em condomínios de Poços de Caldas/MG.\n\n3. Protótipo Real de Produção (v2.36.0): App Flutter, PostgreSQL e kyc_engine funcionais em campo.\n\n4. Rampa Conservadora: Seed R$ 2.500 → Break-Even Mês 3 (40 OS) → Payback Mês 6 → Saldo M12 R$ 5.605,54 (+124,2% ROI).', { badge: 'VALIDAÇÃO & RAMPA', accent: C.orange, fontSize: 10.7 });
  }

  // Slide 13: Cenário Ideal
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[12]);
    addGlassCard(s, 0.55, 1.38, 3.92, 1.65, 'Squad Multidisciplinar', 'Mobile Flutter, Backend/IA, Sucesso do Cliente/Mediação, Fraude/KYC e Growth B2C/B2B.', { accent: C.blue, titleColor: '7DD3FC', fontSize: 10.3 });
    addGlassCard(s, 4.70, 1.38, 3.92, 1.65, 'Infra & KYC 3 Níveis', 'Supabase Enterprise / AWS + Edge Tier-0 → Gemini Argon → SERPRO mTLS & VIO ICP-Brasil.', { accent: C.emerald, titleColor: '34D399', fontSize: 10.3 });
    addGlassCard(s, 8.85, 1.38, 3.93, 1.65, 'Expansão & Meta SOM', 'SaaS B2B Imobiliárias/Seguradoras + Open Finance PIX → 25 clusters / R$ 45,6 Mi/ano GMV.', { accent: C.amber, titleColor: 'FBBF24', fontSize: 10.3 });
    addStyledTable(s, 0.55, 3.22, 12.23, [
      ['Dimensão Operacional', { text: 'Cenário Lean (Validação / Ano 1)', color: '34D399' }, { text: 'Cenário Ideal (Tração & Escala Nacional)', color: '7DD3FC' }],
      ['Equipe', '4 Fundadores (Sweat Equity + IA)', 'Squad completa (Eng., CS/Mediação, KYC, Growth)'],
      ['Infraestrutura', 'Supabase Pro + Resend (R$ 140/mês) • Pré-CNPJ R$ 0', 'Supabase Enterprise / AWS multi-região + Observabilidade 24/7'],
      ['KYC & Antifraude', 'On-Device Tier-0 (R$ 0,00) + travas SQL', 'Funil 3 Níveis: Edge → Argon → SERPRO mTLS & VIO ICP-Brasil'],
      ['Pagamentos & Split', 'Sandbox → Asaas / Inter PJ API (sem mensalidade)', 'Split bancário tempo real + Open Finance / PIX Automático'],
      ['OPEX Mensal & Escala', { text: 'R$ 400–800/mês • 1.445 OS/ano (GMV R$ 260,1k)', color: '34D399', bold: true }, { text: 'R$ 50k–150k+/mês • 25 clusters (GMV R$ 45,6 Mi/ano)', color: '7DD3FC', bold: true }],
    ], [2.6, 4.8, 4.83], 9.9);
  }

  // Slide 14: Tributário
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[13]);
    addGlassCard(s, 0.55, 1.38, 6.0, 2.9, 'Estrutura Societária & Fiscal', '• Natureza: SLU (206-2) ME, capital R$ 2.000, proteção patrimonial Art. 49-A CC (vedado MEI/EI).\n• CNAEs: 6319-4/00 (Portais Internet) + 8211-3/00 (Apoio Adm.). Proibidos CNAEs de obras ou banco.\n• Simples Anexo III (6,00% até R$ 180k comissões = R$ 1,33M GMV), blindado pelo Fator R ≥ 28%.\n• ISSQN (LC 116/03, 10.05): NFS-e apenas s/ comissão.', { badge: 'SLU POÇOS DE CALDAS / MG', accent: C.amber, fontSize: 10.1 });
    addGlassCard(s, 6.78, 1.38, 6.0, 2.9, 'Segregação CPC 47 / IFRS 15 (Agente)', '• 85% Mão de Obra do Técnico: Passivo de repasse por mandato (Art. 653 CC) → 0% DAS na plataforma.\n• 100% Peças c/ NF-e 44d: Mero reembolso → 0% DAS.\n• 1,5% Fundo Garantidor (90d): Provisão fiduciária.\n• 13,5% Comissão: Única Receita Tributável; lucros líquidos distribuídos com isenção de IRPF.', { badge: 'AGENTE VS. PRINCIPAL', accent: C.emerald, fontSize: 10.1 });
    addStyledTable(s, 0.55, 4.48, 12.23, [
      ['Simulação Fiscal (OS R$ 500 = R$ 300 MO + R$ 200 Peças)', { text: 'Modelo Ingênuo (GMV R$ 500)', color: 'F87171' }, { text: 'Smart Split + CPC 47 (R$ 45)', color: '34D399' }, 'Ganho Real'],
      ['Base de Cálculo Tributável', 'R$ 500,00 (100% GMV)', { text: 'R$ 45,00 (Comissão MO)', color: '34D399', bold: true }, { text: '-91,0% na Base', color: '34D399', bold: true }],
      ['Imposto DAS Anexo III (ref. 11,33% / 6% init.)', 'R$ 56,65 (11,33%)', { text: 'R$ 5,10 (ou R$ 2,70 a 6%)', color: '34D399', bold: true }, { text: 'Economia R$ 51,55/OS', color: '34D399', bold: true }],
      ['Resultado Pós-Impostos e Pós-Fundo', { text: '-R$ 16,15 (PREJUÍZO)', color: 'F87171', bold: true }, { text: '+R$ 35,40 (78,6% margem)', color: '34D399', bold: true }, { text: 'Viabiliza operação', color: '34D399', bold: true }],
    ], [4.1, 2.7, 2.9, 2.53], 9.9);
  }

  // Slide 15: Especificação
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[14]);
    addGlassCard(s, 0.55, 1.38, 3.92, 3.25, 'Núcleo Operacional', '• Perfil Dual-Role Unificado (1 conta alterna Cliente ↔ Profissional herdando +30 pts RTS).\n• 33 Categorias Duotone + Triagem por Voz (<60s) e contenção.\n• Radar O(log N+K) + Mapa full-screen + Cascata 5 degraus.', { badge: 'MULTI-MODO & RADAR', accent: C.orange, fontSize: 10.3 });
    addGlassCard(s, 4.70, 1.38, 3.92, 3.25, 'Custódia & Garantia 90d', '• Camada 1: 100% Escrow; libera via PIN 4 dígitos ou 24h → maturação D+2 / D+5 / D+7.\n• Camada 2: 4ª aba Em Mediação c/ comparador triplo e SLA 6h/24h.\n• Camada 3: Pool 1,5% + 2º especialista cego + Clawback First.', { badge: '3 CAMADAS & ESCROW', accent: C.emerald, fontSize: 10.3 });
    addGlassCard(s, 8.85, 1.38, 3.93, 3.25, 'Patrimônio, Geo & CEO', '• Geo-Privacy Lock HMAC (500–800m) até 00:00 SP do dia.\n• Passaporte ABNT NBR 5674 em PDF SHA-256 + 112 Medalhas.\n• Dual-APK CEO isolado c/ cofre monocrático e pacote CPC 47.', { badge: 'PRIVACIDADE & ABNT', accent: C.blue, fontSize: 10.3 });
    addGlassCard(s, 0.55, 4.85, 12.23, 1.98, 'Catálogo das 32 Regras de Negócio Normativas Auditadas', '• RN-CAM-01..03: Custódia 3 Camadas, Carve-Out 1,5% & Clawback     • RN-AF-01..14: Bloqueio 6 vetores fraude (dHash, Grafo, -15% conluio)\n• RN-MZ-01..05: Cold-Start D+7, Score RTS O(1) & Cooldown 24h       • RN-KYC-01..06: CPF Mod-11, Liveness Oval, ISO ID-1 & Match 128-D\n• RN-GEO-01..04: 4 fases temporais (America/Sao_Paulo) & Strip EXIF automático', { accent: C.purple, titleColor: 'C4B5FD', fontSize: 10.3 });
  }

  // Slide 16: Personas
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[15]);
    addGlassCard(s, 0.55, 1.38, 3.92, 5.44, 'P-01 • Mariana, 34 anos', 'Analista sênior, mora em apartamento urbano.\n\nDORES CRÍTICAS:\n• Medo de receber desconhecidos sem triagem biométrica.\n• Desamparo diante de vícios ocultos pós-Pix.\n• Falta de laudos p/ imobiliária (Lei 8.245/91).\n\nGANHOS NO APP:\nVoz <60s, Geo-Lock até 00:00 SP, PIN 4 dígitos e Passaporte ABNT.', { badge: 'CLIENTE / MORADORA', accent: C.orange, fontSize: 10.3 });
    addGlassCard(s, 4.70, 1.38, 3.92, 5.44, 'P-02 • Carlos Eduardo, 38 anos', 'Eletricista NR-10 / HVAC, 12 anos exp., MEI.\n\nDORES CRÍTICAS:\n• Comprar moedas sem certeza de retorno.\n• Perder 20%–30% de taxa sobre peças.\n• Deslocar sem garantia de pagamento.\n\nGANHOS NO APP:\nOrçamento R$ 0, 0% taxa em peças c/ NF-e, Escrow 100% e PIX D+0 por mérito RTS.', { badge: 'PROFISSIONAL TÉCNICO', accent: C.blue, fontSize: 10.3 });
    addGlassCard(s, 8.85, 1.38, 3.93, 5.44, 'P-03 • Motor Autônomo & CEO', 'Auditoria zero-trust + Cockpit Soberano.\n\nDESAFIOS CRÍTICOS:\n• Escalar KYC sem custo de R$ 2,50–6,80/cadastro.\n• Bloquear conluio triplo, foto falsa e Fake GPS.\n• Segregar receita tributável CPC 47.\n\nGANHOS NO SISTEMA:\nKYC Edge R$ 0, dHash O(1), Grafo Zero-Vínculo, SKIP LOCKED e pacote SHA-256.', { badge: 'GOVERNANÇA & CEO', accent: C.amber, fontSize: 10.3 });
  }

  // Slide 17: Histórias do Usuário
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[16]);
    addStyledTable(s, 0.55, 1.38, 12.23, [
      ['ID', 'Persona', 'Eu quero... (Ação Sistêmica)', 'Para que... (Valor Entregue)', 'Regra / Épico'],
      [{ text: 'US-01', color: '34D399', bold: true }, 'Usuário Unif.', 'Fazer onboarding c/ CPF Mod-11, Liveness 3D, Scanner ID-1 e alternar papéis', 'Contratar ou trabalhar em conta única sem refazer KYC', 'RN-KYC-01..06'],
      [{ text: 'US-02', color: 'FF8A3D', bold: true }, 'Cliente', 'Abrir chamado por voz (<60s) com strip EXIF e máscara espacial HMAC', 'Receber socorro rápido sem expor endereço antes do dia', 'RF-06 / RN-GEO'],
      [{ text: 'US-03', color: '7DD3FC', bold: true }, 'Profissional', 'Enviar orçamentos grátis segregando Mão de Obra e Peças fiscais (0%)', 'Não pagar moedas nem perder margem sobre materiais', 'RF-13 / RF-17'],
      [{ text: 'US-04', color: '7DD3FC', bold: true }, 'Profissional', 'Registrar fotos Antes/Depois via câmera traseira c/ GPS e dHash', 'Provar execução real no local e liberar pagamento', 'RN-AF-03 / 04'],
      [{ text: 'US-05', color: 'FF8A3D', bold: true }, 'Cliente', 'Aprovar via PIN 4 dígitos ou abrir 4ª aba Mediação (24h / 90d garantia)', 'Liberar custódia seguro ou acionar 2º especialista grátis', 'RN-CAM-01..03'],
      [{ text: 'US-06', color: '34D399', bold: true }, 'Cliente', 'Exportar Passaporte ABNT NBR 5674 (SHA-256) ou excluir dados LGPD', 'Comprovar histórico do imóvel e exercer controle LGPD', 'RF-04 / RF-29'],
      [{ text: 'US-07', color: 'FBBF24', bold: true }, 'CEO / Admin', 'Auditar DRE CPC 47, tesouraria e alertas no app isolado CEO', 'Gerir operação real sem expor painel no APK público', 'ADR-0023 / RF-35'],
    ], [0.85, 1.5, 4.15, 3.85, 1.88], 9.7);
  }

  // Slide 18: Requisitos Funcionais
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[17]);
    const rfs = [
      { id: 'RF-01 a RF-05', t: 'Identidade & LGPD', d: 'Auth PKCE + OTP; Perfil Dual-Mode c/ herança KYC; Exclusão seletiva c/ dossiê PDF prévio.', c: C.emerald },
      { id: 'RF-06 a RF-11', t: 'Jornada Cliente', d: 'Abertura por Voz/SOS (<60s); 33 Categorias Duotone; Strip EXIF; Comparação; Mapa OSRM 100%.', c: C.orange },
      { id: 'RF-12 a RF-16', t: 'Jornada Profissional', d: 'Radar + Cascata 5 degraus; Orçamento gratuito; Agenda protegida; Carteira PIX; Vitrine RTS.', c: C.blue },
      { id: 'RF-17 a RF-20', t: 'Smart Split & SEFAZ', d: 'Segregação MO vs Peças (0%); Leitura NF-e 44d anti-replay; Re-checagem 26h; Teto R$ 150 MEI.', c: C.amber },
      { id: 'RF-21 a RF-24', t: 'Smart Escrow & PIN', d: 'Retenção 100% pré-serviço; GPS ≤150m; PIN 4 dígitos; Auto-release 24h; Maturação D+2/5/7.', c: C.emerald },
      { id: 'RF-25 a RF-28', t: 'Mediação 3 Camadas', d: '4ª aba Mediação; Comparador triplo; SLA 6h/24h 1º técnico; Despacho cego + Clawback.', c: C.crimson },
      { id: 'RF-29 a RF-38', t: 'Patrimônio, KYC & Geo', d: 'Passaporte ABNT PDF SHA-256; Liveness + ID-1; VIO PKCS#7; Silent Duress; Geo-Lock HMAC.', c: C.purple },
      { id: 'RF-39 a RF-42', t: 'Gamificação & CEO', d: '112 Medalhas (#CBD5E1 vs vibrantes); Reviews 48h; OTA APK segura; Cockpit CEO Dual-APK.', c: C.amber },
    ];
    rfs.forEach((r, i) => {
      const col = i % 4;
      const row = Math.floor(i / 4);
      addGlassCard(s, 0.55 + col * 3.1, 1.38 + row * 2.78, 2.93, 2.58, r.t, r.d, { badge: r.id, accent: r.c, fontSize: 10 });
    });
  }

  // Slide 19: Requisitos Não Funcionais (Monolitos)
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[18]);
    const rnfs = [
      { m: 'WCAG AA/AAA', id: 'RNF-01..05', t: 'USABILIDADE', d: '• Contraste ≥ 4,5:1 (15,6:1 AAA).\n• Zero overflow 320px a 480px.\n• Voz <60s e 0 jargões técnicos.', c: C.orange },
      { m: '120 FPS', id: 'RNF-06..10', t: 'DESEMPENHO', d: '• Frame ≤8,33ms + Isolate.run.\n• Cache RAM L1 0ms (96 MiB).\n• BBox O(log N+K) & dHash O(1).', c: C.blue },
      { m: '0 Deadlocks', id: 'RNF-11..15', t: 'CONFIABILIDADE', d: '• DAG R1<R2<R3<R4.\n• BIGINT centavos (erro float 0).\n• Idempotência UUID + rota C∞.', c: C.emerald },
      { m: 'Zero-Trust', id: 'RNF-16..20', t: 'SEGURANÇA', d: '• RLS forçado + SECURITY DEFINER.\n• Geo-Lock HMAC (500–800m).\n• Strip EXIF + AES-256-GCM + mTLS.', c: C.crimson },
      { m: 'Clean 4L', id: 'RNF-21..25', t: 'MANUTENÇÃO', d: '• 4 camadas desacopladas.\n• 0 warnings flutter analyze.\n• Dual-APK zero footprint + OTA.', c: C.purple },
    ];
    rnfs.forEach((r, i) => {
      const x = 0.55 + i * 2.48;
      addGlassCard(s, x, 1.38, 2.31, 4.44, r.m, `${r.id}\n\n${r.d}`, { badge: r.t, accent: r.c, titleColor: r.c, titleSize: 15.5, fontSize: 9.8 });
    });
    addGlassCard(s, 0.55, 6.02, 12.23, 0.8, null, 'Eficiência Econômica em Nuvem: Indexação B-Tree + Worker Isolates mantêm o custo de servidor em ~R$ 0,034 por Ordem de Serviço.', { accent: C.orange, fontSize: 10.8 });
  }

  // Slide 20: UML 2.5
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[19]);
    s.addShape(pptx.ShapeType.roundRect, { x: 0.55, y: 1.34, w: 12.23, h: 5.52, fill: { color: C.inset }, line: { color: C.border, width: 1 }, rectRadius: 0.08 });
    s.addImage({ path: imgMap.uml, x: 0.65, y: 1.42, w: 12.03, h: 5.2 });
  }

  // Slide 21: Arquitetura 4 Camadas
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[20]);
    s.addShape(pptx.ShapeType.roundRect, { x: 0.55, y: 1.34, w: 12.23, h: 5.52, fill: { color: C.inset }, line: { color: C.border, width: 1 }, rectRadius: 0.08 });
    s.addImage({ path: imgMap.arch, x: 0.65, y: 1.42, w: 12.03, h: 5.12 });
  }

  // Slide 22: APIs & Ferramentas
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[21]);
    [
      { b: '1. APIS & INTEGRAÇÕES', d: 'Asaas IP · Efí Bank · Banco Inter mTLS · SEFAZ NF-e 44d · VIO ICP-Brasil · SERPRO Datavalid · OSRM Cascata · OpenStreetMap · ViaCEP · Gemini Argon · Resend DKIM/SPF\n\nSplit PIX, validação fiscal/governamental mTLS 1.3, roteamento geográfico e SMTP.', c: C.orange },
      { b: '2. SDKs FRONT & BACKEND', d: 'Flutter 3.47 · Dart 3.13 · Riverpod 3.4 · GoRouter 18 · FlutterMap 8.3 · Google ML Kit · Speech-to-Text · PostgreSQL 17 · Deno Edge · Python 3.12 FastAPI · OpenCV / zxing\n\nUI 120 FPS, visão on-device, BaaS relacional e microsserviço criptográfico.', c: C.blue },
      { b: '3. ENGENHARIA & BUILD', d: 'VS Code · Android Studio · Gradle Kotlin · Git / GitHub · Figma Hi-Fi · Node.js 24 · pdf-lib / %PDF-1.4 · e-CNPJ A1 (.pfx) · AOT --obfuscate · ProGuard / R8\n\nPrototipação UI/UX, geração vetorial ABNT, certificação A1 e Dual-APK.', c: C.emerald },
      { b: '4. TESTES & DEVOPS CI/CD', d: 'flutter test · flutter analyze · Static Guards · PGlite + pgcrypto · 16 Smoke SQL · Pytest Async · GitHub Actions · ci.yml · beta-release.yml · OTA HTTPS\n\nRegressão automatizada multi-camada com entrega contínua OTA.', c: C.purple },
    ].forEach((col, i) => addGlassCard(s, 0.55 + i * 3.1, 1.38, 2.93, 5.42, null, col.d, { badge: col.b, accent: col.c, fontSize: 10 }));
  }

  // Slide 23: Qualidade & Roadmap
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[22]);
    addKpiRow(s, 1.36, [
      { val: '762+', lbl: 'Testes Flutter/Dart', sub: '75 arquivos • 0 warnings', color: C.emerald },
      { val: '622+', lbl: 'Asserções SQL Reais', sub: '42 migrações • 16 suítes', color: C.blue },
      { val: '64 / 64', lbl: 'Testes Python KYC', sub: 'Argon + Carbon + E2E', color: C.purple },
      { val: '23 ADRs', lbl: 'Decisões Auditadas', sub: '9 blindagens Red Team', color: C.amber },
    ]);
    addGlassCard(s, 0.55, 2.85, 6.0, 3.98, 'Concluído & Auditado (Fases 1 a 4 — 100%)', '• Fase 1 (Fundação): Perfil Dual-Role, RLS estrito, shell 480px e exclusão LGPD.\n\n• Fase 2 (UX & Patrimônio): 33 categorias, voz <60s e Passaporte ABNT SHA-256.\n\n• Fase 3 (Fintech & Geo): Smart Split, 3 Camadas, Geo-Lock HMAC e Red Team.\n\n• Fase 4 (Biometria & CEO): Liveness 3D + ID-1 + kyc_engine + Dual-APK CEO.', { badge: 'ENTREGUE EM PRODUÇÃO', accent: C.emerald, fontSize: 10.3 });
    addGlassCard(s, 6.78, 2.85, 6.0, 3.98, 'Próximos Marcos (Fase 5 — Lançamento & B2B)', '• D-30 a D+0 (Poços de Caldas): Registro SLU JUCEMG (6% Anexo III), e-CNPJ A1, Inter/Asaas produção e piloto c/ 15–25 especialistas âncora.\n\n• API Gateway B2B (2027): Verificação mTLS do Passaporte ABNT para imobiliárias e seguradoras.\n\n• NPU & Open Finance: Pré-diagnóstico visual de patologias no celular + PIX Automático Bacen.', { badge: 'EXPANSÃO 2027', accent: C.orange, fontSize: 10.3 });
  }

  // Slide 24: Encerramento (c/ os 4 nomes)
  {
    const s = pptx.addSlide();
    addChrome(s, slidesData[23]);
    if (fs.existsSync(LOGO_PNG_PATH)) s.addImage({ path: LOGO_PNG_PATH, x: 6.02, y: 0.65, w: 1.28, h: 1.28 });
    s.addText('“Justiça econômica para quem trabalha. Segurança criptográfica e garantia real para quem abre a porta de casa.”', { x: 0.9, y: 2.1, w: 11.53, h: 1.2, fontSize: 21.5, bold: true, color: C.white, align: 'center', fontFace: 'Plus Jakarta Sans' });
    addKpiRow(s, 3.55, [
      { val: '0%', lbl: 'Taxa s/ Peças & Orçamento', color: C.orange },
      { val: '3 Camadas', lbl: 'Garantia Real (90 Dias)', color: C.emerald },
      { val: '-91%', lbl: 'Base Fiscal via CPC 47', color: C.blue },
      { val: '9,65×', lbl: 'LTV/CAC & Break-Even M3', color: C.amber },
    ]);
    s.addText('PRONTO PARA LIVE DEMO DUAL-DEVICE (CLIENTE ↔ PROFISSIONAL + PASSAPORTE ABNT + COCKPIT CEO)', { x: 0.9, y: 5.2, w: 11.53, h: 0.34, fontSize: 10, bold: true, color: '34D399', align: 'center', fontFace: 'Inter' });
    addTeamPills(s, 1.76, 5.75);
  }

  await pptx.writeFile({ fileName: outPptxPath });
}

// ============================================================================
// MAIN ORCHESTRATOR
// ============================================================================

async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  const { PptxGenJS, pdfLib } = ensureTools();
  const browserExe = findBrowser();
  const fontsCss = buildEmbeddedFontsCss();
  const slides = buildSlidesData();

  const htmlOut = path.join(OUT_DIR, 'Desperrengue_Apresentacao_Banca.html');
  const pdfOut = path.join(OUT_DIR, 'Desperrengue_Apresentacao_Banca.pdf');
  const pptxOut = path.join(OUT_DIR, 'Desperrengue_Apresentacao_Banca.pptx');

  // 1. HTML (com Plus Jakarta Sans + Inter embarcadas)
  const fullHtml = generateHtmlDeck(slides, fontsCss);
  fs.writeFileSync(htmlOut, fullHtml, 'utf8');
  console.log(`[1/6] HTML interativo gerado (${slides.length} slides): ${htmlOut}`);

  // 2. Planos de fundo atmosféricos para PPTX (6 temas)
  const themes = ['theme-cover', 'theme-act1', 'theme-act2', 'theme-act3', 'theme-act4', 'theme-act5', 'theme-closing'];
  const bgMap = {};
  for (const t of themes) {
    const p = path.join(os.tmpdir(), `desp_bg_${t}.png`);
    renderAtmosphereBgPng(browserExe, fontsCss, t, p);
    bgMap[t] = p;
  }
  console.log('[2/6] Planos de fundo atmosféricos (Linear/Apple Stealth) gerados.');

  // 3. SVGs renderizados em PNG 2x com fontes oficiais embarcadas para o PPTX
  const imgMap = {
    survey: path.join(os.tmpdir(), 'desp_v2_survey_2x.png'),
    tam: path.join(os.tmpdir(), 'desp_v2_tam_2x.png'),
    cashflow: path.join(os.tmpdir(), 'desp_v2_cashflow_2x.png'),
    split: path.join(os.tmpdir(), 'desp_v2_split_2x.png'),
    uml: path.join(os.tmpdir(), 'desp_v2_uml_2x.png'),
    arch: path.join(os.tmpdir(), 'desp_v2_arch_2x.png'),
  };
  renderSvgWithFontsToPng(browserExe, fontsCss, svgSurveyChart(), 640, 358, imgMap.survey, '#0E1525');
  renderSvgWithFontsToPng(browserExe, fontsCss, svgTamSamSom(), 560, 358, imgMap.tam, '#0E1525');
  renderSvgWithFontsToPng(browserExe, fontsCss, svgCashFlowChart(), 630, 278, imgMap.cashflow, '#0E1525');
  renderSvgWithFontsToPng(browserExe, fontsCss, svgSmartSplitBar(), 1120, 156, imgMap.split, '#0E1525');
  renderSvgWithFontsToPng(browserExe, fontsCss, svgUmlUseCase(), 1160, 500, imgMap.uml, '#0B101B');
  renderSvgWithFontsToPng(browserExe, fontsCss, svgArchitectureLayers(), 1160, 492, imgMap.arch, '#0B101B');
  console.log('[3/6] Gráficos e diagramas vetoriais (PNG 2x com Jakarta+Inter) gerados.');

  // 4. PDF e validação estrita de 24 páginas
  renderHtmlToPdf(browserExe, htmlOut, pdfOut);
  const pdfBytes = fs.readFileSync(pdfOut);
  const pdfDoc = await pdfLib.PDFDocument.load(pdfBytes);
  const pageCount = pdfDoc.getPageCount();
  console.log(`[4/6] PDF 16:9 exportado: ${pdfOut} (${pageCount} páginas, ${(pdfBytes.length / 1024).toFixed(1)} KB)`);
  if (pageCount !== slides.length) {
    throw new Error(`ERRO: PDF gerou ${pageCount} páginas, esperado ${slides.length}!`);
  }

  // 5. PPTX
  await generatePptxDeck(PptxGenJS, slides, pptxOut, bgMap, imgMap);
  const pptxStat = fs.statSync(pptxOut);
  console.log(`[5/6] PPTX editável gerado: ${pptxOut} (${(pptxStat.size / 1024).toFixed(1)} KB)`);

  // 6. Screenshots de auditoria visual
  const shots = captureSlideAuditScreenshots(browserExe, slides, fontsCss, AUDIT_DIR);
  console.log(`[6/6] Screenshots de auditoria visual (${shots.length} slides) em: ${AUDIT_DIR}`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
