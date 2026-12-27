// CUENTAS. El libro de registro del sepulturero: nombre, contraseña y seis palabras por si se olvida.
// Con sesión, las partidas viven en este equipo y además en la nube (/api). Sin red, sin servidor o sin querer, el juego es el de siempre.
const slim = t => t.normalize('NFKC').toLowerCase();

// PERFIL: lo que no pertenece a una partida. Logros, mejores marcas y cuentas de toda la vida. Al juntar dos copias nunca se pierde nada
const Perfil = {
  KEY: 'seis-tumbas-perfil', d: null,
  blank: () => ({ v: 1, logros: {}, marcas: {}, cuentas: {} }),
  clean(o) { const b = this.blank(); if (!o || typeof o !== 'object') return b; for (const k of ['logros', 'marcas', 'cuentas']) if (o[k] && typeof o[k] === 'object') for (const i in o[k]) if (Number.isFinite(o[k][i])) b[k][i] = o[k][i]; return b; },
  load() { let o = null; try { o = JSON.parse(localStorage.getItem(this.KEY + Cloud.tail)); } catch {} this.d = this.clean(o); if (Game.best) this.d.marcas.oleadas = Math.max(this.d.marcas.oleadas || 0, Game.best); },
  save() { try { localStorage.setItem(this.KEY + Cloud.tail, JSON.stringify(this.d)); } catch {} Cloud.touch(0); },
  // Las marcas de tiempo (t:…) mejoran bajando; las demás, subiendo
  join(o) { o = this.clean(o); for (const k in o.logros) this.d.logros[k] = Math.min(this.d.logros[k] || Infinity, o.logros[k]); for (const k in o.marcas) { const a = this.d.marcas[k], b = o.marcas[k]; this.d.marcas[k] = a === undefined ? b : k.startsWith('t:') ? Math.min(a, b) : Math.max(a, b); } for (const k in o.cuentas) this.d.cuentas[k] = Math.max(this.d.cuentas[k] || 0, o.cuentas[k]); },
  mark(k, v) { const a = this.d.marcas[k], best = a === undefined || (k.startsWith('t:') ? v < a : v > a); if (best) { this.d.marcas[k] = v; this.save(); } return best; },
  add(k, n = 1) { this.d.cuentas[k] = (this.d.cuentas[k] || 0) + n; this.dirty = true; return this.d.cuentas[k]; }, n(k) { return this.d.marcas[k] ?? this.d.cuentas[k] ?? 0; },
};

