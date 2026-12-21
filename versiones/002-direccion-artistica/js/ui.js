// Textos y menús (HTML) y arranque. El arma, la salud y la mira se dibujan en el lienzo.
const $ = id => document.getElementById(id);
const UI = {
  cache: {},
  set(id, v) { if (this.cache[id] !== v) { this.cache[id] = v; $(id).textContent = v; } },
  cls(id, c, on) { const k = id + '.' + c; if (this.cache[k] !== on) { this.cache[k] = on; $(id).classList.toggle(c, on); } },
  mode(m) {
    document.body.dataset.mode = m;
    if (m === 'dead') {
      $('deadInfo').textContent = Game.wave ? `Caíste en la oleada ${Game.wave}. Enemigos abatidos: ${Game.kills}.` : 'La práctica también muerde: cuidado con los barriles.';
      $('retry').textContent = `Repetir la oleada ${Game.wave}`; $('retry').hidden = !Game.wave;
    }
    const b = { title: 'play', pause: 'resume', dead: Game.wave ? 'retry' : 'again' }[m];
    if (b) $(b).focus({ preventScroll: true }); else document.activeElement?.blur();
  },
  toast(a, b = '') { this.paint('toastA', a, 34, PAL.bone[4], PAL.sand[3]); $('toastB').textContent = b; const t = $('toast'); t.classList.remove('on'); void t.offsetWidth; t.classList.add('on'); },
  // Rótulos en píxeles sobre un lienzo; el texto queda accesible en aria-label
  paint(id, txt, size, hi, low, th = 3) {
    const c = $(id); if (c.dataset.txt === txt + hi) return; c.dataset.txt = txt + hi; c.setAttribute('aria-label', txt); if (!txt) { c.width = c.height = 1; return; }
    const w = Words.get(txt, size, hi, { low, th }); c.width = w.width; c.height = w.height; c.style.setProperty('--w', w.width); c.getContext('2d').drawImage(w, 0, 0);
  },
  hint(s) { this.set('hint', s); },
  gunEvent(ev) { // explica solo los errores, junto con una sacudida del tambor
    const m = { fumble: 'Demasiado rápido: se cayó la bala', blocked: 'Hay casquillos dentro: expúlsalos con E', needOpen: 'El tambor está cerrado: ábrelo con R', dry: 'Sin balas: abre el tambor con R' }[ev];
    if (!m) return;
    Hud.jolt = 4; this.hint(m); clearTimeout(this.hintTimer); this.hintTimer = setTimeout(() => this.hint(''), 1100);
  },
  update() {
    if (Game.mode === 'title' || !Game.player) return;
    const g = Game.player.gun, open = g.state === 'open' || g.state === 'opening', empty = g.count(EMPTY), spent = g.count(SPENT);
    // Pasos de la recarga: "can" = posible, "now" = lo más útil ahora mismo
    this.set('kOpen', g.state === 'latched' ? 'Suelta R' : 'Abrir');
    this.cls('sOpen', 'can', !open); this.cls('sOpen', 'now', !open && g.loaded === 0);
    this.cls('sEject', 'can', open && spent > 0); this.cls('sEject', 'now', open && spent > 0);
    this.cls('sLoad', 'can', open && empty > 0); this.cls('sLoad', 'now', open && empty > 0 && !spent);
    this.cls('sClose', 'can', open); this.cls('sClose', 'now', open && g.loaded === 6);
    this.set('state', { closed: 'Cerrado', latched: 'Seguro libre', opening: 'Abriendo', open: 'Abierto', closing: 'Cerrando' }[g.state] + ', ' + (g.loaded === 6 ? 'lleno' : g.loaded === 1 ? '1 bala' : g.loaded + ' balas'));
    this.set('wave', Game.fighting ? `Oleada ${Game.wave}: quedan ${Game.enemies.length + Game.queue.length}` : Game.wave ? `Oleada ${Game.wave + 1} en ${Math.max(1, Math.ceil(Game.brk))}` : 'Práctica');
    const top = Game.rank === RANKS.length - 1; this.paint('rank', RANKS[Game.rank][1], 26, top ? PAL.ember[4] : PAL.bone[3], top ? PAL.ember[2] : PAL.crimson[3], 2);
  },
};

$('play').onclick = $('again').onclick = $('restart').onclick = () => { Sfx.init(); Game.start(0); };
$('retry').onclick = () => { Sfx.init(); Game.start(Game.wave); };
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
if (Game.best) $('best').textContent = `Tu mejor marca: oleada ${Game.best}`;

// Arranque: espera a las tipografías (máximo 2 s) porque los rótulos del decorado se hornean con ellas
async function boot() {
  await Promise.race([Promise.all(['34px Rye', '20px "IM Fell English"'].map(f => document.fonts.load(f, 'Áñ¡A'))).catch(() => {}), new Promise(r => setTimeout(r, 2000))]);
  World.build(); Game.player = new Player(33 * T - 24, 22 * T); Render.boot();
  UI.paint('logo1', 'SEIS', 74, PAL.bone[4], PAL.sand[3], 4); UI.paint('logo2', 'TUMBAS', 74, PAL.bone[4], PAL.crimson[3], 4); UI.paint('pauseT', 'Pausa', 40, PAL.bone[4], PAL.sand[3]); UI.paint('deadT', 'Has caído', 48, PAL.crimson[4], PAL.crimson[2]);
  addEventListener('resize', () => { Render.resize(); if (Game.mode !== 'title') Game.snapCam(); });
  document.body.classList.add('ready'); UI.mode('title'); requestAnimationFrame(t => Game.loop(t));
}
boot();
