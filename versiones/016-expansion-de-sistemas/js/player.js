// Pistolero: movimiento, puñetazo con el arma y puente entre los controles y el revólver.
class Player {
  constructor(x, y) {
    const P = CFG.player;
    Object.assign(this, { x, y, w: P.w, h: P.h, vx: 0, vy: 0, face: 1, hp: P.hp, maxHp: P.hp, ground: true, drop: 0,
      coyote: 0, jumpBuf: 0, airJumps: 0, dashT: 0, dashes: P.dashCharges, inv: 0, whipT: 0, whipCd: 0, hurtT: 0,
      kick: 0, flash: 0, run: 0, aim: 0, gunAng: 0, gunDist: 9, handT: 0, spin: 0, dead: false });
    this.gun = new Revolver((ev, d) => this.onGun(ev, d)); this.guns = { revolver: this.gun };
    this.swap = 0; this.flaskT = 0; this.lassoCd = 0; this.combo = 0; this.comboT = 0; this.fresh = 0; this.stepD = 0; Feats.reset(this);
  }
  get maxDash() { const P = CFG.player; return (Game.camp && Camp.up('espuela')) || Asist.dash === 1 ? P.dashMax : P.dashCharges; }
  // Cambiar de arma es inmediato, pero la que sale tarda un suspiro en apuntar
  draw(kind) {
    const g = this.guns[kind]; if (!g || g === this.gun || Eye.on) return; if (this.gun.state !== 'closed' && this.gun.latchRelease) { this.gun.slam(); }
    Wheel.last = this.gun.kind; this.gun = g; g.cool = Math.max(g.cool, 0.1); this.swap = 0.16; this.fresh = 1; this.twirl(kind === 'revolver'); Hud.rot = null; Sfx.play('desenfunda'); UI.weapon(kind);
  }
  // Giro del revólver sobre el dedo. No estorba: cualquier acción con el arma lo corta en seco.
  twirl(on = true) { this.holster = false; this.calm = 0; this.drawT = on ? CFG.gun.draw : 0; if (on) Sfx.play('giro'); }
  // Tras un rato tranquilo enfunda; en cuanto mueves la mira o alguien te ve, desenfunda
  holsters(dt, m) {
    const g = this.gun, moved = Math.hypot(Input.mx - (this.mx0 ?? Input.mx), Input.my - (this.my0 ?? Input.my)); if (moved > 14) { this.mx0 = Input.mx; this.my0 = Input.my; }
    this.mx0 ??= Input.mx; this.my0 ??= Input.my; const busy = g.kind !== 'revolver' || g.state !== 'closed' || g.fan || this.kick > 0.2 || this.whipT > 0 || this.hurtT > 0 || Game.fighting || Eye.on || moved > 14 || Input.held('Mouse0', 'KeyR') || Game.enemies.some(e => e.alert && !e.dead && e.kind !== 'dummy');
    this.calm = busy ? 0 : (this.calm || 0) + dt; if (this.holster && busy) this.twirl(g.state === 'closed' && this.kick < 0.2 && !Input.held('Mouse0')); else if (this.calm > 4 && !this.holster) { this.holster = true; Sfx.play('enfunda'); }
  }
  get sx() { return this.x + this.face; }
  get sy() { return this.y - 18; }

