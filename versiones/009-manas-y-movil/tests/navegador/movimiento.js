// Las mañas (js/manas.js): cada técnica de movimiento, medida en una sala vacía con la física real del juego.
//   node tests/navegador/movimiento.js
require('./comun')(async (p, errs) => {
  const ok = (v, t) => { console.log((v ? 'bien  ' : 'FALLA ') + t); if (!v) errs.push(t); };
  const r = await p.evaluate(() => {
    const out = {}, F = 36 * T; Game.loop = () => {}; Camp.start(1, Acts.build(6)); for (const k of ['w_carabina', 'w_recortada', 'w_fusil', 'h_salto', 'h_lazo']) Camp.set(k); Talk.live = false; Game.setMode('play'); Camp.load('candil', { x: 40 * T, y: 15 * T }); Camp.trans = null; Camp.update = () => {}; Game.skills.jump = true;
    const box = () => { World.resize(96, 40); World.fill(0, 36, 95, 39, ROCK); World.fill(0, 0, 1, 39, ROCK); World.fill(94, 0, 95, 39, ROCK); for (const k of ['objs', 'hooks', 'barrels', 'gas']) World[k] = []; Game.enemies = []; Game.shots = []; };
    const p = Game.player, st = (n, f) => { for (let i = 0; i < n; i++) { Game.frozen = 0; Game.slow = 0; Game.step(1 / 120); if (f) f(i); } }, k = c => Input.press(c), u = c => Input.release(c), look = (x, y) => { Game.mouse = () => ({ x: p.x + x, y: p.y - 14 + y }); };
    const at = (x, y, gun) => { box(); Input.clear(); Object.assign(p, { x, y, vx: 0, vy: 0, ground: false, dashT: 0, dashes: 2, airJumps: 1, whipCd: 0, comboT: 0, hurtT: 0, inv: 0, hp: p.maxHp, jumpBuf: 0, lassoCd: 0, coyote: 0 }); Feats.reset(p); p.dashEnd = p.dashBuf = 0; if (gun) { p.draw(gun); p.gun.ch = p.gun.ch.map(() => LIVE); p.gun.state = 'closed'; p.gun.lever = 0; p.gun.cool = 0; p.swap = 0; } look(300, 0); };
    const foe = (x, y) => { const e = new Enemy('raider', x, y, { rising: 0 }); e.hp = e.maxHp = 300; Game.enemies = [e]; return e; }, land = () => { let n = 0, t = p.y; const x = p.x; do { st(1); t = Math.min(t, p.y); } while (!p.ground && n++ < 500); return { d: Math.round(Math.abs(p.x - x)), h: Math.round(F - t) }; };
    at(200, F); st(3); k('KeyD'); st(40); k('Space'); out.salto = land();
    at(60, F); st(3); k('KeyD'); st(10); out.cadena = []; for (let j = 0; j < 4; j++) { u('ShiftLeft'); u('Space'); st(1); k('ShiftLeft'); st(5); k('Space'); st(3); out.cadena.push(Math.round(p.vx)); let n = 0; while (!p.ground && n++ < 400) { st(1); if (p.x > 1300) p.x = 60; } }
    at(60, F); st(3); k('KeyD'); k('KeyS'); k('ShiftLeft'); st(4); k('Space'); out.rasante = land(); out.rasante.cargas = p.dashes;
    at(60, F - 32); k('KeyD'); k('KeyS'); k('ShiftLeft'); st(3); k('Space'); let n = 0; while (p.trick?.a !== 'wave' && n++ < 60) st(1); out.adelantado = p.trick?.a === 'wave';
    at(60, F); st(3); k('KeyD'); st(40); k('KeyS'); st(20); out.derrape = [p.slide > 0, Feats.tall(p) < p.h / 1.5, Math.round(p.vx)];
    const wall = 94 * T; at(wall - 11, F - 90, 'revolver'); k('KeyD'); st(3); out.coces = []; for (let j = 0; j < 4; j++) { p.x = wall - 11; p.vx = 0; p.vy = 60; p.gun.cool = 0; p.gun.ch = p.gun.ch.map(() => LIVE); p.gun.state = 'closed'; u('Mouse0'); st(1); k('Mouse0'); n = 0; while (p.vx > -100 && n++ < 40) st(1); out.coces.push([Math.round(p.vx), Math.round(p.vy)]); p.y = F - 90; }
    const drop = h => { at(700, F - h, 'recortada'); st(30, () => { p.y = F - h; p.vy = 60; }); const e = foe(728, F); e.stun = 2; look(1, 200); p.vy = 80; k('Mouse0'); st(1); const v = p.vy; let n = 0; while (p.dive && n++ < 300) st(1); return { v: Math.round(v), n, dmg: Math.round(300 - e.hp), lanza: e.vy < -80, hp: p.hp === p.maxHp }; };
    out.bajo = drop(60); out.alto = drop(190); k('Space'); st(1); out.rebote = Math.round(p.vy); drop(190); k('KeyD'); k('ShiftLeft'); st(2); out.estampida = Math.round(p.vx);
    at(700, F, 'recortada'); st(30); look(1, 200); k('Space'); st(3); k('Mouse0'); st(1); out.escopetazo = Math.round(p.vy);
    at(700, F - 46); let e = foe(700, F); p.vy = 60; p.inv = 1; p.airJumps = 1; k('Space'); st(1); out.pisoton = [p.vy < -300, p.airJumps];
    at(600, F, 'revolver'); st(3); e = foe(690, F); k('KeyD'); k('ShiftLeft'); st(4); k('KeyF'); st(16); out.embestida = [e.hp < 300, e.vx > 200];
    at(700, F - 52); foe(700, F); p.vy = 60; p.inv = 1; k('KeyS'); k('KeyF'); st(12); out.pogo = p.vy < -150;
    at(700, F - 60); World.fill(40, 35, 50, 35, SPIKE); p.vy = 60; k('KeyS'); st(12); k('KeyF'); n = 0; while (p.vy > -150 && n++ < 60) st(1); out.puas = p.vy < -150;
    at(700, F, 'fusil'); st(30); k('KeyD'); k('ShiftLeft'); st(4); k('Mouse0'); st(1); out.contramarcha = Math.round(p.vx);
    at(300, F, 'carabina'); st(30); k('KeyD'); st(40); k('KeyS'); st(6); k('Mouse0'); st(1); out.palanca = p.gun.lever;
    at(300, F - 60); World.hooks = [{ x: 460, y: F - 200 }]; look(160, -126); k('KeyC'); st(16); const hooked = !!p.hook; k('Space'); st(1); out.honda = [hooked, !p.hook, Math.hypot(p.vx, p.vy) > 380];
    at(700, F); st(3); Game.blast(690, F, 66, 95, true); out.barreno = [p.vy < -200, p.hp === p.maxHp];
    at(300, F, 'revolver'); st(20); p.gun.ch = p.gun.ch.map(() => EMPTY); p.gun.state = 'open'; p.gun.since = 9; k('KeyD'); k('KeyS'); k('ShiftLeft'); st(6); out.acopio = p.gun.ch.filter(c => c === FINE).length;
    at(300, F); World.fill(24, 33, 26, 35, ROCK); p.x = 24 * T - 40; p.y = 33 * T + 5; k('KeyD'); k('ShiftLeft'); st(20); out.esquina = p.x > 24 * T; // dash que da en un canto por 5 píxeles
    out.manas = Feats.got.length; out.total = Object.keys(Feats.LIST).length; Menus.open('equipo', { sel: 'manas' }); out.lista = document.querySelectorAll('.manas li.on').length; Menus.close(); return out;
  });
  const [c0, , , c3] = r.cadena, ko = r.coces;
  ok(r.salto.h > 60 && r.salto.d < 160, 'el salto normal no ha cambiado ' + JSON.stringify(r.salto)); ok(c0 > 480 && c3 > c0 + 100 && c3 <= 780, 'dash y salto encadenados acumulan velocidad ' + r.cadena);
  ok(r.rasante.d > 220 && r.rasante.h < 45 && r.rasante.cargas >= 1.5 && r.adelantado, 'rasante: larga, baja, devuelve carga y admite el salto adelantado ' + JSON.stringify(r.rasante)); ok(r.derrape.slice(0, 2).every(Boolean) && r.derrape[2] > 150, 'derrape ' + r.derrape);
  ok(ko[0][0] < -230 && ko[0][1] < -300 && Math.abs(ko[1][1]) < Math.abs(ko[0][1]) && ko[3][1] > -60, 'coz contra la pared, y la misma pared cede cada vez menos ' + JSON.stringify(ko));
  ok(r.alto.v > 600 && r.alto.n < 40 && r.alto.dmg > r.bajo.dmg && r.bajo.dmg > 15 && r.alto.lanza && r.alto.hp, 'plomada: cae más deprisa, revienta y pega más desde alto ' + JSON.stringify([r.bajo, r.alto])); ok(r.rebote < -450 && r.estampida > 600, 'rebote y estampida ' + [r.rebote, r.estampida]); ok(r.escopetazo < -450, 'subiendo, el escopetazo sigue impulsando ' + r.escopetazo);
  ok(r.pisoton[0] && r.pisoton[1] === 1 && r.embestida.every(Boolean) && r.pogo && r.puas, 'pisotón, embestida y culatazo a plomo sobre cabezas y pinchos'); ok(r.contramarcha < -300 && r.palanca < 0.2 && r.acopio === 1, 'fusil, carabina y revólver tienen la suya ' + [r.contramarcha, r.palanca, r.acopio]); ok(r.honda.every(Boolean) && r.barreno.every(Boolean), 'honda y salto de pólvora'); ok(r.esquina, 'los cantos no frenan un dash'); ok(r.manas === r.total && r.lista === r.total, `las ${r.total} quedan apuntadas en la alforja (${r.manas}, ${r.lista})`);
  const v = await p.evaluate(() => { const o = {}; Camp.start(1, Acts.build(6)); Game.setMode('play'); const S = Camp.S, m = S.deaths, r = S.rest.room; Camp.load(r === 'candil' ? 'vetas' : 'candil', { x: 40 * T, y: 15 * T }); Camp.trans = null; Game.togglePause(); o.uno = $('retreat').textContent; $('retreat').click(); o.vela = Camp.room.id === r; Camp.S.rest = { room: 'candil', id: 'r_candil' }; Camp.load('candil', { x: 40 * T, y: 15 * T }); Camp.trans = null; Game.togglePause(); o.dos = $('retreat').textContent; $('retreat').click(); o.casa = Camp.room.id === 'seis'; o.muertes = Camp.S.deaths === m; return o; });
  ok(v.vela && v.casa && v.muertes, 'desde la pausa siempre se puede volver: ' + JSON.stringify(v));
});
