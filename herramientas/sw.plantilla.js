// Generado por herramientas/generar-offline.js. Guarda el juego en el teléfono para que abra sin conexión.
// El juego entero entra al instalarse; la música va llegando después, tema a tema.
const V = 'dw-/*V*/', VM = 'dw-musica-/*VM*/', CORE = /*CORE*/, MUSIC = /*MUSIC*/;
self.addEventListener('install', e => e.waitUntil(caches.open(V).then(async c => { for (let i = 0; i < CORE.length; i += 12) await c.addAll(CORE.slice(i, i + 12).map(f => new Request(f, { cache: 'no-cache' }))); }).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(caches.keys().then(K => Promise.all(K.filter(k => k.startsWith('dw-') && k !== V && k !== VM).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('message', e => { if (e.data === 'musica') e.waitUntil(caches.open(VM).then(async c => { for (const f of MUSIC) if (!await c.match(f)) try { await c.add(f); } catch { return; } })); });
// Los altavoces piden la música a trozos, y Safari no acepta otra cosa que el trozo pedido
const slice = async (r, range) => { const m = /bytes=(\d+)-(\d*)/.exec(range || ''); if (!m) return r; const b = await r.arrayBuffer(), a = +m[1], z = Math.min(m[2] ? +m[2] : Infinity, b.byteLength - 1); return new Response(b.slice(a, z + 1), { status: 206, headers: { 'Content-Type': r.headers.get('Content-Type') || 'audio/mpeg', 'Content-Range': `bytes ${a}-${z}/${b.byteLength}`, 'Content-Length': String(z - a + 1), 'Accept-Ranges': 'bytes' } }); };
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url); if (e.request.method !== 'GET' || u.origin !== location.origin || u.pathname.includes('/api/')) return;
  e.respondWith((async () => { const q = e.request.mode === 'navigate' ? new URL('index.html', self.registration.scope).href : u.origin + u.pathname, hit = await (await caches.open(V)).match(q) || await (await caches.open(VM)).match(q); return hit ? slice(hit, e.request.headers.get('range')) : fetch(e.request); })());
});
