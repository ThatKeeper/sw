// LA CRÓNICA. Une lo que pasa en la partida con lo que cuentan el cuaderno, los expedientes, los encargos y el mapa.
// No hay una segunda copia de nada: todo se deduce de las banderas. Solo se guarda cuándo se supo cada cosa (S.log), qué se ha leído (S.read) y el encargo que se sigue (S.track).
const Chron = {
  one(t) { const S = Camp.S, k = t.slice(1); return t[0] === '@' ? !!S.seen[k] : t[0] === '~' ? S.heard[k] !== undefined : t[0] === '%' ? S.docs.includes(k) : Camp.one(t); },
  has(q) { return !q || q.split('|').some(a => a.split('&').every(b => b[0] === '!' ? !this.one(b.slice(1)) : this.one(b))); },
  // Se llama al guardar: apunta lo nuevo y lo anuncia una sola vez
  sync() {
    const S = Camp.S, quiet = !S.log, L = S.log || (S.log = {}), R0 = S.read || (S.read = {}), t = Math.round(S.time), fresh = [], add = (k, kind, name) => { if (L[k] !== undefined) return; L[k] = t; if (quiet) R0[k] = this.depth(k); else fresh.push([kind, name, k]); };
    for (const k in APUNTES) if (this.has(APUNTES[k][2])) add('d:' + k, 'diario', APUNTES[k][1]);
    for (const k in FICHAS) if (this.has(FICHAS[k][3])) add('f:' + k, 'papeles', FICHAS[k][1]);
    for (const m of MISSIONS) if (Missions.step(m) >= 0) add('m:' + m.id, 'misiones', m.title);
    if (!MISSIONS.some(m => m.id === S.track)) S.track = 'historia'; if (S.track !== 'historia' && Missions.done(MISSIONS.find(m => m.id === S.track))) S.track = 'historia';
    Acts.note(S.flags); if (fresh.length) UI.jot(fresh);
  },
  depth(k) { const [c, id] = k.split(':'); return c === 'f' ? this.notes(id).filter(n => n[2]).length : 1; },
  notes(id) { return FICHAS[id][4].map(n => [n[0], n[1], this.has(n[0])]); },
  isNew(k) { return Camp.S.log[k] !== undefined && (Camp.S.read[k] || 0) < this.depth(k); },
  seen(k) { if (Camp.S.log[k] !== undefined) Camp.S.read[k] = this.depth(k); },
  count(tab) { const p = { diario: 'd:', papeles: 'f:', misiones: 'm:' }[tab]; if (!p) return 0; let n = 0; for (const k in Camp.S.log) if (k.startsWith(p) && (p !== 'f:' || FICHAS[k.slice(2)]) && (p !== 'd:' || APUNTES[k.slice(2)]) && this.isNew(k)) n++; return n; },
  // Estado de una ficha: 0 desconocida, 1 descubierta, 2 investigada en parte, 3 completa
  state(id) { if (Camp.S.log['f:' + id] === undefined) return 0; const n = this.notes(id), k = n.filter(q => q[2]).length; return k === n.length ? 3 : k > 1 ? 2 : 1; },
  STATES: ['Desconocido', 'Descubierto', 'Investigado en parte', 'Completo'],
  // Cuándo: el calendario está parado, así que se cuenta desde la tumba
  when(k) { const t = Camp.S.log[k] || 0, h = Math.floor(t / 3600), m = Math.floor(t / 60) % 60; return t < 60 ? '7 de agosto, mediodía. Recién salido de la tumba' : `7 de agosto, mediodía. A ${h ? h + ' h ' : ''}${m} min de la tumba`; },
  mission(id) { return MISSIONS.find(m => m.id === id); }, get track() { return this.mission(Camp.S.track) || MISSIONS[0]; },
  status(m) { const i = Missions.step(m); return i < 0 ? 'oculto' : Missions.done(m) ? 'cumplido' : 'abierto'; },
  // Una relación lleva a otra página: 'lucia' es una ficha, 'm:pozo' un encargo
  link(id) { const m = id.startsWith('m:') && this.mission(id.slice(2)); if (m) return Missions.step(m) < 0 ? null : ['misiones', m.id, m.title, 'encargo']; return FICHAS[id] && this.state(id) ? ['papeles', id, FICHAS[id][1], CLASES[FICHAS[id][0]][1]] : null; },
};
