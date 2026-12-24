// Un Postgres de usar y tirar para las pruebas de /api. Devuelve { url, cerrar } o null si este equipo no lo tiene instalado.
const { execFileSync } = require('child_process'), fs = require('fs'), os = require('os'), path = require('path');
exports.abrir = () => {
  const v = fs.existsSync('/usr/lib/postgresql') ? fs.readdirSync('/usr/lib/postgresql').sort((a, b) => b - a)[0] : null, bin = v ? `/usr/lib/postgresql/${v}/bin` : null; if (!bin || !fs.existsSync(bin + '/initdb')) return null;
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'dw-pg-')), port = 20000 + process.pid % 20000, root = process.getuid() === 0, env = { ...process.env, LC_ALL: 'C' };
  const run = (c, ...a) => root ? execFileSync('runuser', ['-u', 'postgres', '--', bin + '/' + c, ...a], { cwd: dir, env, stdio: 'ignore' }) : execFileSync(bin + '/' + c, a, { cwd: dir, env, stdio: 'ignore' });
  if (root) execFileSync('chown', ['postgres', dir]); run('initdb', '-D', dir + '/d', '-U', 'postgres', '-A', 'trust', '-E', 'UTF8'); run('pg_ctl', '-D', dir + '/d', '-w', '-o', `-p ${port} -k ${dir} -c listen_addresses=127.0.0.1 -c fsync=off`, '-l', dir + '/log', 'start');
  return { url: `postgres://postgres@127.0.0.1:${port}/postgres`, cerrar() { try { run('pg_ctl', '-D', dir + '/d', '-m', 'immediate', 'stop'); } finally { fs.rmSync(dir, { recursive: true, force: true }); } } };
};
