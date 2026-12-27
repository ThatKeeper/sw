// CONTROLES. Traduce lo que se pulsa (tecla, botón del ratón o del mando) a la acción que el juego entiende.
// El juego sigue preguntando por KeyR, Mouse0…: aquí se decide qué tecla física es «KeyR» para quien juega.
const ACTIONS = [ // código que usa el juego, nombre, grupo, botón del mando
  ['KeyA', 'Ir a la izquierda', 'Moverse'], ['KeyD', 'Ir a la derecha', 'Moverse'], ['Space', 'Saltar', 'Moverse', 0], ['ShiftLeft', 'Dash', 'Moverse', 1], ['KeyS', 'Bajar de una plataforma', 'Moverse'], ['KeyC', 'Lazo', 'Moverse', 14],
  ['Mouse0', 'Disparar', 'Arma', 7], ['KeyF', 'Culatazo', 'Arma', 5], ['KeyR', 'Abrir y cerrar el arma', 'Arma', 3], ['KeyE', 'Expulsar, palanca o usar', 'Arma', 2], ['Mouse2', 'Cargar una bala', 'Arma', 6], ['KeyQ', 'Rueda de armas', 'Arma', 4],
  ['Digit1', 'Revólver', 'Arma'], ['Digit2', 'Escopeta', 'Arma'], ['Digit3', 'Carabina', 'Arma'], ['Digit4', 'Fusil', 'Arma'], ['KeyV', 'Ojo Muerto', 'Cuerpo', 11], ['KeyG', 'Beber de la petaca', 'Cuerpo', 12],
  ['KeyM', 'Mapa', 'Cuadernos', 8], ['KeyJ', 'Cuaderno', 'Cuadernos', 13], ['KeyK', 'Encargos', 'Cuadernos'], ['KeyN', 'Expedientes', 'Cuadernos'], ['KeyI', 'Alforja', 'Cuadernos', 15],
];
const Keys = {
  map: {}, pad: {}, back: {}, // map: acción -> tecla física. pad: acción -> botón. Solo se guarda lo que cambia
  NAMES: { Space: 'Espacio', ShiftLeft: 'Mayús', ShiftRight: 'Mayús dcha.', ControlLeft: 'Ctrl', ControlRight: 'Ctrl dcho.', AltLeft: 'Alt', AltRight: 'Alt Gr', Tab: 'Tab', Enter: 'Intro', Backspace: 'Retroceso', Escape: 'Esc', ArrowLeft: 'Izq.', ArrowRight: 'Dcha.', ArrowUp: 'Arriba', ArrowDown: 'Abajo', Mouse0: 'Clic izq.', Mouse1: 'Rueda', Mouse2: 'Clic der.', Mouse3: 'Ratón 4', Mouse4: 'Ratón 5', Minus: '-', Equal: '=', Comma: ',', Period: '.', Slash: '/', Semicolon: 'Ñ', Quote: '´', BracketLeft: '`', BracketRight: '+', Backquote: 'º', IntlBackslash: '<', CapsLock: 'Bloq Mayús' },
  PADS: ['A', 'B', 'X', 'Y', 'LB', 'RB', 'LT', 'RT', 'Atrás', 'Inicio', 'L3', 'R3', 'Cruceta arriba', 'Cruceta abajo', 'Cruceta izq.', 'Cruceta dcha.'],
  phys(code) { return this.map[code] || code; }, button(code) { return this.pad[code] ?? (ACTIONS.find(a => a[0] === code) || [])[3]; },
  name(c) { return this.NAMES[c] || c.replace(/^(Key|Digit)/, '').replace(/^Numpad/, 'Num '); },
  label(code) { if (Pad.on) { const b = this.button(code); if (b !== undefined) return this.PADS[b]; if (code === 'Escape') return 'Inicio'; } if (Touch.on && Touch.label(code)) return Touch.label(code); if (code === 'Truco') code = 'Mouse2'; return this.name(this.phys(code)); },
  rebuild() { this.back = {}; for (const [c] of ACTIONS) this.back[this.phys(c)] = c; this.paint(); },
  // Tecla física -> acción. Una tecla cuya acción se ha mudado deja de hacerla; flechas y Mayús derecha son siempre alternativas
  of(phys) { if (this.back[phys]) return this.back[phys]; return ACTIONS.some(a => a[0] === phys) ? '' : phys; },
  FIXED: new Set(['Escape', 'F2', 'F5', 'F11', 'F12', 'MetaLeft', 'MetaRight', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight']),
  set(code, phys) { // si la tecla ya tenía dueño, se intercambian: nunca queda una acción sin tecla
    const was = this.phys(code), other = ACTIONS.find(a => a[0] !== code && this.phys(a[0]) === phys); if (this.FIXED.has(phys)) return false; this.map[code] = phys; if (other) this.map[other[0]] = was; for (const k in this.map) if (this.map[k] === k) delete this.map[k]; this.rebuild(); return other ? other[1] : true;
  },
  setPad(code, b) { const was = this.button(code), other = ACTIONS.find(a => a[0] !== code && this.button(a[0]) === b); this.pad[code] = b; if (other) this.pad[other[0]] = was ?? -1; this.paint(); return other ? other[1] : true; },
  reset() { this.map = {}; this.pad = {}; this.rebuild(); },
  paint() { document.querySelectorAll('kbd[data-key]').forEach(k => { k.textContent = this.label(k.dataset.key); }); },
  // Sustituye «R», «clic derecho»… en los textos del juego por la tecla que toque
  text(s) { return s.replace(/\{(\w+)\}/g, (_, c) => this.label(c)); },
  help() { if (Touch.on) return Touch.help(); const G = {}; for (const [c, n, g] of ACTIONS) (G[g] ??= []).push(el('li', '', this.kbd(c), n)); return Object.entries(G).map(([g, L]) => el('div', 'keygroup', el('h4', '', g), el('ul', '', ...L))); },
  kbd(c) { return Kit.kbd(c); },
};
// MANDO. Se lee una vez por fotograma. En partida pulsa acciones; en los menús mueve el cursor.
const Pad = {
  on: false, was: [], rep: 0, sens: 1, rumble: true, aim: null, ax: 1, ay: 0, grab: null,
  get gp() { try { return [...(navigator.getGamepads?.() || [])].find(p => p && p.connected) || null; } catch { return null; } },
  use(v) { if (this.on === v) return; if (v) Touch.use(false); this.on = v; document.body.classList.toggle('pad', v); Keys.paint(); UI.cache = {}; },
  buzz(k = 0.4, ms = 90) { if (Touch.on) return Touch.tick(Math.round(ms * k * 0.6)); if (!this.on || !this.rumble) return; const v = this.gp?.vibrationActuator; if (v?.playEffect) v.playEffect('dual-rumble', { duration: ms, strongMagnitude: k, weakMagnitude: k * 0.6 }).catch(() => {}); },
  poll(dt) {
    const p = this.gp; if (!p) { if (this.held) { for (const c of this.held) Input.release(c); this.held = null; } return; } const dead = v => Math.abs(v) < 0.28 ? 0 : v, X = dead(p.axes[0] || 0), Y = dead(p.axes[1] || 0), RX = dead(p.axes[2] || 0), RY = dead(p.axes[3] || 0), B = p.buttons.map(b => b.pressed || b.value > 0.45), hit = i => B[i] && !this.was[i];
    if (B.some(Boolean) || X || Y || RX || RY) { if (!this.on) Sfx.init(); this.use(true); } if (this.grab) { const i = B.findIndex((b, i) => b && !this.was[i]); if (i >= 0) { const g = this.grab; this.grab = null; g(i); } this.was = B; return; }
    if (this.on) (Game.mode === 'play' ? this.play : this.menu).call(this, { X, Y, RX, RY, B, hit }, dt); this.was = B; if (Game.mode !== 'play') this.held = null;
  },
  play({ X, Y, RX, RY, B, hit }, dt) {
    const now = new Set(); if (X < 0) now.add('KeyA'); if (X > 0) now.add('KeyD'); if (Y > 0.55) now.add('KeyS'); if (Y < -0.55 && B[Keys.button('ShiftLeft')]) now.add('KeyW');
    for (const [c] of ACTIONS) { const b = Keys.button(c); if (b >= 0 && B[b]) now.add(c); } if (hit(9)) return onKey({ code: 'Escape' }); for (const c of ['KeyM', 'KeyJ', 'KeyK', 'KeyN', 'KeyI']) if (now.has(c) && !(this.held && this.held.has(c))) { this.held = now; return onKey({ code: c }); }
    for (const c of now) if (!(this.held && this.held.has(c))) Input.press(c); if (this.held) for (const c of this.held) if (!now.has(c)) Input.release(c); this.held = now;
    // Puntería: el stick derecho; sin tocarlo, se apunta hacia donde se anda
    const P = Game.player, k = View.s / View.dpr; if (Wheel.on) { const a = RX || RY ? [RX, RY] : [X, Y]; Input.mx = Wheel.cx + a[0] * 90; Input.my = Wheel.cy + a[1] * 90; return; }
    let tx = this.ax, ty = this.ay; if (RX || RY) { const n = Math.hypot(RX, RY); tx = RX / n; ty = RY / n; } else if (X && !Game.fighting) { tx = Math.sign(X); ty = 0; } const f = 1 - Math.pow(0.0001, dt * this.sens * 1.6); this.ax += (tx - this.ax) * f; this.ay += (ty - this.ay) * f; const n = Math.hypot(this.ax, this.ay) || 1, R0 = 105; Input.mx = (P.sx + this.ax / n * R0 - Game.cam.x) * k; Input.my = (P.sy + this.ay / n * R0 - Game.cam.y) * k;
  },
  menu({ X, Y, B, hit }, dt) {
    const dx = (B[15] || X > 0.6 ? 1 : 0) - (B[14] || X < -0.6 ? 1 : 0), dy = (B[13] || Y > 0.6 ? 1 : 0) - (B[12] || Y < -0.6 ? 1 : 0); if (dx || dy) { this.rep -= dt; if (this.rep <= 0) { this.rep = this.moving ? 0.11 : 0.34; this.moving = true; onKey({ code: dy ? (dy > 0 ? 'ArrowDown' : 'ArrowUp') : dx > 0 ? 'ArrowRight' : 'ArrowLeft' }); } } else { this.rep = 0; this.moving = false; }
    if (hit(0)) { if (Game.mode === 'talk' && !Talk.asking) Talk.tap(); else { const a = document.activeElement; if (a && a !== document.body) { a.type === 'checkbox' || a.tagName !== 'INPUT' ? a.click() : 0; } else Nav.go(0, 1); } } if (hit(1) || (hit(9) && Game.mode === 'pause')) onKey({ code: 'Escape' }); if (hit(4)) onKey({ code: 'PageUp' }); if (hit(5)) onKey({ code: 'PageDown' });
  },
};
// ASISTENCIA DE PUNTERÍA: corrige el ángulo hacia el enemigo más centrado. Con mando, siempre ayuda un poco.
const Aid = {
  level: 0, get k() { return Asist.seek ? 3 : Math.max(this.level, Pad.on || Touch.on ? 1 : 0); },
  aim(p, a) { const k = this.k; if (!k || Eye.on) return a; const cone = [0, 0.11, 0.2, 0.7][k]; let best = null; for (const e of Game.enemies) { if (e.dead || e.under || e.asleep || e.rising > 0) continue; const x = e.x - p.sx, y = e.y - e.h * 0.55 - p.sy, d = Math.hypot(x, y); if (d > (k > 2 ? 460 : 340)) continue; const q = Math.atan2(y, x), u = Math.atan2(Math.sin(q - a), Math.cos(q - a)); if (Math.abs(u) < cone + 6 / d && (!best || Math.abs(u) < Math.abs(best.u)) && World.sees(p.sx, p.sy, e.x, e.y - e.h * 0.55)) best = { u }; } return best ? a + best.u * [0, 0.6, 0.9, 1][k] : a; },
};
addEventListener('gamepadconnected', () => { UI.say('Mando conectado'); }); addEventListener('gamepaddisconnected', () => { Pad.use(false); if (Game.mode === 'play') Game.togglePause(); });
