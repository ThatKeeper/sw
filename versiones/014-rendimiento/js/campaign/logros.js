// LAS MUESCAS. Sexto hace una marca en la culata por cada cosa que merece recordarse: las grandes, las difíciles, las ridículas y las que no
// son de aquí. Son del jugador y no de la partida: viven en Perfil (js/cuenta.js) y siguen ahí al empezar de nuevo.
// [id, nombre, cómo se hace, icono, estante, secreta, prueba]. Con prueba se mira sola de vez en cuando; sin ella, la da did().
const MUESCAS = (() => {
  const f = q => () => Camp.has(q), n = (k, v) => () => Perfil.n(k) >= v, all = (L, k) => () => L.every(i => Perfil.n(k + i) > 0), L = [];
  const put = (cat, ...rows) => { for (const [id, name, how, icon, test, secret] of rows) L.push({ id, name, how, icon, cat, test, secret }); };
  put('historia',
    ['prologo', 'La última noche', 'Sal de la sexta tumba.', 'soga', f('m_prologo')],
    ['cuervo', 'El primero en la mesa', 'Gana a Cuervo.', 'calavera', f('jefe_cuervo')],
    ['cinco', 'Los cinco', 'Vuelve a encontrarte con todos los que se sentaban contigo.', 'vela', f('jefe_cuervo&jefe_ruelas&jefe_luna&jefe_prieto&jefe_grillo')],
    ['catorce', 'Catorce cruces', 'Gana a todos los jefes en una misma partida.', 'campana', () => Rematch.list().length >= Rematch.ORDER.length],
    ['nombres', 'Pasar lista', 'Devuelve sus nombres a los del Turno.', 'pluma', f('m_nombres')],
    ['perdon', 'No todo se arregla a tiros', 'Deja marchar a Nacho Salcedo y a Caín Pike.', 'mano', f('salcedo_libre&cain_libre')],
    ['aldea', 'Seis tumbas y tres casas', 'Haz que alguien se quede a vivir en Seis Tumbas.', 'puerta', () => Pueblo.stage >= 1],
    ['pueblo', 'Ya no cabe el nombre', 'Haz de Seis Tumbas un pueblo.', 'lugar', () => Pueblo.stage >= 3],
    ['archivo', 'Lo que quedó por escrito', 'Encuentra todos los papeles del valle.', 'carpeta', () => Camp.S.docs.length >= Object.keys(DOCS).length],
    ['final', 'Que no corra', 'Decide qué pasa con el valle.', 'viaje', f('f_final')],
    ['dos', 'Las dos respuestas', 'Decide las dos cosas, en dos vidas distintas.', 'papel', n('finales', 2)],
    ['vuelta', 'La misma noche', 'Vuelve a tumbarte en la sexta tumba.', 'atras', n('vuelta', 1)]);
  put('mano',
    ['bravo', 'También sabían eso', 'Gana a la versión brava de un jefe en la revancha.', 'estrella', () => Rematch.ORDER.some(k => Perfil.n('bravo:' + k))],
    ['paseillo', 'El paseíllo', 'Gana a los catorce seguidos, con el reloj en marcha.', 'mecanismo', n('seguidos', 14)],
    ['panteon', 'Sitio para uno más', 'Termina el Panteón de Seis Tumbas.', 'campana', () => Perfil.n('t:run:panteon') > 0],
    ['intacto', 'Ni un rasguño', 'Gana a un jefe sin que te toque.', 'herradura', n('intactos', 1)],
    ['intacto5', 'Fantasma', 'Gana a cinco jefes distintos sin que te toquen.', 'alma', n('intactos', 5)],
    ['mana', 'Lo que recuerdan las piernas', 'Termina una sala de maña.', 'bota', n('caras', 1)],
    ['mana8', 'La colección completa', 'Consigue los ocho cilindros.', 'sonido', n('caras', 8)],
    ['limpia', 'A la primera', 'Termina una sala de maña sin caerte ni una vez.', 'viaje', n('limpias', 1)],
    ['oro', 'Espuela de oro', 'Gana la espuela de oro en una sala de maña.', 'estrella', n('oros', 1)],
    ['oro8', 'Ocho espuelas', 'Gana la espuela de oro en todas.', 'bota', n('oros', 8)],
    ['promesa', 'Hombre de palabra', 'Termina una vuelta con un voto jurado.', 'sello', n('votado', 1)],
    ['promesas', 'Penitencia', 'Termina una vuelta con tres votos a la vez.', 'soga', n('votado', 3)],
    ['prisa', 'El de las 12:06', 'Termina la historia en menos de seis horas.', 'mecanismo', () => { const t = Perfil.n('t:historia'); return t > 0 && t < 21600; }],
    ['mil', 'Mil y uno', 'Devuelve a la tierra a mil muertos.', 'calavera', n('muertos', 1000)]);
  put('risa',
    ['muere', 'La costumbre', 'Muérete. Otra vez.', 'calavera', n('caidas:total', 1)],
    ['muere50', 'Cliente habitual', 'Muérete cincuenta veces.', 'vela', n('caidas:total', 50)],
    ['pinchos', 'Acerico', 'Cáete cien veces en las salas de maña.', 'aviso', n('caidas', 100)],
    ['once', 'De mesa en mesa', 'Juega a todo lo que hay en la cantina.', 'mano', () => Object.keys(JUEGOS).every(k => Perfil.n('juega:' + k) > 0)],
    ['banca', 'Se cierra la caja', 'Deja a la casa sin un peso.', 'moneda', n('banca', 1)],
    ['limpio', 'Los bolsillos por fuera', 'Pierde en la mesa la última plata que llevabas.', 'moneda', n('limpio', 1)],
    ['dedos', 'Cinco dedos', 'Llega a treinta y seis en la navaja.', 'cartucho', n('g:navaja', 1)],
    ['oido', 'Debajo hay otro', 'Haz que el pianista se quite el sombrero.', 'sonido', n('g:piano', 1)],
    ['difunto', 'Todos al Difunto', 'Gana la carrera con el escarabajo que nadie quiere.', 'moneda', n('g:difunto', 1)],
    ['farol', 'Cara de tahúr', 'Gana al mentiroso con una mentira entera.', 'hablar', n('g:farol', 1), 1],
    ['guiso', 'No preguntes', 'Come en la fonda de Elías.', 'petaca', n('guiso', 1)],
    ['perro', 'El mejor momento del día', 'Saluda a Domingo diez veces.', 'mano', n('perro', 10)],
    ['siesta', 'Cinco minutos más', 'Quédate dormido junto al fuego veinte veces.', 'vela', n('esperas', 20)],
    ['rico', 'Rico y muerto', 'Lleva encima tres mil de plata.', 'moneda', () => Camp.S.silver >= 3000]);
  put('raras',
    ['cielo', 'Mirar para arriba', 'Encuentra las doce señales que solo salen con cierto cielo.', 'ojo', () => Object.keys(SENALES).every(k => Camp.one(k)), 1],
    ['fresa', 'Con calma', 'Asusta a una fresa.', 'aviso', n('fresahuye', 1), 1],
    ['guino', 'Esto no es de aquí', 'Encuentra algo que se ha caído de otro sitio.', 'lupa', n('guinos', 1), 1],
    ['guino9', 'Objetos perdidos', 'Encuentra nueve cosas que no son del valle.', 'alforja', n('guinos', 9), 1],
    ['guinos', 'Buen gusto', 'Encuéntralas todas.', 'estrella', () => Perfil.n('guinos') >= GUINOS.length, 1],
    ['moneda', '+ESTILO', 'Acierta a una moneda en el aire.', 'moneda', f('moneda_tirada'), 1],
    ['seises', 'Alguien contesta', 'Escribe un número en la portada.', 'tecla', () => Secret.on, 1],
    ['hora', 'Puntual', 'Estate jugando a las 12:06, de día o de noche.', 'mecanismo', () => { const d = new Date(); return d.getMinutes() === 6 && d.getHours() % 12 === 0; }, 1],
    ['junio', 'Aniversario', 'Juega un 24 de junio.', 'campana', () => { const d = new Date(); return d.getMonth() === 5 && d.getDate() === 24; }, 1],
    ['trapos', 'Fondo de armario', 'Consigue todos los pañuelos.', 'persona', () => PANUELOS.every(p => Panuelos.has(p[0]))]);
  return L;
})();
const Logros = {
  CATS: { historia: 'La historia', mano: 'La mano', risa: 'La risa', raras: 'Las raras' }, hits: 0, t: 0,
  got(id) { return !!(Perfil.d && Perfil.d.logros[id]); }, get n() { return MUESCAS.filter(m => this.got(m.id)).length; },
  // En la partida de pruebas no se marca nada: allí se hacen trampas
  get live() { return !!(Game.camp && Camp.S && Camp.slot !== 'pruebas' && Perfil.d); },
  give(m) { if (this.got(m.id)) return; Perfil.d.logros[m.id] = Date.now(); Perfil.save(); UI.news('Una muesca más', m.name, m.how); },
  look() { if (this.live) for (const m of MUESCAS) if (m.test && !this.got(m.id) && m.test()) this.give(m); },
  tick(dt) { if ((this.t += dt) > 3) { this.t = 0; this.look(); if (Perfil.dirty) { Perfil.dirty = false; Perfil.save(); } } },
  top(k, v) { if (v > Perfil.n(k)) Perfil.mark(k, v); },
  // Lo que cuentan los demás archivos
  did(ev, d) {
    if (!this.live) return; const S = Camp.S;
    if (ev === 'jefe' || ev === 'bravo') { const k = ev === 'jefe' ? d.kind : d; if (!this.hits && !Asist.god) { Perfil.mark('intacto:' + k, 1); this.top('intactos', Rematch.ORDER.filter(q => Perfil.n('intacto:' + q)).length); } if (ev === 'jefe') Crono.split(k); }
    else if (ev === 'revancha') { if (d.id === 'seguidos') this.top('seguidos', d.n); if (d.n === 1 && !d.plus && !this.hits && !Asist.god) { Perfil.mark('intacto:' + d.id, 1); this.top('intactos', Rematch.ORDER.filter(q => Perfil.n('intacto:' + q)).length); } }
    else if (ev === 'vuelta') { this.top('vuelta', d); S.flags['panuelo:violeta'] = true; }
    else if (ev === 'final') { Perfil.mark('final:' + d, 1); this.top('finales', ['fin_alba', 'fin_vigilia'].filter(k => Perfil.n('final:' + k)).length); if (Otra.on) this.top('votado', S.votos.length); if (S.votos.length >= 3) S.flags['panuelo:negro'] = true; if (!S.atajo && !Otra.on) Perfil.mark('t:historia', S.time); }
    else if (ev === 'cara') { Perfil.mark('hecha:' + d.id, 1); if (!d.falls) Perfil.add('limpias'); if (d.oro) Perfil.mark('oro:' + d.id, 1); this.top('caras', CARAS.filter(c => Perfil.n('hecha:' + c.id)).length); this.top('oros', CARAS.filter(c => Perfil.n('oro:' + c.id)).length); }
    else if (ev === 'mesa') { if (d.net < 0 && !S.silver) Perfil.add('limpio'); if (d.net > 0 && !d.bank) Perfil.add('banca'); }
    else if (ev === 'guino') { Perfil.mark('visto:' + d, 1); this.top('guinos', GUINOS.filter(q => Perfil.n('visto:' + q[0])).length); }
    else if (ev === 'muere') Perfil.add('caidas:total'); else if (ev === 'mata') { Perfil.add('muertos'); return; } else if (ev === 'espera') Perfil.add('esperas'); else if (['guiso', 'fresahuye', 'perro'].includes(ev)) Perfil.add(ev); else if (['navaja', 'piano', 'difunto', 'farol'].includes(ev)) Perfil.add('g:' + ev); else return;
    if (Object.keys(SENALES).every(k => Camp.one(k))) S.flags['panuelo:azul'] = true; this.look();
  },
  // --- La culata: se abre desde la portada y desde cualquier vela ---
  row(m) { const on = this.got(m.id), hush = m.secret && !on; return el('li', 'muesca' + (on ? ' on' : ''), Icons.el(on ? m.icon : hush ? 'candado' : m.icon, on ? 'bronce' : 'gris'), el('div', '', el('b', '', hush ? '¿?' : m.name), el('span', '', hush ? 'Secreta. Se consigue sin buscarla, o buscando mucho.' : m.how), on ? el('small', '', new Date(Perfil.d.logros[m.id]).toLocaleDateString('es', { day: 'numeric', month: 'long', year: 'numeric' })) : null)); },
  view(inside) {
    const out = [el('div', 'culata', el('b', '', `${this.n} de ${MUESCAS.length}`), Kit.meter(this.n, MUESCAS.length), el('p', '', this.n === MUESCAS.length ? 'No queda culata.' : 'Una marca en la madera por cada cosa que no quieres olvidar.'))];
    if (inside) { const S = Camp.S; out.push(el('div', 'trapos', el('h4', '', 'El pañuelo'), el('div', 'paleta', ...PANUELOS.map(p => { const has = Panuelos.has(p[0]), on = (S.panuelo || 'rojo') === p[0], b = Kit.btn('side', has ? p[1] : '¿?', () => { S.panuelo = p[0]; Sfx.play('uiSello'); Camp.save(); Menus.render(true); }, { on, snd: '', off: has ? '' : p[3] }), q = el('i', 'trapo'); q.style.background = `linear-gradient(${p[2][1]} 45%, ${p[2][0]} 45%)`; b.prepend(q); b.dataset.id = 'p' + p[0]; if (on) b.setAttribute('aria-pressed', 'true'); return b; })))); }
    const T0 = Perfil.n('t:historia'); if (T0) out.push(el('p', 'ctx', `Tu historia más corta: ${Trial.time(T0, false)}.`)); for (const c in this.CATS) { const L = MUESCAS.filter(m => m.cat === c); out.push(el('h4', '', this.CATS[c], el('small', '', ` ${L.filter(m => this.got(m.id)).length} de ${L.length}`)), el('ul', 'muescas', ...L.map(m => this.row(m)))); }
    const box = el('div', 'culatas', ...out); box.tabIndex = 0; box.dataset.nav = 1; return box;
  },
};
Menus.v_muescas = () => Logros.view(true);
// EL CRONÓMETRO DE PARTIDA. Cuenta solo mientras se juega: ni menús ni charlas. Con parciales, compara cada jefe con tu mejor marca.
const Crono = {
  mode: 0, note: null,
  // Los parciales se apuntan siempre; solo valen como marca los de una partida empezada desde el principio
  split(k) { const S = Camp.S, L = S.cortes || (S.cortes = {}); if (L[k] || Trial.on) return; L[k] = Math.round(S.time * 100) / 100; if (S.atajo || S.vuelta) return this.note = { k, t: S.time, d: null, at: Game.time }; const key = 't:corte:' + k, was = Perfil.n(key); this.note = { k, t: S.time, d: was ? S.time - was : null, at: Game.time }; Perfil.mark(key, S.time); },
  get text() { return this.mode && Game.camp && Camp.S && !Trial.on ? Trial.time(Camp.S.time, true) : ''; },
  get cut() { const q = this.note; if (this.mode < 2 || !q || Trial.on || Game.time - q.at > 9 || Game.time < q.at) return ''; const n = KINDS[q.k].name.split(',')[0]; return q.d === null ? n : `${n}  ${q.d < 0 ? '−' : '+'}${Trial.time(Math.abs(q.d))}`; },
  get ahead() { return !!this.note && this.note.d < 0; },
};