  update(dt) {
    const P = CFG.player, I = Input;
    for (const k of ['coyote', 'jumpBuf', 'drop', 'inv', 'whipT', 'whipCd', 'hurtT', 'flash', 'handT', 'swap', 'lassoCd', 'comboT', 'fresh', 'roped', 'duel', 'blessT', 'still', 'drawT', 'fanT', 'fanHold', 'guard']) this[k] = Math.max(0, (this[k] || 0) - dt);
    this.kick *= Math.pow(0.0008, dt);
    const m = Game.mouse(); if (!Wheel.on) this.aim = Aid.aim(this, Math.atan2(m.y - this.sy, m.x - this.sx));
    if (!Wheel.on && Math.abs(m.x - this.x) > 2) this.face = m.x > this.x ? 1 : -1;

    this.sip(dt); const bound = this.roped > 0 || this.duel > 0 || this.still > 0, dir = bound ? 0 : I.held('KeyD', 'ArrowRight') - I.held('KeyA', 'ArrowLeft');
    Feats.tick(this, dt); Soltura.tick(this, dir, dt); if (this.duel > 0) { I.take('Space', 'KeyW', 'ArrowUp', 'ShiftLeft', 'ShiftRight', 'KeyS', 'ArrowDown'); }
    if (I.take('Space', 'KeyW', 'ArrowUp')) this.jumpBuf = P.jumpBuffer;
    if (I.take('KeyS', 'ArrowDown') && this.onPlat) { this.dropY = this.y; this.drop = 0.16; this.y += 1; }

    // Dash en ocho direcciones
    if (this.embargo && (this.embargo.t -= dt) <= 0) this.embargo = null;
    this.dashes = Math.min(this.maxDash, this.dashes + dt / P.dashRegen * Otra.regen * (Game.camp && Camp.up('galope') ? 1.5 : 1) * (this.dashT > 0 ? 1 : this.ground ? P.dashGround : P.dashAir)); if (I.take('ShiftLeft', 'ShiftRight')) this.dashBuf = P.dashBuffer;
    if (this.dashBuf > 0 && !bound && this.dashes >= 1 && this.dashT <= 0) { this.stopSip(); this.dashBuf = 0;
      let dx = dir, dy = I.held('KeyS', 'ArrowDown') - I.held('KeyW', 'ArrowUp');
      if (!dx && !dy) dx = this.face;
      const n = Math.hypot(dx, dy);
      this.hook = null; if (Asist.dash < 2) this.dashes--; this.dashN = (this.dashN || 0) + 1; this.dashT = P.dashTime; this.inv = Math.max(this.inv, P.dashInv);
      Feats.dash(this, dx, dy, n); this.slide = 0;
      Sfx.play('dash'); VFX.dash(this);
      if (this.gun.state !== 'closed') Game.style('dash', 4);
    }

    if (this.hook) this.reel(dt, dir);
    else if (this.dashT > 0) {
      if (Game.camp && Camp.up('sombra')) for (const e of Game.enemies) if (!e.dead && !(e.rising > 0) && e.shadow !== this.dashN && Math.abs(e.x - this.x) < e.w / 2 + 9 && Math.abs(e.y - this.y) < 30) { e.shadow = this.dashN; e.damage(12, { dir: Math.sign(this.vx) || 1, melee: true, x: e.x, y: e.y - 12 }); }
      this.dashT -= dt;
      if (this.dashT <= 0) Feats.dashDone(this);
    } else if (this.dive) Feats.diving(this, dt);
    else if (Feats.ground(this, dir, dt)) this.vy = Math.min(CFG.maxFall, this.vy + CFG.gravity * Trastorno.peso(this) * dt);
    else {
      const [ag, fr] = this.ground ? Soltura.suelo(this) : [1, 1], torpe = this.ground ? Soltura.torpe : 1, top = P.run * (this.drinking ? CFG.flask.slow : 1), over = Math.abs(this.vx) > top && Math.sign(this.vx) === dir && !this.drinking;
      if (over) this.vx = approach(this.vx, dir * P.run, (this.ground ? this.flowT > 0 ? 0 : CFG.moves.landDrag : CFG.moves.airDrag) * dt);
      else if (this.steer > 0 && dir === this.steerX) ; // recién salido de una coz: la pared no te vuelve a atrapar
      else this.vx = approach(this.vx, dir * top, (dir ? (this.ground ? P.accel * ag * torpe : P.airAccel) : (this.ground ? P.friction * fr : P.airAccel * 0.5)) * dt);
      if (torpe < 1 && dir) this.vx = clamp(this.vx, -top * 0.45, top * 0.45);
      this.vy = Math.min(CFG.maxFall, this.vy + CFG.gravity * Trastorno.peso(this) * dt);
    }

    // Salto: con margen al dejar el borde y al pulsar antes de aterrizar
    if (Asist.jumps) this.airJumps = Math.max(1, this.airJumps);
    if (this.jumpBuf > 0 && !this.drinking && !Feats.jump(this, dir)) {
      const base = this.ground || this.coyote > 0;
      if (base || this.airJumps > 0) {
        if (!base) { this.airJumps--; this.spin = 1; }
        VFX.jump(this, !base);
        this.dashT = 0; this.dive = null; this.slide = 0;
        this.vy = -P.jump * (base ? 1 : 0.94); this.ground = false; this.coyote = 0; this.jumpBuf = 0; this.cut = true;
        Sfx.play(base ? 'jump' : 'jump2');
      }
    }
    if (this.cut && this.vy < 0 && !I.held('Space', 'KeyW', 'ArrowUp')) { this.vy *= P.jumpCut; this.cut = false; }
    if (this.vy >= 0) this.cut = false;

    const was = this.ground;
    if (this.dive && this.jumpBuf > 0) this.jumpBuf += dt; Feats.corners(this, dt); World.move(this, dt); if (this.ground && this.dive) Feats.slam(this); if (this.dashT > 0 || this.dashEnd > 0) Feats.skim(this);
    if (this.ground) {
      this.coyote = P.coyote; this.airJumps = Game.skills.jump ? 1 : 0; if (!was) Soltura.land(this, dir);
      if (!was && this.fallV > 180 && !(this.bump > 0)) { Sfx.play('land'); VFX.land(this, this.fallV); Render.v.land = Math.max(Render.v.land, 0.09); }
      this.run += this.vx * dt * 0.085;
      this.stepD += Math.abs(this.vx) * dt; if (this.stepD > 46) { this.stepD = 0; Sfx.play('paso', Game.camp ? Camp.floor : 0); }
      if (!Entorno.on && Math.abs(this.vx) > 120 && Math.random() < dt * 14) FX.add(this.x, this.y - 1, -this.vx * 0.15, rnd(-30, -5), 0.35, '#b08a58', 2, 60);
    }
    this.spin = Math.max(0, this.spin - dt * 3.2);

    // Manos: cada tecla es una acción física independiente
    const g = this.gun;
    if (I.take('KeyR')) g.latchPress();
    if (I.takeUp('KeyR') || !I.held('KeyR')) g.latchRelease();
    if (Game.camp) this.campKeys(I, m);
    if (I.take('KeyE')) g.eject();
    if (this.drinking) I.take('Mouse2', 'KeyF', 'Mouse1', 'Mouse0');
    if (I.take('Mouse2') && !(Game.camp && Special.press(this))) g.insert(); if (Game.camp) Special.update(dt, this);
    if (I.take('KeyF', 'Mouse1')) { if (this.whipCd > 0 && !this.drinking) Soltura.apunta(this, 'golpe'); this.whip(); } else if (this.whipCd <= 0 && Soltura.toma(this, 'golpe')) this.whip();
    if (Eye.on || this.swap > 0) { if (I.take('Mouse0')) { if (Eye.on) !Eye.firing && Eye.mark(m); else Soltura.apunta(this, 'tiro'); } }
    else if (this.embargo && this.embargo.k === g.kind) { if (I.take('Mouse0')) { Sfx.play('nope'); UI.say('Arma embargada: cambia a otra'); } }
    else if (I.take('Mouse0') || Soltura.toma(this, 'tiro')) Otra.gun(g.kind) ? g.trigger() : Otra.foul();
    else if (Game.skills.fan && I.held('Mouse0') && g.fan && g.state === 'closed') g.trigger(true);
    if (!I.held('Mouse0')) g.fan = false;
    g.update(dt); this.holsters(dt, m); if (g.state !== 'closed' || this.kick > 0.5) this.drawT = 0;
    if (this.whipT > 0) this.whipHits(); else if (this.guard > 0) this.deflect(14);

    // Pose del arma (solo visual)
    const open = g.state === 'open' || g.state === 'opening', loose = g.state === 'latched';
    const flat = Math.atan2(Math.sin(this.aim), Math.cos(this.aim) * this.face);
    const target = open ? (g.ejectT > 0 ? -1.75 : -0.75) : loose ? flat * 0.6 - 0.35 : flat;
    this.gunAng += (target - this.gunAng) * Math.min(1, dt * (open ? 28 : 45));
    this.gunDist += ((open ? 7 : 9) - this.gunDist) * Math.min(1, dt * 25);

    const W = World; if (!W.arena) return;
    if (W.bottle.on && this.hp < this.maxHp && Math.hypot(this.x - W.bottle.x, this.y - W.bottle.y) < 14) {
      W.bottle.on = false; this.heal(50); Sfx.play('learn'); Game.toast('Whisky del minero', '+50 de salud');
    }
    if (W.relic.on && Math.hypot(this.x - W.relic.x, this.y - W.relic.y) < 16) {
      W.relic.on = false; if (Game.camp) Camp.set('seis_reliquia'); this.maxHp += 30; this.heal(130); Sfx.play('learn'); Game.toast('Herradura de Seis Tumbas', '+30 de salud máxima');
    }
  }
  // Teclas que solo existen en la campaña
  campKeys(I, m) {
    if (I.take('KeyV')) Eye.toggle();
    if (I.take('KeyG', 'KeyH')) this.drink();
    if (I.take('KeyC')) { if (this.lassoCd > 0) Soltura.apunta(this, 'lazo'); else this.lasso(m); } else if (this.lassoCd <= 0 && Soltura.toma(this, 'lazo')) this.lasso(m);
    WEAPON_ORDER.forEach((k, i) => { if (I.take('Digit' + (i + 1))) this.draw(k); });
    const w = I.wheel; if (w) { I.wheel = 0; const own = WEAPON_ORDER.filter(k => this.guns[k]), i = own.indexOf(this.gun.kind); this.draw(own[(i + Math.sign(w) + own.length) % own.length]); }
    this.gun.blessed = this.blessT > 0;
    if (Camp.near && I.take('KeyE')) Camp.interact(Camp.near);
  }
  // LA PETACA. Beber frena y ocupa las dos manos; el trago cuenta a mitad del gesto, y hasta entonces un golpe lo estropea sin gastarlo.
  get sipTime() { return CFG.flask.time * (Camp.up('licor') ? 0.67 : 1); }
  get sipHeal() { return CFG.flask.heal + (Camp.up('licor') ? 15 : 0) + Camp.count('solera:') * 10 + (Exped.done('eclipse') ? 25 : 0); }
  drink() {
    if (this.drinking || this.hp >= this.maxHp || this.hook || this.dashT > 0 || Eye.on) return; if (Camp.S.flasks <= 0 && !Asist.flask) { Sfx.play('nope'); return UI.say('No queda nada en la petaca. Descansa o compra un trago'); }
    if (this.gun.state !== 'closed') this.gun.kind === 'fusil' ? this.gun.latchRelease() : this.gun.slam(); this.drinking = true; this.gulped = false; this.flaskT = this.flaskMax = this.sipTime; this.holster = false; Sfx.play('petaca');
  }
  sip(dt) {
    if (this.pour > 0) { const n = Math.min(this.pour, this.pourV * dt); this.pour -= n; this.heal(n); if (Math.random() < dt * 26) FX.add(this.x + rnd(-7, 7), this.y - rnd(2, 22), 0, rnd(-60, -25), 0.6, pick([PAL.ember[3], PAL.ember[4], PAL.crimson[4]]), 2, -30); }
    if (!this.drinking) return; this.flaskT -= dt;
    if (!this.gulped && this.flaskT < this.flaskMax * (1 - CFG.flask.gulp)) { this.gulped = true; if (!Asist.flask) Camp.S.flasks--; this.pour = this.sipHeal; this.pourV = this.pour / CFG.flask.pour; if (Exped.done('apuntar')) this.inv = Math.max(this.inv, 1); Sfx.play('learn'); VFX.streaks(this.x, this.y - 14, -Math.PI / 2, 1.1, 9, 44, PAL.ember[3], 0.3, false); VFX.ringOut(this.x, this.y - 14, 26, PAL.ember[3]); }
    if (this.flaskT <= 0) this.stopSip();
  }
  stopSip() { if (!this.drinking) return; if (!this.gulped) UI.say('Se derrama el trago'); this.drinking = false; this.flaskT = 0; }
  // Lazo: se engancha a los ganchos, atrae a los ligeros y te lleva hasta los pesados
  lasso(m) {
    if (!Camp.has('h_lazo') || this.lassoCd > 0) return; const L = CFG.lasso; let best = null;
    for (const h of World.hooks || []) { const d = Math.hypot(h.x - this.x, h.y - this.y + 18); if (d < L.range && d > 20 && h.y < this.y && World.sees(this.x, this.y - 18, h.x, h.y)) { const w = Math.hypot(h.x - m.x, h.y - m.y); if (!best || w < best.w) best = { x: h.x, y: h.y, w, t: 0 }; } }
    let foe = null; for (const e of Game.enemies) { if (e.dead || e.under || e.rising > 0 || (KINDS[e.kind].ghost && !e.solid)) continue; const d = Math.hypot(e.x - this.x, e.y - this.y), w = Math.hypot(e.x - m.x, e.y - e.h / 2 - m.y); if (d < L.range && w < 42 && (!foe || w < foe.w) && World.sees(this.x, this.y - 18, e.x, e.y - e.h / 2)) foe = { e, w }; }
    if (!best && !foe) { Sfx.play('nope'); return; } this.lassoCd = L.cd; Sfx.play('lazo');
    if (foe && (!best || foe.w < best.w)) {
      const e = foe.e, s = Math.sign(this.x - e.x) || 1; this.rope = { x: e.x, y: e.y - e.h / 2, t: 0.22 };
      if (KINDS[e.kind].heavy) { this.hook = { x: e.x - Math.sign(e.x - this.x) * (e.w / 2 + 12), y: e.y - 30, t: 0.3 }; } else { e.vx = s * 420; e.vy = -150; e.ground = false; e.stun = Math.max(e.stun, 0.75); e.wake(); e.go('move'); Game.style('lasso', 14); }
      return;
    }
    this.hook = best; this.dashT = 0; this.dive = null; this.slide = 0; this.ground = false; this.vy = Math.min(this.vy, -60);
  }
  reel(dt, dir) {
    const h = this.hook, dx = h.x - this.x, dy = h.y - (this.y - 14), d = Math.hypot(dx, dy); this.rope = { x: h.x, y: h.y, t: 0.05 };
    if (d < 16 || h.t > 0.75) { this.vy = -CFG.lasso.pull * 0.72; this.vx = (dir || 0) * 150; this.hook = null; this.airJumps = Game.skills.jump ? 1 : 0; return; }
    this.vx = dx / d * CFG.lasso.pull; this.vy = dy / d * CFG.lasso.pull; h.t += dt;
  }
  execute(e) { // remate sobre un enemigo rendido
    this.whipCd = 0.5; this.whipT = 0.13; this.whipDone = new Set([e]); this.whipOpen = true; this.whipDir = this.face = e.x > this.x ? 1 : -1; this.inv = Math.max(this.inv, 0.6); this.vx = this.face * 60; this.dashes = this.maxDash; this.dive = null; this.whipDown = false;
    Sfx.play('ejecuta'); Game.freeze(0.16); Game.shake(7); Game.slow = 0.35; Eye.gain('exec'); Game.style('exec', 45); this.heal(CFG.exec.heal); if (Camp.up('bendita')) this.blessT = 6; if (Camp.up('verdugo')) this.gun.refill();
    VFX.word('¡BANG!', e.x, e.y - e.h, true); VFX.concentrate(e.x, e.y - e.h / 2, 0.25, PAL.crimson[2]); e.lastHead = true; e.damage(9999, { dir: this.face, melee: true, exec: true, fine: true, x: e.x, y: e.y - e.h + 4 });
  }
  heal(n) { this.hp = Math.max(this.hp, Math.min(this.maxHp, this.hp + n)); }

