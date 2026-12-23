// Carga los módulos de lógica del juego en node, con el arte y el sonido sustituidos por funciones vacías.
const fs = require('fs'), path = require('path'), root = path.join(__dirname, '..');
const LOGIC = ['js/config.js', 'js/art/palette.js', 'js/revolver.js', 'js/weapons.js', 'js/world.js', 'js/data/biomas.js', 'js/rooms.js', ...fs.readdirSync(path.join(root, 'js/data')).filter(f => f.startsWith('salas-')).map(f => 'js/data/' + f)];
module.exports = (extra = []) => {
  const quiet = new Proxy({}, { get: (t, k) => k in t ? t[k] : () => {}, set: (t, k, v) => (t[k] = v, true) });
  const src = [...LOGIC, ...extra].map(f => fs.readFileSync(path.join(root, f), 'utf8').replace(/if \(typeof module !== 'undefined'\).*/g, '')).join('\n;\n');
  // Dentro de una función, no de vm: el acceso a variables es mucho más rápido
  return new Function('Sfx', 'VFX', 'UI', 'Scenery', 'Game', src + '\n;return s => eval(s);')(quiet, quiet, quiet, quiet, { camp: false });
};
