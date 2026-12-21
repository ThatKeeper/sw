// Cuatro cuerpos: muñeco de práctica, saqueador (cuerpo a cuerpo), tirador y coloso.
const KINDS = {
  dummy:  { w: 12, h: 26, hp: 24, speed: 0, souls: 0 },
  raider: { w: 12, h: 24, hp: 24, speed: 98, souls: 2 },
  gunner: { w: 12, h: 26, hp: 24, speed: 62, souls: 2 },
  brute:  { w: 24, h: 38, hp: 150, speed: 42, souls: 7 },
};
class Enemy {
  constructor(kind, x, y) {
    const k = KINDS[kind];
    Object.assign(this, { kind, x, y, w: k.w, h: k.h, hp: k.hp, speed: k.speed * rnd(0.9, 1.1), vx: 0, vy: 0, dir: -1,
      st: 'move', t: 0, cd: rnd(0.5, 1.4), stun: 0, flash: 0, drop: 0, turn: 0, hop: 0, anim: rnd(0, 6), rising: kind === 'dummy' ? 0 : 0.75, ground: true });
    if (this.rising) Sfx.play('rise');
  }
  get exposed() { return this.kind === 'brute' && (this.st === 'open' || this.stun > 0); }
  go(st) { this.st = st; this.t = 0; }

  // Devuelve false si la armadura desvía el golpe.
  damage(n, o) {
    if (this.dead || this.rising > 0) return false;
    let clean = true, head = false;
    if (this.kind === 'brute') {
      const front = o.dir && o.dir !== this.dir;
      if (this.exposed) n *= 1.5;
      else if (front && !o.blast) { clean = !!o.fine; n = o.fine ? n * 0.5 : o.melee ? 0 : n * 0.15; }
    } else if (!o.melee && !o.blast && o.y < this.y - this.h + 9) { head = true; n *= CFG.dmg.head; }
    this.hp -= n; this.flash = clean ? 0.08 : 0; this.lastHead = head;
    if (this.kind === 'dummy') this.wob = 0.4;
    else if (this.kind !== 'brute') {
      this.stun = Math.max(this.stun, o.melee ? 0.45 : o.blast ? 0.7 : 0.13);
      if (o.melee || o.blast || head) this.go('move');
      this.vx = o.dir * (o.melee ? 230 : 95); if (o.melee || o.blast) { this.vy = -130; this.ground = false; }
    } else if (o.blast) { this.stun = Math.max(this.stun, 1.3); this.go('move'); }
    FX.burst(o.x ?? this.x, o.y ?? this.y - this.h / 2, clean ? 7 : 5, clean ? (this.kind === 'dummy' ? ['#d9b45c', '#a8823a'] : ['#7fe0c4', '#2d8f7d', '#1b3b3a']) : ['#fff2b0', '#ffb347'], clean ? 130 : 170, 0.35);
    if (head) { Sfx.play('head'); Game.style('head', 12); }
    if (this.hp <= 0) this.die(o);
    return clean;
  }
  die(o) {
    this.dead = true; Sfx.play('die');
    if (this.kind === 'dummy') { FX.burst(this.x, this.y - 14, 26, ['#d9b45c', '#a8823a', '#6b4a24'], 150, 0.8); Game.dummyBack.push({ x: this.x, y: this.y, t: 2.5 }); return; }
    const big = this.kind === 'brute';
    FX.burst(this.x, this.y - this.h / 2, big ? 50 : 22, ['#7fe0c4', '#2d8f7d', '#20343a', '#c9c3a5'], big ? 220 : 150, 0.8, 3);
    if (big) { Game.explodeFx(this.x, this.y - 18, 40); }
    Game.freeze(big ? 0.12 : 0.035); Game.shake(big ? 8 : 3); Game.kills++;
    Game.style('kill-' + (o.melee ? 'melee' : o.blast ? 'blast' : o.fine ? 'fine' : 'shot'), big ? 50 : 18);
    const n = KINDS[this.kind].souls + (o.melee ? 1 : 0);
    for (let i = 0; i < n; i++) Game.souls.push({ x: this.x, y: this.y - this.h / 2, vx: rnd(-90, 90), vy: rnd(-150, -40), t: 7 });
  }

