// CUARTO JEFE, opcional. EVARISTO VENTURA lleva la caja fuerte en el cuerpo: dura cerrada, blanda cuando la abre para contar.
// Sus contratos te persiguen y, si te alcanzan, te embargan el arma que lleves en la mano (Player.embargo): hay que cambiar.
Object.assign(KINDS, {
  ventura: { w: 44, h: 62, hp: 2100, speed: 66, souls: 24, silver: 400, heavy: 1, boss: 1, big: 1, name: 'Evaristo Ventura',
    guard(e, n, o) { const open = e.st === 'open' || e.stun > 0; return { n: n * (open ? 1.7 : 0.5), clean: open || !!o.fine || !!o.pierce, head: false }; } },
});
BOSSES.ventura = { sub: 'Propietario de las doce en punto', theme: 'jefe4', flag: 'jefe_ventura', intro: 'ventura_intro', out: 'ventura_fin' };
Object.assign(Enemy.prototype, {
  ventura(dt, p, dx, dy, ad) {
    const ph = this.phase ?? 1, end = (cd = 0.4) => { this.go('move'); this.cd = cd; this.n = 0; };
    if (this.phaseUp([0.65, 0.3])) { this.go('roar'); this.vx = 0; Game.shots = []; Sfx.play('grito'); Sfx.play('gate'); Game.shake(9); Game.banner(this.phase === 2 ? 'INTERESES' : 'BANCARROTA', this.phase === 2 ? 'Los recaudadores acuden a su dueño' : 'Lo tira todo por la ventana. No hay ventana'); return 0; }
    if (this.st === 'roar') { if (this.t > 1.1) { if (ph === 2) this.hire(p); end(0.3); } return 0; }
    if (this.st === 'open') { if (this.t > (ph === 3 ? 1.9 : 2.3)) { Sfx.play('closed'); end(0.45); } return 0; }
    if (this.st === 'throwUp') { // contratos que persiguen
      const k = Math.floor((this.t - 0.5) / 0.32); if (this.t > 0.5 && k >= (this.n || 0) && k < 1 + ph) { this.n = k + 1; this.throwShot(Math.atan2(p.y - 14 - (this.y - 40), dx) + (k - ph / 2) * 0.5, 165, { kind: 'contrato', home: 260, h: 40, d: 22, dmg: 9, life: 3.2 }); Sfx.play('papel'); }
      if (this.t > 0.6 + 0.32 * (1 + ph)) this.go('open'); return 0;
    }
    if (this.st === 'castUp') { // lluvia de monedas en parábola
      const k = Math.floor((this.t - 0.45) / 0.09), max = 8 + ph * 4; if (this.t > 0.45 && k >= (this.n || 0) && k < max) { this.n = k + 1; const t = 1.15, tx = p.x + (k - max / 2) * 30 + rnd(-10, 10); this.throwShot(0, 0, { kind: 'coin', vx: (tx - this.x) / t, vy: (this.y - 8 - (this.y - 58)) / t - CFG.gravity * 0.6 * t / 2, grav: 0.6, h: 58, d: 0, dmg: 10 }); Sfx.play('moneda'); }
      if (this.t > 0.7 + max * 0.09) this.go('open'); return 0;
    }
    if (this.st === 'chargeUp') { this.dir = dx > 0 ? 1 : -1; if (this.t > 0.65) { this.go('charge'); this.hitDone = false; this.turns = ph === 3 ? 1 : 0; Sfx.play('whip'); } return 0; }
    if (this.st === 'charge') { // rueda como una caja cuesta abajo; al chocar se queda abierta
      if (Math.random() < dt * 50) FX.add(this.x - this.dir * 20, this.y, -this.dir * 60, rnd(-90, -20), 0.35, PAL.ember[3], 2, 400);
      if (!this.hitDone && ad < 32 && p.y > this.y - 54) this.hitDone = p.hurt(19, this.x);
      const wall = this.x < 5 * T && this.dir < 0 || this.x > WORLD_W - 5 * T && this.dir > 0 || this.bumped; if (wall || this.t > 1.5) { if (wall) { Sfx.play('slam'); Game.shake(8); } if (this.turns-- > 0) { this.dir = dx > 0 ? 1 : -1; this.t = 0; this.hitDone = false; return this.dir * 330; } this.go('open'); return 0; } return this.dir * 330;
    }
    if (this.st === 'slamUp') { // bastonazo: dos ondas por el suelo
      if (this.t > 0.6) { Sfx.play('slam'); Game.shake(7); const x = this.x + this.dir * 36; VFX.slamAt(x, this.y); if (Math.abs(p.x - x) < 32 && p.y > this.y - 46) p.hurt(18, this.x); for (const s of [-1, 1]) Game.shots.push({ wave: true, x: x + s * 14, y: this.y - 5, vx: s * 200, vy: 0, life: 1, dmg: 13 }); this.n = (this.n || 0) + 1; if (this.n < ph) { this.t = 0.15; this.dir = dx > 0 ? 1 : -1; } else end(0.7); } return 0;
    }
    this.dir = dx > 0 ? 1 : -1;
    if (this.cd <= 0) {
      const o = ad < 80 ? ['slamUp', 'slamUp', 'chargeUp'] : ['throwUp', 'castUp', 'chargeUp', 'slamUp']; const sel = () => Habitos.elige(o, q => Habitos.peso(q, null, ad)); let c = sel(); if (c === this.lastSt) c = sel(); this.lastSt = c; this.go(c); this.n = 0; Sfx.play('warn');
      if (ph > 1 && Math.random() < 0.22) this.hire(p); return 0;
    }
    return ad > 90 ? this.dir * this.speed : 0;
  },
  hire(p) { if (Game.enemies.filter(e => e.minion).length > 1) return; for (const s of [-1, 1]) Game.enemies.push(new Enemy('recaudador', clamp(p.x + s * 160, 6 * T, WORLD_W - 6 * T), this.y, { alert: true, minion: true, hp: 30 })); },
});
