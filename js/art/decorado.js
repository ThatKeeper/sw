// DECORADO DE LAS SALAS: hornea cada sala (roca, plataformas, piezas) con el estilo de su ambiente, las capas de fondo,
// los objetos con los que se interactúa y la penumbra. La arena original sigue saliendo de scenery.js, intacta.
const Decor = {
  cache: new Map(), backs: new Map(), arenaSet: null, flames: [], fires: [], hearts: [], glows: [], hangs: [], biome: null,
  own: { canvas: null, lit: null, stain: null },

  // --- Selección ---
  use(s) { for (const k of ['canvas', 'lit', 'stain', 'lamps', 'layer', 'smoke']) Scenery[k] = s[k]; this.flames = s.flames || []; this.fires = s.fires || []; this.hearts = s.hearts || []; this.glows = s.glows || []; this.hangs = s.hangs || []; },
  keep() { const S = Scenery; if (!this.arenaSet) this.arenaSet = { canvas: S.canvas, lit: S.lit, stain: S.stain, lamps: S.lamps, layer: S.layer, smoke: S.smoke }; },
  arena() { this.keep(); this.biome = null; this.use(this.arenaSet); },
  room(r) {
    this.keep(); const B = this.biome = BIOME[r.biome]; if (Render.skyFor) Render.skyFor(r.biome);
    let s = this.cache.get(r.id); if (s) { this.cache.delete(r.id); this.cache.set(r.id, s); return this.use(s); }
    this.flames = []; this.fires = []; this.hearts = []; this.glows = []; this.hangs = []; this.lamps = []; s = r.arena ? this.bakeArena() : this.bake(r, B);
    Object.assign(s, { layer: B.back === 'original' ? this.arenaSet.layer : this.back(r.biome, B), smoke: B.back === 'original' ? this.arenaSet.smoke : [], flames: this.flames, fires: this.fires, hearts: this.hearts, glows: this.glows, hangs: this.hangs });
    this.cache.set(r.id, s); if (this.cache.size > 4) { const [k, old] = this.cache.entries().next().value; this.cache.delete(k); for (const c of [old.canvas, old.lit, old.stain[0]]) c.width = c.height = 1; }
    this.use(s);
  },
  // En la campaña el muro este de la arena está abierto: se copia el decorado y se recorta el paso
  bakeArena() {
    const A0 = this.arenaSet, cp = c => { const [d, g] = mkCanvas(c.width, c.height); g.drawImage(c, 0, 0); g.clearRect((76 - 2) * Q, 0, 2 * Q, 17 * Q); const x = 74 * Q; for (let i = 0; i < 2 * Q; i++) { const h = 6 + Math.sin(i * 0.2) * 2 | 0; R(g, x + i, 17 * Q, 1, h, PAL.earth[4]); } R(g, x, 17 * Q, 2 * Q, 1, PAL.sand[4]); return d; }, canvas = cp(A0.canvas);
    return { canvas, lit: cp(A0.lit), stain: mkCanvas(canvas.width, canvas.height), lamps: A0.lamps };
  },
  lamp(x, y, r, col, kind, top) { this.lamps.push({ x: x / A, y: y / A, i: this.lamps.length, r, col, kind, top }); }, // top: de dónde cuelga; entonces lo pinta Entorno, que lo balancea
  cuelga(k, x, y, o) { this.hangs.push({ k, x, y, ...o }); },
  glow(x, y, r, col) { this.glows.push([x, y, r, col]); },

  bake(r, B) {
    const [c, g] = mkCanvas(MW * Q, MH * Q + 64), rn = Rooms.rand(r.id + 'arte'); this.wall(g, rn, r, B); if (Rooms.sky(r)) this.pockets(g, rn, B);
    const front = []; for (const p of Rooms.parse(r.d)) { const fn = PIECES[p[0]]; if (!fn) continue; if (p[0] === 'lamp') { front.push(p); continue; } fn(g, rn, +p[1] * Q + Q / 2, +p[2] * Q, B, p.slice(3)); }
    if (r.town || !Rooms.sky(r)) this.contact(g); this.tiles(g, rn, r, B); for (const p of front) PIECES.lamp(g, rn, +p[1] * Q + Q / 2, +p[2] * Q, B);
    // Copia iluminada, igual que en la arena
    const [l, lg] = mkCanvas(c.width, c.height); lg.drawImage(c, 0, 0); lg.globalCompositeOperation = 'color-dodge'; lg.fillStyle = B.style === 'ceniza' || B.style === 'sillar' ? '#8f8a78' : '#a8764a'; lg.fillRect(0, 0, c.width, c.height); lg.globalCompositeOperation = 'lighter'; lg.fillStyle = '#26130a'; lg.fillRect(0, 0, c.width, c.height); lg.globalCompositeOperation = 'destination-in'; lg.drawImage(c, 0, 0);
    Scenery.lit = l; for (const k of this.lamps) { Light.reveal(g, k.x * A, k.y * A, Math.min(256, k.r), 0.6); if (k.kind && k.top === undefined) Scenery.lantern(g, k.x * A, k.y * A); }
    return { canvas: c, lit: l, stain: mkCanvas(c.width, c.height), lamps: this.lamps };
  },
  // Pared del fondo en interiores: tablones, azulejos o sillares
  wall(g, r, room, B) {
    const w = MW * Q, h = MH * Q, W = PAL.wood; if (B.style === 'tablas') { Scenery.planks(g, r, 2 * Q, 2 * Q, w - 4 * Q, h - 5 * Q, [W[0], '#24160f', W[1]], 0); R(g, 2 * Q, h - 8 * Q, w - 4 * Q, 5, W[2]); R(g, 2 * Q, h - 8 * Q, w - 4 * Q, 1, W[3]); for (let x = 6 * Q; x < w - 4 * Q; x += 7 * Q) { R(g, x, 2 * Q, 12, h - 5 * Q, W[1]); R(g, x, 2 * Q, 2, h - 5 * Q, W[2]); } return; }
    if (B.style === 'azulejo') { const S = ['#162126', '#22333a', '#2d444a', '#3d575b']; for (let y = 2 * Q; y < h - 3 * Q; y += 16) for (let x = 2 * Q; x < w - 2 * Q; x += 16) { if (r() < 0.05) { R(g, x, y, 16, 16, '#0a0f12'); continue; } R(g, x, y, 16, 16, S[0]); R(g, x + 1, y + 1, 14, 14, S[1 + (r() < 0.25)]); if (r() < 0.12) L(g, x + 2, y + 3, x + 12, y + 13, 1, S[0]); if (r() < 0.02) R(g, x + 3, y, 3, 16 + r() * 30, PAL.violet[1]); } R(g, 2 * Q, h - 7 * Q, w - 4 * Q, 6, S[3]); return; }
    if (B.style === 'sillar') { const S = ['#11181c', '#1c262c', '#243138', '#33434a']; for (let y = 0, j = 0; y < h; y += 24, j++) for (let x = -(j % 2) * 24; x < w; x += 48) { if (r() < 0.22) continue; R(g, x + 1, y + 1, 46, 22, S[r() < 0.7 ? 1 : 2]); R(g, x + 1, y + 1, 46, 1, S[3]); if (r() < 0.1) L(g, x + 10, y + 3, x + 26, y + 20, 1, S[0]); } }
  },
  // A cielo abierto, los huecos con techo de roca enseñan tierra al fondo, no cielo
  pockets(g, r, B) { const K = B.rock; for (let x = 0; x < MW; x++) for (let y = 1; y < MH - 1; y++) { if (World.at(x, y - 1) !== ROCK || World.at(x, y) === ROCK) continue; let e = y; while (e < MH && World.at(x, e) !== ROCK) e++; if (e - y > 8 || e >= MH) { y = e; continue; } R(g, x * Q, y * Q - 2, Q, (e - y) * Q + 6, B.style === 'ceniza' ? '#14191f' : '#23150f'); for (let i = 0; i < (e - y) * 5; i++) { const a = x * Q + r() * Q, b = y * Q + r() * (e - y) * Q; L(g, a, b, a + 4 + r() * 7, b - 3, 1, r() < 0.5 ? K[1] : K[0]); } y = e; } },
  contact(g) { // sombra blanda donde la pared toca la roca: despega los planos
    for (let y = 0; y < MH; y++) for (let x = 0; x < MW; x++) { if (SOLID[World.at(x, y)]) continue; if (SOLID[World.at(x, y - 1)]) for (let i = 0; i < Q; i++) for (let j = 0; j < 12; j++) if ((12 - j) * 1.1 > BAYER[(j & 3) * 4 + (i & 3)]) R(g, x * Q + i, y * Q + j, 1, 1, '#07050699'); }
  },
  branch(g, r, x, y, a, l, w, c, e) { if (l < 6) return; const nx = x + Math.cos(a) * l, ny = y + Math.sin(a) * l; L(g, x, y, nx, ny, Math.max(1, w), c); if (w > 2) L(g, x + w / 2, y, nx + w / 2 - 1, ny, 1, e); this.branch(g, r, nx, ny, a - 0.35 - r() * 0.45, l * 0.72, w - 2.5, c, e); this.branch(g, r, nx, ny, a + 0.28 + r() * 0.5, l * 0.66, w - 2.5, c, e); },
  crate(g, r, px, py, s) { const W = PAL.wood, S = PAL.sand; R(g, px, py, s, s, PAL.ink); R(g, px + 1, py + 1, s - 2, s - 2, W[2]); for (let i = 7; i < s - 2; i += 7) R(g, px + i, py + 2, 1, s - 4, W[0]); L(g, px + 5, py + 5, px + s - 6, py + s - 6, 5, W[3]); L(g, px + 6, py + 3, px + s - 5, py + s - 8, 1, W[4]); for (const [a, b, w, h] of [[1, 1, s - 2, 5], [1, s - 6, s - 2, 5], [1, 1, 5, s - 2], [s - 6, 1, 5, s - 2]]) R(g, px + a, py + b, w, h, W[3]); R(g, px + 1, py + 1, s - 2, 1, S[4]); R(g, px + 1, py + 1, 1, s - 2, W[4]); R(g, px + 5, py + 6, s - 11, 1, W[0]); for (const [a, b] of [[3, 3], [s - 5, 3], [3, s - 4], [s - 5, s - 4]]) R(g, px + a, py + b, 1, 1, PAL.ink); if (r() < 0.6) P(g, PAL.ink, [px + s * 0.55, py + s, px + s * 0.66, py + s - 6, px + s * 0.8, py + s]); },

  // --- Casillas ---
  tiles(g, r, room, B) {
    const K = B.rock, C = B.crust, W = PAL.wood, S = PAL.sand, at = (x, y) => World.at(x, y), solid = (x, y) => { const t = at(x, y); return t === ROCK; }, st = B.style, sky = Rooms.sky(room);
    const deep = (x, y) => solid(x - 2, y) && solid(x + 2, y) && solid(x, y - 2) && solid(x, y + 2) && solid(x - 2, y - 2) && solid(x + 2, y - 2) && solid(x + 2, y + 2) && solid(x - 2, y + 2);
    for (let y = 0; y < MH + 2; y++) for (let x = 0; x < MW; x++) {
      const px = x * Q, py = y * Q, t = y >= MH ? at(x, MH - 1) : at(x, y);
      if (t === CRATE) { this.crate(g, r, px, py, Q); continue; } if (t !== ROCK) continue; const far = deep(x, y);
      if (st === 'hierro') { R(g, px, py, Q, Q, K[1]); R(g, px, py, Q, 1, K[2]); R(g, px, py, 1, Q, K[2]); R(g, px + Q - 1, py, 1, Q, K[0]); R(g, px, py + Q - 1, Q, 1, K[0]); if (!far) for (const [a, b] of [[4, 4], [26, 4], [4, 26], [26, 26]]) R(g, px + a, py + b, 2, 2, K[3]); for (let i = 0; i < 3; i++) R(g, px + r() * 28, py + r() * 28, 2 + r() * 8, 2 + r() * 5, r() < 0.4 ? PAL.ember[0] : K[0]); }
      else if (st === 'azulejo') { R(g, px, py, Q, Q, K[0]); if (!far) for (const a of [0, 16]) for (const b of [0, 16]) if (r() > 0.08) { R(g, px + a + 1, py + b + 1, 14, 14, r() < 0.2 ? K[2] : K[1]); R(g, px + a + 1, py + b + 1, 14, 1, K[3]); if (r() < 0.12) L(g, px + a + 3, py + b + 12, px + a + 11, py + b + 4, 1, K[0]); } }
      else if (st === 'sillar') { R(g, px, py, Q, Q, K[0]); for (const j of [0, 16]) { const o = ((y * 2 + j / 16) % 2) * 16, half = ((x * 32 + o) % 64) < 32; R(g, px + (half ? 1 : 0), py + j + 1, half ? 31 : 31, 14, far ? K[0] : r() < 0.3 ? K[2] : K[1]); if (!far) { R(g, px + (half ? 1 : 0), py + j + 1, 31, 1, K[3]); if (!half) R(g, px + 31, py + j, 1, 16, K[0]); if (r() < 0.15) L(g, px + r() * 20, py + j + 3, px + 8 + r() * 20, py + j + 13, 1, K[0]); if (r() < 0.12) R(g, px + 4 + r() * 20, py + j + 5, 5, 3, '#3a4636'); } } }
      else if (st === 'tablas') { R(g, px, py, Q, Q, K[0]); for (const b of [0, 11, 22]) { R(g, px, py + b, Q, 10, far ? K[0] : r() < 0.4 ? K[2] : K[1]); if (!far) { R(g, px, py + b, Q, 1, K[3]); L(g, px + 3 + r() * 6, py + b + 5, px + 14 + r() * 14, py + b + 5, 1, K[0]); } } }
      else { // tierra, veta, ceniza
        R(g, px, py, Q, Q, K[0]); if (!far) for (let i = 0; i < 6; i++) { const a = r() * 26, b = r() * 30, n = 3 + r() * 9; L(g, px + a, py + b, px + a + n * 0.8, py + b - n * 0.5, 1, r() < 0.65 ? K[1] : PAL.ink); }
        if (r() < (far ? 0.05 : 0.18)) { const sx = px + 4 + r() * 18, sy = py + 12 + r() * 12; P(g, K[2], [sx, sy, sx + 4, sy - 4, sx + 9, sy - 1, sx + 7, sy + 4, sx + 1, sy + 4]); L(g, sx + 1, sy - 1, sx + 5, sy - 4, 1, K[4]); }
        if (st === 'veta' && r() < 0.16) { let a = px + r() * 30, b = py + r() * 30, n = r() * TAU; for (let i = 0; i < 6; i++) { const na = a + Math.cos(n) * 8, nb = b + Math.sin(n) * 8; if (!solid(na / Q | 0, nb / Q | 0)) break; L(g, a, b, na, nb, i < 3 ? 2 : 1, B.vein[i % 2 + 1]); a = na; b = nb; n += (r() - 0.5) * 1.6; } if (solid(a / Q | 0, b / Q | 0)) R(g, a, b, 2, 2, B.vein[3]); }
      }
    }
    const hard = st === 'hierro' || st === 'azulejo' || st === 'sillar' || st === 'tablas', open = (x, y) => { const t = at(x, y); return t !== ROCK; };
    for (let y = 0; y < MH; y++) for (let x = 0; x < MW; x++) { if (at(x, y) !== ROCK) continue; const px = x * Q, py = y * Q; // cantos
      if (x > 0 && open(x - 1, y)) hard ? (R(g, px, py, 3, Q, C[0]), R(g, px, py, 1, Q, C[1])) : (() => { for (let i = 0; i < Q; i += 2) R(g, px, py + i, 2 + r() * 5, 2, r() < 0.5 ? K[3] : K[2]); })();
      if (x < MW - 1 && open(x + 1, y)) hard ? (R(g, px + Q - 3, py, 3, Q, K[2]), R(g, px + Q - 1, py, 1, Q, K[0])) : (() => { for (let i = 0; i < Q; i += 2) { const n = 2 + r() * 5; R(g, px + Q - n, py + i, n, 2, r() < 0.6 ? K[2] : K[3]); } })();
      if (y < MH - 1 && open(x, y + 1)) { if (hard) R(g, px, py + Q - 4, Q, 4, K[0]); else for (let i = 0; i < Q; i += 2) { const n = 2 + r() * 6; R(g, px + i, py + Q - 2, 2, n, K[1]); if (r() < 0.04) P(g, K[1], [px + i - 5, py + Q, px + i + 5, py + Q, px + i, py + Q + 12 + r() * 20]); } }
      if (y === 0 || !open(x, y - 1)) continue;
      if (hard) { R(g, px, py, Q, 6, C[0]); R(g, px, py, Q, 1, C[2]); R(g, px, py + 1, Q, 1, C[1]); R(g, px, py + 6, Q, 2, K[0]); if (st === 'sillar' && r() < 0.25) for (let i = 0; i < 4; i++) L(g, px + 6 + i * 4, py, px + 3 + i * 5, py + 5 + r() * 9, 1, '#4a5a40'); continue; }
      for (let i = 0; i < Q; i++) { const h = 6 + Math.sin((px + i) * 0.13) * 2 + r() * 4 | 0; R(g, px + i, py, 1, h, C[0]); R(g, px + i, py + h, 1, 2 + r() * 5, K[2]); if (r() < 0.5) R(g, px + i, py + 1 + r() * 4, 1, 1, r() < 0.5 ? C[1] : K[2]); }
      R(g, px, py, Q, 1, C[2]); R(g, px, py + 1, Q, 1, C[1]); if (r() < 0.3) { const a = px + r() * 26; L(g, a, py + 8, a + r() * 14 - 7, py + 22 + r() * 8, 1, K[3]); }
      if (sky && r() < 0.45 && at(x, y - 1) === AIR) { const a = px + 5 + r() * 22, c = st === 'ceniza' ? ['#58616a', '#8b9191'] : [S[1], S[2]]; for (let i = 0; i < 5; i++) L(g, a + i, py - 1, a + i * 3 - 6 + r() * 3, py - 5 - r() * 7, 1, c[r() < 0.5 ? 0 : 1]); } if (!sky && r() < 0.2) for (let i = 0; i < 3; i++) P(g, K[3], [px + r() * 24, py, px + 3 + r() * 24, py - 3 - r() * 3, px + 8 + r() * 20, py]);
      if (st === 'ceniza') { R(g, px, py - 1, Q, 2, '#a9ada3'); if (r() < 0.5) P(g, '#8b9191', [px + r() * 8, py, px + 12, py - 4, px + 22 + r() * 8, py]); }
    }
    for (let y = 0; y < MH; y++) for (let x = 0; x < MW; x++) { const t = at(x, y), px = x * Q, py = y * Q; if (t === PLAT) this.plat(g, r, x, y, px, py, st); else if (t === SPIKE) this.spikes(g, r, px, py, B); }
  },
  plat(g, r, x, y, px, py, st) {
    const W = PAL.wood, S = PAL.steel, e = World.at(x + 1, y) !== PLAT, s = World.at(x - 1, y) !== PLAT;
    if (st === 'hierro' || st === 'azulejo') { R(g, px, py, Q, 10, PAL.ink); R(g, px, py, Q, 3, S[3]); R(g, px, py, Q, 1, S[4]); for (let i = 1; i < Q; i += 5) L(g, px + i, py + 3, px + i + 3, py + 8, 1, S[2]); R(g, px, py + 7, Q, 2, S[2]); if (e || s) { L(g, px + (s ? 4 : 27), py + 9, px + (s ? 4 : 27), py + 24, 2, S[1]); } return; }
    if (st === 'sillar' || st === 'ceniza') { const K = ['#11161a', '#2b363b', '#46555a', '#8b9790', '#cfd0be']; R(g, px, py, Q, 13, PAL.ink); R(g, px, py, Q, 10, K[2]); R(g, px, py, Q, 1, K[4]); R(g, px, py + 1, Q, 1, K[3]); R(g, px, py + 7, Q, 3, K[1]); if (x % 2) R(g, px, py + 2, 1, 8, K[0]); if (r() < 0.3) L(g, px + r() * 20, py + 2, px + 6 + r() * 20, py + 8, 1, K[0]); if (e || s) { const a = px + (s ? 0 : Q), d = s ? 1 : -1; P(g, K[1], [a, py + 12, a + d * 14, py + 12, a + d * 3, py + 26, a, py + 26]); } return; }
    R(g, px, py, Q, 11, PAL.ink); R(g, px, py, Q, 7, W[3]); R(g, px, py, Q, 1, PAL.sand[4]); R(g, px, py + 1, Q, 1, W[5]); R(g, px, py + 7, Q, 2, W[1]); const j = 5 + r() * 20 | 0; R(g, px + j, py + 1, 1, 7, W[0]); R(g, px + j - 2, py + 3, 1, 1, PAL.ink); L(g, px + 2, py + 4, px + 5 + r() * 18, py + 4, 1, W[2]); if (r() < 0.3) R(g, px + r() * 28, py + 9, 2, 2 + r() * 6, W[1]); if (e) R(g, px + 30, py + 1, 2, 7, W[4]); if (s) R(g, px, py + 1, 2, 7, W[4]);
    if (e || s) { const a = px + (s ? 5 : Q - 5); let b = py + 9; for (let k = y + 1; k < MH && !SOLID[World.at(x, k)] && World.at(x, k) !== PLAT; k++) b = (k + 1) * Q; if (b - py < 9 * Q) { R(g, a - 3, py + 9, 6, b - py - 9, W[1]); R(g, a - 3, py + 9, 1, b - py - 9, W[2]); L(g, a, py + 32, a + (s ? 18 : -18), py + 11, 3, W[1]); } else L(g, a, py + 9, a, py - 60, 1, PAL.sand[1]); }
  },
  spikes(g, r, px, py, B) { const S = B.style === 'sillar' || B.style === 'tierra' ? [PAL.bone[0], PAL.bone[2], PAL.bone[4]] : [PAL.steel[1], PAL.steel[3], PAL.steel[4]]; for (let i = 0; i < 4; i++) { const a = px + 4 + i * 8, h = 17 + r() * 11; P(g, PAL.ink, [a - 6, py + Q, a, py + Q - h - 3, a + 6, py + Q]); P(g, S[0], [a - 4, py + Q, a, py + Q - h, a + 4, py + Q]); P(g, S[1], [a, py + Q, a, py + Q - h, a + 4, py + Q]); R(g, a, py + Q - h, 1, 5, S[2]); if (r() < 0.4) R(g, a - 1, py + Q - h, 2, 6, PAL.crimson[2]); } },

  // --- Capas de fondo por ambiente (tres por sala, en caché) ---
  back(key, B) {
    let L3 = this.backs.get(key); if (L3) return L3; const bg = B.bg;
    const img = [0, 1, 2].map(i => Assets.back(key + '-' + i)); if (img.every(Boolean)) L3 = bg.map(([col], i) => B.sky ? [img[i], [0.12, 0.27, 0.46][i], col] : [img[i], [0.12, 0.27, 0.46][i], col, true]);
    else if (B.sky) L3 = this.graves(bg); else L3 = bg.map(([col, edge], i) => [this.cave(i, col, edge, B), [0.12, 0.27, 0.46][i], col, true]);
    this.backs.set(key, L3); if (this.backs.size > 3) { const k = this.backs.keys().next().value; for (const l of this.backs.get(k)) l[0].width = 1; this.backs.delete(k); for (const [id] of this.cache) if (!ROOMS[id] || ROOMS[id].biome === k) this.cache.delete(id); } return L3;
  },
  cave(n, col, edge, B) { // galerías que se repiten en las dos direcciones; n: 0 lejos, 2 cerca
    const w = SW / 2, h = 640, [c, g] = mkCanvas(w, h), kx = TAU / w, ky = TAU / h, r = seeded(31 + n * 7 + col.length), lim = [-9, 0.15, 0.75][n], v = (x, y) => Math.sin(x * kx * (3 + n) + Math.sin(y * ky * 2 + n) * 1.4) + Math.sin(y * ky * (2 + n) + Math.sin(x * kx * 4 + n * 2) * 1.1) * 0.8 + Math.sin(x * kx * 17 + y * ky * 5) * 0.16 + Math.sin(x * kx * 9 - y * ky * 11) * 0.14;
    if (!n) { R(g, 0, 0, w, h, col); for (let i = 0; i < 900; i++) { const x = r() * w, y = r() * h; L(g, x, y, x + 5 + r() * 14, y - 3 - r() * 6, 1, edge); } }
    else for (let x = 0; x < w; x += 2) { let run = -1; for (let y = 0; y <= h; y += 2) { const on = y < h && v(x, y) > lim; if (on && run < 0) run = y; if (!on && run >= 0) { R(g, x, run, 2, y - run, col); R(g, x, run, 2, 2, edge); run = -1; } } if (r() < 0.2) R(g, x, r() * h, 8, 1, col); }
    if (B.back === 'mina' && n < 2) for (let i = 0; i < 4; i++) { const x = 60 + i * 256, C = n ? edge : edge; R(g, x, 0, 9, h, C); R(g, x + 96, 0, 9, h, C); for (let j = 0; j < 4; j++) { R(g, x - 14, j * 160 + 20, 134, 8, C); L(g, x + 8, j * 160 + 28, x + 96, j * 160 + 180, 3, C); } if (n) { const y = 80 + i * 130 % 560; R(g, x + 46, y, 8, 11, (B.vein || PAL.ember)[1]); R(g, x + 48, y + 2, 4, 7, (B.vein || PAL.ember)[2]); L(g, x + 50, y, x + 50, y - 50, 1, col); } }
    if (B.back === 'cripta') for (let i = 0; i < 4; i++) { const x = i * 256, y0 = n * 60; for (const y of [y0, y0 + 320]) { const C = n ? edge : edge; R(g, x + 6, y, 14 + n * 5, 320, C); for (let k = 0; k < 236; k += 2) { const u = k / 236, q = Math.sqrt(1 - Math.abs(u * 2 - 1) ** 1.6) * 96; R(g, x + 20 + k, y, 2, 104 - q, n ? C : edge); } R(g, x, y + 100, 28 + n * 5, 7, C); if (n === 1 && i % 2) { D(g, x + 138, y + 150, 24, edge); for (let k = 0; k < 6; k++) D(g, x + 138 + Math.cos(k * 1.047) * 14, y + 150 + Math.sin(k * 1.047) * 14, 5, PAL.crimson[0]); } } }
    if (B.back === 'cueva' && n === 1 || B.back === 'mina' && n === 2) for (let i = 0; i < 26; i++) { const x = r() * w, y = r() * h; if (v(x, y) > lim) { const vn = B.vein || [0, PAL.earth[2], PAL.earth[3], PAL.earth[4]]; for (let k = 0; k < 4; k++) L(g, x + k * 7, y + Math.sin(k * 2) * 6, x + 7 + k * 7, y + Math.sin(k * 2 + 2) * 6, 1, vn[1 + k % 2]); } }
    if (B.style === 'azulejo' || B.style === 'hierro') for (let i = 0; i < 5; i++) { const y = 60 + i * 128; R(g, 0, y, w, 7 + n * 3, edge); for (let x = 40; x < w; x += 128) R(g, x, y - 3, 8, 13 + n * 3, edge); }
    return c;
  },
  graves(bg) { // Tierra Consagrada: catedral hundida, santos de rodillas y un bosque sin hojas
    const mk = (fn, [col, edge], base, s) => { const [c, g] = mkCanvas(SW, 640); fn(g, seeded(s), col, edge, base); return c; }, hill = (g, r, col, edge, base, a) => { const y = x => base + Math.sin(x * TAU / SW * 2 + a) * 16 + Math.sin(x * TAU / SW * 7 + a) * 7 + Math.sin(x * TAU / SW * 31) * 2; for (let x = 0; x < SW; x++) { const t = Math.round(y(x)); R(g, x, t, 1, 640 - t, col); R(g, x, t, 1, 1, edge); } return y; };
    const far = (g, r, col, edge, base) => { const y = hill(g, r, col, edge, base, 1); const spire = (x, w, h) => { const b = y(x) + 6; R(g, x - w / 2, b - h, w, h, col); R(g, x - w / 2, b - h, 1, h, edge); P(g, col, [x - w / 2 - 4, b - h, x, b - h - w * 2.4, x + w / 2 + 4, b - h]); L(g, x - w / 2 - 4, b - h, x, b - h - w * 2.4, 1, edge); L(g, x, b - h - w * 2.4, x, b - h - w * 2.4 - 16, 2, col); L(g, x - 5, b - h - w * 2.4 - 9, x + 5, b - h - w * 2.4 - 9, 2, col); for (let i = 14; i < h - 10; i += 26) P(g, edge, [x - 3, b - h + i + 14, x - 3, b - h + i + 4, x, b - h + i, x + 3, b - h + i + 4, x + 3, b - h + i + 14]); };
      for (const [x, w, h] of [[300, 26, 90], [352, 40, 130], [420, 30, 104], [472, 22, 70], [980, 20, 60], [1016, 30, 88], [1540, 34, 120], [1596, 24, 84], [1650, 44, 150], [1720, 24, 90]]) spire(x, w, h); R(g, 300, y(380) - 60, 180, 70, col); R(g, 1540, y(1620) - 64, 180, 80, col); O(g, 1650, y(1650) - 100, 15, edge, 0, TAU, 2); };
    const mid = (g, r, col, edge, base) => { const y = hill(g, r, col, edge, base, 4); for (const X of [140, 1180]) for (let i = 0; i < 7; i++) { const x = X + i * 62, b = y(x) + 10, h = 96; if (i === 4) continue; R(g, x, b - h, 13, h, col); R(g, x, b - h, 1, h, edge); for (let k = 0; k < 50; k++) { const q = Math.sqrt(1 - (k / 25 - 1) ** 2) * 24; if (i < 6 && i !== 3) R(g, x + 13 + k, b - h - 8, 1, 34 - q, col); } R(g, x - 3, b - h - 10, 68, 5, col); R(g, x - 3, b - h - 10, 68, 1, edge); }
      for (const [x, s] of [[780, 1], [1790, 1.25]]) { const b = y(x) + 8, q = (...p) => p.map((v, i) => i % 2 ? b + v * s : x + v * s); P(g, col, q(-46, 0, -40, -46, -20, -78, -16, -104, 0, -118, 14, -106, 14, -84, 34, -58, 50, -30, 48, 0)); L(g, ...q(-20, -78), ...q(0, -118), 1, edge); L(g, ...q(-40, -46), ...q(-20, -78), 1, edge); P(g, edge, q(16, -70, 40, -84, 42, -78, 20, -60)); O(g, x - 2 * s, b - 104 * s, 26 * s, edge, 0, TAU, 2); } };
    const near = (g, r, col, edge, base) => { const y = hill(g, r, col, edge, base, 2); for (let i = 0; i < 13; i++) { const x = 60 + i * 156 + r() * 40; this.branch(g, r, x, y(x) + 5, -1.57 + r() * 0.4 - 0.2, 40 + r() * 16, 9, col, edge); } for (let i = 0; i < 44; i++) { const x = r() * SW, b = y(x) + 3, h = 12 + r() * 16; if (r() < 0.5) { L(g, x, b, x + r() * 4 - 2, b - h, 3, col); R(g, x - 5, b - h + 5, 12, 3, col); } else { R(g, x, b - h + 5, 11, h, col); D(g, x + 5, b - h + 5, 5, col); R(g, x, b - h + 2, 10, 1, edge); } } };
    return [[mk(far, bg[0], 420, 3), 0.12, bg[0][0]], [mk(mid, bg[1], 470, 5), 0.27, bg[1][0]], [mk(near, bg[2], 498, 8), 0.46, bg[2][0]]];
  },
};
