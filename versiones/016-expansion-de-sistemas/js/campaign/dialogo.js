// Diálogos: recorre un guion (lista de pasos) y lo muestra en #talk. La partida se detiene mientras tanto.
const Talk = {
  q: [], who: null, then: null, full: '', shown: 0, asking: null,
  open(script, then, who) {
    this.q = [...(typeof script === 'string' ? SCRIPTS[script] : script)]; this.then = then; this.who = who || null; this.asking = null; this.live = true;
    Game.setMode('talk'); this.next();
  },
  push(line) { this.q.unshift(line); },
  jump(id) { this.q = [...SCRIPTS[id]]; },
  next() {
    if (!this.live) return;
    while (this.q.length) {
      const s = this.q.shift(); if (typeof s === 'string') return this.show(s);
      if (s.who) this.who = s.who; else if (s.do) typeof s.do === 'function' ? s.do() : Camp.set(s.do); else if (s.give) { const g = Camp.give(s.give, 'dialogo_' + this.who); UI.say(g[0]); }
      else if (s.cine) { Cine.play(s.cine, () => { Game.setMode('talk'); this.next(); }); return; } else if (s.if !== undefined) this.q.unshift(...(Camp.has(s.if) ? s.then : s.else || [])); else if (s.shop) { this.close(false); return Menus.shop(s.shop); } else if (s.ask) return this.ask(s.ask);
      if (!this.live) return;
    }
    this.close(true);
  },
  close(back) { this.live = false; const t = this.then; this.then = null; if (back && Game.mode === 'talk') Game.setMode('play'); Camp.save(); if (t) t(); },
  show(s) {
    s = Keys.text(s); let who = NPC[this.who] && this.who !== 'sign' ? NPC[this.who].name : '', kind = 'npc'; const m = s.match(/^@(\w+)\|(.*)$/s); if (m) { who = NPC[m[1]].name; s = m[2]; }
    if (s[0] === '>') { who = 'Sexto'; kind = 'me'; s = s.slice(1); } else if (s[0] === '*') { who = this.who === 'sign' ? 'Letrero' : ''; kind = 'narr'; s = s.slice(1); }
    if (kind === 'npc' && !who) kind = 'narr'; this.full = s; this.shown = 0; const b = $('talk'); b.dataset.kind = kind; UI.paint('talkWho', who, 28, kind === 'me' ? PAL.crimson[4] : PAL.ember[3], kind === 'me' ? PAL.crimson[2] : PAL.sand[2]); $('talkWho').hidden = !who;
    $('talkAsk').replaceChildren(); $('talkText').textContent = ''; $('talkText').setAttribute('aria-label', s); $('talkMore').hidden = false; this.asking = null; this.portrait(kind === 'npc' ? this.who : kind === 'me' ? 'me' : null); Retrato.abre(kind, s); this.dress(kind === 'me' ? 'me' : kind === 'npc' ? (m ? m[1] : this.who) : null);
  },
  ask(list) {
    this.asking = list.filter(o => !o[2] || Camp.has(o[2])); $('talkMore').hidden = true; if (this.shown < this.full.length) { this.shown = this.full.length; $('talkText').textContent = this.full; }
    $('talkAsk').replaceChildren(...this.asking.map((o, i) => { const b = document.createElement('button'); b.className = 'k-link'; b.append(el('kbd', '', String(i + 1)), el('span', 'lbl', o[0])); b.onclick = () => this.pick(i); return b; })); $('talkAsk').firstChild.focus({ preventScroll: true });
  },
  pick(i) { const o = this.asking && this.asking[i]; if (!o) return; this.asking = null; Sfx.play('marca', i); $('talkAsk').replaceChildren(); const s = typeof o[1] === 'string' ? SCRIPTS[o[1]] : o[1]; this.q.unshift(...s); this.next(); },
  tap() { if (this.asking) return; if (this.shown < this.full.length) { this.shown = this.full.length; $('talkText').textContent = this.full; } else this.next(); },
  update(dt) { // letra a letra
    if (Game.mode !== 'talk' || this.shown >= this.full.length) return; const was = Math.floor(this.shown); this.shown = Math.min(this.full.length, this.shown + dt * this.hold(dt)); const n = Math.floor(this.shown); if (n === was) return;
    $('talkText').textContent = this.full.slice(0, n); this.speak(was, n);
  },
  // Voz y letra de quien habla: tono, ritmo, canto y tipografía salen de js/data/voces.js
  dress(id) { const P = this.P = id ? { ...VOZ_BASE, ...VOCES[id] } : { ...VOZ_BASE, cps: 62, mute: true }, t = $('talkText').style; this.id = id; t.fontFamily = Talk.plain || P.font === VOZ_BASE.font ? '' : `"v-${P.font}", "IM Fell English", Georgia, serif`; t.fontSize = Talk.plain || P.px === 1 ? '' : P.px + 'em'; this.beat = 0; this.wait = 0; },
  hold(dt) { if (this.wait > 0 && Talk.speed < 9) { this.wait -= dt; return 0; } return this.P.cps * Talk.speed; }, speed: 1, plain: false,
  speak(from, to) { // una sílaba por vocal; la frase sube en las preguntas, aprieta en los gritos y respira en las comas
    for (let i = from; i < to; i++) { const c = this.full[i], P = this.P; if (/[.!?…]/.test(c) && !/[.!?…]/.test(this.full[i + 1] || '')) this.wait = 0.16; else if (/[,;:]/.test(c)) this.wait = 0.08; if (P.mute) { if (/\S/.test(c) && i % 4 === 0) Sfx.play('pluma'); continue; }
      const now = performance.now(); if (now < (this.said || 0) || /[aeiouáéíóú]/i.test(this.full[i - 1] || '')) continue; const rest = this.full.slice(i), stop = rest.search(/[.!?…]/), mark = rest[stop], end = stop >= 0 && stop < 14 ? 1 - stop / 14 : 0;
      const bend = 1 + Math.sin(this.beat * 1.9 + this.full.length) * P.sway + (mark === '?' ? end * 0.24 : mark === '!' ? 0.09 : -end * 0.1); if (Sfx.talk(this.id, c, bend)) { this.beat++; this.said = now + 62; } }
  },
  portrait(id) {
    const c = $('talkFace'); c.hidden = !id; if (!id) return; if (c.dataset.id === id) return; c.dataset.id = id; c.width = 96; c.height = 96; const g = c.getContext('2d'); g.imageSmoothingEnabled = false; g.clearRect(0, 0, 96, 96);
    const spr = Folk.face(id); if (spr) g.drawImage(spr.c, spr.x, spr.y, 48, 48, 0, 0, 96, 96);
  },
};
const Folk = {
  // Lo que se dice por encima de la charla de siempre: ecos de otra vuelta y cosas del tiempo. No mueve los índices de lo ya oído
  extra(id, ask) { const F = Camp.S.flags; if (Otra.on && ECOS[id] && !F['eco_' + id] && !F.prologo) return ask || [...ECOS[id], { do: 'eco_' + id }]; const c = Cielo.line(id); if (c) return ask || c; return null; },
  // ¿Tiene algo nuevo que decir? La línea que diría ahora no es la última que se le oyó
  news(id) { if (this.extra(id, true)) return true; const n = NPC[id], i = n.say.findIndex(s => Camp.has(s[0])); return i >= 0 && Camp.S.heard[id] !== i && !NPC[id].mute; },
  talk(id) { if (id === 'perro') Logros.did('perro'); const x = this.extra(id); if (x) return Talk.open(x, null, id); const n = NPC[id], i = n.say.findIndex(s => Camp.has(s[0])), e = n.say[i]; Camp.S.heard[id] = i; if (id === 'nela' || id === 'nino') Sfx.play('soul', 2); Talk.open(e ? e[1] : ['...'], null, id); },
  bet() { // cartas con el tahúr
    if (Camp.S.silver < 20) return Talk.push('Con eso no se juega. Con eso se come.'); const a = 1 + Math.random() * 12 | 0, b = 1 + Math.random() * 12 | 0, name = n => ['as', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve', 'diez', 'jota', 'reina', 'rey'][n];
    Camp.S.silver += a > b ? 20 : a < b ? -20 : 0; Sfx.play(a > b ? 'moneda' : 'papel'); Talk.push(`*Tú sacas un ${name(a)}. Silvestre saca un ${name(b)}. ` + (a > b ? 'Ganas 20 de plata.' : a < b ? 'Pierdes 20 de plata.' : 'Empate. Nadie se fía de nadie.'));
  },
  face(id) {
    if (id === 'me') return { c: Sprites.get('hidle0,0', 1, g => Hero.draw(g, { a: 'idle', f: 0, sway: 0 })), x: 80, y: 58 };
    if (id === 'cuervo') return { c: Sprites.get('cuervoidle0,0', 1, g => Beasts.cuervo(g, 'idle', 0, 0)), x: 78, y: 58 };
    if (KINDS[id] && id !== 'coyote') { const [k, fn, o] = Beasts.frame({ kind: id, x: 0, vx: 0, ground: true, st: 'move', stun: 0, anim: 0, t: 0, dir: 1 }, 0), c = Sprites.get(k, 1, fn, o); return { c, x: c.ox - 24, y: c.oy - ({ custodio: 156, ventura: 142, ruelas: 84, luna: 88, prieto: 76, grillo: 66, rosaura: 80, jonas: 82, falsario: 70, traidor: 76, horror: 118 }[id] || 110) }; }
    const n = NPC[id]; if (!n || id === 'sign') return null; const y = n.look.dog ? 104 : n.look.child ? 80 : 60; return { c: this.sprite(id, 0, 1), x: 78, y };
  },
  sprite(id, f, dir) { const k = NPC[id].look; return Sprites.get('n' + id + f, dir, g => Gente.draw(g, k, f)); },
};
const Finale = { // decisión final, epílogo y créditos
  run(id) { Talk.live = false; Camp.set(id); Camp.set('f_final'); Logros.did('final', id); Sfx.play('bell'); Camp.save(); Cine.play(id === 'fin_alba' ? 'alba' : 'vigilia', () => this.show(id)); },
  // El epílogo recuerda lo que se hizo: cada línea sale solo si pasó
  show(id) {
    Game.setMode('fin'); const alba = id === 'fin_alba', S = Camp.S, F = S.flags, h = Math.floor(S.time / 3600), m = Math.floor(S.time / 60) % 60, q = f => Camp.has(f);
    const t = alba ? ['El agua tardó cuatro horas en llegar arriba. Los hornos se fueron apagando uno a uno, como cuando se cierra una casa.', 'A las seis no sonó el silbato. En Última Agua la gente salió a la calle a ver qué pasaba, y lo que pasaba era que se hacía de noche.', q('m_nombres') ? 'En Campo Candil, Brígida leyó las chapas una a una. A cada nombre, alguien del Turno se sentaba en el suelo y no volvía a levantarse.' : 'El Turno se fue sentando donde le pilló. Nadie supo decir los nombres. Alguien tendría que haberlos apuntado.']
      : ['No pasó nada. Ésa era la idea.', 'A las seis sonó el silbato y el Turno fichó la entrada. Faltaba uno en la lista, y lo apuntaste tú, a lápiz: «Seis. Presente».', q('m_nombres') ? 'Brígida sigue leyendo las chapas cada noche. A veces, desde abajo, una voz contesta «aquí».' : 'Abajo siguen picando. Con el tiempo se distingue quién es quién por el golpe.'];
    if (q('jefe_traidor')) t.push('En el escondite quedan seis vasos en la mesa. Ninguno boca abajo.'); else if (q('m_pacto')) t.push('Los cinco están juntos, y hay sitio al lado. Lo has medido.');
    if (F.salcedo_libre) t.push('Nacho Salcedo abrió una fonda en el norte. Pone un plato de más, por si vuelve alguien.'); if (F.cuadernos_dados) t.push('Octavio Reuel no ha vuelto a escribir un número de sujeto. Escribe nombres.'); if (F.tren_sale) t.push('El 12:06 salió a su hora con tres plazas libres. Es la primera vez que va ligero.');
    if (F.cain_libre) t.push('Caín Pike cruzó la Linde con dos caballos. Uno iba sin jinete, por si acaso.'); if (F.m_dibujos) t.push('Nela te hizo un retrato para que lo llevaras encima. Tiene cara. Le preguntaste de quién era y dijo que tuya, que ya iba siendo hora.');
    t.push(alba ? 'Tú cruzaste la Linde Roja hacia el este con la veta apagándose por dentro. No sabes cuántos días son. Sabes hacia dónde anda ella, y que lleva un reloj de menos.' : 'Cada domingo subes a la Linde Roja y miras hacia el este. Tienes veta y tienes tiempo. Lo que no tienes es un día en que acabe.');
    t.push(alba ? 'En la Posta del Bermejo, Coyote encontró un papel clavado con una espina. Letra de catorce años: «Si pregunta uno de sombrero, que voy a Santa Rita. Que no corra.»' : 'Un domingo hay algo en la piedra sola: un dibujo. Un hombre de sombrero, por fin con cara. Detrás pone: «¿Sales tú o entro yo?»');
    $('finText').replaceChildren(...t.map((s, i) => { const p = document.createElement('p'); p.textContent = s; p.style.animationDelay = 0.8 + i * 2.4 + 's'; return p; })); UI.paint('finT', alba ? 'Amanecer' : 'Vigilia', 54, alba ? PAL.ember[3] : PAL.crimson[4], alba ? PAL.ember[1] : PAL.crimson[2]);
    $('finStats').textContent = `Tiempo: ${h} h ${m} min. Completado: ${Camp.percent()} %. Muertes: ${S.deaths}.` + (q('jefe_traidor') ? '' : q('verdad_entera') ? ' Hay seis vasos en el escondite. Alguien ha vuelto a la mesa.' : ' Quedan papeles por leer y una mesa por visitar.'); Camp.save(); Sfx.theme = alba ? 'alba' : 'pueblo';
  },
  end() { Game.setMode('play'); Render.skyFor(Camp.room.biome); Camp.go('ultima', { obj: 'r_ultima' }); },
};
