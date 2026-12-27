// EMISIÓN: convierte el árbol ya tipado en GDScript con sangrado, un paso por línea y los comentarios del original.
const { K, T, only, may, join, NONE } = require('./analisis');
const RES = new Set('if elif else for while match when break continue pass return class class_name extends is in as self super signal func static const enum var breakpoint preload await yield assert void PI TAU INF NAN not and or true false null namespace trait print str int float bool range len load abs min max floor ceil round sign sqrt sin cos tan atan2 pow log exp clamp lerp fmod floori ceili roundi hash seed randf randi typeof convert char ord weakref instance_from_id error_string is_same wrap snapped step_decimals ease smoothstep move_toward Color Vector2 Rect2 Array Dictionary String Callable Object Node Image Input'.split(' '));
const MREN = { get: 'dame', set: 'pon', call: 'llama', load: 'load', new: 'nuevo', free: 'libre_', match: 'match_', connect: 'conecta', script: 'guion', is_class: 'is_class_', class: 'clase', in: 'in_', is: 'is_', as: 'as_', if: 'if_', for: 'for_', self: 'self_', pass: 'pass_', func: 'func_', signal: 'senal', var: 'var_', null: 'null_', true: 'true_', PI: 'PI_', TAU: 'TAU_', notification: 'aviso_', reference: 'ref_', has: 'has_', max: 'max_', min: 'min_', floor: 'suelo_', round: 'round_', print: 'print_', str: 'str_', range: 'range_', len: 'len_', clamp: 'clamp', extends: 'extends_', super: 'super_', step: 'step', return: 'return_', to_string: 'to_string_', tr: 'tr_', static: 'static_', reload: 'reload_', source_code: 'source_code_', const: 'const_', when: 'when_', trait: 'trait_', assert: 'assert_', void: 'void_', yield: 'yield_', await: 'await_', hash: 'hash_', seed: 'seed_', sign: 'sign_', break: 'break_' };
const mn = s => /^[A-Za-z_]\w*$/.test(s) ? (Object.hasOwn(MREN, s) ? MREN[s] : s) : '_' + s.replace(/\W/g, '_');
const q = s => '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n').replace(/\t/g, '\\t').replace(/\r/g, '\\r') + '"';
const isId = s => /^[A-Za-z_]\w*$/.test(s) && !RES.has(s) && !['get', 'set'].includes(s);

