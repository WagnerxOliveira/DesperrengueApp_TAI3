// Recorte determinístico das telas do app (390x844) nas 3 posições de layout do vídeo.
// Uso: node crop_screens.js <framesDir> <outDir>
const fs = require('fs');
const path = require('path');
const sharp = require('sharp');

const POS = { L: 76, R: 1454, S: 1347 };
const [framesDir, outDir] = process.argv.slice(2);
fs.mkdirSync(outDir, { recursive: true });

(async () => {
  const frames = fs.readdirSync(framesDir).filter((f) => /^frame_\d+\.png$/.test(f));
  const tiles = [];
  for (const f of frames) {
    const t = f.match(/\d+/)[0];
    for (const [k, x] of Object.entries(POS)) {
      const img = sharp(path.join(framesDir, f)).extract({ left: x, top: 128, width: 390, height: 844 });
      const { data } = await img.clone().greyscale().resize(39, 84).raw().toBuffer({ resolveWithObject: true });
      // Heurística: tela real tem a barra de status no topo (linha 0-1) com fundo uniforme e
      // as colunas de borda (0 e 38) com baixa variância. Guardamos tudo e filtramos visualmente.
      const mean = data.reduce((a, b) => a + b, 0) / data.length;
      const out = path.join(outDir, `scr_${t}_${k}.png`);
      await img.png().toFile(out);
      tiles.push({ out, label: `${t}_${k}`, mean });
    }
  }
  // Montagem de conferência
  const cols = 12, tw = 130, th = 281;
  const rows = Math.ceil(tiles.length / cols);
  const comps = [];
  for (let i = 0; i < tiles.length; i++) {
    const buf = await sharp(tiles[i].out).resize(tw, th).toBuffer();
    const svg = Buffer.from(`<svg width="${tw}" height="18"><rect width="100%" height="100%" fill="#000"/><text x="4" y="13" font-size="12" fill="#ff0" font-family="Arial">${tiles[i].label}</text></svg>`);
    comps.push({ input: buf, left: (i % cols) * tw, top: Math.floor(i / cols) * (th + 18) + 18 });
    comps.push({ input: svg, left: (i % cols) * tw, top: Math.floor(i / cols) * (th + 18) });
  }
  await sharp({ create: { width: cols * tw, height: rows * (th + 18), channels: 3, background: '#222' } })
    .composite(comps).jpeg({ quality: 80 }).toFile(path.join(outDir, '_montage.jpg'));
  console.log('tiles', tiles.length);
})();
