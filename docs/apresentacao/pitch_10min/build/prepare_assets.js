// Prepara ícones (SVG -> PNG transparente) e o logo para o deck.
// Uso: node prepare_assets.js
const fs = require('fs');
const path = require('path');
const sharp = require('sharp');

const ROOT = path.resolve(__dirname, '../../../..');
const OUT = path.resolve(__dirname, '../assets/icons');
fs.mkdirSync(OUT, { recursive: true });

const stroke = (body) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">${body}</svg>`;

// Ícones autorais minimalistas (traço 1,9 px em grade 24)
const CUSTOM = {
  lock: stroke('<rect x="4.5" y="10.5" width="15" height="10" rx="2.2"/><path d="M8 10.5V7.5a4 4 0 0 1 8 0v3"/><circle cx="12" cy="15.5" r="1.3"/>'),
  coins: stroke('<ellipse cx="9" cy="7" rx="5.5" ry="2.5"/><path d="M3.5 7v4c0 1.4 2.5 2.5 5.5 2.5"/><path d="M3.5 11v4c0 1.4 2.5 2.5 5.5 2.5"/><ellipse cx="15.5" cy="13" rx="5" ry="2.3"/><path d="M10.5 13v4c0 1.3 2.2 2.3 5 2.3s5-1 5-2.3v-4"/>'),
  shieldCheck: stroke('<path d="M12 2.8l7.5 2.8v5.6c0 4.7-3.2 8.6-7.5 10-4.3-1.4-7.5-5.3-7.5-10V5.6z"/><path d="M8.6 12.2l2.4 2.4 4.4-4.6"/>'),
  shieldAlert: stroke('<path d="M12 2.8l7.5 2.8v5.6c0 4.7-3.2 8.6-7.5 10-4.3-1.4-7.5-5.3-7.5-10V5.6z"/><path d="M12 8v4.5"/><circle cx="12" cy="15.6" r=".6" fill="currentColor"/>'),
  percent: stroke('<path d="M18.5 5.5l-13 13"/><circle cx="7" cy="7" r="2.5"/><circle cx="17" cy="17" r="2.5"/>'),
  doc: stroke('<path d="M14 2.8H7a2 2 0 0 0-2 2v14.4a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7.8z"/><path d="M14 2.8v5h5"/><path d="M8.5 12.5h7M8.5 16h5"/>'),
  face: stroke('<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><circle cx="12" cy="10.5" r="2.8"/><path d="M7.8 17c.9-1.9 2.4-2.9 4.2-2.9s3.3 1 4.2 2.9"/>'),
  home: stroke('<path d="M3.5 11L12 3.8l8.5 7.2"/><path d="M5.5 9.5v10h13v-10"/><path d="M10 19.5v-5h4v5"/>'),
  users: stroke('<circle cx="9" cy="8" r="3.2"/><path d="M3 19.5c.8-3.2 3.1-5 6-5s5.2 1.8 6 5"/><circle cx="17" cy="9" r="2.5"/><path d="M16.5 14.2c2.3.2 3.9 1.8 4.5 4.3"/>'),
  building: stroke('<rect x="4" y="3.5" width="10" height="17" rx="1.2"/><path d="M14 9h5a1 1 0 0 1 1 1v10.5H14"/><path d="M7.5 7.5h3M7.5 11h3M7.5 14.5h3M10 20.5v-3"/>'),
  wrench: stroke('<path d="M14.7 6.3a4 4 0 0 0-5.3 5.3L3.8 17.2a1.8 1.8 0 0 0 2.5 2.5l5.6-5.6a4 4 0 0 0 5.3-5.3l-2.5 2.5-2.4-.4-.4-2.4z"/>'),
  chartUp: stroke('<path d="M3.5 20.5h17"/><path d="M5 16l4.5-4.5 3.5 3 6-6.5"/><path d="M15 8h4v4"/>'),
  key: stroke('<circle cx="8" cy="15" r="4"/><path d="M10.9 12.1L19.5 3.5M16.5 6.5l2.5 2.5M14 9l2 2"/>'),
  pin: stroke('<rect x="3.5" y="6" width="17" height="12" rx="2.5"/><circle cx="8" cy="12" r=".9" fill="currentColor"/><circle cx="12" cy="12" r=".9" fill="currentColor"/><circle cx="16" cy="12" r=".9" fill="currentColor"/>'),
  mic: stroke('<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5v3"/>'),
  wallet: stroke('<path d="M4 7.5h14a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z"/><path d="M4 7.5V6a2 2 0 0 1 2-2h10"/><circle cx="16" cy="14" r="1.2" fill="currentColor"/>'),
  gps: stroke('<path d="M12 21s-6.5-5.6-6.5-11a6.5 6.5 0 0 1 13 0c0 5.4-6.5 11-6.5 11z"/><circle cx="12" cy="10" r="2.4"/>'),
  star: stroke('<path d="M12 3.5l2.6 5.3 5.8.8-4.2 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8-4.2-4.1 5.8-.8z"/>'),
  camera: stroke('<path d="M4 8h3l1.5-2.5h7L17 8h3a1 1 0 0 1 1 1v9.5a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13.5" r="3.5"/>'),
  target: stroke('<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="4.5"/><circle cx="12" cy="12" r=".8" fill="currentColor"/>'),
  ban: stroke('<circle cx="12" cy="12" r="8.5"/><path d="M6 6l12 12"/>'),
};

const COLORS = {
  white: '#FFFFFF', brand: '#003366', client: '#0F766E', pro: '#1B3A78', success: '#127E50',
  warning: '#B87B00', danger: '#C0262D', teal2: '#2DD4BF', blue2: '#8FB0FF', ink: '#EAEFF6', gold: '#F5B942',
};

async function render(svg, name, color, size = 256) {
  const s = svg.replace(/currentColor/g, color);
  await sharp(Buffer.from(s), { density: 600 }).resize(size, size).png().toFile(path.join(OUT, `${name}.png`));
}

(async () => {
  for (const [name, svg] of Object.entries(CUSTOM)) {
    for (const [cname, col] of Object.entries(COLORS)) await render(svg, `${name}_${cname}`, col);
  }
  // Ícones reais de categorias do app (Solar/MDI) — tingidos
  const cats = { eletrica: 'cat_01_bolt-circle-bold-duotone.svg', hidraulica: 'cat_02_pipe-valve.svg', chaveiro: 'cat_06_key-minimalistic-square-bold-duotone.svg', ar: 'cat_10_air-conditioner.svg', pintura: 'cat_05_paint-roller-bold-duotone.svg', montagem: 'cat_04_wardrobe-outline.svg', telhado: 'cat_16_home-roof.svg', solar: 'cat_24_solar-panel-large.svg' };
  for (const [name, file] of Object.entries(cats)) {
    const svg = fs.readFileSync(path.join(ROOT, 'app/assets/category_logos', file), 'utf8').replace(/width="1em" height="1em"/, 'width="24" height="24"');
    for (const cname of ['white', 'client', 'brand', 'teal2']) await render(svg, `cat_${name}_${cname}`, COLORS[cname]);
  }
  fs.copyFileSync(path.join(ROOT, 'app/assets/icons/play_store_512.png'), path.resolve(__dirname, '../assets/logo_app_512.png'));
  console.log('ok', fs.readdirSync(OUT).length, 'ícones');
})();
