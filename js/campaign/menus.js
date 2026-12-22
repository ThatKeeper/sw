// Menús de la campaña: mapa, diario, equipo, habilidades, armero, tiendas, descanso y ranuras de partida.
// Todos comparten el panel #menu: pestañas arriba, contenido a la izquierda y ficha a la derecha.
const el = (tag, cls, ...kids) => { const e = document.createElement(tag); if (cls) e.className = cls; e.append(...kids.filter(k => k !== null && k !== undefined && k !== false)); return e; };
const price = n => Math.round(n * (Exped.done('valle') ? 0.75 : 1)); // «El valle vendido»: rebaja en todas las tiendas
const Menus = {
  tab: null, ctx: null,
  TABS: [['mapa', 'Mapa'], ['diario', 'Diario'], ['equipo', 'Equipo'], ['papeles', 'Expedientes']],
  open(tab, ctx) { this.ctx = ctx || null; if (Game.mode !== 'menu') Game.setMode('menu'); this.tab = tab; this.render(); },
  close() { Sfx.play('papel'); const c = this.ctx; this.ctx = null; if (c && c.back) return this.open(c.back); if (this.tab === 'rest' || this.fromRest) { this.fromRest = false; Game.setMode('play'); Camp.go(Camp.room.id, { obj: Camp.S.rest.id }); return; } Game.setMode('play'); },
  // Teclado: devuelve true si el menú o el diálogo se queda la tecla
  key(e) {
    const c = e.code, m = Game.mode; if (!Game.camp) return false;
    if (m === 'talk') { if (/^Digit[1-9]$/.test(c)) { Talk.pick(+c[5] - 1); return true; } if (Talk.asking) { if (c === 'ArrowDown' || c === 'ArrowUp' || c === 'KeyS' || c === 'KeyW') { this.move(c === 'ArrowDown' || c === 'KeyS' ? 1 : -1, $('talkAsk')); return true; } if (c === 'KeyE') { document.activeElement?.click?.(); return true; } return false; } if (['KeyE', 'Space', 'Enter', 'Escape'].includes(c)) { if (!e.repeat || c === 'Escape') Talk.tap(); return true; } return false; }
    if (m === 'play') { const t = { KeyM: 'mapa', Tab: 'mapa', KeyJ: 'diario', KeyI: 'equipo' }[c]; if (t && !Camp.trans && !Game.player.dead && !Eye.on) { Sfx.play('papel'); this.open(t); return true; } return c === 'Tab'; }
    if (m === 'menu') { if (c === 'Escape' || (c === 'KeyM' && this.tab === 'mapa') || (c === 'KeyJ' && this.tab === 'diario') || (c === 'KeyI' && this.tab === 'equipo') || (c === 'Tab' && this.tab === 'mapa')) { if (!e.repeat) this.close(); return true; } if (['ArrowDown', 'ArrowUp', 'ArrowRight', 'ArrowLeft'].includes(c)) { this.move(c === 'ArrowDown' || c === 'ArrowRight' ? 1 : -1, $('menu')); return true; } return false; }
    if (m === 'fin') { return false; } return false;
  },
  move(d, root) { const b = [...root.querySelectorAll('button:not([hidden]):not(:disabled)')]; if (!b.length) return; const i = b.indexOf(document.activeElement); b[(i + d + b.length) % b.length].focus(); },
  render() {
    const t = this.tab, body = $('menuBody'), tabs = $('menuTabs'), std = this.TABS.some(k => k[0] === t); tabs.replaceChildren(...(std ? this.TABS.map(([k, n]) => { const b = el('button', k === t ? 'on' : '', n); b.onclick = () => { Sfx.play('papel'); this.open(k); }; return b; }) : []));
    UI.paint('menuT', { mapa: 'Mapa', diario: 'Diario', equipo: 'Equipo', papeles: 'Expedientes', rest: 'Descanso', almas: 'Las almas', viaje: 'Viajar', shop: this.ctx && SHOPS[this.ctx.shop] ? SHOPS[this.ctx.shop].name : 'Armero', doc: this.ctx && this.ctx.doc ? DOCS[this.ctx.doc][0] : '', found: this.ctx && this.ctx.it ? this.ctx.it.name : '' }[t] || '', 38, PAL.bone[4], PAL.sand[3]);
    $('menuPurse').textContent = t === 'doc' || t === 'found' ? '' : `${Camp.S.silver} de plata   ${Camp.S.souls} almas   ${Camp.pieces} ${Camp.pieces === 1 ? 'pieza' : 'piezas'}`; body.className = 'b-' + t; body.replaceChildren(...this['v_' + t]()); $('menuBack').textContent = { rest: 'Levantarse', doc: 'Guardar', found: 'Seguir' }[t] || (this.ctx && this.ctx.back ? 'Volver' : 'Cerrar');
    const f = body.querySelector('button:not(:disabled)'); (f && t !== 'mapa' ? f : $('menuBack')).focus({ preventScroll: true });
  },
  doc(id) { this.open('doc', { doc: id }); }, found(it) { this.open('found', { it }); }, shop(id) { this.open('shop', { shop: id }); },

  // --- Vistas ---
  v_doc() { const [, z, ...ps] = DOCS[this.ctx.doc]; return [el('div', 'paper', ...ps.map(p => el('p', '', p)), el('p', 'dim', ZONES[z]))]; },
  v_found() { return [el('div', 'paper', el('p', '', this.ctx.it.txt))]; },
  v_diario() {
    const act = [], done = []; for (const m of MISSIONS) { const i = Missions.step(m); if (i < 0) continue; const fin = Missions.done(m); (fin ? done : act).push(el('article', 'quest' + (m.main ? ' main' : '') + (fin ? ' fin' : ''), el('h3', '', m.title), el('p', '', fin ? 'Cumplido.' : Missions.text(m)), el('p', 'dim', (m.main ? 'Historia' : 'De: ' + m.from) + (!fin && m.steps[i] && m.steps[i][1] ? '. Marcado en el mapa.' : '')))); }
    return [el('div', 'col', ...act), el('div', 'col', el('h3', '', `Cumplidos: ${done.length} de ${MISSIONS.length}`), ...done)];
  },
  v_papeles() { // seis expedientes: cada uno dice qué falta, por dónde buscar y para qué sirve
    const S = Camp.S, rel = Object.entries(RELICS), left = z => rel.filter(([c, r]) => ROOMS[r].zone === z && !S.flags[c]).length; return [el('div', 'files', ...Object.entries(EXPEDIENTES).map(([k, E]) => { const n = Exped.got(k), fin = Exped.done(k); return el('article', 'quest' + (fin ? ' main' : ''), el('h3', '', E.name), el('div', 'pages', ...E.docs.map((d, i) => { const has = S.docs.includes(d), room = ROOMS[DOC_ROOM[d]], b = el('button', has ? 'has' : '', has ? DOCS[d][0] : S.seen[room.id] ? 'Falta. Está en ' + room.name : 'Falta. En ' + ZONES[room.zone]); b.disabled = !has; b.onclick = () => this.open('doc', { doc: d, back: 'papeles' }); return b; })), el('p', fin ? '' : 'dim', fin ? E.end : `${n} de ${E.docs.length} páginas`), el('p', fin ? 'perk' : 'dim', `${E.perk}: ${E.txt}`)); })), el('p', 'dim', 'Relicarios por abrir: ' + Object.keys(ZONES).map(z => `${ZONES[z]}, ${left(z)}`).join('. ') + '.')];
  },
  v_equipo() {
    const p = Game.player, S = Camp.S, W = WEAPON_ORDER.map((k, i) => { const own = p.guns[k], w = WEAPON[k]; return el('article', 'quest' + (own ? '' : ' fin'), el('h3', '', own ? `${i + 1}. ${w.name}` : `${i + 1}. Sin encontrar`), own && el('p', '', (ITEMS['w_' + k] || { txt: 'Seis cámaras. R abre y cierra el tambor, E expulsa, clic derecho carga. Atrápala en la franja dorada y la bala entra fina.' }).txt), own && el('p', 'dim', `Daño ${w.live}${w.pellets > 1 ? ' por posta' : ''}, fina ${w.fine}. ` + (S.mods.filter(m => MODS[m].gun === k).map(m => MODS[m].name).join(', ') || 'Sin mejoras montadas'))); });
    const things = Object.entries(ITEMS).filter(([k, v]) => !v.gun && Camp.has(k)).map(([, v]) => el('article', 'quest', el('h3', '', v.name), el('p', '', v.txt)));
    const h = Math.floor(S.time / 3600), m = Math.floor(S.time / 60) % 60; return [el('div', 'col', ...W), el('div', 'col', ...things, el('p', 'dim', `Herraduras ${Camp.count('vida:')}. Petacas ${Camp.count('petaca:')}. Monedas de párpado ${Camp.count('ojo:')}.`), el('p', 'dim', `Habilidades ${S.up.length} de ${Object.keys(UPGRADES).length}. Tiempo ${h} h ${m} min. Completado ${Camp.percent()} %.`))];
  },
  v_rest() {
    const go = (t, n, main) => { const b = el('button', main ? 'main' : '', n); b.onclick = () => { Sfx.play('papel'); this.fromRest = true; this.open(t, { back: 'rest' }); }; return b; };
    return [el('div', 'col center', el('p', '', 'La vela aguanta mientras la miras. Las heridas se cierran, la petaca se llena y la partida queda guardada. Ahí fuera, los muertos vuelven a levantarse.'), go('almas', 'Escuchar a las almas', true), go('viaje', 'Viajar a otro descanso'), go('mapa', 'Mirar el mapa'))];
  },
  v_almas() { // siete ramas de tres
    const S = Camp.S, cols = BRANCHES.map((n, b) => { const list = Object.entries(UPGRADES).filter(([, u]) => u.b === b); return el('div', 'branch', el('h3', '', n), ...list.map(([id, u], i) => { const own = Camp.up(id), lock = i > 0 && !Camp.up(list[i - 1][0]), poor = S.souls < u.cost, btn = el('button', own ? 'own' : '', el('b', '', u.name), el('small', '', u.txt), el('i', '', own ? 'Aprendida' : lock ? 'Antes, la anterior' : u.cost + ' almas')); btn.disabled = own || lock || poor; btn.onclick = () => { S.souls -= u.cost; S.up.push(id); Camp.gear(); Camp.save(); Sfx.play('learn'); this.render(); }; return btn; })); });
    return [el('div', 'tree', ...cols)];
  },
  v_viaje() {
    if (!Camp.has('viaje')) return [el('div', 'col center', el('p', '', 'Las velas no se hablan entre ellas. Todavía. Quizá cuando descanse de verdad alguno de los seis.'))];
    const spots = []; for (const r of Object.values(ROOMS)) for (const o of Rooms.parse(r.obj)) if (o[0] === 'rest' && Camp.one('desc:' + r.id + ':' + o[1])) spots.push([r, o[1]]); return [el('div', 'list wide', ...spots.map(([r, id]) => { const here = r.id === Camp.room.id && id === Camp.S.rest.id, b = el('button', 'row', r.name, el('small', '', here ? 'Estás aquí' : ZONES[r.zone])); b.disabled = here; b.onclick = () => { this.fromRest = false; this.ctx = null; Camp.travel(r.id, id); }; return b; }))];
  },
  v_shop() {
    const S = Camp.S, id = this.ctx.shop; let rows;
    if (id === 'armero') { rows = Object.entries(MODS).filter(([, m]) => Game.player.guns[m.gun]).map(([k, m]) => { const own = S.mods.includes(k), b = el('button', 'item' + (own ? ' own' : ''), el('b', '', m.name), el('small', '', WEAPON[m.gun].name + '. ' + m.txt), el('i', '', own ? 'Montada' : `1 pieza y ${price(m.cost)} de plata`)); b.disabled = own || Camp.pieces < 1 || S.silver < price(m.cost); b.onclick = () => { S.silver -= price(m.cost); S.mods.push(k); Camp.gear(); Camp.save(); Sfx.play('peine'); this.render(); }; return b; });
      const n = S.temple || 0, full = n >= TEMPLE.max, cost = price(TEMPLE.cost(n)), t = el('button', 'item' + (full ? ' own' : ''), el('b', '', 'Temple'), el('small', '', `Todas las armas: +3 % de daño. Llevas ${n} de ${TEMPLE.max}`), el('i', '', full ? 'Al máximo' : `${cost} de plata`));
      t.disabled = full || S.silver < cost; t.onclick = () => { S.silver -= cost; S.temple = n + 1; Camp.save(); Sfx.play('peine'); this.render(); }; rows.push(t);
    }
    else rows = SHOPS[id].items.filter(i => Camp.has(i.when)).map(i => { const own = !i.more && Camp.one('tienda:' + i.id), b = el('button', 'item' + (own ? ' own' : ''), el('b', '', i.name), el('small', '', i.txt), el('i', '', own ? 'Vendido' : price(i.cost) + ' de plata')); b.disabled = own || S.silver < price(i.cost); b.onclick = () => { S.silver -= price(i.cost); if (!i.more) Camp.S.flags['tienda:' + i.id] = true; const g = Camp.give(i.give, i.id); if (g[0]) UI.say(g[0]); Camp.save(); this.render(); }; return b; });
    return [el('div', 'list wide', ...rows)];
  },
  v_mapa() {
    const c = document.createElement('canvas'); c.id = 'mapa'; this.drawMap(c); const g = Missions.goals(), here = Camp.room; let zones = Object.keys(ZONES).map(z => { const all = Object.values(ROOMS).filter(r => r.zone === z), n = all.filter(r => Camp.S.seen[r.id]).length; return el('span', '', el('b', 'z-' + z), `${ZONES[z]}: ${n} de ${all.length} salas`); });
    const key = [['descanso', 'Descanso'], ['pueblo', 'Asentamiento'], ['jefe', 'Jefe'], ['meta', 'Historia'], ['encargo', 'Encargo'], ['cierre', 'Paso cerrado'], ['futuro', 'Región futura']]; return [el('div', 'mapbox', c), el('div', 'legend', el('b', '', here.name), ...zones, ...key.map(([k, n]) => { const q = document.createElement('canvas'); q.width = q.height = 18; this.icon(q.getContext('2d'), k, 9, 9); return el('span', '', q, n); }), el('span', 'dim', MISSIONS.length && Missions.text(MISSIONS[0])))];
  },
  icon(g, k, x, y) {
    const I = PAL.ink, B = PAL.bone; if (k === 'descanso') { R(g, x - 2, y - 2, 4, 7, B[3]); R(g, x - 1, y - 6, 2, 4, PAL.ember[3]); } else if (k === 'pueblo') { P(g, B[3], [x - 6, y, x, y - 6, x + 6, y]); R(g, x - 5, y, 10, 5, B[3]); R(g, x - 1, y + 1, 2, 4, I); } else if (k === 'jefe') { D(g, x, y - 1, 5, PAL.crimson[4]); R(g, x - 3, y - 2, 2, 2, I); R(g, x + 1, y - 2, 2, 2, I); R(g, x - 2, y + 3, 4, 3, PAL.crimson[4]); }
    else if (k === 'meta') { D(g, x, y, 6, I); star(g, PAL.ember[3], x, y, 3, 8, 5, 1, -1.57); } else if (k === 'encargo') { D(g, x, y, 5, I); D(g, x, y, 3.5, PAL.violet[4]); } else if (k === 'cierre') { R(g, x - 4, y - 1, 8, 6, PAL.crimson[3]); O(g, x, y - 2, 3, PAL.crimson[3], Math.PI, TAU, 2); } else if (k === 'futuro') { L(g, x - 4, y - 4, x + 4, y + 4, 2, PAL.steel[3]); L(g, x + 4, y - 4, x - 4, y + 4, 2, PAL.steel[3]); }
  },
  drawMap(c) { // cada celda del mundo mide lo mismo que en la cuadrícula de salas
    const cw = 25, chh = 24, all = Object.values(ROOMS).filter(r => !r.inside), y0 = -2, w = 40 * cw + 24, h = 18 * chh + 34; c.width = w; c.height = h; const g = c.getContext('2d'), S = Camp.S, X = v => 12 + v * cw, Y = v => 16 + (v - y0) * chh; R(g, 0, 0, w, h, '#120b0a'); const rr = seeded(9); for (let i = 0; i < 900; i++) R(g, rr() * w, rr() * h, 1 + rr() * 5, 1, rr() < 0.5 ? '#1b100d' : '#0d0807');
    const Z = { polvo: ['#6d4d37', '#92693a'], entranas: ['#371b49', '#633079'], consagrada: ['#2d3f45', '#5f756f'] }, goals = Missions.goals(), known = r => S.seen[r.id] || Camp.has('mapa_' + r.zone);
    for (const r of all) { const k = known(r), seen = S.seen[r.id]; if (!k) { const near = Rooms.exits(r).some(e => { const a = Rooms.across(r, e); return a && S.seen[a.room.id]; }); if (!near) continue; } const x = X(r.x) + 2, y = Y(r.y) + 2, W = r.w * cw - 4, H = r.h * chh - 4; if (seen) { R(g, x - 1, y - 1, W + 2, H + 2, r.town ? PAL.ember[2] : Z[r.zone][1]); R(g, x, y, W, H, Z[r.zone][0]); for (let i = 2; i < W; i += 5) R(g, x + i, y + H - 3, 2, 1, Z[r.zone][1]); } else { for (let i = 0; i < W; i += 6) { R(g, x + i, y, 3, 1, Z[r.zone][1]); R(g, x + i, y + H - 1, 3, 1, Z[r.zone][1]); } for (let i = 0; i < H; i += 6) { R(g, x, y + i, 1, 3, Z[r.zone][1]); R(g, x + W - 1, y + i, 1, 3, Z[r.zone][1]); } } }
    for (const r of all) if (S.seen[r.id]) for (const e of Rooms.exits(r)) { const a = Rooms.across(r, e); if (!a) continue; const v = e.side === 'L' || e.side === 'R', px = v ? X(r.x + (e.side === 'L' ? 0 : r.w)) - 3 : X(r.x + e.n) + cw / 2 - 3, py = v ? Y(r.y + e.n) + chh / 2 - 2 : Y(r.y + (e.side === 'U' ? 0 : r.h)) - 3; R(g, px, py, 6, 6, S.seen[a.room.id] ? Z[r.zone][1] : PAL.ember[3]); }
    for (const r of all) {
      const seen = S.seen[r.id], cx = X(r.x + r.w / 2), cy = Y(r.y + r.h / 2); let icons = [], obj = Rooms.parse(r.obj); if (seen) { if (r.future) icons.push('futuro'); if (r.town) icons.push('pueblo'); if (obj.some(o => o[0] === 'rest')) icons.push('descanso'); if (r.boss && !Camp.has('jefe_' + r.boss.id)) icons.push('jefe'); if (Rooms.parse(r.ops).some(o => o[0] === 'G' && !Camp.has(o[1]) && !o[1].startsWith('futuro') && !o[1].startsWith('amb')) || (Rooms.parse(r.ops).some(o => (o[0] === 'K' || o[0] === 'Z') && !Camp.has('roto:' + r.id + ':' + o[1] + '_' + o[2])))) icons.push('cierre'); }
      if (goals[r.id] !== undefined) icons.push(goals[r.id] ? 'meta' : 'encargo'); icons.forEach((k, i) => { const n = Math.max(1, Math.floor((r.w * cw - 4) / 15)), row = Math.floor(i / n), col = i % n, inRow = Math.min(n, icons.length - row * n); this.icon(g, k, cx + (col - (inRow - 1) / 2) * 15, cy + (row - (Math.ceil(icons.length / n) - 1) / 2) * 14); });
    }
    const r = Camp.room, p = Game.player; let hx, hy; if (r.inside) { const o = all.find(q => Rooms.parse(q.obj).some(d => d[0] === 'door' && d[1] === r.id)), d = Rooms.parse(o.obj).find(d => d[1] === r.id); hx = X(o.x + d[2] / CW); hy = Y(o.y + d[3] / CH); } else { hx = X(r.x + (r.arena ? p.x / T / 76 * 2 : p.x / T / CW)); hy = Y(r.y + (r.arena ? 0.75 : p.y / T / CH)); } P(g, PAL.ink, [hx - 8, hy - 15, hx + 8, hy - 15, hx, hy + 1]); P(g, PAL.crimson[4], [hx - 5, hy - 13, hx + 5, hy - 13, hx, hy - 3]); R(g, hx - 1, hy - 11, 2, 3, '#fff'); c.setAttribute('role', 'img'); c.setAttribute('aria-label', 'Mapa. Estás en ' + r.name);
  },

  // --- Portada: tres ranuras ---
  slots() {
    const box = $('slots'); box.replaceChildren(...[1, 2, 3].map(n => { const S = Camp.read(n), b = el('button', 'slot', el('b', '', S ? ROOMS[S.room].name : 'Partida nueva'), el('small', '', S ? `${Math.floor(S.time / 3600)} h ${Math.floor(S.time / 60) % 60} min, ${Camp.percent(S)} %` : `Ranura ${n}`)); b.id = 'slot' + n; b.onclick = () => { Sfx.init(); Camp.start(n, S); }; const x = el('button', 'del', 'Borrar'); x.hidden = !S; x.setAttribute('aria-label', 'Borrar la partida de la ranura ' + n); x.onclick = () => { if (x.dataset.sure) { Camp.wipe(n); this.slots(); $('slot' + n).focus(); } else { x.dataset.sure = 1; x.textContent = '¿Seguro?'; setTimeout(() => { delete x.dataset.sure; x.textContent = 'Borrar'; }, 2500); } }; return el('div', 'slotrow', b, x); })); if (Secret.on) { const S = Camp.read('pruebas'), b = el('button', 'slot', el('b', '', 'Partida de pruebas'), el('small', '', S ? ROOMS[S.room].name : 'Con F2 se abre el panel')); b.onclick = () => { Sfx.init(); Camp.start('pruebas', S); }; box.append(el('div', 'slotrow', b)); }
  },
};
