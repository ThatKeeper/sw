// PARTÍCULAS FÍSICAS. Una reserva fija que se reutiliza: nada se crea ni se tira en mitad de un tiroteo. Cada materia suelta lo suyo.
// Posiciones en unidades de juego, tamaños en píxeles de arte. Las apagadas reciben la luz del sitio; las chispas dan la suya.
const Motas = {
  ASTILLA: 0, CHISPA: 1, POLVO: 2, CRISTAL: 3, GOTA: 4, HUMO: 5, CENIZA: 6,
  //        gravedad, freno, rebote, choca
  REGLAS: [[620, 0.4, 0.28, 1], [430, 0.5, 0.45, 1], [-14, 3.2, 0, 0], [700, 0.2, 0.36, 1], [760, 0.1, 0, 1], [-34, 1.5, 0, 0], [16, 1.8, 0, 0]],
  pool: Array.from({ length: 640 }, () => ({ k: 0, x: 0, y: 0, vx: 0, vy: 0, a: 0, va: 0, life: 0, max: 1, col: '', s: 1 })), n: 0,
  get cap() { return Math.max(60, Math.round(this.pool.length * Math.min(1, FX.keep) * (Gfx.drop > 2 ? 0.6 : 1))); },
  add(k, x, y, vx, vy, life, col, s = 2) {
    if (FX.keep < 1 && vr() > FX.keep) return; if (x * A < this.x0 || x * A > this.x1 || y * A < this.y0 || y * A > this.y1) return; // lejos de la pantalla no se ve
    if (this.n >= this.cap) { const q = this.pool[0]; this.pool[0] = this.pool[this.n - 1]; this.pool[this.n - 1] = q; this.n--; } const p = this.pool[this.n++]; p.k = k; p.x = x; p.y = y; p.vx = vx; p.vy = vy; p.life = p.max = life; p.col = col; p.s = s; p.a = vr() * 6; p.va = vrnd(-16, 16); p.rest = false;
  },
  // Abanico: a dirección, sp abertura, v velocidad
  fan(k, n, x, y, a, sp, v, life, cols, s = 2) { n = Math.round(n * (0.5 + Gfx.power * 0.5)); for (let i = 0; i < n; i++) { const q = a + vrnd(-sp, sp), u = v * vrnd(0.25, 1); this.add(k, x, y, Math.cos(q) * u, Math.sin(q) * u, life * vrnd(0.6, 1.1), vpick(cols), s * vrnd(0.7, 1.25)); } },
  view(cam, w, h) { this.x0 = cam.x - 220; this.x1 = cam.x + w + 220; this.y0 = cam.y - 220; this.y1 = cam.y + h + 220; }, x0: -1e9, x1: 1e9, y0: -1e9, y1: 1e9,
  // Un soplo empuja lo que está en el aire y levanta lo posado
  blow(x, y, r, v) { for (let i = 0; i < this.n; i++) { const p = this.pool[i], dx = p.x - x, dy = p.y - y, d = Math.hypot(dx, dy); if (d < r) { const k = (1 - d / r) * v / (d + 6); p.vx += dx * k; p.vy += dy * k - v * 0.25 * (1 - d / r); p.rest = false; } } },
  tick(dt) {
    const w = Ambiente.wind * 26 * Anomalias.aire, sube = Anomalias.viva ? 46 * Anomalias.k : 0; for (let i = 0; i < this.n; i++) {
      const p = this.pool[i], [g, drag, b, hits] = this.REGLAS[p.k]; if ((p.life -= dt) <= 0) { this.pool[i] = this.pool[--this.n]; this.pool[this.n] = p; i--; continue; } if (p.rest) continue;
      p.vy += (p.k === 6 && sube ? g - sube : g) * dt; const f = Math.max(0, 1 - drag * dt); p.vx *= f; p.vy *= f; if (!hits) p.vx += w * dt * (p.k === 2 ? 1 : 1.6); p.a += p.va * dt; const nx = p.x + p.vx * dt, ny = p.y + p.vy * dt; if (!hits) { p.x = nx; p.y = ny; continue; }
      if (World.solidPx(nx, p.y)) { p.vx *= -b; } else p.x = nx; const floor = p.vy > 0 && World.isPlat(Math.floor(p.x / T), Math.floor(ny / T)) && Math.floor(p.y / T) < Math.floor(ny / T);
      if (floor || World.solidPx(p.x, ny)) { if (p.k === 4) { p.life = 0; continue; } if (Math.abs(p.vy) < 46) { p.vy = 0; p.vx *= 0.5; p.rest = Math.abs(p.vx) < 12; } else { p.vy *= -b; p.vx *= 0.66; p.va *= 0.6; } } else p.y = ny;
    }
  },
  draw(g, fire, inside) { // fire: solo las que arden, o solo las demás
    for (let i = 0; i < this.n; i++) {
      const p = this.pool[i]; if ((p.k === 1) !== fire) continue; const x = p.x * A, y = p.y * A; if (!inside(x, y, 24)) continue; const u = p.life / p.max, s = p.s;
      switch (p.k) {
        case 0: { const c = Math.cos(p.a) * s * 2, e = Math.sin(p.a) * s * 2; if (u < 0.2 && i + (u * 40 | 0) & 1) break; L(g, x - c, y - e, x + c, y + e, s > 2 ? 2 : 1, p.col); break; }
        case 1: { const v = Math.hypot(p.vx, p.vy) || 1, l = Math.min(11, v * 0.045) * u + 1; L(g, x, y, x - p.vx / v * l, y - p.vy / v * l, s * u > 1.4 ? 2 : 1, u > 0.7 ? PAL.ember[4] : u > 0.35 ? p.col : PAL.ember[1]); break; }
        case 3: { const c = Math.cos(p.a), e = Math.sin(p.a); P(g, p.col, [x + c * s * 1.6, y + e * s * 1.6, x - e * s, y + c * s, x - c * s, y - e * s]); if (Math.sin(p.a * 2) > 0.6) R(g, x, y, 1, 1, '#ffffff'); break; }
        case 4: R(g, x, y - 1, Math.max(1, s * 0.8), Math.max(2, Math.min(5, Math.abs(p.vy) * 0.02)), p.col); break;
        case 6: R(g, x, y, s > 1.6 ? 2 : 1, 1, p.col); break;
        default: { const q = s * (p.k === 5 ? 1.6 - u * 0.9 : 1.25 - u * 0.45) * 2; g.globalAlpha = Math.min(1, u * 1.4) * (p.k === 5 ? 0.42 : 0.55); D(g, x, y, q, p.col); g.globalAlpha = 1; }
      }
    }
  },
  clear() { this.n = 0; },
};
