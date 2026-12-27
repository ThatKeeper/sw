// HUD: hierro viejo, madera y tinta. A la izquierda el arma y el cuerpo; a la derecha, el reloj del Ojo Muerto.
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
  gun(g, t, AH, AW) {
    const p = Game.player, q = p.gun; if (q.kind !== 'revolver') { this.long(g, t, AH, p, q); return this.embargo(g, p, AH); } const st = q.state, cx = 72, cy = AH - 74 - Math.round(p.kick * 7), S = PAL.steel; g.drawImage(this.frame(), cx - 64, cy - 68);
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
    this.embargo(g, p, AH);
  },
  embargo(g, p, AH) { // arma confiscada: aspa roja y lo que falta para recuperarla
    const m = p.embargo; if (m && m.k === p.gun.kind) { O(g, 72, AH - 74, 56, PAL.ink, 0, TAU, 9); O(g, 72, AH - 74, 56, PAL.crimson[4], -Math.PI / 2, -Math.PI / 2 + TAU * m.t / m.max, 5); L(g, 34, AH - 112, 110, AH - 36, 9, PAL.ink); L(g, 34, AH - 112, 110, AH - 36, 5, PAL.crimson[4]); }
  },
  // --- Constantes: salud, espuelas (dash) y petacas ---
  vitals(g, p, AH, camp) {
    const x = 178, y = AH - 28, w = Math.round(p.maxHp * 1.5), low = p.hp < 30; this.hp = (this.hp ?? p.hp) + (p.hp - (this.hp ?? p.hp)) * 0.08; const B = low ? PAL.crimson[4] : PAL.bone[3], beat = low && !VFX.calm ? Math.max(0, Math.sin(Game.time * 7)) : 0;
    g.drawImage(Icons.outlined('calavera', low ? 'rojo' : 'hueso'), x - 30, y - 8 - Math.round(beat * 2)); // calavera
    P(g, PAL.ink, [x - 3, y - 2, x + w * 0.3, y - 4, x + w * 0.7, y - 2, x + w + 4, y - 4, x + w + 3, y + 13, x + w * 0.5, y + 12, x - 2, y + 14]); R(g, x, y, w, 10, PAL.crimson[0]); const h = Math.ceil(p.hp * 1.5), s = Math.max(0, Math.round(this.hp * 1.5)); if (s > h) R(g, x, y, s, 10, PAL.bone[3]); R(g, x, y, h, 10, low ? PAL.crimson[4] : PAL.crimson[3]); R(g, x, y + 6, h, 4, PAL.crimson[2]); R(g, x, y + 1, h, 1, PAL.crimson[4]); if (h > 3) P(g, PAL.crimson[0], [x + h - 4, y, x + h, y, x + h, y + 10, x + h - 2, y + 7, x + h - 1, y + 4]); for (let i = 38; i < w; i += 38) R(g, x + i, y, 1, 10, PAL.ink);
    if (this.numbers) { const c = Words.get(`${Math.ceil(p.hp)} de ${p.maxHp}`, 15, PAL.bone[4], { th: 2 }); g.drawImage(c, x + w + 10, y - 4); }
    for (let i = 0; i < p.maxDash; i++) { const v = clamp(p.dashes - i, 0, 1), cx = x + 8 + i * 22, cy = y - 14; star(g, PAL.ink, cx, cy, 6, 11, 7, 2); star(g, v >= 1 ? PAL.sand[4] : PAL.wood[2], cx, cy, 4, 8, 7, 2); if (v < 1) O(g, cx, cy, 6, PAL.sand[3], -1.57, -1.57 + v * TAU, 2); D(g, cx, cy, 2, PAL.ink); }
    if (camp) for (let i = 0, n = Camp.maxFlasks; i < n; i++) { const a = x + p.maxDash * 22 + 14 + i * 16, b = y - 13, f = i < Camp.S.flasks; P(g, PAL.ink, [a - 7, b + 9, a - 7, b - 3, a - 3, b - 6, a - 3, b - 11, a + 4, b - 11, a + 4, b - 6, a + 8, b - 3, a + 8, b + 9]); P(g, f ? PAL.ember[1] : PAL.steel[1], [a - 5, b + 7, a - 5, b - 2, a - 1, b - 5, a + 2, b - 5, a + 6, b - 2, a + 6, b + 7]); if (f) R(g, a - 4, b - 1, 2, 7, PAL.ember[3]); R(g, a - 1, b - 9, 3, 3, PAL.wood[4]); }
  },
  // --- Efectos que duran: una fila de chapas sobre el arma, con lo que les queda alrededor ---
  effects(g, p, AH) {
    const L = []; if (p.embargo) L.push(['candado', 'rojo', p.embargo.t / p.embargo.max]); if (p.roped > 0) L.push(['soga', 'rojo', p.roped]); if (p.duel > 0) L.push(['campana', 'bronce', 1]); if (Game.camp && Camp.gasIn) L.push(['gas', 'oliva', 1]); if (World.flood > 0) L.push(['aviso', 'acero', World.flood]); if (p.blessT > 0) { this.bless = Math.max(this.bless || 0, p.blessT); L.push(['bendicion', 'bronce', p.blessT / this.bless]); } else this.bless = 0; if (p.drinking) L.push(['petaca', 'bronce', 1 - p.flaskT / p.flaskMax]); if (p.coins > 0) L.push(['moneda', 'bronce', p.coins / 4]); if (Game.camp && Special.own(p.gun.kind)) { const c = Special.cd[p.gun.kind] || 0; L.push([c > 0 ? 'tambor' : 'estrella', c > 0 ? 'hueso' : 'bronce', c > 0 ? 1 - c / (Special.max || 5) : 1]); }
    L.forEach(([ic, tone, v], i) => { const x = 30 + i * 40, y = AH - 164; D(g, x, y, 18, PAL.ink); D(g, x, y, 15, PAL.wood[0]); O(g, x, y, 15, PAL.steel[2], 0, TAU, 2); O(g, x, y, 15, tone === 'rojo' ? PAL.crimson[4] : tone === 'oliva' ? '#93a35a' : PAL.ember[3], -1.571, -1.571 + TAU * clamp(v, 0.02, 1), 3); g.drawImage(Icons.get(ic, tone), x - 12, y - 12); });
  },
  // Las otras armas: la misma placa de madera, con su propio mecanismo grabado
  shell(g, x, y, c, w = 9, h = 26, hull = false) { R(g, x - 1, y - 1, w + 2, h + 2, PAL.ink); if (c === EMPTY) { R(g, x, y, w, h, '#0b0708'); R(g, x, y, w, 1, PAL.steel[1]); return; } const f = c === FINE, sp = c === SPENT, C = hull ? (sp ? [PAL.wood[1], PAL.wood[2]] : f ? [PAL.ember[2], PAL.ember[4]] : [PAL.crimson[2], PAL.crimson[4]]) : sp ? [PAL.wood[2], PAL.wood[3]] : f ? [PAL.ember[2], PAL.ember[4]] : [PAL.sand[2], PAL.sand[4]]; R(g, x, y, w, h, C[0]); R(g, x + 1, y, 2, h, C[1]); R(g, x, y + h - 6, w, 6, hull ? PAL.sand[3] : C[0]); R(g, x, y + h - 2, w, 2, PAL.sand[f ? 5 : 1]); if (!hull && !sp) { P(g, f ? '#ffffff' : PAL.bone[2], [x, y + 8, x + 1, y + 2, x + w / 2, y - 3, x + w - 1, y + 2, x + w, y + 8]); } },
  dial(g, x, y, w, k, a, b, hot) { R(g, x - 2, y - 2, w + 4, 11, PAL.ink); R(g, x, y, w, 7, PAL.steel[1]); R(g, x + w * a, y, w * (b - a), 7, hot ? '#ffffff' : PAL.ember[3]); if (k >= 0 && k <= 1) { R(g, x + w * k - 2, y - 4, 5, 15, PAL.ink); R(g, x + w * k - 1, y - 3, 3, 13, '#ffffff'); } },
  long(g, t, AH, p, q) {
    const cx = 72, cy = AH - 74 - Math.round(p.kick * 7), S = PAL.steel, W = PAL.wood, j = (this.jolt = (this.jolt || 0) * 0.82), x = Math.round(cx + Math.sin(t * 90) * j * 2); g.drawImage(this.frame(), cx - 64, cy - 68);
    if (q.kind === 'carabina') { // tubo de balas y palanca
      const n = q.cap, w = n > 8 ? 7 : 9, s = n > 8 ? 9 : 12, x0 = x - n * s / 2; R(g, x0 - 5, cy - 40, n * s + 8, 40, PAL.ink); R(g, x0 - 3, cy - 38, n * s + 4, 36, S[1]); R(g, x0 - 3, cy - 38, n * s + 4, 1, S[4]); for (let i = 0; i < n; i++) this.shell(g, x0 + i * s, cy - 33, q.ch[i], w); P(g, PAL.ember[3], [x0 + 1, cy + 4, x0 + 9, cy + 4, x0 + 5, cy - 3]);
      const lv = q.lever > 0 ? Math.sin(Math.min(1, q.leverT / 0.3) * Math.PI) : 0; for (const [d, c] of [[7, PAL.ink], [4, PAL.sand[3]]]) { L(g, x - 40, cy + 14, x + 16, cy + 14, d, c); L(g, x + 14, cy + 14, x + 4, cy + 34 + lv * 10, d, c); L(g, x + 4, cy + 34 + lv * 10, x - 28, cy + 30 + lv * 12, d, c); }
      const [a, b] = q.W, F = WEAPON.carabina.lever; if (q.lever > 0) this.dial(g, cx - 44, cy + 48, 88, q.leverT / F, a / F, b / F, q.inLever); else this.rhythm(g, cx, cy + 48, q);
    } else if (q.kind === 'recortada') { // dos cañones de frente
      const op = q.state === 'open' ? 1 : q.state === 'closed' ? 0 : 0.5, y = cy - 14 + op * 12; for (const [i, s] of [[0, -1], [1, 1]]) { const a = x + s * 23; D(g, a, y, 24, PAL.ink); D(g, a, y, 22, S[2]); O(g, a, y, 20, S[4], 3.6, 5.6, 2); D(g, a, y, 16, '#050203'); const c = q.ch[i]; if (c !== EMPTY) { D(g, a, y, 14, c === FINE ? PAL.ember[2] : c === SPENT ? W[2] : PAL.crimson[2]); D(g, a, y, 11, c === FINE ? PAL.ember[3] : c === SPENT ? W[1] : PAL.sand[3]); D(g, a, y, 4, c === SPENT ? PAL.ink : PAL.sand[1]); if (c === FINE) star(g, '#ffffff', a + 5, y - 5, 1, 6, 4, i); } } R(g, x - 7, cy - 46, 14, 9, S[1]); R(g, x - 7, cy - 46, 14, 1, S[3]);
      P(g, W[2], [x - 34, cy + 22, x + 34, cy + 22, x + 26, cy + 40, x - 26, cy + 40]); L(g, x - 32, cy + 23, x + 32, cy + 23, 1, W[4]); if (op === 1) this.rhythm(g, cx, cy + 48, q); else R(g, x - 24, cy + 29, 48, 2, W[0]);
    } else { // peine vertical y cerrojo
      for (let i = 1; i < q.cap; i++) this.shell(g, x - 30 + i * 13, cy - 6, q.ch[i], 9, 30); R(g, x - 50, cy - 42, 100, 24, PAL.ink); R(g, x - 48, cy - 40, 96, 20, S[2]); R(g, x - 48, cy - 40, 96, 1, S[4]); R(g, x - 30, cy - 36, 48, 13, PAL.ink); const op = q.state === 'open', k = op ? Math.min(1, q.t / 0.08) * 26 : 0, c = q.ch[0]; if (c !== EMPTY) { const C = c === FINE ? PAL.ember : c === SPENT ? W : PAL.sand; R(g, x - 26, cy - 34, 34, 9, C[c === FINE ? 3 : 2]); R(g, x - 26, cy - 34, 34, 2, C[4]); if (c !== SPENT) P(g, c === FINE ? '#ffffff' : PAL.bone[2], [x + 8, cy - 34, x + 15, cy - 30, x + 8, cy - 25]); } R(g, x - 34 - k, cy - 35, 14, 11, S[4]); L(g, x - 28 - k, cy - 30, x - 32 - k, cy - 12 - (op ? 30 : 0), 5, PAL.ink); L(g, x - 28 - k, cy - 30, x - 32 - k, cy - 12 - (op ? 30 : 0), 3, S[4]); D(g, x - 32 - k, cy - 11 - (op ? 32 : 0), 5, PAL.ink); D(g, x - 32 - k, cy - 11 - (op ? 32 : 0), 3, S[3]);
      if (q.clipT > 0) this.dial(g, cx - 44, cy + 48, 88, 1 - q.clipT / WEAPON.fusil.clip, 0.96, 1); else if (op && !q.busy) this.dial(g, cx - 44, cy + 48, 88, q.t / 0.5, q.W[0] / 0.5, q.W[1] / 0.5, q.inBolt); else if (op) this.rhythm(g, cx, cy + 48, q);
    }
  },
  rhythm(g, cx, y, q) { const full = q.seatEnd * 1.45; if (q.fumbleT > 0) { R(g, cx - 46, y - 2, 92, 11, PAL.ink); R(g, cx - 44, y, 88 * q.fumbleT / CFG.gun.fumble, 7, PAL.crimson[4]); } else if (q.since < full) this.dial(g, cx - 44, y, 88, q.since / full, q.seatMin / full, q.seatEnd / full, q.inRhythm); },
  // --- Ojo Muerto: el reloj de bolsillo del ahorcado. Tapa cerrada, sin carga; abierta, listo; esfera roja, el tiempo corre al revés ---
  eye(g, t, AH, AW) {
    const v = clamp(Eye.v / Eye.max, 0, 1), min = CFG.eye.min / Eye.max, ok = Eye.v >= CFG.eye.min, on = Eye.on || Eye.firing > 0, dt = Render.dt || 0.016, S = PAL.steel, M = PAL.sand; this.no = Math.max(0, (this.no || 0) - dt); this.lid = approach(this.lid ?? 0, ok || on ? 1 : 0, dt * 5); if (ok && !this.was && Game.fighting) { Sfx.play('uiReloj'); this.ready = 0.5; } this.was = ok; this.ready = Math.max(0, (this.ready || 0) - dt); this.spent = v < (this.pv ?? v) ? 0.4 : Math.max(0, (this.spent || 0) - dt); this.pv = v;
    const x = Math.round(AW - 62 + (this.no > 0 ? Math.sin(t * 70) * 3 : 0)), y = AH - 56, r = 34, k = this.lid, a0 = -Math.PI / 2, C = on ? PAL.crimson : ok ? PAL.violet : S;
    if (!this.watch) { const [c, q] = mkCanvas(96, 112); O(q, 48, 13, 8, PAL.ink, 0, TAU, 7); O(q, 48, 13, 8, M[2], 0, TAU, 3); R(q, 41, 19, 14, 9, PAL.ink); R(q, 43, 20, 10, 7, M[2]); for (let i = 0; i < 3; i++) R(q, 44 + i * 3, 20, 1, 7, M[0]); D(q, 48, 64, 41, PAL.ink); D(q, 48, 64, 39, M[1]); D(q, 48, 63, 37, M[2]); O(q, 48, 64, 38, M[4], 3.7, 5.6, 2); D(q, 48, 64, 33, PAL.ink); this.watch = c; const [d, e] = mkCanvas(84, 84); D(e, 42, 42, 39, PAL.ink); D(e, 42, 42, 37, M[1]); D(e, 42, 41, 35, M[2]); O(e, 42, 42, 32, M[0], 0, TAU, 1); O(e, 42, 42, 35, M[4], 3.7, 5.6, 2); for (let i = 0; i < 24; i++) { const a = i * TAU / 24; L(e, 42 + Math.cos(a) * 26, 42 + Math.sin(a) * 26, 42 + Math.cos(a) * 30, 42 + Math.sin(a) * 30, 1, M[0]); } P(e, M[0], [19, 42, 31, 32, 53, 32, 65, 42, 53, 52, 31, 52]); P(e, M[3], [23, 42, 32, 35, 52, 35, 61, 42, 52, 49, 32, 49]); L(e, 32, 32, 38, 54, 2, M[0]); L(e, 52, 32, 46, 54, 2, M[0]); D(e, 42, 42, 6, M[0]); this.cover = d; }
    // tapa levantada detrás del reloj
    if (k > 0.02) { const h = Math.round(84 * k * 0.42), Y = y - 40 - h; P(g, PAL.ink, [x - 30, y - 28, x - 26, Y, x + 26, Y, x + 30, y - 28]); P(g, M[1], [x - 27, y - 28, x - 23, Y + 3, x + 23, Y + 3, x + 27, y - 28]); P(g, M[0], [x - 22, y - 30, x - 19, Y + 7, x + 19, Y + 7, x + 22, y - 30]); }
    g.drawImage(this.watch, x - 48, y - 64); D(g, x, y, r - 2, on ? PAL.crimson[0] : ok ? PAL.bone[2] : S[1]); D(g, x, y, r - 9, on ? '#1a0508' : ok ? PAL.bone[3] : S[2]);
    for (let i = 0; i < 12; i++) { const a = i * TAU / 12, u = i % 3 ? 4 : 7; L(g, x + Math.cos(a) * (r - 10), y + Math.sin(a) * (r - 10), x + Math.cos(a) * (r - 10 - u), y + Math.sin(a) * (r - 10 - u), i % 3 ? 1 : 2, on ? PAL.crimson[4] : PAL.ink); }
    O(g, x, y, r - 5, PAL.ink, 0, TAU, 6); if (v > 0.01) { O(g, x, y, r - 5, C[2], a0, a0 + v * TAU, 5); O(g, x, y, r - 4, C[4], a0, a0 + v * TAU, 2); } { const a = a0 + min * TAU; L(g, x + Math.cos(a) * (r - 11), y + Math.sin(a) * (r - 11), x + Math.cos(a) * (r + 2), y + Math.sin(a) * (r + 2), 3, PAL.ink); L(g, x + Math.cos(a) * (r - 9), y + Math.sin(a) * (r - 9), x + Math.cos(a) * r, y + Math.sin(a) * r, 1, '#ffffff'); }
    { const a = a0 + v * TAU, b = on ? -t * 9 : ok ? a0 : a0 + Math.floor(t * 2) * TAU / 24, ink = on ? PAL.ember[4] : PAL.ink; L(g, x, y, x + Math.cos(b) * 13, y + Math.sin(b) * 13, 2, ink); L(g, x - Math.cos(a) * 4, y - Math.sin(a) * 4, x + Math.cos(a) * 19, y + Math.sin(a) * 19, 3, ink); D(g, x, y, 3, on ? PAL.crimson[4] : M[1]); }
    if (on) { const n = Game.player.gun.loaded, m = Eye.marks.length; for (let i = 0; i < Math.max(n, m); i++) { const a = -2.6 + i * 0.36; D(g, x + Math.cos(a) * (r + 15), y + Math.sin(a) * (r + 15), 5, PAL.ink); D(g, x + Math.cos(a) * (r + 15), y + Math.sin(a) * (r + 15), 3, i < m ? PAL.crimson[4] : PAL.steel[2]); } }
    if (k < 0.98) { const h = Math.round(84 * (1 - k)); g.drawImage(this.cover, 0, 0, 84, 84, x - 42, y - 42, 84, h); if (h > 70 && v > 0) { O(g, x, y, r + 5, PAL.ink, a0, a0 + v / min * TAU, 5); O(g, x, y, r + 5, S[4], a0, a0 + clamp(v / min, 0, 1) * TAU, 2); } }
    if (this.no > 0) O(g, x, y, r + 8, PAL.crimson[4], 0, TAU, 3); if (this.ready > 0) star(g, PAL.violet[4], x + 24, y - 26, 2, 6 + this.ready * 20, 4, 0); if (!on && ok) { const c = Words.get(Keys.label('KeyV'), 16, PAL.bone[4], { th: 2 }); g.drawImage(c, x - 46 - c.width, y + 12); }
  },
  reticle(g, t, w, h) { // con el Ojo abierto, la pantalla es la esfera: escuadras grabadas y segundero
    if (!Eye.on && !(Eye.firing > 0)) return; const m = 16, C = PAL.crimson[4], n = Math.round(w / 26), v = clamp(Eye.v / Eye.max, 0, 1), at = VFX.calm ? -1 : Math.floor(t * 24) % n; for (const [x, y, u, k] of [[m, m, 1, 1], [w - m, m, -1, 1], [m, h - m, 1, -1], [w - m, h - m, -1, -1]]) { for (const [c, d] of [[PAL.ink, 7], [C, 3]]) { L(g, x, y, x + 70 * u, y, d, c); L(g, x, y, x, y + 70 * k, d, c); } O(g, x + 20 * u, y + 20 * k, 9, C, 0, TAU, 1); L(g, x + 6 * u, y + 20 * k, x + 34 * u, y + 20 * k, 1, C); L(g, x + 20 * u, y + 6 * k, x + 20 * u, y + 34 * k, 1, C); }
    for (let i = 4; i < n - 3; i++) { const x = i * w / n, len = i % 5 ? 6 : 12, lit = Math.abs(i / n - 0.5) * 2 < v; for (const [y, k] of [[m - 4, 1], [h - m + 4, -1]]) R(g, x, k > 0 ? y : y - len, i === at ? 4 : 2, len, i === at ? '#ffffff' : lit ? C : PAL.crimson[1]); }
  },
  // --- Todo lo fijo, a la escala elegida en Opciones ---
  over: null,
  show(w, h) {
    const k = View.hud; let g = G; if (k !== 1) { const W = Math.round(w / k), H = Math.round(h / k); if (!this.sheet || this.sheet[0].width !== W || this.sheet[0].height !== H) this.sheet = mkCanvas(W, H); g = this.sheet[1]; g.clearRect(0, 0, W, H); w = W; h = H; this.over = this.sheet[0]; }
    const p = Game.player, t = Game.time; this.reticle(g, t, w, h); if (Touch.on) return Touch.hud(g, t, w, h); this.gun(g, t, h, w); this.vitals(g, p, h, Game.camp); this.effects(g, p, h); if (Game.camp) { this.eye(g, t, h, w); this.foe(g, t, h, w); }
  },
  // --- Señales sobre las cosas del mundo: un dibujo por tipo, solo mientras quede algo que hacer ---
  marks: true,
  SIGN: { npc: ['hablar', 'hueso', 88], chest: ['cofre', 'bronce', 34], doc: ['papel', 'hueso', 34], lever: ['palanca', 'acero', 44], lock: ['candado', 'rojo', 62], rest: ['vela', 'bronce', 66], door: ['puerta', 'hueso', 68], item: ['objeto', 'bronce', 62], sign: ['letrero', 'hueso', 44], tombs: ['lupa', 'hueso', 82], eyewall: ['ojo', 'violeta', 90], spot: ['lupa', 'bronce', 46], juegos: ['moneda', 'bronce', 58] },
  sign(o) { // qué dibujo, color y altura le tocan a esto ahora mismo
    const [ic, tone, y] = this.SIGN[o.k] || this.SIGN.spot; if (o.k === 'lock' && Camp.has(o.arg[0])) return ['llave', 'bronce', y]; if (o.k === 'npc') { const L = NPC[o.id].look; return [L.dog ? 'mano' : ic, Folk.news(o.id) ? 'bronce' : tone, L.child || L.dog ? 62 : y]; } if (o.k === 'spot' && /^q_|^b_/.test(o.id)) return ['mano', 'bronce', y]; return [ic, tone, y];
  },
  todo(o) { return Camp.active(o) && (o.k === 'npc' ? Folk.news(o.id) && !NPC[o.id].mute : o.k === 'doc' ? !Camp.S.docs.includes(o.id) : ['chest', 'lever', 'lock', 'item', 'spot'].includes(o.k)); },
  world(g, cam, w, h) {
    if (!this.marks || Game.fighting || Eye.on || !World.objs) return; const p = Game.player; for (const o of World.objs) { if (o === Camp.near || !this.todo(o)) continue; const d = Math.hypot(o.x - p.x, o.y - p.y); if (d > 230 || !World.sees(p.x, p.y - 16, o.x, o.y - 12)) continue; const [ic, tone, up] = this.sign(o), x = Math.round(o.x * A - cam.x), y = Math.round(o.y * A - cam.y - up + (VFX.calm ? 0 : Math.sin(Game.time * 2.4 + o.x) * 2)); if (x < 0 || x > w || y < 10 || y > h) continue; g.globalAlpha = clamp((230 - d) / 90, 0, 0.85); g.drawImage(Icons.outlined(ic, tone), x - 13, y - 13); g.globalAlpha = 1; }
  },
  foe(g, t, AH, AW) { // el jefe
    const B = this.boss; if (!B || B.e.dead) return; const W = Math.min(560, AW - 220), X = Math.round((AW - W) / 2), Y = AH - 116 > 200 ? 66 : 40, k = clamp(B.e.hp / B.e.maxHp, 0, 1); B.v = Math.min(1, B.v + 0.02); B.s = Math.max(k, (B.s ?? 1) - 0.004); const q = Math.min(B.v, k);
    P(g, PAL.ink, [X - 12, Y + 6, X - 2, Y - 5, X + W + 2, Y - 5, X + W + 12, Y + 6, X + W + 2, Y + 17, X - 2, Y + 17]); R(g, X, Y, W, 12, PAL.crimson[0]); R(g, X, Y, W * Math.min(B.v, B.s), 12, PAL.bone[3]); R(g, X, Y, W * q, 12, PAL.crimson[3]); R(g, X, Y + 1, W * q, 2, PAL.crimson[4]); R(g, X, Y + 8, W * q, 4, PAL.crimson[2]); for (const m of { cuervo: [0.55], horror: [0.66, 0.33], custodio: [0.7, 0.35], ventura: [0.65, 0.3] }[B.e.kind] || SCORE[B.e.kind].at) { R(g, X + W * m - 1, Y - 3, 3, 18, PAL.ink); star(g, PAL.ember[3], X + W * m, Y + 6, 2, 6, 4, 1); }
    const c = Words.get(B.name, 24, PAL.bone[4], { low: PAL.sand[3], th: 2 }); g.drawImage(c, Math.round((AW - c.width) / 2), Y - 36);
  },
  crosshair(g, t) { if (Game.player.gun.kind !== 'revolver') return this.cross2(g, t); // las seis cámaras también se leen junto a la mira
    const q = Game.player.gun, k = View.dpr / View.s * A, x = Math.round(Input.mx * k), y = Math.round(Input.my * k), open = q.state !== 'closed', r = open ? 22 : 16, hot = q.inRhythm && q.loaded < 6; R(g, x - 2, y - 2, 5, 5, PAL.ink); R(g, x - 1, y - 1, 3, 3, '#ffffff');
    for (let i = 0; i < 6; i++) { const a = i * TAU / 6 - Math.PI / 2, c = q.ch[(q.idx + i) % 6], px = x + Math.cos(a) * r, py = y + Math.sin(a) * r; D(g, px, py, 4, PAL.ink); if (c === EMPTY) O(g, px, py, 2, hot ? '#ffffff' : PAL.steel[2]); else D(g, px, py, c === SPENT ? 2 : 2.5, c === LIVE ? PAL.ember[3] : c === FINE ? '#ffffff' : PAL.wood[3]); }
    if (q.fumbleT > 0) O(g, x, y, 30, PAL.crimson[4], 0, TAU, 2); else if (hot) { O(g, x, y, 30, PAL.ink, 0, TAU, 4); O(g, x + 1, y + 1, 30, PAL.ember[3], 0, TAU, 2); }
  },
  cross2(g, t) { // mira de las armas largas: munición en arco y tempo del mecanismo
    const q = Game.player.gun, k = View.dpr / View.s * A, x = Math.round(Input.mx * k), y = Math.round(Input.my * k), hot = q.kind === 'carabina' ? q.inLever || (q.inRhythm && q.loaded < q.cap) : q.kind === 'fusil' ? q.inBolt && !q.busy || (q.inRhythm && q.busy) : q.inRhythm && q.loaded < 2 && q.state === 'open';
    if (q.kind === 'recortada') { for (let i = 0; i < 4; i++) O(g, x, y, 20, PAL.ink, i * 1.571 + 0.4, i * 1.571 + 1.17, 4), O(g, x, y, 20, '#ffffff', i * 1.571 + 0.45, i * 1.571 + 1.12, 2); } else for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const n = q.kind === 'fusil' ? 16 : 11; L(g, x + a * 5, y + b * 5, x + a * n, y + b * n, 4, PAL.ink); L(g, x + a * 6, y + b * 6, x + a * (n - 1), y + b * (n - 1), 2, '#ffffff'); }
    R(g, x - 2, y - 2, 5, 5, PAL.ink); R(g, x - 1, y - 1, 3, 3, '#ffffff'); const n = q.cap; for (let i = 0; i < n; i++) { const c = q.ch[i], px = x + (i - (n - 1) / 2) * 7, py = y + 30; R(g, px - 3, py - 4, 6, 9, PAL.ink); R(g, px - 2, py - 3, 4, 7, c === LIVE ? PAL.ember[3] : c === FINE ? '#ffffff' : c === SPENT ? PAL.wood[3] : PAL.steel[1]); }
    if (q.fumbleT > 0) O(g, x, y, 26, PAL.crimson[4], 0, TAU, 2); else if (hot) { O(g, x, y, 25, PAL.ink, 0, TAU, 4); O(g, x + 1, y + 1, 25, PAL.ember[3], 0, TAU, 2); }
  },
  markers(g, cam, w, h) { // los últimos enemigos fuera de pantalla se señalan en el borde
    if (!Game.fighting || Game.queue.length || Game.enemies.length > 4) return;
    for (const e of Game.enemies) { const x = e.x * A - cam.x, y = (e.y - e.h / 2) * A - cam.y; if (x > 0 && x < w && y > 0 && y < h) continue; const px = clamp(x, 24, w - 24), py = clamp(y, 60, h - 160), a = Math.atan2(y - py, x - px); P(g, PAL.ink, spin([20, 0, 0, -11, 0, 11], a, px, py)); D(g, px, py, 10, PAL.ink); D(g, px, py, 7, PAL.bone[3]); R(g, px - 4, py - 2, 3, 4, PAL.ink); R(g, px + 2, py - 2, 3, 4, PAL.ink); P(g, PAL.crimson[4], spin([17, 0, 10, -5, 10, 5], a, px, py)); }
  },
};
