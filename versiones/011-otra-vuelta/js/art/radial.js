// MENÚ RADIAL DE ARMAS. Se mantiene Q: el mundo casi se detiene, el ratón elige sector y al soltar se desenfunda.
// Un toque corto de Q alterna con la última arma usada. Cada sector coincide con las teclas 1 a 4.
const Wheel = {
  on: false, t: 0, sel: -1, cx: 0, cy: 0, last: null, R: [44, 128],
  get guns() { return WEAPON_ORDER.map(k => Game.player.guns[k] || null); },
  open() {
    if (!Game.camp) return UI.say('En Oleadas solo llevas el revólver'); if (Eye.on || Eye.firing) return;
    if (this.guns.filter(Boolean).length < 2) return UI.say('Todavía no llevas otra arma');
    this.on = true; this.t = 0; this.cx = Input.mx; this.cy = Input.my; this.sel = -1; this.moved = false; Sfx.play('radial'); document.body.dataset.wheel = 1;
  },
  close(take) {
    if (!this.on) return; const p = Game.player, own = WEAPON_ORDER; let k = this.sel >= 0 ? own[this.sel] : null; this.on = false; delete document.body.dataset.wheel; Input.take('Mouse0', 'Mouse2');
    if (take && !k && this.t < 0.22) k = this.last && p.guns[this.last] && this.last !== p.gun.kind ? this.last : own.find(g => p.guns[g] && g !== p.gun.kind);
    if (take && k && p.guns[k]) p.draw(k); else Sfx.play('enfunda');
  },
  update(dt) { // en tiempo real
    const I = Input; if (!this.on) { if (I.take('KeyQ') && !Game.player.dead) this.open(); return; }
    this.t += dt; I.take('KeyQ'); // el cursor real no se puede mover: se elige por el desplazamiento desde donde estaba al abrir
    const dx = I.mx - this.cx, dy = I.my - this.cy, d = Math.hypot(dx, dy); let s = this.sel;
    if (d > 26) { s = Math.round((Math.atan2(dy, dx) + Math.PI / 2) / (TAU / 4)); s = ((s % 4) + 4) % 4; } else if (this.moved) s = -1;
    if (d > 26) this.moved = true; for (let i = 0; i < 4; i++) if (I.take('Digit' + (i + 1))) { this.sel = i; return this.close(true); }
    if (I.wheel) { const own = this.guns.map((g, i) => g ? i : -1).filter(i => i >= 0), at = own.indexOf(s); s = own[(at + Math.sign(I.wheel) + own.length) % own.length]; I.wheel = 0; this.cx = I.mx; this.cy = I.my; this.moved = false; }
    if (s !== this.sel) { this.sel = s; if (s >= 0) Sfx.play('marca', s); }
    if (Game.player.dead) return this.close(false); if (!I.held('KeyQ') || I.take('Mouse0')) this.close(true); else if (I.take('Mouse2')) this.close(false);
  },
  draw(G, w, h) {
    const k = this.on ? Math.min(1, this.t / 0.09) : 0; if (!k) return; const cx = w >> 1, cy = Math.round(h * 0.45), e = 1 - (1 - k) * (1 - k), r0 = this.R[0] * e, r1 = this.R[1] * e, p = Game.player, S = PAL.steel, W = PAL.wood;
    G.globalAlpha = 0.55 * k; R(G, 0, 0, w, h, PAL.ink); G.globalAlpha = 1; D(G, cx, cy, r1 + 9, PAL.ink); O(G, cx, cy, r1 + 6, S[2], 0, TAU, 3); O(G, cx, cy, r1 + 7, S[4], 3.6, 5.4, 1);
    for (let i = 0; i < 4; i++) {
      const own = p.guns[WEAPON_ORDER[i]], hot = i === this.sel, cur = own === p.gun, a = i * TAU / 4 - Math.PI / 2, pts = [], n = 14, half = TAU / 8 - 0.035, out = r1 + (hot && own ? 7 : 0);
      for (let j = 0; j <= n; j++) { const u = a - half + 2 * half * j / n; pts.push(cx + Math.cos(u) * out, cy + Math.sin(u) * out); } for (let j = n; j >= 0; j--) { const u = a - half + 2 * half * j / n; pts.push(cx + Math.cos(u) * r0, cy + Math.sin(u) * r0); }
      P(G, hot && own ? PAL.crimson[2] : own ? W[1] : '#120a09', pts); for (let j = 0; j < 7; j++) { const u = a - half * 0.8 + j * half * 0.26; L(G, cx + Math.cos(u) * (r0 + 8), cy + Math.sin(u) * (r0 + 8), cx + Math.cos(u + 0.02) * (out - 6), cy + Math.sin(u + 0.02) * (out - 6), 1, hot && own ? PAL.crimson[1] : own ? W[0] : '#0b0606'); }
      if (cur) O(G, cx, cy, r0 + 4, PAL.ember[3], a - half, a + half, 3); const mx = cx + Math.cos(a) * (r0 + r1) / 2, my = cy + Math.sin(a) * (r0 + r1) / 2;
      this.gun(G, WEAPON_ORDER[i], own, mx, my - 6, hot);
      const num = Words.get(String(i + 1), 16, hot ? PAL.ember[4] : PAL.bone[own ? 3 : 1], { th: 2 }); G.drawImage(num, Math.round(mx - num.width / 2), Math.round(my - (i ? 48 : 40)));
      if (own) this.ammo(G, own, mx, my + 18);
    }
    D(G, cx, cy, r0 - 4, PAL.ink); O(G, cx, cy, r0 - 5, S[2], 0, TAU, 2); if (this.sel >= 0) { const a = this.sel * TAU / 4 - Math.PI / 2, q = (...z) => spin(z, a, cx, cy); P(G, PAL.ember[3], q(r0 - 9, 0, r0 - 20, -8, r0 - 20, 8)); } else D(G, cx, cy, 5, S[3]);
    const g = this.sel >= 0 ? this.guns[this.sel] : p.gun, name = g ? WEAPON[g.kind].name : 'Sin encontrar', c = Words.get(name, 26, g ? PAL.bone[4] : PAL.steel[4], { low: g ? PAL.sand[3] : null, th: 3 }); G.drawImage(c, Math.round(cx - c.width / 2), Math.round(cy + r1 + 12));
  },
  // Cada arma se dibuja con el mismo arte que en la mano; la que falta, en silueta
  gun(G, kind, own, x, y, hot) {
    if (!this.pics) this.pics = {}; if (!this.pics[kind]) this.pics[kind] = Assets.frame('w:' + kind); if (!this.pics[kind]) {
      const [c, g] = mkCanvas(100, 60, true), len = { revolver: 34, recortada: 30, carabina: 48, fusil: 58 }[kind], ox = 50 - (len - ({ carabina: 22, fusil: 26 }[kind] || 8)) / 2, fake = { ch: [LIVE, LIVE], idx: 0 };
      if (kind === 'revolver') Hero.revolver(g, fake, ox, 32, -0.12, 0, 0, null); else Hero[kind](g, fake, (...p) => spin(p, -0.12, ox, 32), 0, 0, -0.12, ox, 32); const [s, sg] = mkCanvas(100, 60); for (const [a, b] of CROSS) sg.drawImage(c, a / 2, b / 2); sg.globalCompositeOperation = 'source-in'; sg.fillStyle = PAL.ink; sg.fillRect(0, 0, 100, 60); sg.globalCompositeOperation = 'source-over'; sg.drawImage(c, 0, 0); s.ox = s.oy = 0; this.pics[kind] = s; if (Sprites.spy) Sprites.spy('w:' + kind, s);
    }
    const c = own ? this.pics[kind] : Sprites.flat(this.pics[kind], '#2a1a18'), b = hot && own ? 2 : 0; G.drawImage(c, Math.round(x - 50), Math.round(y - 30 - b));
  },
  ammo(G, g, x, y) { const n = g.cap, w = Math.min(9, 60 / n); for (let i = 0; i < n; i++) { const c = g.ch[i], X = Math.round(x - n * w / 2 + i * w); R(G, X, y, w - 2, 9, PAL.ink); R(G, X + 1, y + 1, w - 4, 7, c === LIVE ? PAL.ember[3] : c === FINE ? '#ffffff' : c === SPENT ? PAL.wood[3] : PAL.steel[1]); } },
};
