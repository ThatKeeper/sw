// /api/partidas. GET trae las de la cuenta; POST guarda o borra una. Ranuras 1 a 3; la 0 es lo que no pertenece a ninguna partida (logros y marcas).
const base = require('./_lib/base'), S = require('./_lib/seguro'), MAX = 400 * 1024;
const ranura = n => Number.isInteger(n) && n >= 0 && n <= 3, hora = n => Number.isSafeInteger(n) && n > 0 && n < Date.now() + 864e5;
module.exports = async (req, res) => {
  if (!base.hay()) return S.decir(res, 503, { error: 'Este sitio no tiene registro.' });
  try {
    const j = await S.quien(req); if (!j) return S.decir(res, 401, { error: 'La sesión ha caducado. Entra otra vez.' });
    if (req.method === 'GET') { const L = await base.sql('SELECT ranura, cuando, datos FROM partidas WHERE jugador = $1 ORDER BY ranura', [j.id]); return S.decir(res, 200, { nombre: j.nombre, partidas: L.map(p => ({ ranura: p.ranura, cuando: +p.cuando, datos: p.datos })) }); }
    if (req.method !== 'POST') { res.setHeader('Allow', 'GET, POST'); return S.decir(res, 405, { error: 'Así no.' }); } if (!S.propia(req)) return S.decir(res, 403, { error: 'Esto no viene del juego.' });
    if (+req.headers['content-length'] > MAX) return S.decir(res, 413, { error: 'Esa partida pesa demasiado.' }); const d = await S.cuerpo(req, MAX); if (!d || !ranura(d.ranura)) return S.decir(res, 400, { error: 'No se entiende lo que pides.' });
    if (!await S.intento('guardar:' + j.id, 600)) return S.decir(res, 429, { error: 'Demasiadas veces seguidas.' });
    if (d.accion === 'borrar') { await base.sql('DELETE FROM partidas WHERE jugador = $1 AND ranura = $2', [j.id, d.ranura]); return S.decir(res, 200, { ok: true }); }
    if (d.accion !== 'guardar' || !hora(d.cuando) || !d.datos || typeof d.datos !== 'object' || Array.isArray(d.datos)) return S.decir(res, 400, { error: 'No se entiende lo que pides.' });
    const texto = JSON.stringify(d.datos); if (texto.length > MAX) return S.decir(res, 413, { error: 'Esa partida pesa demasiado.' });
    // Una copia vieja nunca pisa a una más nueva de la misma partida: se devuelve la que manda y decide el juego
    const [r] = await base.sql(`INSERT INTO partidas (jugador, ranura, cuando, datos) VALUES ($1, $2, $3, $4) ON CONFLICT (jugador, ranura) DO UPDATE SET cuando = excluded.cuando, datos = excluded.datos, guardada = now() WHERE partidas.cuando <= excluded.cuando OR $5 RETURNING cuando`, [j.id, d.ranura, d.cuando, texto, d.forzar === true]);
    if (r) return S.decir(res, 200, { ok: true, cuando: +r.cuando }); const [v] = await base.sql('SELECT cuando, datos FROM partidas WHERE jugador = $1 AND ranura = $2', [j.id, d.ranura]); S.decir(res, 409, { error: 'En la nube hay una más nueva.', partida: v && { ranura: d.ranura, cuando: +v.cuando, datos: v.datos } });
  } catch (e) { console.error('partidas', e.message); if (!res.headersSent) S.decir(res, 500, { error: 'El registro no contesta. Inténtalo dentro de un momento.' }); }
};
