// LA CAMPAÑA: estado persistente, paso de una sala a otra, interacciones, emboscadas, jefes y peligros.
// Todo lo que el mundo recuerda son banderas (S.flags): las condiciones de salas, misiones y diálogos son expresiones sobre ellas.
//   'a&!b|c'  y, o, no        '#q_nombre>=6'  cuenta banderas con ese prefijo
const ZONES = { polvo: 'Polvo de Sangre', entranas: 'Las Entrañas', consagrada: 'Tierra Consagrada', linea: 'La Línea Muerta', direccion: 'Dirección General', linde: 'La Linde Roja', desague: 'El Desagüe' };
const PROMPTS = { npc: 'Hablar', door: 'Entrar', rest: 'Descansar', chest: 'Abrir', item: 'Tomar', doc: 'Leer', lever: 'Accionar', lock: 'Abrir', sign: 'Leer', tombs: 'Mirar', eyewall: 'Mirar', juegos: 'Jugar' };
const Camp = {
  S: null, slot: 0, near: null, trans: null, amb: null, boss: null, timer: null, focus: null, pools: [], seals: null, safe: null, floor: 0,

  // --- Estado ---
  blank() { return { v: 1, flags: {}, silver: 0, souls: 0, gun: 'revolver', up: [], mods: [], hp: 100, flasks: CFG.flask.base, room: 'seis', at: null, rest: { room: 'seis', id: 'r_seis' }, seen: {}, heard: {}, docs: [], time: 0, kills: 0, deaths: 0, relics: 1, eye: 40, lastStand: false, easy: false, log: {}, read: {}, track: 'historia', vuelta: 0, votos: [], mem: {}, rotos: {}, prep: '' }; },
  one(f) {
    const F = this.S.flags; if (f[0] === '#') { const [k, n] = f.slice(1).split('>='); return this.count(k) >= +n; }
    if (f[0] === '%') return this.S.docs.includes(f.slice(1)); if (f.startsWith('antes:')) return !!(this.S.antes && this.S.antes.f[f.slice(6)]); if (f === 'vuelta') return this.S.vuelta > 0; if (Cielo.FLAGS[f]) return Cielo.is(f); if (f === 'verdad_entera') return !!(F.expedientes_todos && F.f_libros); if (f === 'nave') return !!(F.f_campana && F.f_nombre && F.f_hora); return !!F[f];
  },
  has(q) { if (!q) return true; if (!q || !/[|&!]/.test(q)) return this.one(q); return q.split('|').some(a => a.split('&').every(b => b[0] === '!' ? !this.one(b.slice(1)) : this.one(b))); },
  count(prefix) { const F = this.S.flags; let n = 0; for (const k in F) if (k.startsWith(prefix) && F[k]) n++; return n; },
  up(id) { return this.S.up.includes(id); },
  set(f, v = true) { if (this.S.flags[f] === v) return; this.S.flags[f] = v; if (v && ITEMS[f]) this.gear(); Missions.check(); this.dirty = true; },
  get execAt() { return this.up('verdugo') || Otra.has('ciego') ? 0.45 : CFG.exec.at; },
  get maxHp() { return Math.round((CFG.player.hp + this.count('vida:') * 25 + (this.one('seis_reliquia') ? 30 : 0)) * (Otra.has('cristal') ? 0.5 : 1)); },
  get maxFlasks() { return Otra.has('seco') ? 0 : CFG.flask.base + this.count('petaca:'); },
  get pieces() { return Math.max(0, this.count('pieza:') - this.S.mods.length); },

  start(slot, S) {
    this.slot = slot; this.S = S || this.blank(); Asist.fresh(); Asist.adopt(this.S); Game.camp = true; Game.styleV = 0; Game.kills = 0; Game.recent = []; Game.slow = Game.frozen = Game.acc = 0; Game.wave = 0; this.dead = {}; this.amb = this.boss = this.timer = this.focus = this.trans = null; this.room = null; this.onBell = false; this.queue = []; Special.reset(); UI.gunEvent('');
    Game.player = new Player(0, 0); Eye.v = this.S.eye; this.gear(true); Game.player.hp = clamp(this.S.hp, 1, this.maxHp); Missions.sync(); Game.setMode('play');
    const at = this.S.at || (S ? { obj: this.S.rest.id } : { x: 31 * T, y: 22 * T }); this.load(ROOMS[this.S.room] ? this.S.room : 'seis', at); this.trans = { out: false, t: 0.5 };
    if (!S) Prologo.begin(); else if (S.moved) { UI.news('Partida puesta al día', 'Ya no hay calderilla por el suelo', `Lo que llevabas de más se te ha pagado: ${S.moved} de plata`); delete S.moved; }
  },
  // Armas, mejoras y límites que se deducen del estado
  gear(fresh) {
    const p = Game.player, S = this.S; Game.skills = { jump: this.one('h_salto'), hands: this.up('manos'), fan: this.up('abanico') };
    for (const k of WEAPON_ORDER) { if (k !== 'revolver' && !this.one('w_' + k)) continue; const M = {}; for (const m of S.mods) if (MODS[m].gun === k) M[m] = true; const old = p.guns[k]; if (!old || (k === 'carabina' && M.tubo && old.cap < 10)) p.guns[k] = makeGun(k, (ev, d) => p.onGun(ev, d), M); p.guns[k].mods = M; p.guns[k].skill = Game.skills.hands ? 1 : 0; }
    p.gun = p.guns[S.gun] && fresh ? p.guns[S.gun] : p.guns[p.gun.kind]; const m = this.maxHp; if (m > p.maxHp && !fresh) p.hp += m - p.maxHp; p.maxHp = m; p.hp = Math.min(p.hp, m); Eye.v = Math.min(Eye.v, Eye.max);
  },
  give(what, where) { // 'plata:40' 'almas:8' 'vida' 'petaca' 'ojo' 'pieza' 'flag:x'
    const [k, v] = what.split(':'), S = this.S;
    if (k === 'plata') { S.silver += +v; Sfx.play('moneda'); return ['+' + v + ' de plata', '']; } if (k === 'almas') { S.souls += +v; Sfx.play('soul', 3); return ['+' + v + ' almas', '']; }
    if (k === 'flag') { this.set(v); return ['', '']; }
    if (k === 'trago') { S.flasks = Math.min(this.maxFlasks, S.flasks + 1); Sfx.play('petaca'); return ['Un trago', 'La petaca pesa un poco más']; }
    if (this.S.vuelta && this.one(k + ':' + where)) { S.silver += 80; Sfx.play('moneda'); return ['+80 de plata', 'Lo que había aquí ya lo llevas puesto']; } this.set(k + ':' + where); this.gear(); if (k === 'solera') { Sfx.play('learn'); return ['Aguardiente de solera', 'Cada trago cura 10 más']; } if (k === 'petaca') S.flasks++; if (k === 'ojo') Eye.v = Eye.max; if (k === 'vida') Game.player.heal(200); Sfx.play('learn');
    return { vida: ['Herradura', '+25 de salud máxima'], petaca: ['Petaca de cobre', 'Un trago más entre descansos'], ojo: ['Moneda de párpado', 'El Ojo Muerto guarda más almas'], pieza: ['Pieza de armero', 'Quiroga y Chispa pueden montarla en un arma'] }[k];
  },

  // --- Salas ---
  load(id, at) {
    const r = Rooms.live(ROOMS[id]), p = Game.player, S = this.S; if (this.room) this.leave(); Logros.hits = 0; p.coins = 0; p.drinking = false; p.pour = 0; Special.seq = null; const from = this.room; this.room = r; S.room = id; const first = !S.seen[id]; S.seen[id] = 1;
    Hud.boss = null; Game.enemies = []; Game.shots = []; Game.souls = []; Game.dummyBack = []; Game.queue = []; Game.delayed = []; Game.fighting = false; Game.wave = 0; FX.clear(); this.pools = []; this.seals = null; this.amb = this.boss = this.focus = null; this.near = null; World.flood = 0; Eye.reset(); World.hooks = [];
    Rooms.build(r, f => this.has(f)); for (const x of EXTRAS[id] || []) if (this.has(x.cond)) World.objs.push(...Rooms.parse(x.obj).map(o => ({ k: o[0], id: o[1], x: o[2] * T + 8, y: o[3] * T, arg: o.slice(4) })));
    for (const o of World.objs) if (o.k === 'npc') { const at = NPC[o.id].at; o.off = !!(at && at[id] && !this.has(at[id])); }
    Artes.monta(); Rutina.entra(); Velada.ayer = { ...Velada.ayer, ...Object.fromEntries(Object.entries(Habitos.v).filter(q => q[1] > 1)) }; Habitos.clear(); VFX.clear(); Decor.room(r); this.floor = { sillar: 2, azulejo: 2, hierro: 3, tablas: 1 }[BIOME[r.biome].style] || 0;
    const list = Rooms.parse(r.foes); for (const x of EXTRAS[id] || []) if (x.foe && this.has(x.cond)) list.push(...Rooms.parse(x.foe)); const dead = this.dead[id] || {};
    Otra.foes(id, Cielo.foes(r, list)).forEach((f, i) => { if (!(Trial.on && Trial.on.kind === 'jefe') && !dead[i] && !(f[0] === 'dummy' && S.flags.w_recortada)) this.spawn(f, { idx: i, rising: 0 }); });
    const b = r.boss; if (b && !this.one('jefe_' + b.id) && (this.has(b.cond) || Trial.on)) { const e = new Enemy(b.id, b.c * T + 8, b.r * T, { asleep: true, rising: 0, alert: true, dir: -1 }); e.phase = 1; if (Trial.on ? Trial.on.plus : Otra.on) Bravo.make(e); Game.enemies.push(e); this.boss = { ...b, e, on: false }; }
    // Colocar al jugador
    p.hook = null; p.vx = p.vy = 0; p.dashT = 0; p.dead = false; p.roped = p.duel = 0; p.embargo = null; let x = 3 * T, y = 15 * T;
    if (at.side) { const g = Rooms.gap(r, at); if (at.side === 'L') { x = 10; y = g.floor * T; } else if (at.side === 'R') { x = WORLD_W - 10; y = (r.arena ? 17 : g.floor) * T; } else if (at.side === 'U') { x = (g.a + 2) * T; y = 28; } else { x = (g.a + 2) * T; y = (r.h * CH - 3) * T; p.vy = -330; } if (at.keep) p.vx = at.n < r.h - 1 ? clamp(at.keep, -CFG.player.run, CFG.player.run) : at.keep; } // en una repisa no se entra lanzado
    else if (at.obj) { const o = World.objs.find(o => o.id === at.obj); if (o) { x = o.x; y = o.y; } } else if (at.door) { const o = World.objs.find(o => o.k === 'door' && o.id === at.door); if (o) { x = o.x; y = o.y; } } else { x = at.x; y = at.y; }
    p.x = x; p.y = y; this.safe = { x, y }; S.at = at.side ? { side: at.side, n: at.n } : at; Actors.scarf = []; Memoria.entra(r); Encuadre.clear(); Trastorno.monta(r); Velada.usada = Velada.golpe = null; Game.snapCam(); Input.wheel = 0;
    Sfx.scene(r); if (first || !from || from.zone !== r.zone || r.town) UI.place(Pueblo.name(r), [r.zone ? ZONES[r.zone] : '', Cielo.text()].filter(Boolean).join(', ')); if (id === 'seis') Pueblo.enter(); this.save(); Missions.check(); UI.goalAt = Game.time; const rc = ROOM_CINE[id]; if (rc && !this.one('cine_' + rc)) { this.set('cine_' + rc); Cine.play(rc); }
  },
  leave() { Guinos.garlic = 0; const p = Game.player; for (const s of Game.souls) { this.S.souls++; } this.S.hp = Math.max(1, Math.round(p.hp)); this.S.gun = p.gun.kind; this.S.eye = Math.round(Eye.v); },
  spawn(f, o = {}) { const el = ELITES[f[3]], e = new Enemy(f[0], f[1] * T + 8, f[2] * T, { tag: f[3], elite: el ? el.hp : 0, ...o }); if (el && this.has('elite_' + f[3])) return null; Otra.arm(e, f); if (KINDS[f[0]].ghost) e.y -= 10; Game.enemies.push(e); return e; },
  go(id, at) { if (this.trans && this.trans.out) return; this.trans = { out: true, t: 0.22, id, at }; },
  // Devuelve true mientras la simulación debe esperar (fundido)
  busy(dt) { const t = this.trans; if (!t) return false; t.t -= dt; if (t.out) { if (t.t <= 0) { const to = t; this.trans = { out: false, t: 0.3 }; this.load(to.id, to.at); if (to.then) to.then(); } return true; } if (t.t <= 0) this.trans = null; return false; },
  get shade() { const t = this.trans; return !t ? 0 : t.out ? 1 - Math.max(0, t.t) / 0.22 : Math.min(1, t.t / 0.3); },

  // --- Un paso de simulación ---
  update(dt, real) {
    const p = Game.player, r = this.room, w = World; if (p.dead) return;
    // Salidas. También durante el fundido de entrada: si no, volver atrás enseguida te deja fuera del mapa
    if (!this.trans || !this.trans.out) {
      let side = null; if (p.x < 0) side = 'L'; else if (p.x > WORLD_W) side = 'R'; else if (p.y - p.h < -6 && !Rooms.sky(r)) side = 'U'; else if (p.y > WORLD_H + 6) side = 'D';
      if (side) { const n = side === 'L' || side === 'R' ? clamp(Math.floor(p.y / T / CH), 0, r.h - 1) : clamp(Math.floor(p.x / T / CW), 0, r.w - 1), e = Rooms.exits(r).find(e => e.side === side && e.n === n) || Rooms.exits(r).find(e => e.side === side), to = e && Rooms.across(r, e); if (to && to.exit) this.go(to.room.id, { side: to.exit.side, n: to.exit.n, keep: side === 'L' || side === 'R' ? p.vx : 0 }); else { p.x = clamp(p.x, 10, WORLD_W - 10); if (p.y > WORLD_H) this.unsafe(0); } }
    }
    // Verjas que se abren al cumplirse su condición
    for (const g of w.gates) { if (!g.open && this.has(g.id)) { g.open = true; w.fill(g.c0, g.r0, g.c1, g.r1, AIR); Sfx.play('gate'); Game.shake(3); Encuadre.ensena((g.c0 + g.c1 + 1) * 8, (g.r0 + g.r1 + 1) * 8, 1.2); } if (g.open && g.y < 1) g.y = Math.min(1, g.y + dt * 1.4); }
    this.hazards(dt, p); this.fight(dt, p); Cielo.storm(dt); Habitos.tick(dt); Rutina.tick(dt); if (Trial.on && Trial.on.kind === 'cara') Caras.tick(p); if (!Game.camp || this.room !== r) return; Guinos.tick(dt); Logros.tick(dt);
    // Suelo seguro para volver tras púas o cieno
    this.safeT = (this.safeT || 0) - dt; if (this.safeT <= 0 && p.ground && p.hurtT <= 0) { this.safeT = 0.2; const c = Math.floor(p.x / T), q = Math.floor(p.y / T); let ok = SOLID[w.at(c, q)] || w.at(c, q) === PLAT; for (let i = -1; i <= 1; i++) for (let j = -1; j <= 0; j++) { const t = w.at(c + i, q + j); if (t === SPIKE || t === OOZE) ok = false; } if (!SOLID[w.at(c - 1, q)] && w.at(c - 1, q) !== PLAT || !SOLID[w.at(c + 1, q)] && w.at(c + 1, q) !== PLAT) ok = false; if (ok && !w.presses.some(v => p.x > v.x - 12 && p.x < v.x + v.w + 12)) this.safe = { x: p.x, y: p.y }; }
    if (this.up('ojo4') && !Eye.on && Eye.v < Eye.max / 2) Eye.v += dt * 2;
    // Interacción más cercana
    this.near = null; let best = 24; if (!Game.fighting || w.arena) for (const o of w.objs) { if (!this.active(o)) continue; const d = Math.abs(o.x - p.x) + Math.abs(o.y - p.y) * 0.6; if (d < best) { best = d; this.near = o; } }
    if (this.timer) { this.timer.t -= real; if (this.timer.t <= 0) { const f = this.timer; this.timer = null; f.fail && f.fail(); } }
    if (this.dirty) { this.dirty = false; this.save(); }
  },
  unsafe(n) { if (Trial.on && Trial.on.kind === 'cara') return Caras.fall(); const p = Game.player, s = this.safe; p.x = s.x; p.y = s.y; p.vx = p.vy = 0; p.hook = null; p.still = 0.25; if (n) { p.inv = 0; p.hurt(n, s.x, true); p.vx = p.vy = 0; } p.inv = Math.max(p.inv, 1); this.trans = this.trans || { out: false, t: 0.25 }; VFX.puff(s.x, s.y, 5); },
  hazards(dt, p) {
    const w = World; if (Game.god || Asist.god) return;
    for (const dx of [-4, 0, 4]) { const t = w.at(Math.floor((p.x + dx) / T), Math.floor((p.y - 2) / T)); if (t === SPIKE) { Sfx.play('pua'); VFX.ink(p.x, p.y, 0, 10, PAL.crimson[2]); return this.unsafe(CFG.spikes); } if (t === OOZE) { Sfx.play('escupe'); return this.unsafe(CFG.ooze); } }
    this.gasIn = false; if (!this.one('h_mascara')) for (const g of w.gas) if (p.x > g.x0 && p.x < g.x1 && p.y - 10 > g.y0 && p.y - 10 < g.y1) { this.gasIn = true; this.gasT = (this.gasT || 0) + dt; p.hp -= CFG.gas * dt * (Asist.on ? Asist.v.xp : 1); if (this.gasT > 0.5) { this.gasT = 0; Sfx.play('tos'); p.flash = 0.05; } if (p.hp <= 0) { p.hp = 1; p.inv = 0; p.hurt(5, p.x + 1, true); } }
    for (const q of this.pools) { q.t -= dt; if (Math.abs(p.x - q.x) < 12 && Math.abs(p.y - q.y) < 6) p.hurt(8, p.x + (p.vx || 1), true); } if (this.pools.length) this.pools = this.pools.filter(q => q.t > 0);
    for (const v of w.presses) { const was = v.y, u = ((Game.time + v.ph) % v.per) / v.per, len = v.bot - v.top; v.warn = u > 0.42 && u < 0.6; v.y = u < 0.6 ? 0 : u < 0.68 ? (u - 0.6) / 0.08 * len : u < 0.78 ? len : (1 - (u - 0.78) / 0.22) * len; if (was < len && v.y >= len) { Sfx.play('slam'); if (Math.abs(p.x - v.x) < 260) Game.shake(3); VFX.puff(v.x + v.w / 2, v.bot, 6); } if (u > 0.6 && u < 0.78) { if (p.x > v.x - 3 && p.x < v.x + v.w + 3 && p.y - p.h < v.top + v.y && p.y > v.top) return this.unsafe(24); for (const e of Game.enemies) if (!KINDS[e.kind].heavy && !e.dead && e.x > v.x && e.x < v.x + v.w && e.y - e.h < v.top + v.y && e.y > v.top) e.damage(80, { dir: 1, blast: true }); } }
    if (w.flood > 0) { w.flood = Math.min(1, w.flood + dt / 1.5); if (p.y > 15 * T - 3 && p.ground && w.flood >= 1) { this.floodT = (this.floodT || 0) + dt; if (this.floodT > 0.45) { this.floodT = 0; p.hurt(9, p.x + 1, true); p.vy = -180; } } else this.floodT = 0; }
  },

  // --- Emboscadas y jefes ---
  fight(dt, p) {
    const r = this.room, A0 = r.amb, B = this.boss;
    if (A0 && !this.amb && !this.one(A0.id) && this.has(A0.cond) && p.x > A0.from * T && p.x < A0.to * T && !Game.fighting) { this.amb = { ...A0, n: 0, wait: 0.7 }; Game.fighting = true; this.seal(true); Game.banner(A0.say, ''); Sfx.play('warn'); }
    const m = this.amb; if (m) {
      const left = Game.enemies.filter(e => e.amb).length; if (!left) { if ((m.wait -= dt) <= 0) { if (m.n < m.waves.length) { for (const f of Rooms.parse(m.waves[m.n])) { const e = this.spawn(f, { amb: true, alert: true, cd: rnd(0.5, 1.4) }); if (e && !e.rising) VFX.vanish(e); if (e && e.tag) Game.banner(ELITES[e.tag].name, ''); } m.n++; m.wait = 0.9; } else { this.amb = null; Game.fighting = false; Game.slow = 0.5; this.seal(false); this.set(m.id); Sfx.play('learn'); if (m.done) m.done(); else if (!ITEMS[m.prize]) Game.toast('Silencio', 'Los muertos han vuelto a acostarse'); } } }
    }
    if (B && !B.on && p.x > B.from * T && p.x < B.to * T && p.ground) { B.on = true; this.meet(B); }
    if (B && B.on && World.flood && B.id === 'horror' && B.e.dead) World.flood = 0;
  },
  meet(B) { // presentación: cámara al jefe, unas palabras y a sellar la sala
    const K = BOSSES[B.id], seen = this.one('visto_' + B.id), e = B.e; this.seal(true); Game.fighting = true; Sfx.scene({ ...BIOME[this.room.biome], theme: K.theme, raw: true }); this.focus = { x: (e.x + Game.player.x) / 2, y: e.y - 50 }; Game.player.still = 0.4;
    const go = () => { this.focus = null; e.asleep = false; e.cd = 1; this.set('visto_' + B.id); UI.boss(e, ...Bravo.name(e)); Sfx.play('grito'); VFX.concentrate(e.x, e.y - e.h / 2, 0.5); };
    if (seen) Game.later(0.5, go); else { Game.player.vx = 0; this.focus = { x: e.x - 40, y: e.y - 60 }; Game.later(0.7, () => this.say(K.intro, go)); }
  },
  seal(on) {
    const w = World, r = this.room; if (w.arena) return; if (!on) { if (this.seals) { for (const s of this.seals) for (const [q, t] of s.old) w.grid[q] = t; this.seals = null; Sfx.play('gate'); } return; } if (this.seals) return; this.seals = [];
    for (const e of Rooms.exits(r)) { const g = Rooms.gap(r, e), old = [], put = (c, q) => { const i = q * MW + c; if (c >= 0 && c < MW && q >= 0 && q < MH && w.grid[i] !== ROCK) { old.push([i, w.grid[i]]); w.grid[i] = GATE; } }; const v = e.side === 'L' || e.side === 'R'; for (let k = v ? Math.max(0, g.a) : g.a; k <= g.b; k++) v ? put(e.side === 'L' ? 0 : MW - 1, k) : put(k, e.side === 'U' ? 0 : MH - 1); this.seals.push({ ...e, g, old }); }
  },
  onBroken(e) { if (e.tag === 'salcedo2' && !this.one('q_salcedo2')) Game.later(0.25, () => { if (!e.dead) { e.broken = 6; e.stun = 6; this.said = e; this.say('salcedo_rinde'); } }); },
  killed(e, o) {
    const S = this.S, K = KINDS[e.kind], el = ELITES[e.tag]; S.kills++; Logros.did('mata'); if (e.idx !== undefined && !e.minion) (this.dead[this.room.id] = this.dead[this.room.id] || {})[e.idx] = 1;
    let plata = e.minion ? 0 : Math.round((K.silver || 0) * rnd(0.8, 1.2) * CFG.silver * (this.up('usura') ? 1.4 : 1) * (Exped.done('cuentas') ? 1.4 : 1)) + (el ? Math.round(el.plata * 1.5) : 0); plata = Otra.pay(plata); if (plata) { S.silver += plata; Sfx.play('moneda'); for (let i = 0; i < Math.min(8, 2 + plata / 6); i++) FX.add(e.x, e.y - 14, rnd(-90, 90), rnd(-200, -80), 1.2, PAL.bone[3], 2, 700, 0.4); UI.coin(plata); }
    if (el) { this.set('elite_' + e.tag); this.set({ salcedo1: 'q_salcedo1', salcedo2: 'q_salcedo2' }[e.tag] || 'elite_' + e.tag); if (e.tag === 'salcedo2' && !this.one('salcedo_libre')) this.set('salcedo_muerto'); S.souls += el.almas; Game.toast(el.name, 'Ya no cobra más vidas'); }
    if (K.boss) this.bossDown(e);
  },
  bossDown(e) {
    const B = BOSSES[e.kind]; Game.enemies.forEach(q => { if (q !== e && !q.dead) { q.minion = true; q.hp = 0; q.up = true; q.lastHead = true; q.die({ dir: 1, blast: true }); } }); Game.shots = []; Game.slow = 1.4; Game.freeze(0.25); Sfx.play('boom'); Sfx.play('bell'); World.flood = 0; UI.boss(null); this.boss = null; const p = Game.player; p.inv = 4; p.heal(CFG.bossHeal); Eye.v = Eye.max; if (Trial.on) return Rematch.down(e); Logros.did('jefe', e);
    this.set(B.flag); if (e.kind !== 'custodio') this.set('pieza:jefe_' + e.kind); if (e.kind === 'cuervo') this.set('k_mina'); Game.later(1.6, () => { Game.fighting = false; this.seal(false); Sfx.scene(this.room); this.say(B.out); this.save(); });
  },
  // Campana de Seis Tumbas: solo despierta a los muertos con el encargo activo
  bell() { if (this.has('q_campana&!q_campana_ok') && !Game.fighting) { this.onBell = true; return true; } if (Game.wave === 0) UI.say('La campana suena. Esta vez no se levanta nadie'); return false; },
  waveDone(n) { if (n < 3) { Game.brk = 5; Game.toast('Callan un momento', 'Quedan ' + (3 - n) + ' toques'); return; } Game.wave = 0; Game.brk = 0; this.onBell = false; this.set('q_campana_ok'); Game.toast('La campana calla', 'Cipriano querrá saberlo'); },

  // --- Romper paredes ---
  breakTile(c, r) {
    const id = Rooms.chunk(c, r), w = World, t = w.at(c, r); let n = 0; this.set('roto:' + this.room.id + ':' + id);
    for (let q = 0; q < MW * MH; q++) if (w.grid[q] === t && Rooms.chunk(q % MW, q / MW | 0) === id) { w.grid[q] = AIR; if (n < 24) Destrozos.tile(q % MW, q / MW | 0, t); if (n++ < 40) for (let i = 0; i < 3; i++) FX.add((q % MW) * T + rnd(0, 16), (q / MW | 0) * T + rnd(0, 16), rnd(-120, 120), rnd(-160, 20), rnd(0.5, 1.2), pick(BIOME[this.room.biome].rock.slice(2)), 3, 700, 0.3); }
    Sfx.play('crack'); Sfx.play('slam'); Game.shake(7); Orquesta.descubre(2); if (!this.one('sabe_grieta')) { this.set('sabe_grieta'); Game.toast('La pared cede', ''); }
  },
  blastTiles(x, y, rad) { const w = World; if (w.arena) return; for (let r = Math.floor((y - rad) / T); r <= (y + rad) / T; r++) for (let c = Math.floor((x - rad) / T); c <= (x + rad) / T; c++) if (w.at(c, r) === CRACK && Math.hypot(c * T + 8 - x, r * T + 8 - y) < rad) return this.breakTile(c, r); },

  // --- Interacciones ---
  cond(o, i = 0) { const a = o.arg[i]; return !a || this.has(a) || this.one('jefe_' + a); },
  active(o) {
    switch (o.k) {
      case 'meta': case 'vecindad': case 'grua': case 'vagon': case 'puente': return false; case 'alarma': return !o.rota && !o.sonada && !(o.suena > 0); case 'monta': return !o.m.mov && !(o.m.wait > 0) && Math.abs(o.m.y - Game.player.y) > 40; case 'chest': return !this.one(o.id) && this.cond(o, 1); case 'lever': case 'item': return !this.one(o.id) && this.cond(o); case 'lock': return !this.one(o.id); case 'npc': return !o.off && this.cond(o);
      case 'spot': { const s = SPOTS[o.id]; return s && !o.gone && !this.one(o.id) && this.cond(o) && this.has(s.when); } case 'doc': case 'door': case 'sign': case 'rest': case 'juegos': return this.cond(o); default: return true;
    }
  },
  label(o) { return o.k === 'spot' ? SPOTS[o.id].label : PROMPTS[o.k]; },
  interact(o) {
    const p = Game.player; p.vx = 0;
    switch (o.k) {
      case 'alarma': Artes.rompe(o); break; case 'monta': Artes.llama(o); break;
      case 'chest': { Orquesta.descubre(); const g = this.give(o.arg[0], o.id); this.set(o.id); Sfx.play('cofre'); VFX.burst(o.x, o.y - 14, 26, [PAL.ember[3], PAL.ember[4]], 0.2, 10); Game.toast(...g); break; }
      case 'item': this.take(o.id); break;
      case 'doc': Sfx.play('papel'); if (!this.S.docs.includes(o.id)) { this.S.docs.push(o.id); this.dirty = true; Exped.read(o.id); } Menus.doc(o.id); break;
      case 'sign': Sfx.play('papel'); this.say([{ who: 'sign' }, ...(Touch.on && Touch.SIGNS[o.id] || SIGNS[o.id])]); break;
      case 'npc': Folk.talk(o.id); break;
      case 'door': Sfx.play('puerta'); this.go(o.id, { door: this.room.id }); break;
      case 'lever': this.set(o.id); Sfx.play('palanca'); Game.shake(2); UI.say(LEVERS[o.id] || 'Algo pesado se ha movido'); break;
      case 'lock': if (this.has(o.arg[0])) { this.set(o.id); Sfx.play('llave'); UI.say(LOCKS[o.id].open); } else { Sfx.play('nope'); this.say(LOCKS[o.id].shut); } break;
      case 'rest': this.rest(o); break;
      case 'juegos': Sfx.play('papel'); this.save(); Menus.open('mesa'); break;
      case 'spot': this.said = o; this.say(SPOTS[o.id].script); break;
      case 'tombs': this.say('tumbas'); break; case 'eyewall': this.say('durmiente'); break;
    }
  },
  take(id) { const it = ITEMS[id]; this.set(id); Sfx.play('learn'); Game.slow = 0.6; VFX.concentrate(Game.player.x, Game.player.y - 14, 0.4, PAL.ember[1]); Menus.found(it); if (it.gun) Game.player.draw(it.gun); },
  rest(o) { const p = Game.player, S = this.S; Sfx.play('descanso'); S.rest = { room: this.room.id, id: o.id }; S.at = { obj: o.id }; this.set('desc:' + this.room.id + ':' + o.id); this.refresh(); this.save(); Menus.open('rest'); },
  refresh() { this.S.prep = ''; for (const k in this.S.rotos) if (ROOMS[k] && ROOMS[k].town) delete this.S.rotos[k]; Asist.fresh(); this.S.banca = Mesa.BANK; const p = Game.player, S = this.S; p.hp = p.maxHp + (Exped.done('linde') ? 25 : 0); S.hp = p.hp; S.flasks = this.maxFlasks; S.lastStand = false; Eye.v = Math.max(Eye.v, Eye.max * 0.6); this.dead = {}; for (const g of Object.values(p.guns)) { g.refill(); if (g.state === 'open') g.slam(); } p.dashes = p.maxDash; },
  // Dejarlo estar: de vuelta a la última vela y, si ya estás en su sala, a Seis Tumbas. Así ningún atajo deja a nadie encerrado
  get exitTo() { const R = this.S.rest; return this.room.id !== R.room || R.room === 'seis' ? R : { room: 'seis', id: 'r_seis' }; },
  retreat() { const S = this.S; if (Trial.on) return Trial.close(null); if (this.one('prologo')) return; const R = this.exitTo; S.rest = { ...R }; S.deaths--; this.respawn(); this.save(); },
  respawn() { const S = this.S; S.deaths++; Otra.died(); Logros.did('muere'); Game.player.dead = false; this.room = null; this.timer = null; this.refresh(); Game.styleV = 0; Game.setMode('play'); this.load(S.rest.room, { obj: S.rest.id }); this.trans = { out: false, t: 0.4 }; },
  travel(room, id) { this.refresh(); this.S.rest = { room, id }; Game.setMode('play'); this.go(room, { obj: id }); },
  say(script, then) { Talk.open(script, then); },

  // --- Guardado ---
  key(n) { return 'seis-tumbas-partida-' + n + (n === 'pruebas' ? '' : Cloud.tail); },
  save() { if (!Game.camp || !this.S || Trial.on) return; Chron.sync(); const p = Game.player, S = this.S; if (!p.dead) { S.hp = Math.max(1, Math.round(p.hp)); S.gun = p.gun.kind; S.eye = Math.round(Eye.v); } S.uid = S.uid || Cloud.uid(); S.when = Date.now(); try { localStorage.setItem(this.key(this.slot), JSON.stringify(S)); this.saveFail = false; Cloud.touch(this.slot); } catch { if (!this.saveFail) { this.saveFail = true; Game.toast('No se ha podido guardar', 'El navegador no deja guardar datos'); } } },
  read(n) { try { return this.check(JSON.parse(localStorage.getItem(this.key(n)))); } catch { return null; } },
  // Una partida dañada o ajena no debe romper el juego: se rellena lo que falte y se descarta lo que no encaje
  check(d) {
    if (!d || d.v !== 1 || typeof d.flags !== 'object' || !d.flags) return null; const F = d.flags; if (F.f_boca) F.f_presa = true; if (F.f_veta && d.seen && d.seen.estomago) F.f_ficha = true; if (F.f_nave) F.f_hora = true; if (!F.prologo) F.m_prologo = true; for (const k of ['sabe_lucia', 'lucia_verdad']) if (F[k]) { F[k.replace('lucia', 'nela')] = F[k]; } /* partidas anteriores a los Confines */ const S = { ...this.blank(), relics: 0, log: null, ...d }, num = (k, lo, hi) => { S[k] = Number.isFinite(S[k]) ? clamp(S[k], lo, hi) : this.blank()[k]; };
    num('silver', 0, 1e6); num('souls', 0, 1e6); num('hp', 1, 999); num('flasks', 0, 20); num('time', 0, 1e8); num('eye', 0, 999); num('temple', 0, TEMPLE.max); num('kills', 0, 1e7); num('deaths', 0, 1e6); S.up = (Array.isArray(S.up) ? S.up : []).filter(u => UPGRADES[u]); S.mods = (Array.isArray(S.mods) ? S.mods : []).filter(m => MODS[m]); S.docs = (Array.isArray(S.docs) ? S.docs : []).filter(k => DOCS[k]);
    S.mem = Memoria.limpia(S.mem); if (typeof S.rotos !== 'object' || !S.rotos || Array.isArray(S.rotos)) S.rotos = {}; for (const k in S.rotos) if (!ROOMS[k] || !Array.isArray(S.rotos[k])) delete S.rotos[k]; else S.rotos[k] = S.rotos[k].filter(n => typeof n === 'string').slice(0, 40); if (!Velada.PREPARA[S.prep]) S.prep = ''; S.vuelta = clamp(S.vuelta | 0, 0, 99); S.votos = (Array.isArray(S.votos) ? S.votos : []).filter(v => VOTOS.some(q => q[0] === v)); if (S.antes && typeof S.antes.f !== 'object') delete S.antes; this.modernize(S); if (!ROOMS[S.room]) { S.room = 'seis'; S.at = null; } if (!S.rest || !ROOMS[S.rest.room]) S.rest = { room: 'seis', id: 'r_seis' }; if (!S.at || !(S.at.side || S.at.obj || S.at.door)) { S.room = S.rest.room; S.at = { obj: S.rest.id }; } if (!WEAPON[S.gun]) S.gun = 'revolver'; if (typeof S.seen !== 'object' || !S.seen) S.seen = {}; if (typeof S.heard !== 'object' || !S.heard) S.heard = {}; if (typeof S.log !== 'object' || Array.isArray(S.log)) S.log = null; /* sin registro: se apunta todo en silencio */ if (typeof S.read !== 'object' || !S.read) S.read = {}; if (typeof S.track !== 'string') S.track = 'historia'; return S;
  },
  // Partidas de la versión 004: los cofres que ya no existen se convierten en plata para que nadie se lleve el doble ni se quede sin nada
  modernize(S) {
    if (S.relics) return; S.relics = 1; let pay = 0; const keep = id => RELICS[id] || !id.startsWith('c_'); for (const k of Object.keys(S.flags)) { const [w, id] = k.split(':'); if (id && ['vida', 'petaca', 'ojo', 'pieza'].includes(w) && (!keep(id) || (RELICS[id] && !Rooms.parse(ROOMS[RELICS[id]].obj).some(o => o[1] === id && o[4] === w)))) { delete S.flags[k]; pay += 60; if (RELICS[id]) S.flags[w === 'pieza' ? 'ojo:' + id : k] = true; } else if (k.startsWith('c_') && !RELICS[k]) delete S.flags[k]; }
    for (const b of ['cuervo', 'horror', 'ventura']) if (S.flags['jefe_' + b]) S.flags['pieza:jefe_' + b] = true; if (Object.values(S.seen).length > 1 && pay) { S.silver += pay; S.moved = pay; }
  },
  wipe(n) { try { localStorage.removeItem(this.key(n)); } catch {} Cloud.gone(n); },
  clock(dt, mode) { if (mode !== 'play') return; this.S.time += dt; Cielo.tick(dt); if (Trial.on) Trial.clock(dt); },
  // Porcentaje: salas, relicarios, papeles, encargos, jefes y objetos
  percent(S = this.S) {
    let n = 0, all = 0; const F = S.flags; for (const r of Object.values(ROOMS)) { all++; if (S.seen[r.id]) n++; for (const o of Rooms.parse(r.obj)) { if (o[0] === 'chest' || o[0] === 'item' || o[0] === 'spot') { all++; if (F[o[1]]) n++; } else if (o[0] === 'doc') { all++; if (S.docs.includes(o[1])) n++; } } if (r.boss) { all += 3; if (F['jefe_' + r.boss.id]) n += 3; } } for (const m of MISSIONS) { all += 2; if (F['m_' + m.id]) n += 2; } return Math.round(n / all * 100);
  },
};
// El árbol de los tres sombreros: tres pistoleros, de uno en uno
Camp.duel = () => { const r = Camp.room; Game.fighting = true; Camp.seal(true); Camp.amb = { id: 'q_duelo', n: 0, wait: 0.6, waves: ['pistolero 72 13 difunto1', 'pistolero 70 13 difunto2', 'pistolero 81 10 difunto3'], done: () => { Camp.give('pieza', 'duelo'); Game.toast('El árbol se queda sin sombreros', 'Había una pieza de armero en el último'); } }; Game.banner('Uno a uno', 'Sin testigos'); };
