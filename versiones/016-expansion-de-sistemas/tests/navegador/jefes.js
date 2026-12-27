// `solo`: cayó por sus propias bombas (a Ruelas le pasa).
// Cada jefe de la campaña, un minuto simulado: arranca, cambia de fase, hace daño y no se sale de su sala.
//   node tests/navegador/jefes.js [parte] [de]     (por ejemplo, 0 3)
const [part = 0, of = 1] = process.argv.slice(2).map(Number);
require('./comun')(async (p, errs) => {
  await p.evaluate(() => { Render.frame = () => {}; Render.tick = () => {}; Game.loop = () => {}; Camp.start(1, null); Talk.live = false; Game.setMode('play'); });
  const L = (await p.evaluate(() => Object.values(ROOMS).filter(r => r.boss).map(r => [r.boss.id, r.id]))).filter((_, i) => i % of === part);
  for (const [id, room] of L) {
    const r = await p.evaluate(([id, room]) => {
      const F = Camp.S.flags; for (const f of ['expedientes_todos', 'f_libros', 'm_faroles_fin', 'visto_' + id]) F[f] = true; delete F['jefe_' + id]; Camp.dead = {}; const b = ROOMS[room].boss; Camp.load(room, { x: (b.from + 3) * T, y: b.r * T }); Camp.trans = null; if (!Camp.boss) return { id, falta: true };
      const e = Camp.boss.e, P = Game.player, real = P.hurt; let dmg = 0, out = 0, s = 11; P.hurt = function (n) { if (this.dashT > 0 || this.inv > 0) return false; dmg += n; this.inv = 0.6; return true; }; const rn = () => (s = s * 16807 % 2147483647) / 2147483647;
      for (let i = 0; i < 7200; i++) { if (Game.mode !== 'play') { Talk.live = false; Game.setMode('play'); } if (i % 60 === 0) { Input.clear(); const k = rn(); Input.press(k < 0.4 ? 'KeyA' : k < 0.8 ? 'KeyD' : 'Space'); } if (i === 2400) e.hp = e.maxHp * 0.55; if (i === 4800) e.hp = e.maxHp * 0.2; Game.step(1 / 120); if (!isFinite(e.x + e.y) || e.x < -20 || e.x > WORLD_W + 20 || e.y > WORLD_H + 40) out++; }
      const solo = !!e.dead, on = solo || !!(Camp.boss && Camp.boss.on), fase = e.phase; Input.clear(); P.hurt = real; for (let i = 0; i < 200 && !e.dead; i++) { e.solid = true; e.under = false; e.damage(e.maxHp / 4, { dir: 1, fine: true, eye: true, blast: true }); Game.step(1 / 120); } for (let i = 0; i < 1500; i++) { if (Game.mode === 'talk') Talk.asking ? Talk.pick(0) : Talk.tap(); else if (Game.mode === 'play') Game.step(1 / 120); else Game.setMode('play'); }
      return { id, on, solo, fase, dmg: Math.round(dmg), out, cae: !!F['jefe_' + id] };
    }, [id, room]); const bien = !r.falta && r.on && r.fase >= 2 && r.dmg > 60 && !r.out && r.cae; console.log((bien ? 'bien  ' : 'FALLA ') + JSON.stringify(r)); if (!bien) errs.push('jefe ' + JSON.stringify(r));
  }
});
