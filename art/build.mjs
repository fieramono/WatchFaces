// Exports the Casio A158WA-1 face as a static master SVG and ultra-hi-res PNGs.
// Usage: node art/build.mjs
import { writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import sharp from 'sharp';
import { faceSVG } from './casio-face.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, 'exports');
mkdirSync(out, { recursive: true });

// Same display state as Casio's official product photo: SU 30, 10:58 50 PM.
const sample = {
  hours: 22, minutes: 58, seconds: 50, showColon: true,
  dayText: 'SU', dateText: '30', pm: true, signal: true, bell: true,
};

const plateSVG = faceSVG(sample);
const caseSVG = faceSVG({ ...sample, bezel: true });

writeFileSync(join(here, 'casio-a158wa-face.svg'), plateSVG);
writeFileSync(join(here, 'casio-a158wa-case.svg'), caseSVG);
console.log('SVG maestros escritos.');

const density = (targetW, viewW) => 72 * (targetW / viewW);

async function png(svg, viewW, w, h, name) {
  await sharp(Buffer.from(svg), { density: density(w, viewW) })
    .resize(w, h, { fit: 'fill' })
    .png()
    .toFile(join(out, name));
  console.log(`${name}  ${w}x${h}`);
}

// Ultra-hi-res masters (10x and 5x)
await png(plateSVG, 410, 4100, 5020, 'face-master-4100x5020.png');
await png(plateSVG, 410, 2050, 2510, 'face-master-2050x2510.png');

// Native Apple Watch screen sizes (full-bleed face)
await png(plateSVG, 410, 416, 496, 'face-series10-46mm-416x496.png');
await png(plateSVG, 410, 374, 446, 'face-series10-42mm-374x446.png');
await png(plateSVG, 410, 410, 502, 'face-ultra-49mm-410x502.png');
await png(plateSVG, 410, 396, 484, 'face-45mm-396x484.png');
await png(plateSVG, 410, 368, 448, 'face-44mm-368x448.png');
await png(plateSVG, 410, 352, 430, 'face-41mm-352x430.png');
await png(plateSVG, 410, 324, 394, 'face-40mm-324x394.png');

// 2x/3x versions of the Series 10 sizes — the "Fotos" face re-crops and
// re-scales, so feeding it more pixels than the panel keeps edges crisp.
await png(plateSVG, 410, 832, 992, 'face-series10-46mm-2x-832x992.png');
await png(plateSVG, 410, 1248, 1488, 'face-series10-46mm-3x-1248x1488.png');
await png(plateSVG, 410, 748, 892, 'face-series10-42mm-2x-748x892.png');

// Generic 2x/3x at the design aspect ratio
await png(plateSVG, 410, 820, 1004, 'face-2x-820x1004.png');
await png(plateSVG, 410, 1230, 1506, 'face-3x-1230x1506.png');

// Full steel case art (wallpaper / Clockology background)
await png(caseSVG, 540, 2700, 3200, 'case-master-2700x3200.png');

// Square app icon (center crop over the LCD)
{
  const w = 1440, h = Math.round(1440 * 502 / 410); // 1763
  const buf = await sharp(Buffer.from(plateSVG), { density: density(w, 410) })
    .resize(w, h, { fit: 'fill' }).png().toBuffer();
  await sharp(buf)
    .extract({ left: (w - 1024) / 2, top: Math.round((h - 1024) / 2), width: 1024, height: 1024 })
    .png().toFile(join(out, 'appicon-1024.png'));
  console.log('appicon-1024.png  1024x1024');
}

console.log('Listo.');
