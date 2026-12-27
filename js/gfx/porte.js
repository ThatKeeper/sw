// PORTE. El cuerpo entero responde: se echa adelante al arrancar y atrás al frenar, encaja las caídas, se estira al saltar, y lo que cuelga
// de él (sombrero, correas, las armas a la espalda) llega un poco más tarde. Los cuadros son los de siempre: aquí se inclinan por franjas,
// a saltos de un píxel, y encima se colocan los brazos que ya apuntaban en vivo. No cambia por dónde se te puede dar.
const Porte = {
  l: 0, lv: 0, q: 0, qv: 0, hx: 0, hv: 0, hy: 0, hyv: 0, c: 0, cv: 0, slow: 0, vy: 0, lastX: 0, was: true, sale: 0, gun: '', cans: {}, on: true,
  // Cómo se planta con cada arma: [echado adelante, hombros más bajos, cuánto lo mueve el retroceso]
  ARMA: { revolver: [0, 0, 1], carabina: [1, 1, 1.4], recortada: [2, 2, 3.4], fusil: [-1, 1, 4] },
  VALE: new Set(['idle', 'run', 'air', 'land', 'dash', 'hurt']),
  muelle(v, x, to, f, z, dt) { this[v] += ((to - this[x]) * f - this[v] * z) * dt; this[x] += this[v] * dt; },
  tick(dt, p) {
    if (!dt) return; dt = Math.min(dt, 0.033); if (Math.abs(p.x - this.lastX) > 90) { this.l = this.lv = this.q = this.qv = this.hx = this.hv = this.hy = this.hyv = this.c = this.cv = 0; this.slow = p.vx; } this.lastX = p.x;
    this.slow += (p.vx - this.slow) * Math.min(1, dt * 7); const W = this.ARMA[p.gun.kind] || this.ARMA.revolver, acc = clamp((p.vx - this.slow) * 0.045, -7, 7), air = p.ground ? 0 : clamp(p.vx * 0.012, -4, 4), kick = -Math.sign(Math.cos(p.aim || 0) || 1) * (p.kick || 0) * W[2]; let to = acc + air + kick + p.face * (p.ground && Math.abs(p.vx) < 30 ? W[0] : 0); if (p.agarre) to = -p.agarre * 5; if (p.pesado > 0) to = p.face * 6;
    this.muelle('lv', 'l', to, 260, 24, dt);
    if (p.ground && !this.was) this.qv += clamp(this.vy / 620, 0.1, 1) * 3.6; if (!p.ground && this.was && p.vy < -120) this.qv -= 1.9; if (p.dashT > 0 && !this.dash) this.qv += 1.2; this.dash = p.dashT > 0; this.was = p.ground; this.vy = p.vy;
    this.muelle('qv', 'q', p.pesado > 0 ? 0.12 : p.drinking ? 0.02 : 0, 420, 26, dt); this.q = clamp(this.q, -0.12, 0.2);
    this.muelle('hv', 'hx', clamp(-(p.vx - this.slow) * 0.022, -3, 3), 300, 15, dt); this.muelle('hyv', 'hy', clamp((p.vy - 120) * 0.007, -1, 4), 240, 15, dt); this.muelle('cv', 'c', clamp(-p.vx * 0.0024, -0.8, 0.8) + (p.ground ? 0 : clamp(-p.vy * 0.0012, -0.6, 0.6)) * p.face, 130, 8, dt);
    if (p.gun.kind !== this.gun) { this.gun = p.gun.kind; this.sale = 0.2; } this.sale = Math.max(0, this.sale - dt);
  },
  get vivo() { return this.on && !VFX.calm; },
  // El cuerpo: franjas de cuatro píxeles, cada una corrida según su altura; la del sombrero, con vida propia
  put(c, x, y, o, q) {
    o = { ...o, sq: 0 }; const l = this.l, sq = this.q; if (!this.vivo || !this.VALE.has(q.a) || Math.abs(l) < 0.6 && Math.abs(sq) < 0.012 && Math.abs(this.hx) < 0.6 && Math.abs(this.hy) < 0.6) return Actors.put(c, x, y, o);
    const img = o.flat ? Sprites.flat(c, o.flat) : c, W = c.width, OX = c.ox, OY = c.oy, k = 1 - sq, w = Math.round(W * (1 + sq * 0.8)), ox = Math.round(OX * w / W); x = Math.round(x); y = Math.round(y); const hat = OY - 48 + Math.round(Hero.lift(q)), hy = Math.round(this.hy), hx = Math.round(this.hx);
    let low = y + Math.round((c.height - OY) * k); for (let b = c.height; b > 0;) { const top = b > hat ? Math.max(hat, b - 4) : Math.max(0, b - 40), h = b - top, up = Math.max(0, OY - (b + top) / 2), Y = y - Math.round((OY - top) * k), sombrero = b <= hat, s = Math.round(l * Math.pow(Math.min(up, 48) / 48, 1.3)) + (sombrero ? hx : 0), yy = sombrero ? Y - hy : Y; G.drawImage(img, 0, top, W, h, x - ox + s, yy, w, Math.max(1, low - yy)); low = Y; b = top; }
  },
  // Por dónde van los hombros, para que brazos y arma no se queden atrás. Y el arma recién sacada sube desde la cadera
  hombro(q) { return this.vivo && this.VALE.has(q.a) ? [Math.round(this.l * 0.68), Math.round(this.q * 35)] : [0, 0]; },
  brazos(g, p, q) { const [x, y] = this.hombro(q); g.translate(x * p.face, y); // el lienzo ya viene mirando a donde mira él
    if (this.sale > 0 && p.gun.kind !== 'revolver' && this.vivo) { const k = this.sale / 0.2, u = k * k; g.translate(4, -35); g.rotate(u * 1.5); g.translate(-4, 35 + u * 7); } return [x, y]; },
  // Lo que se lleva a la espalda y a la cintura
  arma(k) { if (this.cans[k]) return this.cans[k]; const [a, ag] = mkCanvas(90, 40), [b, bg] = mkCanvas(90, 40), q = (...v) => v.map((n, i) => n + (i & 1 ? 18 : 34)), gun = {}; Hero[k](ag, gun, q, 0, 0, 0, 34, 18); bg.drawImage(a, 0, 0); bg.globalCompositeOperation = 'source-in'; R(bg, 0, 0, 90, 40, PAL.ink); const [c, g] = mkCanvas(90, 40); for (const [i, j] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) g.drawImage(b, i, j); g.drawImage(a, 0, 0); return this.cans[k] = c; },
  detras(p, q, x, y) {
    if (p.dead || p.spin > 0 || !this.VALE.has(q.a)) return; const [sx, sy] = this.hombro(q), back = Object.keys(p.guns).filter(k => k !== p.gun.kind && k !== 'revolver').slice(0, 2), f = p.face; back.forEach((k, i) => { G.save(); G.translate(Math.round(x) + sx - f * (7 + i * 3) + Hero.lean(q) * f * 0.6, Math.round(y) - 30 + sy + Hero.lift(q)); G.scale(f, 1); G.rotate(-2.05 + i * 0.32 + this.c * f * 0.35); G.drawImage(this.arma(k), -34, -18); G.restore(); });
  },
  correas(p, q, x, y) {
    if (p.dead || p.spin > 0 || !this.VALE.has(q.a) || !this.vivo) return; const f = p.face, by = Math.round(y) - 21 + Math.round(Hero.lift(q) * 0.7); for (const [dx, n, k, col] of [[-7, 9, 1, PAL.wood[4]], [-3, 6, 1.35, PAL.wood[3]]]) { const a = this.c * k * 1.4 + Math.sin(Render.t * 3 + dx) * 0.05, X = Math.round(x) + dx * f, ex = X + Math.sin(a) * n, ey = by + Math.cos(a) * n; L(G, X, by, ex, ey, 3, PAL.ink); L(G, X, by, ex, ey, 1, col); R(G, Math.round(ex) - 1, Math.round(ey) - 1, 2, 2, PAL.sand[4]); }
    if (p.agarre) { const s = p.agarre, hx = Math.round((p.x + s * (p.w / 2 + 1)) * A), hy = Math.round(y) - 46; limb(G, PAL.ink, x + s * 3, y - 36, 9, hx, hy, 7); limb(G, PAL.crimson[2], x + s * 3, y - 36, 6, hx, hy, 4); D(G, hx, hy, 4, PAL.ink); D(G, hx, hy, 3, PAL.skin[2]); } // la mano en la pared
  },
};
// Colgado de una pared el cuerpo se recoge; encajando un porrazo se queda clavado
{ const base = Hero.pose; Hero.pose = function (p, v) { if (!p.dead && !(p.hurtT > 0)) { if (p.agarre) return { a: 'air', f: 1, sway: 0 }; if (p.pesado > 0 && p.ground) return { a: 'land', f: 0, sway: 0 }; } return base.call(this, p, v); }; }
