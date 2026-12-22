// Tras cambiar a mano un sonido de assets/sonidos hay que volver a empaquetarlos: node herramientas/empaquetar-assets.js
// (la música, los sprites y los fondos se leen sueltos: basta con sustituir el archivo). Admite .mp3, .ogg y .wav.
const fs = require('fs'), path = require('path'), crypto = require('crypto'), root = path.join(__dirname, '..'), A = path.join(root, 'assets');
const api = module.exports = {
  // Une el índice por partes para poder exportar solo una
  parte(name, data) { const dir = path.join(A, 'indice'); fs.mkdirSync(dir, { recursive: true }); fs.writeFileSync(path.join(dir, name + '.json'), JSON.stringify(data)); const o = { hojas: {}, cuadros: {}, fondos: {}, musica: {} }; for (const f of fs.readdirSync(dir).sort()) Object.assign(o, JSON.parse(fs.readFileSync(path.join(dir, f)))); fs.writeFileSync(path.join(A, 'indice.js'), '// Generado por herramientas/exportar-assets.js. cuadros: [hoja, x, y, ancho, alto, dx, dy, lienzo, lienzo, origen, origen]\nglobalThis.INDICE_ASSETS = ' + JSON.stringify(o) + ';\n'); },
  pack() { const o = {}; for (const d of ['efectos', 'enemigos', 'voces']) for (const f of fs.readdirSync(path.join(A, 'sonidos', d)).sort()) if (/\.(mp3|ogg|wav)$/.test(f)) o[d + '/' + f.replace(/\.\w+$/, '')] = fs.readFileSync(path.join(A, 'sonidos', d, f)).toString('base64'); return '// Generado por herramientas/empaquetar-assets.js con todo lo que hay en assets/sonidos\nglobalThis.PAQUETE_SONIDOS = ' + JSON.stringify(o) + ';\n'; },
  sonidos() { const s = api.pack(); fs.writeFileSync(path.join(A, 'sonidos/paquete.js'), s); console.log('paquete.js:', (s.length / 1e6).toFixed(2), 'MB'); },
  // Huella del código que dibuja y suena: si cambia, los archivos grabados se han quedado viejos
  firma() { const h = crypto.createHash('md5'); for (const f of ['js/art/palette.js', 'js/art/pixel.js', 'js/art/characters.js', 'js/art/bestiario.js', 'js/art/bestiario-confines.js', 'js/art/jefes.js', 'js/art/jefe-ventura.js', 'js/art/gente.js', 'js/audio.js', 'js/audio-campana.js', 'js/data/voces.js', 'js/voces.js']) h.update(fs.readFileSync(path.join(root, f), 'utf8').replace(/\r/g, '')); return h.digest('hex'); },
};
if (require.main === module) api.sonidos();
