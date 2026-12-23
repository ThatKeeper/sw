// node tests/revolver.test.js
const assert = require('assert'), fs = require('fs'), path = require('path');
global.CFG = new Function(fs.readFileSync(path.join(__dirname, '../js/config.js'), 'utf8') + ';return CFG')();
const { Revolver, EMPTY, LIVE, SPENT, FINE } = require('../js/revolver.js');
const mk = () => { const ev = []; const g = new Revolver((e, d) => ev.push(e)); g.ev = ev; g.wait = s => { for (let i = 0; i < Math.round(s * 120); i++) g.update(1 / 120); }; return g; };
const fire = (g, n) => { for (let i = 0; i < n; i++) { g.trigger(); g.wait(0.25); } };
const open = g => { g.latchPress(); g.latchRelease(); g.wait(0.2); };
const tests = {
  'dispara seis y luego hace clic'() { const g = mk(); fire(g, 7); assert.equal(g.count(SPENT), 6); assert.equal(g.ev.at(-1), 'dry'); },
  'el seguro y la apertura son pasos distintos'() { const g = mk(); g.latchPress(); g.wait(0.5); assert.equal(g.state, 'latched'); g.latchRelease(); g.wait(0.2); assert.equal(g.state, 'open'); },
  'no se carga sobre casquillos; expulsar conserva las balas vivas'() { const g = mk(); fire(g, 4); open(g); g.insert(); assert.equal(g.ev.at(-1), 'blocked'); g.eject(); assert.equal(g.count(LIVE), 2); assert.equal(g.count(EMPTY), 4); },
  'recarga parcial, interrupción y continuación'() {
    const g = mk(); fire(g, 6); open(g); g.eject(); g.wait(0.2); g.insert(); g.wait(0.5); g.insert(); g.trigger(); g.wait(0.2);
    assert.equal(g.state, 'closed'); assert.equal(g.loaded, 2); fire(g, 1); assert.equal(g.loaded, 1); assert.equal(g.ev.at(-1), 'shot');
    open(g); assert.equal(g.count(SPENT), 1); assert.equal(g.count(EMPTY), 4); g.insert(); assert.equal(g.loaded, 2);
  },
  'cargar a ritmo da balas finas; machacar las tira'() {
    const g = mk(); fire(g, 6); open(g); g.eject(); g.wait(0.2); g.insert(); g.wait(0.2); g.insert(); assert.equal(g.count(FINE), 1);
    g.wait(0.08); g.insert(); assert.equal(g.ev.at(-1), 'fumble'); assert.equal(g.loaded, 2); g.wait(0.3); g.insert(); assert.equal(g.loaded, 3);
  },
  'las pulsaciones adelantadas se guardan y caducan'() { const g = mk(); fire(g, 6); g.latchPress(); g.latchRelease(); g.eject(); g.wait(0.2); assert.equal(g.count(EMPTY), 6); const h = mk(); fire(h, 2); h.latchPress(); h.eject(); h.wait(1); h.latchRelease(); h.wait(0.2); assert.equal(h.count(SPENT), 2); },
  'culatazo con el tambor abierto lo cierra al instante'() { const g = mk(); open(g); assert(g.slam()); assert.equal(g.state, 'closed'); fire(g, 1); assert.equal(g.loaded, 5); },
  'disparar con el seguro libre lo vuelve a cerrar y dispara'() { const g = mk(); g.latchPress(); g.trigger(); assert.equal(g.loaded, 5); },
};
let bad = 0; for (const [n, f] of Object.entries(tests)) try { f(); console.log('ok   ' + n); } catch (e) { bad++; console.log('FALLA ' + n + '\n  ' + e.message); }
process.exit(bad ? 1 : 0);
