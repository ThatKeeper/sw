// Lenguaje de cómic: destellos, impactos, tinta, líneas de velocidad y onomatopeyas.
// Solo recibe avisos del juego (VFX.algo(...)) y dibuja. Nunca modifica reglas, daño ni tiempos.
// Intensidad por niveles: impacto normal < crítico < ejecución / explosión.
const VFX = {
  list: [], focus: null, wordCd: 0, calm: false,
  clear() { this.list = []; this.focus = null; Light.flashes = []; Scenery.clean(); for (const m of [Luces, Compo, Motas, Impactos, Tiron, Estelas, Destrozos, Ambiente, Clima, Entorno, Impacto, Anomalias]) m.clear(); },
  add(life, draw, o = {}) { if (this.list.length > 90) this.list.shift(); this.list.push({ t: 0, life, draw, ...o }); },
  update(dt) {
    this.wordCd -= dt; for (const f of this.list) f.t += dt; this.list = this.list.filter(f => f.t < f.life);
    if (this.focus && (this.focus.t += dt) > this.focus.life) this.focus = null; Light.update(dt);
  },
  draw(g, back) { for (const f of this.list) if (!!f.back === back) f.draw(g, f.t / f.life, f); },

  // Estallido en tres tintas: contorno negro, color y núcleo. Cambia de dibujo cada fotograma de animación.
  burst(x, y, r, cols, life = 0.12, n = 8, sx = 1) {
    const s = vr() * 99, rot = vrnd(0, 1); x *= A; y *= A;
    this.add(life, (g, k) => { const f = Math.floor(k * 3), q = r * [0.75, 1, 0.8][f]; star(g, PAL.ink, x, y, q * 0.5 + 3, q + 5, n, s + f, rot, sx); if (f < 2) { star(g, cols[0], x, y, q * 0.45, q, n, s + f, rot, sx); star(g, cols[1], x, y, q * 0.25, q * 0.6, n, s + f, rot, sx); } else star(g, cols[0], x, y, q * 0.2, q * 0.6, n, s + f, rot, sx); });
  },
  // Trazos afilados que salen despedidos
  streaks(x, y, a, spread, n, len, col, life = 0.14, ink = true) {
    const ls = []; for (let i = 0; i < n; i++) ls.push([a + vrnd(-spread, spread), vrnd(0.5, 1) * len, vrnd(2, 5)]); x *= A; y *= A;
    this.add(life, (g, k) => { for (const [q, l, w] of ls) { const c = Math.cos(q), s = Math.sin(q), d0 = l * k * 1.1 + 4, d1 = l * (0.45 + k * 0.9) + 6, u = w * (1 - k); for (const [m, cc] of ink ? [[u + 3, PAL.ink], [u, col]] : [[u, col]]) P(g, cc, [x + c * d0 - s * m / 2, y + s * d0 + c * m / 2, x + c * d1, y + s * d1, x + c * d0 + s * m / 2, y + s * d0 - c * m / 2]); } });
  },
  // Gotas de tinta con caída
  ink(x, y, dir, n, col, pow = 1) {
    const ds = []; for (let i = 0; i < n; i++) ds.push([dir * vrnd(20, 230) * pow + vrnd(-50, 50), vrnd(-190, 40) * pow, vrnd(1.5, 5) * Math.min(1.5, pow)]); x *= A; y *= A;
    this.add(0.42, (g, k, f) => { for (const [vx, vy, r] of ds) { const t = f.t, px = x + vx * t, py = y + vy * t + 520 * t * t, q = r * (1 - k * 0.6), sp = Math.hypot(vx, vy + 1040 * t) || 1; L(g, px, py, px - vx / sp * q * 2.2, py - (vy + 1040 * t) / sp * q * 2.2, Math.max(1, q), col); D(g, px, py, q, col); } });
  },
  puff(x, y, n, dir = 0, cols = [PAL.sand[2], PAL.earth[4]]) {
    const ds = []; for (let i = 0; i < n; i++) ds.push([dir * vrnd(20, 90) + vrnd(-34, 34), vrnd(-34, -4), vrnd(3, 7), vpick(cols)]); x *= A; y *= A;
    this.add(0.36, (g, k, f) => { for (const [vx, vy, r, c] of ds) { const q = r * (k < 0.25 ? 0.6 + k * 1.6 : 1.15 - k), px = x + vx * f.t * 2, py = y + vy * f.t * 2; if (q > 1) { D(g, px, py, q + 1, PAL.earth[1]); D(g, px, py - 1, q, c); } } });
  },
  tilts: [-0.18, -0.12, -0.07],
  vocabulary: [['¡CRAC!', false], ['¡TOC!', false], ['¡BANG!', false], ['¡BUUM!', true], ['¡CLANG!', true], ['¡BROOM!', true], ['¡KRAKOOM!', true], ['¡TOLÓN!', true]],
  lettering(txt, big, tilt) { return Words.get(txt, big ? 38 : 28, PAL.ember[4], { th: 3, tilt, low: PAL.ember[2] }); },
  word(txt, x, y, big = false) { // una sola cada cierto tiempo: énfasis, no ruido
    if (!ART.words || this.wordCd > 0) return; this.wordCd = big ? 0.35 : 0.7; const c = this.lettering(txt, big, vpick(this.tilts)), dx = vrnd(-10, 10);
    this.add(big ? 0.48 : 0.4, (g, k) => { const s = k < 0.1 ? 1.25 : 1, w = c.width * s, h = c.height * s; if (k > 0.8 && Math.floor(k * 40) % 2) return; g.drawImage(c, Math.round(x * A - w / 2 + dx), Math.round(y * A - h - 20 - Math.min(1, k * 5) * 12), w, h); });
  },
  concentrate(x, y, life, col = PAL.ink) { if (ART.focusLines && !this.calm) this.focus = { x: x * A, y: y * A, t: 0, life, col, seed: vr() * 99 }; },
  // Cuñas desde el borde; el centro queda siempre despejado. Cambian 24 veces por segundo: se pintan en memoria, de una vez y solo lo que
  // cae en pantalla, y entre cambio y cambio se mueve el dibujo hecho. A rectángulos sueltos eran más de diez mil por fotograma
  drawFocus(g, cam, w, h) {
    const f = this.focus; if (!f) return; const M = 48, W = w + M * 2, H = h + M * 2, X = Math.round(f.x - cam.x), Y = Math.round(f.y - cam.y), n = Math.floor(f.t * 24); if (X < -60 || Y < -60 || X > w + 60 || Y > h + 60) return;
    let c = this.cone; if (!c || c.W !== W || c.H !== H) { const [cv, q] = mkCanvas(W, H), im = q.createImageData(W, H); c = this.cone = { W, H, cv, q, im, px: new Uint32Array(im.data.buffer) }; }
    if (c.f !== f || c.n !== n || Math.abs(X - c.X) > M || Math.abs(Y - c.Y) > M) { c.f = f; c.n = n; c.X = X; c.Y = Y; this.cones(c, f, X + M, Y + M, w, h, n); } g.drawImage(c.cv, X - c.X - M, Y - c.Y - M);
  },
  cones(c, f, x, y, w, h, n) {
    const { W, H, px } = c, m = Math.hypot(w, h) + 100, s = seeded(f.seed * 100 + n), [r, gg, b] = rgb(f.col), ink = (255 << 24 | b << 16 | gg << 8 | r) >>> 0; px.fill(0);
    for (let i = 0; i < 44; i++) { const a = i / 44 * TAU + s() * 0.12, d = h * (0.4 + s() * 0.22), q = 0.008 + s() * 0.02; const p = [x + Math.cos(a) * d, y + Math.sin(a) * d, x + Math.cos(a - q) * m, y + Math.sin(a - q) * m, x + Math.cos(a + q) * m, y + Math.sin(a + q) * m];
      for (let j = Math.max(0, Math.round(Math.min(p[1], p[3], p[5]))), e = Math.min(H, Math.max(p[1], p[3], p[5])); j < e; j++) { const v = j + 0.5; let lo = 1e9, hi = -1e9; for (let k = 0; k < 6; k += 2) { const l = (k + 2) % 6, y0 = p[k + 1], y1 = p[l + 1]; if (y0 <= v !== y1 <= v) { const t = p[k] + (v - y0) / (y1 - y0) * (p[l] - p[k]); if (t < lo) lo = t; if (t > hi) hi = t; } } if (hi < lo) continue; const A0 = Math.round(lo), B0 = Math.max(A0 + 1, Math.round(hi)); if (B0 > 0 && A0 < W) px.fill(ink, j * W + Math.max(0, A0), j * W + Math.min(W, B0)); } }
    c.q.putImageData(c.im, 0, 0);
  },

  // --- Avisos del juego ---
  shot(p, a, end, fine) {
    const W = WEAPON[p.gun.kind] || WEAPON.revolver, lk = p.gun.kind === 'revolver' ? 0 : W.reach - 33, big = W.shake > 4.5 ? 1.5 : 1, q = 25 + lk + (fine ? 3 : 0), x = (p.sx + Math.cos(a) * q) * A, y = (p.sy + Math.sin(a) * q - 1) * A, s = vr() * 99, r = (fine ? 30 : 21) * big;
    this.add(0.075, (g, k) => { const f = Math.floor(k * 2), cone = (l, w) => spin([0, -w, l, 0, 0, w, -6, 0], a, x, y); if (!f) { star(g, PAL.ink, x, y, r * 0.5 + 3, r + 4, 9, s); P(g, PAL.ink, cone(r * 2.5 + 7, r * 0.42 + 3)); star(g, PAL.ember[2], x, y, r * 0.45, r, 9, s); P(g, PAL.ember[3], cone(r * 2.5, r * 0.42)); star(g, PAL.ember[4], x, y, r * 0.25, r * 0.6, 7, s); P(g, PAL.ember[4], cone(r * 1.7, r * 0.2)); } else { star(g, PAL.ink, x, y, r * 0.35, r * 0.75, 7, s + 1); star(g, PAL.ember[3], x, y, r * 0.22, r * 0.55, 7, s + 1); } });
    this.puff(p.sx + Math.cos(a) * (28 + lk), p.sy + Math.sin(a) * (28 + lk), big > 1 ? 6 : 2, Math.cos(a) * 0.5, [PAL.bone[1], PAL.bone[0]]); Light.flash(p.sx + Math.cos(a) * 26, p.sy + Math.sin(a) * 26, fine ? 224 : 176);
    if (fine) this.streaks(p.sx + Math.cos(a) * 26, p.sy + Math.sin(a) * 26, a, 0.5, 5, 60, PAL.ember[3]);
    Tiron.kick(a, p.gun.kind, fine ? 1.3 : 1); if (end.tile !== undefined) { this.burst(end.x, end.y, 9, [PAL.sand[4], PAL.bone[4]], 0.07, 6); Impactos.hit(end.x, end.y, a, end.tile, big); } Luces.spark(p.sx + Math.cos(a) * 14, p.sy + Math.sin(a) * 14, fine || big > 1 ? 460 : 360, PAL.ember[3], 0.42, 0.09, 0.4, Luces.cono(a, big > 1 ? 0.62 : 0.4));
  },
  hurt(e, n, o, clean, head) {
    const x = o.x ?? e.x, y = o.y ?? e.y - e.h / 2, d = o.dir || 1; e.sq = 0.1; Impacto.da(e, n, o, clean, head);
    if (!clean) { this.burst(x, y, 15, [PAL.bone[4], '#ffffff'], 0.1, 6); this.streaks(x, y, d > 0 ? Math.PI : 0, 1, 6, 46, PAL.ember[3], 0.16); return; }
    if (e.kind === 'dummy') { this.burst(x, y, 13, [PAL.sand[4], PAL.bone[4]], 0.1, 7); return; }
    if (head) { this.burst(x, y, 27, [PAL.crimson[4], PAL.ember[4]], 0.15, 10); this.streaks(x, y, d > 0 ? 0 : Math.PI, 0.7, 7, 70, PAL.crimson[4], 0.18); this.ink(x, y, d, 9, PAL.ink, 1.2); }
    else { this.burst(x, y, o.melee ? 24 : e.exposed ? 21 : 15, e.exposed ? [PAL.ember[2], PAL.ember[4]] : [PAL.crimson[3], PAL.bone[4]], 0.11, 8); this.ink(x, y, d, o.melee ? 8 : 5, vr() < 0.6 ? PAL.ink : PAL.crimson[1], 0.9); }
    if (o.melee) this.streaks(x, y, d > 0 ? 0 : Math.PI, 0.5, 5, 54, PAL.bone[4]); Scenery.splat(x * A + d * 14, y * A + 4, head ? 15 : 8, vr() < 0.5 ? PAL.ink : PAL.crimson[0]);
  },
  kill(e, o) {
    const x = e.x, y = e.y - e.h / 2, d = o.dir || 1, big = !!KINDS[e.kind].heavy, exec = e.lastHead || o.melee || o.fine || big; if (e.kind === 'dummy') { this.burst(x, y, 24, [PAL.sand[4], PAL.bone[4]], 0.14, 9); this.puff(x, y, 7); return; }
    // El cuerpo se parte: primero silueta, luego dos mitades que se vuelven tinta
    const F = Foes.frame(e, Game.time), spr = Sprites.get(F[0], e.dir, F[1], F[2]), cut = e.lastHead && !KINDS[e.kind].big ? -e.h * A + 16 : -e.h * A * 0.5, X = x * A, Y = e.y * A, up = vrnd(120, 210), inkS = Sprites.flat(spr, PAL.ink), hot = Sprites.flat(spr, exec ? PAL.crimson[4] : PAL.bone[4]);
    this.add(exec ? 0.6 : 0.42, (g, k, f) => {
      const OX = spr.ox, OY = spr.oy, w = spr.width; if (f.t < (exec ? 0.09 : 0.05)) { g.drawImage(inkS, X - OX + 2, Y - OY + 2); g.drawImage(hot, X - OX, Y - OY); return; }
      const t = f.t - 0.05, img = k < 0.45 ? spr : inkS, c = OY + cut, lose = Math.floor(k * 5) * 3; // la mitad inferior se hunde, la superior vuela
      const ox = X - OX + d * 150 * t, oy = Y - OY - up * t + 620 * t * t; if (k < 0.8 || Math.floor(k * 30) % 2) { g.drawImage(img, 0, 0, w, c, ox, oy, w, c); g.drawImage(img, 0, c, w, OY - c - lose + 2, X - OX - d * 20 * t, Y + cut + lose, w, OY - c - lose + 2); }
    });
    Impacto.mata(e, o, exec, spr); this.ink(x, y, d, big ? 34 : exec ? 20 : 11, PAL.ink, big ? 1.8 : exec ? 1.45 : 1); this.ink(x, y, d, big ? 16 : 7, PAL.crimson[2], 1.2); this.burst(x, y, big ? 62 : exec ? 40 : 25, exec ? [PAL.crimson[3], PAL.ember[3]] : [PAL.crimson[2], PAL.bone[3]], 0.16, 12); Scenery.splat(x * A, e.y * A - 5, big ? 40 : 22, PAL.ink); Scenery.splat((x + d * 14) * A, y * A, big ? 34 : 17, PAL.crimson[0]);
    if (exec) { this.streaks(x, y, d > 0 ? 0 : Math.PI, 0.9, 11, 120, PAL.ember[3], 0.22); this.concentrate(x, y, big ? 0.3 : 0.15); Gfx.pulse(big ? 1 : 0.35); this.word(big ? '¡KRAKOOM!' : e.lastHead ? '¡CRAC!' : o.melee ? '¡TOC!' : '¡BANG!', x, e.y - e.h, big); Light.flash(x, y, big ? 256 : 160, 0.14); }
  },
  explosion(x, y, r) {
    const s = vr() * 99, X = x * A, Y = y * A, q = r * A; Light.flash(x, y, 256, 0.32); Impactos.explosion(x, y, r); Entorno.temblor(x, y, r, 1); Impacto.marco('claro', x, y); Impacto.golpe(0.9);
    this.add(0.38, (g, k) => { const f = Math.floor(k * 6); if (f < 1) { star(g, PAL.ink, X, Y, q * 0.6, q * 1.05, 14, s); star(g, '#ffffff', X, Y, q * 0.5, q * 0.92, 14, s); } else if (f < 3) { star(g, PAL.ink, X, Y, q * 0.62, q * 1.15, 15, s + f); star(g, PAL.ember[1], X, Y, q * 0.55, q * 1.02, 15, s + f); star(g, PAL.ember[2], X, Y, q * 0.42, q * 0.78, 12, s + f); star(g, PAL.ember[4], X, Y, q * 0.2, q * 0.45, 9, s + f); } else for (let i = 0; i < 11; i++) { const a = i * 2.4 + s, d = q * (0.25 + (i % 4) * 0.17 + k * 0.25), w = q * 0.24 * (1.25 - k), px = X + Math.cos(a) * d, py = Y + Math.sin(a) * d - k * 26; if (w > 2) { D(g, px, py, w + 2, PAL.ink); D(g, px + 2, py - 2, w - 2, f < 4 && i % 3 === 0 ? PAL.ember[1] : PAL.earth[2]); O(g, px + 2, py - 2, w - 4, PAL.earth[4], 4.2, 5.8); } } });
    this.streaks(x, y, 0, Math.PI, 16, 170, PAL.ember[3], 0.24); this.ink(x, y, 0, 18, PAL.ink, 1.9); this.puff(x, y + 6, 9, 0); this.word('¡BUUM!', x, y - 24, true); this.concentrate(x, y, 0.16); Scenery.splat(X, Y + 12, 46, PAL.ink);
  },
  parry(p, b) { Impacto.marco('hueso', b.x, b.y, { force: Impacto.reposo < 0.6 }); Ambiente.gust(b.x, b.y, 70, 0.5); this.burst(b.x, b.y, 40, [PAL.ember[3], '#ffffff'], 0.17, 10); this.streaks(b.x, b.y, p.aim, 0.35, 8, 130, PAL.ember[3], 0.2); this.concentrate(b.x, b.y, 0.14); this.word('¡CLANG!', b.x, b.y - 14, true); Light.flash(b.x, b.y, 208, 0.14); Motas.fan(1, 14, b.x, b.y, p.aim, 0.6, 420, 0.45, [PAL.ember[3], PAL.ember[4]], 2.2); Compo.shock(b.x, b.y, 0.6); Gfx.pulse(0.5); },
  playerHurt(p, dir) { this.burst(p.x, p.y - 14, 28, [PAL.crimson[4], PAL.bone[4]], 0.14, 9); this.ink(p.x, p.y - 14, dir, 9, PAL.crimson[2], 1.1); this.streaks(p.x, p.y - 14, dir > 0 ? 0 : Math.PI, 0.6, 6, 60, PAL.crimson[4]); Gfx.pulse(0.6); Luces.spark(p.x, p.y - 14, 170, PAL.crimson[4], 1, 0.2); },
  dash(p) { const a = Math.atan2(p.vy, p.vx) + Math.PI; this.streaks(p.x, p.y - 13, a, 0.28, 8, 110, PAL.bone[3], 0.2, false); this.puff(p.x, p.y, 5, -Math.sign(p.vx)); Ambiente.gust(p.x, p.y, 60, 0.4); Motas.blow(p.x, p.y - 10, 40, 90); },
  jump(p, air) { if (air) { const x = p.x * A, y = p.y * A; this.add(0.2, (g, k) => { const r = 9 + k * 22; for (let i = 0; i < 12; i++) { const a = i / 12 * TAU; L(g, x + Math.cos(a) * r, y + Math.sin(a) * r * 0.3, x + Math.cos(a) * (r + 7), y + Math.sin(a) * (r + 7) * 0.3, 2, PAL.bone[3]); } }); } else this.puff(p.x, p.y, 3); },
  land(p, v = 260) { this.puff(p.x - 5, p.y, 3, -1); this.puff(p.x + 5, p.y, 3, 1); Entorno.aterriza(p.x, p.y, v); },
  slam(e) { this.burst(e.x + e.dir * 18, e.y - 3, 46, [PAL.sand[4], PAL.bone[4]], 0.16, 12, 1.5); this.puff(e.x + e.dir * 16, e.y, 10); this.streaks(e.x + e.dir * 18, e.y - 2, -Math.PI / 2, 1.2, 9, 90, PAL.sand[3], 0.2); this.word('¡BROOM!', e.x + e.dir * 18, e.y - 52, true); Scenery.splat((e.x + e.dir * 18) * A, e.y * A + 6, 24, PAL.ink); Light.flash(e.x + e.dir * 18, e.y, 176, 0.12); this.tremor(e.x + e.dir * 18, e.y, 44, 0.8); },
  // Lo que un pisotón le hace al lugar: tierra que salta, matojos que se doblan y cacharros que se rompen
  tremor(x, y, r, k) { Entorno.temblor(x, y, r, k); const K = Decor.biome ? Decor.biome.rock : PAL.earth; Destrozos.blast(x, y - 6, r * 0.8); Ambiente.gust(x, y, r * 2, 0.6 + k * 0.4); Compo.gust(x, y, r * 1.6); Compo.shock(x, y - 4, 0.35 + k * 0.4); Motas.fan(0, 10, x, y - 3, -Math.PI / 2, 1.1, 240, 0.9, [K[2], K[3], K[4]], 2.6); },
  // Plomada: el suelo se abre en abanico bajo las botas
  quake(x, y, r, k) {
    const X = x * A, Y = y * A, q = r * A, s = vr() * 99; Light.flash(x, y - 6, 176 + k * 60, 0.16); this.tremor(x, y, r, k); this.burst(x, y - 3, 26 + k * 20, [PAL.ember[2], PAL.ember[4]], 0.15, 12, 1.6);
    this.add(0.3, (g, u) => { const w = q * (0.45 + u * 0.75), h = 10 * (1 - u) + 2; for (const [m, c] of [[4, PAL.ink], [0, u < 0.4 ? PAL.ember[3] : PAL.sand[3]]]) for (const d of [-1, 1]) for (let i = 0; i < 4; i++) { const a = X + d * w * (0.35 + i * 0.22), t = h * (2.6 - i * 0.5) * (1 + 0.3 * Math.sin(s + i * 5)) + m; P(g, c, [a - 7 - m, Y + 2, a + d * 10, Y - t, a + 7 + m, Y + 2]); } });
    for (const d of [-1, 1]) this.puff(x + d * r * 0.4, y, 4 + Math.round(k * 4), d * 1.6); this.streaks(x, y - 2, -Math.PI / 2, 1.1, 8, 60 + k * 70, PAL.ember[3], 0.22); Scenery.splat(X, Y + 6, 20 + k * 18, PAL.ink); if (k > 0.45) { this.word('¡BROOM!', x, y - 40, true); this.concentrate(x, y - 8, 0.12); Impacto.marco('negro', x, y - 8); Impacto.golpe(0.8); }
  },
  bell(b, strong) { const x = b.x * A, y = b.y * A; this.add(strong ? 0.6 : 0.4, (g, k) => { for (let i = 0; i < 3; i++) { const r = (strong ? 520 : 90) * k - i * 26; if (r > 20) O(g, x, y, r, i ? PAL.violet[3] : PAL.bone[4], 0, TAU, strong ? 3 - i : 2); } }, { back: true }); this.word('¡TOLÓN!', b.x, b.y - 26, strong); },
  // --- Campaña ---
  muzzle(e, a, h, k = 1) { const x = e.x + Math.cos(a) * 20, y = e.y - h + Math.sin(a) * 20; this.burst(x, y, 16 * k, [PAL.ember[2], PAL.ember[4]], 0.08, 7); this.puff(x, y, 2, Math.cos(a) * 0.5, [PAL.bone[1], PAL.bone[0]]); Light.flash(x, y, 128); },
  alert(e) { const X = () => e.x * A, Y = () => (e.y - e.h) * A - 22; this.add(0.55, (g, k) => { if (e.dead) return; const x = X(), y = Y() - Math.min(1, k * 6) * 10; P(g, PAL.ink, [x - 6, y - 15, x + 7, y - 15, x + 4, y + 2, x - 3, y + 2]); P(g, PAL.ember[3], [x - 3, y - 13, x + 4, y - 13, x + 2, y, x - 1, y]); R(g, x - 4, y + 3, 9, 8, PAL.ink); R(g, x - 2, y + 4, 5, 5, PAL.ember[3]); }); },
  vanish(e) { const x = e.x, y = e.y - e.h / 2; Anomalias.evento('hueco', x, y, 1.1, 0.7); this.burst(x, y, 30, [PAL.violet[2], PAL.violet[4]], 0.16, 9); this.ink(x, y, 0, 10, PAL.violet[1], 0.9); this.puff(x, e.y, 5, 0, [PAL.violet[2], PAL.violet[1]]); },
  ringOut(x, y, r, col) { const X = x * A, Y = y * A; this.add(0.45, (g, k) => { const q = r * A * (1 - (1 - k) ** 2); for (const [d, c, w] of [[0, PAL.ink, 6], [0, col, 3], [-9, col, 1]]) if (q + d > 4) O(g, X, Y, q + d, c, 0, TAU, Math.max(1, Math.round(w * (1 - k * 0.7)))); }, { back: true }); },
  ghost(e) { const F = Foes.frame(e, Game.time), c = Sprites.flat(Sprites.get(F[0], e.dir, F[1], F[2]), PAL.violet[2]), x = Math.round(e.x * A) - c.ox, y = Math.round(e.y * A) - c.oy; this.add(0.28, (g, k) => { g.globalAlpha = 0.6 * (1 - k); g.drawImage(c, x, y); g.globalAlpha = 1; }, { back: true }); },
  slamAt(x, y) { this.slam({ x, y, dir: 0 }); },
  gun(p, ev, d) { // cada paso de la recarga tiene su propio trazo junto al arma
    const h = p.hand; if (!h) return; const x = h.x, y = h.y;
    if (ev === 'latch') this.streaks(x, y, -Math.PI / 2, 0.6, 3, 16, PAL.bone[4], 0.1, false);
    else if (ev === 'open') { const X = x * A, Y = y * A, f = p.face; this.add(0.13, (g, k) => O(g, X, Y, 20 + k * 4, PAL.bone[4], f > 0 ? 0.2 + k : 1.6, f > 0 ? 1.7 : 2.9 - k, 2)); }
    else if (ev === 'eject' && d) this.streaks(x, y, Math.PI / 2, 0.8, 4 + d, 34, PAL.ember[3], 0.14);
    else if (ev === 'lever') { const X = x * A, Y = y * A; if (d.good) this.burst(x, y, 11, [PAL.ember[3], '#ffffff'], 0.1, 7); else this.add(0.1, (g, k) => O(g, X, Y + 6, 9 + k * 5, PAL.bone[3], 0.3, 2.8, 2)); }
    else if (ev === 'bolt') this.streaks(x, y, p.face > 0 ? Math.PI : 0, 0.3, 3, 26, PAL.bone[4], 0.1, false);
    else if (ev === 'clip') this.burst(x, y, 18, [PAL.sand[4], PAL.ember[4]], 0.12, 8);
    else if (ev === 'jam') this.streaks(x, y, Math.PI / 2, 0.9, 4, 20, PAL.crimson[4], 0.16);
    else if (ev === 'insert') this.burst(x, y, d.fine ? 17 : 8, d.fine ? [PAL.ember[3], '#ffffff'] : [PAL.sand[4], PAL.bone[4]], d.fine ? 0.14 : 0.08, d.fine ? 8 : 5);
    else if (ev === 'closed' || ev === 'slam') this.streaks(x, y, p.face > 0 ? 0 : Math.PI, 1.2, 5, 28, PAL.bone[4], 0.1);
    else if (ev === 'fumble') this.streaks(x, y, Math.PI / 2, 0.7, 3, 20, PAL.crimson[4], 0.16);
    else if (ev === 'dry') this.puff(x + p.face * 12, y, 1, 0, [PAL.bone[1]]);
  },
};
