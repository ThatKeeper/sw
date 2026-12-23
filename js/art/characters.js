// Personajes: ilustración gótica resuelta en píxeles. Todo se dibuja mirando a la derecha, pies en (0, 0),
// en píxeles de arte. Cada pose se hornea una vez; el estado del juego solo elige qué fotograma mostrar.
// Zancada: al avanzar la fase, el pie apoyado retrocede con el suelo (+len a -len) y vuelve por el aire hacia delante
const step = (ph, len, up) => [Math.cos(ph) * len, -Math.max(0, -Math.sin(ph)) * up];
function bootShape(g, x, y, c, hi, spur = false) {
  P(g, c, [x - 4, y - 8, x + 2, y - 8, x + 3, y - 4, x + 8, y - 2, x + 8, y, x - 4, y]); R(g, x - 4, y - 8, 7, 2, hi); R(g, x - 4, y - 1, 3, 1, PAL.ink);
  if (spur) { R(g, x - 7, y - 4, 3, 1, PAL.steel[4]); R(g, x - 7, y - 5, 1, 3, PAL.steel[4]); }
}
function thinLeg(g, hx, hy, [fx, fy], l, c, c2, bt, bh, w = 6, spur = false) {
  const [kx, ky] = joint(hx, hy, fx, fy - 6, l, 1); limb(g, c, hx, hy, w + 1, kx, ky, w - 1); limb(g, c2, kx, ky, w - 1, fx - 1, fy - 6, w - 2); bootShape(g, fx, fy, bt, bh, spur);
}
// Bajo rasgado: devuelve puntos en zigzag de (x0,y0) a (x1,y1)
const rag = (x0, y0, x1, y1, n, amp, ph = 0) => { const p = []; for (let i = 0; i <= n; i++) { const t = i / n; p.push(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + (i % 2 ? amp : -amp * 0.4) + Math.sin(ph + i * 1.7) * 1.6); } return p; };

