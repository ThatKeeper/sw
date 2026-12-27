// ANÁLISIS: lee todos los .js, resuelve nombres, y deduce de qué tipo es cada expresión mirando el programa entero.
// La emisión (emite.js) usa esos tipos para elegir la operación nativa de GDScript siempre que es segura.
const fs = require('fs'), path = require('path'), acorn = require('acorn');
const K = { INT: 1, FLT: 2, STR: 4, BOOL: 8, NUL: 16, ARR: 32, DICT: 64, OBJ: 128, FN: 256, MAP: 512, SET: 1024, RE: 2048, ANY: 4096, CLS: 8192 };
K.NUM = K.INT | K.FLT;
const NONE = { m: 0 };
const T = (m, x = {}) => ({ m, ...x });
const INT = T(1), FLT = T(2), STR = T(4), BOOL = T(8), NUL = T(16), ANY = T(4096);
const same = (a, b, d = 0) => { if (a === b) return true; if (!a || !b) return false; if (a.m !== b.m) return false; if ((a.c ? a.c.size : 0) !== (b.c ? b.c.size : 0) || (a.f ? a.f.size : 0) !== (b.f ? b.f.size : 0) || (a.v ? a.v.size : 0) !== (b.v ? b.v.size : 0) || (a.s ? a.s.size : -1) !== (b.s ? b.s.size : -1)) return false; if (d > 3) return true; if (!a.e !== !b.e || a.e && !same(a.e, b.e, d + 1)) return false; if (!a.k !== !b.k || a.k && !same(a.k, b.k, d + 1)) return false; return true; };
const uni = (a, b) => { if (!a) return b; if (!b) return a; if (!a.size) return b; let all = true; for (const x of b) if (!a.has(x)) { all = false; break; } return all ? a : new Set([...a, ...b]); };
const join = (a, b, d = 0) => { if (!a || !a.m) return b || NONE; if (!b || !b.m || a === b) return a; if (same(a, b) && (!b.s || uni(a.s, b.s) === a.s) && (!b.c || uni(a.c, b.c) === a.c) && (!b.f || uni(a.f, b.f) === a.f) && (!b.v || uni(a.v, b.v) === a.v)) return a; const r = { m: a.m | b.m }; const c = uni(a.c, b.c), f = uni(a.f, b.f), v = uni(a.v, b.v); if (c) r.c = c; if (f) r.f = f; if (v) r.v = v; if (r.m & K.DICT) { const q = !(a.m & K.DICT) ? b.s : !(b.m & K.DICT) ? a.s : a.s && b.s ? uni(a.s, b.s) : null; if (q) r.s = q; } if ((a.e || b.e) && d < 4) r.e = join(a.e, b.e, d + 1); if ((a.k || b.k) && d < 4) r.k = join(a.k, b.k, d + 1); return r; };
const arr = e => T(K.ARR, e && e.m ? { e } : {}), obj = c => T(K.OBJ, { c: new Set([c]) }), cls = c => T(K.CLS, { v: new Set([c]) });
const only = (t, m) => t.m !== 0 && (t.m & ~m) === 0, may = (t, m) => (t.m & m) !== 0;

module.exports = { K, T, INT, FLT, STR, BOOL, NUL, ANY, NONE, join, arr, obj, cls, only, may };

