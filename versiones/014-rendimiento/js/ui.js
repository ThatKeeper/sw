// Textos de la partida (HTML), avisos, guía de recarga y arranque. El arma, la salud y la mira se dibujan en el lienzo (js/art/hud.js).
const $ = id => document.getElementById(id);
const UI = {
  cache: {},
  set(id, v) { if (this.cache[id] !== v) { this.cache[id] = v; $(id).textContent = v; } },
  cls(id, c, on) { const k = id + '.' + c; if (this.cache[k] !== on) { this.cache[k] = on; $(id).classList.toggle(c, on); } },
  mode(m) {
    document.body.dataset.mode = m; if (Game.camp && m !== 'title') document.body.dataset.camp = 1; else delete document.body.dataset.camp; if (m === 'title') { Title.show(); } delete document.body.dataset.opts;
    if (m !== 'menu') Fogata.on = false; $('caption').classList.remove('on'); if (m === 'pause') { $('restart').hidden = !!Game.camp; $('retreat').hidden = !Game.camp || Camp.one('prologo') && !Trial.on; if (Game.camp) $('retreat').querySelector('.lbl').textContent = Trial.on ? 'Dejar la prueba' : Camp.exitTo.room === 'seis' ? 'Volver a Seis Tumbas' : 'Volver a la última vela'; $('pauseWhere').textContent = Game.camp ? [Camp.room.name, ZONES[Camp.room.zone], Cielo.text()].filter(Boolean).join(', ') : 'Modo Oleadas'; if (Asist.on) $('pauseWhere').textContent += '. Modo asistido'; $('pauseHelp').replaceChildren(...Keys.help()); }
    if (m === 'dead' && Game.camp) { $('deadInfo').textContent = pick(['La tierra ya te conoce. Te devuelve.', 'Seis años de práctica y todavía duele.', 'Vuelves a la última vela. Lo que llevabas, lo llevas.', 'Nadie muere del todo. Es el problema, de hecho.']); $('retry').querySelector('.lbl').textContent = 'Levantarse'; $('retry').hidden = false; $('again').hidden = true; $('retry').focus({ preventScroll: true }); return; } $('again').hidden = false;
    if (m === 'dead') {
      $('deadInfo').textContent = Game.wave ? `Caíste en la oleada ${Game.wave}. Enemigos abatidos: ${Game.kills}.` : 'La práctica también muerde: cuidado con los barriles.';
      $('retry').querySelector('.lbl').textContent = `Repetir la oleada ${Game.wave}`; $('retry').hidden = !Game.wave;
    }
    const b = { fin: 'finGo', pause: 'resume', dead: Game.wave ? 'retry' : 'again' }[m];
    if (b) $(b).focus({ preventScroll: true }); else if (m !== 'menu' && m !== 'talk' && m !== 'title') document.activeElement?.blur();
  },
  toast(a, b = '') { this.paint('toastA', a, 34, PAL.bone[4], PAL.sand[3]); $('toastB').textContent = b; const t = $('toast'); t.classList.remove('on'); void t.offsetWidth; t.classList.add('on'); },
  // Rótulos en píxeles sobre un lienzo; el texto queda accesible en aria-label
  paint(id, txt, size, hi, low, th = 3) {
    const c = $(id); if (c.dataset.txt === txt + hi) return; c.dataset.txt = txt + hi; c.setAttribute('aria-label', txt); if (!txt) { c.width = c.height = 1; return; }
    const w = Words.get(txt, size, hi, { low, th }); c.width = w.width; c.height = w.height; c.style.setProperty('--w', w.width); c.getContext('2d').drawImage(w, 0, 0);
  },
  // --- Campaña ---
  say(s) { this.hint(s); clearTimeout(this.hintTimer); this.hintTimer = setTimeout(() => this.hint(''), 1900); },
  replay(id) { const t = $(id); t.classList.remove('on'); void t.offsetWidth; t.classList.add('on'); },
  place(a, b) { this.paint('placeA', a, 36, PAL.bone[4], PAL.sand[3]); $('placeB').textContent = b; $('toast').classList.remove('on'); this.placeAt = performance.now(); this.replay('place'); },
  news(a, b, c) { const q = this.newsQ || (this.newsQ = []); q.push([a, b, c]); if (!this.newsOn) this.nextNews(); },
  nextNews() {
    const n = this.newsQ.shift(); this.newsOn = !!n; if (!n) return; const [a, b, c] = n, fin = /cumplid|cerrad/i.test(a), file = /xpediente/.test(a); $('news').replaceChildren(Icons.el(fin ? 'sello' : file ? 'carpeta' : 'encargo', fin ? 'sangre' : 'tinta'), el('div', '', el('b', '', a), el('span', '', b), el('small', '', c || ''))); $('news').classList.toggle('fin', fin);
    if (Game.camp && Camp.S && Missions.text(Chron.track) === b) this.goalTold = b; this.replay('news'); Sfx.play(fin ? 'uiSello' : file ? 'uiCarpeta' : 'uiHoja'); setTimeout(() => this.nextNews(), this.newsQ.length ? 2600 : 4600);
  },
  // Lo que Sexto apunta sobre la marcha: una sola nota aunque lleguen varias cosas a la vez
  jot(list) {
    const L = list.filter(f => f[0] !== 'misiones'); if (!L.length) return; const box = $('jot'), now = performance.now(); if (now - (this.jotAt || -1e4) > 4200) this.jots = []; this.jots.push(...L); this.jotAt = now; const cut = this.jots.slice(-3).reverse(), more = this.jots.length - cut.length;
    box.replaceChildren(Icons.el('pluma', 'hueso'), el('div', '', el('b', '', this.jots.every(f => f[0] === 'papeles') ? 'Expedientes' : 'Cuaderno', Kit.kbd(this.jots.every(f => f[0] === 'papeles') ? 'KeyN' : 'KeyJ')), ...cut.map(f => el('span', '', f[1])), more > 0 ? el('small', '', `y ${more} más`) : null)); this.replay('jot'); Sfx.play('uiPluma');
  },
  weapon(k) { this.say(WEAPON[k].name); }, coin(n) { this.coins = { n: (this.coins && Game.time - this.coins.t < 2 ? this.coins.n : 0) + n, t: Game.time }; },
  boss(e, name, sub) { Hud.boss = e ? { e, name, sub, v: 0 } : null; if (e) { $('place').classList.remove('on'); this.toast('', sub); } },
  goalMode: 1, goalAt: -99,
  // Con quién, con qué o adónde: la frase cambia con el objeto, igual que el dibujo
  verb(o) { const t = Camp.label(o); if (o.k === 'npc') return [NPC[o.id].look.dog ? 'Saludar' : t, NPC[o.id].name.split(',')[0]]; if (o.k === 'door') return [t, ROOMS[o.id].name]; if (o.k === 'lock') return Camp.has(o.arg[0]) ? ['Abrir', ''] : ['Mirar', 'Cerrado']; if (o.k === 'doc') return Camp.S.docs.includes(o.id) ? ['Releer', DOCS[o.id][0]] : [t, '']; if (o.k === 'juegos') return [t, 'La mesa del fondo']; return [t, '']; },
  camp() {
    const S = Camp.S, near = Eye.on ? null : Camp.near, o = near ? near.id + near.k + Pad.on + Touch.on + this.verb(near) : '', b = $('prompt'); if (this.cache.prompt !== o) { this.cache.prompt = o; b.className = 'play-only'; if (near) { const [ic, tone] = Hud.sign(near), [v, what] = this.verb(near); b.replaceChildren(Icons.el(ic, tone), Kit.kbd('KeyE'), el('span', '', el('b', '', v), what && el('small', '', what))); b.dataset.kind = tone; void b.offsetWidth; b.className = 'play-only on'; } }
    if (near && Touch.on) b.style.transform = ''; else if (near) { const k = View.s / View.dpr, up = Hud.sign(near)[2] / A, w = b.offsetWidth / 2, x = clamp((near.x - Game.cam.x) * k, w + 12, innerWidth - w - 12), y = clamp((near.y - Game.cam.y - up) * k, 90, innerHeight - 40); b.style.transform = `translate(${Math.round(x)}px, ${Math.round(y)}px) translate(-50%, -100%)`; }
    // Bolsa: sale al cobrar, al pagar y en los sitios donde se gasta
    const key = S.silver + '|' + S.souls; if (this.cache.money !== key) { if (this.cache.money !== undefined) this.moneyAt = Game.time; this.cache.money = key; $('silver').textContent = S.silver; $('souls').textContent = S.souls; } const c = this.coins && Game.time - this.coins.t < 2.5 ? `+${this.coins.n}` : ''; this.set('gain', c); this.cls('purse', 'on', Game.time - (this.moneyAt ?? -99) < 5 || !!Camp.room.town || !!Camp.room.inside);
    this.set('timer', Trial.on ? Trial.on.label() : Camp.timer ? Camp.timer.label + ': ' + Math.ceil(Camp.timer.t) : ''); this.set('crono', Crono.text); this.set('split', Crono.cut); this.cls('split', 'late', !Crono.ahead); this.cls('timer', 'late', !!Camp.timer && Camp.timer.t < 10);
    // Encargo que se sigue: aparece al cambiar o al llegar a otro sitio y se retira solo
    const m = Chron.track, g = Missions.done(m) ? '' : Missions.text(m); if (this.cache.goal !== g + m.id) { this.cache.goal = g + m.id; this.goalSeen = Game.time; $('goal').replaceChildren(...(g ? [Icons.el(m.main ? 'estrella' : 'encargo', 'bronce'), el('div', '', el('b', '', m.title), el('span', '', g))] : [])); } if (this.goalAt > (this.goalSeen ?? -99) + 40) this.goalSeen = this.goalAt; if (this.goalSeen > Game.time || $('place').classList.contains('on') && performance.now() - this.placeAt < 3300) this.goalSeen = Game.time;
    const f = !!Game.fighting; this.cls('goal', 'on', !!g && !f && this.goalMode > 0 && (this.goalMode === 2 || Game.time - this.goalSeen < 7 && Game.time > this.goalSeen && !(this.newsOn && this.goalTold === g))); if (this.cache.fight !== f) { this.cache.fight = f; if (f) document.body.dataset.fight = 1; else delete document.body.dataset.fight; }
  },
  hint(s) { this.set('hint', s); },
  gunEvent(ev) { // explica solo los errores, junto con una sacudida del tambor
    const m = { needBolt: 'Mantén {KeyR} para abrir el cerrojo', jam: 'Demasiado pronto: la palanca se ha trabado', fumble: 'Demasiado rápido: se cayó la bala', blocked: 'Hay casquillos dentro: expúlsalos con {KeyE}', needOpen: 'El tambor está cerrado: ábrelo con {KeyR}', dry: { carabina: 'Sin balas: {Mouse2} para cargar', recortada: 'Sin cartuchos: ábrela con {KeyR}', fusil: 'Sin balas: mantén {KeyR} y pulsa {KeyE}' }[Game.player.gun.kind] || 'Sin balas: abre el tambor con {KeyR}' }[ev];
    if (!m) return; Hud.jolt = 4; this.guideAt = Game.time; if (ev === 'fumble' || ev === 'jam') Pad.buzz(0.5, 70);
    this.hint(Keys.text(m)); clearTimeout(this.hintTimer); this.hintTimer = setTimeout(() => this.hint(''), 1100);
  },
  // Guía de recarga: cuatro casillas en columna, en el orden en que se hacen. Cada arma pone sus dibujos y sus verbos.
  // [dibujo, verbo, tecla, se puede, es lo que toca, avance de 0 a 1, cuenta]
  steps(g) {
    const K = g.kind, open = g.state === 'open', half = g.state === 'opening', shut = g.state === 'closed', E = g.count(EMPTY), S = g.count(SPENT), full = g.loaded === g.cap, n = `${g.loaded} de ${g.cap}`, seat = g.fumbleT > 0 ? 0 : clamp(g.since / g.seatEnd, 0, 1), sw = half ? g.t / CFG.gun.swing : open ? 1 : 0, cl = g.state === 'closing' ? g.t / CFG.gun.swing : 0;
    if (K === 'carabina') { const L = WEAPON.carabina.lever; return [null, ['mecanismo', 'Palanca', 'KeyE', g.lever > 0, !!g.inLever, g.lever > 0 ? clamp(g.leverT / L, 0, 1) : 0, ''], ['cargar', 'Cargar', 'Mouse2', E > 0, E > 0 && g.loaded < 3, seat, n], null]; }
    if (K === 'recortada') return [['abrir', 'Quebrar', 'KeyR', shut, shut && !g.loaded, sw, ''], null, ['cartucho', 'Cargar', 'Mouse2', open && E > 0, open && E > 0, open ? seat : 0, n], ['cerrar', 'Cerrar', 'KeyR', open, open && full, cl, '']];
    if (K === 'fusil') return [['cerrojo', 'Mantener', 'KeyR', !open, !open && g.nextLive() < 0, open ? 1 : 0, ''], ['peine', 'Peine entero', 'KeyE', open && E > 0, open && g.loaded < 3 && !g.clipT, g.clipT > 0 ? 1 - g.clipT / WEAPON.fusil.clip : 0, ''], ['cargar', 'Una bala', 'Mouse2', open && E > 0, false, open ? seat : 0, n], ['cerrar', 'Soltar', 'KeyR', open, !!g.inBolt && !g.busy, open && !g.busy ? clamp(g.t / g.W[0], 0, 1) : 0, '']];
    return [['abrir', g.state === 'latched' ? 'Soltar' : 'Abrir', 'KeyR', shut || g.state === 'latched', shut && !g.loaded || g.state === 'latched', sw, ''], ['expulsar', 'Expulsar', 'KeyE', open && S > 0, open && S > 0, g.ejectT > 0 ? 1 - g.ejectT / CFG.gun.eject : 0, S ? String(S) : ''], ['cargar', 'Cargar', 'Mouse2', open && E > 0, open && E > 0 && !S, open ? seat : 0, n], ['cerrar', 'Cerrar', 'KeyR', open, open && full, cl, '']];
  },
  guide(g) {
    const want = Hud.guide > 0 && (g.state !== 'closed' || g.loaded <= (g.cap > 2 ? 1 : 0) || g.lever > 0 || !Game.camp && Game.time < 20 || Game.time - (this.guideAt ?? -9) < 2); if (g.state !== 'closed') this.guideAt = Game.time; this.cls('steps', 'on', !!want); if (!want) return;
    this.steps(g).forEach((s, i) => {
      const id = 's' + (i + 1), q = $(id); this.cls(id, 'off', !s); if (!s) return; const [ic, name, code, can, now, k, n] = s, key = [ic, name, code, now, Pad.on, can].join(); if (this.cache[id] !== key) { this.cache[id] = key; q.replaceChildren(Icons.el(ic === 'peine' ? 'bala' : ic, now ? 'bronce' : can ? 'hueso' : 'gris'), Kit.kbd(code), el('span', 'lbl', name), el('b', 'n'), el('i', 'rail', el('i'))); this.cache[id + 'n'] = this.cache[id + 'k'] = null; }
      if (this.cache[id + 'n'] !== n) { this.cache[id + 'n'] = n; q.querySelector('.n').textContent = n; } const w = Math.round(clamp(k, 0, 1) * 20) * 5; if (this.cache[id + 'k'] !== w) { this.cache[id + 'k'] = w; q.querySelector('.rail i').style.width = w + '%'; } this.cls(id, 'can', can); this.cls(id, 'now', now);
    }); const hot = g.inRhythm && g.count(EMPTY) > 0; this.cls('s3', 'hot', !!hot); this.cls('s2', 'hot', !!g.inLever); this.cls('s4', 'hot', !!g.inBolt && !g.busy);
  },
  update() {
    if (Game.mode === 'title' || !Game.player) return;
    const g = Game.player.gun; this.guide(g); if (this.cache.gunName !== g.kind + g.loaded) { this.cache.gunName = g.kind + g.loaded; $('gunbox').setAttribute('aria-label', `${WEAPON[g.kind].name}, ${g.loaded} de ${g.cap} balas`); }
    if (Game.camp) { this.camp(); this.set('wave', World.arena && Game.fighting ? `Toque ${Game.wave} de 3: quedan ${Game.enemies.length + Game.queue.length}` : ''); return; }
    this.set('wave', Game.fighting ? `Oleada ${Game.wave}: quedan ${Game.enemies.length + Game.queue.length}` : Game.wave ? `Oleada ${Game.wave + 1} en ${Math.max(1, Math.ceil(Game.brk))}` : 'Práctica');
    const top = Game.rank === RANKS.length - 1; this.paint('rank', RANKS[Game.rank][1], 26, top ? PAL.ember[4] : PAL.bone[3], top ? PAL.ember[2] : PAL.crimson[3], 2);
  },
};

