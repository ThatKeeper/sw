// Escribe sw.js con la lista de lo que el móvil guarda para jugar sin conexión. Hay que pasarlo después de tocar index.html, css, js o assets:
//   node herramientas/generar-offline.js          (tests/offline.test.js avisa si se queda viejo)
const fs = require('fs'), path = require('path'), crypto = require('crypto'), root = path.join(__dirname, '..');
const walk = d => fs.readdirSync(path.join(root, d), { withFileTypes: true }).sort((a, b) => a.name < b.name ? -1 : 1).flatMap(e => e.isDirectory() ? walk(d + '/' + e.name) : [d + '/' + e.name]);
const hash = L => { const h = crypto.createHash('sha1'); for (const f of L) h.update(f).update(fs.readFileSync(path.join(root, f))); return h.digest('hex').slice(0, 10); };
exports.make = () => {
  const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8'), js = [...html.matchAll(/<script src="([^"]+)"/g)].map(m => m[1]), css = [...html.matchAll(/<link rel="stylesheet" href="([^"]+)"/g)].map(m => m[1]);
  const core = [...new Set(['index.html', 'manifest.webmanifest', ...css, ...js, 'assets/indice.js', 'assets/sonidos/paquete.js', ...walk('assets/fuentes').filter(f => /\.(woff2|css)$/.test(f)), ...walk('assets/icono').filter(f => /\.(png|ico)$/.test(f)), ...walk('assets/sprites').filter(f => f.endsWith('.png')), ...walk('assets/fondos').filter(f => f.endsWith('.png'))])], music = walk('assets/musica').filter(f => f.endsWith('.mp3'));
  return fs.readFileSync(path.join(__dirname, 'sw.plantilla.js'), 'utf8').replace('/*CORE*/', JSON.stringify(core)).replace('/*MUSIC*/', JSON.stringify(music)).replace('/*V*/', hash(core)).replace('/*VM*/', hash(music));
};
if (require.main === module) { const s = exports.make(); fs.writeFileSync(path.join(root, 'sw.js'), s); console.log(`sw.js: ${Math.round(s.length / 1024)} KB`); }
