// Puesta en escena de personajes, proyectiles y partículas: decide cómo se muestra cada sprite horneado
// (destello, estirado, contorno de aviso) según el estado del juego. No modifica ese estado.
const [armC, armG] = mkCanvas(200, 170), [armS, armSG] = mkCanvas(200, 170);
const CROSS = [[2, 0], [-2, 0], [0, 2], [0, -2]];

const Actors = {
  t: 0, v: { t: 0, land: 0 }, scarf: [],
  tick(dt, p) {
    this.t += dt; this.v.t = Game.time; this.v.land = Math.max(0, this.v.land - dt);
    for (const e of Game.enemies) if (e.sq > 0) e.sq -= dt;
    // Pañuelo: cadena de puntos arrastrada por el cuello
    const q = Hero.pose(p, this.v), ax = p.x * A + p.face * (Hero.lean(q) - 5), ay = p.y * A - 39 + Hero.lift(q), S = this.scarf, n = Math.min(dt, 0.033) * 60;
    while (S.length < 8) S.push({ x: ax - S.length * 5, y: ay, px: ax, py: ay });
    if (Math.hypot(S[0].x - ax, S[0].y - ay) > 160) for (const s of S) { s.x = s.px = ax; s.y = s.py = ay; }
    S[0].x = ax; S[0].y = ay;
    for (let i = 1; i < S.length; i++) {
      const s = S[i], vx = (s.x - s.px) * 0.86, vy = (s.y - s.py) * 0.86; s.px = s.x; s.py = s.y;
      s.x += (vx - p.face * 0.32 + Math.sin(this.t * 5 + i * 0.8) * 0.2) * n; s.y += (vy + 0.2 + Math.sin(this.t * 7 + i) * 0.26) * n;
    }
    for (let i = 1; i < S.length; i++) { const a = S[i - 1], b = S[i], d = Math.hypot(b.x - a.x, b.y - a.y) || 1; if (d > 5) { b.x = a.x + (b.x - a.x) / d * 5; b.y = a.y + (b.y - a.y) / d * 5; } }
  },

  // sq: estirado de impacto; sink: cuánto sigue enterrado; flat: silueta de un color
  put(c, x, y, { sq = 0, sink = 0, flat = null, alpha = 1 } = {}) {
    const { OX, OY, W, H } = Sprites, img = flat ? Sprites.flat(c, flat) : c; x = Math.round(x); y = Math.round(y); G.globalAlpha = alpha;
    if (sink) { const h = Math.max(0, OY - Math.round(sink)); if (h) G.drawImage(img, 0, 0, W, h, x - OX, y - h, W, h); }
    else if (sq) { const w = Math.round(W * (1 + sq)), h = Math.round(H * (1 - sq)); G.drawImage(img, x - Math.round(OX * w / W), y - Math.round(OY * h / H), w, h); }
    else G.drawImage(img, x - OX, y - OY);
    G.globalAlpha = 1;
  },

  player(p) {
    const q = Hero.pose(p, this.v), body = Sprites.get('h' + q.a + q.f + ',' + q.sway, p.face, g => Hero.draw(g, q)), x = p.x * A, y = p.y * A;
    if (p.dashT > 0) for (let i = 3; i > 0; i--) this.put(body, x - p.vx * A * i * 0.02, y - p.vy * A * i * 0.02, { flat: i === 1 ? PAL.crimson[3] : PAL.crimson[1], alpha: 0.75 - i * 0.18 });
    if (p.inv > 0 && p.inv < 0.55 && p.hurtT <= 0 && p.dashT <= 0 && Math.floor(p.inv * 22) % 2) return;
    if (!p.dead) for (const [w, c, up] of [[7, PAL.ink, 0], [5, PAL.crimson[2], 0], [3, PAL.crimson[4], 1]]) for (let i = 1; i < this.scarf.length; i++) { const a = this.scarf[i - 1], b = this.scarf[i]; L(G, a.x, a.y - up, b.x, b.y - up, Math.max(1, w - Math.floor(i * 0.35)), c); }
    const sq = this.v.land > 0 ? 0.1 : p.hurtT > 0.12 ? 0.12 : 0, flash = p.flash > 0 ? PAL.bone[4] : null;
    if (flash) for (const [a, b] of CROSS) this.put(body, x + a, y + b, { flat: PAL.ink, sq });
    this.put(body, x, y, { sq, flat: flash });
    if (p.dead || p.spin > 0) { p.hand = null; return; }
    // Brazos y arma en vivo, con su propio contorno
    armG.setTransform(1, 0, 0, 1, 0, 0); armG.clearRect(0, 0, 200, 170); armG.translate(100, 130);
    const h = Hero.arms(armG, p, this.v, q); p.hand = { x: p.x + h.gx * p.face / A, y: p.y + h.gy / A };
    armSG.globalCompositeOperation = 'source-over'; armSG.clearRect(0, 0, 200, 170); armSG.drawImage(armC, 0, 0); armSG.globalCompositeOperation = 'source-in'; armSG.fillStyle = PAL.ink; armSG.fillRect(0, 0, 200, 170);
    G.save(); G.translate(Math.round(x), Math.round(y)); if (p.face < 0) G.scale(-1, 1);
    for (const [a, b] of CROSS) G.drawImage(armS, a / 2 - 100, b / 2 - 130); G.drawImage(armC, -100, -130);
    if (p.whipT > 0) { // media luna del culatazo
      const k = 1 - p.whipT / 0.13, r = 46, a1 = -1.6 + k * 2.5, a0 = a1 - 1.5, arc = m => { const u = [], n = 8; for (let i = 0; i <= n; i++) { const a = a0 + (a1 - a0) * i / n; u.push(6 + Math.cos(a) * (r + m), -32 + Math.sin(a) * (r + m)); } for (let i = n; i >= 0; i--) { const a = a0 + (a1 - a0) * i / n, d = r - i * 1.8 - m; u.push(6 + Math.cos(a) * d, -32 + Math.sin(a) * d); } return u; };
      P(G, PAL.ink, arc(3)); P(G, p.whipOpen ? PAL.ember[3] : PAL.bone[4], arc(0));
    }
    G.restore();
  },

  enemy(e) {
    const t = Game.time, stun = e.stun > 0.2, tell = ['windup', 'slamUp', 'chargeUp'].includes(e.st) && e.stun <= 0, [key, fn] = Foes.frame(e, t);
    const c = Sprites.get(key, e.dir, fn, tell ? { line: PAL.crimson[4] } : {}), x = e.x * A + (stun ? Math.round(Math.sin(t * 60)) : 0), y = e.y * A, top = y - e.h * A;
    if (e.st === 'aim' && e.stun <= 0) this.aimLine(e, x, y - 36);
    const o = { sq: e.sq > 0 ? (e.kind === 'brute' ? 0.05 : 0.13) : 0, sink: e.rising > 0 ? e.rising / 0.75 * e.h * A : 0 }, flash = e.flash > 0;
    if (flash) for (const [a, b] of CROSS) this.put(c, x + a, y + b, { ...o, flat: PAL.ink });
    this.put(c, x, y, { ...o, flat: flash ? PAL.bone[4] : tell && Math.floor(e.t * 16) % 4 === 0 ? PAL.crimson[4] : null });
    if (e.kind === 'brute' && !(e.rising > 0)) this.furnace(e, x, top, tell, t);
    if (tell) { const ty = top - (e.kind === 'brute' ? 38 : 42); P(G, PAL.ink, [x - 7, ty - 2, x + 7, ty - 2, x + 5, ty + 17, x + 5, ty + 27, x - 5, ty + 27, x - 5, ty + 17]); P(G, PAL.crimson[4], [x - 4, ty, x + 4, ty, x + 2, ty + 15, x - 2, ty + 15]); R(G, x - 2, ty + 19, 4, 5, PAL.crimson[4]); }
    if (stun) for (let i = 0; i < 3; i++) { const a = t * 6 + i * 2.1, px = x + Math.cos(a) * 19, py = top - 16 + Math.sin(a) * 6; star(G, PAL.ink, px, py, 3, 8, 5, 1); star(G, PAL.ember[3], px, py, 2, 5, 5, 1); }
  },
  aimLine(e, x, y) { // violeta mientras apunta, blanca y gruesa al fijarse
    const ca = Math.cos(e.aim), sa = Math.sin(e.aim), lock = e.t > 0.5, n = lock ? 6 : 4, end = World.ray(e.x, e.y - 18, ca, sa, 320).d * A;
    for (let d = 44; d < end; d += lock ? 9 : 15) { const px = x + ca * d, py = y + sa * d; L(G, px, py, px + ca * n, py + sa * n, lock ? 4 : 3, PAL.ink); L(G, px, py, px + ca * n, py + sa * n, lock ? 2 : 1, lock ? '#ffffff' : PAL.violet[4]); }
  },
  furnace(e, x, top, tell, t) { // humo de las chimeneas y barra de vida
    for (let i = 0; i < 4; i++) { const u = (t * 0.9 + i / 4) % 1; D(G, x - e.dir * (14 + u * 12) + Math.sin(u * 7 + i) * 4, top - 8 - u * 38, 3 + u * 5 * (1 - u * 0.6), e.exposed ? PAL.earth[3] : PAL.earth[1]); }
    const y = top - 32 - (tell ? 22 : 0); R(G, x - 31, y - 2, 62, 8, PAL.ink); R(G, x - 29, y, 58, 4, PAL.crimson[0]); R(G, x - 29, y, Math.ceil(58 * Math.max(0, e.hp) / KINDS.brute.hp), 4, e.exposed ? PAL.ember[3] : PAL.bone[2]);
  },

  shots() {
    const f = Math.floor(this.t * 20) % 3;
    for (const b of Game.shots) {
      const x = b.x * A, y = b.y * A;
      if (b.wave) { const s = Math.sign(b.vx); for (const [k, c] of [[3, PAL.ink], [0, PAL.sand[2]], [-4, PAL.sand[4]]]) P(G, c, [x - s * (22 + k), y + 10, x - s * 12, y - 6 - k, x - s * 5, y + 1, x + s * 2, y - 20 - k - f * 2, x + s * 7, y - 4, x + s * (13 + k), y - 10 - f, x + s * (18 + k), y + 10]); continue; }
      const a = Math.atan2(b.vy, b.vx), C = b.mine ? [PAL.ember[2], PAL.ember[3]] : [PAL.violet[2], PAL.violet[4]];
      P(G, PAL.ink, spin([10, 0, 4, -8, -26 - f * 4, 0, 4, 8], a, x, y)); D(G, x, y, 8, PAL.ink); P(G, C[0], spin([4, -5, -21 - f * 4, 0, 4, 5], a, x, y)); D(G, x, y, 6, C[1]); D(G, x, y, 3, '#ffffff');
    }
  },
  souls() { // fuegos fatuos: curan al recogerlos
    for (const s of Game.souls) {
      if (s.t < 2 && Math.floor(s.t * 10) % 2) continue; const x = s.x * A, y = s.y * A, f = Math.floor(this.t * 12 + s.x) % 3;
      P(G, PAL.ink, [x - 7, y + 1, x - 4, y - 6, x - 1 + f, y - 16, x + 4, y - 7, x + 7, y + 1, x + 3, y + 7, x - 3, y + 7]); P(G, PAL.ember[3], [x - 5, y + 1, x - 2, y - 5, x + f, y - 12, x + 3, y - 5, x + 5, y + 1, x + 2, y + 5, x - 2, y + 5]);
      D(G, x, y + 1, 3, PAL.ember[4]); R(G, x - 2, y, 1, 2, PAL.ink); R(G, x + 1, y, 1, 2, PAL.ink);
    }
  },
  particles() {
    for (const l of FX.lines) { // trazo de bala que se afila hacia el blanco
      const k = l.life / l.max, a = Math.atan2(l.y1 - l.y0, l.x1 - l.x0), n = Math.hypot(l.x1 - l.x0, l.y1 - l.y0) * A, w = (l.w > 1 ? 4 : 2) * k + 0.6, s = n * (1 - k) * 0.6, q = (...p) => spin(p, a, l.x0 * A, l.y0 * A);
      P(G, PAL.ink, q(s, -w - 1, n, -1.4, n, 1.4, s, w + 1)); P(G, l.col, q(s, -w, n, -0.6, n, 0.6, s, w));
    }
    for (const p of FX.parts) {
      const x = p.x * A, y = p.y * A;
      if (p.casing) { const a = p.vy ? p.life * 22 : 0, c = Math.cos(a) * 4, s = Math.sin(a) * 4; L(G, x - c, y - 3 - s, x + c, y - 3 + s, 5, PAL.ink); L(G, x - c, y - 3 - s, x + c, y - 3 + s, 3, p.life < 1 ? PAL.wood[3] : PAL.sand[3]); R(G, x + c, y - 4 + s, 2, 2, PAL.ember[4]); continue; }
      const s = Math.max(1, p.size * 1.5 * Math.min(1, p.life / p.max * 1.8)), v = Math.hypot(p.vx, p.vy);
      if (v > 90 && s > 1.5) L(G, x, y, x - p.vx / v * s * 2, y - p.vy / v * s * 2, Math.max(1, s - 1), p.col); R(G, x - s / 2, y - s / 2, s, s, p.col);
    }
  },
};
