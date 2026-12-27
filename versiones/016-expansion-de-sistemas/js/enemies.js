// Base común de todos los enemigos y los tres de la arena original: saqueador, ahorcado (gunner) y coloso (brute).
// Los doce de la campaña están en foes.js y los jefes en bosses.js: cada uno añade su ficha a KINDS y su método de IA.
// Ficha: undead (sale de la tierra), heavy (no se aturde con balas), ghost, fly, big, boss, silver, name.
const KINDS = {
  dummy:  { w: 12, h: 26, hp: 24, speed: 0, souls: 0 },
  raider: { w: 12, h: 24, hp: 24, speed: 98, souls: 2, silver: 2, undead: 1, name: 'Saqueador' },
  gunner: { w: 12, h: 26, hp: 24, speed: 62, souls: 2, silver: 3, undead: 1, name: 'Ahorcado' },
  brute:  { w: 24, h: 38, hp: 150, speed: 42, souls: 7, silver: 12, undead: 1, heavy: 1, name: 'Coloso' },
};
const LOUD = new Set(['aim', 'blink', 'scream', 'duel', 'tollUp', 'dropUp', 'burst', 'charge']); // también avisan con la voz
const TELLS = new Set(['windup', 'slamUp', 'chargeUp', 'swingUp', 'leapUp', 'digUp', 'throwUp', 'castUp', 'lassoUp']);
const MINE = new Set(['miner', 'digger', 'damned', 'experiment', 'horror']); // la cuadrilla: véase el expediente «El turno que no terminó»
class Enemy {
  constructor(kind, x, y, o = {}) {
    const k = KINDS[kind];
    Object.assign(this, { kind, x, y, w: k.w, h: k.h, hp: k.hp, speed: k.speed * rnd(0.9, 1.1), vx: 0, vy: 0, dir: -1,
      st: 'move', t: 0, cd: rnd(0.5, 1.4), stun: 0, flash: 0, drop: 0, turn: 0, hop: 0, anim: rnd(0, 6), rising: k.undead ? 0.75 : 0, ground: true,
      maxHp: k.hp, home: x, alert: !Game.camp, broken: 0, burn: 0 }, o);
    if (o.elite) { this.maxHp = this.hp = Math.round(k.hp * o.elite); }
    if (k.init) k.init(this);
    if (this.rising) Sfx.play('rise');
  }
  get exposed() { return this.kind === 'brute' && (this.st === 'open' || this.stun > 0); }
  go(st) { this.st = st; this.t = 0; if (TELLS.has(st) || LOUD.has(st)) this.cry('ataque'); }
  // Voz: no se pisa a sí mismo salvo para morir, y el dolor tiene un respiro
  cry(ev) { if (this.kind === 'dummy' || !Sfx.ctx) return; const t = Game.time; if (ev !== 'muerte' && t < (this.voxT || 0)) return; this.voxT = t + { calma: 1.2, alerta: 0.9, ataque: 0.7, dolor: 0.28, muerte: 9 }[ev]; this.quietT = rnd(2.4, 6); const from = Sfx.from; Sfx.from = null; Sfx.place(this.x, this.y, () => Sfx.foe(this.kind, ev)); Sfx.from = from; }

