// CONTRA. Lo que pasa cuando dos golpes se encuentran: parar uno a tiempo, devolver una bala limpia, dónde ha dado, en qué rebota
// y qué hace la segunda arma después de la primera. Enemy.damage, Player.hurt, Player.deflect y Game.trace preguntan aquí.
const Contra = {
  // ---- Parar golpes. Solo valen las armas con hierro para aguantarlo: la recortada es demasiado corta y ya interrumpe a quemarropa ----
  // ventana (s) desde que sale el culatazo, y con qué te deja el arma al salir bien
  ARMAS: {
    revolver:  { t: 0.12, premio: g => { const k = g.ch.findIndex(c => c === SPENT || c === EMPTY); if (k >= 0) g.ch[k] = FINE; } },
    carabina:  { t: 0.12, premio: g => { g.lever = 0; g.cool = 0; } },
    fusil:     { t: 0.17, premio: g => { g.lever = 0; g.cool = 0; } },
  },
  GOLPES: new Set(['lunge', 'swing', 'charge', 'leap']), // el golpe ya viene
  CUERPO: new Set(['cut', 'dash', 'leap']), // los jefes con partitura pegan en «act»
  golpea(e) { return this.GOLPES.has(e.st) || e.st === 'act' && !!e.mv && this.CUERPO.has(e.mv.k); },
  // Cómo encaja una contra cada clase de enemigo (la misma clase que en FOE_VOX): [segundos vendido, qué le pasa]
  ENCAJE: {
    humano: [1, e => { e.cd = Math.max(e.cd, 1.6); e.manco = 2.2; }], muerto: [1.1, e => { e.vy = -150; e.vx = -e.dir * 150; e.ground = false; }], bestia: [1.3, e => { e.vx = -e.dir * 90; }],
    bicho: [0.9, e => { e.vy = -210; e.vx = -e.dir * 240; e.ground = false; }], perro: [0.8, e => { e.vx = -e.dir * 260; e.vy = -140; e.ground = false; e.cd = Math.max(e.cd, 2); }], roto: [1.4, () => {}], espectro: [1.1, e => { e.solid = true; }], santo: [1.2, e => { e.vx = -e.dir * 60; }],
  },
  edad(p) { return 0.13 - p.whipT; }, // cuánto hace que salió el culatazo
  ventana(p) { const W = this.ARMAS[p.gun.kind]; return W ? W.t + (Asist.wide ? 0.09 : 0) : 0; },
  // Player.hurt pregunta antes de restar vida: ¿había un culatazo a tiempo y mirando hacia el golpe?
  para(p, fromX, trap) {
    if (trap || !(p.whipT > 0 || p.guard > 0) || p.whipDown) return false; const e = Sfx.from; if (!e || e.dead || !this.golpea(e) && !TELLS.has(e.st) || (fromX > p.x ? 1 : -1) !== p.whipDir || this.edad(p) > this.ventana(p)) return false; this.golpe(p, e); return true;
  },
  // Player.whipHits: el culatazo alcanza a alguien que ya estaba soltando el suyo
  cruza(p, e) { if (e.contraT > Game.time || !this.ARMAS[p.gun.kind] || p.whipDown || p.ram > 0 || !this.golpea(e) || (e.x > p.x ? 1 : -1) !== p.whipDir) return false; this.golpe(p, e); return true; },
  golpe(p, e) {
    const K = KINDS[e.kind], V = FOE_VOX[e.kind], [t, fn] = this.ENCAJE[V ? V.type : 'muerto'], x = (p.x + e.x) / 2, y = p.y - 16; e.contraT = Game.time + 0.5; e.hitDone = true;
    e.abierto = 1.8; if (K.boss) { if (e.mv) { Moves.end(e); e.mv.rest = Math.max(e.mv.rest, 0.9); } else if (e.kind === 'cuervo') { e.go('move'); e.tambaleo = 0.6; } else e.go('open'); e.cd = Math.max(e.cd, 0.6); } else { e.go('move'); fn(e); e.stun = Math.max(e.stun, K.heavy ? t * 0.8 : t); }
    this.ARMAS[p.gun.kind].premio(p.gun); p.inv = Math.max(p.inv, 0.35); p.dashes = Math.min(p.maxDash, p.dashes + 1); p.whipCd = Math.min(p.whipCd, 0.08); Eye.gain('parry'); p.heal(CFG.parryHeal);
    Sfx.play('parry'); Sfx.play('clang'); Game.freeze(K.heavy ? 0.13 : 0.1); Game.shake(5); VFX.parry(p, { x, y }); VFX.word('¡CONTRA!', x, y - 16, true); Game.style('contra', 40); Feats.did('contra', 0); Habitos.nota('culata', 2);
  },
  // Player.deflect: la bala devuelta. En el primer instante del culatazo vuelve con nombre y apellidos
  DEVUELVE: { brasa: e => { e.burn = Math.max(e.burn || 0, 2.2); }, tinta: e => { e.ciego = 2; }, contrato: e => { e.stun = Math.max(e.stun, KINDS[e.kind].boss ? 0 : 1); e.abierto = 1.5; }, acid: e => { e.abollado = 3; }, holy: () => { Game.player.heal(3); } },
  bala(p, b) {
    const clean = this.edad(p) < (Asist.wide ? 0.12 : 0.062); b.de = b.from; b.golpe = CFG.dmg.parry; if (!clean || !(p.whipT > 0)) return; const e = b.from && !b.from.dead ? b.from : null; b.golpe *= 1.5; b.limpia = true;
    const a = e ? Math.atan2(e.y - e.h / 2 - b.y, e.x - b.x) : p.aim; b.vx = Math.cos(a) * 820; b.vy = Math.sin(a) * 820; b.busca = e; VFX.word('¡DEVUELTA!', b.x, b.y - 14); Game.style('devuelta', 24); Feats.did('devuelta', 0);
  },
  guia(b, dt) { const e = b.busca; if (!e || e.dead || e.under) return; const v = Math.hypot(b.vx, b.vy), a = Math.atan2(e.y - e.h / 2 - b.y, e.x - b.x), k = Math.min(1, dt * 9); b.vx += (Math.cos(a) * v - b.vx) * k; b.vy += (Math.sin(a) * v - b.vy) * k; },
  acierta(b, e) { const f = this.DEVUELVE[b.kind]; if (f && !e.dead) f(e); },

  // ---- Balas contra balas ----
  DURAS: new Set(['pillar', 'spike', 'martillo', 'barreno', 'dyn', 'thrown']),
  tiraBala(x, y, shots) { // un tiro del jugador se lleva por delante un proyectil enemigo
    for (const b of shots) if (!b.mine && !b.wave && b.life > 0 && !this.DURAS.has(b.kind) && Math.abs(x - b.x) < 5 && Math.abs(y - b.y) < 5) {
      b.life = 0; Sfx.play('clang'); Luces.spark(b.x, b.y, 80, PAL.ember[4], 0.8, 0.1); VFX.burst(b.x, b.y, 12, [PAL.ember[4], PAL.bone[4]], 0.1, 7); if (b.kind === 'acid') Game.pool(b.x, b.y); if (b.kind === 'brasa') for (const e of Game.enemies) if (!e.dead && Math.hypot(e.x - b.x, e.y - 14 - b.y) < 26) e.burn = 1.6; Game.style('chispa', 10); return b;
    }
    return null;
  },
  // ---- Rebotes y materiales ----
  normal(end, dx, dy) { return !World.solidPx(end.x - dx * 4, end.y) ? 'x' : !World.solidPx(end.x, end.y - dy * 4) ? 'y' : null; },
  hierro(end) { return end.tile === GATE || Game.camp && Camp.floor === 3 && end.tile === ROCK; },
  // Lo que hace la bala después de chocar: atravesar madera (fusil) o rebotar. Devuelve el tramo siguiente o nada
  sigue(end, a, W, fine) {
    if (end.tile === undefined || W.pellets > 1) return null; const dx = Math.cos(a), dy = Math.sin(a);
    if (W.pierce && (end.tile === PLANKS || end.tile === CRATE)) { for (let d = 2; d < 40; d += 2) { const x = end.x + dx * d, y = end.y + dy * d; if (!World.solidPx(x, y)) return { x, y, a, k: 0.7, madera: true }; const t = World.at(Math.floor(x / T), Math.floor(y / T)); if (t !== PLANKS && t !== CRATE) return null; } return null; }
    if (end.tile === SEAL || end.tile === CRACK || end.tile === PLANKS || end.tile === CRATE) return null; const n = this.normal(end, dx, dy); if (!n) return null;
    const into = Math.abs(n === 'x' ? dx : dy), iron = this.hierro(end); if (!iron && into > 0.4) return null; const b = n === 'x' ? Math.PI - a : -a; return { x: end.x - dx * 3, y: end.y - dy * 3, a: b, k: iron ? 0.8 : 0.6, iron };
  },
  rebota(p, end, a, W, o) { // el segundo tramo es un tiro normal desde otro sitio
    let e = end, ang = a, dmg = o.dmg; for (let i = 0; i < (o.fine ? 2 : 1); i++) {
      const s = this.sigue(e, ang, W, o.fine); if (!s) return; dmg *= s.k; const was = o.hits.size, q = { sx: s.x, sy: s.y, gun: p.gun }; e = Game.trace(q, s.a, W, { ...o, dmg }); ang = s.a; FX.line(s.x, s.y, e.x, e.y, o.fine ? PAL.ember[3] : PAL.bone[4], o.fine ? 2 : 1, 0.1);
      if (!s.madera) { Sfx.place(s.x, s.y, () => { Sfx.play('clang'); Sfx.tone && Sfx.ctx && Sfx.tone(2300, 0.16, 0.05, 'sine', 900); }); Luces.spark(s.x, s.y, 70, PAL.ember[4], 0.7, 0.08); VFX.streaks(s.x, s.y, s.a, 0.4, 4, 40, PAL.ember[4], 0.12); } else VFX.puff(s.x, s.y, 5, Math.sign(Math.cos(s.a)), [PAL.wood[3], PAL.wood[4]]);
      Destrozos.ray(s.x, s.y, e.x, e.y, 1); Entorno.ray(s.x, s.y, e.x, e.y, 1); Impactos.hit(e.x, e.y, ang, e.tile, 0.5); if (o.hits.size > was && !s.madera) { Game.style('carambola', 26); Feats.did('carambola', 0); }
    }
  },

  // ---- Dónde ha dado y con qué ----
  // Antes de la armadura: el fusil abolla la chapa y, mientras dure, cualquier bala entra
  antes(e, o) { if (e.abollado > 0 && o.arma && !KINDS[e.kind].boss) o.pierce = true; if (o.arma === 'fusil' && KINDS[e.kind].heavy) { if (!(e.abollado > 0)) VFX.word('¡CRAC!', e.x, e.y - e.h); e.abollado = 3.5; } },
  // Cada arma prepara a la siguiente. Los multiplicadores son cortos y se gastan
  suma(e, n, o) {
    if (e.kind === 'dummy') return n; const t = Game.time; let k = 1;
    if (e.abierto > 0 && !o.blast) { k *= 1 + (KINDS[e.kind].boss ? 0.5 : 1); e.abierto = 0; Game.style('remate', 14); }
    if (o.arma || o.melee) {
      const w = o.arma || 'culata'; if (e.marca > 0 && o.arma && o.arma !== 'carabina') { k *= 1 + 0.16 * e.marca; Eye.gain('head'); e.marca = 0; Feats.did('relevo', 0); Game.style('relevo', 16); }
      if (o.arma === 'carabina') { e.marca = Math.min(3, (e.marca || 0) + 1); e.marcaT = 3.2; }
      if (o.arma && o.arma !== 'recortada' && !e.ground && !KINDS[e.kind].fly && (e.lanzado > 0 || e.stun > 0.2)) { k *= 1.25; Game.style('vuelo', 10); if (e.lanzaCon && e.lanzaCon !== o.arma) Feats.did('relevo', 0); }
      e.lanzaCon = w; e.arma = w; e.armaT = t;
    }
    if (o.melee || o.blast || o.arma === 'recortada') e.lanzado = 0.55; return n * k * Habitos.freno(e, o);
  },
  // Después del daño: piernas y brazos. La cabeza ya la cuenta el arma
  miembro(e, n, o, head) {
    const K = KINDS[e.kind]; if (head || !o.arma || o.blast || o.eye || K.boss || K.fly || K.ghost || e.kind === 'dummy' || e.dead) return; const h = (e.y - o.y) / e.h;
    if (h < 0.36) { e.cojo = Math.min(4, (e.cojo || 0) + (o.arma === 'fusil' ? 3 : 1.4)); if (!K.heavy && this.GOLPES.has(e.st) && e.ground) { e.go('move'); e.stun = Math.max(e.stun, 0.55); e.vx *= 0.4; e.vy = -90; e.ground = false; e.cd = Math.max(e.cd, 0.8); VFX.word('¡ZAS!', e.x, e.y - 8); Game.style('piernas', 12); } }
    else if (h > 0.45 && h < 0.75 && (e.st === 'aim' || e.st === 'castUp') && e.aim !== undefined) { e.aim += (o.dir || 1) * (Math.random() < 0.5 ? -1 : 1) * 0.34; if (o.fine) { e.go('move'); e.cd = Math.max(e.cd, 1.3); e.manco = 1.6; VFX.word('¡AY!', e.x, e.y - e.h); } Game.style('brazo', 10); }
  },
  // Cada enemigo, cada paso: relojes de lo de arriba y el golpe contra la pared
  tick(e, dt) {
    for (const k of ['abierto', 'abollado', 'cojo', 'manco', 'ciego', 'lanzado', 'tambaleo']) if (e[k] > 0) e[k] -= dt; if (e.marcaT > 0 && (e.marcaT -= dt) <= 0) e.marca = 0;
    if ((e.manco > 0 || e.ciego > 0) && e.cd < 0.12) e.cd = 0.12; // sin mano o con tinta en los ojos no se dispara
    if (!(e.lanzado > 0) || KINDS[e.kind].heavy || KINDS[e.kind].boss) return; const v = Math.abs(e.vxAntes || 0);
    if (e.wall && v > 150) { e.lanzado = 0; this.choca(e, 8 + v * 0.05); return; }
    if (v > 140) for (const q of Game.enemies) if (q !== e && !q.dead && !q.asleep && !(q.rising > 0) && Math.abs(q.x - e.x) < (q.w + e.w) / 2 && Math.abs(q.y - e.y) < 20) { e.lanzado = 0; q.lanzado = 0; const s = Math.sign(e.vxAntes); this.choca(e, 9); if (!q.dead) { q.damage(9, { dir: s, blast: !KINDS[q.kind].heavy }); q.lanzado = 0; } return; }
  },
  choca(e, n) { Sfx.place(e.x, e.y, () => Sfx.play('thud')); Game.shake(3); VFX.quake(e.x, e.y, 14, 0.12); VFX.word('¡PAF!', e.x, e.y - e.h); Game.style('estampado', 18); Feats.did('estampado', 0); e.hp -= Asist.bite(n); e.stun = Math.max(e.stun, 0.6); e.flash = 0.08; if (e.hp <= 0) e.die({ dir: 1, blast: true }); },
};