  onGun(ev, d) {
    const hx = this.x + this.face * 8, hy = this.y - 19;
    switch (ev) {
      case 'shot': this.drawT = 0; this.holster = false; if (d.fanning) { this.fanT = CFG.gun.fanDelay; this.fanHold = 0.26; Sfx.play('martillo'); } Game.shoot(this, d); break;
      case 'lever': Sfx.play(d.good ? 'palancaBien' : 'palanca'); FX.add(hx, hy, -this.face * rnd(20, 70), -130, 4, '#d9a441', 2, 700, 0.45, true); break;
      case 'bolt': Sfx.play('cerrojo'); break; case 'clip': Sfx.play('peine'); break; case 'jam': case 'needBolt': Sfx.play('nope'); break;
      case 'latch': case 'swing': case 'open': case 'dry': Sfx.play(ev); break;
      case 'close': Sfx.play('swing'); break;
      case 'closed': case 'slam': Sfx.play('closed'); break;
      case 'eject':
        Sfx.play('eject'); this.handT = 0.12;
        for (let i = 0; i < d; i++) FX.add(hx, hy + 2, -this.face * rnd(10, 90) + this.vx * 0.4, rnd(-150, -40), 5, '#d9a441', 2, 700, 0.45, true);
        if (d) Game.hotBrass(this, d);
        break;
      case 'insert': Sfx.play(d.fine ? 'insertFine' : 'insert', d.chain); this.handT = 0.12; break;
      case 'fumble': Sfx.play('fumble'); FX.add(hx, hy, rnd(-30, 30), -110, 3, '#f0c860', 2, 700, 0.4, true); break;
      case 'blocked': case 'full': case 'needOpen': Sfx.play('nope'); break;
    }
    VFX.gun(this, ev, d); UI.gunEvent(ev);
  }

