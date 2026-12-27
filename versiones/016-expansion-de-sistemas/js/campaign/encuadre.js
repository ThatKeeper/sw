// ENCUADRE. La cámara mira lo que importa: a quién te enfrentas, dónde vas a caer, qué verja acaba de abrirse y con quién hablas.
// Game.camTarget sigue siendo la única cámara; aquí se le suman desvíos con tope. El acercamiento se aplica al dibujo terminado, antes del indicador,
// y Game.mouse lo deshace, así que apuntar es igual con él que sin él.
const Encuadre = {
  modo: 2, z: 1, to: 1, x: 0, y: 0, suelo: null, foco: null, hold: 0, baja: 0,
  clear() { this.z = this.to = 1; this.x = this.y = 0; this.suelo = null; this.foco = null; this.baja = 0; },
  // Punto de interés que añadir a la cámara del jugador, en unidades
  desvio(p) {
    if (!this.modo) return [0, 0]; const S = this; let dx = 0, dy = 0, B = Camp.boss; if (B && B.on && !B.e.dead) { dx = clamp((B.e.x - p.x) * 0.36, -120, 120); dy = clamp((B.e.y - B.e.h / 2 - (p.y - 20)) * 0.3, -50, 40); }
    else { let n = 0, x = 0, y = 0; for (const e of Game.enemies) { if (!e.alert || e.dead || e.asleep || e.kind === 'dummy') continue; const d = Math.hypot(e.x - p.x, e.y - p.y); if (d > 330) continue; const w = 1 - d / 330; n += w; x += (e.x - p.x) * w; y += (e.y - p.y) * w; } if (n > 0) { const k = Math.min(1, n) * 0.3 / n; dx = clamp(x * k, -56, 56); dy = clamp(y * k, -34, 34); } }
    // En vertical: los saltos cortos no mueven la cámara, las caídas largas enseñan el suelo
    if (S.suelo === null || p.ground || p.hook) S.suelo = p.y; else if (p.y > S.suelo) S.suelo = p.y; else if (p.y < S.suelo - 46) S.suelo = p.y + 46; dy += (S.suelo - p.y) * 0.7; const v = !p.ground && p.vy > 330 ? Math.min(70, (p.vy - 330) * 0.35) : 0; S.baja += (v - S.baja) * 0.04; return [dx, dy + S.baja];
  },
  tick(dt) {
    const mode = Game.mode, calm = VFX.calm || this.modo < 2; let to = 1;
    if (mode === 'talk' && Game.camp && Camp.room && !Cine.on && !(Camp.boss && Camp.boss.on)) { const o = Talk.who && World.objs.find(o => o.k === 'npc' && o.id === Talk.who && !o.off); if (o) { this.charla = { x: (o.x + Game.player.x) / 2, y: o.y + 14 }; to = 1.22; Camp.focus = this.charla; Game.moveCam(dt * 0.7); } }
    else if (this.charla) { if (Camp.focus === this.charla) Camp.focus = null; this.charla = null; }
    if (this.foco && mode === 'play') { this.foco.t -= dt; to = this.foco.z; if (this.foco.t <= 0) { if (Camp.focus === this.foco) Camp.focus = null; this.foco = null; } } else if (mode === 'play' && Game.camp && Camp.focus && Camp.boss) to = 1.16; else if (mode === 'play' && Game.slow > 0.3 && Game.player.whipT > 0) to = 1.08; if (mode === 'title' || mode === 'cine') to = 1;
    this.to = calm ? 1 : to; const k = 1 - Math.pow(this.to > this.z ? 0.02 : 0.004, dt); this.z += (this.to - this.z) * k; if (Math.abs(this.z - this.to) < 0.004) this.z = this.to;
  },
  // Enseñar algo que acaba de cambiar en la sala. Se para el mundo lo justo y nunca en mitad de una pelea
  ensena(x, y, t = 1.1, z = 1.1) {
    const p = Game.player; if (!this.modo || Game.fighting || this.foco || !Game.camp || Camp.focus || Game.mode !== 'play' || Math.abs(x - p.x) < View.w * 0.3 && Math.abs(y - p.y) < View.h * 0.32) return; if (Game.enemies.some(e => e.alert && !e.dead && e.kind !== 'dummy' && Math.hypot(e.x - p.x, e.y - p.y) < 260)) return; this.foco = Camp.focus = { x, y, t, z }; p.still = t; p.inv = Math.max(p.inv, t + 0.4); p.vx = 0;
  },
  // El punto que no se mueve al acercarse: el centro de lo que se ve, corrido hacia el jugador
  ancla(w, h) { const z = this.z; return [(w - w / z) / 2, (h - h / z) / 2]; },
  aplica(g, w, h) { if (this.z <= 1) return; const [x, y] = this.ancla(w, h), z = this.z; g.setTransform(1, 0, 0, 1, 0, 0); if (!this.copia || this.copia[0].width !== w || this.copia[0].height !== h) this.copia = mkCanvas(w, h); const [c, q] = this.copia; q.globalCompositeOperation = 'copy'; q.drawImage(artC, 0, 0); g.drawImage(c, Math.round(x), Math.round(y), Math.round(w / z), Math.round(h / z), 0, 0, w, h); },
  raton(x, y) { if (this.z <= 1) return [x, y]; const [ox, oy] = this.ancla(View.w, View.h); return [ox + x / this.z, oy + y / this.z]; },
};
// QUIEN HABLA. El retrato respira, mueve la boca con las letras y cambia de gesto con lo que dice. A la derecha, quien escucha.
const Retrato = {
  t: 0, gesto: '', id: null,
  // De lo que se está diciendo sale el gesto; los guiones no llevan anotaciones
  lee(s) { return /¡/.test(s) ? 'grito' : /\bja,? ja/i.test(s) ? 'risa' : /…|\.\.\./.test(s) ? 'duda' : /\?/.test(s) ? 'pregunta' : /muert|tumba|perd[ií]|llor|nunca|hijo/i.test(s) ? 'pena' : ''; },
  abre(kind, s) { this.gesto = this.lee(s); this.t = 0; this.yo = kind === 'me'; const b = $('talk'), o = $('talkOtro'), other = kind === 'me' ? Talk.who : kind === 'npc' ? 'me' : null, ok = other && (other === 'me' || Folk.face(other)); b.dataset.gesto = this.gesto; o.hidden = !ok; if (ok && o.dataset.id !== other) { o.dataset.id = other; this.pinta(o, other, 0, 0, ''); } },
  pinta(c, id, f, dy, gesto) {
    const spr = Folk.face(id, f); if (!spr) return; if (c.width !== 96) { c.width = c.height = 96; } const g = c.getContext('2d'); g.imageSmoothingEnabled = false; g.clearRect(0, 0, 96, 96); const tilt = { duda: 0.06, pregunta: -0.07, pena: 0.05, risa: -0.04 }[gesto] || 0, z = gesto === 'grito' ? 1.12 : 1;
    g.save(); g.translate(48, 96); g.rotate(tilt); g.scale(z, z); g.translate(-48, -96 + dy); g.drawImage(spr.c, spr.x, spr.y, 48, 48, 0, 0, 96, 96); g.restore(); if (gesto === 'pena' || gesto === 'duda') { g.globalAlpha = 0.22; g.globalCompositeOperation = 'source-atop'; R(g, 0, 0, 96, 96, '#1c2348'); g.globalCompositeOperation = 'source-over'; g.globalAlpha = 1; }
  },
  tick(dt) {
    const c = $('talkFace'), id = c.dataset.id; if (c.hidden || !id) return; this.t += dt; const hablando = Talk.shown < Talk.full.length && !(Talk.wait > 0), calm = VFX.calm; const beat = hablando ? Math.floor(this.t * 9) % 2 : 0, breath = Math.floor(this.t * 1.3) % 2, dy = calm ? 0 : hablando ? -beat * 2 * (this.gesto === 'grito' ? 2 : 1) : breath, key = [id, beat, dy, this.gesto, hablando].join(); if (key === this.key) return; this.key = key; this.pinta(c, id, 0, dy, this.gesto);
  },
  // Señal sobre la cabeza del que tiene la palabra
  marca(g, cam, t) { if (Game.mode !== 'talk' || Talk.full === '' || !Game.camp) return; const me = $('talk').dataset.kind === 'me', o = me ? Game.player : World.objs.find(o => o.k === 'npc' && o.id === Talk.who && !o.off); if (!o || $('talk').dataset.kind === 'narr') return; const L = me ? {} : NPC[o.id].look, x = Math.round(o.x * A - cam.x), y = Math.round(o.y * A - cam.y - (L.child || L.dog ? 58 : 78)), n = Talk.shown < Talk.full.length ? Math.floor(t * 6) % 3 : 2; P(g, PAL.ink, [x - 13, y - 13, x + 13, y - 13, x + 13, y + 1, x + 4, y + 1, x, y + 7, x - 4, y + 1, x - 13, y + 1]); P(g, me ? PAL.crimson[3] : PAL.bone[4], [x - 11, y - 11, x + 11, y - 11, x + 11, y - 1, x + 3, y - 1, x, y + 4, x - 3, y - 1, x - 11, y - 1]); for (let i = 0; i <= n; i++) R(g, x - 7 + i * 6, y - 7, 3, 3, PAL.ink); },
};
