// Pistolero: movimiento, puñetazo con el arma y puente entre los controles y el revólver.
class Player {
  constructor(x, y) {
    const P = CFG.player;
    Object.assign(this, { x, y, w: P.w, h: P.h, vx: 0, vy: 0, face: 1, hp: P.hp, maxHp: P.hp, ground: true, drop: 0,
      coyote: 0, jumpBuf: 0, airJumps: 0, dashT: 0, dashes: P.dashCharges, inv: 0, whipT: 0, whipCd: 0, hurtT: 0,
      kick: 0, flash: 0, run: 0, aim: 0, gunAng: 0, gunDist: 9, handT: 0, spin: 0, dead: false });
    this.gun = new Revolver((ev, d) => this.onGun(ev, d));
  }
  get sx() { return this.x + this.face; }
  get sy() { return this.y - 18; }

  update(dt) {
    const P = CFG.player, I = Input;
    for (const k of ['coyote', 'jumpBuf', 'drop', 'inv', 'whipT', 'whipCd', 'hurtT', 'flash', 'handT']) this[k] = Math.max(0, this[k] - dt);
    this.kick *= Math.pow(0.0008, dt);
    const m = Game.mouse(); this.aim = Math.atan2(m.y - this.sy, m.x - this.sx);
    if (Math.abs(m.x - this.x) > 2) this.face = m.x > this.x ? 1 : -1;

    const dir = I.held('KeyD', 'ArrowRight') - I.held('KeyA', 'ArrowLeft');
    if (I.take('Space', 'KeyW', 'ArrowUp')) this.jumpBuf = P.jumpBuffer;
    if (I.take('KeyS', 'ArrowDown') && this.onPlat) { this.drop = 0.16; this.y += 1; }

    // Dash en ocho direcciones
    this.dashes = Math.min(P.dashCharges, this.dashes + dt / P.dashRegen);
    if (I.take('ShiftLeft', 'ShiftRight') && this.dashes >= 1 && this.dashT <= 0) {
      let dx = dir, dy = I.held('KeyS', 'ArrowDown') - I.held('KeyW', 'ArrowUp');
      if (!dx && !dy) dx = this.face;
      const n = Math.hypot(dx, dy);
      this.dashes--; this.dashT = P.dashTime; this.inv = Math.max(this.inv, P.dashInv);
      this.vx = dx / n * P.dashSpeed; this.vy = dy / n * P.dashSpeed * 0.85;
      if (dy > 0) this.drop = P.dashTime;
      Sfx.play('dash'); FX.burst(this.x, this.y - 8, 9, ['#d9b98a', '#a07a50'], 90, 0.35);
      if (this.gun.state !== 'closed') Game.style('dash', 4);
    }

    if (this.dashT > 0) {
      this.dashT -= dt;
      if (this.dashT <= 0) { this.vx *= P.dashKeep; this.vy *= 0.4; }
    } else {
      const over = Math.abs(this.vx) > P.run && Math.sign(this.vx) === dir;
      if (over) this.vx = approach(this.vx, dir * P.run, P.overspeedDecay * dt);
      else this.vx = approach(this.vx, dir * P.run, (dir ? (this.ground ? P.accel : P.airAccel) : (this.ground ? P.friction : P.airAccel * 0.5)) * dt);
      this.vy = Math.min(CFG.maxFall, this.vy + CFG.gravity * dt);
    }

    // Salto: con margen al dejar el borde y al pulsar antes de aterrizar
    if (this.jumpBuf > 0) {
      const base = this.ground || this.coyote > 0;
      if (base || this.airJumps > 0) {
        if (!base) { this.airJumps--; this.spin = 1; FX.burst(this.x, this.y, 10, ['#efe0bd', '#c9a56b'], 90, 0.35); }
        if (this.dashT > 0) { this.dashT = 0; this.vx = clamp(this.vx, -310, 310); }
        this.vy = -P.jump * (base ? 1 : 0.94); this.ground = false; this.coyote = 0; this.jumpBuf = 0; this.cut = true;
        Sfx.play(base ? 'jump' : 'jump2');
      }
    }
    if (this.cut && this.vy < 0 && !I.held('Space', 'KeyW', 'ArrowUp')) { this.vy *= P.jumpCut; this.cut = false; }
    if (this.vy >= 0) this.cut = false;

    const was = this.ground;
    World.move(this, dt);
    if (this.ground) {
      this.coyote = P.coyote; this.airJumps = Game.skills.jump ? 1 : 0;
      if (!was && this.fallV > 180) { Sfx.play('land'); FX.burst(this.x, this.y, 6, ['#c9a56b', '#8f6a42'], 60, 0.3); }
      this.run += this.vx * dt * 0.085;
      if (Math.abs(this.vx) > 120 && Math.random() < dt * 14) FX.add(this.x, this.y - 1, -this.vx * 0.15, rnd(-30, -5), 0.35, '#b08a58', 2, 60);
    }
    this.spin = Math.max(0, this.spin - dt * 3.2);

    // Manos: cada tecla es una acción física independiente
    const g = this.gun;
    if (I.take('KeyR')) g.latchPress();
    if (I.takeUp('KeyR') || !I.held('KeyR')) g.latchRelease();
    if (I.take('KeyE')) g.eject();
    if (I.take('Mouse2', 'KeyQ')) g.insert();
    if (I.take('KeyF', 'Mouse1')) this.whip();
    if (I.take('Mouse0')) g.trigger();
    else if (Game.skills.fan && I.held('Mouse0') && g.fan && g.state === 'closed') g.trigger(true);
    if (!I.held('Mouse0')) g.fan = false;
    g.update(dt);
    if (this.whipT > 0) this.whipHits();

    // Pose del arma (solo visual)
    const open = g.state === 'open' || g.state === 'opening', loose = g.state === 'latched';
    const flat = Math.atan2(Math.sin(this.aim), Math.cos(this.aim) * this.face);
    const target = open ? (g.ejectT > 0 ? -1.75 : -0.75) : loose ? flat * 0.6 - 0.35 : flat;
    this.gunAng += (target - this.gunAng) * Math.min(1, dt * (open ? 28 : 45));
    this.gunDist += ((open ? 7 : 9) - this.gunDist) * Math.min(1, dt * 25);

    const W = World;
    if (W.bottle.on && this.hp < this.maxHp && Math.hypot(this.x - W.bottle.x, this.y - W.bottle.y) < 14) {
      W.bottle.on = false; this.heal(50); Sfx.play('learn'); Game.toast('Whisky del minero', '+50 de salud');
    }
    if (W.relic.on && Math.hypot(this.x - W.relic.x, this.y - W.relic.y) < 16) {
      W.relic.on = false; this.maxHp += 30; this.heal(130); Sfx.play('learn'); Game.toast('Herradura del ahorcado', '+30 de salud máxima');
    }
  }
  heal(n) { this.hp = Math.min(this.maxHp, this.hp + n); }

