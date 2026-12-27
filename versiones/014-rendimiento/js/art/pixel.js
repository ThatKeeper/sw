// Herramientas de dibujo en píxeles de arte, siempre sin suavizado, y horneado de sprites entintados.
const A = ART.density, TAU = Math.PI * 2;
const mkCanvas = (w, h, read = false) => { const c = document.createElement('canvas'); c.width = Math.max(1, Math.ceil(w)); c.height = Math.max(1, Math.ceil(h)); const g = c.getContext('2d', { willReadFrequently: read }); g.imageSmoothingEnabled = false; return [c, g]; };
const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
function seeded(s) { return () => { s = s + 0x6d2b79f5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
// Azar visual propio: el arte no consume Math.random, que pertenece a la simulación.
const vr = seeded(1234), vrnd = (a, b) => a + vr() * (b - a), vpick = a => a[vr() * a.length | 0];

const R = (g, x, y, w, h, c) => { g.fillStyle = c; g.fillRect(Math.round(x), Math.round(y), Math.round(w), Math.round(h)); };
function L(g, x0, y0, x1, y1, th, c) {
  g.fillStyle = c; const n = Math.max(1, Math.ceil(Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)))), o = (th - 1) / 2;
  for (let i = 0; i <= n; i++) g.fillRect(Math.round(x0 + (x1 - x0) * i / n - o), Math.round(y0 + (y1 - y0) * i / n - o), th, th);
}
function D(g, x, y, r, c) {
  g.fillStyle = c; x = Math.round(x); y = Math.round(y);
  for (let j = -Math.floor(r); j <= r; j++) { const w = Math.floor(Math.sqrt(r * r - j * j) + 0.3); g.fillRect(x - w, y + j, w * 2 + 1, 1); }
}
function O(g, x, y, r, c, a0 = 0, a1 = TAU, th = 1) {
  g.fillStyle = c; const n = Math.max(4, Math.ceil(r * Math.abs(a1 - a0)));
  for (let i = 0; i < n; i++) { const a = a0 + (a1 - a0) * i / n; g.fillRect(Math.round(x + Math.cos(a) * r), Math.round(y + Math.sin(a) * r), th, th); }
}
// Polígono relleno por líneas de barrido: P(g, color, [x, y, x, y, ...])
function P(g, c, p) {
  g.fillStyle = c; let lo = 1e9, hi = -1e9; const n = p.length;
  for (let i = 1; i < n; i += 2) { if (p[i] < lo) lo = p[i]; if (p[i] > hi) hi = p[i]; }
  for (let y = Math.round(lo); y < hi; y++) {
    const v = y + 0.5, xs = [];
    for (let i = 0; i < n; i += 2) { const j = (i + 2) % n, y0 = p[i + 1], y1 = p[j + 1]; if ((y0 <= v) !== (y1 <= v)) xs.push(p[i] + (v - y0) / (y1 - y0) * (p[j] - p[i])); }
    xs.sort((a, b) => a - b);
    for (let i = 0; i + 1 < xs.length; i += 2) { const a = Math.round(xs[i]); g.fillRect(a, y, Math.max(1, Math.round(xs[i + 1]) - a), 1); }
  }
}
const spin = (p, a, ox = 0, oy = 0, k = 1) => { const c = Math.cos(a), s = Math.sin(a), q = []; for (let i = 0; i < p.length; i += 2) q.push(ox + (p[i] * c - p[i + 1] * s) * k, oy + (p[i] * s + p[i + 1] * c) * k); return q; };
// Miembro afilado con extremos redondos
function limb(g, c, x0, y0, w0, x1, y1, w1) {
  const d = Math.hypot(x1 - x0, y1 - y0) || 1, nx = -(y1 - y0) / d / 2, ny = (x1 - x0) / d / 2;
  P(g, c, [x0 + nx * w0, y0 + ny * w0, x1 + nx * w1, y1 + ny * w1, x1 - nx * w1, y1 - ny * w1, x0 - nx * w0, y0 - ny * w0]);
  D(g, x0, y0, (w0 - 1) / 2, c); D(g, x1, y1, (w1 - 1) / 2, c);
}
// Rodilla o codo: articulación entre dos huesos de largo l. side = 1 dobla hacia delante.
function joint(x0, y0, x1, y1, l, side = 1) {
  const dx = x1 - x0, dy = y1 - y0, d = Math.min(Math.hypot(dx, dy) || 1, l * 2 - 0.1), h = Math.sqrt(l * l - d * d / 4);
  return [(x0 + x1) / 2 + dy / d * h * side, (y0 + y1) / 2 - dx / d * h * side];
}
// Estrella de cómic irregular
function star(g, c, x, y, r0, r1, n, seed = 0, rot = 0, sx = 1) {
  const p = []; for (let i = 0; i < n * 2; i++) { const a = rot + i * Math.PI / n, k = Math.abs(Math.sin(seed * 7.3 + i * 12.9898) * 43758.5) % 1, r = i % 2 ? r0 * (0.8 + k * 0.4) : r1 * (0.6 + k * 0.55); p.push(x + Math.cos(a) * r * sx, y + Math.sin(a) * r); }
  P(g, c, p);
}

