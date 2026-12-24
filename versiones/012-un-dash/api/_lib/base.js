// La base de datos. Vercel pone DATABASE_URL al conectar Neon con el proyecto; sin ella la API contesta 503 y el juego sigue sin cuentas.
const { Pool } = require('pg');
let pool = null, listo = null;
const url = () => process.env.DATABASE_URL || process.env.POSTGRES_URL || '';
const TABLAS = `
CREATE TABLE IF NOT EXISTS jugadores (id bigserial PRIMARY KEY, nombre text NOT NULL, llave text NOT NULL UNIQUE, clave text NOT NULL, palabras text NOT NULL, creado timestamptz NOT NULL DEFAULT now(), visto timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS sesiones (huella text PRIMARY KEY, jugador bigint NOT NULL REFERENCES jugadores(id) ON DELETE CASCADE, caduca timestamptz NOT NULL);
CREATE INDEX IF NOT EXISTS sesiones_jugador ON sesiones (jugador);
CREATE TABLE IF NOT EXISTS partidas (jugador bigint NOT NULL REFERENCES jugadores(id) ON DELETE CASCADE, ranura smallint NOT NULL CHECK (ranura BETWEEN 0 AND 3), cuando bigint NOT NULL, datos jsonb NOT NULL, guardada timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (jugador, ranura));
CREATE TABLE IF NOT EXISTS intentos (llave text PRIMARY KEY, n integer NOT NULL, desde timestamptz NOT NULL);`;
function abrir() {
  if (pool) return pool; pool = new Pool({ connectionString: url(), max: 5, idleTimeoutMillis: 5000, connectionTimeoutMillis: 8000 });
  pool.on('error', e => console.error('base', e.message)); // una conexión dormida que se corta no tumba la función
  try { require('@vercel/functions').attachDatabasePool(pool); } catch {} return pool;
}
// Todo dentro de una transacción; si algo falla no queda a medias
async function junto(fn) { const c = await abrir().connect(); try { await c.query('BEGIN'); const r = await fn((t, v) => c.query(t, v).then(q => q.rows)); await c.query('COMMIT'); return r; } catch (e) { await c.query('ROLLBACK').catch(() => {}); throw e; } finally { c.release(); } }
// Las tablas se crean solas la primera vez. El cerrojo evita que dos funciones recién despiertas lo hagan a la vez
const preparar = () => listo || (listo = junto(async q => { await q('SELECT pg_advisory_xact_lock(718710624)'); await q(TABLAS); }).catch(e => { listo = null; throw e; }));
async function sql(texto, valores) { await preparar(); return (await abrir().query(texto, valores)).rows; }
module.exports = { sql, junto: async fn => { await preparar(); return junto(fn); }, hay: () => !!url(), cerrar: () => pool && pool.end() };
