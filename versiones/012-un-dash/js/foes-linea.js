// LA PLANTILLA DE LA COMPAÑÍA: guarda, fogonero y escribiente. Y el buitre, que es autónomo. Mismo contrato que foes.js
Object.assign(KINDS, {
  guarda:     { w: 12, h: 27, hp: 42, speed: 84, souls: 2, silver: 6, name: 'Guarda jurado', human: 1 },
  fogonero:   { w: 18, h: 32, hp: 118, speed: 56, souls: 5, silver: 8, heavy: 1, undead: 1, name: 'Fogonero' },
  escribiente: { w: 12, h: 26, hp: 48, speed: 62, souls: 3, silver: 9, name: 'Escribiente', undead: 1 },
  buitre:     { w: 18, h: 14, hp: 26, speed: 130, souls: 2, silver: 0, fly: 1, name: 'Buitre de la linde' },
});
Object.assign(Enemy.prototype, {
  // Carabina a media distancia y porra de cerca. El primero que te ve toca el silbato: los demás dejan de estar distraídos
  guarda(dt, p, dx, dy, ad) {
    if (!this.blew) { this.blew = true; if (Math.random() < 0.6) { Sfx.play('silbato'); VFX.word('¡PIII!', this.x, this.y - 36); for (const e of Game.enemies) if (e.kind === 'guarda' && Math.abs(e.x - this.x) < 330) { e.alert = true; e.blew = true; } } }
    if (this.st === 'aim') { if (this.t < 0.5) { this.aim = Math.atan2(p.y - 13 - (this.y - 18), dx); this.dir = dx > 0 ? 1 : -1; } if (this.t > 0.68) { this.throwShot(this.aim, 380, { kind: 'lead', dmg: 12, h: 18, d: 18 }); Sfx.play('eshot'); VFX.muzzle(this, this.aim, 18); this.vx -= Math.cos(this.aim) * 60; this.go('rest'); this.cd = rnd(1.3, 2.2); } return 0; }
    if (this.st === 'windup') { if (this.t > 0.34) { this.go('lunge'); this.vx = this.dir * 210; Sfx.play('whip'); this.hitDone = false; } return 0; }
    if (this.st === 'lunge') { if (!this.hitDone) this.hitDone = this.meleeHit(11, 27); if (this.t > 0.22) this.go('rest'); return null; }
    if (this.st === 'rest') { if (this.t > 0.4) this.go('move'); return 0; }
    this.dir = dx > 0 ? 1 : -1; if (ad < 34 && Math.abs(dy) < 24 && this.ground && this.cd < 0.8) { this.go('windup'); Sfx.play('warn'); return 0; }
    if (this.cd <= 0 && ad < 300 && this.ground && World.sees(this.x, this.y - 18, p.x, p.y - 14)) { this.go('aim'); this.aim = Math.atan2(p.y - 13 - (this.y - 18), dx); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 390); return ad > 190 ? this.dir * this.speed : ad < 84 && !this.edge(-this.dir) ? -this.dir * this.speed * 0.8 : 0;
  },
  // Palea brasas por encima de lo que haya en medio. De cerca, la pala. Lento: se le ve venir, pero no se para
  fogonero(dt, p, dx, dy, ad) {
    if (this.st === 'throwUp') { const k = Math.floor((this.t - 0.55) / 0.12); if (this.t > 0.55 && k >= (this.n || 0) && k < 4) { this.n = k + 1; const t = rnd(0.75, 1.05); this.throwShot(0, 0, { kind: 'brasa', vx: (dx + (k - 1.5) * 34) / t, vy: (dy + 30) / t - CFG.gravity * 0.6 * t / 2, grav: 0.6, h: 34, d: 0, dmg: 11 }); Sfx.play('escupe'); } if (this.t > 1.15) { this.go('rest'); this.cd = rnd(1.4, 2.4); } return 0; }
    if (this.st === 'windup') { if (this.t > 0.52) { this.go('lunge'); this.vx = this.dir * 230; Sfx.play('whip'); this.hitDone = false; } return 0; }
    if (this.st === 'lunge') { if (!this.hitDone) this.hitDone = this.meleeHit(19, 38, 34); if (this.t > 0.26) { this.go('rest'); this.cd = Math.max(this.cd, 0.5); } return null; }
    if (this.st === 'rest') { if (this.t > 0.7) this.go('move'); return 0; }
    this.dir = dx > 0 ? 1 : -1; if (ad < 46 && Math.abs(dy) < 30 && this.ground) { this.go('windup'); Sfx.play('warn'); return 0; }
    if (this.cd <= 0 && ad > 70 && ad < 290 && this.ground) { this.go('throwUp'); this.n = 0; Sfx.play('warn'); return 0; }
    return this.edge(this.dir) ? 0 : this.dir * this.speed;
  },
  // Salpica tinta que se lo piensa y gira. Si te acercas, tacha su sitio y aparece en otro
  escribiente(dt, p, dx, dy, ad) {
    this.blinkCd = (this.blinkCd ?? 0) - dt;
    if (this.st === 'blink') { this.under = this.t > 0.18 && this.t < 0.5; if (this.t > 0.34 && !this.moved) { this.moved = true; VFX.puff(this.x, this.y - 12, 8, 0, ['#212349', '#4d4a8c']); const at = [140, -140, 90, -90].map(q => p.x + q).find(x => { const c = Math.floor(x / T), r = Math.floor((this.y - 4) / T); return x > 4 * T && x < WORLD_W - 4 * T && !SOLID[World.at(c, r)] && !SOLID[World.at(c, r - 1)] && (SOLID[World.at(c, r + 1)] || World.isPlat(c, r + 1)); }); if (at !== undefined) this.x = at; VFX.puff(this.x, this.y - 12, 8, 0, ['#212349', '#4d4a8c']); } if (this.t > 0.6) { this.under = false; this.go('move'); this.cd = 0.25; } return 0; }
    if (this.st === 'castUp') { const k = Math.floor((this.t - 0.5) / 0.2); if (this.t > 0.5 && k >= (this.n || 0) && k < 2) { this.n = k + 1; this.throwShot(Math.atan2(p.y - 14 - (this.y - 18), dx) + (k ? -0.45 : 0.45), 185, { kind: 'tinta', home: 230, dmg: 10, h: 20, d: 14, life: 2.6 }); Sfx.play('pluma'); Sfx.play('escupe'); } if (this.t > 1) { this.go('rest'); this.cd = rnd(1.5, 2.4); } return 0; }
    if (this.st === 'rest') { if (this.t > 0.35) this.go('move'); return 0; }
    this.dir = dx > 0 ? 1 : -1; if (ad < 62 && Math.abs(dy) < 40 && this.blinkCd <= 0 && this.ground) { this.go('blink'); this.moved = false; this.blinkCd = rnd(3, 4.5); Sfx.play('papel'); return 0; }
    if (this.cd <= 0 && ad < 300) { this.go('castUp'); this.n = 0; Sfx.play('warn'); return 0; }
    return ad > 200 && !this.edge(this.dir) ? this.dir * this.speed : 0;
  },
  // Da vueltas en alto y cae en picado sobre donde estabas. Después del picado se queda un segundo en el suelo, con cara de haber fallado
  buitre(dt, p, dx, dy, ad) {
    if (this.st === 'rest' && this.t < 0.9) return 0; if (this.st === 'rest') this.go('move'); this.noGrav = true; const to = (x, y, v, k) => { const a = Math.atan2(y - this.y, x - this.x); this.vx += (Math.cos(a) * v - this.vx) * Math.min(1, dt * k); this.vy += (Math.sin(a) * v - this.vy) * Math.min(1, dt * k); };
    if (this.st === 'leapUp') { this.vx *= 0.9; this.vy = -26; this.dir = dx > 0 ? 1 : -1; if (this.t > 0.45) { this.aim = Math.atan2(p.y - 8 - this.y, dx); this.go('leap'); this.hitDone = false; Sfx.play('whip'); } return null; }
    if (this.st === 'leap') { this.vx = Math.cos(this.aim) * 380; this.vy = Math.sin(this.aim) * 380; if (!this.hitDone && Math.hypot(dx, dy + 8) < 20) this.hitDone = p.hurt(12, this.x); if (this.ground || this.wall || this.t > 0.75) { this.vx *= 0.2; this.vy = 0; this.go(this.ground ? 'rest' : 'move'); this.cd = rnd(1.2, 2.2); } return null; }
    this.side = this.side || pick([-1, 1]); if (this.bumped || Math.random() < dt * 0.25) this.side = -this.side; to(p.x + this.side * (90 + Math.sin(Game.time * 1.3 + this.home) * 40), p.y - 96 + Math.sin(Game.time * 2 + this.home) * 14, this.speed, 2.6); this.dir = this.vx > 0 ? 1 : -1;
    if (this.cd <= 0 && ad < 190 && dy > 30 && World.sees(this.x, this.y - 6, p.x, p.y - 14)) { this.go('leapUp'); Sfx.play('warn'); } return null;
  },
});
