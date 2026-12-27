// Junta las traducciones y escribe la tabla que importa Godot.
// Uso: node Migration_Tools/textos_csv.js  →  Godot_Project/localization/textos.csv
// La clave es el texto en español tal como está en el juego; «{}» es un hueco (un número, una tecla, un nombre).
const fs = require('fs'), path = require('path');
const D = path.join(__dirname, 'idiomas'), F = path.resolve(__dirname, '../Godot_Project/localization');
const lee = f => fs.readFileSync(path.join(D, f), 'utf8').split('\n').filter(Boolean).map(l => l.split('\t'));
const M = new Map(); let mal = 0;
const huecos = s => (s.match(/\{\d*\}/g) || []).length;
for (const f of ['en.tsv', 'propios.tsv']) for (const [es, en, ...x] of lee(f)) {
  if (!en || x.length) { console.log('LÍNEA MAL', f, es); mal++; continue; }
  if (huecos(es) !== huecos(en)) { console.log('HUECOS', es, '|', en); mal++; }
  if (!M.has(es)) M.set(es, en);
}
const { T } = require('./textos.js');
const codigo = s => /^[^\s]*$/.test(s) && !/[áéíóúñ]/.test(s) && !/^[A-Z][a-z]+$/.test(s) || /[&|]|^[!#@%~]|\[|"|\(|idle/.test(s);
const falta = [...T.keys()].filter(k => !M.has(k)), de = falta.filter(k => !codigo(k));
const q = s => '"' + s.replace(/"/g, '""') + '"';
fs.mkdirSync(F, { recursive: true });
fs.writeFileSync(path.join(F, 'textos.csv'), 'keys,en\n' + [...M].map(p => p.map(q).join(',')).join('\n') + '\n');
console.log('textos', M.size, 'sin traducir', de.length, 'mal', mal);
if (de.length) console.log(de.join('\n'));
process.exit(mal ? 1 : 0);
