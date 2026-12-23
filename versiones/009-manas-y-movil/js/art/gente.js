// PERSONAJES NO JUGADORES. Un solo dibujante y una ficha por persona (look, en data/gente.js): así cada vecino
// tiene silueta propia sin repetir código. f: 0-3, respiración.
const Gente = {
  draw(g, k, f) {
    if (k.dog) return this.dog(g, f); if (k.shadow) return this.shade(g, f);
    const C = DYE[k.coat] || DYE.marron, W = PAL.wood, c = [0, 0, 1, 1][f], w = k.fat ? 5 : k.thin ? -2 : 0, s = k.child ? 0.72 : 1, H = k.child ? -12 : k.thin ? 5 : 0, hip = -21 - H * 0.6 + c * 0.5, sy = -40 - H + c, hx = 3, hy = sy - 9 * (k.child ? 0.9 : 1), dress = k.skirt;
    if (k.prop === 'pala') { L(g, -15, 0, -11, sy - 14, 3, W[4]); P(g, PAL.steel[3], [-21, sy - 14, -21, sy - 28, -13, sy - 33, -4, sy - 28, -5, sy - 13]); } if (k.prop === 'pico') { L(g, -14, 0, -10, sy - 10, 3, W[3]); P(g, PAL.steel[3], [-24, sy - 6, -14, sy - 14, -2, sy - 13, 5, sy - 4, -6, sy - 9, -14, sy - 9]); }
    // piernas o falda
    if (dress) { P(g, C[0], [-7 - w * 0.6, hip - 3, 8 + w * 0.6, hip - 4, 15 + w * 0.6, -3, ...rag(14 + w * 0.6, -1, -14 - w * 0.6, -1, 7, 2, f), -14 - w * 0.6, -4]); P(g, C[1], [1, hip - 4, 8 + w * 0.6, hip - 4, 15 + w * 0.6, -3, 4, -2]); for (const x of [-5, 4]) L(g, x * 0.6, hip, x * 1.6, -4, 1, C[0]); }
    else { thinLeg(g, -3, hip, [-6, 0], 10 * s + H * 0.2, PAL.earth[1], PAL.earth[0], W[0], W[2], 6 + w * 0.4); thinLeg(g, 3, hip, [6, 0], 10 * s + H * 0.2, PAL.earth[2], PAL.earth[1], W[1], W[3], 6 + w * 0.4); }
    this.arm(g, -5 - w * 0.5, sy + 4, -9 - w, hip + 2, C[0]);
    P(g, C[1], [-8 - w, sy, 5 + w * 0.4, sy - 2, 9 + w, sy + 6, 8 + w * 1.4, hip + (dress ? -2 : 4), -8 - w * 1.2, hip + (dress ? -1 : 6), -10 - w, sy + 8]); P(g, C[0], [-8 - w, sy, -3 - w, sy - 1, -4 - w, hip + (dress ? -1 : 5), -8 - w * 1.2, hip + (dress ? -1 : 6), -10 - w, sy + 8]); P(g, C[2], [3 + w * 0.4, sy - 1, 6 + w * 0.5, sy, 8 + w, hip, 5 + w, hip + 1]);
    if (!k.apron && !dress) { P(g, PAL.bone[1], [0, sy, 5, sy - 1, 3, sy + 10]); L(g, 2, sy + 10, 3 + w * 0.5, hip + 2, 1, C[0]); } if (k.hat === 'toca' || k.coat === 'negro' && k.thin) R(g, 1, sy + 1, 3, 9, PAL.bone[3]);
    if (k.apron) { P(g, PAL.bone[1], [-2, sy + 6, 7 + w * 0.6, sy + 5, 10 + w, hip + 12, 6, hip + 15, -4, hip + 14]); P(g, PAL.bone[2], [3, sy + 6, 7 + w * 0.6, sy + 5, 10 + w, hip + 12, 5, hip + 12]); L(g, -8 - w, hip - 2, 9 + w, hip - 4, 1, W[3]); } else P(g, W[2], [-8 - w * 1.2, hip - 2, 8 + w * 1.3, hip - 4, 8 + w * 1.3, hip - 1, -8 - w * 1.2, hip + 2]);
    if (k.badge) { star(g, PAL.ember[3], 5, sy + 8, 2, 5, 5, 1); D(g, 5, sy + 8, 1, W[2]); } if (k.gun) { P(g, W[3], [5, hip - 2, 9, hip - 3, 11, hip + 8, 7, hip + 9]); R(g, 8, hip - 6, 3, 5, PAL.steel[3]); }
    // cabeza
    const Y = hy; if (k.back) { D(g, hx - 1, Y - 2, 7, PAL.earth[1]); } else {
      P(g, PAL.skin[1], [hx - 5, Y - 7, hx + 4, Y - 8, hx + 8, Y - 3, hx + 5, Y - 1, hx + 5, Y + 3, hx + 1, Y + 5, hx - 4, Y + 3]); P(g, PAL.skin[2], [hx + 1, Y - 6, hx + 6, Y - 3, hx + 4, Y + 2, hx + 1, Y + 1]); R(g, hx + 3, Y - 4, 1, 2, PAL.ink); L(g, hx + 2, Y + 2, hx + 5, Y + 1, 1, PAL.skin[0]);
      if (k.glasses) { O(g, hx + 4, Y - 3, 2.5, PAL.steel[4]); L(g, hx - 3, Y - 4, hx + 1, Y - 4, 1, PAL.steel[3]); } if (k.beard) { const B = k.hat === 'copa' || k.hat === 'capucha' ? PAL.bone[2] : PAL.earth[2]; P(g, B, [hx - 4, Y, hx + 1, Y + 1, hx + 6, Y, hx + 6, Y + 5, hx + 1, Y + 11, hx - 4, Y + 6]); }
    }
    const hair = PAL.earth; if (k.hair === 'trenza') { P(g, hair[1], [hx - 7, Y - 8, hx + 4, Y - 9, hx + 1, Y - 5, hx - 3, Y - 3, hx - 4, Y + 4, hx - 8, Y]); for (let i = 0; i < 5; i++) D(g, hx - 6 - i * 0.6, Y + 4 + i * 4, 2.5 - i * 0.2, hair[i % 2 + 1]); R(g, hx - 9, Y + 22, 4, 2, PAL.crimson[2]); } else if (k.hair === 'mono') { P(g, hair[2], [hx - 7, Y - 8, hx, Y - 11, hx + 6, Y - 7, hx, Y - 5, hx - 3, Y + 1, hx - 7, Y]); D(g, hx - 7, Y - 10, 4, hair[2]); R(g, hx - 9, Y - 13, 5, 1, hair[4]); } else if (k.hair === 'corto' || k.hat === 'nada') P(g, k.beard || k.glasses ? hair[2] : hair[1], [hx - 7, Y - 7, hx - 2, Y - 11, hx + 5, Y - 9, hx + 5, Y - 6, hx - 1, Y - 5, hx - 4, Y + 1, hx - 7, Y - 1]);
    this.hat(g, k, hx, Y, C, f); if (k.goggles) { R(g, hx - 6, Y - 8, 14, 2, W[1]); D(g, hx + 4, Y - 8, 3, PAL.sand[2]); D(g, hx + 4, Y - 8, 1.5, PAL.ember[4]); }
    // brazo delantero y lo que lleve
    const hand = { pala: [-11, sy + 14], pico: [-9, sy + 16], guitarra: [12, hip - 4], mecha: [15, sy + 6], cartel: [14, sy + 10], baston: [15, sy + 14], vela: [14, sy + 9] }[k.prop] || (k.apron ? [9 + w, hip] : [11 + w, hip + 1]);
    if (k.prop === 'guitarra') { D(g, 3, hip - 1, 9, W[3]); D(g, 12, hip - 6, 7, W[4]); D(g, 8, hip - 3, 3, PAL.ink); L(g, 14, hip - 8, 29, hip - 21, 3, W[2]); L(g, 2, hip, 29, hip - 21, 1, PAL.bone[3]); }
    if (k.prop === 'cartel') { this.arm(g, 4 + w * 0.5, sy + 4, ...hand, C[2]); P(g, PAL.bone[3], [11, sy - 4, 26, sy - 5, 27, sy + 15, 12, sy + 16]); D(g, 19, sy + 5, 4, PAL.earth[2]); R(g, 14, sy - 2, 10, 2, PAL.crimson[2]); R(g, 14, sy + 11, 10, 1, PAL.ink); return; }
    this.arm(g, 4 + w * 0.5, sy + 4, ...hand, C[2]);
    if (k.prop === 'mecha') { limb(g, PAL.crimson[2], 14, sy + 6, 5, 21, sy - 1, 5); L(g, 22, sy - 2, 25, sy - 6, 1, PAL.sand[4]); D(g, 25, sy - 7, 1 + f % 2, PAL.ember[3]); } if (k.prop === 'baston') { L(g, 15, 0, 15, sy - 6, 3, W[4]); O(g, 12, sy - 8, 4, W[4], 3.1, 6.3, 3); } if (k.prop === 'vela') { R(g, 13, sy + 1, 4, 8, PAL.bone[3]); P(g, PAL.ember[3], [13, sy, 15, sy - 6 - f % 2, 17, sy]); }
  },
  arm(g, x, y, hx, hy, c) { const [ex, ey] = joint(x, y, hx, hy, 11, -1); limb(g, c, x, y, 6, ex, ey, 5); limb(g, c, ex, ey, 5, hx, hy, 4); D(g, hx, hy, 2.5, PAL.skin[2]); },
  hat(g, k, x, y, C) {
    const N = DYE.negro, W = PAL.wood, S = PAL.sand; switch (k.hat) {
      case 'copa': P(g, N[1], [x - 7, y - 7, x - 7, y - 24, x + 7, y - 25, x + 6, y - 7]); P(g, N[2], [x + 2, y - 8, x + 3, y - 24, x + 7, y - 25, x + 6, y - 8]); R(g, x - 7, y - 11, 14, 3, PAL.violet[2]); R(g, x - 12, y - 8, 25, 3, N[1]); break;
      case 'vaquero': P(g, W[2], [x - 8, y - 7, x - 6, y - 17, x - 1, y - 15, x + 4, y - 18, x + 8, y - 7]); R(g, x - 7, y - 10, 15, 2, C[2]); P(g, W[3], [x - 18, y - 9, x - 11, y - 6, x + 11, y - 7, x + 18, y - 10, x + 13, y - 4, x - 13, y - 4]); break;
      case 'paja': P(g, S[3], [x - 7, y - 7, x - 5, y - 15, x + 5, y - 15, x + 7, y - 7]); R(g, x - 7, y - 10, 14, 2, PAL.crimson[2]); P(g, S[3], [x - 18, y - 6, x - 9, y - 8, x + 9, y - 8, x + 18, y - 6, x + 9, y - 4, x - 9, y - 4]); break;
      case 'bombin': P(g, N[1], [x - 7, y - 7, x - 6, y - 14, x, y - 17, x + 6, y - 14, x + 7, y - 7]); R(g, x - 11, y - 8, 22, 3, N[2]); break;
      case 'minero': P(g, S[1], [x - 9, y - 6, x - 6, y - 14, x, y - 17, x + 7, y - 14, x + 12, y - 6]); P(g, S[2], [x + 1, y - 16, x + 7, y - 13, x + 9, y - 8, x + 2, y - 8]); D(g, x + 8, y - 12, 3, PAL.ink); D(g, x + 8, y - 12, 2, PAL.ember[3]); break;
      case 'capucha': P(g, C[0], [x - 10, y + 7, x - 9, y - 8, x - 2, y - 14, x + 6, y - 10, x + 8, y - 6, x - 1, y - 6, x - 4, y + 2, x - 3, y + 9]); P(g, C[1], [x - 9, y - 8, x - 2, y - 14, x + 6, y - 10, x + 8, y - 6, x - 1, y - 7]); break;
      case 'toca': P(g, N[0], [x - 10, y + 13, x - 9, y - 8, x - 2, y - 13, x + 6, y - 9, x + 2, y - 7, x - 4, y - 5, x - 4, y + 10]); P(g, PAL.bone[3], [x - 5, y - 9, x + 5, y - 9, x + 6, y - 6, x - 3, y - 5, x - 3, y + 4, x + 2, y + 7, x - 5, y + 8]); break;
    }
  },
  dog(g, f) { const C = PAL.sand, w = f % 2 * 3; for (const [x, k] of [[-11, 1], [-7, 2], [7, 1], [11, 2]]) limb(g, C[k - 1], x, -12, 5, x + (k - 1.5) * 2, -2, 4); P(g, C[2], [-15, -18, -8, -22, 8, -21, 14, -17, 12, -9, -13, -10]); P(g, C[1], [-15, -18, -4, -16, 6, -11, -13, -10]); L(g, -14, -18, -22, -24 - w, 3, C[2]); P(g, C[2], [9, -20, 13, -29, 22, -28, 28, -23, 27, -20, 18, -18, 13, -14]); P(g, C[1], [12, -27, 11, -20, 16, -23]); R(g, 26, -24, 3, 2, PAL.ink); R(g, 20, -26, 2, 2, PAL.ink); if (w) R(g, 22, -19, 2, 3, PAL.crimson[3]); },
  shade(g, f) { const V = PAL.violet, w = Math.sin(f / 4 * TAU) * 2; P(g, '#0d0a14', [-9, -44, 7, -46, 11, -20, 9 + w, 0, 3, -5, -3 - w, 1, -8, -4, -13, 0, -12, -22]); P(g, V[1], [2, -45, 7, -46, 11, -20, 6, -12]); D(g, 2, -51, 7, '#0d0a14'); R(g, 4, -53, 2, 2, V[4]); P(g, '#0d0a14', [-6, -57, -5, -68, 0, -66, 5, -69, 9, -57]); P(g, V[1], [-16, -57, 19, -58, 14, -54, -11, -54]); },
};
