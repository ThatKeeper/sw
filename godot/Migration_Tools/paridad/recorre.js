// Recorre las 163 salas usando todo lo que hay en ellas y apunta qué pasa: textos, menús, banderas. Uso: node recorre.js salida.json [filtro] [parte 0..3]
const fs = require('fs'), path = require('path'), W = path.join(__dirname, '../../..'), [sale, filtro, parte] = process.argv.slice(2), F = path.join(__dirname, '../../Godot_Project/tests/banderas.json');
const js = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(f => f.isDirectory() ? js(path.join(d, f.name)) : f.name.endsWith('.js') ? [fs.readFileSync(path.join(d, f.name), 'utf8')] : []);
const todas = [...new Set(js(path.join(W, 'js')).join('\n').match(/(?<=(?:do: |set\(|one\(|has\()')[^'\n]+(?=')/g).join('|').split(/[|&]/).map(s => s.replace(/^!/, '')))].filter(s => /^[a-z]\w+$/.test(s) && !/^(prologo|vuelta|verdad_entera|nave)$/.test(s)).sort(); fs.writeFileSync(F, JSON.stringify(todas));
require(path.join(W, 'tests/navegador/comun.js'))(async (p, errs) => {
  const r = await p.evaluate(({ todas, filtro, parte }) => {
    let s = 0, usos = 0; Math.random = () => { usos++; s = s + 0x6d2b79f5 | 0; let r = Math.imul(s ^ s >>> 15, 1 | s); r = r + Math.imul(r ^ r >>> 7, 61 | r) ^ r; return ((r ^ r >>> 14) >>> 0) / 4294967296; };
    Game.loop = () => {}; Cloud.uid = () => 'prueba'; Opts.profile(2); Cine.off = true; const now = performance.now.bind(performance); const out = {}, L = t => (t || '').replace(/\s+/g, ' ').trim();
    const mira = () => { const m = Game.mode; if (m === 'talk') return 'talk ' + (Talk.who || '') + ' ' + Talk.full + (Talk.asking ? ' ? ' + Talk.asking.map(a => a[0]).join(' / ') : ''); if (m === 'menu') return 'menu ' + Menus.tab + ' ' + L($('menuBody').textContent) + ' $ ' + L($('menuPurse').textContent); return m; };
    const estado = () => { const S = Camp.S; return JSON.stringify([Object.keys(S.flags).filter(k => S.flags[k]).sort(), S.silver, S.souls, [...S.docs].sort(), [...S.up].sort(), S.flasks, Math.round(Game.player.hp), S.gun, Object.keys(S.log || {}).length, Object.keys(S.read || {}).length]); };
    const mundo = (w, k) => { const S = Camp.blank(); S.flags.m_prologo = true; if (w) todas.forEach((f, i) => { if (w === 1 || (i * 7 + k) % 3 === 0) S.flags[f] = true; }); if (w) { S.silver = 5000; S.souls = 5000; } if (w === 1) { S.docs = Object.keys(DOCS); for (const r in ROOMS) S.seen[r] = true; } S.at = { obj: 'r_seis' }; s = k * 31 + w; usos = 0; if (Trial.on) Trial.restore(); Camp.start(1, S); limpia(); Game.time = 1000; };
    const limpia = () => { for (let i = 0; i < 9 && Game.mode !== 'play'; i++) { if (Game.mode === 'talk') Talk.close(true); else if (Game.mode === 'menu') { Mesa.on = null; Menus.ctx = null; Menus.base = null; Menus.tab = 'x'; Menus.close(); } else Game.setMode('play'); } Camp.trans = null; Camp.queue = []; Input.clear(); };
    Object.keys(ROOMS).forEach((id, k) => {
      if (filtro && !new RegExp(filtro).test(id) || parte && k % 4 !== +parte) return;
      for (let w = 0; w < 3; w++) {
        const T = out[id + '/' + w] = []; try {
          mundo(w, k); Secret.warp(id); T.push('entra ' + mira()); limpia(); T.push(World.grid.length + " " + World.objs.map(o => o.k + ':' + o.id + '@' + Math.round(o.x) + ',' + Math.round(o.y) + (Camp.active(o) ? '' : '-')).join(' ') + ' | ' + Game.enemies.map(e => e.kind + '@' + Math.round(e.x) + ',' + Math.round(e.y) + ' ' + e.maxHp).join(' '));
          if (w === 1) for (const t of ['mapa', 'diario', 'misiones', 'papeles', 'equipo']) if (k % 5 === ['mapa', 'diario', 'misiones', 'papeles', 'equipo'].indexOf(t)) { Menus.open(t); T.push(mira()); limpia(); }
          const n = World.objs.length; for (let i = 0; i < n; i++) {
            if (Camp.room.id !== id) { Secret.warp(id); limpia(); } const o = World.objs[i]; if (!o || !Camp.active(o)) continue; const a = estado(); Game.player.x = o.x; Game.player.y = o.y; T.push('· ' + o.k + ':' + o.id); Camp.interact(o);
            for (let q = 0; q < 40 && Game.mode === 'talk'; q++) { T.push(mira()); if (Talk.asking) Talk.pick(Math.random() * Talk.asking.length | 0); else { Talk.shown = Talk.full.length; Talk.tap(); } } T.push(mira()); if (Game.mode === 'debug' || Game.mode === 'title' || Game.mode === 'fin') { T.push('sale'); break; } limpia();
            for (let q = 0; q < 3; q++) Game.step(1 / 120); limpia(); const b = estado(); if (a !== b) T.push(b); T.push(Camp.room.id + ' ' + usos);
          }
        } catch (e) { T.push('ERROR ' + e.stack.slice(0, 300)); try { limpia(); } catch {} }
      }
    });
    return out;
  }, { todas, filtro, parte });
  fs.writeFileSync(sale, JSON.stringify(r)); for (const [k, v] of Object.entries(r)) for (const t of v) if (t.startsWith('ERROR')) console.log(k, t); console.log(Object.keys(r).length, 'recorridos', Object.values(r).reduce((a, v) => a + v.filter(t => t[0] === '·').length, 0), 'usos', errs && errs.length ? errs.slice(0, 3) : '');
});