  // Devuelve false si la armadura desvía el golpe.
  damage(n, o) {
    const K = KINDS[this.kind]; if (this.dead || this.rising > 0 || this.under || this.asleep) return false;
    if (K.ghost && !this.solid && !Eye.on) { VFX.puff(o.x ?? this.x, o.y ?? this.y - 14, 2, 0, [PAL.violet[3], PAL.violet[2]]); return null; }
    if (!this.alert) { this.wake(); n *= Otra.sneak; } // primer golpe por sorpresa
    if (o.eye) n *= CFG.eye.bonus; if (Game.camp && MINE.has(this.kind) && Exped.done('turno')) n *= 1.3;
    let clean = true, head = false; Contra.antes(this, o);
    if (this.kind === 'brute') {
      const front = o.dir && o.dir !== this.dir;
      if (this.exposed) n *= 1.5;
      else if (front && !o.blast) { clean = !!o.fine; n = o.fine ? n * 0.5 : o.melee ? 0 : n * 0.15; }
    } else if (K.guard) { const g = K.guard(this, n, o); n = g.n; clean = g.clean; head = !!g.head; if (head) n *= o.head || CFG.dmg.head; }
    else if (!o.melee && !o.blast && o.y < this.y - this.h + 9) { head = true; n *= o.head || CFG.dmg.head; } if (n > 0) n = Contra.suma(this, n, o) * Velada.suma(this, o);
    n = Asist.bite(Otra.dmg(this, n, head ? { ...o, headshot: true } : o)); this.hp -= n; this.flash = clean ? 0.08 : 0; this.lastHead = head;
    if (this.kind === 'dummy') this.wob = 0.4;
    else if (!K.heavy) {
      this.stun = Math.max(this.stun, o.melee ? 0.45 : o.blast ? 0.7 : 0.13);
      if (o.melee || o.blast || head) this.go('move');
      this.vx = o.dir * (o.melee ? 230 : 95 * (o.a === undefined ? 1 : Math.max(0.15, Math.abs(Math.cos(o.a))))); if (o.melee || o.blast) { this.vy = -130; this.ground = false; }
    } else if (o.blast) { this.stun = Math.max(this.stun, 1.3); this.go('move'); }
    // Interrupción: la recortada a quemarropa y el fusil a la cabeza cortan cualquier ataque anunciado
    if (o.stop && TELLS.has(this.st) && !K.boss) { this.go('move'); this.stun = Math.max(this.stun, 1); this.cd = 1; VFX.word('¡CRAC!', this.x, this.y - this.h); Game.style('stop', 20); }
    if (K.onHurt) K.onHurt(this, n, o, head); if (clean) Contra.miembro(this, n, o, head);
    if (Game.camp && !K.boss && K.hp >= 30 && this.hp > 0 && !this.wasBroken && this.hp <= this.maxHp * Camp.execAt) { this.wasBroken = true; this.broken = CFG.exec.time; this.stun = CFG.exec.time; this.go('move'); this.vx = 0; Sfx.play('broken'); Camp.onBroken(this); }
    VFX.hurt(this, n, o, clean, head);
    if (head) { Sfx.play('head'); Game.style('head', 12); Eye.gain('head'); }
    if (this.hp <= 0) this.die(o); else if (clean) this.cry('dolor');
    return clean;
  }
  die(o) {
    const K = KINDS[this.kind]; if (K.onDie && K.onDie(this, o) === false) return; // hay quien no muere a la primera
    this.dead = true; this.cry('muerte'); Sfx.play('die'); VFX.kill(this, o);
    if (this.kind === 'dummy') { Game.dummyBack.push({ x: this.x, y: this.y, t: 2.5 }); return; }
    const big = !!K.heavy;
    Game.freeze(big ? 0.12 : 0.035); Game.shake(big ? 8 : 3); Game.kills++;
    Game.style('kill-' + (o.melee ? 'melee' : o.blast ? 'blast' : o.fine ? 'fine' : 'shot'), big ? 50 : 18);
    const n = Math.round(KINDS[this.kind].souls * (Game.camp ? CFG.souls * Otra.souls : 1)) + (o.melee ? 1 : 0) + (Game.camp && o.fine && !o.melee && Camp.up('hambriento') ? 2 : 0); if (Game.camp && (o.melee || o.exec) && Camp.up('sangria')) Game.player.heal(4);
    for (let i = 0; i < n; i++) Game.souls.push({ x: this.x, y: this.y - this.h / 2, vx: rnd(-90, 90), vy: rnd(-150, -40), t: 7 });
    Eye.gain('kill'); if (Game.camp) { Otra.kill(this); Camp.killed(this, o); }
  }
  // Se entera de que estás ahí y avisa a los suyos
  wake() {
    if (this.alert) return; this.alert = true; Sentidos.despierta(this); this.cry('alerta'); this.cd = Math.max(this.cd, 0.35); VFX.alert(this);
    for (const e of Game.enemies) if (!e.alert && Math.hypot(e.x - this.x, e.y - this.y) < 170) { e.alert = true; e.cd = rnd(0.5, 1.2); }
  }
  // ¿Hay suelo un paso más allá?
  edge(dir, d = 10) { const c = Math.floor((this.x + dir * (this.w / 2 + d)) / T), r = Math.floor(this.y / T); for (let i = 0; i < 2; i++) { const t = World.at(c, r + i); if (SOLID[t] || t === PLAT) return false; if (t === SPIKE || t === OOZE) return true; } return true; }
  patrol(dt) { // antes de verte: ronda corta alrededor de su sitio
    if (Sentidos.nota(this, dt)) this.wake();
    this.idle = (this.idle ?? rnd(0, 2)) - dt; if (this.idle <= 0) { this.idle = rnd(1.2, 3); this.step = Math.random() < 0.45 ? 0 : this.x > this.home + 40 ? -1 : this.x < this.home - 40 ? 1 : pick([-1, 1]); }
    if (!this.step || this.edge(this.step) || this.wall) { if (this.wall) this.step = -this.step; return 0; } this.dir = this.step; return this.step * this.speed * 0.38;
  }
  throwShot(a, v, o = {}) { if (Cielo.aim && !KINDS[this.kind].boss) a += rnd(-Cielo.aim, Cielo.aim); const h = o.h ?? 18, d = o.d ?? 12; Game.shots.push({ x: this.x + Math.cos(a) * d, y: this.y - h + Math.sin(a) * d, vx: Math.cos(a) * v, vy: Math.sin(a) * v, life: 3, dmg: 12, from: this, ...o }); }
  meleeHit(dmg, reach, tall = 28) { const p = Game.player, dx = p.x - this.x, dy = p.y - this.y; return dx * this.dir > -10 && Math.abs(dx) < reach && Math.abs(dy) < tall ? p.hurt(dmg, this.x) : false; }

