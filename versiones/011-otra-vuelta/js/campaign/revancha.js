// LA REVANCHA. Desde cualquier vela se puede volver a llamar a quien ya cayó. De uno en uno, todos seguidos con el reloj en marcha,
// o en el Panteón: la versión brava de cada jefe (js/bravos.js), en tandas y con descansos contados.
const Rematch = {
  ORDER: ['cuervo', 'ruelas', 'luna', 'prieto', 'horror', 'custodio', 'ventura', 'grillo', 'rosaura', 'jonas', 'maquinista', 'sujeto', 'falsario', 'traidor'],
  // [id, nombre, texto, jefes, premio en almas, tanda del Panteón]
  RUNS: [
    ['seguidos', 'El paseíllo', 'Todos los que te deben una, en el orden en que cayeron. Entre uno y otro recuperas algo de salud y un trago.', null, 60],
    ['mesa', 'La mesa de los seis', 'Los cinco que se sentaban contigo. Han tenido tiempo de pensar en lo que harían de otra manera.', ['cuervo', 'ruelas', 'luna', 'prieto', 'grillo'], 80, 1],
    ['abajo', 'Los de abajo', 'Lo que sube cuando nadie cierra la mina.', ['horror', 'ventura', 'maquinista', 'sujeto', 'custodio'], 100, 1],
    ['cobran', 'Los que cobran', 'Doce pesos, quince pesos, una plaza en una carreta. Y tú, que saliste más caro.', ['jonas', 'rosaura', 'falsario', 'traidor'], 120, 1],
    ['panteon', 'El Panteón de Seis Tumbas', 'Los catorce, bravos, sin salir a tomar el aire. Un descanso de verdad cada cinco. En el valle hay sitio para uno más.', null, 300, 1]],
  won(k) { return Camp.one('jefe_' + k); }, list() { return this.ORDER.filter(k => this.won(k)); },
  room(k) { return Object.values(ROOMS).find(r => r.boss && r.boss.id === k); },
  names(k) { return this.won(k) ? KINDS[k].name : 'Alguien que no conoces'; },
  // La versión brava suelta se abre al ganarle una revancha normal o al verla en el Panteón
  brave(k) { return Perfil.n('t:rev:' + k) > 0 || Perfil.n('bravo:' + k) > 0; },
  cast(run) { return run[0] === 'seguidos' ? this.list() : run[3] || this.ORDER; },
  shut(run) { // motivo por el que una tanda sigue cerrada
    const L = this.cast(run); if (run[0] === 'seguidos') return L.length < 3 ? 'Hacen falta tres jefes vencidos' : ''; const miss = L.filter(k => !this.won(k)).length; if (miss) return miss === 1 ? 'Te falta uno por conocer' : `Te faltan ${miss} por conocer`;
    return run[0] === 'panteon' && ['mesa', 'abajo', 'cobran'].some(t => !Perfil.n('t:run:' + t)) ? 'Antes, las tres tandas' : '';
  },
  start(id, list, plus, name) {
    Trial.open({ kind: 'jefe', id, sel: id, name, list, plus, i: 0, back: 'revancha', begin: () => this.next(), lost: () => this.lost(), label: () => (list.length > 1 ? `${Math.min(Trial.on.i + 1, list.length)} de ${list.length}    ` : '') + Trial.time(Trial.on.t, false) });
  },
  next() {
    const o = Trial.on, k = o.list[o.i], r = this.room(k), F = Camp.S.flags; delete F['jefe_' + k]; F['visto_' + k] = true; o.hold = true; const b = Rooms.live(r).boss, at = { x: (b.from + 2) * T, y: b.r * T }, then = () => { o.hold = false; $('place').classList.remove('on'); }; if (Camp.room) Camp.trans = { out: true, t: 0.3, id: r.id, at, then }; else { Camp.load(r.id, at); Camp.trans = { out: false, t: 0.4 }; then(); }
  },
  down(e) {
    const o = Trial.on, k = e.kind; o.hold = true; if (o.plus) { Perfil.mark('bravo:' + k, 1); Logros.did('bravo', k); } o.i++; const p = Game.player;
    if (o.i >= o.list.length) { Game.later(2.2, () => this.win()); return; }
    const rest = o.i % 5 === 0; Game.later(1.5, () => { p.heal(rest ? 999 : p.maxHp * (o.plus ? 0.3 : 0.4)); Camp.S.flasks = rest ? Camp.maxFlasks : Math.min(Camp.maxFlasks, Camp.S.flasks + 1); for (const g of Object.values(p.guns)) g.refill(); Game.toast(rest ? 'Un respiro' : 'El siguiente', rest ? 'Salud, balas y petaca. No te acostumbres' : (o.plus ? Bravo.LIST[o.list[o.i]][0] : KINDS[o.list[o.i]].name)); }); Game.later(rest ? 4.4 : 3.2, () => this.next());
  },
  win() {
    const o = Trial.on, t = o.t, solo = o.list.length === 1, key = 't:' + (solo ? (o.plus ? 'bra:' : 'rev:') + o.list[0] : 'run:' + o.id + (o.id === 'seguidos' ? o.list.length : '')), was = Perfil.n(key), best = !was || t < was; Perfil.mark(key, t); if (!solo) Perfil.mark('t:run:' + o.id, t); Perfil.save();
    const run = this.RUNS.find(r => r[0] === o.id), flag = 'rev:' + o.id + (o.plus ? '+' : ''); Logros.did('revancha', { id: o.id, plus: o.plus, n: o.list.length, t });
    Trial.close({ win: true, t, best, was, prize: () => { if (Camp.one(flag)) return; Camp.S.flags[flag] = true; const n = run ? run[4] : o.plus ? 20 : 8; Camp.S.souls += n; if (o.id === 'panteon') Camp.S.flags['panuelo:oro'] = true; this.paid = n; } });
  },
  lost() { const o = Trial.on, k = o.list[o.i]; Trial.close({ win: false, who: o.plus ? Bravo.LIST[k][0] : KINDS[k].name, i: o.i, n: o.list.length, again: { id: o.id, list: o.list, plus: o.plus, name: o.name } }); },
  // --- La pantalla ---
  result(r) {
    if (!r) return null; if (!r.win) return el('div', 'verdict lost', el('b', '', 'Has caído'), el('span', '', `Ante ${r.who}.` + (r.n > 1 ? ` Ibas por el ${r.i + 1} de ${r.n}.` : '')), Kit.btn('main', 'Otra vez', () => { const a = r.again; this.start(a.id, a.list, a.plus, a.name); }, { icon: 'calavera', id: 'again2' }));
    const paid = this.paid; this.paid = 0; return el('div', 'verdict', el('b', '', Trial.time(r.t)), el('span', '', r.best ? r.was ? `Marca nueva. La anterior era ${Trial.time(r.was)}.` : 'Primera marca.' : `Tu mejor marca sigue siendo ${Trial.time(r.was)}.`), paid ? Kit.stat('alma', 'violeta', `+${paid} almas`) : null);
  },
  best(key) { const t = Perfil.n(key); return t ? Trial.time(t) : 'Sin marca'; },
  view() {
    const c = Menus.ctx || {}, res = c.res; if (c.res) c.res = null; const rows = [{ head: 'De corrido' }]; for (const r of this.RUNS) rows.push({ id: r[0], label: r[1], sub: this.shut(r) || (Perfil.n('t:run:' + r[0]) ? this.best('t:run:' + r[0]) : r[5] ? 'Versiones bravas' : 'Con el reloj en marcha'), icon: this.shut(r) ? 'candado' : r[0] === 'panteon' ? 'estrella' : r[5] ? 'calavera' : 'viaje', tone: this.shut(r) ? 'gris' : r[5] ? 'rojo' : 'bronce', run: r }); rows.push({ head: 'De uno en uno' });
    for (const k of this.ORDER) rows.push({ id: k, label: this.names(k), sub: this.won(k) ? BOSSES[k].sub : 'Todavía no', icon: this.won(k) ? 'calavera' : 'candado', tone: this.won(k) ? 'hueso' : 'gris', k });
    return [this.result(res), Kit.split(rows, { sel: c.sel, cls: 'rematch', show: q => q.run ? this.page(q.run) : this.sheet(q.k) })];
  },
  page(r) { const L = this.cast(r), shut = this.shut(r); return [Kit.stamp(r[5] ? 'Panteón' : 'Seguidos', r[5] ? 'rojo' : 'bronce'), el('h3', '', r[1]), el('p', '', r[2]), el('div', 'faces', ...L.map(k => { const f = Kit.photo(k, '', !this.won(k)); f.title = this.names(k); return f; })), el('p', 'ctx', `${L.length} peleas. Mejor marca: ${this.best('t:run:' + r[0]).toLowerCase()}.` + (r[5] ? ' Avisan menos, descansan menos y saben cosas nuevas.' : '')), Kit.btn('main', 'Empezar', () => this.start(r[0], L, !!r[5], r[1]), { icon: 'calavera', off: shut, snd: 'uiFuego' })]; },
  sheet(k) {
    if (!this.won(k)) return [Kit.photo(k, '', true), el('h3', '', 'Alguien que no conoces'), el('p', '', 'Para pedirle la revancha a alguien, primero hay que haberle ganado.')]; const b = this.brave(k), L = Bravo.LIST[k];
    return [Kit.photo(k, KINDS[k].name.split(',')[0]), el('h3', '', KINDS[k].name), el('p', '', BOSSES[k].sub + '.'), Kit.btn('main', 'Pelear', () => this.start(k, [k], false, KINDS[k].name), { icon: 'calavera', sub: this.best('t:rev:' + k), snd: 'uiFuego' }), el('p', 'ctx', b ? L[0] + '. ' + L[1] + '.' : 'Dicen que se guarda algo.'), Kit.btn('side', 'Pelear con la versión brava', () => this.start(k, [k], true, L[0]), { icon: 'estrella', tone: 'rojo', sub: b ? this.best('t:bra:' + k) : '', off: b ? '' : 'Gánale antes la revancha normal', snd: 'uiFuego' })];
  },
};
Menus.v_revancha = () => Rematch.view();
