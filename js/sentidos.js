// SENTIDOS. Lo que saben los enemigos y lo que hacen con ello: oyen, dudan, van a mirar, pierden el rastro, se cubren, rodean, tocan la alarma,
// se asustan y corren a contarlo. Los métodos de foes*.js siguen mandando en cada pelea; esto decide cuándo y desde dónde.
// Persona: cada clase, en números de 0 a 1. valor: se echa encima cuando recargas; cautela: busca parapeto; olfato: tiempo que sigue el rastro;
// equipo: avisa y toca la alarma; miedo: vida por debajo de la que huye si se queda solo; alto: le gusta disparar desde arriba; oido: alcance
const PERSONA = {
  raider:      { valor: 0.6, cautela: 0, olfato: 0.4, equipo: 0.2, miedo: 0, alto: 0, oido: 0.9, rodea: 1 },
  gunner:      { valor: 0.1, cautela: 0.4, olfato: 0.4, equipo: 0.3, miedo: 0, alto: 0.7, oido: 0.9 },
  brute:       { valor: 0.3, cautela: 0, olfato: 0.7, equipo: 0, miedo: 0, alto: 0, oido: 0.6 },
  bandit:      { valor: 0.5, cautela: 0.6, olfato: 0.5, equipo: 0.6, miedo: 0.35, alto: 0.4, oido: 1, esquiva: 0.3, rodea: 0.4 },
  pistolero:   { valor: 0.9, cautela: 0.5, olfato: 0.8, equipo: 0.4, miedo: 0, alto: 0.6, oido: 1.2 },
  heavy:       { valor: 0.7, cautela: 0, olfato: 0.5, equipo: 0.6, miedo: 0, alto: 0, oido: 0.8 },
  hunter:      { valor: 0.3, cautela: 0.8, olfato: 1, equipo: 0.2, miedo: 0.25, alto: 0.9, oido: 1.4, esquiva: 0.2 },
  miner:       { valor: 0.4, cautela: 0, olfato: 0.3, equipo: 0.3, miedo: 0, alto: 0, oido: 0.6 },
  experiment:  { valor: 1, cautela: 0, olfato: 0.8, equipo: 0, miedo: 0, alto: 0, oido: 1.1, rodea: 0.7 },
  damned:      { valor: 0.3, cautela: 0, olfato: 0.6, equipo: 0.1, miedo: 0, alto: 0, oido: 0.7 },
  guardian:    { valor: 0.2, cautela: 0, olfato: 0.9, equipo: 0.5, miedo: 0, alto: 0, oido: 0.8 },
  sereno:      { valor: 0.2, cautela: 0, olfato: 0.9, equipo: 0.9, miedo: 0, alto: 0, oido: 1.2 },
  coyote:      { valor: 0.8, cautela: 0, olfato: 1, equipo: 0.7, miedo: 0.45, alto: 0, oido: 1.5 },
  recaudador:  { valor: 0.6, cautela: 0.3, olfato: 0.7, equipo: 0.7, miedo: 0.4, alto: 0, oido: 1 },
  guarda:      { valor: 0.6, cautela: 0.7, olfato: 0.7, equipo: 1, miedo: 0.3, alto: 0.6, oido: 1.1, esquiva: 0.25 },
  fogonero:    { valor: 0.4, cautela: 0, olfato: 0.5, equipo: 0.6, miedo: 0, alto: 0, oido: 0.5 },
  escribiente: { valor: 0.1, cautela: 0.5, olfato: 0.4, equipo: 0.8, miedo: 0, alto: 0, oido: 1 },
};
const Sentidos = {
  TIRADOR: new Set(['gunner', 'bandit', 'pistolero', 'hunter', 'guarda']), GOLPEAN: new Set(['raider', 'bandit', 'experiment', 'recaudador', 'guarda', 'miner', 'damned']),
  // Quién usa todo esto: los que andan, en la campaña, fuera de emboscadas, jefes y revanchas
  libre(e) { return Game.camp && !!PERSONA[e.kind] && !e.minion && !e.amb && !(Camp.boss && Camp.boss.on) && !Trial.on && !Camp.amb; },

  // ---- Ver ----
  // De cerca se nota siempre. De lejos hace falta un momento: menos si corres, más si te arrastras, estás quieto o te da la espalda
  nota(e, dt) {
    const p = Game.player, d = Math.hypot(p.x - e.x, p.y - e.y); if (p.dead || Math.abs(p.y - e.y) > 120) { e.duda = Math.max(0, (e.duda || 0) - dt * 0.6); return false; }
    const back = (p.x - e.x) * e.dir < 0 && Math.abs(p.x - e.x) > 12, hush = p.slide > 0 || Math.abs(p.vx) < 30 && p.ground, R = CFG.sense * Otra.sense * Cielo.sense * (Velada.es('tizne') ? 0.76 : 1) * (e.cauto ? 1.35 : 1); if (d < (back && hush ? 34 : 70)) return true;
    if (d < R && World.sees(e.x, e.y - e.h + 6, p.x, p.y - Math.min(16, Feats.tall(p) - 2))) {
      if (!this.libre(e)) return true; const near = 1 - d / R; e.duda = (e.duda || 0) + dt * (1.8 + near * 5) * (hush ? 0.5 : p.dashT > 0 || Math.abs(p.vx) > 200 ? 1.7 : 1) * (back ? 0.35 : 1);
      if (e.duda > 0.45 && !e.dudo) { e.dudo = true; VFX.word('¿?', e.x, e.y - e.h - 6); } if (e.duda >= 1) return true; if (e.duda > 0.6 && !back) e.oye = { x: p.x, y: p.y, t: 3 };
    } else e.duda = Math.max(0, (e.duda || 0) - dt * 0.45); if (!(e.duda > 0)) e.dudo = false; return false;
  },
  despierta(e) { e.oye = e.busca = null; e.duda = 0; e.visto = { x: Game.player.x, y: Game.player.y, t: 0 }; e.sinVer = 0; },

  // ---- Oír ----
  // Un ruido llega entero con línea recta y a poco más de la mitad con pared por medio. La tormenta y la lluvia lo tapan
  ruido(x, y, r, que) {
    if (!Game.camp) return; if (que !== 'tiro' && Velada.es('tizne')) r *= 0.6; r *= Cielo.out && (Cielo.weather === 'tormenta' || Cielo.weather === 'lluvia') ? 0.7 : 1; if (que === 'tiro') Rutina.susto(x, y);
    for (const e of Game.enemies) {
      if (e.alert || e.dead || e.asleep || e.rising > 0 || e.kind === 'dummy') continue; const P = PERSONA[e.kind], d = Math.hypot(e.x - x, e.y - y), k = r * (P ? P.oido : 0.8); if (d > k) continue;
      const clear = World.sees(x, y - 14, e.x, e.y - e.h / 2); if (!clear && d > k * 0.6) continue;
      if (!P || !this.libre(e) || clear && d < 90 && que !== 'golpe') { if (P || d < k * 0.7) e.wake(); continue; }
      const err = d * 0.12; if (!e.oye) { VFX.word('¿?', e.x, e.y - e.h - 6); e.idle = 0; } e.oye = { x: x + rnd(-err, err), y, t: 4 + P.olfato * 5, w: rnd(0.15, 0.5) }; e.dir = x > e.x ? 1 : -1;
    }
  },

  // ---- Antes de verte ----
  // Va a mirar de dónde ha venido el ruido, o rebusca donde te perdió. Devuelve velocidad, o nada si toca la ronda de siempre
  calma(e, dt, p) {
    if (e.stun > 0 || !(e.oye || e.busca)) return undefined; if (this.nota(e, dt)) { e.wake(); return 0; } const o = e.oye || e.busca, P = PERSONA[e.kind]; if (!P) { e.oye = e.busca = null; return undefined; }
    if (o.w > 0) { o.w -= dt; return 0; } if ((o.t -= dt) <= 0) { if (e.oye) e.oye = null; else { e.busca = null; } return undefined; }
    const dx = o.x - e.x; if (Math.abs(dx) < 14 || o.fin) { // ha llegado: mira a un lado y a otro, y si buscaba, prueba más allá
      if (e.busca === o && !o.fin) { const h = Huellas.sigue(e.x, e.y, o.h || 0); if (h) { o.h = h.t; if (Math.abs(h.x - e.x) > 14) { o.x = h.x; o.t = Math.max(o.t, 1.6); if (!o.rastro) { o.rastro = true; VFX.word('Por aquí', e.x, e.y - e.h - 6); } return 0; } } } // sigue las huellas mientras las haya
      o.fin = true; o.giro = (o.giro ?? 0.6) - dt; if (o.giro <= 0) { o.giro = rnd(0.6, 1.1); e.dir = -e.dir; if (e.busca === o && Math.random() < 0.5) { o.x = clamp(e.x + e.dir * rnd(50, 120), 3 * T, WORLD_W - 3 * T); o.fin = false; } } return 0;
    }
    e.dir = dx > 0 ? 1 : -1; if (e.edge(e.dir)) { o.fin = true; return 0; } if (e.bumped) { if (o.salto > 2) o.fin = true; else if (e.ground && e.hop <= 0) o.salto = (o.salto || 0) + 1; } e.climb(dx, o.y - e.y, 380); return e.dir * e.speed * (e.busca === o ? 0.75 : 0.6);
  },

  // ---- Durante la pelea ----
  // Cosas que se hacen en lugar del método propio. true: ya ha decidido (e.mando es la velocidad, o null si va por el aire)
  fuera(e, dt, p, dx, dy, ad) {
    if (e.salta) { if (e.ground && e.vy >= 0) { e.salta = false; return false; } e.mando = null; return true; } if (e.st !== 'move' || !e.ground) return false; if (!this.libre(e)) { e.huye = e.mision = null; return false; } const P = PERSONA[e.kind], face = dx > 0 ? 1 : -1;
    // ¿Te sigue viendo?
    if ((e.miraT = (e.miraT ?? rnd(0, 0.2)) - dt) <= 0) { e.miraT = 0.2; e.ve = ad < 420 && World.sees(e.x, e.y - e.h + 6, p.x, p.y - 14); if (e.ve) e.visto = { x: p.x, y: p.y }; } e.sinVer = e.ve ? 0 : (e.sinVer || 0) + dt;
    // Se ha quedado solo y malherido: sale corriendo por la puerta más cercana y lo cuenta
    if (!e.huye && P.miedo && !e.sinMiedo && !e.tag && e.hp < e.maxHp * P.miedo && !(e.broken > 0)) { if (Game.enemies.some(q => q !== e && !q.dead && q.alert && Math.hypot(q.x - e.x, q.y - e.y) < 260)) e.sinMiedo = false; else { e.huye = { t: 6 }; Sfx.place(e.x, e.y, () => Sfx.foe(e.kind, 'dolor')); if (KINDS[e.kind].human) VFX.word('¡Yo me voy!', e.x, e.y - e.h - 8); } }
    if (e.huye) { const s = e.huye.s || (e.huye.s = this.puerta(e, p) || -face); e.huye.t -= dt; if (e.x < 22 || e.x > WORLD_W - 22) { Memoria.huye(e); e.mando = 0; return true; } if (e.huye.t <= 0 || e.edge(s, 14) || e.wall && e.bumped && e.hop > 0) { e.huye = null; e.sinMiedo = true; return false; } e.dir = s; e.climb(s * 200, 0, 400); e.mando = s * e.speed * 1.55; return true; }
    // La alarma: uno solo, y se le ve ir
    if (P.equipo >= 0.6 && KINDS[e.kind].human && !e.mision && ad > 70) { const o = Artes.alarma(e); if (o) { e.mision = o; o.va = e; VFX.word('¡A la campana!', e.x, e.y - e.h - 8); } }
    if (e.mision) { const o = e.mision, d = o.x - e.x; if (o.rota || o.sonada || Math.abs(d) < 60 && ad < 40) { o.va = null; e.mision = null; return false; } e.dir = d > 0 ? 1 : -1; if (Math.abs(d) < 9) { o.toca = (o.toca || 0) + dt; e.mando = 0; if (o.toca > 0.8) { Artes.suena(o, e); e.mision = null; } return true; } if (e.edge(e.dir)) { o.va = null; o.lejos = true; e.mision = null; return false; } e.climb(d, 0, 390); e.mando = e.dir * e.speed * 1.4; return true; }
    // Te ha perdido: sigue hasta el último sitio donde te vio y rebusca
    if (e.sinVer > 1.6 && ad > 130 && e.visto && !e.cubre) { const v = e.visto, d = v.x - e.x; if (e.sinVer > 2.5 + P.olfato * 5) { e.alert = false; e.busca = { x: v.x, y: v.y, t: 7 + P.olfato * 8 }; e.home = e.x; VFX.word('…', e.x, e.y - e.h - 6); return false; } if (Math.abs(d) > 16) { e.dir = d > 0 ? 1 : -1; if (!e.edge(e.dir)) { e.climb(d, v.y - e.y, 400); e.mando = e.dir * e.speed; return true; } } }
    // Parapeto: con el arma vacía de ánimo y tu cañón encima, detrás de algo
    const shooter = this.TIRADOR.has(e.kind); if (shooter && e.cubre) { const c = e.cubre; c.t -= dt; if (c.t <= 0 || ad < 50) { e.cubre = null; return false; } const d = c.x - e.x; if (Math.abs(d) < 5) { e.dir = face; e.mando = 0; return true; } e.dir = d > 0 ? 1 : -1; e.mando = e.dir * e.speed * 1.2; return true; }
    if (shooter && P.cautela && e.cd > 0.55 && e.ve && (e.cubreT = (e.cubreT || rnd(0, 1)) - dt) <= 0) { e.cubreT = rnd(1, 1.8); const at = Math.atan2(e.y - 14 - (p.y - 14), e.x - p.x), aimed = Math.abs(Math.atan2(Math.sin(at - p.aim), Math.cos(at - p.aim))) < 0.3; if (aimed && Math.random() < P.cautela) { const x = this.parapeto(e, p); if (x !== undefined) { e.cubre = { x, t: Math.min(2.2, e.cd + 0.6) }; e.mando = 0; return true; } } }
    // Demasiados encima a la vez: el que sobra guarda la distancia. Y si puede, salta al otro lado
    if (this.GOLPEAN.has(e.kind) && ad < 130 && Math.abs(dy) < 26) {
      let near = 0, same = 0; for (const q of Game.enemies) if (q !== e && !q.dead && q.alert && !(q.stun > 0) && Math.abs(q.y - p.y) < 30) { const qd = q.x - p.x; if (Math.abs(qd) < 74 && (Contra.golpea(q) || q.st === 'windup')) near++; if (qd * -dx > 0 && Math.abs(qd) < ad) same++; }
      if (P.rodea && same > 0 && ad > 34 && (e.rodeaT = (e.rodeaT ?? rnd(0.4, 1.6)) - dt) <= 0) { e.rodeaT = rnd(2.4, 4.5) / P.rodea; const to = p.x + face * 46, c = Math.floor(to / T), r = Math.floor(e.y / T), ok = !World.solidPx(to, e.y - 8) && [0, 1].some(i => SOLID[World.at(c, r + i)] || World.isPlat(c, r + i)) && !World.solidPx(e.x, e.y - e.h - 40); if (ok) { e.salta = true; e.dir = face; e.vy = -395; e.vx = (to - e.x) / 0.72; e.ground = false; Sfx.place(e.x, e.y, () => Sfx.play('jump')); VFX.puff(e.x, e.y, 4, -face); e.mando = null; return true; } }
      if (near >= 2 && ad < 78) { e.dir = face; const back = !e.edge(-face) && !e.wall; e.mando = ad < 60 && back ? -face * e.speed * 0.7 : 0; return true; }
    }
    // Tirador sin altura: sube a lo primero que tenga encima
    if (shooter && P.alto && dy > -20 && ad > 80 && e.hop <= 0 && (e.altoT = (e.altoT ?? rnd(0.5, 2)) - dt) <= 0) { e.altoT = rnd(1.6, 3); if (Math.random() < P.alto) { const c = Math.floor(e.x / T), r = Math.floor(e.y / T); for (let i = 2; i <= 5; i++) if (World.isPlat(c, r - i)) { e.vy = -405; e.hop = 1; break; } } } if (shooter && P.alto && dy > 30 && e.onPlat && e.ve) e.hop = Math.max(e.hop, 0.1); // arriba se está bien
    return false;
  },
  // Con el método propio ya decidido: prisa si te pillan recargando y un quiebro si les disparas
  tactica(e, want, dt, p, dx, dy, ad) {
    const P = PERSONA[e.kind]; if (!P || !this.libre(e)) return want; const g = p.gun, seco = g.state === 'open' && g.loaded < 2;
    if (seco && ad < 280 && e.ve !== false && P.valor > 0.35) { e.cd -= dt * P.valor; if (!e.olio) { e.olio = true; if (KINDS[e.kind].human && P.valor > 0.5 && Game.time > (this.gritoT || 0)) { this.gritoT = Game.time + 6; VFX.word('¡Está seco!', e.x, e.y - e.h - 8); } } if (want && want * dx > 0) want *= 1 + P.valor * 0.4; } else if (!seco) e.olio = false;
    if (P.esquiva && p.muzzle > 0.03 && e.st === 'move' && e.ground && !(e.quiebro > Game.time) && ad < 300) { e.quiebro = Game.time + 1.4; if (Math.random() < P.esquiva) { const s = e.edge(1, 40) ? -1 : e.edge(-1, 40) ? 1 : pick([-1, 1]); e.vy = -190; e.vx = s * 170; e.ground = false; VFX.puff(e.x, e.y, 3, -s); return null; } }
    return want;
  },
  // Hueco a este lado o al otro donde no llega tu línea de tiro y se puede ir andando
  parapeto(e, p) {
    const r = Math.floor(e.y / T), away = e.x > p.x ? 1 : -1; for (const s of [away, -away]) for (let i = 1; i <= 7; i++) { const x = e.x + s * i * T, c = Math.floor(x / T); if (World.solidPx(x, e.y - 6) || !(SOLID[World.at(c, r)] || World.isPlat(c, r))) break; if (Math.abs(x - p.x) > 40 && !World.sees(p.x, p.y - 14, x, e.y - 12)) return x; } return undefined;
  },
  puerta(e, p) { const r = World.room, y = Math.floor((e.y - 6) / T); if (!r) return 0; const out = s => { const c = s < 0 ? 0 : MW - 1; return !SOLID[World.at(c, y)] && !SOLID[World.at(c, y - 1)]; }, L = out(-1) && e.x < p.x, R0 = out(1) && e.x > p.x; return L ? -1 : R0 ? 1 : 0; },
};

