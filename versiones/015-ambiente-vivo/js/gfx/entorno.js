// EL SITIO RESPONDE. Lo que cuelga se balancea, lo que está cerca de un golpe tiembla, y cada suelo suelta lo suyo al pisarlo.
// Todo es de atrezo: ni frena, ni tapa, ni cambia el mapa. Los cacharros sueltos siguen en Destrozos; el aire, en Clima y Ambiente.
const Entorno = {
  ritmo: q => Math.sqrt(420 / (q.len / A + 8)) * 0.13, // el mismo golpe abre el mismo ángulo a una cadena larga que a una corta
  src: null, faroles: [], telas: [], sogas: [], golpes: new Map(), cae: [], t: 0,
  get on() { return !!Gfx.now && Gfx.now.ia > 0; }, get todo() { return Gfx.now && Gfx.now.ia > 1; },
  // ---- Montaje: lo que el decorado ha dejado colgado ----
  build() {
    this.src = Scenery.canvas; this.golpes.clear(); this.faroles = []; for (const l of Scenery.lamps) { l.dx = l.dy = 0; if (l.top !== undefined) this.faroles.push({ l, x: l.x * A, y0: l.top, len: Math.max(14, l.y * A - 12 - l.top), a: 0, va: 0, s: l.i * 1.7 }); }
    this.telas = (Decor.hangs || []).filter(q => q.k === 'bandera').map(q => ({ ...q, b: 0, v: 0, s: q.x * 0.013 })); this.sogas = (Decor.hangs || []).filter(q => q.k === 'soga').map(q => ({ ...q, a: 0, va: 0, s: q.x * 0.03 }));
  },
  cerca: (x, y, m = 80) => x > Game.cam.x - m && x < Game.cam.x + View.w + m && y > Game.cam.y - m && y < Game.cam.y + View.h + m,
  tick(dt) {
    if (this.src !== Scenery.canvas) this.build(); this.t += dt; for (const [k, v] of this.golpes) v.t - dt > 0 ? v.t -= dt : this.golpes.delete(k); const on = this.on, W = Ambiente.wind, t = this.t, p = Game.player;
    const pend = (q, x, y, len, peso) => { // péndulo: gravedad, roce, viento a rachas y ondas de choque
      const raro = Anomalias.tuerce(x * A, y * A); q.va += (-Math.sin(q.a - raro) * 420 / (len / A + 8) - q.va * 0.75 + W * (0.45 + 0.55 * Math.sin(t * 1.3 + q.s)) * 0.55 / peso + Ambiente.push(x, y) * 4 / peso) * dt; q.a = clamp(q.a + q.va * dt, -1.1, 1.1);
    };
    for (const q of this.faroles) { const x = q.x / A; if (!this.cerca(x, q.l.y)) continue; if (!on) { q.a = q.va = q.l.dx = q.l.dy = 0; continue; } pend(q, x, q.l.y, q.len, 1.6); const n = q.len + 12; q.l.dx = Math.round(Math.sin(q.a) * n) / A; q.l.dy = Math.round(q.y0 + Math.cos(q.a) * n - q.l.y * A) / A; if (p && Math.abs(p.vx) > 300 && Math.abs(p.x - x) < 9 && p.y - 34 < q.l.y && p.y > q.l.y - 6) q.va += Math.sign(p.vx) * dt * 14; }
    for (const q of this.sogas) { const x = q.x / A, y = q.y / A; if (!this.cerca(x, y)) continue; if (!on) { q.a = q.va = 0; continue; } pend(q, x, y + q.len / A, q.len, 0.3); if (p && Math.abs(p.x - x) < 8 && p.y > y && p.y - 28 < y + q.len / A + 8) q.va += clamp(p.vx / 40, -5, 5) * dt; }
    for (const q of this.telas) { const x = q.x / A, y = q.y / A; if (!this.cerca(x, y)) continue; const f = Ambiente.push(x, y) * 10 + (p && Math.abs(p.x - x - 8) < 14 && Math.abs(p.y - y - 30) < 30 ? p.vx / 40 : 0); q.v += (f * 7 - q.b * 40 - q.v * 4) * dt; q.b = clamp(q.b + q.v * dt, -2, 2); }
    if (this.cae.length) { for (const c of this.cae) c.t -= dt; for (const c of this.cae) if (c.t <= 0) Motas.fan(c.p ? 0 : 2, c.p ? 2 : 3, c.x, c.y, Math.PI / 2, 0.5, c.p ? 60 : 34, 1.2, c.c, c.p ? 1.8 : 3.2); this.cae = this.cae.filter(c => c.t > 0); }
    const A1 = this.andar; if (on && p && !p.dead && Game.mode === 'play' && p.ground && Math.abs(p.vx) > 40) { A1.d += Math.abs(p.vx) * dt; if (p.slide > 0) { if (A1.d > 7) { A1.d = 0; this.roza(p.x - Math.sign(p.vx) * 6, p.y, -Math.sign(p.vx), Math.min(1.6, Math.abs(p.vx) / 260)); } } else if (A1.d > (Math.abs(p.vx) > 150 ? 27 : 40)) { A1.d = 0; this.pisa(p.x - Math.sign(p.vx) * 3, p.y, -Math.sign(p.vx), Math.min(1, Math.abs(p.vx) / 230)); } }
  },
  andar: { d: 0 },
  // ---- Suelos ----
  polvo() { const B = Decor.biome; return B ? [B.rock[3], B.rock[4], B.crust[1]] : [PAL.sand[2], PAL.sand[3], PAL.earth[4]]; },
  bajo(x, y) { const c = Math.floor(x / T), r = Math.floor((y + 3) / T), t = World.at(c, r); if (t === OOZE || World.at(c, r - 1) === OOZE) return ['agua']; const tile = t === AIR ? World.at(c + (x % T > 8 ? 1 : -1), r) : t; return [Materia.of(tile), Clima.fuera && Clima.mojado > 0.35 && Clima.suelo(x) === r]; },
  gotas(x, y, n, d) { const hot = Materia.hot; Motas.fan(hot ? 1 : 4, n, x, y - 1, -Math.PI / 2 + d * 0.5, 0.7, 90 + n * 6, 0.45, hot ? [PAL.ember[2], PAL.ember[3]] : ['#6d7a94', '#8d99b4', '#aab4c8'], 1.6); },
  // Un paso: d hacia dónde salta la tierra, k con qué fuerza
  pisa(x, y, d, k) {
    if (Game.mode !== 'play') return; const [m, wet] = this.bajo(x, y), K = this.polvo(), M = Motas, a = -Math.PI / 2 + d * 0.9; if (m === 'agua' || wet) return this.gotas(x, y, 3 + k * 4, d);
    switch (m) { case 'tierra': M.fan(2, 1 + k * 2, x, y - 1, a, 0.5, 34 * k + 8, 0.6, K, 2.6); if (k > 0.6) M.fan(4, 2, x, y - 1, a, 0.5, 90, 0.5, K, 1.2); break; case 'ceniza': M.fan(6, 2 + k * 4, x, y - 1, a, 0.9, 46, 1.6, [K[1], '#cfd0be'], 1.5); M.fan(2, 1 + k, x, y - 1, a, 0.5, 26, 0.7, K, 2.6); break; case 'madera': if (k > 0.5) M.fan(2, 1, x, y - 1, a, 0.4, 20, 0.4, [PAL.wood[3], PAL.wood[4]], 1.8); break; case 'metal': if (k > 0.8 && vr() < 0.25) M.fan(1, 1, x, y - 1, a, 0.4, 120, 0.2, [PAL.ember[3]], 1.2); break; default: if (k > 0.5) M.fan(2, 1, x, y - 1, a, 0.4, 24, 0.5, K, 2); }
  },
  // Arrastre: derrape, frenazo, cuerpo que patina
  roza(x, y, d, k) {
    const [m, wet] = this.bajo(x, y), K = this.polvo(), M = Motas, a = -Math.PI / 2 + d * 1.05; if (m === 'agua' || wet) { this.gotas(x, y, 5 + k * 4, d); return; }
    if (m === 'metal') { M.fan(1, 3 * k + 1, x, y - 1, a, 0.35, 230, 0.3, [PAL.ember[3], PAL.ember[4]], 1.7); Luces.spark(x, y - 3, 60, PAL.ember[3], 0.35, 0.08); } else if (m === 'madera') { M.fan(0, 1 + k, x, y - 1, a, 0.4, 120, 0.5, [PAL.wood[4], PAL.wood[5]], 1.6); M.fan(2, 1, x, y - 1, a, 0.4, 40, 0.5, [PAL.wood[3]], 2.4); } else if (m === 'ceniza') { M.fan(6, 5 * k, x, y - 1, a, 0.6, 90, 1.7, [K[1], '#cfd0be'], 1.6); M.fan(2, 2, x, y - 1, a, 0.4, 60, 0.8, K, 3.6); } else if (m === 'loza') M.fan(3, 1, x, y - 1, a, 0.5, 90, 0.4, ['#8fb0a8'], 1); else { M.fan(2, 2 + k, x, y - 1, a, 0.4, 62, 0.75, K, 3.4); M.fan(4, 2, x, y - 1, a, 0.4, 130, 0.5, K, 1.3); }
  },
  // Caída: v es la velocidad con que se llega al suelo
  aterriza(x, y, v) { if (!this.on) return; const k = clamp((v - 160) / 420, 0.15, 1.3), [m, wet] = this.bajo(x, y); for (const d of [-1, 1]) for (let i = 0; i < (m === 'agua' || wet ? 1 : 1 + k * 2); i++) this.pisa(x + d * (4 + i * 3), y, d * 1.3, Math.min(1, 0.6 + k)); Ambiente.gust(x, y, 30 + k * 34, 0.25 + k * 0.3); if (k > 0.75) this.temblor(x, y, 44, k * 0.35); if (m === 'metal') Sfx.play('casing'); },
  // ---- Golpes ----
  // Onda en el lugar: balancea, hace temblar, y del techo cae lo que estaba a punto de caer
  temblor(x, y, r, k) {
    if (!this.on) return; const R = r * 3, emp = (q, qx, qy, f) => { const d = Math.hypot(qx - x, qy - y); if (d < R) q.va += Math.sign(qx - x || 1) * (1 - d / R) * k * f * this.ritmo(q); }; for (const q of this.faroles) emp(q, q.x / A, q.l.y, 5); for (const q of this.sogas) emp(q, q.x / A, q.y / A + q.len / A, 6); Destrozos.sacude(x, y, R, k);
    for (const g of World.gates || []) { const d = Math.hypot((g.c0 + g.c1 + 1) * 8 - x, (g.r0 + g.r1 + 1) * 8 - y); if (d < R) this.vibra(g, k * (1 - d / R) + 0.2); } for (const o of World.objs) if (o.k === 'door' && Math.hypot(o.x - x, o.y - 14 - y) < R) this.vibra(o, k);
    if (!this.todo) return; const C = this.polvo(); for (let i = 0, n = 0; i < 26 && n < 9 * k; i++) { const c = Math.floor((x + vrnd(-R, R)) / T); let f = Math.floor(y / T); while (f > 0 && !SOLID[World.at(c, f)]) f--; if (f <= 0 || y / T - f > 14) continue; n++; this.cae.push({ x: c * T + vr() * T, y: (f + 1) * T + 2, t: 0.03 + (y / T - f) * 0.012 + vr() * 0.25, p: vr() < 0.35, c: C }); } if (this.cae.length > 40) this.cae.splice(0, this.cae.length - 40);
  },
  vibra(o, k = 1) { const q = this.golpes.get(o); if (q) { q.t = Math.max(q.t, 0.3); q.k = Math.min(1.4, q.k + k * 0.5); } else this.golpes.set(o, { t: 0.36, k: Math.min(1.4, k) }); },
  // Cuánto se mueve ahora mismo una puerta o verja, en píxeles
  temblon(o) { const q = this.golpes.get(o); return q ? Math.round(Math.sin(q.t * 95) * 3 * q.k * q.t / 0.36) : 0; },
  // Una bala que pega en una verja o cruza por delante de una puerta, un farol o unas matas
  choca(x, y, tile) { if (this.on && tile === GATE) for (const g of World.gates || []) if (x > g.c0 * T - 4 && x < (g.c1 + 1) * T + 4 && y > g.r0 * T - 4 && y < (g.r1 + 1) * T + 4) this.vibra(g, 0.6); },
  ray(x0, y0, x1, y1, k) {
    if (!this.on) return; const dx = x1 - x0, dy = y1 - y0, n = Math.hypot(dx, dy) || 1, ux = dx / n, uy = dy / n, da = (x, y, r) => { const u = (x - x0) * ux + (y - y0) * uy; return u > 0 && u < n && Math.abs((x - x0) * uy - (y - y0) * ux) < r; };
    for (const q of this.faroles) { const x = q.l.x + q.l.dx, y = q.l.y + q.l.dy; if (da(x, y, 5)) { q.va += ux * 4 * Math.min(2, k) * this.ritmo(q); Motas.fan(1, 6, x, y, Math.atan2(-uy, -ux), 0.7, 220, 0.3, [PAL.ember[3], PAL.ember[4]], 1.8); Sfx.play('clang'); } else if (da(q.x / A, (q.y0 + q.len / 2) / A, 3)) q.va += ux * 1.6 * this.ritmo(q); }
    for (const q of this.sogas) if (da(q.x / A, (q.y + q.len * 0.7) / A, 7)) q.va += ux * 4 * Math.min(2, k) * this.ritmo(q); for (const q of this.telas) if (da(q.x / A + 9, q.y / A + 11, 13)) { q.v += ux * 9; Motas.fan(6, 3, q.x / A + 9, q.y / A + 11, Math.atan2(uy, ux), 0.6, 80, 0.9, [q.c, PAL.crimson[0]], 1.6); }
    for (const o of World.objs) if (o.k === 'door' && da(o.x, o.y - 14, 13)) { this.vibra(o, 0.5 * k); Motas.fan(0, 5, o.x, y0 + (o.x - x0) * (uy / (ux || 1e-3)), Math.atan2(-uy, -ux), 0.7, 150, 0.7, [PAL.wood[3], PAL.wood[4]], 2); }
    for (const q of Ambiente.plants) if (this.cerca(q.x, q.y, 0) && da(q.x, q.y + (q.k === 'mata' ? -3 : q.h / A / 2), q.k === 'mata' ? 5 : 7)) { q.v += ux * 14; if (q.k === 'mata') Motas.fan(6, 2, q.x, q.y - 4, -1.57, 1, 60, 0.8, q.c, 1.4); }
  },
  // ---- Dibujo ----
  draw(g, inside) {
    for (const q of this.faroles) { const l = q.l, x = Math.round((l.x + l.dx) * A), y = Math.round((l.y + l.dy) * A); if (!inside(x, y, 60 + q.len)) continue; L(g, q.x, q.y0, x, y - 12, 1, PAL.ink); L(g, q.x + 1, q.y0, x + 1, y - 12, 1, PAL.steel[1]); Scenery.lantern(g, x, y); if (l.apaga > 0.55) { R(g, x - 3, y - 5, 7, 8, PAL.ember[0]); R(g, x - 1, y - 2, 3, 3, PAL.ember[1]); } }
    for (const q of this.sogas) { if (!inside(q.x, q.y + q.len, q.len + 20)) continue; let x = q.x, y = q.y; const n = q.len / 6 | 0; for (let i = 1; i <= n; i++) { const a = q.a * (0.5 + i / n * 0.5), nx = x + Math.sin(a) * 6, ny = y + Math.cos(a) * 6; L(g, x, y, nx, ny, 2, i & 1 ? PAL.sand[2] : PAL.sand[1]); x = nx; y = ny; } if (q.lazo) O(g, x + Math.sin(q.a) * 7, y + 7, 8, PAL.sand[3], 0, TAU, 2); }
    const w = Ambiente.wind; for (const q of this.telas) { if (!inside(q.x, q.y, 60)) continue; const f = clamp(w * 0.5 + q.b, -2.2, 2.2), s = f < -0.35 ? -1 : 1, F = Math.min(1, 0.35 + Math.abs(f) * 0.6), W2 = 34; let last = 0; for (let i = 0; i < W2; i++) { const u = i / W2, h = 44 - Math.abs(Math.sin(u * 7 + 1)) * 6 * u, dy = Math.sin(this.t * (2.4 + Math.abs(w) * 1.6) - u * 5 + q.s * 9) * u * (2 + Math.abs(w) * 2.4) + (1 - F) * u * 17, x = q.x + 2 * s + i * s * (0.45 + F * 0.55), y = q.y + dy; if (Math.round(x) === last) continue; last = Math.round(x); R(g, x, y - 1, 1, h + 2, PAL.ink); R(g, x, y, 1, h, dy - Math.sin(this.t * (2.4 + Math.abs(w) * 1.6) - (u - 0.06) * 5 + q.s * 9) * u * 3 > 1 ? PAL.crimson[0] : q.c); if (i % 9 === 4 && i < 30) R(g, x, y + 14, 1, 13, PAL.bone[1]); if (i > 10 && i < 24 && i % 9 !== 4) R(g, x, y + 16 + (i % 3), 1, 7, PAL.bone[2]); } }
  },
  clear() { this.src = null; this.cae = []; this.golpes.clear(); },
};
