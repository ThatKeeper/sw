// ASSETS GRABADOS. El juego toca y pinta los archivos de la carpeta assets/. Si falta alguno (o se borra la carpeta entera)
// lo genera al vuelo con el mismo código con el que se exportó, así que nunca se queda mudo ni ciego.
//   assets/indice.js            qué hay: hojas de sprites con sus recortes, fondos y bucles de música
//   assets/sonidos/paquete.js   los sonidos cortos empaquetados: con doble clic (file://) el navegador no deja leerlos sueltos
const Assets = {
  off: false, sheets: {}, buf: {}, takes: {}, deck: null, old: [], used: 0,
  get idx() { return globalThis.INDICE_ASSETS || { hojas: {}, cuadros: {}, fondos: {}, musica: {} }; },
  // Carga las hojas y el paquete de sonido. Nunca falla: lo que no llega se sustituye por el generador.
  load() {
    const img = (k, src) => new Promise(ok => { const i = new Image(); i.onload = () => { this.sheets[k] = i; ok(); }; i.onerror = ok; i.src = 'assets/' + src; });
    const js = src => new Promise(ok => { const s = document.createElement('script'); s.onload = s.onerror = ok; s.src = 'assets/' + src; document.head.append(s); });
    return js('indice.js').then(() => { this.pack = js('sonidos/paquete.js').then(() => this.decode()); return Promise.all([...Object.entries(this.idx.hojas).map(([k, s]) => img(k, s)), ...Object.entries(this.idx.fondos).map(([k, s]) => img('fondo:' + k, s))]); });
  },
  // --- Dibujos ---
  frame(key) { // devuelve el lienzo del cuadro, con su origen, o null
    const q = !this.off && this.idx.cuadros[key], im = q && this.sheets[q[0]]; if (!im) return null; const [, x, y, w, h, dx, dy, W, H, ox, oy] = q, [c, g] = mkCanvas(W, H); c.ox = ox; c.oy = oy; if (w) g.drawImage(im, x, y, w, h, dx, dy, w, h); this.used++; return c;
  },
  back(key) { const im = !this.off && this.sheets['fondo:' + key]; if (!im) return null; const [c, g] = mkCanvas(im.width, im.height); g.drawImage(im, 0, 0); return c; },
  // --- Sonidos cortos ---
  decode() {
    const S = globalThis.PAQUETE_SONIDOS, c = Sfx.ctx; if (!S || !c || this.decoded) return; this.decoded = true;
    for (const [k, b64] of Object.entries(S)) { const s = atob(b64), u = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) u[i] = s.charCodeAt(i); c.decodeAudioData(u.buffer).then(b => { this.buf[k] = b; const m = k.match(/^(.*)-(\d+)$/); if (m) this.takes[m[1]] = Math.max(this.takes[m[1]] || 0, +m[2] + 1); }, () => {}); }
  },
  play(k, { gain = 1, rate = 1, from = 0, len } = {}) { const c = Sfx.ctx, b = this.buf[k]; if (!b) return false; const s = c.createBufferSource(), g = c.createGain(); s.buffer = b; s.playbackRate.value = rate; g.gain.value = gain; s.connect(g).connect(Sfx.out); s.start(0, from, len); return true; },
  TUNED: new Set(['insert', 'insertFine', 'soul', 'marca', 'moneda', 'learn', 'mision', 'descanso', 'bell', 'pista', 'cofre']), // estos no varían de tono: son notas
  sound(name, a = 0) { if (this.off) return false; const n = this.takes['efectos/' + name], k = 'efectos/' + name + (n ? '-' + Math.min(n - 1, Math.max(0, Math.round(a))) : ''); return this.play(k, { rate: this.TUNED.has(name) ? 1 : 0.95 + Math.random() * 0.1 }); },
  foe(kind, ev) { const k = 'enemigos/' + kind + '-' + ev, n = this.takes[k]; return !this.off && !!n && this.play(k + '-' + (Math.random() * n | 0), { rate: 0.92 + Math.random() * 0.16 }); },
  voice(id, vowel, bend) { const i = 'aeiou'.indexOf(vowel); return !this.off && i >= 0 && this.play('voces/' + id, { gain: Sfx.voiceVol, rate: bend, from: i * 0.25, len: 0.2 }); },
  // --- Música: dos altavoces que se relevan justo donde acaba el bucle, y fundido al cambiar de tema o de calma a combate ---
  tune(key) { // devuelve false si no hay archivo: entonces lo toca el sintetizador
    const M = key && !this.off && this.idx.musica[key]; if (!M || M.roto) { this.hush(); return false; }
    if (!this.deck || this.deck.key !== key) { this.hush(); const mk = () => { const a = new Audio('assets/' + M.src); a.preload = 'auto'; a.volume = 0; a.onerror = () => { M.roto = true; }; return a; }; this.deck = { key, M, a: mk(), b: mk(), vol: 0 }; this.start(this.deck, 'a'); }
    return true;
  },
  start(d, k) { d.cur = k; const a = d[k]; a.currentTime = 0; const p = a.play(); if (p) p.catch(() => {}); },
  hush() { if (this.deck) { this.old.push(this.deck); this.deck = null; } },
  tick() { // cada 40 ms
    const vol = Math.min(1, Sfx.musicVol * 0.9), d = this.deck, set = (x, v) => { x.vol = clamp(v, 0, 1); x.a.volume = x.b.volume = x.vol * vol; }; if (d) { set(d, d.vol + 0.08); const a = d[d.cur], left = d.M.bucle - a.currentTime; if (a.paused && !document.hidden) { const p = a.play(); if (p) p.catch(() => {}); } if (left < 0.09 && !d.next) d.next = setTimeout(() => { d.next = 0; if (this.deck === d) this.start(d, d.cur === 'a' ? 'b' : 'a'); }, Math.max(0, left * 1000)); }
    this.old = this.old.filter(o => { set(o, o.vol - 0.06); if (o.vol > 0) return true; clearTimeout(o.next); o.a.pause(); o.b.pause(); return false; });
  },
};
document.addEventListener('visibilitychange', () => { if (!document.hidden || !Assets.deck) return; Assets.deck.a.pause(); Assets.deck.b.pause(); });
