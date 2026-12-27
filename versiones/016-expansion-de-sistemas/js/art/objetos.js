// OBJETOS VIVOS DE LAS SALAS: todo lo que cambia mientras juegas (cofres, puertas, verjas, cieno, prensas, vecinos)
// y la penumbra. Lee el estado del mundo y lo dibuja; nunca lo modifica.
const Things = {
  icon(key, fn) { return Scenery.item('o_' + key, fn); },
  put(g, key, x, y, fn) { g.drawImage(this.icon(key, fn), Math.round(x) - 40, Math.round(y) - 60); },
  lit(g, x, y, t) { const a = y + Math.sin(t * 4) * 3; P(g, PAL.ink, [x, a - 8, x + 7, a, x, a + 8, x - 7, a]); P(g, PAL.ember[3], [x, a - 5, x + 4, a, x, a + 5, x - 4, a]); },

  draw(g, t, inside) { // detrás de los personajes
    const w = World; if (Decor.biome) this.tiles(g, t);
    for (const [x, y, p] of Decor.flames) if (inside(x, y, 20)) { const f = Math.floor(t * 9 + p) % 3; P(g, PAL.ember[2], [x - 3, y, x - 2 + f, y - 8 - f, x + 3, y]); R(g, x - 1, y - 4, 2, 4, PAL.ember[4]); }
    for (const [x, y] of Decor.fires) if (inside(x, y, 60)) this.fire(g, x, y, t);
    for (const [x, y] of Decor.hearts) if (inside(x, y, 80)) { const b = Math.max(0, Math.sin(t * 5)) ** 3, r = 17 + b * 4; D(g, x, y, r + 3, PAL.ink); D(g, x, y, r, PAL.crimson[1]); D(g, x - 3, y - 4, r * 0.65, PAL.crimson[2]); for (let i = 0; i < 5; i++) { const a = i * 1.26 + 0.4; L(g, x, y, x + Math.cos(a) * r, y + Math.sin(a) * r, 2, PAL.violet[2 + (b > 0.4)]); } D(g, x - 5, y - 7, 3, PAL.crimson[4]); }
    for (const h of w.hooks || []) if (inside(h.x * A, h.y * A, 30)) this.hook(g, h.x * A, h.y * A, t);
    if (Game.camp) Artes.draw(g, t, inside); for (const o of w.objs) if (inside(o.x * A, o.y * A, 160)) this.obj(g, o, t);
    for (const q of Camp.pools) { const x = q.x * A, y = q.y * A, k = Math.min(1, q.t); R(g, x - 22 * k, y - 3, 44 * k, 5, '#3d4a1e'); R(g, x - 19 * k, y - 3, 38 * k, 2, '#7a8f3a'); if (Math.floor(t * 6 + q.x) % 3 === 0) D(g, x + Math.sin(t * 5 + q.x) * 12, y - 4, 2, '#c4d66a'); }
    for (const v of w.presses) if (inside(v.x * A, v.top * A, 400)) this.press(g, v, t);
    for (const q of w.gates) if (q.y < 1) { const j = Entorno.temblon(q); if (j) g.translate(j, 0); this.gate(g, q, t); if (j) g.translate(-j, 0); } for (const s of Camp.seals || []) this.seal(g, s, t);
    if (w.arena) return; const all = w.barrels; if (all.length) { w.gateY = 48; Scenery.barrels(g, inside); }
  },
  front(g, t, inside) { // delante de los personajes: gas y marea
    for (const q of World.gas) { const x0 = q.x0 * A, x1 = q.x1 * A, y0 = q.y0 * A, y1 = q.y1 * A, n = Math.max(6, (x1 - x0) * (y1 - y0) / 5200 | 0); g.globalAlpha = 0.38; for (let i = 0; i < n; i++) { const u = (i * 0.618 + t * 0.03 * (1 + i % 3)) % 1, x = x0 + ((i * 0.37) % 1) * (x1 - x0) + Math.sin(t * 0.7 + i) * 12, y = y1 - u * (y1 - y0), r = 13 + (i % 4) * 6; if (inside(x, y, 80)) { const q = Math.max(16, Math.round(Math.min(r, (y1 - y) * 0.5 + 6, (y - y0) * 0.5 + 8) * 2 / 8) * 8); g.drawImage(Light.disc(q, i % 3 ? '#4d5a2a' : '#7a8f3a'), Math.round(x - q), Math.round(y - q)); } } g.globalAlpha = 1; }
    if (World.flood > 0) { const y = 15 * Q - 5 * World.flood; g.globalAlpha = 0.75; R(g, 2 * Q, y, WORLD_W * A - 4 * Q, 8, PAL.violet[2]); g.globalAlpha = 1; for (let x = 2 * Q; x < WORLD_W * A - 2 * Q; x += 4) if (inside(x, y, 0)) R(g, x, y + Math.sin(x * 0.06 + t * 4) * 2 - 1, 4, 2, PAL.violet[4]); }
  },
  fire(g, x, y, t) { for (let i = 0; i < 5; i++) { const f = Math.sin(t * (7 + i) + i * 2) * 4, h = [18, 26, 34, 24, 15][i] + f; P(g, PAL.ember[i % 2 ? 1 : 2], [x - 16 + i * 7, y - 5, x - 13 + i * 7 + f * 0.6, y - 5 - h, x - 6 + i * 7, y - 5]); } for (let i = 0; i < 3; i++) { const f = Math.sin(t * 11 + i * 2) * 3; P(g, PAL.ember[3 + i % 2], [x - 9 + i * 6, y - 5, x - 6 + i * 6 + f * 0.5, y - 17 - f, x - 2 + i * 6, y - 5]); } },

  tiles(g, t) { // lo que puede romperse, hiere o solo existe a veces
    const x0 = Math.max(0, Game.cam.x / T | 0), x1 = Math.min(MW - 1, (Game.cam.x + View.w) / T + 1 | 0), y0 = Math.max(0, Game.cam.y / T | 0), y1 = Math.min(MH - 1, (Game.cam.y + View.h) / T + 1 | 0), B = Decor.biome;
    for (let r = y0; r <= y1; r++) for (let c = x0; c <= x1; c++) {
      const k = World.grid[r * MW + c]; if (k < PLANKS) continue; const x = c * Q, y = r * Q, v = (c * 7 + r * 13) % 4;
      if (k === CRACK) g.drawImage(this.icon('crack' + v + B.style, q => { const K = B.rock; R(q, -40, -60, Q, Q, K[1]); for (let i = 0; i < 4; i++) { const a = i * 1.57 + v; P(q, K[2 + i % 2], [-24, -44, -24 + Math.cos(a) * 15, -44 + Math.sin(a) * 15, -24 + Math.cos(a + 1.2) * 15, -44 + Math.sin(a + 1.2) * 15]); L(q, -24, -44, -24 + Math.cos(a) * 17, -44 + Math.sin(a) * 17, 2, PAL.ink); } R(q, -40, -60, Q, 1, K[4]); R(q, -40, -60, 1, Q, K[3]); }), 0, 0, Q, Q, x, y, Q, Q);
      else if (k === SEAL) g.drawImage(this.icon('seal' + v % 2, q => { const S = PAL.bone; for (const j of [0, 16]) { R(q, -40, -60 + j, Q, 16, PAL.ink); const o = (v + j / 16) % 2 ? 16 : 0; R(q, -40, -59 + j, o ? 15 : 31, 14, S[0]); if (o) R(q, -23, -59 + j, 15, 14, S[0]); R(q, -40, -59 + j, o ? 15 : 31, 1, S[2]); if (o) R(q, -23, -59 + j, 15, 1, S[2]); } if (v < 2) { O(q, -24, -44, 7, PAL.crimson[2], 0, TAU, 2); R(q, -25, -55, 2, 22, PAL.crimson[2]); } }), 0, 0, Q, Q, x, y, Q, Q);
      else if (k === PLANKS) g.drawImage(this.icon('planks' + v % 2, q => { for (let i = 0; i < 4; i++) { R(q, -40, -60 + i * 8, Q, 8, PAL.ink); R(q, -40, -59 + i * 8, Q, 6, PAL.wood[2 + (i + v) % 2]); R(q, -40, -59 + i * 8, Q, 1, PAL.wood[4]); } L(q, -38, -30, -10, -58, 5, PAL.wood[3]); for (const a of [[-36, -56], [-12, -34]]) R(q, ...a, 2, 2, PAL.steel[3]); }), 0, 0, Q, Q, x, y, Q, Q);
      else if (k === GHOST) { const s = World.ghost, a = s ? 1 : 0.32 + Math.sin(t * 2 + c * 0.7) * 0.12; g.globalAlpha = a; const V = s ? PAL.violet : ['', '', PAL.violet[2], PAL.violet[3], PAL.violet[3]]; if (s) R(g, x, y, Q, 9, PAL.violet[1]); R(g, x, y, Q, 2, V[4]); for (let i = 0; i < Q; i += 8) L(g, x + i, y + 2, x + i + 4, y + 9 + Math.sin(t * 3 + c + i) * 2, 1, V[3]); g.globalAlpha = 1; }
      else if (k === OOZE) { const hot = B.style === 'hierro', V = hot ? [PAL.ember[0], PAL.ember[1], PAL.ember[2], PAL.ember[4]] : [PAL.violet[0], PAL.violet[1], PAL.violet[2], PAL.violet[4]], top = World.at(c, r - 1) !== OOZE; R(g, x, y, Q, Q, V[1]); for (let i = 0; i < 3; i++) { const u = (t * 0.25 + i * 0.37 + c * 0.13) % 1; R(g, x + (i * 11 + c * 5) % 28, y + 28 - u * 26, 4, 2, V[2]); } if (top) { for (let i = 0; i < Q; i += 4) { const h = Math.round(Math.sin((x + i) * 0.07 + t * 2.2) * 3); R(g, x + i, y + 4 + h, 4, 6, V[2]); R(g, x + i, y + 3 + h, 4, 2, V[3]); } const u = (t * 0.6 + c * 0.31) % 1; if (c % 3 === 0 && u < 0.5) D(g, x + 14, y + 5 - u * 5, 2 + u * 6, V[2]); } }
    }
  },
  hook(g, x, y, t) { const near = Camp.has('h_lazo') && Math.hypot(Game.player.x * A - x, Game.player.y * A - 36 - y) < CFG.lasso.range * A; this.put(g, 'hook', x, y, q => { L(q, 0, -20, 0, -8, 5, PAL.ink); L(q, 0, -20, 0, -8, 3, PAL.steel[2]); O(q, 0, 0, 9, PAL.ink, 0, TAU, 5); O(q, 0, 0, 8, PAL.steel[3], 0, TAU, 3); O(q, 0, 0, 8, PAL.steel[4], 3.6, 5, 2); }); if (near) O(g, x, y, 14 + Math.sin(t * 6) * 2, PAL.ember[3], 0, TAU, 2); },
  press(g, v, t) {
    const S = PAL.steel, x = v.x * A + (v.warn ? Math.round(Math.sin(t * 70) * 1.5) : 0), w = v.w * A, y = (v.top + v.y) * A, top = v.top * A; R(g, x + w / 2 - 7, top - 8, 14, y - top, PAL.ink); R(g, x + w / 2 - 5, top - 8, 10, y - top, S[2]); R(g, x + w / 2 - 5, top - 8, 2, y - top, S[4]);
    R(g, x - 2, y - 28, w + 4, 30, PAL.ink); R(g, x, y - 26, w, 26, S[1]); R(g, x, y - 26, w, 2, S[3]); for (let i = 0; i < w; i += 16) P(g, v.warn ? PAL.ember[3] : PAL.wood[3], [x + i, y - 8, x + i + 8, y - 8, x + i + 14, y - 1, x + i + 6, y - 1]); for (const a of [6, w - 9]) R(g, x + a, y - 19, 4, 4, S[4]);
    if (v.warn) for (let i = 0; i < w; i += 8) R(g, v.x * A + i, v.bot * A - 3, 4, 2, PAL.crimson[4]);
  },
  gate(g, q, t) { // verjas de hierro; las de zonas futuras llevan cadenas y un sello que las distingue
    const x = q.c0 * Q, w = (q.c1 - q.c0 + 1) * Q, y = q.r0 * Q, full = (q.r1 - q.r0 + 1) * Q, S = PAL.steel, lying = w > full;
    if (lying) { const k = 1 - q.y; for (const [a, d] of [[x, 1], [x + w, -1]]) { const l = w / 2 * k; R(g, d > 0 ? a : a - l, y, l, 14, PAL.ink); R(g, d > 0 ? a : a - l, y + 2, l, 9, S[2]); R(g, d > 0 ? a : a - l, y + 2, l, 1, S[4]); for (let i = 10; i < l; i += 18) R(g, a + d * i, y + 5, 3, 3, S[4]); } if (q.id.startsWith('f_')) this.lit(g, x + w / 2, y + 7, t); return; }
    const h = Math.round(full * (1 - q.y)), fut = q.id.startsWith('futuro'); R(g, x + 4, y, w - 8, h, '#07050699'); const n = Math.max(3, Math.round(w / 13));
    for (let i = 0; i < n; i++) { const a = x + 5 + i * (w - 14) / (n - 1); R(g, a, y, 5, h, S[2]); R(g, a, y, 1, h, S[4]); R(g, a + 4, y, 1, h, S[0]); P(g, S[2], [a - 1, y + h - 1, a + 6, y + h - 1, a + 2, y + h + 6 * (q.y > 0.03)]); } for (let j = 22; j < h; j += 54) { R(g, x, y + j, w, 6, S[1]); R(g, x, y + j, w, 1, S[3]); }
    if (fut) { const m = y + full - 90, c = q.id === 'futuro_rojo' ? PAL.crimson : PAL.bone; for (const s of [1, -1]) for (let i = 0; i <= 16; i++) O(g, x - 8 + (w + 16) * i / 16, m + s * (i - 8) * 6, 4, i % 2 ? S[4] : S[2], 0, TAU, 2); D(g, x + w / 2, m, 19, PAL.ink); D(g, x + w / 2, m, 16, c[1]); if (c === PAL.crimson) { D(g, x + w / 2, m, 8, c[4]); D(g, x + w / 2, m, 3, PAL.ink); } else { O(g, x + w / 2, m, 10, c[4], 0, TAU, 2); L(g, x + w / 2, m, x + w / 2, m - 7, 2, c[4]); L(g, x + w / 2, m, x + w / 2 + 5, m, 2, c[4]); } }
  },
  seal(g, s, t) { // barrera de almas durante emboscadas y jefes
    const v = s.side === 'L' || s.side === 'R', a = Math.max(0, s.g.a) * Q, b = (s.g.b + 1) * Q, V = PAL.violet; g.globalAlpha = 0.55; for (let i = 0; i < 9; i++) { const u = i / 8, o = Math.sin(t * 3 + i * 1.9) * 7; if (v) { const x = (s.side === 'L' ? 4 : WORLD_W * A - 4) + o * 0.8 + (s.side === 'L' ? i : -i) * 3; for (let y = Math.max(a, b - 9 * Q); y < b; y += 12) L(g, x + Math.sin(y * 0.05 + t * 4 + i) * 5, y, x + Math.sin((y + 12) * 0.05 + t * 4 + i) * 5, y + 12, 2, V[2 + i % 3]); } else { const y = (s.side === 'U' ? 6 : WORLD_H * A - 3 * Q) + i * 2; for (let x = a; x < b; x += 12) L(g, x, y + Math.sin(x * 0.05 + t * 4 + i) * 4, x + 12, y + Math.sin((x + 12) * 0.05 + t * 4 + i) * 4, 2, V[2 + i % 3]); } } g.globalAlpha = 1;
  },

  obj(g, o, t) {
    const x = Math.round(o.x * A), y = Math.round(o.y * A), S = PAL.steel, W = PAL.wood, E = PAL.ember, B = PAL.bone, on = Camp.active(o);
    switch (o.k) {
      case 'npc': { if (o.off) return; const [f, d, low] = Rutina.pose(o, t, Game.player), c = Folk.sprite(o.id, f, d), bob = o.anda ? f * 2 : 0, h = Math.round(c.height * (1 - low)); g.drawImage(c, x - c.ox + (low ? Math.round(Math.sin(t * 40)) : 0), y - Math.round(c.oy * (1 - low)) - bob, c.width, h); if (Folk.news(o.id) && !Hud.marks) this.lit(g, x, y - (NPC[o.id].look.child || NPC[o.id].look.dog ? 58 : 84), t); return; }
      case 'chest': return this.put(g, on ? 'chest' : 'chest0', x, y, q => { R(q, -17, -21, 34, 21, PAL.ink); R(q, -15, -13, 30, 11, W[2]); for (const a of [-15, -2, 11]) R(q, a, -19, 4, 17, S[2]); if (on) { P(q, W[3], [-15, -13, -12, -19, 12, -19, 15, -13]); R(q, -15, -14, 30, 2, S[1]); R(q, -3, -15, 6, 7, E[3]); R(q, -1, -12, 2, 3, PAL.ink); R(q, -12, -19, 24, 1, W[5]); } else { P(q, PAL.ink, [-17, -20, -20, -33, 14, -33, 17, -20]); P(q, W[1], [-15, -21, -17, -30, 12, -30, 15, -21]); R(q, -13, -14, 26, 3, PAL.ink); } });
      case 'doc': { const read = Camp.S.docs.includes(o.id); this.put(g, 'doc' + read, x, y, q => { R(q, -11, -13, 22, 13, PAL.ink); R(q, -9, -11, 18, 11, W[2]); R(q, -11, -14, 22, 3, W[3]); P(q, B[read ? 1 : 3], [-7, -15, 6, -17, 9, -14, -5, -13]); L(q, -3, -15, 5, -16, 1, B[0]); }); if (!read) this.lit(g, x, y - 32, t); return; }
      case 'sign': return this.put(g, 'sign', x, y, q => { R(q, -3, -34, 6, 34, PAL.ink); R(q, -2, -34, 4, 34, W[2]); P(q, PAL.ink, [-21, -44, 18, -46, 24, -36, 18, -26, -20, -25]); P(q, W[3], [-19, -42, 17, -44, 21, -36, 17, -28, -18, -27]); L(q, -18, -42, 16, -43, 1, W[5]); for (const a of [-37, -32]) L(q, -14, a, 12, a - 1, 2, W[0]); });
      case 'lever': { const u = this.icon('lever', q => { R(q, -11, -8, 22, 8, PAL.ink); R(q, -9, -6, 18, 6, S[2]); R(q, -9, -6, 18, 1, S[4]); }); g.drawImage(u, x - 40, y - 60); const a = on ? -2.2 : -0.9, ex = x + Math.cos(a) * 27, ey = y - 5 + Math.sin(a) * 27; L(g, x, y - 5, ex, ey, 6, PAL.ink); L(g, x, y - 5, ex, ey, 3, S[3]); D(g, ex, ey, 5, PAL.ink); D(g, ex, ey, 3, on ? PAL.crimson[4] : S[2]); if (on) this.lit(g, x, y - 46, t); return; }
      case 'lock': return on ? (this.put(g, 'lock', x, y, q => { R(q, -10, -48, 20, 20, PAL.ink); O(q, 0, -49, 8, S[3], Math.PI, TAU, 3); R(q, -8, -46, 16, 16, E[1]); R(q, -8, -46, 16, 2, E[3]); D(q, 0, -39, 3, PAL.ink); R(q, -1, -38, 2, 5, PAL.ink); }), undefined) : undefined;
      case 'rest': return this.rest(g, o, x, y, t);
      case 'door': { this.put(g, 'door', x + Entorno.temblon(o), y, q => { R(q, -17, -56, 34, 56, PAL.ink); R(q, -14, -53, 28, 53, W[1]); for (const a of [-13, -4, 5]) { R(q, a, -52, 8, 52, W[3]); R(q, a, -52, 1, 52, W[4]); } R(q, -13, -40, 26, 3, W[1]); R(q, -13, -16, 26, 3, W[1]); D(q, 8, -26, 2, E[3]); R(q, -7, -50, 14, 8, E[2]); R(q, -1, -50, 1, 8, W[1]); }); return; }
      case 'vecindad': return Pueblo.draw(g, o, x, y, t);
      case 'juegos': { this.put(g, 'juegos', x, y, q => { const v = PAL.verdigris || ['#122', '#1d3a2c', '#2c5a42', '#3f7a58']; R(q, -4, -20, 8, 20, PAL.ink); R(q, -2, -20, 4, 18, W[2]); P(q, PAL.ink, [-15, 0, -4, -8, 4, -8, 15, 0]); P(q, W[2], [-11, -1, -3, -6, 3, -6, 11, -1]); R(q, -31, -27, 62, 9, PAL.ink); R(q, -29, -23, 58, 4, W[3]); R(q, -29, -25, 58, 3, v[2]); R(q, -29, -25, 58, 1, v[3]); for (const [a, h] of [[-23, 0], [-17, 1], [-11, 0]]) { R(q, a - 1, -30 - h, 8, 5, PAL.ink); R(q, a, -29 - h, 6, 3, h ? PAL.crimson[3] : B[4]); } for (const a of [2, 9]) { R(q, a - 1, -32, 7, 7, PAL.ink); R(q, a, -31, 5, 5, B[4]); R(q, a + 2, -29, 1, 1, PAL.crimson[2]); } for (let i = 0; i < 4; i++) { R(q, 18, -29 - i * 3, 9, 3, PAL.ink); R(q, 19, -28 - i * 3, 7, 1, E[3 + i % 2]); } }); return; }
      case 'meta': { const a = y - 22 + Math.sin(t * 3) * 3; O(g, x, a, 17 + Math.sin(t * 4) * 2, PAL.violet[3], 0, TAU, 1); R(g, x - 9, a - 7, 18, 14, PAL.ink); R(g, x - 7, a - 5, 14, 10, E[1]); for (let i = 0; i < 5; i++) R(g, x - 7 + (i * 3 + t * 9 | 0) % 14, a - 5, 1, 10, E[3]); R(g, x - 9, a - 7, 3, 14, W[4]); R(g, x + 6, a - 7, 3, 14, W[4]); return; }
      case 'item': if (!on) return; { const a = y - 26 + Math.sin(t * 3) * 3; star(g, E[0], x, a, 15, 25, 9, 2, t * 0.5); star(g, E[1], x, a, 9, 17, 9, 5, -t * 0.7); if (o.id.startsWith('w_')) { L(g, x - 20, a + 5, x + 18, a - 5, 7, PAL.ink); L(g, x - 6, a + 1, x + 18, a - 5, 3, S[4]); L(g, x - 20, a + 5, x - 7, a + 1, 5, W[4]); } else { D(g, x, a, 9, PAL.ink); O(g, x, a, 7, E[3], 0, TAU, 3); D(g, x, a, 2, E[4]); } R(g, x - 16, y - 6, 32, 6, PAL.ink); R(g, x - 14, y - 5, 28, 4, S[2]); } return;
      case 'tombs': return this.put2(g, 'tombs', x, y, 200, 70, q => { for (let i = 0; i < 6; i++) { const a = -88 + i * 35, h = 34 + (i * 7) % 9, open = i !== 5; R(q, a - 2, -h - 2, 24, h + 2, PAL.ink); R(q, a, -h, 20, h, S[2]); R(q, a, -h, 20, 1, S[4]); R(q, a, -h, 1, h, S[3]); R(q, a + 9, -h + 5, 3, 13, S[0]); R(q, a + 5, -h + 9, 11, 3, S[0]); if (open) P(q, PAL.ink, [a - 6, 0, a + 2, -5, a + 20, -5, a + 27, 0]); } });
      case 'eyewall': return this.eyewall(g, x, y, t);
      case 'spot': { const a = SPOTS[o.id].art; if (a.startsWith('g_')) { if (on || o.gone) Guinos.draw(g, a, x, y, t, o); } else if (on) this.spot(g, a, x, y, t); return; }
    }
  },
  put2(g, key, x, y, w, h, fn) { const m = this.big || (this.big = {}); if (!m[key]) m[key] = Assets.frame('g:' + key); if (!m[key]) { const [c, q] = mkCanvas(w, h); if (Sprites.spy) Sprites.spy('g:' + key, c); q.translate(w / 2, h); fn(q); m[key] = c; } g.drawImage(m[key], x - w / 2, y - h); },
  rest(g, o, x, y, t) { // seis velas: las que has encendido siguen ardiendo
    const lit = Camp.one('desc:' + Camp.room.id + ':' + o.id), S = PAL.steel; this.put(g, 'rest', x, y, q => { R(q, -23, -9, 46, 9, PAL.ink); R(q, -21, -7, 42, 7, S[2]); R(q, -21, -7, 42, 1, S[4]); R(q, -15, -14, 30, 6, PAL.ink); R(q, -13, -12, 26, 5, S[3]); [9, 15, 11, 20, 13, 7].forEach((h, i) => { const a = -18 + i * 7; R(q, a - 1, -7 - h, 6, h, PAL.ink); R(q, a, -6 - h, 4, h, PAL.bone[2]); R(q, a, -6 - h, 1, h, PAL.bone[4]); }); });
    if (!lit) return; [9, 15, 11, 20, 13, 7].forEach((h, i) => { const a = x - 16 + i * 7, f = Math.floor(t * 8 + i * 1.7) % 3; P(g, PAL.ember[2], [a - 3, y - 7 - h, a - 1 + f, y - 15 - h - f, a + 3, y - 7 - h]); R(g, a - 1, y - 11 - h, 2, 4, PAL.ember[4]); });
  },
  eyewall(g, x, y, t) { // el Durmiente: un párpado del tamaño de una casa
    this.put2(g, 'eye', x, y, 360, 230, q => { const V = PAL.violet; for (let k = 0; k < 4; k++) { const w = 172 - k * 13, h = 92 - k * 12, p = [], c = ['#0b0710', V[0], '#2a1636', V[1]][k]; for (let i = 0; i <= 30; i++) p.push(-w + i / 30 * w * 2, -112 - Math.sin(i / 30 * Math.PI) * h); for (let i = 30; i >= 0; i--) p.push(-w + i / 30 * w * 2, -112 + Math.sin(i / 30 * Math.PI) * h * 0.72); P(q, c, p); } for (let i = 0; i < 30; i++) { const u = i / 29, a = -140 + u * 280, b = -112 + Math.sin(u * Math.PI) * 38; if (i < 29) L(q, a, b, a + 9.6, -112 + Math.sin((i + 1) / 29 * Math.PI) * 38, 5, PAL.ink); if (i % 2) L(q, a, b, a + (u - 0.5) * 22, b + 17 + Math.sin(u * Math.PI) * 12, 2, V[2]); } for (let i = 0; i < 9; i++) { const a = -120 + i * 30; L(q, a, -112 - Math.sin((i + 1) / 10 * Math.PI) * 58, a + 24, -114 - Math.sin((i + 1.6) / 10 * Math.PI) * 60, 1, V[2]); } });
    const u = (t % 7) / 7; if (u < 0.12) { const k = Math.sin(u / 0.12 * Math.PI); for (let i = 0; i < 28; i++) { const a = -130 + i * 10 - 5; R(g, x + a, y - 112 + Math.sin((a + 140) / 280 * Math.PI) * 38 - k * 3, 10, 2 + k * 4, PAL.ember[k > 0.6 ? 3 : 1]); } }
  },
  spot(g, art, x, y, t) {
    const S = PAL.steel, W = PAL.wood, E = PAL.ember, B = PAL.bone;
    if (art === 'brillo' || art === 'alma') { const a = y - 24 + Math.sin(t * 3) * 3, C = art === 'alma' ? PAL.violet : E; star(g, C[1], x, a, 7, 17, 6, 3, t); star(g, C[3], x, a, 4, 10, 6, 5, -t); D(g, x, a, 2, '#ffffff'); return; }
    if (art === 'canario') { const a = y - 14 - (Math.sin(t * 3) > 0.8 ? 3 : 0); P(g, PAL.ink, [x - 9, a, x - 3, a - 8, x + 5, a - 8, x + 11, a - 3, x + 4, a + 5, x - 4, a + 5]); P(g, E[3], [x - 7, a, x - 2, a - 5, x + 4, a - 6, x + 5, a, x + 2, a + 3, x - 3, a + 3]); R(g, x + 6, a - 3, 3, 2, E[1]); R(g, x + 2, a - 4, 1, 2, PAL.ink); L(g, x, a + 4, x, y, 1, E[1]); return; } if (Math.floor(t * 2.2 + x) % 5 === 0) star(g, E[4], x + 8, y - 20, 1, 6, 4, 1);
    this.put(g, 'spot_' + art, x, y, q => {
      if (art === 'cuerpo') { P(q, PAL.ink, [-30, 0, -28, -9, -8, -14, 16, -10, 30, -4, 30, 0]); P(q, W[2], [-20, -2, -18, -9, -4, -11, 12, -8, 14, -2]); L(q, 12, -4, 27, -3, 4, S[1]); D(q, -24, -6, 5, PAL.dead[2]); P(q, W[1], [-32, -9, -20, -12, -18, -9, -30, -5]); R(q, -8, -1, 20, 2, PAL.crimson[1]); }
      else if (art === 'jaula') { O(q, 0, -20, 12, S[3], Math.PI, TAU, 2); for (let i = -12; i <= 12; i += 6) R(q, i, -20, 2, 18, S[3]); R(q, -13, -3, 28, 3, S[2]); R(q, -13, -12, 28, 1, S[2]); O(q, 1, -34, 3, S[4]); }
      else if (art === 'libros') { [[PAL.crimson[2], 0], [PAL.violet[1], 6], [W[3], 12]].forEach(([c, h], i) => { R(q, -14 + i * 2, -7 - h, 27, 7, PAL.ink); R(q, -13 + i * 2, -6 - h, 25, 5, c); R(q, 9 + i * 2, -5 - h, 3, 3, B[3]); }); }
      else if (art === 'sombreros') { for (const a of [-24, 0, 24]) { R(q, a - 1, -26, 3, 26, W[1]); P(q, PAL.ink, [a - 12, -24, a - 6, -27, a - 5, -36, a + 6, -36, a + 7, -27, a + 13, -24, a + 12, -21, a - 11, -21]); P(q, a ? W[2] : S[2], [a - 10, -23, a - 4, -26, a - 3, -34, a + 5, -34, a + 5, -26, a + 11, -23]); } }
      else if (art === 'farol') { R(q, -2, -30, 4, 30, W[1]); R(q, -8, -52, 16, 22, PAL.ink); R(q, -6, -50, 12, 18, '#2f5c3a'); R(q, -4, -47, 5, 12, '#4b8a42'); P(q, S[2], [-10, -52, 0, -60, 10, -52]); O(q, 0, -61, 4, S[3], 3, 6.3, 2); }
      else if (art === 'chapa') { P(q, PAL.ink, [-7, 0, -8, -5, 0, -8, 8, -5, 7, 0]); P(q, E[3], [-5, -1, -6, -4, 0, -6, 6, -4, 5, -1]); R(q, -1, -5, 2, 2, E[4]); }
      else if (art === 'papel') { P(q, PAL.ink, [-10, 0, -11, -16, 9, -18, 11, -1]); P(q, B[3], [-8, -2, -9, -14, 7, -16, 9, -3]); O(q, 0, -9, 4, PAL.earth[2]); L(q, -5, -4, 5, -5, 1, PAL.earth[2]); }
      else { P(q, PAL.ink, [-8, -3, -8, -15, 0, -19, 8, -15, 8, -3, 0, 0]); P(q, E[2], [-6, -4, -6, -14, 0, -17, 6, -14, 6, -4, 0, -2]); R(q, -3, -12, 6, 2, E[0]); R(q, -3, -8, 6, 2, E[0]); }
    });
  },
};

