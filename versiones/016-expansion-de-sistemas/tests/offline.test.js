// node tests/offline.test.js — lo que el móvil guarda para jugar sin conexión está al día y el manifiesto apunta a cosas que existen
const fs = require('fs'), path = require('path'), root = path.join(__dirname, '..'); let bad = 0; const ok = (c, m) => { console.log((c ? 'ok   ' : 'FALLA') + ' ' + m); if (!c) bad = 1; };
const sw = fs.readFileSync(path.join(root, 'sw.js'), 'utf8'), M = JSON.parse(fs.readFileSync(path.join(root, 'manifest.webmanifest'), 'utf8'));
ok(sw === require('../herramientas/generar-offline.js').make(), 'sw.js está al día (si no: node herramientas/generar-offline.js)');
const L = [...sw.matchAll(/"((?:js|css|assets)\/[^"]+)"/g)].map(m => m[1]); ok(L.length > 100 && L.every(f => fs.existsSync(path.join(root, f))), `${L.length} archivos de la lista existen`);
ok(M.icons.every(i => fs.existsSync(path.join(root, i.src))) && M.orientation === 'landscape', 'el manifiesto tiene sus iconos'); process.exitCode = bad;
