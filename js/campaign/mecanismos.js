// MECANISMOS. Lo que se mueve en las salas y lo que se puede romper, soltar o hacer sonar: montacargas, grúas, vagonetas, pasarelas atadas y alarmas.
// Son objetos de sala (EXTRAS, al final): «tipo id col fila …». Todos sirven para moverse y para pelear, y ninguno abre un sitio al que no se pudiera llegar:
// los que ahorran camino se ganan arriba o esperan a la habilidad que ya pedía la sala.
//   monta  id c r ancho fila2 periodo    montacargas entre dos filas, con parada en cada una
//   grua   id c r ancho col2 periodo     plataforma colgada que va y viene
//   vagon  id c r col2                   vagoneta en su vía: empújala a tiros o a culatazos y súbete
//   puente id c r ancho                  pasarela recogida; se tira la cuerda y se queda puesta para siempre (bandera = id)
//   alarma id c r                        campana de la Compañía: la tocan ellos si no la rompes o le cortas la cuerda antes
Object.assign(PROMPTS, { alarma: 'Cortar la cuerda', monta: 'Llamar al montacargas' });
const Artes = {
  KINDS: new Set(['monta', 'grua', 'vagon', 'puente', 'alarma']),
  // Al cargar la sala: ficha de cada uno con sus números
  monta() {
    World.moviles = []; for (const o of World.objs) { if (!this.KINDS.has(o.k)) continue; const a = o.arg.map(Number), c = (o.x - 8) / T;
      if (o.k === 'monta' || o.k === 'grua') { const v = o.k === 'monta', m = { o, k: o.k, v, x: c * T, y: o.y, w: a[0] * T, a: v ? o.y : c * T, b: a[1] * T, per: a[2] || 8, t: 0, dx: 0, dy: 0, wait: 0, to: 1, mov: false }; o.m = m; World.moviles.push(m); }
      if (o.k === 'vagon') { const m = { o, k: 'vagon', x: o.x - 17, y: o.y - 15, w: 34, a: (Math.min(c, a[0])) * T, b: (Math.max(c, a[0]) + 1) * T - 34, vel: 0, dx: 0, dy: 0, roll: 0, hit: new Map() }; o.m = m; World.moviles.push(m); }
      if (o.k === 'puente') { o.w = a[0]; o.caido = Camp.one(o.id); o.y0 = o.caido ? 1 : 0; if (o.caido) World.fill(c, o.y / T, c + o.w - 1, o.y / T, PLAT); } if (o.k === 'alarma') o.rota = Camp.one('rota:' + o.id);
    }
  },
  tick(dt) { for (const m of World.moviles) { const x = m.x, y = m.y; m.k === 'vagon' ? this.rueda(m, dt) : this.viaja(m, dt); m.dx = m.x - x; m.dy = m.y - y; this.lleva(m); } for (const o of World.objs) if (o.k === 'puente' && o.caido && o.y0 < 1) o.y0 = Math.min(1, o.y0 + dt * 2.6); else if (o.k === 'alarma' && o.suena > 0) this.repica(o, dt); },
  // Montacargas y grúa: arrancan suaves, paran suaves y esperan arriba y abajo. El montacargas solo se mueve si alguien va encima o lo llama
  viaja(m, dt) {
    if (m.wait > 0) { m.wait -= dt; return; } if (m.v && !m.mov) { if (this.encima(m, Game.player)) { m.quieto = (m.quieto || 0) + dt; if (m.quieto > 0.45) this.arranca(m); } else m.quieto = 0; return; }
    m.t = clamp(m.t + m.to * dt / m.per, 0, 1); const u = m.t * m.t * (3 - 2 * m.t), at = m.a + (m.b - m.a) * u, p = Game.player; if (m.v && this.encima(m, p) && at < m.y && World.boxHits(p.x - p.w / 2, at - p.h, p.x + p.w / 2, at - 1)) { m.t -= m.to * dt / m.per; return; }
    if (m.v) m.y = at; else m.x = at; if ((m.crujeT = (m.crujeT || 0) - dt) <= 0) { m.crujeT = 0.42; Sfx.place(m.x + m.w / 2, m.y, () => Sfx.play('cadena'), 0.35); } if (m.t <= 0 || m.t >= 1) { m.to = -m.to; m.mov = false; m.quieto = -1; m.wait = m.v ? 0.6 : 1.1; Sfx.place(m.x, m.y, () => Sfx.play('thud'), 0.6); if (!m.v) m.mov = true; }
  },
  arranca(m) { if (m.mov) return; m.mov = true; m.quieto = 0; Sfx.place(m.x, m.y, () => Sfx.play('palanca')); },
  llama(o) { this.arranca(o.m); },
  // Vagoneta: rueda hasta que se cansa, atropella al que pille y rebota en el tope
  rueda(m, dt) {
    if (Math.abs(m.vel) < 4) { m.vel = 0; return; } m.vel *= Math.pow(0.72, dt); m.x += m.vel * dt; m.roll += m.vel * dt; if (m.x < m.a || m.x > m.b) { m.x = clamp(m.x, m.a, m.b); if (Math.abs(m.vel) > 90) { Sfx.place(m.x, m.y, () => Sfx.play('clang')); Game.shake(3); VFX.quake(m.x + m.w / 2, m.y + 15, 20, 0.12); } m.vel *= -0.35; }
    const s = Math.abs(m.vel), d = Math.sign(m.vel), front = d > 0 ? m.x + m.w : m.x, base = m.y + 15; if (s > 40 && Math.random() < dt * s * 0.12) FX.add(front - d * 26, base, -d * rnd(20, 90), rnd(-70, -10), 0.3, PAL.ember[4], 1, 300); if ((m.crujeT = (m.crujeT || 0) - dt) <= 0) { m.crujeT = clamp(26 / s, 0.1, 0.5); Sfx.place(front, base, () => Sfx.play('paso', 3), Math.min(1, s / 200)); }
    if (s < 85) return; for (const e of Game.enemies) if (!e.dead && !e.asleep && !e.under && !(e.rising > 0) && !(m.hit.get(e) > Game.time) && e.y > m.y + 3 && e.y - e.h < base && Math.abs(e.x - (m.x + m.w / 2)) < m.w / 2 + e.w / 2) { m.hit.set(e, Game.time + 0.8); e.damage(20 + s * 0.12, { dir: d, blast: true, x: front, y: e.y - 8 }); if (!e.dead && !KINDS[e.kind].heavy) { e.vx = m.vel * 1.1; e.vy = -170; } else if (KINDS[e.kind].heavy) m.vel *= 0.35; Game.style('vagoneta', 26); Sfx.play('thud'); }
    for (const k of World.barrels) if (k.on && !k.fuse && k.y > m.y && Math.abs(k.x - front) < 12) { k.fuse = 0.001; m.vel *= -0.4; } const p = Game.player; if (s > 130 && !this.encima(m, p) && p.y > m.y + 3 && p.y - p.h < base && Math.abs(p.x - (m.x + m.w / 2)) < m.w / 2 + 4) p.hurt(10, p.x - d);
  },
  empuja(m, dir, k) { m.vel = clamp(m.vel + dir * k, -340, 340); m.hit.clear(); },
  encima(m, e) { return e.sobre === m && !e.dead; },
  // World.move: una plataforma que se mueve solo sostiene a quien le cae encima desde arriba
  pisa(e, y0) { const hw = e.w / 2; e.sobre = null; if (e.drop > 0 || e.noGrav) return; for (const m of World.moviles) if (e.x + hw > m.x && e.x - hw < m.x + m.w && y0 <= m.y + 5 && e.y >= m.y - 0.5 && e.vy >= 0 && !(e.ground && e.y < m.y - 0.6)) { e.y = m.y; e.fallV = e.ground ? e.fallV : e.vy; e.vy = 0; e.ground = true; e.onPlat = true; e.sobre = m; return; } },
  lleva(m) { if (!m.dx && !m.dy) return; for (const e of [Game.player, ...Game.enemies]) { if (e.sobre !== m || e.dead) continue; const nx = e.x + m.dx, hw = e.w / 2; if (m.dx && !World.boxHits(nx - hw, e.y - e.h + 1, nx + hw, e.y - 1)) e.x = nx; e.y = m.y; } },

  // ---- Balas, culatazos y explosiones ----
  tiro(x, y, dir, W) {
    for (const o of World.objs) {
      if (o.k === 'vagon') { const m = o.m; if (x > m.x && x < m.x + m.w && y > m.y && y < m.y + 15) { this.empuja(m, dir, W.pellets > 1 ? 60 : W.pierce ? 230 : 120); Sfx.play('clang'); Luces.spark(x, y, 70, PAL.ember[4], 0.7, 0.08); return true; } }
      else if (o.k === 'puente' && !o.caido) { if (Math.abs(x - o.x) < 5 && y < o.y - 4 && y > o.y - 74) { this.suelta(o); return true; } }
      else if (o.k === 'alarma' && !o.rota) { if (Math.abs(x - o.x) < 7 && y < o.y - 26 && y > o.y - 44) { this.rompe(o, true); return true; } }
    } return false;
  },
  golpe(x, y, r, dir, k) { for (const o of World.objs) if (this.KINDS.has(o.k)) { if (o.k === 'vagon' && Math.abs(o.m.x + 17 - x) < r + 17 && Math.abs(o.m.y + 7 - y) < r + 8) { if (!(o.m.golpeT > Game.time)) { o.m.golpeT = Game.time + 0.2; this.empuja(o.m, dir || (o.m.x + 17 > x ? 1 : -1), k); Sfx.play('clang'); } } else if (o.k === 'puente' && !o.caido && Math.abs(o.x - x) < r + 4 && y > o.y - 80 && y < o.y + 6) this.suelta(o); else if (o.k === 'alarma' && !o.rota && Math.hypot(o.x - x, o.y - 34 - y) < r + 6) this.rompe(o, true); } },
  suelta(o) { // cae la pasarela y ya no se vuelve a levantar
    o.caido = true; Camp.set(o.id); const c = (o.x - 8) / T, r = o.y / T; World.fill(c, r, c + o.w - 1, r, PLAT); Sfx.play('crack'); Sfx.place(o.x + o.w * 8, o.y, () => { Sfx.play('cadena'); Game.later(0.35, () => { Sfx.play('slam'); Game.shake(5); for (let i = 0; i < 6; i++) VFX.puff(o.x + i / 5 * (o.w - 1) * T, o.y, 3); }); }); UI.say('La pasarela cae y se queda puesta'); Game.style('arte', 12);
  },

  // ---- Alarmas ----
  alarma(e) { return World.objs.find(o => o.k === 'alarma' && !o.rota && !o.sonada && !o.va && !o.lejos && Math.abs(o.x - e.x) < 260 && Math.abs(o.y - e.y) < 24); },
  suena(o, e) { o.sonada = true; o.va = null; o.suena = 2.6; o.ref = 1.6; o.zona = e.kind; UI.say('¡La campana! Vienen más'); Sentidos.ruido(o.x, o.y, 900, 'alarma'); for (const q of Game.enemies) if (!q.dead && !q.asleep && q.kind !== 'dummy' && KINDS[q.kind].human) q.wake(); },
  repica(o, dt) { // la campana suena un rato y acude un refuerzo, una vez por visita
    o.suena -= dt; if ((o.din = (o.din || 0) - dt) <= 0) { o.din = 0.32; Sfx.place(o.x, o.y, () => Sfx.play('bell'), 0.6); VFX.ringOut(o.x, o.y - 34, 40, PAL.ember[3]); } if (o.ref > 0 && (o.ref -= dt) <= 0) this.refuerzo(o);
  },
  refuerzo(o) { const Z = { linea: ['guarda', 'guarda'], direccion: ['guarda', 'recaudador'], linde: ['pistolero', 'coyote'], polvo: ['bandit', 'bandit'], entranas: ['recaudador', 'guarda'], consagrada: ['sereno'], desague: ['guarda'] }[Camp.room.zone] || ['bandit'], p = Game.player, side = [-1, 1].filter(s => { const c = s < 0 ? 0 : MW - 1; return [0, 1, 2].some(i => { const q = Math.floor(o.y / T) - 1 - i; return !SOLID[World.at(c, q)]; }); }).sort((a, b) => Math.abs((b < 0 ? 0 : WORLD_W) - p.x) - Math.abs((a < 0 ? 0 : WORLD_W) - p.x))[0]; Z.forEach((k, i) => { const x = side ? (side < 0 ? 24 + i * 16 : WORLD_W - 24 - i * 16) : o.x + (i ? 20 : -20), e = new Enemy(k, x, o.y, { rising: 0, alert: true, minion: true, cd: 1 + i * 0.4 }); if (!World.solidPx(x, o.y - 8)) { Game.enemies.push(e); VFX.vanish(e); } }); },
  rompe(o, shot) { o.rota = true; o.suena = 0; if (o.va) { o.va.mision = null; o.va = null; } Camp.set('rota:' + o.id); if (shot) { Sfx.play('bell'); Sfx.play('crack'); VFX.burst(o.x, o.y - 34, 22, [PAL.ember[3], PAL.ember[4]], 0.14, 9); Sentidos.ruido(o.x, o.y, 160, 'golpe'); } else Sfx.play('papel'); UI.say(shot ? 'La campana no volverá a sonar' : 'Cuerda cortada. Nadie se ha enterado'); Game.style('arte', 12); },

  // ---- Dibujo ----
  draw(g, t, inside) {
    const S = PAL.steel, W = PAL.wood, E = PAL.ember;
    for (const o of World.objs) {
      if (!this.KINDS.has(o.k)) continue; const x = Math.round(o.x * A), y = Math.round(o.y * A), m = o.m;
      if (o.k === 'monta' || o.k === 'grua') {
        const mx = Math.round(m.x * A), my = Math.round(m.y * A), w = m.w * A; if (m.v) { const top = Math.min(m.a, m.b) * A - 90, bot = Math.max(m.a, m.b) * A; for (const q of [mx + 7, mx + w - 9]) { R(g, q, Math.max(top, (Game.cam.y - 8) * A), 2, Math.min(my, (Game.cam.y + View.h + 8) * A) - Math.max(top, (Game.cam.y - 8) * A), '#0b080a'); } R(g, mx - 5, bot, w + 10, 3, S[1]); } else { const ry = my - 84; R(g, Math.min(m.a, m.b) * A - 6, ry, Math.abs(m.b - m.a) * A + w + 12, 5, PAL.ink); R(g, Math.min(m.a, m.b) * A - 6, ry + 1, Math.abs(m.b - m.a) * A + w + 12, 2, S[2]); D(g, mx + w / 2, ry + 5, 6, PAL.ink); D(g, mx + w / 2, ry + 5, 4, S[3]); L(g, mx + 6, my, mx + w / 2, ry + 6, 1, S[3]); L(g, mx + w - 6, my, mx + w / 2, ry + 6, 1, S[3]); }
        if (!inside(mx + w / 2, my, w)) continue; R(g, mx - 2, my - 1, w + 4, 11, PAL.ink); R(g, mx, my, w, 8, W[2]); R(g, mx, my, w, 2, W[4]); for (let i = 0; i < w; i += 13) R(g, mx + i, my + 2, 1, 6, W[1]); for (const q of [mx, mx + w - 5]) { R(g, q, my, 5, 9, S[1]); R(g, q, my, 5, 1, S[4]); } if (m.v) { R(g, mx + 2, my - 26, 2, 26, S[2]); R(g, mx + w - 4, my - 26, 2, 26, S[2]); R(g, mx + 2, my - 26, w - 4, 2, S[3]); const on = m.mov; R(g, mx + 4, my - 19, 5, 6, PAL.ink); R(g, mx + 5, my - 18, 3, 4, on ? E[3] : S[1]); }
      } else if (o.k === 'vagon') {
        const mx = Math.round(m.x * A), my = Math.round(m.y * A), w = m.w * A, a = m.roll / 5; P(g, PAL.ink, [mx - 1, my - 1, mx + w + 1, my - 1, mx + w - 7, my + 23, mx + 7, my + 23]); P(g, S[1], [mx + 1, my + 1, mx + w - 1, my + 1, mx + w - 8, my + 21, mx + 8, my + 21]); R(g, mx + 1, my + 1, w - 2, 2, S[4]); R(g, mx + 5, my + 10, w - 10, 2, S[2]); for (let i = 0; i < 4; i++) R(g, mx + 12 + i * 14, my + 5, 2, 2, S[3]); for (let i = 0; i < 7; i++) R(g, mx + 6 + i * 8, my - 3 - (i * 5) % 4, 8, 4, i % 2 ? '#2a2024' : '#3b2d30');
        for (const q of [mx + 16, mx + w - 16]) { D(g, q, my + 24, 6, PAL.ink); D(g, q, my + 24, 4, S[2]); for (const j of [0, Math.PI / 2]) L(g, q - Math.cos(a + j) * 4, my + 24 - Math.sin(a + j) * 4, q + Math.cos(a + j) * 4, my + 24 + Math.sin(a + j) * 4, 1, S[4]); }
      } else if (o.k === 'puente') {
        const w = o.w * Q, u = o.y0, a = -Math.PI / 2 * (1 - u * u), n = o.w * 2; if (u >= 1) { for (const q of [x - 14, x - 16 + w - 4]) { R(g, q, y - 22, 3, 22, PAL.ink); R(g, q + 1, y - 22, 1, 22, W[3]); } for (let i = 0; i < 10; i++) { const v = i / 9; R(g, x - 13 + v * (w - 6), y - 21 + Math.sin(v * Math.PI) * 7, 4, 1, W[4]); } continue; }
        const x0 = x - 16; for (let i = 0; i < n; i++) { const d = (i + 0.5) * w / n, px = x0 + Math.cos(a) * d, py = y + Math.sin(a) * d; R(g, px - 8, py - 8, 16, 16, PAL.ink); R(g, px - 6, py - 6, 12, 12, W[2 + i % 2]); R(g, px - 6, py - 6, 12, 2, W[4]); } if (!o.caido) { L(g, x, y - 148, x, y - 6, 4, PAL.ink); L(g, x, y - 148, x, y - 6, 2, PAL.sand[4]); const k = y - 56 + Math.sin(t * 2) * 1; D(g, x, k, 5, PAL.ink); D(g, x, k, 3, PAL.sand[5] || PAL.sand[4]); if (Math.sin(t * 2.4) > 0.86) R(g, x - 1, k - 2, 2, 2, '#ffffff'); }
      } else { // alarma: poste, campana y cuerda
        R(g, x - 3, y - 92, 6, 92, PAL.ink); R(g, x - 2, y - 92, 4, 92, W[2]); R(g, x - 2, y - 92, 1, 92, W[4]); R(g, x - 3, y - 92, 20, 5, PAL.ink); R(g, x - 2, y - 91, 18, 3, W[3]); const s = o.suena > 0 ? Math.sin(t * 38) * 5 : 0; if (o.rota) { L(g, x + 11, y - 87, x + 13, y - 74, 1, PAL.sand[3]); continue; } const bx = x + 11 + s; P(g, PAL.ink, [bx - 4, y - 86, bx + 4, y - 86, bx + 10, y - 66, bx - 10, y - 66]); P(g, E[2], [bx - 3, y - 84, bx + 3, y - 84, bx + 8, y - 68, bx - 8, y - 68]); P(g, E[4], [bx - 3, y - 84, bx - 1, y - 84, bx - 4, y - 68, bx - 7, y - 68]); R(g, bx - 2 - s * 0.6, y - 66, 4, 4, PAL.ink); L(g, x + 11, y - 64, x + 9, y - 26, 1, PAL.sand[4]); if (o.suena > 0) for (const d of [-1, 1]) O(g, bx, y - 76, 16 + (t * 40 % 12), E[3], d > 0 ? -0.6 : Math.PI - 0.6, d > 0 ? 0.6 : Math.PI + 0.6, 1);
      }
    }
  },
};
// ---- Dónde están ----
const ARTES = {
  montacargas: ['h_lazo', 'monta m_monjes 14 66 4 21 9'], pozo: ['h_salto', 'monta m_pozo 14 50 4 8 9'], senales: ['t_aguja1', 'monta m_senales 24 51 4 13 8'], cochera: ['', 'grua g_cochera 28 19 4 46 7;vagon v_cochera 14 33 50;alarma a_cochera 40 15'],
  vagonetas: ['', 'vagon v_lab 12 33 40'], tunelvia: ['', 'vagon v_tunel 10 15 26;alarma a_tunel 80 15'], canon: ['', 'puente p_canon 10 15 8'], observatorio: ['', 'puente p_observatorio 27 15 11'], apeadero: ['', 'alarma a_apeadero 48 15'], carbonera: ['', 'vagon v_carbon 44 15 60'],
  oficinas: ['', 'alarma a_oficinas 24 33'], presa: ['', 'alarma a_presa 10 15'], personal: ['', 'alarma a_personal 26 33;grua g_personal 30 15 3 37 6'], canonbermejo: ['', 'alarma a_bermejo 48 33'],
};
for (const k in ARTES) (EXTRAS[k] ||= []).push({ cond: ARTES[k][0] ? ARTES[k][0] + '&!prologo' : '!prologo', obj: ARTES[k][1] });