$('menuBack').onclick = () => Menus.close(); $('talk').onclick = e => { if (!e.target.closest('button')) Talk.tap(); }; $('finGo').onclick = () => Finale.end();
$('quit').onclick = () => { if (Game.camp) { Camp.save(); } Game.toTitle(); };
$('play').onclick = $('again').onclick = $('restart').onclick = () => { Sfx.init(); Game.start(0); };
$('retry').onclick = () => { Sfx.init(); Game.camp ? Camp.respawn() : Game.start(Game.wave); };
$('retreat').onclick = () => Camp.retreat(); $('resume').onclick = () => Game.togglePause();
try { Game.best = +localStorage.getItem('seis-tumbas-mejor') || 0; } catch {}
addEventListener('beforeunload', () => Camp.save()); addEventListener('pagehide', () => Camp.save());
if (Game.best) $('best').textContent = `Tu mejor marca: oleada ${Game.best}`;

// Arranque: espera a las tipografías (máximo 2 s) porque los rótulos del decorado se hornean con ellas
async function boot() {
  await Promise.race([Promise.all(['34px Rye', '20px "IM Fell English"', '13px "v-kalam"'].map(f => document.fonts.load(f, 'Áñ¡A'))).catch(() => {}), new Promise(r => setTimeout(r, 2000))]);
  await Promise.race([Assets.load(), new Promise(r => setTimeout(r, 6000))]);
  Materials.boot(); World.build(); Game.player = new Player(33 * T - 24, 22 * T); Touch.boot(); Cloud.boot(); Opts.load(); Render.boot(); Covers.set(); Sfx.theme = Sfx.menu;
  UI.paint('logo1', 'DEADWOOD', 74, PAL.bone[4], PAL.sand[3], 4); UI.paint('logo2', 'GOSPEL', 74, PAL.bone[4], PAL.crimson[3], 4); UI.paint('pauseT', 'Pausa', 40, PAL.bone[4], PAL.sand[3]); UI.paint('deadT', 'Has caído', 48, PAL.crimson[4], PAL.crimson[2]);
  document.querySelectorAll('canvas[data-word]').forEach(c => { const w = Words.get(c.dataset.word, 40, PAL.bone[4], { low: PAL.sand[3], th: 3 }); c.width = w.width; c.height = w.height; c.style.setProperty('--w', w.width); c.setAttribute('role', 'img'); c.setAttribute('aria-label', c.dataset.word); c.getContext('2d').drawImage(w, 0, 0); }); document.querySelectorAll('[data-icon]').forEach(b => b.prepend(Icons.el(b.dataset.icon, b.dataset.tone || 'bronce')));
  addEventListener('resize', () => { if (!innerWidth || !innerHeight) return; Render.resize(); if (Game.mode !== 'title') Game.snapCam(); else Covers.resize(); });
  document.body.classList.add('ready'); UI.mode('title'); requestAnimationFrame(t => Game.loop(t)); Cloud.start();
}
