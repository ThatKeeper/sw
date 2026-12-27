// Reglas de la partida, comunes a la campaña y al modo Oleadas: oleadas, disparos, objetos, estilo y bucle principal.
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
  camp: false, fighting: false, delayed: [],     // camp: la partida en curso es la campaña (js/campaign/camp.js)

  start(wave = 0) {
    this.camp = false; Eye.reset(); Eye.v = 0; this.delayed = []; Hud.boss = null; Decor.arena(); Render.skyFor(null); Sfx.scene(); World.build(); FX.clear(); VFX.clear();
    this.player = new Player(31 * T, 22 * T);
    this.enemies = []; this.shots = []; this.souls = []; this.dummyBack = []; this.queue = []; this.recent = [];
    this.styleV = 0; this.kills = 0; this.slow = 0; this.frozen = 0; this.brk = 0; this.spawnT = 0; this.acc = 0;
    this.skills = {};
    for (let i = 1; i < wave; i++) if (LEARN[i]) this.skills[LEARN[i][0]] = true;
    this.player.gun.skill = this.skills.hands ? 1 : 0;
    this.wave = 0; this.fighting = false;
    this.snapCam(); this.setMode('play'); UI.hint('');
    Asist.fresh(); if (wave > 0) { this.wave = wave - 1; this.nextWave(); return; }
    for (const [c, r] of [[20, 22], [41, 18], [53, 22]]) this.enemies.push(new Enemy('dummy', c * T, r * T));
    this.toast('Practica con los muñecos', 'Dispara a la campana cuando estés listo');
  },
  toTitle() { // vuelve a la portada con la arena de fondo
    if (Trial.on) { Trial.restore(); Camp.room = Rooms.live(ROOMS[Camp.S.room]); const S = Camp.S; try { localStorage.setItem(Camp.key(Camp.slot), JSON.stringify(S)); } catch {} Cloud.touch(Camp.slot); } delete document.body.dataset.mudo;
    this.camp = false; this.fighting = false; Eye.reset(); Hud.boss = null; this.enemies = []; this.shots = []; this.souls = []; this.delayed = []; FX.clear(); VFX.clear(); this.shakeV = 0; Covers.set(); Sfx.scene(null); this.setMode('title'); Cloud.back();
  },
  setMode(m) { this.mode = m; Wheel.on = false; delete document.body.dataset.wheel; Input.clear(); UI.mode(m); },
  togglePause() {
    if (this.mode === 'play') this.setMode('pause');
    else if (this.mode === 'pause') { this.setMode('play'); Sfx.init(); }
  },
  toast(a, b) { UI.toast(a, b); },
  banner(a, b) { UI.toast(a, b); },
  freeze(t) { this.frozen = Math.max(this.frozen, Impacto.parada(t)); },
  shake(n) { if (this.shakeOn) this.shakeV = Math.min(10, Math.max(this.shakeV, n)); },
  mouse() { const k = View.dpr / View.s, [x, y] = Encuadre.raton(Input.mx * k, Input.my * k); return { x: x + this.cam.x, y: y + this.cam.y }; },

  // Repetir la misma acción vale cada vez menos: se premia variar.
  style(kind, pts) {
    const rep = this.recent.filter(k => k === kind).length;
    this.recent.push(kind); if (this.recent.length > 7) this.recent.shift();
    if (this.fighting) this.styleV = Math.min(460, this.styleV + pts * Math.max(0.15, 1 - rep * 0.28));
  },
  get rank() { let r = 0; RANKS.forEach((k, i) => { if (this.styleV >= k[0]) r = i; }); return r; },

  gunSound(kind, fine) { return { revolver: fine ? 'fine' : 'shot', carabina: 'carabina', recortada: 'escopeta', fusil: 'fusil' }[kind]; },
  later(t, fn) { this.delayed.push({ t, fn }); },
  // Un disparo de cualquier arma. Los números salen de WEAPON; las mejoras de la campaña los modifican aquí.
  shoot(p, { fine, fanning, both, burst }) {
    const g = p.gun, W = WEAPON[g.kind], M = g.mods, C = this.camp, up = id => C && Camp.up(id); let dmg = fine ? W.fine : W.live;
    if (C) dmg *= 1 + (Camp.S.temple || 0) * TEMPLE.dmg; if (M.estriado) dmg *= 1.2; if (up('pulso') && p.hp < p.maxHp * 0.4) dmg *= 1.35; if (up('desenfunde') && p.fresh > 0) { dmg *= 1.6; p.fresh = 0; } if (up('ultima') && g.loaded === 0) dmg *= 1.7; if (up('septima') && (this.seven = ((this.seven || 0) + 1) % 7) === 0) { dmg *= 2; Sfx.play('soul', 5); }
    if (burst) dmg *= 0.9; if (C && g.kind === 'revolver' && g.loaded === 0 && Exped.done('pacto')) dmg *= 1.6;
    const n = W.pellets * (both ? 2 : 1) + (M.postas ? 3 : 0), spread = W.spread * (both ? 1.25 : 1), base = p.aim + (fanning ? rnd(-0.075, 0.075) : 0), hits = new Map(); let end;
    for (let i = 0; i < n; i++) {
      const a = base + (n > 1 ? (i / (n - 1) - 0.5) * 2 * spread + rnd(-0.03, 0.03) : W.spread ? rnd(-W.spread, W.spread) : 0); end = this.trace(p, a, W, { fine, dmg, pierce: W.pierce, hits, mira: M.mira });
      if (n === 1) Contra.rebota(p, end, a, W, { fine, dmg, pierce: W.pierce, hits, mira: M.mira }); const dx = Math.cos(a), dy = Math.sin(a), near = Math.min(W.reach - 12, end.d); FX.line(p.sx + dx * near, p.sy + dy * near, end.x, end.y, fine ? PAL.ember[3] : PAL.bone[4], fine || W.pierce ? 3 : 1, fine ? 0.12 : 0.07);
      Destrozos.ray(p.sx, p.sy, end.x, end.y, W.pierce || fine ? 2 : n > 1 ? 0.7 : 1); Entorno.ray(p.sx, p.sy, end.x, end.y, W.pierce || fine ? 2 : n > 1 ? 0.5 : 1); Impactos.splash(p.sx, p.sy, end.x, end.y);
      if (n > 1 && i !== n >> 1 && end.tile !== undefined) Impactos.hit(end.x, end.y, a, end.tile, 0.45);
      if (n === 1 || i === n >> 1) VFX.shot(p, a, end, fine || n > 1);
    }
    for (const [e, k] of hits) { Sfx.play(k.clean ? 'hit' : 'clang'); if (k.clean) this.style('hit', 3); if (fine && (up('brasa') || M.brasero) && !e.dead && !e.burn) e.burn = 2.2; if (W.push > 1.5 && !KINDS[e.kind].heavy && !e.dead) { e.vx = k.dir * 110 * W.push * Math.max(0.15, Math.abs(Math.cos(base))); e.vy = -110; e.ground = false; } }
    p.muzzle = 0.045; p.kick = 1; Sfx.play(this.gunSound(g.kind, fine)); this.shake((fine ? 1.45 : 1) * W.shake);
    if (C) { Sentidos.ruido(p.x, p.y, g.kind === 'fusil' ? 430 : g.kind === 'recortada' ? 390 : g.kind === 'carabina' ? 310 : 290, 'tiro'); Habitos.nota(g.kind, both ? 2 : 1); }
    Feats.recoil(p, base, W, { both, burst, up: up('retroceso') }); // el retroceso también sirve para moverse
  },
  trace(p, a, W, { fine, dmg, pierce, hits, mira }) {
    const dx = Math.cos(a), dy = Math.sin(a), side = dx > 0 ? 1 : -1, seen = new Set();
    const end = World.ray(p.sx, p.sy, dx, dy, W.range, (x, y) => {
      for (const e of this.enemies) {
        if (e.dead || e.rising > 0 || e.under || e.asleep || seen.has(e) || Math.abs(x - e.x) > e.w / 2 + 2 || y > e.y + 1 || y < e.y - e.h - 2) continue;
        seen.add(e); const d = Math.hypot(x - p.sx, y - p.sy), close = W.stop && d < W.stop, headish = y < e.y - e.h + 9;
        const far = W.pellets > 1 && d > 90 ? 0.55 : 1, K = KINDS[e.kind], M = p.gun.mods, extra = (M.plata && (K.undead || K.ghost) ? 1.3 : 1) * (M.alza && d > 160 ? 1.4 : 1) * (M.punta && (K.heavy || K.boss) ? 1.4 : 1), clean = e.damage(dmg * far * extra, { dir: side, fine, x, y, head: W.head * (mira ? 1.35 : 1), pierce, stop: close || (pierce && headish), a, arma: p.gun.kind });
        if (clean === null) continue; hits.set(e, { clean, dir: side });
        if (!(fine || pierce) || KINDS[e.kind].heavy) return true;
      }
      for (const b of World.barrels) if (b.on && Math.abs(x - b.x) < 8 && y < b.y && y > b.y - 17) { b.fuse = 0.001; return true; }
      if (this.camp && Artes.tiro(x, y, side, W)) return true;
      if (this.shots.length && Contra.tiraBala(x, y, this.shots) && !(fine || pierce)) return true;
      for (const b of this.shots) { if (b.kind === 'dyn' && Math.hypot(x - b.x, y - b.y) < 9) { b.fuse = 0.001; return true; } if (b.kind === 'barreno' && Math.hypot(x - b.x, y - b.y) < 13) { b.shot = true; b.fuse = 0.001; return true; } if (b.kind === 'thrown' && b.life > 0 && Math.hypot(x - b.x, y - b.y) < 12) { Coin.hit(b); return true; } }
      if (!World.arena) return false; const bell = World.bell, tg = World.target;
      if (Math.hypot(x - bell.x, y - bell.y) < bell.r + 1) { this.ringBell(side); return true; }
      if (!tg.hit && Math.hypot(x - tg.x, y - tg.y) < tg.r + 1) { World.openGate(); VFX.burst(tg.x, tg.y, 34, [PAL.crimson[4], PAL.ember[4]], 0.16, 10); VFX.word('¡CLING!', tg.x, tg.y - 10); return true; }
      return false;
    });
    if (this.camp && end.tile) { const c = Math.floor(end.x / T), r = Math.floor(end.y / T); if ((end.tile === CRACK || end.tile === PLANKS) && W.pellets > 1 && end.d < 120) Camp.breakTile(c, r); else if (end.tile === SEAL && pierce) Camp.breakTile(c, r); else if ((end.tile === CRACK || end.tile === SEAL) && !this.toldCrack) { this.toldCrack = true; UI.say(end.tile === SEAL ? 'Tapia maciza: hace falta algo que atraviese la piedra' : 'La roca está agrietada: hace falta algo más bruto'); } }
    return end;
  },
  // La aureola del guardián devuelve la bala
  bounce(e, o) { const p = this.player, a = Math.atan2(p.y - 14 - o.y, p.x - o.x) + rnd(-0.2, 0.2); if (this.shots.length < 60) this.shots.push({ kind: 'holy', x: o.x + Math.cos(a) * 14, y: o.y, vx: Math.cos(a) * 240, vy: Math.sin(a) * 240, life: 2, dmg: 8 }); },
  blast(x, y, rad, dmg, mine = false) { // explosión genérica: dinamita y barriles comparten reglas
    Sfx.play('boom'); this.shake(8); VFX.explosion(x, y, rad); if (this.camp) Sentidos.ruido(x, y, 480, 'boom');
    for (const e of this.enemies) if (!e.dead && Math.hypot(e.x - x, e.y - e.h / 2 - y) < rad) e.damage(dmg, { dir: e.x < x ? -1 : 1, blast: true });
    if (!mine && Math.hypot(this.player.x - x, this.player.y - 12 - y) < rad * 0.66) this.player.hurt(20, x); if (mine) Feats.blown(x, y, rad, true); if (this.camp) Artes.golpe(x, y, rad * 0.7, 0, 260);
    for (const o of World.barrels) if (o.on && !o.fuse && Math.hypot(o.x - x, o.y - y) < rad) o.fuse = 0.12; if (this.camp) Camp.blastTiles(x, y, rad);
  },
  ghostBlast(x, y) { Anomalias.evento('hueco', x, y, 1.4, 0.8); Ambiente.gust(x, y, 90, 0.7); VFX.burst(x, y, 60, [PAL.violet[3], PAL.violet[4]], 0.2, 12); VFX.ringOut(x, y, 46, PAL.violet[4]); Sfx.play('boom'); this.shake(4); const p = this.player; if (Math.hypot(p.x - x, p.y - 12 - y) < 42) p.hurt(14, x); for (const e of this.enemies) if (!e.dead && Math.hypot(e.x - x, e.y - 12 - y) < 42) e.damage(28, { dir: e.x < x ? -1 : 1, blast: true }); },
  pillar(x, y, delay) { this.shots.push({ kind: 'pillar', x: clamp(x, 20, WORLD_W - 20), y, vx: 0, vy: 0, wait: delay, life: delay + 0.35, dmg: 15 }); },
  spike(x, y, delay) { if (x < 24 || x > WORLD_W - 24 || !SOLID[World.at(Math.floor(x / T), Math.floor((y + 4) / T))]) return; this.shots.push({ kind: 'spike', x, y, vx: 0, vy: 0, wait: delay + 0.18, life: delay + 0.55, dmg: 13 }); },
  ringBell(side) {
    const b = World.bell; b.swing = side; Sfx.play('bell'); VFX.bell(b, this.fighting && b.cd <= 0);
    if (this.camp && !this.fighting && !Camp.bell()) return;
    if (!this.fighting) {
      if (this.wave === 0) { this.nextWave(); b.cd = 6; } else this.brk = Math.min(this.brk, 0.01);
      return;
    }
    if (b.cd > 0) return;
    b.cd = 14; this.shake(4); this.style('bell', 24);
    for (const e of this.enemies) if (!(e.rising > 0) && Math.hypot(e.x - b.x, e.y - b.y) < 330) { e.stun = 1.8; e.go('move'); }
  },
  explode(b) {
    b.on = false; b.fuse = 0; const x = b.x, y = b.y - 8, rad = 64; Destrozos.barrel(b.x, b.y); if (this.camp) Artes.golpe(x, y, 46, 0, 260);
    Sfx.play('boom'); this.shake(9); this.freeze(0.05); VFX.explosion(x, y, rad); if (this.camp) Sentidos.ruido(x, y, 480, 'boom');
    for (const e of this.enemies) if (!e.dead && Math.hypot(e.x - x, e.y - e.h / 2 - y) < rad) {
      e.damage(CFG.dmg.barrel, { dir: e.x < x ? -1 : 1, blast: true }); this.style('barrel', 16);
    }
    if (Math.hypot(this.player.x - x, this.player.y - 12 - y) < 42) { this.player.hurt(16, x); Feats.blown(x, y, rad * 0.7); }
    for (const o of World.barrels) if (o !== b && o.on && !o.fuse && Math.hypot(o.x - x, o.y - y) < rad) o.fuse = 0.12;
    if (World.arena && Math.hypot(68 * T - x, 20 * T - y) < rad) World.breakPlanks(); if (this.camp) Camp.blastTiles(x, y, rad);
  },
  hotBrass(p, n) { // los casquillos calientes aturden a quien esté encima
    for (const e of this.enemies) {
      if (e.dead || e.rising > 0 || KINDS[e.kind].heavy || e.kind === 'dummy' || e.under || e.asleep || Math.hypot(e.x - p.x, e.y - p.y) > 36) continue;
      e.damage(n, { dir: e.x < p.x ? -1 : 1, y: e.y }); e.stun = Math.max(e.stun, 0.35); if (e.st !== 'lunge') e.go('move');
      this.style('brass', 14);
    }
  },

  nextWave() {
    Asist.fresh();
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
    if (this.camp && !World.arena) return;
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
    if (this.camp) return Camp.waveDone(this.wave);
    if (this.wave > this.best) { this.best = this.wave; try { localStorage.setItem('seis-tumbas-mejor', this.best); } catch {} }
    const l = LEARN[this.wave];
    if (l && !this.skills[l[0]]) {
      this.skills[l[0]] = true; if (l[0] === 'hands') this.player.gun.skill = 1;
      Sfx.play('learn'); this.toast('Aprendes: ' + l[1], l[2]);
    } else this.toast('Oleada superada', this.wave === 5 ? 'Has completado la demo. A partir de aquí no hay final' : '');
  },
  lose() { this.slow = 1.1; this.deadT = 0.9; const p = this.player; VFX.ink(p.x, p.y - 14, 0, 26, PAL.ink, 1.6); VFX.ink(p.x, p.y - 14, 0, 14, PAL.crimson[3], 1.4); VFX.concentrate(p.x, p.y - 14, 0.35, PAL.crimson[1]); },

  step(dt) {
    if (this.camp && Camp.busy(dt)) return;
    if (this.frozen > 0) { this.frozen -= dt; return; }
    if (Asist.hold(dt)) return;
    if (this.slow > 0) { this.slow -= dt; dt *= 0.35; }
    Wheel.update(dt); if (Wheel.on) dt *= CFG.radial; Eye.update(dt); const real = dt, slow = Eye.on || Eye.firing > 0; let pd = dt; if (slow) { dt *= CFG.eye.world; pd *= CFG.eye.hero; }
    this.time += dt;
    const p = this.player;
    if (!p.dead) p.update(pd);
    else {
      p.vy = Math.min(CFG.maxFall, p.vy + CFG.gravity * dt); p.vx *= Math.pow(0.05, dt); p.flash = p.hurtT = 0; World.move(p, dt);
      if ((this.deadT -= dt) <= 0) return Trial.on ? Trial.on.lost() : this.setMode('dead');
    }
    if (this.mode !== 'play') return; // una interacción puede haber abierto un menú
    p.muzzle = Math.max(0, (p.muzzle || 0) - dt);
    for (const e of this.enemies) if (!e.dead && !Secret.still) { Sfx.from = e; e.update(dt * Asist.slow * (Game.camp ? Otra.speed * Cielo.pace(e) : 1)); Sfx.from = null; }
    this.enemies = this.enemies.filter(e => !e.dead);
    if (this.delayed.length) { for (const d of this.delayed) d.t -= dt; const due = this.delayed.filter(d => d.t <= 0); if (due.length) { this.delayed = this.delayed.filter(d => d.t > 0); for (const d of due) d.fn(); } }
    World.update(dt); this.updateShots(dt); this.updateSouls(dt); FX.update(dt); this.runWaves(dt);
    if (this.camp) Camp.update(dt, real); if (this.mode !== 'play') return;
    this.styleV = Math.max(0, this.styleV - dt * (5 + this.rank * 3.2));
    this.moveCam(real);
  },
  updateShots(real) {
    const p = this.player;
    for (const b of this.shots) {
      const dt = b.mine ? real : real * Asist.slow * Trastorno.paso(b.x, b.y); b.life -= dt; if (b.kind === 'barreno') { Special.tick(b, dt); continue; } if (b.home && !b.mine && !p.dead) { const a = Math.atan2(p.y - 14 - b.y, p.x - b.x), v = Math.hypot(b.vx, b.vy); b.vx += Math.cos(a) * b.home * dt; b.vy += Math.sin(a) * b.home * dt; const n = Math.hypot(b.vx, b.vy) || 1; b.vx *= v / n; b.vy *= v / n; } if (b.busca) Contra.guia(b, dt); if (b.grav) b.vy += CFG.gravity * b.grav * dt; if (b.ax) { b.vx += b.ax * dt; b.vy += b.ay * dt; } b.x += b.vx * dt; b.y += b.vy * dt;
      if (b.kind === 'pillar' || b.kind === 'spike') { // peligros anunciados que brotan en un punto fijo
        if (b.wait > 0) { if ((b.wait -= dt) <= 0) { Sfx.play(b.kind === 'pillar' ? 'rayo' : 'pua'); if (b.kind === 'pillar') this.shake(1.5); } continue; }
        if (b.kind === 'pillar' ? Math.abs(p.x - b.x) < 14 && p.y > b.y - 150 && p.y - p.h < b.y : Math.abs(p.x - b.x) < 12 && p.y > b.y - 30 && p.y - p.h < b.y) p.hurt(b.dmg, b.x + (p.x > b.x ? -1 : 1)); continue;
      }
      if (b.kind === 'dyn') { // rebota y revienta; un tiro la adelanta
        b.fuse -= dt * (Cielo.wet && !b.mine ? 0.7 : 1); if (Math.random() < dt * 40) FX.add(b.x, b.y - 4, rnd(-20, 20), -40, 0.3, PAL.ember[3], 2, 0);
        if (b.fuse <= 0) { b.life = 0; this.blast(b.x, b.y, 58, 60, b.mine); continue; }
        if (World.solidPx(b.x, b.y + 3) || (b.vy > 0 && World.isPlat(Math.floor(b.x / T), Math.floor((b.y + 3) / T)))) { b.y -= b.vy * dt; b.vy = Math.abs(b.vy) < 50 ? 0 : -b.vy * b.bounce; b.vx *= 0.6; } if (World.solidPx(b.x + Math.sign(b.vx) * 3, b.y)) { b.x -= b.vx * dt; b.vx *= -0.5; } if (!b.mine) continue;
      }
      if (b.kind === 'thrown') { if (World.solidPx(b.x, b.y)) { b.life = 0; Sfx.play('moneda'); } continue; }
      if (b.wave) { // onda de choque: corre por el suelo, se salta
        if (World.solidPx(b.x, b.y) || (!World.solidPx(b.x, b.y + 8) && !World.isPlat(Math.floor(b.x / T), Math.floor((b.y + 8) / T)))) b.life = 0;
        if (Math.random() < dt * 60) FX.add(b.x, b.y + 4, rnd(-20, 20), rnd(-130, -50), 0.35, pick(['#bd9355', '#4d3120']), 3, 400);
        if (Math.abs(b.x - p.x) < 11 && p.y > b.y - 6 && p.y - p.h < b.y) p.hurt(b.dmg, b.x - b.vx);
        continue;
      }
      if (b.kind === 'lead' && !b.mine && b.from && KINDS[b.from.kind].human) { const k = World.barrels.find(k => k.on && !k.fuse && Math.abs(b.x - k.x) < 8 && b.y < k.y && b.y > k.y - 17); if (k) { k.fuse = 0.001; b.life = 0; continue; } } // ellos también saben para qué sirve un barril
      if (World.solidPx(b.x, b.y)) { b.life = 0; Luces.spark(b.x, b.y, 90, Estelas.tone(b)[1], 0.7, 0.12); const lead = b.kind === 'lead'; VFX.burst(b.x, b.y, lead ? 9 : 13, b.kind === 'acid' ? ['#7a8f3a', '#c4d66a'] : lead ? [PAL.sand[4], PAL.bone[4]] : b.kind === 'holy' || b.kind === 'coin' ? [PAL.ember[3], PAL.ember[4]] : [PAL.violet[3], PAL.violet[4]], 0.1, 6); if (b.kind === 'acid') this.pool(b.x, b.y); continue; }
      if (b.mine) {
        for (const e of this.enemies) if (!e.dead && !e.under && !e.asleep && !(e.rising > 0) && Math.abs(b.x - e.x) < e.w / 2 + 5 && b.y < e.y && b.y > e.y - e.h - 4) {
          if (b.kind === 'dyn') { b.fuse = 0.001; break; }
          if (e.damage(b.golpe || CFG.dmg.parry, { dir: Math.sign(b.vx), fine: true, x: b.x, y: b.y }) === null) continue; Sfx.play('hit'); this.freeze(0.05); b.life = 0; Contra.acierta(b, e); break;
        }
        for (const k of World.barrels) if (k.on && Math.abs(b.x - k.x) < 12 && b.y < k.y && b.y > k.y - 18) { k.fuse = 0.001; b.life = 0; }
      } else if (Math.abs(b.x - p.x) < 7 && b.y < p.y && b.y > p.y - Feats.tall(p) && !p.dead) {
        if (p.dashT > 0 && !b.dodged) { b.dodged = true; this.style('dodge', 10); Eye.gain('dodge'); }
        if (p.hurt(b.dmg, b.x - b.vx)) { b.life = 0; if (b.kind === 'contrato' && !p.dead) { p.embargo = { k: p.gun.kind, t: 5, max: 5 }; Sfx.play('gate'); VFX.word('¡EMBARGO!', p.x, p.y - 40); } }
      }
    }
    this.shots = this.shots.filter(b => b.life > 0);
  },
  pool(x, y) { // charco de ácido: molesta el sitio unos segundos
    if (this.camp) { Camp.pools.push({ x, y: Math.floor(y / T) * T, t: 3.2 }); if (Camp.pools.length > 14) Camp.pools.shift(); }
  },
  updateSouls(dt) { // curan, pero hay que acercarse a por ellas
    const p = this.player;
    for (const s of this.souls) {
      s.t -= dt; const dx = p.x - s.x, dy = p.y - 14 - s.y, d = Math.hypot(dx, dy) || 1;
      const pull = this.camp ? (Camp.up('iman') ? 230 : 120) : 82; if (d < pull && s.t < 6.7 && !p.dead) { s.vx += dx / d * 1500 * dt; s.vy += dy / d * 1500 * dt; s.vx *= 1 - 4 * dt; s.vy *= 1 - 4 * dt; }
      else { s.vx *= 1 - 3 * dt; s.vy = s.vy * (1 - 3 * dt) + Math.sin(this.time * 4 + s.x) * 40 * dt; }
      const nx = s.x + s.vx * dt, ny = s.y + s.vy * dt;
      if (!World.solidPx(nx, s.y)) s.x = nx; if (!World.solidPx(s.x, ny)) s.y = ny;
      if (d < 12 && !p.dead) { s.t = 0; if (!Otra.has('sangre')) p.heal(this.camp ? (Camp.up('iman') ? CFG.soul.iman : CFG.soul.camp) : CFG.soul.arena); if (this.camp) { Camp.S.souls++; if (Camp.up('luto') && !Eye.on) Eye.v = Math.min(Eye.max, Eye.v + 2); } this.soulN = ((this.soulN || 0) + 1) % 6; Sfx.play('soul', this.soulN); VFX.streaks(p.x, p.y - 14, -Math.PI / 2, 0.8, 3, 24, PAL.ember[3], 0.14, false); }
    }
    this.souls = this.souls.filter(s => s.t > 0);
  },
  camTarget() {
    const p = this.player, k = View.dpr / View.s;
    const lx = (Input.mx * k - View.w / 2) * 0.24, ly = (Input.my * k - View.h / 2) * 0.3;
    const v = Math.abs(p.vx) - 220; this.lead = (this.lead || 0) + ((v > 0 ? Math.sign(p.vx) * Math.min(110, v * 0.3) : 0) - (this.lead || 0)) * 0.03; // con mucha carrera la cámara se adelanta
    let cx = p.x + clamp(lx, -70, 70) + this.lead - View.w / 2, cy = p.y - 24 + clamp(ly, -60, 60) - View.h / 2;
    if (this.camp && !World.arena) { // en las salas la cámara no enseña lo que hay fuera
      const [ex, ey] = Encuadre.desvio(p); cx += ex; cy += ey; if (Camp.focus) { cx = Camp.focus.x - View.w / 2; cy = Camp.focus.y - View.h / 2; } const top = Rooms.sky(World.room) ? -70 : 0;
      return { x: View.w >= WORLD_W ? (WORLD_W - View.w) / 2 : clamp(cx, 0, WORLD_W - View.w), y: View.h >= WORLD_H ? (WORLD_H - View.h) / (top ? 1 : 2) : clamp(cy, top, WORLD_H - View.h) };
    }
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
    if (this.fpsMax && now - (this.shown || 0) < 1000 / this.fpsMax - 2) return; this.shown = now;
    const raw = now - (this.last ?? now), dt = Math.min(0.05, Math.max(0, raw) / 1000); this.last = now;
    Sfx.heat = (this.mode === 'play' && this.fighting) || (this.mode === 'debug' && Secret.hot) ? 1 : 0; if (this.camp) Camp.clock(dt, this.mode); Cloud.tick();
    if (this.mode === 'play') {
      this.acc += dt * Secret.speed * Asist.speed;
      while (this.acc >= STEP && this.mode === 'play') { Secret.step(STEP); this.step(STEP); Secret.after(); this.acc -= STEP; }
    } else if (this.mode === 'title') {
      this.time += dt; World.update(dt); // el pistolero espera junto a la zanja mientras la cámara respira
      this.cam.x = this.player.x - View.w * (View.w > 330 ? 0.56 : 0.5) + Math.sin(this.time * 0.25) * 5; this.cam.y = World.arena ? WORLD_H - View.h - 8 : clamp(this.player.y - View.h * 0.72, 0, Math.max(0, WORLD_H - View.h)); if (!World.arena) this.cam.x = clamp(this.cam.x, 0, Math.max(0, WORLD_W - View.w));
    }
    if (this.mode === 'talk') { this.time += dt; Talk.update(dt); Retrato.tick(dt); } if (this.mode === 'cine') { this.time += dt; Cine.update(dt); }
    Gfx.measure(raw); Pad.poll(dt); Touch.poll(dt); if (Fogata.on && Menus.tab === 'rest' && this.mode === 'menu') Fogata.draw(dt); if (Mesa.on && Menus.tab === 'mesa' && this.mode === 'menu') Mesa.draw(dt);
    Render.tick(dt); Render.frame(); UI.update();
  },
};