  update(dt) {
    dt *= Trastorno.paso(this.x, this.y);
    if (this.asleep) return; const p = Game.player; if (this.trait === 'veloz') dt *= 1.38;
    this.flash = Math.max(0, this.flash - dt); this.drop = Math.max(0, this.drop - dt); this.cd -= dt; this.t += dt; this.hop -= dt;
    if (this.broken > 0 && (this.broken -= dt) <= 0) this.hp = Math.max(this.hp, this.maxHp * 0.4);
    if (this.burn > 0) { this.burn -= dt * (Cielo.wet ? 2.5 : 1); this.hp -= Asist.bite(9 * dt); if (Math.random() < dt * 14) FX.add(this.x + rnd(-6, 6), this.y - rnd(4, this.h), rnd(-10, 10), -40, 0.4, pick([PAL.ember[2], PAL.ember[3]]), 2, -60); if (this.hp <= 0) return this.die({ dir: 1 }); }
    if (this.wob) this.wob = Math.max(0, this.wob - dt);
    if (this.kind === 'dummy') return; Contra.tick(this, dt);
    if (this.rising > 0) {
      this.rising -= dt; this.dir = p.x > this.x ? 1 : -1;
      if (Math.random() < dt * 50) FX.add(this.x + rnd(-10, 10), this.y, rnd(-30, 30), rnd(-120, -40), 0.5, pick(['#70492c', '#331f17', '#a363bb']), 2, 400);
      return;
    }
    const wasStun = this.stun > 0; this.stun = Math.max(0, this.stun - dt);
    const dx = p.x - this.x, dy = p.y - this.y, ad = Math.abs(dx);
    let want = 0;
    if (this.tambaleo > 0) want = 0;
    else if (!this.alert) want = Sentidos.calma(this, dt, p) ?? this.patrol(dt);
    else if (this.stun <= 0 && !p.dead && Sentidos.fuera(this, dt, p, dx, dy, ad)) want = this.mando;
    else if (this.stun <= 0 && !p.dead) {
      if (wasStun && KINDS[this.kind].heavy) { this.go('move'); this.cd = 0.6; }
      want = Sentidos.tactica(this, this[this.kind](dt, p, dx, dy, ad), dt, p, dx, dy, ad);
    }
    if (this.cojo > 0 && want) want *= 0.62;
    if (want !== null) this.vx = approach(this.vx, this.stun > 0 ? 0 : want, (this.ground ? 700 : 260) * dt);
    if (this.noGrav) this.noGrav = false; else this.vy = Math.min(CFG.maxFall, this.vy + CFG.gravity * Trastorno.peso(this) * dt);
    const push = this.vx; this.vxAntes = push; if (this.skipMove) this.skipMove = false; else World.move(this, dt);
    if (!World.arena) this.x = clamp(this.x, this.w / 2 + 2, WORLD_W - this.w / 2 - 2); // nadie sale de la sala por las puertas
    if (this.y > WORLD_H + 60 && !this.dead) this.die({ dir: 1 });
    this.anim += Math.abs(this.vx) * dt * 0.1;
    if ((this.quietT = (this.quietT ?? rnd(0.5, 4)) - dt) <= 0 && !this.under) this.cry('calma');
    if (this.ground && !KINDS[this.kind].fly && (this.stepD = (this.stepD || 0) + Math.abs(this.vx) * dt) > (KINDS[this.kind].heavy ? 34 : 40)) { this.stepD = 0; Sfx.play(KINDS[this.kind].heavy ? 'pisada' : 'paso', Game.camp ? Camp.floor : 0); }
    this.bumped = this.wall && Math.abs(push) > 5;
  }
  // La meseta es roca maciza. Devuelve hacia dónde rodearla (0 = camino directo):
  // para bajar a la mina se sale por el borde oeste; para subir se usa la plataforma lateral.
  detour(p) {
    if (!World.arena) return 0;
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
      for (let i = 2; i <= 5; i++) if (World.isPlat(c, r - i)) { this.vy = -power; this.hop = 1; break; }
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
        Sfx.play('eshot'); VFX.burst(ex + Math.cos(this.aim) * 16, ey + Math.sin(this.aim) * 16, 17, [PAL.violet[3], PAL.violet[4]], 0.1, 7); Light.flash(ex, ey, 112);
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
        Sfx.play('slam'); Game.shake(7); VFX.slam(this);
        if (ad < 42 && Math.abs(dy) < 30) p.hurt(24, this.x);
        for (const s of [-1, 1]) Game.shots.push({ wave: true, x: this.x + s * 16, y: this.y - 5, vx: s * 185, vy: 0, life: 1.1, dmg: 16 });
        this.go('open'); this.openFor = 1.35;
      }
      return 0;
    }
    if (this.st === 'chargeUp') { if (this.t > 0.6) { this.go('charge'); this.hitDone = false; } return 0; }
    if (this.st === 'charge') {
      this.vx = this.dir * 245;
      if (Math.random() < dt * 40) FX.add(this.x, this.y - 1, -this.dir * 60, rnd(-60, -10), 0.4, '#92693a', 3, 100);
      if (!this.hitDone && ad < 22 && dy > -34 && dy < 30) this.hitDone = p.hurt(20, this.x);
      for (const b of World.barrels) if (b.on && !b.fuse && Math.abs(b.x - this.x) < 20 && Math.abs(b.y - this.y) < 20) b.fuse = 0.01;
      if (this.bumped) { this.stun = 1.9; Sfx.play('slam'); VFX.slam(this); Game.shake(7); this.go('move'); return 0; } // se estrella: gran oportunidad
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