  onGun(ev, d) {
    const hx = this.x + this.face * 8, hy = this.y - 19;
    switch (ev) {
      case 'shot': Game.shoot(this, d); break;
      case 'latch': case 'swing': case 'open': case 'dry': Sfx.play(ev); break;
      case 'close': Sfx.play('swing'); break;
      case 'closed': case 'slam': Sfx.play('closed'); FX.burst(hx, hy, 4, ['#fff2c8', '#d0d4d8'], 70, 0.15, 1); break;
      case 'eject':
        Sfx.play('eject'); this.handT = 0.12;
        for (let i = 0; i < d; i++) FX.add(hx, hy + 2, -this.face * rnd(10, 90) + this.vx * 0.4, rnd(-150, -40), 5, '#d9a441', 2, 700, 0.45, true);
        if (d) Game.hotBrass(this, d);
        break;
      case 'insert': Sfx.play(d.fine ? 'insertFine' : 'insert', d.chain); this.handT = 0.12; if (d.fine) FX.burst(hx, hy, 5, ['#ffe27a', '#fff6d0'], 60, 0.25, 1, 0); break;
      case 'fumble': Sfx.play('fumble'); FX.add(hx, hy, rnd(-30, 30), -110, 3, '#f0c860', 2, 700, 0.4, true); break;
      case 'blocked': case 'full': case 'needOpen': Sfx.play('nope'); break;
    }
    UI.gunEvent(ev);
  }

  whip() {
    if (this.whipCd > 0) return;
    this.whipOpen = this.gun.slam();
    this.whipT = 0.13; this.whipCd = 0.36; this.whipDone = new Set(); this.whipDir = this.face;
    this.vx += this.face * 70; Sfx.play('whip');
  }
  whipHits() {
    const cx = this.x + this.whipDir * 18, cy = this.y - 14, inside = (x, y, hw, hh) => Math.abs(x - cx) < 20 + hw && Math.abs(y - cy) < 19 + hh;
    for (const b of Game.shots) if (!b.mine && !b.wave && inside(b.x, b.y, 4, 4)) { // devolver la bala con el arma
      b.mine = true; b.vx = Math.cos(this.aim) * 620; b.vy = Math.sin(this.aim) * 620; b.life = 1.2;
      Sfx.play('parry'); Game.freeze(0.09); Game.shake(4); FX.ring(b.x, b.y, 22, '#fff6d0'); Game.style('parry', 30); this.heal(6); this.inv = Math.max(this.inv, 0.25);
    }
    for (const e of Game.enemies) {
      if (e.rising > 0 || e.dead || this.whipDone.has(e) || !inside(e.x, e.y - e.h / 2, e.w / 2, e.h / 2)) continue;
      this.whipDone.add(e);
      const hit = e.damage(this.whipOpen ? CFG.dmg.whipOpen : CFG.dmg.whip, { dir: this.whipDir, melee: true, x: e.x - this.whipDir * 5, y: this.y - 16 });
      Game.freeze(0.05); Game.shake(3); Sfx.play(hit ? 'thud' : 'clang'); Game.style(this.whipOpen ? 'slam' : 'whip', this.whipOpen ? 14 : 8);
    }
    if (inside(68 * T + 8, 20 * T, 8, 24)) World.breakPlanks();
  }

  hurt(n, fromX) {
    if (this.inv > 0 || this.dead || Game.god) return false;
    this.hp -= n; this.inv = CFG.player.hurtInv; this.hurtT = 0.2; this.flash = 0.12; this.dashT = 0;
    this.vx = (this.x < fromX ? -1 : 1) * 170; this.vy = Math.min(this.vy, -120);
    Sfx.play('hurt'); Game.shake(6); Game.freeze(0.06); Game.styleV *= 0.7;
    FX.burst(this.x, this.y - 14, 10, ['#c8202a', '#7d1018'], 130, 0.5);
    if (this.hp <= 0) { this.hp = 0; this.dead = true; Game.lose(); }
    return true;
  }
}
