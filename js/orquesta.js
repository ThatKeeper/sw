// ORQUESTA. Lo que une la música, el sitio y el silencio. No es otro reproductor: la música sigue siendo la de assets/musica (o el sintetizador)
// y aquí solo se le añaden capas, a compás con el bucle que esté sonando, por encima y sin cortarlo. El eco cuelga del mismo cable que los efectos.
const Orquesta = {
  // Espacios: [segundos de cola, brillo en Hz, cuánto eco, golpe de vuelta en segundos (0: ninguno)]
  ESPACIO: { raso: [0.5, 1500, 0.05, 0.34], pueblo: [0.45, 2600, 0.1, 0.16], cuarto: [0.32, 3200, 0.16, 0], salon: [0.7, 2600, 0.2, 0], cueva: [2.4, 1500, 0.42, 0.11], mina: [1.9, 1900, 0.38, 0.09], nave: [2.9, 2300, 0.44, 0.13], hierro: [1.5, 4200, 0.36, 0.07], azulejo: [1.1, 5200, 0.34, 0.05] },
  DE: { polvo: 'raso', linde: 'raso', huerto: 'raso', noche: 'raso', consagrada: 'raso', pueblo: 'pueblo', ruina: 'pueblo', cueva: 'cueva', agua: 'cueva', huertohondo: 'cueva', cuevaroja: 'cueva', entranas: 'mina', candil: 'mina', polvorin: 'mina', villa: 'mina', catacumba: 'nave', boveda: 'nave', reloj: 'nave', direccion: 'nave', fundicion: 'hierro', linea: 'hierro', desague: 'hierro', lab: 'azulejo', interior: 'cuarto', nocheint: 'cuarto', tinta: 'salon' },
  sitio: '', k: 1, kTo: 1, tension: 0, caza: 0, calla: 0, hallazgo: 0, paso: -1, capas: null, lejos: 5, eco: true, colas: {},
  espacio(r) { if (!r) return 'raso'; if (r.town && !r.inside && BIOME[r.biome].sky) return 'pueblo'; const s = this.DE[r.biome] || (BIOME[r.biome] && BIOME[r.biome].sky ? 'raso' : 'cueva'); return (s === 'cuarto' || r.inside) && MW * MH > 700 ? 'salon' : r.inside && s === 'raso' ? 'cuarto' : s; },
  // ---- El eco del lugar ----
  cola(k) { if (this.colas[k]) return this.colas[k]; const c = Sfx.ctx, [s, hz, , back] = this.ESPACIO[k], n = Math.ceil(c.sampleRate * s), b = c.createBuffer(2, n, c.sampleRate); for (let q = 0; q < 2; q++) { const d = b.getChannelData(q); let low = 0; const a = 1 - Math.exp(-TAU * hz / c.sampleRate); for (let i = 0; i < n; i++) { const u = i / n; low += ((Math.random() * 2 - 1) - low) * a * (1 - u * 0.75); d[i] = low * Math.pow(1 - u, 3.2); } if (back) for (const [m, g] of [[1, 0.7], [2.1, 0.32]]) { const i = back * m * (1 + q * 0.07) * c.sampleRate | 0; for (let j = 0; j < 90 && i + j < n; j++) d[i + j] += (Math.random() * 2 - 1) * g * (1 - j / 90); } } return this.colas[k] = b; },
  monta() { const c = Sfx.ctx; if (this.conv || !c || !c.createConvolver) return; const wet = this.wet = c.createGain(), mk = () => { const v = c.createConvolver(), g = c.createGain(); g.gain.value = 0; Sfx.out.connect(v); v.connect(g).connect(wet); return { v, g }; }; wet.connect(Sfx.master); this.conv = [mk(), mk()]; this.cual = 0; },
  // Dos colas que se relevan: al cambiar de sala una se apaga mientras la otra entra
  entra(r) {
    this.caza = 0; this.calla = 0; const s = this.espacio(r); this.quieta = r && r.id === 'estacion7' ? 1 : 0; if (!Sfx.ctx) { this.sitio = ''; this.sala = r; return; } this.monta(); this.sala = r; if (s === this.sitio && this.puesto === this.eco) return; this.sitio = s; this.puesto = this.eco; if (!this.conv) return;
    const t = Sfx.ctx.currentTime, was = this.conv[this.cual], now = this.conv[this.cual ^= 1]; was.g.gain.setTargetAtTime(0, t, 0.25); if (this.eco) { now.v.buffer = this.cola(s); now.g.gain.setTargetAtTime(this.ESPACIO[s][2] * 1.9, t, 0.12); }
  },
  // ---- Silencios ----
  // Las salas donde el silencio cuenta algo, y cuánta música dejan. Se rompe solo si hay pelea
  SILENCIO: { estacion7: 0.12, extraccion: 0.3, salacero: 0.2, estomago: 0.35, criptaveta: 0.35, sala6: 0.3, animas: 0.4, fosacomun: 0.35, eco: 0.45, seis: 0.7 },
  silencio(t) { this.calla = Math.max(this.calla, t); },
  descubre(k = 1) { if (Game.fighting || this.hallazgo > 0) return; this.hallazgo = 4; this.silencio(1.6); if (!Sfx.ctx) return; const M = THEMES[Sfx.theme] || THEMES.polvo, r = M.bass[0] + 12; [0, 7, 12, 14, 19].slice(0, 3 + k).forEach((n, i) => Sfx.swell(r + n, 2.6 - i * 0.2, 0.05, 'triangle', 0.12 + i * 0.16, 0.004)); },
  // ---- Marcha de la música ----
  tick(dt) {
    if (!Sfx.ctx) return; if (this.sitio === '' && Game.camp && Camp.room) this.entra(Camp.room); this.calla = Math.max(0, this.calla - dt); this.hallazgo = Math.max(0, this.hallazgo - dt); const p = Game.player, camp = Game.camp && Camp.room, play = Game.mode === 'play';
    // Tensión: cuántos te buscan, cuántos te han visto y cómo de cerca están
    let ven = 0, buscan = 0, near = 999; if (p && play) for (const e of Game.enemies) { if (e.dead || e.kind === 'dummy') continue; const d = Math.hypot(e.x - p.x, e.y - p.y); if (e.alert && d < 520) { ven++; near = Math.min(near, d); } else if (e.busca > 0 || e.duda > 0) buscan++; }
    const boss = camp && Camp.boss && Camp.boss.on && !Camp.boss.e.dead ? Camp.boss.e : null, huye = ven && !boss && near > 130 && p && Math.abs(p.vx) > 120; this.caza = approach(this.caza, huye ? 1 : 0, dt * (huye ? 0.5 : 0.35)); const to = boss ? 0.55 + 0.45 * (1 - boss.hp / boss.maxHp) : Math.min(1, ven * 0.3 + buscan * 0.16 + (Game.fighting ? 0.35 : 0)); this.tension = approach(this.tension, to, dt * (to > this.tension ? 0.8 : 0.16));
    if (camp && play && !Game.fighting && this.tension > 0.22 && this.sala === Camp.room) Sfx.heat = 1; // una pelea suelta por el camino también cambia la música
    const S = camp ? this.SILENCIO[Camp.room.id] : undefined; this.kTo = this.calla > 0 ? 0.05 : S !== undefined && this.tension < 0.2 ? S : p && p.dead ? 0.25 : Game.mode === 'talk' ? 0.62 : 1; this.k = approach(this.k, this.kTo, dt * (this.kTo < this.k ? 1.3 : 0.5)); if (Sfx.music) Sfx.music.gain.value = Sfx.musicVol * 0.55 * this.k;
    if (play || Game.mode === 'talk') { this.compas(boss); if (camp && (this.lejos -= dt) <= 0) this.suelta(); }
  },
  // En qué semicorchea va el bucle que suena, y qué le ponen encima las capas
  compas(boss) {
    const M = Sfx.theme && THEMES[Sfx.theme], d = Assets.deck; if (!M || Sfx.quiet || !Sfx.musicVol) return; const hot = Sfx.heat > 0.5 || !!M.gallop, bpm = M.bpm[+hot]; let s; if (d) { if (d.vol < 0.5) return; s = d[d.cur].currentTime * bpm / 15 | 0; } else s = Sfx.step; if (s === this.paso) return; this.paso = s;
    const q = s % 16, bar = (s >> 4) % 4, root = M.bass[bar], B = Sfx.music, T0 = this.tension, N = (a, b, c, f, k, to) => Sfx.noise(a, b, c, f, k, to, 0, B); if (this.calla > 0) return;
    if (this.caza > 0.35 && !boss) { const g = this.caza * 0.4; if (q % 4 === 0 || q % 4 === 2 || q % 4 === 3) N(0.035, q % 4 ? 900 : 480, g * 0.6, 'bandpass', 3, 300); if (q % 8 === 0) Sfx.swell(root + 24 + [0, 3, 7, 3][bar], 0.5, 0.05 * g, 'sawtooth', 0, 0.006); } // cascos
    if (T0 > 0.55 && q % 2 === 0) Sfx.tone(440 * Math.pow(2, (root + (q % 8 === 4 ? 13 : 12) - 69) / 12), 0.09, 0.07 * T0, 'sawtooth', undefined, 0, B); // cuerda corta, nerviosa
    if (boss && T0 > 0.8) { if (q % 4 === 2) N(0.05, 5200, 0.12, 'highpass', 0.7, 5200); if (q === 0) Sfx.swell(root + 19, 1.6, 0.05, 'sawtooth', 0, 0.012); if (q === 8) Sfx.swell(root + 18, 0.8, 0.045, 'sawtooth', 0, 0.012); } // el jefe, acorralado
    if (!hot && T0 > 0.05 && T0 <= 0.3 && q === 0) Sfx.swell(root + 13, 1.8, 0.045, 'sine', 0, 0.003); // alguien te está buscando
    const p = Game.player; if (p && !p.dead && Game.mode === 'play' && p.hp / p.maxHp < 0.28 && (q === 0 || q === 3)) Sfx.tone(62, 0.16, q ? 0.4 : 0.55, 'sine', 40, 0, B); // el corazón, al compás
  },
  // ---- Lo que suena lejos ----
  // condición sobre la sala → [peso, cómo suena]
  LEJOS: [
    [r => Cielo.out && Cielo.phase === 'noche', 3, (N, O) => { const f = rnd(380, 460); O(f, 1.1, 0.07, 'sine', f * 1.55); O(f * 1.55, 0.9, 0.05, 'sine', f * 1.1, 0.9); }], // un coyote
    [r => Cielo.out && Cielo.phase === 'noche' && !Cielo.wet, 5, (N, O) => { for (let i = 0; i < 9; i++) O(4300 + i % 2 * 60, 0.04, 0.022, 'triangle', undefined, i * 0.07 + (i > 4 ? 0.3 : 0)); }], // grillos
    [r => Cielo.out && Cielo.phase !== 'noche', 3, (N, O) => { for (let i = 0; i < 2 + Math.random() * 2; i++) { O(900, 0.17, 0.05, 'sawtooth', 620, i * 0.36); N(0.16, 1500, 0.08, 'bandpass', 3, 1000, i * 0.36); } }], // cuervos
    [r => Cielo.out && !Cielo.wet, 2, (N, O) => { N(1.6, 700, 0.12, 'bandpass', 1, 1500); O(230, 0.5, 0.02, 'sawtooth', 300, 0.5); }], // racha y cartel
    [r => ['tablas', 'tierra'].includes(BIOME[r.biome].style) && (r.inside || r.town), 4, (N, O) => { O(rnd(110, 160), 0.5, 0.05, 'sawtooth', rnd(170, 230)); O(90, 0.3, 0.04, 'sawtooth', 130, 0.55); }], // madera
    [r => Materia.suelo === 'metal' || BIOME[r.biome].style === 'hierro', 4, (N, O) => { const f = rnd(240, 420); O(f, 1.6, 0.05, 'triangle', f * 0.98); O(f * 2.71, 0.9, 0.025, 'sine'); }], // hierro que se asienta
    [r => /^(linea|desague)$/.test(r.biome), 3, (N, O) => { for (let i = 0; i < 10; i++) N(0.07, 300, 0.2, 'lowpass', 1, 90, i * 0.21 + i % 2 * 0.06); O(415, 1.5, 0.04, 'triangle', 392, 1.1); O(494, 1.5, 0.03, 'triangle', 466, 1.1); }], // un tren que no está
    [r => /^(cueva|agua|cuevaroja|catacumba|huertohondo|desague|entranas)$/.test(r.biome), 6, (N, O) => { const f = rnd(1100, 1900); O(f, 0.09, 0.09, 'sine', f * 1.7); O(f * 0.9, 0.08, 0.04, 'sine', f * 1.5, 0.24); }], // gota
    [r => /^(entranas|candil|polvorin|villa|cueva)$/.test(r.biome), 3, N => { N(0.9, 260, 0.3, 'lowpass', 0.8, 60); for (let i = 0; i < 4; i++) N(0.05, 1400, 0.1, 'bandpass', 3, 700, 0.3 + i * 0.13); }], // la mina cede
    [r => /^(lab|reloj|tinta|direccion|boveda|villa)$/.test(r.biome), 3, (N, O) => { for (let i = 0; i < 4; i++) { N(0.03, 2600, 0.12, 'bandpass', 7, 2600, i * 0.5); O(1100, 0.03, 0.025, 'triangle', undefined, i * 0.5); } }], // engranaje
    [r => Anomalias.cfg, 4, (N, O) => { const f = rnd(140, 220); O(f, 2.4, 0.05, 'sine', f * 0.5); O(f * 1.06, 2.4, 0.05, 'sine', f * 0.53); N(1.8, 2600, 0.03, 'bandpass', 9, 700); }], // lo que no es viento
    [r => r.town && !r.inside && Cielo.phase === 'noche', 3, () => { const m = 64 + (Math.random() * 5 | 0); [0, 3, 7].forEach((n, i) => { const f = 440 * Math.pow(2, (m + n - 69) / 12); Sfx.tone(f, 0.5, 0.05, 'triangle', undefined, i * 0.22); }); }], // el piano, desde fuera
  ],
  suelta() { this.lejos = rnd(5, 13) * (this.SILENCIO[Camp.room.id] ? 1.7 : 1); if (Game.fighting || this.tension > 0.3 || this.calla > 0) return; const L = this.LEJOS.filter(q => q[0](Camp.room)); if (!L.length) return; let k = Math.random() * L.reduce((a, q) => a + q[1], 0); const f = (L.find(q => (k -= q[1]) < 0) || L[0])[2], p = Game.player, s = Math.random() < 0.5 ? -1 : 1, was = Sfx.out; Sfx.out = Sfx.ambBus || was; try { Sfx.place(p.x + s * rnd(180, 330), p.y - rnd(0, 60), () => f(Sfx.noise.bind(Sfx), Sfx.tone.bind(Sfx)), 1.6); } finally { Sfx.out = was; } },
  // ---- Los tiros cambian con el sitio ----
  TIRO: { shot: 1, fine: 1, escopeta: 1.5, fusil: 1.6, carabina: 0.8, boom: 1.4 },
  disparo(name) {
    const k = this.TIRO[name]; if (!k || !this.eco || !Game.camp || !this.sitio) return; const s = this.sitio, N = Sfx.noise.bind(Sfx), O = Sfx.tone.bind(Sfx); if ((this.dt0 || 0) > Sfx.ctx.currentTime) return; this.dt0 = Sfx.ctx.currentTime + 0.09;
    if (s === 'raso') { N(0.7, 620, 0.1 * k, 'lowpass', 0.6, 90, 0.26); if (k > 1.2) N(0.9, 420, 0.07 * k, 'lowpass', 0.6, 60, 0.55); } else if (s === 'pueblo') { N(0.22, 1500, 0.1 * k, 'bandpass', 0.8, 400, 0.13); N(0.25, 1000, 0.05 * k, 'bandpass', 0.8, 300, 0.27); }
    else if (s === 'cuarto' || s === 'salon') { O(95, 0.14, 0.2 * k, 'triangle', 48); N(0.12, 800, 0.16 * k, 'lowpass', 1, 200, 0.012); } else if (s === 'hierro' || s === 'azulejo') { O(s === 'hierro' ? 640 : 1180, 0.5, 0.035 * k, 'triangle', undefined, 0.03); O(s === 'hierro' ? 1730 : 2390, 0.3, 0.02 * k, 'sine', undefined, 0.03); } else O(58, 0.5, 0.18 * k, 'sine', 34, 0.05);
  },
};
{
  const place = Sfx.place, play = Sfx.play, scene = Sfx.scene, tick = Assets.tick, setVol = Sfx.setVol;
  // Lejos o detrás de una pared se oye más sordo, no solo más bajo
  Sfx.place = function (x, y, fn, k = 1) { const p = Game.player, c = this.ctx; if (!c || !p || !Orquesta.eco) return place.call(this, x, y, fn, k); const d = Math.hypot(x - p.x, y - p.y), wall = d > 50 && d < 460 && Game.camp && World.room && !World.sees(p.x, p.y - 16, x, y - 14); if (d < 200 && !wall) return place.call(this, x, y, fn, k); const old = this.out, f = c.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = clamp(9000 - d * 15, 1500, 9000) * (wall ? 0.32 : 1); f.connect(old); this.out = f; try { place.call(this, x, y, fn, k * (wall ? 0.8 : 1)); } finally { this.out = old; } };
  Sfx.play = function (name, a) { const r = play.call(this, name, a); if (this.ctx && !this.from) Orquesta.disparo(name); return r; };
  Sfx.scene = function (r) { scene.call(this, r); if (r && !r.raw) Orquesta.entra(r); else if (!r) { Orquesta.entra(null); Orquesta.k = 1; } };
  Assets.tick = function () { const v = Sfx.musicVol; Sfx.musicVol = v * Orquesta.k; try { tick.call(this); } finally { Sfx.musicVol = v; } };
  Sfx.setVol = function (v, m) { setVol.call(this, v, m); };
}