class Emisor {
  constructor(W, cfg) { this.W = W; this.cfg = cfg; this.nota = []; }
  warn(n, m) { const s = this.F.src.slice(0, n.start); this.nota.push(`${this.F.f}:${s.split('\n').length} ${m}: ${this.F.src.slice(n.start, n.start + 90).replace(/\n/g, ' ')}`); }
  cn(nm) { return this.cfg.clase(nm); }
  src(n) { return this.F.src.slice(n.start, n.end); }
  // --- Comentarios ---
  coms(F, a, b) { const L = []; for (const c of F.com) if (!c.done && c.s >= a && c.s < b) { c.done = true; for (const l of c.text.split('\n')) { const t = l.replace(/^\s*\*? ?/, '').trimEnd(); if (t && !/eslint|globals? /.test(t)) L.push('# ' + t); } } return L; }
  before(n) { const F = this.F, a = this.cBase ?? 0; let b = n.start; const nl = F.src.indexOf('\n', n.end); const tail = F.src.slice(n.end, nl < 0 ? undefined : nl); if (/^[\s;,)}]*\/\//.test(tail)) b = nl < 0 ? F.src.length : nl; const L = this.coms(F, a, b); return L; }
  // --- Función en curso ---
  open(fn) { const old = this.C; this.C = { fn, names: new Map(), used: new Set(), n: 0, up: old, scopes: [new Set()], loop: null }; if (old) for (const u of old.used) this.C.used.add(u); return old; }
  uniq(base) { base = base.replace(/\W/g, '_'); if (base === '_') base = '_n'; if (RES.has(base) || this.noLocal(base)) base += '_'; let s = base, i = 2; while (this.C.used.has(s)) s = base + i++; this.C.used.add(s); return s; }
  noLocal(b) { return this.W.cl.has(b) || this.cfg.reserv.has(b); }
  tmp(p = '_t') { return this.uniq(p); }
  nameOf(b) { if (b.g) return b.g; b.g = this.uniq(b.name); return b.g; }
  boxed(b) { return b.box ??= b.cap && (b.sets > 0 || b.early) && !(b.fnode && !b.early); }
  // --- Referencias globales ---
  gref(name) { const g = this.W.glob.get(name); if (this.cfg.ref[name]) return this.cfg.ref[name]; if (!g) return null; if (g.kind === 'sing' || g.kind === 'class') return this.cn(name); return (g.file.mod === this.mod && !this.own ? '' : g.file.mod + '.') + this.gname(name); }
  gname(n) { return RES.has(n) && !['clamp'].includes(n) ? n + '_' : n; }
  // --- Expresiones: devuelven { s, p } con p = precedencia en GDScript ---
  P(r, p) { return r.p < p ? '(' + r.s + ')' : r.s; }
  a(s, p = 20) { return { s, p }; }
  js(f, ...a) { return this.a(`JS.${f}(${a.join(', ')})`); }
  v(n) { return this.ex(n).s; } // como argumento o lado derecho
  simple(n, d = 0) { if (!n || d > 4) return false; switch (n.type) { case 'Identifier': case 'ThisExpression': case 'Literal': return true; case 'MemberExpression': return this.simple(n.object, d + 1) && (!n.computed || this.simple(n.property, d + 1)); case 'UnaryExpression': return n.operator !== 'delete' && this.simple(n.argument, d + 1); case 'BinaryExpression': return d < 2 && this.simple(n.left, d + 1) && this.simple(n.right, d + 1); } return false; }
  hold(n, name = '_t') { if (n.type === 'Identifier' && n.b && !this.boxed(n.b) || n.type === 'ThisExpression') return this.ex(n); const s = this.v(n), t = this.tmp(name); this.pre.push(`var ${t} = ${s}`); return this.a(t); }
  sub(f) { const o = this.pre; this.pre = []; const r = f(), p = this.pre; this.pre = o; return [r, p]; }
  thisRef() { return this.yo || (this.own && this.own.sing ? this.cn(this.own.name) : 'self'); }
  ex(n) {
    switch (n.type) {
      case 'Literal': return this.lit(n);
      case 'TemplateLiteral': return this.templ(n);
      case 'Identifier': return this.ident(n);
      case 'ThisExpression': return this.a(this.thisRef());
      case 'ChainExpression': return this.chain(n.expression);
      case 'MemberExpression': return this.member(n);
      case 'CallExpression': return this.callx(n);
      case 'NewExpression': return this.newx(n);
      case 'ArrayExpression': return this.arrx(n);
      case 'ObjectExpression': return this.objx(n);
      case 'ArrowFunctionExpression': case 'FunctionExpression': return this.lambda(n);
      case 'UnaryExpression': return this.unary(n);
      case 'BinaryExpression': return this.binary(n);
      case 'LogicalExpression': return this.logic(n);
      case 'ConditionalExpression': return this.cond(n);
      case 'AssignmentExpression': return this.assignV(n);
      case 'UpdateExpression': return this.updateV(n);
      case 'SequenceExpression': { for (const x of n.expressions.slice(0, -1)) this.pre.push(...this.exprStmt(x)); return this.ex(n.expressions[n.expressions.length - 1]); }
      case 'AwaitExpression': return this.a('await ' + this.P(this.ex(n.argument), 20), 19);
    }
    this.warn(n, 'expresión sin traducir ' + n.type); return this.a('null');
  }
  lit(n) {
    if (n.regex) return this.js('re', q(n.regex.pattern), q(n.regex.flags)); if (n.value === null) return this.a('null'); if (typeof n.value === 'string') return this.a(q(n.value)); if (typeof n.value === 'boolean') return this.a(String(n.value));
    let s = n.raw; if (/^\./.test(s)) s = '0' + s; if (/^\d+e\d+$/i.test(s)) s = Number(s) < 1e15 ? String(Number(s)) : s.replace(/e/i, '.0e'); if (/^\d+e-\d+$/i.test(s)) s = s.replace(/e/i, '.0e'); return this.a(s);
  }
  str(n) { const t = n.t || NONE; if (n.type === 'Literal' && typeof n.value === 'number') return q(String(n.value)); const r = this.ex(n); return only(t, K.STR) ? this.P(r, 14) : `JS.s(${r.s})`; }
  templ(n) { const out = []; n.quasis.forEach((z, i) => { if (z.value.cooked) out.push(q(z.value.cooked)); if (n.expressions[i]) { if (!out.length && !only(n.expressions[i].t || NONE, K.STR)) { } out.push(this.str(n.expressions[i])); } }); return out.length ? this.a(out.join(' + '), out.length > 1 ? 13 : 20) : this.a('""'); }
  ident(n) {
    if (n.b) { const s = this.nameOf(n.b); return this.a(this.boxed(n.b) ? s + '[0]' : s); } if (n.name === 'undefined') return this.a('null'); if (n.name === 'Infinity') return this.a('INF'); if (n.name === 'NaN') return this.a('NAN'); if (n.name === 'globalThis' || n.name === 'window') return this.a('JS.glob'); const g = this.gref(n.name); if (g) return this.a(g); this.warn(n, 'nombre desconocido'); return this.a('JS.' + n.name);
  }
  // Literal de una tabla global: CFG.player.run existe seguro
resolve(n) { return this.W.resolve(n); }
  member(n) {
    const o = n.object, t = o.t || NONE; if (n.optional) return this.chain(n);
    if (n.computed) return this.index(n);
    const nm = n.property.name;
    if (o.type === 'Identifier' && !o.b && !this.W.glob.has(o.name)) { if (o.name === 'Math') { const m = { PI: 'PI', E: '2.718281828459045', SQRT2: 'sqrt(2.0)', SQRT1_2: 'sqrt(0.5)', LN2: 'log(2.0)' }[nm]; if (m) return this.a(m); return this.a('JS.M_' + nm); } if (o.name === 'Number') return this.a(nm === 'MAX_SAFE_INTEGER' ? '9007199254740991' : 'INF'); }
    if (this.W.glob.get(o.name)?.kind === 'class' && nm === 'prototype') return this.ex(o);
    if (o.type === 'ThisExpression' && !this.yo && this.own && this.miembros(this.own).has(mn(nm))) return this.a(mn(nm));
    if (only(t, K.CLS)) return this.a(this.P(this.ex(o), 20) + '.' + mn(nm));
    if (nm === 'length') { if (only(t, K.ARR | K.NUL)) return this.a(this.P(this.ex(o), 20) + '.size()'); if (only(t, K.STR | K.NUL)) return this.a(this.P(this.ex(o), 20) + '.length()'); if (!only(t, K.DICT | K.OBJ | K.NUL)) return this.js('len', this.v(o)); }
    if (nm === 'size' && may(t, K.MAP | K.SET)) return this.a(this.P(this.ex(o), 20) + '.size()');
    if (only(t, K.OBJ | K.NUL) && may(t, K.OBJ)) return this.a(this.P(this.ex(o), 20) + '.' + mn(nm));
    if (this.resolve(n) && this.resolve(o)) return this.a(this.P(this.ex(o), 20) + (isId(nm) ? '.' + nm : `[${q(nm)}]`));
    const s = this.P(this.ex(o), 20); if (may(t, K.DICT) && only(t, K.DICT | K.OBJ | K.NUL)) return this.a(`${s}.get(${q(may(t, K.OBJ) ? mn(nm) : nm)})`); return this.js('g', s, q(nm));
  }
  key(n) { const t = n.t || NONE; if (n.type === 'Literal' && typeof n.value === 'number') return q(String(n.value)); if (only(t, K.STR)) return this.v(n); if (only(t, K.INT)) return `str(${this.v(n)})`; return `JS.k(${this.v(n)})`; }
  index(n) {
    const o = n.object, t = o.t || NONE, p = n.property, pt = p.t || NONE;
    if (may(t, K.ARR) && only(t, K.ARR | K.NUL)) { const a = this.P(this.ex(o), 20), i = this.v(p); if (this.safe(n) || t.tup && p.type === 'Literal' && t.tup[p.value]) return this.a(`${a}[${i}]`); return this.js('at', a, i); }
    if (may(t, K.DICT) && only(t, K.DICT | K.NUL)) return this.a(`${this.P(this.ex(o), 20)}.get(${this.key(p)})`);
    if (may(t, K.OBJ) && only(t, K.OBJ | K.NUL) && only(pt, K.STR)) return this.a(`${this.P(this.ex(o), 20)}.get(${this.v(p)})`);
    return this.js('g', this.v(o), this.v(p));
  }
  safe(n) { const k = this.src(n.object) + '|' + (n.property.type === 'Identifier' && n.property.b ? n.property.b.id : ''); return !!(this.safes && this.safes.has(k)); }
  chain(n) { // a?.b, a?.(x), a?.b.c()
    const spine = []; let x = n; while (x && (x.type === 'MemberExpression' || x.type === 'CallExpression')) { spine.push(x); x = x.type === 'MemberExpression' ? x.object : x.callee; }
    const k = spine.map(s => s.optional).lastIndexOf(true); if (k < 0) return this.ex(n); const top = spine[k], base = top.type === 'MemberExpression' ? top.object : top.callee; top.optional = false;
    let h; if (this.simple(base)) h = this.ex(base); else { h = this.hold(base); } const fake = base.held; base.held = h.s; const old = this.ex; const self = this; this.ex = function (m) { return m === base ? self.a(h.s, 20) : Emisor.prototype.ex.call(self, m); }; let r, p; try { [r, p] = this.sub(() => this.chain(n)); } finally { if (old === Emisor.prototype.ex) delete this.ex; else this.ex = old; base.held = fake; top.optional = true; }
    if (!p.length) return this.a(`${this.P(r, 4)} if ${this.P(h, 9)} != null else null`, 3); const t = this.tmp(); this.pre.push(`var ${t} = null`, `if ${this.P(h, 9)} != null:`, ...p.map(l => '\t' + l), `\t${t} = ${r.s}`); return this.a(t);
  }
  // --- Números, verdad y comparaciones ---
  num(n) {
    const t = n.t || NONE; if (n.type === 'Literal' && typeof n.value === 'number') return this.ex(n); if (only(t, K.NUM | K.NUL) || !t.m) return this.getd(n, 'NAN') || this.ex(n); if (only(t, K.BOOL)) { const r = this.ex(n); return this.a(`int(${r.s})`); } return this.js('num', this.v(n));
  }
  // o.get("x", valor) cuando o es un diccionario y x solo guarda números
  getd(n, d) { if (n.type !== 'MemberExpression' || n.optional) return null; const t = n.object.t || NONE; if (!only(t, K.DICT | K.NUL) || !may(t, K.DICT)) return null; if (n.computed) { return this.a(`${this.P(this.ex(n.object), 20)}.get(${this.key(n.property)}, ${d})`); } if (this.resolve(n)) return null; return this.a(`${this.P(this.ex(n.object), 20)}.get(${q(n.property.name)}, ${d})`); }
  int(n) { const t = n.t || NONE; const r = this.num(n); return only(t, K.INT) && !/NAN/.test(r.s) ? r : /NAN|JS\.num/.test(r.s) ? this.js('ent', r.s) : this.a(`int(${r.s})`); }
  tr(n) { // en contexto de verdadero o falso
    if (n.type === 'LogicalExpression' && n.operator !== '??') { const l = this.tr(n.left), [r, p] = this.sub(() => this.tr(n.right)); if (!p.length) return n.operator === '&&' ? this.a(`${this.P(l, 5)} and ${this.P(r, 6)}`, 5) : this.a(`${this.P(l, 4)} or ${this.P(r, 5)}`, 4); const t = this.tmp('_si'); this.pre.push(`var ${t} = ${l.s}`, `if ${n.operator === '&&' ? '' : 'not '}${t}:`, ...p.map(x => '\t' + x), `\t${t} = ${r.s}`); return this.a(t); }
    if (n.type === 'UnaryExpression' && n.operator === '!') return this.a('not ' + this.P(this.tr(n.argument), 6), 6);
    if (n.type === 'ConditionalExpression') { const c = this.tr(n.test), [a, pa] = this.sub(() => this.tr(n.consequent)), [b, pb] = this.sub(() => this.tr(n.alternate)); if (!pa.length && !pb.length) return this.a(`${this.P(a, 4)} if ${this.P(c, 4)} else ${this.P(b, 4)}`, 3); return this.cond(n); }
    if (n.type === 'ChainExpression') { const r = this.ex(n), t = n.t || NONE; return this.truth(r, t); }
    return this.truth(this.ex(n), n.t || NONE);
  }
  truth(r, t) { if (!t.m) return r; if (only(t, K.NUM | K.BOOL | K.STR | K.NUL | K.OBJ | K.FN | K.CLS | K.RE)) return r; if (only(t, K.ARR | K.DICT | K.MAP | K.SET | K.OBJ | K.NUL | K.CLS | K.FN)) return this.a(this.P(r, 9) + ' != null', 8); return this.js('t', r.s); }
  unary(n) {
    const x = n.argument; switch (n.operator) {
      case '!': return this.a('not ' + this.P(this.tr(x), 6), 6);
      case '-': { const r = this.num(x); return this.a('-' + this.P(r, 16), 15); }
      case '+': { const t = x.t || NONE; return only(t, K.NUM) && !(x.type === 'MemberExpression' && x.computed) ? this.ex(x) : only(t, K.BOOL) ? this.a(`int(${this.v(x)})`) : this.js('num', this.v(x)); }
      case '~': return this.a('~' + this.P(this.int(x), 17), 16);
      case 'typeof': return this.js('tipo', x.type === 'Identifier' && !x.b && !this.W.glob.has(x.name) ? 'null' : this.v(x));
      case 'void': this.pre.push(...this.exprStmt(x)); return this.a('null');
      case 'delete': this.pre.push(...this.del(x)); return this.a('true');
    }
  }
  del(x) { if (x.type === 'ChainExpression') x = x.expression; const t = x.object.t || NONE, o = this.P(this.ex(x.object), 20), k = x.computed ? (only(t, K.DICT) ? this.key(x.property) : this.v(x.property)) : q(x.property.name); if (only(t, K.DICT | K.NUL)) return [`${o}.erase(${k})`]; if (only(t, K.OBJ | K.NUL) && !x.computed) return [`${o}.${mn(x.property.name)} = null`]; return [`JS.borra(${o}, ${k})`]; }
  ints(a, b) { return only(a.t || NONE, K.INT) && only(b.t || NONE, K.INT); }
  binary(n) {
    const { left: l, right: r, operator: op } = n, a = l.t || NONE, b = r.t || NONE;
    switch (op) {
      case '===': case '==': case '!==': case '!=': return this.eq(l, r, op[0] === '!', op.length === 2);
      case '<': case '>': case '<=': case '>=': {
        const okA = only(a, K.NUM) || only(a, K.STR) && only(b, K.STR), okB = only(b, K.NUM) || only(b, K.STR) && only(a, K.STR); let A, B; const f = (x, t, ok) => { if (ok) return this.getd(x, 'NAN') || this.ex(x); if (only(t, K.NUM | K.NUL)) return this.getd(x, 'NAN'); if (only(t, K.BOOL)) return this.num(x); return null; };
        A = f(l, a, okA); B = f(r, b, okB); if (A && B) return this.a(`${this.P(A, 9)} ${op} ${this.P(B, 9)}`, 8); const nm = { '<': 'lt', '>': 'gt', '<=': 'le', '>=': 'ge' }[op]; return this.js(nm, this.v(l), this.v(r));
      }
      case '+': { if (may(a, K.STR | K.ARR | K.DICT) || may(b, K.STR | K.ARR | K.DICT)) { if (only(a, K.STR) || only(b, K.STR)) { return this.a(this.str(l) + ' + ' + this.str(r), 13); } return this.js('mas', this.v(l), this.v(r)); } if (may(a, K.ANY) || may(b, K.ANY)) return this.js('mas', this.v(l), this.v(r)); return this.a(`${this.P(this.num(l), 13)} + ${this.P(this.num(r), 14)}`, 13); }
      case '-': return this.a(`${this.P(this.num(l), 13)} - ${this.P(this.num(r), 14)}`, 13);
      case '*': return this.a(`${this.P(this.num(l), 14)} * ${this.P(this.num(r), 15)}`, 14);
      case '/': { if (r.type === 'Literal' && Number.isInteger(r.value)) return this.a(`${this.P(this.num(l), 14)} / ${r.raw}.0`, 14); if (l.type === 'Literal' && Number.isInteger(l.value)) return this.a(`${l.raw}.0 / ${this.P(this.num(r), 15)}`, 14); if (only(a, K.FLT) || only(b, K.FLT)) return this.a(`${this.P(this.num(l), 14)} / ${this.P(this.num(r), 15)}`, 14); return this.a(`float(${this.num(l).s}) / ${this.P(this.num(r), 15)}`, 14); }
      case '%': if (this.ints(l, r)) return this.a(`${this.P(this.num(l), 14)} % ${this.P(this.num(r), 15)}`, 14); if (only(a, K.FLT) || only(b, K.FLT)) return this.a(`fmod(${this.num(l).s}, ${this.num(r).s})`); return this.js('mod', this.num(l).s, this.num(r).s);
      case '**': return this.a(`pow(${this.num(l).s}, ${this.num(r).s})`);
      case '|': if (r.type === 'Literal' && r.value === 0) { if (l.type === 'BinaryExpression' && /[|&^+*]|<</.test(l.operator) && this.ints(l.left, l.right) && /[+*]|<</.test(l.operator)) return this.js('i32', this.v(l)); if (only(a, K.INT)) return this.ex(l); { const z = this.num(l).s; return /NAN|JS\.num/.test(z) ? this.js('ent', z) : this.a(`int(${z})`); } } return this.a(`${this.P(this.int(l), 9)} | ${this.P(this.int(r), 10)}`, 9);
      case '&': return this.a(`${this.P(this.int(l), 11)} & ${this.P(this.int(r), 12)}`, 11);
      case '^': return this.a(`${this.P(this.int(l), 10)} ^ ${this.P(this.int(r), 11)}`, 10);
      case '<<': return this.a(`${this.P(this.int(l), 12)} << ${this.P(this.int(r), 13)}`, 12);
      case '>>': return this.a(`${this.P(this.int(l), 12)} >> ${this.P(this.int(r), 13)}`, 12);
      case '>>>': return this.js('ushr', this.int(l).s, this.int(r).s);
      case 'in': { const t = b; if (only(t, K.DICT | K.NUL)) return this.a(`${this.P(this.ex(r), 20)}.has(${this.key(l)})`); return this.js('tiene', this.v(r), this.v(l)); }
      case 'instanceof': return this.a(`${this.P(this.ex(l), 9)} is ${this.v(r)}`, 7);
    }
  }
  eq(l, r, neg, loose) {
    if (l.type === 'UnaryExpression' && l.operator === 'typeof' && r.type === 'Literal') { const x = l.argument, s = x.type === 'Identifier' && !x.b && !this.W.glob.has(x.name) && !this.cfg.ref[x.name] ? 'null' : this.P(this.ex(x), 9), f = { function: `${s} is Callable`, string: `${s} is String`, boolean: `${s} is bool`, undefined: `${s} == null`, number: `JS.is_num(${s})`, object: `JS.is_obj(${s})` }[r.value]; return neg ? this.a(`not (${f})`, 6) : this.a(f, 7); }
    const a = l.t || NONE, b = r.t || NONE, op = neg ? '!=' : '==', raw = () => this.a(`${this.P(this.ex(l), 9)} ${op} ${this.P(this.ex(r), 9)}`, 8); const isNul = x => x.type === 'Literal' && x.value === null && !x.regex || x.type === 'Identifier' && x.name === 'undefined';
    if (isNul(l) || isNul(r)) return raw(); const pr = [K.NUM, K.STR, K.BOOL]; for (const m of pr) if (only(a, m | K.NUL) && only(b, m | K.NUL)) return raw(); const oo = K.OBJ | K.NUL | K.CLS; if (only(a, oo) && only(b, oo)) return raw(); if (!a.m || !b.m) return raw();
    const f = `JS.eq(${this.v(l)}, ${this.v(r)})`; return neg ? this.a('not ' + f, 6) : this.a(f);
  }
  logic(n) {
    const t = n.left.t || NONE, bool = x => only(x.t || NONE, K.BOOL); if (n.operator !== '??' && bool(n.left) && bool(n.right)) return this.tr(n);
    if (n.operator !== '&&') { const lit = n.right.type === 'Literal' || n.right.type === 'UnaryExpression' && n.right.argument.type === 'Literal' || n.right.type === 'Identifier' || n.right.type === 'MemberExpression' && this.simple(n.right); if (lit && (n.operator === '??' ? true : only(t, K.NUM | K.NUL) && n.right.type === 'Literal' && n.right.value === 0)) { const g = this.getd(n.left, this.v(n.right)); if (g) return g; } }
    const [r, p] = this.sub(() => this.ex(n.right));
    const L = this.simple(n.left) ? this.ex(n.left) : this.hold(n.left); const c = n.operator === '??' ? this.a(this.P(L, 9) + ' != null', 8) : this.truth(L, t);
    if (!p.length) return n.operator === '&&' ? this.a(`${this.P(r, 4)} if ${this.P(c, 4)} else ${this.P(L, 4)}`, 3) : this.a(`${this.P(L, 4)} if ${this.P(c, 4)} else ${this.P(r, 4)}`, 3);
    const v = this.tmp(); this.pre.push(`var ${v} = ${L.s}`, `if ${n.operator === '&&' ? c.s : n.operator === '??' ? v + ' == null' : 'not ' + this.P(this.truth(this.a(v), t), 6)}:`, ...p.map(x => '\t' + x), `\t${v} = ${r.s}`); return this.a(v);
  }
  cond(n) {
    const c = this.tr(n.test), [a, pa] = this.sub(() => this.ex(n.consequent)), [b, pb] = this.sub(() => this.ex(n.alternate)); if (!pa.length && !pb.length) return this.a(`${this.P(a, 4)} if ${this.P(c, 4)} else ${n.alternate.type === 'ConditionalExpression' ? b.s : this.P(b, 4)}`, 3);
    const v = this.tmp(); this.pre.push(`var ${v}`, `if ${c.s}:`, ...pa.map(x => '\t' + x), `\t${v} = ${a.s}`, 'else:', ...pb.map(x => '\t' + x), `\t${v} = ${b.s}`); return this.a(v);
  }
  // --- Asignación ---
  target(l) { // devuelve { get, set(v) }
    if (l.type === 'Identifier') { const s = this.ident(l).s; return { get: s, set: v => `${s} = ${v}`, op: s }; }
    const o = l.object, t = o.t || NONE; let os = this.ex(o); if (!this.simple(o)) os = this.hold(o, '_o'); os = this.P(os, 20);
    if (!l.computed) { const nm = l.property.name; if (nm === 'length' && may(t, K.ARR)) return { get: os + '.size()', set: v => v === '0' ? `${os}.clear()` : `${os}.resize(${v})` }; const fake = { ...l, object: { ...o } }; const g = this.member(l); void fake; const dict = !only(t, K.CLS) && !only(t, K.OBJ | K.NUL), pn = dict ? nm : mn(nm), lhs = `${os}${dict && !isId(pn) ? `[${q(nm)}]` : '.' + pn}`; const get = only(t, K.CLS) || only(t, K.OBJ | K.NUL) || this.resolve(l) ? lhs : g.s; if (!only(t, K.DICT | K.OBJ | K.CLS | K.NUL)) return { get: `JS.g(${os}, ${q(nm)})`, set: v => `JS.put(${os}, ${q(nm)}, ${v})` }; return { get, set: v => `${lhs} = ${v}`, op: get === lhs ? lhs : null }; }
    const p = l.property, pt = p.t || NONE; let ks; if (only(t, K.DICT | K.NUL)) ks = this.key(p); else ks = this.v(p); if (!this.simple(p)) { const k = this.tmp('_k'); this.pre.push(`var ${k} = ${ks}`); ks = k; }
    if (only(t, K.ARR | K.NUL)) { const s = `${os}[${ks}]`; if (this.safe(l) || this.cfg.fijo(this.src(o))) return { get: s, set: v => `${s} = ${v}`, op: s }; return { get: `JS.at(${os}, ${ks})`, set: v => `JS.put(${os}, ${ks}, ${v})` }; }
    if (only(t, K.DICT | K.NUL)) return { get: `${os}.get(${ks})`, set: v => `${os}[${ks}] = ${v}` };
    if (only(t, K.OBJ | K.NUL) && only(pt, K.STR)) return { get: `${os}.get(${ks})`, set: v => `${os}.set(${ks}, ${v})` };
    return { get: `JS.g(${os}, ${ks})`, set: v => `JS.put(${os}, ${ks}, ${v})` };
  }
  arith(op, l, r, tg) { // l op r usando el valor ya leído
    const fake = { type: 'BinaryExpression', operator: op, left: { type: 'Raw', t: l.t, s: tg.get }, right: r, t: l.t }; const old = this.ex, self = this; this.ex = function (m) { return m.type === 'Raw' ? self.a(m.s) : Emisor.prototype.ex.call(self, m); }; try { return this.binary(fake); } finally { if (old === Emisor.prototype.ex) delete this.ex; else this.ex = old; }
  }
  assignS(n) { // como sentencia
    const l = n.left, op = n.operator; if (/Pattern/.test(l.type)) { const t = this.tmp('_d'); return [`var ${t} = ${this.v(n.right)}`, ...this.unpack(l, t, n.right.t || NONE, false)]; }
    if (op === '=') { const c = n.right; if (c.type === 'AssignmentExpression') { const r = this.assignV(c); return [this.target(l).set(r.s)]; } if (c.type === 'ConditionalExpression' || c.type === 'LogicalExpression') { } const r = this.ex(c); const tg = this.target(l); return [tg.set(r.s)]; }
    const tg = this.target(l);
    if (op === '||=' || op === '??=' || op === '&&=') { const [r, p] = this.sub(() => this.ex(n.right)); const t = l.t || NONE, c = op === '??=' ? tg.get + ' == null' : op === '||=' ? 'not ' + this.P(this.truth(this.a(tg.get), t), 6) : this.truth(this.a(tg.get), t).s; return [`if ${c}:`, ...p.map(x => '\t' + x), '\t' + tg.set(r.s)]; }
    const b = op.slice(0, -1), lt = l.t || NONE, rt = n.right.t || NONE; const txt = b === '+' && (n.right.type === 'TemplateLiteral' || n.right.type === 'Literal' && typeof n.right.value === 'string'); if (tg.op && txt && only(lt, K.STR)) return [`${tg.op} ${op} ${this.v(n.right)}`]; if (tg.op && '+-*'.includes(b) && (only(lt, K.NUM) && only(rt, K.NUM) || b === '+' && only(lt, K.STR) && only(rt, K.STR))) return [`${tg.op} ${op} ${(this.num(n.right)).s}`];
    const r = this.arith(b, l, n.right, tg); return [tg.set(r.s)];
  }
  assignV(n) { const s = this.assignS(n); this.pre.push(...s); const l = n.left; if (/Pattern/.test(l.type)) return this.ex(n.right); if (n.operator === '=' && (n.right.type === 'Literal' || n.right.type === 'Identifier')) return this.ex(n.right); if (l.type === 'Identifier') return this.ident(l); return this.simple(l) ? this.ex(l) : this.member(l); }
  updateS(n) { const tg = this.target(n.argument), d = n.operator === '++' ? '+' : '-', t = n.argument.t || NONE; if (tg.op && only(t, K.NUM)) return [`${tg.op} ${d}= 1`]; return [tg.set(`${only(t, K.NUM | K.NUL) ? tg.get : `JS.num(${tg.get})`} ${d} 1`)]; }
  updateV(n) { if (n.prefix) { this.pre.push(...this.updateS(n)); return this.ex(n.argument); } const t = this.tmp(); this.pre.push(`var ${t} = ${this.num(n.argument).s}`, ...this.updateS(n)); return this.a(t); }
  unpack(p, src, t, decl = true, all = {}) { // desestructura el valor src
    const out = [], one = (x, get, tt) => { if (!x) return; let def = null; if (x.type === 'AssignmentPattern') { def = x.right; x = x.left; } if (x.type === 'ArrayPattern' || x.type === 'ObjectPattern') { let s = get; const d = this.tmp('_d'); out.push(`var ${d} = ${s}`); if (def) { const [r, pr] = this.sub(() => this.ex(def)); out.push(`if ${d} == null:`, ...pr.map(l => '\t' + l), `\t${d} = ${r.s}`); } out.push(...this.unpack(x, d, tt || NONE, decl)); return; }
      let set, name; if (x.type === 'Identifier' && decl) { name = this.nameOf(x.b); const box = this.boxed(x.b); set = v => `var ${name} = ${box ? `[${v}]` : v}`; if (box) name += '[0]'; } else { const [tg, pr] = this.sub(() => this.target(x)); out.push(...pr); set = tg.set; name = tg.get; }
      if (def && (def.type === 'Literal' || def.type === 'Identifier') && /\.get\("[^"]*"\)$/.test(get)) { out.push(set(get.slice(0, -1) + ', ' + this.v(def) + ')')); if (decl && x.t !== 0) { } return; } out.push(set(get)); if (def) { const [r, pr] = this.sub(() => this.ex(def)); out.push(`if ${name} == null:`, ...pr.map(l => '\t' + l), `\t${name} = ${r.s}`); } };
    if (p.type === 'ArrayPattern') p.elements.forEach((x, i) => { if (!x) return; if (x.type === 'RestElement') return one(x.argument, `${src}.slice(${i})`); one(x, t.tup && t.tup[i] && !(x.type === 'AssignmentPattern') ? `${src}[${i}]` : `JS.at(${src}, ${i})`, t.tup ? t.tup[i] : t.e); });
    else p.properties.forEach(x => { if (x.type === 'RestElement') return one(x.argument, `JS.sin(${src}, [${p.properties.filter(y => y.key).map(y => q(y.key.name)).join(', ')}])`); const nm = x.key.name ?? String(x.key.value); one(x.value, x.computed ? `JS.g(${src}, ${this.v(x.key)})` : only(t, K.OBJ) || only(t, K.CLS) ? `${src}.${mn(nm)}` : only(t, K.DICT) ? `${src}.get(${q(nm)})` : `JS.g(${src}, ${q(nm)})`, NONE); });
    return out;
  }
  // --- Colecciones y funciones ---
  arrx(n) { if (!n.elements.some(x => x && x.type === 'SpreadElement')) return this.a(this.wrap('[', n.elements.map(x => x ? this.v(x) : 'null'), ']')); if (n.elements.length === 1) { const x = n.elements[0].argument, t = x.t || NONE; if (only(t, K.ARR)) return this.a(this.P(this.ex(x), 20) + '.duplicate()'); return this.js('lista', this.v(x)); } const parts = []; let run = []; const fl = () => { if (run.length) parts.push('[' + run.join(', ') + ']'); run = []; }; for (const x of n.elements) if (x.type === 'SpreadElement') { fl(); const t = x.argument.t || NONE; parts.push(only(t, K.ARR) ? this.P(this.ex(x.argument), 13) : `JS.lista(${this.v(x.argument)})`); } else run.push(this.v(x)); fl(); return this.a(parts.join(' + '), 13); }
  wrap(a, L, b) { const s = a + L.join(', ') + b; if (s.length < 150 && !s.includes('\n') || L.length < 2) return s; let out = a + '\n', line = '\t'; for (const x of L) { if (x.includes('\n') || line.length + x.length > 150) { if (line.trim()) out += line.trimEnd() + '\n'; line = '\t'; if (x.includes('\n')) { out += '\t' + x.replace(/\n/g, '\n\t') + ',\n'; continue; } } line += x + ', '; } if (line.trim()) out += line.trimEnd() + '\n'; return out + b; }
  objx(n) {
    if (!n.properties.length) return this.a('{}'); const self = n.properties.some(p => p.type === 'Property' && /Function/.test(p.value.type) && !p.value.arrow && this.usesThis(p.value));
    let yo = null, oldYo = this.yo; if (self) { yo = this.path || this.tmp('_yo'); }
    const parts = [], fl = r => { if (r.length) parts.push(r); }; let run = []; const lua = n.properties.every(p => p.type === 'Property' && !p.computed && isId(p.key.name ?? String(p.key.value))); const late = [];
    for (const p of n.properties) {
      if (p.type === 'SpreadElement') { fl(run); run = []; const t = p.argument.t || NONE; parts.push(only(t, K.DICT) ? this.v(p.argument) : `JS.dic(${this.v(p.argument)})`); continue; }
      if (p.kind === 'get') { this.warn(p, 'getter en un objeto suelto'); }
      const k = p.computed ? this.key(p.key) : lua ? (p.key.name ?? String(p.key.value)) : q(p.key.name ?? String(p.key.value)); const op = this.path; this.path = op && !p.computed ? op + (isId(p.key.name ?? '') ? '.' + p.key.name : `[${q(p.key.name ?? String(p.key.value))}]`) : null; const fnp = /Function/.test(p.value.type) && !p.value.arrow; let v; if (fnp && this.usesThis(p.value) && self) { this.yo = yo; this.lname = (p.key.name ?? 'f'); if (this.path || op) { v = this.v(p.value); } else { const [s, pr] = this.sub(() => this.v(p.value)); late.push(...pr, `${yo}[${q(p.key.name ?? String(p.key.value))}] = ${s}`); this.yo = oldYo; this.path = op; continue; } this.yo = oldYo; } else { this.lname = p.key.name ?? String(p.key.value ?? 'f'); v = this.v(p.value); } this.path = op; run.push(lua ? `${k} = ${v}` : `${k}: ${v}`);
    }
    fl(run); const fmt = L => this.wrap(lua ? '{ ' : '{', L, lua ? ' }' : '}'); let s; if (parts.length === 1 && Array.isArray(parts[0])) s = fmt(parts[0]); else if (!parts.length) s = '{}'; else s = `JS.une([${parts.map(x => Array.isArray(x) ? '{' + x.map(y => y).join(', ') + '}' : x).join(', ')}])`;
    if (late.length) { this.pre.push(`var ${yo} = ${s}`, ...late); return this.a(yo); } return this.a(s);
  }
  usesThis(fn) { if (fn.ut !== undefined) return fn.ut; let r = false; const go = (n, top) => { if (r || !n) return; if (Array.isArray(n)) return n.forEach(x => go(x)); if (n.type === 'ThisExpression') { r = true; return; } if (!top && (n.type === 'FunctionExpression' || n.type === 'FunctionDeclaration')) return; for (const k in n) { if (['b', 't', 'up', 'file', 'owner', 'prop', 'de', 'dictOwner'].includes(k)) continue; const v = n[k]; if (v && typeof v === 'object' && (v.type || Array.isArray(v))) go(v); } }; go(fn, true); return fn.ut = r; }
  caps(fn) { let r = false; const go = n => { if (r || !n) return; if (Array.isArray(n)) return n.forEach(go); if (n.type === 'Identifier' && n.b) { let f = n.b.fn; let inside = false; for (let x = f; x; x = x.up) if (x === fn) inside = true; if (!inside) r = true; return; } for (const k in n) { if (['b', 't', 'up', 'file', 'owner', 'prop', 'de', 'dictOwner'].includes(k)) continue; const v = n[k]; if (v && typeof v === 'object' && (v.type || Array.isArray(v))) go(v); } }; go(fn); return r; }
  params(fn, extra = 0) { // firma y prólogo
    const sig = [], pro = [], n = Math.max(fn.params.length, fn.params.some(p => p.type === 'RestElement') ? 0 : Math.min(extra, 12)); for (let i = 0; i < n; i++) {
      let p = fn.params[i]; if (!p) { sig.push(`_${this.tmp('x')} = null`); continue; } if (p.type === 'RestElement') { const id = this.nameOf(p.argument.b); sig.push('...' + id + ': Array'); if (this.boxed(p.argument.b)) this.warn(fn, 'resto capturado'); continue; }
      let def = null; if (p.type === 'AssignmentPattern') { def = p.right; p = p.left; } if (p.type === 'Identifier') { const b = p.b, s = this.nameOf(b), lit = def && (def.type === 'Literal' && !def.regex || def.type === 'UnaryExpression' && def.argument.type === 'Literal'); sig.push(`${s} = ${lit ? this.v(def) : 'null'}`); if (def) { const [r, pr] = this.sub(() => this.ex(def)); if (r.s !== 'null') pro.push(`if ${s} == null:`, ...pr.map(l => '\t' + l), `\t${s} = ${r.s}`); } if (this.boxed(b)) pro.push(`${s} = [${s}]`); }
      else { const s = this.tmp('_p'); sig.push(`${s} = null`); if (def) { const [r, pr] = this.sub(() => this.ex(def)); pro.push(`if ${s} == null:`, ...pr.map(l => '\t' + l), `\t${s} = ${r.s}`); } pro.push(...this.unpack(p, s, NONE)); }
    } return [sig, pro];
  }
  body(fn, extra) { // cuerpo de una función ya abierta: [firma, líneas]
    const [sig, pro] = this.params(fn, extra); let L = [...pro]; if (fn.body.type === 'BlockStatement') L.push(...this.block(fn.body.body)); else { const e = fn.body, [r, p] = this.sub(() => this.voidx(e) ? this.exprStmt(e) : this.ex(e)); L.push(...p, ...(Array.isArray(r) ? r : ['return ' + r.s])); } if (!L.length || L.every(x => /^\t*#/.test(x))) L.push('pass'); return [sig, L];
  }
  voidx(e) { return e.type === 'AssignmentExpression' && false || e.type === 'UnaryExpression' && e.operator === 'void'; }
  lambda(fn) {
    const up = this.C; const captured = this.caps(fn), name = this.lname; this.lname = null; const ut = this.usesThis(fn);
    const save = { pre: this.pre, safes: this.safes, loop: this.loopk, path: this.path, sw: this.sw }; this.pre = []; this.loopk = null; this.path = null; this.sw = null; this.open(fn); if (up) this.C.n = up.n; const [sig, L] = this.body(fn, fn.argc); const used = this.C.used; this.C = up; Object.assign(this, { pre: save.pre, safes: save.safes, loopk: save.loop, path: save.path, sw: save.sw }); if (up && captured) for (const u of used) up.used.add(u);
    if (this.top && !captured && !(ut && this.yo && !/^[A-Z]/.test(this.yo))) { if (L.length === 1 && !L[0].includes('\n') && L[0].startsWith('return ') && L[0].length < 170) return this.a(`func(${sig.join(', ')}): ${L[0]}`, 1); let base = '_' + mn(name || 'f'), s = base, i = 2; const pf = (this.path || '').replace(/\W+/g, '_'); if (pf) { base = '_' + pf.replace(/^_/, ''); s = base; } while (this.lifted.has(s)) s = base + '_' + i++; this.lifted.set(s, [`static func ${s}(${sig.join(', ')}):`, ...this.ind(L)]); return this.a(s); }
    if (L.length === 1 && !L[0].includes('\n')) return this.a(`func(${sig.join(', ')}): ${L[0]}`, 1);
    const v = this.C ? this.tmp('_f' + (name ? '_' + name.replace(/\W/g, '') : '')) : '_f'; this.pre.push(`var ${v} = func(${sig.join(', ')}):`, ...this.ind(L)); return this.a(v);
  }
  ind(L) { return L.map(l => '\t' + l.replace(/\n/g, '\n\t')); }
  newx(n) {
    const c = n.callee.name, A = n.arguments; if (this.W.cl.has(c)) return this.a(`${this.cn(c)}.new(${A.map(x => this.v(x)).join(', ')})`); switch (c) {
      case 'Map': case 'WeakMap': return A[0] ? this.js('mapa', this.v(A[0])) : this.a('{}'); case 'Set': case 'WeakSet': return A[0] ? this.js('conjunto', this.v(A[0])) : this.a('{}');
      case 'Float32Array': case 'Float64Array': return this.js('f32', this.v(A[0])); case 'Uint8Array': case 'Uint8ClampedArray': return this.js('u8', this.v(A[0])); case 'Int32Array': case 'Uint32Array': case 'Int16Array': return this.js('i32a', this.v(A[0])); case 'Array': return this.js('nueva', this.v(A[0])); case 'Error': return this.a(this.v(A[0])); case 'Date': return this.js('fecha', ...A.map(x => this.v(x))); case 'Event': return this.a(`Evento.new(${A.map(x => this.v(x)).join(', ')})`);
    } this.warn(n, 'new desconocido'); return this.a('null');
  }
  args(A, fn) { if (A.some(x => x.type === 'SpreadElement')) return null; let L = A; if (fn && !fn.params.some(p => p.type === 'RestElement') && L.length > fn.params.length) L = L.slice(0, fn.params.length); return L.map(x => this.v(x)); }
  spreadArr(A) { return this.arrx({ type: 'ArrayExpression', elements: A }).s; }
  one(t) { return t && t.f && t.f.size === 1 ? [...t.f][0] : null; }
  callx(n) {
    const c = n.callee, A = n.arguments, sp = A.some(x => x.type === 'SpreadElement'); if (n.optional) return this.chain(n);
    if (c.type === 'Super') return this.a('super(' + this.args(A).join(', ') + ')');
    if (c.type === 'Identifier') {
      if (c.b) { const s = this.ident(c).s, al = c.b.fnode; void al; return sp ? this.a(`${s}.callv(${this.spreadArr(A)})`) : this.a(`${s}.call(${this.fnArgs(c.t, A).join(', ')})`); }
      const g = this.W.glob.get(c.name); if (g && g.kind === 'fn') { const r = this.gref(c.name); if (sp) { const rest = g.fn.params.findIndex(p => p.type === 'RestElement'); void rest; return this.a(`JS.v(${r}, ${this.spreadArr(A)})`); } return this.a(`${r}(${this.args(A, g.fn).join(', ')})`); } if (this.cfg.ref[c.name]) return this.a(sp ? `${this.cfg.ref[c.name]}.callv(${this.spreadArr(A)})` : `${this.cfg.ref[c.name]}(${this.args(A).join(', ')})`); if (g) return this.a(`${this.gref(c.name)}.call(${this.args(A).join(', ')})`); return this.globalFn(c.name, A, n);
    }
    if (c.type === 'MemberExpression' && !c.computed) return this.method(n, c, A, sp);
    if (c.type === 'MemberExpression') { const t = c.object.t || NONE; if (only(t, K.CLS | K.OBJ | K.NUL)) return this.js('metodo', this.v(c.object), this.v(c.property), sp ? this.spreadArr(A) : '[' + this.args(A).join(', ') + ']'); }
    const f = this.ex(c); if (sp) return this.a(`JS.v(${f.s}, ${this.spreadArr(A)})`); return f.p < 20 || !(c.t && c.t.f) ? this.js('c', f.s, '[' + this.args(A).join(', ') + ']') : this.a(`${f.s}.call(${this.fnArgs(c.t, A).join(', ')})`);
  }
  fnArgs(t, A) { return this.args(A); }
  method(n, c, A, sp) {
    const nm = c.property.name, oN = c.object, t = oN.t || NONE;
    if (oN.type === 'Super') return this.a(`super.${mn(nm)}(${this.args(A).join(', ')})`);
    if (oN.type === 'Identifier' && !oN.b && !this.W.glob.has(oN.name)) { const r = this.lib(oN.name, nm, A, n, sp); if (r) return r; }
    if (nm === 'call' && may(t, K.FN)) { return this.a(`${this.P(this.ex(oN), 20)}.call(${this.args(A.slice(1)).join(', ')})`); }
    if (only(t, K.CLS | K.OBJ | K.NUL)) { // método o propiedad que guarda una función
      const names = [...(t.v || []), ...(t.c || [])].map(x => x.replace('new ', '')); let fn = null, isM = true; for (const x of names) { const m = this.W.member(x, nm); if (m && m.fn) fn = m.fn; else if (!this.cfg.mano[x] && !(this.cfg.manoClase && this.cfg.manoClase.has(x))) isM = false; } const o = this.P(this.ex(oN), 20);
      if (isM) return sp ? this.a(`JS.v(${o}.${mn(nm)}, ${this.spreadArr(A)})`) : this.a(`${o}.${mn(nm)}(${this.args(A, names.length === 1 ? fn : null).join(', ')})`); if (this.cfg.hazte && names.length === 1 && !this.W.S.has(this.W.ps(names[0], nm))) this.warn(n, 'método que no existe'); return sp ? this.a(`JS.v(${o}.${mn(nm)}, ${this.spreadArr(A)})`) : this.a(`${o}.${mn(nm)}.call(${this.args(A).join(', ')})`);
    }
    const r = this.builtin(n, c, A, sp, t); if (r) return r;
    if (only(t, K.DICT | K.NUL)) { const o = this.P(this.ex(oN), 20), f = `${o}${isId(nm) ? '.' + nm : `[${q(nm)}]`}`; return sp || A.length > (this.W.caben[nm] ?? 99) ? this.a(`JS.v(${f}, ${sp ? this.spreadArr(A) : '[' + this.args(A).join(', ') + ']'})`) : this.a(`${f}.call(${this.args(A).join(', ')})`); }
    return this.js('metodo', this.v(oN), q(nm), sp ? this.spreadArr(A) : '[' + this.args(A).join(', ') + ']');
  }
  fnLit(a) { return a && /Function/.test(a.type); }
  builtin(n, c, A, sp, t) {
    const nm = c.property.name, oN = c.object, o = () => this.P(this.ex(oN), 20), v = i => A[i] ? this.v(A[i]) : null, ar = only(t, K.ARR | K.NUL) && may(t, K.ARR), stt = only(t, K.STR | K.NUL) && may(t, K.STR), mp = only(t, K.MAP | K.NUL) && may(t, K.MAP), se = only(t, K.SET | K.NUL) && may(t, K.SET), any = may(t, K.ANY) || !t.m || !(ar || stt || mp || se); const el = t.e || NONE, prim = only(el, K.NUM | K.STR | K.BOOL | K.NUL | K.OBJ);
    if (nm === 'toFixed') return this.js('fijo', this.num(oN).s, v(0) || '0'); if (nm === 'toLocaleString') return this.js('miles', this.v(oN)); if (nm === 'toString' && !A.length) return this.js('s', this.v(oN)); if (nm === 'toString') return this.js('base', this.v(oN), v(0));
    if (only(t, K.RE | K.NUL) && may(t, K.RE)) return nm === 'test' ? this.js('prueba', this.v(oN), v(0)) : this.js('caza', this.v(oN), v(0));
    if (ar) switch (nm) {
      case 'push': if (sp) return A.length === 1 ? this.a(`${o()}.append_array(${this.lista(A[0].argument)})`) : this.a(`${o()}.append_array(${this.spreadArr(A)})`); if (A.length === 1) return this.a(`${o()}.append(${v(0)})`); return this.a(`${o()}.append_array([${A.map(x => this.v(x)).join(', ')}])`);
      case 'pop': return this.a(o() + '.pop_back()'); case 'shift': return this.a(o() + '.pop_front()'); case 'unshift': if (A.length === 1 && !sp) return this.a(`${o()}.push_front(${v(0)})`); return this.js('delante', o(), this.spreadArr(A));
      case 'includes': if (prim) return this.a(`${o()}.has(${v(0)})`); return this.js('incluye', o(), v(0)); case 'indexOf': if (prim) return this.a(`${o()}.find(${v(0)})`); return this.js('indice', o(), v(0));
      case 'slice': return A.length ? this.a(`${o()}.slice(${A.map(x => only(x.t || NONE, K.INT) ? this.v(x) : `int(${this.v(x)})`).join(', ')})`) : this.a(o() + '.duplicate()'); case 'join': return this.js('une_txt', o(), v(0) ?? '","'); case 'reverse': return this.js('reves', o());
      case 'at': return this.js('en', o(), v(0)); case 'concat': return this.a(`${o()} + JS.lista(${v(0)})`, 13); case 'flat': return this.js('plano', o()); case 'keys': return this.a(`range(${o()}.size())`); case 'entries': return this.js('pares', o()); case 'values': return this.ex(oN);
      case 'splice': return this.js('empalma', o(), v(0), v(1) ?? 'null', this.spreadArr(A.slice(2))); case 'fill': return this.js('llena', o(), v(0), ...(A[1] ? [v(1)] : []), ...(A[2] ? [v(2)] : []));
      case 'some': case 'filter': case 'map': case 'every': case 'find': case 'findIndex': case 'flatMap': case 'forEach': case 'sort': case 'reduce': {
        const f = A[0]; if (f && this.fnLit(f) && (f.params.length === 1 || nm !== 'map' && nm !== 'filter' && f.params.length <= 1) && ['some', 'filter', 'map', 'every'].includes(nm)) { f.argc = 1; const L = this.v(f); return this.a(`${o()}.${{ some: 'any', filter: 'filter', map: 'map', every: 'all' }[nm]}(${L})`); }
        if (nm === 'filter' && f && f.type === 'Identifier' && f.name === 'Boolean') return this.js('llenos', o()); if (nm === 'sort' && !f) return this.js('ordena', o()); const h = { some: 'alguno', filter: 'filtra', map: 'mapea', every: 'todos', find: 'busca', findIndex: 'busca_i', flatMap: 'aplana', forEach: 'cada', sort: 'ordena', reduce: 'reduce' }[nm]; if (f && this.fnLit(f)) f.argc = f.params.length; const F = f.type === 'Identifier' && !f.b && ['String', 'Number', 'Boolean'].includes(f.name) ? { String: 'JS.s', Number: 'JS.num', Boolean: 'JS.t' }[f.name] : this.v(f); return this.js(h, o(), F, ...(A[1] ? [v(1)] : []));
      }
    }
    if (stt) switch (nm) {
      case 'split': if (A[0].regex) return this.js('parte', o(), v(0)); return A[0].type === 'Literal' && A[0].value === '' ? this.js('letras', o()) : this.a(`JS.corta(${o()}, ${v(0)})`); case 'slice': return this.js('trozo', o(), v(0), ...(A[1] ? [v(1)] : [])); case 'substring': return this.js('trozo', o(), v(0), ...(A[1] ? [v(1)] : [])); case 'includes': return this.a(`${o()}.contains(${v(0)})`); case 'indexOf': return this.a(`${o()}.find(${A.map(x => this.v(x)).join(', ')})`); case 'startsWith': return this.a(`${o()}.begins_with(${v(0)})`); case 'endsWith': return this.a(`${o()}.ends_with(${v(0)})`); case 'toUpperCase': return this.a(o() + '.to_upper()'); case 'toLowerCase': return this.a(o() + '.to_lower()'); case 'trim': return this.a(o() + '.strip_edges()'); case 'repeat': return this.a(`${o()}.repeat(${v(0)})`); case 'charCodeAt': case 'codePointAt': return this.a(`${o()}.unicode_at(${v(0) ?? 0})`); case 'charAt': return this.js('letra', o(), v(0)); case 'padStart': return this.js('relleno', o(), v(0), v(1) ?? '" "'); case 'padEnd': return this.js('relleno_d', o(), v(0), v(1) ?? '" "');
      case 'replace': case 'replaceAll': if (this.fnLit(A[1])) A[1].argc = A[1].params.length; return this.js(nm === 'replace' ? 'cambia' : 'cambia_todo', o(), v(0), v(1)); case 'match': return this.js('caza', v(0), o()); case 'matchAll': return this.js('cazas', v(0), o()); case 'normalize': return this.ex(oN); case 'localeCompare': return this.a(`${o()}.naturalnocasecmp_to(${v(0)})`); case 'at': return this.js('letra', o(), v(0));
    }
    if (mp || se) switch (nm) { case 'get': return this.a(`${o()}.get(${this.mk(A[0])})`); case 'set': return this.js('mete', o(), this.mk(A[0]), v(1)); case 'add': return this.js('mete', o(), this.mk(A[0]), 'true'); case 'has': return this.a(`${o()}.has(${this.mk(A[0])})`); case 'delete': return this.a(`${o()}.erase(${this.mk(A[0])})`); case 'clear': return this.a(`${o()}.clear()`); case 'keys': return this.a(`${o()}.keys()`); case 'values': return se ? this.a(`${o()}.keys()`) : this.a(`${o()}.values()`); case 'entries': return this.js('entradas', o()); case 'forEach': if (this.fnLit(A[0])) A[0].argc = A[0].params.length; return se ? this.js('cada', o() + '.keys()', v(0)) : this.js('cada_m', o(), v(0)); }
    if (any && !only(t, K.DICT | K.NUL)) return null; return null;
  }
  mk(n) { const t = n.t || NONE; return only(t, K.FLT | K.INT) && may(t, K.FLT) ? `JS.ki(${this.v(n)})` : this.v(n); }
  lista(x) { const t = x.t || NONE; return only(t, K.ARR) ? this.v(x) : `JS.lista(${this.v(x)})`; }
  globalFn(nm, A, n) { const v = i => A[i] ? this.v(A[i]) : 'null'; switch (nm) { case 'Array': return this.js('nueva', v(0)); case 'parseInt': return this.js('entero', v(0), ...(A[1] ? [v(1)] : [])); case 'parseFloat': return this.js('decimal', v(0)); case 'Number': return this.js('num', v(0)); case 'String': return this.js('s', v(0)); case 'Boolean': return this.js('t', v(0)); case 'isNaN': return this.a(`is_nan(${this.num(A[0]).s})`); case 'setTimeout': case 'clearTimeout': case 'setInterval': case 'clearInterval': case 'requestAnimationFrame': case 'cancelAnimationFrame': case 'structuredClone': case 'encodeURIComponent': case 'atob': case 'btoa': case 'matchMedia': case 'addEventListener': case 'getComputedStyle': case 'fetch': return this.js(nm, ...A.map(x => this.v(x))); } this.warn(n, 'función desconocida'); return this.js(nm, ...A.map(x => this.v(x))); }
  lib(o, nm, A, n, sp) {
    const v = i => A[i] ? this.v(A[i]) : 'null', x = i => this.num(A[i]).s;
    if (o === 'Math') switch (nm) {
      case 'floor': return only(A[0].t, K.INT) ? this.ex(A[0]) : this.a(`floori(${x(0)})`); case 'ceil': return this.a(`ceili(${x(0)})`); case 'round': return only(A[0].t, K.INT) ? this.ex(A[0]) : this.a(`floori(${this.P(this.num(A[0]), 13)} + 0.5)`); case 'trunc': return this.a(`int(${x(0)})`);
      case 'min': case 'max': if (sp) return this.js(nm + '_de', this.spreadArr(A)); if (A.length === 1) return this.ex(A[0]); return this.a(`${nm}(${A.map(y => this.num(y).s).join(', ')})`);
      case 'abs': case 'sign': case 'sqrt': case 'sin': case 'cos': case 'tan': case 'asin': case 'acos': case 'atan': case 'exp': case 'log': return this.a(`${nm}(${x(0)})`); case 'atan2': case 'pow': return this.a(`${nm}(${x(0)}, ${x(1)})`);
      case 'hypot': return A.length === 2 && !sp ? this.js('hypot', x(0), x(1)) : this.js('hypot_de', this.spreadArr(A)); case 'random': return this.js('azar'); case 'imul': return this.js('imul', this.int(A[0]).s, this.int(A[1]).s); case 'log2': return this.a(`(log(${x(0)}) / log(2.0))`); case 'log10': return this.a(`(log(${x(0)}) / log(10.0))`); case 'cbrt': return this.a(`pow(${x(0)}, 1.0 / 3.0)`); case 'tanh': return this.a(`tanh(${x(0)})`);
    }
    if (o === 'Object') { const t = A[0].t || NONE, d = only(t, K.DICT), s = () => this.P(this.ex(A[0]), 20); switch (nm) { case 'keys': return d ? this.a(s() + '.keys()') : this.js('claves', v(0)); case 'values': return d ? this.a(s() + '.values()') : this.js('valores', v(0)); case 'entries': return this.js('entradas', v(0)); case 'assign': return this.js('asigna', v(0), this.spreadArr(A.slice(1))); case 'create': return this.js('hereda', v(0)); case 'defineProperty': this.warn(n, 'defineProperty'); return this.a('null'); case 'fromEntries': return this.js('de_entradas', this.lista(A[0])); case 'freeze': return this.ex(A[0]); case 'hasOwn': return this.js('tiene', v(0), v(1)); } }
    if (o === 'Array') { if (nm === 'isArray') return this.js('es_lista', v(0)); if (nm === 'from') { if (A[1] && this.fnLit(A[1])) A[1].argc = A[1].params.length; if (A[0].type === 'ObjectExpression') { const l = A[0].properties[0].value; return A[1] ? this.js('hazte', this.v(l), v(1)) : this.js('nueva', this.v(l)); } return A[1] ? this.js('mapea', this.lista(A[0]), v(1)) : this.js('lista', v(0)); } }
    if (o === 'JSON') return this.js(nm === 'parse' ? 'json_lee' : 'json_txt', ...A.map(y => this.v(y))); if (o === 'performance' && nm === 'now') return this.js('ahora'); if (o === 'Date') return this.js('reloj'); if (o === 'Number') return nm === 'isFinite' ? this.js('finito', v(0)) : nm === 'isInteger' ? this.js('es_entero', v(0)) : this.js('num', v(0)); if (o === 'String') return nm === 'fromCharCode' ? this.a(`char(${v(0)})`) : this.warn(n, 'String.' + nm); if (o === 'console') return this.js('di', '[' + A.map(y => this.v(y)).join(', ') + ']'); if (o === 'localStorage') return this.a(`Almacen.${{ getItem: 'lee', setItem: 'guarda', removeItem: 'borra' }[nm]}(${A.map(y => this.v(y)).join(', ')})`);
    return null;
  }
  // --- Sentencias ---
  block(L) { const out = []; for (const s of L) out.push(...this.stmt(s)); return out; }
  bl(s) { const L = s ? (s.type === 'BlockStatement' ? this.block(s.body) : this.stmt(s)) : []; if (!L.some(x => !/^\t*#/.test(x))) L.push('pass'); return this.ind(L); }
  stmt(s) { const c = this.before(s); const old = this.pre; this.pre = []; const r = this.stmt0(s); const p = this.pre; this.pre = old; return [...c, ...p, ...r]; }
  stmt0(n) {
    switch (n.type) {
      case 'EmptyStatement': return [];
      case 'BlockStatement': return this.block(n.body);
      case 'ExpressionStatement': return this.exprStmt(n.expression);
      case 'VariableDeclaration': { const out = []; for (const d of n.declarations) { const [L, p] = this.sub(() => this.decl(d)); out.push(...p, ...L); } return out; }
      case 'FunctionDeclaration': { const nm = this.nameOf(n.id.b), box = this.boxed(n.id.b), out = []; if (box) out.push(`var ${nm} = [null]`); this.lname = n.id.name; const top = this.top; this.top = false; const s = this.v(n); this.top = top; out.push(...this.pre); this.pre = []; out.push(box ? `${nm}[0] = ${s}` : `var ${nm} = ${s}`); return out; }
      case 'ReturnStatement': { if (this.contRet) { const out = n.argument && !this.simple(n.argument) ? this.exprStmt(n.argument) : []; return [...out, ...this.contU(), 'continue']; } if (!n.argument) return ['return']; const a = n.argument; const r = this.ex(a); return ['return ' + r.s]; }
      case 'IfStatement': return this.ifs(n);
      case 'ForStatement': return this.fors(n);
      case 'ForOfStatement': return this.forof(n);
      case 'ForInStatement': { const id = n.left.declarations[0].id, t = n.right.t || NONE, s = only(t, K.DICT) ? this.v(n.right) : `JS.claves(${this.v(n.right)})`, i = this.nameOf(id.b); return this.loop([], () => [`for ${i} in ${s}:`, ...this.boxLoop(id.b, i), ...this.bl(n.body)]); }
      case 'WhileStatement': { const [c, p] = this.sub(() => this.tr(n.test)); return this.loop([], () => p.length ? ['while true:', ...this.ind([...p, `if not ${this.P(c, 6)}:`, '\tbreak']), ...this.bl(n.body)] : [`while ${c.s}:`, ...this.bl(n.body)]); }
      case 'DoWhileStatement': { return this.loop([], () => { const b = this.bl(n.body), [c, p] = this.sub(() => this.tr(n.test)); return ['while true:', ...b, ...this.ind([...p, `if not ${this.P(c, 6)}:`, '\tbreak'])]; }); }
      case 'BreakStatement': if (this.sw) { this.warn(n, 'break dentro de switch'); } return ['break'];
      case 'ContinueStatement': return [...this.contU(), 'continue'];
      case 'SwitchStatement': return this.sws(n);
      case 'ThrowStatement': return [`push_error(${this.v(n.argument)})`, 'return'];
      case 'TryStatement': { const L = this.block(n.block.body); if (n.finalizer) L.push(...this.block(n.finalizer.body)); if (n.handler && n.handler.body.body.length) this.warn(n, 'catch con cuerpo'); return L.length ? L : ['pass']; }
      case 'ClassDeclaration': return [];
    } this.warn(n, 'sentencia sin traducir ' + n.type); return ['pass'];
  }
  boxLoop(b, i) { if (!this.boxed(b)) return []; const s = this.uniq(b.name + '_c'); b.g = s; return [`\tvar ${s} = [${i}]`]; }
  contU() { return this.loopk ? this.loopk.map(x => x) : []; }
  loop(upd, f) { const o = this.loopk, sw = this.sw, cr = this.contRet; this.loopk = upd; this.sw = null; if (!this.keepRet) this.contRet = false; this.keepRet = false; const r = f(); this.loopk = o; this.sw = sw; this.contRet = cr; return r; }
  decl(d) {
    if (d.id.type !== 'Identifier') { const i = d.init, t = i.t || NONE; if (d.id.type === 'ArrayPattern' && i.type === 'ArrayExpression' && !i.elements.some(x => !x || x.type === 'SpreadElement') && d.id.elements.every(x => x && x.type === 'Identifier') && d.id.elements.length <= i.elements.length) { return d.id.elements.map((x, k) => { const v = this.v(i.elements[k]), s = this.nameOf(x.b); return `var ${s} = ${this.boxed(x.b) ? `[${v}]` : v}`; }); } const s = i.type === 'Identifier' && i.b && !this.boxed(i.b) ? this.ident(i).s : this.tmp('_d'); const out = i.type === 'Identifier' && i.b && !this.boxed(i.b) ? [] : [`var ${s} = ${this.v(i)}`]; return [...out, ...this.unpack(d.id, s, t)]; }
    const b = d.id.b, box = this.boxed(b), nm = this.nameOf(b); if (box && b.early) { this.lname = b.name; const out = [`var ${nm} = [null]`]; if (d.init) { const [v, p] = this.sub(() => this.v(d.init)); out.push(...p, `${nm}[0] = ${v}`); } return out; }
    this.lname = b.name; const v = d.init ? this.v(d.init) : 'null'; this.lname = null; return [`var ${nm} = ${box ? `[${v}]` : v}`];
  }
  exprStmt(e) {
    switch (e.type) {
      case 'AssignmentExpression': return this.assignS(e);
      case 'UpdateExpression': return this.updateS(e);
      case 'SequenceExpression': return e.expressions.flatMap(x => { const [r, p] = this.sub(() => this.exprStmt(x)); return [...p, ...r]; });
      case 'LogicalExpression': { const c = e.operator === '??' ? this.a(this.P(this.ex(e.left), 9) + ' == null') : this.tr(e.left), [r, p] = this.sub(() => this.exprStmt(e.right)); return [`if ${e.operator === '||' ? 'not ' + this.P(c, 6) : c.s}:`, ...this.ind([...p, ...r].length ? [...p, ...r] : ['pass'])]; }
      case 'ConditionalExpression': { const c = this.tr(e.test), [a, pa] = this.sub(() => this.exprStmt(e.consequent)), [b, pb] = this.sub(() => this.exprStmt(e.alternate)); const A = [...pa, ...a], B = [...pb, ...b]; return [`if ${c.s}:`, ...this.ind(A.length ? A : ['pass']), ...(B.length ? ['else:', ...this.ind(B)] : [])]; }
      case 'UnaryExpression': if (e.operator === 'delete') return this.del(e.argument); return this.exprStmt(e.argument);
      case 'Identifier': case 'Literal': case 'MemberExpression': case 'ThisExpression': return [];
      case 'ChainExpression': { const x = e.expression, sp = []; let y = x; while (y && (y.type === 'MemberExpression' || y.type === 'CallExpression')) { sp.push(y); y = y.type === 'MemberExpression' ? y.object : y.callee; } const k = sp.map(s => s.optional).lastIndexOf(true); void k; const r = this.ex(e); const m = /^(.*) if (.*) != null else null$/s.exec(r.s); if (m && r.p === 3) return [`if ${m[2]} != null:`, '\t' + m[1]]; return /^\w+$/.test(r.s) ? [] : [r.s]; }
      case 'CallExpression': { const fe = this.forEachS(e); if (fe) return fe; const r = this.ex(e); return /^[\w.]+$/.test(r.s) || r.p < 19 && !/\(/.test(r.s) ? [] : r.p < 19 ? [`JS.nada(${r.s})`] : [r.s]; }
      case 'AwaitExpression': return [this.ex(e).s];
      case 'ArrowFunctionExpression': case 'FunctionExpression': return [];
    } const r = this.ex(e); return [`JS.nada(${r.s})`];
  }
  forEachS(e) { // lista.forEach(x => …) pasa a ser un bucle de verdad
    const c = e.callee; if (c.type !== 'MemberExpression' || c.computed || c.property.name !== 'forEach' || e.optional || c.optional) return null; const f = e.arguments[0], t = c.object.t || NONE; if (!f || !this.fnLit(f) || !f.arrow || f.params.length > 2 || f.params.some(p => p.type === 'RestElement') || !only(t, K.ARR)) return null; let bad = false; const go = (n, lp) => { if (!n || bad) return; if (Array.isArray(n)) return n.forEach(x => go(x, lp)); if (/Function/.test(n.type)) return; if (n.type === 'ReturnStatement' && lp) { bad = true; return; } const l2 = lp || /^For|While/.test(n.type); for (const k in n) { if (['b', 't', 'up', 'file', 'owner', 'prop', 'de', 'dictOwner'].includes(k)) continue; const v = n[k]; if (v && typeof v === 'object' && (v.type || Array.isArray(v))) go(v, l2); } }; go(f.body.type === 'BlockStatement' ? f.body.body : f.body, false); if (bad) return null;
    const [p, ix] = f.params; const s = this.v(c.object); for (const b of this.allB(f)) if (b.fn === f) b.cap = b.refs.some(r => false) || this.capIn(b, f);
    this.contRet0 = this.contRet; this.keepRet = true; const oldR = this.contRet; const out = this.loop([], () => { this.contRet = true; const L = []; let head; if (ix) { const a = /^[\w.]+$/.test(s) ? s : (() => { const a = this.tmp('_l'); L.push(`var ${a} = ${s}`); return a; })(), i = this.nameOf(ix.b); head = [`for ${i} in ${a}.size():`]; const inner = p.type === 'Identifier' ? [`var ${this.nameOf(p.b)} = ${this.boxed(p.b) ? `[${a}[${i}]]` : `${a}[${i}]`}`] : (() => { const d = this.tmp('_d'); return [`var ${d} = ${a}[${i}]`, ...this.unpack(p, d, t.e || NONE)]; })(); head.push(...this.ind(inner)); } else { const q1 = p ? (p.type === 'Identifier' ? this.nameOf(p.b) : this.tmp('_d')) : this.tmp('_n'); head = [`for ${q1} in ${s}:`]; if (p && p.type !== 'Identifier') head.push(...this.ind(this.unpack(p, q1, t.e || NONE))); else if (p) head.push(...this.boxLoop(p.b, q1)); } const body = f.body.type === 'BlockStatement' ? this.bl(f.body) : this.ind((() => { const [r, pr] = this.sub(() => this.exprStmt(f.body)); const Z = [...pr, ...r]; return Z.length ? Z : ['pass']; })()); return [...L, ...head, ...body]; }); this.contRet = oldR; return out;
  }
  allB(f) { const S = new Set(); const go = n => { if (!n) return; if (Array.isArray(n)) return n.forEach(go); if (n.type === 'Identifier' && n.b) S.add(n.b); for (const k in n) { if (['b', 't', 'up', 'file', 'owner', 'prop', 'de', 'dictOwner'].includes(k)) continue; const v = n[k]; if (v && typeof v === 'object' && (v.type || Array.isArray(v))) go(v); } }; go(f); return S; }
  capIn() { return true; } // prudente: si se reasigna y lo usa una función interior, va en caja
  ifs(n) { const c = this.tr(n.test), out = [`if ${c.s}:`, ...this.bl(n.consequent)]; if (n.alternate) { if (n.alternate.type === 'IfStatement') { const [L, p] = this.sub(() => this.ifs(n.alternate)); const cm = this.before(n.alternate.test); if (!p.length && !cm.length) { out.push('el' + L[0], ...L.slice(1)); return out; } out.push('else:', ...this.ind([...cm, ...p, ...L])); } else { const L = this.bl(n.alternate); if (!(L.length === 1 && L[0] === '\tpass')) out.push('else:', ...L); } } return out; }
  assigned(b, node) { let r = false; const go = n => { if (!n || r) return; if (Array.isArray(n)) return n.forEach(go); if (n.type === 'AssignmentExpression' && n.left.b === b || n.type === 'UpdateExpression' && n.argument.b === b) { r = true; return; } if (n.type === 'AssignmentExpression' && /Pattern/.test(n.left.type) && this.F.src.slice(n.left.start, n.left.end).includes(b.name)) { r = true; return; } for (const k in n) { if (['b', 't', 'up', 'file', 'owner', 'prop', 'de', 'dictOwner'].includes(k)) continue; const v = n[k]; if (v && typeof v === 'object' && (v.type || Array.isArray(v))) go(v); } }; go(node); return r; }
  stable(e, body) { // ¿vale lo mismo durante todo el bucle?
    if (e.type === 'Literal') return true; if (e.type === 'Identifier') return e.b ? !this.assigned(e.b, body) : !(this.W.glob.get(e.name) || {}).mut; if (e.type === 'BinaryExpression') return this.stable(e.left, body) && this.stable(e.right, body); if (e.type === 'UnaryExpression') return this.stable(e.argument, body); if (e.type === 'CallExpression' && e.callee.type === 'MemberExpression' && e.callee.object.name === 'Math') return e.arguments.every(a => this.stable(a, body));
    if (e.type === 'MemberExpression' && !e.computed) { const s = this.src(e.object).replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), b = this.src(body); if (e.property.name === 'length') return !new RegExp(s + '\\s*(\\.(push|splice|shift|pop|unshift)\\b|=[^=]|\\.length\\s*=)').test(b); return !new RegExp(s + '\\.' + e.property.name + '\\s*([-+*/|&]?=[^=]|\\+\\+|--)').test(b) && this.stable(e.object, body); } return false;
  }
  fors(n) {
    const i = n.init, t = n.test, u = n.update; if (i && i.type === 'VariableDeclaration' && t && t.type === 'BinaryExpression' && /^[<>]=?$/.test(t.operator) && t.left.type === 'Identifier' && u && i.declarations[0].id.type === 'Identifier' && t.left.b === i.declarations[0].id.b) {
      const d = i.declarations[0], b = d.id.b; let step = null; if (u.type === 'UpdateExpression' && u.argument.b === b) step = u.operator === '++' ? 1 : -1; else if (u.type === 'AssignmentExpression' && u.left.b === b && (u.operator === '+=' || u.operator === '-=') && only(u.right.t || NONE, K.INT) && u.right.type === 'Literal') step = u.operator === '+=' ? u.right.value : -u.right.value;
      const up = t.operator[0] === '<'; if (step && (step > 0) === up && only(d.init.t || NONE, K.INT) && !this.assigned(b, n.body) && this.stable(t.right, n.body)) {
        const rt = t.right.t || NONE, isI = only(rt, K.INT); const pre = []; for (const e of i.declarations.slice(1)) { const [L, p] = this.sub(() => this.decl(e)); pre.push(...p, ...L); } let a = this.v(d.init), z = this.ex(t.right); if (!isI) z = this.a(up ? (t.operator === '<' ? `ceili(${z.s})` : `floori(${z.s})`) : (t.operator === '>' ? `floori(${z.s})` : `ceili(${z.s})`)); let zs = z.s; if (t.operator === '<=') zs = /^-?\d+$/.test(zs) ? String(+zs + 1) : this.P(z, 13) + ' + 1'; if (t.operator === '>=') zs = /^-?\d+$/.test(zs) ? String(+zs - 1) : this.P(z, 13) + ' - 1';
        const nm = this.nameOf(b), old = this.safes; this.safes = new Set(old || []); if (a === '0' || /^\d+$/.test(a)) { let r = t.right; if (r.type === 'Identifier' && r.b && r.b.alias0) r = r.b.alias0; if (r.type === 'Identifier' && r.b && r.b.node && r.b.node.init && r.b.node.init.type === 'MemberExpression' && r.b.node.init.property.name === 'length') r = r.b.node.init; if (r.type === 'MemberExpression' && r.property.name === 'length' && t.operator === '<') this.safes.add(this.src(r.object) + '|' + b.id); }
        const rg = step === 1 ? (a === '0' ? (/^[\w.]+(\(\))?$/.test(zs) || /^\d+$/.test(zs) ? zs : `range(${zs})`) : `range(${a}, ${zs})`) : `range(${a}, ${zs}, ${step})`; const out = this.loop([], () => [`for ${nm} in ${rg}:`, ...this.boxLoop(b, nm), ...this.bl(n.body)]); this.safes = old; return [...pre, ...out];
      }
    }
    const out = []; if (i) { if (i.type === 'VariableDeclaration') for (const d of i.declarations) { const [L, p] = this.sub(() => this.decl(d)); out.push(...p, ...L); } else out.push(...this.exprStmt(i)); }
    const old = this.safes; if (t && i && i.type === 'VariableDeclaration' && t.type === 'BinaryExpression' && t.operator === '<' && t.left.type === 'Identifier' && t.right.type === 'MemberExpression' && t.right.property.name === 'length') { this.safes = new Set(old || []); }
    const [c, p] = this.sub(() => t ? this.tr(t) : this.a('true')), [uu, pu] = this.sub(() => u ? this.exprStmt(u) : []); const U = [...pu, ...uu]; const r = this.loop(U, () => { const B = this.bl(n.body).filter(x => x !== '\tpass'); return p.length ? ['while true:', ...this.ind([...p, `if not ${this.P(c, 6)}:`, '\tbreak']), ...B, ...this.ind(U)] : [`while ${c.s}:`, ...B, ...this.ind(U)]; }); this.safes = old; if (r.length === 1) r.push('\tpass'); return [...out, ...r];
  }
  forof(n) {
    const t = n.right.t || NONE, id = n.left.type === 'VariableDeclaration' ? n.left.declarations[0].id : n.left; const E = this.W.iter(t); let s; const r = n.right;
    if (only(t, K.ARR | K.SET | K.STR | K.NUL)) s = this.v(r); else if (only(t, K.MAP)) s = this.v(r); else s = `JS.lista(${this.v(r)})`;
    const mut = r.type === 'MemberExpression' && new RegExp(this.src(r).replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '\\.(push|splice|shift|unshift|delete|add)\\b').test(this.src(n.body)); if (mut) this.warn(n, 'se modifica lo que se recorre');
    if (r.type === 'CallExpression' && r.callee.type === 'MemberExpression' && r.callee.property.name === 'entries' && r.callee.object.name === 'Object' && id.type === 'ArrayPattern' && id.elements.length === 2 && id.elements[0]) { const o = r.arguments[0], ot = o.t || NONE; if (only(ot, K.DICT) && id.elements[0].type === 'Identifier') { const os = this.simple(o) ? this.v(o) : this.hold(o, '_o').s; const k = this.nameOf(id.elements[0].b); return this.loop([], () => [`for ${k} in ${os}:`, ...(id.elements[1] ? this.ind(this.unpack({ type: 'ArrayPattern', elements: [id.elements[1]] }, `[${os}[${k}]]`, { m: K.ARR, tup: [ot.e || NONE] }).map(l => l.replace(/\[(.*)\[(\w+)\]\]\[0\]/, '$1[$2]').replace(/JS\.at\(\[(.*)\[(\w+)\]\], 0\)/, '$1[$2]'))) : []), ...this.bl(n.body)]); } }
    if (only(t, K.MAP) && id.type === 'ArrayPattern') { const os = this.simple(r) ? s : this.hold(r, '_o').s, k = id.elements[0] && id.elements[0].type === 'Identifier' ? this.nameOf(id.elements[0].b) : this.tmp('_k'); return this.loop([], () => [`for ${k} in ${os}:`, ...(id.elements[0] && id.elements[0].type !== 'Identifier' ? this.ind(this.unpack(id.elements[0], k, E.tup ? E.tup[0] : NONE)) : []), ...(id.elements[1] ? this.ind(id.elements[1].type === 'Identifier' ? [`var ${this.nameOf(id.elements[1].b)} = ${this.boxed(id.elements[1].b) ? `[${os}[${k}]]` : `${os}[${k}]`}`] : this.unpack(id.elements[1], `${os}[${k}]`, t.e || NONE)) : []), ...this.bl(n.body)]); }
    if (only(t, K.MAP)) s = `JS.entradas(${s})`;
    if (id.type === 'Identifier') { const nm = this.nameOf(id.b); return this.loop([], () => [`for ${nm} in ${s}:`, ...this.boxLoop(id.b, nm), ...this.bl(n.body)]); }
    const d = this.tmp('_d'); return this.loop([], () => [`for ${d} in ${s}:`, ...this.ind(this.unpack(id, d, E)), ...this.bl(n.body)]);
  }
  sws(n) {
    const d = this.simple(n.discriminant) ? this.ex(n.discriminant).s : this.hold(n.discriminant, '_c').s, out = []; let tests = [], first = true, def = null; const lit = n.cases.every(c => !c.test || c.test.type === 'Literal'); out.push(`match ${d}:`); void first;
    n.cases.forEach((c, i) => {
      if (c.test) tests.push(this.v(c.test)); else def = true; if (!c.consequent.length && i < n.cases.length - 1) return; let B = c.consequent; if (B.length === 1 && B[0].type === 'BlockStatement') B = B[0].body; const l = B[B.length - 1]; const ends = x => x && (/^(Break|Return|Continue|Throw)Statement$/.test(x.type) || x.type === 'BlockStatement' && ends(x.body[x.body.length - 1]) || x.type === 'IfStatement' && x.alternate && ends(x.consequent) && ends(x.alternate)); if (!ends(l) && i < n.cases.length - 1) this.warn(c, 'case que cae al siguiente'); if (l && l.type === 'BreakStatement') B = B.slice(0, -1); const o = this.sw, k = this.loopk; this.sw = true; const L = this.block(B); this.sw = o; if (!L.some(x => !/^\t*#/.test(x))) L.push('pass'); out.push('\t' + (def && !tests.length ? '_' : def ? '_' : tests.join(', ')) + ':', ...this.ind(this.ind(L))); tests = []; def = null; void k;
    }); if (!lit) this.warn(n, 'switch con casos calculados'); return out;
  }
}
module.exports = { Emisor, mn, q, isId, RES };
