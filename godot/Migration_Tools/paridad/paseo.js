// Pasea por todos los menús pulsando botones al azar (el mismo azar en la web y en Godot) y apunta lo que se lee tras cada clic. Uso: node paseo.js salida.json [filtro] [parte 0..3]
const fs = require('fs'), path = require('path'), W = path.join(__dirname, '../../..'), [sale, filtro, parte] = process.argv.slice(2);
require(path.join(W, 'tests/navegador/comun.js'))(async (p, errs) => {
  const r = await p.evaluate(({ todas, filtro, parte }) => {
    let s = 0, usos = 0; Math.random = () => { usos++; s = s + 0x6d2b79f5 | 0; let r = Math.imul(s ^ s >>> 15, 1 | s); r = r + Math.imul(r ^ r >>> 7, 61 | r) ^ r; return ((r ^ r >>> 14) >>> 0) / 4294967296; };
    let z = 0; const az = () => { z = z + 0x6d2b79f5 | 0; let r = Math.imul(z ^ z >>> 15, 1 | z); r = r + Math.imul(r ^ r >>> 7, 61 | r) ^ r; return ((r ^ r >>> 14) >>> 0) / 4294967296; };
    Game.loop = () => {}; Cloud.uid = () => 'prueba'; Opts.profile(2); Cine.off = true; const out = {}, L = t => (t || '').replace(/\s+/g, ' ').trim(), NO = /pantalla completa|Salir|registro|Instalar|Descargar|ventana|Exportar|Importar|Copiar|nube|mapa entero/i;
    const limpia = () => { for (let i = 0; i < 9 && Game.mode !== 'play'; i++) { if (Game.mode === 'talk') Talk.close(true); else if (Game.mode === 'menu') { Mesa.on = false; Menus.ctx = null; Menus.base = null; Menus.tab = 'x'; Menus.close(); } else Game.setMode('play'); } Camp.trans = null; Camp.queue = []; Input.clear(); };
    const caja = () => { const m = Game.mode; return m === 'talk' ? 'talk' : m === 'menu' ? 'menu' : m === 'pause' ? ($('opts').dataset.open ? 'opts' : 'pause') : m === 'title' ? 'title' : null; };
    const lee = c => c === 'talk' ? Talk.full + '?' + (Talk.asking || []).map(a => a[0]).join('/') : c === 'menu' ? Menus.tab + ' ' + L($('menuBody').textContent) + ' $ ' + L($('menuPurse').textContent) : $(c).textContent.replace(/\s+/g, '');
    const abre = { ...Object.fromEntries(['mapa', 'diario', 'misiones', 'papeles', 'equipo', 'rest', 'mesa', 'votos'].map(t => ['menu:' + t, () => Menus.open(t)])), ...Object.fromEntries(['armero', 'baltasar', 'economato', 'guardagujas', 'mercader', 'peregrino', 'portero', 'postera', 'tornero'].map(t => ['tienda:' + t, () => Menus.shop(t)])), ...Object.fromEntries(Object.keys(JUEGOS).map(t => ['juego:' + t, () => { Menus.open('mesa'); Mesa.begin(t, 10); }])), pausa: () => Game.setMode('pause') };
    let k = -1; for (const q in abre) for (let v = 0; v < 3; v++) {
      k++; if (filtro && !new RegExp(filtro).test(q) || parte && k % 4 !== +parte) continue; const T = out[q + '/' + v] = [];
      try {
        const S = Camp.blank(); S.flags.m_prologo = true; todas.forEach((f, i) => { if (v === 0 || (i * 5 + k) % (v + 1) === 0) S.flags[f] = true; }); localStorage.clear(); Perfil.d = Perfil.blank(); S.silver = 3000; S.souls = 3000; if (v < 2) { S.docs = Object.keys(DOCS); for (const r in ROOMS) S.seen[r] = true; } S.at = { obj: 'r_seis' }; s = z = k * 97 + 5; usos = 0; if (Trial.on) Trial.restore(); Camp.start(1, S); limpia(); Game.time = 1000; T.push('azar ' + usos); abre[q](); T.push('azar ' + usos);
        for (let i = 0; i < 45; i++) {
          let c = caja(); if (!c) { limpia(); abre[q](); c = caja(); if (!c) { T.push('no abre ' + Game.mode); break; } } if (c === 'title') { T.push('título'); break; } T.push(lee(c));
          const B = [...$(c).querySelectorAll('button')].filter(b => !b.disabled && !NO.test(b.textContent) && !b.closest('[hidden]')); if (!B.length) { if (c === 'talk') { Talk.shown = Talk.full.length; Talk.tap(); T.push('sigue'); continue; } T.push('sin botones'); limpia(); continue; }
          const b = B[az() * B.length | 0]; T.push('→ ' + L(b.textContent) + ' de ' + B.length); b.click(); if (Mesa.on) for (let j = 0; j < 25; j++) Mesa.draw(1 / 30);
        }
        T.push(JSON.stringify([Camp.S.silver, Camp.S.souls, [...Camp.S.up].sort(), [...Camp.S.mods].sort(), Camp.S.gun, Object.keys(Camp.S.flags).length, Game.mode === 'title' ? 0 : usos])); limpia();
      } catch (e) { T.push('ERROR ' + e.stack.slice(0, 300)); try { Mesa.on = false; limpia(); } catch {} }
    }
    return out;
  }, { todas: JSON.parse(fs.readFileSync(path.join(__dirname, '../../Godot_Project/tests/banderas.json'))), filtro, parte });
  fs.writeFileSync(sale, JSON.stringify(r)); for (const [k, v] of Object.entries(r)) for (const t of v) if (t.startsWith('ERROR')) console.log(k, t); console.log(Object.keys(r).length, 'paseos', Object.values(r).reduce((a, v) => a + v.filter(t => t[0] === '→').length, 0), 'clics');
});
