// Salas de la campaña. Cada sala ocupa celdas de 32x18 casillas en la cuadrícula del mundo (como el mapa del jugador),
// así las conexiones se deducen por vecindad: basta con declarar qué lados están abiertos ("L0 R1 U0 D2").
// La geometría y los objetos se escriben con un lenguaje mínimo en js/data/salas-*.js (ver docs/ARQUITECTURA.md).
const CW = 32, CH = 18, FLOOR = 15; // suelo de cada celda en la fila local 15
const ROOMS = {};
const defRooms = list => { for (const r of list) ROOMS[r.id] = r; };
const OP_TILE = { R: ROCK, A: AIR, X: CRATE, K: CRACK, O: OOZE, W: PLANKS, Z: SEAL };

const Rooms = {
  cells: null,
  index() { this.cells = {}; for (const r of Object.values(ROOMS)) if (!r.inside) for (let j = 0; j < r.h; j++) for (let i = 0; i < r.w; i++) this.cells[(r.x + i) + ',' + (r.y + j)] = r; },
  exits(r) { return r.exits || (r.exits = (r.ex || '').split(' ').filter(Boolean).map(s => ({ side: s[0], n: +s.slice(1) }))); },
  // Algunas salas tienen variante viva durante el prólogo (r.pro)
  live(r) { return r && r.pro && Game.camp && Camp.S && Camp.one('prologo') ? r.alive || (r.alive = Object.assign({}, r, { boss: null, amb: null }, r.pro, { exits: null })) : r; },
  sky(r) { return BIOME[r.biome].sky; },
  // Sala y salida al otro lado
  across(r, e) {
    if (!this.cells) this.index(); const S = { L: [-1, e.n], R: [r.w, e.n], U: [e.n, -1], D: [e.n, r.h] }[e.side], x = r.x + S[0], y = r.y + S[1], to = this.live(this.cells[x + ',' + y]); if (!to) return null;
    const side = { L: 'R', R: 'L', U: 'D', D: 'U' }[e.side], n = side === 'L' || side === 'R' ? y - to.y : x - to.x; return { room: to, exit: this.exits(to).find(q => q.side === side && q.n === n) };
  },
  // Hueco de una salida en casillas: rango [a, b] (filas o columnas) y fila del suelo
  gap(r, e) {
    if (r.arena) return { a: 0, b: 16, floor: 17 };
    if (e.side === 'U' || e.side === 'D') return { a: e.n * CW + 14, b: e.n * CW + 17 };
    const top = e.n * CH, to = this.across(r, e), open = this.sky(r) && to && this.sky(to.room), over = this.exits(r).some(q => q.side === e.side && q.n === e.n - 1); // si justo encima hay otra entrada, el hueco no se come su suelo
    return { a: open ? (e.n ? top - (over ? 0 : 3) : 0) : top + 11, b: top + 14, floor: top + FLOOR, open };
  },
  // Las entradas altas siguen rectas: tablones desde la repisa hasta la columna 10, o hasta la entrada de enfrente si la sala es un pozo
  ledge(r, e, at) {
    if ((e.side !== 'L' && e.side !== 'R') || e.n >= r.h - 1) return null; const W = r.w * CW, y = e.n * CH + FLOOR, pair = r.w === 1 && this.exits(r).some(q => q.side === (e.side === 'L' ? 'R' : 'L') && q.n === e.n); if (pair) return [5, W - 6, y];
    const s = e.side === 'L' ? 1 : -1, c0 = s > 0 ? 5 : W - 6; let n = 0; while (n < 6 && [-2, -1, 0, 1, 2].every(d => at(c0 + s * n, y + d) === AIR)) n++; return n ? s > 0 ? [c0, c0 + n - 1, y] : [c0 - n + 1, c0, y] : null;
  },
  outside(r, c, row) { // qué hay más allá del borde
    if (!r) return c < 0 || c >= MW ? ROCK : row < 0 ? AIR : ROCK;
    for (const e of this.exits(r)) {
      const g = this.gap(r, e);
      if ((e.side === 'L' && c < 0) || (e.side === 'R' && c >= MW)) { if (row >= g.a && row <= g.b || (g.open && row < 0 && e.n === 0)) return AIR; }
      else if ((e.side === 'U' && row < 0) || (e.side === 'D' && row >= MH)) if (c >= g.a && c <= g.b) return AIR;
    }
    // A cielo abierto, lo que toca el borde superior (acantilados, verjas) sigue hacia arriba: no se salta por encima
    return row < 0 && c >= 0 && c < MW && this.sky(r) && !SOLID[World.grid[c]] ? AIR : ROCK;
  },
  parse(s) { return (s || '').split(';').map(q => q.trim()).filter(Boolean).map(q => q.split(/\s+/)); },

  // Construye la rejilla en World. flags: función que dice si una condición de la partida se cumple.
  build(r, has) {
    const w = World; w.ghost = false;
    if (r.arena) { w.build(); w.room = r; w.fill(MW - 2, 0, MW - 1, 16, AIR); if (has('seis_mina')) { w.target.hit = true; w.gateY = 48; w.fill(58, 19, 58, 21, AIR); } if (has('seis_tablas')) w.fill(68, 19, 68, 21, AIR); w.relic.on = !has('seis_reliquia'); w.gates = []; w.presses = []; w.gas = []; this.objects(r); return; }
    w.resize(r.w * CW, r.h * CH); w.arena = false; w.room = r; w.barrels = []; w.objs = []; w.gates = []; w.presses = []; w.gas = []; w.hooks = []; w.bell = w.target = w.bottle = w.relic = null; w.cracks = {};
    const f = w.fill.bind(w), sky = this.sky(r), rn = this.rand(r.id);
    f(0, MH - 3, MW - 1, MH - 1, ROCK); f(0, 0, 1, MH - 1, ROCK); f(MW - 2, 0, MW - 1, MH - 1, ROCK);
    if (!sky) { f(0, 0, MW - 1, 1, ROCK); if (!r.inside && !BIOME[r.biome].flat) for (let c = 2; c < MW - 2;) { const n = 2 + rn() * 5 | 0, d = rn() * 2.6 | 0; if (d) f(c, 2, Math.min(MW - 3, c + n), 1 + d, ROCK); c += n; } }
    const ex = this.exits(r);
    for (const e of ex) if ((e.side === 'L' || e.side === 'R') && e.n < r.h - 1) { const y = e.n * CH + FLOOR; e.side === 'L' ? f(0, y, 4, y + 2, ROCK) : f(MW - 5, y, MW - 1, y + 2, ROCK); }
    for (const o of this.parse(r.ops)) {
      const n = o.slice(1).map(Number), k = o[0];
      if (k in OP_TILE) f(n[0], n[1], n[2] ?? n[0], n[3] ?? n[1], OP_TILE[k]);
      else if (k === 'P') f(n[0], n[1], n[2], n[1], PLAT); else if (k === 'E') f(n[0], n[1], n[2], n[1], GHOST); else if (k === 'S') f(n[0], n[1], n[2], n[1], SPIKE);
      else if (k === 'H') w.hooks.push({ x: n[0] * T + 8, y: n[1] * T + 8 });
      else if (k === 'B') w.barrels.push({ x: n[0] * T + 8, y: n[1] * T, on: true, fuse: 0 });
      else if (k === 'G') { const g = o.slice(2).map(Number), open = has(o[1]); w.gates.push({ id: o[1], c0: g[0], r0: g[1], c1: g[2], r1: g[3], open, y: open ? 1 : 0 }); if (!open) f(...g, GATE); }
      else if (k === 'V') w.presses.push({ x: n[0] * T, w: (n[1] || 3) * T, top: n[2] * T, bot: n[3] * T, per: n[4] || 2.4, ph: n[5] || 0, y: 0 });
      else if (k === 'N') w.gas.push({ x0: n[0] * T, y0: n[1] * T, x1: n[2] * T + T, y1: n[3] * T + T });
    }
    for (const e of ex) {
      const g = this.gap(r, e);
      if (e.side === 'L') f(0, g.a, 1, g.b, AIR); else if (e.side === 'R') f(MW - 2, g.a, MW - 1, g.b, AIR);
      else if (e.side === 'U') { for (let row = 0; row < 5; row++) for (let c = g.a; c <= g.b; c++) if (w.at(c, row) === ROCK) w.grid[row * MW + c] = AIR; }
      else { f(g.a, MH - 3, g.b, MH - 1, AIR); f(g.a, MH - 3, g.b, MH - 3, PLAT); }
    }
    for (const e of ex) { const g = this.ledge(r, e, (c, q) => w.at(c, q)); if (g) for (let c = g[0]; c <= g[1]; c++) if (w.at(c, g[2]) === AIR) f(c, g[2], c, g[2], PLAT); }
    // Paredes y tapias ya rotas en la partida
    for (let q = 0; q < MW * MH; q++) if (w.grid[q] === CRACK || w.grid[q] === SEAL || w.grid[q] === PLANKS) if (has('roto:' + r.id + ':' + this.chunk(q % MW, q / MW | 0))) w.grid[q] = AIR;
    this.objects(r);
  },
  objects(r) { for (const o of this.parse(r.obj)) World.objs.push({ k: o[0], id: o[1], x: o[2] * T + 8, y: o[3] * T, arg: o.slice(4) }); },
  rand(id) { let h = 7; for (const ch of id) h = h * 31 + ch.charCodeAt(0) | 0; return () => { h = Math.imul(h ^ h >>> 15, 2246822519) + 0x9e3779b9 | 0; return (h >>> 0) / 4294967296; }; },
  // Identifica una pared rompible por su esquina superior izquierda declarada en ops
  chunk(c, r) { const room = World.room; for (const o of this.parse(room.ops)) if ('KZW'.includes(o[0])) { const n = o.slice(1).map(Number); if (c >= n[0] && c <= (n[2] ?? n[0]) && r >= n[1] && r <= (n[3] ?? n[1])) return n[0] + '_' + n[1]; } return c + '_' + r; },
};
