// SOLTURA. Lo que hay entre maña y maña: agarrarse a una pared, encajar una caída, notar el suelo que se pisa y no perder ninguna pulsación.
// No sustituye a js/manas.js: la coz sigue saltando más y más lejos, y las dos comparten el mismo cansancio (Feats: wallN), así que
// con una sola pared nunca se llega más arriba que antes.
const Soltura = {
  // Agarre del suelo según lo que es (Camp.floor: 0 tierra, 1 tablas, 2 piedra lisa, 3 hierro): [arranque, frenada] en seco y mojado
  SUELO: [[[1, 1], [0.88, 0.8]], [[1, 1], [0.95, 0.78]], [[1, 0.92], [0.92, 0.55]], [[1, 0.86], [0.92, 0.5]]],
  suelo(p) { const f = Game.camp ? Camp.floor : 0, wet = Game.camp && Cielo.wet ? 1 : 0; return (this.SUELO[f] || this.SUELO[0])[p.onPlat && f === 0 ? 0 : wet]; },
  reset(p) { p.agarre = 0; p.agarreT = 0; p.fatiga = 0; p.pared = 0; p.paredT = 0; p.alto = p.y; p.pesado = 0; p.qgolpe = p.qtiro = p.qlazo = 0; },

  // Antes de la gravedad: ¿hay pared a mano y se está empujando contra ella?
  tick(p, dir, dt) {
    p.paredT = Math.max(0, (p.paredT || 0) - dt); p.pesado = Math.max(0, (p.pesado || 0) - dt); for (const k of ['qgolpe', 'qtiro', 'qlazo']) p[k] = Math.max(0, p[k] - dt);
    if (p.ground) { p.fatiga = 0; p.agarre = 0; p.alto = p.y; p.paredT = 0; return; } p.alto = Math.min(p.alto ?? p.y, p.y); if (p.dive || p.hook || p.whipDown) p.alto = p.y;
    const free = p.dashT <= 0 && !p.dive && !p.hook && !p.drinking && !(p.hurtT > 0) && !(p.roped > 0), s = dir && free && !(p.steer > 0 && dir === p.steerX) && this.toca(p, dir) ? dir : 0;
    if (s) { if (p.pared !== s) p.fatiga = 0; p.pared = s; p.paredT = 0.1; }
    const M = CFG.moves, was = p.agarre; p.agarre = s && p.vy > 20 && p.fatiga < M.gripTime && !Input.held('KeyS', 'ArrowDown') ? s : 0;
    if (!p.agarre) return; p.fatiga += Velada.es('cafe') ? dt / 2 : dt; p.alto = p.y; const top = M.grip + (M.gripSlip - M.grip) * Math.max(0, p.fatiga / M.gripTime - 0.45) / 0.55; if (p.vy > top) p.vy = approach(p.vy, top, 2600 * dt); // se empieza agarrado y se acaba resbalando
    if (!was) { Sfx.play('derrape'); this.did('agarre', 4); } if (Math.random() < dt * 22) FX.add(p.x + s * (p.w / 2 + 1), p.y - rnd(2, 20), -s * rnd(5, 30), rnd(-30, 20), 0.4, pick([PAL.sand[3], PAL.earth[4], PAL.bone[2]]), 2, 160);
  },
  toca(p, s) { const x = p.x + s * (p.w / 2 + 2); return World.solidPx(x, p.y - 6) && World.solidPx(x, p.y - 18); },
  did(id, pts) { Feats.did(id, pts); },
  // Apoyo: saltar desde la pared. Con el doble salto en la recámara y empujando contra ella manda el doble salto, como siempre
  jump(p, dir) {
    if (!(p.paredT > 0) || p.dashT > 0 || p.dive || p.hook) return false; const M = CFG.moves, s = p.pared, into = dir === s; if (into && p.airJumps > 0) return false;
    p.wallN = p.wallSide === s ? p.wallN + 1 : 0; p.wallSide = s; const f = M.fade[Math.min(p.wallN, M.fade.length - 1)]; if (f <= 0) return false;
    p.vx = -s * (into ? M.apoyoIn : M.apoyo); p.vy = -M.apoyoUp * f; p.steer = into ? 0.11 : 0.15; p.steerX = s; p.paredT = 0; p.agarre = 0; p.jumpBuf = 0; p.coyote = 0; p.ground = false; p.cut = true; p.fatiga = 0; Feats.pose(p, 'kick', 0.24); p.trick.side = s;
    Sfx.play('jump'); VFX.puff(p.x + s * 6, p.y - 8, 5, -s); VFX.streaks(p.x + s * 6, p.y - 8, s > 0 ? Math.PI : 0, 0.5, 4, 50, PAL.sand[4], 0.14, false); return true;
  },
  // Al tocar suelo: cuenta lo que se ha caído, no lo deprisa que se llega (la caída tiene tope)
  land(p, dir) {
    const M = CFG.moves, h = p.y - (p.alto ?? p.y); p.alto = p.y; if (h < M.hardFall || p.bump > 0 || p.wave > 0 || p.dashT > 0) return false;
    if (Input.held('KeyS', 'ArrowDown') && (dir || Math.abs(p.vx) > 60)) { // recogida: rodar convierte la caída en carrera
      const s = dir || Math.sign(p.vx); p.vx = s * Math.max(Math.abs(p.vx), M.slide + Math.min(120, (h - M.hardFall) * 0.6)); p.slideCd = 0; p.inv = Math.max(p.inv, 0.14); p.spin = 0.75; Sfx.play('derrape'); VFX.puff(p.x, p.y, 8, -s); this.did('recogida', 12); return true;
    }
    if (Velada.es('cuero')) return false; p.pesado = M.hardTime; p.vx *= 0.35; Sfx.play('pisada'); Game.shake(2.5); VFX.quake(p.x, p.y, 20, 0.15); Render.v.land = 0.2; if (Game.camp) Sentidos.ruido(p.x, p.y, 150, 'golpe'); return true;
  },
  // Encajando un porrazo se arranca despacio, pero cualquier maña lo corta
  get torpe() { return Game.player.pesado > 0 ? 0.3 : 1; },
  // Pulsaciones adelantadas: el culatazo mientras vuelve el brazo, el tiro mientras se cambia de arma, el lazo mientras se recoge
  apunta(p, k) { p['q' + k] = CFG.moves.buffer; },
  toma(p, k) { if (!(p['q' + k] > 0)) return false; p['q' + k] = 0; return true; },
};
