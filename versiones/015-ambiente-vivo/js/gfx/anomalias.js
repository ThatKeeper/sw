// ANOMALÍAS. Lo que pasa cerca de la veta y en la Estación Siete cuando nadie lo mira de frente: nada de magia, solo cosas que no encajan.
// Casi todo el rato es una zona quieta que apenas tiembla. De vez en cuando, y nunca en plena pelea, ocurre UN suceso corto y se va.
// No toca reglas: ni la mira, ni los enemigos, ni el mapa saben que esto existe.
const Anomalias = {
  // k: cuánto se nota · estacion: juego de luces, niebla y sucesos propio · cada: segundos entre sucesos [mínimo, máximo]
  SALA: {
    estacion7: { k: 1, estacion: 1, niebla: 1.5, cada: [7, 15] }, extraccion: { k: 0.9, estacion: 1, niebla: 1.3, cada: [8, 17] }, salacero: { k: 0.8, estacion: 1, niebla: 1.1, cada: [9, 18] },
    criptaveta: { k: 0.6, cada: [12, 26] }, estomago: { k: 0.6, cada: [12, 26] }, pozohondo: { k: 0.45, cada: [16, 34] }, raizprofunda: { k: 0.6, cada: [12, 26] }, vetas: { k: 0.35, cada: [20, 40] }, animas: { k: 0.4, cada: [16, 34] }, sala6: { k: 0.4, cada: [16, 34] }, eco: { k: 0.35, cada: [18, 36] }, fosacomun: { k: 0.3, cada: [20, 44] },
  },
  // Qué puede pasar y cuánto dura. Los de la estación se repiten más de la cuenta, que es justo de lo que se trata
  SUCESO: { quieto: 2.6, contra: 2.2, sombra: 5, flota: 3.4, capa: 1.8, apagon: 1.7, corte: 0.32, eco: 2.4, rompe: 0.45 }, SUELTO: ['quieto', 'contra', 'sombra', 'flota', 'capa', 'quieto'], SIETE: ['quieto', 'apagon', 'eco', 'corte', 'sombra', 'eco', 'flota', 'capa', 'rompe', 'contra'],
  src: null, cfg: null, zonas: [], ondas: [], t: 0, k: 0, aire: 1, ahora: null, espera: 6, motas: [], paso: [], pt: 0, luz: 1, capaX: 0, capaY: 0, ultimo: '',
  get nivel() { return Gfx.now ? Gfx.now.an : 0; }, get viva() { return !!this.cfg && this.nivel > 0; },
  // ---- Zonas: salen de lo que ya hay en la sala (vetas con pulso, tanques, máquinas) ----
  build() {
    this.src = Scenery.canvas; this.ondas = []; this.zonas = []; this.ahora = null; this.paso = []; this.k = 0; this.aire = 1; this.capaX = this.capaY = 0; const id = Game.camp && World.room ? World.room.id : '', C = this.cfg = this.SALA[id] || null, add = (x, y, r, k, tipo) => this.zonas.push({ x, y, r, k, tipo, s: x * 0.037 + y * 0.011, cerca: 0 });
    for (const [x, y] of Decor.hearts || []) add(x, y, 150, C ? 1 : 0.4, 'veta'); if (!C) return; if (C.estacion) { const ps = Rooms.parse(World.room.d); let n = 0; for (const p of ps) { const x = +p[1] * Q + Q / 2, y = +p[2] * Q; if (p[0] === 'tank') add(x, y - 44, 92, 0.55, 'tanque'); else if (p[0] === 'machine') add(x, y - 50, 130, 0.8, 'maquina'); else if (p[0] === 'clock') add(x, y, 80, 0.7, 'reloj'); if (++n > 80) break; } }
    if (!this.zonas.length) { const r = seeded([...id].reduce((a, q) => a * 31 + q.charCodeAt(0) | 0, 3)); for (let i = 0; i < 40 && this.zonas.length < Math.min(4, 1 + MW / 34); i++) { const c = 3 + r() * (MW - 6) | 0, f = 3 + r() * (MH - 6) | 0; if (World.at(c, f) === AIR && World.at(c, f + 1) === AIR && World.at(c, f - 1) === AIR && this.zonas.every(q => Math.abs(q.x - c * Q) > 460)) add(c * Q + 16, f * Q + 16, 110, 0.7, 'hueco'); } }
    const r = seeded(77); this.motas = Array.from({ length: 64 }, (_, i) => ({ x: r() * 4000, y: r() * 4000, z: 0.4 + r() * 0.8, p: r() * 9, k: i % 9 === 0 ? 1 : i % 3 === 0 ? 2 : 0, vx: 0, vy: 0 }));
  },
  // Un suceso del juego que deja la zona alterada un momento (alguien que se desvanece, un condenado que revienta, la campana...)
  evento(tipo, x, y, s = 1, k = 0.6) { if (!this.nivel || VFX.calm) return; if (this.ondas.length > 2) this.ondas.shift(); this.ondas.push({ tipo, x: x * A, y: y * A, r: 130, t: 0, s, k }); },
  provoca(n) { this.ahora = { n, t: 0, d: this.SUCESO[n], u: vr(), s: vr() * 99, dir: vr() < 0.5 ? 1 : -1 }; this.ultimo = n; if (n === 'eco') this.ahora.i = Math.max(0, this.paso.length - 70); if (n === 'sombra') { const p = Game.player; this.ahora.x = p.x * A - this.ahora.dir * 150; this.ahora.y = p.y * A; } if (Sfx.ctx && this.cfg && this.cfg.estacion && (n === 'apagon' || n === 'corte' || n === 'rompe')) { Sfx.noise(0.5, 95, 0.16, 'lowpass', 2, 40); Sfx.noise(0.08, 3200, 0.025, 'bandpass', 5, 2200, 0.05); } },
  tick(dt) {
    if (this.src !== Scenery.canvas) this.build(); this.t += dt; for (const o of this.ondas) o.t += dt; this.ondas = this.ondas.filter(o => o.t < o.s); if (!this.viva) { this.k = 0; this.aire = 1; this.luz = 1; this.capaX = this.capaY = 0; this.ahora = null; return; }
    const play = Game.mode === 'play', pelea = Game.fighting || Game.enemies.some(e => !e.dead && !e.asleep && e.alert && Math.abs(e.x - Game.player.x) < 260), p = Game.player, C = this.cfg; this.pelea = pelea; this.k = approach(this.k, C.k * (pelea ? 0.35 : 1) * (this.nivel > 1 ? 1 : 0.6), dt * 0.7);
    for (const z of this.zonas) z.cerca = approach(z.cerca, p ? clamp(1.25 - Math.hypot(p.x * A - z.x, (p.y - 14) * A - z.y) / 330, 0, 1) : 0, dt * 0.9);
    // Sucesos: uno cada vez, espaciados, nunca dos iguales seguidos
    const e = this.ahora; if (e) { if ((e.t += dt) >= e.d || pelea && e.t > 0.2) this.ahora = null; } else if (play && !pelea && (this.espera -= dt) <= 0) { this.espera = vrnd(...C.cada); let L = (C.estacion ? this.SIETE : this.SUELTO).filter(n => n !== this.ultimo || n === 'eco'); if (VFX.calm) L = ['quieto', 'sombra', 'contra']; else if (this.nivel < 2) L = L.filter(n => n !== 'corte' && n !== 'rompe'); if (this.paso.length < 60) L = L.filter(n => n !== 'eco'); this.provoca(vpick(L)); }
    const n = this.ahora ? this.ahora.n : '', u = this.ahora ? this.ahora.t / this.ahora.d : 0, env = this.ahora ? Math.min(1, u * 5, (1 - u) * 4) : 0; this.env = env; this.aire = n === 'quieto' ? 1 - env : n === 'contra' ? 1 - env * 1.8 : 1;
    this.luz = n === 'apagon' ? 1 - env * (0.82 + 0.18 * Math.sin(this.t * 7)) : 1; const cx = Game.cam.x * A, cy = Game.cam.y * A, w = View.w * A; this.lento = this.lento === undefined || Math.abs(this.lento - cx) > w ? cx : this.lento + (cx - this.lento) * Math.min(1, dt * 2.2); // el fondo llega tarde, y durante un suceso se va por su cuenta
    this.capaX = clamp((this.lento - cx) * 0.1, -9, 9) * this.k + (n === 'capa' ? Math.sin(u * Math.PI) * 16 * this.ahora.dir : 0); this.capaY = n === 'capa' ? Math.sin(u * TAU) * 4 : 0; void cy;
    // Lo que queda de tus pasos
    if (play && p && !p.dead && (this.pt -= dt) <= 0) { this.pt = 0.05; if (this.cuerpo) { this.paso.push([p.x, p.y, this.cuerpo]); if (this.paso.length > 130) this.paso.shift(); } }
    this.polvo(dt);
  },
  huella(c) { this.cuerpo = c; },
  // Partículas suspendidas: cuelgan del aire de la sala, no de la cámara. Unas suben, otras se paran, las encendidas huyen o se acercan
  polvo(dt) {
    const w = View.w * A + 80, h = View.h * A + 80, cx = Game.cam.x * A - 40, cy = Game.cam.y * A - 40, p = Game.player, px = p.x * A, py = p.y * A - 26, t = this.t, a = this.aire; for (const m of this.motas) {
      let ax = Math.sin(t * 0.21 + m.p) * 3, ay = m.k === 2 ? -15 * m.z : Math.cos(t * 0.17 + m.p * 2) * 2; const dx = m.x - px, dy = m.y - py, d = Math.hypot(dx, dy) || 1; if (m.k === 1) { const f = d < 150 ? 26 : d < 300 ? -9 : 0; ax += dx / d * f; ay += dy / d * f; } else if (d < 60) { ax += p.vx * 0.12; }
      m.vx += (ax - m.vx) * Math.min(1, dt * 1.4); m.vy += (ay - m.vy) * Math.min(1, dt * 1.4); m.x += m.vx * dt * a; m.y += m.vy * dt * a; m.X = cx + (((m.x - cx) % w) + w) % w; m.Y = cy + (((m.y - cy) % h) + h) % h; m.x = m.X; m.y = m.Y;
    }
  },
  // ---- Lo que preguntan los demás ----
  // Un péndulo cerca de una zona no cuelga recto; en 'quieto' se queda como esté
  tuerce(x, y) { if (!this.viva) return 0; let r = 0; for (const z of this.zonas) { const d = Math.hypot(z.x - x, z.y - y); if (d < z.r * 2) r += Math.sin(this.t * 0.43 + z.s) * 0.3 * this.k * z.k * (1 - d / z.r / 2) * Math.sign(z.x - x || 1); } return clamp(r, -0.35, 0.35); },
  // Cacharros que se separan un dedo del suelo
  flota(q) { const e = this.ahora; if (!e || e.n !== 'flota' || !this.viva || q.d.h > 15) return 0; const s = Math.sin(q.x * 7.7 + e.s); return s < -0.1 ? 0 : Math.round(this.env * (7 + s * 10) + Math.sin(this.t * 1.7 + q.x) * 1.5 * this.env); },
  // Faroles de la estación: color enfermo y tubos que no terminan de encender. Devuelve [fuerza, color]
  lampara(l, t) {
    if (!this.viva) return null; const C = this.cfg; l.apaga = 0; if (!C.estacion) return this.luz < 1 ? [this.luz, null] : null; const s = l.i * 12.9 + 3, mala = Math.sin(s * 78.2) > 0.1; let k = this.luz; if (mala) { const q = Math.sin(t * 0.9 + s) + Math.sin(t * 2.3 + s * 2); if (q > 0.75) k *= Math.sin(t * 37 + s) > 0.1 || VFX.calm ? 0.95 : 0.3; } const p = Game.player, d = p ? Math.hypot(p.x - l.x, p.y - l.y) : 999; if (l.i % 3 === 1 && d < 78) k *= 0.35 + d / 120; l.apaga = 1 - k; return [k, l.i % 4 === 2 ? '#d8b088' : '#b4cfa0']; // una de cada tres baja cuando te pones debajo
  },
  lights(add) {
    if (!this.viva) { return; } const t = this.t, K = this.k, est = this.cfg.estacion; for (const z of this.zonas) {
      const v = Math.sin(t * 0.8 + z.s) * 0.5 + 0.5, w = Math.sin(t * 0.31 + z.s * 3); if (z.tipo === 'tanque') add(z.x, z.y, 150, '#8fbf9a', K * (0.16 + v * 0.16 + z.cerca * (w > 0 ? 0.5 : -0.3)), { sh: 0, z: 0.3, vol: 0.5 }); else if (z.tipo === 'reloj') add(z.x, z.y, 90, PAL.bone[3], K * z.cerca * 0.35, { sh: 0 }); else add(z.x + Math.sin(t * 0.5 + z.s) * 30, z.y + Math.cos(t * 0.37 + z.s) * 22, 190, est ? '#9ab8a0' : PAL.violet[3], K * z.k * (0.2 + v * 0.22 + z.cerca * 0.35), { sh: 0, z: 0.25, vol: 0.4 });
    }
    // Contraluz que sale de donde no hay lámpara: por detrás de la pared, a ras de suelo, y se cuela en parte por todo
    const p = Game.player, e = this.ahora; if (p && !p.dead) { const near = this.zonas.reduce((a, z) => Math.max(a, z.cerca * z.k), 0), g = K * near * (0.35 + 0.25 * Math.sin(t * 1.1)); if (g > 0.03) add(p.x * A + Math.sin(t * 0.23) * 90, p.y * A + 58, 180, est ? '#bcd8b4' : PAL.violet[4], g, { sh: 0, z: 0.12 }); if (e && e.n === 'apagon') add(p.x * A - e.dir * 190, p.y * A - 30, 330, '#c8dcc0', this.env * 0.55 * (Math.sin(t * 31) > -0.3 || VFX.calm ? 1 : 0.35), { sh: 0, z: 0.15 }); }
    for (const m of this.motas) if (m.k === 1 && m.p < 3.4) add(m.X, m.Y, 40, est ? '#c8e0b8' : PAL.violet[4], 0.35 * K, { sh: 0 });
  },
  // Tinte de la luz general, en lineal
  tinte(c) { if (!this.viva) return; const k = this.k; if (this.cfg.estacion) { c[0] *= 1 - 0.2 * k; c[1] *= 1 + 0.02 * k; c[2] *= 1 - 0.09 * k; } const l = 0.6 + 0.4 * this.luz; for (let i = 0; i < 3; i++) c[i] *= l; },
  get niebla() { return this.viva && this.cfg.niebla ? this.cfg.niebla * Math.min(1, this.k + 0.2) : 0; },
  // ---- Dibujo ----
  // En el decorado: sombras sin dueño y el eco de tus propios pasos. Planas, sin contorno y muy por debajo de cualquier enemigo
  fondo(g, inside) {
    if (!this.viva || Game.mode === 'title') return; const e = this.ahora, p = Game.player, K = this.k; if (e && e.n === 'sombra' && this.cuerpo) { const u = e.t / e.d, x = e.x + e.dir * u * 190, d = Math.abs(x - p.x * A), a = this.env * 0.42 * clamp(d / 70, 0.15, 1), c = this.sil((Math.floor(e.t * 3) % 2) * 2); g.save(); g.globalAlpha = a; g.translate(Math.round(x), Math.round(e.y)); g.scale(e.dir * 1.25, 1.5 + Math.sin(e.t * 0.9) * 0.12); g.drawImage(c, -c.ox, -c.oy); g.restore(); }
    if (e && e.n === 'eco') { const q = this.paso[Math.min(this.paso.length - 1, e.i + Math.floor(e.t / 0.05))]; if (q && Math.hypot(q[0] - p.x, q[1] - p.y) > 14) { const c = Sprites.flat(q[2], '#8fa898'), x = Math.round(q[0] * A), y = Math.round(q[1] * A), a = this.env * 0.3, H = c.height; g.globalAlpha = a; for (let i = 0; i < H; i += 6) { const o = Math.round(Math.sin(i * 1.7 + Math.floor(e.t * 9)) * 2); if (Math.sin(i * 5.1 + Math.floor(e.t * 7)) > -0.55) g.drawImage(c, 0, i, c.width, 5, x - c.ox + o, y - c.oy + i, c.width, 5); } g.globalAlpha = 1; } }
    // la sombra del forastero, que a veces no es la suya
    for (const z of this.zonas) if (z.cerca > 0.35 && this.cuerpo && p.ground && !this.pelea) { const c = this.sil(Math.floor(this.t * 0.6 + z.s) % 4), x = p.x * A + Math.sin(this.t * 0.35 + z.s) * 34, y = p.y * A; g.save(); g.globalAlpha = 0.2 * K * (z.cerca - 0.35) / 0.65; g.translate(Math.round(x), Math.round(y)); g.scale(p.face * 1.05, 1.18); g.drawImage(c, -c.ox, -c.oy); g.restore(); break; }
    // humo que baja, da la vuelta y vuelve a entrar
    if (FX.keep > 0.3) for (const z of this.zonas) { if (z.tipo === 'reloj' || !inside(z.x, z.y, z.r + 30)) continue; const n = z.tipo === 'tanque' ? 3 : 6; for (let i = 0; i < n; i++) { const u = ((this.t * 0.07 * (this.aire < 0 ? -1 : 1) + i / n + z.s) % 1 + 1) % 1, a = -u * TAU * 0.8 + z.s, r = z.r * (0.75 - u * 0.62); g.globalAlpha = 0.16 * K * z.k * Math.sin(u * Math.PI); D(g, z.x + Math.cos(a) * r, z.y + Math.sin(a) * r * 0.6, 7 + u * 9, this.cfg.estacion ? '#46564e' : '#3c3352'); } g.globalAlpha = 1; }
  },
  sil(i) { return Sprites.flat(Sprites.get('hidle' + i + ',0', 1, g => Hero.draw(g, { a: 'idle', f: i, sway: 0 })), '#06080a'); },
  aireo(g, inside) { if (!this.viva) return; const n = this.motas.length * Math.min(1, FX.keep) * (0.5 + this.k * 0.5) | 0; for (let i = 0; i < n; i++) { const m = this.motas[i]; if (m.k === 1 || m.X === undefined) continue; R(g, m.X, m.Y, m.z > 0.9 ? 2 : 1, m.k === 2 ? 2 : 1, this.cfg.estacion ? (m.z > 0.8 ? '#9fb0a0' : '#5c6c62') : (m.z > 0.8 ? '#8d7ba0' : '#524a5c')); } },
  brillo(g) { if (!this.viva) return; for (const m of this.motas) if (m.k === 1 && m.X !== undefined && Math.sin(this.t * 1.9 + m.p * 3) > -0.5) { const f = Math.floor(this.t * 5 + m.p) % 7; R(g, m.X, m.Y, f ? 2 : 5, f === 3 ? 4 : 1, this.cfg.estacion ? '#d4e4c4' : PAL.violet[4]); } },
  // ---- Deformación de la imagen ----
  // Zonas para el sombreador: x, y, radio, fuerza. Las más cercanas al centro primero, tres como mucho
  grietas(cam, w, h) {
    const L = []; if (!this.nivel || VFX.calm || Game.mode !== 'play' && Game.mode !== 'talk') return L; const on = (x, y, r) => x + r > cam.x && x - r < cam.x + w && y + r > cam.y && y - r < cam.y + h; for (const o of this.ondas) { const u = o.t / o.s; if (on(o.x, o.y, o.r)) L.push([o.x, o.y, o.r * (0.6 + u * 0.7), o.k * (1 - u)]); }
    if (this.viva) for (const z of this.zonas) if (on(z.x, z.y, z.r)) { const b = Math.max(0, Math.sin(this.t * 0.45 + z.s)) ** 2; L.push([z.x, z.y, z.r, this.k * z.k * (0.12 + 0.3 * b + 0.45 * z.cerca) * (this.ahora && this.ahora.n === 'quieto' ? 0.3 : 1)]); }
    if (this.nivel > 1) for (const e of Game.enemies) if (L.length < 4 && !e.dead && !e.under && !e.asleep && KINDS[e.kind].ghost && on(e.x * A, e.y * A, 80)) L.push([e.x * A, (e.y - e.h / 2) * A, 74, 0.26]); return L.filter(q => q[3] > 0.02).sort((a, b) => b[3] - a[3]).slice(0, 4);
  },
  // Franja corrida, altura, grosor y trozos descolocados
  corte(h) { const e = this.ahora; if (!e || !this.viva || VFX.calm || e.n !== 'corte' && e.n !== 'rompe') return null; const f = Math.floor(e.t * 16); return e.n === 'corte' ? [this.env * this.k * 9 * e.dir, ((e.u * 0.7 + 0.12 + f * 0.017) % 1) * h, 9 + (f * 7 + e.s) % 16, 0] : [0, 0, 0, this.env * this.k]; },
  // Lo mismo sin tarjeta gráfica: tiras del propio lienzo
  plano(g, cam, w, h) {
    if (!this.nivel) return; const c = this.corte(h); if (c && c[0]) { const y = Math.max(0, Math.round(c[1] - c[2])), H = Math.min(h - y, Math.round(c[2] * 2)); for (let i = 0; i < H; i += 4) g.drawImage(artC, 0, y + i, w, Math.min(4, H - i), Math.round(c[0] * (0.6 + Math.sin(i * 1.3) * 0.5)), y + i, w, Math.min(4, H - i)); }
    if (c && c[3]) { const s = seeded(Math.floor(this.t * 14)); for (let i = 0; i < 7 * c[3]; i++) { const x = s() * w | 0, y = s() * h | 0; g.drawImage(artC, x, y, Math.min(60, w - x), Math.min(22, h - y), x + (s() - 0.5) * 18 | 0, y, Math.min(60, w - x), Math.min(22, h - y)); } }
    const q = this.grietas(cam, w, h)[0]; if (!q || Gfx.v.q < 1) return; const X = q[0] - cam.x, Y = q[1] - cam.y, r = q[2]; for (let i = -r; i < r; i += 4) { const y = Math.round(Y + i), k = 1 - Math.abs(i) / r, o = Math.round(Math.sin(y * 0.09 + this.t * 1.7) * k * q[3] * 6), W = Math.sqrt(r * r - i * i) * 0.8, x = Math.max(0, Math.round(X - W)), ww = Math.min(w - x, Math.round(W * 2)); if (o && ww > 4 && y >= 0 && y < h - 4) g.drawImage(artC, x, y, ww, 4, x + o, y, ww, 4); }
  },
  clear() { this.src = null; this.ondas = []; this.ahora = null; this.espera = vrnd(4, 9); this.cuerpo = null; this.lento = undefined; },
};
