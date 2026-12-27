// OPCIONES. Cada ajuste es una línea de esta tabla: cambia algo de verdad al momento y se guarda en el navegador.
// Las claves v, z, m, s, t y p vienen de versiones anteriores y conservan su significado.
const Opts = {
  KEY: 'seis-tumbas-opciones', tab: 'video', now: {}, wait: null,
  TABS: { video: ['Vídeo', 'pantalla'], graf: ['Gráficos', 'fuego'], audio: ['Sonido', 'sonido'], tactil: ['Táctil', 'mano'], controles: ['Controles', 'tecla'], juego: ['Juego', 'tambor'], asist: ['Asistido', 'herradura'], acceso: ['Accesibilidad', 'ojo'] },
  LIST: [ // [clave, pestaña, nombre, tipo, valor inicial, opciones o id, explicación]
    ['fs', 'video', 'Pantalla completa', 'on', false, 'full', 'El navegador la activa con la primera tecla o clic de cada visita.'],
    ['rs', 'graf', 'Resolución', 'sel', 1, [[1, 'La de la pantalla'], [0.75, 'Tres cuartos'], [0.5, 'La mitad']], 'Bajarla alivia al equipo. El dibujo se ve menos nítido.'],
    ['fp', 'video', 'Fotogramas', 'sel', 0, [[0, 'Sincronizados con la pantalla'], [60, 'Hasta 60'], [30, 'Hasta 30']], 'La sincronización vertical la pone siempre el navegador.'],
    ['hs', 'video', 'Tamaño del indicador', 'sel', 1, [[0.85, 'Pequeño'], [1, 'Normal'], [1.25, 'Grande'], [1.5, 'Muy grande']], 'Arma, salud y Ojo Muerto durante la partida.'],
    ['cm', 'video', 'Cámara', 'sel', 2, [[0, 'Fija en ti'], [1, 'Sigue la acción'], [2, 'Y se acerca en las escenas']], 'Se inclina hacia los enemigos, enseña el suelo en las caídas y mira lo que acaba de abrirse.'],
    ['q', 'graf', 'Detalle del decorado', 'sel', 2, [[2, 'Alto'], [1, 'Medio'], [0, 'Bajo']], 'Niebla pintada entre montañas, primer plano en sombra y marcas que se quedan en las paredes.'],
    ['luz', 'graf', 'Iluminación', 'sel', 3, [[0, 'Pintada'], [1, 'Baja'], [2, 'Media'], [3, 'Alta'], [4, 'Ultra']], 'Faroles, fuegos, balas y fogonazos alumbran de verdad. Pintada es la de siempre, sin tarjeta gráfica.'],
    ['sh', 'graf', 'Sombras', 'sel', 2, [[0, 'No'], [1, 'Sencillas'], [2, 'Suaves'], [3, 'Muy suaves']], 'Paredes que tapan la luz. Desde Suaves, también las figuras proyectan la suya. Necesita la iluminación.'],
    ['gi', 'graf', 'Luz rebotada', 'on', true, 'gfxgi', 'Lo iluminado tiñe lo que tiene cerca. Necesita la iluminación.'],
    ['ao', 'graf', 'Oclusión ambiental', 'on', true, 'gfxao', 'Rincones y bajos más oscuros.'],
    ['nm', 'graf', 'Relieve', 'on', true, 'gfxnm', 'La luz resbala por la roca, la madera y la ropa según de dónde venga.'],
    ['mt', 'graf', 'Materiales', 'on', true, 'gfxmt', 'Brillo del metal, piel y tela que dejan pasar la luz, contornos encendidos. Necesita la iluminación.'],
    ['rf', 'graf', 'Reflejos', 'sel', 1, [[0, 'No'], [1, 'Agua y cáusticas'], [2, 'Agua, charcos y suelos pulidos']]],
    ['fo', 'graf', 'Niebla volumétrica', 'sel', 1, [[0, 'No'], [1, 'Ligera'], [2, 'Detallada']], 'Bancos que se mueven con el viento, cogen la luz y se abren con las explosiones.'],
    ['gr', 'graf', 'Rayos de luz', 'on', true, 'gfxgr', 'Del sol y de la luna, al aire libre.'],
    ['bl', 'graf', 'Resplandor', 'vol', 55, 'gfxbl', 'Solo de lo que arde o brilla por sí mismo.'],
    ['df', 'graf', 'Profundidad de campo', 'sel', 1, [[0, 'No'], [1, 'En conversaciones y escenas'], [2, 'También el fondo, sin combate']]],
    ['pq', 'graf', 'Posproceso', 'sel', 2, [[0, 'No'], [1, 'Tonos de película'], [2, 'Completo']], 'Completo añade el color de cada lugar, el aire que tiembla y las ondas de choque.'],
    ['pc', 'graf', 'Color', 'sel', 0, [[0, 'El de cada lugar'], [1, 'Neutro'], [2, 'Sepia'], [3, 'Tinta fría']], 'Con el posproceso completo.'],
    ['vg', 'graf', 'Viñeta', 'vol', 50, 'gfxvg', 'Bordes oscuros de la pantalla.'],
    ['ca', 'graf', 'Aberración cromática', 'on', false, 'gfxca', 'Colores que se separan hacia los bordes.'],
    ['fx', 'graf', 'Partículas', 'sel', 1, [[1, 'Todas'], [0.5, 'La mitad'], [0.15, 'Las justas']], 'Polvo, chispas, astillas, ceniza y salpicaduras.'],
    ['de', 'graf', 'Destrucción', 'sel', 2, [[0, 'No'], [1, 'Pocos trozos'], [2, 'Normal'], [3, 'Todo por los suelos']], 'Cajas, botellas, faroles y cacharros que se rompen. No cambia el camino ni los combates.'],
    ['cl', 'graf', 'Clima', 'sel', 2, [[0, 'Solo el tono del cielo'], [1, 'Ligero'], [2, 'Completo']], 'Lluvia, polvo, niebla, charcos y relámpagos. Las reglas del tiempo son las mismas en los tres.'],
    ['ia', 'graf', 'Entorno que responde', 'sel', 2, [[0, 'No'], [1, 'Lo cercano'], [2, 'Todo']], 'Faroles, sogas y verjas que se mueven con los golpes y el viento. Polvo según lo que pisas.'],
    ['oc', 'graf', 'Focos y objetos que tapan la luz', 'on', true, 'gfxoc', 'Cajas y barriles proyectan sombra y las pantallas de chapa alumbran hacia abajo. Necesita las sombras.'],
    ['an', 'graf', 'Anomalías', 'sel', 2, [[0, 'No'], [1, 'Discretas'], [2, 'Completas']], 'Lo que no encaja cerca de la veta. Discretas quita las franjas y los trozos de imagen descolocados.'],
    ['hf', 'graf', 'Parada de los golpes', 'vol', 100, 'gfxhf', 'El instante en que todo se detiene al acertar. A cero, el juego no se para nunca.'],
    ['im', 'graf', 'Fotogramas de impacto', 'sel', 1, [[0, 'No'], [1, 'Breves'], [2, 'Marcados']], 'Un destello en silueta en remates, contras y explosiones. Con movimiento reducido no salen.'],
    ['es', 'graf', 'Estelas', 'sel', 2, [[0, 'No'], [1, 'Cortas'], [2, 'Largas']], 'Rastro del impulso, de las mañas y de los proyectiles.'],
    ['fi', 'graf', 'Intensidad de los efectos', 'vol', 100, 'gfxfi', 'Fogonazos, ondas, estelas y golpes de color.'],
    ['sk', 'graf', 'Fuerza de la sacudida', 'vol', 100, 'gfxsk', 'Temblor y tirón de cada arma. Para quitarla del todo, también está en Accesibilidad.'],
    ['ad', 'graf', 'Ajuste automático', 'on', true, 'gfxad', 'Si el juego va a tirones, baja solo lo que más cuesta. No toca estas opciones.'],
    ['g', 'audio', 'General', 'vol', 100, 'gen'], ['v', 'audio', 'Efectos', 'vol', 70, 'vol'], ['m', 'audio', 'Música', 'vol', 50, 'mus'], ['z', 'audio', 'Voces', 'vol', 80, 'voz'], ['a', 'audio', 'Ambiente', 'vol', 80, 'amb'], ['rv', 'audio', 'Eco de los lugares', 'on', true, 'reverb', 'La mina, la nave y el cuarto suenan distinto, y lo que está detrás de una pared se oye sordo.'], ['u', 'audio', 'Interfaz', 'vol', 80, 'uiv'],
    ['tz', 'tactil', 'Tamaño de los botones', 'sel', 1, [[0.85, 'Pequeños'], [1, 'Normales'], [1.12, 'Grandes'], [1.25, 'Muy grandes']], 'Crecen desde la esquina.'], ['to', 'tactil', 'Opacidad de los botones', 'vol', 78, 'topac'],
    ['tl', 'tactil', 'Cambiar de manos', 'on', false, 'tleft', 'La palanca a la derecha y los botones a la izquierda.'], ['tb', 'tactil', 'Vibración', 'on', true, 'tbuzz', 'Un toque corto en cada botón. El iPhone no deja que una página vibre.'], ['tf', 'tactil', 'Pantalla completa al jugar', 'on', true, 'tfull', 'En iPhone hay que añadir el juego a la pantalla de inicio desde el menú de compartir.'],
    ['ps', 'controles', 'Velocidad de la mira con mando', 'vol', 50, 'psens', 'El ratón apunta donde está el cursor y no necesita ajuste.'], ['rb', 'controles', 'Vibración del mando', 'on', true, 'rumble'],
    ['ai', 'juego', 'Ayuda al apuntar', 'sel', 0, [[0, 'Ninguna'], [1, 'Suave'], [2, 'Fuerte']], 'Corrige el tiro hacia el enemigo más centrado. Con mando siempre hay algo de ayuda.'],
    ['gu', 'juego', 'Guía de recarga', 'sel', 2, [[2, 'Dibujos y texto'], [1, 'Solo dibujos'], [0, 'Oculta']]], ['ob', 'juego', 'Encargo en pantalla', 'sel', 1, [[2, 'Siempre'], [1, 'Al cambiar y al llegar'], [0, 'Nunca']]],
    ['cr', 'juego', 'Cronómetro de partida', 'sel', 0, [[0, 'No'], [1, 'El tiempo'], [2, 'El tiempo y los parciales']], 'Cuenta solo mientras juegas. Los parciales comparan cada jefe con tu mejor marca.'],
    ['wm', 'juego', 'Señales del mundo', 'on', true, 'wmarks', 'Dibujos sobre lo que se puede leer, abrir o hablar, cuando está a la vista.'], ['hn', 'juego', 'Salud en cifras', 'on', false, 'hpnum'],
    ['us', 'acceso', 'Tamaño de los textos', 'sel', 1, [[0.9, 'Pequeño'], [1, 'Normal'], [1.15, 'Grande'], [1.3, 'Muy grande']], 'Menús, diálogos y avisos.'], ['co', 'acceso', 'Contraste alto', 'on', false, 'contrast', 'Fondos lisos y oscuros detrás de los textos.'],
    ['p', 'acceso', 'Letra sencilla en todas partes', 'on', false, 'plain', 'Todos los personajes y cuadernos usan la misma letra.'], ['t', 'acceso', 'Velocidad de los diálogos', 'sel', 1, [[0.6, 'Pausada'], [1, 'Normal'], [1.8, 'Rápida'], [99, 'Al instante']], '', 'txtSpeed'],
    ['cc', 'acceso', 'Rótulos de los sonidos', 'on', false, 'captions', 'Escribe los sonidos importantes: campanas, rejas, golpes, avisos.'], ['ar', 'acceso', 'Señalar de dónde viene el ruido', 'on', false, 'arrows', 'Marca en el borde los enemigos que suenan fuera de la pantalla.'],
    ['s', 'acceso', 'Sacudidas y líneas de acción', 'on', true, 'shake'], ['rm', 'acceso', 'Reducir el movimiento', 'on', false, 'calm', 'Los menús cambian sin deslizarse y el fuego no suelta chispas.'],
    ...Asist.LIST,
  ],
  row(k) { return this.LIST.find(r => r[0] === k); }, id(r) { return r[7] || (typeof r[5] === 'string' ? r[5] : 'opt-' + r[0]); }, get(k) { return this.now[k]; },
  // Los controles son la fuente: apply() lee cada uno y lo pone en marcha
  read() { for (const r of this.LIST) { const q = $(this.id(r)); this.now[r[0]] = r[3] === 'on' ? q.checked : +q.value; } },
  // Perfiles: un botón pone todos los valores de la pestaña; tocar uno suelto lo convierte en Personalizado
  profile(i) { const P = Gfx.PERFILES[i][1]; for (const k in P) { const q = $(this.id(this.row(k))); if (typeof P[k] === 'boolean') q.checked = P[k]; else q.value = P[k]; q.sync(); } this.apply(); this.save(); UI.say('Gráficos: ' + Gfx.PERFILES[i][0]); },
  marks() { const n = Gfx.which(this.now), box = $('gfxPerfiles'); if (!box) return; [...box.children].forEach((b, i) => { b.classList.toggle('on', i === n); b.setAttribute('aria-pressed', i === n); }); $('gfxNota').textContent = (n < 0 ? 'Personalizado' : ['Lo esencial, como siempre se vio. Para equipos modestos.', 'Luz viva, sombras y resplandor.', 'Relieve, materiales, niebla, reflejos y escenas con foco.', 'Todo al máximo. Pide una buena tarjeta gráfica.'][n]) + (Compo.context() ? Compo.dead ? ' Este navegador no deja usar los efectos avanzados.' : '' : ' Este equipo no tiene WebGL 2: se usa la luz pintada.'); },
  apply() {
    this.read(); const o = this.now; Asist.apply(o); Encuadre.modo = o.cm; Orquesta.eco = o.rv; if (Game.camp && Camp.room) Orquesta.entra(Camp.room); const g = o.g / 100, b = document.body, S = document.documentElement.style; Sfx.setVol(o.v / 100 * g, o.m / 100 * g); Sfx.buses(o.u / 100 * g, o.a / 100 * g, o.z / 114 * g);
    Talk.speed = o.t; Talk.plain = o.p; Game.shakeOn = o.s; VFX.calm = !o.s || o.rm; b.classList.toggle('calm', o.rm); b.classList.toggle('contrast', o.co); b.classList.toggle('plainfont', o.p); S.setProperty('--ui', o.us); b.dataset.guide = o.gu; Hud.guide = o.gu; UI.goalMode = o.ob; Hud.marks = o.wm; Crono.mode = o.cr; Hud.numbers = o.hn; Aid.level = o.ai; Cues.captions = o.cc; Cues.arrows = o.ar; Pad.sens = 0.4 + o.ps / 50; Touch.buzz = o.tb; Touch.full = o.tf; S.setProperty('--to', 0.25 + o.to / 133); if (Touch.size !== o.tz || Touch.flip !== o.tl) { Touch.size = o.tz; Touch.flip = o.tl; b.classList.toggle('zurdo', o.tl); if (Touch.on) Touch.measure(); } Pad.rumble = o.rb;
    ART.halos = o.q > 0; ART.fog = [0, 0.3, 0.5][o.q]; ART.stains = o.q > 1; FX.keep = o.fx; Gfx.apply(o); this.marks(); Game.fpsMax = o.fp; const dust = Math.round(46 * o.fx); if (View.res !== o.rs || View.hud !== o.hs || ART.dust !== dust) { View.res = o.rs; View.hud = o.hs; ART.dust = dust; if (document.body.classList.contains('ready')) { Render.resize(); if (Game.mode !== 'title') Game.snapCam(); } }
  },
  load() {
    let o = {}; try { o = JSON.parse(localStorage.getItem(this.KEY)) || {}; } catch {} if (matchMedia('(prefers-reduced-motion: reduce)').matches) { if (o.s === undefined) o.s = false; if (o.rm === undefined) o.rm = true; } this.build();
    for (const r of this.LIST) { const q = $(this.id(r)), v = o[r[0]]; if (v === undefined) continue; if (r[3] === 'on') q.checked = !!v; else { q.value = v; if (q.value === '') q.value = r[4]; } } const ok = c => ACTIONS.some(a => a[0] === c); for (const [k, m] of [['km', Keys.map], ['kp', Keys.pad]]) if (o[k] && typeof o[k] === 'object') for (const c in o[k]) if (ok(c) && (k === 'km' ? typeof o[k][c] === 'string' : Number.isInteger(o[k][c]))) m[c] = o[k][c]; Keys.rebuild(); this.apply(); this.wantFull = this.now.fs; $('full').checked = !!document.fullscreenElement || this.now.fs;
  },
  save() { this.read(); const o = { ...this.now }; if (Object.keys(Keys.map).length) o.km = Keys.map; if (Object.keys(Keys.pad).length) o.kp = Keys.pad; try { localStorage.setItem(this.KEY, JSON.stringify(o)); $('optNote').textContent = 'Guardado'; } catch { $('optNote').textContent = 'El navegador no deja guardar las opciones'; } },
  reset() { for (const r of this.LIST) { const q = $(this.id(r)); if (r[3] === 'on') q.checked = r[4]; else q.value = r[4]; } Keys.reset(); this.keys(); this.full(false); this.apply(); this.save(); UI.say('Opciones de fábrica'); },
  build() {
    if (!this.ready) { this.ready = true; const P = Gfx.PERFILES[Gfx.detect()][1]; for (const k in P) this.row(k)[4] = P[k]; } // de fábrica, lo que este equipo puede mover
    const box = $('optBody'); box.replaceChildren(...Object.keys(this.TABS).map(t => { const f = el('fieldset', '', ...this.LIST.filter(r => r[1] === t).map(r => this.control(r))); f.dataset.tab = t; f.setAttribute('aria-label', this.TABS[t][0]); return f; }));
    box.querySelector('[data-tab=graf]').prepend(el('div', 'opt', el('span', '', 'Perfil', Object.assign(el('small', '', ''), { id: 'gfxNota' })), Object.assign(el('div', 'perfiles'), { id: 'gfxPerfiles' }))); $('gfxPerfiles').append(...Gfx.PERFILES.map(([n], i) => Kit.btn('pick', n, () => this.profile(i), { snd: 'uiOk' })));
    Asist.lay(box.querySelector('[data-tab=asist]'));
    box.querySelector('[data-tab=controles]').append(el('div', 'keyhead', el('span', '', 'Acción'), el('span', '', 'Teclado y ratón'), el('span', '', 'Mando')), Object.assign(el('div', 'keylist'), { id: 'keylist' }), Kit.btn('side', 'Restablecer los controles', () => { Keys.reset(); this.keys(); this.save(); }, { icon: 'atras' })); this.keys(); this.show(this.tab);
  },
  line(name, ctl, help) { return el('label', 'opt', el('span', '', name, help && el('small', '', help)), ctl); },
  control(r) {
    const [k, , name, type, def, args, help] = r, id = this.id(r); let q; if (type === 'sel') { q = el('select'); for (const [v, n] of args) { const o = el('option', '', n); o.value = v; q.append(o); } q.value = def; } else { q = el('input'); if (type === 'on') { q.type = 'checkbox'; q.checked = def; } else { q.type = 'range'; q.min = 0; q.max = 100; q.value = def; } } q.id = id;
    const out = type === 'vol' && el('output', '', String(def)), sync = () => { if (out) out.textContent = q.value; }; q.addEventListener('input', () => { if (k === 'fs') return this.full(q.checked); sync(); this.apply(); this.save(); }); q.sync = sync; q.addEventListener('change', () => { Sfx.init(); ({ v: () => Sfx.play('shot'), z: () => ['o', 'a', 'e'].forEach((v, i) => setTimeout(() => Sfx.talk('barragan', v, 1 + i * 0.05), i * 110)), u: () => Sfx.play('uiHebilla') }[k] || (() => type !== 'vol' && Sfx.play('uiOk')))(); });
    return this.line(name, out ? el('span', 'slide', q, out) : q, help);
  },
  show(t) { this.tab = t; $('opts').dataset.tab = t; for (const f of $('optBody').children) f.hidden = f.dataset.tab !== t; $('optTabs').replaceChildren(...Object.entries(this.TABS).map(([k, [n, ic]]) => { const b = Kit.btn('tab', n, () => { this.show(k); $('optTabs').querySelector('.on').focus(); }, { icon: ic, tone: k === t ? 'bronce' : 'gris', on: k === t, snd: 'uiEngrane' }); b.dataset.tab = k; return b; })); $('optNote').textContent = ''; $('optBody').scrollTop = 0; for (const r of this.LIST) $(this.id(r)).sync?.(); },
  turn(d) { const k = Object.keys(this.TABS); this.show(k[(k.indexOf(this.tab) + d + k.length) % k.length]); Sfx.play('uiEngrane'); $('optTabs').querySelector('.on').focus(); },
  full(on) {
    const q = $('full'), no = () => { q.checked = !!document.fullscreenElement; UI.say('Este navegador no permite la pantalla completa'); }; if (on && !document.fullscreenElement) { if (document.documentElement.requestFullscreen) document.documentElement.requestFullscreen().catch(no); else no(); } else if (!on && document.fullscreenElement) document.exitFullscreen(); q.checked = on; this.save();
  },
  // --- Reasignar ---
  keys() {
    let g = ''; $('keylist').replaceChildren(...ACTIONS.flatMap(([c, n, grp]) => { const out = []; if (grp !== g) out.push(el('h4', '', g = grp)); const b = Kit.btn('key', Keys.name(Keys.phys(c)), () => this.ask(c, b, false), { snd: 'uiOk' }), i = Keys.button(c), m = Kit.btn('key', i >= 0 ? Keys.PADS[i] : 'Ninguno', () => this.ask(c, m, true), { snd: 'uiOk' }); b.setAttribute('aria-label', `${n}: ${Keys.name(Keys.phys(c))}. Cambiar tecla`); m.setAttribute('aria-label', `${n}, mando: ${i >= 0 ? Keys.PADS[i] : 'ninguno'}. Cambiar botón`); b.dataset.k = c; m.dataset.p = c; out.push(el('div', 'keyrow', el('span', '', n), b, m)); return out; }));
  },
  ask(c, b, pad) {
    if (pad && !Pad.gp) { $('optNote').textContent = 'Conecta un mando y pulsa uno de sus botones para que el navegador lo vea.'; return Sfx.play('uiNo'); } this.stop(); b.classList.add('ask'); b.querySelector('.lbl').textContent = pad ? 'Pulsa un botón' : 'Pulsa una tecla'; $('optNote').textContent = 'Esc para dejarlo como estaba.'; this.wait = { c, pad }; if (pad) Pad.grab = i => { Keys.setPad(c, i); this.done(c, true); };
  },
  stop() { if (!this.wait) return; this.wait = null; Pad.grab = null; this.keys(); },
  done(c, pad, other) { this.wait = null; Pad.grab = null; this.keys(); this.save(); Sfx.play('uiSello'); if (typeof other === 'string') $('optNote').textContent = 'Intercambiada con: ' + other; $('keylist').querySelector(`[data-${pad ? 'p' : 'k'}=${c}]`).focus(); },
  grab(code) { // tecla o botón del ratón pulsado mientras se espera. Devuelve true si se lo queda
    const w = this.wait; if (!w) return false; if (code === 'Escape') { const c = w.c; this.stop(); $('keylist').querySelector(`[data-${w.pad ? 'p' : 'k'}=${c}]`).focus(); return true; } if (w.pad) return true; const r = Keys.set(w.c, code); if (r === false) { $('optNote').textContent = 'Esa tecla está reservada. Prueba con otra.'; Sfx.play('uiNo'); return true; } this.done(w.c, false, r); return true;
  },
};
addEventListener('mousedown', e => { if (Opts.wait) { e.preventDefault(); e.stopPropagation(); if (!e.button) { const eat = q => { q.preventDefault(); q.stopPropagation(); }; addEventListener('click', eat, { capture: true, once: true }); setTimeout(() => removeEventListener('click', eat, true), 400); } Opts.grab('Mouse' + e.button); } }, true);
document.addEventListener('fullscreenchange', () => { const q = $('full'); if (q) { q.checked = !!document.fullscreenElement; Opts.wantFull = false; } });
for (const k of ['pointerdown', 'keydown']) addEventListener(k, () => { if (Opts.wantFull && !document.fullscreenElement) { Opts.wantFull = false; document.documentElement.requestFullscreen?.().catch(() => {}); } });
