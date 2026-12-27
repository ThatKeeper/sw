// FUNCIONES A MANO. encima/<Clase>.gd contiene funciones que sustituyen a la traducción automática:
// lo que en Godot tiene una forma mejor o mucho más rápida. Lo que no exista en la clase se añade al final.
const fs = require('fs'), path = require('path');
const DE = path.join(__dirname, 'encima');

function partir(s) {
  const B = []; let c = { n: null, L: [] };
  for (const l of s.split('\n')) {
    const m = /^(?:static )?func ([\w$]+)\(/.exec(l);
    if (m) { const com = []; while (c.L.length && /^#/.test(c.L[c.L.length - 1])) com.unshift(c.L.pop()); B.push(c); c = { n: m[1], com, L: [l], dentro: true }; }
    else if (c.dentro && l && !/^\s/.test(l)) { B.push(c); c = { n: null, L: [l] }; }
    else c.L.push(l);
  }
  B.push(c); return B;
}
const une = b => [...(b.com || []), ...b.L].join('\n');

module.exports = out => {
  const clases = new Map([...out].map(([p, s]) => [/^class_name (\w+)/.exec(s)[1], p]));
  for (const f of fs.existsSync(DE) ? fs.readdirSync(DE).sort() : []) {
    const p = clases.get(f.replace('.gd', '')); if (!p) { console.log('ENCIMA SIN CLASE', f); continue; }
    const B = partir(out.get(p)), datos = [], nuevas = [];
    for (const b of partir(fs.readFileSync(path.join(DE, f), 'utf8').trimEnd())) {
      if (!b.n) { if (b.L.join('').trim()) datos.push(une(b).trim()); continue; }
      const L = [...b.L.join('\n').trimEnd().split('\n'), '']; const i = B.findIndex(x => x.n === b.n);
      if (i < 0) nuevas.push({ ...b, L }); else B[i] = { ...b, com: b.com.length ? b.com : B[i].com, L };
    }
    let s = B.map(une).join('\n').trimEnd() + '\n';
    if (datos.length) { const k = s.search(/^(?:static )?func |^# --- /m); s = s.slice(0, k) + datos.join('\n') + '\n\n\n' + s.slice(k); }
    for (const b of nuevas) s = s.replace(new RegExp(`^(static )?var ${b.n}( = .*)?\\n`, 'm'), ''); // la traducción la había declarado como dato
    out.set(p, s + nuevas.map(b => '\n' + une(b).trimEnd() + '\n').join(''));
  }
  for (const [p, s] of out) out.set(p, s.replace(/JS\.g\(Sonido\.ctx, "state"\) != "running"/g, 'not Sonido.ctx').replace(/((?:JS\.\w+\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\))|\b[a-z]\w*) is String\b/g, 'JS.es_txt($1)').replace(/static func \$\(/g, () => 'static func pieza(').replace(/(?<!\w)(\w+\.)?\$\(/g, () => 'Dom.id(').replace(/\$of\b/g, 'de_la').replace(/: return ([\w.]+\.(?:append|push_front)\()/g, ': $1').replace(/^(\t+)return ((?:[\w.]|\.get\([^()]*\))+\.(?:append|push_front|append_array)\(.*\))$/gm, '$1$2\n$1return null'));
};
