// COMBATE VISUAL: qué deja cada bala según dónde pega, el tirón de cámara de cada arma y las estelas del forastero.
// Solo mira y dibuja: la puntería usa la cámara sin tirón, y ninguna regla, daño ni tiempo cambia aquí.
const Impactos = {
  // Por materia: [color de la mella, borde, partículas...], ángulo hacia fuera de la pared
  hit(x, y, a, tile, k = 1) {
    const m = Materia.of(tile), M = (Entorno.choca(x, y, tile), Motas), E = PAL.ember, out = this.normal(x, y, a), nx = Math.cos(out), ny = Math.sin(out), px = x + nx * 2, py = y + ny * 2, F = (kind, n, v, life, cols, s, sp = 0.75) => M.fan(kind, n * k, px, py, out, sp, v, life, cols, s), K = Decor.biome ? Decor.biome.rock : PAL.earth;
    switch (m) {
      case 'madera': F(0, 7, 190, 0.9, [PAL.wood[3], PAL.wood[4], PAL.wood[5]], 2.6); F(2, 2, 40, 0.5, [PAL.wood[2], PAL.wood[3]], 3); break;
      case 'metal': { F(1, 9, 300, 0.42, [E[3], E[4]], 2, 0.55); const r = 2 * out - a - Math.PI; M.fan(1, 3 * k, px, py, r, 0.12, 460, 0.3, [E[4]], 2.4); Luces.spark(px, py, 105, E[3], 0.9 * k, 0.09); if (k >= 1 && vr() < 0.5) Sfx.play('casing'); break; }
      case 'loza': case 'vidrio': F(3, 7, 210, 0.9, ['#c9dcd2', '#8fb0a8', '#e8f4ec'], 2.2); F(2, 2, 36, 0.4, ['#9fb4ac'], 2.4); Luces.spark(px, py, 60, '#d8f0e8', 0.35 * k, 0.07); break;
      case 'hueso': F(0, 5, 170, 0.8, [PAL.bone[2], PAL.bone[3]], 2.2); F(2, 4, 44, 0.6, [PAL.bone[1], PAL.bone[2]], 3.2); break;
      case 'piedra': F(0, 5, 200, 0.8, [K[3], K[4]], 2); F(2, 4, 50, 0.6, [K[3], K[4]], 3.4); F(1, 3, 240, 0.22, [E[3]], 1.4); Luces.spark(px, py, 60, E[3], 0.4 * k, 0.06); break;
      case 'ceniza': F(2, 6, 60, 0.8, [K[3], K[4]], 4); F(6, 6, 60, 1.6, [K[4], '#cfd0be'], 1.6, 1.3); break;
      default: F(2, 5, 58, 0.7, [K[3], K[4], PAL.sand[2]], 4); F(0, 4, 150, 0.7, [K[2], K[3]], 1.8); F(4, 4, 170, 0.8, [K[2], K[3]], 1.6); // tierra: terrones
    }
    if (tile === SEAL) { F(1, 3, 120, 0.5, [PAL.crimson[4]], 1.6); Luces.spark(px, py, 90, PAL.crimson[4], 0.6, 0.25); } this.mark(x, y, a, out, m, tile, Math.min(1.5, k));
  },
  // Hacia dónde mira la superficie: se prueba el aire de los cuatro lados
  normal(x, y, a) { let best = a + Math.PI, bk = -2; for (const q of [0, Math.PI / 2, Math.PI, -Math.PI / 2]) { if (World.solidPx(x + Math.cos(q) * 6, y + Math.sin(q) * 6)) continue; const k = -Math.cos(q - a); if (k > bk) { bk = k; best = q; } } return best; },
  // Mella dibujada en la capa de manchas del decorado; sobre tablas y roca rota, que se pintan aparte, va en una lista corta
  live: [], seq: 0,
  mark(x, y, a, out, m, tile, k) {
    if (!ART.stains) return; const X = Math.round(x * A - Math.cos(out) * 5), Y = Math.round(y * A - Math.sin(out) * 5), s = this.seq++ % 6; if (tile === PLANKS || tile === CRACK || tile === SEAL) { if (this.live.length > 30) this.live.shift(); this.live.push([X, Y, m, s, k, Math.floor(x / T), Math.floor(y / T), tile]); return; }
    const S = Scenery.stain; if (S) this.dent(S[1], X, Y, m, s, k);
  },
  dent(g, x, y, m, s, k) {
    const K = Decor.biome ? Decor.biome.rock : PAL.earth, I = PAL.ink, r = k > 1.2 ? 3 : 2, ray = (n, l, c, o = 0) => { for (let i = 0; i < n; i++) { const a = o + i / n * TAU + (s * 1.7 + i * 2.3) % 0.7, q = l * (0.6 + (i * 0.37 + s * 0.21) % 0.6); L(g, x + Math.cos(a) * r, y + Math.sin(a) * r, x + Math.cos(a) * q, y + Math.sin(a) * q, 1, c); } };
    if (m === 'madera') { for (let i = -2; i <= 2; i++) L(g, x - 4 - (i * 3 + s) % 5, y + i, x + 4 + (i * 5 + s) % 6, y + i, 1, i & 1 ? PAL.wood[5] : PAL.wood[1]); D(g, x, y, r, I); R(g, x - r, y - r, 2, 1, PAL.wood[5]); }
    else if (m === 'metal') { O(g, x, y, r + 2, PAL.steel[3], 3.4, 5.6); D(g, x, y, r, PAL.steel[1]); R(g, x - 1, y - 1, 2, 2, I); R(g, x + 1, y + r, 2, 1, PAL.steel[4]); if (s < 3) L(g, x + 3, y - 2, x + 8 + s, y - 4 - s, 1, PAL.steel[3]); }
    else if (m === 'loza' || m === 'vidrio') { ray(6, 9 * k, '#c9dcd2', s); O(g, x, y, r + 2, '#8fb0a8'); D(g, x, y, r - 1, I); }
    else if (m === 'tierra' || m === 'ceniza') { D(g, x, y, r + 1, K[0]); D(g, x, y + 1, r - 1, I); for (let i = 0; i < 4; i++) R(g, x - 5 + (i * 7 + s * 3) % 11, y + 3 + i % 2, 1, 1, K[4]); }
    else { const c = m === 'hueso' ? PAL.bone : K; P(g, c[m === 'hueso' ? 1 : 2], [x - r - 2, y, x - 1, y - r - 2, x + r + 2, y - 1, x + r, y + r + 1, x - 2, y + r + 1]); D(g, x, y, r - 1, I); ray(4, 7 * k, I, s); L(g, x - r - 1, y - 1, x - 1, y - r - 2, 1, c[4] || c[3]); }
  },
  draw(g, inside) { let n = 0; for (const q of this.live) { if (World.at(q[5], q[6]) !== q[7]) continue; this.live[n++] = q; if (inside(q[0], q[1], 12)) this.dent(g, q[0], q[1], q[2], q[3], q[4]); } this.live.length = n; },
  // Una bala que cruza el agua o el metal fundido
  splash(x0, y0, x1, y1) {
    for (const q of Materia.pools) { const Y = q.y / A; if ((y0 - Y) * (y1 - Y) >= 0) continue; const u = (Y - y0) / (y1 - y0), x = x0 + (x1 - x0) * u; if (x * A < q.x0 || x * A > q.x1) continue; this.drops(x, Y, 1); return; }
  },
  drops(x, y, k) { const hot = Materia.hot, C = hot ? [PAL.ember[2], PAL.ember[3]] : [PAL.violet[2], PAL.violet[3], PAL.violet[4]]; Motas.fan(hot ? 1 : 4, 10 * k, x, y - 2, -Math.PI / 2, 0.5, 260 * Math.sqrt(k), 0.9, C, 2.4); Luces.spark(x, y - 4, 90, hot ? PAL.ember[2] : PAL.violet[3], 0.5, 0.2); },
  explosion(x, y, r) {
    const E = PAL.ember, W = PAL.wood; Motas.blow(x, y, r * 2.2, 260); Motas.fan(1, 26, x, y, -Math.PI / 2, 2.6, 420, 0.8, [E[2], E[3]], 2.6); Motas.fan(5, 9, x, y - 4, -Math.PI / 2, 1.4, 70, 1.9, [PAL.earth[1], PAL.earth[2], PAL.night], 7); Motas.fan(6, 14, x, y, -Math.PI / 2, 2, 130, 2.6, [PAL.earth[4], PAL.bone[1]], 1.6);
    Luces.spark(x, y, r * A * 4.6, E[3], 1.3, 0.2, 1); Luces.spark(x, y, r * A * 3, E[1], 1.1, 0.8, 0.7); Compo.shock(x, y, 1); Compo.gust(x, y, r * 2.4); Ambiente.gust(x, y, r * 3, 1); Destrozos.blast(x, y, r); Gfx.pulse(0.55);
    // la onda agujerea las paredes de alrededor
    for (let i = 0; i < 7; i++) { const a = i / 7 * TAU + 0.3, q = World.ray(x, y, Math.cos(a), Math.sin(a), r); if (q.tile !== undefined) this.mark(q.x, q.y, a, this.normal(q.x, q.y, a), Materia.of(q.tile), q.tile, 1.5); }
  },
  // Donde cae un rayo
  quemado(x, y) { if (ART.stains && Scenery.stain) { const g = Scenery.stain[1], X = Math.round(x * A), Y = Math.round(y * A); for (let i = 0; i < 9; i++) L(g, X, Y, X + vrnd(-26, 26), Y + vrnd(0, 9), i < 4 ? 2 : 1, PAL.ink); D(g, X, Y + 1, 5, '#0a0709'); } },
  clear() { this.live = []; },
};