  update(dt) {
    const p = Game.player;
    this.flash = Math.max(0, this.flash - dt); this.drop = Math.max(0, this.drop - dt); this.cd -= dt; this.t += dt; this.hop -= dt;
    if (this.wob) this.wob = Math.max(0, this.wob - dt);
    if (this.kind === 'dummy') return;
    if (this.rising > 0) {
      this.rising -= dt; this.dir = p.x > this.x ? 1 : -1;
      if (Math.random() < dt * 50) FX.add(this.x + rnd(-10, 10), this.y, rnd(-30, 30), rnd(-120, -40), 0.5, pick(['#7a5533', '#4b3020', '#7fe0c4']), 2, 400);
      return;
    }
    const wasStun = this.stun > 0; this.stun = Math.max(0, this.stun - dt);
    const dx = p.x - this.x, dy = p.y - this.y, ad = Math.abs(dx);
    let want = 0;
    if (this.stun <= 0 && !p.dead) {
      if (wasStun && this.kind === 'brute') { this.go('move'); this.cd = 0.6; }
      want = this[this.kind](dt, p, dx, dy, ad);
    }
    if (want !== null) this.vx = approach(this.vx, this.stun > 0 ? 0 : want, (this.ground ? 700 : 260) * dt);
    this.vy = Math.min(CFG.maxFall, this.vy + CFG.gravity * dt);
    const push = this.vx; World.move(this, dt);
    this.anim += Math.abs(this.vx) * dt * 0.1;
    this.bumped = this.wall && Math.abs(push) > 5;
  }
  // La meseta es roca maciza. Devuelve hacia dónde rodearla (0 = camino directo):
  // para bajar a la mina se sale por el borde oeste; para subir se usa la plataforma lateral.
  detour(p) {
    const edge = 58 * T;
    if (p.x < edge) return 0;
    if (p.y >= 18 * T) return this.x > edge - 12 && this.y < 18 * T ? -1 : 0;
    if (this.y < 18 * T || this.x < 53.5 * T) return 0;
    if (this.y <= 19 * T + 1) return 1;
    if (this.x > 56.5 * T) return -1;
    if (this.ground && this.hop <= 0) { this.vy = -405; this.hop = 0.6; }
    return 1;
  }
  // Sortear obstáculos y cambiar de altura
  climb(dx, dy, power) {
    if (!this.ground || this.hop > 0) return;
    if (this.bumped) { this.vy = -power * 0.86; this.hop = 0.5; }
    else if (dy < -40 && Math.abs(dx) < 150 && Math.random() < 0.035) {
      const c = Math.floor(this.x / T), r = Math.floor(this.y / T);
      for (let i = 2; i <= 5; i++) if (World.at(c, r - i) === PLAT) { this.vy = -power; this.hop = 1; break; }
    } else if (dy > 24 && this.onPlat && Math.random() < 0.025) { this.drop = 0.2; this.y += 1; this.hop = 0.6; }
  }

  raider(dt, p, dx, dy, ad) {
    if (this.st === 'windup') { if (this.t > 0.36) { this.go('lunge'); this.vx = this.dir * 285; this.hitDone = false; Sfx.play('whip'); } return 0; }
    if (this.st === 'lunge') {
      if (!this.hitDone && Math.abs(dy) < 26 && dx * this.dir > -8 && ad < 24) this.hitDone = p.hurt(14, this.x);
      if (this.t > 0.2) { this.go('rest'); }
      return null;
    }
    if (this.st === 'rest') { if (this.t > 0.42) this.go('move'); return 0; }
    const around = this.detour(p);
    this.dir = around || (dx > 0 ? 1 : -1);
    if (!around && ad < 46 && Math.abs(dy) < 26 && this.ground) { this.go('windup'); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 405);
    let crowd = 0; for (const e of Game.enemies) if (e !== this && e.kind === this.kind && Math.abs(e.x - this.x) < 14 && Math.abs(e.y - this.y) < 10) crowd += e.x < this.x ? 25 : -25;
    return ad < 8 && !around ? 0 : this.dir * this.speed + clamp(crowd, -45, 45);
  }

