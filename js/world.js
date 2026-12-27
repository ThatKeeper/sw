// Escenario: rejilla de casillas de 16 px, colisiones, trazado de balas y objetos interactivos.
// Las dimensiones cambian con cada sala (ver rooms.js); la arena original mide 76x27.
const T = 16;
let MW = 76, MH = 27, WORLD_W = MW * T, WORLD_H = MH * T;
const AIR = 0, ROCK = 1, CRATE = 2, PLAT = 3, GATE = 4, PLANKS = 5, CRACK = 6, SPIKE = 7, GHOST = 8, OOZE = 9, SEAL = 10;
// Lo que frena cuerpos y balas. PLAT y GHOST solo sostienen desde arriba; SPIKE y OOZE hieren al tocarlos.
const SOLID = [false, true, true, false, true, true, true, false, false, false, true];

const World = {
  grid: new Uint8Array(MW * MH),
  spawns: [[6, 22], [14, 22], [22, 22], [30, 22], [38, 24], [51, 22], [12, 18], [38, 18], [63, 17], [71, 17]]
    .map(([c, r]) => ({ x: c * T + 8, y: r * T })),
  fill(c0, r0, c1, r1, v) { for (let r = r0; r <= r1; r++) for (let c = c0; c <= c1; c++) this.grid[r * MW + c] = v; },
  room: null, arena: true, ghost: false, objs: [], moviles: [],
  resize(w, h) { this.moviles = []; MW = w; MH = h; WORLD_W = w * T; WORLD_H = h * T; if (this.grid.length !== w * h) this.grid = new Uint8Array(w * h); this.grid.fill(AIR); },
  at(c, r) { return c < 0 || c >= MW || r < 0 || r >= MH ? Rooms.outside(this.room, c, r) : this.grid[r * MW + c]; },
  solid(c, r) { return SOLID[this.at(c, r)]; },
  isPlat(c, r) { const t = this.at(c, r); return t === PLAT || (t === GHOST && this.ghost); },
  solidPx(x, y) { return this.solid(Math.floor(x / T), Math.floor(y / T)); },

  // La arena original: el pueblo de Seis Tumbas
  build() {
    this.resize(76, 27); this.arena = true; this.objs = []; this.room = null;
    const f = this.fill.bind(this);
    f(0, 22, MW - 1, MH - 1, ROCK);
    f(0, 0, 1, 21, ROCK); f(MW - 2, 0, MW - 1, 21, ROCK);    // paredes del cañón
    f(33, 22, 43, 23, AIR);                                   // zanja de la vía
    f(58, 17, 73, 21, ROCK); f(58, 19, 73, 21, AIR);          // meseta y túnel de la mina
    f(58, 19, 58, 21, GATE); f(68, 19, 68, 21, PLANKS);
    f(6, 18, 20, 18, PLAT); f(8, 14, 18, 14, PLAT);           // salón: balcón y tejado
    f(23, 10, 28, 10, PLAT);
    f(31, 18, 45, 18, PLAT); f(34, 14, 42, 14, PLAT);         // campanario central
    f(53, 19, 57, 19, PLAT); f(48, 13, 54, 13, PLAT); f(61, 13, 69, 13, PLAT);
    f(24, 21, 25, 21, CRATE); f(25, 20, 25, 20, CRATE); f(47, 21, 48, 21, CRATE); f(66, 16, 66, 16, CRATE);
    this.barrels = [[17, 22], [28, 22], [36, 24], [50, 22], [62, 17], [38, 14], [10, 18]].map(([c, r]) => ({ x: c * T + 8, y: r * T, on: true, fuse: 0 }));
    this.bell = { x: 38 * T + 8, y: 186, r: 10, swing: 0, cd: 0 };
    this.target = { x: 71 * T, y: 196, r: 8, hit: false };
    this.bottle = { x: 63 * T + 8, y: 22 * T, on: true };
    this.relic = { x: 71 * T, y: 22 * T, on: true };
    this.gateY = 0;
  },
  refill() { for (const b of this.barrels) { b.on = true; b.fuse = 0; } this.bottle.on = true; },

  update(dt) {
    for (const k of this.barrels) if (k.on && k.fuse > 0 && (k.fuse -= dt) <= 0) Game.explode(k);
    if (Game.camp) Artes.tick(dt); if (!this.arena) return; const b = this.bell;
    b.cd = Math.max(0, b.cd - dt); b.swing *= Math.pow(0.35, dt);
    if (this.target.hit) this.gateY = Math.min(48, this.gateY + 60 * dt);
  },
  openGate() {
    if (this.target.hit) return;
    this.target.hit = true; this.fill(58, 19, 58, 21, AIR); if (Game.camp) Camp.set('seis_mina');
    Sfx.play('gate'); Game.toast('La mina se ha abierto', 'Al este, bajo la meseta');
  },
  breakPlanks() {
    if (!this.arena || this.at(68, 20) !== PLANKS) return;
    this.fill(68, 19, 68, 21, AIR); for (let r = 19; r < 22; r++) Destrozos.tile(68, r, PLANKS); Sfx.play('crack'); Game.shake(4); if (Game.camp) Camp.set('seis_tablas');
    for (let i = 0; i < 26; i++) FX.add(68 * T + 8, 19 * T + Math.random() * 48, rnd(-120, 120), rnd(-160, 20), rnd(0.5, 1.2), pick(['#8a6438', '#46301f', '#2d1b14']), 3, 700, 0.3);
  },

  boxHits(l, t, r, b) {
    for (let y = Math.floor(t / T); y <= Math.floor(b / T); y++) for (let x = Math.floor(l / T); x <= Math.floor(r / T); x++) if (this.solid(x, y)) return true;
    return false;
  },
  // Mueve un cuerpo {x, y (pies), w, h, vx, vy}. Las plataformas solo frenan al caer.
  move(e, dt) {
    const hw = e.w / 2; e.wall = 0;
    if (e.vx) {
      const nx = e.x + e.vx * dt;
      if (this.boxHits(nx - hw, e.y - e.h + 0.01, nx + hw, e.y - 0.01)) {
        e.wall = Math.sign(e.vx);
        e.x = e.vx > 0 ? Math.floor((nx + hw) / T) * T - hw - 0.01 : (Math.floor((nx - hw) / T) + 1) * T + hw + 0.01;
        e.vx = 0;
      } else e.x = nx;
    }
    const ny = e.y + e.vy * dt, y0 = e.y; e.ground = false; e.onPlat = false;
    if (e.vy >= 0) {
      const r = Math.floor(ny / T), top = r * T; let land = false, plat = true;
      for (let c = Math.floor((e.x - hw) / T); c <= Math.floor((e.x + hw) / T); c++) {
        if (this.solid(c, r)) { land = true; plat = false; }
        else if (this.isPlat(c, r) && !(e.drop > 0) && e.y <= top + 0.01) land = true;
      }
      if (land) { e.y = top; e.fallV = e.vy; e.vy = 0; e.ground = true; e.onPlat = plat; } else e.y = ny;
    } else if (this.boxHits(e.x - hw, ny - e.h, e.x + hw, e.y - 0.01)) {
      e.y = (Math.floor((ny - e.h) / T) + 1) * T + e.h + 0.01; e.vy = 0;
    } else e.y = ny;
    if (this.moviles.length) Artes.pisa(e, y0);
  },
  // Recorre una línea; step(x, y) puede devolver true para detenerla.
  ray(x, y, dx, dy, max, step) {
    for (let d = 0; d < max; d += 2) {
      const px = x + dx * d, py = y + dy * d;
      if (step && step(px, py)) return { x: px, y: py, d };
      if (this.solidPx(px, py)) return { x: px, y: py, d, tile: this.at(Math.floor(px / T), Math.floor(py / T)) };
    }
    return { x: x + dx * max, y: y + dy * max, d: max };
  },
  sees(x0, y0, x1, y1) {
    const d = Math.hypot(x1 - x0, y1 - y0) || 1;
    return this.ray(x0, y0, (x1 - x0) / d, (y1 - y0) / d, d).d >= d;
  },
};

