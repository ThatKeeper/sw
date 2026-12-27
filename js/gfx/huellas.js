// HUELLAS Y RASTROS. Tierra, barro y ceniza guardan por dónde ha pasado cada uno, y la sala las recuerda mientras no se vaya lejos.
// Sirven: quien te pierde de vista sigue las tuyas (Sentidos), y las suyas dicen de dónde ha venido. Correr por hierro o tabla no deja nada.
const Huellas = {
  salas: new Map(), L: [], i: 0, id: '', ult: new Map(), MAX: 170,
  abre(id) { this.id = id; this.ult.clear(); let q = this.salas.get(id); if (!q) { this.salas.set(id, q = []); if (this.salas.size > 6) this.salas.delete(this.salas.keys().next().value); } this.L = q; },
  marca(o, x, y, d, k) { const w = this.ult.get(o); if (w && Math.abs(w - x) < k) return; this.ult.set(o, x); const [m, wet] = Entorno.bajo(x, y); if (m !== 'tierra' && m !== 'ceniza' && !wet || m === 'agua') return; const q = this.L; if (q.length >= this.MAX) q.shift(); q.push({ x: Math.round(x), y: Math.round(y), d, t: Game.time, yo: o === Game.player, wet, z: m === 'ceniza', g: o.w > 18 ? 1 : 0, p: (this.i++) & 1 }); },
  tick(dt) {
    if (!Game.camp || !Camp.room || Game.mode !== 'play') return; if (this.id !== Camp.room.id) this.abre(Camp.room.id); const p = Game.player; if (p.ground && Math.abs(p.vx) > 25 && !p.dead) this.marca(p, p.x, p.y, Math.sign(p.vx), 9); for (const e of Game.enemies) if (e.ground && !e.dead && Math.abs(e.vx) > 12 && !KINDS[e.kind].fly && !KINDS[e.kind].ghost) this.marca(e, e.x, e.y, Math.sign(e.vx), 11);
    const life = Cielo.wet ? 40 : Clima.arena > 0.3 ? 28 : 150; while (this.L.length && Game.time - this.L[0].t > life) this.L.shift(); this.life = life;
  },
  // La huella tuya más fresca que se ve desde (x, y) y que sea posterior a la hora t
  sigue(x, y, t) { let b = null; for (const q of this.L) if (q.yo && q.t > t && Math.abs(q.y - y) < 26 && Math.abs(q.x - x) < 130 && (!b || q.t > b.t)) b = q; return b; },
  draw(g, inside) {
    if (!this.L.length) return; const K = Decor.biome ? Decor.biome.rock : PAL.earth, now = Game.time; for (const q of this.L) { const x = q.x * A, y = q.y * A; if (!inside(x, y, 12)) continue; const a = 1 - (now - q.t) / (this.life || 150); if (a <= 0) continue; g.globalAlpha = Math.min(1, a * 1.6) * (q.yo ? 0.75 : 0.55); const w = q.g ? 10 : 6; R(g, x - w / 2 + (q.p ? 2 : -2), y + 1, w, 2, q.z ? '#6d7272' : K[0]); R(g, x + q.d * w / 2 - 1 + (q.p ? 2 : -2), y, 2, 1, q.wet ? '#8d99b4' : K[1]); if (q.wet) R(g, x - 2, y + 2, 4, 1, '#6d7a94'); } g.globalAlpha = 1;
  },
};
// SECRETOS. Una pared que da a otro lado respira: se le va el polvo por las grietas, silba si te arrimas y tiene arañazos de quien ya lo intentó.
// No sale nada en pantalla que diga «secreto». Con la guía apagada sigue sonando, que es lo que haría una pared.
const Secretos = {
  src: null, L: [], silba: 0, dt0: 0,
  busca() {
    this.src = World.grid; this.sala = Camp.room.id; this.L = []; const vis = new Set(); for (let r = 1; r < MH - 1; r++) for (let c = 1; c < MW - 1; c++) { if (World.at(c, r) !== CRACK) continue; const id = Rooms.chunk(c, r); if (vis.has(id)) continue; vis.add(id); const S = []; for (let y = 1; y < MH - 1; y++) for (let x = 1; x < MW - 1; x++) if (World.at(x, y) === CRACK && Rooms.chunk(x, y) === id) for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) if (World.at(x + dx, y + dy) === AIR) S.push([x, y, dx, dy]); if (S.length) this.L.push({ id, S, x: S.reduce((a, q) => a + q[0], 0) / S.length * T + 8, y: S.reduce((a, q) => a + q[1], 0) / S.length * T + 8 }); }
  },
  clave() { let n = 0; for (const o of this.L) n += Camp.has('roto:' + this.sala + ':' + o.id) ? 1 : 0; return n; },
  tick(dt) {
    if (!Game.camp || !Camp.room || Game.mode !== 'play') return; if (this.sala !== Camp.room.id || this.src !== World.grid) { this.busca(); this.rotos = this.clave(); } const p = Game.player; this.silba -= dt; const w = p.whipT > 0; if (w && !this.w) this.toca(p.x + p.face * 22, p.y - 14); this.w = w; for (const o of this.L) {
      if (Camp.has('roto:' + this.sala + ':' + o.id)) continue; const d = Math.hypot(o.x - p.x, o.y - p.y + 14); if (d > 300) continue; if (Math.random() < dt * 9) this.polvo(o); if (d < 130 && this.silba <= 0 && !Game.fighting) { this.silba = rnd(2.6, 5); Sfx.place(o.x, o.y, () => { Sfx.noise(1.5, 900, 0.2, 'bandpass', 7, 1300); Sfx.noise(1.2, 220, 0.18, 'lowpass', 1, 120, 0.1); }, 1.1); }
    }
  },
  polvo(o) { const [x, y, dx, dy] = o.S[Math.random() * o.S.length | 0]; const d = rnd(16, 40), sx = x * T + 8 + dx * d + (dy ? rnd(-14, 14) : 0), sy = y * T + 8 + dy * d + (dx ? rnd(-10, 10) : 0); FX.add(sx, sy, -dx * d * 1.1, -dy * d * 1.1, 0.8, pick([PAL.sand[3], PAL.sand[4], PAL.bone[2]]), 1, 0); },
  // Golpear cerca suena a hueco
  toca(x, y) { if (!Game.camp) return; for (const o of this.L) if (Math.hypot(o.x - x, o.y - y) < 46 && !Camp.has('roto:' + this.sala + ':' + o.id)) { Sfx.place(o.x, o.y, () => { Sfx.tone(120, 0.3, 0.5, 'triangle', 70); Sfx.noise(0.35, 300, 0.4, 'lowpass', 2, 120); }); if (!Camp.one('sabe_hueco')) { Camp.set('sabe_hueco'); UI.say('Suena a hueco'); } for (let i = 0; i < 8; i++) this.polvo(o); return; } },
  draw(g, inside) { for (const o of this.L) { if (Camp.has('roto:' + this.sala + ':' + o.id)) continue; const r = seeded(o.id.length * 31 + Math.round(o.x)); for (let i = 0; i < Math.min(5, o.S.length * 2); i++) { const [x, y, dx, dy] = o.S[r() * o.S.length | 0], X = (x * T + 8 + dx * 6) * A + (dy ? (r() * 20 - 10 | 0) : -dx * 3), Y = (y * T + 8 + dy * 6) * A + (dx ? (r() * 20 - 10 | 0) : -dy * 3); if (!inside(X, Y, 20)) continue; for (let k = 0; k < 3; k++) L(g, X + k * 3 - 3, Y - 4, X + k * 3 - 5, Y + 3 + k, 1, Decor.biome ? Decor.biome.crust[2] : PAL.sand[4]); } } },
};
