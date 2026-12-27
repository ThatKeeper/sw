// Escenarios: cielo grabado, capas de parallax, decorado de la arena y objetos. Se hornea al arrancar.
const Q = T * A; // casilla en píxeles de arte
const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
const SW = 2048; // ancho de las capas, que se repiten en horizontal

const Scenery = {
  // Un sol tapado por la humareda de los hornos, con rayos de buril; el mismo dibujo sirve para los dos registros con distinta tinta
  // El dibujo del cielo es el mismo para todas las regiones y solo cambian las tintas: se calcula una vez por tamaño de pantalla
  skyBase(w, h) {
    const b = this.skyMap; if (b && b.w === w && b.h === h) return b; const v0 = new Float32Array(w * h), v1 = new Float32Array(w * h), sx = w * 0.66, sy = h * 0.27, H = h * 0.66;
    for (let y = 0, i = 0; y < h; y++) for (let x = 0; x < w; x++, i++) {
      const dx = x - sx, dy = y - sy, r = Math.hypot(dx, dy), a = Math.atan2(dy, dx), u = y / H, sun = Math.max(0, 1 - r / (h * 0.5)), t = BAYER[(y & 3) * 4 + (x & 3)] / 16;
      let v = Math.pow(Math.min(1, u), 0.95) * 6.3 + 0.5 + sun * 2.4, k = sun;
      if (r > 60 && Math.sin(a * 64 + Math.sin(r * 0.02) * 0.6) > 0.55) { const f = Math.max(0, 1 - r / (h * 0.95)); v += 0.55 * f; k += 0.35 * f; }
      const cl = Math.sin(x * 0.006 + Math.sin(y * 0.031) * 2.2) + Math.sin(x * 0.017 + y * 0.05) * 0.6 + Math.sin(y * 0.11 + x * 0.002) * 0.9; // nubes a rayas
      if (cl > 0.9 && u < 0.85) v -= Math.min(1.5, (cl - 0.9) * 1.5) * ((y >> 1) % 3 ? 1 : 0.35);
      v0[i] = v + t; v1[i] = k;
    }
    return this.skyMap = { w, h, v0, v1 };
  },
  sky(w, h, pal, heat, sun = false) {
    const [c, g] = mkCanvas(w, h), im = g.createImageData(w, h), px = new Uint32Array(im.data.buffer), { v0, v1 } = this.skyBase(w, h), cols = pal.map(q => { const [r, gg, b] = rgb(q); return (255 << 24 | b << 16 | gg << 8 | r) >>> 0; }), sx = w * 0.66, sy = h * 0.27;
    for (let i = 0; i < px.length; i++) { const v = v0[i] + v1[i] * heat; px[i] = cols[v < 0 ? 0 : v >= 7 ? 7 : v | 0]; }
    g.putImageData(im, 0, 0);
    if (sun) { star(g, pal[6], sx, sy, 54, 84, 26, 3); D(g, sx, sy, 52, pal[7]); D(g, sx, sy, 47, '#ffffff'); return c; }
    const hot = heat ? PAL.ember : [0, 0, PAL.sand[3], PAL.sand[4], PAL.sand[5]];
    const hr = seeded(9); D(g, sx, sy, 40, heat ? hot[2] : pal[6]); D(g, sx, sy, 36, heat ? hot[3] : pal[7]); D(g, sx + 4, sy - 5, 26, hot[heat ? 3 : 4]);
    for (let i = 0; i < 46; i++) { const y = sy - 46 + i * 2, n = 40 + hr() * 90, x = sx - n * (0.3 + hr() * 0.5); if (i % 5 < 3 || i > 24) { g.globalAlpha = 0.35 + hr() * 0.5; R(g, x, y, n, 1 + (hr() < 0.4 ? 1 : 0), pal[i > 24 ? 4 : 5]); } } g.globalAlpha = 1; // el humo pasa por delante
    return c;
  },

  layers() {
    const mk = (fn, [col, edge], base) => { const [c, g] = mkCanvas(SW, 640); fn(g, seeded(base), col, edge, base); return c; };
    const cliffs = (n, hi, streak) => (g, r, col, edge, base) => { // cañones erosionados columna a columna
      const ms = []; for (let i = 0; i < n; i++) ms.push({ x: (i + r() * 0.6) * SW / n, w: 60 + r() * 130, h: hi * (0.35 + r() * 0.65), s: 20 + r() * 50 });
      let j1 = 0, j2 = 0; const mark = rgb(col).map(v => v * 0.72 | 0), dark = `rgb(${mark})`;
      for (let x = 0; x < SW; x++) {
        if (r() < 0.13) j1 = r() * 9 | 0; if (r() < 0.3) j2 = r() * 3 | 0; let h = 12 + Math.sin(x * 0.0092) * 8;
        for (const m of ms) for (const o of [-SW, 0, SW]) { const e = Math.abs(x - m.x - o) - m.w; const k = e <= 0 ? 1 : e < 5 ? 0.62 : e < m.s ? 0.55 * (1 - (e - 5) / m.s) ** 1.4 : 0; h = Math.max(h, m.h * k); }
        const top = Math.round(base - h + j1 * (h > 30 ? 1 : 0.2) + j2); R(g, x, top, 1, 640 - top, col); R(g, x, top, 1, 2 + j2, edge);
        if (r() < streak) { const y = top + 6 + r() * h * 0.5; R(g, x, y, 1, 8 + r() * h * 0.4, dark); } if (r() < 0.05) R(g, x, top + 5 + r() * h * 0.6, 6 + r() * 24, 1, edge);
      }
    };
    const rail = (g, r, col, edge, base) => { // viaducto con una locomotora abandonada
      cliffs(6, 84, 0.3)(g, r, col, edge, base); const y = base - 74, x0 = 640, x1 = 1330;
      for (let x = x0; x < x1; x += 34) { L(g, x, y, x - 7, base + 10, 3, col); L(g, x + 9, y, x + 16, base + 10, 3, col); L(g, x - 2, y + 26, x + 12, y + 26, 2, col); L(g, x + 14, y + 52, x - 6, y + 28, 2, col); L(g, x + 9, y + 5, x + 34, y + 30, 1, col); }
      R(g, x0 - 14, y - 4, x1 - x0 + 10, 5, col); R(g, x0 - 14, y - 5, x1 - x0 + 10, 1, edge);
      let x = 850; const wh = (a, n, s) => { for (let i = 0; i < n; i++) { D(g, a + i * s, y - 9, 5, col); O(g, a + i * s, y - 9, 5, edge, 3.4, 5.6); } };
      R(g, x, y - 34, 62, 21, col); R(g, x, y - 34, 62, 1, edge); P(g, col, [x + 62, y - 13, x + 78, y - 5, x + 62, y - 5]); P(g, col, [x + 46, y - 34, x + 44, y - 52, x + 41, y - 58, x + 57, y - 58, x + 54, y - 52, x + 52, y - 34]); R(g, x + 41, y - 58, 16, 1, edge); D(g, x + 26, y - 35, 5, col); R(g, x - 26, y - 48, 27, 36, col); R(g, x - 30, y - 50, 35, 3, edge); R(g, x - 20, y - 42, 9, 11, PAL.layers.far[0]); wh(x + 8, 4, 15); wh(x - 14, 1, 1);
      for (const [q, w, h] of [[-96, 62, 26], [-172, 68, 34]]) { R(g, x + q, y - 12 - h, w, h, col); R(g, x + q, y - 12 - h, w, 1, edge); for (let i = 6; i < w; i += 9) R(g, x + q + i, y - 10 - h, 1, h - 4, edge); wh(x + q + 10, 2, w - 22); }
      // castillete de mina
      const m = 1610; L(g, m, base + 8, m + 16, base - 108, 3, col); L(g, m + 54, base + 8, m + 30, base - 108, 3, col); for (let i = 0; i < 4; i++) L(g, m + 5 + i * 4, base - 14 - i * 25, m + 46 - i * 5, base - 32 - i * 23, 2, col); O(g, m + 23, base - 114, 11, col, 0, TAU, 3); L(g, m + 30, base - 116, m + 92, base - 6, 1, col); R(g, m + 74, base - 34, 46, 44, col); P(g, col, [m + 68, base - 33, m + 97, base - 50, m + 126, base - 33]);
    };
    const town = (g, r, col, edge, base) => {
      const hill = x => base + Math.round(Math.sin(x * TAU / SW * 2) * 12 + Math.sin(x * TAU / SW * 9) * 4 + Math.sin(x * TAU / SW * 41) * 1.5), lit = PAL.ember[1];
      for (let x = 0; x < SW; x++) { R(g, x, hill(x), 1, 200, col); if (r() < 0.6) R(g, x, hill(x), 1, 1, edge); if (r() < 0.12) L(g, x, hill(x), x - 2 + r() * 5, hill(x) - 3 - r() * 7, 1, col); }
      const branch = (x, y, a, l, w) => { if (l < 5) return; const nx = x + Math.cos(a) * l, ny = y + Math.sin(a) * l; L(g, x, y, nx, ny, Math.max(1, w), col); branch(nx, ny, a - 0.35 - r() * 0.45, l * 0.7, w - 1); branch(nx, ny, a + 0.25 + r() * 0.55, l * 0.66, w - 1); };
      const house = (x, w, h) => { const y = hill(x + w / 2) + 6; R(g, x, y - h, w, h, col); if (r() < 0.6) { R(g, x - 4, y - h - 16, w + 8, 18, col); R(g, x - 4, y - h - 16, w + 8, 1, edge); R(g, x + 5, y - h - 11, w - 10, 7, edge); } else { P(g, col, [x - 7, y - h + 1, x + w * 0.45, y - h - 22, x + w + 7, y - h + 1]); L(g, x - 6, y - h, x + w * 0.45, y - h - 22, 1, edge); } R(g, x - 8, y - 24, w + 16, 3, col); for (let i = -7; i < w + 8; i += 13) R(g, x + i, y - 24, 2, 24, col); for (let i = 8; i < w - 8; i += 17) if (r() < 0.55) { R(g, x + i, y - h + 9, 7, 10, r() < 0.55 ? lit : edge); R(g, x + i + 3, y - h + 9, 1, 10, col); } return [x + w - 9, y - h - 24]; };
      this.smoke = [];
      for (const [x, w, h] of [[60, 62, 50], [150, 46, 36], [420, 74, 44], [520, 44, 58], [980, 58, 42], [1060, 82, 52], [1500, 60, 46], [1720, 70, 40], [1830, 48, 60]]) { const s = house(x, w, h); if (r() < 0.55) { R(g, s[0], s[1], 7, 22, col); this.smoke.push([s[0] + 3, s[1]]); } }
      { // iglesia con la cruz vencida
        const x = 720, y = hill(x) + 8; R(g, x, y - 56, 96, 60, col); P(g, col, [x - 8, y - 55, x + 48, y - 92, x + 104, y - 55]); L(g, x - 7, y - 56, x + 48, y - 92, 1, edge); R(g, x + 32, y - 126, 30, 80, col); P(g, col, [x + 27, y - 125, x + 47, y - 176, x + 67, y - 125]); L(g, x + 27, y - 125, x + 47, y - 176, 1, edge); L(g, x + 47, y - 174, x + 52, y - 198, 2, col); L(g, x + 43, y - 191, x + 59, y - 188, 2, col); D(g, x + 47, y - 112, 6, PAL.crimson[1]); D(g, x + 47, y - 112, 3, PAL.crimson[2]); for (const i of [10, 78]) { R(g, x + i, y - 42, 8, 20, edge); D(g, x + i + 4, y - 42, 4, edge); }
      }
      { const x = 1300, y = hill(x) + 6; for (const i of [0, 84]) R(g, x + i, y - 74, 5, 78, col); R(g, x - 8, y - 76, 104, 5, col); R(g, x - 8, y - 76, 104, 1, edge); for (const i of [24, 48, 68]) { L(g, x + i, y - 72, x + i, y - 50, 1, col); O(g, x + i, y - 45, 4, col, 0, TAU, 2); } R(g, x - 12, y - 26, 112, 5, col); L(g, x + 4, y - 60, x + 18, y - 74, 3, col); }
      for (const x of [20, 350, 640, 900, 1230, 1440, 1650, 1980]) branch(x, hill(x) + 4, -1.5 + r() * 0.3, 26 + r() * 14, 5);
      let px = null; for (let x = 10; x < SW; x += 170) { const y = hill(x) - 88; L(g, x, hill(x) + 4, x + 3, y, 3, col); R(g, x - 9, y + 6, 25, 2, col); if (px !== null) for (let i = 0; i <= 170; i++) R(g, x - 170 + i, px + (y - px) * i / 170 + 8 + Math.sin(i / 170 * Math.PI) * 13, 1, 1, col); px = y; }
      for (let i = 0; i < 34; i++) { const x = i < 16 ? 205 + i * 13 + r() * 6 : r() * SW, y = hill(x) + 3, h = 10 + r() * 13; if (r() < 0.55) { L(g, x, y, x + r() * 4 - 2, y - h, 2, col); R(g, x - 4, y - h + 4, 10, 2, col); } else { R(g, x, y - h + 4, 9, h, col); D(g, x + 4, y - h + 4, 4, col); } }
    };
    const rec = i => Assets.back('original-' + i); this.layer = [[rec(0) || mk(cliffs(7, 128, 0.4), PAL.layers.far, 418), 0.12, PAL.layers.far[0]], [rec(1) || mk(rail, PAL.layers.mid, 468), 0.27, PAL.layers.mid[0]], [mk(town, PAL.layers.near, 494), 0.46, PAL.layers.near[0]]];
    // Banda de niebla tramada
    const [f, g] = mkCanvas(SW, 110), im = g.createImageData(SW, 110), fc = rgb(PAL.sand[2]);
    for (let y = 0; y < 110; y++) for (let x = 0; x < SW; x++) { const k = TAU / SW, n = Math.sin(x * k * 3 + y * 0.05) + Math.sin(x * k * 7 - y * 0.03) * 0.7 + Math.sin(x * k * 17) * 0.3, v = Math.sin(y / 110 * Math.PI) * (0.55 + n * 0.28), i = (y * SW + x) * 4; if (v * 16 > BAYER[(y & 3) * 4 + (x & 3)] + 2) { im.data[i] = fc[0]; im.data[i + 1] = fc[1]; im.data[i + 2] = fc[2]; im.data[i + 3] = 130; } }
    g.putImageData(im, 0, 0); this.fog = f;
  },

  // --- Piezas del decorado ---
  planks(g, r, x, y, w, h, ramp, gone = 0.06) { // tablones viejos: tono propio, veta, clavos, astillas y huecos
    R(g, x, y, w, h, PAL.ink);
    for (let i = 0; i < w;) {
      const bw = Math.min(w - i, 9 + r() * 7 | 0), c = ramp[r() < 0.6 ? 0 : 1], top = r() < 0.2 ? r() * 9 : 0, cut = r() < gone ? h * (0.2 + r() * 0.4) : 0; R(g, x + i, y + top, bw - 1, h - top - cut, c); R(g, x + i, y + top, 1, h - top - cut, ramp[2]);
      for (let k = 0; k < h / 26; k++) { const vy = y + top + r() * (h - cut - 24), vh = 6 + r() * 20; R(g, x + i + 2 + r() * (bw - 4), vy, 1, vh, r() < 0.6 ? PAL.ink : ramp[2]); } if (cut) for (let k = 0; k < bw - 1; k += 2) R(g, x + i + k, y + h - cut, 2, r() * 8, c);
      if (r() < 0.7) { R(g, x + i + bw / 2, y + top + 4, 1, 1, ramp[2]); R(g, x + i + bw / 2, y + h - cut - 6, 1, 1, ramp[2]); } if (r() < 0.12) { const ky = y + h * r() * 0.6 + 6; D(g, x + i + bw / 2, ky, 2, PAL.ink); } i += bw;
    }
  },
  window(g, r, x, y, w, h, lit) {
    const W = PAL.wood; R(g, x - 5, y - 5, w + 10, h + 10, PAL.ink); R(g, x - 4, y - 4, w + 8, h + 8, W[2]); R(g, x - 4, y - 4, w + 8, 1, W[4]); R(g, x - 6, y + h + 3, w + 12, 4, W[3]); R(g, x, y, w, h, lit ? PAL.ember[0] : '#0e080a');
    if (lit) { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) if (j / h * 13 + 1 > BAYER[(j & 3) * 4 + (i & 3)]) R(g, x + i, y + j, 1, 1, PAL.ember[1]); D(g, x + w * 0.6, y + h * 0.72, 5, PAL.ember[2]); D(g, x + w * 0.6, y + h * 0.72, 2, PAL.ember[3]); if (r() < 0.6) P(g, PAL.ink, [x + w * 0.2, y + h, x + w * 0.2, y + h * 0.5, x + w * 0.32, y + h * 0.35, x + w * 0.45, y + h * 0.5, x + w * 0.5, y + h]); }
    else { P(g, '#241a1c', [x, y, x + w * 0.6, y, x + w * 0.35, y + h * 0.3, x + w * 0.45, y + h * 0.42, x, y + h * 0.7]); L(g, x + w * 0.35, y + h * 0.3, x + w, y + h * 0.15, 1, PAL.steel[2]); L(g, x - 4, y + h * 0.75, x + w + 4, y + h * 0.35, 5, W[2]); L(g, x - 4, y + h * 0.75 - 2, x + w + 4, y + h * 0.35 - 2, 1, W[4]); }
    R(g, x + w / 2 - 1, y, 2, h, W[1]); R(g, x, y + h * 0.45, w, 2, W[1]);
  },
  web(g, x, y, s, d = 1) { for (let i = 0; i < 4; i++) { const a = i * 0.5; L(g, x, y, x + Math.cos(a) * s * d, y + Math.sin(a) * s, 1, PAL.steel[2]); } for (const k of [0.4, 0.7, 0.95]) for (let i = 0; i < 3; i++) L(g, x + Math.cos(i * 0.5) * s * k * d, y + Math.sin(i * 0.5) * s * k, x + Math.cos(i * 0.5 + 0.5) * s * k * d, y + Math.sin(i * 0.5 + 0.5) * s * k, 1, PAL.steel[2]); },
  poster(g, r, x, y) { P(g, PAL.bone[1], [x, y, x + 19, y + 1, x + 20, y + 22, x + 13, y + 27, x + 8, y + 24, x - 1, y + 26]); P(g, PAL.bone[2], [x + 1, y + 1, x + 18, y + 2, x + 18, y + 20, x + 1, y + 22]); R(g, x + 3, y + 3, 14, 2, PAL.crimson[1]); D(g, x + 9, y + 12, 4, PAL.earth[2]); R(g, x + 3, y + 9, 13, 1, PAL.earth[1]); for (let i = 0; i < 2; i++) R(g, x + 4, y + 18 + i * 2, 5 + r() * 6, 1, PAL.earth[2]); },
  lantern(g, x, y) { L(g, x, y - 12, x, y - 6, 1, PAL.steel[2]); R(g, x - 3, y - 7, 7, 2, PAL.steel[1]); R(g, x - 3, y - 5, 7, 8, PAL.ember[2]); R(g, x - 1, y - 4, 3, 6, PAL.ember[4]); R(g, x - 4, y + 3, 9, 2, PAL.steel[1]); R(g, x - 4, y - 5, 1, 8, PAL.steel[1]); R(g, x + 4, y - 5, 1, 8, PAL.steel[1]); },
  bone(g, x, y, k) { const B = PAL.bone; if (k === 0) { P(g, B[1], [x, y, x + 9, y - 3, x + 14, y + 1, x + 13, y + 7, x + 9, y + 8, x + 3, y + 8]); D(g, x + 5, y + 3, 2, PAL.ink); D(g, x + 10, y + 3, 1.5, PAL.ink); R(g, x + 4, y + 8, 7, 2, B[0]); } else if (k === 1) { L(g, x, y, x + 13, y + 4, 2, B[1]); D(g, x, y, 2, B[1]); D(g, x + 13, y + 4, 2, B[1]); } else for (let i = 0; i < 4; i++) O(g, x + i * 5, y + 5, 6, B[0], 3.4, 5.6); },
  coffin(g, r, x, y) { const W = PAL.wood; P(g, PAL.ink, [x - 2, y + 6, x + 12, y - 2, x + 62, y + 3, x + 62, y + 21, x + 12, y + 26, x - 2, y + 18]); P(g, W[1], [x, y + 7, x + 12, y, x + 60, y + 5, x + 60, y + 19, x + 12, y + 24, x, y + 17]); L(g, x + 2, y + 9, x + 12, y + 2, 1, W[3]); L(g, x + 12, y + 1, x + 59, y + 6, 1, W[3]); L(g, x + 6, y + 14, x + 56, y + 13, 1, W[0]); R(g, x + 17, y + 6, 2, 12, W[3]); R(g, x + 12, y + 9, 12, 2, W[3]); if (r() < 0.6) { P(g, PAL.ink, [x + 34, y + 4, x + 45, y + 6, x + 42, y + 13, x + 36, y + 11]); L(g, x + 39, y + 9, x + 42, y - 3, 2, PAL.dead[2]); for (let i = 0; i < 3; i++) L(g, x + 42, y - 3, x + 39 + i * 3, y - 8, 1, PAL.dead[2]); } },

  world() {
    const [c, g] = mkCanvas(WORLD_W * A, WORLD_H * A + 64), r = seeded(77), W = PAL.wood, U = PAL.earth, dark = [W[0], W[1], W[2]], mid = [W[1], W[2], W[3]];
    this.lamps = [[6.9, 19.6], [20.1, 19.6], [31.4, 19.5], [45.6, 19.5], [52.6, 18.6], [61, 20.2], [65.4, 20.2], [71.6, 20.2], [48.4, 14.4], [23.4, 11.4]].map(([x, y], i) => ({ x: x * T, y: y * T, i }));
    // Salón
    this.planks(g, r, 7 * Q, 14 * Q, 13 * Q, 8 * Q, dark); this.planks(g, r, 9 * Q, 11 * Q, 8 * Q, 3 * Q, dark, 0.2);
    P(g, W[2], [9 * Q - 12, 11 * Q + 2, 9 * Q - 8, 11 * Q - 8, 17 * Q + 6, 11 * Q - 4, 17 * Q + 12, 11 * Q + 5]); R(g, 9 * Q - 8, 11 * Q - 7, 8 * Q + 12, 1, W[4]); this.planks(g, r, 9 * Q + 22, 11 * Q + 26, 8 * Q - 40, 44, mid, 0.1);
    { const s = Words.get('SALOON', 34, PAL.sand[4], { line: W[0], low: PAL.sand[2] }); g.drawImage(s, 13 * Q - s.width / 2 | 0, 11 * Q + 22); L(g, 11 * Q, 11 * Q + 30, 12 * Q, 11 * Q + 62, 1, W[0]); L(g, 15 * Q, 11 * Q + 28, 14 * Q + 20, 11 * Q + 52, 1, W[0]); }
    this.window(g, r, 9 * Q, 15 * Q + 6, 40, 52, true); this.window(g, r, 12 * Q + 12, 15 * Q + 6, 40, 52, false); this.window(g, r, 16 * Q, 15 * Q + 6, 40, 52, true); this.window(g, r, 7 * Q + 22, 19 * Q + 10, 50, 48, true); this.window(g, r, 17 * Q, 19 * Q + 10, 50, 48, true);
    R(g, 11 * Q + 26, 19 * Q - 2, 72, 98, W[2]); R(g, 11 * Q + 30, 19 * Q + 2, 64, 94, PAL.ink); for (let y = 0; y < 94; y++) for (let x = 0; x < 64; x++) if (y / 94 * 9 > BAYER[(y & 3) * 4 + (x & 3)]) R(g, 11 * Q + 30 + x, 19 * Q + 2 + y, 1, 1, PAL.ember[0]);
    for (const x of [11 * Q + 31, 12 * Q + 31]) { R(g, x, 20 * Q + 2, 30, 40, W[0]); for (let i = 3; i < 38; i += 5) R(g, x + 2, 20 * Q + 2 + i, 26, 3, W[3]); R(g, x, 20 * Q + 2, 30, 2, W[4]); }
    this.poster(g, r, 10 * Q + 10, 19 * Q + 22); this.poster(g, r, 15 * Q + 14, 19 * Q + 26); this.poster(g, r, 11 * Q + 6, 15 * Q + 20); this.web(g, 7 * Q + 2, 18 * Q + 14, 30); this.web(g, 20 * Q - 2, 14 * Q + 14, 26, -1);
    for (let x = 6 * Q; x < 21 * Q; x += 18) { R(g, x, 17 * Q + 2, 3, 30, W[1]); } R(g, 6 * Q, 17 * Q, 9 * Q, 4, W[2]); R(g, 6 * Q, 17 * Q, 9 * Q, 1, W[4]); L(g, 15 * Q, 17 * Q + 2, 17 * Q, 17 * Q + 26, 3, W[2]); R(g, 18 * Q, 17 * Q, 3 * Q, 4, W[2]);
    // Capilla en ruinas, con rosetón encendido
    { const x = 47 * Q + 10, w = 9 * Q; this.planks(g, r, x, 16 * Q, w, 6 * Q, dark, 0.14); P(g, W[0], [x - 16, 16 * Q + 6, x + w * 0.5, 12 * Q + 8, x + w + 16, 16 * Q + 6]); for (let i = 0; i < 9; i++) L(g, x - 10 + i * 9, 16 * Q - i * 7, x + w + 10 - i * 9, 16 * Q - i * 7, 1, W[1]); L(g, x - 16, 16 * Q + 4, x + w * 0.5, 12 * Q + 7, 3, W[2]); L(g, x + w * 0.5, 12 * Q + 7, x + w + 16, 16 * Q + 4, 3, W[2]);
      const t = x + w * 0.5 - 34; this.planks(g, r, t, 8 * Q, 68, 6 * Q, dark, 0); P(g, W[0], [t - 10, 8 * Q + 4, t + 34, 4 * Q, t + 78, 8 * Q + 4]); L(g, t - 10, 8 * Q + 3, t + 34, 4 * Q, 3, W[2]); L(g, t + 36, 4 * Q + 6, t + 43, 2 * Q + 14, 4, W[1]); L(g, t + 27, 3 * Q, t + 54, 3 * Q + 8, 4, W[1]);
      const ry = 10 * Q; D(g, t + 34, ry, 19, PAL.ink); D(g, t + 34, ry, 17, PAL.crimson[1]); for (let i = 0; i < 8; i++) { const a = i * TAU / 8; D(g, t + 34 + Math.cos(a) * 11, ry + Math.sin(a) * 11, 3.5, i % 3 ? PAL.crimson[2] : PAL.ink); } D(g, t + 34, ry, 5, PAL.crimson[3]); this.window(g, r, x + 26, 18 * Q, 28, 58, false); this.window(g, r, x + w - 56, 18 * Q, 28, 58, false); R(g, x + w / 2 - 28, 19 * Q - 8, 56, 104, W[2]); R(g, x + w / 2 - 23, 19 * Q - 3, 46, 99, PAL.ink); this.web(g, x + w / 2 - 22, 19 * Q - 2, 26); }
    // Caballetes de las plataformas: postes, riostras y puntales
    const post = (cc, a, b) => { const x = cc * Q + 11; R(g, x, a * Q, 10, (b - a) * Q, W[1]); R(g, x, a * Q, 2, (b - a) * Q, W[3]); R(g, x + 9, a * Q, 1, (b - a) * Q, PAL.ink); for (let y = a * Q + 12; y < b * Q - 8; y += 24 + r() * 26) R(g, x + 3 + r() * 4, y, 1, 7 + r() * 12, W[0]); P(g, W[2], [x - 12, a * Q + 10, x, a * Q + 24, x, a * Q + 30, x - 16, a * Q + 10]); };
    const brace = (a, b, y0, y1) => { L(g, a * Q + 16, y0 * Q, b * Q + 16, y1 * Q, 4, W[0]); L(g, b * Q + 16, y0 * Q, a * Q + 16, y1 * Q, 4, W[0]); L(g, a * Q + 16, y0 * Q - 2, b * Q + 16, y1 * Q - 2, 1, W[2]); };
    brace(23, 28, 12, 17); brace(23, 28, 17, 22); brace(34, 42, 18.4, 24); brace(61, 69, 13.4, 17);
    for (const p of [[6, 18, 22], [20, 18, 22], [23, 10, 22], [28, 10, 22], [31, 18, 22], [45, 18, 22], [34, 14, 24], [42, 14, 24], [48, 13, 22], [54, 13, 22], [57, 19, 22], [61, 13, 17], [69, 13, 17]]) post(...p);
    // Cadalso de la campana
    for (const x of [35 * Q + 26, 41 * Q - 6]) { R(g, x, 10 * Q, 9, 4 * Q, W[2]); R(g, x, 10 * Q, 2, 4 * Q, W[4]); } P(g, W[1], [34 * Q + 20, 10 * Q + 6, 38 * Q + 16, 8 * Q + 8, 42 * Q + 12, 10 * Q + 6]); for (let i = 0; i < 6; i++) L(g, 35 * Q + i * 8, 10 * Q - i * 7, 42 * Q - i * 9, 10 * Q - i * 7, 1, W[3]); L(g, 34 * Q + 20, 10 * Q + 4, 38 * Q + 16, 8 * Q + 8, 3, W[3]); L(g, 38 * Q + 16, 8 * Q + 8, 42 * Q + 12, 10 * Q + 4, 3, W[3]); R(g, 35 * Q + 8, 10 * Q - 2, 6 * Q + 16, 8, W[3]); R(g, 35 * Q + 8, 10 * Q - 2, 6 * Q + 16, 1, W[5]);
    for (const [x, l] of [[36.3, 26], [40.2, 34]]) { L(g, x * Q, 14 * Q + 10, x * Q, 14 * Q + 10 + l, 2, PAL.sand[2]); O(g, x * Q, 14 * Q + 18 + l, 7, PAL.sand[2], 0, TAU, 2); R(g, x * Q - 2, 14 * Q + 6 + l, 5, 7, PAL.sand[3]); }
    // Mina
    R(g, 58 * Q, 19 * Q, 16 * Q, 3 * Q, '#0d0709'); for (let i = 0; i < 260; i++) { const x = 58 * Q + r() * 16 * Q, y = 19 * Q + r() * 90; L(g, x, y, x + 4 + r() * 10, y + 2 + r() * 5, 1, r() < 0.5 ? U[0] : U[1]); }
    for (const x of [60.2, 63.6, 66.6, 70.4]) { const vx = x * Q, vy = 19 * Q + 20 + r() * 40; for (let i = 0; i < 5; i++) L(g, vx + i * 6, vy + Math.sin(i * 2) * 6, vx + 6 + i * 6, vy + Math.sin(i * 2 + 2) * 6, 2, PAL.violet[i % 2 + 1]); R(g, vx + 13, vy + 2, 2, 2, PAL.violet[3]); }
    for (let i = 59; i < 74; i += 4) { R(g, i * Q, 19 * Q, 10, 96, W[1]); R(g, i * Q, 19 * Q, 2, 96, W[3]); P(g, W[2], [i * Q - 18, 19 * Q, i * Q + 28, 19 * Q, i * Q + 24, 19 * Q + 9, i * Q - 14, 19 * Q + 8]); L(g, i * Q + 10, 19 * Q + 30, i * Q + 26, 19 * Q + 8, 4, W[1]); } this.web(g, 63 * Q + 12, 19 * Q + 10, 24);
    { const x = 65 * Q, y = 22 * Q; P(g, PAL.steel[1], [x - 24, y - 30, x + 26, y - 30, x + 19, y - 8, x - 17, y - 8]); R(g, x - 26, y - 32, 54, 3, PAL.steel[2]); for (const i of [-10, 12]) { D(g, x + i, y - 6, 5, PAL.steel[2]); D(g, x + i, y - 6, 2, PAL.ink); } for (let i = 0; i < 6; i++) D(g, x - 16 + i * 7, y - 33 - i % 2 * 3, 4, i === 3 ? PAL.violet[2] : U[2]); }
    // Tumbas en superficie y vegetación seca
    for (const x of [21.6, 27, 30.2, 46, 51, 55.4, 60.4, 64.6, 67.6, 72.4]) { const px = x * Q, y = (x > 58 ? 17 : 22) * Q, k = r(); P(g, U[2], [px - 12, y + 2, px - 4, y - 5, px + 16, y - 6, px + 26, y + 2]); if (k < 0.5) { P(g, PAL.steel[1], [px - 2, y, px - 1, y - 24, px + 4, y - 31, px + 13, y - 31, px + 18, y - 24, px + 19, y]); P(g, PAL.steel[2], [px + 6, y - 31, px + 13, y - 31, px + 18, y - 24, px + 18, y - 3, px + 14, y - 22]); R(g, px + 7, y - 25, 2, 10, PAL.ink); R(g, px + 4, y - 22, 8, 2, PAL.ink); L(g, px + 1, y - 12, px + 8, y - 4, 1, PAL.ink); } else { L(g, px + 8, y, px + 5, y - 40, 5, W[2]); L(g, px - 6, y - 27, px + 18, y - 31, 5, W[2]); L(g, px - 6, y - 29, px + 18, y - 33, 1, W[4]); L(g, px + 1, y - 26, px + 10, y - 33, 2, PAL.sand[2]); } }
    { const br = (x, y, a, l, w) => { if (l < 5) return; const nx = x + Math.cos(a) * l, ny = y + Math.sin(a) * l; L(g, x, y, nx, ny, Math.max(1, w), U[1]); if (w > 2) L(g, x + w / 2, y, nx + w / 2 - 1, ny, 1, U[3]); br(nx, ny, a - 0.4 - r() * 0.4, l * 0.72, w - 2); br(nx, ny, a + 0.3 + r() * 0.5, l * 0.66, w - 2); }; br(21.6 * Q + 40, 22 * Q, -1.7, 44, 10); br(3.6 * Q, 22 * Q, -1.4, 50, 10); }
    this.tiles(g, r); this.canvas = c;
    // Copia iluminada: los disparos y faroles revelan esta versión a través de una máscara
    const [l, lg] = mkCanvas(c.width, c.height); lg.drawImage(c, 0, 0); lg.globalCompositeOperation = 'color-dodge'; lg.fillStyle = '#a8764a'; lg.fillRect(0, 0, c.width, c.height); lg.globalCompositeOperation = 'lighter'; lg.fillStyle = '#26130a'; lg.fillRect(0, 0, c.width, c.height); lg.globalCompositeOperation = 'destination-in'; lg.drawImage(c, 0, 0); this.lit = l;
    for (const k of this.lamps) { Light.reveal(g, k.x * A, k.y * A, 92, 0.62); this.lantern(g, k.x * A, k.y * A); }
    this.stain = mkCanvas(c.width, c.height);
  },
  tiles(g, r) {
    const U = PAL.earth, W = PAL.wood, S = PAL.sand, open = (x, y) => World.at(x, y) !== ROCK;
    for (let y = 0; y < MH + 2; y++) for (let x = 0; x < MW; x++) {
      const t = y >= MH ? ROCK : World.at(x, y), px = x * Q, py = y * Q;
      if (t === ROCK) {
        R(g, px, py, Q, Q, U[0]);
        for (let i = 0; i < 6; i++) { const a = r() * 26, b = r() * 30, n = 3 + r() * 9; L(g, px + a, py + b, px + a + n * 0.8, py + b - n * 0.5, 1, r() < 0.65 ? U[1] : PAL.ink); } // trama de buril
        if (r() < 0.16) { const sx = px + 4 + r() * 18, sy = py + 12 + r() * 12; P(g, U[2], [sx, sy, sx + 4, sy - 4, sx + 9, sy - 1, sx + 7, sy + 4, sx + 1, sy + 4]); L(g, sx + 1, sy - 1, sx + 5, sy - 4, 1, U[4]); }
      } else if (t === CRATE) {
        R(g, px, py, Q, Q, PAL.ink); R(g, px + 1, py + 1, 30, 30, W[2]); for (let i = 7; i < 30; i += 7) R(g, px + i, py + 2, 1, 28, W[0]); L(g, px + 5, py + 5, px + 26, py + 26, 5, W[3]); L(g, px + 6, py + 3, px + 27, py + 24, 1, W[4]); for (const [a, b, w, h] of [[1, 1, 30, 5], [1, 26, 30, 5], [1, 1, 5, 30], [26, 1, 5, 30]]) R(g, px + a, py + b, w, h, W[3]);
        R(g, px + 1, py + 1, 30, 1, S[4]); R(g, px + 1, py + 1, 1, 30, W[4]); R(g, px + 5, py + 6, 21, 1, W[0]); for (const [a, b] of [[3, 3], [27, 3], [3, 28], [27, 28]]) R(g, px + a, py + b, 1, 1, PAL.ink); if (r() < 0.6) P(g, PAL.ink, [px + 18, py + 31, px + 21, py + 26, px + 25, py + 31]);
      }
    }
    for (let y = 1; y < MH; y++) for (let x = 0; x < MW; x++) { // superficie: costra, raíces, hierba y paredes
      if (World.at(x, y) !== ROCK) continue; const px = x * Q, py = y * Q;
      if (x > 0 && open(x - 1, y)) for (let i = 0; i < Q; i += 2) R(g, px, py + i, 2 + r() * 5, 2, r() < 0.5 ? U[3] : U[2]);
      if (x < MW - 1 && open(x + 1, y)) for (let i = 0; i < Q; i += 2) { const n = 2 + r() * 5; R(g, px + Q - n, py + i, n, 2, r() < 0.6 ? U[2] : U[3]); }
      if (!open(x, y - 1)) continue;
      for (let i = 0; i < Q; i++) { const h = 6 + Math.sin((px + i) * 0.13) * 2 + r() * 4 | 0; R(g, px + i, py, 1, h, U[4]); R(g, px + i, py + h, 1, 2 + r() * 5, U[2]); if (r() < 0.5) R(g, px + i, py + 1 + r() * 4, 1, 1, r() < 0.5 ? S[2] : U[2]); }
      R(g, px, py, Q, 1, S[4]); R(g, px, py + 1, Q, 1, S[2]); if (r() < 0.3) { const a = px + r() * 26; L(g, a, py + 8, a + r() * 14 - 7, py + 22 + r() * 8, 1, U[3]); }
      if (r() < 0.45 && World.at(x, y - 1) === AIR) { const a = px + 5 + r() * 22; for (let i = 0; i < 5; i++) L(g, a + i, py - 1, a + i * 3 - 6 + r() * 3, py - 5 - r() * 7, 1, r() < 0.5 ? S[2] : S[1]); } if (r() < 0.2) R(g, px + r() * 28, py - 2, 3, 2, U[3]);
    }
    for (const [x, y] of [[8, 24.2], [16.5, 24.8], [26, 24], [48, 24.4], [55.5, 24.9], [64, 23.6]]) this.coffin(g, r, x * Q, y * Q); // seis tumbas bajo el pueblo
    for (let i = 0; i < 26; i++) { const x = 2 + r() * 71, y = 23.4 + r() * 4; if (x > 32 && x < 45 && y < 25.4) continue; this.bone(g, x * Q, y * Q, i % 3); }
    for (let y = 0; y < MH; y++) for (let x = 0; x < MW; x++) if (World.at(x, y) === PLAT) { // tablones de plataforma
      const px = x * Q, py = y * Q, e = World.at(x + 1, y) !== PLAT, s = World.at(x - 1, y) !== PLAT; R(g, px, py, Q, 11, PAL.ink); R(g, px, py, Q, 7, W[3]); R(g, px, py, Q, 1, S[4]); R(g, px, py + 1, Q, 1, W[5]); R(g, px, py + 7, Q, 2, W[1]); const j = 5 + r() * 20 | 0; R(g, px + j, py + 1, 1, 7, W[0]); R(g, px + j - 2, py + 3, 1, 1, PAL.ink); L(g, px + 2, py + 4, px + 5 + r() * 18, py + 4, 1, W[2]); if (r() < 0.3) R(g, px + r() * 28, py + 9, 2, 2 + r() * 6, W[1]); if (r() < 0.15) L(g, px + 12, py + 9, px + 14, py + 20 + r() * 10, 1, PAL.sand[1]); if (e) R(g, px + 30, py + 1, 2, 7, W[4]); if (s) R(g, px, py + 1, 2, 7, W[4]);
    }
    for (let x = 33 * Q; x < 44 * Q; x += 19) { R(g, x, 24 * Q + 1, 12, 5, W[1]); R(g, x, 24 * Q + 1, 12, 1, W[3]); } R(g, 33 * Q, 24 * Q - 3, 11 * Q, 3, PAL.steel[2]); R(g, 33 * Q, 24 * Q - 3, 11 * Q, 1, PAL.steel[4]); for (let i = 0; i < 40; i++) R(g, 33 * Q + r() * 11 * Q, 24 * Q - 3, 5, 2, PAL.ember[0]);
    const m = Words.get('MINA', 26, PAL.sand[2], { line: PAL.ink, low: W[3] }); this.planks(g, r, 59 * Q - 4, 17 * Q + 24, m.width + 6, 32, [W[1], W[2], W[3]], 0); g.drawImage(m, 59 * Q, 17 * Q + 20);
  },

  // Mancha de tinta que queda pegada solo donde hay decorado
  splat(x, y, size, col) {
    if (!ART.stains || !this.stain) return; const n = size * 2 + 60, [t, g] = this.tmp || (this.tmp = mkCanvas(220, 220)); if (n > 220) return; g.globalCompositeOperation = 'source-over'; g.clearRect(0, 0, 220, 220); const m = n / 2;
    star(g, col, m, m, size * 0.35, size * 0.8, 9, vr() * 50); for (let i = 0; i < 9; i++) { const a = vrnd(0, TAU), d = size * vrnd(0.5, 1.2); D(g, m + Math.cos(a) * d, m + Math.sin(a) * d, vrnd(0.5, 2.6), col); } for (let i = 0; i < 3; i++) R(g, m + vrnd(-size, size) * 0.4, m, 2, size * vrnd(0.5, 1), col);
    const ox = Math.round(x - m), oy = Math.round(y - m); g.globalCompositeOperation = 'destination-in'; g.drawImage(this.canvas, -ox, -oy); this.stain[1].globalAlpha = 0.8; this.stain[1].drawImage(t, 0, 0, n, n, ox, oy, n, n); this.stain[1].globalAlpha = 1;
  },
  clean(k = 1) { const [c, g] = this.stain || []; if (!g) return; if (k >= 1) g.clearRect(0, 0, c.width, c.height); else { g.globalCompositeOperation = 'destination-out'; g.fillStyle = `rgba(0,0,0,${k})`; g.fillRect(0, 0, c.width, c.height); g.globalCompositeOperation = 'source-over'; } },

  // Objeto horneado una vez: fn dibuja con el origen en (40, 60)
  item(key, fn) { const m = this.items || (this.items = {}); if (!m[key]) { const im = Assets.frame('i:' + key); if (im) return m[key] = im; const [c, g] = mkCanvas(80, 90); g.translate(40, 60); fn(g); m[key] = c; if (Sprites.spy) Sprites.spy('i:' + key, c); } return m[key]; },
  props(g, t, inside) {
    const w = World, W = PAL.wood, S = PAL.steel;
    if (w.gateY < 48 && inside(58 * Q, 20 * Q, 60)) { const h = 96 - Math.round(w.gateY * A), x = 58 * Q, y = 19 * Q; R(g, x, y, 32, h, '#0b060899'); for (let i = 0; i < 4; i++) { R(g, x + i * 8 + 2, y, 4, h, S[2]); R(g, x + i * 8 + 2, y, 1, h, S[4]); P(g, S[2], [x + i * 8 + 2, y + h - 1, x + i * 8 + 6, y + h - 1, x + i * 8 + 4, y + h + 6 - (h > 90 ? 6 : 0)]); } for (let j = 14; j < h; j += 28) { R(g, x, y + j, 32, 4, S[1]); R(g, x, y + j, 32, 1, S[3]); for (let i = 0; i < 4; i++) R(g, x + i * 8 + 3, y + j + 1, 2, 2, PAL.ember[1]); } }
    if (w.at(68, 20) === PLANKS && inside(68 * Q, 20 * Q, 60)) for (let i = 0; i < 6; i++) { const y = 19 * Q + i * 16, k = i % 2; P(g, PAL.ink, [68 * Q - 5, y, 69 * Q + 5, y + 2, 69 * Q + 4, y + 16, 68 * Q - 4, y + 15]); P(g, W[k + 2], [68 * Q - 3 + k * 2, y + 1, 69 * Q + 3, y + 3 - k, 69 * Q + 2, y + 14, 68 * Q - 3, y + 13]); L(g, 68 * Q, y + 2, 69 * Q, y + 3, 1, W[4]); L(g, 68 * Q + 4, y + 8, 69 * Q - 6, y + 7, 1, W[0]); R(g, 68 * Q + 1, y + 6, 2, 2, S[3]); R(g, 69 * Q - 3, y + 7, 2, 2, S[3]); }
    if (w.bottle.on) g.drawImage(this.item('bottle', g => { const x = 0, y = 0; P(g, PAL.ink, [x - 8, y, x - 8, y - 17, x - 4, y - 21, x - 4, y - 30, x + 4, y - 30, x + 4, y - 21, x + 8, y - 17, x + 8, y]); P(g, PAL.ember[1], [x - 6, y - 1, x - 6, y - 16, x - 2, y - 20, x - 2, y - 26, x + 2, y - 26, x + 2, y - 20, x + 6, y - 16, x + 6, y - 1]); R(g, x - 6, y - 13, 12, 8, PAL.bone[3]); R(g, x - 2, y - 11, 4, 4, PAL.ink); R(g, x - 2, y - 29, 4, 3, W[4]); R(g, x - 5, y - 16, 2, 14, PAL.ember[3]); }), w.bottle.x * A - 40, w.bottle.y * A - 60);
    if (w.relic.on) { const x = w.relic.x * A, y = w.relic.y * A - 26 + Math.sin(t * 3) * 3; star(g, PAL.ember[0], x, y, 14, 22, 8, 2, t * 0.6); O(g, x, y - 2, 11, PAL.ink, -0.8, 3.94, 6); O(g, x, y - 2, 10, PAL.ember[3], -0.7, 3.84, 4); O(g, x, y - 2, 10, PAL.ember[4], 1.6, 3.4, 1); }
    if (inside(w.target.x * A, w.target.y * A, 160)) { const x = w.target.x * A, y = w.target.y * A, B = PAL.bone; R(g, x - 3, y, 6, 17 * Q - y, W[1]); R(g, x - 3, y, 1, 17 * Q - y, W[3]); D(g, x, y, 18, PAL.ink); if (w.target.hit) { D(g, x, y, 16, W[1]); D(g, x, y, 10, W[2]); star(g, PAL.ink, x, y, 2, 11, 6, 4); } else { for (const [q, c] of [[16, B[2]], [12, PAL.crimson[2]], [8, B[3]], [4, PAL.crimson[3]]]) D(g, x, y, q, c); L(g, x - 14, y - 6, x - 5, y - 3, 1, B[0]); R(g, x + 6, y + 7, 2, 2, PAL.ink); if (t % 1.2 < 0.6) O(g, x, y, 21, PAL.ember[3], 0, TAU, 2); } }
    if (inside(w.bell.x * A, w.bell.y * A, 80)) { // campana
      const b = w.bell, sw = Math.sin(t * 9) * b.swing * 14, on = b.cd <= 0, C = on ? [PAL.wood[2], PAL.sand[2], PAL.sand[3], PAL.sand[5]] : [S[0], S[1], S[2], S[3]], x = b.x * A, y = b.y * A; L(g, x, 10 * Q + 6, x + sw * 0.4, y - 20, 3, W[4]); R(g, x - 8, 10 * Q + 4, 17, 5, S[1]);
      const e = i => i < 5 ? 5 + i * 1.6 : i < 25 ? 13 + (i - 5) * 0.12 + ((i - 5) / 20) ** 3 * 3 : 18 + (i - 25) * 0.9; for (let i = -1; i < 34; i++) { const q = e(Math.max(0, i)), ox = x + sw * (i + 14) / 40; R(g, ox - q - 2, y - 19 + i, q * 2 + 4, 1, PAL.ink); } for (let i = 0; i < 32; i++) { const q = e(i), ox = x + sw * (i + 14) / 40; R(g, ox - q, y - 18 + i, q * 2, 1, C[1]); R(g, ox - q * 0.2, y - 18 + i, q * 1.2, 1, C[2]); R(g, ox + q * 0.45, y - 18 + i, 3, 1, C[3]); if (i === 9 || i === 24) R(g, ox - q, y - 18 + i, q * 2, 2, C[0]); } L(g, x - 5 + sw * 0.6, y - 4, x - 1 + sw * 0.7, y + 6, 1, PAL.ink); D(g, x + sw * 1.5, y + 17, 4, PAL.ink); D(g, x + sw * 1.5, y + 17, 2.5, S[2]);
      if (Game.mode === 'play' && Game.wave === 0) { const ay = y + 40 + Math.sin(t * 5) * 5; P(g, PAL.ink, [x, ay - 5, x + 15, ay + 13, x + 6, ay + 13, x + 6, ay + 25, x - 6, ay + 25, x - 6, ay + 13, x - 15, ay + 13]); P(g, PAL.ember[3], [x, ay - 1, x + 10, ay + 11, x + 3, ay + 11, x + 3, ay + 22, x - 3, ay + 22, x - 3, ay + 11, x - 10, ay + 11]); }
    }
    this.barrels(g, inside);
  },
  barrels(g, inside) { const S = PAL.steel;
    for (const k of World.barrels) if (k.on && inside(k.x * A, k.y * A, 40)) g.drawImage(this.item(k.fuse > 0 ? 'barrel!' : 'barrel', g => { const x = 0, y = 0, hot = k.fuse > 0; P(g, PAL.ink, [x - 13, y, x - 15, y - 10, x - 15, y - 25, x - 12, y - 35, x + 12, y - 35, x + 15, y - 25, x + 15, y - 10, x + 13, y]); P(g, hot ? PAL.ember[4] : PAL.crimson[1], [x - 11, y - 1, x - 13, y - 10, x - 13, y - 25, x - 10, y - 33, x + 10, y - 33, x + 13, y - 25, x + 13, y - 10, x + 11, y - 1]); if (hot) return; P(g, PAL.crimson[2], [x, y - 1, x, y - 33, x + 10, y - 33, x + 13, y - 25, x + 13, y - 10, x + 11, y - 1]); R(g, x + 7, y - 31, 2, 29, PAL.crimson[3]); for (const u of [-28, -9]) { R(g, x - 14, y + u, 28, 4, S[1]); R(g, x + 2, y + u, 11, 1, S[3]); } for (const u of [-6, 0]) R(g, x + u, y - 32, 1, 31, PAL.crimson[0]); P(g, PAL.bone[3], [x - 6, y - 21, x - 3, y - 24, x + 4, y - 24, x + 7, y - 20, x + 5, y - 15, x + 3, y - 12, x - 3, y - 12, x - 5, y - 15]); R(g, x - 4, y - 19, 3, 3, PAL.ink); R(g, x + 2, y - 19, 3, 3, PAL.ink); R(g, x - 1, y - 14, 1, 2, PAL.ink); R(g, x + 1, y - 14, 1, 2, PAL.ink); L(g, x + 3, y - 34, x + 7, y - 40, 1, PAL.sand[3]); }), Math.round(k.x * A) - 40, Math.round(k.y * A) - 60);
  },
};
