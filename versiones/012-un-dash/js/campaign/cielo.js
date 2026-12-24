// EL CIELO. La hora corre sola (un día entero son 28 minutos de juego) y cada zona tiene su tiempo. A oscuras te ven peor y se levanta
// quien de día no puede; la lluvia borra los pasos y saca huellas del barro; la polvareda ciega a todos por igual. Bajo techo no cambia nada.
const Cielo = {
  HOUR: 70, // segundos de juego por hora
  FLAGS: { noche: 1, dia: 1, alba: 1, tarde: 1, lluvia: 1, polvareda: 1, niebla: 1, tormenta: 1, raso: 1 },
  // Qué puede caer en cada ambiente: [tiempo, peso]
  CLIMA: { polvo: [['raso', 5], ['polvareda', 3], ['lluvia', 2]], pueblo: [['raso', 5], ['polvareda', 2], ['lluvia', 3]], consagrada: [['raso', 3], ['niebla', 3], ['lluvia', 3], ['tormenta', 1]], huerto: [['raso', 3], ['lluvia', 4], ['niebla', 2]], ruina: [['raso', 3], ['niebla', 3], ['lluvia', 2]], noche: [['raso', 1]], linde: [['raso', 4], ['polvareda', 4], ['tormenta', 2]] },
  WORD: { noche: 'de noche', dia: 'de día', alba: 'amaneciendo', tarde: 'atardeciendo', lluvia: 'llueve', polvareda: 'polvareda', niebla: 'niebla', tormenta: 'tormenta seca', raso: '' },
  drops: [], flash: 0, wait: 8,
  // --- Estado ---
  get S() { return Camp.S; }, get out() { const r = Camp.room; return !!(Game.camp && r && !r.inside && Rooms.sky(r)); },
  get quiet() { return !Game.camp || !Camp.S || !!Trial.on || !!Camp.S.flags.prologo; },
  get hour() { return this.quiet ? 12 : Otra.has('luto') ? 1 : this.S.hora ?? 9; },
  get phase() { const h = this.hour; return h < 5.5 || h >= 20.5 ? 'noche' : h < 8 ? 'alba' : h < 17.5 ? 'dia' : 'tarde'; },
  get weather() { if (this.quiet || !this.out) return 'raso'; const L = this.CLIMA[Camp.room.biome] || [['raso', 1]], all = L.reduce((a, q) => a + q[1], 0); let k = (this.S.cielo ? this.S.cielo.r : 0) * all; for (const q of L) if ((k -= q[1]) < 0) return q[0]; return L[0][0]; },
  is(f) { return f === this.phase || f === this.weather; },
  // Cuánto de noche es, de 0 a 1, para teñir
  get dusk() { const h = this.hour; return h < 5 || h >= 21 ? 1 : h < 8 ? 1 - (h - 5) / 3 : h < 17.5 ? 0 : (h - 17.5) / 3.5; },
  tick(dt) { // reloj de la partida
    const S = this.S; if (this.quiet || S.hora === undefined) { if (S && !Trial.on && S.hora === undefined) { S.hora = 9; S.cielo = { r: 0, t: 200, n: 0 }; } return; } const was = this.phase; S.hora = (S.hora + dt / this.HOUR) % 24; const c = S.cielo || (S.cielo = { r: 0, t: 200, n: 0 }); c.t -= dt; if (c.t <= 0) this.roll();
    if (this.out && was !== this.phase && Game.mode === 'play' && !Game.fighting && !Otra.has('luto')) UI.say({ noche: 'Ha caído la noche', alba: 'Empieza a clarear', dia: 'Ya es de día', tarde: 'El sol se va' }[this.phase]);
  },
  roll() { const c = this.S.cielo; c.r = Math.random(); c.n = (c.n || 0) + 1; c.t = rnd(210, 420); },
  // «de noche, llueve», para el rótulo del sitio y la pausa
  text() { if (this.quiet || !this.out) return ''; const w = this.WORD[this.weather]; return this.WORD[this.phase] + (w ? ', ' + w : ''); },
  // --- Lo que cambia en la pelea ---
  get sense() { if (!this.out || this.quiet) return 1; return ({ noche: 0.72, alba: 0.9, tarde: 0.9, dia: 1 }[this.phase]) * ({ lluvia: 0.78, polvareda: 0.55, niebla: 0.6, tormenta: 0.85 }[this.weather] || 1); },
  pace(e) { if (!this.out || this.quiet) return 1; const K = KINDS[e.kind]; if (K.boss) return 1; return this.weather === 'lluvia' && !K.fly && !K.ghost ? 0.93 : this.phase === 'noche' && K.undead ? 1.08 : 1; },
  get aim() { return this.out && !this.quiet ? { polvareda: 0.13, niebla: 0.06, lluvia: 0.03 }[this.weather] || 0 : 0; }, // cuánto yerran ellos
  get wet() { return this.out && !this.quiet && this.weather === 'lluvia'; },
  // Quién sale con este tiempo. Los de siempre conservan su número de orden para seguir muertos; los de más van al final
  foes(r, list) {
    if (this.quiet || r.inside || r.town || r.arena || !Rooms.sky(r) || list.length < 2) return list; const n = this.phase === 'noche', w = this.weather, L = list.map(f => { if (f[3]) return f; if (n && f[0] === 'bandit') return ['sereno', ...f.slice(1)]; if (w === 'lluvia' && f[0] === 'coyote') return ['digger', ...f.slice(1)]; return f; });
    const at = i => list[(i * 7 + r.id.length) % list.length], ground = f => f && !KINDS[f[0]].fly && !KINDS[f[0]].ghost; const put = (k, i, dx) => { const f = at(i); if (ground(f)) L.push([k, +f[1] + dx, f[2]]); };
    if (n) { put('raider', 0, 2); put('wraith', 1, -2); } if (w === 'polvareda') { put('coyote', 1, 1); put('coyote', 2, -2); } if (w === 'niebla') put('damned', 2, 2); if (w === 'tormenta') put('wraith', 0, 0); return L;
  },
  // Rayos: avisan en el suelo y no distinguen a nadie
  storm(dt) {
    this.flash = Math.max(0, this.flash - dt * 2.4); if (!this.out || this.weather !== 'tormenta' || Game.fighting && Camp.boss) return; if ((this.wait -= dt) > 0) return; this.wait = rnd(4, 9); const p = Game.player, x = clamp(p.x + rnd(-190, 190), 40, WORLD_W - 40), g = World.ray(x, 4, 0, 1, WORLD_H); if (g.tile === undefined) return;
    Game.pillar(x, g.y, 0.9); Game.later(0.9, () => { this.flash = 1; Sfx.play('rayo'); Sfx.play('boom'); Game.shake(5); for (const e of Game.enemies) if (!e.dead && Math.abs(e.x - x) < 18 && Math.abs(e.y - g.y) < 60) e.damage(45, { dir: 1, blast: true }); });
  },
  // --- Esperar junto a la vela ---
  until(h) { const S = this.S, d = ((h - S.hora) % 24 + 24) % 24 || 24; S.hora = h; S.cielo.t -= d * this.HOUR; if (S.cielo.t <= 0) this.roll(); S.slept = (S.slept || 0) + 1; Logros.did('espera'); },
  view() {
    const S = this.S, got = Object.keys(SENALES).filter(k => Camp.one(k)), here = Camp.room.inside || !Rooms.sky(Camp.room), go = (h, txt) => () => { this.until(h); Sfx.play('uiFuego'); Camp.save(); UI.say(txt); Menus.render(true); }, luto = Otra.has('luto'), h = Math.floor(S.hora), box = mkCanvas(240, 74, true), g = box[1]; this.dial(g, 240, 74, S.hora);
    return [el('div', 'wait', Kit.frame(box[0], 'land'), el('p', 'lead', `Son las ${h === 1 ? 'una' : h || 'doce'}${h ? ' ' : ' '}${h < 6 ? 'de la madrugada' : h < 13 ? 'de la mañana' : h < 21 ? 'de la tarde' : 'de la noche'}, más o menos. ${here ? 'Aquí abajo da igual.' : this.WORD[this.weather] ? 'Fuera: ' + this.WORD[this.weather] + '.' : 'Cielo raso.'}`),
      el('div', 'waits', ...[[6.2, 'Hasta que amanezca', 'vela', 'Has dormido algo. Poco'], [12, 'Hasta mediodía', 'estrella', 'El sol está en lo alto'], [18.5, 'Hasta la tarde', 'soga', 'Las sombras se alargan'], [22, 'Hasta que anochezca', 'ojo', 'Ya no se ve el camino']].map(([k, t, i, s]) => Kit.btn('side', t, go(k, s), { icon: i, off: luto ? 'Has hecho voto de luto: siempre es de noche' : '', snd: '' })), Kit.btn('side', 'Hasta que cambie el tiempo', () => { const w = this.weather; for (let i = 0; i < 24; i++) { this.roll(); if (this.weather !== w || here) break; } S.hora = (S.hora + 1) % 24; Logros.did('espera'); Camp.save(); Menus.render(true); }, { icon: 'gas', snd: 'uiFuego' })),
      el('h4', '', `Señales del cielo: ${got.length} de ${Object.keys(SENALES).length}`), el('ul', 'signs', ...Object.entries(SENALES).map(([k, q]) => el('li', got.includes(k) ? 'on' : '', Icons.el(got.includes(k) ? 'lupa' : 'candado', got.includes(k) ? 'bronce' : 'gris'), got.includes(k) ? `${q.name}. ${ROOMS[q.room].name}.` : q.hint))))];
  },
  dial(g, w, h, hour) { // el arco del día, dibujado a mano
    const C = ['#191629', '#2c2140', '#5a3346', '#a85a3c', '#d99a52', '#c9b58a', '#c9b58a', '#c9b58a', '#d99a52', '#a85a3c', '#4a2a40', '#191629']; for (let i = 0; i < 12; i++) R(g, i * w / 12, 0, w / 12 + 1, h, C[i]); R(g, 0, h - 14, w, 14, PAL.ink); for (let x = 0; x < w; x += 3) R(g, x, h - 14 - Math.abs(Math.sin(x * 0.07) * 5 + Math.sin(x * 0.019) * 7), 3, 14, PAL.ink); const a = hour / 24, x = a * w, day = hour > 6 && hour < 19, y = h - 22 - Math.sin(clamp((hour - 5) / 15, 0, 1) * Math.PI) * 36 - (day ? 0 : 16);
    D(g, x, y, 8, PAL.ink); D(g, x, y, 6, day ? PAL.ember[4] : PAL.bone[4]); if (!day) D(g, x + 3, y - 1, 5, C[clamp(a * 12 | 0, 0, 11)]); for (let i = 0; i < 24; i++) R(g, i * w / 24, h - 3, 1, i % 6 ? 1 : 3, PAL.bone[2]);
  },
  // Lo que dice la gente del tiempo: solo cuando no tienen nada mejor que contar, y una vez por cambio
  line(id) { const Q = TIEMPO[id]; if (!Q || this.quiet || !Camp.room) return null; const n = NPC[id], i = n.say.findIndex(s => Camp.has(s[0])); if (i < 0 || Camp.S.heard[id] !== i) return null; const out = Camp.room.inside || !this.out, k = !out && Q[this.weather] ? this.weather : Q[this.phase] ? this.phase : null; if (!k) return null; const key = k + (this.S.cielo ? this.S.cielo.n : 0) + '|' + (this.S.hora / 6 | 0), T = this.told || (this.told = {}); if (T[id] === key) return null; return [{ do: () => { T[id] = key; } }, ...Q[k]]; },
  // --- Dibujo ---
  rain(on) { // un hilo de ruido filtrado que sube y baja
    const c = Sfx.ctx; if (!c) return; if (!this.hiss) { if (!on) return; const b = c.createBuffer(1, c.sampleRate * 2, c.sampleRate), d = b.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; const s = c.createBufferSource(), f = c.createBiquadFilter(), g = c.createGain(); s.buffer = b; s.loop = true; f.type = 'bandpass'; f.frequency.value = 1800; f.Q.value = 0.4; g.gain.value = 0; s.connect(f).connect(g).connect(Sfx.out); s.start(); this.hiss = { f, g }; }
    const w = this.hissW; if (w === on) return; this.hissW = on; const [fr, v] = { lluvia: [1900, 0.05], polvareda: [520, 0.06], tormenta: [380, 0.05], niebla: [240, 0.02] }[on] || [600, 0]; this.hiss.f.frequency.setTargetAtTime(fr, c.currentTime, 0.4); this.hiss.g.gain.setTargetAtTime(v, c.currentTime, 0.7);
  },
  tone(g, w, h, col, a) { if (a <= 0) return; g.globalCompositeOperation = 'multiply'; g.globalAlpha = Math.min(1, a); R(g, 0, 0, w, h, col); g.globalAlpha = 1; g.globalCompositeOperation = 'source-over'; },
  sky(g, w, h, t) { // detrás de las montañas: oscurece el cielo y saca luna y estrellas
    if (!this.out || this.quiet) return; const k = this.dusk, W = this.weather; if (this.phase === 'alba' || this.phase === 'tarde') this.tone(g, w, h, '#e8906a', 0.45 * Math.sin(k * Math.PI)); this.tone(g, w, h, '#2a2f5c', k * 0.88); if (W === 'lluvia' || W === 'tormenta') this.tone(g, w, h, '#5d6478', 0.7); if (W === 'polvareda') this.tone(g, w, h, '#c98a4c', 0.6);
    if (k > 0.6 && (W === 'raso' || W === 'polvareda')) { if (!this.stars) { const r = seeded(31); this.stars = Array.from({ length: 90 }, () => [r(), r() * 0.55, r()]); } g.globalAlpha = (k - 0.6) * 2.2; for (const [x, y, z] of this.stars) if (z > 0.25 || Math.sin(t * 2 + z * 40) > 0) R(g, x * w | 0, y * h | 0, z > 0.8 ? 2 : 1, z > 0.8 ? 2 : 1, z > 0.6 ? '#dfcd9f' : '#8a8fb0'); const a = ((this.hour + 6) % 24) / 12, mx = w * (0.08 + a * 0.9), my = h * (0.32 - Math.sin(clamp(a, 0, 1) * Math.PI) * 0.18); D(g, mx, my, 15, '#4a4d70'); D(g, mx, my, 13, '#e9ddb8'); D(g, mx - 4, my - 3, 3, '#cbbb90'); D(g, mx + 5, my + 4, 2, '#cbbb90'); g.globalAlpha = 1; }
  },
  veil(g, w, h) { // sobre el decorado, bajo los personajes: así se les sigue leyendo
    if (!this.out || this.quiet) return; const k = this.dusk, W = this.weather; this.tone(g, w, h, '#3b4272', k * 0.62); if (W === 'lluvia' || W === 'tormenta') this.tone(g, w, h, '#76809a', 0.5); if (W === 'polvareda') this.tone(g, w, h, '#d49a5c', 0.42);
  },
  air(g, cam, w, h, dt, t) { // delante de todo
    const on = this.out && !this.quiet ? this.weather : 'raso'; this.rain(Game.mode === 'title' ? 'raso' : on); if (on === 'raso') return; const N = VFX.calm ? 0.45 : 1;
    if (on === 'lluvia') { const n = 130 * N | 0; for (let i = 0; i < n; i++) { const z = 0.55 + (i * 0.618 % 1) * 0.6, x = (((i * 97.3 - t * 150 * z - cam.x * z) % (w + 40)) + w + 40) % (w + 40) - 20, y = ((i * 53.7 + t * 980 * z - cam.y * z) % (h + 30) + h + 30) % (h + 30) - 15; L(g, x, y, x - 3 * z, y + 15 * z, 1, z > 0.9 ? '#aab4c8' : '#6b7690'); } for (let i = 0; i < 16 * N; i++) { const p = Math.floor(t * 9 + i * 3.7), x = ((p * 137.5 + i * 61) % w), q = World.ray((x + cam.x) / A, Math.max(0, cam.y / A), 0, 1, View.h); if (q.tile !== undefined) { const y = q.y * A - cam.y; R(g, x - 2, y - 2, 1, 1, '#aab4c8'); R(g, x + 2, y - 3, 1, 1, '#aab4c8'); } } }
    else if (on === 'polvareda') { for (let i = 0; i < 70 * N; i++) { const z = 0.5 + (i * 0.37 % 1), x = (((i * 83.1 + t * 560 * z - cam.x * z) % (w + 60)) + w + 60) % (w + 60) - 30, y = (((i * 41.9 + Math.sin(t * 2 + i) * 14 - cam.y * z) % h) + h) % h; R(g, x, y, 5 + z * 9, 1, i % 3 ? '#c99a62' : '#e6c48c'); } g.globalAlpha = 0.16; for (let i = 0; i < 5; i++) { const x = ((i * 331 + t * 240 - cam.x) % (w + 400) + w + 400) % (w + 400) - 200; g.drawImage(Light.disc(200, '#c98a4c'), x - 200, h * (0.15 + i * 0.17) - 200); } g.globalAlpha = 1; }
    else if (on === 'niebla') { g.globalAlpha = 0.17; for (let i = 0; i < 9; i++) { const z = 0.7 + i % 3 * 0.2, x = ((i * 217 + t * 16 * z - cam.x * z) % (w + 480) + w + 480) % (w + 480) - 240, y = h * (0.42 + (i * 0.37 % 1) * 0.5); g.drawImage(Light.disc(240, '#a9adb8'), x - 240, y - 240); } g.globalAlpha = 1; }
    if (this.flash > 0) { g.globalAlpha = Math.min(0.5, this.flash * 0.5) * (VFX.calm ? 0.35 : 1); R(g, 0, 0, w, h, '#dfe4ff'); g.globalAlpha = 1; }
  },
};
Menus.v_espera = () => Cielo.view();
// SEÑALES DEL CIELO. Cosas que solo se ven a cierta hora o con cierto tiempo. No hacen falta para nada: por eso están.
const SENALES = {
  z_fuegos: { room: 'cementerio', at: '50 15', when: 'noche', art: 'alma', label: 'Mirar las luces', name: 'Fuegos fatuos', hint: 'De noche, donde la frontera entierra a los suyos.', txt: ['*Cinco luces pequeñas a la altura de la rodilla. Dan vueltas alrededor de un sitio donde no hay nada.', '*Te acercas y se apartan para hacerte hueco. Ahora son seis y una eres tú.'] },
  z_farol: { room: 'caravana', at: '14 15', when: 'noche', art: 'farol', label: 'Coger el farol', name: 'El farol de la carreta', hint: 'De noche, donde una carreta no llegó.', txt: ['*Un farol encendido en una carreta volcada hace años. Dentro no hay vela ni aceite.', '>¿Quién te enciende?', '*Se apaga. Era de mala educación preguntar.'] },
  z_sombra: { room: 'patibulo', at: '24 15', when: 'tarde', art: 'brillo', label: 'Mirar la sombra', name: 'La sombra del patíbulo', hint: 'Al caer la tarde, bajo las sogas.', txt: ['*El sol bajo alarga las sombras de las sogas por la tarima. Las cuentas.', '*En la viga hay cinco. En el suelo, seis.'] },
  z_gallo: { room: 'ultima', at: '44 15', when: 'alba', art: 'canario', label: 'Escuchar al gallo', name: 'El gallo de Última Agua', hint: 'Al amanecer, en el pueblo.', txt: ['*Un gallo flaco subido a un cubo. Abre el pico y le sale el silbato del primer turno, clavado.', '*Alguien, en una casa, contesta «presente» sin despertarse.'] },
  z_roderas: { room: 'cruce', at: '26 33', when: 'lluvia', art: 'chapa', label: 'Seguir las roderas', name: 'Las roderas del 24 de junio', hint: 'Cuando llueve, en un cruce de caminos.', txt: ['*La lluvia ha sacado dos roderas del barro viejo. Una rueda tiene una mella: deja una muesca cada seis palmos.', '>Ésta la conozco. Iba sin farol.', '*Hacia el este, limpias. Hacia el oeste, con otras ocho encima. Los que venían detrás.'] },
  z_barro: { room: 'presa', at: '20 33', when: 'lluvia', art: 'cuerpo', label: 'Mirar el barro', name: 'Lo que tapaba el cieno', hint: 'Cuando llueve, al pie de un muro que guarda agua.', txt: ['*El agua se ha llevado una capa de cieno. Debajo hay un traje de la Compañía, vacío y bien abrochado.', '*En el bolsillo, un recibo: «Por no ver nada, tres pesos». Firmado sin nombre.'] },
  z_tinta: { room: 'claustro', at: '20 33', when: 'lluvia', art: 'papel', label: 'Leer la pared', name: 'La pared del claustro', hint: 'Cuando llueve, entre las arcadas de Santa Vela.', txt: ['*La cal se moja y se vuelve transparente. Debajo hay letra, de pared a pared. Son fechas de entierros.', '*Todas están repetidas. La segunda vez, con un día más.'] },
  z_botas: { room: 'canon', at: '46 33', when: 'polvareda', art: 'cuerpo', label: 'Desenterrar', name: 'Las botas del cañón', hint: 'Con polvareda, en el fondo de un cañón.', txt: ['*El viento ha comido medio metro de arena. Asoman dos botas nuevas, sin un solo paso dado.', '*En la suela, a navaja: «PARA CUANDO SALGAMOS». La letra es de Ruelas.'] },
  z_cartel: { room: 'bermejal', at: '40 15', when: 'polvareda', art: 'libros', label: 'Quitarle el polvo', name: 'Un cartel de antes', hint: 'Con polvareda, en tierra roja.', txt: ['*Un letrero tumbado que el viento destapa y tapa. Lo sujetas con la bota.', '*«AGUA. SÍRVASE». No pone precio. Tardas un rato en entender lo raro que es.'] },
  z_fila: { room: 'camposanto', at: '66 15', when: 'niebla', art: 'alma', label: 'Quedarse quieto', name: 'La fila del camposanto', hint: 'Con niebla, en el cementerio alto.', txt: ['*Pasan en fila, con la herramienta al hombro, sin hacer ruido. Los cuentas por costumbre. Ciento trece.', '*El último lleva la mano hacia atrás, como si tirase de alguien. Al pasar te mira y encoge los hombros.'] },
  z_eco: { room: 'acantilado', at: '30 51', when: 'niebla', art: 'brillo', label: 'Gritar', name: 'El eco del acantilado', hint: 'Con niebla, al pie de una pared muy alta.', txt: ['>¡Eh!', '*La niebla tarda en contestar.', '*«¡Eh!», dice. Y luego, más bajo, con otra voz: «¿Quién va?»', '>Nadie.', '*«Ah, bueno».'] },
  z_vidrio: { room: 'tormenta', at: '46 15', when: 'tormenta', art: 'brillo', label: 'Coger el vidrio', name: 'El rayo guardado', hint: 'En plena tormenta seca, donde se llama así.', txt: ['*Un rayo ha caído en la arena y se ha quedado dentro. Es un tubo de vidrio retorcido, caliente, con forma de raíz.', '*Tiene la misma forma que la veta. Lo dejas donde está. Lo piensas mejor y te lo llevas.'] },
};
for (const [k, q] of Object.entries(SENALES)) {
  SPOTS[k] = { label: q.label, art: q.art, script: k }; (EXTRAS[q.room] ||= []).push({ cond: `${q.when}&!${k}&!prologo`, obj: `spot ${k} ${q.at}` });
  SCRIPTS[k] = [...q.txt, { do: () => { Camp.set(k); Camp.give('almas:12'); const n = Object.keys(SENALES).filter(z => Camp.one(z)).length, all = Object.keys(SENALES).length; UI.news('Señal del cielo', q.name, `${n} de ${all}`); if (n === all) { Camp.give('ojo', 'cielo'); Game.toast('El cielo ya no te esconde nada', 'El Ojo Muerto guarda más almas'); } Logros.look(); } }];
}
// De noche los vecinos se recogen, y donde se recogen es en la cantina
(EXTRAS.cantina ||= []).push({ cond: 'noche&m_prologo', obj: 'npc noctambulo 28 14' });
NPC.noctambulo = { name: 'Un noctámbulo', look: { coat: 'gris', hat: 'ala', beard: 'larga' }, say: [['lluvia', ['¿Llueve? Aquí dentro también, según dónde te sientes.']], ['', ['De día trabajo. De noche me acuerdo de que trabajo. Por eso vengo.', 'Hay cosas que solo se ven a ciertas horas, forastero. El que madruga ve otras. Compara y verás.']]] };
const TIEMPO = {
  sepulturero: { lluvia: ['Con lluvia se cava mejor. Y se tapa peor.'], noche: ['De noche suben más. No es que les guste: es que no les cuentan las horas.'], polvareda: ['Este viento destapa tumbas. Me hace el trabajo al revés.'], alba: ['Buenos días. Lo digo por decir algo.'] },
  nela: { lluvia: ['Si dibujas en el barro cuando llueve, se borra solo. No hay que arrepentirse.'], noche: ['No se lo digas a Amparo, pero no tengo sueño. Es que los de las seis tumbas hacen ruido cuando se dan la vuelta.'], polvareda: ['He metido arena en un bote. Es de hoy. Mañana será de ayer.'], tarde: ['Mira qué sombra más larga tienes. Parece que se quiera ir sin ti.'] },
  barragan: { lluvia: ['Llueve y la gente saca los cubos. La Compañía ha pedido la lista de los cubos.'], noche: ['De noche no respondo de los caminos. De día tampoco, pero se nota menos.'], polvareda: ['Con este polvo no aciertan ni ellos. Aprovecha.'] },
  baltasar: { lluvia: ['Hoy no vendo agua. Entiéndame: hoy no la compra nadie.'], noche: ['Está cerrado. Estoy abierto yo, pero la tienda está cerrada. Bueno, qué quiere.'], polvareda: ['La polvareda la regalo. Llévese la que quiera.'] },
  cipriano: { lluvia: ['La lluvia no respeta fechas. Es lo único del valle que cae cuando quiere.'], noche: ['Baja la voz. Hay gente durmiendo, y alguna despierta.'] },
  vecino1: { lluvia: ['Agua del cielo. Gratis. Verás tú como le ponen nombre.'], noche: ['Yo a estas horas no estoy aquí. Y tú tampoco me has visto.'], alba: ['Silbato, café, silbato. En ese orden.'] },
  vecina2: { lluvia: ['Nela está en la calle, ¿verdad? Mojándose. Contenta, ¿verdad?'], tarde: ['Cuando el sol se pone así de rojo mi madre decía que alguien había firmado algo.'] },
  coplero: { lluvia: ['Con lluvia la guitarra desafina. Yo también, así que vamos a juego.'], noche: ['De noche salen mejor las tristes.'] },
  remedios: { noche: ['De noche la cantina se llena de gente que no quiere dormir. Suelen tener motivos.'], alba: ['O es muy tarde o es muy pronto. Te cobro lo mismo.'] },
  clara: { niebla: ['Con niebla no cierro la puerta. No vaya a ser que alguien la esté buscando.'], lluvia: ['Las velas aguantan la lluvia. Lo que no aguantan es que se las mire mucho.'], noche: ['De noche se ve cuántas faltan por encender.'] },
  velas: { niebla: ['La niebla me gasta la cera. No sé cómo lo hace.'], noche: ['Una vela de noche vale por diez. Las cobro igual.'] },
  coyote: { polvareda: ['La polvareda trae el sur. Hoy huele a pan. Hacía mucho.'], noche: ['De noche oigo mejor. De día miro, y mirando se oye poco.'], tormenta: ['No te pares debajo de nada alto. Tú eres lo más alto de aquí.'] },
  postera: { polvareda: ['Correo no hay. Hay arena, por si le sirve.'], tormenta: ['Con tormenta la posta no sale. Sin tormenta tampoco: no quedan caballos.'] },
  sombra: { noche: ['A estas horas la oficina está abierta. La muerte no hace puente.'] },
};
