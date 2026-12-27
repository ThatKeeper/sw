// node tests/globales.test.js — los módulos comparten ámbito global: ningún nombre puede repetirse
const fs = require('fs'), path = require('path'), root = path.join(__dirname, '..');
const files = [...fs.readFileSync(path.join(root, 'index.html'), 'utf8').matchAll(/<script src="([^"]+)"/g)].map(m => m[1]), seen = {}; let bad = 0;
for (const f of files) for (const line of fs.readFileSync(path.join(root, f), 'utf8').split('\n')) {
  const names = [...(line.match(/^(?:async )?(?:function|class) (\w+)/) || []).slice(1)], d = line.match(/^(?:const|let|var) (.*)/);
  if (d) { let depth = 0, cur = ''; const parts = []; for (const ch of d[1].split('//')[0]) { if ('([{'.includes(ch)) depth++; if (')]}'.includes(ch)) depth--; if ((ch === ',' || ch === ';') && !depth) { parts.push(cur); cur = ''; if (ch === ';') break; } else cur += ch; } parts.push(cur); for (const p of parts) { const a = p.match(/^\s*\[([\w, ]+)\]\s*=/), b = p.match(/^\s*(\w+)\s*=/); if (a) names.push(...a[1].split(',').map(s => s.trim())); else if (b) names.push(b[1]); } }
  for (const n of names) { if (seen[n]) { console.log(`FALLA ${n}: ${seen[n]} y ${f}`); bad++; } seen[n] = f; }
}
console.log(bad ? bad + ' repetidos' : `ok   ${Object.keys(seen).length} nombres globales únicos en ${files.length} archivos`); process.exit(bad ? 1 : 0);
