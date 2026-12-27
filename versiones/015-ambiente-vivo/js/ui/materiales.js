// MATERIALES. Papel, cuero, madera y chapa: texturas pequeñas horneadas al arrancar y servidas al CSS como variables.
// También imprime: texto a píxel duro, fotografías en sepia y grabados, para carteles, carpetas y cuadernos.
const Materials = {
  tile(w, h, fn, seed) { const [c, g] = mkCanvas(w, h); fn(g, seeded(seed), w, h); return `url(${c.toDataURL()})`; },
  boot() {
    const S = document.documentElement.style, grain = (base, spots, n) => (g, r, w, h) => { R(g, 0, 0, w, h, base); for (let i = 0; i < n; i++) R(g, r() * w, r() * h, 1 + r() * 3, 1, spots[r() * spots.length | 0]); };
    S.setProperty('--m-papel', this.tile(128, 128, (g, r, w, h) => { grain('#cbb78c', ['#c4af83', '#d2bf96', '#bfa97c', '#d6c49d'], 900)(g, r, w, h); for (let i = 0; i < 9; i++) L(g, r() * w, r() * h, r() * w, r() * h, 1, '#c2ad80'); }, 3));
    S.setProperty('--m-marfil', this.tile(128, 128, grain('#dccda6', ['#d6c69d', '#e2d5b1', '#d1c096'], 700), 5));
    S.setProperty('--m-carpeta', this.tile(128, 128, grain('#a58a5b', ['#9d8254', '#ad9363', '#957a4d', '#b09768'], 1100), 7));
    S.setProperty('--m-cuero', this.tile(96, 96, (g, r, w, h) => { R(g, 0, 0, w, h, '#33201a'); for (let i = 0; i < 700; i++) { const x = r() * w, y = r() * h; R(g, x, y, 2, 1, '#2a1914'); R(g, x + 1, y - 1, 1, 1, '#402a20'); } }, 11));
    S.setProperty('--m-madera', this.tile(192, 96, (g, r, w, h) => { for (let y = 0; y < 4; y++) { R(g, 0, y * 24, w, 24, ['#2d1b14', '#2a1912', '#301d15', '#291811'][y]); R(g, 0, y * 24, w, 1, '#1b0f0d'); R(g, 0, y * 24 + 1, w, 1, '#3a251a'); for (let i = 0; i < 16; i++) { const x = r() * w; R(g, x, y * 24 + 3 + r() * 19, 12 + r() * 40, 1, r() < 0.6 ? '#22140e' : '#38241a'); } } }, 13));
    S.setProperty('--m-chapa', this.tile(96, 96, (g, r, w, h) => { R(g, 0, 0, w, h, '#26262a'); for (let i = 0; i < 420; i++) R(g, r() * w, r() * h, 3 + r() * 10, 1, r() < 0.5 ? '#2b2b30' : '#212125'); for (let i = 0; i < 26; i++) R(g, r() * w, r() * h, 1, 1, '#4a3324'); }, 17));
    S.setProperty('--m-raya', this.tile(8, 8, (g, r, w, h) => { for (let i = 0; i < 8; i += 2) R(g, i, i, 1, 1, '#0006'); }, 1));
  },
  // Texto de imprenta sin suavizar
  type(g, txt, x, y, { size = 16, font = 'Rye', col = '#2c1a13', align = 'center', weight = '', max = 999 } = {}) {
    const [m, mg] = mkCanvas(1, 1); let s = size; const F = () => `${weight} ${s}px "${font}", "IM Fell English", serif`; mg.font = F(); while (mg.measureText(txt).width > max && s > 6) { s--; mg.font = F(); } const w = Math.ceil(mg.measureText(txt).width) + 6, h = Math.ceil(s * 1.6), [c, q] = mkCanvas(w, h, true); q.font = F(); q.textBaseline = 'middle'; q.fillText(txt, 3, h / 2);
    const im = q.getImageData(0, 0, w, h), k = rgb(col); for (let i = 0; i < im.data.length; i += 4) { const on = im.data[i + 3] > 105; im.data[i] = k[0]; im.data[i + 1] = k[1]; im.data[i + 2] = k[2]; im.data[i + 3] = on ? 255 : 0; } q.putImageData(im, 0, 0); g.drawImage(c, Math.round(align === 'center' ? x - w / 2 : align === 'right' ? x - w : x), Math.round(y - h / 2)); return w;
  },
  // Revelado: con doble clic (file://) el navegador no deja leer los píxeles de una imagen, así que se tiñe solo con mezclas
  sepia(c, grain = 0.22) {
    const g = c.getContext('2d'), w = c.width, h = c.height, on = (mode, col, k = 1) => { g.globalCompositeOperation = mode; g.globalAlpha = k; g.fillStyle = col; g.fillRect(0, 0, w, h); }, [t] = mkCanvas(w, h); t.getContext('2d').drawImage(c, 0, 0);
    g.globalCompositeOperation = 'lighter'; g.globalAlpha = 0.55; g.drawImage(t, 0, 0); on('saturation', '#808080'); on('multiply', '#f0d6a2'); on('screen', '#25170f'); if (!this.grain) { const [q, z] = mkCanvas(4, 4); for (let i = 0; i < 16; i++) if (BAYER[i] < 6) R(z, i & 3, i >> 2, 1, 1, '#1d120d'); this.grain = q; } on('source-over', g.createPattern(this.grain, 'repeat'), grain); g.globalAlpha = 1; g.globalCompositeOperation = 'source-over'; return c;
  },
  // Retrato de estudio. dark: solo la silueta de quien todavía no se conoce
  portrait(id, dark) {
    const [c, g] = mkCanvas(48, 48, true); for (let y = 0; y < 48; y++) R(g, 0, y, 48, 1, dark ? '#4a3a2a' : ['#8a7354', '#7d6749', '#6f5a40', '#5d4a34'][y / 12 | 0]); const f = Folk.face(id), L = NPC[id] && NPC[id].look; if (f) { const [t, q] = mkCanvas(48, 48), up = id === 'me' ? 2 : L && (L.dog ? 2 : 14) || (id === 'cuervo' ? 8 : 0); if (id === 'horror') q.drawImage(f.c, 0, 0, f.c.width, f.c.height, -52, -64, 150, 150 * f.c.height / f.c.width); else q.drawImage(f.c, f.x, f.y - up, 48, 48, 0, 0, 48, 48); if (dark) { q.globalCompositeOperation = 'source-in'; R(q, 0, 0, 48, 48, '#14100c'); } g.drawImage(t, 0, 0); } return this.sepia(c, 0.1);
  },
  // Maqueta de una sala en casillas: el mismo lenguaje de js/data/salas-*.js, leído sin tocar el mundo en curso
  model(r) {
    const W = r.w * CW, H = r.h * CH, m = new Uint8Array(W * H), f = (a, b, c, d, v) => { for (let y = Math.max(0, b); y <= Math.min(H - 1, d); y++) for (let x = Math.max(0, a); x <= Math.min(W - 1, c); x++) m[y * W + x] = v; }; f(0, H - 3, W, H, 1); f(0, 0, 1, H, 1); f(W - 2, 0, W, H, 1); if (!Rooms.sky(r)) f(0, 0, W, 1, 1);
    for (const e of Rooms.exits(r)) if ((e.side === 'L' || e.side === 'R') && e.n < r.h - 1) { const y = e.n * CH + FLOOR; e.side === 'L' ? f(0, y, 4, y + 2, 1) : f(W - 5, y, W, y + 2, 1); } for (const o of Rooms.parse(r.ops)) { const n = o.slice(1).map(Number), v = { R: 1, A: 0, X: 1, K: 1, O: 2, W: 2, Z: 1, P: 2, E: 2, S: 3 }[o[0]]; if (v !== undefined) f(n[0], n[1], n[2] ?? n[0], (o[0] === 'P' || o[0] === 'E' || o[0] === 'S' ? n[1] : n[3]) ?? n[1], v); }
    for (const e of Rooms.exits(r)) { const g = Rooms.ledge(r, e, (x, y) => m[y * W + x] ? ROCK : AIR); if (g) for (let x = g[0]; x <= g[1]; x++) m[g[2] * W + x] ||= 2; }
    for (const e of Rooms.exits(r)) { const g = Rooms.gap(r, e); if (e.side === 'L') f(0, g.a, 1, g.b, 0); else if (e.side === 'R') f(W - 2, g.a, W, g.b, 0); else if (e.side === 'U') f(g.a, 0, g.b, 4, 0); else { f(g.a, H - 3, g.b, H, 0); f(g.a, H - 3, g.b, H - 3, 2); } } return { m, W, H };
  },
  // Vista del lugar: el fondo de la región y, delante, la silueta de la sala tal como es
  view(room, w = 112, h = 72) {
    const [c, g] = mkCanvas(w, h, true), B = BIOME[room.biome], key = B.back === 'original' ? 'original' : room.biome, sky = B.calm || PAL.skyCalm; for (let i = 0; i < 8; i++) R(g, 0, h * i / 8, w, h / 8 + 1, B.sky ? sky[i] : (B.bg ? B.bg[Math.min(2, i >> 2)][0] : '#1b120e'));
    for (const i of [0, 1]) { const im = Assets.sheets['fondo:' + key + '-' + i]; if (!im) continue; const s = B.sky ? 0.42 : 0.3, sx = (room.x * 97 + i * 60) % Math.max(1, im.width - w / s), sy = B.sky ? Math.max(0, im.height * 0.42) : (room.y + 4) * 31 % Math.max(1, im.height - h / s); g.drawImage(im, sx, sy, w / s, h / s, 0, 0, w, h); }
    g.globalAlpha = B.sky ? 0.25 : 0.42; R(g, 0, 0, w, h, '#a08a6c'); g.globalAlpha = 1; const ink = '#120b09', T4 = 4, top = '#8a6f52'; if (room.arena) { for (let i = 0; i < 6; i++) { const x = 8 + i * w / 6.4; P(g, ink, [x, h - 10, x, h - 25, x + 4, h - 30, x + 9, h - 25, x + 9, h - 10]); } R(g, 0, h - 11, w, 11, ink); R(g, 0, h - 11, w, 1, top); return this.sepia(c); }
    const { m, W, H } = this.model(room), obj = Rooms.parse(room.obj), key2 = obj.find(o => o[0] === 'rest') || obj.find(o => o[0] === 'npc') || obj.find(o => o[0] === 'door') || obj[0] || ['', '', W / 2, H - 4], cw = Math.ceil(w / T4), ch = Math.ceil(h / T4), x0 = clamp(Math.round(+key2[2] - cw / 2), 0, Math.max(0, W - cw)), y0 = clamp(+key2[3] - ch + 4, 0, Math.max(0, H - ch));
    if (room.town) { const r = seeded(room.name.length * 7), y = (+key2[3] - y0) * T4; for (let i = 0; i < 5; i++) { const x = 2 + i * w / 4.6 + r() * 6, a = 14 + r() * 9, b = 14 + r() * 14; P(g, '#33231a', [x, y, x, y - b, x + a / 2, y - b - 7, x + a, y - b, x + a, y]); R(g, x + a * 0.35, y - b * 0.6, 3, 4, '#f2d489'); } }
    for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) { const at = (a, b) => m[clamp(b, 0, H - 1) * W + clamp(a, 0, W - 1)], v = at(x + x0, y + y0), X = x * T4, Y = y * T4; if (v === 1) { R(g, X, Y, 4, 4, ink); if (at(x + x0, y + y0 - 1) !== 1) R(g, X, Y, 4, 1, top); } else if (v === 2) { R(g, X, Y, 4, 2, ink); R(g, X, Y, 4, 1, top); } else if (v === 3) P(g, ink, [X, Y + 4, X + 2, Y, X + 4, Y + 4]); }
    for (const o of obj) { const x = (+o[2] - x0) * T4 + 2, y = (+o[3] - y0) * T4; if (x < -8 || x > w + 8 || y < 0 || y > h + 8) continue; if (o[0] === 'rest') { for (let i = -2; i < 4; i++) { R(g, x + i * 2, y - 5, 1, 5, '#efe2bd'); R(g, x + i * 2, y - 7, 1, 1, '#ffffff'); } } else if (o[0] === 'npc') { R(g, x - 2, y - 8, 4, 8, ink); R(g, x - 1, y - 11, 3, 3, ink); R(g, x - 3, y - 11, 6, 1, ink); } else if (o[0] === 'door') { R(g, x - 4, y - 13, 9, 13, ink); R(g, x - 2, y - 11, 5, 11, '#f2d489'); } else if (o[0] === 'sign') { R(g, x, y - 7, 1, 7, ink); R(g, x - 3, y - 9, 7, 4, ink); } }
    return this.sepia(c);
  },
  // Grabado: un icono grande sobre fondo rayado
  plate(name, w = 72, h = 72) { const [c, g] = mkCanvas(w, h, true); R(g, 0, 0, w, h, '#c9b58a'); for (let i = -h; i < w; i += 4) L(g, i, h, i + h, 0, 1, '#b9a478'); const s = Math.floor(Math.min(w, h) / 30) * 24 || 24; g.drawImage(Icons.get(name, 'tinta'), Math.round((w - s) / 2), Math.round((h - s) / 2), s, s); R(g, 0, 0, w, 2, '#6d4d37'); R(g, 0, h - 2, w, 2, '#6d4d37'); R(g, 0, 0, 2, h, '#6d4d37'); R(g, w - 2, 0, 2, h, '#6d4d37'); return c; },
};
