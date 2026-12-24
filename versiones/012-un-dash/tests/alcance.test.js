// node tests/alcance.test.js [sala] — recorre cada sala con la física real del juego y comprueba que la campaña
// puede completarse: qué se alcanza con cada habilidad, que ninguna llave quede tras su propia puerta
// y que desde ningún punto alcanzable se pierda el camino de vuelta a un descanso.
const E = require('./arnes.js')(); const only = process.argv[2];
E(`globalThis.Sim = {
  dt: 1 / 60, P: CFG.player,
  body(x, y) { return { x, y, w: CFG.player.w, h: CFG.player.h, vx: 0, vy: 0, ground: true, drop: 0 }; },
  hazard(b) { for (const [x, y] of [[b.x - 4, b.y - 2], [b.x + 4, b.y - 2], [b.x, b.y - 2]]) { const t = World.at(Math.floor(x / T), Math.floor(y / T)); if (t === SPIKE || t === OOZE) return true; } return false; },
  out(b) { return b.x < 0 ? 'L' : b.x > WORLD_W ? 'R' : b.y - b.h < -6 && !Rooms.sky(World.room) ? 'U' : b.y > WORLD_H + 6 ? 'D' : null; },
  // Ejecuta una maniobra y devuelve el punto donde aterriza, o la salida que cruza
  run(x, y, m, touch) {
    const b = this.body(x, y), P = this.P, dt = this.dt; let dj = m.dj, ds = m.ds ? m.ds.slice() : [], dash = 0, hook = null;
    if (m.drop) { if (!World.isPlat(Math.floor(x / T), Math.floor(y / T))) return null; b.drop = 0.16; b.y += 1; b.ground = false; }
    if (m.jump) { b.vy = -P.jump * m.jump; b.ground = false; }
    for (let t = 0; t < 2.4; t += dt) {
      const dir = m.turn && t > m.turn ? -m.dir : m.dir;
      if (hook) { const dx = hook.x - b.x, dy = hook.y - (b.y - 14), d = Math.hypot(dx, dy); if (d < 16 || hook.t > 0.75) { b.vy = -CFG.lasso.pull * 0.72; b.vx = m.dir * 150; hook = null; } else { b.vx = dx / d * CFG.lasso.pull; b.vy = dy / d * CFG.lasso.pull; hook.t += dt; } }
      else if (m.hook !== undefined && t >= m.hook && !b.hooked) { b.hooked = true; let best = null; for (const h of World.hooks || []) { const d = Math.hypot(h.x - b.x, h.y - b.y + 18); if (d < CFG.lasso.range && d > 20 && h.y < b.y && (!best || d < best.d) && World.sees(b.x, b.y - 18, h.x, h.y)) best = { ...h, d, t: 0 }; } if (!best) return null; hook = best; }
      else if (dash > 0) { dash -= dt; if (dash <= 0) { b.vx *= P.dashKeep; b.vy *= 0.4; } }
      else {
        if (ds.length && t >= ds[0][0]) { const [, dx, dy] = ds.shift(), n = Math.hypot(dx, dy); b.vx = dx / n * P.dashSpeed; b.vy = dy / n * P.dashSpeed * 0.85; dash = P.dashTime; }
        else { b.vx = approach(b.vx, dir * P.run, (b.ground ? P.accel : P.airAccel) * dt); b.vy = Math.min(CFG.maxFall, b.vy + CFG.gravity * dt); if (dj && t >= dj) { b.vy = -P.jump * 0.94; dj = 0; } }
      }
      b.drop = Math.max(0, b.drop - dt); World.move(b, dt); touch(b); const o = this.out(b); if (o) return { out: o, x: b.x, y: b.y };
      if (this.hazard(b)) return null; if (b.ground && !hook && dash <= 0 && (t > (m.walk || 0.1))) return b;
    }
    return null;
  },
  macros(has) {
    const M = []; for (const dir of [-1, 1]) { M.push({ dir, walk: 0.12 }, { dir, walk: 0.5 }); }
    for (const dir of [-1, 0, 1]) {
      M.push({ dir, drop: 1 }, { dir, jump: 1 }); if (dir) M.push({ dir, jump: 1, turn: 0.4 }, { dir, jump: 0.7 }, { dir, jump: 1, ds: [[0.3, dir, 0]] }, { dir, jump: 1, ds: [[0.36, dir, -1]] }, { dir, drop: 1, turn: 0.3 });
      M.push({ dir, jump: 1, ds: [[0.34, 0, -1]] });
      if (has('h_salto')) { M.push({ dir, jump: 1, dj: 0.36 }, { dir, jump: 1, dj: 0.36, ds: [[0.7, dir, dir ? 0 : -1]] }); }
      if (has('h_lazo')) M.push({ dir, jump: 1, hook: 0.02 }, { dir, jump: 1, hook: 0.3 }, { dir, jump: 1, hook: 0.3, ds: [[1.3, dir, -1]] });
    }
    return M;
  },
  explore(id, start, has) {
    const r = ROOMS[id]; Rooms.build(r, has); World.ghost = has('h_abismo');
    for (let i = 0; i < World.grid.length; i++) { const t = World.grid[i]; if ((t === CRACK || t === PLANKS) && has('w_recortada') || (t === SEAL && has('w_fusil')) || (r.arena && t === GATE)) World.grid[i] = AIR; }
    const M = this.macros(has), seen = new Set(), q = [], exits = new Set(), objs = new Set(), key = b => Math.round(b.x / 13) + ',' + Math.round(b.y / 4);
    const gasOk = has('h_mascara'), inGas = b => World.gas.some(g => b.x > g.x0 && b.x < g.x1 && b.y - 10 > g.y0 && b.y - 10 < g.y1);
    const touch = b => { if (!gasOk && inGas(b)) { b.dead = true; } if (!b.dead) World.objs.forEach((o, i) => { if (Math.abs(o.x - b.x) < 16 && Math.abs(o.y - b.y) < 26) objs.add(i); }); };
    const push = b => { const k = key(b); if (!seen.has(k)) { seen.add(k); q.push({ x: b.x, y: b.y }); } };
    const s0 = this.body(start.x, start.y); s0.vy = start.vy || 0; s0.vx = start.vx || 0; for (let t = 0; t < 3 && !(s0.ground && t > 0.02); t += this.dt) { s0.ground = false; if (start.dir) s0.vx = approach(s0.vx, start.dir * 168, 1150 * this.dt); s0.vy = Math.min(CFG.maxFall, s0.vy + CFG.gravity * this.dt); World.move(s0, this.dt); if (s0.ground) break; } if (!this.hazard(s0)) push(s0);
    let cells = 0; while (q.length && cells++ < 2500) { const n = q.shift(); for (const m of M) { const e = this.run(n.x, n.y, m, touch); if (!e || e.dead) continue; if (e.out) { const ex = Rooms.exits(r).find(z => { if (z.side !== e.out) return false; const g = Rooms.gap(r, z); return z.side === 'L' || z.side === 'R' ? e.y / T >= g.a - 1 && e.y / T <= g.b + 2 : e.x / T >= g.a - 1 && e.x / T <= g.b + 2; }); if (ex) exits.add(ex.side + ex.n); } else push(e); } }
    return { exits: [...exits], objs: World.objs.map((o, i) => ({ ...o, ok: objs.has(i) })), n: seen.size };
  },
  starts(id, via) { // punto de llegada por una salida
    const r = ROOMS[id]; if (via.door) { Rooms.build(r, () => false); const d = World.objs.find(o => o.k === 'door' && o.id === via.door); return [{ x: d.x, y: d.y }]; }
    if (via.obj) { Rooms.build(r, () => false); const o = World.objs.find(o => o.id === via.obj); return [{ x: o.x, y: o.y }]; }
    const g = Rooms.gap(r, via); if (via.side === 'L') return [{ x: 8, y: g.floor * T }]; if (via.side === 'R') return [{ x: (r.arena ? 76 : r.w * CW) * T - 8, y: g.floor * T }];
    if (via.side === 'U') return [{ x: (g.a + 2) * T, y: 28 }, { x: (g.a + 2) * T, y: 28, dir: 1 }]; return [{ x: (g.a + 2) * T, y: (r.h * CH - 3) * T }];
  },
};0`);
const S = E('Sim'), ROOMS = E('ROOMS'), Rooms = E('Rooms'); let bad = 0; const fail = m => { bad++; console.log('FALLA ' + m); };
// 1. Vecindad: toda salida tiene pareja, y ninguna sala se solapa
const cells = {}; for (const r of Object.values(ROOMS)) if (!r.inside) for (let j = 0; j < r.h; j++) for (let i = 0; i < r.w; i++) { const k = (r.x + i) + ',' + (r.y + j); if (cells[k]) fail(`solape ${r.id} y ${cells[k]} en ${k}`); cells[k] = r.id; }
for (const r of Object.values(ROOMS)) if (!r.inside) for (const e of Rooms.exits(r)) { const a = Rooms.across(r, e); if (!a || !a.exit) fail(`salida sin pareja ${r.id} ${e.side}${e.n} -> ${a ? a.room.id : 'nada'}`); }
if (bad) process.exit(1);
// 2. Progresión global por punto fijo. Los objetos y palancas alcanzados amplían lo que se puede hacer.
// Cada habilidad solo se tiene en cuenta en las salas donde cambia algo: así se reutiliza lo ya explorado
const cache = {}, MATTERS = { h_lazo: 'H', h_mascara: 'N', h_abismo: 'E', w_recortada: 'KW', w_fusil: 'Z' };
const probe = (id, via, flags) => { const r = ROOMS[id], gates = Rooms.parse(r.ops).filter(o => o[0] === 'G').map(o => o[1]), kinds = Rooms.parse(r.ops).map(o => o[0]).join(''), rel = ['h_salto', ...Object.keys(MATTERS).filter(f => [...MATTERS[f]].some(c => kinds.includes(c)))], k = id + JSON.stringify(via) + [...rel, ...gates].filter(f => holds(flags, f)); if (cache[k]) return cache[k]; const has = f => holds(flags, f); const rs = S.starts(id, via).map(s => S.explore(id, s, has)); const m = rs[0]; for (const q of rs.slice(1)) { for (const e of q.exits) if (!m.exits.includes(e)) m.exits.push(e); q.objs.forEach((o, i) => { m.objs[i].ok = m.objs[i].ok || o.ok; }); } return cache[k] = m; };
const ENEMY = Object.values(ROOMS).filter(r => r.amb).map(r => r.amb.id), needs = { f_boca: ['k_mina', 'f_presa'], f_ficha: ['k_ficha'], f_nave: ['f_campana', 'f_nombre', 'f_hora'], f_direccion: ['k_sello'] };
// Condiciones de las compuertas: una bandera o un recuento '#prefijo>=n'
const holds = (flags, f) => { if (f.includes('|')) return f.split('|').some(q => holds(flags, q)); if (f.includes('&')) return f.split('&').every(q => holds(flags, q)); if (f[0] === '!') return !holds(flags, f.slice(1)); if (f[0] !== '#') return flags.has(f); const [k, n] = f.slice(1).split('>='); return [...flags].filter(x => x.startsWith(k)).length >= +n; };
const flood = (flags, from) => { // devuelve nodos (sala + entrada) y objetos alcanzados
  const seen = {}, q = [from], got = new Set(), edges = {}; const key = (a, v) => a + '|' + (v.door ? 'door' + v.door : v.obj ? 'obj' + v.obj : v.side + v.n);
  while (q.length) { const [id, via] = q.shift(), k = key(id, via); if (seen[k]) continue; const p = probe(id, via, flags); seen[k] = p; edges[k] = [];
    for (const o of p.objs) if (o.ok) { got.add(id + ':' + o.k + ':' + o.id); if (o.k === 'door') { q.push([o.id, { door: id }]); edges[k].push(key(o.id, { door: id })); } }
    for (const e of p.exits) { const a = Rooms.across(ROOMS[id], { side: e[0], n: +e.slice(1) }); q.push([a.room.id, { side: a.exit.side, n: a.exit.n }]); edges[k].push(key(a.room.id, a.exit)); } }
  return { seen, got, edges };
};
if (only) { const flags = new Set(process.argv.slice(3)); const vias = [...Rooms.exits(ROOMS[only]), ...Rooms.parse(ROOMS[only].obj).filter(o => o[0] === 'door' || o[0] === 'rest').map(o => o[0] === 'door' ? { door: o[1] } : { obj: o[1] })]; for (const v of vias) { const p = probe(only, v, flags); console.log(v.side ? v.side + v.n : JSON.stringify(v), '-> salidas', p.exits.join(' '), '| sin alcanzar:', p.objs.filter(o => !o.ok).map(o => o.k + ':' + o.id).join(' ') || 'nada', '| nodos', p.n); } process.exit(0); }
const flags = new Set(), order = []; let prev = -1, res;
while (prev !== flags.size) {
  prev = flags.size; res = flood(flags, ['seis', { obj: 'r_seis' }]);
  // Sin callejones: desde todo nodo alcanzable se vuelve a algún descanso y a Seis Tumbas
  const back = {}; for (const [k, l] of Object.entries(res.edges)) for (const t of l) (back[t] = back[t] || []).push(k); const ok = new Set(Object.keys(res.seen).filter(k => k.startsWith('seis|'))), st = [...ok]; while (st.length) for (const p of back[st.pop()] || []) if (!ok.has(p)) { ok.add(p); st.push(p); }
  const lost = Object.keys(res.seen).filter(k => !ok.has(k)); if (lost.length) fail(`sin retorno con [${[...flags].filter(f => /^[hw]_/.test(f))}]: ${lost.join(' ')}`);
  for (const g of res.got) { const [room, k, id] = g.split(':'), add = f => { if (!flags.has(f)) { flags.add(f); order.push(`${f} (${room})`); } }; if (k === 'item' || k === 'lever') add(id); if (k === 'spot' && id.startsWith('f_')) add(id); if (k === 'lock' && needs[id].every(f => flags.has(f))) add(id); if (room === 'patibulo') add('k_mina'); if (ROOMS[room].boss) add('jefe_' + ROOMS[room].boss.id); if (ROOMS[room].amb) add(ROOMS[room].amb.id); }
}
console.log('Orden de progresión:\n  ' + order.filter(o => /^[hwkf]_/.test(o)).join('\n  '));
const all = Object.values(ROOMS), reached = new Set(Object.keys(res.seen).map(k => k.split('|')[0])); for (const r of all) if (!reached.has(r.id)) fail('sala inalcanzable: ' + r.id);
for (const r of all) if (reached.has(r.id)) for (const o of Rooms.parse(r.obj)) if (!res.got.has(r.id + ':' + o[0] + ':' + o[1])) fail(`objeto inalcanzable en ${r.id}: ${o[0]} ${o[1]}`);
for (const r of all) for (const e of Rooms.exits(r)) { let used = false; for (const [k, p] of Object.entries(res.seen)) if (k.startsWith(r.id + '|') && p.exits.includes(e.side + e.n)) used = true; if (!used && !(r.id === 'estomago' && e.side === 'U')) fail(`salida que nadie puede usar: ${r.id} ${e.side}${e.n}`); }
if (!flags.has('f_final')) fail('no se llega al final');
console.log(bad ? bad + ' fallos' : `ok   ${reached.size} salas, ${res.got.size} objetos y final alcanzables, siempre con camino de vuelta`); process.exit(bad ? 1 : 0);
