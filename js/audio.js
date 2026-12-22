// SONIDO. Aquí se sintetiza todo: es el taller del que salen los archivos de assets/ y la reserva si falta alguno.
const Sfx = {
  ctx: null, vol: 0.7, musicVol: 0.5, heat: 0, from: null, quiet: false, // from: enemigo que está actuando, para colocar sus ruidos
  init() {
    if (this.ctx) { this.ctx.resume(); return; }
    const AC = window.AudioContext || window.webkitAudioContext; if (!AC) return;
    try { this.ctx = new AC(); } catch { return; }
    const c = this.ctx;
    this.master = c.createDynamicsCompressor(); this.master.connect(c.destination);
    this.out = c.createGain(); this.out.connect(this.master);
    this.music = c.createGain(); this.music.connect(this.master);
    this.setVol(this.vol, this.musicVol);
    this.noiseBuf = c.createBuffer(1, c.sampleRate, c.sampleRate);
    const d = this.noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    this.plucks = {}; this.step = 0; this.next = c.currentTime + 0.1;
    setInterval(() => this.sequence(), 40); Assets.decode();
  },
  setVol(v, m) { this.vol = v; this.musicVol = m; if (this.ctx) { this.out.gain.value = v; this.music.gain.value = m * 0.55; } },
  noise(dur, freq, gain, type = 'lowpass', q = 0.7, to = freq, at = 0, bus = this.out) {
    const c = this.ctx; if (!c) return; const t = c.currentTime + at;
    const s = c.createBufferSource(); s.buffer = this.noiseBuf; s.loop = true;
    const f = c.createBiquadFilter(); f.type = type; f.Q.value = q; f.frequency.setValueAtTime(freq, t); f.frequency.exponentialRampToValueAtTime(Math.max(30, to), t + dur);
    const g = c.createGain(); g.gain.setValueAtTime(gain, t); g.gain.exponentialRampToValueAtTime(0.001, t + dur);
    s.connect(f).connect(g).connect(bus); s.start(t, Math.random() * 0.5); s.stop(t + dur);
  },
  tone(freq, dur, gain, type = 'square', to = freq, at = 0, bus = this.out) {
    const c = this.ctx; if (!c) return; const t = c.currentTime + at;
    const o = c.createOscillator(); o.type = type; o.frequency.setValueAtTime(freq, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, to), t + dur);
    const g = c.createGain(); g.gain.setValueAtTime(gain, t); g.gain.exponentialRampToValueAtTime(0.001, t + dur);
    o.connect(g).connect(bus); o.start(t); o.stop(t + dur);
  },
  play(name, a = 0) {
    if (!this.ctx) return;
    const N = this.noise.bind(this), O = this.tone.bind(this);
    switch (name) {
      case 'shot': N(0.28, 5200, 0.75, 'lowpass', 0.6, 240); O(170, 0.16, 0.7, 'triangle', 42); N(0.5, 900, 0.14, 'lowpass', 0.5, 120, 0.05); break;
      case 'fine': N(0.3, 6500, 0.7, 'lowpass', 0.6, 240); O(220, 0.2, 0.75, 'triangle', 40); O(1320, 0.3, 0.1, 'sine', 1300); break;
      case 'dry': N(0.03, 3200, 0.4, 'bandpass', 5); O(900, 0.03, 0.08); break;
      case 'latch': N(0.025, 2600, 0.45, 'bandpass', 6); O(520, 0.03, 0.08); break;
      case 'swing': N(0.09, 1400, 0.25, 'bandpass', 2, 3000); break;
      case 'open': N(0.04, 1700, 0.6, 'bandpass', 5); O(300, 0.05, 0.12, 'square', 210); break;
      case 'eject': N(0.07, 2200, 0.45, 'bandpass', 3, 900); break;
      case 'casing': O(2600 + Math.random() * 1500, 0.07, 0.045, 'triangle'); break;
      case 'insert': N(0.04, 1500 + a * 250, 0.5, 'bandpass', 5); O(330 * Math.pow(1.122, a * 2), 0.07, 0.13, 'triangle'); break;
      case 'insertFine': N(0.04, 2100, 0.5, 'bandpass', 5); O(440 * Math.pow(1.122, a * 2), 0.14, 0.2, 'triangle'); break;
      case 'fumble': O(240, 0.1, 0.16, 'square', 130); O(2100, 0.06, 0.06, 'triangle', 1500, 0.08); break;
      case 'nope': O(170, 0.06, 0.12, 'square', 140); break;
      case 'closed': N(0.05, 2400, 0.8, 'bandpass', 4); O(420, 0.05, 0.2, 'square', 160); break;
      case 'jump': N(0.09, 500, 0.2, 'bandpass', 1, 1100); break;
      case 'jump2': N(0.14, 700, 0.28, 'bandpass', 1, 2000); break;
      case 'land': N(0.07, 420, 0.28); break;
      case 'dash': N(0.2, 700, 0.42, 'bandpass', 1.2, 2800); break;
      case 'whip': N(0.12, 900, 0.35, 'bandpass', 1.4, 2600); break;
      case 'thud': N(0.1, 700, 0.6); O(130, 0.12, 0.5, 'triangle', 50); break;
      case 'hit': N(0.06, 1800, 0.35); O(210, 0.06, 0.2, 'square', 90); break;
      case 'head': N(0.08, 2600, 0.45); O(880, 0.12, 0.14, 'triangle', 660); break;
      case 'clang': O(1240, 0.13, 0.13, 'square', 1180); O(1870, 0.1, 0.08, 'triangle'); N(0.03, 4000, 0.3, 'highpass'); break;
      case 'parry': O(1560, 0.3, 0.2, 'triangle'); O(2340, 0.35, 0.12, 'triangle'); N(0.08, 4000, 0.4, 'highpass'); break;
      case 'die': N(0.3, 1100, 0.4, 'lowpass', 1, 90); O(200, 0.32, 0.18, 'sawtooth', 45); break;
      case 'eshot': N(0.16, 2400, 0.35, 'lowpass', 1, 300); O(420, 0.16, 0.12, 'square', 110); break;
      case 'warn': O(660, 0.07, 0.07, 'square'); break;
      case 'rise': N(0.5, 180, 0.3, 'lowpass', 2, 600); break;
      case 'slam': N(0.45, 500, 0.95, 'lowpass', 0.8, 50); O(85, 0.35, 0.8, 'triangle', 28); break;
      case 'boom': N(0.8, 1700, 1, 'lowpass', 0.6, 50); O(100, 0.5, 0.9, 'triangle', 24); break;
      case 'hurt': O(150, 0.18, 0.4, 'sawtooth', 60); N(0.14, 900, 0.5); break;
      case 'soul': O(700 + a * 90, 0.12, 0.07, 'sine', 1050 + a * 90); break;
      case 'bell': [1, 2.02, 2.74, 4.1].forEach((m, i) => O(196 * m, 2.6 / (i + 1), 0.32 / (i + 1), 'sine')); N(0.03, 3000, 0.3, 'bandpass', 3); break;
      case 'gate': for (let i = 0; i < 6; i++) N(0.06, 600, 0.4, 'bandpass', 3, 600, i * 0.09); break;
      case 'crack': N(0.2, 1200, 0.7, 'bandpass', 1, 300); break;
      case 'learn': [0, 3, 7, 12].forEach((n, i) => O(330 * Math.pow(2, n / 12), 0.35, 0.14, 'triangle', undefined, i * 0.09)); break;
    }
  },
  pluck(midi, at, gain) { // cuerda Karplus-Strong precalculada
    const c = this.ctx;
    if (!this.plucks[midi]) {
      const f = 440 * Math.pow(2, (midi - 69) / 12), n = Math.round(c.sampleRate / f), len = c.sampleRate * 1.1 | 0;
      const b = c.createBuffer(1, len, c.sampleRate), d = b.getChannelData(0);
      for (let i = 0; i < len; i++) d[i] = i < n ? Math.random() * 2 - 1 : (d[i - n] + d[i - n + (i > n ? -1 : 0)]) * 0.4975;
      this.plucks[midi] = b;
    }
    const s = c.createBufferSource(), g = c.createGain(); s.buffer = this.plucks[midi]; g.gain.value = gain;
    s.connect(g).connect(this.music); s.start(at);
  },
  // Tema del modo Oleadas, semicorchea a semicorchea. Se densifica con el combate
  beat0(step, at, off, hot) {
    const s = step % 64, q = s % 16, bar = s >> 4, root = [40, 40, 41, 38][bar];
    const mel = [[64, 0, 0, 65, 0, 0, 64, 0, 62, 0, 0, 60, 0, 0, 59, 0], [59, 0, 0, 60, 0, 0, 59, 0, 0, 0, 56, 0, 59, 0, 0, 0],
      [65, 0, 0, 67, 0, 0, 65, 0, 64, 0, 0, 65, 0, 0, 60, 0], [62, 0, 0, 60, 0, 0, 59, 0, 0, 0, 57, 0, 56, 0, 0, 0]][bar][q];
    if (q % 8 === 0 || (hot && [3, 6, 11, 14].includes(q))) this.pluck(root + (q === 6 || q === 14 ? 7 : 0), at, 0.55);
    if (mel && (hot || (step >> 6) % 2 === 0)) this.pluck(mel, at, hot ? 0.34 : 0.22);
    if (hot) {
      if (q % 4 === 0) this.tone(110, 0.13, 0.6, 'sine', 38, off, this.music);
      if (q % 8 === 4) this.noise(0.13, 1900, 0.3, 'bandpass', 0.8, 900, off, this.music);
      if (q % 2 === 0 || q % 4 === 3) this.noise(0.03, 6500, 0.1, 'highpass', 0.7, 6500, off, this.music);
    }
  },
  // Reloj de la música: primero el archivo de assets/musica; si no lo hay, el sintetizador (heat: 0 calma, 1 combate)
  sequence() {
    const c = this.ctx; if (!c) return; const hot = this.heat > 0.5, M = this.theme ? THEMES[this.theme] : null, key = this.quiet ? null : (this.theme || 'oleadas') + (hot || (M && M.gallop) ? '-combate' : '-calma'); Assets.tick();
    if (c.state !== 'running' || !this.musicVol || !key || Assets.tune(key)) { this.next = c.currentTime + 0.05; if (!key) Assets.hush(); return; }
    if (M) return this.themed(M); if (this.next < c.currentTime - 0.3) this.next = c.currentTime + 0.05;
    while (this.next < c.currentTime + 0.12) { this.beat0(this.step, this.next, this.next - c.currentTime, hot); this.step++; this.next += 60 / (hot ? 138 : 104) / 4; }
  },
};
