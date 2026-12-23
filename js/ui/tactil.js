// PANTALLA TÁCTIL. Una palanca que nace bajo el pulgar izquierdo y botones de hierro bajo el derecho.
// No añade reglas: pulsa las mismas acciones que el teclado (js/input.js) y apunta por quien juega cuando no arrastra el dedo.
// Un dedo puede resbalar de un botón a otro sin levantarse: de saltar a dash y de dash a saltar.
Object.assign(ICONS, {
  mira: (g, a, b) => { O(g, 12, 12, 8, a, 0, TAU, 2); for (const [x, y] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) L(g, 12 + x * 5, 12 + y * 5, 12 + x * 11, 12 + y * 11, 2, a); D(g, 12, 12, 1.6, b); },
  salto: (g, a, b) => { P(g, a, [12, 1, 21, 11, 15, 11, 15, 16, 9, 16, 9, 11, 3, 11]); R(g, 5, 19, 14, 3, b); },
  quiebro: (g, a, b) => { for (const x of [2, 9]) P(g, a, [x, 4, x + 5, 4, x + 12, 12, x + 5, 20, x, 20, x + 6, 12]); R(g, 0, 11, 5, 2, b); },
  culata: (g, a, b) => { P(g, b, [2, 14, 9, 9, 13, 13, 7, 21, 3, 21]); P(g, a, [9, 9, 20, 3, 22, 6, 13, 13]); star(g, a, 19, 16, 1.5, 5, 5, 0.4); },
  pausa: (g, a, b) => { for (const x of [6, 14]) { R(g, x, 4, 5, 16, a); R(g, x, 18, 5, 2, b); } },
});
const Touch = {
  on: false, box: null, U: 66, W: 0, H: 0, in: { l: 0, r: 0, t: 0, b: 0 }, size: 1, flip: false, buzz: true, full: true,
  B: {}, id: null, stick: null, x: 0, y: 0, held: null, aim: null, latch: false, wheel: null, fingers: new Map(), seen: null,
  // botón: [x, y desde la esquina de los botones, radio (en unidades), dibujo]
  PLACE: {
    fuego: [1.15, 1.15, 0.76, 'mira'], salto: [2.62, 0.78, 0.58, 'salto'], dash: [2.34, 2, 0.55, 'quiebro'], culata: [1.02, 2.46, 0.5, 'culata'], recarga: [3.78, 1.55, 0.54, 'tambor'], cierre: [4.68, 0.92, 0.36, 'cerrar'], truco: [3.76, 0.48, 0.42, 'estrella'],
    arma: [2.14, 3.12, 0.44, 'tambor'], lazo: [3.36, 2.76, 0.42, 'soga'], ojo: [0.66, 3.5, 0.46, 'ojo'],
    petaca: [-0.66, 3.05, 0.42, 'petaca'], pausa: [0.52, -0.5, 0.36, 'pausa'], mapa: [1.42, -0.5, 0.36, 'mapa'], // x negativa: del lado de la palanca. y negativa: desde arriba
  },
  KEY: { salto: 'Space', dash: 'ShiftLeft', culata: 'KeyF', lazo: 'KeyC', ojo: 'KeyV', petaca: 'KeyG' },
  // Cómo se llaman las cosas cuando no hay teclas
  NAMES: { KeyA: 'la palanca', KeyD: 'la palanca', KeyS: '«abajo»', Space: '«Salto»', ShiftLeft: '«Dash»', Mouse0: '«Disparo»', KeyF: '«Culata»', KeyR: '«Recarga»', KeyE: '«Recarga»', Mouse2: '«Recarga»', Truco: '«Truco»', KeyV: '«Ojo»', KeyG: '«Petaca»', KeyH: '«Petaca»', KeyC: '«Lazo»', KeyM: '«Mapa»', KeyJ: 'el Cuaderno', KeyQ: '«Arma»', Escape: '«Pausa»' },
  SIGNS: {
    s_mover: ['*El pulgar izquierdo anda. «Salto» salta y «Dash» es el quiebro: hacia donde empujes la palanca, incluso en el aire. El dedo puede resbalar de un botón al otro.', '*Debajo, con otra letra: «Salta antes de que el quiebro acabe y te llevas la carrera. En diagonal contra el suelo, más todavía».'],
    s_disparo: ['*«Disparo» tira a quien tengas más a mano. Si arrastras el dedo desde el botón, apuntas tú. También puedes tocar un blanco.', '*«Culata» golpea con el arma. Si golpeas una bala enemiga en el momento justo, se la devuelves.'],
    s_recarga: ['*«Recarga» hace siempre lo que toca: abre el tambor, tira los casquillos, mete una bala, cierra. Mírale el dibujo.', '*Cuando la aguja cruza la franja dorada, la bala entra fina: pega más y atraviesa.'],
    s_plataforma: ['*Empuja la palanca hacia abajo para dejarte caer de una plataforma. Los barriles revientan. La campana llama.'],
    s_ojo: ['*OJO MUERTO. Con «Ojo» el mundo se frena. Toca cada blanco y vuelve a pulsar «Ojo»: el arma los cobra todos.', '*El ojo se llena matando, acertando a la cabeza, devolviendo balas y ejecutando.', '*«Petaca» bebe un trago. Beber lleva su tiempo y te clava al suelo: busca un hueco. Se rellena al descansar.'],
    s_cruce: ['*AL ESTE, Última Agua. AL SUR, nada bueno. ARRIBA, la horca. El mapa está en la esquina, y el cuaderno, en sus pestañas.', '*Debajo, a navaja: «Al oeste no hay nada. No busquéis».'],
    p_mueve: ['*El pulgar izquierdo anda. «Salto» para saltar y «Dash» para esquivar hacia donde empujes.', '*Es la letra de Ruelas: «Y para salir, por la puerta, animales».', '*Debajo contesta Grillo: «El que salta en mitad del quiebro sale antes que la puerta».'],
    p_dispara: ['*Un blanco de paja con una cara pintada. «Disparo» tira al más cercano. Arrastra el dedo desde el botón para apuntar tú, o toca el blanco.', '*«Recarga» hace lo que toca en cada momento: abrir, tirar los casquillos, meter una bala y cerrar.'],
    p_salta: ['*Un mojón con una flecha hecha a navaja y una huella de coyote. La carreta espera arriba.', '*«Culata» da un culatazo. Devuelve balas, si se da a tiempo. «Petaca» echa un trago: cura, pero te deja quieto mientras bebes.'],
  },
  GUNS: {
    revolver: 'Seis cámaras. «Recarga» abre el tambor, expulsa, mete las balas de una en una y cierra. Atrápala en la franja dorada y la bala entra fina.',
    recortada: 'Dos cañones. «Recarga» la quiebra, tira los casquillos y mete los cartuchos. Con los dos dentro, «Doble» dispara ambos a la vez. De cerca corta cualquier ataque y revienta la roca agrietada.',
    carabina: 'Ocho balas y se rellena en cualquier momento. Tras cada tiro, «Recarga» acciona la palanca: a ritmo, cada tercera deja una bala fina.',
    fusil: 'Atraviesa enemigos y tapias. «Recarga» abre el cerrojo, mete un peine entero y lo suelta. Suéltalo en el punto dorado.',
  },
  HELP: [['La mano de andar', ['Apoya el pulgar en cualquier punto de su lado: ahí nace la palanca.', 'Hacia abajo: bajar de una plataforma o derrapar si llevas carrera.', 'La palanca decide hacia dónde va el dash, también en diagonal.']], ['La mano de disparar', ['Toca «Disparo»: tira al más cercano, a la pared en la que te apoyas o hacia abajo si empujas abajo en el aire.', 'Arrastra desde «Disparo»: apuntas tú. Mantenlo y sigue disparando.', 'Toca un blanco, o arrastra desde un hueco vacío y suelta.', 'Resbala de «Dash» a «Salto» sin levantar el dedo.']], ['Lo demás', ['«Recarga» cambia con el arma. Mantenla y mete balas sola, sin afinar.', '«Arma»: un toque vuelve a la anterior; mantener abre la rueda.', 'Con el Ojo Muerto abierto, toca los blancos.', 'El aviso de abajo se toca para hablar, abrir y leer.']]],
  label(c) { return this.NAMES[c]; },
  use(v) {
    if (this.on === v || (v && !this.box)) return; this.on = v; document.body.classList.toggle('touch', v); if (v) { Pad.use(false); this.measure(); if (!history.state?.dw) history.pushState({ dw: 1 }, ''); } else this.drop(); Keys.paint(); UI.cache = {}; if (document.body.classList.contains('ready')) { Render.resize(); if (Game.mode !== 'title') Game.snapCam(); }
  },
  // --- Montaje ---
  boot() {
    const box = this.box = el('div'); box.id = 'touch'; box.setAttribute('aria-hidden', 'true'); const probe = this.probe = el('i', 'probe'); box.append(probe); for (const k in this.PLACE) { const c = document.createElement('canvas'); c.width = c.height = 60; c.className = 'tb ' + k; box.append(c); this.B[k] = { k, c, g: c.getContext('2d'), key: '', down: 0 }; }
    for (const k of ['base', 'pomo']) { const [c, g] = mkCanvas(k === 'base' ? 100 : 48, k === 'base' ? 100 : 48); c.className = 'ts ' + k; if (k === 'base') { D(g, 50, 50, 48, '#0b060866'); O(g, 50, 50, 46, '#8a6748', 0, TAU, 2); for (let i = 0; i < 8; i++) { const a = i * TAU / 8, s = i % 2 ? 1 : 2; P(g, i % 2 ? '#8a6748' : '#d9b25c', spin([-4 * s, 0, 4 * s, 0, 0, 4 * s], a - Math.PI / 2, 50 + Math.cos(a) * 40, 50 + Math.sin(a) * 40)); } } else { D(g, 24, 24, 23, PAL.ink); D(g, 24, 24, 21, PAL.wood[2]); D(g, 23, 22, 17, PAL.wood[3]); D(g, 24, 24, 9, PAL.ink); star(g, PAL.sand[3], 24, 24, 3, 8, 5, -1.57); } box.append(this[k] = c); }
    document.body.append(box, el('div', '', el('div', 'girar'), el('b', '', 'Tumba el teléfono'), el('span', '', 'El oeste es ancho. De pie no cabe.'))); document.body.lastChild.id = 'gira';
    const O_ = { passive: false }; box.addEventListener('touchstart', e => this.start(e), O_); box.addEventListener('touchmove', e => this.move(e), O_); for (const k of ['touchend', 'touchcancel']) box.addEventListener(k, e => this.end(e), O_);
    addEventListener('resize', () => this.on && this.measure()); addEventListener('touchend', () => { if (Sfx.ctx && Sfx.ctx.state !== 'running') Sfx.ctx.resume(); }, { capture: true, passive: true });
    // El botón de atrás de Android pausa o cierra el menú en vez de tirar la partida
    addEventListener('popstate', () => { if (!this.on) return; history.pushState({ dw: 1 }, ''); if (Game.mode !== 'title') onKey({ code: 'Escape', preventDefault() {} }); }); if (matchMedia('(pointer: coarse)').matches && !matchMedia('(any-pointer: fine)').matches) this.use(true);
    // Lo primero que se toque decide: dedo, y aparecen los botones; ratón o teclado, y se van
    addEventListener('touchstart', () => { this.last = performance.now(); this.use(true); }, { capture: true, passive: true }); addEventListener('pointermove', e => { if (e.pointerType === 'mouse' && this.on && performance.now() - (this.last || 0) > 1200 && Math.abs(e.movementX) + Math.abs(e.movementY) > 2) this.use(false); });
    addEventListener('click', () => this.screen(), true); for (const k of ['gesturestart', 'dblclick']) addEventListener(k, e => { if (this.on) e.preventDefault(); }, O_);
    this.offline(); const ios = /iP(hone|od|ad)/.test(navigator.userAgent) && !document.documentElement.requestFullscreen; document.querySelector('.installs').textContent = this.app ? '' : ios ? 'Para jugar a pantalla completa: Compartir, y «Añadir a pantalla de inicio».' : 'Se puede instalar desde el menú del navegador, y entonces funciona también sin conexión.';
    let at = 0; document.querySelector('#title h1').addEventListener('click', () => { const n = performance.now(); if (n - at > 1200) Secret.typed = ''; at = n; Secret.key({ code: 'Digit6' }); }); // sin teclas, el número se escribe llamando a la puerta
  },
  // Sin conexión: solo donde el navegador lo permite (https). En file:// y en local no se guarda nada, para no jugar una versión vieja mientras se programa
  offline() { const S = navigator.serviceWorker; const save = navigator.connection?.saveData; if (!S || !(location.protocol === 'https:' || location.search.includes('sw'))) return; S.register('sw.js', { updateViaCache: 'none' }).then(() => S.ready).then(r => { if (!save) r.active.postMessage('musica'); }).catch(() => {}); },
  // Pantalla completa y tumbada: solo se puede pedir al tocar algo. iPhone no la da; allí hay que añadir el juego a la pantalla de inicio
  sleepless() { if (this.lock || !navigator.wakeLock || document.hidden) return; this.lock = true; navigator.wakeLock.request('screen').then(l => l.addEventListener('release', () => { this.lock = false; }), () => { this.lock = false; }); }, // que no se apague la pantalla en mitad de un diálogo
  get app() { return matchMedia('(display-mode: standalone), (display-mode: fullscreen)').matches || navigator.standalone === true; },
  screen() { if (this.on) this.sleepless(); if (!this.on || !this.full || this.app || document.fullscreenElement || this.asked > 2) return; const r = document.documentElement.requestFullscreen; if (!r) return; this.asked = (this.asked || 0) + 1; r.call(document.documentElement, { navigationUI: 'hide' }).then(() => { this.asked = 0; screen.orientation?.lock?.('landscape').catch(() => {}); }).catch(() => {}); },
  measure() {
    const s = getComputedStyle(this.probe), n = k => parseFloat(s[k]) || 0; this.in = { l: n('paddingLeft'), r: n('paddingRight'), t: n('paddingTop'), b: n('paddingBottom') }; this.W = innerWidth; this.H = innerHeight; const wide = this.W - this.in.l - this.in.r;
    const U = this.U = Math.min(clamp(this.H * 0.17, 46, 92), wide / 11.2) * this.size, f = this.flip, L = this.in.l + 6, R_ = this.in.r + 6, T_ = this.in.t + 6, B_ = Math.max(6, this.in.b * 0.6);
    for (const k in this.PLACE) { const [x, y, r] = this.PLACE[k], b = this.B[k], left = (x < 0) !== f, dx = Math.abs(x) * U; b.x = left ? L + dx : this.W - R_ - dx; b.y = y < 0 ? T_ - y * U : this.H - B_ - y * U; b.r = r * U; const d = b.r * 60 / 26; b.c.style.cssText = `width:${d}px;height:${d}px;left:${b.x - d / 2}px;top:${b.y - d / 2}px`; }
    this.home = { x: f ? this.W - R_ - 1.5 * U : L + 1.5 * U, y: this.H - B_ - 1.4 * U }; for (const [c, k] of [[this.base, 2.3], [this.pomo, 1.05]]) c.style.width = c.style.height = k * U + 'px'; this.knob(); const S = document.documentElement.style; S.setProperty('--tu', U + 'px'); S.setProperty('--pc', (f ? R_ + 5.1 * U + (this.W - L - 2.7 * U - R_ - 5.1 * U) / 2 : (L + 2.7 * U + this.W - R_ - 5.1 * U) / 2) + 'px'); for (const k in this.in) S.setProperty('--in-' + k, this.in[k] + 'px');
  },
  knob() { const s = this.stick || this.home, U = this.U; this.base.style.transform = `translate(${s.x - U * 1.15}px, ${s.y - U * 1.15}px)`; this.pomo.style.transform = `translate(${s.x + this.x * U * 0.75 - U * 0.525}px, ${s.y + this.y * U * 0.75 - U * 0.525}px)`; this.box.classList.toggle('go', !!this.stick); },
  // --- Dedos ---
  hit(x, y, slack = 1.18) { let best = null; for (const k in this.B) { const b = this.B[k]; if (b.off) continue; const d = Math.hypot(x - b.x, y - b.y) / b.r; if (d < slack && (!best || d < best.d)) best = { b, d }; } return best && best.b; },
  start(e) {
    e.preventDefault(); for (const [id, f] of this.fingers) if (![...e.touches].some(t => t.identifier === id)) this.lift(id, f, false); // un gesto del sistema puede llevarse un dedo sin avisar
    this.last = performance.now(); if (!this.on) this.use(true); if (Game.mode !== 'play') return;
    for (const t of e.changedTouches) {
      const x = t.clientX, y = t.clientY, f = { x, y, x0: x, y0: y, at: performance.now(), b: null }, b = this.hit(x, y); this.fingers.set(t.identifier, f);
      if (b && !(Eye.on && !'ojo fuego salto dash pausa'.includes(b.k) && Eye.under(this.world(x, y)))) { this.press(f, b); continue; } // con el Ojo abierto manda el blanco, aunque lo tape un botón
      const q = $('prompt'), r = q.classList.contains('on') && q.getBoundingClientRect(); if (r && x > r.left - 14 && x < r.right + 14 && y > r.top - 14 && y < r.bottom + 20) { Input.press('KeyE'); f.key = 'KeyE'; this.tick(); continue; }
      const mine = this.flip ? x > this.W * 0.58 : x < this.W * 0.42; if (mine && !this.stick && y > this.H * 0.3 && !(Eye.on && Eye.under(this.world(x, y)))) { const U = this.U, m = U * 0.9; this.stick = { x: clamp(x, this.in.l + m, this.W - this.in.r - m), y: clamp(y, m, this.H - m * 0.8), id: t.identifier }; f.stick = true; this.steer(x, y); continue; }
      f.free = true; if (Eye.on) { Eye.mark(this.world(x, y)); f.free = false; }
    }
  },
  move(e) {
    e.preventDefault(); if (Game.mode !== 'play') return; for (const t of e.changedTouches) {
      const f = this.fingers.get(t.identifier); if (!f) continue; f.x = t.clientX; f.y = t.clientY; if (f.stick) { this.steer(f.x, f.y); continue; } if (this.wheel === f) { Input.mx = f.x; Input.my = f.y; continue; }
      const dx = f.x - f.x0, dy = f.y - f.y0, far = Math.hypot(dx, dy); if (f.free || (f.b && f.b.k === 'fuego')) { if (far > this.U * 0.3 || this.aim && this.aim.f === f) this.aim = { f, a: Math.atan2(dy, dx) }; continue; }
      if (f.b && 'salto dash culata'.includes(f.b.k)) { const b = this.hit(f.x, f.y, 1.05); if (b && b !== f.b && 'salto dash culata'.includes(b.k)) { this.release(f); this.press(f, b); } }
    }
  },
  end(e) {
    e.preventDefault(); for (const t of e.changedTouches) {
      const f = this.fingers.get(t.identifier); if (f) this.lift(t.identifier, f, e.type === 'touchend'); }
  },
  lift(id, f, clean) {
    this.fingers.delete(id); if (f.stick) { this.stick = null; this.x = this.y = 0; this.knob(); this.keys(); const w = this.world(f.x, f.y); if (clean && Game.mode === 'play' && !Eye.on && performance.now() - f.at < 200 && Math.hypot(f.x - f.x0, f.y - f.y0) < 12 && this.foes().some(q => Math.abs(q.x - w.x) < q.e.w / 2 + 16 && Math.abs(q.y - w.y) < q.e.h / 2 + 16)) { Input.mx = f.x; Input.my = f.y; this.shot = 0.12; Input.hit.Mouse0 = true; } return; } // un toque breve en un blanco dispara aunque caiga en el lado de andar
    if (f.key) Input.release(f.key); if (f.b) this.release(f);
      if (f.free && Game.mode === 'play' && clean) { if (this.aim && this.aim.f === f) this.point(this.aim.a); else { Input.mx = f.x; Input.my = f.y; this.shot = 0.12; } Input.hit.Mouse0 = true; } if (this.aim && this.aim.f === f) this.aim = null;
  },
  steer(x, y) { const s = this.stick, R0 = this.U * 0.85; let dx = x - s.x, dy = y - s.y, d = Math.hypot(dx, dy); if (d > R0 * 1.35) { const k = d - R0 * 1.35; s.x += dx / d * k; s.y += dy / d * k; dx = x - s.x; dy = y - s.y; d = Math.hypot(dx, dy); } const k = Math.min(1, d / R0) / (d || 1); this.x = dx * k; this.y = dy * k; this.knob(); this.keys(); }, // la palanca sigue al pulgar si se va lejos
  // La palanca pulsa como una cruceta de ocho direcciones
  keys() {
    const n = Math.hypot(this.x, this.y), on = n > 0.28, X = on ? this.x / n : 0, Y = on ? this.y / n : 0, want = { KeyA: X < -0.38, KeyD: X > 0.38, KeyS: Y > 0.5 && n > 0.5, KeyW: Y < -0.5 && this.B.dash.down > 0 }; this.dir = [X, Y];
    for (const c in want) { if (want[c] === !!Input.down[c]) continue; if (!want[c]) { Input.release(c); continue; } Input.press(c); if (c === 'KeyW' || (c === 'KeyS' && Math.abs(X) > 0.38)) Input.hit[c] = false; } // en diagonal no se cae de la plataforma, solo apunta el dash
  },
  tick(ms = 9) { if (this.buzz && navigator.vibrate) try { navigator.vibrate(ms); } catch { /* sin permiso */ } },
  press(f, b) {
    f.b = b; f.x0 = f.x; f.y0 = f.y; b.down++; this.tick(); const g = Game.player.gun; this.keys();
    switch (b.k) {
      case 'fuego': if (Eye.on) { const m = this.next(); if (m) Eye.mark(m); else Sfx.play('nope'); return; } this.look(); Input.press('Mouse0'); f.rep = 0; break;
      case 'recarga': { const s = this.step(); if (!s) return; f.code = s[2]; f.rep = 0; if (g.kind === 'fusil' && s[2] === 'KeyR') { if (g.state === 'open') this.free(); else { this.latch = true; Input.press('KeyR'); } f.code = null; } else Input.press(s[2]); break; }
      case 'cierre': if (g.kind === 'recortada' && g.state === 'closed') { f.code = 'KeyE'; Input.press('KeyE'); } else if (g.kind === 'fusil') this.free(); else { f.code = 'KeyR'; Input.press('KeyR'); } break;
      case 'truco': f.code = 'Mouse2'; Input.press('Mouse2'); if (g.kind === 'carabina' && !(Game.player.coins > 0)) Input.hit.Mouse2 = false; break;
      case 'arma': this.wheel = f; Input.mx = f.x; Input.my = f.y; Input.press('KeyQ'); break;
      case 'pausa': this.drop(); Game.togglePause(); break; case 'mapa': this.drop(); if (Game.camp) onKey({ code: Keys.phys('KeyM') }); break;
      default: f.code = this.KEY[b.k]; Input.press(f.code);
    }
  },
  release(f) { const b = f.b; b.down = Math.max(0, b.down - 1); f.b = null; if (b.k === 'fuego') Input.release('Mouse0'); else if (b.k === 'arma') { this.wheel = null; Input.release('KeyQ'); } else if (f.code) Input.release(f.code); f.code = null; if (b.k === 'dash') this.keys(); },
  free() { this.latch = false; Input.release('KeyR'); },
  drop() { for (const f of this.fingers.values()) if (f.b) this.release(f); this.fingers.clear(); this.stick = this.aim = this.wheel = null; this.latch = false; this.x = this.y = 0; for (const k in this.B) this.B[k].down = 0; Input.clear(); if (this.box) this.knob(); },
  // --- Puntería ---
  world(x, y) { const k = View.dpr / View.s; return { x: x * k + Game.cam.x, y: y * k + Game.cam.y }; },
  at(x, y) { const k = View.s / View.dpr; Input.mx = (x - Game.cam.x) * k; Input.my = (y - Game.cam.y) * k; }, point(a) { const p = Game.player; this.at(p.sx + Math.cos(a) * 105, p.sy + Math.sin(a) * 105); this.shot = 0.12; },
  foes() { const p = Game.player, c = Game.cam, s = this.x > 0.3 ? 1 : this.x < -0.3 ? -1 : 0, L = []; for (const e of Game.enemies) { if (e.dead || e.under || e.asleep || e.rising > 0) continue; const x = e.x, y = e.y - e.h * 0.6; if (x < c.x - 10 || x > c.x + View.w + 10 || y < c.y - 10 || y > c.y + View.h + 10 || !World.sees(p.sx, p.sy, x, y)) continue; const d = Math.hypot(x - p.sx, y - p.sy); L.push({ e, x, y, d: d * (s && Math.sign(x - p.x) !== s ? 1.5 : 1) * (e.kind === 'dummy' ? 2 : 1) }); } return L.sort((a, b) => a.d - b.d); },
  next() { return this.foes().find(q => !Eye.marks.some(m => m.o === q.e)) || this.foes()[0]; },
  // Adónde mira el arma si nadie la guía: abajo si se cae empujando abajo, la pared en la que uno se apoya, la moneda en el aire, el más cercano
  look() {
    const p = Game.player, [X, Y] = this.dir || [0, 0], air = !p.ground; if (this.aim) return this.point2(this.aim.a); if (this.shot > 0) return;
    if (air && Y > (p.gun.kind === 'recortada' ? 0.5 : 0.85)) return this.at(p.sx + 0.5 * p.face, p.sy + 105); const s = Math.sign(X); if (air && Math.abs(X) > 0.38 && Y < 0.6 && Feats.wall(p, s)) return this.at(p.sx + s * 60, p.sy + 4);
    const c = Game.shots.find(b => b.kind === 'coin' && b.mine !== false && Math.hypot(b.x - p.x, b.y - p.y) < 220); if (c) return this.at(c.x, c.y); const q = this.foes()[0]; if (q) { this.seen = q.e; return this.at(q.x, q.y); } if (Y < -0.85) return this.at(p.sx + p.face * 2, p.sy - 105); const f = s || p.face; this.at(p.sx + f * 105, p.sy);
  },
  point2(a) { const p = Game.player; this.at(p.sx + Math.cos(a) * 105, p.sy + Math.sin(a) * 105); },
  // --- Recarga de un solo botón: el paso que toca, con su dibujo ---
  step() { const L = UI.steps(Game.player.gun).filter(Boolean), g = Game.player.gun; if (g.state === 'opening' || g.state === 'closing') return null; return L.find(s => s[4] && s[3]) || L.find(s => s[3] && s[0] !== 'cerrar') || L.find(s => s[3]) || null; },
  poll(dt) {
    if (!this.on) return; if (Game.mode !== 'play') { if (this.fingers.size || this.latch) this.drop(); return; } const p = Game.player, g = p.gun; this.shot = Math.max(0, (this.shot || 0) - dt); if (this.latch && (g.kind !== 'fusil' || p.dead)) this.free();
    if (!this.wheel && !Wheel.on) this.look();
    for (const f of this.fingers.values()) { if (!f.b) continue; f.rep = (f.rep || 0) + dt;
      if (f.b.k === 'fuego' && !Eye.on && f.rep > 0.26 && !(g.kind === 'revolver' && Game.skills.fan) && g.state === 'closed' && g.nextLive() >= 0 && !(g.cool > 0) && !(g.lever > 0)) Input.hit.Mouse0 = true;
      if (f.b.k === 'recarga' && f.rep > 0.4) { const s = this.step(); if (s && s[0] !== 'cerrar' && s[0] !== 'abrir' && s[2] === 'Mouse2' && g.since > g.seatEnd * 1.15 && !(g.fumbleT > 0) && !(g.lever > 0)) Input.hit.Mouse2 = true; if (s && s[0] === 'mecanismo' && g.inLever) Input.hit.KeyE = true; } }
    this.paint(p, g);
  },
  // --- Dibujo: solo se repinta el botón que cambia ---
  paint(p, g) {
    const C = Game.camp, s = this.step(), own = C && Special.own(g.kind), coin = p.coins > 0, cd = own ? Special.cd[g.kind] || 0 : 0, n = Object.values(p.guns).filter(Boolean).length, two = g.kind === 'recortada' && g.state === 'closed' && g.loaded === 2, open = g.state === 'open';
    const put = (k, on, ic, tone, ring = -1, mark = '', col = PAL.ember[3], zone = null) => {
      const b = this.B[k]; if (b.off !== !on) { b.off = !on; b.c.classList.toggle('off', !on); } if (!on) return; const key = [ic, tone, Math.round(ring * 40), mark, b.down > 0, zone && zone.map(z => Math.round(z * 40))].join(); if (b.key === key) return; b.key = key; const q = b.g, d = b.down > 0; q.clearRect(0, 0, 60, 60);
      D(q, 30, 30, 26, PAL.ink); D(q, 30, 30, 24, d ? PAL.crimson[2] : PAL.wood[1]); D(q, 30, 29, 21, d ? PAL.crimson[3] : PAL.wood[2]); O(q, 30, 30, 23, d ? PAL.ember[3] : PAL.steel[2], 0, TAU, 2); if (!d) O(q, 30, 30, 23, PAL.steel[4], 3.6, 5.4, 1); if (zone) O(q, 30, 30, 23, PAL.ember[3], -1.571 + zone[0] * TAU, -1.571 + zone[1] * TAU, 5); if (ring >= 0) { if (zone) { const a = -1.571 + ring * TAU; L(q, 30 + Math.cos(a) * 15, 30 + Math.sin(a) * 15, 30 + Math.cos(a) * 27, 30 + Math.sin(a) * 27, 5, PAL.ink); L(q, 30 + Math.cos(a) * 16, 30 + Math.sin(a) * 16, 30 + Math.cos(a) * 26, 30 + Math.sin(a) * 26, 3, '#ffffff'); } else O(q, 30, 30, 23, col, -1.571, -1.571 + TAU * Math.min(0.999, ring), 4); }
      if (ic[0] === '=') { const w = ic.slice(1); q.imageSmoothingEnabled = false; const [t, h] = mkCanvas(100, 50, true); Wheel.gun(h, w, p.guns[w], 50, 25, true); q.drawImage(t, 5, 18, 50, 25); } else q.drawImage(Icons.outlined(ic, tone), 16, 16); if (mark !== '') { const w = Words.get(String(mark), 15, PAL.bone[4], { th: 2 }); q.drawImage(w, 58 - w.width, 59 - w.height); }
    };
    put('fuego', true, 'mira', Eye.on ? 'violeta' : g.loaded ? 'hueso' : 'gris', g.loaded / g.cap, '', PAL.sand[3]); put('salto', true, 'salto', 'hueso'); put('dash', true, 'quiebro', p.dashes >= 1 ? 'bronce' : 'gris', Math.min(1, p.dashes / p.maxDash), '', PAL.sand[4]); put('culata', true, 'culata', p.whipCd > 0 ? 'gris' : 'hueso');
    const full = g.seatEnd * 1.45, ritmo = s && s[2] === 'Mouse2' && g.since < full, lev = s && s[0] === 'mecanismo', bolt = g.kind === 'fusil' && open && s && s[0] === 'cerrar' && !g.busy; put('recarga', !!s || g.state !== 'closed', s ? (s[0] === 'peine' ? 'bala' : s[0]) : 'tambor', s ? (s[4] ? 'bronce' : 'hueso') : 'gris', ritmo ? g.since / full : lev ? g.leverT / WEAPON.carabina.lever : bolt ? Math.min(1, g.t / 0.5) : g.fumbleT > 0 ? g.fumbleT / CFG.gun.fumble : -1, s && s[2] === 'Mouse2' ? g.loaded : '', PAL.crimson[4], ritmo ? [g.seatMin / full, g.seatEnd / full] : lev ? [g.W[0] / WEAPON.carabina.lever, g.W[1] / WEAPON.carabina.lever] : bolt ? [g.W[0] / 0.5, g.W[1] / 0.5] : null);
    put('cierre', two || (open && s && s[0] !== 'cerrar'), two ? 'cartucho' : 'cerrar', two ? 'rojo' : 'hueso', -1, two ? 'x2' : ''); put('truco', own || coin, coin ? 'moneda' : 'estrella', coin || cd <= 0 ? 'bronce' : 'gris', coin ? -1 : cd > 0 ? 1 - cd / (Special.max || 5) : 1, coin ? p.coins : '');
    put('arma', n > 1, '=' + g.kind, 'hueso'); put('lazo', C && Camp.has('h_lazo'), 'soga', p.lassoCd > 0 ? 'gris' : 'bronce'); put('ojo', !!C, 'ojo', Eye.on ? 'rojo' : Eye.v >= CFG.eye.min ? 'violeta' : 'gris', C ? clamp(Eye.v / Eye.max, 0, 1) : 0, '', Eye.on ? PAL.crimson[4] : PAL.violet[3]); put('petaca', !!C, 'petaca', C && Camp.S.flasks ? 'bronce' : 'gris', p.drinking ? 1 - p.flaskT / p.flaskMax : -1, C ? Camp.S.flasks : ''); put('pausa', true, 'pausa', 'hueso'); put('mapa', !!C, 'mapa', 'hueso');
  },
  // Lo dibujado en el lienzo se muda: salud arriba, arma debajo y lejos de los pulgares
  hud(g, t, w, h) {
    const p = Game.player, u = View.dpr / View.s * A / View.hud, f = this.flip, l = this.in.l * u, r = this.in.r * u, go = (x, y, fn) => { g.save(); g.translate(Math.round(x), Math.round(y)); fn(); g.restore(); }, W = Math.round(p.maxHp * 1.5), X = f ? w - r - 180 : l;
    go(f ? w - r - W - 200 : l - 134, 36 - (h - 28), () => Hud.vitals(g, p, h, Game.camp)); go(X, 56 - (h - 142), () => Hud.gun(g, t, h, w)); go(f ? w - r - 210 - 40 * 3 : l + 162, 84 - (h - 164), () => Hud.effects(g, p, h)); if (Game.camp) Hud.foe(g, t, h, w);
    if (this.aim && !Eye.on) { const k = A / View.hud, x = (p.sx - Game.cam.x) * k, y = (p.sy - Game.cam.y) * k, c = Math.cos(this.aim.a), s = Math.sin(this.aim.a); for (let i = 3; i < 26; i++) if ((i + Math.floor(t * 12)) % 3) R(g, x + c * i * 11 - 1, y + s * i * 11 - 1, 3, 3, i < 16 ? PAL.ember[3] : PAL.ember[1]); }
  },
  help() { return this.HELP.map(([t, L]) => el('div', 'keygroup', el('h4', '', t), el('ul', '', ...L.map(s => el('li', '', s))))); },
};
