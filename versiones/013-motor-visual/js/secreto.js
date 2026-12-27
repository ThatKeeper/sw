// LA PUERTA DE ATRÁS. Modo de pruebas: se abre tecleando seis seises en la portada y, desde entonces, con F2 en cualquier momento.
// Trabaja siempre en la ranura «pruebas»: si entras con una partida de verdad, sigue sobre una copia y la original no se toca.
const Secret = {
  KEY: 'seis-tumbas-secreto', open: false, tab: 'jugador', typed: '', speed: 1, ammo: false, eye: false, fly: false, still: false, boxes: false, info: false, solids: false, bright: false, find: '', fps: 60,
  TABS: { jugador: 'Jugador', viajar: 'Viajar', dar: 'Dar', enemigos: 'Enemigos', historia: 'Historia', sonido: 'Sonido', ver: 'Ver', oleadas: 'Oleadas' },
  get on() { try { return !!localStorage.getItem(this.KEY); } catch { return this.mem; } },
  key(e) {
    if (Game.mode === 'title' && !e.repeat) { this.typed = (this.typed + (/^(Digit|Numpad)\d$/.test(e.code) ? e.code.slice(-1) : '-')).slice(-6); if (this.typed === '666666') { this.typed = ''; this.mem = true; try { localStorage.setItem(this.KEY, '1'); } catch {} Sfx.init(); Sfx.play('bell'); Sfx.play('ojo'); this.show(); return true; } }
    if (e.code === 'F2' && this.on) { if (!e.repeat) this.open ? this.hide() : this.show(); return true; }
    if (this.open && e.code === 'Escape') { this.hide(); return true; } return false;
  },
  show() {
    if (Game.mode === 'talk' || Game.mode === 'fin' || Game.mode === 'dead') return; if (Game.mode === 'title') { Sfx.init(); const S = Camp.read('pruebas'); Camp.start('pruebas', S); if (Game.mode === 'talk') { Talk.close(true); } }
    if (Game.camp && Camp.slot !== 'pruebas') { Camp.save(); Camp.slot = 'pruebas'; Camp.save(); this.note = 'Trabajas sobre una copia. Tu partida se queda como estaba.'; }
    if (Camp.trans && !Camp.trans.out) Camp.trans = null; this.open = true; Game.setMode('debug'); this.render();
  },
  hide() { this.open = false; this.note = ''; Game.setMode('play'); },
  // --- Ganchos del juego ---
  step(dt) { // antes de cada paso de simulación
    const p = Game.player; if (this.ammo) for (const g of Object.values(p.guns)) if (g.state === 'closed' && g.loaded < 1) g.refill(); if (this.eye) Eye.v = Eye.max;
    if (this.fly) { const v = (Input.held('ShiftLeft') ? 620 : 260) * dt; p.x += ((Input.held('KeyD') ? 1 : 0) - (Input.held('KeyA') ? 1 : 0)) * v; p.y += ((Input.held('KeyS') ? 1 : 0) - (Input.held('KeyW', 'Space') ? 1 : 0)) * v; p.vx = p.vy = 0; p.inv = 0.2; this.fx = p.x; this.fy = p.y; }
  },
  after() { const p = Game.player; if (this.fly && Math.abs(p.x - this.fx) < 60 && Math.abs(p.y - this.fy) < 60) { p.x = this.fx; p.y = this.fy; p.vx = p.vy = 0; } },
  draw(g, cam, w, h, dt) {
    this.fps += (1 / Math.max(0.001, dt) - this.fps) * 0.05; const bx = (x, y, bw, bh, c) => { x = Math.round((x - bw / 2) * A - cam.x); y = Math.round((y - bh) * A - cam.y); bw *= A; bh *= A; R(g, x, y, bw, 1, c); R(g, x, y + bh, bw, 1, c); R(g, x, y, 1, bh, c); R(g, x + bw, y, 1, bh, c); };
    if (this.solids) { g.globalAlpha = 0.35; const c0 = Math.max(0, Math.floor(cam.x / A / T)), c1 = Math.min(MW - 1, Math.ceil((cam.x + w) / A / T)), r0 = Math.max(0, Math.floor(cam.y / A / T)), r1 = Math.min(MH - 1, Math.ceil((cam.y + h) / A / T)); for (let c = c0; c <= c1; c++) for (let r = r0; r <= r1; r++) { const t = World.at(c, r); if (t !== AIR) R(g, c * T * A - cam.x, r * T * A - cam.y, T * A - 1, t === PLAT ? 6 : T * A - 1, SOLID[t] ? '#4aa3ff' : t === PLAT ? '#7dff9a' : t === SPIKE || t === OOZE ? '#ff4040' : '#ffb93e'); } g.globalAlpha = 1; }
    if (this.boxes) { const p = Game.player; bx(p.x, p.y, 14, p.h, '#7dff9a'); for (const e of Game.enemies) bx(e.x, e.y, e.w, e.h, e.asleep || e.under ? '#888888' : '#ff5050'); for (const b of Game.shots) bx(b.x, b.y + 3, 6, 6, b.mine ? '#7dff9a' : '#ffb93e'); for (const o of World.objs || []) bx(o.x, o.y, 20, 24, '#c48bff'); }
    if (this.info) { const p = Game.player, L = [`${Math.round(this.fps)} fps  x${this.speed}`, `${Game.camp ? Camp.room.id : 'arena'}  ${Math.floor(p.x / T)},${Math.floor(p.y / T)}  v ${Math.round(p.vx)},${Math.round(p.vy)}`, `enemigos ${Game.enemies.length}  balas ${Game.shots.length}  almas ${Game.souls.length}`, `tema ${Assets.deck ? Assets.deck.key : Sfx.theme || 'ninguno'}${Assets.off ? '  (generado)' : ''}`, ...Game.enemies.slice(0, 5).map(e => `${e.kind} ${e.st} ${Math.ceil(e.hp)}`)]; g.font = '12px monospace'; g.textAlign = 'left'; g.textBaseline = 'top'; L.forEach((s, i) => { R(g, 8, h * 0.3 + i * 14, g.measureText(s).width + 6, 14, '#0b0608'); g.fillStyle = '#ffe27a'; g.fillText(s, 11, h * 0.3 + i * 14 + 1); }); }
  },
  // --- Panel ---
  btn(t, fn, on) { const b = el('button', on ? 'on' : '', t); b.onclick = () => { fn(); if (this.open) this.render(true); }; return b; },
  flag(k, t) { return this.btn(t + (this[k] ? ': sí' : ': no'), () => { this[k] = !this[k]; }, this[k]); },
  box(t, ...k) { return el('section', '', el('h3', '', t), el('div', 'grid', ...k)); },
  search(ph) { const i = el('input'); i.type = 'search'; i.placeholder = ph; i.value = this.find; i.setAttribute('aria-label', ph); i.oninput = () => { this.find = i.value; const q = i.value.toLowerCase(); $('dbgBody').querySelectorAll('[data-q]').forEach(b => { b.hidden = !b.dataset.q.includes(q); }); }; setTimeout(() => i.oninput(), 0); return i; },
  tagged(b, q) { b.dataset.q = q.toLowerCase(); return b; },
  render(keep) {
    const body = $('dbgBody'), y = keep ? body.scrollTop : 0; if (!keep) this.find = ''; $('dbgTabs').replaceChildren(...Object.entries(this.TABS).filter(([k]) => Game.camp || ['jugador', 'enemigos', 'sonido', 'ver', 'oleadas'].includes(k)).map(([k, n]) => { const b = el('button', k === this.tab ? 'on' : '', n); b.onclick = () => { this.tab = k; this.render(); }; return b; }));
    $('dbgNote').textContent = this.note || 'F2 o Esc: seguir jugando.'; body.replaceChildren(...this['t_' + this.tab]().filter(Boolean)); body.scrollTop = y;
  },
  note: '',
  t_jugador() {
    const p = Game.player, S = Camp.S, C = Game.camp; return [this.box('Trampas', this.btn('Invencible: ' + (Game.god ? 'sí' : 'no'), () => { Game.god = !Game.god; }, Game.god), this.flag('ammo', 'Munición infinita'), C && this.flag('eye', 'Ojo Muerto lleno'), this.flag('fly', 'Volar y atravesar')),
      this.box('Velocidad del mundo', ...[0.1, 0.25, 0.5, 1, 2, 4].map(v => this.btn('x' + v, () => { this.speed = v; }, this.speed === v))),
      this.box('Estado', this.btn('Curar del todo', () => { p.hp = p.maxHp; }), this.btn('Salud a 1', () => { p.hp = 1; }), this.btn('Matar al jugador', () => { this.hide(); Game.god = false; p.inv = 0; p.hurt(9999, p.x + 1); }), this.btn('Recargar las armas', () => { for (const g of Object.values(p.guns)) g.refill(); })),
      C && this.box('Bolsa', ...[100, 1000].map(n => this.btn(`+${n} de plata`, () => { S.silver += n; })), ...[50, 500].map(n => this.btn(`+${n} almas`, () => { S.souls += n; })), this.btn('Vaciar la bolsa', () => { S.silver = S.souls = 0; })),
      C && this.box('Partida de pruebas', ...[1, 2, 3].map(n => { const R0 = Camp.read(n), b = this.btn(`Copiar la ranura ${n}`, () => { Camp.start('pruebas', R0); this.again(); }); b.disabled = !R0; return b; }), this.btn('Empezar de cero', () => { Camp.start('pruebas', null); this.again(); }), this.btn('Guardar', () => Camp.save()))];
  },
  again() { if (Game.mode === 'talk') Talk.close(true); this.open = true; Game.setMode('debug'); },
  warp(id) { const r = ROOMS[id], e = Rooms.exits(r)[0], o = Rooms.parse(r.obj), rest = o.find(q => q[0] === 'rest'), door = o.find(q => q[0] === 'door'); Camp.trans = null; Game.fighting = false; Camp.load(id, rest ? { obj: rest[1] } : e ? { side: e.side, n: e.n } : door ? { door: door[1] } : { x: 80, y: 200 }); },
  t_viajar() {
    const go = r => this.tagged(this.btn(r.name, () => { this.warp(r.id); this.hide(); }, r.id === Camp.room.id), r.id + ' ' + r.name + (r.boss ? ' jefe' : '') + (r.town ? ' pueblo' : '')); const all = Object.values(ROOMS);
    return [this.search('Buscar sala, «jefe» o «pueblo»'), this.box('Jefes', ...all.filter(r => r.boss).map(r => this.tagged(this.btn(KINDS[r.boss.id].name, () => { delete Camp.S.flags['jefe_' + r.boss.id]; if (r.id === 'nave') for (const f of ['f_campana', 'f_nombre', 'f_hora', 'f_nave']) Camp.set(f); this.warp(r.id); this.hide(); }), 'jefe ' + r.boss.id + ' ' + r.name))), ...Object.keys(ZONES).map(z => this.box(ZONES[z], ...all.filter(r => r.zone === z).map(go)))];
  },
  t_dar() {
    const S = Camp.S, sync = () => { Camp.gear(); Game.player.gun.skill = Game.skills.hands ? 1 : 0; }, tog = (list, id, n) => this.btn(n, () => { const i = list.indexOf(id); if (i < 0) list.push(id); else list.splice(i, 1); sync(); }, list.includes(id)), item = (k, n) => this.btn(n, () => { if (S.flags[k]) { delete S.flags[k]; if (k.startsWith('w_')) { const g = k.slice(2); if (Game.player.gun.kind === g) Game.player.draw('revolver'); delete Game.player.guns[g]; } } else Camp.set(k); sync(); }, S.flags[k]);
    return [this.box('De golpe', this.btn('Todo al máximo', () => { for (const k in ITEMS) S.flags[k] = true; S.up = Object.keys(UPGRADES); S.mods = Object.keys(MODS); S.temple = TEMPLE.max; for (const d in PAGE_OF) if (!S.docs.includes(d)) S.docs.push(d); for (const c in RELICS) { const o = Rooms.parse(ROOMS[RELICS[c]].obj).find(q => q[1] === c); S.flags[c] = S.flags[o[4] + ':' + c] = true; } S.silver += 5000; S.souls += 2000; Camp.set('viaje'); sync(); Camp.refresh(); }), this.btn('Quitar mejoras y habilidades', () => { S.up = []; S.mods = []; S.temple = 0; sync(); })),
      this.box('Armas y objetos', ...Object.entries(ITEMS).map(([k, v]) => item(k, v.name))), this.box('Habilidades', ...Object.entries(UPGRADES).map(([k, u]) => tog(S.up, k, u.name))), this.box('Mejoras de arma', ...Object.entries(MODS).map(([k, m]) => tog(S.mods, k, m.name))),
      this.box('Expedientes', ...Object.entries(EXPEDIENTES).map(([k, E]) => this.btn(E.name, () => { const on = Exped.done(k); S.docs = S.docs.filter(d => PAGE_OF[d] !== k); if (!on) S.docs.push(...E.docs); }, Exped.done(k)))), this.box('Límites', ...[['vida', 'Herradura'], ['petaca', 'Petaca'], ['ojo', 'Moneda de párpado'], ['pieza', 'Pieza de armero']].map(([k, n]) => this.btn('+1 ' + n, () => { Camp.give(k, 'prueba' + Date.now()); })))];
  },
  spawn(kind, tag) { const p = Game.player; let x = p.x + p.face * 110; const e = new Enemy(kind, clamp(x, 24, WORLD_W - 24), p.y - 4, { alert: true, tag, elite: tag ? ELITES[tag].hp : 0, minion: !KINDS[kind].boss }); e.dir = -p.face; for (let i = 0; i < 40 && World.solidPx(e.x, e.y - 8); i++) e.x -= p.face * 6; Game.enemies.push(e); if (KINDS[kind].boss) { e.phase = 1; UI.boss(e, KINDS[kind].name, 'Prueba'); } },
  t_enemigos() {
    const kinds = Object.keys(KINDS), n = this.count || 1, put = k => { for (let i = 0; i < n; i++) this.spawn(k); }; return [this.box('Los que hay', this.flag('still', 'Quietos'), this.btn('Matar a todos', () => { for (const e of [...Game.enemies]) if (!e.dead && e.kind !== 'dummy') { e.asleep = e.under = false; e.up = e.lastHead = true; e.hp = 0; e.die({ dir: 1, blast: true }); } }), this.btn('Quitarlos', () => { Game.enemies = []; Hud.boss = null; }), Game.camp && this.btn('Rehacer la sala', () => { delete Camp.dead[Camp.room.id]; if (Camp.room.amb) delete Camp.S.flags[Camp.room.amb.id]; this.warp(Camp.room.id); })),
      this.box('De cuántos en cuántos', ...[1, 3, 6].map(k => this.btn('' + k, () => { this.count = k; }, n === k))), this.box('Poner delante', ...kinds.filter(k => !KINDS[k].boss).map(k => this.btn(k === 'dummy' ? 'Muñeco' : KINDS[k].name || k, () => put(k)))), this.box('Jefes sueltos (mejor en su sala: pestaña Viajar)', ...kinds.filter(k => KINDS[k].boss).map(k => this.btn(KINDS[k].name, () => this.spawn(k))))];
  },
  t_historia() {
    const S = Camp.S, F = S.flags, say = s => { this.open = false; Game.setMode('play'); Camp.said = Camp.said || { id: 'prueba' }; Camp.say(s); }, known = [...new Set([...Object.keys(F), ...MISSIONS.flatMap(m => m.steps.flatMap(s => s[2].split(/[|&!]/))), ...Object.values(ROOMS).filter(r => r.boss).map(r => 'jefe_' + r.boss.id), 'viaje', 'fin_alba', 'fin_vigilia'])].filter(f => f && f[0] !== '#').sort();
    return [this.box('Encargos: cumplir la etapa actual', ...MISSIONS.map(m => { const i = Missions.step(m), end = i >= m.steps.length; return this.btn(`${m.title}: ${i < 0 ? 'sin empezar' : end ? 'cumplido' : `${i + 1} de ${m.steps.length}`}`, () => this.push(m), end); })),
      this.box('Hablar con', ...Object.entries(NPC).map(([id, n]) => this.btn(n.name.split(',')[0], () => { this.open = false; Game.setMode('play'); Folk.talk(id); }))), this.box('Escenas', ...Object.keys(SCRIPTS).map(k => this.btn(k, () => say(k)))),
      this.box('Mapa', this.btn('Descubrir todo', () => { for (const r in ROOMS) S.seen[r] = 1; for (const z in ZONES) F['mapa_' + z] = true; }), this.btn('Encender todos los descansos', () => { for (const r of Object.values(ROOMS)) for (const o of Rooms.parse(r.obj)) if (o[0] === 'rest') F['desc:' + r.id + ':' + o[1]] = true; Camp.set('viaje'); })), this.search('Buscar bandera'), this.box('Banderas', ...known.map(f => this.tagged(this.btn(f, () => { if (F[f]) { delete F[f]; Camp.dirty = true; } else Camp.set(f); }, F[f]), f)))];
  },
  push(m) { // cumple la condición más corta de la etapa en curso
    const i = Missions.step(m), one = q => { for (const f of q.split('|')[0].split('&')) { if (f[0] === '#') { const [k, n] = f.slice(1).split('>='); for (let j = Camp.count(k), z = 0; j < +n; j++) Camp.S.flags[k + (/\d$/.test(k) ? '' : 'z') + z++] = true; Camp.dirty = true; Missions.check(); } else if (f && f[0] !== '!') Camp.set(f); } }; if (i < 0) one(m.start); else if (i < m.steps.length) one(m.steps[i][2]);
  },
  t_sonido() {
    const play = k => { Sfx.init(); Sfx.quiet = false; Sfx.theme = k === 'oleadas' ? null : k; Sfx.step = 0; }; return [this.box('Origen', this.btn(Assets.off ? 'Ahora: generado por código' : 'Ahora: archivos de assets', () => { Assets.off = !Assets.off; Assets.hush(); Sprites.cache.clear(); Scenery.items = {}; Things.big = {}; Wheel.pics = null; }, !Assets.off), this.btn('Combate: ' + (this.hot ? 'sí' : 'no'), () => { this.hot = !this.hot; }, this.hot)),
      this.box('Música', ...['oleadas', ...Object.keys(THEMES)].map(k => this.btn(k, () => play(k), (Sfx.theme || 'oleadas') === k))), this.box('Personajes', ...Object.keys(VOCES).map(k => this.btn(k === 'me' ? 'el sexto' : k, () => this.sample(k)))),
      this.box('Enemigos', ...Object.keys(FOE_VOX).flatMap(k => ['alerta', 'ataque', 'dolor', 'muerte', 'calma'].map(v => this.btn(k + ' ' + v, () => Sfx.foe(k, v))))), this.box('Efectos', ...Sfx.names.map(k => this.btn(k, () => { Sfx.init(); Sfx.play(k, 1); })))];
  },
  sample(id) { const P = { ...VOZ_BASE, ...VOCES[id] }, t = 'O salíamos todos, o no salía ninguno. ¿Y tú quién eres?'; this.note = t; $('dbgNote').style.fontFamily = `"v-${P.font}", "IM Fell English", serif`; $('dbgNote').textContent = t; let i = 0, n = 0; clearInterval(this.voice); this.voice = setInterval(() => { while (i < t.length && !/[aeiouáéíóú]/i.test(t[i])) i++; if (i >= t.length) return clearInterval(this.voice); Sfx.talk(id, t[i++], 1 + Math.sin(n++ * 1.9) * P.sway); }, 95); },
  t_ver() { return [this.box('Encima del juego', this.flag('boxes', 'Cajas de colisión'), this.flag('solids', 'Terreno'), this.flag('info', 'Datos y fotogramas'), this.flag('bright', 'Sin penumbra'), this.btn('Interfaz: ' + (document.body.dataset.bare ? 'oculta' : 'visible'), () => { if (document.body.dataset.bare) delete document.body.dataset.bare; else document.body.dataset.bare = 1; })), this.box('Pantallas', ...(Game.camp ? [['mapa', 'Mapa'], ['diario', 'Cuaderno'], ['misiones', 'Encargos'], ['equipo', 'Alforja'], ['papeles', 'Expedientes'], ['almas', 'Las almas'], ['viaje', 'Viajar'], ['rest', 'Descanso']].map(([k, n]) => this.btn(n, () => { this.open = false; Menus.open(k); })) : []), ...(Game.camp ? [...Object.keys(SHOPS), 'armero'].map(k => this.btn('Tienda: ' + k, () => { this.open = false; Menus.shop(k); })) : []), this.btn('Portada', () => { this.open = false; Game.toTitle(); }))]; },
  t_oleadas() { return [this.box('Empezar en la oleada', ...[0, 1, 2, 3, 4, 5, 6, 8, 10, 15].map(n => this.btn(n ? '' + n : 'Práctica', () => { this.open = false; if (Game.camp) Camp.save(); Game.start(n); })))]; },
};
$('dbgClose').onclick = () => Secret.hide();
