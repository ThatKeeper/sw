// MODO ASISTIDO. Mitad Celeste (ritmo, dashes, saltos, invencible), mitad Dead Cells (daño, trampas, ventanas, levantarse).
// Opts le entrega los valores; el resto del juego pregunta aquí. Apagado, cada pregunta responde lo mismo que si esto no existiera.
const Asist = {
  on: false, v: {}, used: 0, aimT: 0,
  NOTE: 'Este juego está hecho para que cueste. Si te cuesta de más, o solo quieres saber cómo acaba, aquí mandas tú: enciéndelo, apágalo y retócalo cuando quieras, también en mitad de una pelea. La historia y los finales son los mismos, y nadie lleva la cuenta.',
  HEAD: { xv: 'El ritmo', xd: 'Los golpes', xr: 'Las armas', xf: 'El viaje' },
  LIST: [ // Filas de Opts. La primera es el interruptor general: sin ella las demás no hacen nada
    ['xo', 'asist', 'Modo asistido', 'on', false, 'asist', 'Pone en marcha lo que elijas aquí abajo. Vale para todas tus partidas.'],
    ['xv', 'asist', 'Velocidad del juego', 'sel', 1, [[1, '100 %'], [0.9, '90 %'], [0.8, '80 %'], [0.7, '70 %'], [0.6, '60 %'], [0.5, '50 %']], 'Todo va más despacio, tú también. Hay más tiempo para leer lo que viene.'],
    ['xe', 'asist', 'Velocidad de los enemigos', 'sel', 1, [[1, '100 %'], [0.85, '85 %'], [0.7, '70 %'], [0.55, '55 %']], 'Solo ellos y sus balas. Tú te mueves como siempre.'],
    ['xs', 'asist', 'Dashes', 'sel', 0, [[0, 'Los que tengas'], [1, 'Siempre dos'], [2, 'Sin límite']]],
    ['xt', 'asist', 'Parar el tiempo al apuntar el dash', 'on', false, 'asist-xt', 'Mantén el dash para detenerlo todo y elegir la dirección. Suéltalo para salir.'],
    ['xj', 'asist', 'Saltos sin límite en el aire', 'on', false, 'asist-xj', 'Llega a sitios antes de tiempo. Si te quedas encerrado, desde la pausa se vuelve a la última vela.'],
    ['xd', 'asist', 'Daño que recibes', 'sel', 1, [[1, '100 %'], [0.8, '80 %'], [0.6, '60 %'], [0.4, '40 %'], [0.2, '20 %']], 'De los enemigos y de sus balas.'],
    ['xp', 'asist', 'Daño de las trampas', 'sel', 1, [[1, '100 %'], [0.5, '50 %'], [0, 'Ninguno']], 'Púas, prensas, gas, ácido e inundaciones. Las púas te devuelven atrás igual.'],
    ['xh', 'asist', 'Salud de los enemigos', 'sel', 1, [[1, '100 %'], [0.75, '75 %'], [0.5, '50 %'], [0.25, '25 %']], 'Los jefes también.'],
    ['xc', 'asist', 'Levantarse al caer', 'sel', 0, [[0, 'Nunca'], [1, 'Una vez'], [3, 'Tres veces'], [99, 'Siempre']], 'Sigues donde estabas con media salud. La cuenta empieza de nuevo en cada vela y en cada oleada.'],
    ['xi', 'asist', 'Invencible', 'on', false, 'asist-xi', 'Nada te hace daño. Ni las púas.'],
    ['xr', 'asist', 'Bala fina al recargar', 'sel', 0, [[0, 'Con buen pulso'], [1, 'Franja más ancha'], [2, 'Siempre']], 'Con «Siempre» tampoco se te cae ninguna.'],
    ['xw', 'asist', 'Devolver balas con más margen', 'on', false, 'asist-xw', 'El culatazo las desvía durante más tiempo y desde más lejos.'],
    ['xa', 'asist', 'El arma busca al enemigo', 'on', false, 'asist-xa', 'Basta con apuntar hacia su lado.'],
    ['xf', 'asist', 'Petaca sin fondo', 'on', false, 'asist-xf', 'Beber no la gasta.'],
    ['xm', 'asist', 'Mapa completo', 'on', false, 'asist-xm', 'Enseña todas las salas, hayas pasado o no.'],
  ],
  // --- Lo que pregunta el juego ---
  get speed() { return this.on ? this.v.xv : 1; }, get slow() { return this.on ? this.v.xe : 1; }, get god() { return this.on && this.v.xi; }, get wide() { return this.on && this.v.xw; }, get seek() { return this.on && this.v.xa; }, get flask() { return this.on && this.v.xf; }, get map() { return this.on && this.v.xm; }, get jumps() { return this.on && this.v.xj; },
  get dash() { return this.on ? this.v.xs : 0; }, get lives() { return this.on ? this.v.xc : 0; },
  wound(n, trap) { const k = this.on ? trap ? this.v.xp : this.v.xd : 1; return k === 1 ? n : Math.ceil(n * k); },
  bite(n) { return this.on ? n / this.v.xh : n; }, // en vez de quitarles salud, tus golpes cuentan más: vale igual para los que ya están heridos
  // --- Opciones ---
  apply(o) {
    this.on = o.xo; for (const r of this.LIST) this.v[r[0]] = o[r[0]]; CFG.gun.slack = this.on && o.xr === 1 ? 0.17 : 0; CFG.gun.sure = this.on && o.xr === 2;
    for (const r of this.LIST) if (r[0] !== 'xo') { const q = $(Opts.id(r)); q.disabled = !o.xo; q.closest('.opt').classList.toggle('off', !o.xo); }
  },
  lay(f) { f.prepend(el('p', 'dim asistnote', this.NOTE)); for (const k in this.HEAD) $of(f, Opts.id(Opts.row(k))).before(el('h4', '', this.HEAD[k])); },
  // Las partidas viejas guardaban «Recibir menos daño» cada una por su lado. Ahora es una fila de esta tabla
  adopt(S) { if (!S.easy) return; S.easy = false; if (!this.on) { for (const r of this.LIST) { const q = $(Opts.id(r)); if (r[3] === 'on') q.checked = r[4]; else q.value = r[4]; } $('asist').checked = true; } if (this.v.xd > 0.6 || !this.on) $(Opts.id(Opts.row('xd'))).value = 0.6; Opts.apply(); Opts.save(); UI.news('Modo asistido', 'Recibir menos daño ha cambiado de sitio', 'Sigue encendido. Ahora está en Opciones, en «Asistido», con más cosas'); },
  // --- En marcha ---
  fresh() { this.used = 0; },
  rise(p) { // caer y seguir
    if (this.used >= this.lives) return false; this.used++; const left = this.lives - this.used; p.hp = Math.ceil(p.maxHp / 2); p.inv = 2.4; p.vy = -190; Game.slow = 0.7; Sfx.play('bell'); Sfx.play('learn'); VFX.ringOut(p.x, p.y - 14, 60, PAL.ember[3]); VFX.concentrate(p.x, p.y - 14, 0.4, PAL.ember[1]);
    for (const b of Game.shots) if (!b.mine && Math.hypot(b.x - p.x, b.y - p.y) < 90) b.life = 0;
    const till = Game.camp ? 'hasta la próxima vela' : 'en esta oleada'; Game.toast('Arriba', this.lives > 9 ? 'Todavía no' : left ? `Te ${left > 1 ? 'quedan ' + left : 'queda una'} más ${till}` : 'La próxima va en serio'); return true;
  },
  // Devuelve true mientras el mundo espera a que elijas hacia dónde
  hold(dt) {
    const p = Game.player, I = Input, key = ['ShiftLeft', 'ShiftRight'].find(c => I.hit[c] && I.down[c]);
    if (!this.on || !this.v.xt || !key || p.dead || Eye.on || Wheel.on || p.dashes < 1 || p.dashT > 0 || p.roped > 0 || p.duel > 0 || p.still > 0) { this.aimT = 0; return false; }
    this.aimT += dt; if (this.aimT > 1.4) { this.aimT = 0; return false; }
    for (const c of ['KeyW', 'ArrowUp', 'KeyS', 'ArrowDown']) I.hit[c] = false; // con el tiempo parado sirven para apuntar, no para saltar al soltar
    return true;
  },
  draw(g, cam) { // la flecha del dash
    if (!(this.aimT > 0)) return; const p = Game.player, I = Input; let dx = I.held('KeyD', 'ArrowRight') - I.held('KeyA', 'ArrowLeft'), dy = I.held('KeyS', 'ArrowDown') - I.held('KeyW', 'ArrowUp'); if (!dx && !dy) dx = p.face; const n = Math.hypot(dx, dy); dx /= n; dy /= n;
    const x = p.x * A - cam.x, y = (p.y - 14) * A - cam.y, r0 = 20 * A, r1 = 46 * A, k = 7 * A; for (const [c, w] of [[PAL.ink, 7], [PAL.ember[3], 3]]) { const e = w > 4 ? 3 : 0; L(g, x + dx * r0, y + dy * r0, x + dx * r1, y + dy * r1, w, c); P(g, c, [x + dx * (r1 + k + e * 2), y + dy * (r1 + k + e * 2), x + dx * (r1 - e) - dy * (k + e), y + dy * (r1 - e) + dx * (k + e), x + dx * (r1 - e) + dy * (k + e), y + dy * (r1 - e) - dx * (k + e)]); }
  },
};
const $of = (f, id) => f.querySelector('#' + id).closest('.opt');
