// Dibujo a baja resolución con píxel entero: la vista siempre llena la ventana.
const View = { s: 3, w: 480, h: 270, cv: document.getElementById('game') };
const G = View.cv.getContext('2d');
const mkCanvas = (w, h) => { const c = document.createElement('canvas'); c.width = w; c.height = h; const g = c.getContext('2d'); g.imageSmoothingEnabled = false; return [c, g]; };
const INK = '#160c0e';

// Primitivas de píxel: rectángulo, línea gruesa, disco y arco
const R = (g, x, y, w, h, c) => { g.fillStyle = c; g.fillRect(Math.round(x), Math.round(y), w, h); };
function L(g, x0, y0, x1, y1, th, c) {
  g.fillStyle = c; const n = Math.max(1, Math.ceil(Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)))), o = (th - 1) / 2;
  for (let i = 0; i <= n; i++) g.fillRect(Math.round(x0 + (x1 - x0) * i / n - o), Math.round(y0 + (y1 - y0) * i / n - o), th, th);
}
function D(g, x, y, r, c) {
  g.fillStyle = c;
  for (let j = -Math.floor(r); j <= r; j++) { const w = Math.floor(Math.sqrt(r * r - j * j) + 0.3); g.fillRect(Math.round(x) - w, Math.round(y) + j, w * 2 + 1, 1); }
}
function O(g, x, y, r, c, a0 = 0, a1 = 6.2832, th = 1) {
  g.fillStyle = c; const n = Math.max(4, Math.ceil(r * Math.abs(a1 - a0)));
  for (let i = 0; i < n; i++) { const a = a0 + (a1 - a0) * i / n; g.fillRect(Math.round(x + Math.cos(a) * r), Math.round(y + Math.sin(a) * r), th, th); }
}
function seeded(s) { return () => { s = s + 0x6d2b79f5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

// Revólver en mano: tres dibujos, uno por estado legible del mecanismo
const GUNPAL = { s: '#c3c8cc', c: '#8b9198', d: '#26262b', h: '#6d737a', t: '#6d737a', w: '#9a5426' };
const GUNART = {
  closed: ['...hh........s..', '.hssssssssssssss', '..scccccssssssss', '..scdcdcss......', '..scccccs.......', '.wws.t..........', 'www.t...........', 'ww..............'],
  loose: ['...hh........s..', '.hssssssssssssss', '..s.....ssssssss', '..scccccss......', '..scdcdcs.......', '.wwccccc........', 'www.t...........', 'ww..............'],
  open: ['...hh........s..', '.hssssssssssssss', '..s.....ssssssss', '..sssssss.......', '.wws.s..........', 'www.ccccc.......', 'ww..cdcdc.......', '....ccccc.......', '....ccccc.......'],
};
const gunCache = {};
function drawGun(g, name, ang, x, y) { // rotación por vecino más próximo para conservar el píxel
  const k = Math.round(ang / 0.13), key = name + k;
  if (!gunCache[key]) {
    const [c, q] = mkCanvas(36, 36), a = k * 0.13, ca = Math.cos(a), sa = Math.sin(a), art = GUNART[name];
    for (let j = 0; j < 36; j++) for (let i = 0; i < 36; i++) {
      const u = i - 18, v = j - 18, ch = art[Math.round(-u * sa + v * ca + 5)]?.[Math.round(u * ca + v * sa + 2)];
      if (ch && ch !== '.') R(q, i, j, 1, 1, GUNPAL[ch]);
    }
    gunCache[key] = c;
  }
  g.drawImage(gunCache[key], Math.round(x) - 18, Math.round(y) - 18);
}

const [tmpC, tmpG] = mkCanvas(96, 96), [silC, silG] = mkCanvas(96, 96);
// Personaje con contorno; fn pinta mirando a la derecha con los pies en (0, 0)
function sprite(x, y, face, fn, { outline = INK, flash = false, sink = 0 } = {}) {
  tmpG.setTransform(1, 0, 0, 1, 0, 0); tmpG.clearRect(0, 0, 96, 96);
  tmpG.translate(48, 72); fn(tmpG); tmpG.setTransform(1, 0, 0, 1, 0, 0);
  silG.globalCompositeOperation = 'source-over'; silG.clearRect(0, 0, 96, 96); silG.drawImage(tmpC, 0, 0);
  silG.globalCompositeOperation = 'source-in'; silG.fillStyle = flash ? '#fff6e0' : outline; silG.fillRect(0, 0, 96, 96);
  G.save(); G.translate(Math.round(x), Math.round(y)); if (face < 0) G.scale(-1, 1);
  if (sink) { G.beginPath(); G.rect(-48, -72, 96, 72); G.clip(); G.translate(0, Math.round(sink)); }
  for (const [ox, oy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) G.drawImage(silC, -48 + ox, -72 + oy);
  G.drawImage(flash ? silC : tmpC, -48, -72); G.restore();
}
function leg(g, hx, hy, [fx, fy], pant, boot, th = 3) {
  const kx = (hx + fx) / 2 + 1.5, ky = (hy + fy) / 2;
  L(g, hx, hy, kx, ky, th, pant); L(g, kx, ky, fx, fy - 2, th, pant); R(g, fx - 2, fy - 3, th + 2, 3, boot);
}
const stride = (ph, len, up) => [Math.cos(ph) * len, -Math.max(0, Math.sin(ph)) * up];

const EYE = '#a8ffe6';
const BODIES = {
  dummy(g, e, t) {
    const w = Math.sin(t * 40) * (e.wob || 0) * 8, h = w * 1.4;
    R(g, -1, -12, 3, 12, '#6b4a24'); L(g, -8 + w, -15, 9 + w, -15, 3, '#a8823a'); R(g, -5 + w, -18, 10, 11, '#d9b45c'); R(g, -5 + w, -12, 10, 2, '#7a4826');
    R(g, -4 + h, -26, 8, 8, '#e2c679'); R(g, -2 + h, -23, 1, 2, '#3f251b'); R(g, 2 + h, -23, 1, 2, '#3f251b'); R(g, -6 + h, -27, 13, 2, '#7a5a33');
  },
  raider(g, e, t, mv, shiver) { // muerto encorvado con machete
    const ph = e.anim, w = e.st === 'windup', l = e.st === 'lunge', c = w ? 3 : 0, ln = l ? 4 : w ? -2 : 2, b = (mv ? Math.abs(Math.sin(ph)) * -1.5 : 0) + c;
    leg(g, -1, -9 + c, e.ground ? (mv ? stride(ph + Math.PI, 6, 4) : [-4, 0]) : [-5, -2], '#2e2a2c', '#231a1c');
    leg(g, 1, -9 + c, e.ground ? (mv ? stride(ph, 6, 4) : [4, 0]) : [4, -4], '#443c3a', '#33262a');
    for (let i = 0; i < 10; i++) R(g, -4 + ln * (1 - i / 10) + shiver, -18 + b + i, 9, 1, i % 4 === 3 ? '#4a4038' : '#6a5a48');
    const hx = ln + 1 + shiver, hy = -24 + b;
    R(g, hx - 3, hy, 7, 7, '#a9b08c'); R(g, hx - 3, hy + 5, 5, 2, '#5f6a55'); R(g, hx + 1, hy + 2, 3, 2, EYE); R(g, hx - 6, hy - 1, 12, 2, '#3a2622'); R(g, hx - 3, hy - 4, 6, 3, '#3a2622');
    const a = w ? -2.3 : l ? 0.15 : -0.5 + Math.sin(ph) * 0.3, ax = ln + Math.cos(a) * 8, ay = -15 + b + Math.sin(a) * 8;
    L(g, ln, -15 + b, ax, ay, 2, '#a9b08c'); L(g, ax, ay, ax + Math.cos(a - 0.3) * 13, ay + Math.sin(a - 0.3) * 13, 3, w ? '#fff6e0' : '#aeb4b6');
    if (l) O(g, 6, -13, 18, '#ffffff', -1.4, 0.7, 2);
  },
  gunner(g, e, t, mv, shiver) { // ahorcado alto con rifle
    const ph = e.anim, b = mv ? Math.abs(Math.sin(ph)) * -1 : 0, a = e.st === 'aim' ? Math.atan2(Math.sin(e.aim), Math.cos(e.aim) * e.dir) : 0.45, ca = Math.cos(a), sa = Math.sin(a);
    leg(g, -1, -11, mv ? stride(ph + Math.PI, 5, 3) : [-3, 0], '#1f2630', '#15181e'); leg(g, 1, -11, mv ? stride(ph, 5, 3) : [3, 0], '#2c3643', '#1c222a');
    for (let i = 0; i < 13; i++) R(g, -4 - i * 0.12 + shiver, -21 + b + i, 8 + Math.round(i * 0.35), 1, i === 0 ? '#6a7f99' : '#42546b');
    R(g, 1, -20 + b, 1, 11, '#c9a56b');
    const hx = shiver, hy = -28 + b;
    R(g, hx - 2, hy, 6, 7, '#b9bfa6'); R(g, hx + 1, hy + 3, 3, 1, EYE); R(g, -3, hy + 6, 7, 2, '#c9a56b'); R(g, hx - 6, hy - 1, 14, 2, '#232735'); R(g, hx - 3, hy - 8, 8, 7, '#232735'); R(g, hx - 3, hy - 3, 8, 1, '#7fe0c4');
    const ox = 2, oy = -17 + b;
    L(g, ox - ca * 4, oy - sa * 4, ox + ca * 6, oy + sa * 6, 3, '#6b3f2a'); L(g, ox + ca * 5, oy + sa * 5, ox + ca * 17, oy + sa * 17, 2, '#8b9198'); L(g, 0, -18 + b, ox + ca * 6, oy + sa * 6 + 1, 2, '#6a7f99');
  },
  brute(g, e, t, mv, shiver) { // coloso: puerta de caldera por escudo y horno en la espalda
    const ph = e.anim * 0.7, ex = e.exposed, up = e.st === 'slamUp', ch = e.st === 'charge' || e.st === 'chargeUp', ln = ch ? 5 : ex ? 3 : 0, dn = ex ? 5 : 0, b = mv ? Math.abs(Math.sin(ph)) * -2 : 0;
    leg(g, -4, -14 + dn, mv ? stride(ph + Math.PI, 7, 5) : [-6, 0], '#2c2023', '#1d1417', 6); leg(g, 4, -14 + dn, mv ? stride(ph, 7, 5) : [7, 0], '#3b2c2e', '#281c1f', 6);
    for (let i = 0; i < 20; i++) { const w = Math.round(20 - Math.abs(i - 7) * 0.5); R(g, -w / 2 + ln * (1 - i / 20) + shiver * 0.6, -34 + b + dn + i, w, 1, i % 6 === 5 ? '#3f2f2f' : '#66504a'); }
    D(g, -5 + ln, -24 + b + dn, ex ? 6 : 4, '#1d1417'); D(g, -5 + ln, -24 + b + dn, ex ? 5 : 3, ex ? (Math.sin(t * 22) > 0 ? '#fff2b0' : '#ff9a3c') : '#a63a1e');
    const hy = -42 + b + dn * 1.6;
    R(g, ln - 1, hy, 9, 9, '#a9b08c'); R(g, ln + 3, hy + 4, 5, 2, ex ? '#ff9a3c' : EYE); R(g, ln - 2, hy - 3, 11, 5, '#40434a'); R(g, ln - 2, hy + 1, 11, 1, '#8b9198');
    const sx = ex || ch ? 14 : 11, sy = (ex ? -14 : up ? -46 : -34) + b, sh = ex ? 14 : 27;
    L(g, 4 + ln, -28 + b + dn, sx + 2, sy + 12, 5, '#a9b08c');
    R(g, sx, sy, 7, sh, '#6b7078'); R(g, sx, sy, 2, sh, '#9aa0a6'); R(g, sx + 5, sy, 2, sh, '#3a3d44'); for (let i = 3; i < sh; i += 7) R(g, sx + 3, sy + i, 1, 1, '#d6dadc');
  },
};

const Render = {
  resize() {
    const dpr = devicePixelRatio, dw = Math.round(innerWidth * dpr), dh = Math.round(innerHeight * dpr);
    View.s = Math.max(1, Math.round(Math.min(dw / 470, dh / 262)));
    View.w = Math.max(1, Math.ceil(dw / View.s)); View.h = Math.max(1, Math.ceil(dh / View.s));
    View.cv.width = View.w; View.cv.height = View.h;
    View.cv.style.width = View.w * View.s / dpr + 'px'; View.cv.style.height = View.h * View.s / dpr + 'px';
    document.documentElement.style.setProperty('--px', View.s / dpr + 'px');
    G.imageSmoothingEnabled = false; this.sky = this.makeSky();
  },
  makeSky() { // degradado con tramado Bayer y un eclipse
    const [c, g] = mkCanvas(View.w, View.h), im = g.createImageData(View.w, View.h);
    const pal = [[30, 13, 22], [52, 18, 26], [84, 26, 28], [124, 42, 30], [166, 70, 34], [200, 106, 46], [222, 146, 70]];
    const bayer = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5], H = View.h * 0.8, sx = View.w * 0.66, sy = View.h * 0.3;
    for (let y = 0; y < View.h; y++) for (let x = 0; x < View.w; x++) {
      const v = Math.pow(clamp(y / H, 0, 1), 1.3) * 5.6 + Math.max(0, 1 - Math.hypot(x - sx, y - sy) / 105) * 1.9;
      const p = pal[clamp(Math.floor(v + bayer[(y & 3) * 4 + (x & 3)] / 16), 0, 6)], i = (y * View.w + x) * 4;
      im.data[i] = p[0]; im.data[i + 1] = p[1]; im.data[i + 2] = p[2]; im.data[i + 3] = 255;
    }
    g.putImageData(im, 0, 0);
    D(g, sx, sy, 27, '#f6d79a'); D(g, sx, sy, 25, '#1a0a12');
    return c;
  },
  makeLayers() {
    const layer = (seed, col, edge, fn) => { const [c, g] = mkCanvas(1500, 300); fn(g, seeded(seed), col, edge); return c; };
    const mesas = (base, hi, n) => (g, r, col, edge) => {
      R(g, 0, base, 1500, 300, col);
      for (let i = 0; i < n; i++) {
        const x = (i + r() * 0.7) * 1500 / n | 0, w = 70 + r() * 130 | 0, h = hi * (0.4 + r() * 0.6) | 0;
        for (let y = 0; y < h; y += 3) { // pared vertical arriba, derrubio abierto abajo
          const flare = y > h * 0.55 ? (y - h * 0.55) * 1.1 : 0, s = Math.round(-flare + r() * 3), yy = base - h + y;
          R(g, x + s, yy, w - s * 2, 3, col); if (y < 3) R(g, x + s, yy, w - s * 2, 1, edge); else if (r() < 0.45) R(g, x + s + r() * (w - s * 2) * 0.7, yy, 5 + r() * w * 0.25 | 0, 1, edge);
        }
      }
    };
    const town = (g, r, col, edge) => {
      const hill = x => 247 + Math.round(Math.sin(x * 0.013) * 7 + Math.sin(x * 0.05) * 2);
      for (let x = 0; x < 1500; x++) R(g, x, hill(x), 1, 60, col);
      for (let i = 0; i < 44; i++) {
        const x = (i + r() * 0.6) * 34 | 0, y = hill(x), k = r();
        if (k < 0.42) { const h = 10 + r() * 12 | 0; R(g, x, y - h, 2, h + 4, col); R(g, x - 4, y - h + 3, 10, 2, col); }
        else if (k < 0.62) { // cactus
          const h = 20 + r() * 26 | 0; R(g, x, y - h, 4, h + 6, col); R(g, x - 7, y - h * 0.5, 7, 3, col); R(g, x - 7, y - h * 0.5 - 8, 3, 10, col); R(g, x + 4, y - h * 0.35, 7, 3, col); R(g, x + 8, y - h * 0.35 - 10, 3, 12, col);
        } else if (k < 0.84) { // casa de fachada falsa
          const w = 34 + r() * 26 | 0, h = 26 + r() * 22 | 0; R(g, x, y - h, w, h + 12, col); R(g, x - 3, y - h, w + 6, 2, edge); R(g, x + 6, y - h - 9, w - 12, 9, col); R(g, x + 8, y - h + 10, 5, 7, '#a2512a');
        } else { // molino de viento
          const h = 60 + r() * 20 | 0; L(g, x, y + 4, x + 5, y - h, 2, col); L(g, x + 18, y + 4, x + 13, y - h, 2, col); L(g, x + 2, y - h / 2, x + 16, y - h / 2, 1, col);
          for (let a = 0; a < 8; a++) L(g, x + 9, y - h, x + 9 + Math.cos(a * 0.785) * 13, y - h + Math.sin(a * 0.785) * 13, 2, col);
        }
      }
    };
    this.layers = [[layer(7, '#7d3324', '#944230', mesas(215, 78, 8)), 0.12, '#7d3324'], [layer(21, '#57211f', '#6b2c26', mesas(238, 70, 9)), 0.26, '#57211f'], [layer(5, '#371519', '#4a1f20', town), 0.45, '#371519']];
  },
  letters(g, txt, x, y, col, k = 2) {
    const F = { S: '111100111001111', A: '111101111101101', L: '100100100100111', O: '111101101101111', N: '111101101101101', M: '101111111101101', I: '111010010010111' };
    [...txt].forEach((ch, i) => [...F[ch]].forEach((b, j) => { if (b === '1') R(g, x + (i * 4 + j % 3) * k, y + Math.floor(j / 3) * k, k, k, col); }));
  },
  makeWorld() {
    const [c, g] = mkCanvas(WORLD_W, WORLD_H + 16), r = seeded(99);
    const wall = (x, y, w, h, base, line, lite) => { R(g, x, y, w, h, base); for (let i = 0; i < w; i += 7) { R(g, x + i, y, 1, h, line); if (r() < 0.5) R(g, x + i + 2, y + r() * h * 0.6, 1, 8 + r() * 20 | 0, lite); } };
    const win = (x, y, w, h, lit) => { R(g, x - 2, y - 2, w + 4, h + 4, '#1d0f12'); R(g, x, y, w, h, lit ? '#8f4a24' : '#23141a'); if (lit) R(g, x, y + h / 2, w, h / 2, '#a8602c'); R(g, x + w / 2, y, 1, h, '#1d0f12'); R(g, x, y + h / 2, w, 1, '#1d0f12'); };
    // Salón
    wall(7 * T, 14 * T, 13 * T, 8 * T, '#3a2023', '#2a1619', '#47292a');
    wall(9 * T, 11 * T + 4, 8 * T, 3 * T - 4, '#402427', '#2a1619', '#4d2e2d'); R(g, 9 * T - 4, 11 * T, 8 * T + 8, 5, '#573230');
    R(g, 10 * T + 4, 12 * T, 88, 20, '#231216'); this.letters(g, 'SALON', 10 * T + 28, 12 * T + 5, '#c08a4a');
    win(9 * T, 15 * T + 6, 20, 24, true); win(12 * T + 8, 15 * T + 6, 20, 24, false); win(16 * T, 15 * T + 6, 20, 24, true);
    win(8 * T, 19 * T + 4, 24, 26, true); win(17 * T, 19 * T + 4, 24, 26, true);
    R(g, 12 * T, 19 * T + 2, 30, 46, '#1a0d10'); R(g, 12 * T + 1, 20 * T + 4, 13, 20, '#6b3f2a'); R(g, 13 * T, 20 * T + 4, 13, 20, '#5d3524');
    // Postes de las plataformas y marco de la campana
    for (const [cc, r0, r1] of [[6, 18, 22], [20, 18, 22], [23, 10, 22], [28, 10, 22], [31, 18, 22], [45, 18, 22], [34, 14, 24], [42, 14, 24], [48, 13, 21], [54, 13, 22], [57, 19, 22], [61, 13, 17], [69, 13, 17]]) {
      R(g, cc * T + 6, r0 * T, 4, (r1 - r0) * T, '#2d181a'); R(g, cc * T + 6, r0 * T, 1, (r1 - r0) * T, '#4b2b28');
    }
    R(g, 36 * T, 10 * T, 4, 64, '#4b2b28'); R(g, 41 * T - 4, 10 * T, 4, 64, '#4b2b28'); R(g, 35 * T + 8, 10 * T - 4, 6 * T, 6, '#6b3f2a'); R(g, 35 * T + 8, 10 * T - 4, 6 * T, 1, '#96613c');
    // Mina
    R(g, 58 * T, 19 * T, 16 * T, 3 * T, '#1c0f14');
    for (let i = 59; i < 74; i += 4) { R(g, i * T, 19 * T, 4, 48, '#442620'); R(g, i * T - 6, 19 * T, 16, 4, '#553026'); }
    // Cruces y lápidas
    for (const x of [27, 30, 51, 55, 64, 72]) {
      const px = x * T, y = (x > 58 ? 17 : 22) * T;
      if (x % 2) { R(g, px, y - 14, 10, 14, '#4d4043'); R(g, px + 1, y - 15, 8, 1, '#4d4043'); R(g, px + 3, y - 10, 4, 1, '#2c2226'); }
      else { R(g, px + 4, y - 20, 3, 20, '#4a2c26'); R(g, px, y - 15, 11, 3, '#4a2c26'); }
    }
    // Casillas
    for (let y = 0; y < MH + 1; y++) for (let x = 0; x < MW; x++) {
      const t = y >= MH ? ROCK : World.at(x, y), px = x * T, py = y * T;
      if (t === ROCK) {
        R(g, px, py, T, T, '#24131a');
        for (let i = 0; i < 5; i++) R(g, px + r() * 12, py + r() * 15, 1 + r() * 3 | 0, 1, r() < 0.5 ? '#321b20' : '#1a0d13');
        if (r() < 0.09) R(g, px + 3 + r() * 6, py + 7 + r() * 5, 4, 2, r() < 0.3 ? '#8c7a66' : '#40242a');
        if (y > 0 && World.at(x, y - 1) !== ROCK) {
          for (let i = 0; i < T; i++) { const h = 3 + r() * 3 | 0; R(g, px + i, py, 1, h, '#8c5a35'); R(g, px + i, py + h, 1, 2, '#5c3427'); }
          R(g, px, py, T, 1, '#d39a58');
          if (r() < 0.25) { L(g, px + 5, py - 1, px + 3, py - 4, 1, '#8f7a3c'); L(g, px + 7, py - 1, px + 9, py - 3, 1, '#8f7a3c'); }
        }
        if (x > 0 && !World.solid(x - 1, y)) R(g, px, py + 1, 2, T, '#5c3427');
        if (x < MW - 1 && !World.solid(x + 1, y)) R(g, px + T - 2, py + 1, 2, T, '#3d2022');
      } else if (t === CRATE) {
        R(g, px, py, T, T, '#6b4128'); L(g, px + 3, py + 3, px + 12, py + 12, 2, '#4c2c1d'); R(g, px + 2, py + 2, 12, 1, '#4c2c1d'); R(g, px + 2, py + 13, 12, 1, '#4c2c1d');
        R(g, px, py, 1, T, '#8f5f37'); R(g, px + 15, py, 1, T, '#3a2118'); R(g, px, py + 15, T, 1, '#3a2118'); R(g, px, py, T, 1, '#c98f55');
      } else if (t === PLAT) {
        R(g, px, py, T, 6, '#6b4128'); R(g, px, py, T, 1, '#dca765'); R(g, px, py + 1, T, 1, '#a06c3e'); R(g, px, py + 5, T, 1, '#2f1a18'); R(g, px + (r() * 14 | 0), py + 1, 1, 4, '#3f251b');
      }
    }
    this.letters(g, 'MINA', 59 * T, 17 * T + 14, '#8c5a35');
    // Vía del tren en la zanja
    for (let x = 33 * T; x < 44 * T; x += 9) R(g, x, 24 * T, 5, 3, '#4a2c20');
    R(g, 33 * T, 24 * T - 2, 11 * T, 2, '#8b8782'); R(g, 33 * T, 24 * T, 11 * T, 1, '#4b474a');
    this.world = c;
  },

  props() {
    const t = Game.time, W = World;
    if (W.gateY < 48) for (let i = 0; i < 4; i++) {
      R(G, 58 * T + i * 4 + 1, 19 * T, 2, 48 - Math.round(W.gateY), '#8b8782');
      if (i < 3) for (let j = 8; j < 48 - W.gateY; j += 14) R(G, 58 * T + i * 4 + 3, 19 * T + j, 2, 2, '#5b5759');
    }
    if (W.at(68, 20) === PLANKS) for (let i = 0; i < 6; i++) {
      const y = 19 * T + i * 8; R(G, 68 * T - 1 + i % 2, y, 17, 7, i % 2 ? '#7a4c2c' : '#8a5a34'); R(G, 68 * T + 2, y + 2, 1, 1, '#2f1a18'); R(G, 68 * T, y + 6, 16, 1, '#3f251b');
    }
    if (W.bottle.on) { const { x, y } = W.bottle; R(G, x - 3, y - 9, 6, 9, '#c9782f'); R(G, x - 1, y - 13, 2, 4, '#c9782f'); R(G, x - 3, y - 6, 6, 3, '#efe0bd'); if (t % 1.6 < 0.2) R(G, x - 2, y - 8, 1, 2, '#ffffff'); }
    if (W.relic.on) { const { x } = W.relic, y = W.relic.y - 14 + Math.sin(t * 3) * 2; O(G, x, y, 5, '#ffe27a', -0.7, 3.84, 2); O(G, x, y, 9 + Math.sin(t * 5), '#8a6a2a'); }
    const tg = W.target; R(G, tg.x - 1, tg.y, 3, 17 * T - tg.y, '#4b2b28');
    if (tg.hit) D(G, tg.x, tg.y, 7, '#4b2b28');
    else { D(G, tg.x, tg.y, 8, '#efe0bd'); D(G, tg.x, tg.y, 5, '#c02a28'); D(G, tg.x, tg.y, 2, '#efe0bd'); if (t % 1.2 < 0.6) O(G, tg.x, tg.y, 11, '#efe0bd'); }
    // Campana: apagada mientras recupera la voz
    const b = W.bell, sw = Math.sin(t * 9) * b.swing * 7, ready = b.cd <= 0;
    L(G, b.x, 10 * T + 2, b.x + sw * 0.5, b.y - 9, 1, '#96613c');
    for (let i = 0; i < 17; i++) {
      const w = Math.round(i < 3 ? 4 + i * 2 : i < 12 ? 11 + (i - 3) * 0.5 : 14 + (i - 12) * 2), ox = b.x + sw * (i + 8) / 20 - w / 2;
      R(G, ox, b.y - 9 + i, w, 1, ready ? '#c08a3c' : '#6f5a48'); R(G, ox + 2, b.y - 9 + i, 2, 1, ready ? '#f4d68a' : '#8b7866');
    }
    D(G, b.x + sw * 1.6, b.y + 9, 2, '#3f251b');
    if (Game.mode === 'play' && Game.wave === 0) { const y = b.y + 24 + Math.sin(t * 5) * 3; for (let i = 0; i < 5; i++) R(G, b.x - i, y + i, i * 2 + 1, 1, '#ffe27a'); R(G, b.x - 1, y + 5, 3, 5, '#ffe27a'); }
    for (const k of W.barrels) if (k.on) {
      const x = k.x - 7, y = k.y - 17;
      R(G, x, y, 14, 17, INK); R(G, x + 1, y + 1, 12, 15, k.fuse ? '#fff2b0' : '#8e2a22'); R(G, x + 2, y + 1, 2, 15, '#bf4a30'); R(G, x + 1, y + 4, 12, 1, '#2b2428'); R(G, x + 1, y + 12, 12, 1, '#2b2428');
      R(G, x + 5, y + 6, 4, 4, '#efe0bd'); R(G, x + 6, y + 7, 1, 1, INK); R(G, x + 8, y + 7, 1, 1, INK);
    }
  },

  player(p) {
    if (p.inv > 0 && p.inv < 0.55 && p.hurtT <= 0 && p.dashT <= 0 && Math.floor(p.inv * 22) % 2) return;
    const gun = p.gun, vx = p.vx * p.face, t = Game.time, moving = p.ground && Math.abs(p.vx) > 15, ph = p.run * p.face;
    sprite(p.x, p.y, p.face, g => {
      if (p.dead) { g.translate(0, -4); g.rotate(-1.45); }
      else if (p.spin > 0) { g.translate(0, -13); g.rotate(Math.round((1 - p.spin) * 8) / 8 * 6.283); g.translate(0, 13); }
      const bob = moving ? Math.abs(Math.sin(ph)) * -1.6 : Math.sin(t * 2.6) * 0.5, lean = clamp(vx / 90, -2, 3), hipY = -10 + bob;
      const sway = clamp(-vx * 0.045, -8, 8), flap = Math.sin(t * 13) * Math.min(1.5, Math.abs(vx) / 90);
      // Pañuelo al viento
      L(g, -3, -20 + bob, -7 + sway * 0.7, -19 + bob + flap, 2, '#e0452f'); L(g, -7 + sway * 0.7, -19 + bob + flap, -10 + sway * 1.3, -16 + bob - flap - p.vy * 0.012, 2, '#b52c22');
      let front, back;
      if (p.dashT > 0) { front = [-9, -3]; back = [-6, 0]; }
      else if (!p.ground) { front = [4, -4 - clamp(p.vy * 0.008, -2, 2)]; back = [-5, -1]; }
      else if (moving) { front = stride(ph, 6.5, 5); back = stride(ph + Math.PI, 6.5, 5); }
      else { front = [4, 0]; back = [-3, 0]; }
      leg(g, -1, hipY, back, '#33222a', '#4a2a1c'); leg(g, 1, hipY, front, '#47303a', '#7a4826');
      // Poncho
      for (let i = 0; i < 11; i++) { const w = Math.round(8 + i * 0.45); R(g, -w / 2 + lean * (1 - i / 11) + sway * 0.35 * (i / 11) ** 2, -21 + bob + i, w, 1, i === 7 ? '#e0b565' : i > 8 ? '#6d151b' : '#9c2226'); }
      R(g, lean - 4, -21 + bob, 2, 7, '#bf3330');
      // Cabeza y sombrero
      const hx = lean * 1.1, hy = -27 + bob;
      R(g, hx - 3, hy, 7, 6, '#c98f62'); R(g, hx - 3, hy, 7, 2, '#7a4a34'); R(g, hx + 2, hy + 2, 1, 1, INK); R(g, hx - 3, hy + 4, 7, 3, '#e0452f');
      R(g, hx - 8, hy - 1, 17, 2, '#dccba2'); R(g, hx - 9, hy - 2, 2, 1, '#dccba2'); R(g, hx + 8, hy - 2, 2, 1, '#dccba2'); R(g, hx - 7, hy + 1, 14, 1, '#97835f');
      R(g, hx - 4, hy - 6, 9, 5, '#dccba2'); R(g, hx - 3, hy - 7, 3, 1, '#dccba2'); R(g, hx + 2, hy - 7, 2, 1, '#dccba2'); R(g, hx - 4, hy - 3, 9, 2, '#6d151b');
      // Brazo y arma
      const open = gun.state === 'open' || gun.state === 'opening', whip = p.whipT > 0, k = 1 - p.whipT / 0.13;
      const wa = whip ? -1.5 + k * 2.1 : p.gunAng - p.kick * 0.55, wd = whip ? 13 : p.gunDist - p.kick * 3;
      const gx = lean * 0.5 + 1 + Math.cos(wa) * wd, gy = -18 + bob + Math.sin(wa) * wd;
      L(g, lean * 0.5, -18 + bob, gx, gy, 3, '#7d1b20'); drawGun(g, open ? 'open' : gun.state === 'closed' ? 'closed' : 'loose', wa, gx, gy); R(g, gx - 1, gy - 1, 3, 3, '#c98f62');
      if (open) { // la mano libre viaja del cinturón al tambor
        const m = p.handT > 0 ? 1 : 0.35 + 0.1 * Math.sin(t * 7), mx = -3 + (gx + 7) * m, my = -9 + bob + (gy + 8 - bob) * m;
        L(g, -3, -17 + bob, mx, my, 2, '#7d1b20'); R(g, mx - 1, my - 1, 3, 3, '#c98f62'); if (p.handT > 0 && gun.ejectT <= 0) R(g, mx + 2, my - 1, 3, 2, '#ffd35c');
      }
      if (p.muzzle > 0 && !whip) { const mx = gx + Math.cos(wa) * 15, my = gy + Math.sin(wa) * 15 - 2; D(g, mx, my, 5, '#ffb347'); D(g, mx, my, 3, '#fff6d0'); L(g, mx, my, mx + Math.cos(wa) * 9, my + Math.sin(wa) * 9, 2, '#fff2b0'); }
      if (whip) O(g, 4, -16, 19, '#fff1cf', -1.3, -1.3 + k * 2.2, 2);
    }, { flash: p.flash > 0 });
  },

  enemy(e) {
    const t = Game.time, mv = Math.abs(e.vx) > 8 && e.ground, stun = e.stun > 0.2, tell = ['windup', 'slamUp', 'chargeUp'].includes(e.st);
    if (e.st === 'aim') { // línea de aviso antes de disparar; se vuelve blanca al fijarse
      const ox = e.x, oy = e.y - 18, ca = Math.cos(e.aim), sa = Math.sin(e.aim), lock = e.t > 0.5, end = World.ray(ox, oy, ca, sa, 320).d;
      for (let d = 18; d < end; d += lock ? 3 : 7) R(G, ox + ca * d, oy + sa * d, lock ? 2 : 1, 1, lock ? '#ffffff' : '#9ffbe0');
    }
    sprite(e.x, e.y, e.dir, g => BODIES[e.kind](g, e, t, mv, stun ? Math.sin(t * 60) : 0), {
      flash: e.flash > 0 || (tell && Math.floor(e.t * 16) % 3 === 0), outline: tell ? '#e2571f' : INK, sink: e.rising > 0 ? e.rising / 0.75 * e.h : 0,
    });
    const top = e.y - e.h;
    if (tell) { R(G, e.x - 2, top - 17, 5, 13, INK); R(G, e.x - 1, top - 16, 3, 7, '#ffe27a'); R(G, e.x - 1, top - 7, 3, 2, '#ffe27a'); }
    if (stun) for (let i = 0; i < 3; i++) { const a = t * 6 + i * 2.1; R(G, e.x + Math.cos(a) * 9, top - 7 + Math.sin(a) * 3, 2, 2, '#ffe27a'); }
    if (e.kind === 'brute' && !(e.rising > 0)) { const y = top - (tell ? 23 : 12); R(G, e.x - 14, y, 28, 3, INK); R(G, e.x - 13, y + 1, Math.ceil(26 * Math.max(0, e.hp) / KINDS.brute.hp), 1, e.exposed ? '#ff9a3c' : '#7fe0c4'); }
  },

  chamber(x, y, k) {
    D(G, x, y, 5, '#0e090c');
    if (k === SPENT) { D(G, x, y, 4, '#6e5030'); D(G, x, y, 1.4, '#1d1210'); }
    else if (k === FINE) { D(G, x, y, 5, '#fff2b0'); D(G, x, y, 4, '#ffc93c'); D(G, x, y, 1.2, '#ffffff'); }
    else if (k === LIVE) { D(G, x, y, 4, '#d08a36'); D(G, x, y, 2.5, '#f0bf62'); R(G, x, y, 1, 1, '#7a4826'); }
  },
  hudGun() {
    const p = Game.player, g = p.gun, cx = 36, cy = View.h - 36, st = g.state;
    const want = -g.idx * Math.PI / 3; this.rot = this.rot ?? want;
    let d = (want - this.rot) % 6.2832; if (d > Math.PI) d -= 6.2832; if (d < -Math.PI) d += 6.2832; this.rot += d * 0.28;
    const goal = st === 'closed' || st === 'closing' ? 0 : st === 'latched' ? 3 : 13;
    this.off = (this.off ?? 0) + (goal - (this.off ?? 0)) * 0.4; this.jolt = (this.jolt || 0) * 0.8;
    const x = cx + this.off + Math.sin(Game.time * 90) * this.jolt, y = cy - Math.round(p.kick * 3);
    // Armazón y martillo
    R(G, cx - 27, y - 28, 54, 56, '#0e090c'); R(G, cx - 26, y - 27, 52, 54, '#33292e'); R(G, cx - 26, y - 27, 52, 1, '#6b5a5c'); R(G, cx - 22, y - 23, 44, 46, '#170e12');
    R(G, cx - 3, y - 32 + (g.cool > 0.1 ? 3 : 0), 7, 6, '#8b9198');
    if (st !== 'closed') R(G, cx - 26, y - 4, 3, 9, '#ffc93c');
    // Tambor
    D(G, x, y, 23, '#0e090c'); D(G, x, y, 22, '#757b82'); D(G, x, y, 20, '#9aa0a6'); O(G, x, y, 20, '#c3c8cc', 3.3, 5.2);
    for (let i = 0; i < 6; i++) { const a = this.rot + (i + 0.5) * Math.PI / 3 - Math.PI / 2; D(G, x + Math.cos(a) * 21, y + Math.sin(a) * 21, 3, '#3d4046'); }
    for (let i = 0; i < 6; i++) { const a = this.rot + i * Math.PI / 3 - Math.PI / 2; this.chamber(x + Math.cos(a) * 12, y + Math.sin(a) * 12, g.ch[i]); }
    D(G, x, y, g.ejectT > 0 ? 4 : 3, g.ejectT > 0 ? '#ffc93c' : '#4a4d54');
    if (st === 'open') { // ritmo: la aguja debe estar en la franja dorada al cargar
      const full = g.seatEnd * 1.45, k = v => -Math.PI / 2 + v / full * 6.2832;
      if (g.fumbleT > 0) O(G, x, y, 26, '#e0452f', k(0), k(0) + g.fumbleT / CFG.gun.fumble * 6.2832, 2);
      else if (g.since < full) { O(G, x, y, 26, '#5a3a26'); O(G, x, y, 26, '#ffc93c', k(g.seatMin), k(g.seatEnd), 3); D(G, x + Math.cos(k(g.since)) * 26, y + Math.sin(k(g.since)) * 26, 2.5, '#ffffff'); }
    }
    // Salud y dash
    const hx = 81, hy = View.h - 14, w = Math.round(p.maxHp * 0.8); this.hpS = (this.hpS ?? p.hp) + (p.hp - (this.hpS ?? p.hp)) * 0.08;
    R(G, hx - 1, hy - 1, w + 2, 8, '#0e090c'); R(G, hx, hy, w, 6, '#3a1518'); R(G, hx, hy, Math.max(0, Math.round(this.hpS * 0.8)), 6, '#efe0bd');
    const hp = Math.ceil(p.hp * 0.8); R(G, hx, hy, hp, 6, p.hp < 30 ? '#ff5a3c' : '#c8302a'); R(G, hx, hy, hp, 1, '#ef7a5c');
    for (let i = 0; i < CFG.player.dashCharges; i++) { const v = clamp(p.dashes - i, 0, 1); R(G, hx - 1 + i * 22, hy - 7, 20, 4, '#0e090c'); R(G, hx + i * 22, hy - 6, Math.round(18 * v), 2, v >= 1 ? '#7fe0c4' : '#3a6a60'); }
  },
  crosshair() { // las seis cámaras también se leen junto a la mira
    const g = Game.player.gun, k = devicePixelRatio / View.s, x = Input.mx * k, y = Input.my * k, r = g.state !== 'closed' ? 11 : 8, hot = g.inRhythm;
    R(G, x - 1, y - 1, 3, 3, INK); R(G, x, y, 1, 1, '#ffffff');
    for (let i = 0; i < 6; i++) {
      const a = i * Math.PI / 3 - Math.PI / 2, c = g.ch[(g.idx + i) % 6], px = Math.round(x + Math.cos(a) * r), py = Math.round(y + Math.sin(a) * r);
      R(G, px - 1, py - 1, 4, 4, INK); R(G, px, py, 2, 2, c === LIVE ? '#ffb84a' : c === FINE ? '#fff6b0' : c === SPENT ? '#8a5a3c' : hot ? '#ffffff' : '#3a2a2c');
    }
    if (g.fumbleT > 0) O(G, x, y, 15, '#e0452f'); else if (hot && g.loaded < 6) O(G, x, y, 15, '#ffc93c');
  },
  // Los últimos enemigos fuera de pantalla se señalan en el borde
  markers() {
    if (!Game.fighting || Game.queue.length || Game.enemies.length > 4) return;
    for (const e of Game.enemies) {
      const x = e.x - Game.cam.x, y = e.y - e.h / 2 - Game.cam.y;
      if (x > 0 && x < View.w && y > 0 && y < View.h) continue;
      const px = clamp(x, 9, View.w - 9), py = clamp(y, 24, View.h - 76), a = Math.atan2(y - py, x - px);
      D(G, px, py, 5, INK); D(G, px, py, 3, '#7fe0c4'); L(G, px, py, px + Math.cos(a) * 6, py + Math.sin(a) * 6, 2, '#ffffff');
    }
  },
  particles() {
    for (const l of FX.lines) { G.globalAlpha = l.life / l.max; L(G, l.x0, l.y0, l.x1, l.y1, l.w, l.col); }
    G.globalAlpha = 1;
    for (const p of FX.parts) {
      if (p.casing) { const v = p.vy && Math.floor(p.life * 14) % 2; R(G, p.x, p.y - 2, v ? 2 : 3, v ? 3 : 2, p.life < 1 ? '#7a5a30' : p.col); continue; }
      const s = p.life < p.max * 0.4 ? Math.max(1, p.size - 1) : p.size; R(G, p.x, p.y, s, s, p.col);
    }
    for (const r of FX.rings) O(G, r.x, r.y, r.r * (1 - (r.life / r.max) ** 2), r.col, 0, 6.2832, r.life > r.max / 2 ? 2 : 1);
  },

  frame() {
    const sh = Game.shakeV * 0.6, cx = Math.round(Game.cam.x + rnd(-sh, sh)), cy = Math.round(Game.cam.y + rnd(-sh, sh)), title = Game.mode === 'title';
    G.setTransform(1, 0, 0, 1, 0, 0); G.drawImage(this.sky, 0, 0);
    for (const [c, k, col] of this.layers) { const y = View.h - 330 - Math.round((cy - (WORLD_H - View.h)) * k * 0.6); G.drawImage(c, -Math.round(cx * k) - 20, y); if (y + 300 < View.h) R(G, 0, y + 300, View.w, View.h - y - 300, col); }
    G.translate(-cx, -cy); G.drawImage(this.world, 0, 0); this.props();
    if (!title) {
      for (const s of Game.souls) { if (s.t < 2 && Math.floor(s.t * 10) % 2) continue; D(G, s.x, s.y, 3, '#2d8f7d'); D(G, s.x, s.y, 2, '#c8fff0'); }
      for (const e of Game.enemies) this.enemy(e);
      const p = Game.player;
      if (p.dashT > 0) for (let i = 1; i < 4; i++) { G.globalAlpha = 0.4 - i * 0.1; const x = p.x - p.vx * i * 0.022, y = p.y - p.vy * i * 0.022; R(G, x - 5, y - 22, 10, 20, '#e0452f'); R(G, x - 8, y - 28, 17, 3, '#dccba2'); G.globalAlpha = 1; }
      this.player(p);
      for (const b of Game.shots) {
        if (b.wave) { [4, 9, 13, 8, 4].forEach((h, i) => R(G, b.x - 7 + i * 3, b.y + 5 - h, 3, h, i % 2 ? '#e2a55c' : '#a06c3e')); continue; }
        const n = Math.hypot(b.vx, b.vy); L(G, b.x, b.y, b.x - b.vx / n * 9, b.y - b.vy / n * 9, 2, b.mine ? '#ffb347' : '#2d8f7d');
        D(G, b.x, b.y, 4, INK); D(G, b.x, b.y, 3, b.mine ? '#ffc93c' : '#7fe0c4'); D(G, b.x, b.y, 1, '#ffffff');
      }
      this.particles();
    }
    G.setTransform(1, 0, 0, 1, 0, 0);
    if (title) return;
    const p = Game.player;
    if (p.hurtT > 0 || p.hp < 30) { const w = p.hurtT > 0 ? 5 : 2 + Math.round(Math.sin(Game.time * 5)), c = '#a3161c'; R(G, 0, 0, View.w, w, c); R(G, 0, View.h - w, View.w, w, c); R(G, 0, 0, w, View.h, c); R(G, View.w - w, 0, w, View.h, c); }
    if (Game.mode !== 'dead') this.hudGun();
    if (Game.mode === 'play') { this.markers(); this.crosshair(); }
  },
};
