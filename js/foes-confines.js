// Los tres enemigos de los Confines. Mismo contrato que foes.js: ficha en KINDS y método de IA con el mismo nombre.
Object.assign(KINDS, {
  coyote:     { w: 20, h: 14, hp: 26, speed: 158, souls: 1, silver: 0, name: 'Coyote de ceniza' },
  recaudador: { w: 12, h: 27, hp: 62, speed: 92, souls: 3, silver: 14, name: 'Recaudador de la Compañía', human: 1,
    onDie(e) { if (e.loot) { Camp.S.silver += e.loot * 2; UI.say('Recuperas lo embargado, con intereses: ' + e.loot * 2 + ' de plata'); e.loot = 0; } return true; } },
  sereno: { w: 13, h: 28, hp: 88, speed: 46, souls: 5, silver: 9, undead: 1, name: 'Sereno' },
});
Object.assign(Enemy.prototype, {
  // Caza en manada: rodea a media distancia y solo muerde uno a la vez. Salta bajo: sáltalo tú o recíbelo con la culata.
  coyote(dt, p, dx, dy, ad) {
    if (this.st === 'windup') { if (this.t > 0.34) { this.go('leap'); this.vx = this.dir * 300; this.vy = -185; this.ground = false; this.hitDone = false; Sfx.play('whip'); } return 0; }
    if (this.st === 'leap') { if (!this.hitDone && ad < 19 && Math.abs(dy) < 20) this.hitDone = p.hurt(10, this.x); if (this.ground && this.t > 0.12) { this.go('rest'); this.cd = rnd(0.8, 1.8); } return null; }
    if (this.st === 'rest') { if (this.t > 0.32) this.go('move'); return 0; }
    const busy = Game.enemies.some(e => e !== this && e.kind === 'coyote' && !e.dead && (e.st === 'windup' || e.st === 'leap')), face = dx > 0 ? 1 : -1; this.side = this.side || (Math.random() < 0.5 ? -1 : 1);
    if (this.ground && this.cd <= 0 && !busy && ad > 24 && ad < 96 && Math.abs(dy) < 34) { this.dir = face; this.go('windup'); Sfx.play('warn'); return 0; }
    const goal = this.cd > 0 || busy ? p.x + this.side * 92 : p.x, gx = goal - this.x; if (this.bumped) this.side = -this.side; if (Math.abs(gx) < 8) { this.dir = face; return 0; } this.dir = gx > 0 ? 1 : -1; this.climb(gx, dy, 370); return this.dir * this.speed;
  },
  // Lanza recibos en abanico. Si llega a tocarte con el maletín te embarga plata y echa a correr: alcánzalo y paga el doble.
  recaudador(dt, p, dx, dy, ad) {
    if (this.st === 'castUp') { if (this.t > 0.5) { const a = Math.atan2(p.y - 14 - (this.y - 18), dx); for (const k of [-0.2, 0, 0.2]) this.throwShot(a + k, 215, { kind: 'lead', dmg: 9, h: 18, d: 14 }); Sfx.play('papel'); this.go('rest'); this.cd = rnd(1.4, 2.4); } return 0; }
    if (this.st === 'windup') { if (this.t > 0.36) { this.go('lunge'); this.vx = this.dir * 250; this.hitDone = false; Sfx.play('whip'); } return 0; }
    if (this.st === 'lunge') {
      if (!this.hitDone && this.meleeHit(11, 26)) { this.hitDone = true; const n = Game.camp ? Math.min(20, Camp.S.silver) : 0; if (n) { Camp.S.silver -= n; this.loot = (this.loot || 0) + n; this.flee = 3; Sfx.play('moneda'); UI.say('Te han embargado ' + n + ' de plata'); } }
      if (this.t > 0.3) this.go('rest'); return null;
    }
    if (this.st === 'rest') { if (this.t > 0.45) this.go('move'); return 0; }
    if (this.flee > 0) { this.flee -= dt; this.dir = dx > 0 ? -1 : 1; if (!this.bumped && !this.edge(this.dir)) return this.dir * this.speed * 1.9; this.flee = 0; }
    this.dir = dx > 0 ? 1 : -1; if (ad < 46 && Math.abs(dy) < 26 && this.ground) { this.go('windup'); Sfx.play('warn'); return 0; }
    if (this.cd <= 0 && ad > 70 && ad < 280 && this.ground && World.sees(this.x, this.y - 18, p.x, p.y - 14)) { this.go('castUp'); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 390); return this.loot && ad < 130 ? -this.dir * this.speed : this.dir * this.speed;
  },
  // Guarda las horas. Pincha con el chuzo a dos cuerpos de distancia y, si le dejas dar la hora, levanta a los suyos y te vacía el Ojo.
  sereno(dt, p, dx, dy, ad) {
    if (this.st === 'castUp') {
      if (this.t > 0.95) {
        Sfx.play('bell'); VFX.ringOut(this.x, this.y - 18, 150, PAL.ember[3]); if (Math.hypot(dx, dy) < 150) { Eye.v = Math.max(0, Eye.v - 18); p.hurt(6, this.x); }
        for (const e of Game.enemies) if (e !== this && !e.dead && !e.asleep && Math.hypot(e.x - this.x, e.y - this.y) < 190) { e.hp = Math.min(e.maxHp, e.hp + e.maxHp * 0.12); VFX.puff(e.x, e.y - 10, 4, 0, [PAL.ember[3], PAL.ember[4]]); }
        this.go('open'); this.bellCd = rnd(5, 7);
      } return 0;
    }
    if (this.st === 'open') { if (this.t > 1) this.go('move'); return 0; }
    if (this.st === 'windup') { if (this.t > 0.48) { this.go('lunge'); this.vx = this.dir * 190; Sfx.play('whip'); this.meleeHit(16, 56, 24); } return 0; }
    if (this.st === 'lunge') { if (this.t > 0.22) { this.go('rest'); } return null; }
    if (this.st === 'rest') { if (this.t > 0.6) { this.go('move'); this.cd = rnd(0.3, 0.9); } return 0; }
    this.bellCd = (this.bellCd ?? rnd(1, 3)) - dt; this.dir = dx > 0 ? 1 : -1;
    if (this.ground && this.bellCd <= 0 && ad < 260) { this.go('castUp'); Sfx.play('warn'); return 0; }
    if (this.ground && this.cd <= 0 && ad < 54 && Math.abs(dy) < 24) { this.go('windup'); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 370); return ad < 36 ? 0 : this.dir * this.speed;
  },
});
