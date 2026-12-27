// OTRA VUELTA. Al acabar la historia, Sexto puede volver a tumbarse en la sexta tumba y salir otra vez con las armas puestas.
// Los muertos han tenido tiempo de cambiar de sitio, los jefes pelean con su versión brava y hay quien jura que ya te conoce.
// LOS VOTOS son lo que se promete no hacer, y lo que se recibe a cambio. Solo existen aquí.
const VOTOS = [ // [id, nombre, lo que quita, lo que da, icono, tono]
  ['seco', 'Ley seca', 'La petaca se queda vacía. Ni en las velas se llena.', 'Tus golpes hacen un 35 % más de daño.', 'petaca', 'bronce'],
  ['cristal', 'Huesos de cristal', 'La mitad de salud máxima.', 'Tus golpes hacen un 50 % más de daño.', 'herradura', 'rojo'],
  ['ciego', 'Párpado cosido', 'Sin Ojo Muerto.', 'Un tiro en la cabeza vale un 60 % más, y los muertos se rinden antes.', 'ojo', 'violeta'],
  ['espuela', 'Espuelas colgadas', 'El dash tarda el doble en volver.', 'Cada muerto te lo devuelve entero, y corres más.', 'bota', 'bronce'],
  ['pobreza', 'Voto de pobreza', 'Los muertos no llevan plata.', 'Dejan el doble de almas.', 'alma', 'violeta'],
  ['una', 'Una sola palabra', 'Solo puedes disparar el revólver.', 'El revólver hace un 70 % más de daño.', 'tambor', 'acero'],
  ['silencio', 'Voto de silencio', 'Nada en pantalla: ni salud, ni balas, ni avisos.', 'Un 60 % más de almas y de plata.', 'mano', 'hueso'],
  ['luto', 'Luto riguroso', 'Siempre es de noche.', 'Te ven menos, y el primer golpe por sorpresa vale por tres.', 'vela', 'gris'],
  ['mecha', 'Mecha corta', 'Todo el que muere, revienta. A ti también te toca.', 'Las explosiones les hacen el doble de daño.', 'fuego', 'rojo'],
  ['sangre', 'Sangre por pólvora', 'Las almas no te curan.', 'Te cura pegar de cerca, y rematar te deja casi nuevo.', 'cartucho', 'rojo'],
  ['deuda', 'Pagaré a la muerte', 'Si caes, pierdes toda la plata que lleves.', 'Ganas el doble de plata.', 'moneda', 'bronce'],
  ['jauria', 'Jauría', 'Los enemigos van un 25 % más deprisa.', 'El estilo sube solo y cada muerto recarga una bala.', 'calavera', 'rojo'],
];
// Lo que llevan encima los muertos de otra vuelta: contorno de color y una mala costumbre
const RASGOS = {
  mecha: { col: '#d9702c', name: 'de mecha corta', die: e => Game.shots.push({ kind: 'dyn', x: e.x, y: e.y - 10, vx: 0, vy: -140, grav: 0.8, fuse: 0.75, bounce: 0.3, life: 3, dmg: 14 }) },
  duro: { col: '#b9bab4', name: 'de los duros', hp: 1.7 },
  veloz: { col: '#f0c860', name: 'con prisa', fast: 0.38, hp: 0.85 },
  doble: { col: '#a363bb', name: 'mal enterrado', die: e => { const q = new Enemy('wraith', e.x, e.y - 20, { alert: true, minion: true, hp: 16 }); Game.later(0.35, () => { Game.enemies.push(q); VFX.vanish(q); }); } },
  espina: { col: '#7a8f3a', name: 'de mala sangre', die: e => { for (let i = 0; i < 7; i++) { const a = Math.PI + i * Math.PI / 6; Game.shots.push({ kind: 'acid', x: e.x + Math.cos(a) * 8, y: e.y - 16 + Math.sin(a) * 8, vx: Math.cos(a) * 150, vy: Math.sin(a) * 190, grav: 0.4, life: 3, dmg: 9 }); } Sfx.play('escupe'); } },
};
const Otra = {
  // Quién ocupa ahora el sitio de quién
  RELEVO: { raider: 'sereno', gunner: 'damned', bandit: 'pistolero', pistolero: 'guarda', miner: 'digger', digger: 'stalker', damned: 'stalker', stalker: 'experiment', recaudador: 'escribiente', escribiente: 'recaudador', guarda: 'hunter', hunter: 'fogonero', sereno: 'guarda', heavy: 'fogonero', fogonero: 'heavy', brute: 'heavy', coyote: 'buitre' },
  KEEP: ['w_', 'a_', 'mana:', 'vida:', 'petaca:', 'ojo:', 'pieza:', 'solera:', 'cinta:', 'panuelo', 'rev:', 'pro_', 'guino:', 'visto_', 'eco_ya'],
  get on() { return !!(Game.camp && Camp.S && Camp.S.vuelta > 0); }, get n() { return this.on ? Camp.S.vuelta : 0; },
  has(v) { return this.on && Camp.S.votos.includes(v); }, get slots() { return this.on ? Math.min(6, 1 + this.n + Math.floor(Rematch.list().length / 4)) : 0; },
  // --- Lo que pregunta el combate ---
  dmg(e, n, o) {
    if (!this.on) return n; let k = 1; if (this.has('seco')) k *= 1.35; if (this.has('cristal')) k *= 1.5; if (this.has('una') && !o.melee && !o.blast) k *= 1.7; if (this.has('mecha') && o.blast) k *= 2; if (this.has('ciego') && o.headshot) k *= 1.6;
    if (this.has('sangre') && !e.dead && e.kind !== 'dummy' && Math.abs(e.x - Game.player.x) < 64 && (o.melee || !o.blast)) { const t = Game.time; if (t > (this.bled || 0)) { this.bled = t + 0.12; Game.player.heal(o.exec ? 30 : o.melee ? 5 : 2); } } return n * k;
  },
  get sneak() { return this.has('luto') ? 3 : 1.5; }, get sense() { return this.has('luto') ? 0.65 : 1; }, get speed() { return this.has('jauria') ? 1.25 : 1; }, get regen() { return this.has('espuela') ? 0.5 : 1; },
  ouch(n) { return this.on ? Math.ceil(n * (1.18 + Math.min(4, this.n) * 0.12)) : n; },
  gun(k) { return !this.has('una') || k === 'revolver'; }, foul() { Sfx.play('nope'); UI.say('Una sola palabra: solo el revólver'); },
  pay(n) { return Math.round(n * (this.has('pobreza') ? 0 : 1) * (this.has('deuda') ? 2 : 1) * (this.has('silencio') ? 1.6 : 1)); }, get souls() { return (this.has('pobreza') ? 2 : 1) * (this.has('silencio') ? 1.6 : 1); },
  died() { if (this.has('deuda') && Camp.S.silver) { UI.news('Pagaré a la muerte', `Se cobra ${Camp.S.silver} de plata`, 'Estaba firmado'); Camp.S.silver = 0; } },
  kill(e) {
    if (!this.on || e.kind === 'dummy') return; const p = Game.player; if (e.trait && RASGOS[e.trait].die && !e.dropped) RASGOS[e.trait].die(e); if (this.has('mecha') && e.trait !== 'mecha' && !KINDS[e.kind].boss) RASGOS.mecha.die(e);
    if (this.has('espuela')) p.dashes = p.maxDash; if (this.has('jauria')) { Game.styleV = Math.min(460, Game.styleV + 14); const g = p.gun, i = g.ch ? g.ch.findIndex(c => c === EMPTY || c === SPENT) : -1; if (i >= 0) g.ch[i] = LIVE; }
  },
  // Reparto de una sala: siempre el mismo dentro de la misma vuelta, para poder aprendérselo
  foes(id, list) {
    if (!this.on || Trial.on) return list; const r = seeded([...id].reduce((a, c) => a * 31 + c.charCodeAt(0) | 0, 7) + this.n * 101); return list.map(f => { const a = r(), b = r(), c = r(); if (f[3] || f[0] === 'dummy' || KINDS[f[0]].boss) return f; const q = [...f]; if (a < 0.45 && this.RELEVO[f[0]]) q[0] = this.RELEVO[f[0]]; if (b < 0.42) q.trait = Object.keys(RASGOS)[c * 5 | 0]; return q; });
  },
  arm(e, f) { if (!this.on) return; const K = KINDS[e.kind]; let k = 1.3 + Math.min(4, this.n - 1) * 0.3; if (f && f.trait) { e.trait = f.trait; k *= RASGOS[f.trait].hp || 1; } e.hp = e.maxHp = Math.round(e.maxHp * k); if (K.boss) Bravo.make(e); },
  // --- Empezar ---
  begin() {
    const A = Camp.S, F = A.flags, S = Camp.blank(); for (const k in F) if (F[k] && this.KEEP.some(p => k.startsWith(p))) S.flags[k] = F[k]; for (const k in S.flags) if (k.startsWith('visto_')) S.flags[k] = true;
    Object.assign(S, { up: A.up.slice(), mods: A.mods.slice(), temple: A.temple || 0, silver: Math.round(A.silver / 2), souls: A.souls, easy: A.easy, uid: A.uid, gun: A.gun, relics: 1, vuelta: (A.vuelta || 0) + 1, votos: [], total: (A.total || 0) + A.time });
    S.flags.m_prologo = true; const past = {}; for (const k in F) if (F[k] && !/^(roto|desc|c_|tienda|log|dialogo)/.test(k)) past[k] = 1; S.antes = { f: past, t: Math.round(A.time), d: A.deaths }; if (F.seis_reliquia) S.flags.seis_reliquia = true;
    const slot = Camp.slot; Menus.base = null; Fogata.on = false; Camp.dead = {}; Camp.S = S; Camp.slot = slot; Camp.room = null; Camp.timer = null; Game.player = new Player(0, 0); Camp.gear(true); Game.player.hp = Camp.maxHp; S.flasks = Camp.maxFlasks; Missions.sync && Missions.sync(); Game.setMode('play'); Camp.load('seis', { x: 31 * T, y: 22 * T }); Camp.trans = { out: false, t: 1 }; Logros.did('vuelta', S.vuelta); Camp.say('otravuelta', () => { if (this.slots) Menus.open('votos'); });
  },
  // --- Pantallas ---
  view() {
    const S = Camp.S, n = this.n + 1; return [el('div', 'letter hand vow', Kit.stamp(n > 1 ? `Vuelta ${n + 1}` : 'Otra vuelta', 'rojo'), el('h3', '', 'La sexta tumba sigue abierta'),
      el('p', '', 'Puedes volver a tumbarte. La tierra te devolverá la misma noche, en el mismo sitio, como si no hubiera pasado nada. Tú sabrás que sí.'),
      el('p', '', 'Contigo suben tus armas y lo que llevan montado, lo que te enseñaron las almas, las mañas, las herraduras, las petacas y la mitad de la plata.'),
      el('p', '', 'Se quedan abajo el lazo, la máscara, las botas, los papeles y todo lo que hiciste por los demás. Habrá que volver a hacerlo.'),
      el('p', '', 'Los muertos se habrán cambiado de sitio y los que mandan pelearán sin guardarse nada. A cambio, podrás hacer votos.'),
      el('p', 'ref', 'Esta partida se sustituye por la nueva. Lo que no hayas terminado, se queda sin terminar.')), (() => { const b = Kit.btn('main', 'Tumbarse', () => { if (!b.dataset.sure) { b.dataset.sure = 1; b.querySelector('.lbl').textContent = '¿Seguro? Pulsa otra vez'; Sfx.play('uiNo'); return; } Sfx.play('bell'); this.begin(); }, { icon: 'soga', snd: '' }); return b; })()];
  },
  vows() {
    const S = Camp.S, left = this.slots - S.votos.length, put = v => { const on = S.votos.includes(v[0]), b = Kit.btn('ware', v[1], () => { if (on) S.votos = S.votos.filter(k => k !== v[0]); else S.votos.push(v[0]); Sfx.play(on ? 'uiAtras' : 'uiSello'); this.settle(); Camp.save(); Menus.render(true); }, { sub: v[2], note: on ? 'Jurado' : '', icon: v[4], tone: v[5], snd: '', off: !on && left <= 0 ? 'No te caben más votos' : '' }); b.append(el('small', 'gain', v[3])); b.classList.add('item'); if (on) b.classList.add('sworn'); b.dataset.id = v[0]; return b; };
    return [el('p', 'lead', `Lo que prometes no hacer, y lo que te dan a cambio. ${S.votos.length} de ${this.slots}. Cada cuatro jefes cabe uno más, y se pueden cambiar en cualquier vela.`), el('div', 'list vows', ...VOTOS.map(put))];
  },
  settle() { const p = Game.player; Camp.gear(); p.maxHp = Camp.maxHp; p.hp = Math.min(p.hp, p.maxHp); if (p.hp < p.maxHp && Menus.base === 'rest') p.hp = p.maxHp; Camp.S.flasks = Math.min(Camp.S.flasks, Camp.maxFlasks); if (Menus.base === 'rest') Camp.S.flasks = Camp.maxFlasks; Eye.v = Math.min(Eye.v, Eye.max); if (this.has('una')) p.gun = p.guns.revolver; this.hush(); },
  hush() { if (this.has('silencio')) document.body.dataset.mudo = 1; else delete document.body.dataset.mudo; },
};
Menus.v_otra = () => Otra.view(); Menus.v_votos = () => Otra.vows();
SCRIPTS.otravuelta = ['*Tierra en la boca. Otra vez. Ya sabes a qué sabe.', '*La misma luna. La misma pala apoyada en la misma cruz. El mismo frío en los mismos dedos.', '>Otra vez.', '*En la cadera pesa algo que aquella noche no estaba. Alguien se ha olvidado de quitártelo.', '>Bueno. Esta vez no pregunto quién soy.'];
// Los que notan algo. Se dice una vez por vuelta, antes que cualquier otra cosa. «antes:x» es lo que pasó en la vuelta anterior.
const ECOS = {
  sepulturero: ['Buenas noches, Sexto.', '*No te ha preguntado el nombre.', '>¿Nos conocemos?', 'No. Pero tengo esta tumba muy vista. Y a ti, saliendo de ella, también. No me hagas caso: duermo poco.'],
  nela: ['Tú ya me contaste un cuento. Uno muy largo.', '>No creo.', 'Salía una niña con un reloj. Al final no sé qué pasaba, porque me dormí. ¿Me lo acabas?'],
  remedios: ['Lo de siempre, ¿no?', '>Es la primera vez que entro.', '*Remedios mira el vaso que acaba de servir. Es lo que habrías pedido.', 'Pues se me ha ido la mano sola.'],
  barragan: [{ if: 'antes:fin_alba', then: ['Anoche soñé que se hacía de noche. Así, sin más. A su hora.', '>Eso pasa todos los días.', 'Aquí no. Aquí llevamos años con el silbato en lugar del sol. Pero en el sueño se apagaba todo y nadie se asustaba.'], else: ['Anoche soñé que alguien se quedaba abajo contando gente. Y le salía uno de más.', '>¿Quién?', 'El que contaba.'] }],
  tahur: ['Contigo no juego. Me ganaste ayer.', '>Ayer estaba muerto.', 'Ya. Por eso digo que tienes suerte.'],
  quiroga: ['Esa pieza la he montado yo.', '>Imposible.', 'Forastero, uno conoce sus propios tornillos. Lo que no conozco es el día en que lo hice.'],
  doctor: ['Usted tiene cicatrices más viejas que usted.', '>Me lo han dicho.', 'Se lo he dicho yo. Creo.'],
  perro: ['*Domingo te huele, da dos vueltas y se sienta en tu pie izquierdo. No lo hace con nadie. No lo había hecho nunca. Lo hace todas las veces.'],
  brigida: [{ if: 'antes:m_nombres', then: ['Tengo la sensación de haber leído ya esa lista. En voz alta. Con todos delante.', '>¿Y qué pasaba?', 'Que se sentaban. Uno por uno. Qué tontería, ¿verdad?'], else: ['Alguien tendría que leer los nombres del Turno. Llevo tiempo pensando que ya era tarde y no sé por qué lo pienso.'] }],
  chispa: ['¡Tú! Tú sabes hacer lo de tirar la dinamita y salir volando.', '>¿Quién te ha dicho eso?', 'Nadie. Se te nota en las cejas.'],
  octavio: [{ if: 'antes:cuadernos_dados', then: ['He empezado a escribir nombres en vez de números. No recuerdo haberlo decidido.'], else: ['Hay una página en mi cuaderno con mi letra. Pone: «Ya ha estado aquí». Tiene fecha de mañana.'] }],
  salcedo: [{ if: 'antes:salcedo_libre', then: ['No sé por qué, pero contigo se me quitan las ganas de disparar. Es malísimo para el negocio.'], else: ['Oye. Una cosa rara. ¿Tú y yo hemos acabado mal alguna vez?', '>Todavía no.', 'Vale. Vale. Es que he bajado la mano al verte y no me gusta.'] }],
  cain: [{ if: 'antes:cain_libre', then: ['He soñado con dos caballos. En uno iba yo. No te digo quién iba en el otro porque no iba nadie, y era lo bueno.'], else: ['Si vienes a repetirlo, ahórratelo. No sé el qué. Pero ahórratelo.'] }],
  clara: ['La última vez que vino, encendió una vela y no dijo por quién.', '>No había venido.', 'Pues la vela está ahí. Y sigue encendida.'],
  paz: ['Mis alumnos han dibujado hoy todos lo mismo. Un hombre saliendo de un agujero. Les he puesto un diez y me he ido a llorar al patio.'],
  lujan: ['Hijo, yo te he enterrado.', '>Hace seis años.', '*Luján se queda callado un momento de más.', 'Sí. Eso. Hace seis años.'],
  coyote: ['Tú ya has dado esta vuelta.', '>…', 'No pongas esa cara. Los coyotes también damos vueltas antes de tumbarnos. La diferencia es que nosotros luego dormimos.'],
  vecino1: ['Ese de ahí es el que… No, nada. Que tiene cara de haber salvado algo. O de haberlo roto.'],
  coplero: ['Tengo una copla sobre ti y no la he escrito yo. Le falta el final. Me da que cada vez es otro.'],
  ciego: ['Pisas como quien ya sabe dónde está el escalón.'],
};
