// VOCES. Un sintetizador de gargantas: una onda, tres formantes por vocal, aspereza y aire. De aquí salen
// los gruñidos de los enemigos (con posición: se oye de qué lado vienen) y el habla de cada personaje.
const VOCAL = { a: [760, 1180, 2500], e: [520, 1780, 2500], i: [300, 2250, 3000], o: [540, 880, 2450], u: [320, 780, 2300], m: [240, 1000, 2100] };
Object.assign(Sfx, {
  // p: { f, to, d, g, v, v2, size, rough, rr, breath, vib, wave, at, double }
  vox(p, bus = this.out) {
    const c = this.ctx; if (!c) return; const { f, to = f, d = 0.3, g = 1, v = 'a', v2 = v, size = 1, rough = 0, rr = 34, breath = 0.1, vib = 0, wave = 'sawtooth', at = 0, atk = 0.02 } = p, t = c.currentTime + at, env = c.createGain(), pre = c.createGain(), end = t + d;
    env.gain.setValueAtTime(0.0001, t); env.gain.exponentialRampToValueAtTime(g, t + Math.min(atk, d * 0.4)); env.gain.setValueAtTime(g, t + d * 0.45); env.gain.exponentialRampToValueAtTime(0.001, end); env.connect(bus);
    const nodes = []; for (const k of p.double ? [1, p.double] : [1]) { const o = c.createOscillator(), og = c.createGain(); o.type = wave; o.frequency.setValueAtTime(f * k, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, to * k), end); og.gain.value = (wave === 'triangle' ? 1.5 : 0.8) / (k === 1 ? 1 : 1.5); o.connect(og).connect(pre); if (vib) { const l = c.createOscillator(), lg = c.createGain(); l.frequency.value = 5.6; lg.gain.value = f * vib; l.connect(lg).connect(o.frequency); nodes.push(l); } nodes.push(o); }
    if (breath) { const n = c.createBufferSource(), ng = c.createGain(); n.buffer = this.noiseBuf; n.loop = true; ng.gain.value = breath; n.connect(ng).connect(pre); nodes.push(n); }
    let src = pre; if (rough) { const am = c.createGain(), l = c.createOscillator(), lg = c.createGain(); am.gain.value = 1 - rough * 0.45; l.type = 'square'; l.frequency.setValueAtTime(rr, t); l.frequency.linearRampToValueAtTime(rr * 0.7, end); lg.gain.value = rough * 0.45; l.connect(lg).connect(am.gain); pre.connect(am); src = am; nodes.push(l); }
    VOCAL[v].forEach((h, i) => { const b = c.createBiquadFilter(), bg = c.createGain(); b.type = 'bandpass'; b.Q.value = [5, 8, 9][i]; b.frequency.setValueAtTime(h * size, t); b.frequency.linearRampToValueAtTime(VOCAL[v2][i] * size, end); bg.gain.value = [2.6, 1.7, 0.8][i]; src.connect(b).connect(bg).connect(env); });
    const lp = c.createBiquadFilter(), lg = c.createGain(); lp.type = 'lowpass'; lp.frequency.value = 420 * size; lg.gain.value = 0.35; src.connect(lp).connect(lg).connect(env);
    for (const n of nodes) { n.start(t); n.stop(end + 0.02); }
  },
  // Coloca lo que suene dentro de fn en el sitio x, y del mundo: volumen según distancia y reparto izquierda/derecha
  place(x, y, fn, k = 1) {
    if (!this.ctx) return; const p = Game.player, d = p ? Math.hypot(x - p.x, y - p.y) : 0; if (d > 460) return; const c = this.ctx, old = this.out, g = c.createGain(); g.gain.value = k * clamp(1.12 - d / 460, 0.12, 1);
    if (c.createStereoPanner && p) { const s = c.createStereoPanner(); s.pan.value = clamp((x - p.x) / 260, -0.8, 0.8); g.connect(s).connect(old); } else g.connect(old); this.out = g; try { fn(); } finally { this.out = old; }
  },
});
// Cada enemigo: su garganta y sus manías. `extra` añade lo que no sale de la garganta (hierro, cuerda, monedas).
const FOE_VOX = {
  raider:    { f: 105, size: 0.94, rough: 0.75, breath: 0.4, v: 'o', type: 'muerto' },
  gunner:    { f: 150, size: 1.06, rough: 0.5, breath: 0.7, v: 'u', type: 'muerto', extra: { calma: (N, O) => { O(310, 0.35, 0.07, 'sawtooth', 240); O(262, 0.3, 0.06, 'sawtooth', 330, 0.4); } } }, // la soga cruje
  brute:     { f: 52, size: 0.66, rough: 0.9, breath: 0.35, v: 'o', type: 'bestia', loud: 1.25, extra: { calma: N => { for (let i = 0; i < 3; i++) N(0.2, 260, 0.5, 'lowpass', 1, 90, i * 0.28); }, ataque: N => N(0.5, 900, 0.5, 'bandpass', 1.2, 2600) } }, // caldera
  bandit:    { f: 128, size: 0.98, rough: 0.25, v: 'e', type: 'humano' },
  pistolero: { f: 116, size: 0.95, rough: 0.15, v: 'a', type: 'humano', extra: { calma: (N, O) => { for (let i = 0; i < 3; i++) O(2900 + i * 240, 0.05, 0.06, 'triangle', undefined, i * 0.13); }, alerta: (N, O) => O(1500, 0.24, 0.09, 'sine', 2300) } }, // espuelas y un silbido
  heavy:     { f: 76, size: 0.76, rough: 0.5, v: 'o', type: 'humano', loud: 1.15, extra: { alerta: N => N(0.1, 700, 0.4, 'bandpass', 3, 500, 0.45) } },
  hunter:    { f: 98, size: 0.88, rough: 0.35, v: 'a', type: 'humano', extra: { calma: (N, O) => { O(3100, 0.04, 0.06, 'triangle'); O(3100, 0.04, 0.05, 'triangle', undefined, 0.3); } } },
  miner:     { f: 96, size: 0.9, rough: 0.8, breath: 0.6, v: 'o', type: 'muerto', extra: { calma: (N, O) => { O(1900, 0.08, 0.1, 'triangle', 1850); N(0.03, 3600, 0.2, 'highpass'); }, dolor: N => { N(0.08, 900, 0.35, 'bandpass', 2, 500, 0.12); } } }, // pico contra piedra, tos
  digger:    { f: 70, size: 0.8, rough: 1, breath: 0.5, v: 'u', type: 'bestia', extra: { calma: N => { for (let i = 0; i < 4; i++) N(0.07, 1500, 0.22, 'bandpass', 2, 600, i * 0.09); } } },
  stalker:   { f: 240, size: 1.3, rough: 1, breath: 0.9, v: 'i', type: 'bicho' },
  experiment:{ f: 170, size: 1.1, rough: 0.6, breath: 0.3, v: 'a', type: 'roto', double: 1.41 },
  damned:    { f: 88, size: 0.86, rough: 0.5, breath: 0.6, v: 'a', type: 'muerto', extra: { calma: (N, O) => { for (let i = 0; i < 5; i++) O(1300 + (i * 577) % 800, 0.05, 0.05, 'square', 1100, i * 0.07); } } }, // cadena
  wraith:    { f: 290, size: 1.2, breath: 1, v: 'u', type: 'espectro', loud: 0.45 },
  guardian:  { f: 84, size: 0.78, rough: 0.05, breath: 0.15, v: 'o', type: 'santo', double: 1.5, extra: { ataque: (N, O) => O(620, 0.5, 0.12, 'triangle', 610) } },
  abom:      { f: 66, size: 0.7, rough: 0.8, breath: 0.4, v: 'a', type: 'bestia', double: 1.19, loud: 1.15 },
  coyote:    { f: 330, size: 1.05, rough: 0.35, breath: 0.25, v: 'a', type: 'perro' },
  recaudador:{ f: 152, size: 1.06, rough: 0.08, v: 'e', type: 'humano', extra: { calma: (N, O) => { O(1900, 0.06, 0.07, 'triangle'); O(2400, 0.08, 0.07, 'triangle', undefined, 0.09); } } },
  sereno:    { f: 80, size: 0.88, rough: 0.35, breath: 0.4, v: 'o', type: 'santo', extra: { calma: (N, O) => { for (let i = 0; i < 4; i++) O(2300 + i % 2 * 500, 0.04, 0.06, 'square', undefined, i * 0.08); } } }, // manojo de llaves
  cuervo:    { f: 74, size: 0.84, rough: 0.35, v: 'a', type: 'humano', loud: 1.2 },
  horror:    { f: 48, size: 0.62, rough: 0.9, breath: 0.5, v: 'o', type: 'bestia', double: 1.33, loud: 1.4 },
  custodio:  { f: 62, size: 0.72, rough: 0.05, breath: 0.25, v: 'o', type: 'santo', double: 1.5, loud: 1.35 },
  ventura:   { f: 112, size: 0.9, rough: 0.12, v: 'a', type: 'humano', loud: 1.15 },
  guarda:    { f: 118, size: 0.96, rough: 0.2, v: 'o', type: 'humano', extra: { alerta: (N, O) => { O(2350, 0.34, 0.1, 'square', 2280); O(2520, 0.3, 0.07, 'square', 2440, 0.02); } } }, // silbato
  fogonero:  { f: 72, size: 0.78, rough: 0.7, breath: 0.7, v: 'o', type: 'humano', loud: 1.1, extra: { calma: N => N(0.6, 1500, 0.2, 'bandpass', 0.8, 700), ataque: N => N(0.4, 900, 0.4, 'bandpass', 1, 2400) } }, // carbón
  escribiente: { f: 176, size: 1.12, rough: 0.3, breath: 0.5, v: 'e', type: 'muerto', extra: { calma: N => { for (let i = 0; i < 6; i++) N(0.04, 4200, 0.12, 'bandpass', 4, 3000, i * 0.09); } } }, // la pluma rasca
  buitre:    { f: 410, size: 1.25, rough: 0.9, breath: 0.4, v: 'a', type: 'perro' },
  ruelas:    { f: 142, size: 0.98, rough: 0.3, v: 'a', type: 'humano', loud: 1.2, extra: { alerta: N => N(0.5, 3800, 0.25, 'highpass'), calma: N => N(0.5, 4200, 0.14, 'highpass') } }, // mecha
  luna:      { f: 68, size: 0.76, rough: 0.25, v: 'o', type: 'humano', loud: 1.3 },
  prieto:    { f: 134, size: 0.94, rough: 0.1, breath: 0.4, v: 'e', type: 'humano', loud: 1.1, extra: { calma: N => { for (let i = 0; i < 5; i++) N(0.05, 3600, 0.14, 'bandpass', 4, 2600, i * 0.1); } } },
  grillo:    { f: 168, size: 1.05, rough: 0.1, v: 'i', type: 'humano', loud: 1.1, extra: { calma: (N, O) => { for (let i = 0; i < 4; i++) O(4100, 0.03, 0.05, 'square', undefined, i * 0.07); } } },
  rosaura:   { f: 196, size: 1.12, rough: 0.12, v: 'a', type: 'humano', loud: 1.15 },
  jonas:     { f: 82, size: 0.8, rough: 0.2, v: 'o', type: 'humano', loud: 1.25 },
  maquinista:{ f: 54, size: 0.64, rough: 0.6, breath: 0.6, v: 'u', type: 'bestia', loud: 1.35, extra: { alerta: (N, O) => { O(620, 0.9, 0.12, 'triangle', 600); O(780, 0.9, 0.1, 'triangle', 752); }, calma: N => { for (let i = 0; i < 4; i++) N(0.14, 700, 0.35, 'lowpass', 1, 300, i * 0.24); } } }, // caldera
  sujeto:    { f: 210, size: 1.2, rough: 0.35, breath: 0.6, v: 'u', type: 'espectro', double: 1.41, loud: 1.1 },
  falsario:  { f: 146, size: 0.96, rough: 0.08, breath: 0.25, v: 'e', type: 'humano', loud: 1.2 },
  traidor:   { f: 96, size: 0.9, rough: 0.6, breath: 0.6, v: 'a', type: 'muerto', double: 1.02, loud: 1.2 },
};
// Qué hace cada clase de garganta en cada momento. V(cambios) canta con la voz del enemigo; k varía entre tomas.
const FOE_CRY = {
  muerto: { calma: (V, k) => { V({ to: 0.82, d: 0.8, g: 0.45, v2: 'u', vib: 0.02 }); }, alerta: V => { V({ f: 0.9, to: 1.5, d: 0.45, v2: 'a', atk: 0.06 }); }, ataque: V => V({ f: 1.35, to: 1.05, d: 0.28, v2: 'a' }), dolor: (V, k) => V({ f: 1.4 + k * 0.1, to: 0.9, d: 0.16, v: 'a' }), muerte: V => { V({ f: 1.3, to: 0.5, d: 0.85, v: 'a', v2: 'u' }); } },
  humano: { calma: (V, k) => { for (let i = 0; i < 3 + k; i++) V({ f: 1 + (i * 7 % 3) * 0.06, to: 0.94, d: 0.11, g: 0.34, v: 'eoaiu'[(i * 2 + k) % 5], at: i * 0.14 }); }, alerta: (V, k) => { V({ f: 1.35, to: 1.75, d: 0.13, v: k ? 'o' : 'e' }); V({ f: 1.8, to: 1.3, d: 0.3, v: k ? 'a' : 'i', at: 0.16 }); }, ataque: V => V({ f: 1.5, to: 1.15, d: 0.2, v: 'a', rough: 0.4 }), dolor: (V, k) => V({ f: 1.7 - k * 0.15, to: 1.1, d: 0.17, v: k ? 'u' : 'a', v2: 'o' }), muerte: V => V({ f: 1.75, to: 0.6, d: 0.7, v: 'a', v2: 'o', rough: 0.5, vib: 0.03 }) },
  bestia: { calma: V => V({ to: 0.86, d: 0.95, g: 0.5, v2: 'u', rr: 22 }), alerta: V => V({ f: 0.9, to: 1.7, d: 0.7, v2: 'a', rr: 28, atk: 0.1 }), ataque: V => V({ f: 1.6, to: 1, d: 0.42, v: 'a', rr: 40 }), dolor: V => V({ f: 1.5, to: 0.95, d: 0.24, v: 'a', rr: 44 }), muerte: V => V({ f: 1.8, to: 0.45, d: 1.3, v: 'a', v2: 'u', rr: 30 }) },
  bicho: { calma: (V, k) => { for (let i = 0; i < 5 + k; i++) V({ f: 1 + i % 2 * 0.3, d: 0.03, g: 0.5, at: i * 0.055, rough: 0 }); }, alerta: V => V({ to: 1.9, d: 0.32, rr: 70 }), ataque: V => V({ f: 1.9, to: 1.1, d: 0.24, rr: 90, v: 'e' }), dolor: V => V({ f: 2.3, to: 1.5, d: 0.12 }), muerte: V => { V({ f: 2.2, to: 0.6, d: 0.6, rr: 60 }); } },
  roto: { calma: (V, k) => { for (let i = 0; i < 4; i++) V({ f: [1, 1.6, 0.7, 2][(i + k) % 4], d: 0.06, g: 0.4, v: 'aiou'[i], at: i * 0.09 }); }, alerta: V => { V({ f: 0.7, to: 2.4, d: 0.4 }); V({ f: 2, to: 1.9, d: 0.08, v: 'i', at: 0.44 }); }, ataque: V => { V({ f: 2, to: 0.8, d: 0.16, v: 'i' }); V({ f: 1.6, to: 1.6, d: 0.14, v: 'a', at: 0.18 }); }, dolor: V => V({ f: 2.4, to: 1.2, d: 0.15, v: 'i', v2: 'a' }), muerte: V => { for (let i = 0; i < 5; i++) V({ f: 2 - i * 0.35, to: 1.4 - i * 0.24, d: 0.16, v: 'aiaou'[i], at: i * 0.15 }); } },
  espectro: { calma: V => V({ to: 1.15, d: 1.3, g: 0.4, v2: 'o', vib: 0.05, atk: 0.4, wave: 'triangle' }), alerta: V => V({ to: 1.9, d: 0.7, v2: 'i', vib: 0.05, atk: 0.2, wave: 'triangle' }), ataque: V => V({ f: 2.2, to: 1.2, d: 0.55, v: 'i', v2: 'a', vib: 0.06 }), dolor: V => V({ f: 2, to: 1.4, d: 0.24, v: 'e', wave: 'triangle' }), muerte: V => V({ f: 2.2, to: 0.5, d: 1.3, v: 'i', v2: 'u', vib: 0.08 }) },
  santo: { calma: V => V({ d: 1.2, g: 0.45, v2: 'm', atk: 0.3 }), alerta: V => { V({ d: 0.5, v2: 'a', atk: 0.12 }); V({ f: 1.12, d: 0.7, v: 'a', at: 0.45, atk: 0.1 }); }, ataque: V => V({ f: 1.33, to: 1.33, d: 0.5, v: 'a', atk: 0.05 }), dolor: V => V({ f: 1.5, to: 1.33, d: 0.22, v: 'e' }), muerte: V => { V({ f: 1.33, d: 0.6, v: 'a' }); V({ f: 1, to: 0.62, d: 1.1, v: 'o', v2: 'm', at: 0.5 }); } },
  perro: { calma: V => V({ f: 0.4, to: 0.36, d: 0.6, g: 0.45, v: 'u', rough: 0.9 }), alerta: V => { V({ f: 1.1, to: 2.1, d: 0.3, v: 'o', atk: 0.08 }); V({ f: 2.1, to: 1.5, d: 0.6, v: 'u', at: 0.28, vib: 0.02 }); }, ataque: V => { V({ f: 0.9, to: 0.6, d: 0.1, rough: 0.8 }); V({ f: 1, to: 0.6, d: 0.12, rough: 0.8, at: 0.14 }); }, dolor: V => V({ f: 2.4, to: 1.7, d: 0.16, v: 'i', rough: 0 }), muerte: V => { V({ f: 2.6, to: 1.3, d: 0.4, v: 'i', v2: 'u', rough: 0.1 }); } },
};
Object.assign(Sfx, {
  // Grito de un enemigo. ev: calma, alerta, ataque, dolor, muerte
  cry(kind, ev, take = Math.random() * 2 | 0) {
    const F = FOE_VOX[kind]; if (!F || !this.ctx) return; const { extra, type, loud = 1 } = F, V = o => this.vox({ ...F, ...o, f: F.f * (o.f || 1), to: F.f * (o.to || o.f || 1), g: (o.g || 0.85) * loud * 0.62 }); FOE_CRY[type][ev](V, take); if (extra && extra[ev]) extra[ev](this.noise.bind(this), this.tone.bind(this));
  },
  // Una sílaba de un personaje: la vocal es la de la letra que se está escribiendo
  voiceVol: 1,
  syllable(id, vowel, bend = 1) {
    const P = { ...VOZ_BASE, ...VOCES[id] }, f = P.f * bend; if (P.bark) { this.vox({ ...P, f: f * 1.3, to: f * 0.7, d: 0.1, g: 0.5, v: 'a', rough: 0.7 }); return; }
    this.vox({ ...P, f, to: f * 0.96, d: Math.min(0.12, 4.2 / P.cps), g: 0.42 * this.voiceVol, v: vowel, atk: 0.008 });
  },
  // Lo que llama el juego: el archivo si está, la garganta si no
  foe(kind, ev) { if (!Assets.foe(kind, ev)) this.cry(kind, ev); },
  talk(id, letter, bend) { const v = VOCAL_DE[letter.toLowerCase()]; if (v && !Assets.voice(VOCES[id] ? id : 'nadie', v, bend)) this.syllable(id, v, bend); return !!v; },
});
const VOCAL_DE = { a: 'a', á: 'a', e: 'e', é: 'e', i: 'i', í: 'i', y: 'i', o: 'o', ó: 'o', u: 'u', ú: 'u', ü: 'u' };
