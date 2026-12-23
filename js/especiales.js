// EL BOTÓN DERECHO CON EL ARMA CERRADA. Cada arma aprende un truco (objetos a_<arma>) que gasta balas y tarda en volver.
// También la moneda del Túnel de la Huida: tres monedas prestadas que se quedan en la sala cuando sales.
const Special = {
  LIST: {
    revolver:  { name: 'Bala rebotada', cd: 4.5, need: 1, txt: 'Gira y dispara: rebota de enemigo en enemigo, hasta cinco veces' },
    recortada: { name: 'Tres ráfagas', cd: 6, need: 1, txt: 'Tres descargas seguidas avanzando. Gasta los dos cartuchos' },
    carabina:  { name: 'Abanico de palanca', cd: 6, need: 4, txt: 'Mantén el botón: cuatro tiros en abanico al ritmo de la palanca' },
    fusil:     { name: 'Barreno', cd: 7, need: 1, txt: 'Clava una estaca que revienta. Si le disparas, revienta más' },
  },
  cd: {}, seq: null, held: 0,
  reset() { this.cd = {}; this.seq = null; this.held = 0; },
  own(k) { return Game.camp && Camp.one('a_' + k); },
  ready(g) { return this.own(g.kind) && !(this.cd[g.kind] > 0) && !this.seq && g.state === 'closed' && g.loaded >= this.LIST[g.kind].need; },
  // Pulsación del botón derecho: devuelve true si se ha usado y ya no hay que cargar
  press(p) {
    const g = p.gun; if (p.coins > 0 && g.state === 'closed') { Coin.toss(p); return true; }
    if (!this.own(g.kind) || g.kind === 'carabina' || g.state !== 'closed') return false; // la carabina carga cerrada: su truco sale al mantener
    if (this.seq) return true; if (this.cd[g.kind] > 0) { Sfx.play('nope'); return true; } if (g.loaded < 1) return false; this.fire(p); return true;
  },
  fire(p) {
    const g = p.gun, k = g.kind; this.max = this.LIST[k].cd * (Exped.done('firma') ? 0.6 : 1); this.cd[k] = this.max; p.holster = false; p.calm = 0; Game.style('special', 26);
    if (k === 'revolver') { p.drawT = 0.26; Sfx.play('giro'); this.seq = { p, g, n: 1, t: 0.24, gap: 0, fn: () => this.ricochet(p, g) }; }
    if (k === 'recortada') { const fine = g.ch.includes(FINE); g.ch = [SPENT, SPENT]; g.cool = 0.75; this.seq = { p, g, n: 3, t: 0, gap: 0.15, fn: () => { Game.shoot(p, { fine, burst: true }); p.vx = p.face * 210; }, end: () => { p.still = 0.28; } }; }
    if (k === 'carabina') { let i = 0; this.seq = { p, g, n: 4, t: 0, gap: 0.11, fn: () => { const fine = g.ch[0] === FINE; if (!g.take()) return; const a = p.aim; p.aim = a + (i++ - 1.5) * 0.09; Game.shoot(p, { fine: fine || i === 4 }); p.aim = a; Sfx.play(i === 4 ? 'palancaBien' : 'palanca'); } }; }
    if (k === 'fusil') { g.take(); this.stake(p); }
  },
  update(dt, p) {
    for (const k in this.cd) if (this.cd[k] > 0 && (this.cd[k] -= dt) <= 0 && k === p.gun.kind) Sfx.play('insertFine', 2);
    const q = this.seq; if (q) { if (q.p !== p || p.dead || q.g !== p.gun) this.seq = null; else if ((q.t -= dt) <= 0) { q.t += q.gap; q.fn(); if (--q.n <= 0) { this.seq = null; if (q.end) q.end(); } } }
    const g = p.gun; if (g.kind === 'carabina' && Input.held('Mouse2') && this.own('carabina')) { this.held += dt; if (this.held > 0.34 && this.ready(g)) { this.held = -9; this.fire(p); } } else this.held = 0;
  },
  foes(x, y, r, seen) { return Game.enemies.filter(e => !e.dead && !e.under && !e.asleep && !(e.rising > 0) && !seen.has(e) && !(KINDS[e.kind].ghost && !e.solid) && Math.hypot(e.x - x, e.y - e.h / 2 - y) < r && World.sees(x, y, e.x, e.y - e.h / 2)).sort((a, b) => Math.hypot(a.x - x, a.y - y) - Math.hypot(b.x - x, b.y - y)); },
  line(x0, y0, x1, y1, w = 3) { FX.line(x0, y0, x1, y1, PAL.ember[4], w + 1, 0.2); FX.line(x0, y0, x1, y1, '#ffffff', 1, 0.12); },
  // Rebote: la bala busca al siguiente a la vista; si no hay nadie, sigue su camino por la pared
  ricochet(p, g) {
    if (!g.take()) return; const W = WEAPON.revolver, seen = new Set(); let x = p.sx, y = p.sy, a = p.aim, n = 0; p.muzzle = 0.06; p.kick = 1.3; Sfx.play('fine'); Game.shake(4); Render.v.t; let first = true;
    const hop = () => {
      let hit = null; const dx = Math.cos(a), dy = Math.sin(a), end = World.ray(x + dx * 3, y + dy * 3, dx, dy, first ? W.range : 420, (X, Y) => { for (const e of Game.enemies) if (!e.dead && !e.under && !e.asleep && !(e.rising > 0) && !seen.has(e) && Math.abs(X - e.x) <= e.w / 2 + 3 && Y < e.y + 1 && Y > e.y - e.h - 2) { hit = e; return true; } for (const b of World.barrels) if (b.on && Math.abs(X - b.x) < 8 && Y < b.y && Y > b.y - 17) { b.fuse = 0.001; return true; } return false; });
      this.line(x, y, end.x, end.y); star && VFX.burst(end.x, end.y, 16, [PAL.ember[3], PAL.ember[4]], 0.12, 7); first = false;
      if (hit) { seen.add(hit); const c = hit.damage(W.fine * (1.35 + n * 0.25), { dir: Math.sign(dx) || 1, fine: true, x: end.x, y: end.y, head: W.head }); Sfx.play(c ? 'hit' : 'clang'); Game.freeze(0.03); if (n > 0) VFX.word('¡PING!', end.x, end.y - 12); }
      if (++n > 5) return; const q = this.foes(end.x - dx * 4, end.y - dy * 4, 260, seen)[0]; x = end.x - dx * 4; y = end.y - dy * 4;
      if (q) a = Math.atan2(q.y - q.h * 0.6 - y, q.x - x); else if (hit) return; else { const T0 = World.solidPx(end.x + dx * 4, y), T1 = World.solidPx(x, end.y + dy * 4); a = Math.atan2(T1 ? -dy : dy, T0 ? -dx : dx); }
      Sfx.play('clang'); Game.later(0.045, hop);
    }; hop();
  },
  stake(p) {
    const dx = Math.cos(p.aim), dy = Math.sin(p.aim); let on = null; const end = World.ray(p.sx, p.sy, dx, dy, 520, (X, Y) => { for (const e of Game.enemies) if (!e.dead && !e.under && !e.asleep && !(e.rising > 0) && Math.abs(X - e.x) <= e.w / 2 + 2 && Y < e.y + 1 && Y > e.y - e.h - 2) { on = e; return true; } return false; });
    if (on) on.damage(24, { dir: Math.sign(dx) || 1, x: end.x, y: end.y, head: 1.4 }); p.muzzle = 0.06; p.kick = 1.4; Sfx.play('fusil'); Game.shake(5); if (p.ground) p.vx -= dx * 90; else { p.vx -= dx * 60; p.vy -= dy * 110; }
    FX.line(p.sx, p.sy, end.x, end.y, PAL.wood[4], 2, 0.12); Game.shots.push({ kind: 'barreno', mine: true, x: end.x - dx * 4, y: end.y - dy * 4, ox: on ? end.x - on.x : 0, oy: on ? end.y - on.y : 0, on, a: p.aim, vx: 0, vy: 0, life: 9, fuse: 0.62 });
  },
  // Un barreno en vuelo: sigue a quien lo lleva clavado y revienta
  tick(b, dt) { if (b.on && !b.on.dead) { b.x = b.on.x + b.ox; b.y = b.on.y + b.oy; } b.fuse -= dt; if (Math.random() < dt * 40) FX.add(b.x, b.y, rnd(-20, 20), -50, 0.3, PAL.ember[3], 2, 0); if (b.fuse <= 0) { b.life = 0; const big = b.shot; Game.blast(b.x, b.y, big ? 96 : 66, big ? 165 : 95, true); if (big) VFX.word('¡BARRENO!', b.x, b.y - 24, true); } },
};
const Coin = {
  start() { const p = Game.player; p.coins = 4; Sfx.play('moneda'); Game.toast('Cuatro monedas prestadas', Keys.text('{Mouse2} lanza una. Dispárale en el aire')); this.bait(); },
  bait() { for (const [c, d] of [[33, 0], [41, 0.4], [28, 0.9]]) Game.later(1.2 + d, () => { if (Camp.room && Camp.room.id === 'tunelesc') Game.enemies.push(new Enemy('damned', c * T + 8, (c > 35 ? 13 : 15) * T, { alert: true, minion: true })); }); },
  toss(p) { p.coins--; const up = p.aim; Sfx.play('moneda'); p.handT = 0.16; Game.shots.push({ kind: 'thrown', mine: true, x: p.x + p.face * 8, y: p.y - 24, vx: Math.cos(up) * 120 + p.vx * 0.6, vy: Math.min(-190, Math.sin(up) * 150 - 190), grav: 0.55, life: 2.6 }); if (p.coins === 0) this.last = true; },
  // La bala que da en una moneda va donde quiere: a otra moneda si la hay; si no, al enemigo que más lo merece
  hit(b, combo = 1) {
    b.life = 0; if (Game.camp) Camp.set('moneda_tirada'); const x = b.x, y = b.y, next = Game.shots.find(q => q.kind === 'thrown' && q.life > 0); Game.freeze(0.07); Game.slow = 0.25; VFX.burst(x, y, 26, [PAL.ember[3], '#ffffff'], 0.2, 9); Sfx.play('parry');
    if (next) { Special.line(x, y, next.x, next.y, 4); Game.later(0.05, () => this.hit(next, combo + 1)); return; }
    const e = Game.enemies.filter(e => !e.dead && !e.asleep && !(e.rising > 0)).sort((a, c) => (KINDS[c.kind].boss ? 1 : 0) - (KINDS[a.kind].boss ? 1 : 0) || Math.hypot(a.x - x, a.y - y) - Math.hypot(c.x - x, c.y - y))[0];
    VFX.word('+ RICOCHET' + (combo > 1 ? ' ×' + combo : ''), x, y - 16, true); if (e) { Special.line(x, y, e.x, e.y - e.h + 4, 5); e.damage(70 * combo, { dir: Math.sign(e.x - x) || 1, fine: true, x: e.x, y: e.y - e.h + 4, head: 1.6 }); Sfx.play('fusil'); }
    if (!this.told) { this.told = true; Game.later(1.1, () => UI.say('+ ESTILO. El infierno está lleno: aquí se hace cola')); }
    if (!Game.player.coins && this.last) { this.last = false; Game.later(2.2, () => Game.toast('Se acabaron las monedas', 'La humanidad ha muerto. La sangre es combustible. El valle está de reformas')); }
  },
};
