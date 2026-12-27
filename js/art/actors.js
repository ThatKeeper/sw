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
    Porte.tick(dt, p); const q = Hero.pose(p, this.v), ax = p.x * A + p.face * (Hero.lean(q) - 5), ay = p.y * A - 39 + Hero.lift(q), S = this.scarf, n = Math.min(dt, 0.033) * 60;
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
    const OX = c.ox, OY = c.oy, W = c.width, H = c.height, img = flat ? Sprites.flat(c, flat) : c; x = Math.round(x); y = Math.round(y); G.globalAlpha = alpha;
    if (sink) { const h = Math.max(0, OY - Math.round(sink)); if (h) G.drawImage(img, 0, 0, W, h, x - OX, y - h, W, h); }
    else if (sq) { const w = Math.round(W * (1 + sq)), h = Math.round(H * (1 - sq)); G.drawImage(img, x - Math.round(OX * w / W), y - Math.round(OY * h / H), w, h); }
    else G.drawImage(img, x - OX, y - OY);
    G.globalAlpha = 1;
  },

  player(p) {
    const q = Hero.pose(p, this.v), body = Sprites.get('h' + q.a + q.f + ',' + q.sway, p.face, g => Hero.draw(g, q)), x = p.x * A, y = p.y * A;
    if (p.rope && p.rope.t > 0) { p.rope.t -= Render.dt || 0; this.ropeLine(x + p.face * 8, y - 34, p.rope.x * A, p.rope.y * A, this.t); }
    Estelas.player(p, body);
    if (p.inv > 0 && p.inv < 0.55 && p.hurtT <= 0 && p.dashT <= 0 && Math.floor(p.inv * 22) % 2) return;
    if (!p.dead) for (const [w, c, up] of [[7, PAL.ink, 0], [5, Panuelos.tones[0], 0], [3, Panuelos.tones[1], 1]]) for (let i = 1; i < this.scarf.length; i++) { const a = this.scarf[i - 1], b = this.scarf[i]; L(G, a.x, a.y - up, b.x, b.y - up, Math.max(1, w - Math.floor(i * 0.35)), c); }
    Porte.detras(p, q, x, y); const sq = this.v.land > 0 ? 0.1 : p.hurtT > 0.12 ? 0.12 : 0, flash = p.flash > 0 ? PAL.bone[4] : null;
    if (flash) for (const [a, b] of CROSS) Porte.put(body, x + a, y + b, { flat: PAL.ink, sq }, q);
    Porte.put(body, x, y, { sq, flat: flash }, q); Porte.correas(p, q, x, y); Impacto.pose(body, x, y, { sq }, p); Anomalias.huella(body);
    if (p.dead || p.spin > 0) { p.hand = null; return; }
    // Brazos y arma en vivo, con su propio contorno
    armG.setTransform(1, 0, 0, 1, 0, 0); armG.clearRect(0, 0, 200, 170); armG.translate(100, 130);
    const h = Hero.arms(armG, p, this.v, q); p.hand = { x: p.x + h.gx * p.face / A, y: p.y + h.gy / A };
    armSG.globalCompositeOperation = 'source-over'; armSG.clearRect(0, 0, 200, 170); armSG.drawImage(armC, 0, 0); armSG.globalCompositeOperation = 'source-in'; armSG.fillStyle = PAL.ink; armSG.fillRect(0, 0, 200, 170);
    G.save(); G.translate(Math.round(x), Math.round(y)); if (p.face < 0) G.scale(-1, 1); Porte.brazos(G, p, q);
    for (const [a, b] of CROSS) G.drawImage(armS, a / 2 - 100, b / 2 - 130); G.drawImage(armC, -100, -130);
    if (p.whipT > 0) { // media luna del culatazo
      const k = Math.max(0, 1 - p.whipT / 0.13), r = p.ram > 0 ? 54 : 46; if (p.whipDown) { G.translate(-30, -22); G.rotate(Math.PI / 2); } const a1 = -1.6 + k * 2.5, a0 = a1 - 1.5, arc = m => { const u = [], n = 8; for (let i = 0; i <= n; i++) { const a = a0 + (a1 - a0) * i / n; u.push(6 + Math.cos(a) * (r + m), -32 + Math.sin(a) * (r + m)); } for (let i = n; i >= 0; i--) { const a = a0 + (a1 - a0) * i / n, d = r - i * 1.8 - m; u.push(6 + Math.cos(a) * d, -32 + Math.sin(a) * d); } return u; };
      P(G, PAL.ink, arc(3)); P(G, p.whipOpen || p.ram > 0 ? PAL.ember[3] : PAL.bone[4], arc(0));
    }
    G.restore();
  },

  enemy(e) {
    const t = Game.time, stun = e.stun > 0.2, tell = (TELLS.has(e.st) || e.st === 'tollUp' || e.st === 'dropUp' || e.st === 'burst') && e.stun <= 0, broken = e.broken > 0, K = KINDS[e.kind]; if (e.under && e.st !== 'burst') return; const [key, fn, opt = {}] = Foes.frame(e, t);
    const c = Sprites.get(key, e.dir, fn, tell ? { ...opt, line: PAL.crimson[4] } : e.trait ? { ...opt, line: RASGOS[e.trait].col } : e.plus && e.phase > 1 ? { ...opt, rim: PAL.crimson[4] } : opt), x = e.x * A + (stun ? Math.round(Math.sin(t * 60)) : 0), y = e.y * A, top = y - e.h * A;
    if (e.aim !== undefined && (e.st === 'aim' || e.st === 'lassoUp' || e.kind === 'cuervo' && e.st === 'castUp') && e.stun <= 0) this.aimLine(e, x, y - 36);
    if (e.st === 'lasso') { const a = e.aim, r = e.rope || 0; this.ropeLine(x, y - 36, e.caught ? Game.player.x * A : x + Math.cos(a) * r * A, e.caught ? Game.player.y * A - 26 : y - 36 + Math.sin(a) * r * A, t); }
    if (e.ball) { const bx = e.ball.x * A, by = e.ball.y * A, hx = x + e.dir * 10, hy = e.kind === 'custodio' ? y - 68 : y - 30; for (let i = 1; i < 12; i++) O(G, hx + (bx - hx) * i / 12, hy + (by - hy) * i / 12, 3, i % 2 ? PAL.steel[3] : PAL.steel[1], 0, TAU, 2); D(G, bx, by, 14, PAL.ink); if (e.kind === 'custodio') { D(G, bx, by, 12, PAL.sand[2]); D(G, bx, by, 7, PAL.ember[3]); D(G, bx, by, 3, PAL.ember[4]); } else { D(G, bx, by, 12, PAL.steel[1]); D(G, bx - 2, by - 3, 7, PAL.steel[2]); D(G, bx - 4, by - 5, 2, PAL.steel[4]); } }
    if (e.kind === 'horror' && e.st === 'slamUp') { const X = e.tx * A, k = clamp(e.t / 0.62, 0, 1); for (let i = -4; i <= 4; i++) R(G, X + i * 15 - 5, y - 3, 10, 3, k > 0.58 ? '#ffffff' : PAL.crimson[4]); const top2 = y - 190 + (k > 0.8 ? (k - 0.8) * 5 * 150 : 0); limb(G, PAL.ink, x + Math.sign(X - x) * 40, y - 90, 26, X, top2, 18); limb(G, PAL.violet[0], x + Math.sign(X - x) * 40, y - 90, 20, X, top2, 13); D(G, X, top2, 16, PAL.ink); D(G, X, top2, 13, PAL.violet[1]); for (let i = -1; i < 2; i++) L(G, X + i * 8, top2 + 6, X + i * 11, top2 + 20, 4, PAL.bone[2]); }
    const o = { sq: e.sq > 0 ? (K.heavy ? 0.05 : 0.13) : 0, sink: e.rising > 0 ? e.rising / 0.75 * e.h * A : 0 }, flash = e.flash > 0;
    Estelas.enemy(e, c); if (flash) for (const [a, b] of CROSS) this.put(c, x + a, y + b, { ...o, flat: PAL.ink });
    this.put(c, x, y, { ...o, flat: flash ? PAL.bone[4] : tell && Math.floor(e.t * 16) % 4 === 0 ? PAL.crimson[4] : null }); Impacto.pose(c, x, y, o, e);
    if (e.kind === 'brute' && !(e.rising > 0) && !broken) this.furnace(e, x, top, tell, t);
    if (Game.camp && !K.boss && (K.heavy || e.tag) && e.kind !== 'brute' && e.hp < e.maxHp) this.bar(e, x, top - 22 - (tell ? 26 : 0));
    if (broken) { this.bow(x, top, e.broken); return; }
    if (tell) { const ty = top - (e.kind === 'brute' ? 38 : 42); P(G, PAL.ink, [x - 7, ty - 2, x + 7, ty - 2, x + 5, ty + 17, x + 5, ty + 27, x - 5, ty + 27, x - 5, ty + 17]); P(G, PAL.crimson[4], [x - 4, ty, x + 4, ty, x + 2, ty + 15, x - 2, ty + 15]); R(G, x - 2, ty + 19, 4, 5, PAL.crimson[4]); }
    if (stun) for (let i = 0; i < 3; i++) { const a = t * 6 + i * 2.1, px = x + Math.cos(a) * 19, py = top - 16 + Math.sin(a) * 6; star(G, PAL.ink, px, py, 3, 8, 5, 1); star(G, PAL.ember[3], px, py, 2, 5, 5, 1); }
  },
  aimLine(e, x, y) { // violeta mientras apunta, blanca y gruesa al fijarse
    const ca = Math.cos(e.aim), sa = Math.sin(e.aim), lock = e.t > (e.mv ? e.mv.tell - 0.14 : { bandit: 0.42, pistolero: 0.3, hunter: 0.42, cuervo: 0.45 }[e.kind] ?? 0.5), n = lock ? 6 : 4, end = World.ray(e.x, e.y - 18, ca, sa, 320).d * A;
    for (let d = 44; d < end; d += lock ? 9 : 15) { const px = x + ca * d, py = y + sa * d; L(G, px, py, px + ca * n, py + sa * n, lock ? 4 : 3, PAL.ink); L(G, px, py, px + ca * n, py + sa * n, lock ? 2 : 1, lock ? '#ffffff' : PAL.violet[4]); }
  },
  furnace(e, x, top, tell, t) { // humo de las chimeneas y barra de vida
    for (let i = 0; i < 4; i++) { const u = (t * 0.9 + i / 4) % 1; D(G, x - e.dir * (14 + u * 12) + Math.sin(u * 7 + i) * 4, top - 8 - u * 38, 3 + u * 5 * (1 - u * 0.6), e.exposed ? PAL.earth[3] : PAL.earth[1]); }
    const y = top - 32 - (tell ? 22 : 0); R(G, x - 31, y - 2, 62, 8, PAL.ink); R(G, x - 29, y, 58, 4, PAL.crimson[0]); R(G, x - 29, y, Math.ceil(58 * Math.max(0, e.hp) / e.maxHp), 4, e.exposed ? PAL.ember[3] : PAL.bone[2]);
  },

  bar(e, x, y) { R(G, x - 27, y - 2, 54, 8, PAL.ink); R(G, x - 25, y, 50, 4, PAL.crimson[0]); R(G, x - 25, y, Math.ceil(50 * clamp(e.hp / e.maxHp, 0, 1)), 4, e.tag ? PAL.ember[3] : PAL.bone[2]); if (e.tag) for (const s of [-30, 30]) star(G, PAL.ember[3], x + s, y + 2, 2, 5, 4, 1); },
  bow(x, top, left) { // rendido: la calavera cuenta el tiempo y F remata
    const y = top - 24, near = Math.abs(Game.player.x * A - x) < 92; O(G, x, y, 17, PAL.ink, 0, TAU, 5); O(G, x, y, 17, PAL.crimson[4], -1.57, -1.57 + TAU * clamp(left / CFG.exec.time, 0, 1), 3); D(G, x, y, 12, PAL.ink); if (near) { R(G, x - 4, y - 7, 3, 14, '#ffffff'); R(G, x - 4, y - 7, 9, 3, '#ffffff'); R(G, x - 4, y - 1, 7, 3, '#ffffff'); } else { D(G, x, y - 2, 6, PAL.bone[3]); R(G, x - 3, y + 3, 7, 4, PAL.bone[3]); R(G, x - 4, y - 3, 3, 3, PAL.ink); R(G, x + 2, y - 3, 3, 3, PAL.ink); }
  },
  ropeLine(x0, y0, x1, y1, t) { const d = Math.hypot(x1 - x0, y1 - y0), n = Math.max(2, d / 8 | 0), px = -(y1 - y0) / (d || 1), py = (x1 - x0) / (d || 1); let a = x0, b = y0; for (const [w, c] of [[5, PAL.ink], [3, PAL.sand[3]]]) { a = x0; b = y0; for (let i = 1; i <= n; i++) { const u = i / n, s = Math.sin(u * 9 + t * 30) * 4 * (1 - u), nx = x0 + (x1 - x0) * u + px * s, ny = y0 + (y1 - y0) * u + py * s; L(G, a, b, nx, ny, w, c); a = nx; b = ny; } } O(G, x1, y1, 9, PAL.ink, 0, TAU, 4); O(G, x1, y1, 9, PAL.sand[4], 0, TAU, 2); },
  marks(t) { // blancos del Ojo Muerto
    if (!Eye.on && !Eye.firing) return; const cross = (x, y, c, r) => { for (const [a, b] of [[1, 1], [1, -1]]) { L(G, x - a * r, y - b * r, x + a * r, y + b * r, 5, PAL.ink); L(G, x - a * r, y - b * r, x + a * r, y + b * r, 2, c); } };
    Eye.marks.forEach((m, i) => { const s = Eye.spot(m); cross(s.x * A + (i % 3 - 1) * 5, s.y * A + (i % 2) * 5, PAL.crimson[4], 6); }); if (Eye.firing) return; const u = Eye.under(Game.mouse()); if (u) { const s = Eye.spot(u); O(G, s.x * A, s.y * A, 13 + Math.sin(t * 14) * 2, PAL.ink, 0, TAU, 4); O(G, s.x * A, s.y * A, 13 + Math.sin(t * 14) * 2, u.head ? PAL.ember[4] : PAL.crimson[4], 0, TAU, 2); }
  },
  steed(b, x, y, t) { // caballo de la cuadra: ceniza y brida azul. Se salta
    const s = Math.sign(b.vx), q = (...p) => { for (let i = 0; i < p.length; i += 2) { p[i] = x + p[i] * s * 1.25; p[i + 1] = y + 8 + p[i + 1] * 1.25; } return p; };
    for (const [o, c, w] of [[2, PAL.ink, 4], [0, '#4c5878', 0]]) { P(G, c, q(-26, -36 - o, 14, -38 - o, 26, -54 - o, 33, -53 - o, 45 + o, -43, 42 + o, -37, 31, -41, 22, -22, -20, -19 + o, -28 - o, -26)); for (let i = 0; i < 4; i++) { const p = t * 17 + [0, 1.4, 3.4, 4.8][i], a = [-20, -14, 12, 18][i], k = Math.sin(p) * 15, u = Math.max(0, Math.cos(p)) * 7, [x0, y0, x1, y1] = q(a, -22, a + k, -u); limb(G, c, x0, y0, 8 + w, x1, y1, 4 + w); } }
    P(G, '#738c98', q(-24, -35, 14, -37, 20, -31, -20, -30)); P(G, '#a9b9cc', q(12, -38, 24, -55, 21, -40, 10, -31, 2, -36)); const [ex, ey] = q(34, -47); R(G, ex, ey, 3, 3, '#ffffff'); for (let i = 0; i < 3; i++) { const [a, c] = q(-34 - i * 12, -26 - i * 5 + Math.sin(t * 9 + i) * 4); D(G, a, c, 7 - i * 2, i ? '#22304f' : '#4c5878'); }
  },
  special(b, x, y, t) { // peligros y proyectiles de la campaña; devuelve false si es una bala corriente
    const E = PAL.ember, S = PAL.steel;
    switch (b.kind) {
      case 'pillar': { if (b.wait > 0) { const k = Math.min(1, b.wait / 0.6); for (let i = 0; i < 9; i++) R(G, x - 26 + i * 6, y - 3, 4, 2, i % 2 ? E[3] : E[4]); for (const s of [-1, 1]) for (let j = 0; j < 150; j += 14) R(G, x + s * (10 + k * 22), y - j - 8, 2, 7, E[2]); } else { const w = 24 * Math.min(1, b.life * 8); R(G, x - w - 4, y - 310, w * 2 + 8, 310, E[1]); R(G, x - w, y - 310, w * 2, 310, E[3]); R(G, x - w * 0.55, y - 310, w * 1.1, 310, '#ffffff'); star(G, E[4], x, y - 3, 14, 34, 11, Math.floor(t * 20) % 3); } return true; }
      case 'spike': { if (b.wait > 0) { if (b.wait < 0.35) for (let i = 0; i < 4; i++) R(G, x - 14 + i * 8, y - 3 - Math.floor(t * 24 + i) % 3 * 2, 4, 3, PAL.violet[3]); } else { const h = Math.min(1, (0.37 - b.life + 0.06) * 14, b.life * 9) * 60; P(G, PAL.ink, [x - 19, y + 2, x - 11, y - h * 0.7, x - 6, y - 4, x + 2, y - h - 5, x + 10, y - 6, x + 15, y - h * 0.6, x + 20, y + 2]); P(G, PAL.violet[2], [x - 16, y + 1, x - 11, y - h * 0.62, x - 5, y, x + 2, y - h, x + 9, y, x + 15, y - h * 0.5, x + 17, y + 1]); L(G, x + 2, y - h, x + 5, y - 3, 2, PAL.violet[4]); } return true; }
      case 'dyn': { const a = t * 11 * Math.sign(b.vx || 1); P(G, PAL.ink, spin([-13, -6, 13, -6, 13, 7, -13, 7], a, x, y)); P(G, b.mine ? E[2] : PAL.crimson[3], spin([-11, -4, 11, -4, 11, 5, -11, 5], a, x, y)); L(G, ...spin([-11, 0], a, x, y), ...spin([11, 0], a, x, y), 1, PAL.crimson[1]); star(G, E[4], ...spin([17, -2], a, x, y), 2, 6 + Math.floor(t * 20) % 3 * 2, 6, t); if (b.fuse < 0.4 && Math.floor(t * 18) % 2) O(G, x, y, 17, '#ffffff', 0, TAU, 2); return true; }
      case 'barreno': { const z = (...p) => spin(p, b.a, x, y), hot = b.fuse < 0.25 || Math.floor(t * 14) % 2; P(G, PAL.ink, z(-26, -5, 4, -5, 12, 0, 4, 5, -26, 5)); P(G, S[3], z(-24, -3, 3, -3, 9, 0, 3, 3, -24, 3)); P(G, PAL.crimson[3], z(-22, -3, -10, -3, -10, 3, -22, 3)); star(G, hot ? '#ffffff' : E[4], ...z(-27, 0), 2, hot ? 11 : 7, 6, t); O(G, x, y, 10 + b.fuse * 60, hot ? E[4] : E[2], 0, TAU, 1); return true; }
      case 'thrown': { const k = Math.abs(Math.cos(t * 16)), w = 7 * k + 1; D(G, x, y, 9, PAL.ink); P(G, E[3], [x - w, y - 7, x + w, y - 7, x + w, y + 7, x - w, y + 7]); R(G, x - 1, y - 5, 2, 10, E[4]); star(G, '#ffffff', x + 4, y - 5, 1, 7 + Math.floor(t * 20) % 3 * 2, 4, t * 3); return true; }
      case 'tinta': { const a = Math.atan2(b.vy, b.vx), z = (...p) => spin(p, a, x, y); P(G, '#2c2a55', z(9, 0, 3, -7, -20, 0, 3, 7)); D(G, x, y, 7, '#0c0b1e'); D(G, x - 2, y - 2, 3, '#4d4a8c'); R(G, x - 3, y - 4, 2, 2, '#b9b6e8'); return true; }
      case 'navaja': { const z = (...p) => spin(p, b.spin ? t * 22 : Math.atan2(b.vy, b.vx), x, y); P(G, PAL.ink, z(16, 0, 4, -6, -13, -5, -13, 5, 4, 5)); P(G, b.mine ? E[3] : S[4], z(13, 0, 3, -4, -2, -4, -2, 3)); P(G, PAL.wood[3], z(-3, -3, -11, -3, -11, 3, -3, 3)); return true; }
      case 'martillo': { const z = (...p) => spin(p, t * 13 * Math.sign(b.vx || 1), x, y); L(G, ...z(0, -10), ...z(0, 24), 7, PAL.ink); L(G, ...z(0, -10), ...z(0, 23), 4, PAL.wood[3]); P(G, PAL.ink, z(-17, -20, 17, -20, 17, -3, -17, -3)); P(G, S[3], z(-15, -18, 15, -18, 15, -5, -15, -5)); P(G, S[4], z(-15, -18, 15, -18, 15, -15, -15, -15)); return true; }
      case 'brasa': { D(G, x, y, 9, PAL.ink); D(G, x, y, 7, PAL.crimson[3]); D(G, x, y, 4, E[4]); star(G, E[2], x, y, 5, 12, 5, 1, t * 6); return true; }
      case 'sello': { const z = (...p) => spin(p, t * 5, x, y); star(G, PAL.ink, x, y, 12, 17, 9, 2, t * 2); star(G, PAL.crimson[3], x, y, 10, 14, 9, 2, t * 2); D(G, x, y, 8, PAL.crimson[2]); L(G, ...z(-4, -5), ...z(0, 5), 3, PAL.crimson[4]); L(G, ...z(4, -5), ...z(0, 5), 3, PAL.crimson[4]); return true; }
      case 'pick': { const a = t * 14 * Math.sign(b.vx || 1); L(G, ...spin([0, -14], a, x, y), ...spin([0, 15], a, x, y), 6, PAL.ink); L(G, ...spin([0, -13], a, x, y), ...spin([0, 14], a, x, y), 3, PAL.wood[4]); P(G, PAL.ink, spin([-18, -6, -8, -17, 8, -17, 18, -6, 6, -9, -6, -9], a, x, y)); P(G, b.mine ? E[3] : S[4], spin([-15, -8, -7, -15, 7, -15, 15, -8, 5, -11, -5, -11], a, x, y)); return true; }
      case 'acid': { D(G, x, y, 9, PAL.ink); D(G, x, y, 7, '#5b6b28'); D(G, x - 1, y - 2, 4, '#c4d66a'); D(G, x - b.vx * 0.05, y - b.vy * 0.05, 4, '#7a8f3a'); return true; }
      case 'lead': { const a = Math.atan2(b.vy, b.vx), c = b.mine ? E[3] : PAL.bone[4]; P(G, PAL.ink, spin([10, 0, 4, -6, -34, 0, 4, 6], a, x, y)); P(G, b.mine ? E[2] : PAL.crimson[4], spin([4, -3, -30, 0, 4, 3], a, x, y)); D(G, x, y, 5, PAL.ink); D(G, x, y, 3, c); return true; }
      case 'contrato': { const u = Math.sin(t * 7 + b.x * 0.05) * 0.4, q = (...p) => spin(p, u, x, y); P(G, PAL.ink, q(-10, -13, 10, -13, 10, 13, -10, 13)); P(G, b.mine ? E[4] : PAL.bone[4], q(-8, -11, 8, -11, 8, 11, -8, 11)); for (let i = 0; i < 4; i++) L(G, ...q(-5, -7 + i * 4), ...q(5 - (i % 2) * 3, -7 + i * 4), 1, PAL.bone[1]); D(G, ...q(3, 7), 4, PAL.crimson[4]); return true; }
      case 'coin': { const k = Math.abs(Math.cos(t * 12 + b.x * 0.1)); P(G, PAL.ink, [x - 7 * k - 2, y - 8, x + 7 * k + 2, y - 8, x + 7 * k + 2, y + 8, x - 7 * k - 2, y + 8]); P(G, PAL.ember[3], [x - 6 * k - 1, y - 6, x + 6 * k + 1, y - 6, x + 6 * k + 1, y + 6, x - 6 * k - 1, y + 6]); R(G, x - 1, y - 4, 2, 8, PAL.ember[4]); return true; }
      case 'holy': { star(G, PAL.ink, x, y, 9, 15, 6, 1, t * 5); star(G, b.mine ? E[2] : E[3], x, y, 6, 12, 6, 1, t * 5); D(G, x, y, 4, '#ffffff'); return true; }
    } return false;
  },

  shots() {
    const f = Math.floor(this.t * 20) % 3;
    for (const b of Game.shots) {
      const x = b.x * A, y = b.y * A; if (b.kind && this.special(b, x, y, this.t)) continue;
      if (b.kind === 'caballo') { this.steed(b, x, y, t); continue; }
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
  particles(inside) {
    for (const l of FX.lines) { // trazo de bala que se afila hacia el blanco
      const k = l.life / l.max, a = Math.atan2(l.y1 - l.y0, l.x1 - l.x0), n = Math.hypot(l.x1 - l.x0, l.y1 - l.y0) * A, w = (l.w > 1 ? 4 : 2) * k + 0.6, s = n * (1 - k) * 0.6, q = (...p) => spin(p, a, l.x0 * A, l.y0 * A);
      P(G, PAL.ink, q(s, -w - 1, n, -1.4, n, 1.4, s, w + 1)); P(G, l.col, q(s, -w, n, -0.6, n, 0.6, s, w)); const hd = Math.min(n, s + n * 0.55); if (n > 60 && k > 0.25) { P(G, PAL.ember[4], q(hd - 26, -0.5, hd, -1.5, hd, 1.5, hd - 26, 0.5)); P(G, '#ffffff', q(hd - 8, -1, hd + 3, 0, hd - 8, 1)); } // trazadora: la cabeza corre por delante del rastro
    }
    for (const p of FX.parts) {
      const x = p.x * A, y = p.y * A; if (inside && !inside(x, y, 30)) continue;
      if (p.casing) { const a = p.vy ? p.life * 22 : 0, c = Math.cos(a) * 4, s = Math.sin(a) * 4; L(G, x - c, y - 3 - s, x + c, y - 3 + s, 5, PAL.ink); L(G, x - c, y - 3 - s, x + c, y - 3 + s, 3, p.life < 1 ? PAL.wood[3] : PAL.sand[3]); R(G, x + c, y - 4 + s, 2, 2, PAL.ember[4]); continue; }
      const s = Math.max(1, p.size * 1.5 * Math.min(1, p.life / p.max * 1.8)), v = Math.hypot(p.vx, p.vy);
      if (v > 90 && s > 1.5) L(G, x, y, x - p.vx / v * s * 2, y - p.vy / v * s * 2, Math.max(1, s - 1), p.col); R(G, x - s / 2, y - s / 2, s, s, p.col);
    }
  },
};
