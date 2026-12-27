// Los assets grabados están al día con el código que los genera y el índice no apunta a nada que falte.
//   node tests/assets.test.js     (si falla la huella: node herramientas/exportar-assets.js)
const fs = require('fs'), path = require('path'), A = path.join(__dirname, '../assets'), pack = require('../herramientas/empaquetar-assets.js'); let bad = 0; const ok = (c, m) => { console.log((c ? 'ok   ' : 'FALLA') + ' ' + m); if (!c) bad = 1; };
require(path.join(A, 'indice.js')); const I = globalThis.INDICE_ASSETS, miss = [...Object.values(I.hojas), ...Object.values(I.fondos), ...Object.values(I.musica).map(m => m.src)].filter(f => !fs.existsSync(path.join(A, f)));
ok(!miss.length, `${Object.keys(I.hojas).length} hojas, ${Object.keys(I.fondos).length} fondos y ${Object.keys(I.musica).length} bucles de música existen ${miss.join(' ')}`);
ok(Object.values(I.cuadros).every(q => I.hojas[q[0]]), `${Object.keys(I.cuadros).length} cuadros tienen hoja`);
ok(fs.readFileSync(path.join(A, 'sonidos/paquete.js'), 'utf8') === pack.pack(), 'el paquete de sonidos coincide con los archivos sueltos');
ok(fs.readFileSync(path.join(A, 'dibujos.js'), 'utf8') === pack.dibujos(), 'el paquete de dibujos coincide con los archivos sueltos');
ok(fs.readFileSync(path.join(A, 'firma.txt'), 'utf8').trim() === pack.firma(), 'la huella del código coincide con la de la última exportación');
process.exitCode = bad;