const Cloud = {
  NAME: 'seis-tumbas-cuenta', WAIT: 15, name: null, live: false, state: 'no', view: 'mirando', words: null, last: {}, due: {}, msg: '',
  get tail() { return this.name ? '@' + slim(this.name) : ''; },
  get web() { return /^https?:$/.test(location.protocol); },
  // Lo que se recuerda de la última vez que este equipo y la nube estuvieron de acuerdo: { base: {ranura: cuándo}, fuera: [ranuras borradas sin avisar] }
  memo() { let o = null; try { o = JSON.parse(localStorage.getItem('seis-tumbas-nube' + this.tail)); } catch {} return { base: {}, fuera: [], ...o }; }, keep(m) { try { localStorage.setItem('seis-tumbas-nube' + this.tail, JSON.stringify(m)); } catch {} },
  who(n) { this.name = n; try { n ? localStorage.setItem(this.NAME, n) : localStorage.removeItem(this.NAME); } catch {} Perfil.load(); },
  async ask(path, d, { ms = 9000, keepalive = false } = {}) {
    const c = new AbortController(), t = setTimeout(() => c.abort(), ms);
    try { const r = await fetch('api/' + path, { method: d ? 'POST' : 'GET', credentials: 'same-origin', cache: 'no-store', keepalive, signal: c.signal, headers: d ? { 'Content-Type': 'application/json', 'X-Deadwood': '1' } : {}, body: d ? JSON.stringify(d) : undefined }), j = await r.json().catch(() => null); if (!j) return { n: r.status === 200 ? 404 : r.status }; return { ...j, n: r.status }; }
    catch { return { n: 0, error: 'No hay línea con el registro. Mira tu conexión.' }; } finally { clearTimeout(t); }
  },
  // --- Al abrir el juego ---
  boot() { try { this.name = localStorage.getItem(this.NAME) || null; this.guest = localStorage.getItem(this.NAME + '-no') === '1'; } catch {} Perfil.load(); },
  async start() { // lo llama boot() cuando la portada ya está puesta
    if (!this.web) return; if (!this.name && !this.guest) { this.view = 'mirando'; Title.show('registro'); }
    const r = await this.ask('cuenta', null, { ms: 5000 }), here = Title.view === 'registro';
    if (r.n !== 200) { this.state = this.name ? 'sinred' : 'no'; if (here) Title.show(); return this.label(); }
    this.state = 'si'; if (r.nombre) { this.live = true; if (r.nombre !== this.name) this.who(r.nombre); await this.sync(); if (here || Title.view === 'inicio') Title.show(); }
    else if (this.name) { this.old = this.name; this.go('entrar', 'La sesión ha caducado. Firma otra vez.'); } else if (!this.guest) this.go('entrar'); this.label();
  },
  label() { const b = $('account'); b.hidden = !(this.state === 'si' || this.name); b.textContent = this.name ? 'Registro: ' + this.name : 'Entrar en el registro'; },
  // --- Subir ---
  touch(n) { if (this.live && (n === 0 || [1, 2, 3].includes(n))) this.due[n] = this.due[n] || performance.now(); },
  tick() { if (!this.live) return; for (const n in this.due) if (!this.busy && performance.now() - Math.max(this.due[n], (this.last[n] || -1e9) + this.WAIT * 1000 - 1500) > 1500) this.push(+n); },
  body(n) { if (n === 0) return { cuando: Date.now(), datos: Perfil.d }; let S = null; try { S = JSON.parse(localStorage.getItem(Camp.key(n))); } catch {} return S && S.v === 1 ? { cuando: S.when || 1, datos: S } : null; },
  async push(n, keepalive) {
    const b = this.body(n); delete this.due[n]; if (!b) return; this.last[n] = performance.now(); this.busy = true; const big = keepalive && JSON.stringify(b).length > 60000, tail = this.tail, r = await this.ask('partidas', { accion: 'guardar', ranura: n, ...b }, { keepalive: keepalive && !big }); this.busy = false; if (tail !== this.tail) return;
    if (r.n === 200) { const m = this.memo(); m.base[n] = b.cuando; this.keep(m); this.fail = false; }
    else if (r.n === 401) { this.live = false; UI.news('Registro', 'La sesión ha caducado', 'La partida se guarda en este equipo. Vuelve a entrar desde la portada'); }
    else if (r.n === 409 && n) { if (!this.fork) UI.news('Registro', 'Esta partida también avanza en otro sitio', 'Al volver a la portada se guardarán las dos'); this.fork = true; }
    else if (r.n === 409) { Perfil.join(r.partida?.datos); Perfil.save(); }
    else if (!this.fail) { this.fail = true; UI.news('Registro', 'No hay línea', 'La partida se guarda en este equipo y subirá cuando vuelva'); this.touch(n); }
    else this.touch(n);
  },
  // De vuelta en la portada: subir lo pendiente y, si otro equipo ha avanzado, ponerse de acuerdo
  async back() { if (!this.live) return; if (!this.fork) for (const n in this.due) await this.push(+n); if (Game.mode === 'title') { await this.sync(); if (Title.view === 'inicio' && Game.mode === 'title') { Title.show(); if (this.msg) UI.say(this.msg); } } },
  flush(keepalive) { if (this.live) for (const n in this.due) this.push(+n, keepalive); },
  gone(n) { if (!this.name || ![1, 2, 3].includes(n)) return; const m = this.memo(); delete m.base[n]; if (!m.fuera.includes(n)) m.fuera.push(n); this.keep(m); delete this.due[n]; if (this.live) this.ask('partidas', { accion: 'borrar', ranura: n }).then(r => { if (r.n !== 200) return; const q = this.memo(); q.fuera = q.fuera.filter(k => k !== n); this.keep(q); }); },
  // --- Poner de acuerdo este equipo y la nube. Solo en la portada: nadie cambia una partida mientras se juega ---
  async sync() {
    if (!this.live || this.syncing) return; this.syncing = true; const r = await this.ask('partidas'); this.syncing = false; if (r.n === 401) { this.live = false; return; } if (r.n !== 200 || Game.mode !== 'title') return;
    const m = this.memo(), up = [], C = {}, put = (n, S) => { try { localStorage.setItem(Camp.key(n), JSON.stringify(S)); } catch {} }; for (const p of r.partidas) C[p.ranura] = p; this.note = '';
    for (const n of m.fuera) { if (C[n] && !this.body(n)) await this.ask('partidas', { accion: 'borrar', ranura: n }); if (!this.body(n)) delete C[n]; } m.fuera = [];
    if (C[0]) Perfil.join(C[0].datos); up.push(0);
    for (const n of [1, 2, 3]) {
      const L = this.body(n), R_ = C[n], base = m.base[n] || 0; if (!L && !R_) { delete m.base[n]; continue; }
      if (!R_) { if (L && base && L.cuando <= base) { try { localStorage.removeItem(Camp.key(n)); } catch {} delete m.base[n]; } else up.push(n); continue; } // se borró en otro equipo, o aún no ha subido
      if (!L) { put(n, R_.datos); m.base[n] = R_.cuando; continue; }
      if (L.cuando === R_.cuando) { m.base[n] = R_.cuando; continue; } const same = L.datos.uid && L.datos.uid === R_.datos.uid;
      if (same && L.cuando <= base) { put(n, R_.datos); m.base[n] = R_.cuando; continue; } if (same && R_.cuando <= base) { up.push(n); continue; }
      // Han avanzado las dos por separado: ninguna se tira
      const free = [1, 2, 3].find(k => !this.body(k) && !C[k]), mine = L.datos; put(n, R_.datos); m.base[n] = R_.cuando;
      if (free) { mine.uid = Cloud.uid(); put(free, mine); up.push(free); this.note = `Había dos partidas distintas en la ranura ${n}. La de este equipo está ahora en la ${free}.`; }
      else if (L.cuando > R_.cuando) { put(n, mine); up.push(n); this.spare(R_.datos); this.note = `Había dos partidas distintas en la ranura ${n} y ninguna libre. Se queda la más reciente; la otra se guarda aparte en este equipo.`; }
      else { this.spare(mine); this.note = `Había dos partidas distintas en la ranura ${n} y ninguna libre. Se queda la de la nube, más reciente; la otra se guarda aparte en este equipo.`; }
    }
    this.keep(m); this.fork = false; Perfil.save(); for (const n of up) { this.due[n] = 1; this.last[n] = -1e9; } this.msg = this.note;
  },
  spare(S) { try { localStorage.setItem('seis-tumbas-aparte' + this.tail, JSON.stringify(S)); } catch {} },
  uid: () => Math.random().toString(36).slice(2, 10) + Date.now().toString(36),
  // Las partidas que ya había en este equipo sin cuenta entran con quien firma, si caben
  adopt() { const list = []; for (const n of [1, 2, 3]) { let S = null; try { S = JSON.parse(localStorage.getItem('seis-tumbas-partida-' + n)); } catch {} if (S && S.v === 1) list.push(S); } let k = 0; for (const S of list) { if ([1, 2, 3].some(n => this.body(n)?.datos.uid === S.uid && S.uid)) continue; const n = [1, 2, 3].find(n => !this.body(n)); if (!n) break; S.uid = S.uid || this.uid(); try { localStorage.setItem(Camp.key(n), JSON.stringify(S)); k++; this.touch(n); this.due[n] = 1; } catch {} } try { Perfil.join(JSON.parse(localStorage.getItem(Perfil.KEY))); } catch {} Perfil.save(); return k; },
  hasOwn() { return [1, 2, 3].some(n => { try { return !!localStorage.getItem('seis-tumbas-partida-' + n); } catch { return false; } }); },

  // --- El libro ---
  go(v, err = '') { this.view = v; this.err = err; if (Title.view !== 'registro') Title.show('registro'); else { this.render(); this.focus(); } },
  focus() { const q = $('ledger').querySelector('[data-first]') || $('ledger').querySelector('button'); if (q) { Kit.mute = true; q.focus({ preventScroll: true }); Kit.mute = false; } },
  open() { if (this.view === 'mirando' && this.state !== 'no') this.view = 'entrar'; if (this.name && this.live && this.view !== 'palabras') this.view = 'dentro'; this.render(); },
  leave() { this.view = 'entrar'; this.err = ''; Title.show(); },
  stay() { try { localStorage.setItem(this.NAME + '-no', '1'); } catch {} this.guest = true; if (this.name) this.who(null); this.live = false; this.view = 'entrar'; Title.show(); this.label(); },
  field(id, label, type, auto, hint) { const q = Object.assign(el('input'), { id: 'lg-' + id, type, name: id, autocomplete: auto, spellcheck: false, required: true, maxLength: id === 'palabras' ? 200 : id === 'nombre' ? 20 : 200 }); q.setAttribute('autocapitalize', 'none'); const l = el('label', 'line', el('span', '', label), q, hint && el('small', '', hint)); l.dataset.id = id; return l; },
  form(rows, main, fn) {
    const say = el('p', 'ink-err', this.err || ''); say.setAttribute('role', 'alert'); const ok = Kit.btn('main', main, null, { icon: 'pluma', snd: '' }), f = el('form', '', ...rows, say, el('div', 'acts', ok)); ok.type = 'submit'; f.noValidate = true; f.setAttribute('action', '#'); const first = f.querySelector('input'); if (first) first.dataset.first = 1;
    f.onsubmit = async e => {
      e.preventDefault(); if (this.wait) return; const v = {}; for (const q of f.querySelectorAll('input')) v[q.name] = q.type === 'checkbox' ? q.checked : q.value; const no = (m, id) => { say.textContent = m; Sfx.play('uiNo'); const q = id && f.querySelector('#lg-' + id); if (q) q.focus(); Kit.shake(ok); };
      this.wait = true; ok.classList.add('busy'); const r = await fn(v, no); this.wait = false; ok.classList.remove('busy'); if (r && r.n && r.n >= 300 || r && r.n === 0) no(r.error || 'El registro no contesta.', r.campo);
    }; return f;
  },
  async inside(r, bring) { const adoptar = bring && this.hasOwn(); this.live = true; this.guest = false; try { localStorage.removeItem(this.NAME + '-no'); } catch {} this.due = {}; this.last = {}; this.msg = ''; this.who(r.nombre); await this.sync(); if (adoptar) { const k = this.adopt(); if (k) this.msg = k === 1 ? 'La partida de este equipo ya está a tu nombre.' : `Las ${k} partidas de este equipo ya están a tu nombre.`; } this.label(); Sfx.play('learn'); },
  bring() { if (!this.hasOwn()) return null; const q = Object.assign(el('input'), { type: 'checkbox', name: 'traer', checked: true, id: 'lg-traer' }), l = el('label', 'line check', q, el('span', '', 'Traer conmigo las partidas de este equipo')); return l; },
  render() {
    const box = $('ledger'), V = this.view, link = (t, v) => Kit.btn('link', t, () => { Sfx.play('uiHoja'); this.go(v); }, { snd: '' }), guest = Kit.btn('side', 'Jugar sin cuenta', () => this.stay(), { icon: 'bota', snd: 'uiAtras' }), min = v => v.clave.length < 8;
    const P_ = {
      mirando: () => [el('h3', '', 'Un momento'), el('p', '', 'El sepulturero pasa las hojas con el dedo mojado. Busca si ya estuviste aquí.'), guest],
      entrar: () => [el('h3', '', '«¿Nombre?»'), el('p', '', 'El sepulturero no levanta la vista del libro. Con tu nombre encontrará tus partidas desde cualquier equipo.'),
        this.form([this.field('nombre', 'Nombre', 'text', 'username'), this.field('clave', 'Contraseña', 'password', 'current-password'), this.bring()], 'Entrar', async (v, no) => { if (!v.nombre.trim()) return no('Hace falta un nombre. Aunque sea falso.', 'nombre'); if (!v.clave) return no('Falta la contraseña.', 'clave'); const r = await this.ask('cuenta', { accion: 'entrar', nombre: v.nombre, clave: v.clave }); if (r.n === 200) { await this.inside(r, v.traer); Title.show(); } return r; }),
        el('div', 'links', link('Firmar por primera vez', 'firmar'), link('He olvidado la contraseña', 'olvido')), guest],
      firmar: () => [el('h3', '', 'Una línea en blanco'), el('p', '', '«Pon el que quieras. Aquí nadie ha comprobado nunca un nombre». No hace falta correo ni nada más.'),
        this.form([this.field('nombre', 'Nombre', 'text', 'username', 'De 3 a 20 letras o números.'), this.field('clave', 'Contraseña', 'password', 'new-password', '8 letras o más.'), this.field('otra', 'Otra vez', 'password', 'new-password'), this.bring()], 'Firmar', async (v, no) => { if (v.nombre.trim().length < 3) return no('El nombre lleva de 3 a 20 letras o números.', 'nombre'); if (min(v)) return no('La contraseña necesita al menos 8 letras.', 'clave'); if (v.clave !== v.otra) return no('Las dos contraseñas no son iguales.', 'otra'); const r = await this.ask('cuenta', { accion: 'crear', nombre: v.nombre, clave: v.clave }); if (r.n === 201) { this.words = r.palabras; await this.inside(r, v.traer); this.go('palabras'); return null; } return r; }),
        el('div', 'links', link('Ya tengo un nombre', 'entrar')), guest],
      olvido: () => [el('h3', '', 'Seis palabras'), el('p', '', 'Te las dieron al firmar, una por tumba. Escríbelas en orden; las tildes y las mayúsculas dan igual.'),
        this.form([this.field('nombre', 'Nombre', 'text', 'username'), this.field('palabras', 'Las seis palabras', 'text', 'off'), this.field('clave', 'Contraseña nueva', 'password', 'new-password', '8 letras o más.')], 'Recuperar mi nombre', async (v, no) => { if (!v.nombre.trim()) return no('¿Qué nombre buscamos?', 'nombre'); if (v.palabras.split(/[^\p{L}]+/u).filter(Boolean).length !== 6) return no('Tienen que ser seis. Ni una más, ni una menos.', 'palabras'); if (min(v)) return no('La contraseña necesita al menos 8 letras.', 'clave'); const r = await this.ask('cuenta', { accion: 'recuperar', nombre: v.nombre, palabras: v.palabras, clave: v.clave }); if (r.n === 200) { this.words = r.palabras; await this.inside(r); this.go('palabras'); return null; } return r; }),
        el('div', 'links', link('Volver', 'entrar'))],
      palabras: () => { const w = this.words || [], ok = Kit.btn('main', 'Las tengo apuntadas', () => { this.words = null; this.view = 'dentro'; Title.show(); }, { icon: 'sello', snd: 'uiSello' }); ok.dataset.first = 1; return [el('h3', '', `Seis tumbas, ${this.name}`), el('p', '', 'Si olvidas la contraseña, estas seis palabras en este orden son la única forma de volver. Apúntalas en papel. El libro no las guarda a la vista y no volverá a enseñarlas.'), el('ol', 'tombs', ...w.map((x, i) => el('li', '', el('i', '', ['I', 'II', 'III', 'IV', 'V', 'VI'][i]), el('b', '', x)))), el('div', 'acts', ok, navigator.clipboard && Kit.btn('side', 'Copiar', async e => { try { await navigator.clipboard.writeText(w.join(' ')); UI.say('Copiadas. Pégalas donde no las pierdas'); $('ledger').querySelector('.ink-err').textContent = 'Copiadas. Pégalas en un sitio seguro.'; } catch {} }, { icon: 'papel' })), el('p', 'ink-err', '')]; },
      dentro: () => { const n = [1, 2, 3].filter(k => this.body(k)).length; return [el('h3', '', this.name), el('p', '', this.live ? `${n ? n === 1 ? 'Una partida' : n + ' partidas' : 'Ninguna partida todavía'} a tu nombre. Se guardan en este equipo y en el registro a la vez.` : 'Sin línea con el registro. Tus partidas se guardan en este equipo y subirán cuando vuelva.'), this.msg && el('p', 'ink-err', this.msg),
        el('div', 'acts', Kit.btn('main', 'Jugar', () => Title.show(), { icon: 'tambor' }), Kit.btn('side', 'Salir del registro', async () => { this.flush(); await this.ask('cuenta', { accion: 'salir' }); this.live = false; this.who(null); this.view = 'entrar'; this.label(); this.go('entrar'); }, { icon: 'puerta' })), this.live && el('div', 'links', link('Pedir seis palabras nuevas', 'nuevas'), link('Borrar mi cuenta', 'borrar'))]; },
      nuevas: () => [el('h3', '', 'Palabras nuevas'), el('p', '', 'Las de antes dejarán de valer.'), this.form([this.field('clave', 'Tu contraseña', 'password', 'current-password')], 'Dame otras seis', async v => { const r = await this.ask('cuenta', { accion: 'palabras', clave: v.clave }); if (r.n === 200) { this.words = r.palabras; this.go('palabras'); return null; } return r; }), el('div', 'links', link('Volver', 'dentro'))],
      borrar: () => [el('h3', '', 'Arrancar la hoja'), el('p', '', 'Se borran tu nombre y las partidas guardadas en el registro. No se puede deshacer. Las de este equipo se quedan, sin nombre, si hay sitio.'), this.form([this.field('clave', 'Tu contraseña', 'password', 'current-password')], 'Borrar mi cuenta para siempre', async v => { const r = await this.ask('cuenta', { accion: 'borrar', clave: v.clave }); if (r.n !== 200) return r; const mine = [1, 2, 3].map(n => this.body(n)?.datos).filter(Boolean), P0 = Perfil.d; this.live = false; for (const n of [1, 2, 3]) try { localStorage.removeItem(Camp.key(n)); } catch {} try { localStorage.removeItem('seis-tumbas-nube' + this.tail); localStorage.removeItem(Perfil.KEY + this.tail); } catch {} this.who(null); for (const S of mine) { const n = [1, 2, 3].find(k => !this.body(k)); if (n) try { localStorage.setItem(Camp.key(n), JSON.stringify(S)); } catch {} } Perfil.join(P0); Perfil.save(); this.label(); this.go('entrar', 'La hoja está arrancada. Queda la marca, como siempre.'); return null; }), el('div', 'links', link('Volver', 'dentro'))],
    }; box.dataset.v = V; box.replaceChildren(...(P_[V] || P_.entrar)().filter(Boolean)); this.err = '';
  },
};
addEventListener('online', () => { if (Cloud.name && !Cloud.live && Game.mode === 'title' && Title.view === 'inicio') Cloud.start(); });
document.addEventListener('visibilitychange', () => { if (document.hidden) setTimeout(() => Cloud.flush(true), 0); });