  gunner(dt, p, dx, dy, ad) {
    const ex = this.x, ey = this.y - 18, ty = p.y - 13;
    if (this.st === 'aim') {
      if (this.t < 0.5) { this.aim = Math.atan2(ty - ey, dx); this.dir = dx > 0 ? 1 : -1; }
      if (this.t > 0.72) {
        Game.shots.push({ x: ex + Math.cos(this.aim) * 12, y: ey + Math.sin(this.aim) * 12, vx: Math.cos(this.aim) * 260, vy: Math.sin(this.aim) * 260, life: 3, dmg: 12 });
        Sfx.play('eshot'); FX.burst(ex + Math.cos(this.aim) * 14, ey + Math.sin(this.aim) * 14, 6, ['#9ffbe0', '#e8fff6'], 90, 0.2);
        this.vx -= Math.cos(this.aim) * 60; this.go('move'); this.cd = rnd(1.3, 2.2);
      }
      return 0;
    }
    this.dir = dx > 0 ? 1 : -1;
    const sees = World.sees(ex, ey, p.x, ty);
    if (this.cd <= 0 && this.ground && ad < 310 && sees) { this.go('aim'); this.aim = Math.atan2(ty - ey, dx); Sfx.play('warn'); return 0; }
    this.climb(dx, dy, 405);
    // Termina de subir o bajar antes de pararse; sin línea de tiro no espera, va a buscarte
    const around = this.detour(p);
    if (around) { this.dir = around; return around * this.speed; }
    if (!sees) return !this.ground || ad >= 6 ? this.dir * this.speed : 0;
    return ad > 200 || !this.ground ? this.dir * this.speed : ad < 95 ? -this.dir * this.speed : 0;
  }

  brute(dt, p, dx, dy, ad) {
    if (this.st === 'slamUp') {
      if (this.t > 0.62) {
        Sfx.play('slam'); Game.shake(7); FX.burst(this.x + this.dir * 20, this.y, 18, ['#c9a56b', '#8f6a42', '#5a3a26'], 160, 0.5, 3);
        if (ad < 42 && Math.abs(dy) < 30) p.hurt(24, this.x);
        for (const s of [-1, 1]) Game.shots.push({ wave: true, x: this.x + s * 16, y: this.y - 5, vx: s * 185, vy: 0, life: 1.1, dmg: 16 });
        this.go('open'); this.openFor = 1.35;
      }
      return 0;
    }
    if (this.st === 'chargeUp') { if (this.t > 0.6) { this.go('charge'); this.hitDone = false; } return 0; }
    if (this.st === 'charge') {
      this.vx = this.dir * 245;
      if (Math.random() < dt * 40) FX.add(this.x, this.y - 1, -this.dir * 60, rnd(-60, -10), 0.4, '#b08a58', 3, 100);
      if (!this.hitDone && ad < 22 && dy > -34 && dy < 30) this.hitDone = p.hurt(20, this.x);
      for (const b of World.barrels) if (b.on && !b.fuse && Math.abs(b.x - this.x) < 20 && Math.abs(b.y - this.y) < 20) b.fuse = 0.01;
      if (this.bumped) { this.stun = 1.9; Sfx.play('slam'); Game.shake(7); this.go('move'); return 0; } // se estrella: gran oportunidad
      if (this.t > 1) { this.go('open'); this.openFor = 1; }
      return null;
    }
    if (this.st === 'open') { if (this.t > this.openFor) { this.go('move'); this.cd = rnd(0.5, 1); } return 0; }
    // Gira despacio: se le puede rodear con un dash
    const face = this.detour(p) || (dx > 0 ? 1 : -1);
    if (face !== this.dir) { this.turn += dt; if (this.turn > 0.5) { this.dir = face; this.turn = 0; } return 0; }
    this.turn = 0;
    if (this.cd <= 0 && this.ground && Math.abs(dy) < 34 && !this.detour(p)) {
      if (ad < 62) { this.go('slamUp'); Sfx.play('warn'); return 0; }
      if (ad < 230) { this.go('chargeUp'); Sfx.play('warn'); return 0; }
    }
    this.climb(dx, dy, 420);
    return this.dir * this.speed;
  }
}
