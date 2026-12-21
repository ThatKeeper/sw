// Reglas de la partida: oleadas, disparos, objetos, estilo y bucle principal.
const WAVES = [
  ['raider', 'raider', 'raider', 'raider'],
  ['raider', 'raider', 'gunner', 'raider', 'gunner', 'raider', 'gunner'],
  ['brute', 'raider', 'gunner', 'raider', 'gunner', 'raider', 'raider', 'gunner'],
  ['raider', 'raider', 'gunner', 'gunner', 'raider', 'raider', 'brute', 'gunner', 'raider', 'gunner', 'raider', 'raider'],
  ['brute', 'raider', 'gunner', 'gunner', 'raider', 'raider', 'brute', 'gunner', 'raider', 'gunner', 'raider', 'brute', 'raider', 'gunner'],
];
const LEARN = {
  1: ['jump', 'Doble salto', 'Pulsa saltar otra vez en el aire'],
  2: ['hands', 'Manos de pistolero', 'La ventana de ritmo al cargar llega antes: sube el tempo'],
  3: ['fan', 'Abanicado', 'Mantén el disparo para vaciar el tambor de golpe'],
};
const RANKS = [[0, ''], [25, 'Forastero'], [80, 'Bandido'], [160, 'Pistolero'], [260, 'Forajido'], [380, 'Leyenda']];
const STEP = 1 / 120;

