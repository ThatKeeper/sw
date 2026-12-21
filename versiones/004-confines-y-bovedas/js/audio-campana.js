// SONIDO DE LA CAMPAÑA: temas por región y jefe, ambientes continuos y efectos nuevos. Todo sintetizado.
// Amplía Sfx sin tocar la música original, que sigue sonando en el modo Oleadas (theme = null).
// Un tema: tempo en calma y en combate, bajo por compás, melodía por compás (0 = silencio), voz de fondo y percusión.
const THEMES = {
  polvo: { bpm: [92, 132], bass: [40, 40, 43, 38], mel: [[64, 0, 0, 0, 67, 0, 65, 0, 64, 0, 0, 0, 0, 0, 59, 0], [60, 0, 0, 0, 0, 0, 59, 0, 57, 0, 0, 0, 0, 0, 0, 0], [67, 0, 0, 0, 71, 0, 69, 0, 67, 0, 0, 0, 65, 0, 64, 0], [62, 0, 0, 0, 0, 0, 65, 0, 64, 0, 0, 0, 0, 0, 0, 0]], whistle: 2, pad: 0 },
  pueblo: { bpm: [84, 128], bass: [45, 41, 43, 40], mel: [[69, 0, 0, 0, 72, 0, 0, 0, 71, 0, 69, 0, 0, 0, 0, 0], [65, 0, 0, 0, 69, 0, 0, 0, 67, 0, 65, 0, 0, 0, 0, 0], [67, 0, 0, 0, 71, 0, 0, 0, 74, 0, 72, 0, 71, 0, 0, 0], [68, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0]], arp: 1 },
  candil: { bpm: [76, 128], bass: [45, 45, 38, 40], mel: [[64, 0, 0, 0, 0, 0, 69, 0, 0, 0, 71, 0, 72, 0, 0, 0], [71, 0, 0, 0, 69, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0], [65, 0, 0, 0, 0, 0, 69, 0, 0, 0, 74, 0, 72, 0, 0, 0], [71, 0, 0, 0, 0, 0, 68, 0, 0, 0, 0, 0, 0, 0, 0, 0]], arp: 1, pad: 1 },
  entranas: { bpm: [66, 126], bass: [33, 33, 34, 31], mel: [[0, 0, 0, 0, 57, 0, 0, 0, 0, 0, 0, 0, 58, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 60, 0, 0, 0, 0, 0, 58, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 55, 0, 0, 0, 0, 0, 0, 0, 0, 0]], pad: 1, anvil: 1 },
  consagrada: { bpm: [60, 124], bass: [38, 34, 36, 33], mel: [[62, 0, 0, 0, 0, 0, 0, 0, 65, 0, 0, 0, 64, 0, 0, 0], [62, 0, 0, 0, 0, 0, 0, 0, 58, 0, 0, 0, 0, 0, 0, 0], [60, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 67, 0, 0, 0], [61, 0, 0, 0, 0, 0, 0, 0, 57, 0, 0, 0, 0, 0, 0, 0]], pad: 2, toll: 1 },
  jefe1: { bpm: [116, 148], bass: [40, 40, 41, 43], mel: [[76, 0, 0, 0, 0, 0, 79, 0, 77, 0, 76, 0, 0, 0, 71, 0], [72, 0, 0, 0, 0, 0, 0, 0, 71, 0, 0, 0, 69, 0, 68, 0], [77, 0, 0, 0, 0, 0, 81, 0, 79, 0, 77, 0, 0, 0, 72, 0], [74, 0, 0, 0, 76, 0, 0, 0, 71, 0, 0, 0, 0, 0, 0, 0]], whistle: 1, gallop: 1 },
  jefe2: { bpm: [104, 132], bass: [28, 28, 29, 27], mel: [[52, 0, 0, 53, 0, 0, 52, 0, 0, 0, 58, 0, 0, 0, 57, 0], [52, 0, 0, 53, 0, 0, 52, 0, 0, 0, 0, 0, 0, 0, 0, 0], [53, 0, 0, 54, 0, 0, 53, 0, 0, 0, 59, 0, 0, 0, 58, 0], [51, 0, 0, 0, 52, 0, 0, 0, 0, 0, 0, 0, 46, 0, 0, 0]], pad: 1, anvil: 2, gallop: 1 },
  jefe3: { bpm: [96, 136], bass: [38, 34, 31, 33], mel: [[62, 0, 65, 0, 69, 0, 74, 0, 73, 0, 69, 0, 65, 0, 64, 0], [58, 0, 62, 0, 65, 0, 70, 0, 69, 0, 65, 0, 62, 0, 58, 0], [55, 0, 58, 0, 62, 0, 67, 0, 65, 0, 62, 0, 58, 0, 55, 0], [57, 0, 61, 0, 64, 0, 69, 0, 67, 0, 64, 0, 61, 0, 57, 0]], pad: 2, toll: 1, gallop: 1 },
  jefe4: { bpm: [100, 144], bass: [36, 43, 41, 43], mel: [[60, 0, 0, 0, 67, 0, 67, 0, 64, 0, 0, 0, 67, 0, 66, 0], [65, 0, 0, 0, 62, 0, 62, 0, 59, 0, 0, 0, 55, 0, 0, 0], [60, 0, 63, 0, 67, 0, 72, 0, 71, 0, 0, 0, 68, 0, 0, 0], [67, 0, 0, 0, 65, 0, 62, 0, 59, 0, 0, 0, 0, 0, 0, 0]], arp: 1, anvil: 2, gallop: 1 },
  alba: { bpm: [72, 72], bass: [45, 41, 36, 43], mel: [[76, 0, 0, 0, 72, 0, 0, 0, 69, 0, 0, 0, 72, 0, 0, 0], [77, 0, 0, 0, 0, 0, 76, 0, 72, 0, 0, 0, 0, 0, 0, 0], [76, 0, 0, 0, 79, 0, 0, 0, 77, 0, 76, 0, 74, 0, 72, 0], [74, 0, 0, 0, 0, 0, 0, 0, 71, 0, 0, 0, 0, 0, 0, 0]], arp: 1, pad: 2, whistle: 2 },
};
Object.assign(Sfx, {
  theme: null, ambKind: '',
  scene(r) { // sala, descripción {theme, amb} o null para la música original
    const B = !r ? null : r.raw ? r : BIOME[r.biome], th = B ? B.theme : null; if (this.theme !== th) { this.theme = th; this.step = 0; } this.ambience(B ? B.amb || '' : '');
  },
  // Ambientes: ruido filtrado con un vaivén lento. Se cruzan al cambiar de sala.
  ambience(kind) {
    if (!this.ctx) { this.ambWant = kind; return; } if (kind === this.ambKind) return; this.ambKind = kind; const c = this.ctx, now = c.currentTime;
    if (this.amb) { const a = this.amb; a.g.gain.cancelScheduledValues(now); a.g.gain.setTargetAtTime(0, now, 0.4); a.all.forEach(n => n.stop(now + 2.5)); this.amb = null; } if (!kind) return;
    const K = { viento: [420, 0.11, 'bandpass', 0.09, 260], cueva: [150, 0.2, 'lowpass', 0.06, 50], horno: [260, 0.26, 'lowpass', 0.5, 90], maquina: [320, 0.12, 'bandpass', 1.7, 120] }[kind]; if (!K) return;
    const s = c.createBufferSource(), f = c.createBiquadFilter(), g = c.createGain(), l = c.createOscillator(), lg = c.createGain(), all = [s, l]; s.buffer = this.noiseBuf; s.loop = true; f.type = K[2]; f.frequency.value = K[0]; f.Q.value = 0.9; l.frequency.value = K[3]; lg.gain.value = K[4]; l.connect(lg).connect(f.frequency); g.gain.setValueAtTime(0, now); g.gain.setTargetAtTime(K[1], now, 0.8); s.connect(f).connect(g).connect(this.out);
    if (kind === 'maquina' || kind === 'horno') { const o = c.createOscillator(), og = c.createGain(); o.type = 'triangle'; o.frequency.value = kind === 'horno' ? 41 : 55; og.gain.value = 0.35; o.connect(og).connect(g); o.start(); all.push(o); } s.start(); l.start(); this.amb = { g, all };
  },
  // Nota sostenida con ataque suave: coros, silbidos
  swell(midi, dur, gain, type, off, vib = 0) {
    const c = this.ctx; if (!c) return; const t = c.currentTime + off, o = c.createOscillator(), g = c.createGain(), f = 440 * Math.pow(2, (midi - 69) / 12); o.type = type; o.frequency.value = f; g.gain.setValueAtTime(0.0001, t); g.gain.linearRampToValueAtTime(gain, t + dur * 0.3); g.gain.linearRampToValueAtTime(0.0001, t + dur);
    if (vib) { const v = c.createOscillator(), vg = c.createGain(); v.frequency.value = 5.4; vg.gain.value = f * vib; v.connect(vg).connect(o.frequency); v.start(t); v.stop(t + dur); } o.connect(g).connect(this.music); o.start(t); o.stop(t + dur + 0.05);
  },
  themed(M) {
    const c = this.ctx; if (this.next < c.currentTime - 0.3) this.next = c.currentTime + 0.05;
    while (this.next < c.currentTime + 0.12) {
      const s = this.step, q = s % 16, bar = (s >> 4) % 4, at = this.next, off = at - c.currentTime, hot = this.heat > 0.5, boss = !!M.gallop, root = M.bass[bar], long = 60 / M.bpm[+hot] * 4, m = M.mel[bar][q], turn = (s >> 6) % 3;
      if (q === 0 || q === 10 || (hot && [3, 6, 11, 14].includes(q)) || (boss && (q % 4 === 0 || q % 4 === 3))) this.pluck(root + (q === 6 || q === 14 ? 7 : 0), at, hot || boss ? 0.55 : 0.42);
      if (M.arp && !hot && q % 4 === 2) this.pluck(root + 12 + [0, 7, 12, 15][q >> 2], at, 0.16);
      if (m && (hot || boss || turn < 2)) { this.pluck(m, at, hot || boss ? 0.32 : 0.24); if (M.whistle && (boss || turn === 0)) this.swell(m + 12, 0.55, 0.045, 'sine', off, 0.008); }
      if (M.pad && q === 0) { const n = M.pad === 2 ? [12, 19, 24, 27] : [12, 13]; for (const k of n) this.swell(root + k, long * 1.05, M.pad === 2 ? 0.05 : 0.06, M.pad === 2 ? 'triangle' : 'sawtooth', off, 0.004); }
      if (M.toll && q === 0 && bar === 0) [1, 2.02, 2.74].forEach((k, i) => this.tone(98 * k, 3 / (i + 1), 0.16 / (i + 1), 'sine', undefined, off, this.music));
      if (M.anvil && (q === 4 || (M.anvil > 1 && q % 8 === 4)) && (hot || bar % 2 === 0)) { this.tone(1480, 0.35, 0.05, 'triangle', 1460, off, this.music); this.tone(2210, 0.2, 0.03, 'sine', undefined, off, this.music); }
      if (hot || boss) { if (q % 4 === 0) this.tone(112, 0.14, 0.62, 'sine', 36, off, this.music); if (q % 8 === 4) this.noise(0.14, 1700, 0.32, 'bandpass', 0.8, 800, off, this.music); if (M.gallop ? q % 4 !== 1 : q % 2 === 0) this.noise(0.03, 6200, 0.09, 'highpass', 0.7, 6200, off, this.music); }
      this.step++; this.next += 60 / M.bpm[+hot] / 4;
    }
  },
});
{
  const init = Sfx.init, seq = Sfx.sequence, play = Sfx.play;
  Sfx.init = function () { const had = this.ctx; init.call(this); if (!had && this.ctx && this.ambWant) { const k = this.ambWant; this.ambWant = ''; this.ambience(k); } };
  Sfx.sequence = function () { const M = this.theme && THEMES[this.theme]; if (!M) return seq.call(this); if (!this.ctx || this.ctx.state !== 'running' || !this.musicVol) { if (this.ctx) this.next = this.ctx.currentTime + 0.05; return; } this.themed(M); };
  // Efectos nuevos: cada uno es una función pequeña; el resto sigue en audio.js
  const FXS = {
    carabina: (N, O) => { N(0.22, 6200, 0.65, 'lowpass', 0.6, 420); O(240, 0.1, 0.55, 'triangle', 70); N(0.35, 1500, 0.1, 'lowpass', 0.5, 200, 0.04); },
    escopeta: (N, O) => { N(0.42, 3600, 1, 'lowpass', 0.6, 130); O(120, 0.24, 0.95, 'triangle', 30); N(0.7, 600, 0.24, 'lowpass', 0.5, 80, 0.05); },
    fusil: (N, O) => { N(0.16, 9000, 0.9, 'lowpass', 0.6, 700); O(150, 0.3, 0.9, 'triangle', 32); N(1.1, 1300, 0.2, 'lowpass', 0.5, 90, 0.08); },
    palanca: (N, O) => { N(0.03, 1900, 0.45, 'bandpass', 5); N(0.03, 2500, 0.5, 'bandpass', 5, 2500, 0.07); }, palancaBien: (N, O) => { N(0.03, 2300, 0.55, 'bandpass', 5); N(0.03, 3100, 0.6, 'bandpass', 5, 3100, 0.05); O(880, 0.16, 0.13, 'triangle', undefined, 0.05); },
    cerrojo: N => { N(0.04, 1500, 0.55, 'bandpass', 5); N(0.09, 2100, 0.35, 'bandpass', 3, 1200, 0.04); }, peine: N => { for (let i = 0; i < 5; i++) N(0.025, 1900 + i * 180, 0.4, 'bandpass', 6, 1900, i * 0.028); N(0.04, 1200, 0.6, 'bandpass', 4, 1200, 0.16); },
    desenfunda: N => { N(0.07, 1100, 0.22, 'bandpass', 1.5, 2400); N(0.025, 2300, 0.3, 'bandpass', 5, 2300, 0.06); },
    paso: (N, O, a) => [() => N(0.05, 480, 0.09, 'lowpass', 0.8, 200), () => { N(0.035, 760, 0.12, 'bandpass', 2, 500); O(130, 0.04, 0.05, 'triangle', 80); }, () => N(0.03, 1700, 0.08, 'bandpass', 2, 1100), () => { N(0.03, 2200, 0.08, 'bandpass', 4, 1800); O(620, 0.05, 0.02, 'triangle'); }][a | 0](),
    ojo: (N, O) => { O(520, 0.6, 0.3, 'sine', 60); N(0.6, 2600, 0.24, 'bandpass', 1, 120); O(58, 0.2, 0.7, 'sine', 40, 0.18); O(58, 0.2, 0.55, 'sine', 40, 0.42); }, ojofin: (N, O) => { O(70, 0.3, 0.2, 'sine', 480); N(0.25, 300, 0.2, 'bandpass', 1, 2600); },
    marca: (N, O, a) => { O(480 * Math.pow(1.122, a), 0.1, 0.16, 'triangle'); N(0.02, 3000, 0.3, 'bandpass', 5); }, broken: (N, O) => { O(330, 0.28, 0.2, 'triangle', 165); N(0.14, 900, 0.4, 'bandpass', 2, 300); }, ejecuta: (N, O) => { N(0.4, 5200, 1, 'lowpass', 0.6, 160); O(130, 0.35, 0.9, 'triangle', 28); O(990, 0.5, 0.1, 'sine', 980); },
    petaca: (N, O) => { for (let i = 0; i < 3; i++) O(260 + i * 50, 0.08, 0.2, 'sine', 150, i * 0.1); }, lazo: N => N(0.24, 700, 0.35, 'bandpass', 1.6, 2600), mecha: N => N(0.7, 5200, 0.16, 'highpass', 0.8, 6800), cava: N => { for (let i = 0; i < 4; i++) N(0.12, 380, 0.45, 'lowpass', 1, 140, i * 0.07); },
    parpadeo: (N, O) => { O(900, 0.14, 0.16, 'square', 110); O(110, 0.14, 0.14, 'square', 1100, 0.1); }, grito: (N, O) => { O(340, 0.5, 0.2, 'sawtooth', 110); O(357, 0.5, 0.2, 'sawtooth', 96); N(0.5, 1500, 0.4, 'bandpass', 1.4, 500); }, cadena: (N, O) => { for (let i = 0; i < 6; i++) O(1500 + (i * 677) % 900, 0.06, 0.07, 'square', 1200, i * 0.045); N(0.3, 900, 0.25, 'bandpass', 1.4, 2000); },
    coro: (N, O) => { for (const k of [1, 1.19, 1.5, 2]) O(147 * k, 0.9, 0.08, 'triangle', 147 * k * 1.01); }, escupe: (N, O) => { N(0.2, 1100, 0.45, 'bandpass', 1.8, 280); O(180, 0.18, 0.15, 'sawtooth', 70); }, viento: N => N(1.4, 500, 0.45, 'bandpass', 1.5, 260), rayo: (N, O) => { N(0.35, 3800, 0.4, 'highpass', 0.8, 1400); O(660, 0.4, 0.2, 'triangle', 640); O(990, 0.4, 0.12, 'sine', 980); }, pua: (N, O) => { N(0.08, 1600, 0.5, 'bandpass', 2, 500); O(150, 0.08, 0.35, 'square', 60); },
    moneda: (N, O) => { O(1700, 0.09, 0.09, 'triangle'); O(2270, 0.18, 0.09, 'triangle', undefined, 0.06); }, cofre: (N, O) => { N(0.12, 500, 0.5, 'bandpass', 2, 900); N(0.05, 1700, 0.4, 'bandpass', 5, 1700, 0.12); [0, 7, 12].forEach((n, i) => O(392 * Math.pow(2, n / 12), 0.3, 0.12, 'triangle', undefined, 0.14 + i * 0.08)); }, papel: N => { N(0.09, 4200, 0.18, 'highpass', 0.8, 6000); N(0.07, 3600, 0.14, 'highpass', 0.8, 5200, 0.08); },
    puerta: (N, O) => { O(190, 0.35, 0.1, 'sawtooth', 260); N(0.1, 420, 0.6, 'lowpass', 1, 120, 0.3); }, llave: (N, O) => { N(0.03, 2600, 0.5, 'bandpass', 6); N(0.04, 1500, 0.6, 'bandpass', 5, 1500, 0.12); O(520, 0.12, 0.14, 'triangle', undefined, 0.14); }, descanso: (N, O) => [0, 3, 7, 10, 12, 15].forEach((n, i) => O(220 * Math.pow(2, n / 12), 0.8, 0.1, 'triangle', undefined, i * 0.11)), tos: N => { N(0.08, 900, 0.4, 'bandpass', 2, 500); N(0.1, 800, 0.35, 'bandpass', 2, 400, 0.13); },
    mision: (N, O) => [0, 5, 9, 12].forEach((n, i) => O(294 * Math.pow(2, n / 12), 0.5, 0.13, 'triangle', undefined, i * 0.12)), voz: (N, O, a) => { const k = a * (0.92 + Math.random() * 0.2); O(k, 0.05, 0.09, 'sawtooth', k * 0.9); N(0.02, 1100, 0.04, 'bandpass', 3); },
  };
  Sfx.play = function (name, a = 0) { const f = FXS[name]; if (!f) return play.call(this, name, a); if (this.ctx) f(this.noise.bind(this), this.tone.bind(this), a); };
}
