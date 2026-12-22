// PORTADA Y OPCIONES. La portada tiene una vista de inicio y cuatro más; las opciones son las mismas desde aquí y desde la pausa.
const Title = {
  view: 'inicio', typed: '',
  // La partida que ofrece «Continuar» es la última que se guardó
  last() { let best = null; for (const n of [1, 2, 3]) { const S = Camp.read(n); if (S && (!best || (S.when || 0) > (best.S.when || 0))) best = { n, S }; } return best; },
  show(v = 'inicio') {
    this.view = v; $('title').dataset.view = v; const L = this.last(); if (v === 'partidas') Menus.slots();
    $('go').textContent = L ? 'Continuar' : 'Jugar'; $('last').textContent = L ? `${ROOMS[L.S.room].name}. ${Math.floor(L.S.time / 3600)} h ${Math.floor(L.S.time / 60) % 60} min, ${Camp.percent(L.S)} %` : 'Hace seis años que es mediodía. Has salido de la sexta tumba y nadie quiere decirte tu nombre.';
    const b = document.querySelector(v === 'inicio' ? '#go' : `#title [data-name=${v}] button:not(.del)`); if (b) b.focus({ preventScroll: true });
  },
  go() { const L = this.last(); Sfx.init(); Sfx.play('learn'); if (L) Camp.start(L.n, L.S); else Camp.start(1, null); },
  opts(on) { if (on) { this.from = document.activeElement; document.body.dataset.opts = 1; $('easy').checked = !!(Game.camp && Camp.S.easy); $('vol').focus({ preventScroll: true }); } else { delete document.body.dataset.opts; Opts.save(); if (this.from) this.from.focus({ preventScroll: true }); } },
  // Teclado: flechas para moverse, Escape para volver y, si alguien teclea lo que no debe, la puerta de atrás
  key(e) {
    const c = e.code, o = !!document.body.dataset.opts; if (Secret.key(e)) return true;
    if (o) { if (c === 'Escape') { this.opts(false); return true; } if (c === 'ArrowDown' || c === 'ArrowUp') { if (e.target.tagName === 'SELECT') return false; const all = [...$('opts').querySelectorAll('input, select, button')].filter(q => q.offsetParent); all[(all.indexOf(document.activeElement) + (c === 'ArrowDown' ? 1 : -1) + all.length) % all.length].focus(); return true; } return !['Tab', 'Enter', 'Space', 'ArrowLeft', 'ArrowRight'].includes(c) && c !== 'F5'; }
    if (Game.mode === 'pause' && (c === 'ArrowDown' || c === 'ArrowUp')) { Menus.move(c === 'ArrowDown' ? 1 : -1, $('pause')); return true; }
    if (Game.mode !== 'title') return false; Sfx.init();
    if (c === 'Escape' && this.view !== 'inicio') { this.show(); return true; } if (c === 'ArrowDown' || c === 'ArrowUp') { Menus.move(c === 'ArrowDown' ? 1 : -1, document.querySelector(this.view === 'inicio' ? '#title .home' : `#title [data-name=${this.view}]`)); Sfx.play('radial'); return true; }
    return false;
  },
};
const Opts = {
  KEY: 'seis-tumbas-opciones', ids: { v: 'vol', z: 'voz', m: 'mus', s: 'shake', t: 'txtSpeed', p: 'plain' },
  apply() {
    Sfx.setVol($('vol').value / 100, $('mus').value / 100); Sfx.voiceVol = $('voz').value / 80; Talk.speed = +$('txtSpeed').value; Talk.plain = $('plain').checked; Game.shakeOn = $('shake').checked; VFX.calm = !Game.shakeOn;
  },
  load() { if (matchMedia('(prefers-reduced-motion: reduce)').matches) $('shake').checked = false; try { const o = JSON.parse(localStorage.getItem(this.KEY)) || {}; for (const k in this.ids) if (o[k] !== undefined) { const q = $(this.ids[k]); if (q.type === 'checkbox') q.checked = !!o[k]; else q.value = o[k]; if (q.value === '') q.value = 1; } } catch {} this.apply(); },
  save() { const o = {}; for (const k in this.ids) { const q = $(this.ids[k]); o[k] = q.type === 'checkbox' ? q.checked : +q.value; } try { localStorage.setItem(this.KEY, JSON.stringify(o)); } catch {} },
};
for (const id of Object.values(Opts.ids)) $(id).addEventListener('input', () => { Opts.apply(); Opts.save(); });
$('voz').addEventListener('change', () => { Sfx.init(); ['o', 'a', 'e'].forEach((v, i) => setTimeout(() => Sfx.talk('barragan', v, 1 + i * 0.05), i * 110)); }); $('vol').addEventListener('change', () => { Sfx.init(); Sfx.play('shot'); });
$('go').onclick = () => Title.go(); $('openOpts').onclick = $('pauseOpts').onclick = () => { Sfx.init(); Title.opts(true); }; $('optsBack').onclick = () => Title.opts(false);
document.querySelectorAll('#title [data-go]').forEach(b => { b.onclick = () => { Sfx.init(); Sfx.play('papel'); Title.show(b.dataset.go); }; }); document.querySelectorAll('#title .back').forEach(b => { b.onclick = () => { Sfx.play('papel'); Title.show(); }; });
$('title').addEventListener('pointerdown', () => Sfx.init()); // los navegadores no dejan sonar nada hasta el primer clic
