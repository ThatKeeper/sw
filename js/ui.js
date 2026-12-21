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
  toast(a, b = '') { $('toastA').textContent = a; $('toastB').textContent = b; const t = $('toast'); t.classList.remove('on'); void t.offsetWidth; t.classList.add('on'); },
  hint(s) { this.set('hint', s); },
  gunEvent(ev) { // explica solo los errores, junto con una sacudida del tambor
    const m = { fumble: 'Demasiado rápido: se cayó la bala', blocked: 'Hay casquillos dentro: expúlsalos con E', needOpen: 'El tambor está cerrado: ábrelo con R', dry: 'Sin balas: abre el tambor con R' }[ev];
    if (!m) return;
    Render.jolt = 4; this.hint(m); clearTimeout(this.hintTimer); this.hintTimer = setTimeout(() => this.hint(''), 1100);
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
    this.set('rank', RANKS[Game.rank][1]); this.cls('rank', 'top', Game.rank === RANKS.length - 1);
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
$('shake').onchange = () => { Game.shakeOn = $('shake').checked; };
if (matchMedia('(prefers-reduced-motion: reduce)').matches) { Game.shakeOn = false; $('shake').checked = false; }
document.querySelectorAll('.keys').forEach(el => { el.innerHTML = $('keysTpl').innerHTML; });
try { Game.best = +localStorage.getItem('seis-tumbas-mejor') || 0; } catch {}
if (Game.best) $('best').textContent = `Tu mejor marca: oleada ${Game.best}`;

World.build(); Render.makeLayers(); Render.makeWorld(); Render.resize();
addEventListener('resize', () => { Render.resize(); if (Game.player && Game.mode !== 'title') Game.snapCam(); });
UI.mode('title');
requestAnimationFrame(t => Game.loop(t));
