// PEGADA. Cuánto se para el tiempo con cada golpe y los fotogramas de impacto: un instante de silueta y tinta que dice «esto ha dolido».
// La parada congela la simulación entera (física, relojes y enemigos a la vez) y nunca se come una tecla: Input guarda lo pulsado hasta el paso siguiente.
const Impacto = {
  // Segundos de parada. Por encima quedan los que ya pedía cada golpe del juego: ejecución, contra, jefe...
  PARADA: { roce: 0.007, chapa: 0.016, golpe: 0.034, cabeza: 0.042, tope: 0.028 }, TOPE: 0.25, CUPO: 0.34,
  gasto: 0, ultimo: 0, cuadro: null, reposo: 0, graba: null, tapa: null,
  get fuerza() { return (Gfx.v.hf ?? 100) / 100; }, get modo() { return VFX.calm ? 0 : Gfx.v.im ?? 1; },
  // Todas las paradas del juego pasan por aquí: intensidad elegida, tope y un cupo que se rellena solo, para que una racha no trabe los mandos
  parada(t) { t = Math.min(this.TOPE, t * this.fuerza); if (t < 0.1) t = Math.min(t, Math.max(0, this.CUPO - this.gasto)); this.gasto += Math.max(0, t - Game.frozen); return t; },
  // Un golpe a un enemigo: más cuanto más le quita, más si es de los grandes, y las ráfagas no se amontonan
  da(e, n, o, clean, head) {
    if (o.blast || o.eye) return; const K = KINDS[e.kind], P = this.PARADA, r = n / (e.maxHp || K.hp || 60), t = Render.t; if (!clean) { if (t - this.ultimo > 0.12) { this.ultimo = t; Game.freeze(P.chapa); } return; }
    let s = head ? P.cabeza : o.melee ? P.golpe : clamp(P.roce + r * 0.04, P.roce, P.tope); if (K.heavy) s *= 1.2; if (K.boss) s *= 0.55; if (e.kind === 'dummy') s *= 0.5; if (t - this.ultimo < 0.09 && !head) return; this.ultimo = t; Game.freeze(s);
    if (head || r > 0.45 || o.melee) { const a = o.a ?? (o.dir > 0 ? 0 : Math.PI), x = o.x ?? e.x, y = o.y ?? e.y - e.h / 2; Luces.spark(x, y, head ? 190 : 130, head ? PAL.crimson[4] : PAL.bone[4], 0.8, 0.1); if (r > 0.45 || head) Tiron.kick(a + Math.PI, '', 0.5); if (head && r > 0.7 && K.hp > 50) this.marco('negro', x, y, { quien: e, k: 0.7 }); }
  },
  // ---- Fotogramas de impacto ----
  //        fondo, suelo, tú, ellos, segundos
  MARCO: { negro: ['#0b070b', '#2a1216', PAL.bone[4], PAL.crimson[4], 0.075], rojo: [PAL.crimson[2], '#12080b', PAL.bone[4], '#12080b', 0.12], claro: [PAL.ember[3], '#1c0c0c', '#1c0c0c', '#3a1412', 0.055], hueso: [PAL.bone[3], '#1a1216', '#1a1216', PAL.crimson[2], 0.06] },
  marco(k, x, y, { quien = null, cuerpo = null, force = false } = {}) {
    if (!this.modo || Game.mode !== 'play' && !force) return; if (this.reposo > 0 && !force) return; if (x < Game.cam.x - 30 || x > Game.cam.x + View.w + 30) return; const M = this.MARCO[k]; this.cuadro = { M, k, x: x * A, y: y * A, quien, cuerpo, t: M[4] * (this.modo > 1 ? 1 : 0.6), n: 0, seed: vr() * 1e5 | 0 }; this.reposo = force ? 1.6 : 1.1; // nunca más de un destello por segundo
  },
  golpe(k) { if (Sfx.ctx) Sfx.noise(0.16 + k * 0.12, 210, 0.3 * k, 'lowpass', 0.8, 38); },
  // Muertes: solo las que cuentan llevan fotograma
  mata(e, o, exec, spr) { const K = KINDS[e.kind]; if (K.boss) { this.marco('rojo', e.x, e.y - e.h / 2, { quien: e, cuerpo: [spr, e.x * A, e.y * A], force: true }); this.golpe(1); } else if (K.heavy || o.exec || e.lastHead && o.fine) { this.marco('negro', e.x, e.y - e.h / 2, { quien: e, cuerpo: [spr, e.x * A, e.y * A] }); this.golpe(0.8); } else if (exec) this.golpe(0.45); },
  tick(dt) { this.gasto = Math.max(0, this.gasto - dt * 0.4); this.reposo = Math.max(0, this.reposo - dt); const c = this.cuadro; if (c && c.n > 0 && (c.t -= dt) <= 0) this.cuadro = null; },
  // Actors va dejando aquí cada figura que pinta mientras dura un fotograma
  pose(c, x, y, o, who) { if (this.graba) this.graba.push([c, x, y, o.sq || 0, o.sink || 0, who]); },
  empieza() { this.graba = this.cuadro ? [] : null; },
  draw(g, cam, w, h) {
    const c = this.cuadro, L0 = this.graba; this.graba = null; if (!c || !L0) return; c.n++; const [bg, floor, me, them] = c.M, flip = this.modo > 1 && c.n === 1; let S = this.tapa; if (!S || S[0].width !== w || S[0].height !== h) S = this.tapa = mkCanvas(w, h); const q = S[1];
    // el sitio entero, de una sola tinta
    q.globalCompositeOperation = 'copy'; q.drawImage(Scenery.canvas, -cam.x, -cam.y); q.globalCompositeOperation = 'source-in'; q.fillStyle = flip ? bg : floor; q.fillRect(0, 0, w, h); q.globalCompositeOperation = 'source-over';
    g.save(); g.setTransform(1, 0, 0, 1, 0, 0); R(g, 0, 0, w, h, flip ? floor : bg); const X = c.x - cam.x, Y = c.y - cam.y, s = seeded(c.seed + c.n), m = w; for (let i = 0; i < 15; i++) { const a = s() * TAU, d = 34 + s() * 70, z = 0.012 + s() * 0.035; P(g, flip ? bg : floor, [X + Math.cos(a) * d, Y + Math.sin(a) * d, X + Math.cos(a - z) * m, Y + Math.sin(a - z) * m, X + Math.cos(a + z) * m, Y + Math.sin(a + z) * m]); }
    if (!Game.camp || Decor.biome && Decor.biome.sky || World.arena) g.drawImage(S[0], 0, 0); else { g.globalAlpha = 0.35; g.drawImage(S[0], 0, 0); g.globalAlpha = 1; }
    g.setTransform(1, 0, 0, 1, -cam.x, -cam.y); const hit = c.k === 'negro' ? PAL.ember[4] : them; if (c.cuerpo) Actors.put(...c.cuerpo, { flat: hit }); for (const [k, x, y, sq, sink, who] of L0) Actors.put(k, x, y, { sq, sink, flat: who === Game.player ? me : who === c.quien ? hit : them });
    const p = Game.player; if (p.hand && !p.dead) { armSG.globalCompositeOperation = 'source-in'; armSG.fillStyle = me; armSG.fillRect(0, 0, 200, 170); g.save(); g.translate(Math.round(p.x * A), Math.round(p.y * A)); if (p.face < 0) g.scale(-1, 1); g.drawImage(armS, -100, -130); g.restore(); }
    Actors.shots(); g.restore(); // las balas se siguen viendo siempre
  },
  clear() { this.cuadro = null; this.gasto = 0; this.reposo = 0; },
};
