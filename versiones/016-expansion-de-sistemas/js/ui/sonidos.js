// SONIDO DE LA INTERFAZ. Papel, cuero, latón y madera: nada electrónico. Suena por su propio volumen, igual que el ambiente.
// Aquí viven también las alternativas visuales a lo que se oye: rótulos de sonido y avisos de dirección.
{
  const UIS = {
    uiMueve: N => { N(0.018, 1500, 0.16, 'bandpass', 3, 1100); }, // la uña en la madera
    uiOk: (N, O) => { N(0.03, 900, 0.4, 'bandpass', 3, 500); O(150, 0.06, 0.18, 'triangle', 90); N(0.02, 2600, 0.14, 'bandpass', 6, 2600, 0.03); },
    uiAtras: N => { N(0.05, 700, 0.3, 'bandpass', 2, 380); N(0.06, 2600, 0.1, 'highpass', 0.8, 1800, 0.02); },
    uiNo: (N, O) => { O(120, 0.07, 0.2, 'triangle', 84); N(0.03, 480, 0.3, 'lowpass', 1, 240); O(110, 0.07, 0.16, 'triangle', 78, 0.1); },
    uiHoja: N => { N(0.13, 3400, 0.16, 'bandpass', 0.8, 6200); N(0.05, 5200, 0.08, 'highpass', 0.8, 4200, 0.09); },
    uiCuaderno: (N, O) => { N(0.12, 420, 0.3, 'bandpass', 1.4, 260); O(92, 0.08, 0.2, 'triangle', 60, 0.03); N(0.14, 3000, 0.14, 'bandpass', 0.8, 5800, 0.09); },
    uiCarpeta: (N, O) => { N(0.1, 900, 0.28, 'bandpass', 1.2, 1900); N(0.07, 2400, 0.14, 'highpass', 0.8, 3600, 0.08); O(260, 0.03, 0.1, 'triangle', 200, 0.13); },
    uiMapa: N => { for (let i = 0; i < 3; i++) N(0.1, 1800 + i * 900, 0.15, 'bandpass', 0.9, 4200, i * 0.075); },
    uiHebilla: (N, O) => { N(0.03, 2100, 0.32, 'bandpass', 6); O(1180, 0.07, 0.05, 'triangle', 1120, 0.01); N(0.1, 420, 0.26, 'bandpass', 1.6, 220, 0.06); },
    uiSello: (N, O) => { O(95, 0.12, 0.5, 'triangle', 44); N(0.05, 700, 0.5, 'lowpass', 1, 200); N(0.06, 2800, 0.1, 'bandpass', 1, 2000, 0.09); },
    uiPluma: N => { for (let i = 0; i < 5; i++) N(0.045, 3200 + (i % 2) * 900, 0.09, 'bandpass', 2.4, 2500, i * 0.06); },
    uiFuego: N => { N(0.5, 500, 0.24, 'lowpass', 0.7, 1300); for (let i = 0; i < 4; i++) N(0.02, 2400, 0.22, 'bandpass', 4, 1500, 0.1 + i * 0.11); },
    uiEngrane: (N, O) => { for (let i = 0; i < 3; i++) N(0.015, 2500 - i * 300, 0.22, 'bandpass', 8, 2500, i * 0.035); O(420, 0.05, 0.05, 'triangle', 380, 0.08); },
    uiReloj: (N, O) => { N(0.02, 3300, 0.3, 'bandpass', 9); O(1500, 0.25, 0.05, 'sine', 1490, 0.02); },
    crepita: N => { N(0.012 + Math.random() * 0.02, 1500 + Math.random() * 2600, 0.1 + Math.random() * 0.14, 'bandpass', 4); },
  };
  Sfx.names.push(...Object.keys(UIS)); Sfx.uiNames = new Set(Object.keys(UIS));
  const init = Sfx.init, play = Sfx.play, amb = Sfx.ambience, place = Sfx.place, talk = Sfx.talk, on = (bus, fn) => { const o = Sfx.out; Sfx.out = bus || o; try { return fn(); } finally { Sfx.out = o; } };
  Object.assign(Sfx, {
    uiVol: 0.8, ambVol: 0.8, talkVol: 0.7,
    init() { const had = this.ctx; if (!had) { const want = this.ambWant; this.ambWant = ''; init.call(this); if (this.ctx) { this.uiBus = this.ctx.createGain(); this.uiBus.connect(this.master); this.ambBus = this.ctx.createGain(); this.ambBus.connect(this.master); this.talkBus = this.ctx.createGain(); this.talkBus.connect(this.master); this.buses(); if (want) this.ambience(want); } } else init.call(this); },
    buses(u = this.uiVol, a = this.ambVol, v = this.talkVol) { this.uiVol = u; this.ambVol = a; this.talkVol = v; if (this.uiBus) { this.uiBus.gain.value = u; this.ambBus.gain.value = a; this.talkBus.gain.value = v; } },
    talk(...q) { return on(this.talkBus, () => talk.apply(this, q)); },
    ambience(k) { on(this.ambBus, () => amb.call(this, k)); },
    play(name, a = 0) {
      if (Cues.on[name] && Cues.captions) Cues.caption(Cues.on[name]); if (!this.ctx) return;
      if (UIS[name]) return on(name === 'crepita' ? this.ambBus : this.uiBus, () => { if (!Assets.sound(name, a)) UIS[name](this.noise.bind(this), this.tone.bind(this), a); });
      return play.call(this, name, a);
    },
    place(x, y, fn, k) { if (Cues.arrows) Cues.ping(x, y); return place.call(this, x, y, fn, k); },
  });
}
const Cues = { // lo que se oye, también a la vista
  captions: false, arrows: false, pings: [],
  on: { bell: 'Suena una campana', gate: 'Una reja se mueve', crack: 'La roca se parte', warn: 'Alguien prepara un ataque', boom: 'Explosión', slam: 'Golpe pesado', rise: 'Algo sale de la tierra', grito: 'Un grito', parry: 'Bala devuelta', ojo: 'El mundo se frena', ojofin: 'El mundo vuelve a su paso', tos: 'Toses: hay gas', cadena: 'Cadenas', cava: 'Algo cava', coro: 'Voces cantando', palanca: 'Un mecanismo', puerta: 'Una puerta', cofre: 'Un cofre se abre' },
  caption(t) { const now = performance.now(); if (t === this.last && now - this.at < 1800) return; this.last = t; this.at = now; const b = $('caption'); b.textContent = '[' + t + ']'; b.classList.remove('on'); void b.offsetWidth; b.classList.add('on'); },
  ping(x, y) { const k = View.s && Game.cam; if (!k || Game.mode !== 'play') return; const sx = x - Game.cam.x, sy = y - Game.cam.y; if (sx > 0 && sx < View.w && sy > 0 && sy < View.h) return; const p = this.pings.find(q => Math.hypot(q.x - x, q.y - y) < 70); if (p) { p.x = x; p.y = y; p.t = 0.9; } else if (this.pings.length < 6) this.pings.push({ x, y, t: 0.9 }); },
  draw(g, cam, w, h, dt) { this.pings = this.pings.filter(p => (p.t -= dt) > 0); for (const p of this.pings) { const x = p.x * A - cam.x, y = p.y * A - cam.y, px = clamp(x, 30, w - 30), py = clamp(y, 50, h - 50), a = Math.atan2(y - py, x - px); g.globalAlpha = Math.min(1, p.t * 2); for (let i = 0; i < 3; i++) { O(g, px, py, 7 + i * 6, PAL.ink, a - 0.6, a + 0.6, 4); O(g, px, py, 7 + i * 6, i ? PAL.ember[2] : PAL.ember[4], a - 0.55, a + 0.55, 2); } g.globalAlpha = 1; } },
};
