// EVARISTO VENTURA: frac verde, chistera, papada y una caja fuerte por vientre. Lienzo grande, pies en (0, 0)
Beasts.has.ventura = 1;
Beasts.ventura = function (g, a, f) {
  const C = ['#0f1712', '#1f3024', '#34503a', '#587a55'], G1 = PAL.sand, S = PAL.steel, E = PAL.ember, K = PAL.skin || PAL.dead, B = PAL.bone, t = f / 8 * TAU;
  const open = a === 'open' || a === 'hurt' || a === 'broken', ch = a === 'charge' || a === 'brace', roar = a === 'scream', slam = a === 'slam', thr = a === 'throw' || a === 'cast', run = a === 'run';
  const br = run ? Math.abs(Math.sin(t)) * -4 : [0, 1, 2, 1][f % 4], ln = ch ? 14 : open ? -4 : slam ? -6 : 0, y0 = -74 + br + (ch ? 12 : 0);
  // piernas cortas con polainas
  for (const [x, p] of [[-18, 0], [16, Math.PI]]) { const s = run || a === 'charge' ? Math.sin(t * (a === 'charge' ? 2 : 1) + p) * 11 : 0; limb(g, C[0], x + ln * 0.3, -30 + br, 20, x + s * 0.5, -15, 15); limb(g, C[1], x + s * 0.5, -15, 14, x + s, -5, 11); P(g, B[2], [x + s - 7, -10, x + s + 7, -10, x + s + 8, -4, x + s - 7, -4]); P(g, PAL.ink, [x + s - 9, -5, x + s + 9, -5, x + s + 17, 0, x + s - 9, 0]); }
  // faldones del frac
  P(g, C[0], [-38 + ln, y0 + 20, -20, -22, ...rag(-24, -10, -50 - (ch ? 12 : 0), -14, 5, 4, f)]);
  const arm = (x, y, hx, hy, k, w) => { const [ex, ey] = joint(x, y, hx, hy, 26, -1); limb(g, C[k], x, y, w, ex, ey, w - 4); limb(g, C[k + 1], ex, ey, w - 4, hx, hy, w - 7); P(g, B[4], [hx - 7, hy - 5, hx + 6, hy - 7, hx + 7, hy + 2, hx - 6, hy + 4]); D(g, hx + 1, hy + 4, 7, K[2]); for (let i = 0; i < 3; i++) D(g, hx - 3 + i * 4, hy + 9, 2, i === 1 ? E[4] : K[3] || K[2]); };
  const back = thr ? [-44, y0 - 30] : roar ? [-54, y0 - 34] : ch ? [-18, y0 + 46] : [-46, y0 + 48]; arm(-30 + ln, y0 + 4, back[0] + ln, back[1], 0, 22);
  if (thr) for (let i = 0; i < 4; i++) P(g, i % 2 ? B[3] : B[4], [back[0] - 12 + i * 6, back[1] - 10 - i * 4, back[0] + i * 6, back[1] - 14 - i * 4, back[0] + 3 + i * 6, back[1] + 2 - i * 4, back[0] - 9 + i * 6, back[1] + 5 - i * 4]);
  // corpachón
  P(g, C[1], [-34 + ln, y0 - 4, -12 + ln, y0 - 18, 18 + ln, y0 - 18, 36 + ln, y0 - 2, 44 + ln * 0.7, y0 + 30, 36, -26 + br, 6, -18 + br, -32, -24 + br, -44 + ln * 0.6, y0 + 28]); P(g, C[2], [18 + ln, y0 - 18, 36 + ln, y0 - 2, 44 + ln * 0.7, y0 + 30, 36, -26 + br, 28, -26, 34, y0 + 26, 24 + ln, y0]); P(g, C[3], [26 + ln, y0 - 12, 36 + ln, y0 - 1, 41 + ln * 0.7, y0 + 16, 36 + ln, y0 + 10]);
  P(g, B[3], [-8 + ln, y0 - 17, 18 + ln, y0 - 17, 12 + ln, y0 + 2, 0 + ln, y0 + 2]); P(g, PAL.crimson[2], [-2 + ln, y0 - 14, 6 + ln, y0 - 10, 14 + ln, y0 - 14, 14 + ln, y0 - 5, 6 + ln, y0 - 9, -2 + ln, y0 - 5]);
  // la caja: marco de hierro remachado, puerta redonda con rueda
  const cx = 6 + ln * 0.6, cy = y0 + 28; P(g, PAL.ink, [cx - 28, cy - 24, cx + 28, cy - 25, cx + 30, cy + 25, cx - 27, cy + 25]); P(g, S[1], [cx - 26, cy - 22, cx + 26, cy - 23, cx + 28, cy + 23, cx - 25, cy + 23]); P(g, S[2], [cx + 4, cy - 22, cx + 26, cy - 23, cx + 28, cy + 23, cx + 8, cy + 23]); for (const [x, y] of [[-22, -18], [22, -19], [24, 19], [-21, 19]]) D(g, cx + x, cy + y, 2, S[4]);
  if (open) {
    D(g, cx, cy, 21, PAL.ink); D(g, cx, cy, 18, E[1]); D(g, cx + 1, cy + 2, 13, E[2]); star(g, E[3], cx, cy + 1, 6, 16, 9, f); D(g, cx, cy + 1, 6, E[4]); D(g, cx, cy, 2, '#ffffff'); for (let i = 0; i < 6; i++) R(g, cx - 14 + i * 5, cy + 11 - (i * 7 % 4), 5, 3, i % 2 ? E[4] : G1[4]);
    P(g, PAL.ink, [cx + 21, cy - 24, cx + 35, cy - 19, cx + 36, cy + 20, cx + 21, cy + 24]); P(g, S[3], [cx + 23, cy - 20, cx + 33, cy - 16, cx + 34, cy + 17, cx + 23, cy + 20]); P(g, S[4], [cx + 30, cy - 17, cx + 33, cy - 16, cx + 34, cy + 17, cx + 31, cy + 18]);
  } else { D(g, cx, cy, 21, PAL.ink); D(g, cx, cy, 19, S[2]); D(g, cx + 1, cy - 1, 16, S[3]); O(g, cx, cy, 18, S[4], 4, 6, 2); const u = ch ? f * 0.8 : roar ? f * 0.5 : 0.4; for (let i = 0; i < 5; i++) L(g, cx, cy, cx + Math.cos(u + i * TAU / 5) * 13, cy + Math.sin(u + i * TAU / 5) * 13, 3, G1[2]); O(g, cx, cy, 10, G1[4], 0, TAU, 2); D(g, cx, cy, 4, E[3]); D(g, cx, cy - 1, 2, E[4]); }
  L(g, cx - 34, cy - 14, cx - 22, cy - 4, 2, G1[4]); // leontina
  // cabeza
  const hx = 8 + ln * 1.4, hy = y0 - 32 + (open ? 5 : 0), m = roar || slam ? 9 : open ? 7 : 2 + (f & 1); P(g, K[1], [hx - 18, hy + 8, hx - 14, hy + 20, hx + 14, hy + 20, hx + 20, hy + 8, hx + 10, hy, hx - 12, hy]); P(g, K[2], [hx - 15, hy - 14, hx + 13, hy - 15, hx + 18, hy - 2, hx + 17, hy + 11, hx + 4, hy + 16, hx - 13, hy + 10]); P(g, K[3] || K[2], [hx + 4, hy - 14, hx + 13, hy - 14, hx + 18, hy - 2, hx + 16, hy + 7, hx + 8, hy + 2]);
  P(g, PAL.ink, [hx, hy + 7, hx + 15, hy + 6, hx + 13, hy + 7 + m, hx + 2, hy + 8 + m]); for (let i = 0; i < 3; i++) R(g, hx + 3 + i * 4, hy + 7, 2, 2, i === 1 ? E[4] : B[4]); P(g, B[2], [hx - 4, hy + 6, hx + 8, hy + 1, hx + 21, hy + 5, hx + 23, hy + 1, hx + 9, hy - 2, hx - 5, hy + 2]);
  D(g, hx + 2, hy - 5, 4, PAL.ink); D(g, hx + 2, hy - 5, 2, E[3]); O(g, hx + 12, hy - 5, 6, G1[4], 0, TAU, 2); D(g, hx + 12, hy - 5, 4, E[4]); L(g, hx + 17, hy - 2, hx + 21, hy + 16, 1, G1[3]); P(g, C[0], [hx - 3, hy - 10, hx + 7, hy - 8, hx + 7, hy - 11, hx - 3, hy - 13]);
  P(g, C[0], [hx - 15, hy - 12, hx - 18, hy - 44, hx + 15, hy - 47, hx + 14, hy - 13]); P(g, C[2], [hx + 5, hy - 14, hx + 5, hy - 45, hx + 14, hy - 46, hx + 13, hy - 14]); P(g, G1[3], [hx - 16, hy - 22, hx + 14, hy - 23, hx + 14, hy - 17, hx - 16, hy - 16]); P(g, C[0], [hx - 27, hy - 15, hx + 27, hy - 17, hx + 25, hy - 11, hx - 25, hy - 9]); L(g, hx - 24, hy - 15, hx + 25, hy - 17, 1, C[3]);
  // brazo delantero y bastón con pomo de moneda
  const h = slam ? [30, y0 - 46] : thr ? [58, y0 - 14] : roar ? [60, y0 - 30] : ch ? [56, y0 + 34] : open ? [66, y0 + 12] : [54, y0 + 38], u = slam ? -2.2 : ch ? 0.1 : roar ? -1.1 : thr ? -0.6 : open ? 1.2 : 1.5, q = (...p) => spin(p, u, h[0] + ln, h[1]); P(g, PAL.ink, q(-12, -4, 46, -4, 46, 4, -12, 4)); P(g, PAL.wood[3], q(-10, -2, 44, -2, 44, 2, -10, 2)); D(g, ...q(-14, 0), 8, PAL.ink); D(g, ...q(-14, 0), 6, E[3]); D(g, ...q(-15, -1), 3, E[4]); arm(30 + ln, y0 + 4, h[0] + ln, h[1], 1, 24);
};
