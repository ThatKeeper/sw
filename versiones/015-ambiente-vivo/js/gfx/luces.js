// GESTOR DE LUCES. Reúne las que ya existen en el juego (faroles, fuegos, balas, almas, fogonazos), descarta las que no llegan a la pantalla,
// se queda con las más importantes y calcula hasta dónde ve cada una. Las sombras son mapas polares: una fila de distancias por luz.
const Luces = {
  tapas: [], V: '', list: [], temp: [], free: [], hex: {}, N: 48, row: 0, rows: new Map(), map: null, fresh: [],
  // Luz que nace y se apaga: disparos, impactos, explosiones. x, y en unidades de juego; r en píxeles de arte
  spark(x, y, r, col, k = 1, life = 0.12, vol = 0, cono = 0) { if (!Gfx.on || !Gfx.now.luz || !ART.flash) return; const l = this.free.pop() || {}; l.x = x * A; l.y = y * A; l.r = r; l.col = col; l.k = k * Gfx.power; l.life = l.max = life; l.vol = vol; l.cono = cono; this.temp.push(l); if (this.temp.length > 40) this.free.push(this.temp.shift()); },
  tick(dt) { let n = 0; for (const l of this.temp) { l.life -= dt; if (l.life > 0) this.temp[n++] = l; else this.free.push(l); } this.temp.length = n; },
  clear() { this.temp.length = 0; },
  // Color de la paleta convertido en color de luz: mismo tono, a plena potencia y en escala lineal
  tint(h) { let c = this.hex[h]; if (!c) { const q = rgb(h), m = Math.max(...q, 1); c = this.hex[h] = q.map(v => 0.1 + 0.9 * Math.pow(v / m, 1.35)); } return c; },

  gather(cam, w, h, t) {
    const L = this.list, now = Gfx.now, title = Game.mode === 'title', p = Game.player, on = (x, y, r) => x + r > cam.x && x - r < cam.x + w && y + r > cam.y && y - r < cam.y + h; L.length = 0;
    const add = (x, y, r, col, k, o) => { if (k > 0.02 && on(x, y, r)) { const c = this.tint(col); L.push({ x, y, r, c, k, z: 0.55, sh: 1, vol: 0, still: 0, cono: 0, ...o }); } }, E = PAL.ember, V = PAL.violet;
    const foco = Decor.biome && ['hierro', 'azulejo'].includes(Decor.biome.style); // pantallas de chapa: alumbran hacia abajo
    for (const l of Scenery.lamps) { if (l.off) continue; const fl = 1 + Math.sin(t * 9 + l.i * 3) * 0.05 + Math.sin(t * 23 + l.i) * 0.04; const q = Anomalias.lampara(l, t), k = 1.05 * fl * (q ? q[0] : 1), col = q && q[1] || l.col || E[2], x = Math.round((l.x + (l.dx || 0)) * A), y = Math.round((l.y + (l.dy || 0)) * A), r = (l.r || 170) * 1.55;
      if (now.oc && l.top !== undefined && foco) { add(x, y, r * 1.45, col, k * 1.25, { vol: 0.9, still: 1, cono: this.cono(Math.PI / 2 - (l.dx || 0) * 0.02, 0.62) }); add(x, y, r * 0.6, col, k * 0.6, { still: 1, vol: 0.3 }); } else add(x, y, r, col, k, { vol: 0.8, still: 1 }); }
    for (const [x, y, r, col] of Decor.glows || []) add(x, y, r * 1.7, col, 0.8 + Math.sin(t * 2.3 + x) * 0.12, { vol: 0.4, still: 1 });
    for (const [x, y] of Decor.fires || []) add(x + Math.sin(t * 17) * 1.5, y - 20, 280, E[2], 1.05 + Math.sin(t * 13 + x) * 0.14 + Math.sin(t * 31) * 0.07, { vol: 0.9 });
    let last = null; for (const [x, y, q] of Decor.flames || []) { if (last && Math.hypot(x - last[0], y - last[1]) < 46) continue; last = [x, y]; add(x, y - 8, 105, E[3], 0.55 + Math.sin(t * 11 + q) * 0.07, { sh: now.sh > 2 ? 1 : 0, still: 1 }); }
    for (const [x, y] of Decor.hearts || []) add(x, y, 170, PAL.crimson[4], 0.35 + Math.max(0, Math.sin(t * 5)) ** 3 * 0.7, { still: 1 });
    const P = Materia.pools, hot = Materia.hot; for (const q of P) { const x0 = Math.max(q.x0, cam.x - 120), x1 = Math.min(q.x1, cam.x + w + 120), n = Math.min(5, Math.ceil((x1 - x0) / 190)); for (let i = 0; i < n; i++) add(Math.round(x0 + (x1 - x0) * (i + 0.5) / n), q.y - 4, hot ? 190 : 140, hot ? E[2] : V[3], (hot ? 0.6 : 0.4) + Math.sin(t * 1.7 + i * 2 + q.y) * 0.08, { z: 0.35, vol: hot ? 0.6 : 0.15 }); }
    if (!title) {
      for (const b of Game.shots) { if (b.wait > 0) continue; const c = b.kind === 'acid' ? '#a4c24a' : b.kind === 'tinta' ? '#6a66d8' : b.mine || ['pillar', 'holy', 'coin', 'dyn', 'barreno', 'brasa', 'lead', 'thrown'].includes(b.kind) ? E[2] : V[3]; add(b.x * A, b.y * A - (b.kind === 'pillar' ? 90 : 0), b.kind === 'pillar' ? 340 : b.wave ? 70 : 120, c, b.kind === 'pillar' ? 1.6 : 0.85, { sh: b.kind === 'pillar' ? 1 : now.sh > 2 ? 1 : 0, vol: 0.5 }); }
      for (const s of Game.souls) add(s.x * A, s.y * A, 90, E[3], 0.6, { sh: 0 });
      for (const e of Game.enemies) { if (e.dead || e.asleep) continue; if (e.burn > 0) add(e.x * A, (e.y - e.h / 2) * A, 130, E[2], 0.8 + Math.sin(t * 27) * 0.15, { sh: 0 }); if (KINDS[e.kind].boss) add(e.x * A, (e.y - e.h) * A, 260, PAL.bone[3], 0.35, { sh: 0, z: 0.9 }); }
      for (const o of World.objs) if (o.k === 'rest' ? Camp.one('desc:' + Camp.room.id + ':' + o.id) : o.k === 'item' && Camp.active(o)) add(o.x * A, o.y * A - 20, o.k === 'rest' ? 230 : 120, E[o.k === 'rest' ? 2 : 3], 0.75 + Math.sin(t * 8 + o.x) * 0.07, { vol: 0.5 });
      for (const k of World.barrels) if (k.on && k.fuse > 0) add(k.x * A, k.y * A - 20, 150, E[3], 1.1, { sh: 0 });
      for (const l of FX.lines) if (l.w > 1) for (const u of [0.35, 0.75]) add((l.x0 + (l.x1 - l.x0) * u) * A, (l.y0 + (l.y1 - l.y0) * u) * A, 110, l.col, 0.7 * l.life / l.max, { sh: 0 }); // el rastro de una bala fina alumbra a su paso
      Estelas.lights(add);
    }
    Destrozos.lights(add); Ambiente.lights(add); Anomalias.lights(add);
    for (const f of Light.flashes) add(f.x, f.y, f.r * 1.75, f.col || E[3], Math.min(1.25, f.life / f.max * 1.5) * 1.15 * ART.flash * Gfx.power, { vol: 0.7, top: 2 });
    for (const f of this.temp) add(f.x, f.y, f.r, f.col, f.k * f.life / f.max, { sh: f.r > 100 ? 1 : 0, vol: f.vol, top: 1, cono: f.cono });
    // El forastero nunca se queda del todo a oscuras: un resplandor suave, sin sombra, que no delata de dónde sale
    const dark = Decor.biome ? Decor.biome.dark : 0; if (p && dark) add(p.x * A, p.y * A - 34, 300, PAL.bone[4], 0.2 + dark * 0.55, { sh: 0, z: 1.2, top: 3 });
    if (L.length > now.lights) { const cx = cam.x + w / 2, cy = cam.y + h / 2; for (const l of L) l.w = (l.top || 0) * 9 + l.k * l.r / (120 + Math.hypot(l.x - cx, l.y - cy) * 0.6); L.sort((a, b) => b.w - a.w); L.length = now.lights; }
    return L;
  },

  // ---- Sombras ----
  // Distancia a la primera pared en cada dirección, saltando de casilla en casilla. Las luces quietas se calculan una sola vez
  shadow(l, n) {
    const x = Math.round(l.x), y = Math.round(l.y), key = l.still ? x + ',' + y + ',' + Math.round(l.r) : ''; let q = key && this.rows.get(key); if (q && q.v === this.V && q.n === n) return q.row;
    if (!this.map || this.n !== n) { this.n = n; this.map = new Float32Array(n * this.N); this.rows.clear(); this.owner = []; this.row = 0; this.all = true; }
    let row = q ? q.row : -1; if (row < 0) { for (let i = 0; i < this.N; i++) { row = this.row = (this.row + 1) % this.N; if (!this.used.has(row)) break; } const old = this.owner[row]; if (old) this.rows.delete(old); this.owner[row] = key; }
    if (key) this.rows.set(key, { row, v: this.V, n }); this.cast(x, y, l.r, n, row * n); this.fresh.push(row); return row;
  },
  cast(x, y, max, n, at) {
    const g = World.grid, m = this.map, c0 = Math.floor(x / Q), r0 = Math.floor(y / Q), inside = c0 >= 0 && r0 >= 0 && c0 < MW && r0 < MH && SOLID[g[r0 * MW + c0]];
    for (let i = 0; i < n; i++) {
      const a = (i + 0.5) / n * TAU, dx = Math.cos(a), dy = Math.sin(a), sx = dx > 0 ? 1 : -1, sy = dy > 0 ? 1 : -1, ix = Math.abs(1 / dx) * Q, iy = Math.abs(1 / dy) * Q; let c = c0, r = r0, tx = (dx > 0 ? (c + 1) * Q - x : x - c * Q) / Math.abs(dx), ty = (dy > 0 ? (r + 1) * Q - y : y - r * Q) / Math.abs(dy), d = 0, out = !inside;
      while (d < max) { if (tx < ty) { d = tx; tx += ix; c += sx; } else { d = ty; ty += iy; r += sy; } if (c < 0 || r < 0 || c >= MW || r >= MH) { d = max; break; } const k = g[r * MW + c], s = SOLID[k] && k !== GATE; if (!s) out = true; else if (out) break; }
      m[at + i] = Math.min(d, max);
    }
    if (Gfx.now.oc) for (const q of this.tapas) this.tapa(q, x, y, max, n, at);
  },
  // Dirección y media abertura (radianes) en un solo número: el sombreador los separa
  cono(a, half) { return 1 + Math.round(((a / TAU % 1) + 1) % 1 * 1023) + Math.min(0.99, half / Math.PI); },
  // Un bulto (x0, y0, x1, y1 en píxeles de arte) recorta los rayos que lo cruzan. Se le entra un poco para que su cara iluminada se vea
  tapa(q, x, y, max, n, at) {
    const [x0, y0, x1, y1] = q; if (x0 - x > max || x - x1 > max || y0 - y > max || y - y1 > max || x > x0 - 4 && x < x1 + 4 && y > y0 - 4 && y < y1 + 4) return; const m = this.map, cx = (x0 + x1) / 2, cy = (y0 + y1) / 2, c = Math.atan2(cy - y, cx - x); let half = 0; for (const [a, b] of [[x0, y0], [x1, y0], [x0, y1], [x1, y1]]) { let d = Math.abs(Math.atan2(b - y, a - x) - c); if (d > Math.PI) d = TAU - d; half = Math.max(half, d); }
    const i0 = Math.floor((c - half) / TAU * n), i1 = Math.ceil((c + half) / TAU * n); for (let j = i0; j <= i1; j++) { const i = ((j % n) + n) % n, a = (i + 0.5) / n * TAU, dx = Math.cos(a) || 1e-6, dy = Math.sin(a) || 1e-6, ax = (x0 - x) / dx, bx = (x1 - x) / dx, ay = (y0 - y) / dy, by = (y1 - y) / dy, near = Math.max(Math.min(ax, bx), Math.min(ay, by)), far = Math.min(Math.max(ax, bx), Math.max(ay, by)); if (far > Math.max(0, near)) m[at + i] = Math.min(m[at + i], near + (far - near) * 0.35); }
  },
  // Datos por luz para el dibujo en lote: posición, radio, altura / color, fuerza / fila de sombra, blandura, volumen, semilla
  pack(cam) {
    const L = this.list, o = this.buf || (this.buf = new Float32Array(this.N * 12)), n = Gfx.now.rays, sh = Gfx.now.sh; this.tapas = Gfx.now.oc ? Destrozos.tapas() : []; this.V = Materia.version + '|' + (Gfx.now.oc ? Destrozos.firma : ''); this.used = new Set(); this.fresh.length = 0; this.all = false; let i = 0;
    for (const l of L) { let row = -1; if (sh && l.sh) { row = this.shadow(l, n); this.used.add(row); } o.set([l.x - cam.x, l.y - cam.y, l.r, l.z, l.c[0] * l.k, l.c[1] * l.k, l.c[2] * l.k, l.k, row, l.cono, l.vol, (l.x * 0.013 + l.y * 0.007) % 6.28], i); i += 12; }
    return L.length;
  },

  // ---- Luz general: ambiente, cielo y sol o luna ----
  ambient(o) {
    const B = Decor.biome, bright = Secret.bright, k = Cielo.out && !Cielo.quiet ? Cielo.dusk : 0, C = Clima, mul = (c, h, a) => { const q = rgb(h); for (let i = 0; i < 3; i++) c[i] *= Math.pow(1 + (q[i] / 255 - 1) * Math.min(1, a), 2); /* la misma tinta que el velo pintado, en escala lineal */ }, c = [1, 1, 1], dark = bright || !B ? 0 : B.dark;
    if (!bright) { if (dark) { const f = rgb(B.bg ? B.bg[0][1] : PAL.night), m = Math.max(...f); for (let i = 0; i < 3; i++) c[i] = 1 - Math.min(0.6, dark * 1.2) * (1 - f[i] / m * 0.35); } if (k) mul(c, '#3b4272', k * 0.62); mul(c, '#76809a', Math.max(0, C.nube - C.arena) * 0.58); mul(c, '#d49a5c', C.arena * 0.46); }
    const fl = C.destello * 0.4; c[0] += fl * 0.86; c[1] += fl * 0.92; c[2] += fl * 1.15; Anomalias.tinte(c); o.amb = c; o.dark = dark;
    const sky = !!Render.sky, w = artC.width, h = artC.height, wet = Math.max(0.18, 1 - C.nube * 0.78 - C.bruma * 0.42 - C.arena * 0.25); o.wet = C.mojado; o.fogW = C.bruma * 1.6 + C.arena * 1.35 + C.agua * 1 + Anomalias.niebla;
    // El relámpago es, por un instante, el sol de la sala: viene de donde ha caído y proyecta sombras duras
    if (sky && !bright && C.destello > 0.04) { o.sun = C.destello * 1.5; o.sunCol = [0.74, 0.82, 1.2]; o.sunAt = [w * C.rayoX, h * 0.04]; return o; }
    if (!sky || bright) { o.sun = 0; o.sunCol = [0, 0, 0]; o.sunAt = [w * 0.66, h * 0.27]; return o; }
    if (k > 0.6) { const a = ((Cielo.hour + 6) % 24) / 12; o.sunAt = [w * (0.08 + a * 0.9), h * (0.32 - Math.sin(clamp(a, 0, 1) * Math.PI) * 0.18)]; o.sunCol = [0.34, 0.42, 0.62]; o.sun = 0.55 * wet * (k - 0.6) * 2.5; }
    else { const pal = B ? B.calm : PAL.skyCalm, a = rgb(pal[7]), b = rgb(PAL.ember[2]), m = Math.max(...a), f = Render.mood * 0.6; o.sunAt = [w * 0.66, h * 0.27]; o.sunCol = a.map((v, i) => Math.pow((v / m) * (1 - f) + b[i] / 238 * f, 1.6)); o.sun = (1 - k / 0.6) * wet * 0.8; }
    return o;
  },
};
