// CLIMA QUE SE VE. Las reglas del tiempo (quién te ve, quién acierta, dónde cae el rayo) siguen en Cielo, que decide QUÉ tiempo hace.
// Aquí se decide CÓMO se ve: valores continuos que suben y bajan despacio, con rachas y variantes, y que leen los demás sistemas:
// el viento (Ambiente, Motas, Destrozos), la niebla y la luz (Luces, Compo), las salpicaduras, los charcos y los relámpagos.
const Clima = {
  // Valores de llegada por tiempo: agua, arena, niebla, nube, tensión eléctrica, viento
  TIEMPO: {
    raso: { viento: 0.55 }, polvareda: { arena: 0.85, viento: 2.5, nube: 0.35 }, lluvia: { agua: 0.62, viento: 1, nube: 0.85, rayo: 0.12 },
    niebla: { bruma: 1, viento: 0.28, nube: 0.3 }, tormenta: { arena: 0.18, viento: 2, nube: 1, rayo: 1, seco: 0.5 },
  },
  // Lo que cada región pone siempre de su parte, haga el tiempo que haga
  REGION: { polvo: { seco: 0.6 }, pueblo: { seco: 0.35 }, linde: { seco: 0.8, ceniza: 0.5 }, ruina: { seco: 0.4 }, consagrada: { ceniza: 0.55 }, huerto: { ceniza: 0.3 }, noche: { seco: 0.2 } },
  // Salas con su propio aire
  SALA: {
    canon: { viento: 0.5, seco: 0.3 }, canonbermejo: { viento: 0.6, seco: 0.3 }, viaducto: { viento: 0.9 }, puente: { viento: 0.9 }, acantilado: { viento: 0.7 }, tormenta: { viento: 0.6, nube: 0.35, rayo: 0.3 }, mesa: { viento: 0.5 }, salar: { seco: 0.4, arena: 0.08 },
    ruinasfuerte: { viento: 0.4 }, observatorio: { viento: 0.6 }, chimeneamenor: { ceniza: 0.7 }, tejados: { viento: 0.6 }, camposanto: { bruma: 0.22 }, bosque: { bruma: 0.2 }, lago: { bruma: 0.18 }, arroyo: { bruma: 0.12 }, cactal: { seco: 0.3 },
  },
  CLAVES: ['agua', 'arena', 'bruma', 'nube', 'rayo', 'ceniza', 'seco'], // cuánto tarda cada uno en llegar, en segundos
  RITMO: { agua: 5, arena: 6, bruma: 9, nube: 4, rayo: 4, ceniza: 8, seco: 8, viento: 5 },
  agua: 0, arena: 0, bruma: 0, nube: 0, rayo: 0, ceniza: 0, seco: 0, viento: 0, base: 0.1, sentido: 1, mojado: 0, paso: 0, t: 0, destello: 0, rayoX: 0.5, ecos: [], sala: null, fuera: false, golpe: null,
  cols: null, cv: -1, charcos: [], sal: Array.from({ length: 72 }, () => ({ t: 9 })), si: 0, rodadoras: [], lejos: [],
  // 0 solo el tono, 1 media, 2 todo. Con movimiento reducido, menos aún
  get nivel() { return Gfx.now ? Gfx.now.cl : 1; }, get k() { return [0, 0.6, 1][this.nivel] * Math.max(0.25, Math.min(1, FX.keep)) * (VFX.calm ? 0.45 : 1); },
  // Un suceso cambia el aire un rato: Clima.evento({ arena: 0.4, viento: 1.5 }, 3)
  evento(o, s) { this.golpe = { o, t: s, max: s }; },
  // Racha lenta e irregular, de 0 a 1: ninguna lluvia es igual todo el tiempo
  racha(p) { const t = this.t, s = p + (Camp.S && Camp.S.cielo ? Camp.S.cielo.n || 0 : 0) * 7.3; return clamp(0.5 + Math.sin(t * 0.11 + s) * 0.3 + Math.sin(t * 0.047 + s * 2.1) * 0.25 + Math.sin(t * 0.31 + s * 0.7) * 0.12, 0, 1); },
  meta() {
    const out = Game.camp ? Cielo.out : false, name = Decor.biome ? Object.keys(BIOME).find(k => BIOME[k] === Decor.biome) : 'polvo', m = { agua: 0, arena: 0, bruma: 0, nube: 0, rayo: 0, ceniza: 0, seco: 0, viento: 0.08 }, sum = (o, k = 1) => { if (o) for (const q in o) m[q] = (m[q] || 0) + o[q] * k; };
    if (!Game.camp) { m.viento = 0.55; m.seco = 0.4; return m; } if (!out) return m; const W = Cielo.quiet ? 'raso' : Cielo.weather, n = Camp.S && Camp.S.cielo ? Camp.S.cielo.r * 997 % 1 : 0.5; // la misma tirada decide si viene fuerte o floja
    m.viento = 0; sum(this.TIEMPO[W]); sum(this.REGION[name]); sum(this.SALA[Camp.room.id]); const r = this.racha(1), fza = 0.55 + n * 0.6;
    m.agua *= clamp(fza * (0.55 + r * 0.85), 0.25, 1.6); m.arena *= 0.7 + r * 0.45; m.bruma *= 0.75 + r * 0.35; m.ceniza *= 0.6 + r * 0.6; if (m.agua > 0.6) { m.rayo += (m.agua - 0.6) * 1.2; m.viento += (m.agua - 0.5) * 1.5; m.bruma += 0.2; } if (m.agua > 0) m.seco = 0;
    if (Camp.boss && Camp.boss.on) { m.viento += 0.7; m.seco += 0.2; } // en los duelos se levanta aire
    return m;
  },
  tick(dt) {
    if (this.cv !== Materia.version) this.mapa(); this.t += dt; const m = this.meta(), out = !Game.camp || Cielo.out, id = Game.camp && Camp.room ? Camp.room.id : '', snap = this.sala === null || !this.fuera && out; if (this.sala !== id) { this.sala = id; this.rodadoras = []; for (const s of this.sal) s.t = 9; } this.fuera = out;
    if (this.golpe) { const g = this.golpe; g.t -= dt; const u = Math.min(1, g.t / g.max * 2, (g.max - g.t) * 4); for (const k in g.o) m[k] = (m[k] || 0) + g.o[k] * Math.max(0, u); if (g.t <= 0) this.golpe = null; }
    for (const k of this.CLAVES) this[k] = snap || !out ? (out ? m[k] : 0) : approach(this[k], m[k], dt / this.RITMO[k]);
    this.base = snap ? m.viento : this.base + (m.viento - this.base) * Math.min(1, dt / (this.golpe ? 0.5 : 2.2)); const key = (Camp.S && Camp.S.cielo ? Camp.S.cielo.n || 0 : 0) * 5 + id.length, want = key % 3 ? 1 : -1; this.sentido = snap ? want : approach(this.sentido, want, dt * 0.25);
    // Rachas: el viento respira y de vez en cuando empuja de verdad
    const t = this.t, g = Math.max(0, Math.sin(t * 0.37 + Math.sin(t * 0.13) * 2)) ** 4, f = 0.62 + 0.26 * Math.sin(t * 0.7) + 0.16 * Math.sin(t * 1.9 + 1) + g * 0.6; this.viento = this.base * f * this.sentido; this.rafaga = g; this.paso += this.viento * dt * Anomalias.aire;
    // La tierra tarda en mojarse y mucho más en secarse
    this.mojado = snap ? Math.min(1, this.agua * 1.6) : this.agua > 0.05 ? Math.min(1, this.mojado + dt * this.agua * 0.11) : Math.max(0, this.mojado - dt * (0.012 + Math.abs(this.viento) * 0.006)); if (!out) this.mojado = 0;
    this.destello = 0; for (const e of this.ecos) { e.t += dt; if (e.t >= 0) this.destello = Math.max(this.destello, e.k * Math.max(0, 1 - e.t / e.d)); } this.ecos = this.ecos.filter(e => e.t < e.d); for (const l of this.lejos) l.t += dt; this.lejos = this.lejos.filter(l => l.t < 0.22);
    const play = Game.mode === 'play' || Game.mode === 'title'; if (this.rayo > 0.08 && out && play && this.nivel) { this.espera = (this.espera ?? vrnd(2, 6)) - dt * Math.min(1.4, this.rayo); if (this.espera <= 0) { this.espera = vrnd(5, 13); this.relampago(vrnd(0.12, 0.88), vrnd(0.3, 0.65)); } }
    for (const s of this.sal) s.t += dt; if (this.nivel && play) { this.llueve(dt); this.levanta(dt); this.rueda(dt); }
  },
  // ---- Relámpagos ----
  // u: dónde de la pantalla, de 0 a 1; k: cerca (1) o lejos. Dos destellos, luz con dirección y el trueno, que tarda lo suyo
  relampago(u, k, truena = true) {
    const c = VFX.calm; this.rayoX = u; this.ecos = c ? [{ t: 0, d: 0.5, k: k * 0.3 }] : [{ t: 0, d: 0.11, k }, { t: -0.15, d: 0.42, k: k * 0.75 }]; if (k < 0.95) { const s = seeded(vr() * 1e6 | 0), p = [], n = 13; let x = 0; for (let i = 0; i <= n; i++) { p.push([x, i / n]); x += (s() - 0.5) * 34; } this.lejos.push({ t: 0, u, k, p, r: [3 + s() * 5 | 0, (s() - 0.5) * 60] }); }
    if (truena && Sfx.ctx) { const d = (1 - k) * 2.6; Sfx.noise(1.9, 420, 0.32 * k, 'lowpass', 0.5, 45, d); Sfx.noise(0.5, 900, 0.16 * k, 'lowpass', 0.6, 90, d); }
    if (k > 0.55) { this.golpe ||= { o: { viento: 1.1 }, t: 1.8, max: 1.8 }; }
  },
  // Rayo de los que hacen daño: lo decide Cielo.storm
  cae(x, y) { this.relampago(clamp((x - Game.cam.x) / View.w, 0, 1), 1, false); Luces.spark(x, y - 30, 420, '#cfd8ff', 1.8, 0.3, 1); Impactos.quemado(x, y); Motas.fan(1, 18, x, y - 4, -Math.PI / 2, 1.1, 320, 0.7, ['#cfd8ff', PAL.ember[4]], 2.2); Entorno.temblor(x, y, 90, 0.8); Ambiente.gust(x, y, 160, 1); },
  // ---- Dónde da el cielo ----
  // Por columna, la primera casilla que para la lluvia; y los tramos llanos donde se hace charco
  mapa() {
    this.cv = Materia.version; const c = this.cols = new Int16Array(MW), P = this.charcos = []; for (let x = 0; x < MW; x++) { let y = 0; while (y < MH) { const t = World.at(x, y); if (SOLID[t] || t === PLAT || t === OOZE) break; y++; } c[x] = y; }
    if (Decor.biome && !Decor.biome.sky) return; const r = seeded([...(World.room ? World.room.id : 'arena')].reduce((a, q) => a * 31 + q.charCodeAt(0) | 0, 5)); for (let x = 1; x < MW - 1; x++) { const y = c[x]; let e = x; while (e < MW - 1 && c[e] === y && World.at(e, y) === ROCK) e++; if (e - x >= 3) { for (let a = x + r() * 2; a + 1.6 < e; a += 3 + r() * 6) { const w = Math.min(e - a - 0.3, 1.3 + r() * 2.6); P.push({ x: a * T, w: w * T, y: y * T, s: 0.25 + r() * 0.6 }); } } x = Math.max(x, e - 1); }
  },
  suelo(x) { const c = Math.floor(x / T); return c < 0 || c >= MW || !this.cols ? -1 : this.cols[c]; },
  cubierto(x, y) { const r = this.suelo(x); return r >= 0 && y > r * T + 2; },
  // ---- Lluvia que toca el suelo ----
  llueve(dt) {
    if (this.agua < 0.04) return; let n = this.agua * 95 * this.k * dt + (this.resto || 0); const cam = Game.cam; this.resto = n % 1; for (n = Math.floor(n); n > 0; n--) {
      const x = cam.x + vr() * View.w, r = this.suelo(x); if (r < 0 || r >= MH) continue; const y = r * T; if (y < cam.y || y > cam.y + View.h) continue; const s = this.sal[this.si = (this.si + 1) % this.sal.length], ch = World.at(Math.floor(x / T), r) === OOZE ? 1 : this.mojado > 0.3 && this.charcos.some(q => q.y === y && x > q.x && x < q.x + q.w) ? 1 : 0; s.x = x; s.y = y + (ch && World.at(Math.floor(x / T), r) === OOZE ? 2.5 : 0); s.t = 0; s.ch = ch; s.k = 0.6 + vr() * 0.6;
      if (vr() < 0.3) Motas.fan(4, 2, x, y - 1, -Math.PI / 2, 0.9, 60 + this.agua * 30, 0.3, ['#8d99b4', '#aab4c8'], 1.1);
    }
    // también da en los cuerpos
    for (const e of [Game.player, ...Game.enemies]) if (e && !e.dead && !e.under && vr() < dt * 26 * this.agua * this.k && !this.cubierto(e.x, e.y - e.h)) Motas.fan(4, 2, e.x + vrnd(-e.w / 2, e.w / 2), e.y - e.h, -Math.PI / 2, 1.2, 55, 0.25, ['#8d99b4', '#aab4c8'], 1);
  },
  // Polvo que el viento arranca del suelo seco, arena a ras de tierra y matas rodadoras
  levanta(dt) {
    const v = Math.abs(this.viento), k = (this.seco * 0.5 + this.arena * 1.6) * Math.max(0, v - 0.35) * (1 - this.mojado); if (k <= 0.02 || !this.fuera) return; const K = Entorno.polvo(), cam = Game.cam; for (let n = k * 26 * this.k * dt + vr(); n > 1; n--) { const x = cam.x + vr() * View.w, r = this.suelo(x); if (r < 1 || r >= MH) continue; Motas.add(2, x, r * T - vrnd(1, 5), this.viento * vrnd(20, 52), vrnd(-22, -3), vrnd(0.5, 1.1), vpick(K), vrnd(1.6, 3.6)); }
  },
  rueda(dt) {
    const L = this.rodadoras, st = Decor.biome ? Decor.biome.style : 'tierra', v = this.viento; if (st === 'tierra' && this.fuera && this.mojado < 0.2 && Math.abs(v) > 0.5 && L.length < 2 && this.nivel && Entorno.on && vr() < dt * 0.05 * Math.abs(v)) { const s = v > 0 ? -14 : View.w + 14, x = Game.cam.x + s, r = this.suelo(x); if (x > 4 && x < WORLD_W - 4 && r > 1 && r < MH) L.push({ x, y: r * T - 20, vx: v * 50, vy: 0, a: 0, r: vrnd(5, 8) }); }
    for (const q of L) { q.vx += (v * 78 - q.vx) * dt * 0.9 + Ambiente.push(q.x, q.y) * 60 * dt; q.vy = Math.min(420, q.vy + 520 * dt - Math.max(0, Ambiente.push(q.x, q.y)) * 300 * dt); const nx = q.x + q.vx * dt, ny = q.y + q.vy * dt; if (World.solidPx(nx + Math.sign(q.vx) * q.r, q.y - 3)) { q.vx *= -0.3; q.vy = -190; } else q.x = nx; if (World.solidPx(q.x, ny + q.r) || q.vy > 0 && World.isPlat(Math.floor(q.x / T), Math.floor((ny + q.r) / T)) && Math.floor((q.y + q.r - 0.1) / T) < Math.floor((ny + q.r) / T)) { if (q.vy > 60) Motas.fan(2, 2, q.x, q.y + q.r, -1.57, 1, 26, 0.5, Entorno.polvo(), 2.2); q.vy = q.vy > 40 ? -q.vy * 0.55 - 26 * Math.abs(v) : 0; } else q.y = ny; q.a += q.vx * dt / q.r; }
    this.rodadoras = L.filter(q => q.x > Game.cam.x - 60 && q.x < Game.cam.x + View.w + 60 && q.x > -20 && q.x < WORLD_W + 20 && q.y < WORLD_H + 40);
  },
  // ---- Dibujo ----
  gota(z, s, c) { const k = z + ',' + s + ',' + c, m = this.gotas || (this.gotas = {}); if (!m[k]) { const l = [8, 13, 19][z], [cv, g] = mkCanvas(Math.abs(s) + 3, l + 1); for (let i = 0; i < l; i++) R(g, (s > 0 ? 0 : -s) + s * i / l, i, z > 1 && i > l * 0.4 ? 2 : 1, 1, i < l * 0.35 ? c + '66' : c); m[k] = cv; } return m[k]; },
  // Detrás del decorado: lejanía que se borra, cortina de lluvia y el rayo entre las nubes
  fondo(g, cam, w, h) {
    if (!this.fuera || !Game.camp) return; const t = this.t; for (const l of this.lejos) { if (l.t > 0.07 && l.t < 0.13) continue; const x = l.u * w, H = h * (0.4 + l.k * 0.2); for (let i = 1; i < l.p.length; i++) { const [a, b] = l.p[i - 1], [c, d] = l.p[i]; L(g, x + a, b * H, x + c, d * H, l.k > 0.5 ? 3 : 2, '#8a92c8'); L(g, x + a, b * H, x + c, d * H, 1, '#f2f4ff'); if (i === l.r[0]) L(g, x + a, b * H, x + a + l.r[1], b * H + 46, 1, '#c4caf0'); } }
    const far = Math.min(0.72, this.arena * 0.62 + this.bruma * 0.4 + this.agua * 0.16); if (far > 0.02) { const c = this.arena > this.bruma ? '#b98350' : '#8c94a6'; g.globalAlpha = far * 0.55; R(g, 0, 0, w, h, c); g.globalAlpha = far * 0.6; for (let i = 0; i < 4; i++) { const x = ((i * 377 + this.paso * 90 - cam.x * 0.3) % (w + 480) + w + 480) % (w + 480) - 240; g.drawImage(Light.disc(240, c), x - 240, h * (0.35 + i % 3 * 0.17) - 240); } g.globalAlpha = 1; }
    if (this.agua > 0.03 && this.nivel) this.cortina(g, cam, w, h, 0, this.agua * 150 * this.k | 0, 0.45);
  },
  cortina(g, cam, w, h, z, n, par) {
    const c = ['#4e5a72', '#7d89a4', '#aab4c8'][z], v = [560, 820, 1060][z], s = clamp(Math.round(this.viento * [3, 5, 7][z]), -14, 14), im = this.gota(z, s, c), sl = s / [8, 13, 19][z], t = this.t, W = w + 60, H = h + 40; for (let i = 0; i < n; i++) { const Y = ((i * 53.7 * (z + 1.3) + t * v * (0.85 + (i * 0.618 % 1) * 0.3) - cam.y * par) % H + H) % H, x = (((i * 97.3 + Y * sl - cam.x * par) % W) + W) % W - 30, y = Y - 20; if (par === 1) { const r = this.suelo((x + cam.x) / A); if (r >= 0 && y + cam.y > r * Q - 8) continue; } g.drawImage(im, Math.round(x), Math.round(y)); }
  },
  // Sobre el decorado: suelo oscuro de agua, charcos que responden, salpicaduras
  suelos(g, inside) {
    const m = this.mojado; if (m > 0.02 && this.cols && this.fuera) { const x0 = Math.max(0, Game.cam.x / T | 0), x1 = Math.min(MW - 1, (Game.cam.x + View.w) / T + 1 | 0); for (let c = x0; c <= x1; c++) { const r = this.cols[c]; if (r >= MH || World.at(c, r) === OOZE || r < 1) continue; const x = c * Q, y = r * Q, pl = World.at(c, r) === PLAT; g.globalAlpha = m * 0.34; R(g, x, y, Q, pl ? 8 : 9, PAL.night); if (!pl) { g.globalAlpha = m * 0.2; R(g, x, y + 9, Q, 9, PAL.night); g.globalAlpha = m * 0.1; R(g, x, y + 18, Q, 10, PAL.night); } g.globalAlpha = m * 0.5; for (let i = 0; i < 3; i++) if ((c * 13 + i * 7) % 5 < 2) R(g, x + (c * 11 + i * 9) % 26, y, 5, 1, '#8d99b4'); } g.globalAlpha = 1;
      if (this.nivel) for (const q of this.charcos) { const u = clamp((m - q.s * 0.45) * 2, 0, 1); if (u <= 0) continue; const w = q.w * A * (0.45 + u * 0.55), x = (q.x + q.w / 2) * A - w / 2, y = q.y * A; if (!inside(x + w / 2, y, w)) continue; g.globalAlpha = 0.8; R(g, x, y, w, 4, '#232c3c'); R(g, x + 3, y + 4, w - 6, 2, '#1a2130'); g.globalAlpha = 0.6; R(g, x + 2, y, w - 4, 1, '#7d89a4'); const d = this.destello; if (d > 0.1) { g.globalAlpha = Math.min(1, d); R(g, x + 1, y, w - 2, 2, '#dfe4ff'); } R(g, x + w * (0.3 + Math.sin(this.t * 0.9 + q.x) * 0.12), y + 1, w * 0.2, 1, '#aab4c8'); g.globalAlpha = 1; } }
    if (!this.nivel) return; for (const s of this.sal) { if (s.t > 0.34) continue; const x = s.x * A, y = s.y * A; if (!inside(x, y, 12)) continue; if (s.ch) { const r = 2 + s.t * 34 * s.k; g.globalAlpha = 1 - s.t / 0.34; R(g, x - r, y + 1, Math.max(1, r * 0.5), 1, '#aab4c8'); R(g, x + r * 0.5, y + 1, Math.max(1, r * 0.5), 1, '#aab4c8'); if (s.t < 0.09) R(g, x, y - 5 * s.k, 1, 4, '#cfd8e8'); g.globalAlpha = 1; } else if (s.t < 0.13) { const u = s.t / 0.13, d = 1 + u * 4 * s.k, a = (1 - u) * 4 * s.k; R(g, x - d, y - a - 1, 1, 1, '#aab4c8'); R(g, x + d, y - a - 1, 1, 1, '#aab4c8'); if (u < 0.5) R(g, x, y - 2, 1, 2, '#8d99b4'); } }
    for (const q of this.rodadoras) { const x = q.x * A, y = q.y * A, r = q.r * A; for (let i = 0; i < 9; i++) { const a = q.a + i * 0.7, b = q.a * 0.99 + i * 1.9 + 1; L(g, x + Math.cos(a) * r, y + Math.sin(a) * r, x + Math.cos(b) * r * 0.8, y + Math.sin(b) * r * 0.8, 1, i % 3 ? '#6b4a2a' : '#a47a45'); } O(g, x, y, r, '#46301f', q.a, q.a + 4.6, 1); }
  },
  // Delante de todo, fina y sin tapar: la lluvia de cerca respeta los techos
  aire(g, cam, w, h) {
    if (!this.fuera || !Game.camp) return; const k = this.k; if (this.nivel) {
      if (this.agua > 0.03) { this.cortina(g, cam, w, h, 1, this.agua * 190 * k | 0, 1); if (this.agua > 0.45) this.cortina(g, cam, w, h, 2, (this.agua - 0.45) * 130 * k | 0, 1); }
      if (this.arena > 0.03) { const n = this.arena * 80 * k | 0, d = Math.sign(this.sentido) || 1; for (let i = 0; i < n; i++) { const z = 0.5 + (i * 0.37 % 1), x = (((i * 83.1 + this.paso * 230 * z - cam.x * z) % (w + 60)) + w + 60) % (w + 60) - 30, y = (((i * 41.9 + Math.sin(this.t * 2 + i) * 14 - cam.y * z) % h) + h) % h; R(g, x, y, 3 + z * 4 * Math.min(2.6, Math.abs(this.viento)), 1, i % 3 ? '#c99a62' : '#e6c48c'); } g.globalAlpha = 0.13 * Math.min(1, this.arena); for (let i = 0; i < 4; i++) { const x = ((i * 331 + this.paso * 110 - cam.x) % (w + 400) + w + 400) % (w + 400) - 200; g.drawImage(Light.disc(200, '#c98a4c'), x - 200, h * (0.2 + i * 0.2) - 200); } g.globalAlpha = 1; }
      if (this.bruma > 0.05) { g.globalAlpha = 0.15 * Math.min(1, this.bruma); for (let i = 0; i < 8; i++) { const z = 0.7 + i % 3 * 0.2, x = ((i * 217 + (this.paso * 34 + this.t * 5) * z - cam.x * z) % (w + 480) + w + 480) % (w + 480) - 240, y = h * (0.46 + (i * 0.37 % 1) * 0.48); g.drawImage(Light.disc(240, '#a9adb8'), x - 240, y - 240); } g.globalAlpha = 1; }
    }
    if (this.destello > 0.03) { g.globalAlpha = Math.min(0.34, this.destello * (Compo.on && Gfx.now.luz ? 0.14 : 0.42)); R(g, 0, 0, w, h, '#dfe4ff'); g.globalAlpha = 1; }
  },
  // Qué suena: el tiempo que pesa más ahora mismo
  get sonido() { return !this.fuera ? 'raso' : this.agua > 0.08 ? 'lluvia' : this.arena > 0.35 ? 'polvareda' : this.rayo > 0.5 ? 'tormenta' : this.bruma > 0.5 ? 'niebla' : 'raso'; },
  get fuerza() { return this.agua > 0.08 ? clamp(this.agua * 1.5, 0.35, 1.9) : this.arena > 0.35 ? clamp(this.arena, 0.4, 1.3) : 1; },
  clear() { for (const s of this.sal) s.t = 9; this.ecos = []; this.lejos = []; this.destello = 0; this.rodadoras = []; this.golpe = null; },
};
