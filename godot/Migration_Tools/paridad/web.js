// Juega las partidas de tests/partidas.json en la versión web y guarda la traza. Uso: node web.js salida.json [filtro] [parte 0..3]
const fs = require('fs'), path = require('path'), W = path.join(__dirname, '../../..'), P = JSON.parse(fs.readFileSync(path.join(__dirname, '../../Godot_Project/tests/partidas.json')));
const [sale, filtro, parte] = process.argv.slice(2);
require(path.join(W, 'tests/navegador/comun.js'))(async (p, errs) => {
  const r = await p.evaluate(({ P }) => {
    let s = 0, usos = 0; Math.random = () => { usos++; s = s + 0x6d2b79f5 | 0; let r = Math.imul(s ^ s >>> 15, 1 | s); r = r + Math.imul(r ^ r >>> 7, 61 | r) ^ r; return ((r ^ r >>> 14) >>> 0) / 4294967296; };
    Game.loop = () => {}; Cloud.uid = () => 'prueba'; Opts.profile(2); Caras.win = () => { gana = true; }; Caras.fall = () => { cae = true; }; let gana, cae, at = null; Game.mouse = () => at || { x: Game.player.x + 60, y: Game.player.y - 18 };
    const mira = () => { Render.t += 1 / 120; Impacto.tick(1 / 120); const q = at || { x: Game.player.x + 60, y: Game.player.y - 18 }, k = View.s / View.dpr; Input.mx = (q.x - Game.cam.x) * k; Input.my = (q.y - Game.cam.y) * k; }, F = x => typeof x === 'number' ? Math.round(x * 1000) / 1000 : x, foto = () => { const q = Game.player; return [F(q.x), F(q.y), F(q.vx), F(q.vy), F(q.hp), q.gun.ch.join(''), Game.enemies.filter(e => !e.dead).map(e => [e.kind, F(e.x), F(e.y), F(e.hp), F(e.vx)]), Game.shots.length, usos]; };
    const out = {};
    for (const g of P) {
      gana = cae = false; at = null; const T1 = [], D = [];
      try {
        const S = Camp.blank(); for (const k of ['m_prologo', 'w_recortada', 'w_carabina', 'w_fusil', 'h_salto', 'h_lazo']) S.flags[k] = true; for (const c of CARAS) if (!c.last) S.flags['cinta:' + c.id] = true; if (g.tipo === 'jefe' || g.tipo === 'todo') { S.up = Object.keys(UPGRADES); S.mods = Object.keys(MODS); const b = ROOMS[g.sala].boss; if (b && b.cond) for (const f of b.cond.split(/[|&]/)) if (f[0] !== '!') S.flags[f] = true; } S.at = { obj: 'r_seis' }; s = g.semilla; usos = 0; Trial.on && Trial.restore(); Camp.start(1, S); if (Game.mode === 'talk') Talk.close(true); Game.setMode('play'); Input.clear(); Game.shots = []; Game.time = 1000;
        if (g.tipo === 'cara') { Caras.start(g.id); Camp.trans = null; for (let i = 0; i < 40; i++) { mira(); Game.step(1 / 120); } Trial.on.t = 0; Trial.on.hold = false; } else if (g.tipo === 'oleadas') { Game.start(0); Game.player.maxHp = Game.player.hp = 9999; } else { Secret.warp(g.sala); Camp.trans = null; if (Game.mode !== 'play') { Talk.close(true); Game.setMode('play'); } Game.player.maxHp = Game.player.hp = 9999; if (g.tipo === 'jefe' && Camp.boss) { Game.player.x = Camp.boss.e.x - 90; Game.player.y = Camp.boss.e.y; } }
        const prep = usos; s = g.semilla; usos = 0; T1.push(foto()); T1.prep = prep; Impacto.clear(); Impacto.ultimo = 0; Render.t = 100;
        for (const [d0, a, n0] of g.camino) {
          const I = Input, q = Game.player; let d = d0, n = n0, hold = {}; at = null;
          if (g.tipo === 'cara') {
            if (a === 'R') { if (!q.ground) { T1.push(foto()); continue; } n = 290; d = 0; } if (d > 0) hold.KeyD = 1; if (d < 0) hold.KeyA = 1; if (a === 'J') hold.Space = 1; if (a[0] === 'D') { hold.ShiftLeft = 1; if (a[1] === 'u') hold.KeyW = 1; if (a[1] === 'd') hold.KeyS = 1; } if (a === 'S' || a === 'P') hold.KeyS = 1;
            if (a === 'L') { const h = World.hooks.filter(h => Math.hypot(h.x - q.x, h.y - q.y + 18) < 205).sort((x, y) => (y.x - x.x) * (Caras.get(g.id).meta[0] * T > q.x ? 1 : -1))[0]; if (h) at = { x: h.x, y: h.y }; hold.KeyC = 1; }
            if (a === 'B') { q.gun = q.guns.recortada || q.gun; q.swap = 0; at = { x: q.x, y: q.y + 90 }; hold.Mouse0 = 1; } if (a === 'l' || a === 'r') { q.gun = q.guns.revolver; q.swap = 0; at = { x: q.x + (a === 'r' ? 90 : -90), y: q.y - 18 }; hold.Mouse0 = 1; }
          } else { for (const k of d0) hold[k] = 1; const e = a === 'e' ? Game.enemies.filter(e => !e.dead).sort((x, y) => Math.hypot(x.x - q.x, x.y - q.y) - Math.hypot(y.x - q.x, y.y - q.y))[0] : null; at = e ? { x: e.x, y: e.y - 14 } : a === 'e' ? null : { x: q.x + a[0], y: q.y - 18 + a[1] }; }
          for (const k of Object.keys(I.down)) if (I.down[k] && (!hold[k] || k !== 'KeyA' && k !== 'KeyD')) I.release(k); for (const k in hold) I.press(k); if (a === 'P') { I.release('KeyF'); I.press('KeyF'); } if (a[0] === 'D' && a[1] === 'u') I.hit.KeyW = false; if (a[0] === 'D' && a[1] === 'd') I.hit.KeyS = false;
          for (let i = 0; i < n && !gana && !cae; i++) { mira(); Game.step(1 / 120); if (g.fino) D.push([T1.length, i, ...foto(), F(Game.cam.x), F(Game.cam.y), F(Input.mx), F(Input.my), Wheel.sel ?? null, Game.enemies.map(e => [F(e.y), F(e.vy), e.st, F(e.hop), e.ground, e.alert, F(e.duda || 0), String(e.cd), String(e.x), String(e.vx), String(e.y), String(e.speed), World.sees(e.x, e.y - 17, Game.player.x, Game.player.y - 13), !!e.bumped]), String(Game.time), String(Game.frozen), String(Game.slow), String(Eye.v), Eye.on, String(Game.player.recoil ?? 0), String(Game.player.dashCd ?? 0)]); if (a === 'P' && i % 6 === 5) { I.release('KeyF'); I.press('KeyF'); } }
          if (a === 'R' && q.ground) q.guns.revolver.refill(); T1.push(foto()); if (gana || cae || Game.mode !== 'play') break;
        }
      } catch (e) { T1.push('ERROR ' + e.stack.slice(0, 300)); }
      out[g.id] = { prep: T1.prep, D, gana, cae, modo: Game.mode, T: T1 };
    }
    return out;
  }, { P: P.map(g => ({ ...g, fino: process.env.FINO === g.id })).filter(g => !filtro || new RegExp(filtro).test(g.id)).filter((_, i) => !parte || i % 4 === +parte) });
  fs.writeFileSync(sale, JSON.stringify(r)); for (const [k, v] of Object.entries(r)) { const u = v.T[v.T.length - 1]; if (typeof u === 'string') console.log(k, u); } console.log(Object.keys(r).length, 'partidas; ganadas', Object.values(r).filter(v => v.gana).length);
});