const Game = {
  mode: 'title', time: 0, wave: 0, kills: 0, styleV: 0, best: 0, skills: {}, god: false, recent: [],
  enemies: [], shots: [], souls: [], dummyBack: [], queue: [], cam: { x: 0, y: 0 }, shakeV: 0, shakeOn: true, frozen: 0, slow: 0,

  start(wave = 0) {
    World.build(); FX.clear(); VFX.clear();
    this.player = new Player(31 * T, 22 * T);
    this.enemies = []; this.shots = []; this.souls = []; this.dummyBack = []; this.queue = []; this.recent = [];
    this.styleV = 0; this.kills = 0; this.slow = 0; this.frozen = 0; this.brk = 0; this.spawnT = 0; this.acc = 0;
    this.skills = {};
    for (let i = 1; i < wave; i++) if (LEARN[i]) this.skills[LEARN[i][0]] = true;
    this.player.gun.skill = this.skills.hands ? 1 : 0;
    this.wave = 0; this.fighting = false;
    this.snapCam(); this.setMode('play'); UI.hint('');
    if (wave > 0) { this.wave = wave - 1; this.nextWave(); return; }
    for (const [c, r] of [[20, 22], [41, 18], [53, 22]]) this.enemies.push(new Enemy('dummy', c * T, r * T));
    this.toast('Practica con los muñecos', 'Dispara a la campana cuando estés listo');
  },
  setMode(m) { this.mode = m; Input.clear(); UI.mode(m); },
  togglePause() {
    if (this.mode === 'play') this.setMode('pause');
    else if (this.mode === 'pause') { this.setMode('play'); Sfx.init(); }
  },
  toast(a, b) { UI.toast(a, b); },
  freeze(t) { this.frozen = Math.max(this.frozen, t); },
  shake(n) { if (this.shakeOn) this.shakeV = Math.min(10, Math.max(this.shakeV, n)); },
  mouse() { const k = devicePixelRatio / View.s; return { x: Input.mx * k + this.cam.x, y: Input.my * k + this.cam.y }; },

  // Repetir la misma acción vale cada vez menos: se premia variar.
  style(kind, pts) {
    const rep = this.recent.filter(k => k === kind).length;
    this.recent.push(kind); if (this.recent.length > 7) this.recent.shift();
    if (this.fighting) this.styleV = Math.min(460, this.styleV + pts * Math.max(0.15, 1 - rep * 0.28));
  },
  get rank() { let r = 0; RANKS.forEach((k, i) => { if (this.styleV >= k[0]) r = i; }); return r; },

  shoot(p, { fine, fanning }) {
    const a = p.aim + (fanning ? rnd(-0.075, 0.075) : 0), dx = Math.cos(a), dy = Math.sin(a), side = dx > 0 ? 1 : -1;
    const seen = new Set(), ox = p.sx, oy = p.sy;
    const end = World.ray(ox, oy, dx, dy, 640, (x, y) => {
      for (const e of this.enemies) {
        if (e.dead || e.rising > 0 || seen.has(e) || Math.abs(x - e.x) > e.w / 2 + 2 || y > e.y + 1 || y < e.y - e.h - 2) continue;
        seen.add(e);
        const clean = e.damage(CFG.dmg[fine ? 'fine' : 'live'], { dir: side, fine, x, y });
        Sfx.play(clean ? 'hit' : 'clang'); if (clean) this.style('hit', 3);
        if (!fine || e.kind === 'brute') return true;
      }
      for (const b of World.barrels) if (b.on && Math.abs(x - b.x) < 8 && y < b.y && y > b.y - 17) { b.fuse = 0.001; return true; }
      const bell = World.bell, tg = World.target;
      if (Math.hypot(x - bell.x, y - bell.y) < bell.r + 1) { this.ringBell(side); return true; }
      if (!tg.hit && Math.hypot(x - tg.x, y - tg.y) < tg.r + 1) { World.openGate(); VFX.burst(tg.x, tg.y, 34, [PAL.crimson[4], PAL.ember[4]], 0.16, 10); VFX.word('¡CLING!', tg.x, tg.y - 10); return true; }
      return false;
    });
    const near = Math.min(21, end.d);
    FX.line(ox + dx * near, oy + dy * near, end.x, end.y, fine ? PAL.ember[3] : PAL.bone[4], fine ? 3 : 1, fine ? 0.12 : 0.07);
    VFX.shot(p, a, end, fine);
    p.muzzle = 0.045; p.kick = 1; Sfx.play(fine ? 'fine' : 'shot'); this.shake(fine ? 3.5 : 2.4);
    if (!p.ground) { // el retroceso en el aire también sirve para moverse
      p.vx -= dx * CFG.player.airRecoil * 0.6;
      if (dy > 0.3) p.vy = Math.min(p.vy, 40) - dy * CFG.player.airRecoil;
    }
  },
  ringBell(side) {
    const b = World.bell; b.swing = side; Sfx.play('bell'); VFX.bell(b, this.fighting && b.cd <= 0);
    if (!this.fighting) {
      if (this.wave === 0) { this.nextWave(); b.cd = 6; } else this.brk = Math.min(this.brk, 0.01);
      return;
    }
    if (b.cd > 0) return;
    b.cd = 14; this.shake(4); this.style('bell', 24);
    for (const e of this.enemies) if (!(e.rising > 0) && Math.hypot(e.x - b.x, e.y - b.y) < 330) { e.stun = 1.8; e.go('move'); }
  },
  explode(b) {
    b.on = false; b.fuse = 0; const x = b.x, y = b.y - 8, rad = 64;
    Sfx.play('boom'); this.shake(9); this.freeze(0.05); VFX.explosion(x, y, rad);
    for (const e of this.enemies) if (!e.dead && Math.hypot(e.x - x, e.y - e.h / 2 - y) < rad) {
      e.damage(CFG.dmg.barrel, { dir: e.x < x ? -1 : 1, blast: true }); this.style('barrel', 16);
    }
    if (Math.hypot(this.player.x - x, this.player.y - 12 - y) < 42) this.player.hurt(16, x);
    for (const o of World.barrels) if (o !== b && o.on && !o.fuse && Math.hypot(o.x - x, o.y - y) < rad) o.fuse = 0.12;
    if (Math.hypot(68 * T - x, 20 * T - y) < rad) World.breakPlanks();
  },
  hotBrass(p, n) { // los casquillos calientes aturden a quien esté encima
    for (const e of this.enemies) {
      if (e.dead || e.rising > 0 || e.kind === 'brute' || e.kind === 'dummy' || Math.hypot(e.x - p.x, e.y - p.y) > 36) continue;
      e.damage(n, { dir: e.x < p.x ? -1 : 1, y: e.y }); e.stun = Math.max(e.stun, 0.35); if (e.st !== 'lunge') e.go('move');
      this.style('brass', 14);
    }
  },

  nextWave() {
    this.wave++; this.fighting = true; this.enemies = []; this.dummyBack = [];
    let list = WAVES[this.wave - 1];
    if (!list) { list = []; for (let i = 0; i < this.wave * 2 + 5; i++) list.push(i % 5 === 2 ? 'brute' : i % 2 ? 'gunner' : 'raider'); }
    this.queue = list.slice(); this.spawnT = 0.4; this.cap = Math.min(9, 4 + this.wave);
    this.toast('Oleada ' + this.wave, { 1: 'Los muertos oyen la campana', 3: 'El coloso para las balas de frente: rodéalo o espera a que falle' }[this.wave] || '');
  },
  spawn(kind) {
    const p = this.player, far = World.spawns.filter(s => { const d = Math.hypot(s.x - p.x, s.y - p.y); return d > 120 && d < 460; });
    const s = pick(far.length ? far : World.spawns);
    this.enemies.push(new Enemy(kind, s.x + rnd(-8, 8), s.y));
  },
  runWaves(dt) {
    if (!this.fighting) {
      if (this.wave === 0) {
        for (const d of this.dummyBack) if ((d.t -= dt) <= 0) this.enemies.push(new Enemy('dummy', d.x, d.y));
        this.dummyBack = this.dummyBack.filter(d => d.t > 0);
      } else if (this.brk > 0 && (this.brk -= dt) <= 0) this.nextWave();
      return;
    }
    this.spawnT -= dt;
    if (this.queue.length && this.spawnT <= 0 && this.enemies.length < this.cap) { this.spawn(this.queue.shift()); this.spawnT = rnd(0.5, 1.3); }
    if (this.queue.length || this.enemies.length || this.player.dead) return;
    this.fighting = false; this.brk = 8; this.slow = 0.5; World.refill(); Scenery.clean(0.5);
    if (this.wave > this.best) { this.best = this.wave; try { localStorage.setItem('seis-tumbas-mejor', this.best); } catch {} }
    const l = LEARN[this.wave];
    if (l && !this.skills[l[0]]) {
      this.skills[l[0]] = true; if (l[0] === 'hands') this.player.gun.skill = 1;
      Sfx.play('learn'); this.toast('Aprendes: ' + l[1], l[2]);
    } else this.toast('Oleada superada', this.wave === 5 ? 'Has completado la demo. A partir de aquí no hay final' : '');
  },
  lose() { this.slow = 1.1; this.deadT = 0.9; const p = this.player; VFX.ink(p.x, p.y - 14, 0, 26, PAL.ink, 1.6); VFX.ink(p.x, p.y - 14, 0, 14, PAL.crimson[3], 1.4); VFX.concentrate(p.x, p.y - 14, 0.35, PAL.crimson[1]); },

  step(dt) {
    if (this.frozen > 0) { this.frozen -= dt; return; }
    if (this.slow > 0) { this.slow -= dt; dt *= 0.35; }
    this.time += dt;
    const p = this.player;
    if (!p.dead) p.update(dt);
    else {
      p.vy = Math.min(CFG.maxFall, p.vy + CFG.gravity * dt); p.vx *= Math.pow(0.05, dt); p.flash = p.hurtT = 0; World.move(p, dt);
      if ((this.deadT -= dt) <= 0) return this.setMode('dead');
    }
    p.muzzle = Math.max(0, (p.muzzle || 0) - dt);
    for (const e of this.enemies) if (!e.dead) e.update(dt);
    this.enemies = this.enemies.filter(e => !e.dead);
    World.update(dt); this.updateShots(dt); this.updateSouls(dt); FX.update(dt); this.runWaves(dt);
    this.styleV = Math.max(0, this.styleV - dt * (5 + this.rank * 3.2));
    this.moveCam(dt);
  },
  updateShots(dt) {
    const p = this.player;
    for (const b of this.shots) {
      b.life -= dt; b.x += b.vx * dt; b.y += b.vy * dt;
      if (b.wave) { // onda de choque: corre por el suelo, se salta
        if (World.solidPx(b.x, b.y) || (!World.solidPx(b.x, b.y + 8) && World.at(Math.floor(b.x / T), Math.floor((b.y + 8) / T)) !== PLAT)) b.life = 0;
        if (Math.random() < dt * 60) FX.add(b.x, b.y + 4, rnd(-20, 20), rnd(-130, -50), 0.35, pick(['#bd9355', '#4d3120']), 3, 400);
        if (Math.abs(b.x - p.x) < 11 && p.y > b.y - 6 && p.y - p.h < b.y) p.hurt(b.dmg, b.x - b.vx);
        continue;
      }
      if (World.solidPx(b.x, b.y)) { b.life = 0; VFX.burst(b.x, b.y, 13, [PAL.violet[3], PAL.violet[4]], 0.1, 6); continue; }
      if (b.mine) {
        for (const e of this.enemies) if (!e.dead && !(e.rising > 0) && Math.abs(b.x - e.x) < e.w / 2 + 5 && b.y < e.y && b.y > e.y - e.h - 4) {
          e.damage(CFG.dmg.parry, { dir: Math.sign(b.vx), fine: true, x: b.x, y: b.y }); Sfx.play('hit'); this.freeze(0.05); b.life = 0; break;
        }
        for (const k of World.barrels) if (k.on && Math.abs(b.x - k.x) < 12 && b.y < k.y && b.y > k.y - 18) { k.fuse = 0.001; b.life = 0; }
      } else if (Math.abs(b.x - p.x) < 7 && b.y < p.y && b.y > p.y - p.h && !p.dead) {
        if (p.dashT > 0 && !b.dodged) { b.dodged = true; this.style('dodge', 10); }
        if (p.hurt(b.dmg, b.x - b.vx)) b.life = 0;
      }
    }
    this.shots = this.shots.filter(b => b.life > 0);
  },
  updateSouls(dt) { // curan, pero hay que acercarse a por ellas
    const p = this.player;
    for (const s of this.souls) {
      s.t -= dt; const dx = p.x - s.x, dy = p.y - 14 - s.y, d = Math.hypot(dx, dy) || 1;
      if (d < 82 && s.t < 6.7 && !p.dead) { s.vx += dx / d * 1500 * dt; s.vy += dy / d * 1500 * dt; s.vx *= 1 - 4 * dt; s.vy *= 1 - 4 * dt; }
      else { s.vx *= 1 - 3 * dt; s.vy = s.vy * (1 - 3 * dt) + Math.sin(this.time * 4 + s.x) * 40 * dt; }
      const nx = s.x + s.vx * dt, ny = s.y + s.vy * dt;
      if (!World.solidPx(nx, s.y)) s.x = nx; if (!World.solidPx(s.x, ny)) s.y = ny;
      if (d < 12 && !p.dead) { s.t = 0; p.heal(4); this.soulN = ((this.soulN || 0) + 1) % 6; Sfx.play('soul', this.soulN); VFX.streaks(p.x, p.y - 14, -Math.PI / 2, 0.8, 3, 24, PAL.ember[3], 0.14, false); }
    }
    this.souls = this.souls.filter(s => s.t > 0);
  },
  camTarget() {
    const p = this.player, k = devicePixelRatio / View.s;
    const lx = (Input.mx * k - View.w / 2) * 0.24, ly = (Input.my * k - View.h / 2) * 0.3;
    const cx = p.x + clamp(lx, -70, 70) - View.w / 2, cy = p.y - 24 + clamp(ly, -60, 60) - View.h / 2;
    return { x: View.w >= WORLD_W ? (WORLD_W - View.w) / 2 : clamp(cx, 0, WORLD_W - View.w), y: Math.min(cy, WORLD_H - View.h) };
  },
  snapCam() { const c = this.camTarget(); this.cam.x = c.x; this.cam.y = c.y; },
  moveCam(dt) {
    const c = this.camTarget(), k = 1 - Math.pow(0.0015, dt);
    this.cam.x += (c.x - this.cam.x) * k; this.cam.y += (c.y - this.cam.y) * k;
    this.shakeV = Math.max(0, this.shakeV - dt * 26);
  },

  loop(now) {
    requestAnimationFrame(t => Game.loop(t));
    const dt = Math.min(0.05, Math.max(0, now - (this.last ?? now)) / 1000); this.last = now;
    Sfx.heat = this.mode === 'play' && this.fighting ? 1 : 0;
    if (this.mode === 'play') {
      this.acc += dt;
      while (this.acc >= STEP && this.mode === 'play') { this.step(STEP); this.acc -= STEP; }
    } else if (this.mode === 'title') {
      this.time += dt; World.update(dt); // el pistolero espera junto a la zanja mientras la cámara respira
      this.cam.x = this.player.x - View.w * (View.w > 330 ? 0.7 : 0.5) + Math.sin(this.time * 0.25) * 5; this.cam.y = WORLD_H - View.h - 8;
    }
    Render.tick(dt); Render.frame(); UI.update();
  },
};
