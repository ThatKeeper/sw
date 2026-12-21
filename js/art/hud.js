// HUD: hierro viejo, madera y tinta. El tambor es el protagonista.
const Hud = {
  frame() { // placa de madera con cantoneras de hierro, horneada una vez
    if (this.plate) return this.plate; const [c, g] = mkCanvas(130, 134), r = seeded(5), W = PAL.wood, S = PAL.steel;
    P(g, PAL.ink, [4, 9, 20, 5, 60, 8, 98, 4, 124, 9, 127, 40, 123, 82, 127, 124, 90, 129, 44, 126, 6, 130, 3, 90, 7, 50]); P(g, W[1], [7, 12, 22, 8, 60, 11, 98, 7, 121, 12, 124, 40, 120, 82, 124, 121, 90, 126, 44, 123, 9, 127, 6, 90, 10, 50]);
    for (const y of [41, 80]) L(g, 8, y, 121, y + 2, 1, W[0]); for (let i = 0; i < 46; i++) { const x = 10 + r() * 96, y = 14 + r() * 108; L(g, x, y, x + 6 + r() * 14, y + r() * 2, 1, r() < 0.6 ? W[0] : W[2]); } L(g, 8, 12, 120, 11, 1, W[3]);
    for (const [x, y, u, v] of [[7, 11, 1, 1], [121, 11, -1, 1], [7, 124, 1, -1], [121, 122, -1, -1]]) { P(g, S[1], [x, y, x + 20 * u, y, x + 14 * u, y + 6 * v, x + 6 * u, y + 14 * v, x, y + 20 * v]); D(g, x + 6 * u, y + 6 * v, 2, S[3]); } D(g, 64, 68, 50, PAL.ink); O(g, 64, 68, 50, W[2], 0, TAU, 1); return this.plate = c;
  },
  chamber(g, x, y, k, i, t) { // una imagen por estado: vacía, viva, gastada, fina
    const m = this.rounds || (this.rounds = []); if (!m[k]) { const [c, q] = mkCanvas(26, 26); this.round(q, 13, 13, k); m[k] = c; }
    g.drawImage(m[k], Math.round(x) - 13, Math.round(y) - 13); if (k === FINE && Math.floor(t * 3 + i) % 6 === 0) star(g, '#ffffff', x + 5, y - 5, 1, 7, 4, i);
  },
  round(g, x, y, k) {
    D(g, x, y, 11, PAL.ink); O(g, x, y, 11, PAL.steel[4], 0.6, 2.4); if (k === EMPTY) { D(g, x, y, 9, '#050203'); O(g, x, y, 8, PAL.steel[1], 3.4, 5.2); return; }
    if (k === SPENT) { D(g, x, y, 9, PAL.wood[2]); O(g, x, y, 8, PAL.wood[3], 3.6, 5.4); D(g, x, y, 3, PAL.ink); L(g, x - 5, y + 3, x + 4, y - 4, 1, PAL.ink); return; }
    const f = k === FINE; D(g, x, y, 10, f ? PAL.ember[4] : PAL.sand[2]); D(g, x, y, 9, f ? PAL.ember[3] : PAL.sand[3]); O(g, x, y, 7, f ? PAL.ember[2] : PAL.sand[1]); O(g, x, y, 8, f ? '#ffffff' : PAL.sand[5], 4, 5.6, 2); D(g, x, y, 3, f ? '#ffffff' : PAL.sand[1]); D(g, x, y, 1.5, f ? PAL.ember[2] : PAL.ink);
  },
  gun(g, t, AH) {
    const p = Game.player, q = p.gun, st = q.state, cx = 72, cy = AH - 74 - Math.round(p.kick * 7), S = PAL.steel; g.drawImage(this.frame(), cx - 64, cy - 68);
    const want = -q.idx * TAU / 6; this.rot = this.rot ?? want; let d = (want - this.rot) % TAU; if (d > Math.PI) d -= TAU; if (d < -Math.PI) d += TAU; this.rot += d * 0.3;
    const goal = st === 'closed' || st === 'closing' ? 0 : st === 'latched' ? 5 : 26; this.off = (this.off ?? 0) + (goal - (this.off ?? 0)) * 0.42; this.jolt = (this.jolt || 0) * 0.82; const x = Math.round(cx + this.off + Math.sin(t * 90) * this.jolt * 2), y = cy;
    // martillo y seguro
    const hm = q.cool > 0.1 ? 0 : -7; P(g, PAL.ink, [cx - 9, cy - 48, cx - 7, cy - 62 + hm, cx + 5, cy - 66 + hm, cx + 11, cy - 60 + hm, cx + 8, cy - 48]); P(g, S[3], [cx - 6, cy - 50, cx - 4, cy - 60 + hm, cx + 5, cy - 63 + hm, cx + 8, cy - 59 + hm, cx + 5, cy - 50]);
    if (st !== 'closed') { L(g, cx - 30, cy, x, cy, 9, PAL.ink); L(g, cx - 30, cy, x, cy, 5, S[2]); }
    // tambor de hierro grabado
    if (!this.drum) { const [c, q] = mkCanvas(96, 96); D(q, 48, 48, 46, PAL.ink); D(q, 48, 48, 43, S[1]); D(q, 48, 47, 41, S[2]); D(q, 49, 46, 36, S[3]); O(q, 48, 48, 41, S[4], 4.2, 6.1, 2); O(q, 48, 48, 37, S[1]); this.drum = c; }
    g.drawImage(this.drum, x - 48, y - 48);
    for (let i = 0; i < 6; i++) { const a = this.rot + (i + 0.5) * TAU / 6 - Math.PI / 2, c = Math.cos(a), s = Math.sin(a); D(g, x + c * 43, y + s * 43, 7, PAL.ink); O(g, x + c * 43, y + s * 43, 7, S[2]); for (let k = 0; k < 3; k++) L(g, x + c * 32 - s * (k * 3 - 3), y + s * 32 + c * (k * 3 - 3), x + c * 28 - s * (k * 3 - 3), y + s * 28 + c * (k * 3 - 3), 1, S[1]); }
    for (let i = 0; i < 6; i++) { const a = this.rot + i * TAU / 6 - Math.PI / 2; this.chamber(g, x + Math.cos(a) * 24, y + Math.sin(a) * 24, q.ch[i], i, t); }
    const ej = q.ejectT > 0; if (ej) star(g, PAL.ember[3], x, y, 9, 22, 8, 3); D(g, x, y, 8, PAL.ink); D(g, x, y, 6, ej ? PAL.ember[4] : S[2]); D(g, x + 1, y - 1, 3, ej ? '#ffffff' : S[4]);
    if (st === 'closed') { P(g, PAL.ink, [cx - 5, cy - 50, cx + 5, cy - 50, cx + 3, cy - 40, cx - 3, cy - 40]); P(g, PAL.ember[3], [cx - 3, cy - 50, cx + 3, cy - 50, cx, cy - 42]); }
    if (st === 'open') { // ritmo: la aguja debe estar en la franja dorada al cargar
      const full = q.seatEnd * 1.45, k = v => -Math.PI / 2 + v / full * TAU, r = 52;
      if (q.fumbleT > 0) { O(g, x, y, r, PAL.ink, 0, TAU, 5); O(g, x, y, r + 1, PAL.crimson[4], k(0), k(0) + q.fumbleT / CFG.gun.fumble * TAU, 3); }
      else if (q.since < full) { O(g, x, y, r, PAL.ink, 0, TAU, 5); O(g, x + 1, y + 1, r, PAL.sand[1], 0, TAU, 2); O(g, x, y, r, PAL.ember[3], k(q.seatMin), k(q.seatEnd), 5); const a = k(q.since), c = Math.cos(a), s = Math.sin(a); L(g, x + c * 43, y + s * 43, x + c * 60, y + s * 60, 5, PAL.ink); L(g, x + c * 44, y + s * 44, x + c * 59, y + s * 59, 3, '#ffffff'); }
    }
    this.health(g, p, AH);
  },
  health(g, p, AH) {
    const x = 184, y = AH - 30, w = Math.round(p.maxHp * 1.6), low = p.hp < 30; this.hp = (this.hp ?? p.hp) + (p.hp - (this.hp ?? p.hp)) * 0.08; const B = low ? PAL.crimson[4] : PAL.bone[3];
    // calavera
    P(g, PAL.ink, [x - 24, y - 3, x - 19, y - 8, x - 9, y - 8, x - 4, y - 3, x - 4, y + 6, x - 7, y + 14, x - 20, y + 14, x - 24, y + 6]); P(g, B, [x - 22, y - 2, x - 18, y - 6, x - 10, y - 6, x - 6, y - 2, x - 6, y + 5, x - 9, y + 7, x - 9, y + 12, x - 18, y + 12, x - 19, y + 7, x - 22, y + 5]); R(g, x - 19, y, 4, 5, PAL.ink); R(g, x - 12, y, 4, 5, PAL.ink); R(g, x - 15, y + 6, 2, 2, PAL.ink); R(g, x - 15, y + 10, 1, 3, PAL.ink); R(g, x - 12, y + 10, 1, 3, PAL.ink); if (p.hp < 60) L(g, x - 14, y - 6, x - 11, y - 1, 1, PAL.ink);
    // barra de sangre con borde irregular
    P(g, PAL.ink, [x - 3, y - 2, x + w * 0.3, y - 4, x + w * 0.7, y - 2, x + w + 4, y - 4, x + w + 3, y + 13, x + w * 0.5, y + 12, x - 2, y + 14]); R(g, x, y, w, 10, PAL.crimson[0]); const h = Math.ceil(p.hp * 1.6), s = Math.max(0, Math.round(this.hp * 1.6)); if (s > h) R(g, x, y, s, 10, PAL.bone[3]); R(g, x, y, h, 10, low ? PAL.crimson[4] : PAL.crimson[3]); R(g, x, y + 6, h, 4, PAL.crimson[2]); R(g, x, y + 1, h, 1, PAL.crimson[4]); if (h > 3) P(g, PAL.crimson[0], [x + h - 4, y, x + h, y, x + h, y + 10, x + h - 2, y + 7, x + h - 1, y + 4]); for (let i = 40; i < w; i += 40) R(g, x + i, y, 1, 10, PAL.ink);
    // dash: espuelas
    for (let i = 0; i < CFG.player.dashCharges; i++) { const v = clamp(p.dashes - i, 0, 1), cx = x + 8 + i * 24, cy = y - 14; star(g, PAL.ink, cx, cy, 6, 12, 7, 2); star(g, v >= 1 ? PAL.sand[4] : PAL.wood[2], cx, cy, 4, 9, 7, 2); if (v < 1) O(g, cx, cy, 7, PAL.sand[3], -1.57, -1.57 + v * TAU, 2); D(g, cx, cy, 2, PAL.ink); }
  },
  crosshair(g, t) { // las seis cámaras también se leen junto a la mira
    const q = Game.player.gun, k = devicePixelRatio / View.s * A, x = Math.round(Input.mx * k), y = Math.round(Input.my * k), open = q.state !== 'closed', r = open ? 22 : 16, hot = q.inRhythm && q.loaded < 6; R(g, x - 2, y - 2, 5, 5, PAL.ink); R(g, x - 1, y - 1, 3, 3, '#ffffff');
    for (let i = 0; i < 6; i++) { const a = i * TAU / 6 - Math.PI / 2, c = q.ch[(q.idx + i) % 6], px = x + Math.cos(a) * r, py = y + Math.sin(a) * r; D(g, px, py, 4, PAL.ink); if (c === EMPTY) O(g, px, py, 2, hot ? '#ffffff' : PAL.steel[2]); else D(g, px, py, c === SPENT ? 2 : 2.5, c === LIVE ? PAL.ember[3] : c === FINE ? '#ffffff' : PAL.wood[3]); }
    if (q.fumbleT > 0) O(g, x, y, 30, PAL.crimson[4], 0, TAU, 2); else if (hot) { O(g, x, y, 30, PAL.ink, 0, TAU, 4); O(g, x + 1, y + 1, 30, PAL.ember[3], 0, TAU, 2); }
  },
  markers(g, cam, w, h) { // los últimos enemigos fuera de pantalla se señalan en el borde
    if (!Game.fighting || Game.queue.length || Game.enemies.length > 4) return;
    for (const e of Game.enemies) { const x = e.x * A - cam.x, y = (e.y - e.h / 2) * A - cam.y; if (x > 0 && x < w && y > 0 && y < h) continue; const px = clamp(x, 24, w - 24), py = clamp(y, 60, h - 160), a = Math.atan2(y - py, x - px); P(g, PAL.ink, spin([20, 0, 0, -11, 0, 11], a, px, py)); D(g, px, py, 10, PAL.ink); D(g, px, py, 7, PAL.bone[3]); R(g, px - 4, py - 2, 3, 4, PAL.ink); R(g, px + 2, py - 2, 3, 4, PAL.ink); P(g, PAL.crimson[4], spin([17, 0, 10, -5, 10, 5], a, px, py)); }
  },
};
