// La revancha: los catorce sueltos (normales y bravos), un minuto simulado cada uno; los catorce seguidos; caer y rendirse a mitad.
//   node tests/navegador/revancha.js [parte] [de]
const [part = 0, of = 1] = process.argv.slice(2).map(Number);
require('./comun')(async (p, errs) => {
  const ok = (b, t) => { console.log((b ? 'bien   ' : 'FALLA  ') + t); if (!b) errs.push(t); };
  await p.evaluate(() => {
    Render.frame = () => {}; Render.tick = () => {}; Game.loop = () => {}; const S = Camp.blank(); for (const k of Rematch.ORDER) S.flags['jefe_' + k] = true; for (const k of ['m_prologo', 'w_recortada', 'w_carabina', 'w_fusil', 'h_salto', 'h_lazo', 'h_mascara', 'h_abismo']) S.flags[k] = true; S.souls = 100; S.silver = 77; S.at = { obj: 'r_seis' }; Camp.start(1, S);
    window.go = n => { for (let i = 0; i < n; i++) { if (Game.mode === 'talk') Talk.close(true); if (Game.mode === 'play') { Camp.clock(1 / 120, 'play'); if (!Camp.busy(1 / 120)) Game.step(1 / 120); } else return i; } return n; };
    window.kill = () => { const e = Camp.boss && Camp.boss.e; if (!e) return false; for (let i = 0; i < 300 && !e.dead; i++) { e.solid = true; e.under = false; Game.player.inv = 1; e.damage(e.maxHp / 4, { dir: 1, fine: true, eye: true, blast: true }); go(1); } return e.dead; };
  });
  const L = (await p.evaluate(() => Rematch.ORDER)).filter((_, i) => i % of === part);
  for (const plus of [false, true]) for (const k of L) {
    const r = await p.evaluate(([k, plus]) => {
      const before = JSON.stringify([Camp.S.silver, Camp.S.flags['jefe_' + k], Camp.S.kills]), a0 = Camp.S.souls; Rematch.start(k, [k], plus, k); const P = Game.player, real = P.hurt, x0 = P.x, y0 = P.y; let dmg = 0, out = 0; go(60); const stuck = World.solid ? World.solid(Math.floor(P.x / T), Math.floor((P.y - 8) / T)) : false; const e = Camp.boss && Camp.boss.e; if (!e) return { k, falta: true }; const name = UI.cache.x, hp = e.maxHp;
      P.hurt = function (n) { if (this.dashT > 0 || this.inv > 0) return false; dmg += n; this.inv = 0.6; return true; }; let s = 7; const rn = () => (s = s * 16807 % 2147483647) / 2147483647;
      for (let i = 0; i < 5400 && !e.dead; i++) { if (i % 60 === 0) { Input.clear(); const q = rn(); Input.press(q < 0.4 ? 'KeyA' : q < 0.8 ? 'KeyD' : 'Space'); } if (i === 1800) e.hp = Math.min(e.hp, e.maxHp * 0.6); if (i === 3600) e.hp = Math.min(e.hp, e.maxHp * 0.25); go(1); if (!isFinite(e.x + e.y) || e.x < -20 || e.x > WORLD_W + 20 || e.y > WORLD_H + 40) out++; }
      const solo = !!e.dead, on = solo || !!(Camp.boss && Camp.boss.on), fase = e.phase, bravo = !!e.plus, cartel = Hud.boss && Hud.boss.name; Input.clear(); P.hurt = real; const dead = solo || kill(); for (let i = 0; i < 1600 && Trial.on; i++) go(1);
      const after = JSON.stringify([Camp.S.silver, Camp.S.flags['jefe_' + k], Camp.S.kills]); return { k, plus, on, solo, fase, hp, dmg: Math.round(dmg), out, bravo, cartel, dead, fin: !Trial.on && Game.mode === 'menu' && Menus.tab === 'revancha', igual: before === after, almas: Camp.S.souls - a0, marca: Math.round(Perfil.n('t:' + (plus ? 'bra:' : 'rev:') + k)) };
    }, [k, plus]);
    await p.evaluate(() => { Menus.close(); Menus.close(); if (Game.mode !== 'play') Game.setMode('play'); go(60); });
    ok(!r.falta && r.on && r.fase >= 2 && r.dmg > 40 && !r.out && r.bravo === plus && r.dead && r.fin && r.igual && r.almas === (plus ? 20 : 8) && r.marca > 0, JSON.stringify(r));
  }
  if (part) return;
  const run = await p.evaluate(() => { Rematch.start('seguidos', Rematch.list(), false, 'x'); const seen = []; for (let n = 0; n < 14; n++) { go(200); const b = Camp.boss; if (!b) return { n, sala: Camp.room.id }; seen.push(b.id); Camp.boss.on || (Game.player.x = (b.from + 3) * T); go(60); if (!kill()) return { n, vivo: b.id }; for (let i = 0; i < 1400 && (Trial.on && Trial.on.i === n || Trial.on && Camp.trans?.out || Trial.on && !Camp.boss); i++) go(1); if (!Trial.on) break; } for (let i = 0; i < 900 && Trial.on; i++) go(1); return { seen: seen.join() === Rematch.ORDER.join(), fin: !Trial.on, t: Perfil.n('t:run:seguidos'), tab: Menus.tab, seis: Camp.room.id, seguidos: Perfil.n('seguidos') }; });
  ok(run.seen && run.fin && run.t > 0 && run.tab === 'revancha' && run.seis === 'seis' && run.seguidos === 14, 'los catorce seguidos ' + JSON.stringify(run));
  const caer = await p.evaluate(() => { Menus.close(); Menus.close(); Game.setMode('play'); const m = Camp.S.deaths, s = JSON.stringify(Camp.S.flags); Rematch.start('mesa', Rematch.RUNS[1][3], true, 'La mesa'); go(200); kill(); for (let i = 0; i < 1400 && Camp.boss?.id !== 'ruelas'; i++) go(1); go(60); const P = Game.player; P.inv = 0; P.hp = 1; P.hurt(50, P.x - 5); for (let i = 0; i < 600 && Trial.on; i++) go(1); return { fin: !Trial.on, mode: Game.mode, txt: document.querySelector('.verdict')?.textContent, m: Camp.S.deaths - m, igual: JSON.stringify(Camp.S.flags) === s, vivo: !Game.player.dead && Game.player.hp > 1 }; });
  ok(caer.fin && caer.mode === 'menu' && /Has caído/.test(caer.txt) && !caer.m && caer.igual && caer.vivo, 'caer a mitad ' + JSON.stringify(caer));
  const deja = await p.evaluate(() => { Menus.close(); Menus.close(); Game.setMode('play'); const t = Camp.S.time; Rematch.start('cuervo', ['cuervo'], false, 'x'); go(100); Camp.retreat(); const a = { fin: !Trial.on, seis: Camp.room.id, tab: Menus.tab }; Menus.close(); Menus.close(); Game.setMode('play'); Rematch.start('cuervo', ['cuervo'], false, 'x'); go(100); Game.toTitle(); const S = Camp.read(1); return { ...a, titulo: Game.mode, sala: S.room, jefe: S.flags.jefe_cuervo, trial: !!Trial.on }; });
  ok(deja.fin && deja.seis === 'seis' && deja.titulo === 'title' && deja.sala === 'seis' && deja.jefe && !deja.trial, 'rendirse y salir a la portada ' + JSON.stringify(deja));
});
