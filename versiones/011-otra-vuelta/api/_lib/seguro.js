// Contraseñas, palabras, sesiones y freno a quien prueba suerte. Aquí no se guarda nada que se pueda leer: ni la contraseña, ni las palabras, ni la sesión.
const { scrypt, randomBytes, timingSafeEqual, createHash, randomInt } = require('crypto'), { sql } = require('./base'), PALABRAS = require('./palabras');
const DIAS = 60, COSTE = { N: 16384, r: 8, p: 1 };
const moler = (t, sal) => new Promise((si, no) => scrypt(t, sal, 32, COSTE, (e, k) => e ? no(e) : si(k)));
const cifrar = async t => { const sal = randomBytes(16); return sal.toString('hex') + ':' + (await moler(t, sal)).toString('hex'); };
const comprobar = async (t, guardado) => { const [s, h] = guardado.split(':'), k = await moler(t, Buffer.from(s, 'hex')); return timingSafeEqual(k, Buffer.from(h, 'hex')); };
const NADIE = '00'.repeat(16) + ':' + '00'.repeat(32); // se compara igual aunque el nombre no exista, para no delatarlo por lo que tarda
const huella = t => createHash('sha256').update(t).digest('hex');
const llano = t => String(t).normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
const nombre = t => { const n = typeof t === 'string' ? t.normalize('NFC').trim() : ''; return /^[\p{L}\p{N}][\p{L}\p{N} ._-]{1,18}[\p{L}\p{N}]$/u.test(n) && !/ {2}/.test(n) ? n : null; };
const llave = n => n.normalize('NFKC').toLowerCase();
const seis = () => Array.from({ length: 6 }, () => PALABRAS[randomInt(PALABRAS.length)]);
const juntar = t => (Array.isArray(t) ? t.join(' ') : String(t || '')).split(/[^\p{L}]+/u).filter(Boolean).map(llano).join(' ');

// --- Sesión: un número al azar en una cookie que la página no puede leer ---
const galleta = req => (/(?:^|;\s*)dw_sesion=([A-Za-z0-9_-]{43})(?:;|$)/.exec(req.headers.cookie || '') || [])[1];
const poner = (req, res, v, dias) => { const local = /^(localhost|127\.0\.0\.1)(:|$)/.test(req.headers.host || ''); res.setHeader('Set-Cookie', `dw_sesion=${v}; Path=/api; HttpOnly; SameSite=Strict; Max-Age=${dias * 86400}${local ? '' : '; Secure'}`); };
async function abrirSesion(req, res, id) { const t = randomBytes(32).toString('base64url'); await sql("INSERT INTO sesiones (huella, jugador, caduca) VALUES ($1, $2, now() + $3 * interval '1 day')", [huella(t), id, DIAS]); await sql('DELETE FROM sesiones WHERE caduca < now()'); poner(req, res, t, DIAS); }
async function quien(req) { const t = galleta(req); if (!t) return null; const [j] = await sql('SELECT j.id, j.nombre FROM sesiones s JOIN jugadores j ON j.id = s.jugador WHERE s.huella = $1 AND s.caduca > now()', [huella(t)]); return j || null; }
async function cerrarSesion(req, res) { const t = galleta(req); if (t) await sql('DELETE FROM sesiones WHERE huella = $1', [huella(t)]); poner(req, res, '', 0); }

// --- Freno: tantos intentos por cuarto de hora. Devuelve false cuando ya son demasiados ---
const sitio = req => 'ip:' + huella(String(req.headers['x-forwarded-for'] || req.socket?.remoteAddress || '').split(',')[0].trim()).slice(0, 24);
async function intento(k, max, minutos = 15) {
  const [r] = await sql(`INSERT INTO intentos (llave, n, desde) VALUES ($1, 1, now()) ON CONFLICT (llave) DO UPDATE SET n = CASE WHEN intentos.desde < now() - $2 * interval '1 minute' THEN 1 ELSE intentos.n + 1 END, desde = CASE WHEN intentos.desde < now() - $2 * interval '1 minute' THEN now() ELSE intentos.desde END RETURNING n`, [k, minutos]);
  if (r.n === 1 && randomInt(20) === 0) await sql("DELETE FROM intentos WHERE desde < now() - interval '1 day'"); return r.n <= max;
}
const perdonar = k => sql('DELETE FROM intentos WHERE llave = $1', [k]);

// --- Petición y respuesta ---
const decir = (res, n, o) => { res.statusCode = n; res.setHeader('Content-Type', 'application/json; charset=utf-8'); res.setHeader('Cache-Control', 'no-store'); res.setHeader('X-Content-Type-Options', 'nosniff'); res.end(JSON.stringify(o)); };
async function cuerpo(req, max) {
  if (!/^application\/json/.test(req.headers['content-type'] || '')) return null; let o;
  try { o = req.body; } catch { return null; } // Vercel ya lo trae leído, y protesta aquí si no era JSON
  if (o === undefined) { const L = []; let n = 0; for await (const t of req) { if ((n += t.length) > max) return null; L.push(t); } try { o = JSON.parse(Buffer.concat(L).toString('utf8')); } catch { return null; } }
  return o && typeof o === 'object' && !Array.isArray(o) ? o : null;
}
// Solo se atiende a la propia página del juego
const propia = req => { if (req.headers['x-deadwood'] !== '1') return false; const o = req.headers.origin; if (!o) return true; try { return new URL(o).host === (req.headers['x-forwarded-host'] || req.headers.host); } catch { return false; } };
module.exports = { cifrar, comprobar, NADIE, nombre, llave, seis, juntar, abrirSesion, cerrarSesion, quien, intento, perdonar, sitio, decir, cuerpo, propia, huella, galleta };
