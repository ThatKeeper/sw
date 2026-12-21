// Textos y menús (HTML) y arranque. El arma, la salud y la mira se dibujan en el lienzo.
const $ = id => document.getElementById(id);
const UI = {
  cache: {},
  set(id, v) { if (this.cache[id] !== v) { this.cache[id] = v; $(id).textContent = v; } },
  cls(id, c, on) { const k = id + '.' + c; if (this.cache[k] !== on) { this.cache[k] = on; $(id).classList.toggle(c, on); } },
  mode(m) {
    document.body.dataset.mode = m; if (Game.camp && m !== 'title') document.body.dataset.camp = 1; else delete document.body.dataset.camp; if (m === 'title') { Menus.slots(); $('esc').hidden = false; }
    if (m === 'pause') { $('restart').hidden = !!Game.camp; $('easy').checked = !!(Game.camp && Camp.S.easy); }
    if (m === 'dead' && Game.camp) { $('deadInfo').textContent = pick(['La tierra ya te conoce. Te devuelve.', 'Seis años de práctica y todavía duele.', 'Vuelves a la última vela. Lo que llevabas, lo llevas.', 'Nadie muere del todo. Es el problema, de hecho.']); $('retry').textContent = 'Levantarse'; $('retry').hidden = false; $('again').hidden = true; $('retry').focus({ preventScroll: true }); return; } $('again').hidden = false;
    if (m === 'dead') {
      $('deadInfo').textContent = Game.wave ? `Caíste en la oleada ${Game.wave}. Enemigos abatidos: ${Game.kills}.` : 'La práctica también muerde: cuidado con los barriles.';
      $('retry').textContent = `Repetir la oleada ${Game.wave}`; $('retry').hidden = !Game.wave;
    }
    const b = { title: 'slot1', fin: 'finGo', pause: 'resume', dead: Game.wave ? 'retry' : 'again' }[m];
    if (b) $(b).focus({ preventScroll: true }); else if (m !== 'menu' && m !== 'talk') document.activeElement?.blur();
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
  place(a, b) { this.paint('placeA', a, 36, PAL.bone[4], PAL.sand[3]); $('placeB').textContent = b; $('toast').classList.remove('on'); this.replay('place'); },
  news(a, b, c) { const q = this.newsQ || (this.newsQ = []); q.push([a, b, c]); if (!this.newsOn) this.nextNews(); },
  nextNews() { const n = this.newsQ.shift(); this.newsOn = !!n; if (!n) return; const [a, b, c] = n; $('news').replaceChildren(el('b', '', a), b, el('small', '', c || '')); this.replay('news'); if (a !== 'Encargo cumplido') Sfx.play('papel'); setTimeout(() => this.nextNews(), this.newsQ.length ? 2600 : 4600); },
  weapon(k) { this.say(WEAPON[k].name); }, coin(n) { this.coins = { n: (this.coins && Game.time - this.coins.t < 2 ? this.coins.n : 0) + n, t: Game.time }; },
  boss(e, name, sub) { Hud.boss = e ? { e, name, sub, v: 0 } : null; if (e) { $('place').classList.remove('on'); this.toast('', sub); } },
  camp() {
    const S = Camp.S, near = Camp.near; const o = near && !Eye.on ? `${near.id}${Camp.label(near)}` : ''; if (this.cache.prompt !== o) { this.cache.prompt = o; $('prompt').replaceChildren(...(o ? [el('kbd', '', 'E'), Camp.label(near) + (near.k === 'npc' ? ' con ' + NPC[near.id].name.split(',')[0] : near.k === 'door' ? ' en ' + ROOMS[near.id].name : '')] : [])); }
    const c = this.coins && Game.time - this.coins.t < 2.5 ? ` (+${this.coins.n})` : ''; this.set('purse', `${S.silver} plata${c}  ${S.souls} almas`); this.set('timer', Camp.timer ? Camp.timer.label + ': ' + Math.ceil(Camp.timer.t) : '');
    const m = MISSIONS[0], g = Missions.done(m) ? '' : Missions.text(m); if (this.cache.goal !== g) { this.cache.goal = g; $('goal').replaceChildren(...(g ? [el('b', '', m.title), g] : [])); } const f = !!Game.fighting; if (this.cache.fight !== f) { this.cache.fight = f; if (f) document.body.dataset.fight = 1; else delete document.body.dataset.fight; }
  },
  hint(s) { this.set('hint', s); },
  gunEvent(ev) { // explica solo los errores, junto con una sacudida del tambor
    const m = { needBolt: 'Mantén R para abrir el cerrojo', jam: 'Demasiado pronto: la palanca se ha trabado', fumble: 'Demasiado rápido: se cayó la bala', blocked: 'Hay casquillos dentro: expúlsalos con E', needOpen: 'El tambor está cerrado: ábrelo con R', dry: { carabina: 'Sin balas: clic derecho para cargar', recortada: 'Sin cartuchos: ábrela con R', fusil: 'Sin balas: mantén R y pulsa E' }[Game.player.gun.kind] || 'Sin balas: abre el tambor con R' }[ev];
    if (!m) return;
    Hud.jolt = 4; this.hint(m); clearTimeout(this.hintTimer); this.hintTimer = setTimeout(() => this.hint(''), 1100);
  },
  update() {
    if (Game.mode === 'title' || !Game.player) return;
    const g = Game.player.gun, open = g.state === 'open' || g.state === 'opening', empty = g.count(EMPTY), spent = g.count(SPENT), K = g.kind, full = g.loaded === g.cap;
    // Pasos de la recarga: "can" = posible, "now" = lo más útil ahora mismo. Cambian con el arma.
    const steps = {
      revolver: [[g.state === 'latched' ? 'Suelta R' : 'Abrir', !open, !open && g.loaded === 0], ['Expulsar', open && spent > 0, open && spent > 0], ['Cargar', open && empty > 0, open && empty > 0 && !spent], ['Cerrar', open, open && full]],
      carabina: [null, ['Palanca', g.lever > 0, !!g.inLever], ['Cargar', empty > 0, empty > 0 && g.loaded < 3], null],
      recortada: [['Quebrar', !open, !open && g.loaded === 0], ['Los dos cañones', !open && g.loaded === 2, false], ['Cargar', open && empty > 0, open && empty > 0], ['Cerrar', open, open && full]],
      fusil: [['Mantener: cerrojo', !open, !open && g.nextLive() < 0], ['Peine entero', open && empty > 0, open && g.loaded < 3], ['Cargar una', open && empty > 0, false], ['Soltar: cerrar', open, !!g.inBolt]],
    }[K];
    ['sOpen', 'sEject', 'sLoad', 'sClose'].forEach((id, i) => { const s = steps[i]; this.cls(id, 'off', !s); if (!s) return; this.set('k' + id.slice(1), s[0]); this.cls(id, 'can', !!s[1]); this.cls(id, 'now', !!s[2]); });
    this.set('state', (Game.camp ? WEAPON[K].short + '. ' : '') + ({ closed: 'Cerrado', latched: 'Seguro libre', opening: 'Abriendo', open: 'Abierto', closing: 'Cerrando' }[g.state]) + ', ' + (full ? 'lleno' : g.loaded === 1 ? '1 bala' : g.loaded + ' balas'));
    if (Game.camp) { this.camp(); this.set('wave', World.arena && Game.fighting ? `Toque ${Game.wave} de 3: quedan ${Game.enemies.length + Game.queue.length}` : ''); return; }
    this.set('wave', Game.fighting ? `Oleada ${Game.wave}: quedan ${Game.enemies.length + Game.queue.length}` : Game.wave ? `Oleada ${Game.wave + 1} en ${Math.max(1, Math.ceil(Game.brk))}` : 'Práctica');
    const top = Game.rank === RANKS.length - 1; this.paint('rank', RANKS[Game.rank][1], 26, top ? PAL.ember[4] : PAL.bone[3], top ? PAL.ember[2] : PAL.crimson[3], 2);
  },
};

$('menuBack').onclick = () => Menus.close(); $('talk').onclick = e => { if (!e.target.closest('button')) Talk.tap(); }; $('finGo').onclick = () => Finale.end();
$('easy').onchange = () => { if (Game.camp) Camp.S.easy = $('easy').checked; }; $('quit').onclick = () => { if (Game.camp) { Camp.save(); } Game.toTitle(); };
$('play').onclick = $('again').onclick = $('restart').onclick = () => { Sfx.init(); Game.start(0); };
$('retry').onclick = () => { Sfx.init(); Game.camp ? Camp.respawn() : Game.start(Game.wave); };
$('resume').onclick = () => Game.togglePause();
$('full').onclick = () => {
  if (document.fullscreenElement) return document.exitFullscreen();
  const no = () => { $('full').textContent = 'Pantalla completa no disponible'; };
  if (document.documentElement.requestFullscreen) document.documentElement.requestFullscreen().catch(no); else no();
};
$('vol').oninput = $('mus').oninput = () => Sfx.setVol($('vol').value / 100, $('mus').value / 100);
$('shake').onchange = () => { Game.shakeOn = $('shake').checked; VFX.calm = !Game.shakeOn; };
if (matchMedia('(prefers-reduced-motion: reduce)').matches) { Game.shakeOn = false; VFX.calm = true; $('shake').checked = false; }
document.querySelectorAll('.keys').forEach(el => { el.innerHTML = $('keysTpl').innerHTML; });
try { Game.best = +localStorage.getItem('seis-tumbas-mejor') || 0; } catch {}
addEventListener('beforeunload', () => Camp.save());
if (Game.best) $('best').textContent = `Tu mejor marca: oleada ${Game.best}`;

// Arranque: espera a las tipografías (máximo 2 s) porque los rótulos del decorado se hornean con ellas
async function boot() {
  await Promise.race([Promise.all(['34px Rye', '20px "IM Fell English"'].map(f => document.fonts.load(f, 'Áñ¡A'))).catch(() => {}), new Promise(r => setTimeout(r, 2000))]);
  World.build(); Game.player = new Player(33 * T - 24, 22 * T); Render.boot(); try { const o = JSON.parse(localStorage.getItem('seis-tumbas-opciones')); if (o) { $('vol').value = o.v; $('mus').value = o.m; $('shake').checked = o.s; Sfx.setVol(o.v / 100, o.m / 100); $('shake').onchange(); } } catch {}
  const keep = () => { try { localStorage.setItem('seis-tumbas-opciones', JSON.stringify({ v: +$('vol').value, m: +$('mus').value, s: $('shake').checked })); } catch {} }; for (const k of ['vol', 'mus', 'shake']) $(k).addEventListener('change', keep);
  UI.paint('logo1', 'SEIS', 74, PAL.bone[4], PAL.sand[3], 4); UI.paint('logo2', 'TUMBAS', 74, PAL.bone[4], PAL.crimson[3], 4); UI.paint('pauseT', 'Pausa', 40, PAL.bone[4], PAL.sand[3]); UI.paint('deadT', 'Has caído', 48, PAL.crimson[4], PAL.crimson[2]);
  addEventListener('resize', () => { Render.resize(); if (Game.mode !== 'title') Game.snapCam(); });
  document.body.classList.add('ready'); UI.mode('title'); requestAnimationFrame(t => Game.loop(t));
}
boot();
