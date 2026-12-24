// Abre el juego en Chromium con Playwright. Uso: comun(async (page, errores) => {...}). Sale con código 1 si algo falla.
const path = require('path'), { chromium } = require('playwright');
// Salvo que la prueba diga lo contrario, las partidas nuevas empiezan pasado el prólogo y sin cinemáticas.
module.exports = async (fn, viewport = { width: 1280, height: 720 }, entero = false) => {
  const b = await chromium.launch(), p = await b.newPage({ viewport }), errs = [];
  p.on('pageerror', e => errs.push(e.stack.split('\n').slice(0, 3).join(' | '))); p.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  try { await p.goto('file://' + path.join(__dirname, '../../index.html')); await p.waitForFunction(() => document.body.classList.contains('ready')); const corto = () => entero ? 0 : p.evaluate(() => { Cine.off = true; Prologo.begin = () => { Camp.S.flags.m_prologo = true; }; }), reload = p.reload.bind(p);
    p.reload = async o => { await reload(o); await p.waitForFunction(() => document.body.classList.contains('ready')); await corto(); }; await corto(); await fn(p, errs); }
  catch (e) { errs.push(e.stack); }
  await b.close(); for (const e of errs) console.error('ERROR', e); if (errs.length) process.exitCode = 1; else console.log('ok');
};
