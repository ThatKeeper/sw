// Copia los recursos del juego web al proyecto de Godot y convierte el índice a JSON. Uso: node assets.js
const fs = require('fs'), path = require('path'), R = path.join(__dirname, '../..'), P = path.join(__dirname, '../Godot_Project');
const quita = new Set(['dibujos.js', 'indice.js', 'paquete.js', 'fuentes.css']);
const copia = (a, b) => { for (const f of fs.readdirSync(a, { withFileTypes: true })) { if (quita.has(f.name)) continue; const x = path.join(a, f.name), y = path.join(b, f.name); if (f.isDirectory()) { fs.mkdirSync(y, { recursive: true }); copia(x, y); } else fs.copyFileSync(x, y); } };
fs.mkdirSync(path.join(P, 'assets'), { recursive: true }); copia(path.join(R, 'assets'), path.join(P, 'assets'));
const g = {}; new Function('globalThis', 'window', fs.readFileSync(path.join(R, 'assets/indice.js'), 'utf8') + ';globalThis.INDICE_ASSETS=typeof INDICE_ASSETS!=="undefined"?INDICE_ASSETS:globalThis.INDICE_ASSETS')(g, g);
fs.writeFileSync(path.join(P, 'assets/indice.json'), JSON.stringify(g.INDICE_ASSETS));
console.log(Object.fromEntries(Object.entries(g.INDICE_ASSETS).map(([k, v]) => [k, Object.keys(v).length])));