  whip() {
    if (this.whipCd > 0) return;
    if (Game.camp) { const e = Game.enemies.find(e => e.broken > 0 && !e.dead && Math.hypot(e.x - this.x, (e.y - this.y) * 0.8) < 46); if (e) return this.execute(e); this.combo = this.comboT > 0 ? (this.combo + 1) % 3 : 0; this.comboT = 0.75; }
    this.whipOpen = this.gun.slam();
    this.whipT = 0.13; this.guard = Asist.wide ? 0.34 : 0; this.whipCd = 0.36; this.whipDone = new Set(); this.whipDir = this.face; this.whipDown = false; this.ram = 0; Feats.whip(this);
    if (!this.ram && !this.whipDown) this.vx += this.face * 70; Sfx.play('whip');
  }
  reach(big) { const dn = this.whipDown, cx = this.x + (dn ? 0 : this.whipDir * 18), cy = this.y - (dn ? -9 : 14); return (x, y, hw, hh) => Math.abs(x - cx) < 20 + big + hw && Math.abs(y - cy) < 19 + hh; }
  deflect(big) {
    const inside = this.reach(big);
    for (const b of Game.shots) if (!b.mine && !b.wave && inside(b.x, b.y, 4, 4)) { // devolver la bala con el arma
      if (b.kind === 'pillar') continue;
      b.mine = true; b.vx = Math.cos(this.aim) * 620; b.vy = Math.sin(this.aim) * 620; b.life = 1.2; b.grav = 0; Contra.bala(this, b); Eye.gain('parry'); this.dashes = Math.min(this.maxDash, this.dashes + 1); if (Game.camp && Camp.up('reflejos')) for (let i = 0; i < 2; i++) { const g = this.gun, k = g.ch.findIndex(c => c === SPENT || c === EMPTY); if (g.kind === 'revolver' && k >= 0) g.ch[k] = FINE; }
      Sfx.play('parry'); Game.freeze(0.09); Game.shake(4); VFX.parry(this, b); Game.style('parry', 30); this.heal(CFG.parryHeal); this.inv = Math.max(this.inv, 0.25);
    }
  }
  whipHits() {
    const dn = this.whipDown, big = Game.camp && (this.combo === 2 || Camp.up('reflejos')) ? 5 : 0, inside = this.reach(big); this.deflect(big + (Asist.wide ? 14 : 0));
    for (const e of Game.enemies) {
      if (e.rising > 0 || e.dead || this.whipDone.has(e) || !inside(e.x, e.y - e.h / 2, e.w / 2, e.h / 2)) continue;
      this.whipDone.add(e); Contra.cruza(this, e);
      const k = Game.camp ? (this.combo === 2 ? 1.7 : 1) * (Camp.up('culata') ? 1.5 : 1) * (this.gun.loaded === 0 && Exped.done('sexto') ? 2 : 1) : 1, ram = this.ram > 0 ? this.ramK : 1;
      const hit = e.damage((this.whipOpen ? CFG.dmg.whipOpen : CFG.dmg.whip) * k * ram, { dir: this.whipDir, melee: true, x: e.x - this.whipDir * 5, y: this.y - 16 });
      Game.freeze(0.05); Game.shake(3); Sfx.play(hit ? 'thud' : 'clang'); Game.style(this.whipOpen ? 'slam' : 'whip', this.whipOpen ? 14 : 8); if (dn) return Feats.bounce(this); if (ram > 1) Feats.rammed(this, e);
    }
    if (dn && this.vy > -60 && [-6, 0, 6].some(d => World.at(Math.floor((this.x + d) / T), Math.floor((this.y + 9) / T)) === SPIKE)) { this.inv = Math.max(this.inv, 0.1); Sfx.play('clang'); VFX.burst(this.x, this.y + 6, 14, [PAL.bone[4], '#ffffff'], 0.1, 7); return Feats.bounce(this); }
    if (Game.camp) Artes.golpe(this.x + (dn ? 0 : this.whipDir * 18), this.y - 14, 12, dn ? 0 : this.whipDir, 170);
    if (World.arena) { if (inside(68 * T + 8, 20 * T, 8, 24)) World.breakPlanks(); }
  }

