// PARIDAD. Genera partidas de prueba (pulsaciones con semilla) que se juegan igual en la versión web y en Godot. Uso: node guiones.js
// Orden: [teclas, puntería, pasos de 1/120 s]. Puntería: null, [dx, dy] desde el jugador o "e" (el enemigo más cercano)
const fs = require('fs'), path = require('path'), R = path.join(__dirname, '../..'), web = path.join(R, '..');
const S = JSON.parse(fs.readFileSync(path.join(web, 'tests/navegador/salas.json'))), out = [];
let s = 7; const rnd = () => { s = s + 0x6d2b79f5 | 0; let r = Math.imul(s ^ s >>> 15, 1 | s); r = r + Math.imul(r ^ r >>> 7, 61 | r) ^ r; return ((r ^ r >>> 14) >>> 0) / 4294967296; }, de = a => a[rnd() * a.length | 0];
for (const [id, q] of Object.entries(S)) out.push({ id, tipo: 'cara', semilla: 11, camino: q.camino.split(';').map(o => { const [d, a, n] = o.split(' '); return [+d, a, +n]; }) });
const salas = process.argv[2] ? process.argv[2].split(',') : JSON.parse(fs.readFileSync(path.join(__dirname, 'salas-con-pelea.json')));
const JEFES = salas.slice(0, 14), otras = salas.slice(14), tandas = [...salas.map(id => [id, 'sala', 70]), ...JEFES.map(id => [id, 'jefe', 130]), ...otras.map(id => [id, 'todo', 90]), ['oleadas', 'oleadas', 260]];
for (const [id, tipo, largo] of tandas) {
  const L = [], mas = tipo !== 'sala'; let d = 1;
  for (let i = 0; i < largo; i++) {
    const K = []; if (rnd() < 0.2) d = -d; if (rnd() < 0.75) K.push(d > 0 ? 'KeyD' : 'KeyA'); let n = de([6, 10, 16, 24, 40]), a = null; const u = rnd();
    if (u < 0.18) K.push('Space'); else if (u < 0.28) K.push('ShiftLeft'); else if (u < 0.6) { K.push('Mouse0'); a = 'e'; n = de([6, 14, 30]); } else if (u < 0.68) K.push('KeyF'); else if (u < 0.76) { K.length = 0; K.push('KeyR'); n = de([20, 40, 70]); } else if (u < 0.8) K.push('KeyC'); else if (u < 0.84) { K.push('Mouse2'); a = 'e'; } else if (u < 0.88) K.push('KeyS'); else if (u < 0.91) K.push('KeyQ'); else if (u < 0.94) K.push(de(['Digit1', 'Digit2', 'Digit3', 'Digit4'])); else if (mas) K.push(de(['KeyG', 'KeyV', 'KeyH', 'KeyV', 'KeyW']));
    if (!a) a = [rnd() * 200 - 100, rnd() * 120 - 80].map(x => Math.round(x)); L.push([K, a, n]);
  }
  out.push({ id: tipo === 'sala' || tipo === 'oleadas' ? id : tipo + ':' + id, sala: id, tipo, semilla: 100 + out.length, camino: L });
}
fs.writeFileSync(path.join(R, 'Godot_Project/tests/partidas.json'), '[\n' + out.map(o => JSON.stringify(o)).join(',\n') + '\n]\n'); console.log(out.length, 'partidas');