const rnd = (a, b) => a + Math.random() * (b - a);
const pick = a => a[Math.random() * a.length | 0];
const clamp = (v, a, b) => v < a ? a : v > b ? b : v;
const approach = (v, to, d) => v < to ? Math.min(to, v + d) : Math.max(to, v - d);

// Partículas, trazadoras y destellos. Puramente visual.
const FX = {
  parts: [], lines: [], rings: [], keep: 1, spare: [], // las partículas gastadas vuelven a la reserva y se reutilizan
  clear() { this.spare.push(...this.parts); this.parts.length = 0; this.lines = []; this.rings = []; },
  add(x, y, vx, vy, life, col, size = 2, grav = 500, bounce = 0, casing = false) {
    if (this.keep < 1 && vr() > this.keep) return; if (this.parts.length > 420) this.spare.push(this.parts.shift());
    const p = this.spare.pop() || {}; p.x = x; p.y = y; p.vx = vx; p.vy = vy; p.life = p.max = life; p.col = col; p.size = size; p.grav = grav; p.bounce = bounce; p.casing = casing; p.rang = 0; this.parts.push(p);
  },
  burst(x, y, n, cols, spd = 120, life = 0.4, size = 2, grav = 400) {
    for (let i = 0; i < n; i++) { const a = rnd(0, 6.283), s = rnd(0.25, 1) * spd; this.add(x, y, Math.cos(a) * s, Math.sin(a) * s - spd * 0.2, rnd(0.5, 1) * life, pick(cols), size, grav); }
  },
  line(x0, y0, x1, y1, col, w, life) { this.lines.push({ x0, y0, x1, y1, col, w, life, max: life }); },
  ring(x, y, r, col, life = 0.3) { this.rings.push({ x, y, r, col, life, max: life }); },
  update(dt) {
    for (const p of this.parts) {
      p.life -= dt; p.vy += p.grav * dt;
      const nx = p.x + p.vx * dt, ny = p.y + p.vy * dt;
      if (p.bounce) {
        if (World.solidPx(nx, p.y)) p.vx *= -p.bounce; else p.x = nx;
        const hit = World.solidPx(p.x, ny) || (p.vy > 0 && World.isPlat(Math.floor(p.x / T), Math.floor(ny / T)) && Math.floor(p.y / T) < Math.floor(ny / T));
        if (hit) {
          if (p.casing && p.vy > 50 && p.rang < 2) { p.rang++; Sfx.play('casing'); }
          p.vy = Math.abs(p.vy) < 40 ? 0 : -p.vy * p.bounce; p.vx *= 0.6; if (!p.vy) p.grav = 0;
        } else p.y = ny;
      } else { p.x = nx; p.y = ny; }
    }
    let n = 0; for (const p of this.parts) if (p.life > 0) this.parts[n++] = p; else this.spare.push(p); this.parts.length = n;
    for (const l of this.lines) l.life -= dt; this.lines = this.lines.filter(l => l.life > 0);
    for (const r of this.rings) r.life -= dt; this.rings = this.rings.filter(r => r.life > 0);
  },
};
