// node tests/entradas.test.js — nadie se cae al entrar: por cada puerta lateral se entra corriendo y se mira que haya suelo los primeros pasos.
// También comprueba que el Giro de Quiroga siga detrás de Cuervo y que al Escondite no se suba sin el lazo.
const E = require('./arnes.js')(); let bad = 0, n = 0; const fail = m => { bad++; console.log('FALLA ' + m); };
for (const q of E(`Object.values(ROOMS).filter(r => !r.inside).flatMap(r => Rooms.exits(r).filter(e => e.side === 'L' || e.side === 'R').map(e => {
  Rooms.build(r, () => false); const d = e.side === 'L' ? 1 : -1, y0 = Rooms.gap(r, e).floor * T, b = { x: d > 0 ? 10 : WORLD_W - 10, y: y0, w: 10, h: 25, vx: d * CFG.player.run, vy: 0, ground: true, drop: 0 }; let low = y0, col = 0;
  for (let i = 0; i < 240 && col < 8; i++) { b.vy = Math.min(CFG.maxFall, b.vy + CFG.gravity / 120); b.vx = d * CFG.player.run; World.move(b, 1 / 120); low = Math.max(low, b.y); col = (d > 0 ? b.x : WORLD_W - b.x) / T; }
  return { id: r.id, e: e.side + e.n, cae: (low - y0) / T, col: Math.round(col) };
}))`)) { n++; if (q.cae > 2.1) fail(`${q.id} ${q.e}: a los ${q.col} pasos te caes ${q.cae.toFixed(1)} casillas`); }
const de = E(`Object.values(ROOMS).flatMap(r => Rooms.parse(r.obj).filter(o => o[0] === 'item' && o[1] === 'a_revolver').map(o => [r.boss && r.boss.id, o[4]]))`);
if (de.length !== 1 || !de[0][0] || de[0][0] !== de[0][1]) fail('el Giro de Quiroga no está detrás de un jefe: ' + JSON.stringify(de));
if (!E(`Rooms.build(ROOMS.vereda, () => false), World.gates.some(g => g.id === 'h_lazo' && !g.open) && [13, 14, 15].every(c => { for (let r = 0; r < 15; r++) if (!SOLID[World.at(c, r)]) return false; return true; })`)) fail('por la Vereda Vieja se pasa sin el lazo');
console.log(bad ? bad + ' fallos' : `ok   ${n} entradas con suelo, y el rebote detrás de Cuervo`); process.exit(bad ? 1 : 0);
