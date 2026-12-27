// OJO MUERTO. El mundo se frena, cada clic marca un blanco y, al cerrar el ojo, el arma los cobra todos seguidos.
// Con la Mirada del Abismo (h_abismo) sostiene además las plataformas espectrales mientras está abierto.
const Eye = {
  v: 0, on: false, marks: [], firing: 0, k: 0, hot: 0,
  get max() { return Game.camp && !Otra.has('ciego') ? CFG.eye.max + Camp.count('ojo:') * 18 + (Exped.done('debajo') ? 40 : 0) + (Camp.up('ojo1') ? 30 : 0) : 0; },
  reset(full) { this.on = false; this.marks = []; this.firing = 0; World.ghost = false; if (full) this.v = this.max; this.v = Math.min(this.v, this.max); },
  gain(kind) { if (Game.camp && !this.on) this.v = Math.min(this.max, this.v + (CFG.eye.gain[kind] || 0)); },
  toggle() {
    if (this.firing) return; if (this.on) return this.release();
    if (this.v < CFG.eye.min || !this.max) { Hud.no = 0.5; Sfx.play('nope'); return UI.say('El Ojo Muerto necesita más almas'); }
    this.on = true; this.marks = []; Game.player.gun.slam(); Sfx.play('ojo'); VFX.ringOut(Game.player.x, Game.player.y - 16, 230, PAL.crimson[3]);
    if (Camp.has('h_abismo')) World.ghost = true;
  },
  // Qué hay bajo la mira: enemigo (cabeza o cuerpo), bala enemiga o barril
  under(m) {
    let best = null; const wide = Touch.on ? 1.6 : 1; const p = Game.player, try1 = (o, x, y, r, head) => { const d = Math.hypot(m.x - x, m.y - y); if (d < r * wide && (!best || d < best.d) && World.sees(p.sx, p.sy, x, y)) best = { o, d, head }; };
    for (const e of Game.enemies) if (!e.dead && !e.under && !e.asleep && !(e.rising > 0)) { try1(e, e.x, e.y - e.h + 4, 11, true); try1(e, e.x, e.y - e.h * 0.45, Math.max(16, e.h * 0.55), false); }
    for (const b of World.barrels || []) if (b.on) try1(b, b.x, b.y - 8, 15, false); for (const s of Game.shots) if (!s.mine && !s.wave && s.kind !== 'pillar') try1(s, s.x, s.y, 14, false);
    return best;
  },
  spot(m) { const o = m.o; return m.o instanceof Enemy ? { x: o.x, y: m.head ? o.y - o.h + 4 : o.y - o.h * 0.45 } : { x: o.x, y: o.fuse !== undefined && o.on !== undefined ? o.y - 8 : o.y }; },
  mark(mouse) {
    const g = Game.player.gun, n = g.loaded; if (this.marks.length >= n) return Sfx.play('dry'); const t = this.under(mouse); if (!t) return Sfx.play('nope');
    this.marks.push({ o: t.o, head: t.head }); Sfx.play('marca', this.marks.length); Pad.buzz(0.25, 50); if (this.marks.length >= n) this.release();
  },
  release() { if (!this.marks.length) return this.close(); this.firing = 0.05; },
  close() { this.on = false; this.firing = 0; this.marks = []; World.ghost = false; Sfx.play('ojofin'); },
  fire() { // cobra una marca
    let m; do { m = this.marks.shift(); if (!m) return this.close(); } while (m.o.dead || m.o.on === false || m.o.life <= 0);
    const p = Game.player, g = p.gun, s = this.spot(m), a = Math.atan2(s.y - p.sy, s.x - p.sx), W = WEAPON[g.kind]; if (!g.take()) return this.close();
    p.aim = a; p.gunAng = Math.atan2(Math.sin(a), Math.cos(a) * p.face); if (Math.abs(s.x - p.x) > 3) p.face = s.x > p.x ? 1 : -1; p.muzzle = 0.045; p.kick = 1; if (g.kind === 'revolver') { p.fanT = CFG.gun.fanDelay; p.fanHold = 0.26; }
    VFX.shot(p, a, { x: s.x, y: s.y }, true); FX.line(p.sx + Math.cos(a) * 21, p.sy + Math.sin(a) * 21, s.x, s.y, PAL.crimson[4], 3, 0.16); Sfx.play(Game.gunSound(g.kind, true)); Game.shake(3.5);
    if (m.o instanceof Enemy) {
      const base = (g.kind === 'recortada' ? W.live * 5 : W.fine) * (Camp.up('ojo3') ? 1.25 : 1), e = m.o; e.damage(base, { dir: s.x > p.x ? 1 : -1, fine: true, eye: true, x: s.x, y: m.head ? e.y - e.h + 3 : s.y, head: W.head, pierce: g.kind === 'fusil' });
      Sfx.play('hit'); Game.style('eye', 14); Game.freeze(0.03); if (e.dead && Camp.up('ojo2')) this.v = Math.min(this.max, this.v + 10);
    } else if (m.o.on) m.o.fuse = 0.001; else { m.o.life = 0; VFX.burst(m.o.x, m.o.y, 24, [PAL.ember[3], '#ffffff'], 0.14, 9); if (m.o.kind === 'dyn') Game.blast(m.o.x, m.o.y, 60, 60); }
    this.firing = CFG.eye.step;
  },
  update(dt) { // en tiempo real
    if (!Game.camp) return; const p = Game.player; if (p.dead) { if (this.on) this.close(); return; }
    if (this.firing > 0) { if ((this.firing -= dt) <= 0) this.fire(); return; }
    if (this.on) { this.v -= (this.marks.length || Game.fighting ? CFG.eye.drain : CFG.eye.drain * 0.5) * dt; if (this.v <= 0) { this.v = 0; this.release(); } }
    else { const cap = Camp.has('h_abismo') ? 60 : 35; if (this.v < cap) this.v = Math.min(cap, this.v + (Game.fighting ? 1.5 : 9) * dt); }
  },
};