// Poses de las mañas: [pie delantero, pie trasero, inclinación, cuánto baja el hombro, vuelo del faldón] por fotograma.
// Con sway negativo el cuerpo va hacia atrás: se dibuja la misma pose del revés
const MANAS = {
  boost: [[[13, -14], [-17, -3], 8, 1, -8], [[17, -11], [-20, -5], 9, 2, -11], [[12, -8], [-14, -6], 6, 1, -8]],
  wave:  [[[20, -5], [-22, -3], 13, 8, -8], [[22, -8], [-25, -7], 12, 6, -13], [[15, -9], [-17, -7], 8, 3, -10]],
  slide: [[[25, -3], [13, 0], -12, 17, 2], [[26, -2], [14, 0], -11, 18, 4]],
  kick:  [[[21, -13], [16, -5], -10, 3, 2], [[13, -17], [5, -12], -4, -1, 8], [[7, -9], [-9, -4], 3, 0, -4]],
  dive:  [[[9, -13], [-4, -17], 2, -1, -22], [[8, -12], [-5, -16], 2, -1, -26]],
  slam:  [[[17, 0], [-16, 0], 5, 16, -16], [[16, 0], [-15, 0], 4, 14, -9], [[13, 0], [-12, 0], 2, 8, -2]],
  stomp: [[[4, 1], [-3, 1], 1, -2, 6], [[9, -14], [-2, -15], 3, 1, 9]],
  ram:   [[[15, -3], [-19, 0], 15, 7, -8], [[18, 0], [-22, 0], 16, 8, -11]],
  back:  [[[17, -9], [9, -3], -11, 2, 4], [[14, -12], [4, -5], -8, 0, 8]],
};
const Hero = {
  // Fotograma que toca de una maña con principio y fin
  trick(k, sway) { const n = MANAS[k.a].length; return { a: k.a, f: clamp(Math.floor((1 - k.t / k.max) * n), 0, n - 1), sway }; },
  // Elige pose y fotograma a partir del estado del jugador
  pose(p, v) {
    const vx = p.vx * p.face, sway = clamp(Math.round(vx / 85), -2, 3);
    if (p.dead) return { a: 'dead', f: p.ground ? 1 : 0, sway: 0 };
    if (p.hurtT > 0) return { a: 'hurt', f: 0, sway: -2 };
    if (p.drinking) { const u = 1 - p.flaskT / p.flaskMax; return { a: 'heal', f: u < 0.18 ? 0 : u < 0.3 ? 1 : u < 0.8 ? 2 + Math.floor(v.t * 9) % 2 : 1, sway: 0 }; }
    const go = Math.abs(vx) > 40 && vx < 0 ? -2 : 3; if (p.trick && p.whipDown !== true) return this.trick(p.trick, ['kick', 'slam', 'stomp', 'back'].includes(p.trick.a) ? 0 : go);
    if (p.dive) return { a: 'dive', f: Math.floor(v.t * 20) % 2, sway: 0 }; if (p.slide > 0) return { a: 'slide', f: Math.floor(v.t * 14) % 2, sway: go };
    if (p.spin > 0) return { a: 'spin', f: Math.floor((1 - p.spin) * 8) % 8, sway: 0 };
    if (p.dashT > 0) return { a: 'dash', f: Math.floor(v.t * 24) % 2, sway: 3 };
    if (!p.ground) return { a: 'air', f: p.vy < -130 ? 0 : p.vy < 90 ? 1 : 2, sway };
    if (v.land > 0) return { a: 'land', f: 0, sway };
    if (Math.abs(p.vx) > 15) return { a: 'run', f: ((Math.floor(p.run * p.face / TAU * 10) % 10) + 10) % 10, sway };
    return { a: 'idle', f: Math.floor(v.t * 5) % 6, sway: 0 };
  },
  // Altura del hombro respecto a los pies según la pose (el brazo se dibuja aparte)
  lift({ a, f }) { if (MANAS[a]) return MANAS[a][f][3]; return a === 'run' ? [0, -2, -3, -2, 0, 0, -2, -3, -2, 0][f] : a === 'land' ? 6 : a === 'idle' ? [0, 0, 1, 1, 1, 0][f] : a === 'dash' ? 5 : a === 'heal' ? [2, 1, 0, 1][f] : 0; },
  lean({ a, f, sway }) { if (MANAS[a]) return MANAS[a][f][2] * (sway < 0 ? -0.8 : 1); return a === 'dash' ? 9 : a === 'run' ? 2 + sway : a === 'hurt' ? -6 : a === 'heal' ? [1, -1, -4, -4][f] : sway; },
  draw(g, q) {
    const { a, f, sway } = q, C = PAL.crimson, S = PAL.sand, W = PAL.wood, U = PAL.earth, dy = this.lift(q), ln = this.lean(q), hy = -21 + dy * 0.7, t = f * 1.05;
    if (a === 'dead') return this.corpse(g, f);
    if (a === 'spin') return this.ball(g, f);
    let b, r; const M = MANAS[a] && MANAS[a][f]; // pie trasero y delantero
    if (M) { const s = sway < 0 ? -1 : 1; r = [M[s > 0 ? 0 : 1][0] * s, M[s > 0 ? 0 : 1][1]]; b = [M[s > 0 ? 1 : 0][0] * s, M[s > 0 ? 1 : 0][1]]; } else if (a === 'run') { const ph = f / 10 * TAU; r = step(ph, 15, 12); b = step(ph + Math.PI, 15, 12); }
    else if (a === 'dash') { r = [-14, -6 - f]; b = [-23, -1]; } else if (a === 'hurt') { r = [12, -6]; b = [3, 0]; }
    else if (a === 'air') { r = [[9, -13], [9, -8], [7, -2]][f]; b = [[-9, 1], [-8, -4], [-6, -8]][f]; } else if (a === 'land') { r = [11, 0]; b = [-11, 0]; } else { r = [7, 0]; b = [-7, 0]; }
    // Faldón trasero del abrigo
    const back = -sway * 5 - (a === 'dash' ? 8 : 0), up = M ? M[4] : a === 'air' ? [6, -2, -12][f] : a === 'dash' ? -9 : a === 'run' ? Math.sin(t) * 2 - Math.max(0, sway) * 2 : 0;
    P(g, U[1], [-6 + ln, -36 + dy, 5, -34 + dy, 6, hy + 4, ...rag(3 + back * 0.4, -7 + up, -15 + back, -9 + up, 5, 3, t), -9 + back * 0.4, hy]);
    thinLeg(g, -2, hy, b, 10, U[1], U[0], W[1], W[2], 7, true); thinLeg(g, 3, hy, r, 10, U[3], U[2], W[3], W[4], 7, true);
    P(g, U[2], [4, hy - 3, 8, hy, 11 + back * 0.3, hy + 9 + up * 0.4, 6 + back * 0.4, hy + 12 + up * 0.5, 2, hy + 2]);
    // Cinturón con cartuchos
    P(g, W[1], [-7, hy - 3, 8, hy - 5, 8, hy - 1, -7, hy + 1]); for (let i = -6; i < 6; i += 3) R(g, i, hy - 3 - (i > 0 ? 1 : 0), 2, 3, PAL.ember[3]); R(g, 6, hy - 5, 3, 4, S[4]);
    // Poncho: masa roja con pliegues entintados
    const T = -40 + dy, hem = -20 + dy * 0.7, bl = -15 + back * 0.55, fr = 12 + ln * 0.4;
    P(g, C[2], [-4 + ln, T - 2, 6 + ln, T - 2, 12 + ln, T + 4, fr + 1, hem - 5, ...rag(fr, hem, bl, hem + 1 + up * 0.35, 7, 2.5, t), -12 + ln * 0.5 + back * 0.2, T + 7]);
    P(g, C[1], [-9 + ln * 0.6, T + 5, -3 + ln, T + 1, -5, hem - 4, bl + 6, hem, bl + 1, hem - 1]);
    P(g, C[3], [5 + ln, T, 11 + ln, T + 4, fr - 1, hem - 8, 7 + ln * 0.5, T + 10]);
    L(g, 1 + ln, T + 5, 1 + back * 0.15, hem - 2, 1, C[0]); L(g, 6 + ln * 0.8, T + 9, 6, hem - 3, 1, C[0]); L(g, -6 + ln * 0.7, T + 7, bl * 0.6, hem - 2, 1, C[0]);
    P(g, S[3], [bl + 2, hem - 6, fr, hem - 9, fr, hem - 7, bl + 2, hem - 4]); for (let i = 0; i < 6; i++) R(g, bl + 5 + i * (fr - bl) / 6, hem - 6 - i * 0.6, 2, 2, C[0]);
    R(g, -7 + ln, T + 9, 4, 4, U[2]); R(g, -7 + ln, T + 9, 1, 1, S[3]); // remiendo
    // Cabeza: cara en sombra, barba y un solo ojo encendido
    const hx = 3 + ln * 1.15, tip = a === 'heal' && f > 1, H = T - 3 + (a === 'hurt' ? -2 : 0); if (tip) return this.tilted(g, hx, H);
    P(g, PAL.skin[1], [hx - 5, H - 9, hx + 5, H - 9, hx + 8, H - 4, hx + 5, H - 3, hx + 5, H + 1, hx + 1, H + 4, hx - 4, H + 2]); P(g, PAL.skin[2], [hx + 3, H - 6, hx + 7, H - 4, hx + 4, H - 3]);
    P(g, U[1], [hx - 5, H - 9, hx + 6, H - 9, hx + 5, H - 6, hx - 2, H - 5, hx - 3, H + 2, hx - 6, H]); P(g, U[2], [hx - 1, H - 1, hx + 6, H - 2, hx + 3, H + 4, hx - 1, H + 4]); R(g, hx + 3, H - 6, 2, 1, PAL.bone[4]);
    P(g, C[4], [hx - 7, H + 1, hx + 4, H + 2, hx + 6, H + 5, hx - 1, H + 8, hx - 8, H + 5]); L(g, hx - 5, H + 4, hx + 3, H + 5, 1, C[2]);
    this.hat(g, hx, H - 9, a === 'air' && f === 2 ? -3 : a === 'land' ? 1 : 0);
  },
  tilted(g, x, H) { // la cabeza echada atrás para el trago, con el ala del sombrero apuntando al cielo
    const q = (...p) => spin(p, -0.62, x, H), C = PAL.crimson, B = PAL.bone, U = PAL.earth;
    P(g, PAL.skin[1], q(-5, -9, 5, -9, 8, -4, 5, -3, 5, 1, 1, 4, -4, 2)); P(g, PAL.skin[2], q(3, -6, 7, -4, 4, -3)); P(g, U[1], q(-5, -9, 6, -9, 5, -6, -2, -5, -3, 2, -6, 0)); P(g, U[2], q(-1, -1, 6, -2, 3, 4, -1, 4));
    P(g, C[4], [x - 7, H + 1, x + 4, H + 2, x + 6, H + 5, x - 1, H + 8, x - 8, H + 5]); L(g, x - 5, H + 4, x + 3, H + 5, 1, C[2]);
    P(g, B[3], q(-10, -10, -8, -20, -3, -22, 1, -19, 5, -22, 9, -19, 9, -10)); P(g, B[2], q(-10, -10, -8, -20, -4, -21, -5, -10)); P(g, C[1], q(-10, -13, 9, -13, 9, -10, -10, -10)); P(g, B[3], q(-20, -13, -14, -10, 12, -10, 21, -14, 18, -8, 8, -6, -9, -6, -17, -8)); P(g, B[1], q(-17, -8, 18, -8, 8, -6, -9, -6));
  },
  // El trago: la izquierda guarda el arma pegada a la cadera y la derecha levanta la petaca
  drink(g, p, v, q) {
    const u = 1 - p.flaskT / p.flaskMax, dy = this.lift(q), ln = this.lean(q), sx = 4 + ln, sy = -35 + dy, C = PAL.crimson, sk = PAL.skin, E = PAL.ember, ease = x => x * x * (3 - 2 * x);
    const up = u < 0.3 ? ease(u / 0.3) : u > 0.8 ? 1 - ease((u - 0.8) / 0.2) : 1, gx = 8 + ln * up + up * 7, gy = -20 - up * 31 + dy, turn = -0.1 - up * 2.25 + (up >= 1 ? Math.sin(v.t * 18) * 0.05 : 0), z = (...a) => spin(a, turn, gx, gy);
    this.revolver(g, p.gun, ln * 0.5 - 7, -19 + dy * 0.7, 2.2, 0, 0, v); const [bx, by] = joint(-4 + ln, sy + 1, -6 + ln * 0.5, -20 + dy, 11, -1); limb(g, C[1], -4 + ln, sy + 1, 7, bx, by, 5); limb(g, C[2], bx, by, 5, -6 + ln * 0.5, -20 + dy, 4); D(g, -6 + ln * 0.5, -20 + dy, 2.5, sk[1]);
    P(g, PAL.ink, z(-6, -9, 6, -9, 7, 7, -7, 7)); P(g, PAL.sand[2], z(-5, -8, 5, -8, 6, 6, -6, 6)); P(g, PAL.sand[3], z(-4, -7, -1, -7, -1, 5, -5, 5)); P(g, E[2], z(-2, -13, 2, -13, 2, -8, -2, -8)); P(g, PAL.ink, z(-3, -3, 3, -3, 3, -2, -3, -2)); R(g, ...z(2, 2), 2, 2, E[4]);
    const [ex, ey] = joint(sx, sy, gx, gy + 2, 13, up > 0.5 ? 1 : -1); limb(g, C[1], sx, sy, 8, ex, ey, 6); limb(g, C[2], ex, ey, 6, gx, gy + 2, 5); L(g, sx + 1, sy - 2, ex, ey - 1, 1, C[3]); D(g, gx, gy + 1, 3, sk[1]); R(g, gx - 1, gy - 1, 3, 2, sk[2]);
    if (up >= 1) for (let i = 0; i < 3; i++) { const k = (v.t * 2.2 + i / 3) % 1; R(g, 9 + ln + Math.sin(i * 4) * 3, -44 + dy + k * 22, 2, 3 - k * 2, E[3]); } // lo que se escapa por la barba
    return { gx, gy, ang: turn, open: false };
  },
  hat(g, x, y, up = 0) {
    const B = PAL.bone; y += up;
    P(g, B[3], [x - 10, y - 1, x - 8, y - 11, x - 3, y - 13, x + 1, y - 10, x + 5, y - 13, x + 9, y - 10, x + 9, y - 1]); P(g, B[2], [x - 10, y - 1, x - 8, y - 11, x - 4, y - 12, x - 5, y - 1]);
    R(g, x - 10, y - 4, 20, 3, PAL.crimson[1]); R(g, x + 3, y - 4, 3, 3, PAL.sand[4]); L(g, x + 1, y - 10, x + 1, y - 6, 1, B[1]); R(g, x + 5, y - 8, 2, 2, PAL.ink);
    P(g, B[3], [x - 20, y - 4, x - 14, y - 1, x + 12, y - 1, x + 21, y - 5, x + 18, y + 1, x + 8, y + 3, x - 9, y + 3, x - 17, y + 1]); P(g, B[1], [x - 17, y + 1, x + 18, y + 1, x + 8, y + 3, x - 9, y + 3]); R(g, x - 15, y - 1, 3, 2, PAL.ink); L(g, x - 6, y, x + 10, y, 1, B[4]);
  },
  ball(g, f) { // voltereta del doble salto
    const r = f / 8 * TAU, q = (...p) => spin(p, r, 0, -26), C = PAL.crimson;
    P(g, PAL.earth[2], q(-4, 6, 8, 12, 14, 6, 10, 0)); P(g, PAL.wood[3], q(8, 12, 17, 8, 18, 3, 13, 4)); P(g, C[2], q(-14, -4, -4, -15, 9, -12, 14, 0, 6, 11, -8, 12)); P(g, C[1], q(-14, -4, -4, -15, -6, 0, -8, 12)); P(g, C[3], q(4, -12, 13, -4, 8, 3)); P(g, PAL.sand[3], q(-10, 6, 6, 9, 5, 11, -10, 9));
    P(g, PAL.bone[3], q(-13, -14, -3, -25, 10, -22, 9, -13, 16, -11, 8, -8, -14, -9)); P(g, PAL.crimson[1], q(-9, -15, 10, -14, 9, -12, -10, -12));
  },
  corpse(g, f) {
    if (!f) { P(g, PAL.crimson[2], [-16, -30, 4, -38, 14, -20, -2, -10, -18, -16]); thinLeg(g, 4, -16, [22, -14], 10, PAL.earth[3], PAL.earth[2], PAL.wood[3], PAL.wood[4]); P(g, PAL.skin[1], [-20, -32, -10, -38, -8, -28]); this.hat(g, -22, -38); return; }
    thinLeg(g, 10, -6, [30, 0], 10, PAL.earth[3], PAL.earth[2], PAL.wood[3], PAL.wood[4], 7, true); P(g, PAL.crimson[2], [-18, -4, -10, -13, 6, -14, 14, -6, 12, 0, -20, 0]); P(g, PAL.crimson[1], [-18, -4, -4, -8, 4, 0, -20, 0]); P(g, PAL.sand[3], [6, -13, 9, -12, 8, 0, 5, 0]); P(g, PAL.skin[1], [-28, -8, -18, -9, -18, -1, -27, 0]); this.hat(g, -36, -3);
  },

  // Brazos y revólver: se dibujan en vivo porque siguen la mira y cada paso de la recarga
  arms(g, p, v, q) {
    if (p.drinking) return this.drink(g, p, v, q);
    const gun = p.gun, st = gun.state, dy = this.lift(q), ln = this.lean(q), sx = 4 + ln, sy = -35 + dy, C = PAL.crimson, sk = PAL.skin, k = Math.max(0, 1 - p.whipT / 0.13), whip = p.whipT > 0;
    const swing = st === 'opening' ? gun.t / CFG.gun.swing : st === 'open' ? 1 : st === 'closing' ? 1 - gun.t / CFG.gun.swing : st === 'latched' ? 0.12 : 0, open = swing > 0.12;
    const ang = whip ? (p.whipDown ? 0.4 + k * 1.9 : -2 + k * 2.7) : p.gunAng - p.kick * (p.fanHold > 0 ? 0.3 : 0.75) + (st === 'closing' ? -0.5 * (1 - Math.abs(swing * 2 - 1)) : 0), dist = (whip ? 26 : p.gunDist * 2) - p.kick * 7;
    const low = whip ? 0 : Math.min(1, (p.fanHold || 0) * 8); // al abanicar baja el arma a la cintura
    let gx = sx + Math.cos(ang) * dist, gy = sy + Math.sin(ang) * dist + low * 13, turn = ang;
    const hip = [ln * 0.5 + 5, -21 + dy * 0.7], twirl = !whip && st === 'closed' && p.drawT > 0; // desenfundar: sale de la cadera girando sobre el índice
    if (p.holster && !twirl) { gx = hip[0]; gy = hip[1]; turn = 2.3; }
    else if (twirl) { const u = 1 - p.drawT / CFG.gun.draw, e = 1 - Math.pow(1 - u, 2.4), lift = Math.sin(u * Math.PI) * 9; gx = hip[0] + (gx - hip[0]) * e; gy = hip[1] + (gy - hip[1]) * e - lift; turn = ang - (1 - e) * TAU * 2.25; }
    const [ex, ey] = joint(sx, sy, gx, gy, 12, -1);
    limb(g, C[1], sx, sy, 8, ex, ey, 6); limb(g, C[2], ex, ey, 6, gx, gy, 5); L(g, sx + 1, sy - 2, ex, ey - 1, 1, C[3]);
    if (twirl) { // el arma gira alrededor del guardamonte y deja estela
      const pv = [gx + 2, gy - 1], [ox, oy] = spin([-5, -4], turn, pv[0], pv[1]), left = p.drawT / CFG.gun.draw, tail = 2.4 * left;
      if (left > 0.12) { O(g, pv[0], pv[1], 27, PAL.steel[2], turn - 0.2 - tail, turn - 0.2, 2); O(g, pv[0], pv[1], 24, PAL.steel[4], turn - 0.2 - tail * 0.7, turn - 0.2, 2); O(g, pv[0], pv[1], 13, PAL.sand[3], turn + Math.PI - tail * 0.6, turn + Math.PI, 2); }
      this.revolver(g, gun, ox, oy, turn, swing, 0, v); if (left < 0.3 && left > 0.05) star(g, PAL.bone[4], ...spin([29, -6], turn, ox, oy), 1, 9 * (1 - left), 4, 1);
    } else this.revolver(g, gun, gx, gy, turn, swing, p.kick, v, p.fanT > 0 ? p.fanT / CFG.gun.fanDelay : 0);
    D(g, gx, gy, 3, sk[1]); R(g, gx - 1, gy - 2, 3, 2, sk[2]);
    if (st !== 'closed' && !whip) { // mano libre: seguro, varilla, cartucho o cinturón
      const cyl = spin([7, 7 * swing], ang, gx, gy), rod = spin([24, 6], ang, gx, gy), belt = [ln * 0.4 + 2, -21 + dy];
      let hx, hy; const ins = p.handT > 0 && gun.ejectT <= 0, ej = gun.ejectT > 0;
      if (st === 'latched') [hx, hy] = spin([2, -6], ang, gx, gy);
      else if (ej) { const e = gun.ejectT / CFG.gun.eject; hx = rod[0] + (cyl[0] - rod[0]) * (0.2 + (1 - e) * 0.5); hy = rod[1] + (cyl[1] - rod[1]) * (0.2 + (1 - e) * 0.5); }
      else { const m = ins ? 1 - p.handT / 0.12 * 0.35 : clamp(1 - gun.since * 5, 0, 1); hx = belt[0] + (cyl[0] + 2 - belt[0]) * m; hy = belt[1] + (cyl[1] + 6 - belt[1]) * m; }
      const [ax, ay] = joint(-4 + ln, sy + 1, hx, hy, 12, -1); limb(g, C[1], -4 + ln, sy + 1, 7, ax, ay, 5); limb(g, C[2], ax, ay, 5, hx, hy, 4); D(g, hx, hy, 2.5, sk[2]);
      if (!ej && st === 'open' && gun.count(EMPTY)) { const fine = gun.ch[gun.idx] === FINE && ins; P(g, fine ? PAL.ember[4] : PAL.ember[3], [hx + 1, hy - 5, hx + 4, hy - 5, hx + 4, hy, hx + 1, hy]); R(g, hx + 1, hy - 7, 3, 2, PAL.wood[4]); }
    }
    else if (p.fanHold > 0 && !whip && !twirl) { // abanicado: la palma barre el martillo, de delante hacia atrás, con cada disparo
      const u = 1 - clamp(p.fanT / CFG.gun.fanDelay, 0, 1), out = 1 - clamp(p.fanHold / 0.12, 0, 1), hit = u < 0.55, m = hit ? u / 0.55 : (u - 0.55) / 0.45;
      const o = hit ? [7 - 17 * m, -17 + Math.sin(m * Math.PI) * 5] : [-10 + 17 * m, -14 - Math.sin(m * Math.PI) * 9 - 3 * m], h = spin(o, ang, gx, gy), hx = h[0] + (ln * 0.4 - 4 - h[0]) * out, hy = h[1] + (-22 + dy - h[1]) * out;
      const [ax, ay] = joint(-4 + ln, sy + 1, hx, hy, 14, -1); limb(g, C[1], -4 + ln, sy + 1, 7, ax, ay, 5); limb(g, C[2], ax, ay, 5, hx, hy, 4);
      if (hit && out < 0.5) for (const [d, c] of [[4, PAL.bone[4]], [7, PAL.bone[2]]]) L(g, ...spin([o[0] + d, o[1] - 3], ang, gx, gy), ...spin([o[0] + d + 7, o[1] - 4], ang, gx, gy), 1, c);
      const f = z => spin([z[0] + o[0], z[1] + o[1]], ang, gx + hx - h[0], gy + hy - h[1]); P(g, sk[1], [...f([-4, -3]), ...f([4, -4]), ...f([5, 2]), ...f([-3, 4])]); P(g, sk[2], [...f([-3, -3]), ...f([4, -4]), ...f([4, -2]), ...f([-3, -1])]); L(g, ...f([3, 0]), ...f([8, 1]), 2, sk[2]);
    }
    return { gx, gy, ang, open };
  },
  revolver(g, gun, x, y, a, swing, kick, v, fan = 0) {
    const S = PAL.steel, q = (...p) => spin(p, a, x, y);
    P(g, PAL.wood[3], q(-3, -3, 3, 0, 1, 5, -2, 12, -8, 11, -6, 4)); P(g, PAL.wood[4], q(-3, -1, 0, 1, -3, 10, -5, 10));
    P(g, S[2], q(-2, -8, 10, -8, 10, 2, 2, 3, -2, 0)); P(g, S[3], q(8, -8, 33, -8, 33, -4, 8, -4)); P(g, S[4], q(8, -8, 33, -8, 33, -7, 8, -7)); P(g, S[2], q(10, -4, 25, -4, 25, -2, 10, -2)); P(g, S[4], q(30, -10, 33, -10, 32, -8, 30, -8)); R(g, ...q(33, -6), 1, 1, PAL.ink);
    P(g, S[2], q(2, 2, 8, 2, 7, 6, 3, 6)); const hm = fan ? (fan > 0.6 ? 1 : -8 + 9 * Math.max(0, 0.3 - fan)) : kick > 0.4 ? 0 : -3; // martillo: caído al disparar, atrás del todo al martillarlo
    P(g, S[3], q(-3, -8, 0, -8, hm - 1, -13, hm - 4, -12));
    if (swing <= 0.12) { P(g, S[1], q(1, -9, 11, -9, 11, 2, 1, 2)); P(g, S[3], q(2, -9 + swing * 20, 10, -9 + swing * 20, 10, 2 + swing * 20, 2, 2 + swing * 20)); for (const u of [-6, -2]) P(g, S[1], q(4, u, 10, u, 10, u + 1, 4, u + 1)); if (swing) R(g, ...q(1, -5), 3, 3, PAL.ember[3]); return; }
    P(g, PAL.ink, q(2, -8, 10, -8, 10, 1, 2, 1)); // hueco del tambor
    const [cx, cy] = q(7, 1 + 11 * swing); L(g, ...q(9, 0), cx, cy, 2, S[2]);
    D(g, cx, cy, 8, PAL.ink); D(g, cx, cy, 7, S[3]); O(g, cx, cy, 7, S[4], 3.6, 5.6);
    for (let i = 0; i < 6; i++) { const u = (i - gun.idx) * TAU / 6 - Math.PI / 2, c = gun.ch[i]; R(g, cx + Math.cos(u) * 4.6 - 1, cy + Math.sin(u) * 4.6 - 1, 3, 3, c === LIVE ? PAL.ember[3] : c === FINE ? PAL.ember[4] : c === SPENT ? PAL.wood[3] : PAL.ink); }
  },
};

