// Casio A158WA-1 face generator — single source of truth for the vector art.
// Produces an SVG string. Used by the web preview (preview/index.html) and by
// the build script (art/build.mjs) that exports the ultra-hi-res PNGs.
//
// ViewBox is 410x502 (Apple Watch Ultra points, portrait). Everything scales.

// ---------------------------------------------------------------------------
// Segment displays
// ---------------------------------------------------------------------------

// 7-segment digit. Box w x h, thickness t, gap g. Returns array of polygons
// (arrays of [x,y]) keyed by segment letter.
function sevenSegGeometry(w, h, t, g) {
  const u = t / 2;
  const H = (yc, x0, x1) => [
    [x0 + g, yc], [x0 + g + u, yc - u], [x1 - g - u, yc - u],
    [x1 - g, yc], [x1 - g - u, yc + u], [x0 + g + u, yc + u],
  ];
  const V = (xc, y0, y1) => [
    [xc, y0 + g], [xc + u, y0 + g + u], [xc + u, y1 - g - u],
    [xc, y1 - g], [xc - u, y1 - g - u], [xc - u, y0 + g + u],
  ];
  return {
    A: H(u, 0, w),
    B: V(w - u, 0, h / 2),
    C: V(w - u, h / 2, h),
    D: H(h - u, 0, w),
    E: V(u, h / 2, h),
    F: V(u, 0, h / 2),
    G: H(h / 2, 0, w),
  };
}

const SEVEN_MAP = {
  '0': 'ABCDEF', '1': 'BC', '2': 'ABGED', '3': 'ABGCD', '4': 'FGBC',
  '5': 'AFGCD', '6': 'AFGEDC', '7': 'ABC', '8': 'ABCDEFG', '9': 'ABCDFG',
  '-': 'G', ' ': '',
};

// 14-segment cell (for day-of-week letters and alphanumeric slots).
function fourteenSegGeometry(w, h, t, g) {
  const u = t / 2;
  const cx = w / 2, cy = h / 2;
  const H = (yc, x0, x1) => [
    [x0 + g, yc], [x0 + g + u, yc - u], [x1 - g - u, yc - u],
    [x1 - g, yc], [x1 - g - u, yc + u], [x0 + g + u, yc + u],
  ];
  const V = (xc, y0, y1) => [
    [xc, y0 + g], [xc + u, y0 + g + u], [xc + u, y1 - g - u],
    [xc, y1 - g], [xc - u, y1 - g - u], [xc - u, y0 + g + u],
  ];
  // Diagonal from (x0,y0) to (x1,y1), as a thin parallelogram.
  const D = (x0, y0, x1, y1) => {
    const dx = x1 - x0, dy = y1 - y0;
    const len = Math.hypot(dx, dy);
    const nx = -dy / len * u * 0.8, ny = dx / len * u * 0.8;
    const ix = dx / len * (g + u), iy = dy / len * (g + u);
    return [
      [x0 + ix + nx, y0 + iy + ny], [x1 - ix + nx, y1 - iy + ny],
      [x1 - ix - nx, y1 - iy - ny], [x0 + ix - nx, y0 + iy - ny],
    ];
  };
  const inX = t * 1.1, inY = t * 1.1; // diagonal inset from frame
  return {
    A: H(u, 0, w),
    B: V(w - u, 0, cy),
    C: V(w - u, cy, h),
    D: H(h - u, 0, w),
    E: V(u, cy, h),
    F: V(u, 0, cy),
    G1: H(cy, 0, cx + u * 0.4),
    G2: H(cy, cx - u * 0.4, w),
    I: V(cx, 0, cy),
    L: V(cx, cy, h),
    Hs: D(inX, inY, cx - u, cy - u),
    J: D(w - inX, inY, cx + u, cy - u),
    K: D(cx - u, cy + u, inX, h - inY),
    M: D(cx + u, cy + u, w - inX, h - inY),
  };
}

