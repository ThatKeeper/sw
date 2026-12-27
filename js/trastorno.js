// TRASTORNOS. Sitios, cerca de la veta, donde el mundo pesa o corre de otra manera. Tres clases, siempre las mismas y siempre a la vista:
//   ligera  casi no pesas: se salta el doble y se cae despacio. A ellos también les pasa, y lo que lanzan vuela recto
//   lenta   todo va a paso de entierro menos tú: enemigos, balas y trampas
//   honda   pesa el doble: se salta poco, se cae a plomo, y a ellos les cuesta subir a por ti
// Van de suelo a techo, con los bordes marcados por motas quietas. Ninguna corta un camino: donde estorbarían, no hay.
const Trastorno = {
  DE: { estacion7: [['ligera', 38, 53], ['lenta', 70, 83]], extraccion: [['ligera', 38, 50]], vetas: [['ligera', 18, 31], ['lenta', 57, 74]], animas: [['ligera', 3, 28, 17, 32]], pozohondo: [['ligera', 14, 31], ['honda', 51, 63]], raizprofunda: [['lenta', 19, 33]] },
  G: { ligera: 0.42, honda: 1.75, lenta: 1 }, COL: { ligera: ['#b08cf0', '#e2d0ff'], lenta: ['#8fbf9a', '#d8f0d0'], honda: ['#c0553a', '#f0b078'] }, NOMBRE: { ligera: 'Aquí casi no pesas', lenta: 'Aquí solo corres tú', honda: 'Aquí todo pesa el doble' },
  L: [], room: null, en: null, motas: [],
  monta(r) { this.room = r; this.en = null; this.L = Trial.on ? [] : (this.DE[r.id] || []).map(([k, x0, x1, y0, y1]) => ({ k, x0: x0 * T, x1: (x1 + 1) * T, y0: (y0 ?? 0) * T, y1: ((y1 ?? MH - 1) + 1) * T })); this.motas = []; for (const z of this.L) for (let i = 0; i < 74; i++) this.motas.push({ z, x: vrnd(z.x0, z.x1), y: vrnd(z.y0, z.y1), p: vr() * 9, b: i < 40 ? (i & 1 ? z.x0 : z.x1) : 0 }); },
  de(x, y) { if (!this.L.length || !Game.camp || Camp.room !== this.room) return null; for (const z of this.L) if (x > z.x0 && x < z.x1 && y > z.y0 && y <= z.y1) return z; return null; },
  // Por cuánto se multiplica la gravedad en un sitio, y a qué paso corre lo que no eres tú
  peso(o) { const z = this.de(o.x, o.y); return z ? this.G[z.k] : 1; },
  paso(x, y) { const z = this.de(x, y); return z && z.k === 'lenta' ? 0.42 : 1; },
  tick(dt) {
    if (!this.L.length) return; const p = Game.player, z = this.de(p.x, p.y); if (z !== this.en) { this.en = z; if (z) { Sfx.noise(0.8, z.k === 'honda' ? 180 : 600, 0.2, 'bandpass', 4, z.k === 'ligera' ? 1700 : 160); Sfx.tone(z.k === 'ligera' ? 220 : 130, 0.9, 0.1, 'sine', z.k === 'ligera' ? 440 : 65); if (!Camp.one('siente_' + z.k)) { Camp.set('siente_' + z.k); UI.say(this.NOMBRE[z.k]); } } }
    if (z && z.k === 'ligera' && !p.ground && p.vy > 240) p.vy = approach(p.vy, 240, 1500 * dt);
  },
  draw(g, inside) {
    if (!this.L.length || Camp.room !== this.room) return; const t = Render.t, calm = VFX.calm; for (const m of this.motas) { const z = m.z, H = z.y1 - z.y0, v = z.k === 'ligera' ? -9 : z.k === 'honda' ? 60 : 0, y = calm ? m.y : z.y0 + (((m.y - z.y0 + t * v * (0.6 + m.p / 14)) % H) + H) % H, x = m.b ? m.b + Math.sin(m.p * 3) * 3 : m.x + (z.k === 'lenta' ? 0 : Math.sin(t * 0.7 + m.p) * 3); if (!inside(x * A, y * A, 6) || World.solidPx(x, y)) continue; const c = this.COL[z.k]; g.globalAlpha = m.b ? 0.9 : 0.5; const X = Math.round(x * A), Y = Math.round(y * A); if (z.k === 'honda') R(g, X, Y - 4, 1, 8, c[m.b ? 1 : 0]); else if (z.k === 'lenta') { R(g, X - 2, Y, 5, 1, c[0]); R(g, X, Y - 2, 1, 5, c[1]); } else R(g, X, Y, m.b ? 3 : 2, m.b ? 3 : 2, c[m.p > 5 ? 1 : 0]); } g.globalAlpha = 1;
  },
};
