// LOS TRES JEFES. Mismo contrato que los enemigos; además: fases, presentación y salida en BOSSES.
Object.assign(KINDS, {
  cuervo:   { w: 13, h: 28, hp: 1100, speed: 135, souls: 14, silver: 150, heavy: 1, boss: 1, human: 1, name: 'Abel Cuervo',
    guard(e, n, o) { if (e.st === 'roll' && !o.eye) return { n: 0, clean: false }; if (e.st === 'duel') return e.duelHit(n, o); const open = e.st === 'reload' || e.stun > 0; return { n: open ? n * 1.6 : n, clean: true, head: !o.melee && !o.blast && o.y < e.y - e.h + 9 }; } },
  horror:   { w: 62, h: 58, hp: 1700, speed: 0, souls: 20, silver: 220, heavy: 1, boss: 1, big: 1, name: 'El Turno',
    guard(e, n, o) { const open = e.st === 'open' || e.stun > 0; if (e.st === 'dive' || e.st === 'gone') return { n: 0, clean: false }; return { n: open ? n * 1.7 : n * 0.45, clean: open || !!o.fine || !!o.pierce, head: false }; } },
  custodio: { w: 34, h: 74, hp: 2700, speed: 60, souls: 26, silver: 0, heavy: 1, boss: 1, big: 1, fly: 1, name: 'El Custodio',
    guard(e, n, o) { const bell = !o.melee && !o.blast && o.y < e.y - e.h + 22; if (bell && e.st === 'tollUp') { e.stun = 2.2; e.go('move'); Sfx.play('bell'); Game.style('stop', 40); VFX.word('¡CRAC!', e.x, e.y - e.h, true); Game.shake(7); return { n: n * 2, clean: true }; } return { n: e.stun > 0 || e.st === 'open' ? n * 1.6 : bell ? n * 1.3 : n * 0.8, clean: true }; } },
});
const BOSSES = {
  cuervo: { sub: 'La primera tumba', theme: 'jefe1', flag: 'jefe_cuervo', intro: 'cuervo_intro', out: 'cuervo_fin' },
  horror: { sub: 'Ciento trece hombres que no fichan la salida', theme: 'jefe2', flag: 'jefe_horror', intro: 'horror_intro', out: 'horror_fin' },
  custodio: { sub: 'El santo que apunta las fechas', theme: 'jefe3', flag: 'jefe_custodio', intro: 'custodio_intro', out: 'custodio_fin' },
};
Object.assign(Enemy.prototype, {
  phaseUp(at) { // devuelve true una vez por umbral de vida
    this.phase ??= 1; if (this.phase <= at.length && this.hp <= this.maxHp * at[this.phase - 1]) { this.phase++; return true; } return false;
  },
  // EL PISTOLERO. Tiene tu mismo tambor: seis tiros y a recargar. Cuéntaselos. Al 55 % propone un duelo.
  cuervo(dt, p, dx, dy, ad) {
    this.ammo ??= 6; this.rollCd = (this.rollCd ?? 0) - dt; const ph2 = this.phase > 1, L = 17 * 16;
    if (this.phaseUp([0.55])) { this.go('duel'); this.duelAt = rnd(1.5, 3); this.duelDone = false; this.vx = 0; Game.shots = []; p.vx = 0; Sfx.play('viento'); Game.banner('DUELO', 'No dispares hasta que suene la campana'); return 0; }
    if (this.st === 'duel') {
      this.dir = dx > 0 ? 1 : -1; p.duel = 0.05; if (this.t > this.duelAt && !this.rang) { this.rang = true; Sfx.play('bell'); VFX.word('¡AHORA!', this.x - dx / -2, Math.min(this.y, p.y) - 60, true); VFX.concentrate(this.x, this.y - 18, 0.3); }
      if (this.t > this.duelAt + 0.62) { if (!this.duelDone) { this.aim = Math.atan2(p.y - 14 - (this.y - 18), dx); for (const k of [-0.05, 0.05]) this.throwShot(this.aim + k, 620, { kind: 'lead', dmg: 20, h: 18, d: 18 }); Sfx.play('escopeta'); } this.go('move'); this.cd = 0.8; this.ammo = 6; } return 0;
    }
    if (this.st === 'roll') { if (this.t > 0.34) { this.go('move'); this.cd = Math.min(this.cd, 0.1); } if (ph2 && Math.random() < dt * 40) VFX.ghost(this); return null; }
    if (this.st === 'reload') { this.vx *= 0.9; const n = Math.floor((this.t - 0.3) / 0.2); if (n > this.ammo && this.ammo < 6) { this.ammo++; Sfx.play('insert', this.ammo); } if (this.t > (ph2 ? 1.5 : 1.8)) { this.ammo = 6; Sfx.play('closed'); this.go('move'); this.cd = 0.3; } return 0; }
    if (this.st === 'aim') { // tiro certero: línea larga, sale recto y muy rápido
      if (this.t < 0.45) { this.aim = Math.atan2(p.y - 13 - (this.y - 18), dx); this.dir = dx > 0 ? 1 : -1; } if (this.t > 0.66) { this.throwShot(this.aim, 560, { kind: 'lead', dmg: 17, h: 18, d: 18 }); Sfx.play('fine'); VFX.muzzle(this, this.aim, 18, 1.3); this.ammo--; this.vx -= Math.cos(this.aim) * 90; this.go('move'); this.cd = rnd(0.25, 0.6); } return 0; }
    if (this.st === 'castUp') { // abanico
      if (this.t < 0.3) { this.aim = Math.atan2(p.y - 13 - (this.y - 18), dx); this.dir = dx > 0 ? 1 : -1; } const k = Math.floor((this.t - 0.42) / 0.085); if (k >= (this.n || 0) && this.t > 0.42 && this.ammo > 0) { this.n = k + 1; const s = (this.n % 2 ? 1 : -1) * Math.ceil(this.n / 2) * 0.1; this.throwShot(this.aim + s, 360, { kind: 'lead', dmg: 11, h: 18, d: 18 }); if (ph2) this.throwShot(this.aim - s * 1.6, 300, { kind: 'lead', dmg: 11, h: 18, d: 18 }); Sfx.play('eshot'); VFX.muzzle(this, this.aim, 18); this.ammo--; } if (this.t > 0.42 && this.ammo <= 0 || this.t > 1) { this.go('move'); this.cd = 0.3; } return 0; }
    if (this.st === 'leapUp') { if (this.t > 0.2) { this.vy = -430; this.vx = Math.sign(dx) * clamp(ad, 90, 260); this.ground = false; this.go('leap'); this.n = 0; } return 0; }
    if (this.st === 'leap') { // pasa por encima disparando hacia abajo
      this.dir = dx > 0 ? 1 : -1; if (this.vy > -160 && this.n < 3 && this.t > 0.2 + this.n * 0.13 && this.ammo > 0) { this.n++; this.aim = Math.atan2(p.y - 10 - (this.y - 18), dx); this.throwShot(this.aim, 400, { kind: 'lead', dmg: 12, h: 18, d: 16 }); Sfx.play('eshot'); VFX.muzzle(this, this.aim, 18); this.ammo--; } if (this.ground && this.t > 0.2) { this.go('move'); this.cd = 0.25; } return null; }
    if (this.st === 'windup') { if (this.t > 0.24) { this.go('lunge'); this.vx = this.dir * 350; this.hitDone = false; Sfx.play('whip'); } return 0; } if (this.st === 'lunge') { if (!this.hitDone) this.hitDone = this.meleeHit(16, 28); if (this.t > 0.2) { this.go('move'); this.cd = 0.3; } return null; }
    this.dir = dx > 0 ? 1 : -1; if (this.ammo <= 0 && this.ground) { this.go('reload'); this.ammo = 0; VFX.word('¡CLIC!', this.x, this.y - 32); Sfx.play('dry'); return 0; }
    if (p.muzzle > 0 && this.rollCd <= 0 && this.ground && ad < 330 && Math.random() < 0.55) { this.go('roll'); this.rollCd = ph2 ? 1.3 : 2; this.vx = (this.x < 6 * T ? 1 : this.x > WORLD_W - 6 * T ? -1 : pick([-1, 1])) * 330; Sfx.play('dash'); return null; }
    if (ad < 44 && Math.abs(dy) < 28 && this.cd < 0.3 && this.ground) { this.go('windup'); Sfx.play('warn'); return 0; }
    if (this.cd <= 0 && this.ground) { const o = dy < -50 ? ['leapUp', 'aim'] : ph2 ? ['aim', 'castUp', 'leapUp', 'castUp'] : ['aim', 'aim', 'castUp', 'leapUp']; this.go(Habitos.elige(o, q => Habitos.peso(q, null, ad))); this.n = 0; this.aim = Math.atan2(p.y - 13 - (this.y - 18), dx); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 420); return ad > L * 0.7 ? this.dir * this.speed : ad < 110 ? -this.dir * this.speed * (this.x < 5 * T || this.x > WORLD_W - 5 * T ? -1 : 1) : 0;
  },
  duelHit(n, o) { const p = Game.player; if (!this.rang) { this.duelDone = true; this.go('move'); this.cd = 0; this.ammo = 6; this.throwShot(Math.atan2(p.y - 14 - (this.y - 18), p.x - this.x), 640, { kind: 'lead', dmg: 18, h: 18, d: 18 }); Game.toast('Demasiado pronto', 'Cuervo también tiene oído'); return { n: 0, clean: false }; } this.duelDone = true; this.stun = 2.6; this.go('move'); Game.freeze(0.2); Game.shake(8); VFX.concentrate(this.x, this.y - 18, 0.4, PAL.crimson[3]); Eye.v = CFG.eye.max; Game.toast('Más rápido que el muerto', 'Ojo Muerto al máximo'); return { n: 95, clean: true, head: true }; },

  // EL HORROR DE LAS ENTRAÑAS. Una masa de mineros fundidos. Solo es blanda cuando abre el costillar para respirar.
  horror(dt, p, dx, dy, ad) {
    const gone = this.st === 'gone'; if (this.phaseUp([0.66, 0.33])) { this.go('roar'); Sfx.play('grito'); Game.shake(10); Game.toast(this.phase === 2 ? 'El turno se despierta' : 'La veta se desborda', this.phase === 2 ? 'Los que cayeron vuelven al tajo' : 'El suelo quema: busca las pasarelas'); return 0; }
    this.under = gone; this.vx = 0; const add = () => Game.enemies.filter(e => e.minion).length;
    if (this.st === 'roar') { if (this.t > 1.1) { if (this.phase === 2) for (const s of [-1, 1]) Game.enemies.push(new Enemy('miner', clamp(p.x + s * 130, 5 * T, WORLD_W - 5 * T), this.y, { alert: true, minion: true, up: true, hp: 26 })); if (this.phase === 3) World.flood = 0.01; this.go('move'); this.cd = 0.4; } return 0; }
    if (this.st === 'open') { if (this.t > (this.phase === 3 ? 2 : 2.5)) { this.go('move'); this.cd = 0.5; } return 0; }
    if (this.st === 'slamUp') { this.arm = p.x; if (this.t > 0.62) { const x = clamp(this.tx, this.x - 210, this.x + 210); VFX.slamAt(x, this.y); Sfx.play('slam'); Game.shake(8); if (Math.abs(p.x - x) < 34 && p.y > this.y - 46) p.hurt(20, x); for (const s of [-1, 1]) Game.shots.push({ wave: true, x: x + s * 14, y: this.y - 5, vx: s * 190, vy: 0, life: 0.9, dmg: 14 }); this.n = (this.n || 0) + 1; if (this.n < this.phase) { this.t = 0.12; this.tx = p.x; } else { this.go('open'); } } else if (this.t < 0.36) this.tx = p.x; return 0; }
    if (this.st === 'throwUp') { const k = Math.floor((this.t - 0.45) / 0.16); if (this.t > 0.45 && k >= (this.n || 0)) { this.n = k + 1; const t = rnd(0.8, 1.15); this.throwShot(0, 0, { kind: 'acid', vx: (dx + rnd(-60, 60)) / t, vy: (dy + 46) / t - CFG.gravity * 0.6 * t / 2, grav: 0.6, h: 52, d: 0, dmg: 13 }); Sfx.play('escupe'); } if (this.t > 0.45 + 0.16 * (4 + this.phase * 2)) this.go('move'), this.cd = 0.6; return 0; }
    if (this.st === 'castUp') { if (this.t > 0.6) { const s = dx > 0 ? 1 : -1; for (let i = 1; i <= 13; i++) for (const q of this.phase > 1 ? [1, -1] : [1]) Game.spike(this.x + q * s * (34 + i * 28), this.y, 0.085 * i); Sfx.play('cava'); this.go('move'); this.cd = 1.1; } return 0; }
    if (this.st === 'dive') { if (this.t > 0.8) { this.go('gone'); this.tx = pick([22, 36, 48, 60, 74].map(c => c * T).filter(x => Math.abs(x - this.x) > 120)); } return 0; }
    if (gone) { this.x = approach(this.x, this.tx, 330 * dt); if (Math.random() < dt * 60) FX.add(this.x + rnd(-26, 26), this.y, rnd(-50, 50), rnd(-170, -40), 0.5, pick([PAL.violet[3], PAL.earth[4]]), 3, 400); if (this.x === this.tx) { this.wait = (this.wait || 0) + dt; if (this.wait > 0.5) { this.wait = 0; this.under = false; this.go('rise'); Sfx.play('slam'); Game.shake(8); VFX.slamAt(this.x, this.y); if (Math.abs(p.x - this.x) < 46 && p.y > this.y - 60) p.hurt(20, this.x); } } return 0; }
    if (this.st === 'rise') { if (this.t > 0.6) { this.go('move'); this.cd = 0.3; } return 0; }
    this.dir = dx > 0 ? 1 : -1; if (this.cd <= 0) { const o = ad > 260 ? ['dive', 'castUp', 'throwUp'] : ad < 60 ? ['slamUp', 'dive'] : ['slamUp', 'throwUp', 'castUp', 'slamUp', 'dive']; const sel = () => Habitos.elige(o, q => Habitos.peso(q, null, ad)); let c = sel(); if (c === this.lastSt) c = sel(); this.lastSt = c; this.go(c); this.n = 0; this.tx = p.x; Sfx.play('warn'); if (this.phase > 1 && add() < 1 && Math.random() < 0.3) Game.enemies.push(new Enemy('miner', clamp(p.x + pick([-1, 1]) * 150, 5 * T, WORLD_W - 5 * T), this.y, { alert: true, minion: true, up: true, hp: 26 })); } return 0;
  },

  // EL CUSTODIO. Santo de piedra con una campana por cabeza. Cuando la va a tañer, dispárale a la campana.
  custodio(dt, p, dx, dy, ad) {
    this.noGrav = true; this.skipMove = true; const base = (Rooms.gap(World.room, { side: 'L', n: 0 }).floor) * T, t = Game.time; this.lift ??= 0; this.y = base - this.lift; const hover = v => { this.lift = approach(this.lift, v, 90 * dt); };
    if (this.phaseUp([0.7, 0.35])) { this.go('fase'); Game.shots = []; Sfx.play('coro'); Sfx.play('bell'); Game.shake(9); Game.banner(this.phase === 2 ? 'VIGILIA' : 'AMANECER', this.phase === 2 ? 'La nave se queda sin suelo: mira con el Ojo' : 'La luz también quema'); return null; }
    if (this.st === 'fase') { hover(40); if (this.t > 1.5) { this.go('move'); this.cd = 0.3; } return null; } if (this.stun > 0) { hover(0); return null; }
    if (this.st === 'tollUp') { hover(46); if (this.t > 1.15) { Sfx.play('bell'); Game.shake(6); VFX.ringOut(this.x, this.y - 62, 520, PAL.ember[4]); const n = 10 + this.phase * 3; for (let i = 0; i < n; i++) this.throwShot(i * TAU_G / n + this.t, 165, { kind: 'holy', h: 62, d: 20, dmg: 13, life: 3.4 }); this.go('move'); this.cd = 0.9; } return null; }
    if (this.st === 'castUp') { hover(22); const k = Math.floor((this.t - 0.4) / 0.24); if (this.t > 0.4 && k >= (this.n || 0)) { this.n = k + 1; Game.pillar(p.x + p.vx * 0.35 * (this.n % 2), base, 0.62); Sfx.play('soul', this.n); } if (this.n > 3 + this.phase * 2) { this.go('open'); this.n = 0; } return null; }
    if (this.st === 'open') { hover(0); if (this.t > 1.35) { this.go('move'); this.cd = 0.4; } return null; }
    if (this.st === 'chargeUp') { hover(4); this.dir = dx > 0 ? 1 : -1; if (this.t > 0.6) { this.go('charge'); this.hitDone = false; Sfx.play('whip'); } return null; }
    if (this.st === 'charge') { this.x += this.dir * 430 * dt; hover(4); if (Math.random() < dt * 60) FX.add(this.x, base - rnd(0, 60), -this.dir * 50, rnd(-40, 0), 0.4, PAL.ember[4], 2, 0); if (!this.hitDone && ad < 40 && p.y > this.y - 66) this.hitDone = p.hurt(21, this.x); if (this.t > 0.75 || this.x < 5 * T || this.x > WORLD_W - 5 * T) { this.x = clamp(this.x, 5 * T, WORLD_W - 5 * T); this.go('open'); } return null; }
    if (this.st === 'swingUp') { hover(10); if (this.t > 0.55) { this.go('swing'); this.hitDone = false; Sfx.play('cadena'); } return null; } // incensario: arco amplio
    if (this.st === 'swing') { const a = -0.3 + this.t / 0.6 * Math.PI * 1.1, R0 = 112, bx = this.x - this.dir * Math.cos(a) * R0, by = this.y - 34 + Math.sin(a) * 62; this.ball = { x: bx, y: Math.min(by, base - 6) }; if (Math.random() < dt * 60) FX.add(bx, by, rnd(-20, 20), rnd(-40, 0), 0.6, PAL.ember[3], 3, -30); if (!this.hitDone && Math.hypot(bx - p.x, by - (p.y - 13)) < 24) this.hitDone = p.hurt(18, this.x); if (this.t > 0.6) { this.ball = null; this.go('move'); this.cd = 0.35; } return null; }
    if (this.st === 'summon') { hover(40); if (this.t > 0.7) { for (const s of [-1, 1]) if (Game.enemies.filter(e => e.minion).length < 3) Game.enemies.push(new Enemy(this.phase > 2 ? 'wraith' : 'damned', clamp(p.x + s * 150, 6 * T, WORLD_W - 6 * T), base - (this.phase > 2 ? 60 : 0), { alert: true, minion: true, hp: 30 })); this.go('move'); this.cd = 1.4; } return null; }
    this.dir = dx > 0 ? 1 : -1; hover(18 + Math.sin(t * 2) * 8); const want = clamp(dx, -1, 1) * (ad > 170 ? 90 : ad < 70 ? -70 : 0); this.vx += (want - this.vx) * Math.min(1, dt * 2); this.x = clamp(this.x + this.vx * dt, 5 * T, WORLD_W - 5 * T);
    if (this.cd <= 0) { const o = ad < 125 ? ['swingUp', 'chargeUp', 'tollUp', 'castUp'] : ['castUp', 'chargeUp', 'tollUp', 'castUp']; if (this.phase > 1) o.push('tollUp', 'summon'); const sel = () => Habitos.elige(o, q => Habitos.peso(q, null, ad)); let c = sel(); if (c === this.lastSt) c = sel(); this.lastSt = c; this.go(c); this.n = 0; Sfx.play(c === 'tollUp' ? 'coro' : 'warn'); } return null;
  },
});
