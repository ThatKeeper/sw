// Luz por efectos individuales, sin filtros de pantalla completa.
// reveal(): muestra la copia iluminada del decorado a través de un círculo tramado (disparos, faroles, balas).
// halo(): resplandor aditivo para faroles y energía sobrenatural.
const Light = {
  masks: {}, halos: {}, flashes: [],
  disc(r, col) { // círculo con caída en bandas y trama, para que la luz también sea pixel art
    const key = r + col, m = col ? this.halos : this.masks; if (m[key]) return m[key];
    const [c, g] = mkCanvas(r * 2, r * 2), im = g.createImageData(r * 2, r * 2), k = col ? rgb(col) : [255, 255, 255];
    for (let y = 0; y < r * 2; y++) for (let x = 0; x < r * 2; x++) { const v = 1 - Math.hypot(x - r, y - r) / r; if (v <= 0) continue; const q = Math.min(4, Math.floor(v * 5 + BAYER[(y & 3) * 4 + (x & 3)] / 16)) / 4, i = (y * r * 2 + x) * 4; im.data[i] = k[0]; im.data[i + 1] = k[1]; im.data[i + 2] = k[2]; im.data[i + 3] = q * 255; }
    g.putImageData(im, 0, 0); return m[key] = c;
  },
  reveal(g, x, y, r, k) {
    r = Math.max(16, Math.round(r / 16) * 16); const m = this.disc(r, ''), [t, q] = this.tmp || (this.tmp = mkCanvas(512, 512)); if (r > 256) return; x = Math.round(x - r); y = Math.round(y - r);
    q.globalCompositeOperation = 'source-over'; q.clearRect(0, 0, r * 2, r * 2); q.drawImage(m, 0, 0); q.globalCompositeOperation = 'source-in'; q.drawImage(Scenery.lit, x, y, r * 2, r * 2, 0, 0, r * 2, r * 2); // fuera del círculo no queda nada
    g.globalAlpha = k; g.drawImage(t, 0, 0, r * 2, r * 2, x, y, r * 2, r * 2); g.globalAlpha = 1;
  },
  halo(g, x, y, r, col, k) { g.globalCompositeOperation = 'lighter'; g.globalAlpha = k; g.drawImage(this.disc(r, col), Math.round(x - r), Math.round(y - r)); g.globalAlpha = 1; g.globalCompositeOperation = 'source-over'; },
  flash(x, y, r, life = 0.09, col) { if (ART.flash) this.flashes.push({ x: x * A, y: y * A, r, life, max: life, col }); },
  update(dt) { for (const f of this.flashes) f.life -= dt; this.flashes = this.flashes.filter(f => f.life > 0); },
  draw(g, t, inside) { // sobre el decorado y por debajo de los personajes
    if (ART.halos === false) return; for (const k of Scenery.lamps) { const x = (k.x + (k.dx || 0)) * A, y = (k.y + (k.dy || 0)) * A, z = Anomalias.lampara(k, t), f = z ? z[0] : 1; if (inside(x, y, 60)) this.halo(g, x, y, k.r ? 32 + Math.round(k.r / 32) * 8 : 40, k.col || PAL.ember[1], (0.34 + Math.sin(t * 9 + k.i * 3) * 0.05 + Math.sin(t * 23 + k.i) * 0.04) * f); }
    for (const b of Game.shots) if (!b.wave && b.kind !== 'spike' && b.kind !== 'pillar' && inside(b.x * A, b.y * A, 60)) this.halo(g, b.x * A, b.y * A, 32, b.mine || b.kind && b.kind !== 'acid' ? PAL.ember[1] : b.kind ? '#3d4a1e' : PAL.violet[2], 0.6); for (const [x, y, r, c] of Decor.glows || []) if (inside(x, y, 120)) this.halo(g, x, y, Math.min(128, Math.round(r / 8) * 8), c, 0.4 + Math.sin(t * 2.3 + x) * 0.06); for (const [x, y] of Decor.fires || []) if (inside(x, y, 100)) this.halo(g, x, y - 16, 80, PAL.ember[1], 0.45 + Math.sin(t * 13 + x) * 0.07);
    for (const s of Game.souls) if (inside(s.x * A, s.y * A, 40)) this.halo(g, s.x * A, s.y * A, 24, PAL.ember[1], 0.45);
    for (const f of this.flashes) this.reveal(g, f.x, f.y, f.r * (0.7 + 0.3 * f.life / f.max), Math.min(1, f.life / f.max * 1.3) * ART.flash * Gfx.power);
  },
};
