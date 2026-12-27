// MAÑAS. Lo que pasa al juntar las piernas con la pólvora: inercia, rasantes, coces a la pared, plomadas y lo demás.
// Ninguna se compra: están siempre ahí y se apuntan en la alforja la primera vez que salen.
const Feats = {
  // [nombre, cómo se hace, lo que se dice de ella antes de encontrarla]
  LIST: {
    inercia:  ['Inercia', 'Salta en mitad de un dash. Conservas toda la carrera y ganas un poco más. Encadenándolos, cada salto suma.', 'Un dash no se acaba si no lo dejas acabar.'],
    rasante:  ['Rasante', 'Dash en diagonal contra el suelo y salto al rozarlo: sales disparado a ras de tierra y recuperas parte de la espuela.', 'La tierra también empuja, si le entras de lado.'],
    derrape:  ['Derrape', 'Con carrera, mantén {KeyS} en el suelo. Pasas por debajo de las balas y barres las piernas de quien pilles.', 'Correr agachado es de cobardes. De cobardes vivos.'],
    coz:      ['Coz de pólvora', 'En el aire, pegado a una pared, dispárale. El retroceso te despide hacia el otro lado. La misma pared cede menos cada vez.', 'Una pared es un enemigo muy ancho: dispárale también.'],
    plomada:  ['Plomada', 'Cayendo, dispara hacia abajo con la escopeta. Bajas como un ancla y revientas el suelo. Cuanto más alto, peor para ellos.', 'La escopeta pesa. Úsala de peso.'],
    rebote:   ['Rebote', 'Salta justo al clavar una plomada: el golpe te devuelve más arriba de lo que saltas.', 'Todo lo que cae fuerte quiere volver a subir.'],
    estampida: ['Estampida', 'Haz un dash justo al clavar una plomada. La altura se convierte en carrera.', 'La caída es carrera mal orientada.'],
    pisoton:  ['Pisotón', 'Salta cuando tengas a alguien justo debajo de las botas. No gasta el doble salto y te devuelve una espuela.', 'Hay cabezas que son escalones.'],
    embestida: ['Embestida', 'Culatazo en mitad de un dash o con mucha carrera. Pega más cuanto más deprisa vayas.', 'La culata pesa lo mismo. Tú, corriendo, no.'],
    pogo:     ['Culatazo a plomo', 'En el aire, mantén {KeyS} y da un culatazo: rebotas en lo que haya debajo, sean cabezas o pinchos.', 'Con la culata por delante se puede caer sobre cualquier cosa.'],
    honda:    ['Honda', 'Suelta el lazo a medio camino con un salto. Te llevas toda la velocidad del tirón.', 'El lazo no hay por qué recogerlo hasta el final.'],
    contramarcha: ['Contramarcha', 'Dispara el fusil en mitad de un dash: el culatazo te devuelve por donde venías.', 'El fusil opina sobre la dirección en la que vas.'],
    palanca:  ['Palanca en marcha', 'Con carrera o derrapando, la carabina se amartilla sola casi al instante.', 'Una carabina se trabaja mejor sin parar de moverse.'],
    acopio:   ['Bala de rasante', 'Haz una rasante o un derrape con el revólver o la escopeta abiertos: el tirón asienta una bala fina.', 'Con el tambor abierto, el polvo del camino hace cosas raras.'],
    agarre:   ['Uñas', 'En el aire, empuja contra una pared y las botas se agarran un rato. Salta para despedirte de ella. La misma pared cansa.', 'Las paredes no son de fiar. Pero algo sujetan.'],
    recogida: ['Recogida', 'Si caes de muy alto, llega al suelo con {KeyS} y una dirección: ruedas en vez de clavarte, y sales con carrera.', 'De las caídas largas no se levanta uno. Se sale rodando.'],
    contra:   ['Contra', 'Da el culatazo justo cuando te llega un golpe marcado en ámbar. Lo paras en seco, y lo siguiente que le hagas a ése vale el doble.', 'El que pega primero enseña la mandíbula.'],
    devuelta: ['Devuelta limpia', 'Culatazo en el último instante contra una bala: vuelve más deprisa, más fuerte y busca a quien la mandó.', 'Hay balas con remite.'],
    carambola: ['Carambola', 'Las balas rebotan en el hierro, y en la piedra si les entran de refilón. Dale a alguien de rebote.', 'El camino recto lo está mirando todo el mundo.'],
    estampado: ['Estampado', 'Manda a alguien por los aires contra una pared, o contra otro. El segundo golpe lo pone la pared.', 'Los sitios estrechos también pegan.'],
    relevo:   ['Relevo', 'El arma que abre no es la que cierra: la carabina señala, el fusil abolla la chapa, el lazo levanta. Cambia y remata con otra.', 'Cuatro armas son una sola, si no te paras a pensar.'],
    barreno:  ['Salto de pólvora', 'Tus propias explosiones te lanzan sin hacerte daño. Clava un barreno y ponte encima.', 'Si vas a volar una cosa, vuela con ella.'],
  },
  told: {},
  known(id) { return Game.camp ? !!Camp.S.flags['mana:' + id] : !!this.told[id]; }, get got() { return Object.keys(this.LIST).filter(k => this.known(k)); },
  // Sale una maña: puntúa como estilo y, la primera vez, se anuncia
  did(id, pts = 10) {
    Game.style(id, pts); if (this.known(id)) return; if (Game.camp) { Camp.S.flags['mana:' + id] = true; Camp.dirty = true; } this.told[id] = true;
    UI.news('Maña nueva', this.LIST[id][0], Keys.text(this.LIST[id][1]));
  },
  pose(p, a, t) { p.trick = { a, t, max: t }; },
  reset(p) { p.dive = null; p.trick = null; p.slide = 0; p.wave = 0; p.bump = 0; p.wallN = 0; p.wallSide = 0; p.steer = 0; Soltura.reset(p); },
  sign(p, dir) { return Math.sign(p.vx) || dir || p.face; },

  tick(p, dt) {
    for (const k of ['wave', 'bump', 'steer', 'dashBuf', 'dashEnd', 'crash', 'ram', 'slideCd']) p[k] = Math.max(0, (p[k] || 0) - dt);
    if (!(p.whipT > 0)) p.whipDown = false; if (p.trick && (p.trick.t -= dt) <= 0) p.trick = null; if (p.ground) { p.wallN = 0; p.wallSide = 0; p.flowT = Math.max(0, (p.flowT || 0) - dt); } else p.flowT = CFG.moves.grace;
    // Estela: la inercia se ve
    const v = Math.abs(p.vx); if (v > CFG.moves.show && !p.dead && Math.random() < dt * (v - 200) * 0.12) { FX.add(p.x - Math.sign(p.vx) * 6, p.y - rnd(3, 24), -p.vx * 0.12, rnd(-14, 6), 0.26, pick([PAL.ember[2], PAL.ember[3], PAL.sand[3]]), 2, 0); }
  },
  // --- Dash ---
  dash(p, dx, dy, n) {
    const P = CFG.player, M = CFG.moves, s = Math.sign(dx), was = s && Math.sign(p.vx) === s ? Math.abs(p.vx) : 0; if (dy > 0 && dx && p.drop > 0 && p.y - p.dropY < 9 && p.y >= p.dropY) { p.y = p.dropY; p.drop = 0; }
    p.dashV = Math.min(M.cap, was); p.dashX = s; p.dashDown = dy > 0 && !!dx; p.vx = s * Math.min(M.cap, Math.max(Math.abs(dx / n) * P.dashSpeed, was)); p.vy = dy / n * P.dashSpeed * 0.85; if (dy > 0 && !dx) p.drop = P.dashTime; p.dive = null;
    if (p.bump > 0 && dx) { p.vx = s * Math.min(M.cap, P.dashSpeed + 40 + p.bumpK * 100); p.dashV = Math.abs(p.vx); p.bump = 0; this.did('estampida', 20); VFX.streaks(p.x, p.y - 8, s > 0 ? Math.PI : 0, 0.3, 9, 130, PAL.ember[3], 0.24); Sfx.play('rasante'); }
  },
  // Al acabar, un dash nunca te deja más lento de lo que ibas
  dashDone(p) { p.vx = Math.sign(p.vx) * Math.max(Math.abs(p.vx) * CFG.player.dashKeep, p.dashV || 0); p.vy *= 0.4; p.dashEnd = CFG.moves.late; },
  // Dash en diagonal que toca suelo: la bajada se vuelve carrera
  skim(p) {
    if (!p.dashDown || !p.ground) return; p.dashDown = false; p.wave = CFG.moves.window + Math.max(0, p.dashT); p.vx = p.dashX * Math.max(Math.abs(p.vx), CFG.player.dashSpeed); p.dashV = Math.max(p.dashV, 300); Sfx.play('derrape'); VFX.puff(p.x, p.y, 5, -p.dashX); this.seat(p);
  },
  // El tirón asienta una bala fina si el arma va abierta
  seat(p) { const g = p.gun; if (g.state !== 'open' || (g.kind !== 'revolver' && g.kind !== 'recortada')) return; let k = g.ch.indexOf(EMPTY); if (k < 0) k = g.ch.indexOf(SPENT); if (k < 0) return; g.ch[k] = FINE; g.idx = g.kind === 'revolver' ? k : g.idx; g.since = 0; g.emit('insert', { fine: true, chain: ++g.chain }); this.did('acopio', 14); },

  // --- Saltos. Devuelve true si el salto ya se ha gastado aquí ---
  jump(p, dir) {
    const P = CFG.player, M = CFG.moves, base = p.ground || p.coyote > 0, s = p.dashX || this.sign(p, dir), go = (vx, vy) => { p.vx = clamp(vx, -M.cap, M.cap); p.vy = vy; p.dashT = 0; p.dashEnd = 0; p.ground = false; p.coyote = 0; p.jumpBuf = 0; p.cut = true; p.slide = 0; };
    if (p.hook) { if (p.hook.t < 0.07) return true; const h = p.hook; p.hook = null; go(p.vx * 1.12, Math.min(p.vy, -P.jump * 0.8)); p.airJumps = Game.skills.jump ? 1 : 0; this.pose(p, 'boost', 0.3); Sfx.play('rasante'); VFX.streaks(p.x, p.y - 14, Math.atan2(-p.vy, -p.vx), 0.3, 7, 90, PAL.sand[4], 0.2, false); this.did('honda', 16); return true; }
    if (base && p.wave > 0) { go(s * Math.max(Math.abs(p.vx), P.dashSpeed) + s * M.wave, -P.jump * M.waveJump); p.wave = 0; p.dashes = Math.min(p.maxDash, p.dashes + M.refund); this.pose(p, 'wave', 0.36); Sfx.play('rasante'); VFX.streaks(p.x, p.y - 4, s > 0 ? Math.PI : 0, 0.22, 10, 140, PAL.sand[4], 0.24); VFX.puff(p.x, p.y, 7, -s); this.did('rasante', 14); return true; }
    if (base && p.bump > 0) { const k = p.bumpK; go(p.vx, -P.jump * (1.2 + k * 0.18)); p.bump = 0; p.cut = false; p.airJumps = Game.skills.jump ? 1 : 0; this.pose(p, 'boost', 0.34); Sfx.play('jump2'); VFX.jump(p, true); VFX.streaks(p.x, p.y, Math.PI / 2, 0.5, 8, 80, PAL.ember[3], 0.2); this.did('rebote', 16); return true; }
    if (!base) { const e = this.under(p); if (e) { go(p.vx, -P.jump * 0.96); p.dive = null; p.dashes = Math.min(p.maxDash, p.dashes + 1); p.airJumps = Math.max(p.airJumps, Game.skills.jump ? 1 : 0); this.pose(p, 'stomp', 0.28); e.damage(9, { dir: p.face, melee: true, x: e.x, y: e.y - e.h }); e.stun = Math.max(e.stun || 0, KINDS[e.kind].boss ? 0 : 0.45); Sfx.play('thud'); Game.freeze(0.04); VFX.burst(e.x, e.y - e.h, 18, [PAL.sand[4], PAL.bone[4]], 0.12, 8, 1.4); this.did('pisoton', 16); return true; } }
    if (!base && Soltura.jump(p, dir)) return true;
    if (!base && p.dashDown && p.dashT > 0 && this.floor(p, 30)) return true; // salto adelantado: espera a tocar tierra
    const dashed = p.dashT > 0 || p.dashEnd > 0; if (dashed && p.dashX && (base || p.airJumps > 0)) { // salto en mitad de un dash
      const v = Math.max(Math.abs(p.vx), CFG.player.dashSpeed * 0.94); if (!base) p.airJumps--; go(p.dashX * (v + (base ? M.flow : 0)), -P.jump * (base ? 1 : 0.94)); this.pose(p, 'boost', 0.3); VFX.jump(p, !base); Sfx.play(base ? 'jump' : 'jump2'); VFX.streaks(p.x, p.y - 12, p.dashX > 0 ? Math.PI : 0, 0.25, 6, 90, PAL.bone[4], 0.18, false); if (base) this.did('inercia', 8); return true;
    }
    if (base && p.slide > 0) { go(p.vx + s * 24, -P.jump); this.pose(p, 'boost', 0.26); VFX.jump(p, false); Sfx.play('jump'); return true; }
    return false;
  },
  floor(p, n) { for (let d = 1; d <= n; d += 5) for (const h of [-p.w / 2, p.w / 2]) if (World.solidPx(p.x + h, p.y + d) || World.isPlat(Math.floor((p.x + h) / T), Math.floor((p.y + d) / T))) return true; return false; },
  // Quién hay justo bajo las botas
  under(p, reach = 24) { return p.vy < -120 ? null : Game.enemies.find(e => !e.dead && !e.under && !e.asleep && !(e.rising > 0) && e.kind !== 'dummy' && !(KINDS[e.kind].ghost && !e.solid) && Math.abs(e.x - p.x) < e.w / 2 + 11 && p.y > e.y - e.h - reach && p.y < e.y - e.h * 0.45); },

  // --- Suelo: derrape ---
  ground(p, dir, dt) {
    const v = Math.abs(p.vx), M = CFG.moves, want = Input.held('KeyS', 'ArrowDown') && !p.drinking && !(p.still > 0) && !(p.roped > 0);
    if (!(p.slide > 0)) { if (!want || !p.ground || p.dashT > 0 || v < 140 || p.slideCd > 0) return false; p.slide = 0.01; p.slid = new Set(); p.vx = Math.sign(p.vx) * Math.max(v, M.slide); Sfx.play('derrape'); VFX.puff(p.x, p.y, 4, -Math.sign(p.vx)); this.seat(p); }
    if (!want || !p.ground || p.dashT > 0 || v < 90 || (dir && dir !== Math.sign(p.vx))) { p.slide = 0; p.slideCd = 0.35; return false; }
    p.slide += dt; if (p.slide > 0.12 && p.slide - dt <= 0.12) this.did('derrape', 6); p.vx = approach(p.vx, 0, (v > 380 ? M.slideDrag * 0.7 : M.slideDrag) * dt); if (!Entorno.on && Math.random() < dt * 40) FX.add(p.x - Math.sign(p.vx) * 5, p.y - 1, -p.vx * 0.2, rnd(-60, -10), 0.35, pick([PAL.sand[3], PAL.earth[4]]), 2, 160);
    for (const e of Game.enemies) if (!e.dead && !e.under && !e.asleep && !(e.rising > 0) && !p.slid.has(e) && Math.abs(e.x - p.x) < e.w / 2 + 11 && Math.abs(e.y - p.y) < 14) { p.slid.add(e); e.damage(8, { dir: Math.sign(p.vx), melee: true, x: e.x, y: e.y - 6 }); if (!KINDS[e.kind].heavy && !KINDS[e.kind].boss && e.kind !== 'dummy') { e.vx = Math.sign(p.vx) * 60; e.vy = -170; e.ground = false; e.stun = Math.max(e.stun || 0, 0.6); } p.inv = Math.max(p.inv, 0.12); Sfx.play('thud'); Game.freeze(0.03); Game.style('barrido', 10); }
    return true;
  },
  // Cuánto ocupa el cuerpo para una bala
  tall(p) { return p.slide > 0 ? 12 : p.h; },

  // --- Retroceso: aquí se cruzan las armas con las piernas ---
  recoil(p, a, W, { both, burst, up }) {
    const dx = Math.cos(a), dy = Math.sin(a), k = p.gun.kind, r = W.air * (both ? 1.5 : 1) * (up ? 1.5 : 1), side = Math.sign(dx);
    if (k === 'carabina' && p.gun.lever > 0 && (p.slide > 0 || Math.abs(p.vx) > 270)) { p.gun.lever = Math.min(p.gun.lever, 0.17); this.did('palanca', 6); }
    if (k === 'fusil' && p.dashT > 0 && Math.abs(dx) > 0.5 && p.dashX === side) { p.vx = -side * Math.max(Math.abs(p.vx) * 0.9, 380); p.vy = Math.min(p.vy, -190); p.dashT = 0; p.dashX = -side; p.ground = false; p.inv = Math.max(p.inv, 0.14); this.pose(p, 'back', 0.36); VFX.streaks(p.x, p.y - 14, side > 0 ? 0 : Math.PI, 0.3, 8, 110, PAL.ember[3], 0.2); this.did('contramarcha', 20); return; }
    if (p.ground && !(p.dashT > 0 && p.dashX)) { if (W.push > 1.5 && !burst) p.vx -= dx * (p.slide > 0 && side !== Math.sign(p.vx) ? r * 0.7 : 60); return; }
    if (!burst && Math.abs(dx) > 0.42 && dy < 0.86) { const w = this.wall(p, side); if (w) return this.kick(p, side, W, up); }
    if (k === 'recortada' && !burst && dy > 0.72 && !p.ground && p.vy > CFG.moves.diveAt) return this.dive(p, both);
    p.vx = clamp(p.vx - dx * r * 0.6, -CFG.moves.cap, CFG.moves.cap); if (dy > 0.3) p.vy = Math.min(p.vy, 40) - dy * r;
  },
  wall(p, side) { const x = p.x + side * p.w / 2; for (const h of [5, 14, 22]) for (let d = 1; d <= CFG.moves.wall; d += 3) if (World.solidPx(x + side * d, p.y - h)) return true; return false; },
  // Coz: disparar a la pared de al lado despide como un salto de pared
  kick(p, side, W, up) {
    const M = CFG.moves; p.wallN = p.wallSide === side ? p.wallN + 1 : 0; p.wallSide = side; const f = M.fade[Math.min(p.wallN, M.fade.length - 1)], in_ = p.crash > 0 ? p.crashV : 0;
    p.vx = -side * Math.min(M.cap, Math.max(M.kick + W.air * 0.35, in_ * 0.95)); if (f > 0) p.vy = Math.min(p.vy, -(M.kickUp + W.air * 0.22 * (up ? 1.4 : 1)) * f); p.dashT = 0; p.dashX = -side; p.dashEnd = 0; p.dive = null; p.cut = false; p.steer = 0.16; p.steerX = side; p.dashes = Math.min(p.maxDash, p.dashes + (p.wallN ? 0 : 0.5)); this.pose(p, 'kick', 0.34); p.trick.side = side;
    const x = p.x + side * 9, y = p.y - 13; Sfx.play('coz'); Game.shake(3); VFX.burst(x, y, 24, [PAL.sand[4], PAL.bone[4]], 0.13, 9); VFX.puff(x, y, 6, -side); VFX.streaks(x, y, side > 0 ? Math.PI : 0, 0.7, 7, 80, PAL.ember[3], 0.18); Scenery.splat((x + side * 3) * A, y * A, 10, PAL.ink); this.did('coz', 14);
  },
  // Plomada: escopeta hacia abajo mientras se cae
  dive(p, both) {
    const n = p.dive ? p.dive.n + 1 : both ? 2 : 1; p.dive = { y: p.dive ? p.dive.y : p.y, n, t: 0 }; p.vy = Math.max(p.vy, CFG.moves.diveV * (n > 1 ? 1.12 : 1)); p.vx *= 0.45; p.dashT = 0; p.dashV = 0; p.cut = false; Sfx.play('plomada'); VFX.streaks(p.x, p.y - 16, -Math.PI / 2, 0.35, 9, 110, PAL.bone[4], 0.22, false);
  },
  diving(p, dt) {
    const d = p.dive; d.t += dt; p.vy = Math.min(CFG.moves.diveMax, p.vy + 1800 * dt); if (Input.held('KeyS', 'ArrowDown')) p.drop = Math.max(p.drop, 0.04); if (Math.random() < dt * 70) FX.add(p.x + rnd(-7, 7), p.y - rnd(0, 20), 0, -rnd(80, 200), 0.22, pick([PAL.ember[3], PAL.bone[4]]), 2, 0);
    const e = Game.enemies.find(e => !e.dead && !e.under && !e.asleep && !(e.rising > 0) && !(KINDS[e.kind].ghost && !e.solid) && Math.abs(e.x - p.x) < e.w / 2 + 9 && p.y > e.y - e.h - 4 && p.y - p.h < e.y); if (e) this.slam(p, e);
  },
  slam(p, on) {
    const d = p.dive, h = p.y - d.y, k = clamp(h / 170, 0, 1), rad = 38 + k * 26 + (d.n > 1 ? 10 : 0), x = p.x, y = p.y; p.dive = null; p.bump = 0.24; p.bumpK = k; p.inv = Math.max(p.inv, 0.16); p.vx *= 0.5; this.pose(p, 'slam', 0.26); let dmg = (24 + k * 34) * (d.n > 1 ? 1.45 : 1) * (Game.camp ? 1 + (Camp.S.temple || 0) * TEMPLE.dmg : 1);
    for (const e of Game.enemies) if (!e.dead && !e.under && !e.asleep && !(e.rising > 0) && Math.hypot(e.x - x, (e.y - y) * 1.3) < rad + e.w / 2) { e.damage(e === on ? dmg * 1.3 : dmg, { dir: e.x < x ? -1 : 1, blast: true, x: e.x, y: e.y - 8 }); if (!e.dead && !KINDS[e.kind].heavy && !KINDS[e.kind].boss && e.kind !== 'dummy') { e.vy = -190 - k * 90; e.vx = (Math.sign(e.x - x) || 1) * 90; e.ground = false; e.stun = Math.max(e.stun || 0, 0.7); } }
    for (const b of World.barrels || []) if (b.on && !b.fuse && Math.hypot(b.x - x, b.y - y) < rad) b.fuse = 0.12; if (Game.camp) Camp.blastTiles(x, y + 6, rad * 0.6);
    if (on) { p.vy = -250; p.ground = false; } Sfx.play('porrazo'); Game.shake(4 + k * 4); Game.freeze(0.04 + k * 0.03); VFX.quake(x, y, rad, k); this.did('plomada', 18);
  },
  // Una explosión propia empuja
  blown(x, y, rad, mine) { const p = Game.player, dx = p.x - x, dy = p.y - 13 - y, d = Math.hypot(dx, dy) || 1; if (p.dead || d > rad * 1.15) return; const f = 470 * (1 - d / rad * 0.4); p.vx = clamp(p.vx + dx / d * f * 0.8, -CFG.moves.cap, CFG.moves.cap); p.vy = Math.min(p.vy, 0) + Math.min(-150, dy / d * f); p.ground = false; p.dive = null; p.cut = false; this.pose(p, 'boost', 0.4); if (mine) this.did('barreno', 20); },

  // --- Culatazo ---
  whip(p, dir) {
    const v = Math.abs(p.vx); if (!p.ground && Input.held('KeyS', 'ArrowDown') && p.dashT <= 0) { p.whipDown = true; return; }
    if (p.dashT > 0 || v > 300) { p.ram = 0.2; p.ramK = 1 + clamp((v - 180) / 330, 0.25, 1.3); p.whipT = 0.18; if (p.dashT > 0 && p.dashX) p.whipDir = p.dashX; else p.whipDir = Math.sign(p.vx); this.pose(p, 'ram', 0.26); VFX.streaks(p.x + p.whipDir * 12, p.y - 14, p.whipDir > 0 ? Math.PI : 0, 0.3, 6, 80, PAL.bone[4], 0.16, false); }
  },
  rammed(p, e) { this.did('embestida', 16); p.dashes = Math.min(p.maxDash, p.dashes + 0.5); if (!e.dead && !KINDS[e.kind].heavy && !KINDS[e.kind].boss && e.kind !== 'dummy') { e.vx = p.whipDir * 330; e.vy = -190; e.ground = false; e.stun = Math.max(e.stun || 0, 0.6); } Game.shake(5); VFX.streaks(e.x, e.y - e.h / 2, p.whipDir > 0 ? 0 : Math.PI, 0.5, 8, 110, PAL.ember[3], 0.2); },
  bounce(p) { p.vy = -CFG.player.jump * 0.92; p.cut = false; p.ground = false; p.dive = null; p.airJumps = Math.max(p.airJumps, Game.skills.jump ? 1 : 0); p.whipDown = false; p.whipT = 0; this.pose(p, 'stomp', 0.24); this.did('pogo', 12); },

  // --- Comodidad: esquinas que no frenan ---
  corners(p, dt) {
    const hw = p.w / 2, W = World; if (p.vy < 0 && !p.hook) { const y = p.y + p.vy * dt; if (W.boxHits(p.x - hw, y - p.h, p.x + hw, p.y - 0.01) && !W.boxHits(p.x - hw, p.y - p.h + 0.01, p.x + hw, p.y - 0.01)) for (let n = 1; n <= CFG.moves.nudge; n++) for (const s of p.vx < 0 ? [-1, 1] : [1, -1]) if (!W.boxHits(p.x + s * n - hw, y - p.h, p.x + s * n + hw, p.y - 0.01)) { p.x += s * n; return; } }
    if (p.vx && (p.dashT > 0 || Math.abs(p.vx) > 240)) { const x = p.x + p.vx * dt; if (W.boxHits(x - hw, p.y - p.h + 0.01, x + hw, p.y - 0.01)) { p.crash = 0.14; p.crashV = Math.abs(p.vx); if (!p.ground || p.dashT > 0) for (let n = 1; n <= CFG.moves.step; n++) if (!W.boxHits(x - hw, p.y - n - p.h, x + hw, p.y - n - 0.01) && !W.boxHits(p.x - hw, p.y - n - p.h, p.x + hw, p.y - n - 0.01)) { p.y -= n; if (p.vy > 0) p.vy = 0; return; } } }
  },
  // La lista, para la alforja
  view() { return el('ul', 'mods manas', ...Object.entries(this.LIST).map(([k, [n, how, hint]]) => { const on = this.known(k); return el('li', on ? 'on' : '', Icons.el(on ? 'bota' : 'candado', on ? 'bronce' : 'gris'), el('span', '', el('b', '', on ? n : 'Sin descubrir'), on ? Keys.text(how) : hint)); })); },
};
