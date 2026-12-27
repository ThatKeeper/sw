// MENÚS DE LA CAMPAÑA. Aquí está el marco común (abrir, cerrar, pestañas, teclado) y las pantallas de compra, aprendizaje, viaje y lectura.
// El cuaderno, los encargos, los expedientes y la alforja viven en js/ui/cuadernos.js; el mapa en js/ui/mapa.js; el descanso en js/ui/fogata.js.
const price = n => Math.round(n * (Exped.done('valle') ? 0.75 : 1)); // «El valle vendido»: rebaja en todas las tiendas
const Menus = {
  tab: null, ctx: null, sel: null, base: null, filter: {},
  TABS: [['mapa', 'Mapa', 'mapa', 'KeyM'], ['diario', 'Cuaderno', 'diario', 'KeyJ'], ['misiones', 'Encargos', 'encargo', 'KeyK'], ['papeles', 'Expedientes', 'carpeta', 'KeyN'], ['equipo', 'Alforja', 'alforja', 'KeyI']],
  SOUND: { mapa: 'uiMapa', diario: 'uiCuaderno', misiones: 'uiHoja', papeles: 'uiCarpeta', equipo: 'uiHebilla', rest: 'uiFuego', doc: 'uiHoja', shop: 'uiHebilla', almas: 'uiFuego', viaje: 'uiMapa' },
  open(tab, ctx) { this.ctx = ctx || null; this.sel = ctx && ctx.sel || null; this.kept = false; if (tab === 'rest') this.base = 'rest'; else if (Game.mode !== 'menu') this.base = null; if (Game.mode !== 'menu') Game.setMode('menu'); this.tab = tab; Sfx.play(this.SOUND[tab] || 'uiHoja'); this.render(); },
  close() {
    const c = this.ctx; if (this.tab === 'mesa') { if (Mesa.on) { Mesa.quit(); Sfx.play('uiAtras'); return this.render(); } } Sfx.play('uiAtras'); this.ctx = null; if (c && c.back) return this.open(c.back, { sel: c.sel }); if (this.base && this.tab !== this.base) return this.open(this.base); const rest = this.tab === 'rest'; this.base = null; Fogata.on = false; Game.setMode('play'); if (rest) Camp.go(Camp.room.id, { obj: Camp.S.rest.id });
  },
  // Teclado y mando: devuelve true si el menú o el diálogo se queda la tecla. e.code ya viene traducido a la acción
  key(e) {
    const c = e.code, m = Game.mode; if (!Game.camp) return false;
    if (m === 'talk') { const d = /^Digit([1-9])$/.exec(e.raw || c); if (d) { Talk.pick(+d[1] - 1); return true; } if (Talk.asking) { if (c === 'ArrowDown' || c === 'ArrowUp' || c === 'KeyS' || c === 'KeyW') { this.move(c === 'ArrowDown' || c === 'KeyS' ? 1 : -1, $('talkAsk')); return true; } if (c === 'KeyE') { document.activeElement?.click?.(); return true; } return false; } if (['KeyE', 'Space', 'Enter', 'Escape'].includes(c)) { if (!e.repeat || c === 'Escape') Talk.tap(); return true; } return false; }
    const t = c === 'Tab' ? 'mapa' : (this.TABS.find(k => k[3] === c) || [])[0], D = { ArrowDown: [0, 1], ArrowUp: [0, -1], ArrowRight: [1, 0], ArrowLeft: [-1, 0] }[c];
    if (m === 'play') { if (t && !Camp.trans && !Game.player.dead && !Eye.on) { this.open(t); return true; } return c === 'Tab'; }
    if (m === 'menu') {
      if (c === 'Escape' || (t && t === this.tab)) { if (!e.repeat) this.close(); return true; } if (D) { Nav.go(...D); return true; }
      if (this.std) { if (t && c !== 'Tab') { this.open(t); return true; } if (c === 'PageDown' || c === 'PageUp') { this.turn(c === 'PageDown' ? 1 : -1); return true; } }
    }
    return false;
  },
  get std() { return this.TABS.some(k => k[0] === this.tab); },
  turn(d) { const i = this.TABS.findIndex(k => k[0] === this.tab); this.open(this.TABS[(i + d + this.TABS.length) % this.TABS.length][0]); },
  move(d, root) { const b = [...root.querySelectorAll('button:not([hidden]):not(:disabled)')].filter(q => q.offsetParent); if (!b.length) return; const i = b.indexOf(document.activeElement); b[(i + d + b.length) % b.length].focus(); },
  title() { const t = this.tab, c = this.ctx || {}; return (this.TABS.find(k => k[0] === t) || [])[1] || { rest: 'Descanso', revancha: 'La revancha', otra: 'Otra vuelta', votos: 'Los votos', caras: 'Salas de maña', velada: 'La velada', muescas: 'Las muescas', mesa: 'La mesa del fondo', espera: 'Dormir un rato', almas: 'Las almas', viaje: 'Viajar', shop: SHOPS[c.shop] ? SHOPS[c.shop].name : 'Armero', doc: c.doc ? DOCS[c.doc][0] : '', found: c.it ? c.it.name : '' }[t] || ''; },
  render(keep) {
    const t = this.tab, body = $('menuBody'), was = keep && document.activeElement, id = was && (was.dataset.id || was.textContent), side = body.querySelector('.side'), y = [body.scrollTop, side ? side.scrollTop : 0]; $('menu').dataset.tab = t; Kit.mute = true;
    $('menuTabs').replaceChildren(...(this.std ? this.TABS.map(([k, n, ic, code]) => { const b = Kit.btn('tab', n, () => this.open(k), { icon: ic, tone: k === t ? 'bronce' : 'gris', on: k === t, snd: '' }); b.dataset.tab = k; b.append(Kit.kbd(code)); if (k === t) b.setAttribute('aria-current', 'page'); return b; }) : [])); this.badges();
    UI.paint('menuT', this.std ? '' : this.title(), 34, PAL.bone[4], PAL.sand[3]); $('menuPurse').replaceChildren(...(['doc', 'found', 'rest'].includes(t) ? [] : [Kit.stat('moneda', 'bronce', Camp.S.silver + ' de plata'), Kit.stat('alma', 'violeta', Camp.S.souls + ' almas'), Kit.stat('pieza', 'acero', `${Camp.pieces} ${Camp.pieces === 1 ? 'pieza' : 'piezas'}`)]));
    body.className = 'b-' + t; body.replaceChildren(...[(Books[t] ? Books[t]() : this['v_' + t]())].flat().filter(Boolean)); $('menuBack').querySelector('.lbl').textContent = { rest: 'Levantarse', doc: 'Guardar', found: 'Seguir' }[t] || (this.base && t !== this.base ? 'Volver al fuego' : this.ctx && this.ctx.back ? 'Volver' : 'Cerrar');
    let f = keep && [...body.querySelectorAll('button')].find(b => (b.dataset.id || b.textContent) === id); f = f || body.querySelector('[data-first]') || body.querySelector('button:not(:disabled):not(.k-pick)') || $('menuBack'); f.focus({ preventScroll: !(f.dataset.first || keep) }); if (f.dataset.first && !keep) f.scrollIntoView({ block: 'center' }); if (keep) { body.scrollTop = y[0]; const s = body.querySelector('.side'); if (s) s.scrollTop = y[1]; } Kit.mute = false;
    if (!keep) { const s = document.querySelector('#menu .sheet'); s.classList.remove('in'); void s.offsetWidth; s.classList.add('in'); }
  },
  badges() { for (const b of $('menuTabs').children) { const n = Chron.count(b.dataset.tab); let q = b.querySelector('.badge'); if (!n) { if (q) q.remove(); continue; } if (!q) b.append(q = el('b', 'badge')); q.textContent = n; } },
  doc(id) { this.open('doc', { doc: id }); }, found(it) { this.open('found', { it }); }, shop(id) { this.open('shop', { shop: id }); },

  // --- Leer y encontrar ---
  v_doc() { const id = this.ctx.doc, [t, z, ...ps] = DOCS[id], k = PAGE_OF[id], hand = /Bajo|Oración|Carta|Cruz|Observaciones|Papel|fondo/.test(t); return [el('div', 'letter ' + (hand ? 'hand' : 'typed'), Kit.stamp(ZONES[z], 'bronce'), el('h3', '', t), ...ps.map(p => el('p', '', p)), el('p', 'ref', `${EXPEDIENTES[k].name}. Papel ${EXPEDIENTES[k].docs.indexOf(id) + 1} de ${EXPEDIENTES[k].docs.length}`))]; },
  v_found() { const it = this.ctx.it; let pic; if (it.gun) { const [c, g] = mkCanvas(130, 64); for (let i = 0; i < 64; i += 4) L(g, 0, i, 130, i, 1, '#4d3120'); Wheel.gun(g, it.gun, true, 65, 36, false); pic = Kit.frame(c, 'gunpic'); } else { const k = Object.keys(ITEMS).find(q => ITEMS[q] === it); pic = Kit.frame(Materials.plate({ k_ficha: 'moneda', h_salto: 'bota', h_lazo: 'soga', h_mascara: 'gas', h_abismo: 'ojo', k_mina: 'llave', k_sello: 'sello', a_revolver: 'tambor', a_recortada: 'cartucho', a_carabina: 'bala', a_fusil: 'fuego' }[k] || 'objeto', 96, 72), 'plate'); } return [el('div', 'letter find', pic, el('p', '', it.gun ? Books.gunTxt(it.gun) : Keys.text(it.txt)), el('p', 'ref', 'Guardado en la alforja'))]; },

  // --- El descanso y lo que se hace en él ---
  v_rest() { return Fogata.view(); },
  v_almas() { // siete ramas de cuatro
    const S = Camp.S, ic = ['mano', 'bala', 'ojo', 'herradura', 'bota', 'cartucho', 'alma']; return [el('p', 'lead', 'Los tuyos saben cosas. Cada rama se aprende en orden.'), el('div', 'tree', ...BRANCHES.map((n, b) => { const list = Object.entries(UPGRADES).filter(([, u]) => u.b === b), got = list.filter(([id]) => Camp.up(id)).length; return el('div', 'branch', el('h3', '', Icons.el(ic[b], got === list.length ? 'bronce' : 'hueso'), n, el('small', '', `${got} de ${list.length}`)), ...list.map(([id, u], i) => { const own = Camp.up(id), lock = i > 0 && !Camp.up(list[i - 1][0]), poor = S.souls < u.cost, q = Kit.btn('skill', u.name, () => { S.souls -= u.cost; S.up.push(id); Camp.gear(); Camp.save(); Sfx.play('learn'); this.render(true); }, { sub: u.txt, note: own ? 'Aprendida' : lock ? 'Antes, la anterior' : u.cost + ' almas', off: own ? 'Ya la conoces' : lock ? 'Aprende antes la anterior' : poor ? `Te faltan ${u.cost - S.souls} almas` : '', snd: '' }); q.classList.add(own ? 'own' : lock ? 'lock' : poor ? 'poor' : 'can'); q.dataset.id = id; return q; })); }))];
  },
  v_viaje() {
    if (!Camp.has('viaje')) return [Kit.empty('Las velas no se hablan entre ellas. Todavía. Quizá cuando descanse de verdad alguno de los seis.')];
    const rows = []; for (const z in ZONES) { const L = []; for (const r of Object.values(ROOMS)) if (r.zone === z) for (const o of Rooms.parse(r.obj)) if (o[0] === 'rest' && Camp.one('desc:' + r.id + ':' + o[1])) L.push([r, o[1]]); if (L.length) rows.push({ head: ZONES[z] }, ...L.map(([r, id]) => ({ id: r.id + id, label: r.name, sub: r.id === Camp.room.id && id === Camp.S.rest.id ? 'Estás aquí' : '', icon: 'vela', tone: 'tinta', r, rest: id }))); }
    return [Kit.split(rows, { sel: Camp.room.id + Camp.S.rest.id, cls: 'trip', show: q => { const here = q.r.id === Camp.room.id && q.rest === Camp.S.rest.id; return [Kit.frame(Materials.view(q.r, 160, 96), 'land'), el('h3', '', q.r.name), el('p', 'ctx', here ? 'Es la vela que tienes delante.' : ZONES[q.r.zone]), Kit.btn('main', 'Viajar', () => { this.base = null; this.ctx = null; Fogata.on = false; Camp.travel(q.r.id, q.rest); }, { icon: 'viaje', off: here ? 'Ya estás aquí' : '', snd: 'uiFuego' })]; } })];
  },

  // --- Tiendas ---
  v_shop() {
    const S = Camp.S, id = this.ctx.shop, arm = id === 'armero', rows = [], put = (name, txt, cost, own, label, icon, tone, off, fn, key) => { const b = Kit.btn('ware', name, fn, { sub: txt, note: own ? label : cost, icon, tone, snd: '' }); b.classList.add('item'); if (own) b.classList.add('own'); else if (off) { b.classList.add('poor'); b.title = off; } b.disabled = own || !!off; if (off && !own) b.append(el('small', 'why', off)); b.dataset.id = key; return b; };
    if (arm) {
      for (const [k, m] of Object.entries(MODS)) if (Game.player.guns[m.gun]) { const own = S.mods.includes(k), c = price(m.cost); rows.push(put(m.name, WEAPON[m.gun].short + '. ' + m.txt, `1 pieza y ${c} de plata`, own, 'Montada', 'pieza', 'acero', Camp.pieces < 1 ? 'Falta una pieza de armero' : S.silver < c ? `Faltan ${c - S.silver} de plata` : '', () => { S.silver -= c; S.mods.push(k); Camp.gear(); Camp.save(); Sfx.play('peine'); this.render(true); }, k)); }
      const n = S.temple || 0, full = n >= TEMPLE.max, c = price(TEMPLE.cost(n)); rows.push(put('Temple', `Todas las armas: +3 % de daño. Llevas ${n} de ${TEMPLE.max}`, `${c} de plata`, full, 'Al máximo', 'fuego', 'bronce', S.silver < c ? `Faltan ${c - S.silver} de plata` : '', () => { S.silver -= c; S.temple = n + 1; Camp.save(); Sfx.play('peine'); this.render(true); }, 'temple'));
    } else for (const i of SHOPS[id].items.filter(i => Camp.has(i.when))) { const own = !i.more && Camp.one('tienda:' + i.id), c = price(i.cost), k = i.give.split(':')[0]; rows.push(put(i.name, i.txt, c + ' de plata', own, 'Vendido', { vida: 'herradura', petaca: 'petaca', ojo: 'ojo', pieza: 'pieza', almas: 'alma', flag: 'mapa', trago: 'petaca', solera: 'petaca' }[k] || 'objeto', { vida: 'rojo', ojo: 'violeta', almas: 'violeta', pieza: 'acero' }[k] || 'bronce', k === 'trago' && S.flasks >= Camp.maxFlasks ? 'La petaca está llena' : S.silver < c ? `Faltan ${c - S.silver} de plata` : '', () => { S.silver -= c; if (!i.more) S.flags['tienda:' + i.id] = true; const g = Camp.give(i.give, i.id); if (g[0]) UI.say(g[0]); Camp.save(); this.render(true); }, i.id)); }
    const who = arm ? (Talk.who === 'chispa' ? 'chispa' : 'quiroga') : { economato: 'ludovico' }[id] || id; return [el('div', 'counter', el('div', 'keeper', NPC[who] && Kit.photo(who, NPC[who].name.split(',')[0]), Exped.done('valle') && Kit.stamp('Rebaja de los Ortega', 'oliva')), el('div', 'list', ...rows))];
  },
  v_mapa() { return Chart.view(); },
};
