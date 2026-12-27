// Saca del código todos los textos que se leen en pantalla, para traducirlos.
// Uso: node Migration_Tools/textos.js  →  escribe Migration_Tools/idiomas/es.tsv (clave numerada y fichero de origen)
// Un hueco variable («Quedan ${n} balas») se escribe {}; las marcas <b> parten el texto porque en pantalla son trozos distintos.
const fs = require('fs'), path = require('path');
const acorn = require('./js2gd/node_modules/acorn');
const R = path.resolve(__dirname, '../../js'), OUT = path.join(__dirname, 'idiomas');
const H = '\u0001';
const lee = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(e => e.isDirectory() ? lee(d + '/' + e.name) : e.name.endsWith('.js') ? [d + '/' + e.name] : []);
const T = new Map();
// Una frase de verdad: empieza por mayúscula o signo y lleva espacio y letras minúsculas
const FRASE = /^[A-ZÁÉÍÓÚÑ¿¡«…(][a-záéíóúñA-ZÁÉÍÓÚÑ¿¡«»,.:;…'’)!? 0-9%{}\n\u0001“”—·+-]*$/;
const esFrase = s => (FRASE.test(s) || /[áéíóúñ¿¡«]/.test(s) && !/[{}=<>]/.test(s)) && /[a-záéíóúñ]{2,}[,.:;!?»]* [a-záéíóúñA-Z¿¡«0-9]/.test(s) && !/\brgba?\(|\dpx\b|gradient|"IM Fell|^G |^M[\d.]| \d+ \d+ \d+/.test(s);
const esCodigo = s => !esFrase(s) && (!/[a-záéíóúñü]/i.test(s) || /^[\w.:#/=~%|+*-]+$/.test(s) && !/^[A-ZÁÉÍÓÚ¿¡«][a-záéíóúñ]+[.!?…:]?$/.test(s) || /^[#.\[\w-]+[>~ ][#.\[\w*-]/.test(s) && /[#.\[=]/.test(s.slice(0, 40)) && !/[áéíóúñ¿¡«,]/.test(s) || /[{};]|=>|\brgba?\(|px\b|^data:|^\w+\(|https?:|gradient|"\)|^M[\d.]/.test(s) || /^[a-z0-9_:-]+( [a-z0-9_:%-]+)*$/.test(s) && !/[áéíóúñ]/.test(s) && !SUELTAS.has(s));
const SUELTAS = new Set(['de la noche', 'de la tarde', 'de la madrugada', 'de la mañana']);
function mete(s, f) {
  s = s.replace(/&nbsp;/g, ' ').replace(/&amp;/g, '&').replace(/\{[a-z]\w*\}/gi, H);
  for (let p of s.split(/<[^<>]*>/)) {
    p = p.replace(/^@\w+\|/, '').replace(/^[*>]/, '').replace(/\s+/g, ' ').trim();
    if (!p) continue;
    const solo = p.replaceAll(H, '');
    if (!/[a-záéíóúñ]{2}/i.test(solo)) continue;
    if (esCodigo(p.replaceAll(H, 'X1')) || esCodigo(solo.trim())) continue;
    const k = p.replaceAll(H, '{}');
    if (!T.has(k)) T.set(k, path.relative(R, f));
  }
}
const trozos = x => {
  if (x.type === 'Literal' && typeof x.value === 'string') return { s: x.value, r: [] };
  if (x.type === 'TemplateLiteral') return { s: x.quasis.map(q => q.value.cooked).join(H), r: x.expressions };
  if (x.type === 'BinaryExpression' && x.operator === '+') { const a = trozos(x.left), b = trozos(x.right); if (a || b) return { s: (a ? a.s : H) + (b ? b.s : H), r: [...(a ? a.r : [x.left]), ...(b ? b.r : [x.right])] }; }
  return null;
};
for (const f of lee(R)) {
  const a = acorn.parse(fs.readFileSync(f, 'utf8'), { ecmaVersion: 2024 });
  (function v(x, k) {
    if (!x || typeof x !== 'object') return;
    if (Array.isArray(x)) return x.forEach(y => v(y, k));
    const t = trozos(x);
    if (t) { mete(t.s, f); t.r.forEach(y => v(y)); return; }
    if (x.type === 'Property') { if (x.computed) v(x.key); return v(x.value); }
    for (const c in x) if (c !== 'type') v(x[c], c);
  })(a);
}
fs.mkdirSync(OUT, { recursive: true });
const html = fs.readFileSync(path.resolve(R, '../index.html'), 'utf8').replace(/<script[\s\S]*?<\/script>|<style[\s\S]*?<\/style>|<!--[\s\S]*?-->/g, ' ');
for (const p of html.split(/<[^<>]*>/)) mete(p, R + '/index.html');
module.exports = { T };
if (require.main === module) {
  fs.writeFileSync(path.join(OUT, 'es.tsv'), [...T].map(([k, f], i) => `${i + 1}\t${f}\t${k}`).join('\n') + '\n');
  console.log('textos', T.size, 'palabras', [...T.keys()].join(' ').split(/\s+/).length);
}
