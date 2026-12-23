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
  // Líneas y despachos: la vía es un compás que no para; la Dirección, un vals que nadie baila; la linde, por fin, en mayor
  linea: { bpm: [98, 138], bass: [36, 36, 34, 39], mel: [[60, 0, 63, 0, 0, 0, 67, 0, 0, 0, 65, 0, 63, 0, 0, 0], [60, 0, 63, 0, 0, 0, 58, 0, 0, 0, 0, 0, 0, 0, 0, 0], [58, 0, 62, 0, 0, 0, 65, 0, 0, 0, 67, 0, 65, 0, 0, 0], [63, 0, 0, 0, 62, 0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 0]], pad: 1, anvil: 1, arp: 0 },
  direccion: { bpm: [88, 130], bass: [41, 37, 39, 36], mel: [[65, 0, 0, 68, 0, 0, 72, 0, 0, 73, 0, 0, 72, 0, 0, 0], [68, 0, 0, 65, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0], [67, 0, 0, 70, 0, 0, 73, 0, 0, 75, 0, 0, 73, 0, 0, 0], [72, 0, 0, 67, 0, 0, 64, 0, 0, 0, 0, 0, 60, 0, 0, 0]], arp: 1, pad: 1 },
  linde: { bpm: [86, 134], bass: [43, 40, 36, 38], mel: [[67, 0, 0, 0, 71, 0, 74, 0, 0, 0, 0, 0, 76, 0, 74, 0], [71, 0, 0, 0, 67, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0], [72, 0, 0, 0, 76, 0, 79, 0, 0, 0, 76, 0, 74, 0, 72, 0], [74, 0, 0, 0, 0, 0, 69, 0, 66, 0, 0, 0, 0, 0, 0, 0]], whistle: 2, arp: 1 },
  desague: { bpm: [70, 128], bass: [31, 34, 30, 33], mel: [[55, 0, 0, 0, 0, 0, 62, 0, 0, 0, 0, 0, 61, 0, 0, 0], [58, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [54, 0, 0, 0, 0, 0, 61, 0, 0, 0, 0, 0, 60, 0, 0, 0], [57, 0, 0, 0, 0, 0, 0, 0, 0, 0, 54, 0, 0, 0, 0, 0]], pad: 2, anvil: 1 },
  jefe5: { bpm: [128, 156], bass: [43, 46, 41, 38], mel: [[67, 70, 0, 74, 0, 70, 67, 0, 79, 0, 77, 0, 74, 0, 0, 0], [70, 74, 0, 77, 0, 74, 70, 0, 82, 0, 79, 0, 77, 0, 0, 0], [65, 69, 0, 72, 0, 69, 65, 0, 77, 0, 74, 0, 72, 0, 0, 0], [66, 0, 69, 0, 74, 0, 78, 0, 74, 0, 69, 0, 66, 0, 62, 0]], arp: 1, gallop: 1 },
  jefe6: { bpm: [108, 146], bass: [41, 36, 37, 36], mel: [[68, 0, 0, 72, 0, 0, 77, 0, 75, 0, 72, 0, 68, 0, 65, 0], [67, 0, 0, 72, 0, 0, 76, 0, 75, 0, 72, 0, 67, 0, 64, 0], [68, 0, 0, 73, 0, 0, 77, 0, 80, 0, 77, 0, 73, 0, 68, 0], [72, 0, 71, 0, 72, 0, 67, 0, 64, 0, 0, 0, 60, 0, 0, 0]], pad: 2, arp: 2, gallop: 1, toll: 1 },
  jefe7: { bpm: [120, 152], bass: [40, 43, 36, 35], mel: [[71, 0, 0, 0, 76, 0, 78, 0, 79, 0, 0, 0, 78, 0, 76, 0], [74, 0, 0, 0, 71, 0, 67, 0, 71, 0, 0, 0, 0, 0, 0, 0], [72, 0, 0, 0, 76, 0, 79, 0, 81, 0, 0, 0, 79, 0, 76, 0], [78, 0, 0, 0, 75, 0, 71, 0, 66, 0, 0, 0, 63, 0, 0, 0]], whistle: 1, pad: 1, gallop: 1 },
  alba: { bpm: [72, 72], bass: [45, 41, 36, 43], mel: [[76, 0, 0, 0, 72, 0, 0, 0, 69, 0, 0, 0, 72, 0, 0, 0], [77, 0, 0, 0, 0, 0, 76, 0, 72, 0, 0, 0, 0, 0, 0, 0], [76, 0, 0, 0, 79, 0, 0, 0, 77, 0, 76, 0, 74, 0, 72, 0], [74, 0, 0, 0, 0, 0, 0, 0, 71, 0, 0, 0, 0, 0, 0, 0]], arp: 1, pad: 2, whistle: 2 },
};
// ARREGLOS: cada lugar toca la canción de su región a su manera. `de` es el tema del que sale; lo demás, lo que cambia.
// lead: quién canta. low: quién acompaña. soft: volumen en calma. sparse: bajo más vacío. echo, drip, tick, throb: el sitio que suena alrededor.
const ARREGLOS = {
  // Polvo de Sangre
  polvo_cueva: { de: 'polvo', slow: 0.74, lead: 'flauta', oct: -12, whistle: 0, pad: 1, sparse: 1, echo: 1, drip: 1, soft: 0.8 },
  polvo_ruina: { de: 'polvo', slow: 0.66, lead: 'piano', oct: 0, whistle: 0, pad: 2, sparse: 1, echo: 1, soft: 0.75 },
  cementerio:  { de: 'polvo', slow: 0.7, lead: 'violin', whistle: 0, pad: 2, toll: 1, sparse: 1, soft: 0.8 },
  ultima:      { de: 'pueblo', slow: 0.8, lead: 'armonica', arp: 2, pad: 0, soft: 0.72 },
  cantina:     { de: 'pueblo', slow: 1.22, lead: 'piano', oct: 0, low: 'piano', stride: 1, minor: 1, arp: 0, soft: 0.85 },
  armeria:     { de: 'pueblo', slow: 0.76, arp: 1, anvil: 1, sparse: 1, soft: 0.68 },
  // Las Entrañas
  candil:      { de: 'candil', slow: 0.86, lead: 'armonica', arp: 2, pad: 0, soft: 0.72 },
  economato:   { de: 'candil', slow: 0.98, lead: 'caja', low: 'piano', stride: 1, minor: 1, arp: 0, pad: 0, soft: 0.72 },
  villa:       { de: 'candil', slow: 0.7, lead: 'caja', arp: 2, arpBy: 'caja', pad: 2, sparse: 1, soft: 0.66 },
  fundicion:   { de: 'entranas', slow: 1.2, anvil: 2, throb: 1, pad: 1, tick: 1 },
  lab:         { de: 'entranas', slow: 1.05, lead: 'caja', oct: 12, anvil: 0, tick: 1, throb: 1, pad: 2 },
  agua:        { de: 'entranas', slow: 0.88, lead: 'flauta', oct: 12, anvil: 0, pad: 2, echo: 1, drip: 1, soft: 0.85 },
  boveda:      { de: 'entranas', slow: 1.1, lead: 'piano', oct: 12, low: 'piano', stride: 1, minor: 1, anvil: 0, pad: 0, tick: 1, soft: 0.8 },
  huertohondo: { de: 'candil', slow: 0.8, lead: 'flauta', arp: 2, pad: 3, echo: 1, soft: 0.75 },
  // Tierra Consagrada
  ermita:      { de: 'consagrada', slow: 0.96, lead: 'flauta', arp: 2, pad: 0, toll: 1, soft: 0.68 },
  lazareto:    { de: 'consagrada', slow: 0.86, lead: 'caja', arp: 1, pad: 2, toll: 0, sparse: 1, soft: 0.64 },
  catacumba:   { de: 'consagrada', slow: 0.84, lead: 'organo', oct: -12, pad: 2, echo: 1, drip: 1, sparse: 1 },
  huerto:      { de: 'consagrada', slow: 1.12, lead: 'violin', arp: 2, pad: 3, toll: 0, soft: 0.78 },
  reloj:       { de: 'consagrada', slow: 1.1, lead: 'caja', arp: 1, pad: 0, toll: 1, tick: 1, soft: 0.85 },
  // La Lealtad
  escondite:   { de: 'candil', slow: 0.9, lead: 'violin', arp: 2, arpBy: 'piano', pad: 1, soft: 0.8 },
  ruina:       { de: 'candil', slow: 0.6, lead: 'caja', arp: 0, pad: 2, sparse: 1, echo: 1, soft: 0.68 },
  polvorin:    { de: 'entranas', slow: 1.34, lead: 'armonica', oct: 0, anvil: 1, tick: 1, throb: 1, pad: 0, soft: 0.9 },
  tinta:       { de: 'direccion', slow: 0.92, lead: 'piano', oct: 0, arp: 0, pad: 0, tick: 1, sparse: 1, soft: 0.72 },
  cuevaroja:   { de: 'linde', slow: 0.7, lead: 'flauta', oct: -12, whistle: 0, arp: 2, pad: 2, echo: 1, drip: 1, soft: 0.8 },
  jefe_ruelas: { de: 'jefe5', lead: 'piano', oct: 0, tick: 1 },
  jefe_luna:   { de: 'jefe2', slow: 1.06, lead: 'armonica', oct: 12, anvil: 2 },
  jefe_prieto: { de: 'jefe6', slow: 1.08, lead: 'piano', oct: 0, toll: 0, tick: 1 },
  jefe_grillo: { de: 'jefe7', slow: 1.12, lead: 'flauta', oct: -12, whistle: 0, arp: 1 },
  jefe_rosaura: { de: 'jefe7', lead: 'violin' },
  jefe_tren:   { de: 'linea', slow: 1.36, lead: 'organo', oct: -12, anvil: 2, gallop: 1, throb: 1 },
  jefe_sujeto: { de: 'jefe3', slow: 0.98, lead: 'caja', oct: 12, throb: 1, toll: 0 },
  jefe_falsario: { de: 'jefe6', slow: 1.16, lead: 'organo', oct: 0, anvil: 1 },
  jefe_traidor: { de: 'jefe1', slow: 1.08, lead: 'violin', oct: 0, whistle: 0, toll: 1, pad: 2 },
  menu_noche:  { de: 'candil', slow: 0.8, lead: 'violin', arp: 2, pad: 2, sparse: 1, soft: 0.8 },
  menu_mina:   { de: 'entranas', slow: 1, lead: 'armonica', pad: 2, echo: 1, drip: 1, soft: 0.85 },
  menu_vela:   { de: 'consagrada', slow: 0.94, lead: 'organo', pad: 2, toll: 1, soft: 0.8 },
  menu_tinta:  { de: 'direccion', slow: 0.86, lead: 'caja', pad: 2, tick: 1, soft: 0.8 },
  menu_linde:  { de: 'linde', slow: 0.86, lead: 'armonica', pad: 1, soft: 0.85 },
  portada:     { de: 'polvo', slow: 0.72, lead: 'armonica', arp: 1, whistle: 2, pad: 2, sparse: 1, soft: 0.85 },
};
for (const [id, v] of Object.entries(ARREGLOS)) { const b = THEMES[v.de], { slow = 1, ...rest } = v; (THEMES.base ??= {})[v.de] ??= b; const src = THEMES.base[v.de]; THEMES[id] = { ...src, ...rest, bpm: [Math.round(src.bpm[0] * slow), src.bpm[1]] }; }
delete THEMES.base;
// Salas con arreglo propio; el resto usa el de su ambiente (biomas.js)
const ROOM_THEME = { ultima: 'ultima', cantina: 'cantina', armeria: 'armeria', casona: 'polvo_ruina', vagon: 'polvo_ruina', tren: 'polvo_ruina', celda: 'lazareto', cementerio: 'cementerio', patibulo: 'cementerio', candil: 'candil', economato: 'economato', villa: 'villa', ermita: 'ermita', lazareto: 'lazareto', capillaprivada: 'catacumba', camposanto: 'cementerio' };
Object.assign(Sfx, {
  menu: null, theme: null, ambKind: '',
  scene(r) { // sala, descripción {theme, amb} o null para la música original
    const B = !r ? null : r.raw ? r : BIOME[r.biome], th = !B ? r === null ? this.menu || null : null : r.raw ? B.theme : ROOM_THEME[r.id] || B.theme; if (this.theme !== th) { this.theme = th; this.step = 0; } this.ambience(B ? B.amb || '' : '');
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
  // Instrumentos de la banda. at: hora absoluta; off: la misma, contada desde ahora
  ins(kind, m, at, off, g, len = 0.5) {
    const f = 440 * Math.pow(2, (m - 69) / 12), B = this.music; switch (kind) {
      case 'piano': for (const [k, v, d] of [[1, 0.5, 1.1], [2.003, 0.2, 0.6], [3.01, 0.09, 0.35]]) this.tone(f * k, d, g * v, 'triangle', undefined, off, B); this.noise(0.02, 2400, g * 0.12, 'bandpass', 1, 2400, off, B); break;
      case 'caja': this.tone(f * 2, 1.5, g * 0.42, 'sine', undefined, off, B); this.tone(f * 8.1, 0.18, g * 0.1, 'sine', undefined, off, B); break;
      case 'armonica': for (const [k, v] of [[0, 0.13], [0.07, 0.1], [12, 0.05]]) this.swell(m + k, len * 1.9, g * v, 'square', off, 0.007); break;
      case 'violin': for (const [k, v] of [[0, 0.2], [0.09, 0.14]]) this.swell(m + k, len * 2.4, g * v, 'sawtooth', off, 0.009); break;
      case 'organo': for (const [k, v] of [[0, 0.34], [12, 0.2], [19, 0.1]]) this.swell(m + k, len * 2.6, g * v, 'sine', off, 0); break;
      case 'flauta': this.swell(m + 12, len * 2, g * 0.4, 'triangle', off, 0.01); this.noise(len, f * 2, g * 0.05, 'bandpass', 6, f * 2, off, B); break;
      default: this.pluck(m, at, g);
    }
  },
  // Una semicorchea del tema M. Sirve igual para tocar en vivo que para grabar los archivos de assets/musica
  beat(M, s, at, off, hot) {
    const q = s % 16, bar = (s >> 4) % 4, boss = !!M.gallop, war = hot || boss, root = M.bass[bar], long = 60 / M.bpm[+hot] * 4, note = 60 / M.bpm[+hot], m = M.mel[bar][q], turn = (s >> 6) % 3, vol = war ? 1 : M.soft || 1, low = M.low || 'cuerda';
    if (M.stride && !war) { if (q === 0 || q === 8) this.ins(low, root + (q ? 7 : 0), at, off, 0.4 * vol); if (q === 4 || q === 12) for (const k of [12, 16 - (M.minor ? 1 : 0), 19]) this.ins(low, root + k, at, off, 0.15 * vol); }
    else if (q === 0 || (q === 10 && !M.sparse) || (hot && [3, 6, 11, 14].includes(q)) || (boss && (q % 4 === 0 || q % 4 === 3))) this.ins(war ? 'cuerda' : low, root + (q === 6 || q === 14 ? 7 : 0), at, off, (war ? 0.55 : 0.42) * vol);
    if (M.arp && !hot && q % 4 === 2) this.ins(M.arpBy || 'cuerda', root + 12 + (M.arp === 2 ? [0, 7, 16, 19] : [0, 7, 12, 15])[q >> 2], at, off, 0.17 * vol);
    if (M.arp === 2 && !hot && q % 4 === 0 && q) this.ins(M.arpBy || 'cuerda', root + 12 + [0, 12, 7, 12][q >> 2], at, off, 0.12 * vol);
    if (m && (war || turn < 2 || M.lead)) {
      if (war || !M.lead) this.pluck(m, at, war ? 0.32 : 0.24 * vol); if (M.lead && (war || turn !== 2 || q < 8)) this.ins(M.lead, m + (M.oct || 0), at, off, (war ? 0.26 : 0.34) * vol, note);
      if (M.echo && !war) for (const [n, g] of [[3, 0.1], [6, 0.05]]) this.ins(M.lead || 'cuerda', m + (M.oct || 0), at + n * note / 4, off + n * note / 4, g, note);
      if (M.whistle && (boss || turn === 0)) this.swell(m + 12, 0.55, 0.045 * vol, 'sine', off, 0.008);
    }
    if (M.pad && q === 0) { const n = M.pad === 3 ? [12, 19, 24, 28] : M.pad === 2 ? [12, 19, 24, 27] : [12, 13]; for (const k of n) this.swell(root + k, long * 1.05, (M.pad >= 2 ? 0.05 : 0.06) * vol, M.pad >= 2 ? 'triangle' : 'sawtooth', off, 0.004); }
    if (M.toll && q === 0 && bar === 0 && !(M.soft && turn)) [1, 2.02, 2.74].forEach((k, i) => this.tone(98 * k * (M.soft ? 2 : 1), 3 / (i + 1), 0.16 / (i + 1) * vol, 'sine', undefined, off, this.music));
    if (M.anvil && (q === 4 || (M.anvil > 1 && q % 8 === 4)) && (hot || bar % 2 === 0)) { this.tone(1480, 0.35, 0.05 * vol, 'triangle', 1460, off, this.music); this.tone(2210, 0.2, 0.03 * vol, 'sine', undefined, off, this.music); }
    if (M.tick && q % 4 === 0) { this.noise(0.02, q % 8 ? 2600 : 3600, 0.14 * vol, 'bandpass', 8, 2600, off, this.music); this.tone(q % 8 ? 900 : 1250, 0.03, 0.03 * vol, 'triangle', undefined, off, this.music); }
    if (M.drip && !war && (s * 7919 + bar * 31) % 23 === 0) { this.tone(1100 + s % 5 * 160, 0.12, 0.09, 'sine', 1900 + s % 7 * 90, off, this.music); this.tone(1100 + s % 5 * 160, 0.1, 0.035, 'sine', 1900, off + 0.26, this.music); }
    if (M.throb && !war && q % 8 === 0) this.tone(58, 0.4, 0.3, 'sine', 36, off, this.music);
    if (war) { if (q % 4 === 0) this.tone(112, 0.14, 0.62, 'sine', 36, off, this.music); if (q % 8 === 4) this.noise(0.14, 1700, 0.32, 'bandpass', 0.8, 800, off, this.music); if (M.gallop ? q % 4 !== 1 : q % 2 === 0) this.noise(0.03, 6200, 0.09, 'highpass', 0.7, 6200, off, this.music); }
  },
  themed(M) {
    const c = this.ctx; if (this.next < c.currentTime - 0.3) this.next = c.currentTime + 0.05; const hot = this.heat > 0.5;
    while (this.next < c.currentTime + 0.12) { this.beat(M, this.step, this.next, this.next - c.currentTime, hot); this.step++; this.next += 60 / M.bpm[+hot] / 4; }
  },
});
{
  const init = Sfx.init, play = Sfx.play;
  Sfx.init = function () { const had = this.ctx; init.call(this); if (!had && this.ctx && this.ambWant) { const k = this.ambWant; this.ambWant = ''; this.ambience(k); } };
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
    silbato: (N, O) => { for (const o of [0, 0.16]) { O(2150, 0.13, 0.12, 'square', 2300, o); O(2210, 0.13, 0.08, 'sine', 2380, o); N(0.12, 3400, 0.16, 'bandpass', 3, 3400, o); } },
    galope: (N, O) => { for (let i = 0; i < 9; i++) { const o = Math.floor(i / 3) * 0.3 + i % 3 * 0.075; N(0.06, 240, 0.5, 'lowpass', 1, 90, o); O(88, 0.07, 0.3, 'sine', 45, o); } },
    fusible: (N, O) => { N(0.5, 3000, 0.2, 'bandpass', 1.2, 900); O(420, 0.3, 0.08, 'triangle', 900); }, blink: (N, O) => { N(0.22, 1800, 0.25, 'bandpass', 2, 300); O(620, 0.2, 0.08, 'triangle', 120); },
    moneda: (N, O) => { O(1700, 0.09, 0.09, 'triangle'); O(2270, 0.18, 0.09, 'triangle', undefined, 0.06); }, cofre: (N, O) => { N(0.12, 500, 0.5, 'bandpass', 2, 900); N(0.05, 1700, 0.4, 'bandpass', 5, 1700, 0.12); [0, 7, 12].forEach((n, i) => O(392 * Math.pow(2, n / 12), 0.3, 0.12, 'triangle', undefined, 0.14 + i * 0.08)); }, papel: N => { N(0.09, 4200, 0.18, 'highpass', 0.8, 6000); N(0.07, 3600, 0.14, 'highpass', 0.8, 5200, 0.08); },
    puerta: (N, O) => { O(190, 0.35, 0.1, 'sawtooth', 260); N(0.1, 420, 0.6, 'lowpass', 1, 120, 0.3); }, llave: (N, O) => { N(0.03, 2600, 0.5, 'bandpass', 6); N(0.04, 1500, 0.6, 'bandpass', 5, 1500, 0.12); O(520, 0.12, 0.14, 'triangle', undefined, 0.14); }, descanso: (N, O) => [0, 3, 7, 10, 12, 15].forEach((n, i) => O(220 * Math.pow(2, n / 12), 0.8, 0.1, 'triangle', undefined, i * 0.11)), tos: N => { N(0.08, 900, 0.4, 'bandpass', 2, 500); N(0.1, 800, 0.35, 'bandpass', 2, 400, 0.13); },
    mision: (N, O) => [0, 5, 9, 12].forEach((n, i) => O(294 * Math.pow(2, n / 12), 0.5, 0.13, 'triangle', undefined, i * 0.12)), giro: (N, O) => { for (let i = 0; i < 5; i++) { N(0.05, 1500 + i * 260, 0.2 - i * 0.02, 'bandpass', 2.5, 3200, i * 0.052 + i * i * 0.008); O(2100 + i * 90, 0.03, 0.05, 'triangle', undefined, i * 0.052 + i * i * 0.008); } N(0.03, 2600, 0.5, 'bandpass', 6, 2600, 0.42); O(1900, 0.2, 0.06, 'triangle', undefined, 0.42); },
    enfunda: N => { N(0.12, 900, 0.22, 'bandpass', 1.4, 400); N(0.03, 1500, 0.3, 'bandpass', 5, 1500, 0.1); }, martillo: (N, O) => { N(0.02, 3200, 0.55, 'bandpass', 7); N(0.045, 1700, 0.35, 'bandpass', 2, 3400, 0.025); O(980, 0.02, 0.09, 'square', undefined, 0.05); }, radial: (N, O) => { for (let i = 0; i < 4; i++) N(0.02, 2200 + i * 200, 0.3, 'bandpass', 7, 2200, i * 0.03); O(330, 0.2, 0.08, 'triangle', 247); },
    pluma: N => N(0.03, 3800, 0.05, 'bandpass', 3, 2600), pisada: (N, O) => { O(72, 0.16, 0.5, 'sine', 38); N(0.09, 380, 0.3, 'lowpass', 1, 120); }, clic: (N, O) => { N(0.02, 2400, 0.3, 'bandpass', 6); O(520, 0.05, 0.08, 'triangle', 420); }, pista: (N, O) => [0, 7, 14].forEach((n, i) => O(349 * Math.pow(2, n / 12), 0.6, 0.12, 'triangle', undefined, i * 0.14)),
    // Mañas (js/manas.js)
    coz: (N, O) => { O(150, 0.12, 0.7, 'triangle', 60); N(0.09, 1500, 0.55, 'bandpass', 1.2, 500); N(0.22, 700, 0.3, 'bandpass', 1.2, 2600, 0.03); }, derrape: N => { N(0.24, 1500, 0.34, 'bandpass', 1.4, 600); N(0.2, 420, 0.24, 'lowpass', 1, 160); },
    rasante: (N, O) => { N(0.28, 600, 0.5, 'bandpass', 1.1, 3600); O(190, 0.16, 0.2, 'triangle', 420); }, plomada: (N, O) => { O(980, 0.32, 0.16, 'sine', 180); N(0.3, 2600, 0.3, 'bandpass', 1.4, 500); },
    porrazo: (N, O) => { O(92, 0.34, 0.95, 'sine', 30); N(0.3, 1600, 0.7, 'lowpass', 0.7, 110); N(0.5, 420, 0.25, 'lowpass', 0.6, 80, 0.06); },
    // Más presencia para lo que hacen los enemigos
    eshot: (N, O) => { N(0.2, 2800, 0.62, 'lowpass', 1, 280); O(460, 0.17, 0.24, 'square', 105); N(0.4, 700, 0.12, 'lowpass', 0.6, 120, 0.04); }, warn: (N, O) => { O(740, 0.09, 0.15, 'square', 780); O(1110, 0.07, 0.06, 'triangle'); }, rise: (N, O) => { N(0.6, 190, 0.6, 'lowpass', 2, 700); O(52, 0.5, 0.35, 'triangle', 90); }, die: (N, O) => { N(0.3, 1100, 0.45, 'lowpass', 1, 90); O(170, 0.3, 0.2, 'sawtooth', 42); N(0.12, 300, 0.4, 'lowpass', 1, 90, 0.22); },
  };
  Sfx.names = Object.keys(FXS);
  Sfx.play = function (name, a = 0) { if (!this.ctx) return; if (this.from && name !== 'hurt') { const e = this.from; this.from = null; this.place(e.x, e.y, () => this.play(name, a)); this.from = e; return; } if (Assets.sound(name, a)) return; const f = FXS[name]; if (!f) return play.call(this, name, a); if (this.ctx) f(this.noise.bind(this), this.tone.bind(this), a); };
}