// LAS COSTUMBRES. Lo que repites se nota. Los jefes lo llevan apuntado: eligen lo que más te molesta y le cogen el aire al arma de siempre.
// Todo sigue avisando igual: cambia qué movimiento sale, no cuánto tiempo tienes para verlo.
const Habitos = {
  v: {}, tiros: [], sabe: null,
  clear() { this.v = {}; this.tiros = []; this.sabe = null; this.was = null; },
  nota(k, n = 1) { this.v[k] = Math.min(8, (this.v[k] || 0) + n); if (WEAPON[k]) { this.tiros.push(k); if (this.tiros.length > 26) this.tiros.shift(); this.aire(); } },
  tick(dt) {
    const p = Game.player, w = this.was || (this.was = {}); for (const k in this.v) this.v[k] *= Math.pow(0.93, dt); if (p.dashT > 0 && !w.dash) this.nota('dash'); if (!p.ground && w.ground && p.vy < -100) this.nota('salto'); if (p.whipT > 0 && !w.whip) this.nota('culata', 0.6); if (p.gun.state === 'open' && !w.open) this.nota('recarga', 1.5);
    w.dash = p.dashT > 0; w.ground = p.ground; w.whip = p.whipT > 0; w.open = p.gun.state === 'open'; const B = Camp.boss; if (B && B.on && !B.e.dead) { const d = Math.abs(p.x - B.e.x); this.v[d > 190 ? 'lejos' : d < 70 ? 'cerca' : 'medio'] = Math.min(8, (this.v[d > 190 ? 'lejos' : d < 70 ? 'cerca' : 'medio'] || 0) + dt * 1.2); if (Math.abs(p.vx) < 20) this.v.quieto = Math.min(8, (this.v.quieto || 0) + dt * 1.4); }
  },
  es(k, n = 3) { return clamp(((this.v[k] || 0) - n * 0.5) / n, 0, 1); },
  // Qué clase de respuesta es cada movimiento, tanto en SCORE como en los estados de los cuatro primeros
  CLASE: { dash: 'acerca', leap: 'acerca', blink: 'acerca', boom: 'acerca', chargeUp: 'acerca', dive: 'acerca', leapUp: 'acerca', wave: 'barre', spikes: 'barre', slamUp: 'barre', rain: 'cae', lob: 'cae', pillars: 'cae', pools: 'cae', throwUp: 'cae', castUp: 'cae', shot: 'recto', fan: 'recto', aim: 'recto', tollUp: 'recto', ring: 'corta', cut: 'corta', swingUp: 'corta' },
  peso(k, o, ad) {
    let c = this.CLASE[k], w = 1; if (k === 'castUp' && Camp.boss && Camp.boss.e.kind === 'cuervo') c = 'recto'; const e = q => this.es(q);
    if (c === 'acerca') w += 1.4 * e('lejos') + 0.8 * e('recarga') - 0.5 * e('cerca'); if (c === 'corta') w += 1.3 * e('cerca') - 0.6 * e('lejos'); if (c === 'barre') w += 0.9 * e('culata') + 0.7 * e('quieto') - 0.7 * e('salto'); if (c === 'cae') w += 0.9 * e('dash') + 0.9 * e('quieto') + 0.6 * e('culata'); if (c === 'recto') w += 0.9 * e('salto') + 0.4 * e('lejos') - 0.7 * e('culata');
    return clamp(w, 0.3, 3);
  },
  elige(L, f) { let all = 0; const W = L.map(q => { const w = f(q); all += w; return w; }); let k = Math.random() * all; for (let i = 0; i < L.length; i++) if ((k -= W[i]) < 0) return L[i]; return L[L.length - 1]; },
  // Contra quien siempre esquiva al primer parpadeo: a veces aguanta el golpe un instante más. Se ve: el aviso suena dos veces
  finta(e) { const m = e.mv; if (!m || m.k === 'blink' || m.k === 'drink' || Math.random() > 0.4 * this.es('dash', 4)) return; const t = m.tell; m.tell += 0.2; Game.later(t * 0.75, () => { if (e.mv === m && !e.dead) { Sfx.play('warn'); VFX.burst(e.x + e.dir * 5, e.y - e.h + 6, 12, ['#ffffff', PAL.ember[4]], 0.14, 8); } }); },
  // El arma de siempre: si más de siete de cada diez tiros son de la misma y llevas otra, le resbala un poco hasta que cambies
  aire() {
    const B = Game.camp && Camp.boss, L = this.tiros; if (!B || !B.on || Object.keys(Game.player.guns).length < 2) { this.sabe = null; return; } const n = {}; for (const k of L) n[k] = (n[k] || 0) + 1; const top = Object.keys(n).sort((a, b) => n[b] - n[a])[0], share = n[top] / L.length;
    if (this.sabe && (n[this.sabe] || 0) / L.length < 0.5) { this.sabe = null; } if (!this.sabe && L.length >= 22 && share > 0.72) { this.sabe = top; L.length = 0; const N = WEAPON[top].name || top; UI.say(`${KINDS[B.e.kind].name} le ha cogido el aire: ${N}. Cambia de arma`); Sfx.play('warn'); }
  },
  freno(e, o) { return this.sabe && o.arma === this.sabe && KINDS[e.kind].boss ? 0.8 : 1; },
};