const hondo = (t, d = 0) => !!t && d < 5 && (may(t, K.ANY) || hondo(t.e, d + 1));
class Mundo {
  constructor(cfg) { this.cfg = cfg; this.files = []; this.glob = new Map(); this.S = new Map(); this.dirty = false; this.cl = new Map(); this.warn = []; }
  slot(k) { return this.cfg.fija[k] || this.S.get(k) || NONE; }
  put(k, t) { if (!t || !t.m) return; if (k[0] === 'o') { const i = k.indexOf('.'), x = +k.slice(1, i); let S = (this.camp ||= new Map()).get(x); if (!S) this.camp.set(x, S = new Set()); S.add(k.slice(i + 1)); } const a = this.S.get(k), b = a ? join(a, t) : t; if (b !== a) { if (this.mira && this.mira.has(k) && (!a || a.m !== b.m)) console.log('  ', k, a ? a.m : 0, '->', b.m, this.round, this.F.f, this.now && this.F.src.slice(this.now.start, this.now.start + 200).replace(/\n/g, ' ')); if (this.traza && hondo(b) && !(a && hondo(a))) (this.orig ||= []).push([k, this.F.f, this.now && this.F.src.slice(this.now.start, this.now.start + 140).replace(/\n/g, ' '), this.round]); this.S.set(k, b); if (!a || !same(a, b)) this.dirty = true; } }
  load(root, list) {
    for (const f of list) {
      const src = fs.readFileSync(path.join(root, f), 'utf8'), com = [], ast = acorn.parse(src, { ecmaVersion: 2024, onComment: (b, text, s, e) => com.push({ text, s, e, b }) });
      const W0 = this.caben || (this.caben = {}); (function anda(n) { if (!n || typeof n !== 'object') return; if (Array.isArray(n)) return n.forEach(anda); if (n.type === 'Property' && n.value && /Function/.test(n.value.type)) { const k = n.key.name || n.key.value, c = n.value.params.some(p => p.type === 'RestElement') ? 99 : n.value.params.length; W0[k] = Math.min(W0[k] ?? 99, c); } for (const k in n) if (k !== 'type' && k !== 'b' && k !== 't') anda(n[k]); })(ast); // cuántos argumentos caben en cada función guardada con ese nombre
      this.files.push({ f, src, ast, com, mod: this.cfg.mod(f) });
    }
    for (const F of this.files) this.tops(F);
    for (const F of this.files) this.scan(F);
  }
  // Nombres globales: qué es cada uno y en qué script va
  tops(F) {
    for (const n of F.ast.body) {
      if (n.type === 'VariableDeclaration') for (const d of n.declarations) {
        const ids = d.id.type === 'Identifier' ? [d.id] : d.id.elements || []; for (const id of ids) if (id) {
          const g = { name: id.name, file: F, node: d, kind: 'val', mut: n.kind === 'let' }; const it = d.init;
          if (it && d.id.type === 'Identifier') { if (it.type === 'ArrowFunctionExpression' || it.type === 'FunctionExpression') { g.kind = 'fn'; g.fn = it; it.named = id.name; } else if (it.type === 'ObjectExpression' && !this.cfg.datos.has(id.name) && (this.cfg.clases.has(id.name) || it.properties.some(p => p.type === 'Property' && (p.kind !== 'init' || p.method || /Function/.test(p.value.type))))) { g.kind = 'sing'; this.sing(g, it); } }
          this.glob.set(id.name, g);
        }
      }
      else if (n.type === 'FunctionDeclaration') { this.glob.set(n.id.name, { name: n.id.name, file: F, node: n, kind: 'fn', fn: n }); n.named = n.id.name; }
      else if (n.type === 'ClassDeclaration') { const g = { name: n.id.name, file: F, node: n, kind: 'class' }; this.glob.set(g.name, g); const C = { name: g.name, sing: false, sup: n.superClass && n.superClass.name, M: new Map(), P: new Map(), G: new Map(), St: new Map(), g, patches: [] }; this.cl.set(g.name, C); for (const m of n.body.body) { const nm = m.key.name; if (m.type === 'PropertyDefinition') { C.P.set(nm, m.value); continue; } if (m.kind === 'constructor') { C.ctor = m.value; m.value.owner = C; m.value.isCtor = true; } else if (m.kind === 'get' || m.kind === 'set') { const q = C.G.get(nm) || {}; q[m.kind] = m.value; m.value.owner = C; m.value.gs = m.kind; C.G.set(nm, q); } else { C.M.set(nm, m.value); m.value.owner = C; m.value.named = nm; if (m.static) m.value.stat = true; } } }
      else if (n.type === 'ExpressionStatement') this.patch(F, n);
    }
  }
  sing(g, it) {
    it.sing = g.name;
    const C = { name: g.name, sing: true, M: new Map(), P: new Map(), G: new Map(), g, patches: [] }; this.cl.set(g.name, C);
    for (const p of it.properties) { if (p.type !== 'Property') { this.warn.push('spread en ' + g.name); continue; } const nm = p.key.name ?? String(p.key.value); if (p.kind === 'get' || p.kind === 'set') { const q = C.G.get(nm) || {}; q[p.kind] = p.value; p.value.owner = C; p.value.gs = p.kind; q.prop = p; C.G.set(nm, q); } else if (/Function/.test(p.value.type)) { C.M.set(nm, p.value); p.value.owner = C; p.value.named = nm; p.value.prop = p; } else C.P.set(nm, p); }
  }
  // Object.assign(X, { métodos }), X.f = función y Enemy.prototype
  patch(F, n) {
    const e = n.expression; if (e.type === 'CallExpression' && e.callee.type === 'MemberExpression' && e.callee.object.name === 'Object' && e.callee.property.name === 'assign' && e.arguments.length === 2 && e.arguments[1].type === 'ObjectExpression') {
      let t = e.arguments[0], proto = false; if (t.type === 'MemberExpression' && t.property.name === 'prototype') { proto = true; t = t.object; } if (t.type !== 'Identifier') return; const C = this.cl.get(t.name); if (!C || !proto && !C.sing) return; n.patched = true;
      for (const p of e.arguments[1].properties) { const nm = p.key.name ?? String(p.key.value); if (p.kind === 'get') { const q = C.G.get(nm) || {}; q.get = p.value; p.value.owner = C; p.value.gs = 'get'; q.prop = p; C.G.set(nm, q); continue; } if (/Function/.test(p.value.type)) { if (C.M.has(nm)) this.warn.push(`${C.name}.${nm} se redefine en ${F.f}`); C.M.set(nm, p.value); p.value.owner = C; p.value.named = nm; p.value.prop = p; p.value.de = F; if (proto) p.value.proto = true; } else { C.P.set(nm, p); p.de = F; } }
    } else if (e.type === 'AssignmentExpression' && e.operator === '=' && e.left.type === 'MemberExpression' && !e.left.computed && e.left.object.type === 'Identifier' && /Function/.test(e.right.type)) {
      const C = this.cl.get(e.left.object.name), nm = e.left.property.name; if (!C || !C.sing) return; if (C.M.has(nm)) { this.warn.push(`${C.name}.${nm} se redefine en ${F.f}`); } C.M.set(nm, e.right); e.right.owner = C; e.right.named = nm; e.right.de = F; e.right.prop = n; n.patched = true;
    }
  }
  // --- Ámbitos ---
  scan(F) {
    const W = this; const decl = (sc, id, kind, node) => { const b = { name: id.name, kind, node, fn: sc.fn, sets: 0, cap: false, id: ++W.nb, refs: [] }; sc.v.set(id.name, b); id.b = b; return b; }; W.nb ||= 0;
    const pat = (sc, p, kind, node) => { if (!p) return; if (p.type === 'Identifier') decl(sc, p, kind, node); else if (p.type === 'ArrayPattern') p.elements.forEach(x => pat(sc, x, kind, node)); else if (p.type === 'ObjectPattern') p.properties.forEach(x => pat(sc, x.type === 'RestElement' ? x : x.value, kind, node)); else if (p.type === 'AssignmentPattern') pat(sc, p.left, kind, node); else if (p.type === 'RestElement') pat(sc, p.argument, kind, node); };
    const find = (sc, nm) => { for (let s = sc; s; s = s.up) if (s.v.has(nm)) return s.v.get(nm); return null; };
    const hoist = (sc, body) => { for (const s of body) { if (s.type === 'VariableDeclaration') for (const d of s.declarations) { if (sc.top) { if (!sc.topBlock) continue; } pat(sc, d.id, s.kind, d); } else if (s.type === 'FunctionDeclaration' && !(sc.top && !sc.topBlock)) { const b = decl(sc, s.id, 'fn', s); b.fnode = s; } } };
    const go = (n, sc) => {
      if (!n) return; if (Array.isArray(n)) { n.forEach(x => go(x, sc)); return; }
      switch (n.type) {
        case 'Identifier': { const b = find(sc, n.name); if (b) { n.b = b; b.refs.push(n); if (b.fn !== sc.fn) { b.cap = true; if (b.node && n.start < b.node.end && b.kind !== 'param') b.early = true; if (b.fnode && n.start >= b.fnode.start && n.start < b.fnode.end) b.early = true; if (b.fnode && n.start < b.fnode.start) b.early = true; } } else n.glob = true; return; }
        case 'FunctionDeclaration': case 'FunctionExpression': case 'ArrowFunctionExpression': {
          n.up = sc.fn; n.arrow = n.type === 'ArrowFunctionExpression'; n.argc = 0; const s = { v: new Map(), up: sc, fn: n }; n.file = F; n.params.forEach(p => pat(s, p, 'param', p)); const defs = p => { if (p.type === 'AssignmentPattern') { go(p.right, s); defs(p.left); } else if (p.type === 'ArrayPattern') p.elements.forEach(x => x && defs(x)); else if (p.type === 'ObjectPattern') p.properties.forEach(x => { if (x.type === 'Property') { if (x.computed) go(x.key, s); defs(x.value); } }); }; n.params.forEach(defs);
          if (n.body.type === 'BlockStatement') { const s2 = { v: new Map(), up: s, fn: n }; hoist(s2, n.body.body); go(n.body.body, s2); } else go(n.body, s); return;
        }
        case 'ClassDeclaration': for (const m of n.body.body) if (m.value) go(m.value, sc); return;
        case 'BlockStatement': { const s = { v: new Map(), up: sc, fn: sc.fn, top: sc.top, topBlock: true }; hoist(s, n.body); go(n.body, s); return; }
        case 'ForStatement': case 'ForOfStatement': case 'ForInStatement': { const s = { v: new Map(), up: sc, fn: sc.fn, top: sc.top, topBlock: true }; const d = n.type === 'ForStatement' ? n.init : n.left; if (d && d.type === 'VariableDeclaration') { d.declarations.forEach(x => { pat(s, x.id, d.kind, n.type === 'ForStatement' ? x : null); }); d.declarations.forEach(x => { go(x.init, s); defp(x.id, s); }); } else go(d, s); if (n.type === 'ForStatement') { go(n.test, s); go(n.update, s); } else go(n.right, sc); go(n.body, s); return; }
        case 'SwitchStatement': { go(n.discriminant, sc); const s = { v: new Map(), up: sc, fn: sc.fn, top: sc.top, topBlock: true }; n.cases.forEach(c => hoist(s, c.consequent)); n.cases.forEach(c => { go(c.test, s); go(c.consequent, s); }); return; }
        case 'VariableDeclaration': n.declarations.forEach(d => { go(d.init, sc); defp(d.id, sc); }); return;
        case 'CatchClause': { const s = { v: new Map(), up: sc, fn: sc.fn, top: sc.top, topBlock: true }; if (n.param) pat(s, n.param, 'let', n); go(n.body, s); return; }
        case 'MemberExpression': go(n.object, sc); if (n.computed) go(n.property, sc); return;
        case 'Property': if (n.computed) go(n.key, sc); go(n.value, sc); return;
        case 'AssignmentExpression': go(n.right, sc); go(n.left, sc); { const L = p => { if (!p) return; if (p.type === 'Identifier' && p.b) p.b.sets++; else if (p.type === 'ArrayPattern') p.elements.forEach(L); else if (p.type === 'ObjectPattern') p.properties.forEach(x => L(x.value || x.argument)); else if (p.type === 'AssignmentPattern') L(p.left); }; L(n.left); } return;
        case 'UpdateExpression': go(n.argument, sc); if (n.argument.b) n.argument.b.sets++; return;
        case 'Literal': case 'ThisExpression': case 'TemplateElement': case 'Super': return;
      }
      for (const k in n) { if (k === 'type' || k === 'b' || k === 'up' || k === 'file' || k === 'owner' || k === 'prop' || k === 'de') continue; const v = n[k]; if (v && typeof v === 'object' && (Array.isArray(v) ? v[0] && v.some(x => x && x.type) : v.type)) go(v, sc); }
    };
    const defp = (p, sc) => { if (!p) return; if (p.type === 'AssignmentPattern') { go(p.right, sc); defp(p.left, sc); } else if (p.type === 'ArrayPattern') p.elements.forEach(x => defp(x, sc)); else if (p.type === 'ObjectPattern') p.properties.forEach(x => { if (x.type === 'Property') { if (x.computed) go(x.key, sc); defp(x.value, sc); } }); };
    const s = { v: new Map(), up: null, fn: null, top: true }; for (const x of F.ast.body) go(x, s);
  }
  resolve(n, d = 0) { // literal del que sale una expresión: CFG.player.run, o P.run con const P = CFG.player
    if (d > 6) return null; if (n.type === 'Identifier') { if (n.b) return n.b.kind === 'const' && n.b.node && n.b.node.type === 'VariableDeclarator' && n.b.node.id.type === 'Identifier' && n.b.node.init && /Identifier|MemberExpression/.test(n.b.node.init.type) ? this.resolve(n.b.node.init, d + 1) : null; const g = this.glob.get(n.name); return g && g.kind === 'val' && g.node.init && !g.mut && g.node.id.type === 'Identifier' ? g.node.init : null; }
    if (n.type === 'MemberExpression' && !n.computed) { const o = this.resolve(n.object, d + 1); if (o && o.type === 'ObjectExpression') { const p = o.properties.find(p => p.key && !p.computed && p.kind === 'init' && (p.key.name ?? String(p.key.value)) === n.property.name); return p ? p.value : null; } } return null;
  }
  lit(v) { return v.lid ||= (this.nl = (this.nl || 0) + 1); }
  sit(id) { return (this.sits ||= new Map()).get(id) || (this.sits.set(id, new Set([id])), this.sits.get(id)); }
  campos(x) { return [...((this.camp ||= new Map()).get(x) || [])]; }
  // --- Tipos ---
  infer(max = 14) { for (let i = 0; i < max; i++) { this.dirty = false; this.round = i; for (const F of this.files) { this.F = F; for (const n of F.ast.body) this.st(n, null); } if (!this.dirty) return i; } return max; }
  bt(b, t) { this.put('b' + b.id, t); }
  gt(name) { const g = this.glob.get(name); if (this.cfg.mano[name]) return this.cfg.mano[name]; if (!g) return null; if (g.kind === 'sing') return cls(name); if (g.kind === 'class') return T(K.CLS, { v: new Set(['new ' + name]) }); if (g.kind === 'fn') return T(K.FN, { f: new Set([g.fn]) }); return this.slot('g.' + name); }
  member(cn, nm) { for (let C = this.cl.get(cn); C; C = C.sup && this.cl.get(C.sup)) { if (C.M.has(nm)) return { C, fn: C.M.get(nm) }; if (C.G.has(nm)) return { C, g: C.G.get(nm) }; } return null; }
  ps(cn, nm) { let C = this.cl.get(cn); while (C && C.sup && this.cl.get(C.sup)) { C = this.cl.get(C.sup); } return (C ? C.name : cn) + '.' + nm; } // las propiedades viven en la clase base
  read(o, nm, n) { // tipo de o.nm
    let r = NONE; if (may(o, K.CLS)) for (const c of o.v) { const cn = c.replace('new ', ''); const h = this.cfg.manoProp && this.cfg.manoProp(cn, nm); if (h) { r = join(r, h); continue; } const m = this.member(cn, nm); if (m && m.fn) r = join(r, T(K.FN, { f: new Set([m.fn]) })); else if (m && m.g) r = join(r, m.g.get ? this.slot(this.rk(m.g.get)) : ANY); else if (nm === 'prototype') r = join(r, T(K.CLS, { v: new Set(['new ' + cn]) })); else { this.lee(cn, nm); r = join(r, this.slot(this.ps(cn, nm))); } }
    if (may(o, K.OBJ)) for (const cn of o.c || []) { const h = this.cfg.manoProp && this.cfg.manoProp(cn, nm); if (h) { r = join(r, h); continue; } const m = this.member(cn, nm); if (m && m.fn) r = join(r, T(K.FN, { f: new Set([m.fn]) })); else if (m && m.g) r = join(r, m.g.get ? this.slot(this.rk(m.g.get)) : ANY); else { this.lee(cn, nm); r = join(r, this.slot(this.ps(cn, nm))); } }
    if (may(o, K.DICT)) { if (o.s) { let hay = false; for (const x of o.s) { const q = this.S.get('o' + x + '.' + nm); if (q) { r = join(r, q); hay = true; } else r = join(r, NUL); } } else r = join(r, this.slot('*.' + nm)); } if (may(o, K.ANY)) r = join(r, ANY); if (nm === 'length' && may(o, K.ARR | K.STR | K.FN)) r = join(r, INT); if (nm === 'size' && may(o, K.MAP | K.SET)) r = join(r, INT); return r;
  }
  lee(cn, nm) { let C = this.cl.get(cn); while (C && C.sup && this.cl.get(C.sup)) C = this.cl.get(C.sup); if (C) (C.decl ||= new Set()).add(nm); }
  write(o, nm, t) { if (may(o, K.CLS)) for (const c of o.v) this.put(this.ps(c.replace('new ', ''), nm), t); if (may(o, K.OBJ)) for (const c of o.c || []) this.put(this.ps(c, nm), t); if (may(o, K.DICT)) { this.put('*.' + nm, t); if (o.s) for (const x of o.s) this.put('o' + x + '.' + nm, t); } if (may(o, K.ANY)) { this.put('*.' + nm, t); for (const C of this.cl.values()) if (!C.sing && !C.sup && this.S.has(C.name + '.' + nm)) this.put(C.name + '.' + nm, t); } }
  rk(fn) { return 'r' + (fn.rid ||= (this.nr = (this.nr || 0) + 1)); }
  callFn(fn, args, n) { const q = this.enLlamada; this.enLlamada = true; try { return this.callFn1(fn, args, n); } finally { this.enLlamada = q; } }
  callFn1(fn, args, n) { fn.argc = Math.max(fn.argc || 0, args.length); fn.params.forEach((p, i) => { if (p.type === 'RestElement') { let e = NONE; for (const a of args.slice(i)) e = join(e, a); this.bindPat(p.argument, arr(e)); } else if (i < args.length) this.bindPat(p, args[i]); else this.bindPat(p, p.type === 'AssignmentPattern' ? NONE : NUL); }); return this.slot(this.rk(fn)); }
  callT(t, args, n) { let r = NONE; if (t.f) for (const f of t.f) r = join(r, this.callFn(f, args, n)); if (may(t, K.ANY) || !t.f) r = join(r, t.ret || ANY); return r; }
  bindPat(p, t) { if (!p || !t) return; switch (p.type) { case 'Identifier': if (p.b) this.bt(p.b, t); else if (p.name) this.put('g.' + p.name, t); break; case 'AssignmentPattern': this.bindPat(p.left, t.m & K.NUL ? { ...t, m: t.m & ~K.NUL } : t); if (!this.enLlamada) this.bindPat(p.left, this.ex(p.right)); break; case 'ArrayPattern': p.elements.forEach((x, i) => x && this.bindPat(x.type === 'RestElement' ? x.argument : x, x.type === 'RestElement' ? arr(t.e) : t.tup ? t.tup[i] || NUL : may(t, K.ARR) ? t.e || NONE : may(t, K.ANY) ? ANY : NONE)); break; case 'ObjectPattern': p.properties.forEach(x => { if (x.type === 'RestElement') return this.bindPat(x.argument, T(K.DICT)); this.bindPat(x.value, x.computed ? ANY : this.read(t, x.key.name, x)); }); break; case 'MemberExpression': this.assign(p, t); break; } }
  elem(e, t, key) { // mete un elemento en la colección que nombra la expresión e
    const add = { m: 0, e: t, ...(key ? { k: key } : {}) }; const f = (o, put) => put({ m: may(o, K.ARR | K.MAP | K.SET | K.DICT) ? o.m & (K.ARR | K.MAP | K.SET | K.DICT) : 0, e: t, ...(key ? { k: key } : {}) }); void add;
    if (e.type === 'Identifier') { if (e.b) { const o = this.slot('b' + e.b.id); f(o, x => x.m && this.bt(e.b, x)); if (e.b.alias) this.elem(e.b.alias, t, key); } else if (this.glob.has(e.name)) { const o = this.slot('g.' + e.name); f(o, x => x.m && this.put('g.' + e.name, x)); } }
    else if (e.type === 'MemberExpression' && !e.computed) { const o = this.ex(e.object), q = this.read(o, e.property.name); f(q, x => x.m && this.write(o, e.property.name, x)); }
    else if (e.type === 'MemberExpression') { this.elem(e.object, this.ex(e).m ? { m: this.ex(e).m & (K.ARR | K.DICT | K.SET | K.MAP), e: t } : arr(t)); }
    else if (e.type === 'LogicalExpression') { this.elem(e.left, t, key); this.elem(e.right, t, key); } else if (e.type === 'AssignmentExpression') this.elem(e.left, t, key);
  }
  assign(l, t) {
    if (l.type === 'Identifier') { if (l.b) this.bt(l.b, t); else this.put('g.' + l.name, t); }
    else if (l.type === 'MemberExpression') { const o = this.ex(l.object); if (l.computed) { this.ex(l.property); const pt = l.property.t; if (may(o, K.ARR)) this.elem(l.object, t); if (may(o, K.DICT)) { this.elem(l.object, t); if (l.property.type === 'Literal') this.write(o, String(l.property.value), t); } if (may(o, K.OBJ | K.CLS)) { const names = this.keysOf(l.property); if (names) names.forEach(k => this.write(o, k, t)); } } else { const v = this.resolve(l); if (v) this.put('w.' + this.lit(v), t); else this.write(o, l.property.name, t); } }
    else this.bindPat(l, t);
  }
  keysOf(p) { // bucle sobre una lista literal de nombres: this[k] = …
    if (p.type === 'Identifier' && p.b && p.b.names) return p.b.names; if (p.type === 'Literal') return [String(p.value)]; if (p.type === 'ConditionalExpression') { const a = this.keysOf(p.consequent), b = this.keysOf(p.alternate); return a && b && [...a, ...b]; } return null;
  }
  st(n, fn) {
    if (!n) return; if (n.type !== 'BlockStatement') this.now = n; switch (n.type) {
      case 'VariableDeclaration': for (const d of n.declarations) { const t = d.init ? this.ex(d.init) : NUL; if (d.id.type === 'Identifier' && d.init && d.id.b && /Member|Identifier/.test(d.init.type)) d.id.b.alias = d.init; this.bindPat(d.id, t); } return;
      case 'FunctionDeclaration': if (n.id.b) this.bt(n.id.b, T(K.FN, { f: new Set([n]) })); this.fnBody(n); return;
      case 'ClassDeclaration': for (const m of n.body.body) if (m.value) { if (m.type === 'PropertyDefinition') this.put(n.id.name + '.' + m.key.name, this.ex(m.value)); else this.fnBody(m.value); } return;
      case 'ExpressionStatement': this.ex(n.expression); return;
      case 'ReturnStatement': this.put(this.rk(fn), n.argument ? this.ex(n.argument) : NUL); return;
      case 'IfStatement': this.ex(n.test); this.st(n.consequent, fn); this.st(n.alternate, fn); return;
      case 'BlockStatement': n.body.forEach(x => this.st(x, fn)); return;
      case 'ForStatement': if (n.init) n.init.type === 'VariableDeclaration' ? this.st(n.init, fn) : this.ex(n.init); if (n.test) this.ex(n.test); if (n.update) this.ex(n.update); this.st(n.body, fn); return;
      case 'ForOfStatement': { const t = this.ex(n.right); const id = n.left.type === 'VariableDeclaration' ? n.left.declarations[0].id : n.left; if (id.type === 'Identifier' && id.b && n.right.type === 'ArrayExpression' && n.right.elements.every(x => x && x.type === 'Literal' && typeof x.value === 'string')) id.b.names = n.right.elements.map(x => x.value); this.bindPat(id, this.iter(t)); this.st(n.body, fn); return; }
      case 'ForInStatement': { this.ex(n.right); this.bindPat(n.left.type === 'VariableDeclaration' ? n.left.declarations[0].id : n.left, STR); this.st(n.body, fn); return; }
      case 'WhileStatement': case 'DoWhileStatement': this.ex(n.test); this.st(n.body, fn); return;
      case 'SwitchStatement': this.ex(n.discriminant); n.cases.forEach(c => { if (c.test) this.ex(c.test); c.consequent.forEach(x => this.st(x, fn)); }); return;
      case 'TryStatement': this.st(n.block, fn); if (n.handler) { if (n.handler.param) this.bindPat(n.handler.param, ANY); this.st(n.handler.body, fn); } this.st(n.finalizer, fn); return;
      case 'ThrowStatement': this.ex(n.argument); return;
    }
  }
  iter(t) { let r = NONE; if (may(t, K.ARR | K.SET)) r = join(r, t.tup ? t.tup.reduce((a, b) => join(a, b), NONE) : t.e || NONE); if (may(t, K.MAP)) r = join(r, { m: K.ARR, e: join(t.k, t.e), tup: [t.k || NONE, t.e || NONE] }); if (may(t, K.STR)) r = join(r, STR); if (may(t, K.ANY)) r = join(r, ANY); return r; }
  fnBody(fn) { if (fn.done === this.round) return; fn.done = this.round; const th = this.th; if (!fn.arrow) this.th = fn.owner ? (fn.owner.sing ? cls(fn.owner.name) : fn.stat ? T(K.CLS, { v: new Set(['new ' + fn.owner.name]) }) : obj(fn.owner.name)) : fn.dictOwner ? (fn.dictOwner.t || T(K.DICT, { s: this.sit(this.lit(fn.dictOwner)) })) : ANY; this.enLlamada = false; for (const p of fn.params) { const d = q => { if (q.type === 'AssignmentPattern') { this.bindPat(q.left, this.ex(q.right)); d(q.left); } else if (q.type === 'ObjectPattern') q.properties.forEach(x => x.value && d(x.value)); else if (q.type === 'ArrayPattern') q.elements.forEach(x => x && d(x)); }; d(p); } if (fn.body.type === 'BlockStatement') { this.st(fn.body, fn); if (!this.ends(fn.body)) this.put(this.rk(fn), NUL); } else this.put(this.rk(fn), this.ex(fn.body)); this.th = th; }
  ends(b) { const l = b.body[b.body.length - 1]; if (!l) return false; return l.type === 'ReturnStatement' || l.type === 'ThrowStatement' || l.type === 'IfStatement' && l.alternate && this.ends({ body: [l.consequent].flatMap(x => x.type === 'BlockStatement' ? x.body : [x]) }) && this.ends({ body: [l.alternate].flatMap(x => x.type === 'BlockStatement' ? x.body : [x]) }); }
  raiz(n) { if (this.traza && n) (this.raices ||= new Map()).set(n, this.F.f + ' | ' + this.F.src.slice(n.start, Math.min(n.end, n.start + 110)).replace(/\n/g, ' ')); return ANY; }
  ex(n) { const t = this.ex0(n) || NONE; n.t = t; return t; }
  ex0(n) {
    switch (n.type) {
      case 'Literal': if (n.regex) return T(K.RE); if (n.value === null) return NUL; switch (typeof n.value) { case 'number': return Number.isInteger(n.value) && Math.abs(n.value) < 1e15 ? INT : FLT; case 'string': return STR; case 'boolean': return BOOL; } return this.raiz(n);
      case 'TemplateLiteral': n.expressions.forEach(x => this.ex(x)); return STR;
      case 'TaggedTemplateExpression': return this.raiz(n);
      case 'Identifier': if (n.b) return this.slot('b' + n.b.id); if (n.name === 'undefined') return NUL; if (n.name === 'Infinity' || n.name === 'NaN') return FLT; if (['Math', 'Number', 'Boolean', 'String', 'Object', 'Array', 'JSON'].includes(n.name)) return ANY; return this.gt(n.name) || this.raiz(n);
      case 'ThisExpression': return this.th || this.raiz(n);
      case 'FunctionExpression': case 'ArrowFunctionExpression': this.fnBody(n); return T(K.FN, { f: new Set([n]) });
      case 'ArrayExpression': { let e = NONE; const tup = []; let sp = false; for (const x of n.elements) { if (!x) continue; if (x.type === 'SpreadElement') { sp = true; e = join(e, this.iter(this.ex(x.argument))); } else { const t = this.ex(x); tup.push(t); e = join(e, t); } } const r = arr(e); if (!sp && tup.length && tup.length < 7) r.tup = tup; return r; }
      case 'ObjectExpression': { const id = this.lit(n); let r = T(K.DICT, { s: this.sit(id) }), e = NONE, ab = false; for (const p of n.properties) { if (p.type === 'SpreadElement') { const q = this.ex(p.argument); e = join(e, q.e); if (q.s) { for (const x of q.s) for (const k of this.campos(x)) this.put('o' + id + '.' + k, this.slot('o' + x + '.' + k)); } else if (may(q, K.DICT | K.ANY)) ab = true; continue; } if (p.computed) this.ex(p.key); if (/Function/.test(p.value.type) && !p.value.arrow && !p.value.owner) p.value.dictOwner = n; const t = this.ex(p.value); if (!p.computed) { const nm = p.key.name ?? String(p.key.value); this.put('*.' + nm, t); this.put('o' + id + '.' + nm, t); if (n.sing && !/Function/.test(p.value.type)) this.put(n.sing + '.' + nm, t); } e = join(e, t); } if (e.m) r.e = e; if (ab) delete r.s; return r; }
      case 'SequenceExpression': { let t; for (const x of n.expressions) t = this.ex(x); return t; }
      case 'ConditionalExpression': this.ex(n.test); return join(this.ex(n.consequent), this.ex(n.alternate));
      case 'LogicalExpression': { const a = this.ex(n.left), b = this.ex(n.right); if (n.operator === '&&') { return join(may(a, K.ANY) ? ANY : T(a.m & (K.NUM | K.STR | K.BOOL | K.NUL)), b); } return join(n.operator === '??' || n.operator === '||' ? { ...a, m: a.m & ~K.NUL } : a, b); }
      case 'UnaryExpression': { const t = this.ex(n.argument); if (n.operator === '!') return BOOL; if (n.operator === 'typeof') return STR; if (n.operator === 'void') return NUL; if (n.operator === 'delete') return BOOL; if (n.operator === '~') return INT; return only(t, K.INT) ? INT : only(t, K.BOOL) ? INT : only(t, K.INT | K.BOOL) ? INT : n.operator === '+' && !only(t, K.NUM) ? T(3) : T(t.m & 3 || 2); }
      case 'UpdateExpression': { const t = this.ex(n.argument), r = only(t, K.INT) ? INT : T(t.m & 3 || 1); this.assign(n.argument, r); return r; }
      case 'AwaitExpression': this.ex(n.argument); return this.raiz(n);
      case 'ChainExpression': { const t = this.ex(n.expression); return join(t, NUL); }
      case 'SpreadElement': return this.ex(n.argument);
      case 'BinaryExpression': {
        const a = n.left.type === 'PrivateIdentifier' ? ANY : this.ex(n.left), b = this.ex(n.right), num = K.NUM | K.BOOL | K.NUL; switch (n.operator) {
          case '+': if (may(a, K.STR | K.ARR | K.DICT) || may(b, K.STR | K.ARR | K.DICT)) return only(a, num) || only(b, num) || (only(a, K.STR) || only(b, K.STR)) || !may(a, K.ANY) && !may(b, K.ANY) ? (only(a, K.STR | K.ARR | K.DICT) || only(b, K.STR | K.ARR | K.DICT) ? STR : T(K.STR | 3)) : T(K.STR | 3); if (may(a, K.ANY) || may(b, K.ANY)) return T(K.STR | 3); if (!a.m || !b.m) return NONE; // falls through
          case '-': case '*': if (!a.m || !b.m) return n.operator === '-' || n.operator === '*' ? T((a.m | b.m) & 3) : NONE; if (only(a, K.INT | K.BOOL) && only(b, K.INT | K.BOOL)) return INT; if (may(a, K.INT) && may(b, K.INT) || may(a, K.ANY) || may(b, K.ANY)) return T(3); return FLT;
          case '%': return only(a, K.INT) && only(b, K.INT) ? INT : may(a, K.INT) && may(b, K.INT) ? T(3) : FLT;
          case '/': case '**': return FLT; case '|': case '&': case '^': case '<<': case '>>': case '>>>': return INT; default: return BOOL;
        }
      }
      case 'AssignmentExpression': {
        const r = this.ex(n.right); if (n.operator === '=') { if (n.left.type === 'MemberExpression') this.ex(n.left); this.assign(n.left, r); if (n.left.type === 'Identifier') this.ex(n.left); return r; } const l = this.ex(n.left); let t; if (n.operator === '||=' || n.operator === '??=' || n.operator === '&&=') t = join({ ...l, m: l.m & ~K.NUL }, r); else { const op = n.operator.slice(0, -1); t = op === '/' || op === '**' ? FLT : op === '+' && (may(l, K.STR) || may(r, K.STR) && !only(l, K.NUM)) ? (only(l, K.STR) || only(r, K.STR) ? STR : T(K.STR | 3)) : /[|&^<>]/.test(op) ? INT : only(l, K.INT) && only(r, K.INT | K.BOOL) ? INT : only(l, K.FLT) || only(r, K.FLT) ? FLT : T(3); } this.assign(n.left, t); return t;
      }
      case 'MemberExpression': {
        const o = this.ex(n.object); if (!n.computed) { const v = this.resolve(n); if (v && !/Function/.test(v.type)) { const w = this.slot('w.' + this.lit(v)); return v.t ? join(v.t.m === K.NUL ? this.slot('*.' + n.property.name) : v.t, w) : NONE; } } if (n.computed) { this.ex(n.property); const names = this.keysOf(n.property); if (names && may(o, K.OBJ | K.CLS | K.DICT)) { let r = NONE; for (const k of names) r = join(r, this.read(o, k)); return join(r, may(o, K.ARR) ? o.e : NONE); } let r = NONE; if (may(o, K.ARR | K.DICT)) r = join(r, o.tup && n.property.type === 'Literal' && o.tup[n.property.value] || o.e || NONE); if (may(o, K.DICT)) r = join(r, NUL); if (may(o, K.STR)) r = join(r, STR); if (may(o, K.ANY)) r = join(r, ANY); else if (may(o, K.OBJ | K.CLS)) r = join(r, this.propsDe(o)); return r.m ? r : (o.m ? (this.round > 6 ? this.raiz(n) : NONE) : NONE); }
        if (n.object.type === 'Identifier' && !n.object.b) { const g = n.object.name; if (g === 'Math') return FLT; if (g === 'Number') return FLT; } return this.read(o, n.property.name, n);
      }
      case 'NewExpression': { const A = n.arguments.map(x => this.ex(x)), c = n.callee.name; if (n.callee.b) return this.raiz(n); const C = this.cl.get(c); if (C) { let D = C; while (D && !D.ctor && D.sup) D = this.cl.get(D.sup); if (D && D.ctor) this.callFn(D.ctor, A, n); return obj(c); } switch (c) { case 'Date': return obj('Fecha'); case 'Error': return STR; case 'Map': return { m: K.MAP, ...(A[0] && A[0].e && A[0].e.tup ? { k: A[0].e.tup[0], e: A[0].e.tup[1] } : {}) }; case 'WeakMap': return T(K.MAP); case 'Set': case 'WeakSet': return { m: K.SET, ...(A[0] ? { e: this.iter(A[0]) } : {}) }; case 'Float32Array': return arr(FLT); case 'Uint8Array': case 'Uint32Array': case 'Int16Array': case 'Int32Array': case 'Uint8ClampedArray': return arr(INT); case 'Array': return arr(NONE); } return this.cfg.manoNew && this.cfg.manoNew[c] || this.raiz(n); }
      case 'CallExpression': return this.call(n);
    } return this.raiz(n);
  }
  cb(f, args) { if (f && f.f) for (const x of f.f) this.callFn2(x, args); return f && f.f ? [...f.f].reduce((r, x) => join(r, this.slot(this.rk(x))), NONE) : f && !f.m && this.round < 7 ? NONE : ANY; }
  callFn2(fn, args) { const q = this.enLlamada; this.enLlamada = true; try { this.callFn3(fn, args); } finally { this.enLlamada = q; } }
  callFn3(fn, args) { fn.params.forEach((p, i) => { if (p.type !== 'RestElement' && i < args.length) this.bindPat(p, args[i]); }); }
  call(n) {
    const c = n.callee, A = n.arguments.map(x => this.ex(x)), sp = n.arguments.some(x => x.type === 'SpreadElement');
    if (c.type === 'Super') { let D = this.cl.get(this.cl.get([...this.th.c][0]).sup); while (D && !D.ctor) D = this.cl.get(D.sup); if (D) this.callFn(D.ctor, A, n); return NUL; }
    if (c.type === 'MemberExpression' && !c.computed) {
      const nm = c.property.name, oN = c.object; if (oN.type === 'Identifier' && !oN.b) { const r = this.lib(oN.name, nm, A, n); if (r) { oN.t = ANY; return r; } }
      if (oN.type === 'Super') { const m = this.member(this.cl.get([...this.th.c][0]).sup, nm); return m && m.fn ? this.callFn(m.fn, A) : this.raiz(n); }
      const o = this.ex(oN); let r = NONE; if (nm === 'replaceChildren' || nm === 'append' && may(o, K.OBJ)) return NUL;
      if (nm === 'call' && may(o, K.FN)) { for (const f of o.f || []) r = join(r, this.callFn(f, A.slice(1))); return r.m ? r : this.raiz(n); }
      if (may(o, K.CLS | K.OBJ)) { const sub = T(o.m & (K.CLS | K.OBJ), { c: o.c, v: o.v }), f = this.read(sub, nm); c.t = f; if (f.m) r = join(r, sp ? this.spreadCall(f, n, A) : this.callT(f, A, n)); else if (this.round > 5) r = join(r, this.raiz(n)); }
      if (may(o, K.DICT)) { const f = this.read(T(K.DICT, o.s ? { s: o.s } : {}), nm); if (may(f, K.FN)) { c.t = f; r = join(r, sp ? this.spreadCall(f, n, A) : this.callT(f, A, n)); } else if (this.round > 5 && !may(o, K.MAP | K.SET | K.ARR)) r = join(r, this.raiz(n)); }
      const e = o.e || NONE, any = may(o, K.ANY);
      if (may(o, K.ARR)) switch (nm) {
        case 'push': case 'unshift': n.arguments.forEach((x, i) => this.elem(oN, x.type === 'SpreadElement' ? this.iter(A[i]) : A[i])); return INT; case 'pop': case 'shift': case 'at': return join(e, NUL); case 'find': this.cb(A[0], [e, INT]); return join(e, NUL); case 'findIndex': this.cb(A[0], [e, INT]); return INT; case 'indexOf': return INT; case 'includes': case 'some': case 'every': this.cb(A[0], [e, INT]); return BOOL; case 'join': return STR;
        case 'filter': this.cb(A[0], [e, INT]); return arr(e); case 'slice': case 'reverse': return arr(e); case 'splice': n.arguments.slice(2).forEach((x, i) => this.elem(oN, A[i + 2])); return arr(e); case 'sort': this.cb(A[0], [e, e]); return arr(e); case 'map': return arr(this.cb(A[0], [e, INT])); case 'flatMap': { const q = this.cb(A[0], [e, INT]); return arr(join(may(q, K.ARR) ? q.e : NONE, T(q.m & ~K.ARR, { c: q.c }))); } case 'flat': return arr(may(e, K.ARR) ? join(e.e, T(e.m & ~K.ARR, { c: e.c })) : e); case 'forEach': this.cb(A[0], [e, INT]); return NUL;
        case 'reduce': { let a = A[1] || e; for (let i = 0; i < 2; i++) a = join(a, this.cb(A[0], [a, e, INT])); return a; } case 'concat': return arr(join(e, this.iter(A[0]))); case 'fill': this.elem(oN, A[0]); return arr(join(e, A[0])); case 'keys': return arr(INT); case 'entries': return arr({ m: K.ARR, e: join(INT, e), tup: [INT, e] }); case 'set': return NUL; case 'subarray': return arr(e);
      }
      if (may(o, K.MAP)) switch (nm) { case 'get': return join(e, NUL); case 'set': this.elem(oN, A[1], A[0]); return NUL; case 'has': case 'delete': return BOOL; case 'keys': return arr(o.k); case 'values': return arr(e); case 'entries': return arr({ m: K.ARR, e: join(o.k, e), tup: [o.k || NONE, e] }); case 'clear': return NUL; case 'forEach': this.cb(A[0], [e, o.k || NONE]); return NUL; }
      if (may(o, K.SET)) switch (nm) { case 'add': this.elem(oN, A[0]); return NUL; case 'has': case 'delete': return BOOL; case 'keys': case 'values': return arr(e); case 'clear': return NUL; case 'forEach': this.cb(A[0], [e]); return NUL; }
      if (may(o, K.STR)) switch (nm) { case 'split': return arr(STR); case 'match': return join(arr(STR), NUL); case 'matchAll': return arr(arr(STR)); case 'indexOf': case 'charCodeAt': case 'codePointAt': case 'localeCompare': case 'search': case 'lastIndexOf': return INT; case 'includes': case 'startsWith': case 'endsWith': return BOOL; case 'replace': case 'replaceAll': this.cb(A[1], [STR, STR, STR]); return STR; case 'slice': case 'substring': case 'trim': case 'toUpperCase': case 'toLowerCase': case 'padStart': case 'padEnd': case 'repeat': case 'charAt': case 'normalize': case 'at': return STR; }
      if (may(o, K.RE)) return nm === 'test' ? BOOL : join(arr(STR), NUL);
      if (nm === 'toFixed' || nm === 'toString' || nm === 'toLocaleString') return STR;
      if (any) { if (r.m) return join(r, ANY); return this.guess(nm, A, n); } if (r.m) return r; return o.m ? (this.round > 6 ? this.raiz(n) : NONE) : NONE;
    }
    const g = c.type === 'Identifier' && !c.b && c.name; if (g && !this.glob.has(g) && !this.cfg.mano[g]) { c.t = ANY; switch (g) { case 'Array': return arr(NONE); case 'parseInt': return INT; case 'parseFloat': return FLT; case 'Number': return only(A[0] || ANY, K.INT | K.BOOL) ? INT : T(3); case 'String': return STR; case 'Boolean': case 'isNaN': return BOOL; case 'structuredClone': return A[0]; case 'setTimeout': case 'requestAnimationFrame': this.cb(A[0], []); return INT; } return this.raiz(n); }
    if (c.type === 'MemberExpression' && c.computed) { const o = this.ex(c.object); if (may(o, K.CLS | K.OBJ) && !may(o, K.DICT | K.ANY)) { this.ex(c.property); c.t = ANY; let r = NONE; for (const x of [...(o.v || []), ...(o.c || [])]) { const C = this.cl.get(x.replace('new ', '')); if (!C) return this.raiz(n); for (const f of C.M.values()) if (f.params.length === A.length && (!A.length || n.arguments[0].type !== 'Identifier' || f.params[0].name === n.arguments[0].name)) r = join(r, this.callFn(f, A)); } return r; } }
    if (g && GEN[g] && this.glob.has(g) && !sp) { const f = this.ex(c); c.t = f; if (this.glob.get(g).fn) this.glob.get(g).fn.argc = Math.max(this.glob.get(g).fn.argc || 0, A.length); return GEN[g](A, this, n); }
    const f = this.ex(c); if (sp) return this.spreadCall(f, n, A); return f.m ? this.callT(f, A, n) : NONE;
  }
  guess(nm, A, n) { // receptor desconocido: si solo una clase tiene ese método, seguramente es ella
    let hit = []; for (const C of this.cl.values()) if (C.M.has(nm)) hit.push([C, C.M.get(nm)]); if (hit.length === 1 && !hit[0][0].sing && !may(this.slot('*.' + nm), K.FN) && hit[0][1].params.length >= A.length) this.callFn(hit[0][1], A); return this.raiz(n);
  }
  spreadCall(f, n, A) { let r = NONE; for (const fn of f.f || []) { let i = 0; fn.spreadArg = true; for (let j = 0; j < n.arguments.length; j++) { const x = n.arguments[j]; if (x.type === 'SpreadElement') { const t = A[j]; const T2 = t.tup; if (T2) for (const q of T2) { this.arg(fn, i++, q); } else { const e = this.iter(t); for (; i < fn.params.length; i++) this.arg(fn, i, e); } } else this.arg(fn, i++, A[j]); } fn.argc = Math.max(fn.argc || 0, Math.min(i, 12)); r = join(r, this.slot(this.rk(fn))); } return r.m || (f.f && f.f.size) ? r : this.raiz(n); }
  enLlam(fn, i, t) { this.arg(fn, i, t); }
  arg(fn, i, t) { const q = this.enLlamada; this.enLlamada = true; try { this.arg1(fn, i, t); } finally { this.enLlamada = q; } }
  arg1(fn, i, t) { const p = fn.params[i]; if (!p) { const l = fn.params[fn.params.length - 1]; if (l && l.type === 'RestElement') this.bindPat(l.argument, arr(t)); return; } if (p.type === 'RestElement') this.bindPat(p.argument, arr(t)); else this.bindPat(p, t); }
  lib(o, nm, A, n) {
    if (o === 'Math') { switch (nm) { case 'floor': case 'ceil': case 'round': case 'trunc': case 'imul': case 'clz32': return INT; case 'sign': case 'abs': return only(A[0], K.INT) ? INT : only(A[0], K.INT | K.BOOL) ? INT : T(A[0].m & 3 || 3); case 'min': case 'max': { let m = 0; n.arguments.forEach((x, i) => { const t = x.type === 'SpreadElement' ? this.iter(A[i]) : A[i]; m |= may(t, K.ANY) ? 3 : t.m & 3; if (may(t, K.BOOL)) m |= 1; }); return T(m); } } return FLT; }
    if (o === 'Object') switch (nm) { case 'keys': return arr(STR); case 'values': return arr(A[0].e && A[0].e.m ? A[0].e : this.propsOf(A[0])); case 'entries': { const e = A[0].e && A[0].e.m ? A[0].e : this.propsOf(A[0]); return arr({ m: K.ARR, e: join(STR, e), tup: [STR, e] }); } case 'assign': { const o = A[0]; n.arguments.slice(1).forEach((x, i) => { if (x.type === 'ObjectExpression') for (const p of x.properties) if (p.type === 'Property' && !p.computed) this.write(o, p.key.name ?? String(p.key.value), p.value.t); if (may(o, K.DICT) && A[i + 1].e) this.elem(n.arguments[0], A[i + 1].e); if (x.type !== 'ObjectExpression' && A[i + 1].s) for (const y of A[i + 1].s) for (const k of this.campos(y)) this.write(o, k, this.slot('o' + y + '.' + k)); if (x.type !== 'ObjectExpression' && may(o, K.OBJ)) for (const c of o.c) (this.abierta ||= new Set()).add(c); }); return o; } case 'create': return A[0]; case 'fromEntries': { const t = A[0].e && A[0].e.tup; return T(K.DICT, t ? { e: t[1] } : {}); } case 'freeze': return A[0]; case 'hasOwn': return BOOL; case 'defineProperty': return A[0]; }
    if (o === 'Array') { if (nm === 'isArray') return BOOL; if (nm === 'from') { const e = this.iter(A[0]); if (A[1]) return arr(this.cb(A[1], [e.m ? e : NUL, INT])); return arr(e); } }
    if (o === 'JSON') return nm === 'stringify' ? STR : T(K.DICT); if (o === 'performance' || o === 'Date') return FLT; if (o === 'Number') return nm === 'isFinite' || nm === 'isInteger' ? BOOL : T(3); if (o === 'String') return STR; if (o === 'localStorage') return nm === 'getItem' ? T(K.STR | K.NUL) : NUL; if (o === 'console') return NUL; return null;
  }
  propsDe(o) { let r = NONE; for (const c of [...(o.v || []), ...(o.c || [])]) { const cn = c.replace('new ', ''), C = this.cl.get(cn); if (!C) return ANY; for (const k of [...C.P.keys(), ...(C.decl || [])]) r = join(r, this.slot(this.ps(cn, k))); for (const f of C.M.values()) r = join(r, T(K.FN, { f: new Set([f]) })); } return r; }
  propsOf(t) { let r = NONE; if (t.v) for (const c of t.v) { const C = this.cl.get(c.replace('new ', '')); if (C) { for (const k of C.P.keys()) r = join(r, this.slot(this.ps(C.name, k))); } } return r; }
}
const nums = (A, W, n) => { const f = W.glob.get(n.callee.name).fn; A.forEach((a, i) => W.enLlam(f, i, may(a, 3) ? T(a.m & 3) : FLT)); const m = A.reduce((r, a) => r | (may(a, K.ANY | K.BOOL) ? 3 : a.m & 3), 0); return T(m || 2); };
const uno = (A, W, n) => { const f = W.glob.get(n.callee.name).fn; W.enLlam(f, 0, arr(NONE)); return A[0].e || NONE; };
const GEN = { clamp: nums, approach: nums, lerp: nums, pick: uno, vpick: uno };
module.exports.Mundo = Mundo;