// Tirón de cámara: cada arma empuja a su manera y un muelle la devuelve al sitio
const Tiron = {
  x: 0, y: 0, vx: 0, vy: 0, ARMA: { revolver: 2.6, carabina: 3.2, recortada: 7.5, fusil: 6.2 },
  kick(a, gun, k = 1) { if (!Game.shakeOn) return; const n = (this.ARMA[gun] || 3) * k * this.k; this.vx -= Math.cos(a) * n * 16; this.vy -= Math.sin(a) * n * 16; },
  get k() { return (Gfx.v.sk ?? 100) / 100 * (VFX.calm ? 0.4 : 1); },
  tick(dt) { dt = Math.min(dt, 0.033); this.vx += (-this.x * 420 - this.vx * 30) * dt; this.vy += (-this.y * 420 - this.vy * 30) * dt; this.x = clamp(this.x + this.vx * dt, -9, 9); this.y = clamp(this.y + this.vy * dt, -9, 9); },
  clear() { this.x = this.y = this.vx = this.vy = 0; },
};

// ESTELAS. Copias del propio sprite, en la pose y el sentido que tenía, que se apagan del rojo a la nada. Reserva fija de 40.
const Estelas = {
  pool: Array.from({ length: 40 }, () => ({ life: 0 })), i: 0, last: new WeakMap(), trails: new Map(),
  //       vida, separación en unidades, opacidad
  MODO: [null, [0.16, 13, 0.5], [0.3, 9, 0.62]],
  drop(c, x, y, cols, life, alpha) { const e = this.pool[this.i = (this.i + 1) % this.pool.length]; e.c = c; e.x = x; e.y = y; e.cols = cols; e.life = e.max = life; e.al = alpha; },
  step(who, c, cols, k = 1) { const M = this.MODO[Gfx.v.es ?? 1]; if (!M) return; const q = this.last.get(who); if (q && Math.hypot(q[0] - who.x, q[1] - who.y) < M[1]) return; this.last.set(who, [who.x, who.y]); this.drop(c, who.x * A, who.y * A, cols, M[0] * k, M[2] * Gfx.power); },
  // Cuándo deja estela: impulso, picado, ventaja de velocidad, mañas y quiebros
  player(p, body) {
    if (p.dead) return; const v = Math.hypot(p.vx, p.vy), hot = p.dive || Math.abs(p.vx) > 500; if (p.dashT > 0 || hot || Math.abs(p.vx) > CFG.moves.show || p.trick && v > 190 || p.spin > 0) this.step(p, body, hot ? this.HOT : p.dashT > 0 ? this.RED : this.DIM, p.dashT > 0 || hot ? 1.15 : 0.8);
  },
  RED: [PAL.crimson[4], PAL.crimson[3], PAL.crimson[1]], HOT: [PAL.ember[3], PAL.ember[2], PAL.ember[0]], DIM: [PAL.crimson[2], PAL.crimson[1], PAL.crimson[0]], FOE: [PAL.violet[3], PAL.violet[2], PAL.violet[1]],
  enemy(e, c) { if (Math.abs(e.vx) > 210 && !e.dead && e.stun <= 0) this.step(e, c, this.FOE, 0.8); },
  tick(dt) {
    for (const e of this.pool) if (e.life > 0) e.life -= dt; if (!Gfx.v.es || Game.mode === 'title') { this.trails.clear(); return; } const live = new Set(Game.shots); for (const b of this.trails.keys()) if (!live.has(b)) { const q = this.trails.get(b); q.gone = (q.gone || 0) + dt; if (q.gone > 0.2) this.trails.delete(b); }
    for (const b of Game.shots) { if (b.wave || b.wait !== undefined || b.kind === 'spike' || b.kind === 'pillar' || b.kind === 'caballo' || Math.hypot(b.vx || 0, b.vy || 0) < 60) continue; let q = this.trails.get(b); if (!q) this.trails.set(b, q = { p: [], c: this.tone(b) }); q.p.push(b.x * A, b.y * A); if (q.p.length > (Gfx.v.es > 1 ? 24 : 14)) q.p.splice(0, 2); }
  },
  tone(b) { const E = PAL.ember, V = PAL.violet; return b.kind === 'acid' ? ['#3d4a1e', '#a4c24a'] : b.kind === 'tinta' ? ['#2c2a55', '#6a66d8'] : b.mine || ['holy', 'coin', 'brasa', 'dyn', 'barreno', 'lead', 'thrown', 'sello'].includes(b.kind) ? [E[1], E[3]] : ['navaja', 'pick', 'martillo', 'contrato'].includes(b.kind) ? [PAL.bone[1], PAL.bone[3]] : [V[2], V[3]]; },
  draw() { for (const e of this.pool) { if (!(e.life > 0)) continue; const u = e.life / e.max; Actors.put(e.c, e.x, e.y, { flat: e.cols[u > 0.66 ? 0 : u > 0.33 ? 1 : 2], alpha: e.al * u }); } },
  ribbons(g) { for (const q of this.trails.values()) { const n = q.p.length / 2, k = Math.max(0, 1 - (q.gone || 0) / 0.2); for (let i = 1; i < n; i++) { const u = i / n; if (u > 0.92 && !q.gone) continue; g.globalAlpha = u * 0.75 * k * Gfx.power; L(g, q.p[i * 2 - 2], q.p[i * 2 - 1], q.p[i * 2], q.p[i * 2 + 1], u > 0.6 ? 3 : u > 0.3 ? 2 : 1, q.c[u > 0.6 ? 1 : 0]); } } g.globalAlpha = 1; },
  lights(add) { const p = Game.player; if (p && p.dashT > 0 && !p.dead) add(p.x * A, p.y * A - 26, 130, PAL.crimson[4], 0.5, { sh: 0 }); },
  clear() { for (const e of this.pool) e.life = 0; this.trails.clear(); },
};