// LA MEMORIA. Lo que queda de una pelea cuando te vas: quien escapa avisa en la zona, y la sala que recibe el aviso ya no está distraída.
// Se guarda en S.mem: { zona: { n, kind, room, name } }
const Memoria = {
  get M() { return Camp.S.mem || (Camp.S.mem = {}); },
  huye(e) { // sale de la sala con vida: no cuenta como muerto, no suelta nada
    e.dead = true; e.fuera = true; const r = Camp.room, Z = this.M; Z[r.zone] = { n: Math.min(3, ((Z[r.zone] || {}).n || 0) + 1), kind: e.kind, room: r.id, hp: Math.max(0.35, e.hp / e.maxHp) }; if (e.idx !== undefined) (Camp.dead[r.id] = Camp.dead[r.id] || {})[e.idx] = 1; Camp.set('escapado'); UI.say(KINDS[e.kind].human ? 'Se ha escapado. Lo va a contar' : 'Se ha escapado'); Camp.save();
  },
  entra(r) { // al cargar una sala con gente de la misma zona
    const a = Camp.S.mem && Camp.S.mem[r.zone]; if (!a || a.room === r.id || Trial.on || Camp.boss) return; const L = Game.enemies.filter(e => PERSONA[e.kind] && !e.dead && (KINDS[e.kind].human || a.kind === e.kind)); if (!L.length) return; delete Camp.S.mem[r.zone];
    const p = Game.player, far = L.sort((q, w) => Math.abs(w.x - p.x) - Math.abs(q.x - p.x))[0]; for (const e of L) { e.cauto = true; e.dir = p.x > e.x ? 1 : -1; e.idle = 6; e.step = 0; } if (KINDS[a.kind]) { const e = new Enemy(a.kind, far.x + (far.x > p.x ? -14 : 14), far.y, { rising: 0, cauto: true, herido: true }); if (World.solidPx(e.x, e.y - 8)) e.x = far.x; e.hp = Math.round(e.maxHp * Math.min(0.7, a.hp + 0.2)); e.sinMiedo = true; Game.enemies.push(e); } UI.say('Alguien ha corrido a avisar. Te están esperando');
  },
  limpia(m) { const o = {}; if (m && typeof m === 'object' && !Array.isArray(m)) for (const z in m) { const q = m[z]; if (q && typeof q === 'object' && KINDS[q.kind] && ROOMS[q.room]) o[z] = { n: clamp(q.n | 0, 1, 3), kind: q.kind, room: q.room, hp: Number.isFinite(q.hp) ? clamp(q.hp, 0.1, 1) : 0.5 }; } return o; },
};
