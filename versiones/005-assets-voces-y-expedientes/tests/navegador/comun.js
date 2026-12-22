// Abre el juego en Chromium con Playwright. Uso: comun(async (page, errores) => {...}). Sale con código 1 si algo falla.
const path = require('path'), { chromium } = require('playwright');
module.exports = async (fn, viewport = { width: 1280, height: 720 }) => {
  const b = await chromium.launch(), p = await b.newPage({ viewport }), errs = [];
  p.on('pageerror', e => errs.push(e.stack.split('\n').slice(0, 3).join(' | '))); p.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  try { await p.goto('file://' + path.join(__dirname, '../../index.html')); await p.waitForFunction(() => document.body.classList.contains('ready')); await fn(p, errs); }
  catch (e) { errs.push(e.stack); }
  await b.close(); for (const e of errs) console.error('ERROR', e); if (errs.length) process.exitCode = 1; else console.log('ok');
};