// --- Horneado ---
// Pinta fn una vez, añade luz de contorno, rayado de grabado y línea de tinta de grosor variable, y guarda el resultado.
// Para usar sprites definitivos basta con llenar Sprites.override[clave] con una imagen del mismo tamaño y origen.
const EMIT = new Set([...PAL.ember.slice(2), ...PAL.violet.slice(3), PAL.crimson[4]].map(h => parseInt(h.slice(1), 16)));
const [preC, preG] = mkCanvas(420, 360, true);
const Sprites = {
  cache: new Map(), override: {}, W: 200, H: 170, OX: 100, OY: 130,
  get(key, dir, fn, o = {}) {
    if (this.override[key]) { const c = this.override[key]; c.ox ??= this.OX; c.oy ??= this.OY; return c; }
    const k = key + (dir < 0 ? '<' : '>') + (o.line || ''); let c = this.cache.get(k);
    if (!c) { if (this.cache.size > 900) this.cache.clear(); c = Assets.frame(k) || this.bake(fn, dir, o); if (this.spy) this.spy(k, c); this.cache.set(k, c); }
    return c;
  },
  bake(fn, dir, { line = PAL.ink, rim = PAL.sand[5], big = false } = {}) { // big: lienzo doble para jefes y colosos
    const [W, H, OX, OY] = big ? [400, 340, 200, 270] : [this.W, this.H, this.OX, this.OY], [c, g] = mkCanvas(W, H, true); c.ox = OX; c.oy = OY;
    preG.setTransform(1, 0, 0, 1, 0, 0); preG.clearRect(0, 0, 420, 360); preG.translate(OX, OY); fn(preG); preG.setTransform(1, 0, 0, 1, 0, 0);
    if (dir < 0) { g.translate(OX * 2, 0); g.scale(-1, 1); } g.drawImage(preC, 0, 0); g.setTransform(1, 0, 0, 1, 0, 0);
    const im = g.getImageData(0, 0, W, H), s = im.data, d = new Uint8ClampedArray(s), rc = rgb(rim), lc = rgb(line), op = (x, y) => x >= 0 && y >= 0 && x < W && y < H && s[(y * W + x) * 4 + 3] > 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const i = (y * W + x) * 4;
      if (op(x, y)) {
        if (EMIT.has(s[i] << 16 | s[i + 1] << 8 | s[i + 2])) continue;
        let k = 1;
        if (!op(x + 1, y - 1) || !op(x, y - 1)) { for (let j = 0; j < 3; j++) d[i + j] = s[i + j] + (rc[j] - s[i + j]) * ART.rim * (op(x + 1, y) ? 0.45 : 1); continue; }
        if (!op(x - 2, y + 1) || !op(x - 1, y + 2)) k = ART.shade;
        else if ((!op(x - 6, y + 2) || !op(x - 2, y + 6)) && (x * dir + y) % 3 === 0) k = ART.hatch;
        for (let j = 0; j < 3; j++) d[i + j] = s[i + j] * k;
      } else if (op(x + 1, y) || op(x - 1, y) || op(x, y + 1) || op(x, y - 1) || op(x + 2, y - 1) || op(x + 1, y - 1)) { d[i] = lc[0]; d[i + 1] = lc[1]; d[i + 2] = lc[2]; d[i + 3] = 255; }
    }
    im.data.set(d); g.putImageData(im, 0, 0); return c;
  },
  // Versión de un solo color para destellos y siluetas
  flat(c, col) {
    const m = c.flat || (c.flat = {}); if (m[col]) return m[col];
    const [f, g] = mkCanvas(c.width, c.height); f.ox = c.ox; f.oy = c.oy; g.drawImage(c, 0, 0); g.globalCompositeOperation = 'source-in'; g.fillStyle = col; g.fillRect(0, 0, c.width, c.height); return m[col] = f;
  },
};
// Rótulos: la tipografía se convierte en píxeles puros, con tinta alrededor
const Words = {
  cache: new Map(),
  get(txt, size, fill, { line = PAL.ink, th = 2, tilt = 0, low = null } = {}) {
    const key = [txt, size, fill, line, th, tilt, low].join('|'); let c = this.cache.get(key); if (c) return c;
    if (this.cache.size > 120) this.cache.clear();
    const [m, mg] = mkCanvas(1, 1), font = size + 'px Rye, "IM Fell English", Georgia, serif'; mg.font = font;
    const w = Math.ceil(mg.measureText(txt).width) + 12 + th * 2, h = Math.ceil(size * 1.5) + th * 2 + Math.abs(tilt) * w | 0, [t, g] = mkCanvas(w, h, true);
    g.font = font; g.textBaseline = 'middle'; g.setTransform(1, tilt, 0, 1, 0, tilt < 0 ? -tilt * w : 0); g.fillStyle = '#fff'; g.fillText(txt, 6 + th, (h - Math.abs(tilt) * w) / 2 + size * 0.04); g.setTransform(1, 0, 0, 1, 0, 0);
    const im = g.getImageData(0, 0, w, h), a = im.data, on = new Uint8Array(w * h), f = rgb(fill), lo = rgb(low || fill), li = rgb(line);
    for (let i = 0; i < w * h; i++) on[i] = a[i * 4 + 3] > 118;
    const near = (x, y) => { for (let j = -th; j <= th; j++) for (let i = -th; i <= th; i++) if (i * i + j * j <= th * th + 1 && x + i >= 0 && x + i < w && y + j >= 0 && y + j < h && on[(y + j) * w + x + i]) return true; return false; };
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const i = y * w + x, q = i * 4, s = on[i], v = s ? (y > h * 0.52 && (y > h * 0.62 || (x + y) % 2) ? lo : f) : li;
      a[q] = v[0]; a[q + 1] = v[1]; a[q + 2] = v[2]; a[q + 3] = s || (th && near(x, y)) ? 255 : 0;
    }
    g.putImageData(im, 0, 0); this.cache.set(key, t); return t;
  },
};
