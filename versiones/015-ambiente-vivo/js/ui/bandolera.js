// LA BANDOLERA. Las cuatro armas cuelgan de una correa de cuero con sus balas; la que se mira se descuelga un poco.
// Debajo, la alforja con lo demás. Al lado, una etiqueta atada con lo que sabe hacer cada arma.
const Bando = {
  W: 360, H: 232, AT: { revolver: [112, 32, -0.1], recortada: [134, 88, 0.06], carabina: [156, 144, -0.05], fusil: [176, 200, 0.05] }, // centro y giro de cada funda
  // Correa: baja en diagonal, con pespunte, hebilla y cartucheras entre funda y funda
  mid(y) { return 88 + y * 0.42 + Math.sin(y * 0.018) * 10; },
  strap() {
    if (this.base) return this.base; const { W, H } = this, [c, g] = mkCanvas(W, H, true), r = seeded(41), I = PAL.ink, half = 31;
    for (let y = 0; y < H; y++) { const x = this.mid(y); R(g, x - half - 2, y, half * 2 + 6, 1, I); R(g, x - half, y, half * 2, 1, '#5b3520'); R(g, x - half, y, 3, 1, '#7a4a2c'); R(g, x + half - 5, y, 5, 1, '#40241a'); if (y % 6 < 4) { R(g, x - half + 6, y, 1, 1, '#c79a5e'); R(g, x + half - 9, y, 1, 1, '#a87c48'); } }
    for (let i = 0; i < 420; i++) { const y = r() * H, x = this.mid(y) - half + 4 + r() * (half * 2 - 12); R(g, x, y, 1 + r() * 4, 1, r() < 0.5 ? '#4d2c1c' : '#6a3f27'); } for (let i = 0; i < 9; i++) { const y = r() * H, x = this.mid(y) - 20 + r() * 34; L(g, x, y, x + 6 + r() * 9, y + 3 - r() * 6, 1, '#3a2016'); }
    const by = 6, bx = this.mid(by); O(g, bx, by + 2, 25, I, 0, TAU, 9); O(g, bx, by + 2, 25, '#b98a3e', 0, TAU, 5); O(g, bx - 1, by + 1, 26, '#e8c678', 3.4, 5.2, 2); return this.base = c;
  },
  // Cartuchos en sus trabillas: tantos como lleva el arma cargados, y los demás huecos
  shells(g, k, own, x, y) {
    const n = own.cap, st = { revolver: [5, 13, '#c08a3e', '#e6d3a4'], recortada: [8, 17, '#9c2430', '#d9b25c'], carabina: [4, 14, '#c79243', '#b9bec4'], fusil: [6, 19, '#b87f37', '#8d9298'] }[k], step = st[0] + 3;
    for (let i = 0; i < n; i++) { const q = own.ch[i], X = Math.round(x + (i - (n - 1) / 2) * step), Y = Math.round(y - X * 0.02 + x * 0.02); R(g, X - st[0] / 2 - 1, Y - 6, st[0] + 2, st[1], PAL.ink); if (q === EMPTY) R(g, X - st[0] / 2, Y - 5, st[0], st[1] - 2, '#23130d'); else { R(g, X - st[0] / 2, Y - 5, st[0], st[1] - 2, q === SPENT ? '#6b5330' : st[2]); R(g, X - st[0] / 2, Y - 5, 1, st[1] - 2, '#f2dca0'); R(g, X - st[0] / 2, Y + st[1] - 11, st[0], 4, q === FINE ? '#fff0b4' : q === SPENT ? '#23130d' : st[3]); } R(g, X - st[0] / 2 - 1, Y - 1, st[0] + 2, 4, '#7a4a2c'); R(g, X - st[0] / 2 - 1, Y + 2, st[0] + 2, 1, '#40241a'); }
  },
  draw(c, sel) {
    const g = c.getContext('2d'), p = Game.player, { W, H } = this; g.clearRect(0, 0, W, H); g.drawImage(this.strap(), 0, 0);
    WEAPON_ORDER.forEach(k => {
      const own = p.guns[k], [x0, y, a] = this.AT[k], on = sel === k, x = x0 + (on ? 14 : 0); if (!own) { for (const d of [-26, 26]) { R(g, x0 + d - 5, y - 13, 10, 26, PAL.ink); R(g, x0 + d - 4, y - 12, 8, 24, '#3a2016'); } return; }
      const [q, h] = mkCanvas(130, 60, true); Wheel.gun(h, k, own, 65, 32, false); const s = k === 'revolver' || k === 'recortada' ? 2 : 1.5; g.save(); g.imageSmoothingEnabled = false; g.translate(x, y); g.rotate(a + (on ? -0.05 : 0)); g.globalAlpha = 0.45; g.globalCompositeOperation = 'source-over'; const [sh, sg] = mkCanvas(130, 60, true); sg.drawImage(q, 0, 0); sg.globalCompositeOperation = 'source-in'; R(sg, 0, 0, 130, 60, '#0b0608'); g.drawImage(sh, -65 * s + 4, -32 * s + (on ? 10 : 5), 130 * s, 60 * s); g.globalAlpha = 1; g.drawImage(q, -65 * s, -32 * s, 130 * s, 60 * s); g.restore();
      if (!on) { const d = k === 'revolver' ? 8 : 0; P(g, PAL.ink, [x + d - 8, y - 17, x + d + 7, y - 17, x + d + 9, y + 17, x + d - 6, y + 17]); P(g, '#70432a', [x + d - 6, y - 16, x + d + 5, y - 16, x + d + 7, y + 16, x + d - 4, y + 16]); R(g, x + d - 4, y - 14, 1, 26, '#c79a5e'); D(g, x + d + 1, y + 9, 3, PAL.ink); D(g, x + d + 1, y + 9, 2, '#d9b25c'); }
    });
    WEAPON_ORDER.forEach(k => { const own = p.guns[k], [, y] = this.AT[k], gy = y + 29; if (own && gy < H - 12) this.shells(g, k, own, this.mid(gy) - 2, gy - 3); });
  },
  // La pieza que ve el jugador: el lienzo con un botón invisible encima de cada funda
  view() {
    const c = document.createElement('canvas'); c.width = this.W; c.height = this.H; c.className = 'pix'; const box = el('div', 'bando', c); this.cv = c; this.draw(c); return box;
  },
  rows() { const box = this.view(); return [{ el: box }, ...WEAPON_ORDER.map(k => { const own = Game.player.guns[k], [x, y] = this.AT[k]; return { id: 'w:' + k, label: own ? WEAPON[k].name : 'Hueco vacío', sub: own ? `${own.loaded} de ${own.cap}` : '', gun: k, own, into: box, cls: 'hang' + (own && Game.player.gun === own ? ' held' : ''), css: `top:${(y - 30) / this.H * 100}%;height:${60 / this.H * 100}%` }; })]; },
  // Lo que hay en las recámaras, dibujado como es el arma
  chamber(own) {
    const k = own.kind, [c, g] = mkCanvas(150, 58, true), I = PAL.ink, S = PAL.steel, col = q => ({ [EMPTY]: '#0b0608', [LIVE]: '#c08a3e', [SPENT]: '#5a3b27', [FINE]: '#ffe9a8' })[q];
    if (k === 'revolver') { D(g, 30, 29, 27, I); D(g, 30, 29, 25, S[2]); D(g, 31, 28, 21, S[3]); own.ch.forEach((q, i) => { const a = i * TAU / 6 - Math.PI / 2, x = 30 + Math.cos(a) * 15, y = 29 + Math.sin(a) * 15; D(g, x, y, 6.5, I); D(g, x, y, 5, col(q)); if (q !== EMPTY) D(g, x, y, 2, q === SPENT ? '#23130d' : '#f6e4b0'); }); D(g, 30, 29, 4, I); D(g, 30, 29, 2, S[4]); }
    else if (k === 'recortada') own.ch.forEach((q, i) => { const x = 20 + i * 34; D(g, x, 29, 17, I); D(g, x, 29, 15, S[2]); D(g, x, 29, 11, I); D(g, x, 29, 9, q === LIVE ? '#9c2430' : col(q)); if (q !== EMPTY) D(g, x, 29, 4, q === SPENT ? '#23130d' : '#d9b25c'); });
    else { const n = own.cap, w = k === 'fusil' ? 20 : 9; R(g, 2, 18, n * (w + 2) + 6, 22, I); R(g, 4, 20, n * (w + 2) + 2, 18, S[1]); own.ch.forEach((q, i) => { const x = 6 + i * (w + 2); R(g, x, 23, w, 12, I); if (q !== EMPTY) { R(g, x + 1, 24, w - 2, 10, col(q)); R(g, x + w - Math.ceil(w / 3), 24, Math.ceil(w / 3) - 1, 10, q === SPENT ? '#23130d' : '#b9bec4'); } }); }
    c.className = 'pix drum'; c.setAttribute('role', 'img'); c.setAttribute('aria-label', own.loaded + ' balas cargadas'); return c;
  },
  // La etiqueta del arma
  card({ gun: k, own }) {
    if (this.cv) this.draw(this.cv, k); if (!own) return [el('p', 'kind', 'Arma'), el('h3', '', 'Hueco vacío'), el('p', 'ctx', k === 'recortada' ? 'Una funda corta y ancha. Lo que iba aquí hacía mucho ruido.' : 'La correa está hecha para algo más largo que un revólver.')];
    const w = WEAPON[k], S = Camp.S, p = Game.player, bar = (n, v, m) => el('div', 'bar', el('span', '', n), Kit.meter(v, m), el('b', '', String(v))), mods = Object.entries(MODS).filter(([, m]) => m.gun === k), alt = Camp.has('a_' + k), A = ITEMS['a_' + k];
    return [el('div', 'tagtop', el('div', '', el('p', 'kind', p.gun === own ? 'En la mano' : 'En la correa'), el('h3', '', w.name)), this.chamber(own)), el('p', 'ctx', Books.gunTxt(k)),
      el('div', 'trick' + (alt ? ' on' : ''), Icons.el(alt ? 'tambor' : 'candado', alt ? 'bronce' : 'gris'), el('p', '', el('b', '', alt ? A.name : 'Una maña por aprender'), alt ? Keys.text(A.txt) : 'Quien usó antes un arma como ésta sabía algo más. Lo dejaría apuntado en algún sitio.')),
      el('div', 'bars', bar(w.pellets > 1 ? 'Daño por posta' : 'Daño', w.live, 80), bar('Bala fina', w.fine, 80), bar('Capacidad', own.cap, 12), bar('Alcance', Math.round(w.range / 16), 75)),
      el('h5', '', 'Trabajo de armero'), el('ul', 'mods', ...mods.map(([id, m]) => el('li', S.mods.includes(id) ? 'on' : '', Icons.el('pieza', S.mods.includes(id) ? 'bronce' : 'gris'), el('span', '', el('b', '', m.name), S.mods.includes(id) ? m.txt : 'Sin montar')))), el('div', 'acts', p.gun !== own && Kit.btn('main', 'Empuñar', () => { p.draw(k); Menus.sel = 'w:' + k; Sfx.play('uiHebilla'); Menus.render(true); }, { icon: 'mano', snd: '' }))];
  },
};