// PENUMBRA: una capa oscura con agujeros de luz. Se dibuja sobre el decorado y, más tenue, sobre los personajes.
const Gloom = {
  draw(g, cam, w, h, k) {
    const B = Decor.biome; if (!B || !B.dark) return; const a = B.dark * k; if (!this.c || this.c.width !== w || this.c.height !== h) [this.c, this.q] = mkCanvas(w, h); const q = this.q;
    if (k > 0.5 || !this.fresh) { // se compone una vez por fotograma
      q.globalCompositeOperation = 'source-over'; q.globalAlpha = 1; q.clearRect(0, 0, w, h); q.fillStyle = B.bg ? B.bg[2][0] : PAL.ink; q.fillRect(0, 0, w, h); q.globalCompositeOperation = 'destination-out';
      const hole = (x, y, r, v = 1) => { x -= cam.x; y -= cam.y; if (x < -r || y < -r || x > w + r || y > h + r) return; q.globalAlpha = v; q.drawImage(Light.disc(r, ''), Math.round(x - r), Math.round(y - r)); }, p = Game.player;
      hole(p.x * A, p.y * A - 30, 208); hole(p.x * A, p.y * A - 30, 112, 0.7); for (const l of Scenery.lamps) hole(l.x * A, l.y * A, Math.min(240, Math.round(((l.r || 150) * 1.35) / 16) * 16)); for (const [x, y] of Decor.fires) hole(x, y - 14, 176);
      for (const s of Game.shots) hole(s.x * A, s.y * A, 64); for (const s of Game.souls) hole(s.x * A, s.y * A, 48, 0.8); for (const f of Light.flashes) hole(f.x, f.y, Math.min(240, Math.round(f.r / 16) * 16), Math.min(1, f.life / f.max * 1.4));
      for (const o of World.objs) if (o.k === 'rest' || o.k === 'item' && Camp.active(o)) hole(o.x * A, o.y * A - 20, 128); for (const e of Game.enemies) if (KINDS[e.kind].boss) hole(e.x * A, e.y * A - e.h, 208, 0.8);
      q.globalAlpha = 1;
    }
    this.fresh = k > 0.5; g.globalAlpha = Math.min(1, a); g.drawImage(this.c, 0, 0); g.globalAlpha = 1;
  },
};
