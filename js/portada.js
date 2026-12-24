// PORTADA. El pistolero espera junto a la zanja, el humo cruza por delante y un cartel clavado en un poste cuenta lo que se va a elegir.
const Title = {
  view: 'inicio', typed: '', pick: '',
  // La partida que ofrece «Continuar» es la última que se guardó
  last() { let best = null; for (const n of [1, 2, 3]) { const S = Camp.read(n); if (S && (!best || (S.when || 0) > (best.S.when || 0))) best = { n, S }; } return best; },
  show(v = 'inicio') {
    const from = this.view; this.view = v; $('title').dataset.view = v; Poster.forget(); Sfx.quiet = false; const L = this.last(); if (v === 'partidas') this.slots(); if (v === 'capitulos') Acts.render(); if (v === 'muescas') $('notches').replaceChildren(Logros.view()); if (v === 'inicio') this.over = false; if (v === 'registro') Cloud.open();
    $('go').querySelector('.lbl').textContent = L ? 'Continuar' : 'Nueva partida'; $('new').hidden = !L; $('last').textContent = L ? `${ROOMS[L.S.room].name}. ${Math.floor(L.S.time / 3600)} h ${Math.floor(L.S.time / 60) % 60} min, ${Camp.percent(L.S)} %` : Covers.LIST[0].line;
    const back = v === 'inicio' && from !== 'inicio' && document.querySelector(`#title .home [data-go=${from}]`), b = back || document.querySelector(v === 'inicio' ? '#go' : `#title [data-name=${v}] button:not(.del)`); Kit.mute = true; if (v === 'registro') Cloud.focus(); else if (b) b.focus({ preventScroll: true }); Kit.mute = false; if (v !== 'inicio') Poster.set(v);
  },
  go() { const L = this.last(); Sfx.init(); Sfx.play('learn'); if (L) Camp.start(L.n, L.S); else Camp.start(1, null); },
  // Partida nueva en la primera ranura libre; si no queda ninguna, se elige cuál sustituir
  fresh() { const n = [1, 2, 3].find(n => !Camp.read(n)); Sfx.init(); if (n) { Sfx.play('learn'); return Camp.start(n, null); } this.over = true; this.show('partidas'); },
  slots() {
    const over = this.over; $('slotNote').textContent = over ? 'Las tres ranuras están ocupadas. Elige cuál se sustituye por una partida nueva.' : 'Cada ranura se guarda sola al descansar y al cambiar de sala.';
    const row = (n, S, name) => {
      const sure = (b, txt, fn) => { if (b.dataset.sure) return fn(); b.dataset.sure = 1; const l = b.querySelector('.lbl'), old = [...l.childNodes]; l.textContent = txt; Sfx.play('uiNo'); setTimeout(() => { delete b.dataset.sure; l.replaceChildren(...old); }, 2600); }, big = el('button', 'slot', Kit.frame(S ? Materials.view(ROOMS[S.room], 96, 60) : Materials.plate('diario', 96, 60), 'land'), el('span', 'lbl', el('b', '', S ? ROOMS[S.room].name : name || 'Ranura vacía'), el('small', '', S ? `${Math.floor(S.time / 3600)} h ${Math.floor(S.time / 60) % 60} min, ${Camp.percent(S)} %${S.when ? '. ' + new Date(S.when).toLocaleDateString('es', { day: 'numeric', month: 'long' }) : ''}` : 'Empezar una partida nueva'))); big.id = 'slot' + n; big.dataset.snd = '';
      big.onclick = () => { Sfx.init(); const start = s => { Sfx.play('learn'); Camp.start(n, s); }; if (over && S) return sure(big, '¿Sustituir esta partida? Pulsa otra vez', () => start(null)); start(S); }; if (!S || n === 'pruebas') return el('div', 'slotrow', big);
      const x = Kit.btn('danger', 'Borrar', () => sure(x, '¿Seguro?', () => { Camp.wipe(n); Sfx.play('uiCarpeta'); this.slots(); $('slot' + n).focus(); }), { snd: '' }); x.classList.add('del'); x.setAttribute('aria-label', 'Borrar la partida de la ranura ' + n); return el('div', 'slotrow', big, x);
    }; $('slots').replaceChildren(...[1, 2, 3].map(n => row(n, Camp.read(n))), ...(Secret.on ? [row('pruebas', Camp.read('pruebas'), 'Partida de pruebas')] : []));
  },
  opts(on) { if (on) { this.from = document.activeElement; document.body.dataset.opts = 1; Opts.show(Opts.tab); const b = $('optTabs').querySelector('.on'); b.focus({ preventScroll: true }); Sfx.play('uiEngrane'); } else { Opts.stop(); delete document.body.dataset.opts; Opts.save(); Sfx.play('uiAtras'); if (this.from) this.from.focus({ preventScroll: true }); } },
  leave() { // cerrar de verdad solo es posible en una ventana propia; si no, se despide y lo dice
    window.close(); setTimeout(() => { if (window.closed) return; $('bye').textContent = 'El navegador no deja que una página se cierre sola. Tus partidas ya están guardadas: puedes cerrar esta pestaña.'; Sfx.quiet = true; Assets.hush?.(); }, 150);
  },
  // Teclado y mando: flechas para moverse, Escape para volver y, si alguien teclea lo que no debe, la puerta de atrás
  key(e) {
    const c = e.raw, o = !!document.body.dataset.opts, D = { ArrowDown: [0, 1], ArrowUp: [0, -1], ArrowRight: [1, 0], ArrowLeft: [-1, 0] }[c]; if (Opts.wait) return Opts.grab(c); if (Secret.key({ code: c, repeat: e.repeat })) return true;
    if (o) { if (c === 'Escape') { this.opts(false); return true; } if (c === 'PageDown' || c === 'PageUp') { Opts.turn(c === 'PageDown' ? 1 : -1); return true; } if (D) { Nav.go(...D); return true; } return !['Tab', 'Enter', 'Space', 'F5', 'F11', 'F12'].includes(c); }
    if ((Game.mode === 'pause' || Game.mode === 'dead' || Game.mode === 'fin') && D) { Nav.go(...D); return true; }
    if (Game.mode !== 'title') return false; Sfx.init(); if (c === 'Escape' && this.view === 'registro' && Cloud.view === 'palabras') return true; if (c === 'Escape' && this.view !== 'inicio') { Sfx.play('uiAtras'); this.show(); return true; } if (D) { Nav.go(...D); return true; } return false;
  },
  // Lo que se mueve en la portada: rayos, polvo a ras de suelo, el poste, su trapo y el cartel
  fx(g, w, h, dt) {
    const t = Game.time, calm = VFX.calm; Covers.air(g, w, h, t, dt);
    if (w < 620) return; const x = Math.round(Math.max(w * 0.82, w - 250)), top = Math.round(h * 0.5 - 134); if (!this.post) { const [c, q] = mkCanvas(40, 700), r = seeded(6); R(q, 2, 0, 36, 700, PAL.ink); R(q, 5, 0, 30, 700, PAL.wood[1]); R(q, 5, 0, 4, 700, PAL.wood[2]); for (let i = 0; i < 90; i++) R(q, 6 + r() * 27, r() * 700, 1, 10 + r() * 46, r() < 0.6 ? PAL.wood[0] : PAL.wood[2]); this.post = c; } g.drawImage(this.post, x - 20, 0, 40, h, x - 20, 0, 40, h); R(g, x - 23, top - 26, 46, 12, PAL.ink); R(g, x - 21, top - 24, 42, 8, PAL.sand[1]); for (let i = -20; i < 20; i += 5) L(g, x + i, top - 24, x + i + 4, top - 17, 1, PAL.sand[0]);
    const n = 13, k = calm ? 0.2 : 1; for (const [d, col] of [[3, PAL.ink], [0, PAL.crimson[2]]]) { const a = [], b = []; for (let i = 0; i <= n; i++) { const X = x + 18 + i * 8, Y = top - 20 + i * 1.5 + Math.sin(t * 4.2 - i * 0.55) * i * 0.9 * k; a.push(X, Y - d - (i ? 0 : 2)); b.unshift(X, Y + 13 - i * 0.55 + d); } const q = []; for (let i = 0; i < b.length; i += 2) q.push(b[i], b[i + 1]); P(g, col, [...a, ...q]); } // el pañuelo atado al poste
    if (this.view !== 'capitulos') Poster.draw(g, x, top, dt, t);
  },
};
// ACTOS. Se puede empezar por un acto ya alcanzado en cualquier partida: siempre en una ranura libre y con lo mínimo que se lleva al llegar allí.
const Acts = {
  // [zona, nombre, texto, salas donde empezar, bandera que lo abre (y último paso de la historia que se da por cumplido), ordinal, icono]
  KEY: 'seis-tumbas-actos', LIST: [
    ['noche', 'La última noche', 'La noche del 24 de junio. Los seis, el escondite y una carreta sin farol.', ['escondite'], '', 'Prólogo', 'vela'],
    ['polvo', 'Polvo de Sangre', 'Sales de la sexta tumba y preguntas en el pueblo por qué te escupen.', ['seis'], 'm_prologo', 'Primero', 'soga'],
    ['entranas', 'Las Entrañas', 'Cuervo te enseñó tu firma. Dicen que el papel se escribió abajo.', ['candil'], 'f_boca', 'Segundo', 'alma'],
    ['consagrada', 'Tierra Consagrada', 'El turno ha fichado la salida. En Santa Vela apuntaban las fechas.', ['montacargas', 'catacumbas', 'ermita'], 'jefe_horror', 'Tercero', 'campana'],
    ['linea', 'La Línea Muerta', 'Las dos fechas no cuadran. Alguien sabe hacer tu erre.', ['apeadero', 'cochera'], 'f_registro', 'Cuarto', 'engranaje'],
    ['linde', 'Sol y Desagüe', 'Doce pesos por una firma y un reloj de niña. Queda salir al sol y volver.', ['vestibulo', 'terminal'], 'f_libros', 'Quinto', 'estrella']],
  max() { let n = 1; try { n = clamp(+localStorage.getItem(this.KEY) || 1, 1, this.LIST.length); } catch {} for (const s of [1, 2, 3]) { const S = Camp.read(s); if (S) n = Math.max(n, this.reached(S.flags)); } return n; },
  reached(F) { return F.f_libros ? 6 : F.f_registro ? 5 : F.jefe_horror ? 4 : F.jefe_cuervo && F.f_boca ? 3 : F.m_prologo ? 2 : 1; },
  note(F) { const n = this.reached(F); if (n > (this.top || 1)) { this.top = n; try { if ((+localStorage.getItem(this.KEY) || 1) < n) localStorage.setItem(this.KEY, n); } catch {} } },
  // Lo que da el camino de cada acto, además de la historia cumplida
  GAINS: [[], ['m_prologo'], ['w_recortada', 'k_mina', 'h_salto', 'sabe_cipriano', 'visto_cuervo', 'pieza:jefe_cuervo', 'viaje', 'desc:ultima:r_ultima'], ['sabe_brigida', 'k_ficha', 'h_lazo', 'h_mascara', 'h_abismo', 'visto_horror', 'pieza:jefe_horror', 'jefe_ruelas', 'jefe_luna', 'jefe_prieto', 'pieza:jefe_ruelas', 'pieza:jefe_luna', 'pieza:jefe_prieto', 'a_revolver', 'w_carabina'], ['jefe_custodio', 'w_fusil', 'a_recortada', 'k_sello', 'f_registro'], ['jefe_grillo', 'pieza:jefe_grillo', 'a_carabina', 'f_direccion', 'f_libros']],
  // Estado al empezar el acto n: la historia cumplida hasta ahí, con los objetos que da el camino
  build(n) {
    const S = Camp.blank(), F = S.flags, A = this.LIST[n - 1], ids = new Set(Object.values(ROOMS).flatMap(r => Rooms.parse(r.obj).map(o => o[1]))), put = q => { for (const f of q.split('|')[0].split('&')) if (f[0] === '#') { const [k, v] = f.slice(1).split('>='); let i = 0; for (const d of ids) if (d && d.startsWith(k) && i < +v) { F[d] = true; i++; } } else if (f[0] === '%') { if (!S.docs.includes(f.slice(1))) S.docs.push(f.slice(1)); } else if (f[0] !== '!') F[f] = true; };
    F.m_prologo = true; if (n > 2) { const steps = MISSIONS.find(m => m.main).steps, end = steps.findIndex(s => s[2].split('|')[0].split('&').includes(A[4])); for (let i = 0; i <= end; i++) { put(steps[i][2]); if (steps[i][1]) S.seen[steps[i][1]] = 1; } } for (let i = 0; i < n; i++) for (const f of this.GAINS[i]) F[f] = true;
    if (n > 2) { for (const r of ['cripta', 'cruce', 'camino']) S.seen[r] = 1; S.heard.sepulturero = S.heard.barragan = 0; } if (n > 3) S.heard.brigida = 0; if (n > 4) { S.upTrago = 0; }
    for (const id of A[3]) { const o = Rooms.parse(ROOMS[id].obj).find(o => o[0] === 'rest'); if (!o) continue; S.room = id; S.rest = { room: id, id: o[1] }; S.at = { obj: o[1] }; F['desc:' + id + ':' + o[1]] = true; S.seen[id] = 1; break; } S.atajo = true; S.silver = [0, 0, 320, 650, 1000, 1300][n - 1]; S.souls = [0, 0, 60, 160, 260, 340][n - 1]; S.log = null; return S;
  },
  start(n) { const slot = [1, 2, 3].find(k => !Camp.read(k)); if (!slot) { $('actNote').textContent = 'No queda ninguna ranura libre. Borra una partida para empezar por aquí.'; return Sfx.play('uiNo'); } Sfx.init(); Sfx.play('learn'); if (n === 2) { Camp.start(slot, null, true); Prologo.wake(); } else Camp.start(slot, n === 1 ? null : this.build(n)); },
  render() { const max = this.max(); $('actNote').textContent = 'Empieza en una ranura libre. Tus otras partidas no cambian.'; $('acts').replaceChildren(...this.LIST.map(([z, name, txt, rooms], i) => { const open = i < max, b = Kit.btn('act', open ? name : 'Por contar', () => this.start(i + 1), { sub: open ? txt : 'Se abre al llegar en cualquier partida', off: open ? '' : 'Todavía no has llegado hasta aquí', snd: '' }); b.prepend(Kit.frame(open ? Materials.view(ROOMS[rooms[0]], 96, 60) : Materials.plate('candado', 96, 60), 'land')); return b; })); },
};
$('go').onclick = () => Title.go(); $('new').onclick = () => Title.fresh(); $('openOpts').onclick = $('pauseOpts').onclick = () => { Sfx.init(); Title.opts(true); }; $('optsBack').onclick = () => Title.opts(false); $('optsReset').onclick = () => Opts.reset(); $('leave').onclick = () => Title.leave();
document.querySelectorAll('#title [data-go]').forEach(b => { b.onclick = () => { Sfx.init(); Sfx.play('uiHoja'); Title.show(b.dataset.go); }; }); document.querySelectorAll('#title .back').forEach(b => { b.onclick = () => { Sfx.play('uiAtras'); Title.show(); }; });
document.querySelectorAll('#title .menu button').forEach(b => b.addEventListener('focus', () => { if (Title.view === 'inicio') Poster.set(b.id === 'go' ? 'go' : b.id === 'new' ? 'nueva' : b.id === 'openOpts' ? 'opts' : b.dataset.go); }));
$('title').addEventListener('pointerdown', () => Sfx.init()); // los navegadores no dejan sonar nada hasta el primer clic