  hurt(n, fromX, trap) {
    if (this.inv > 0 || this.dead || Game.god || Asist.god) return false; if (Contra.para(this, fromX, trap)) return false; if (!(n = Asist.wound(trap ? n : Otra.ouch(n), trap))) return false; if (!trap) n = Velada.hiere(n);
    if (Game.camp) { if (Camp.boss && Camp.boss.on) n = Math.round(n * (KINDS[Camp.boss.e.kind].might || 1) * (Camp.boss.e.plus ? Bravo.MIGHT : 1)); if (Camp.up('cuero')) n = Math.ceil(n * 0.85); if (this.hp - n <= 0 && Camp.up('aguante') && !Camp.S.lastStand) { Camp.S.lastStand = true; n = Math.max(0, this.hp - 1); Game.toast('Todavía no', 'La sexta tumba te rechaza una vez'); Sfx.play('bell'); Game.slow = 0.6; } }
    Logros.hits++; this.stopSip(); this.hook = null; this.hp -= n; this.inv = CFG.player.hurtInv * (Game.camp && Camp.up('costra') ? 2 : 1); this.hurtT = 0.2; this.flash = 0.12; this.dashT = 0; this.dive = null; this.slide = 0; this.trick = null;
    this.vx = (this.x < fromX ? -1 : 1) * 170; this.vy = Math.min(this.vy, -120);
    Sfx.play('hurt'); Game.shake(6); Game.freeze(0.06); Game.styleV *= 0.7;
    VFX.playerHurt(this, this.x < fromX ? -1 : 1);
    if (this.hp <= 0 && Game.camp && Camp.one('prologo')) { this.hp = 1; this.inv = 2; if (Camp.amb) { Camp.amb = null; Game.fighting = false; Game.enemies = Game.enemies.filter(e => !e.amb); Game.slow = 0.8; Camp.seal(false); Game.later(0.5, () => Prologo.taken()); } return true; } // aquella noche no se muere: se cae preso
    if (this.hp <= 0 && Asist.rise(this)) return true;
    if (this.hp <= 0) { this.hp = 0; this.dead = true; Game.lose(); }
    return true;
  }
}
