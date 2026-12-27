// El juego y su /api en este equipo, como en Vercel:   DATABASE_URL=postgres://... node herramientas/servidor.js [puerto]
// Sin DATABASE_URL también sirve: la API contesta 503 y el juego sigue sin cuentas.
const http = require('http'), fs = require('fs'), path = require('path'), root = path.join(__dirname, '..');
const TIPOS = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.json': 'application/json', '.webmanifest': 'application/manifest+json', '.png': 'image/png', '.ico': 'image/x-icon', '.woff2': 'font/woff2', '.mp3': 'audio/mpeg', '.md': 'text/plain; charset=utf-8' };
exports.abrir = puerto => new Promise(si => {
  const s = http.createServer((req, res) => {
    const u = new URL(req.url, 'http://x'), m = /^\/api\/([a-z]+)$/.exec(u.pathname); if (u.pathname.startsWith('/api')) { const f = m && path.join(root, 'api', m[1] + '.js'); if (!f || !fs.existsSync(f)) { res.statusCode = 404; return res.end(); } return require(f)(req, res); }
    let f; try { f = path.normalize(path.join(root, decodeURIComponent(u.pathname))); } catch { res.statusCode = 400; return res.end(); } if (f === root || f.endsWith(path.sep)) f = path.join(f, 'index.html');
    if (!f.startsWith(root + path.sep) || /[\\/](\.git|node_modules)([\\/]|$)/.test(f) || !fs.existsSync(f) || !fs.statSync(f).isFile()) { res.statusCode = 404; return res.end(); }
    res.setHeader('Content-Type', TIPOS[path.extname(f)] || 'application/octet-stream'); fs.createReadStream(f).pipe(res);
  }).listen(puerto, '127.0.0.1', () => si(s));
});
if (require.main === module) exports.abrir(+process.argv[2] || 8060).then(s => console.log(`http://localhost:${s.address().port}${process.env.DATABASE_URL ? '' : '   (sin DATABASE_URL: no habrá cuentas)'}`));
