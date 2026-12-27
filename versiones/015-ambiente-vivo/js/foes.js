// LOS DOCE DE LA CAMPAÑA. Cada enemigo: una ficha en KINDS y un método de IA con el mismo nombre en Enemy.prototype.
// El método devuelve la velocidad deseada, o null si él mismo controla su cuerpo ese instante.
Object.assign(KINDS, {
  // --- Vivos ---
  bandit:    { w: 12, h: 25, hp: 32, speed: 70, souls: 2, silver: 6, name: 'Bandido fronterizo', human: 1 },
  pistolero: { w: 11, h: 26, hp: 44, speed: 125, souls: 3, silver: 10, name: 'Pistolero', human: 1,
    guard: (e, n, o) => e.st === 'roll' && !o.blast && !o.eye ? { n: 0, clean: false } : { n, clean: true, head: !o.melee && !o.blast && o.y < e.y - e.h + 9 } },
  heavy:     { w: 20, h: 32, hp: 135, speed: 48, souls: 6, silver: 18, heavy: 1, name: 'Proscrito pesado', human: 1 },
  hunter:    { w: 12, h: 27, hp: 88, speed: 132, souls: 5, silver: 20, name: 'Cazarrecompensas', human: 1 },
  // --- Minas ---
  miner:     { w: 12, h: 24, hp: 46, speed: 58, souls: 3, silver: 5, undead: 1, name: 'Minero corrompido',
    onDie(e, o) { if (e.up || e.downT > 0 || o.melee || o.blast || o.exec || e.lastHead || (Game.camp && Camp.has('q_turno_paz'))) return true; e.hp = 1; e.go('down'); e.downT = 3; e.stun = 0; VFX.puff(e.x, e.y, 6); Sfx.play('die'); return false; } },
  digger:    { w: 16, h: 24, hp: 74, speed: 95, souls: 4, silver: 8, undead: 1, name: 'Excavador' },
  stalker:   { w: 18, h: 16, hp: 40, speed: 140, souls: 3, silver: 5, name: 'Acechador subterráneo', init(e) { e.cling = 0; } },
  experiment:{ w: 14, h: 32, hp: 92, speed: 60, souls: 5, silver: 9, name: 'Experimento fallido' },
  // --- Sobrenaturales ---
  damned:    { w: 13, h: 27, hp: 54, speed: 46, souls: 4, silver: 6, undead: 1, name: 'Condenado', onDie(e) { Game.later(0.55, () => Game.ghostBlast(e.x, e.y - 12)); return true; } },
  wraith:    { w: 14, h: 26, hp: 42, speed: 80, souls: 4, silver: 7, ghost: 1, fly: 1, name: 'Espectro fronterizo' },
  guardian:  { w: 22, h: 40, hp: 175, speed: 40, souls: 8, silver: 16, heavy: 1, name: 'Guardián consagrado',
    guard(e, n, o) { const front = o.dir && o.dir !== e.dir, up = e.st !== 'open' && e.stun <= 0; if (e.stun > 0 || e.st === 'open') return { n: n * 1.4, clean: true }; if (up && front && !o.blast) { if (!o.melee && !o.fine && !o.pierce) Game.bounce(e, o); return { n: o.fine || o.pierce ? n * 0.6 : 0, clean: !!(o.fine || o.pierce) }; } return { n, clean: true }; } },
  abom:      { w: 34, h: 34, hp: 230, speed: 44, souls: 10, silver: 20, heavy: 1, name: 'Abominación' },
});

