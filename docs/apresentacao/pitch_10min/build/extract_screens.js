// Extrai telas reais do app a partir do vídeo de demonstração (frames 1080p),
// detectando automaticamente o retângulo claro de cada smartphone e recortando a tela.
// Uso: node extract_screens.js <outDir> <t1> <t2> ...
const { execFileSync } = require('child_process');
const fs = require('fs');
const path = require('path');
const sharp = require('sharp');

const VIDEO = path.resolve(__dirname, '../../video/Desperrengue_Apresentacao_Completa_Clean_1080p60.mp4');
const outDir = process.argv[2];
const times = process.argv.slice(3).map(Number);
fs.mkdirSync(outDir, { recursive: true });

async function detect(file) {
  const { data, info } = await sharp(file).greyscale().raw().toBuffer({ resolveWithObject: true });
  const W = info.width, H = info.height;
  const px = (x, y) => data[y * W + x];
  // Coluna "clara" = fração de pixels > 200 entre y=250..850 acima de 55%
  const colBright = [];
  for (let x = 0; x < W; x++) {
    let c = 0, n = 0;
    for (let y = 250; y < 850; y += 3) { n++; if (px(x, y) > 200) c++; }
    colBright.push(c / n);
  }
  const runs = [];
  let start = -1;
  for (let x = 0; x <= W; x++) {
    const on = x < W && colBright[x] > 0.45;
    if (on && start < 0) start = x;
    if (!on && start >= 0) { if (x - start > 300 && x - start < 470) runs.push([start, x - 1]); start = -1; }
  }
  const boxes = [];
  for (const [x0, x1] of runs) {
    const cx0 = x0 + 20, cx1 = x1 - 20;
    const rowBright = (y) => { let c = 0, n = 0; for (let x = cx0; x < cx1; x += 3) { n++; if (px(x, y) > 200) c++; } return c / n; };
    let y0 = 540; while (y0 > 0 && rowBright(y0 - 1) > 0.25) y0--;
    let y1 = 540; while (y1 < H - 1 && rowBright(y1 + 1) > 0.25) y1++;
    boxes.push({ x0, x1, y0, y1 });
  }
  return { boxes, W, H };
}

(async () => {
  for (const t of times) {
    const frame = path.join(outDir, `frame_${t}.png`);
    execFileSync('ffmpeg', ['-v', 'error', '-y', '-ss', String(t + 0.5), '-i', VIDEO, '-frames:v', '1', frame]);
    const { boxes, W } = await detect(frame);
    for (const b of boxes) {
      const side = (b.x0 + b.x1) / 2 < W * 0.4 ? 'L' : ((b.x0 + b.x1) / 2 > W * 0.6 ? 'R' : 'C');
      const w = b.x1 - b.x0 + 1, h = b.y1 - b.y0 + 1;
      if (h < 600) continue;
      const out = path.join(outDir, `scr_${t}_${side}.png`);
      await sharp(frame).extract({ left: b.x0, top: b.y0, width: w, height: h }).png().toFile(out);
      console.log(out, w, h);
    }
  }
})();
