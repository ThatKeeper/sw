// /api/cuenta. GET dice quién eres; POST { accion } crea, entra, sale, recupera, cambia las palabras o borra la cuenta.
const base = require('./_lib/base'), S = require('./_lib/seguro');
const FRENO = 'Demasiados intentos. El sepulturero ha cerrado la ventanilla un rato: prueba en un cuarto de hora.';
const clave = t => typeof t === 'string' && t.length >= 8 && t.length <= 200;
const ACCIONES = {
  async crear(req, res, d) {
    const n = S.nombre(d.nombre); if (!n) return S.decir(res, 400, { error: 'El nombre lleva de 3 a 20 letras o números.', campo: 'nombre' }); if (!clave(d.clave)) return S.decir(res, 400, { error: 'La contraseña necesita al menos 8 letras.', campo: 'clave' }); if (S.llave(d.clave) === S.llave(n)) return S.decir(res, 400, { error: 'La contraseña no puede ser tu nombre.', campo: 'clave' });
    if (!await S.intento('crear:' + S.sitio(req), 10, 60)) return S.decir(res, 429, { error: FRENO });
    const seis = S.seis(), [c, p] = await Promise.all([S.cifrar(d.clave), S.cifrar(S.juntar(seis))]), [j] = await base.sql('INSERT INTO jugadores (nombre, llave, clave, palabras) VALUES ($1, $2, $3, $4) ON CONFLICT (llave) DO NOTHING RETURNING id, nombre', [n, S.llave(n), c, p]);
    if (!j) return S.decir(res, 409, { error: 'Ese nombre ya tiene tumba. Elige otro.', campo: 'nombre' }); await S.abrirSesion(req, res, j.id); S.decir(res, 201, { nombre: j.nombre, palabras: seis });
  },
  async entrar(req, res, d) {
    const n = S.nombre(d.nombre), k = 'entrar:' + S.huella(n ? S.llave(n) : '').slice(0, 24), aqui = 'entrar:' + S.sitio(req); if (!await S.intento(aqui, 40) || !await S.intento(k, 15)) return S.decir(res, 429, { error: FRENO });
    const [j] = n ? await base.sql('SELECT id, nombre, clave FROM jugadores WHERE llave = $1', [S.llave(n)]) : [], bien = await S.comprobar(String(d.clave || '').slice(0, 200), j ? j.clave : S.NADIE); if (!j || !bien) return S.decir(res, 401, { error: 'Ese nombre y esa contraseña no casan.', campo: 'clave' });
    await S.perdonar(k); await base.sql('UPDATE jugadores SET visto = now() WHERE id = $1', [j.id]); await S.abrirSesion(req, res, j.id); S.decir(res, 200, { nombre: j.nombre });
  },
  // Las seis palabras sirven una vez: al usarlas se dan otras y se cierran todas las sesiones que hubiera
  async recuperar(req, res, d) {
    const n = S.nombre(d.nombre), k = 'recuperar:' + S.huella(n ? S.llave(n) : '').slice(0, 24); if (!clave(d.clave)) return S.decir(res, 400, { error: 'La contraseña nueva necesita al menos 8 letras.', campo: 'clave' }); if (!await S.intento('recuperar:' + S.sitio(req), 20) || !await S.intento(k, 8)) return S.decir(res, 429, { error: FRENO });
    const [j] = n ? await base.sql('SELECT id, nombre, palabras FROM jugadores WHERE llave = $1', [S.llave(n)]) : [], bien = await S.comprobar(S.juntar(d.palabras).slice(0, 300), j ? j.palabras : S.NADIE); if (!j || !bien) return S.decir(res, 401, { error: 'Esas seis palabras no son las de ese nombre.', campo: 'palabras' });
    const seis = S.seis(), [c, p] = await Promise.all([S.cifrar(d.clave), S.cifrar(S.juntar(seis))]); const hecho = await base.junto(async q => { const r = await q('UPDATE jugadores SET clave = $2, palabras = $3, visto = now() WHERE id = $1 AND palabras = $4 RETURNING id', [j.id, c, p, j.palabras]); if (r.length) await q('DELETE FROM sesiones WHERE jugador = $1', [j.id]); return r.length; });
    if (!hecho) return S.decir(res, 409, { error: 'Alguien acaba de usar esas palabras.' }); await S.perdonar(k); await S.perdonar('entrar:' + S.huella(S.llave(n)).slice(0, 24)); await S.abrirSesion(req, res, j.id); S.decir(res, 200, { nombre: j.nombre, palabras: seis });
  },
  async salir(req, res) { await S.cerrarSesion(req, res); S.decir(res, 200, { ok: true }); },
  // Con la sesión abierta y la contraseña delante: palabras nuevas o adiós a la cuenta
  async palabras(req, res, d) { const j = await dueño(req, res, d); if (!j) return; const seis = S.seis(); await base.sql('UPDATE jugadores SET palabras = $2 WHERE id = $1', [j.id, await S.cifrar(S.juntar(seis))]); S.decir(res, 200, { nombre: j.nombre, palabras: seis }); },
  async borrar(req, res, d) { const j = await dueño(req, res, d); if (!j) return; await base.sql('DELETE FROM jugadores WHERE id = $1', [j.id]); await S.cerrarSesion(req, res); S.decir(res, 200, { ok: true }); },
};
async function dueño(req, res, d) {
  const j = await S.quien(req); if (!j) { S.decir(res, 401, { error: 'La sesión ha caducado. Entra otra vez.' }); return null; } if (!await S.intento('dueno:' + j.id, 10)) { S.decir(res, 429, { error: FRENO }); return null; }
  const [f] = await base.sql('SELECT clave FROM jugadores WHERE id = $1', [j.id]); if (!f || !await S.comprobar(String(d.clave || '').slice(0, 200), f.clave)) { S.decir(res, 403, { error: 'Ésa no es tu contraseña.', campo: 'clave' }); return null; } return j;
}
module.exports = async (req, res) => {
  if (!base.hay()) return S.decir(res, 503, { error: 'Este sitio no tiene registro.' });
  try {
    if (req.method === 'GET') { const j = await S.quien(req); return S.decir(res, 200, { nombre: j ? j.nombre : null }); }
    if (req.method !== 'POST') { res.setHeader('Allow', 'GET, POST'); return S.decir(res, 405, { error: 'Así no.' }); } if (!S.propia(req)) return S.decir(res, 403, { error: 'Esto no viene del juego.' });
    const d = await S.cuerpo(req, 4096), f = d && Object.hasOwn(ACCIONES, d.accion) && ACCIONES[d.accion]; if (!f) return S.decir(res, 400, { error: 'No se entiende lo que pides.' }); await f(req, res, d);
  } catch (e) { console.error('cuenta', e.message); if (!res.headersSent) S.decir(res, 500, { error: 'El registro no contesta. Inténtalo dentro de un momento.' }); }
};