Object.assign(Enemy.prototype, {
  // Dispara dos tiros y se agacha: agachado, las balas a la altura del pecho le pasan por encima. Recarga cada seis.
  bandit(dt, p, dx, dy, ad) {
    this.h = this.st === 'duck' || this.st === 'reload' ? 15 : 25; this.ammo ??= 6;
    if (this.st === 'aim') {
      if (this.t < 0.42) { this.aim = Math.atan2(p.y - 13 - (this.y - 17), dx); this.dir = dx > 0 ? 1 : -1; }
      if (this.t > 0.56 && !this.fired || this.t > 0.76) { this.throwShot(this.aim + rnd(-0.03, 0.03), 330, { kind: 'lead', dmg: 11, h: 17, d: 16 }); Sfx.play('eshot'); VFX.muzzle(this, this.aim, 17); this.ammo--; if (this.fired) { this.fired = false; this.go(this.ammo <= 0 ? 'reload' : 'duck'); } else this.fired = true; }
      return 0;
    }
    if (this.st === 'duck') { if (this.t > 0.85) { this.go('move'); this.cd = rnd(0.35, 0.9); } return 0; }
    if (this.st === 'reload') { if (this.t > 0.25 && Math.random() < dt * 5) Sfx.play('insert', 1); if (this.t > 1.5) { this.ammo = 6; this.go('move'); } return 0; }
    this.dir = dx > 0 ? 1 : -1; const sees = World.sees(this.x, this.y - 17, p.x, p.y - 13);
    if (ad < 26 && Math.abs(dy) < 24 && this.cd < 0.4) { this.go('windup'); return 0; }
    if (this.cd <= 0 && this.ground && sees && ad < 330) { this.go('aim'); this.fired = false; this.aim = Math.atan2(p.y - 13 - (this.y - 17), dx); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 395);
    const w = ad > 210 || !sees ? this.dir : ad < 80 ? -this.dir : 0; return w && this.edge(w) && this.ground && dy < 20 ? 0 : w * this.speed;
  },
  // Duelista: rueda para esquivar cuando le apuntas y contesta con una ráfaga de tres. Busca tu espalda.
  pistolero(dt, p, dx, dy, ad) {
    this.rollCd = (this.rollCd ?? 0) - dt;
    if (this.st === 'roll') { if (this.t > 0.32) { this.go('move'); this.cd = Math.min(this.cd, 0.15); } if (this.edge(Math.sign(this.vx)) && this.ground) this.vx = 0; return null; }
    if (this.st === 'aim') {
      if (this.t < 0.3) { this.aim = Math.atan2(p.y - 13 - (this.y - 18), dx); this.dir = dx > 0 ? 1 : -1; }
      const k = Math.floor((this.t - 0.4) / 0.11); if (this.t > 0.4 && k >= (this.n || 0) && k < 3) { this.n = k + 1; this.throwShot(this.aim + (k - 1) * 0.07, 380, { kind: 'lead', dmg: 10, h: 18, d: 18 }); Sfx.play('eshot'); VFX.muzzle(this, this.aim, 18); }
      if (this.t > 0.9) { this.go('move'); this.cd = rnd(0.9, 1.6); } return 0;
    }
    this.dir = dx > 0 ? 1 : -1; const danger = p.muzzle > 0 && World.sees(this.x, this.y - 16, p.x, p.y - 16) && Math.abs(Math.atan2(Math.sin(p.aim - Math.atan2(this.y - 14 - p.sy, -dx)), Math.cos(p.aim - Math.atan2(this.y - 14 - p.sy, -dx)))) < 0.3;
    if (danger && this.rollCd <= 0 && this.ground) { this.go('roll'); this.rollCd = 1.5; const s = ad < 110 ? this.dir : pick([-1, 1]); this.vx = s * 300; Sfx.play('dash'); return null; }
    if (this.cd <= 0 && this.ground && ad < 300 && World.sees(this.x, this.y - 18, p.x, p.y - 13)) { this.go('aim'); this.n = 0; this.aim = Math.atan2(p.y - 13 - (this.y - 18), dx); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 415); const w = ad > 190 ? this.dir : ad < 100 ? -this.dir : (Math.sin(Game.time * 1.7 + this.home) > 0 ? 1 : -1); return this.edge(w) && this.ground && dy < 20 ? 0 : w * this.speed;
  },
  // Chapa y barriga. De lejos lanza dinamita (se le puede devolver a tiros); de cerca, trabuco. No se inmuta.
  heavy(dt, p, dx, dy, ad) {
    if (this.st === 'throwUp') { if (this.t > 0.55) { const t = 0.85, vx = dx / t, vy = (dy - 10) / t - CFG.gravity * 0.6 * t / 2; this.throwShot(0, 0, { kind: 'dyn', vx: clamp(vx, -300, 300), vy, grav: 0.6, bounce: 0.4, fuse: 1.25, life: 9, h: 26, d: 0, noHit: true }); Sfx.play('whip'); this.go('open'); this.openFor = 0.7; } return 0; }
    if (this.st === 'swingUp') { if (this.t > 0.6) { for (let i = -2; i <= 2; i++) this.throwShot(this.aim + i * 0.13, 340, { kind: 'lead', dmg: 9, h: 19, d: 20, life: 0.42 }); Sfx.play('escopeta'); VFX.muzzle(this, this.aim, 19, 1.7); Game.shake(4); this.vx = -this.dir * 130; this.go('open'); this.openFor = 1.15; } else if (this.t < 0.4) this.aim = clamp(Math.atan2(p.y - 13 - (this.y - 19), Math.abs(dx)), -0.6, 0.6) * this.dir + (this.dir < 0 ? Math.PI : 0); return 0; }
    if (this.st === 'open') { if (this.t > this.openFor) { this.go('move'); this.cd = rnd(0.5, 1.1); } return 0; }
    this.dir = dx > 0 ? 1 : -1; if (this.cd <= 0 && this.ground) { if (ad < 120 && Math.abs(dy) < 50) { this.go('swingUp'); this.aim = this.dir < 0 ? Math.PI : 0; Sfx.play('warn'); return 0; } if (ad < 340) { this.go('throwUp'); Sfx.play('mecha'); return 0; } }
    this.climb(dx, dy, 380); return ad < 70 ? 0 : this.edge(this.dir) && this.ground && dy < 20 ? 0 : this.dir * this.speed;
  },
  // Te estudia: si abres el arma, se te echa encima. Su lazo te arrastra hasta él; un dash a tiempo lo corta.
  hunter(dt, p, dx, dy, ad) {
    if (this.st === 'lassoUp') { if (this.t < 0.42) { this.aim = Math.atan2(p.y - 14 - (this.y - 18), dx); this.dir = dx > 0 ? 1 : -1; } if (this.t > 0.6) { this.go('lasso'); this.rope = 0; Sfx.play('lazo'); } return 0; }
    if (this.st === 'lasso') {
      this.rope = Math.min(200, this.rope + 760 * dt); const rx = this.x + Math.cos(this.aim) * this.rope, ry = this.y - 18 + Math.sin(this.aim) * this.rope;
      if (!this.caught && p.dashT <= 0 && p.inv <= 0 && Math.hypot(rx - p.x, ry - (p.y - 13)) < 18) { this.caught = true; Sfx.play('thud'); }
      if (this.caught) { if (p.dashT > 0 || ad < 26 || this.t > 0.8) { this.caught = false; this.go(ad < 40 ? 'windup' : 'move'); this.cd = 1.2; } else { p.vx = -Math.sign(dx) * 300; p.vy = Math.min(p.vy, -20); p.roped = 0.05; } } else if (this.rope >= 200) { this.go('move'); this.cd = 1.4; } return 0;
    }
    if (this.st === 'windup') { if (this.t > 0.26) { this.go('lunge'); this.vx = this.dir * 330; this.hitDone = false; Sfx.play('whip'); } return 0; }
    if (this.st === 'lunge') { if (!this.hitDone) this.hitDone = this.meleeHit(16, 26); if (this.t > 0.2) this.go('rest'); return null; }
    if (this.st === 'rest') { if (this.t > 0.38) { this.go('move'); this.cd = rnd(0.3, 0.8); } return 0; }
    this.dir = dx > 0 ? 1 : -1; const busy = p.gun.state !== 'closed' || p.gun.loaded === 0;
    if (ad < 48 && Math.abs(dy) < 28 && this.ground && this.cd < 0.5) { this.go('windup'); Sfx.play('warn'); return 0; }
    if (this.cd <= 0 && ad > 70 && ad < 195 && Math.abs(dy) < 90 && this.ground && !busy && World.sees(this.x, this.y - 18, p.x, p.y - 13)) { this.go('lassoUp'); this.aim = Math.atan2(p.y - 14 - (this.y - 18), dx); Sfx.play('warn'); return 0; }
    if (p.muzzle > 0 && this.ground && ad < 200 && Math.random() < dt * 9) { this.vy = -330; this.ground = false; } this.climb(dx, dy, 420); return busy || ad > 150 || this.cd > 0.6 ? this.dir * this.speed * (busy ? 1.45 : 1) : ad < 90 ? -this.dir * this.speed * 0.7 : 0;
  },

  // Lanza el pico en arco. Si no lo rematas (cabeza, golpe, explosión), el turno continúa: se levanta una vez.
  miner(dt, p, dx, dy, ad) {
    if (this.st === 'down') { this.h = 8; this.downT -= dt; if (this.downT <= 0) { this.h = 24; this.up = true; this.hp = this.maxHp * 0.6; this.go('move'); this.cd = 0.8; Sfx.play('rise'); VFX.puff(this.x, this.y, 6); } return 0; }
    if (this.st === 'throwUp') { if (this.t > 0.5) { const t = clamp(ad / 210, 0.5, 1.05); this.throwShot(0, 0, { kind: 'pick', vx: dx / t, vy: (dy - 6) / t - CFG.gravity * 0.7 * t / 2, grav: 0.7, h: 26, d: 0, dmg: 13 }); Sfx.play('whip'); this.go('move'); this.cd = rnd(1.5, 2.6); this.noPick = 1; } return 0; }
    if (this.st === 'windup') { if (this.t > 0.42) { this.go('rest'); Sfx.play('whip'); this.vx = this.dir * 120; this.meleeHit(15, 34); } return 0; } if (this.st === 'rest') { if (this.t > 0.5) this.go('move'); return 0; }
    this.noPick = Math.max(0, (this.noPick || 0) - dt); this.dir = dx > 0 ? 1 : -1; if (ad < 34 && Math.abs(dy) < 26 && this.ground) { this.go('windup'); Sfx.play('warn'); return 0; }
    if (this.cd <= 0 && ad > 80 && ad < 290 && this.ground) { this.go('throwUp'); Sfx.play('warn'); return 0; } this.climb(dx, dy, 390); return this.dir * this.speed;
  },
  // Se hunde y persigue bajo tierra: sigue el surco de polvo y apártate antes de que rompa el suelo.
  digger(dt, p, dx, dy, ad) {
    const floor = () => SOLID[World.at(Math.floor(this.x / T), Math.floor((this.y + 2) / T))];
    if (this.st === 'digUp') { if (this.t > 0.4) { this.under = true; this.go('under'); Sfx.play('cava'); } return 0; }
    if (this.st === 'under') {
      if (Math.random() < dt * 45) FX.add(this.x + rnd(-8, 8), this.y - 1, rnd(-40, 40), rnd(-120, -30), 0.4, pick([PAL.earth[4], PAL.sand[2]]), 3, 420); this.dir = dx > 0 ? 1 : -1;
      if ((ad < 9 && Math.abs(dy) < 60) || this.t > 2.2) { this.go('burst'); this.vx = 0; Sfx.play('warn'); return 0; } return this.edge(this.dir, 4) ? 0 : this.dir * 200;
    }
    if (this.st === 'burst') { if (Math.random() < dt * 90) FX.add(this.x + rnd(-12, 12), this.y, rnd(-50, 50), rnd(-190, -70), 0.5, pick([PAL.earth[4], PAL.sand[2]]), 3, 420); if (this.t > 0.42) { this.under = false; this.vy = -290; this.ground = false; VFX.slam(this); Sfx.play('slam'); Game.shake(4); if (ad < 27 && dy < 6 && dy > -52) { p.hurt(18, this.x); p.vy = -260; } this.go('open'); } return 0; }
    if (this.st === 'open') { if (this.t > 1.25) { this.go('move'); this.cd = rnd(0.6, 1.4); } return 0; }
    if (this.st === 'windup') { const k = this.t > 0.52 ? 2 : this.t > 0.28 ? 1 : 0; if (k > (this.n || 0)) { this.n = k; this.vx = this.dir * 200; Sfx.play('whip'); this.meleeHit(10, 32); } if (this.t > 0.8) this.go('move'); return this.t > 0.28 ? null : 0; }
    this.dir = dx > 0 ? 1 : -1; if (ad < 36 && Math.abs(dy) < 24 && this.ground) { this.go('windup'); this.n = 0; Sfx.play('warn'); return 0; } if (this.cd <= 0 && this.ground && floor() && ad < 320 && Math.abs(dy) < 40) { this.go('digUp'); return 0; } this.climb(dx, dy, 380); return this.dir * this.speed;
  },
  // Vive en el techo. Repta hasta quedar sobre ti y se deja caer. En el suelo es rápido y frágil, y vuelve a subir.
  stalker(dt, p, dx, dy, ad) {
    const up = () => { const c = Math.floor(this.x / T); for (let r = Math.floor((this.y - 17) / T), n = 0; n < 13; r--, n++) if (SOLID[World.at(c, r)]) return (r + 1) * T; return null; };
    if (this.st === 'hang') {
      this.noGrav = true; this.vy = 0; const c = up(); if (c === null || c < this.y - 40) { this.go('drop'); return 0; } this.y = c + 16; this.dir = dx > 0 ? 1 : -1;
      if (ad < 13 && dy > 10) { this.go('dropUp'); Sfx.play('warn'); return 0; } return ad < 10 ? 0 : this.dir * 105;
    }
    if (this.st === 'dropUp') { this.noGrav = true; this.vy = 0; if (this.t > 0.24) { this.go('drop'); this.vy = 330; this.hitDone = false; Sfx.play('whip'); } return 0; }
    if (this.st === 'drop') { if (!this.hitDone && ad < 17 && Math.abs(p.y - 12 - this.y) < 22) this.hitDone = p.hurt(16, this.x); if (this.ground) { this.go('move'); this.cling = rnd(1.8, 3); } return 0; }
    if (this.st === 'climb') { this.noGrav = true; this.vy = -330; if (this.vy >= 0 || this.t > 0.9) this.go('drop'); const c = up(); if (c !== null && this.y - 16 <= c + 8) this.go('hang'); return 0; }
    if (this.st === 'windup') { if (this.t > 0.26) { this.go('lunge'); this.vx = this.dir * 300; this.vy = -170; this.ground = false; this.hitDone = false; Sfx.play('whip'); } return 0; } if (this.st === 'lunge') { if (!this.hitDone && ad < 20 && Math.abs(dy) < 26) this.hitDone = p.hurt(12, this.x); if (this.t > 0.35 && this.ground) this.go('move'); return null; }
    this.dir = dx > 0 ? 1 : -1; this.cling -= dt; if (this.cling <= 0 && this.ground && up() !== null) { this.go('climb'); this.vy = -330; return 0; } if (ad < 70 && Math.abs(dy) < 30 && this.ground && this.cd <= 0) { this.go('windup'); this.cd = 1; Sfx.play('warn'); return 0; } this.climb(dx, dy, 400); return this.dir * this.speed;
  },
  // Nada de lo que hace sigue una lógica: parpadea a otro sitio, estalla en esquirlas, grita o embiste.
  experiment(dt, p, dx, dy, ad) {
    if (this.st === 'blink') { if (this.t > 0.3) { for (let i = 0; i < 12; i++) { const nx = p.x + rnd(-150, 150), c = Math.floor(nx / T); let r = Math.floor(p.y / T) - 3; for (let k = 0; k < 7; k++, r++) if (SOLID[World.at(c, r)] && !SOLID[World.at(c, r - 1)] && !SOLID[World.at(c, r - 2)] && Math.abs(nx - p.x) > 45 && c > 2 && c < MW - 2) { VFX.vanish(this); this.x = nx; this.y = r * T; this.vx = 0; VFX.vanish(this); i = 99; break; } } Sfx.play('parpadeo'); this.go('move'); this.cd = rnd(0.1, 0.5); } return 0; }
    if (this.st === 'castUp') { if (this.t > 0.6) { const n = 9, o = rnd(0, 1); for (let i = 0; i < n; i++) this.throwShot(o + i * TAU_G / n, 150, { h: 20, d: 14, dmg: 11, life: 2 }); Sfx.play('eshot'); this.go('open'); this.openFor = 0.55; } return 0; }
    if (this.st === 'chargeUp') { if (this.t > 0.45) { this.go('charge'); this.vx = this.dir * 330; this.hitDone = false; Sfx.play('grito'); } return 0; } if (this.st === 'charge') { this.vx = this.dir * 330; if (!this.hitDone) this.hitDone = this.meleeHit(15, 22, 32); if (this.t > 0.42 || this.bumped) { this.go('open'); this.openFor = this.bumped ? 1.3 : 0.5; } return null; }
    if (this.st === 'scream') { if (this.t > 0.5 && !this.hitDone) { this.hitDone = true; Sfx.play('grito'); VFX.ringOut(this.x, this.y - 18, 130, PAL.violet[4]); if (Math.hypot(dx, dy) < 130) { p.vx = Math.sign(dx) * 360; p.vy = -190; Eye.v = Math.max(0, Eye.v - 12); } for (const b of Game.shots) if (b.mine) b.life = 0; } if (this.t > 0.8) { this.go('move'); this.cd = 0.4; } return 0; }
    if (this.st === 'open') { if (this.t > this.openFor) { this.go('move'); this.cd = rnd(0.3, 1); } return 0; }
    this.dir = dx > 0 ? 1 : -1; if (this.cd <= 0 && this.ground && ad < 330) { this.go(pick(ad < 90 ? ['blink', 'scream', 'chargeUp', 'castUp'] : ['blink', 'blink', 'castUp', 'chargeUp'])); this.hitDone = false; Sfx.play('warn'); return 0; } this.climb(dx, dy, 390); return Math.sin(Game.time * 3 + this.home) > -0.3 ? this.dir * this.speed : -this.dir * this.speed;
  },

  // Arrastra su condena: una bola de hierro que barre medio círculo. Al caer deja un fuego azul que estalla.
  damned(dt, p, dx, dy, ad) {
    if (this.st === 'swingUp') { if (this.t > 0.55) { this.go('swing'); this.hitDone = false; Sfx.play('cadena'); } return 0; }
    if (this.st === 'swing') { const a = -2.5 + this.t / 0.34 * 3, bx = this.x + this.dir * (Math.cos(a) * 72), by = this.y - 16 + Math.sin(a) * 60; this.ball = { x: bx, y: Math.min(by, this.y - 4) }; if (!this.hitDone && Math.hypot(bx - p.x, by - (p.y - 13)) < 20) this.hitDone = p.hurt(18, this.x); if (this.t > 0.34) { VFX.puff(bx, this.y, 5); Sfx.play('thud'); this.go('open'); } return 0; }
    if (this.st === 'open') { if (this.t > 0.85) { this.ball = null; this.go('move'); this.cd = rnd(0.4, 1.1); } return 0; } this.dir = dx > 0 ? 1 : -1; if (this.cd <= 0 && ad < 82 && Math.abs(dy) < 60 && this.ground) { this.go('swingUp'); Sfx.play('warn'); return 0; } this.climb(dx, dy, 370); return ad < 50 ? 0 : this.dir * this.speed;
  },
  // Las balas lo atraviesan salvo cuando ataca... o cuando lo miras con el Ojo Muerto.
  wraith(dt, p, dx, dy, ad) {
    this.noGrav = true; this.skipMove = true; const t = Game.time + this.home, fly = (tx, ty, v) => { const ax = tx - this.x, ay = ty - this.y, d = Math.hypot(ax, ay) || 1; this.vx += (ax / d * v - this.vx) * Math.min(1, dt * 2.4); this.vy += (ay / d * v - this.vy) * Math.min(1, dt * 2.4); };
    if (this.st === 'chargeUp') { this.solid = true; this.vx *= 0.93; this.vy *= 0.93; this.dir = dx > 0 ? 1 : -1; if (this.t > 0.55) { const d = Math.hypot(dx, p.y - 2 - this.y) || 1; this.vx = dx / d * 330; this.vy = (p.y - 2 - this.y) / d * 330; this.go('charge'); this.hitDone = false; Sfx.play('grito'); } }
    else if (this.st === 'charge') { this.solid = true; if (!this.hitDone && ad < 17 && Math.abs(dy) < 28) this.hitDone = p.hurt(14, this.x); if (this.t > 0.6) { this.go('open'); } }
    else if (this.st === 'open') { this.solid = true; this.vx *= 0.96; this.vy *= 0.96; if (this.t > 0.8) { this.solid = false; this.go('move'); this.cd = rnd(1, 2); } }
    else { this.solid = false; this.dir = dx > 0 ? 1 : -1; fly(p.x + Math.cos(t * 0.9) * 120, p.y - 38 + Math.sin(t * 1.3) * 34, this.speed * 1.5); if (this.cd <= 0 && Math.hypot(dx, dy) < 210) { this.go('chargeUp'); Sfx.play('warn'); } }
    this.x = clamp(this.x + this.vx * dt, 20, WORLD_W - 20); this.y = clamp(this.y + this.vy * dt, 34, WORLD_H - 50); return null;
  },
  // Su aureola devuelve las balas de frente. Rodéalo, usa balas finas o espera a que clave la maza.
  guardian(dt, p, dx, dy, ad) {
    if (this.st === 'slamUp') { if (this.t > 0.7) { Sfx.play('slam'); Sfx.play('bell'); Game.shake(6); VFX.slam(this); if (ad < 50 && Math.abs(dy) < 34) p.hurt(22, this.x); for (const s of [-1, 1]) Game.shots.push({ wave: true, x: this.x + s * 18, y: this.y - 5, vx: s * 210, vy: 0, life: 0.9, dmg: 15 }); this.go('open'); this.openFor = 1.5; } return 0; }
    if (this.st === 'castUp') { if (this.t > 0.5 && !this.hitDone) { this.hitDone = true; for (const k of [0, 1, 2]) Game.pillar(p.x + (k - 1) * 46 + p.vx * 0.25, p.y, 0.55 + k * 0.16); } if (this.t > 1.1) { this.go('move'); this.cd = rnd(1.2, 2); } return 0; }
    if (this.st === 'open') { if (this.t > this.openFor) { this.go('move'); this.cd = rnd(0.5, 1.1); } return 0; } const face = dx > 0 ? 1 : -1; if (face !== this.dir) { this.turn += dt; if (this.turn > 0.55) { this.dir = face; this.turn = 0; } return 0; } this.turn = 0;
    if (this.cd <= 0 && this.ground) { if (ad < 66 && Math.abs(dy) < 40) { this.go('slamUp'); Sfx.play('warn'); return 0; } if (ad < 320) { this.go('castUp'); this.hitDone = false; Sfx.play('coro'); return 0; } } this.climb(dx, dy, 380); return this.edge(this.dir) && dy < 20 ? 0 : this.dir * this.speed;
  },
  // Encadena tres ataques: salto aplastante, vómito en abanico y púas que corren por el suelo. Queda abierta al terminar.
  abom(dt, p, dx, dy, ad) {
    if (this.st === 'leapUp') { if (this.t > 0.5) { this.go('leap'); this.vy = -390; this.vx = clamp(dx / 0.78, -280, 280); this.ground = false; Sfx.play('grito'); } return 0; }
    if (this.st === 'leap') { if (this.ground && this.t > 0.15) { VFX.slam(this); Sfx.play('slam'); Game.shake(7); if (ad < 44 && Math.abs(dy) < 30) p.hurt(20, this.x); this.vx = 0; this.next(); } return null; }
    if (this.st === 'throwUp') { if (this.t > 0.45) { for (let i = 0; i < 4; i++) { const t = 0.7 + i * 0.12; this.throwShot(0, 0, { kind: 'acid', vx: clamp(dx, -260, 260) / t + (i - 1.5) * 34, vy: dy / t - CFG.gravity * 0.6 * t / 2, grav: 0.6, h: 24, d: 0, dmg: 12 }); } Sfx.play('escupe'); this.next(); } return 0; }
    if (this.st === 'castUp') { if (this.t > 0.45) { for (let i = 1; i <= 7; i++) Game.spike(this.x + this.dir * (18 + i * 27), this.y, 0.12 * i); Sfx.play('cava'); this.next(); } return 0; }
    if (this.st === 'open') { if (this.t > 1.7) { this.go('move'); this.cd = 0.5; this.chainN = 0; } return 0; }
    this.dir = dx > 0 ? 1 : -1; if (this.cd <= 0 && this.ground && ad < 330) { this.chainN = this.chainN || 0; this.go(['leapUp', 'throwUp', 'castUp'][(this.chainN + (this.home | 0)) % 3]); Sfx.play('warn'); return 0; } this.climb(dx, dy, 390); return this.dir * this.speed;
  },
  next() { this.chainN = (this.chainN || 0) + 1; if (this.chainN >= 3) this.go('open'); else { this.go('move'); this.cd = 0.35; } },
});
const TAU_G = Math.PI * 2;
KINDS.abom.guard = (e, n, o) => ({ n: e.st === 'open' ? n * 1.5 : n, clean: true, head: false });
KINDS.stalker.init = e => { e.cling = 0; };
