// LOS FONDOS DE LA PORTADA. Diez, uno por tramo de la historia: el menú enseña el sitio al que has llegado, con su cielo,
// su música y lo que flota en el aire. Sale de la última partida guardada. x, y: casillas donde espera el pistolero.
const Covers = {
  LIST: [
    { id: 'horca', name: 'La horca', music: 'portada', air: 'rayos', line: 'Junio de 1871. Seis nombres en una mesa. Uno de ellos es el tuyo, y todavía no lo sabes.' },
    { id: 'noche', name: 'La última noche', room: 'vereda', pro: 1, x: 24, y: 15, music: 'menu_noche', air: 'luciernagas', when: 'prologo' },
    { id: 'tumbas', name: 'Seis tumbas', room: 'cementerio', x: 44, y: 15, music: 'cementerio', air: 'humo', when: 'm_prologo' },
    { id: 'mina', name: 'El Turno Seis', room: 'candil', x: 40, y: 15, music: 'menu_mina', air: 'ascuas', when: 'jefe_cuervo' },
    { id: 'vela', name: 'Santa Vela', room: 'camposanto', x: 46, y: 33, music: 'menu_vela', air: 'ceniza', when: 'jefe_horror' },
    { id: 'via', name: 'La vía que nadie usa', room: 'viaducto', x: 47, y: 11, music: 'linea', air: 'vapor', when: 'f_registro' },
    { id: 'despacho', name: 'Dirección General', room: 'vestibulo', x: 48, y: 15, music: 'menu_tinta', air: 'papeles', when: 'f_direccion' },
    { id: 'linde', name: 'La linde', room: 'mirador', x: 34, y: 15, music: 'menu_linde', air: 'sol', when: 'f_libros' },
    { id: 'agua', name: 'La compuerta', room: 'aliviadero', x: 16, y: 33, music: 'desague', air: 'gotas', when: 'f_vado' },
    { id: 'alba', name: 'Amanecer', room: 'ultima', x: 66, y: 15, music: 'alba', air: 'sol', when: 'fin_alba', sky: ['#2a1a2c', '#4a2a3a', '#7a3f42', '#ab5f45', '#d58a52', '#eeb36a', '#f7d695', '#fff0c4'] },
    { id: 'vigilia', name: 'Vigilia', room: 'candil', x: 58, y: 15, music: 'candil', air: 'humo', when: 'fin_vigilia' },
  ],
  cur: null, bits: [], force: '',
  pick() { if (this.force) return this.LIST.find(c => c.id === this.force); const L = Title.last(), F = L && L.S.flags; if (!F) return this.LIST[0]; if (F.f_final) return this.LIST.find(c => c.id === (F.fin_alba ? 'alba' : 'vigilia')); let best = this.LIST[F.prologo ? 1 : 2]; for (const c of this.LIST) if (c.when && F[c.when] && !/^fin_/.test(c.when) && !(c.id === 'noche' && !F.prologo)) best = c; return best; },
  // Prepara el mundo de la portada; la arena de siempre es un fondo más
  set() {
    const c = this.cur = this.pick(); this.bits = []; Sfx.menu = c.music; if (!c.room) { Decor.arena(); World.build(); Render.skyFor(null); Game.player = new Player(33 * T - 24, 22 * T); return; }
    const r0 = ROOMS[c.room], r = c.pro ? Object.assign({}, r0, r0.pro, { boss: null, amb: null, exits: null }) : r0; Rooms.build(r, () => true); World.objs = []; World.barrels = []; World.gas = []; World.hooks = []; World.flood = 0; Decor.room(r); Render.skyFor(r.biome); if (c.sky) Render.sky = [Scenery.sky(artC.width, artC.height, c.sky, 0, true), Scenery.sky(artC.width, artC.height, c.sky, 0, true)];
    Game.player = new Player(c.x * T, c.y * T);
  },
  resize() { if (Game.mode === 'title' && this.cur && this.cur.room) { const p = Game.player; this.set(); Game.player.x = p.x; } },
  // Lo que flota: papeles, ceniza, ascuas, vapor, gotas, luciérnagas
  air(g, w, h, t, dt) {
    const k = this.cur ? this.cur.air : 'rayos', N = { papeles: 16, ceniza: 46, ascuas: 38, luciernagas: 22, gotas: 34, vapor: 14, humo: 16, sol: 18, rayos: 16 }[k], B = PAL.bone, E = PAL.ember;
    if (k === 'rayos' || k === 'sol') { g.globalCompositeOperation = 'lighter'; for (let i = 0; i < 5; i++) { const x = w * (0.56 + i * 0.12) + Math.sin(t * 0.13 + i) * 14; g.globalAlpha = (k === 'sol' ? 0.075 : 0.05) + Math.sin(t * 0.4 + i * 2) * 0.02; P(g, k === 'sol' ? E[3] : E[2], [x, 0, x + 34, 0, x - 120, h, x - 210, h]); } g.globalCompositeOperation = 'source-over'; g.globalAlpha = 1; }
    for (let i = 0; i < N; i++) {
      const s = i * 173.3, v = i % 5; g.globalAlpha = 1;
      if (k === 'papeles') { const y = (t * (16 + v * 6) + s) % (h + 40) - 20, x = (s * 1.9 + Math.sin(t * 0.7 + i) * 46) % (w + 40), a = Math.sin(t * 1.3 + i) * 0.9, z = 5 + v; P(g, PAL.ink, spin([-z - 1, -z * 1.3 - 1, z + 1, -z * 1.3 - 1, z + 1, z * 1.3 + 1, -z - 1, z * 1.3 + 1], a, x, y)); P(g, B[2 + i % 3], spin([-z, -z * 1.3, z, -z * 1.3, z, z * 1.3, -z, z * 1.3], a, x, y)); for (let j = -1; j < 2; j++) L(g, ...spin([-z * 0.6, j * 4], a, x, y), ...spin([z * 0.5, j * 4], a, x, y), 1, '#4d4a8c'); }
      else if (k === 'ceniza') { const y = (t * (9 + v * 4) + s) % (h + 10), x = (s * 2.3 + Math.sin(t * 0.5 + i) * 26 - t * 5) % w; R(g, (x + w) % w, y, 1 + (i % 4 === 0), 1 + (i % 4 === 0), i % 3 ? '#cfd0be' : '#8b9191'); }
      else if (k === 'ascuas') { const y = h - (t * (14 + v * 7) + s) % (h + 20), x = (s * 2.1 + Math.sin(t * 0.9 + i) * 18) % w; g.globalAlpha = clamp(y / h + 0.15, 0, 1); R(g, x, y, 2, 2, E[2 + i % 3]); }
      else if (k === 'luciernagas') { const x = (s * 2.7 + Math.sin(t * 0.33 + i) * 60) % w, y = h * 0.45 + (s * 1.3 % (h * 0.5)) + Math.sin(t * 0.7 + i * 2) * 14, a = Math.max(0, Math.sin(t * 1.6 + i * 1.9)); g.globalAlpha = a * 0.25; D(g, x, y, 5, '#d8e07a'); g.globalAlpha = a; R(g, x, y, 2, 2, '#f4f7b8'); }
      else if (k === 'gotas') { const u = (t * (0.5 + v * 0.13) + s) % 1, x = s * 3.1 % w; R(g, x, u * u * h, 1, 6 + u * 8, '#b4e0dc'); if (u > 0.94) R(g, x - 4, h - 12, 9, 1, '#b4e0dc'); }
      else { const W = (k === 'vapor' ? 90 : 60) + i % 3 * 34, x = (t * (9 + v * 5) + s) % (w + 260) - 130, y = h - 14 - i % 4 * (k === 'humo' ? 24 : 15) + Math.sin(t * 0.5 + i) * 4; g.globalAlpha = k === 'vapor' ? 0.13 : 0.1; for (let j = 0; j < 4; j++) R(g, x - W * (0.5 - j * 0.09), y - j * 3, W * (1 - j * 0.18), 3, { vapor: '#b8c4b8', humo: '#6b5a4a', sol: '#ffd98a' }[k] || '#b08d5a'); }
    } g.globalAlpha = 1;
  },
};
