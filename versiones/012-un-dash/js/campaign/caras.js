// SALAS DE MAÑA. Lo que recuerdan las piernas cuando Sexto se duerme junto a la vela: ocho sitios que no están en ningún mapa, cada uno
// hecho alrededor de una sola maña. Al tocar un pincho se empieza otra vez, al instante. Al final hay un cilindro de fonógrafo con una canción.
// Cada sala: need = lo que hay que llevar; oro = tiempo que da la espuela de oro; tema = la canción del cilindro. ops, como en js/rooms.js
const CARAS = [
  { id: 'cara_inercia', name: 'La zancada', mana: 'inercia', biome: 'cueva', zone: 'polvo', w: 3, h: 1, need: '', oro: 9, tema: 'polvo', at: [5, 15], meta: [92, 15], hint: 'Dash y, a mitad, salto. No lo dejes acabar.',
    ops: 'S 14 15 28;S 38 15 54;R 66 12 67 14;S 68 15 87;P 76 11 78', d: 'bones 34 15;lantern 9 15;lantern 63 15', txt: 'Había una zanja en Medina que solo saltaban los perros y tú.' },
  { id: 'cara_rasante', name: 'A ras de tierra', mana: 'rasante', biome: 'entranas', zone: 'entranas', w: 3, h: 1, need: '', oro: 7, tema: 'entranas', at: [4, 15], meta: [92, 15], hint: 'Dash en diagonal contra el suelo y salto al rozarlo. El techo no perdona otra cosa.',
    ops: 'R 10 2 88 10;S 17 15 29;S 36 15 49;S 56 15 69;S 75 15 87', d: 'rail 4 15;lantern 32 15;lantern 53 15;lantern 72 15', txt: 'La galería baja. Quien levantaba la cabeza volvía con menos cabeza.' },
  { id: 'cara_coz', name: 'La pared contesta', mana: 'coz', biome: 'fundicion', zone: 'entranas', w: 1, h: 3, need: '', oro: 14, tema: 'fundicion', at: [5, 51], meta: [6, 15], hint: 'En el aire, pegado a una pared, dispárale. Luego, a la de enfrente. Recarga en el rellano.',
    ops: 'R 2 2 29 50;A 2 45 19 50;A 15 30 19 44;A 15 25 27 29;A 23 13 27 24;A 4 9 27 14;S 12 51 19;S 23 30 27;S 11 15 17', d: 'gear 7 48;lantern 4 51', txt: 'Un tiro de chimenea. La única salida es convencer a las paredes.' },
  { id: 'cara_cuchillos', name: 'Andar sobre cuchillos', mana: 'pogo', biome: 'catacumba', zone: 'consagrada', w: 3, h: 1, need: '', oro: 10, tema: 'catacumba', at: [5, 15], meta: [92, 15], hint: 'En el aire, abajo y culatazo: los pinchos también sirven de escalón.',
    ops: 'S 10 15 88;R 24 2 27 8;R 33 13 34 17;R 45 2 47 9;R 54 11 55 17;R 66 2 72 9;R 80 12 80 17', d: 'candles 6 15;candles 92 15', txt: 'Las monjas lo llamaban penitencia. Los niños del Turno lo llamaban jugar.' },
  { id: 'cara_plomada', name: 'Ancla y muelle', mana: 'rebote', biome: 'polvorin', zone: 'polvo', w: 3, h: 2, need: 'w_recortada&h_salto', oro: 12, tema: 'polvorin', at: [5, 16], meta: [90, 14], hint: 'Escopeta hacia abajo mientras caes. Al clavarte, salta.',
    ops: 'R 2 16 9 32;R 24 23 26 32;R 42 20 44 32;R 42 2 44 12;R 62 17 64 32;R 62 2 64 9;R 82 14 93 32;S 27 33 30;S 38 33 41;S 45 33 49;S 57 33 61;S 65 33 69;S 77 33 81', d: 'keg 14 33;keg 34 33;lantern 53 33;lantern 73 33', txt: 'Todo lo que cae fuerte quiere volver a subir. Lo decía Fausto antes de caer.' },
  { id: 'cara_lazo', name: 'Hilo de araña', mana: 'honda', biome: 'reloj', zone: 'consagrada', w: 3, h: 2, need: 'h_lazo&h_salto', oro: 11, tema: 'reloj', at: [5, 22], meta: [91, 20], hint: 'Lánzate con el lazo y suéltalo con un salto antes de llegar.',
    ops: 'R 2 22 8 32;S 9 33 87;H 17 15;H 28 13;R 34 2 36 14;R 34 24 36 32;H 42 19;H 53 12;R 60 2 62 11;R 60 22 62 32;H 68 16;H 78 12;R 88 20 93 32', d: 'gear 20 6;gear 48 7;clock 5 20', txt: 'Lucía cruzaba el barranco del Bermejo así, por no dar la vuelta. No lo contó nunca. Tú la veías.' },
  { id: 'cara_prensas', name: 'El martillo de las tres', mana: 'derrape', biome: 'linea', zone: 'linea', w: 3, h: 1, need: '', oro: 8.5, tema: 'linea', at: [4, 15], meta: [92, 15], hint: 'Cuando tiemblan, ya es tarde. Cuando suben, es tuya.',
    ops: 'R 8 2 90 8;V 14 3 9 15 2.2 0;V 21 3 9 15 2.2 0.5;V 28 3 9 15 2.2 1;S 33 15 41;V 36 3 9 15 2.2 0.3;S 47 15 58;R 52 13 53 17;V 51 4 9 13 2.2 1.1;V 63 3 9 15 1.8 0;V 67 3 9 15 1.8 0.35;V 71 3 9 15 1.8 0.7;V 75 3 9 15 1.8 1.05;S 80 15 87', d: 'rail 4 15;lantern 45 15;lantern 60 15', txt: 'La Línea Muerta no para. Se aprende a pasar entre un golpe y el siguiente.' },
  { id: 'cara_sexto', name: 'El que no se quedó abajo', mana: 'todas', biome: 'direccion', zone: 'direccion', w: 4, h: 2, need: 'w_recortada&h_salto&h_lazo', last: true, oro: 20, tema: 'escondite', at: [5, 33], meta: [122, 12], hint: 'Todo lo que sabes, una vez cada cosa.',
    ops: 'S 14 33 31;R 36 25 38 32;S 39 33 57;R 45 24 46 32;H 52 20;R 58 21 62 32;R 58 2 62 14;S 63 33 90;H 70 15;H 82 14;R 91 22 95 32;R 94 2 96 15;S 96 33 103;R 104 16 106 32;R 104 2 106 10;S 107 33 116;R 117 12 125 32', d: 'lantern 9 33;lantern 34 33;lantern 60 21;lantern 93 22', txt: 'Una plaza en la carreta, quince pasos hasta la puerta y nadie detrás. Esta vez, corre.' },
];
const Caras = {
  get got() { return CARAS.filter(c => Camp.S && Camp.S.flags['cinta:' + c.id]); }, get(id) { return CARAS.find(c => c.id === id); }, key: c => 't:cara:' + c.id,
  shut(c) { if (c.last && this.got.length < 7) return `Antes, las otras siete. Llevas ${this.got.length}`; if (!c.need || Camp.has(c.need)) return ''; return 'Te falta ' + c.need.split('&').filter(k => !Camp.one(k)).map(k => ITEMS[k].name.toLowerCase()).join(' y '); },
  start(id) {
    const c = this.get(id); ROOMS[id] = { ex: '', foes: '', inside: true, trial: true, ...c, obj: `meta m_${id} ${c.meta[0]} ${c.meta[1]}` };
    Trial.open({ kind: 'cara', id, sel: id, name: c.name, c, hold: true, back: 'caras', begin: () => { Camp.load(id, { x: c.at[0] * T + 8, y: c.at[1] * T }); Camp.trans = { out: false, t: 0.3 }; UI.say(c.hint); }, lost: () => this.fall(), label: () => Trial.time(Trial.on.t) + (Trial.on.falls ? `    ${Trial.on.falls} ${Trial.on.falls === 1 ? 'caída' : 'caídas'}` : '') });
  },
  // Vuelta al principio, sin fundidos ni sermones
  fall() { const o = Trial.on, p = Game.player, c = o.c; o.falls++; o.t = 0; o.hold = true; VFX.puff(p.x, p.y, 6); this.place(p, c); p.inv = 0.4; Perfil.add('caidas'); Camp.trans = { out: false, t: 0.14 }; VFX.puff(p.x, p.y, 5); Game.snapCam(); },
  place(p, c) { p.dead = false; p.hp = p.maxHp; p.x = c.at[0] * T + 8; p.y = c.at[1] * T; p.vx = p.vy = 0; p.hook = null; p.rope = null; p.dashT = p.dashBuf = p.jumpBuf = p.still = p.hurtT = p.lassoCd = p.whipCd = p.whipT = 0; p.dashes = p.maxDash; p.ground = true; Feats.reset(p); Game.shots = []; for (const g of Object.values(p.guns)) { g.refill(); if (g.state === 'open') g.slam(); } Eye.v = Eye.max; },
  tick(p) { // el reloj arranca con el primer paso y se para al tocar el cilindro
    const o = Trial.on; if (o.done) return; if (o.hold && (Math.abs(p.vx) > 5 || !p.ground)) o.hold = false; const c = o.c; if (Math.abs(p.x - c.meta[0] * T - 8) < 16 && Math.abs(p.y - 12 - (c.meta[1] * T - 14)) < 26) this.win();
  },
  win() {
    const o = Trial.on, c = o.c, t = o.t, k = this.key(c), was = Perfil.n(k), best = !was || t < was, falls = o.falls; o.done = o.hold = true; Game.player.still = 2; Game.slow = 0.7; Sfx.play('learn'); Sfx.play('bell'); VFX.concentrate(Game.player.x, Game.player.y - 14, 0.5, PAL.ember[1]); Perfil.mark(k, t); Perfil.save(); Logros.did('cara', { id: c.id, t, falls, oro: t <= c.oro });
    Game.later(1.1, () => Trial.close({ win: true, t, best, was, falls, oro: t <= c.oro, prize: () => { const f = 'cinta:' + c.id; if (Camp.one(f)) return; Camp.S.flags[f] = true; Camp.S.souls += c.last ? 80 : 20; this.paid = c.last ? 80 : 20; if (c.last) Camp.S.flags['panuelo:blanco'] = true; } }));
  },
  // El cilindro suena junto al fuego hasta que se quita o te levantas
  spin(c) { this.now = this.now === c.id ? null : c.id; const r = Camp.room; if (this.now) Sfx.scene({ ...BIOME[r.biome], theme: c.tema, raw: true }); else Sfx.scene(r); Logros.did('cilindro', c.id); },
  // Lo que recuerda la almohada: la sala a lápiz, sin decir cómo se hace
  sketch(c) {
    const k = c.w * 32 > 100 ? 2 : 3, [cv, g] = mkCanvas(c.w * 32 * k, c.h * 18 * k); R(g, 0, 0, cv.width, cv.height, '#1b1226'); const floor = c.h * 18 - 3; R(g, 0, floor * k, cv.width, 3 * k, '#4c3a66');
    for (const q of Rooms.parse(c.ops)) { const o = q[0], [a, b, x, y] = q.slice(1).map(Number); if (o === 'R') R(g, a * k, b * k, (x - a + 1) * k, (y - b + 1) * k, '#4c3a66'); else if (o === 'A') R(g, a * k, b * k, (x - a + 1) * k, (y - b + 1) * k, '#1b1226'); else if (o === 'P') R(g, a * k, b * k, (x - a + 1) * k, 1, '#8a74ad'); else if (o === 'S') for (let i = a; i <= x; i++) P(g, '#e4d4a8', [i * k, b * k, i * k + k / 2, b * k - k, i * k + k, b * k]); else if (o === 'H') D(g, a * k, b * k, k, '#ffb93e'); else if (o === 'V') R(g, a * k, x * k, b * k, 3 * k, '#a81d2a'); }
    D(g, c.at[0] * k, c.at[1] * k - k, k, '#e0384a'); D(g, c.meta[0] * k, c.meta[1] * k - k, k, '#ffb93e'); return Kit.frame(cv, 'plano');
  },
  view() {
    const x = Menus.ctx || {}, r = x.res; if (x.res) x.res = null; const paid = this.paid; this.paid = 0; const res = !r ? null : el('div', 'verdict', el('b', '', Trial.time(r.t)), el('span', '', (r.falls ? `Con ${r.falls} ${r.falls === 1 ? 'caída' : 'caídas'}. ` : 'Sin caerte. ') + (r.best ? r.was ? `Antes: ${Trial.time(r.was)}.` : 'Primera marca.' : `Tu mejor marca sigue siendo ${Trial.time(r.was)}.`)), r.oro ? Kit.stat('bota', 'bronce', 'Espuela de oro') : null, paid ? Kit.stat('alma', 'violeta', `+${paid} almas`) : null);
    const rows = CARAS.map(c => { const shut = this.shut(c), t = Perfil.n(this.key(c)), has = Camp.one('cinta:' + c.id); return { id: c.id, label: c.name, sub: shut || (t ? Trial.time(t) : 'Sin recorrer'), icon: shut ? 'candado' : t && t <= c.oro ? 'estrella' : has ? 'sonido' : 'bota', tone: shut ? 'gris' : t && t <= c.oro ? 'bronce' : has ? 'violeta' : 'hueso', c }; });
    return [res, Kit.split(rows, { sel: x.sel, cls: 'caras', show: ({ c }) => { const shut = this.shut(c), t = Perfil.n(this.key(c)), has = Camp.one('cinta:' + c.id); return [Kit.stamp(Feats.LIST[c.mana] ? Feats.LIST[c.mana][0] : 'Todas', 'violeta'), el('h3', '', c.name), el('p', '', c.txt), this.sketch(c), el('p', 'ctx', `Marca: ${t ? Trial.time(t) : 'ninguna'}. Espuela de oro: ${Trial.time(c.oro)}.`), Kit.btn('main', has ? 'Volver a soñarla' : 'Cerrar los ojos', () => this.start(c.id), { icon: 'bota', off: shut, snd: 'uiFuego' }), has ? Kit.btn('side', this.now === c.id ? 'Quitar el cilindro' : 'Poner el cilindro', () => { this.spin(c); Menus.ctx = { sel: c.id }; Menus.render(true); }, { icon: 'sonido', tone: 'violeta', snd: '' }) : null]; } })];
  },
};
Menus.v_caras = () => Caras.view();