const FOURTEEN_MAP = {
  A: 'A B C E F G1 G2', B: 'A B C D I L G2', C: 'A D E F', D: 'A B C D I L',
  E: 'A D E F G1 G2', F: 'A E F G1 G2', G: 'A C D E F G2', H: 'B C E F G1 G2',
  I: 'A D I L', J: 'B C D E', K: 'E F G1 J M', L: 'D E F',
  M: 'B C E F Hs J', N: 'B C E F Hs M', O: 'A B C D E F', P: 'A B E F G1 G2',
  Q: 'A B C D E F M', R: 'A B E F G1 G2 M', S: 'A C D F G1 G2', T: 'A I L',
  U: 'B C D E F', V: 'E F K J', W: 'B C E F K M', X: 'Hs J K M', Y: 'Hs J L',
  Z: 'A D J K',
  '0': 'A B C D E F', '1': 'B C', '2': 'A B G1 G2 E D', '3': 'A B G2 C D',
  '4': 'F G1 G2 B C', '5': 'A F G1 G2 C D', '6': 'A F G1 G2 E D C',
  '7': 'A B C', '8': 'A B C D E F G1 G2', '9': 'A B C D F G1 G2',
  ' ': '', '-': 'G1 G2', '%': 'F C G1 G2 J K',
};

function polysToPath(polys) {
  return polys.map(pts =>
    'M' + pts.map(p => `${p[0].toFixed(2)},${p[1].toFixed(2)}`).join('L') + 'Z'
  ).join('');
}

// Render one 7-seg digit at (x,y). Returns {on, ghost} path data strings.
function sevenSegDigit(ch, x, y, w, h, t, g) {
  const geo = sevenSegGeometry(w, h, t, g);
  const lit = SEVEN_MAP[ch] ?? '';
  const on = [], ghost = [];
  for (const [name, poly] of Object.entries(geo)) {
    const moved = poly.map(p => [p[0] + x, p[1] + y]);
    (lit.includes(name) ? on : ghost).push(moved);
  }
  return { on: polysToPath(on), ghost: polysToPath(ghost) };
}

function fourteenSegChar(ch, x, y, w, h, t, g) {
  const geo = fourteenSegGeometry(w, h, t, g);
  const lit = (FOURTEEN_MAP[ch.toUpperCase()] ?? '').split(' ').filter(Boolean);
  const on = [], ghost = [];
  for (const [name, poly] of Object.entries(geo)) {
    const moved = poly.map(p => [p[0] + x, p[1] + y]);
    (lit.includes(name) ? on : ghost).push(moved);
  }
  return { on: polysToPath(on), ghost: polysToPath(ghost) };
}

// ---------------------------------------------------------------------------
// Colors
// ---------------------------------------------------------------------------
export const COLORS = {
  plate: '#0a0d13',
  plateSheen: '#161b26',
  ring: '#41678c',
  ringDark: '#28425e',
  ringLight: '#5a83a8',
  white: '#e9eae8',
  gold: '#cda43c',
  redDash: '#7c2230',
  lcd: '#c6cabb',
  lcdDark: '#b4b8a9',
  seg: '#181d1b',
  ghost: '#181d1b',
  wrRed: '#9e2832',
  wrBox: '#33608e',
  wrBoxDark: '#264a70',
  backlight: '#7fe3c8',
};

