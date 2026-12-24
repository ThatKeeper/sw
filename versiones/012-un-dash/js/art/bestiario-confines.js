// Dibujo del coyote, el recaudador y del sereno. Mismas reglas que bestiario.js
Object.assign(Beasts.has, { coyote: 1, recaudador: 1, sereno: 1 });
Object.assign(Beasts, {
  // Coyote de ceniza: puro costillar, brasas en las rendijas y lomo erizado
  coyote(g, a, f) {
    const K = ['#1c1613', '#3a2d25', '#5d4a3b', '#8b7259'], E = PAL.ember, t = f / 8 * TAU, run = a === 'run', leap = a === 'leap' || a === 'air', wind = a === 'wind', rest = a === 'rest' || a === 'hurt' || a === 'broken', c = run ? Math.abs(Math.sin(t)) * -3 : wind ? 5 : leap ? -3 : [0, 1, 1, 0][f % 4], y = -19 + c;
    const leg = (x, ph, k) => { const s = run ? Math.sin(t + ph) * 10 : leap ? (x > 0 ? 11 : -12) : wind ? (x > 0 ? 5 : -3) : 0, up = run ? Math.max(0, Math.cos(t + ph)) * -5 : leap ? -6 : 0, kx = x + s * 0.4 + (x > 0 ? 1 : -3), ky = (y + 3) * 0.45; limb(g, K[k], x, y + 3, 6, kx, ky, 4); limb(g, K[k], kx, ky, 3.5, x + s, up - 1, 2.5); P(g, K[k], [x + s - 2, up, x + s, up - 3, x + s + 5, up - 1, x + s + 5, up]); };
    leg(-13, 2.6, 0); leg(11, 0.6, 0);
    const w = Math.sin(f / 4 * TAU) * 3; P(g, K[1], [-15, y - 3, -25, y - 6 + w, -35, y + (run || leap ? -7 : 6) + w, -27, y + 3 + w, -15, y + 3]); P(g, K[3], [-30, y - 2 + w, -35, y + (run || leap ? -7 : 6) + w, -28, y + 2 + w]);
    P(g, K[1], [-17, y - 4, -8, y - 8, 9, y - 9, 16, y - 5, 15, y + 5, 7, y + 7, -5, y + 1, -14, y + 4]); P(g, K[2], [-15, y - 4, -7, y - 7, 9, y - 8, 14, y - 5, 5, y - 3, -9, y - 2]); for (let i = 0; i < 7; i++) P(g, K[0], [-12 + i * 4, y - 6, -13 + i * 4, y - 11 - (i % 2) * 2 - (wind ? 3 : 0), -8 + i * 4, y - 6]);
    for (let i = 0; i < 4; i++) L(g, -4 + i * 4, y - 2, -3 + i * 4, y + 4, 1, i % 2 ? E[2] : E[1]);
    leg(-10, 0, 2); leg(13, 3.4, 2);
    const hx = 21 + (wind ? -3 : leap ? 3 : 0), hy = y - 9 + (wind ? 5 : rest ? 5 : 0), open = wind || leap ? 5 : 0; P(g, K[1], [9, y - 7, hx - 4, hy - 5, hx + 1, hy + 4, 12, y + 4]); P(g, K[2], [hx - 5, hy - 5, hx + 2, hy - 7, hx + 7, hy - 2, hx + 16, hy, hx + 16, hy + 2, hx + 4, hy + 4, hx - 4, hy + 3]); P(g, K[1], [hx, hy + 3 + open * 0.3, hx + 13, hy + 3 + open, hx + 11, hy + 5 + open, hx - 2, hy + 5]); if (open) for (let i = 0; i < 3; i++) R(g, hx + 6 + i * 3, hy + 2, 1, 3, PAL.bone[4]);
    for (const [x, k] of [[-3, 1], [1, 2]]) P(g, K[k], [hx + x - 3, hy - 4, hx + x - 4 - open * 0.6, hy - 14 + open, hx + x + 3, hy - 6]); R(g, hx + 14, hy - 1, 3, 2, PAL.ink); R(g, hx + 4, hy - 3, 3, 2, E[3]); R(g, hx + 5, hy - 3, 1, 1, E[4]);
  },
  // Recaudador: levita negra, chistera, visera verde de contable y maletín que muerde
  recaudador(g, a, f) {
    const C = DYE.negro, q = this.body(g, a, f, { coat: C, pants: [DYE.gris[0], DYE.gris[1]], tall: 4, tail: 1 }), { sx, sy, hip, hx, hy } = q, S = PAL.sand, B = PAL.bone;
    this.arm(g, sx - 5, sy + 4, sx - 9 + (a === 'run' ? Math.sin(q.t) * 6 : 0), hip + 1, C[0]);
    P(g, C[1], [sx - 8, sy - 1, sx + 5, sy - 2, sx + 8, sy + 6, 8, hip + 3, -9, hip + 4, sx - 10, sy + 7]); P(g, B[3], [sx + 1, sy - 1, sx + 5, sy - 1, sx + 5, sy + 8, sx + 2, sy + 10]); L(g, sx + 3, sy, sx + 4, sy + 9, 2, DYE.verde[2]); P(g, C[2], [sx + 5, sy - 1, sx + 8, sy + 6, 9, hip + 2, 6, hip + 2]); for (const i of [0, 5]) R(g, sx + 3, sy + 12 + i, 2, 2, S[4]);
    this.head(g, hx, hy, [PAL.dead[1], PAL.dead[2], PAL.dead[3]]); R(g, hx + 1, hy - 4, 8, 2, '#5f8f4a'); P(g, '#7fb562', [hx - 1, hy - 7, hx + 12, hy - 6, hx + 10, hy - 3, hx - 1, hy - 4]);
    P(g, C[0], [hx - 7, hy - 7, hx - 8, hy - 25, hx + 7, hy - 26, hx + 7, hy - 7]); P(g, C[2], [hx + 2, hy - 25, hx + 6, hy - 25, hx + 6, hy - 8, hx + 3, hy - 8]); R(g, hx - 7, hy - 11, 14, 3, DYE.verde[2]); P(g, C[0], [hx - 13, hy - 9, hx + 13, hy - 10, hx + 12, hy - 6, hx - 12, hy - 6]);
    const w = { wind: [-15, 3], lunge: [24, 9], cast: [16, -4], hurt: [-10, 2] }[a] || [9, 19], x = sx + w[0], y = sy + w[1]; this.arm(g, sx + 3, sy + 4, x, y, C[2]);
    if (a === 'cast') for (let i = 0; i < 3; i++) P(g, i % 2 ? B[3] : B[4], [x + i * 3, y - 9 + i * 4, x + 9 + i * 3, y - 11 + i * 4, x + 11 + i * 3, y - 5 + i * 4, x + 2 + i * 3, y - 3 + i * 4]);
    else { R(g, x - 8, y + 2, 18, 13, PAL.wood[2]); R(g, x - 8, y + 2, 18, 3, PAL.wood[4]); R(g, x - 1, y + 6, 4, 4, S[4]); O(g, x + 1, y + 2, 4, PAL.wood[3], Math.PI, TAU, 2); if (a === 'lunge' || a === 'wind') for (let i = 0; i < 4; i++) P(g, B[4], [x - 7 + i * 4, y + 2, x - 5 + i * 4, y - 3, x - 3 + i * 4, y + 2]); }
  },
  // Sereno: capote con esclavina, gorra, chuzo y farol. Donde debería haber cara hay una esfera de reloj sin agujas
  sereno(g, a, f) {
    const C = ['#17191f', '#2b3038', '#4a515a'], q = this.body(g, a, f, { coat: C, pants: [PAL.earth[0], PAL.earth[1]], tall: 5, tail: 1 }), { sx, sy, hip, hx, hy } = q, E = PAL.ember, S = PAL.steel, cast = a === 'cast';
    const lx = cast ? sx - 13 : sx - 13, ly = cast ? sy - 16 : sy + 14; this.arm(g, sx - 5, sy + 4, lx, ly, C[0]);
    P(g, C[1], [sx - 8, sy, sx + 6, sy - 1, sx + 8, sy + 8, 10, hip + 8, ...rag(9, hip + 10, -11, hip + 12, 5, 3, f), sx - 10, sy + 8]); L(g, sx + 1, sy + 8, 1, hip + 8, 1, C[0]);
    P(g, C[2], [sx - 11, sy + 8, sx - 8, sy - 4, sx + 6, sy - 5, sx + 11, sy + 8, sx, sy + 11]); P(g, C[1], [sx - 11, sy + 8, sx - 8, sy - 4, sx - 3, sy - 4, sx - 4, sy + 10]); for (const i of [0, 4]) R(g, sx + 3, sy + i, 2, 2, PAL.sand[4]);
    D(g, hx + 1, hy - 2, 9, PAL.sand[1]); D(g, hx + 1, hy - 2, 7, cast ? E[4] : PAL.bone[4]); for (let i = 0; i < 8; i++) { const u = i / 8 * TAU; R(g, hx + Math.cos(u) * 5.5, hy - 3 + Math.sin(u) * 5.5, 1, i % 2 ? 1 : 2, PAL.ink); } D(g, hx + 1, hy - 2, 1.5, PAL.ink);
    P(g, C[0], [hx - 9, hy - 8, hx - 8, hy - 15, hx + 8, hy - 16, hx + 9, hy - 8]); P(g, C[2], [hx + 1, hy - 15, hx + 8, hy - 16, hx + 9, hy - 9, hx + 2, hy - 9]); P(g, PAL.ink, [hx - 9, hy - 9, hx + 14, hy - 9, hx + 12, hy - 6, hx - 8, hy - 6]);
    R(g, lx - 5, ly + 2, 11, 14, S[1]); R(g, lx - 3, ly + 4, 7, 10, cast ? E[4] : E[3]); R(g, lx - 1, ly + 7, 3, 5, E[4]); R(g, lx - 5, ly + 1, 11, 2, S[3]); O(g, lx, ly, 4, S[3], Math.PI, TAU, 2);
    const k = { wind: [-7, 8, 0], lunge: [21, 9, 0], cast: [14, 6, -1.45], hurt: [6, 8, -0.8], open: [12, 14, 0.5] }[a] || [13, 10, -1.35], x = sx + k[0], y = sy + k[1], r = (...p) => spin(p, k[2], x, y);
    P(g, PAL.wood[3], r(-24, -1, 26, -1, 26, 2, -24, 2)); P(g, S[4], r(26, -5, 39, 0, 26, 5, 29, 0)); this.arm(g, sx + 4, sy + 4, x, y, C[2]);
  },
});