const Foes = {
  // Devuelve [clave, función de dibujo] del fotograma que corresponde al estado del enemigo
  frame(e, t) {
    if (Beasts.has[e.kind]) return Beasts.frame(e, t);
    const mv = Math.abs(e.vx) > 8 && e.ground, st = e.st, ph = n => ((Math.floor(e.anim / TAU * n) % n) + n) % n, slow = Math.floor((t + e.x * 0.01) * 4) % 4, hurt = e.stun > 0.1 || e.broken > 0;
    if (e.kind === 'dummy') { const w = e.wob ? Math.round(Math.sin(t * 40) * e.wob * 8) : 0; return ['d' + w, g => this.dummy(g, w)]; }
    if (e.kind === 'raider') { const a = hurt ? 'hurt' : st === 'windup' ? 'wind' : st === 'lunge' ? 'lunge' : st === 'rest' ? 'rest' : !e.ground ? 'air' : mv ? 'run' : 'idle', f = a === 'run' ? ph(8) : a === 'idle' || a === 'rest' ? slow : 0; return ['r' + a + f, g => this.raider(g, a, f)]; }
    if (e.kind === 'gunner') { const a = hurt ? 'hurt' : st === 'aim' ? 'aim' : !e.ground ? 'air' : mv ? 'run' : 'idle', f = a === 'run' ? ph(8) : a === 'idle' ? slow : 0, n = a === 'aim' ? Math.round(Math.atan2(Math.sin(e.aim), Math.cos(e.aim) * e.dir) / 0.12) : 0; return ['g' + a + f + ',' + n, g => this.gunner(g, a, f, n * 0.12)]; }
    const a = e.exposed ? 'open' : st === 'slamUp' ? 'up' : st === 'chargeUp' ? 'brace' : st === 'charge' ? 'charge' : mv ? 'walk' : 'idle', f = a === 'walk' ? ph(8) : a === 'charge' ? Math.floor(t * 14) % 4 : a === 'open' ? Math.floor(t * 9) % 2 : slow;
    return ['b' + a + f, g => this.brute(g, a, f)];
  },
  dummy(g, w) { // espantapájaros crucificado con saco cosido
    const S = PAL.sand, W = PAL.wood, h = w * 1.4;
    P(g, W[2], [-3, 0, 3, 0, 3, -46, -3, -46]); P(g, W[3], [-21 + w, -34, 22 + w, -37, 22 + w, -33, -21 + w, -30]);
    for (const x of [-20, 21]) for (let i = 0; i < 4; i++) L(g, x + w, -34, x + w + (x < 0 ? -5 : 4), -30 + i * 3, 1, S[3]);
    P(g, W[1], [-9 + w, -38, 9 + w, -39, 12 + w, -14, ...rag(12 + w, -12, -11 + w, -11, 6, 3), -11 + w, -15]); P(g, S[2], [-5 + w, -37, 5 + w, -37, 6 + w, -16, -6 + w, -15]); for (let i = 0; i < 6; i++) L(g, -3 + i * 1.5 + w, -14, -6 + i * 3 + w, -8, 1, S[3]);
    D(g, w, -26, 6, PAL.bone[3]); D(g, w, -26, 4, PAL.crimson[2]); D(g, w, -26, 1.5, PAL.bone[3]);
    P(g, S[3], [-8 + h, -53, 7 + h, -54, 9 + h, -44, 4 + h, -38, -5 + h, -38, -9 + h, -45]); P(g, S[2], [-8 + h, -53, -3 + h, -53, -4 + h, -38, -9 + h, -45]);
    for (const x of [-4, 3]) { L(g, x - 1 + h, -49, x + 2 + h, -46, 1, PAL.ink); L(g, x + 2 + h, -49, x - 1 + h, -46, 1, PAL.ink); } L(g, -5 + h, -42, 5 + h, -42, 1, PAL.ink); for (let i = -4; i < 6; i += 3) R(g, i + h, -43, 1, 3, PAL.ink);
    P(g, W[2], [-15 + h, -53, 14 + h, -55, 13 + h, -52, -14 + h, -50]); P(g, W[3], [-8 + h, -53, -6 + h, -61, 1 + h, -64, 4 + h, -59, 7 + h, -54]);
  },
  raider(g, a, f) { // saqueador: encorvado, brazos demasiado largos, mandíbula suelta
    const K = PAL.dead, W = PAL.wood, U = PAL.earth, t = f / 8 * TAU, wind = a === 'wind', lu = a === 'lunge', c = wind ? 6 : a === 'rest' ? 4 : a === 'run' ? Math.abs(Math.sin(t)) * -3 : [0, 1, 1, 0][f] || 0, ln = lu ? 11 : wind ? -7 : a === 'hurt' ? -9 : a === 'run' ? 4 : 1;
    const hipY = -21 + c, sx = 4 + ln, sy = -37 + c;
    const r = a === 'run' ? step(t, 13, 9) : a === 'air' ? [9, -9] : lu ? [17, 0] : [8, 0], b = a === 'run' ? step(t + Math.PI, 13, 9) : a === 'air' ? [-10, -3] : lu ? [-15, 0] : [-8, 0];
    const arm = (g, x, y, ang, l, col, w) => { const hx = x + Math.cos(ang) * l, hy = y + Math.sin(ang) * l, [ex, ey] = joint(x, y, hx, hy, 14, -1); limb(g, col, x, y, w, ex, ey, w - 2); limb(g, col, ex, ey, w - 2, hx, hy, w - 2); return [hx, hy]; };
    const [bx, by] = arm(g, sx - 9, sy + 3, a === 'run' ? 1.6 + Math.sin(t) * 0.5 : lu ? 2.5 : 1.5, 25, K[1], 5); for (let i = 0; i < 3; i++) L(g, bx, by, bx - 1 + i * 2, by + 5, 1, K[2]); // brazo trasero con garra
    thinLeg(g, -3, hipY, b, 10, U[1], U[1], U[0], U[2], 6); thinLeg(g, 2, hipY, r, 10, U[3], U[2], U[1], U[3], 6);
    P(g, K[1], [sx - 9, sy - 3, sx + 3, sy - 4, sx + 5, sy + 6, 6, hipY + 2, -7, hipY + 2, -10, hipY - 8]); for (let i = 0; i < 4; i++) L(g, sx - 3 - i * 1.5, sy + 2 + i * 4, sx + 4 - i * 1.5, sy + 4 + i * 4, 1, K[3]); // costillas
    P(g, W[2], [sx - 13, sy + 1, sx - 7, sy - 6, sx - 1, sy - 4, sx - 5, sy + 7, -2, hipY + 1, ...rag(-2, hipY + 7, -14, hipY + 5, 4, 3, f), -13, hipY - 8]); P(g, W[1], [sx - 13, sy + 1, sx - 9, sy - 4, -9, hipY, -14, hipY + 3, -14, hipY - 8]); L(g, sx - 6, sy + 1, -5, hipY + 2, 1, W[0]);
    // cabeza de cráneo adelantada con la mandíbula descolgada
    const hx = sx + 6, hy = sy - 8 + (lu ? 3 : 0), jaw = lu ? 9 : wind ? 7 : 4 + (f % 2);
    limb(g, K[2], sx, sy - 2, 5, hx - 2, hy + 1, 4); P(g, K[1], [hx - 2, hy + 2, hx + 7, hy + jaw - 1, hx + 6, hy + jaw + 3, hx - 1, hy + jaw]); P(g, PAL.ink, [hx, hy + 1, hx + 8, hy + 1, hx + 6, hy + jaw, hx, hy + jaw - 2]);
    P(g, K[3], [hx - 7, hy - 7, hx + 4, hy - 9, hx + 10, hy - 4, hx + 9, hy + 1, hx + 3, hy + 2, hx - 4, hy + 2]); P(g, K[2], [hx - 7, hy - 7, hx - 2, hy - 8, hx - 1, hy + 2, hx - 4, hy + 2]); for (let i = 2; i < 9; i += 2) R(g, hx + i, hy + 1, 1, 2, PAL.bone[4]);
    P(g, PAL.ink, [hx + 2, hy - 6, hx + 8, hy - 5, hx + 7, hy - 1, hx + 2, hy - 2]); R(g, hx + 4, hy - 4, 3, 2, PAL.violet[4]);
    P(g, W[1], [hx - 15, hy - 5, hx - 6, hy - 9, hx + 6, hy - 11, hx + 14, hy - 10, hx + 9, hy - 7, hx - 6, hy - 5]); P(g, W[2], [hx - 7, hy - 8, hx - 7, hy - 17, hx - 2, hy - 15, hx + 2, hy - 18, hx + 5, hy - 10]); R(g, hx - 7, hy - 11, 12, 2, PAL.violet[2]);
    // machete enorme y mellado
    const an = wind ? -2.5 : lu ? 0.05 : a === 'run' ? 0.9 + Math.sin(t) * 0.25 : a === 'hurt' ? -1.4 : 1.1, [hhx, hhy] = arm(g, sx, sy + 2, an, lu ? 26 : 21, K[2], 6), ma = wind ? -2.0 : lu ? -0.05 : a === 'run' ? -0.5 + Math.sin(t) * 0.2 : -0.25, q = (...p) => spin(p, ma, hhx, hhy);
    P(g, W[3], q(-6, -2, 3, -2, 3, 2, -6, 2)); P(g, PAL.steel[3], q(3, -3, 26, -7, 31, -1, 26, 3, 19, 2, 17, 4, 14, 2, 3, 3)); P(g, PAL.steel[4], q(4, 1, 14, 1, 17, 3, 19, 1, 26, 2, 30, -1, 26, 3, 14, 2.5, 4, 3)); P(g, PAL.crimson[2], q(20, -5, 27, -6, 28, -2, 23, -1)); D(g, hhx, hhy, 3, K[3]);
  },
  gunner(g, a, f, aim) { // el ahorcado: cuello estirado, soga colgando y levita de enterrador
    const K = PAL.dead, C = PAL.cloth, V = PAL.violet, t = f / 8 * TAU, c = a === 'run' ? Math.abs(Math.sin(t)) * -2 : [0, 0, 1, 1][f] || 0, ln = a === 'hurt' ? -7 : a === 'aim' ? -2 : 1, hipY = -25 + c, sx = ln, sy = -43 + c;
    const r = a === 'run' ? step(t, 10, 7) : a === 'air' ? [6, -8] : a === 'aim' ? [11, 0] : [5, 0], b = a === 'run' ? step(t + Math.PI, 10, 7) : a === 'air' ? [-6, -1] : a === 'aim' ? [-10, 0] : [-5, 0];
    P(g, C[0], [sx - 6, sy + 6, 3, hipY, ...rag(1, -5, -17, -7, 5, 3, f), -9, hipY]); thinLeg(g, -2, hipY, b, 11.5, C[1], C[0], PAL.ink, C[1], 5); thinLeg(g, 2, hipY, r, 11.5, C[2], C[1], C[0], C[2], 5);
    P(g, C[2], [sx - 7, sy - 1, sx + 5, sy - 2, sx + 8, sy + 5, 7, hipY - 2, 10, hipY + 6, ...rag(8, hipY + 10, -12, hipY + 12, 5, 3, f), -9, hipY - 3, sx - 9, sy + 6]); P(g, C[1], [sx - 7, sy - 1, sx - 2, sy - 1, -3, hipY, -5, hipY + 11, -12, hipY + 12, -9, hipY - 3, sx - 9, sy + 6]); P(g, C[3], [sx + 1, sy, sx + 5, sy - 1, sx + 7, sy + 6, sx + 3, sy + 10]);
    P(g, PAL.bone[2], [sx, sy, sx + 4, sy, sx + 3, sy + 10, sx + 1, sy + 7]); for (let i = 0; i < 3; i++) R(g, 4, hipY - 6 + i * 4, 1, 1, PAL.sand[4]); L(g, -1, hipY - 2, 7, hipY - 9, 1, PAL.sand[3]);
    // cuello roto y soga
    const hx = sx + 6, hy = sy - 13; limb(g, K[2], sx, sy, 5, sx - 1, sy - 6, 4); limb(g, K[2], sx - 1, sy - 6, 4, hx - 3, hy + 3, 4); for (let i = 0; i < 3; i++) L(g, sx - 5, sy - 3 + i * 2, sx + 3, sy - 4 + i * 2, 1, PAL.sand[i === 1 ? 2 : 4]);
    L(g, sx - 4, sy - 1, sx - 11, sy + 9 + f % 2, 2, PAL.sand[3]); L(g, sx - 11, sy + 9 + f % 2, sx - 10 - (a === 'run' ? 6 : 0), sy + 21, 2, PAL.sand[2]); L(g, sx - 12, sy + 21, sx - 8, sy + 24, 1, PAL.sand[3]);
    P(g, K[3], [hx - 6, hy - 6, hx + 3, hy - 8, hx + 8, hy - 2, hx + 7, hy + 5, hx + 2, hy + 8, hx - 3, hy + 3]); P(g, K[1], [hx - 6, hy - 6, hx - 1, hy - 7, hx, hy + 5, hx - 3, hy + 3]); P(g, PAL.ink, [hx + 1, hy - 4, hx + 7, hy - 3, hx + 6, hy + 1, hx + 1, hy]); R(g, hx + 3, hy - 2, 3, 2, V[4]); L(g, hx + 1, hy + 4, hx + 6, hy + 3, 1, PAL.ink); R(g, hx + 3, hy + 3, 1, 3, PAL.ink);
    const h = (...p) => spin(p, 0.16, hx, hy - 6); P(g, C[1], h(-13, 1, -10, -2, 12, -2, 14, 1, 8, 2, -8, 2)); P(g, C[1], h(-7, -1, -8, -17, -3, -18, 1, -16, 8, -18, 7, -1)); P(g, C[2], h(2, -2, 3, -16, 8, -17, 7, -2)); P(g, V[2], h(-7, -5, 7, -5, 7, -2, -7, -2));
    // rifle
    const an = a === 'aim' ? aim : a === 'hurt' ? -0.9 : a === 'run' ? 0.35 : 0.6, gx = sx + 3 + Math.cos(an) * 12, gy = sy + 7 + Math.sin(an) * 12, q = (...p) => spin(p, an, gx, gy);
    P(g, PAL.wood[2], q(-20, 0, -8, -3, 0, -3, 0, 2, -8, 2, -19, 6)); P(g, PAL.steel[2], q(-3, -4, 7, -4, 7, 2, -3, 2)); P(g, PAL.wood[3], q(6, -2, 18, -2, 17, 2, 6, 2)); P(g, PAL.steel[3], q(6, -4, 29, -4, 29, -2, 6, -2)); P(g, PAL.steel[4], q(27, -6, 29, -6, 29, -4, 27, -4)); if (a === 'aim') R(g, ...q(30, -3), 3, 3, V[4]);
    const m = q(12, 1), n = q(-4, 2), [e1, e2] = joint(sx + 3, sy + 4, m[0], m[1], 11, -1); limb(g, C[3], sx + 3, sy + 4, 6, e1, e2, 5); limb(g, C[3], e1, e2, 5, m[0], m[1], 4); D(g, ...m, 2.5, K[3]); D(g, ...n, 2.5, K[2]);
  },
  brute(g, a, f) { // coloso: caldera viva, yelmo de minero y puerta de horno por escudo
    const K = PAL.dead, S = PAL.steel, E = PAL.ember, U = PAL.earth, open = a === 'open', up = a === 'up', ch = a === 'charge' || a === 'brace', t = f / 8 * TAU, dn = open ? 11 : ch ? 5 : 0, c = a === 'walk' ? Math.abs(Math.sin(t)) * -4 : a === 'charge' ? (f % 2) * -4 : 0, ln = ch ? 12 : open ? 8 : up ? -5 : 0, y = c + dn, sy = -58 + y;
    const r = a === 'walk' ? step(t, 14, 9) : a === 'charge' ? step(f / 4 * TAU, 20, 12) : [14, 0], b = a === 'walk' ? step(t + Math.PI, 14, 9) : a === 'charge' ? step(f / 4 * TAU + Math.PI, 20, 12) : [-13, 0];
    // chimeneas en la espalda
    for (const [x, h] of [[-17, 24], [-9, 19]]) { P(g, S[1], [x + ln, sy + 8, x + 6 + ln, sy + 8, x + 5 + ln, sy - h, x - 1 + ln, sy - h - 2]); P(g, S[2], [x - 2 + ln, sy - h - 3, x + 7 + ln, sy - h - 1, x + 6 + ln, sy - h + 3, x - 2 + ln, sy - h + 2]); if (open || ch) R(g, x + 1 + ln, sy - h - 3, 3, 2, E[2]); }
    const leg = ([fx, fy], hx, c1, c2) => { const [kx, ky] = joint(hx, -26 + y * 0.6, fx, fy - 6, 13, 1); limb(g, c1, hx, -26 + y * 0.6, 15, kx, ky, 12); limb(g, c2, kx, ky, 12, fx, fy - 6, 10); P(g, S[1], [fx - 8, fy - 8, fx + 5, fy - 8, fx + 11, fy - 3, fx + 11, fy, fx - 8, fy]); R(g, fx - 8, fy - 8, 14, 2, S[3]); };
    leg(b, -7, U[1], U[1]);
    { const bx = -20 + ln, by = sy + 12, hx = open ? bx + 4 : bx - 5, hy = open ? -6 : by + 27; limb(g, K[1], bx, by, 13, hx - 3, (by + hy) / 2, 10); limb(g, K[1], hx - 3, (by + hy) / 2, 10, hx, hy, 9); D(g, hx, hy + 2, 6, K[2]); }
    leg(r, 7, U[3], U[2]);
    // torso de caldera remachada
    P(g, S[1], [-24 + ln, sy + 6, -14 + ln, sy - 5, 10 + ln, sy - 5, 21 + ln * 0.8, sy + 8, 18, -24 + y * 0.7, -16, -22 + y * 0.7, -25 + ln * 0.7, sy + 22]); P(g, S[2], [2 + ln, sy - 4, 10 + ln, sy - 5, 21 + ln * 0.8, sy + 8, 18, -24 + y * 0.7, 8, -24 + y * 0.7]);
    for (const u of [8, 24]) { L(g, -23 + ln * 0.8, sy + u, 19 + ln * 0.7, sy + u - 2, 2, S[0]); for (let i = -20; i < 19; i += 6) R(g, i + ln * 0.8, sy + u - 4, 2, 2, S[3]); } P(g, PAL.wood[2], [-9, -28 + y * 0.7, 15, -29 + y * 0.7, 13, -12 + y * 0.4, ...rag(12, -10 + y * 0.3, -8, -11 + y * 0.3, 4, 3)]); // mandil
    { const fx = -9 + ln, fy = sy + 17, q = open ? 11 : 7; D(g, fx, fy, q + 2, PAL.ink); D(g, fx, fy, q, open ? E[2] : E[0]); if (open) { star(g, E[3], fx, fy, 6, 14, 7, f + 1); D(g, fx, fy, 5, E[4]); } else { for (let i = -5; i < 7; i += 4) R(g, fx + i, fy - 6, 2, 13, S[0]); R(g, fx - 3, fy, 2, 3, E[2]); } }
    // cabeza pequeña con yelmo y lámpara
    const hx = 9 + ln, hy = sy - 7 + (open ? 7 : 0); P(g, K[2], [hx - 6, hy - 6, hx + 8, hy - 7, hx + 11, hy + 2, hx + 6, hy + 8, hx - 4, hy + 7]); P(g, PAL.ink, [hx, hy - 2, hx + 10, hy - 2, hx + 9, hy + 1, hx, hy + 1]); R(g, hx + 5, hy - 2, 4, 2, open ? E[3] : PAL.violet[4]); for (let i = 0; i < 4; i++) R(g, hx + 1 + i * 2, hy + 3, 1, 3, PAL.ink);
    P(g, S[2], [hx - 10, hy - 4, hx - 7, hy - 13, hx + 1, hy - 17, hx + 9, hy - 12, hx + 13, hy - 5]); P(g, S[3], [hx + 1, hy - 16, hx + 8, hy - 12, hx + 9, hy - 7, hx + 3, hy - 9]); D(g, hx + 9, hy - 10, 3, PAL.ink); D(g, hx + 9, hy - 10, 2, open ? E[1] : E[4]);
    // brazo del escudo
    const bx = 17 + ln * 0.8, by = sy + 8, gx = open ? 31 : up ? 25 : 27 + (ch ? 6 : 0), gy = open ? -13 : up ? sy - 20 : sy + 24; limb(g, K[2], bx, by, 14, (bx + gx) / 2 + 4, (by + gy) / 2 + 2, 11); limb(g, K[3], (bx + gx) / 2 + 4, (by + gy) / 2 + 2, 10, gx, gy, 10);
    const q = (...p) => spin(p, open ? 1.25 : up ? -0.35 : ch ? 0.12 : 0, gx + 3, gy); P(g, S[1], q(-4, -30, 9, -28, 11, 24, -4, 27)); P(g, S[2], q(-2, -27, 7, -25, 8, 21, -2, 24)); P(g, S[0], q(0, -14, 6, -13, 6, 2, 0, 3)); for (let i = -12; i < 2; i += 4) P(g, E[ch || up ? 2 : 0], q(1, i, 5, i, 5, i + 2, 1, i + 2)); for (const u of [-24, 8, 20]) P(g, S[4], q(1, u, 3, u, 3, u + 2, 1, u + 2)); P(g, S[4], q(9, -28, 11, -28, 11, 24, 10, 24));
  },
};
