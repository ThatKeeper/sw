// TRADUCTOR JS -> GDScript de Deadwood Gospel.  node traduce.js [destino]
// Miembros que el juego distingue entre «todavía sin poner» y cero (x ?? ..., x !== undefined)
const NULOS = new Set('idle quietT miraT rodeaT altoT blinkCd rollCd bellCd ammo lift phase idx aim ve life mx0 my0'.split(' '));
const fs = require('fs'), path = require('path'); const { Mundo, K, only, may } = require('./analisis'), { Emisor, mn, q } = require('./emite'), cfg = require('./config');
const RAIZ = path.resolve(__dirname, '../../..'), SAL = process.argv[2] || path.resolve(__dirname, '../../Godot_Project');
const choca = new Set(fs.readFileSync(path.join(__dirname, 'clases-godot.txt'), 'utf8').split('\n')); cfg.choca = choca;
const lista = [...fs.readFileSync(path.join(RAIZ, 'index.html'), 'utf8').matchAll(/src="js\/([^"]+)"/g)].map(m => m[1]).filter(f => !cfg.MANO.includes(f));
const W = new Mundo(cfg); const leer = fs.readFileSync; const base = path.join(RAIZ, 'js');
fs.readFileSync = function (p, ...a) { let s = leer.call(fs, p, ...a); const f = path.relative(base, String(p)).replace(/\\/g, '/'); for (const [r, t] of cfg.parches[f] || []) { const s2 = s.replace(r, t); if (s2 === s) console.log('PARCHE SIN EFECTO', f, String(r)); s = s2; } return s; };
W.load(base, lista); W.traza = !!process.env.TRAZA; if (process.env.VER) W.mira = new Set(process.env.VER.split(',')); const vueltas = W.infer(); console.log('archivos', lista.length, 'vueltas de inferencia', vueltas);
if (W.traza) { const D = []; const vis = (n, nom) => { if (!n || typeof n !== 'object') return; if (Array.isArray(n)) return n.forEach(x => vis(x, nom)); if (/Function/.test(n.type || '')) { nom = n.named || nom + '>'; n.params.forEach(p => { const q = p.type === 'AssignmentPattern' ? p.left : p; if (q.b && may(W.slot('b' + q.b.id), K.ANY)) D.push((n.owner ? n.owner.name + '.' : '') + nom + '(' + q.name + ')'); }); } for (const k in n) if (!['b', 't', 'up', 'file', 'owner', 'prop', 'de', 'dictOwner', 'fnode', 'node'].includes(k)) vis(n[k], nom); }; for (const F of W.files) { vis(F.ast.body, F.f); } fs.writeFileSync('/tmp/claude-0/s/737059215106/scratchpad/anyp.txt', D.join('\n')); fs.writeFileSync('/tmp/claude-0/s/737059215106/scratchpad/raices.txt', [...W.raices.values()].join('\n')); console.log('parámetros sin tipo', D.length); fs.writeFileSync('/tmp/claude-0/s/737059215106/scratchpad/any.txt', W.orig.map(o => o.join(' | ')).join('\n')); }
if (process.env.VER) for (const k of process.env.VER.split(',')) { const t = W.slot(k), f = (t, d) => Object.keys(K).filter(n => n !== 'NUM' && t.m & K[n]).join('|') + (t.e && d < 2 ? '<' + f(t.e, d + 1) + '>' : '') + (t.c ? '{' + [...t.c] + '}' : ''); console.log(k, f(t, 0), t.s ? t.s.size : ''); }
const E = new Emisor(W, cfg), out = new Map(), pon = (p, L) => out.has(p) ? console.log('CHOCAN', p) : out.set(p, L.join('\n').replace(/[ \t]+$/gm, '') + '\n');
const clase = n => cfg.clase(n);
const snake = n => n.replace(/([a-z])([A-Z])/g, '$1_$2').toLowerCase(); let ocupados = null; // el módulo y su clase principal suelen llamarse igual: el módulo cede el nombre
const rutaMod = F => { ocupados ||= new Set([...W.cl.values()].map(C => `${cfg.ruta(C.g.file.f)}/${snake(clase(C.name))}.gd`)); const p = `${cfg.ruta(F.f)}/${cfg.archivo(F.f)}`; return ocupados.has(p + '.gd') ? p + '_datos.gd' : p + '.gd'; };
const simple = v => v && (v.type === 'Literal' && !v.regex || v.type === 'UnaryExpression' && v.argument.type === 'Literal' || v.type === 'ArrayExpression' && !v.elements.length || v.type === 'ObjectExpression' && !v.properties.length);
const usan = (n, S) => { if (!n) return; if (Array.isArray(n)) return n.forEach(x => usan(x, S)); if (n.type === 'MemberExpression' && !n.computed && n.object.type === 'ThisExpression') S.add(n.property.name); for (const k in n) { if (['b', 't', 'up', 'file', 'owner', 'prop', 'de', 'dictOwner'].includes(k)) continue; const v = n[k]; if (v && typeof v === 'object' && (v.type || Array.isArray(v))) usan(v, S); } };
const cab = (F) => { const c = []; let e = 0; for (const x of F.com) { if (x.done || F.src.slice(e, x.s).trim()) break; c.push('## ' + x.text.trim()); x.done = true; e = x.e; } return c; };
const titulo = new Map(W.files.map(F => [F, cab(F)]));
function metodo(C, F, nm, fn, stat, pre = '') { // una función con nombre
  E.F = F; E.mod = F.mod; E.top = false; E.yo = null; E.path = null; E.own = C; E.pre = []; E.C = null; E.open(fn); if (C) for (const m of miembros(C)) E.C.used.add(m); E.cBase = fn.prop ? fn.prop.start : fn.start; const c = []; if (fn.prop || fn.key) { const a = E.coms(F, inicioLinea(F, (fn.prop || fn).start), (fn.prop || fn).start); c.push(...a); } const nl = F.src.indexOf('\n', fn.end); if (/^[\s;,)}]*\/\//.test(F.src.slice(fn.end, nl < 0 ? undefined : nl))) c.push(...E.coms(F, fn.end, nl < 0 ? F.src.length : nl)); const [sig, L] = E.body(fn, fn.argc); E.C = null; return [...c, `${stat ? 'static ' : ''}func ${pre}${nm}(${sig.join(', ')}):`, ...E.ind(L), ''];
}
const inicioLinea = (F, p) => { let a = F.src.lastIndexOf('\n', p - 1) + 1; while (a > 0) { const b = F.src.lastIndexOf('\n', a - 2) + 1, l = F.src.slice(b, a).trim(); if (l.startsWith('//')) a = b; else break; } return a; };
const miembros = C => { if (C.todo) return C.todo; const S = new Set(); for (let D = C; D; D = D.sup && W.cl.get(D.sup)) { for (const m of [...D.M.keys(), ...D.P.keys(), ...D.G.keys()]) S.add(mn(m)); for (const m of D.decl || []) S.add(mn(m)); } for (const k of W.S.keys()) if (k.startsWith(raizC(C) + '.')) S.add(mn(k.slice(raizC(C).length + 1))); return C.todo = S; };
const raizC = C => { while (C.sup && W.cl.get(C.sup)) C = W.cl.get(C.sup); return C.name; };
E.miembros = miembros;
const arranque = []; // orden de carga
for (const F of W.files) {
  E.F = F; E.mod = F.mod; const L = [], V = [], A = [], fns = []; E.lifted = new Map();
  for (const n of F.ast.body) {
    if (n.patched && n.expression.type === 'CallExpression') { const o = n.expression, C = W.cl.get((o.arguments[0].object || o.arguments[0]).name); if (!C.sing) continue; for (const p of o.arguments[1].properties) if (p.de) { (C.extra ||= []).push([F, p]); } A.push(`${clase(C.name)}._arranca_${F.mod}()`); C.partes ||= new Set(); C.partes.add(F); continue; } if (n.patched) continue;
    if (n.type === 'FunctionDeclaration') { fns.push(...metodo(null, F, E.gname(n.id.name), n, true)); continue; }
    if (n.type === 'ClassDeclaration') continue;
    if (n.type === 'VariableDeclaration') {
      for (const d of n.declarations) {
        const g = d.id.type === 'Identifier' ? W.glob.get(d.id.name) : null; if (g && g.kind === 'sing') { A.push(`${clase(g.name)}._arranca()`); continue; } if (g && g.kind === 'fn') { d.init.prop = n; fns.push(...metodo(null, F, E.gname(g.name), d.init, true)); continue; }
        E.top = true; E.yo = null; E.own = null; E.C = null; E.open({ params: [] }); E.pre = []; const c = E.coms(F, inicioLinea(F, n.start), n.start); const nl = F.src.indexOf('\n', n.end); if (/^[\s;,)}]*\/\//.test(F.src.slice(n.end, nl))) c.push(...E.coms(F, n.end, nl));
        if (g) { const nm = E.gname(g.name); V.push(...c, `static var ${nm}${simple(d.init) ? ' = ' + E.v(d.init) : ''}`); if (d.init && !simple(d.init)) { E.path = `${F.mod}.${nm}`; E.lname = nm; const s = E.v(d.init); E.path = null; A.push(...E.pre, `${nm} = ${s}`); } }
        else { for (const x of d.id.elements) if (x) V.push(`static var ${E.gname(x.name)}`); const s = E.v(d.init); A.push(...E.pre, `var _d${d.start} = ${s}`, ...d.id.elements.map((x, i) => x && `${E.gname(x.name)} = _d${d.start}[${i}]`).filter(Boolean)); } E.C = null;
      } continue;
    }
    E.top = true; E.yo = null; E.own = null; E.C = null; E.open({ params: [] }); E.cBase = inicioLinea(F, n.start); E.path = null; const B = E.stmt(n); E.C = null; if (B.some(x => /^\s*(var|for) /.test(x))) { fns.push(`static func _paso_${n.start}():`, ...E.ind(B), ''); A.push(`_paso_${n.start}()`); } else A.push(...B);
  }
  for (const l of E.lifted.values()) fns.push(...l, ''); L.push(`class_name ${F.mod}`, 'extends RefCounted', ...titulo.get(F), `# Procede de js/${F.f}`, '', ...V, '', '', 'static func _arranca():', ...E.ind(A.length ? A : ['pass']), '', '', ...fns); const p = rutaMod(F); pon(p, L); F.salida = p; arranque.push(F.mod);
}
// Herencia: el hijo admite al menos los argumentos del padre, y las propiedades calculadas las declara la raíz
for (const C of W.cl.values()) for (let D = C.sup && W.cl.get(C.sup); D; D = D.sup && W.cl.get(D.sup)) for (const [k, f] of C.M) { const g = D.M.get(k); if (g) { const n = Math.max(f.argc || 0, g.argc || 0, f.params.length, g.params.length); f.argc = g.argc = n; } }
for (const C of W.cl.values()) for (let D = C.sup && W.cl.get(C.sup); D; D = D.sup && W.cl.get(D.sup)) if (!D.sup || !W.cl.get(D.sup)) for (const k of C.G.keys()) if (!D.G.has(k)) (D.calc ||= new Set()).add(k);
const LIT = { num: '0', str: '""' };
for (const C of W.cl.values()) {
  const F = C.g.file, dir = cfg.ruta(F.f), nombre = clase(C.name); const decl = new Set([...(C.decl || [])]); if (!C.sup || !W.cl.get(C.sup)) for (const k of W.S.keys()) if (k.startsWith(C.name + '.')) decl.add(k.slice(C.name.length + 1)); for (const k of C.P.keys()) decl.add(k); for (const k of [...C.M.keys(), ...C.G.keys()]) decl.delete(k); if (C.sup && W.cl.get(C.sup)) { for (const k of [...decl]) { let D = W.cl.get(C.sup); while (D) { decl.delete(k); D = D.sup && W.cl.get(D.sup); } } }
  if (C.sing) {
    E.lifted = new Map(); const V = [], A = new Map([[null, []]]), fns = []; const props = [...C.P.entries()];
    const una = (nm, p, FF) => { E.F = FF; E.mod = FF.mod; E.top = true; E.yo = null; E.own = C; E.C = null; E.open({ params: [] }); E.pre = []; const c = E.coms(FF, inicioLinea(FF, p.start), p.start), nl = FF.src.indexOf('\n', p.end); if (/^[\s;,)}]*\/\//.test(FF.src.slice(p.end, nl < 0 ? undefined : nl))) c.push(...E.coms(FF, p.end, nl)); const v = p.value; const key = p.de || null; if (!A.has(key)) A.set(key, []); if (simple(v)) { V.push(...c, `static var ${mn(nm)} = ${E.v(v)}`); return; } V.push(...c, `static var ${mn(nm)}`); E.path = `${nombre}.${mn(nm)}`; E.lname = nm; const s = E.v(v); E.path = null; A.get(key).push(...E.pre, `${mn(nm)} = ${s}`); E.C = null; };
    for (const [nm, p] of props) { decl.delete(nm); una(nm, p, p.de || F); } for (const nm of decl) V.push(`static var ${mn(nm)}`);
    for (const [nm, g] of C.G) { V.push(`static var ${mn(nm)}:`, '\tget:', `\t\treturn _get_${nm}()`); if (g.set) V.push('\tset(v):', `\t\t_set_${nm}(v)`); fns.push(...metodo(C, g.get.file, nm, Object.assign(g.get, { prop: g.prop }), true, '_get_')); if (g.set) fns.push(...metodo(C, g.set.file, nm, g.set, true, '_set_')); }
    let de = null; for (const [nm, f] of C.M) { const FF = f.de || F; if (FF !== de && (FF !== F || de)) fns.push(`# --- ${FF === F ? 'propio' : 'de js/' + FF.f} ---`, ...(FF === F ? [] : titulo.get(FF).map(x => x.slice(1))), ''); de = FF; fns.push(...metodo(C, FF, mn(nm), f, true)); }
    for (const l of E.lifted.values()) fns.push(...l, ''); const L = [`class_name ${nombre}`, 'extends RefCounted', ...(W.files.find(x => x === F) && F.duena === undefined ? titulo.get(F) : []), `# «${C.name}» en js/${F.f}`, '', ...V, '', '']; F.duena = C.name; for (const [k, a] of A) L.push(`static func _arranca${k ? '_' + k.mod : ''}():`, ...E.ind(a.length ? a : ['pass']), '', ''); for (const k of C.partes || []) if (!A.has(k)) L.push(`static func _arranca_${k.mod}():`, '\tpass', '', ''); L.push(...fns); pon(`${dir}/${nombre.replace(/([a-z])([A-Z])/g, '$1_$2').toLowerCase()}.gd`, L); continue;
  }
  // Clases con instancias. Lo que otros archivos añaden al prototipo va en una cadena de clases, una por archivo.
  const partes = [F]; for (const f of C.M.values()) if (f.de && !partes.includes(f.de)) partes.push(f.de); const nomP = i => i === partes.length - 1 ? nombre : i === 0 ? nombre + 'Base' : nombre + partes[i].mod.slice(1);
  partes.forEach((FF, i) => {
    E.lifted = new Map(); const fns = [], V = []; const mios = [...C.M].filter(([, f]) => (f.de || F) === FF);
    if (i === 0) { for (const k of C.calc || []) { decl.delete(k); V.push(`var ${mn(k)}:`, '\tget:', `\t\treturn _get_${k}()`); fns.push(`func _get_${k}():`, '\treturn null', ''); } for (const nm of decl) { const t = W.slot(C.name + '.' + nm), v = C.P.get(nm); E.F = F; E.mod = F.mod; E.own = C; E.open({ params: [] }); E.pre = []; V.push(`var ${mn(nm)}${v ? ' = ' + E.v(v) : NULOS.has(nm) ? '' : only(t, K.NUM) ? ' = 0' : only(t, K.BOOL) ? ' = false' : ''}`); E.C = null; } for (const [nm, g] of C.G) { if (!C.sup || !W.cl.get(C.sup)) V.push(`var ${mn(nm)}:`, '\tget:', `\t\treturn _get_${nm}()`); fns.push(...metodo(C, F, nm, g.get, false, '_get_')); } if (C.ctor) fns.push(...metodo(C, F, '_init', C.ctor, false)); }
    for (const [nm, f] of mios) fns.push(...metodo(C, FF, mn(nm), f, f.stat));
    if (partes.length > 1) { const S = new Set(); for (const [, f] of mios) usan(f.body, S); if (i === 0 && C.ctor) usan(C.ctor.body, S); const post = [...C.M].filter(([nm, f]) => partes.indexOf(f.de || F) > i && S.has(nm) && !(C.stub ||= new Set()).has(nm)); if (post.length) { fns.push('# Los escriben las clases que heredan de ésta'); for (const [nm, f] of post) { C.stub.add(nm); const n = Math.max(f.params.length, f.argc || 0); fns.push(`func ${mn(nm)}(${Array.from({ length: n }, (_, j) => `_a${j} = null`).join(', ')}):`, '\tpass', ''); } } }
    for (const l of E.lifted.values()) fns.push(...l, ''); const sup = i ? nomP(i - 1) : C.sup ? clase(C.sup) : 'RefCounted'; const nf = nomP(i); pon(`${i ? cfg.ruta(FF.f) : dir}/${nf.replace(/([a-z])([A-Z])/g, '$1_$2').toLowerCase()}.gd`, [`class_name ${nf}`, `extends ${sup}`, ...(i ? titulo.get(FF) : []), `# «${C.name}» en js/${FF.f}`, '', ...V, '', '', ...fns]);
  });
}
pon('scripts/core/arranque_datos.gd', ['class_name ArranqueDatos', 'extends RefCounted', '## Pone en pie las tablas y los sistemas en el mismo orden en que los cargaba la versión web.', '', 'const PASOS := ' + arranque.length, '', 'static func paso(i: int) -> void:', '\tmatch i:', ...arranque.map((m, i) => `\t\t${i}: ${m}._arranca()`)]);
require('./encima')(out);
const antes = path.join(SAL, '.traducidos.json'); if (fs.existsSync(antes)) for (const p of JSON.parse(leer.call(fs, antes, 'utf8'))) if (!out.has(p) && fs.existsSync(path.join(SAL, p))) console.log('SOBRA', p);
let n = 0; for (const [p, s] of out) { const f = path.join(SAL, p); fs.mkdirSync(path.dirname(f), { recursive: true }); if (!fs.existsSync(f) || leer.call(fs, f, 'utf8') !== s) { fs.writeFileSync(f, s); n++; } } fs.writeFileSync(antes, JSON.stringify([...out.keys()].sort(), null, 0));
fs.writeFileSync(path.join(__dirname, 'avisos.txt'), [...W.warn, ...E.nota].join('\n') + '\n'); console.log('escritos', out.size, 'cambiados', n, 'líneas', [...out.values()].reduce((a, s) => a + s.split('\n').length, 0), 'avisos', W.warn.length + E.nota.length);
