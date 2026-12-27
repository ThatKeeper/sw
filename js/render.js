// Composición del fotograma: decide el orden de las capas, el escalado y el registro visual
// (exploración / combate). El dibujo de cada cosa vive en js/art/.
const Render = {
  mood: 0, t: 0, motes: [], v: Actors.v,
  boot() { Scenery.layers(); Scenery.world(); this.resize(); },
  resize() {
    const dpr = View.dpr = devicePixelRatio * View.res, dw = Math.round(innerWidth * dpr), dh = Math.round(innerHeight * dpr), css = View.cv.style;
    View.s = Math.max(2, Math.round(Math.min(dw / 470, dh / 262))); View.w = Math.max(1, Math.ceil(dw / View.s)); View.h = Math.max(1, Math.ceil(dh / View.s));
    const w = artC.width = View.w * A, h = artC.height = View.h * A; G.imageSmoothingEnabled = false;
    // Escala entera cuando se puede. Si toca media escala (por ejemplo x1,5) se amplía al entero siguiente
    // sin suavizar y el navegador reduce el resultado: bordes limpios en vez de píxeles desiguales.
    // En el móvil amplía la propia pantalla, que no cuesta nada
    const k = Touch.on ? 1 : Math.ceil(View.s / A); View.cv.width = w * k; View.cv.height = h * k; screenG.imageSmoothingEnabled = false;
    css.width = View.w * View.s / dpr + 'px'; css.height = View.h * View.s / dpr + 'px'; css.imageRendering = View.s % A || View.res < 1 ? 'auto' : 'pixelated';
    document.documentElement.style.setProperty('--px', View.s / dpr + 'px'); document.documentElement.style.setProperty('--hp', View.s / dpr / A * View.hud + 'px'); Fogata.resize();
    this.skies = {}; this.skyFor(this.skyKey || null);
    this.edge = [this.makeEdge(PAL.ink, ART.vignette), this.makeEdge(PAL.crimson[2], 0.1)];
    this.motes = Array.from({ length: ART.dust }, () => ({ x: vr() * w, y: vr() * h, z: vrnd(0.3, 1.1), p: vr() * 9 }));
  },
  // Cielo de cada ambiente, en caché; bajo tierra basta con un fondo liso
  skyFor(key) {
    this.skyKey = key; const B = key ? BIOME[key] : null, w = artC.width, h = artC.height, dawn = B && B.sky && Camp.S && Camp.one('fin_alba'), id = dawn ? 'alba' : B ? (B.sky ? key : '') : 'base'; if (!id) { this.sky = null; return; }
    const bake = () => dawn ? [Scenery.sky(w, h, ['#2a1a2c', '#4a2a3a', '#7a3f42', '#ab5f45', '#d58a52', '#eeb36a', '#f7d695', '#fff0c4'], 0, true), Scenery.sky(w, h, PAL.skyFight, 0.55)] : [Scenery.sky(w, h, B ? B.calm : PAL.skyCalm, 0), Scenery.sky(w, h, B ? B.fight : PAL.skyFight, 0.55)];
    this.sky = this.skies[id] || (this.skies[id] = bake());
  },
  makeEdge(col, size) { // viñeta de tinta con borde de pincel irregular
    const w = artC.width, h = artC.height, [c, g] = mkCanvas(w, h), im = g.createImageData(w, h), k = rgb(col), m = h * size;
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const e = Math.min(x, w - x, y * 1.2, (h - y) * 1.2), n = Math.sin(x * 0.03 + y * 0.011) * 5 + Math.sin(y * 0.047 - x * 0.013) * 5 + Math.sin((x + y) * 0.2) * 1.5;
      if ((1 - (e + n) / m) * 24 > BAYER[(y & 3) * 4 + (x & 3)] + 1) { const i = (y * w + x) * 4; im.data[i] = k[0]; im.data[i + 1] = k[1]; im.data[i + 2] = k[2]; im.data[i + 3] = 255; }
    }
    g.putImageData(im, 0, 0); return c;
  },

  // Durante la portada se hornean por adelantado poses y rótulos, unos milisegundos por fotograma,
  // para que nada tenga que dibujarse por primera vez en mitad de un combate
  warm() {
    if (!this.todo) {
      const q = this.todo = [], foe = (kind, o, line) => { for (const dir of [1, -1]) q.push(() => { const [k, fn] = Foes.frame({ kind, x: 0, vx: 0, ground: true, st: 'move', stun: 0, anim: 0, t: 0, dir, ...o }, o.time || 0); Sprites.get(k, dir, fn, line ? { line: PAL.crimson[4] } : {}); }); };
      const hero = (a, f, sway) => { for (const d of [1, -1]) q.push(() => Sprites.get('h' + a + f + ',' + sway, d, g => Hero.draw(g, { a, f, sway }))); };
      for (let f = 0; f < 10; f++) for (const s of [2, 1, 3, -2]) hero('run', f, s); for (let f = 0; f < 6; f++) hero('idle', f, 0); for (let f = 0; f < 3; f++) for (const s of [0, 1, 2]) hero('air', f, s); hero('dash', 0, 3); hero('dash', 1, 3); hero('hurt', 0, -2); for (const a in MANAS) for (let f = 0; f < MANAS[a].length; f++) hero(a, f, ['kick', 'slam', 'stomp', 'back', 'dive'].includes(a) ? 0 : 3); for (const s of [0, 1, 2]) hero('land', 0, s); for (let f = 0; f < 8; f++) hero('spin', f, 0);
      for (const k of ['raider', 'gunner', 'brute']) { for (let i = 0; i < 8; i++) foe(k, { vx: 50, anim: (i + 0.5) * TAU / 8 }); for (let i = 0; i < 4; i++) foe(k, { time: i / 4 + 0.01 }); foe(k, { ground: false }); foe(k, { stun: 1 }); }
      foe('raider', { st: 'windup' }, true); foe('raider', { st: 'lunge' }); foe('brute', { st: 'slamUp' }, true); foe('brute', { st: 'chargeUp' }, true); for (let i = 0; i < 4; i++) { foe('raider', { st: 'rest', time: i / 4 + 0.01 }); foe('brute', { st: 'charge', time: (i + 0.5) / 14 }); } for (let n = -5; n < 6; n++) for (const dir of [1, -1]) q.push(() => { const f = Foes.gunner; Sprites.get('gaim0,' + n, dir, g => f.call(Foes, g, 'aim', 0, n * 0.12)); });
      for (const [w, big] of VFX.vocabulary) for (const t of VFX.tilts) q.push(() => VFX.lettering(w, big, t));
    }
    const t0 = performance.now(); while (this.todo.length && performance.now() - t0 < 5) this.todo.shift()();
  },

  // Reloj visual: sigue avanzando durante el microparón de los impactos
  tick(dt) {
    const m = Game.mode, fight = m === 'play' && Game.fighting; if (m === 'pause' || m === 'dead' || m === 'debug') return;
    this.warm(); this.t += dt; this.dt = dt; this.mood = approach(this.mood, fight ? 1 : 0, dt * (fight ? ART.moodIn : ART.moodOut)); VFX.update(dt); Actors.tick(dt, Game.player); Encuadre.tick(dt); Orquesta.tick(dt); Huellas.tick(dt); Secretos.tick(dt); if (Game.mode === 'play') Trastorno.tick(dt);
    const k = Eye.on || Eye.firing > 0 ? CFG.eye.world : 1, q = dt * k; Gfx.tick(dt); Clima.tick(q); Luces.tick(q); Compo.tick(q); Ambiente.tick(q); Entorno.tick(q); Anomalias.tick(q); Impacto.tick(dt); Motas.tick(q); Destrozos.tick(q); Estelas.tick(q); Tiron.tick(dt);
  },

  parallax(cam, w, h) {
    const lx = Anomalias.capaX, ly = Anomalias.capaY; if (lx || ly) cam = { x: cam.x + lx, y: cam.y + ly }; // junto a una anomalía el fondo va a su aire
    const base = (WORLD_H - View.h) * A, tile = (c, x, y) => { for (let i = -(((x % SW) + SW) % SW); i < w; i += SW) G.drawImage(c, Math.round(i), Math.round(y)); };
    const B = Decor.biome; if (!this.sky) R(G, 0, 0, w, h, B.bg[0][0]); else if (this.mood < 1) G.drawImage(this.sky[0], 0, 0); if (this.sky && this.mood > 0) { G.globalAlpha = this.mood; G.drawImage(this.sky[1], 0, 0); G.globalAlpha = 1; } if (Game.camp) Cielo.sky(G, w, h, this.t);
    if (Scenery.layer[0][3]) { // galerías: se repiten también en vertical
      for (const [c, k] of Scenery.layer) { const cw = c.width, ch = c.height, x0 = -(((cam.x * k) % cw) + cw) % cw, y0 = -(((cam.y * k) % ch) + ch) % ch; for (let y = y0; y < h; y += ch) for (let x = x0; x < w; x += cw) G.drawImage(c, Math.round(x), Math.round(y)); }
      return;
    }
   
    Scenery.layer.forEach(([c, k, col], i) => {
      const y = h - 660 - (cam.y - base) * k * 0.6, x = cam.x * k + 40; tile(c, x, y); if (y + 640 < h) R(G, 0, y + 640, w, h - y - 640, col);
      if (i < 2) { G.globalAlpha = ART.fog * (1 - this.mood * 0.45); tile(Scenery.fog, x * 1.25 + this.t * (6 + i * 5) + i * 700, y + 352 + i * 62); G.globalAlpha = 1; return; }
      for (const [sx, sy] of Scenery.smoke) { // chimeneas: en el pueblo queda alguien, o algo
        const px = (((sx - x) % SW) + SW) % SW; if (px > w + 20) continue;
        for (let j = 0; j < 7; j++) { const u = (this.t * 0.13 + j / 7) % 1; D(G, px + u * 34 + Math.sin(u * 6 + j) * 5, y + sy - u * 80, 3 + u * 9 * (1 - u * 0.5), PAL.layers.mid[u < 0.5 ? 0 : 1]); }
      }
    });
  },
  air(cam, w, h) { // polvo en la calma, ascuas en el combate
    const dt = this.dt || 0, aire = Anomalias.aire, v = Clima.viento * 26, soplo = Ambiente.gusts.length > 0;
    for (const m of this.motes) {
      const hot = m.p < this.mood * 5; m.vx = (m.vx || 0) * Math.max(0, 1 - dt * 2.5); if (soplo) m.vx += Ambiente.push((m.sx + cam.x) / A, (m.sy + cam.y) / A) * 420 * dt; m.x += (((hot ? 30 : 4) + v) * m.z * aire + m.vx) * dt; m.y += (hot ? -34 * m.z : Math.sin(this.t + m.p) * 5) * dt * aire;
      const x = (((m.x - cam.x * m.z * 0.5) % w) + w) % w, y = (((m.y - cam.y * m.z * 0.5) % h) + h) % h, s = m.z > 0.8 ? 2 : 1; m.sx = x; m.sy = y;
      R(G, x, y, s, s, hot ? PAL.ember[1 + Math.floor(this.t * 6 + m.p) % 2] : (Decor.biome ? Decor.biome.mote : PAL.sand)[m.z > 0.7 ? 2 : 1]);
    }
  },

  frame() {
    const w = artC.width, h = artC.height, mode = Game.mode, title = mode === 'title', p = Game.player, sh = Game.shakeV * 0.6 * A * Tiron.k, gl = Compo.begin(); Hud.over = null; Impacto.empieza();
    const cam = { x: Math.round(Game.cam.x * A + Tiron.x + vrnd(-sh, sh)), y: Math.round(Game.cam.y * A + Tiron.y + vrnd(-sh, sh)) }, inside = (x, y, m) => x > cam.x - m && x < cam.x + w + m && y > cam.y - m && y < cam.y + h + m;
    G.setTransform(1, 0, 0, 1, 0, 0);
    this.parallax(cam, w, h); Clima.fondo(G, cam, w, h); Motas.view(cam, w, h); Compo.layer('B');
    // Decorado, manchas, luz y objetos
    const sx = Math.max(0, cam.x), sy = Math.max(0, cam.y), sw = Math.min(cam.x + w, WORLD_W * A) - sx, hh = Math.min(cam.y + h, Scenery.canvas.height) - sy;
    G.translate(-cam.x, -cam.y);
    if (hh > 0 && sw > 0) for (const c of [Scenery.canvas, Scenery.stain[0]]) G.drawImage(c, sx, sy, sw, hh, sx, sy, sw, hh);
    if (!Gfx.now.luz || !Compo.on) Light.draw(G, this.t, inside); Ambiente.back(G, inside); Entorno.draw(G, inside); Anomalias.fondo(G, inside); if (World.arena) Scenery.props(G, Game.time, inside); if (Game.camp) Things.draw(G, Game.time, inside); Impactos.draw(G, inside); if (Game.camp) { Huellas.draw(G, inside); Secretos.draw(G, inside); } Clima.suelos(G, inside); Destrozos.draw(G, inside); Motas.draw(G, false, inside); VFX.draw(G, true);
    const lit = Compo.on && Gfx.now.luz > 0, dim = k => { if (lit || !Game.camp && !title || !Decor.biome || Secret.bright) return; G.setTransform(1, 0, 0, 1, 0, 0); Gloom.draw(G, cam, w, h, k); G.setTransform(1, 0, 0, 1, -cam.x, -cam.y); }; dim(0.85); if (Game.camp && !title && !lit) { G.setTransform(1, 0, 0, 1, 0, 0); Cielo.veil(G, w, h); G.setTransform(1, 0, 0, 1, -cam.x, -cam.y); }
    Compo.layer('D');
    // Personajes y efectos
    Estelas.draw(); if (!title) { if (!Compo.on) Actors.souls(); for (const e of Game.enemies) if (inside(e.x * A, e.y * A, KINDS[e.kind].big ? 260 : 130)) Actors.enemy(e); }
    Actors.player(p); Ambiente.life(G, inside); Anomalias.aireo(G, inside);
    // Con luz, el polvo del aire y la ceniza se iluminan; lo que arde va en su propia capa, que es la que resplandece
    if (Compo.on) { G.setTransform(1, 0, 0, 1, 0, 0); this.air(cam, w, h); Ambiente.flakes(G, cam, w, h); G.setTransform(1, 0, 0, 1, -cam.x, -cam.y); Compo.layer('A'); if (!title) Actors.souls(); }
    if (!title) { Estelas.ribbons(G); Actors.shots(); } Actors.particles(inside); Motas.draw(G, true, inside); Ambiente.sparks(G, inside); Anomalias.brillo(G); if (Game.camp) Trastorno.draw(G, inside); if (Game.camp) Things.front(G, Game.time, inside); dim(0.3); if (Game.camp && !title) Actors.marks(this.t); VFX.draw(G, false);
    // Pantalla: aire, viñeta e interfaz
    G.setTransform(1, 0, 0, 1, 0, 0); Ambiente.front(G, cam, w, h); if (gl) { Compo.layer('F'); if (Compo.on) Compo.frame(cam, this.t); } else { this.air(cam, w, h); Ambiente.flakes(G, cam, w, h); } if (Game.camp || Cielo.hissW) Cielo.air(G, cam, w, h); if (!Compo.on) Anomalias.plano(G, cam, w, h); Impacto.draw(G, cam, w, h); VFX.drawFocus(G, cam, w, h);
    const zoom = Encuadre.z > 1 && Game.camp && !title; if (Game.camp && mode === 'talk') Retrato.marca(G, cam, Game.time); if (zoom) { if (mode === 'play') { if (!document.body.dataset.bare) Hud.world(G, cam, w, h); Hud.markers(G, cam, w, h); Asist.draw(G, cam); } Encuadre.aplica(G, w, h); }
    G.globalAlpha = Math.min(1, (0.5 + this.mood * 0.4) * (ART.vig ?? 1)); G.drawImage(this.edge[0], 0, 0); G.globalAlpha = 1;
    if (!title && mode !== 'dead') {
      if (p.hurtT > 0 || p.hp < 30) { G.globalAlpha = p.hurtT > 0 ? 1 : 0.55 + Math.sin(this.t * 5) * 0.25; G.drawImage(this.edge[1], 0, 0); G.globalAlpha = 1; }
      if (Eye.on || Eye.firing) { G.globalAlpha = 0.55; G.drawImage(this.edge[1], 0, 0); G.globalAlpha = 1; }
      if ((mode === 'play' || mode === 'debug') && !document.body.dataset.bare && !document.body.dataset.mudo) Hud.show(w, h);
    }
    if (title) Title.fx(G, w, h, this.dt || 0.016); if (mode === 'play') { if (!zoom) { if (Game.camp && !document.body.dataset.bare) Hud.world(G, cam, w, h); Hud.markers(G, cam, w, h); } Cues.draw(G, cam, w, h, this.dt || 0.016); if (!zoom) Asist.draw(G, cam); Wheel.on ? Wheel.draw(G, w, h) : Hud.crosshair(G, this.t); }
    if (Game.camp && Camp.shade > 0) { G.globalAlpha = Camp.shade; R(G, 0, 0, w, h, PAL.ink); G.globalAlpha = 1; }
    if (Secret.boxes || Secret.solids || Secret.info) Secret.draw(G, cam, w, h, this.dt || 0.016);
    screenG.drawImage(artC, 0, 0, View.cv.width, View.cv.height); if (Hud.over) screenG.drawImage(Hud.over, 0, 0, View.cv.width, View.cv.height);
  },
};