// ---------------------------------------------------------------------------
// Face generator
// ---------------------------------------------------------------------------
// state: {
//   hours (0-23), minutes, seconds, showColon,
//   dayText (2 chars), dateText (2 chars), pm (bool|null), am (bool|null),
//   signal (bool), bell (bool), use24h (bool), backlight (0..1),
//   bezel (bool)  — draw brushed-steel octagonal bezel around the plate
// }
export function faceSVG(state = {}) {
  const s = {
    hours: 10, minutes: 58, seconds: 50, showColon: true,
    dayText: 'SU', dateText: '30', pm: true, signal: true, bell: true,
    use24h: false, backlight: 0, bezel: false, ...state,
  };
  const C = COLORS;
  const W = 410, H = 502;

  let hh;
  if (s.use24h) {
    hh = String(s.hours).padStart(2, '0');
  } else {
    let h12 = s.hours % 12; if (h12 === 0) h12 = 12;
    hh = String(h12).padStart(2, ' ');
  }
  const mm = String(s.minutes).padStart(2, '0');
  const ss = String(s.seconds).padStart(2, '0');
  const isPM = s.pm ?? (s.hours >= 12);

  const parts = [];
  const defs = `
  <defs>
    <linearGradient id="ringGrad" x1="0" y1="0" x2="0.7" y2="1">
      <stop offset="0" stop-color="${C.ringLight}"/>
      <stop offset="0.45" stop-color="${C.ring}"/>
      <stop offset="1" stop-color="${C.ringDark}"/>
    </linearGradient>
    <linearGradient id="lcdGrad" x1="0" y1="0" x2="0.25" y2="1">
      <stop offset="0" stop-color="${C.lcdDark}"/>
      <stop offset="0.18" stop-color="${C.lcd}"/>
      <stop offset="0.85" stop-color="${C.lcd}"/>
      <stop offset="1" stop-color="${C.lcdDark}"/>
    </linearGradient>
    <linearGradient id="wrGrad" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="${C.wrBox}"/>
      <stop offset="1" stop-color="${C.wrBoxDark}"/>
    </linearGradient>
    <radialGradient id="sheen" cx="0.3" cy="0.12" r="1.1">
      <stop offset="0" stop-color="${C.plateSheen}"/>
      <stop offset="0.6" stop-color="${C.plate}"/>
      <stop offset="1" stop-color="#06080c"/>
    </radialGradient>
    <radialGradient id="glow" cx="0.5" cy="0.5" r="0.72">
      <stop offset="0" stop-color="${C.backlight}" stop-opacity="0.95"/>
      <stop offset="0.75" stop-color="${C.backlight}" stop-opacity="0.72"/>
      <stop offset="1" stop-color="${C.backlight}" stop-opacity="0.45"/>
    </radialGradient>
    <linearGradient id="steel" x1="0" y1="0" x2="0.4" y2="1">
      <stop offset="0" stop-color="#fbfbfb"/>
      <stop offset="0.3" stop-color="#d9dadc"/>
      <stop offset="0.55" stop-color="#a8abaf"/>
      <stop offset="0.8" stop-color="#cfd1d4"/>
      <stop offset="1" stop-color="#8e9195"/>
    </linearGradient>
  </defs>`;

  // Plate
  parts.push(`<rect x="0" y="0" width="${W}" height="${H}" fill="url(#sheen)"/>`);

  // Steel-blue ring around the plate (the A158's signature border band)
  parts.push(`<rect x="13" y="13" width="${W - 26}" height="${H - 26}" rx="58"
    fill="none" stroke="url(#ringGrad)" stroke-width="11"/>`);
  parts.push(`<rect x="19.5" y="19.5" width="${W - 39}" height="${H - 39}" rx="52"
    fill="none" stroke="#0d1420" stroke-width="2" opacity="0.8"/>`);

  const font = `font-family="'Helvetica Neue',Helvetica,Arial,sans-serif"`;

  // --- Top branding row -----------------------------------------------------
  parts.push(`<text x="64" y="53" ${font} font-size="30" font-weight="800"
    letter-spacing="0.5" fill="${C.white}">CASIO</text>`);
  parts.push(`<text x="352" y="51" ${font} font-size="19.5" font-weight="800"
    letter-spacing="1.6" text-anchor="end" fill="${C.gold}">ALARM CHRONO</text>`);
  parts.push(`<rect x="36" y="63" width="338" height="2.4" fill="${C.white}" opacity="0.95"/>`);

  // --- Button labels --------------------------------------------------------
  const label = (x, y, txt, anchor = 'start', size = 13) =>
    `<text x="${x}" y="${y}" ${font} font-size="${size}" font-weight="700"
      letter-spacing="1.1" text-anchor="${anchor}" fill="${C.white}">${txt}</text>`;
  parts.push(`<rect x="56" y="76" width="26" height="9" fill="${C.redDash}"/>`);
  parts.push(label(92, 85, 'LIGHT/LAP·RESET'));
  parts.push(`<rect x="56" y="98" width="26" height="9" fill="${C.redDash}"/>`);
  parts.push(label(92, 107, 'MODE'));
  parts.push(`<text x="352" y="84" ${font} font-size="16.5" font-weight="700"
    font-style="italic" text-anchor="end" fill="${C.gold}">Lithium</text>`);
  parts.push(label(322, 107, 'START·STOP/12·24H', 'end'));
  parts.push(`<rect x="330" y="98" width="26" height="9" fill="${C.redDash}"/>`);

  // --- LCD window -----------------------------------------------------------
  const LX = 30, LY = 122, LW = 350, LH = 244;
  parts.push(`<rect x="${LX}" y="${LY}" width="${LW}" height="${LH}" rx="24"
    fill="none" stroke="${C.white}" stroke-width="2.4" opacity="0.92"/>`);
  parts.push(`<rect x="${LX + 9}" y="${LY + 9}" width="${LW - 18}" height="${LH - 18}" rx="16"
    fill="url(#lcdGrad)"/>`);
  // subtle inner shadow at top of LCD
  parts.push(`<rect x="${LX + 9}" y="${LY + 9}" width="${LW - 18}" height="10" rx="6"
    fill="#000" opacity="0.10"/>`);

  // Backlight glow
  if (s.backlight > 0) {
    parts.push(`<rect x="${LX + 9}" y="${LY + 9}" width="${LW - 18}" height="${LH - 18}" rx="16"
      fill="url(#glow)" opacity="${(0.85 * s.backlight).toFixed(2)}"/>`);
  }

  const seg = (d) =>
    `<path d="${d.on}" fill="${C.seg}" stroke="${C.seg}" stroke-width="1.6" stroke-linejoin="round"/>` +
    (d.ghost ? `<path d="${d.ghost}" fill="${C.ghost}" stroke="none" opacity="0.055"/>` : '');

  // --- LCD top row: icons, PM, day, date -----------------------------------
  const inkOp = 0.9;
  if (s.signal) {
    // filled half-disc + 4 arcs
    parts.push(`<path d="M57,160 a11.5,11.5 0 0 1 0,23 z" fill="${C.seg}" opacity="${inkOp}"/>`);
    for (let i = 0; i < 4; i++) {
      const x = 66 + i * 8.5;
      const r = 10 + i * 1.2;
      parts.push(`<path d="M${x},${171.5 - r} a${r},${r} 0 0 1 0,${2 * r}"
        fill="none" stroke="${C.seg}" stroke-width="4" opacity="${inkOp}"/>`);
    }
  }
  if (s.bell) {
    parts.push(`<g fill="${C.seg}" opacity="${inkOp}">
      <rect x="123.5" y="146" width="5" height="6"/>
      <path d="M126 151 c-9 0 -12.5 7 -12.5 15 l0 6 -4.5 6 34 0 -4.5 -6 0 -6 c0 -8 -3.5 -15 -12.5 -15 z"
        fill="none" stroke="${C.seg}" stroke-width="4.4" stroke-linejoin="round"/>
      <circle cx="126" cy="182.5" r="3.4"/>
    </g>`);
  }
  if (!s.use24h && isPM) {
    parts.push(`<text x="52" y="212" ${font} font-size="26" font-weight="800"
      letter-spacing="1" fill="${C.seg}" opacity="${inkOp}">PM</text>`);
  }

  // Day (two 14-seg cells)
  const dayW = 36, dayH = 52, dayT = 8.5, dayG = 1.1;
  const dchars = (s.dayText || '  ').padEnd(2).slice(0, 2);
  parts.push(seg(fourteenSegChar(dchars[0], 160, 148, dayW, dayH, dayT, dayG)));
  parts.push(seg(fourteenSegChar(dchars[1], 206, 148, dayW, dayH, dayT, dayG)));

  // Date (two 7-seg cells, right-aligned)
  const dtchars = (s.dateText || '  ').padStart(2).slice(0, 2);
  parts.push(seg(sevenSegDigit(dtchars[0], 288, 148, dayW, dayH, dayT, dayG)));
  parts.push(seg(sevenSegDigit(dtchars[1], 330, 148, dayW, dayH, dayT, dayG)));

  // --- LCD main row: HH:MM SS ----------------------------------------------
  const bw = 48, bh = 106, bt = 14, bg = 1.4;
  const by = 226;
  parts.push(seg(sevenSegDigit(hh[0], 51, by, bw, bh, bt, bg)));
  parts.push(seg(sevenSegDigit(hh[1], 108, by, bw, bh, bt, bg)));
  // colon
  if (s.showColon) {
    parts.push(`<g fill="${C.seg}">
      <rect x="161.5" y="${by + 26}" width="13" height="13"/>
      <rect x="161.5" y="${by + 66}" width="13" height="13"/>
    </g>`);
  }
  parts.push(seg(sevenSegDigit(mm[0], 180, by, bw, bh, bt, bg)));
  parts.push(seg(sevenSegDigit(mm[1], 237, by, bw, bh, bt, bg)));
  // seconds (smaller, bottom-aligned)
  const sw = 30, sh = 64, st = 9, sg = 1.1;
  const sy = by + bh - sh;
  parts.push(seg(sevenSegDigit(ss[0], 293, sy, sw, sh, st, sg)));
  parts.push(seg(sevenSegDigit(ss[1], 328, sy, sw, sh, st, sg)));

  // --- Bottom row -----------------------------------------------------------
  parts.push(`<rect x="36" y="384" width="338" height="2.4" fill="${C.white}" opacity="0.95"/>`);
  parts.push(`<rect x="58" y="402" width="212" height="40" rx="3" fill="url(#wrGrad)"/>`);
  parts.push(`<text x="164" y="429" ${font} font-size="19" font-weight="800"
    letter-spacing="2.4" text-anchor="middle" fill="${C.gold}">WATER RESIST</text>`);
  // WR crest
  parts.push(`<g transform="translate(288,398)">
    <path d="M14 3 L64 3 L76 15 L74 36 L60 47 L18 47 L4 36 L2 15 Z"
      fill="#0a0d13" stroke="${C.wrRed}" stroke-width="5" stroke-linejoin="round"/>
    <text x="39" y="34" ${font} font-size="25" font-weight="900" font-style="italic"
      text-anchor="middle" fill="${C.wrRed}" letter-spacing="0.5">WR</text>
  </g>`);

  let svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}">${defs}${parts.join('\n')}</svg>`;

  if (s.bezel) {
    // Wrap the plate in a brushed-steel octagonal case for the wallpaper art.
    const inner = svg.replace(/^<svg[^>]*>/, '').replace(/<\/svg>$/, '');
    const BW = 540, BH = 640;
    const ox = (BW - W) / 2, oy = (BH - H) / 2;
    svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${BW} ${BH}">
      ${defs}
      <rect x="0" y="0" width="${BW}" height="${BH}" fill="#101114"/>
      <path d="M96 8 L${BW - 96} 8 L${BW - 8} 120 L${BW - 8} ${BH - 120} L${BW - 96} ${BH - 8} L96 ${BH - 8} L8 ${BH - 120} L8 120 Z"
        fill="url(#steel)"/>
      <path d="M104 22 L${BW - 104} 22 L${BW - 22} 128 L${BW - 22} ${BH - 128} L${BW - 104} ${BH - 22} L104 ${BH - 22} L22 ${BH - 128} L22 128 Z"
        fill="#c2c4c7"/>
      <g transform="translate(${ox},${oy})">
        <rect x="-6" y="-6" width="${W + 12}" height="${H + 12}" rx="46" fill="#17181b"/>
        <g clip-path="inset(0 round 40)">${inner}</g>
      </g>
    </svg>`;
  }
  return svg;
}

export default faceSVG;
