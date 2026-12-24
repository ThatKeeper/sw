// Guarda una copia completa y jugable del proyecto, como un commit:
//   node herramientas/guardar-version.js "nombre-corto" "Mensaje" ["detalle 1" "detalle 2" ...]
// Crea versiones/NNN-nombre-corto/ con los archivos y un CAMBIOS.md, y actualiza versiones/HISTORIAL.md.
// Nunca modifica ni borra versiones anteriores.
const fs = require('fs'), path = require('path'), crypto = require('crypto');
const root = path.join(__dirname, '..'), dir = path.join(root, 'versiones');
const INCLUDE = ['index.html', 'manifest.webmanifest', 'sw.js', 'css', 'js', 'assets', 'api', 'package.json', 'package-lock.json', 'tests', 'herramientas'];
const [name, msg, ...notes] = process.argv.slice(2);
if (!name || !msg) { console.error('Uso: node herramientas/guardar-version.js "nombre-corto" "Mensaje" ["detalle" ...]'); process.exit(1); }
const walk = (base, rel = '') => { const p = path.join(base, rel); if (!fs.existsSync(p)) return []; return fs.statSync(p).isDirectory() ? fs.readdirSync(p).sort().flatMap(f => walk(base, path.posix.join(rel, f))) : [rel]; };
const list = base => Object.fromEntries(INCLUDE.flatMap(i => walk(base, i)).map(f => [f, crypto.createHash('sha1').update(fs.readFileSync(path.join(base, f))).digest('hex')]));
fs.mkdirSync(dir, { recursive: true });
const old = fs.readdirSync(dir).filter(d => /^\d{3}-/.test(d)).sort(), prev = old.at(-1);
const now = list(root), was = prev ? list(path.join(dir, prev)) : {};
const added = Object.keys(now).filter(f => !was[f]), changed = Object.keys(now).filter(f => was[f] && was[f] !== now[f]), removed = Object.keys(was).filter(f => !now[f]);
if (prev && !added.length && !changed.length && !removed.length) { console.log('Sin cambios desde ' + prev); process.exit(0); }
const id = String(prev ? +prev.slice(0, 3) + 1 : 1).padStart(3, '0'), slug = name.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
const dest = path.join(dir, `${id}-${slug}`), d = new Date(), date = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')} ${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
for (const f of Object.keys(now)) { const t = path.join(dest, f); fs.mkdirSync(path.dirname(t), { recursive: true }); fs.copyFileSync(path.join(root, f), t); }
const sec = (t, a) => a.length ? `\n## ${t}\n\n${a.map(f => '- `' + f + '`').join('\n')}\n` : '';
fs.writeFileSync(path.join(dest, 'CAMBIOS.md'), `# Versión ${id}: ${msg}\n\n- Fecha: ${date}\n- Anterior: ${prev || 'ninguna'}\n${notes.length ? '\n' + notes.map(n => '- ' + n).join('\n') + '\n' : ''}${sec('Archivos nuevos', added)}${sec('Archivos modificados', changed)}${sec('Archivos eliminados', removed)}`);
const hist = path.join(dir, 'HISTORIAL.md');
if (!fs.existsSync(hist)) fs.writeFileSync(hist, '# Historial de versiones\n\nCada carpeta es una copia completa: abre su `index.html` para jugarla. Para volver a una, copia su contenido a la carpeta del proyecto.\n\n| Versión | Fecha | Cambio |\n|---|---|---|\n');
fs.appendFileSync(hist, `| [${id}-${slug}](${id}-${slug}/CAMBIOS.md) | ${date} | ${msg} |\n`);
console.log(`Guardada ${id}-${slug}: ${added.length} nuevos, ${changed.length} modificados, ${removed.length} eliminados`);
