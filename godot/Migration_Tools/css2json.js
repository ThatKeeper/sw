// CSS -> datos para el motor de interfaz de Godot. Desarma los atajos (font, margin, border...) y ordena las reglas por especificidad.
// Uso: node css2json.js   (escribe Godot_Project/data/interfaz/estilos.json)
const fs = require('fs'), path = require('path'), R = path.join(__dirname, '../..'), OUT = path.join(__dirname, '../Godot_Project/data/interfaz');
const parte = (s, sep) => { const o = []; let n = 0, q = '', c = ''; for (const ch of s) { if (q) { if (ch === q) q = ''; c += ch; continue; } if (ch === '"' || ch === "'") { q = ch; c += ch; continue; } if (ch === '(' || ch === '[') n++; if (ch === ')' || ch === ']') n--; if (!n && (sep === ' ' ? /\s/.test(ch) : ch === sep)) { if (c.trim()) o.push(c.trim()); c = ''; } else c += ch; } if (c.trim()) o.push(c.trim()); return o; };
const LADOS = ['top', 'right', 'bottom', 'left'], cuatro = v => { const a = parte(v, ' '); return [a[0], a[1] ?? a[0], a[2] ?? a[0], a[3] ?? a[1] ?? a[0]]; };
const ESTILOB = /^(solid|dashed|double|none|dotted)$/, esLargo = t => /^-?[\d.]/.test(t) || /^(calc|min|max|clamp|env)\(/.test(t);
const fuera = new Set(['cursor', 'user-select', '-webkit-user-select', 'touch-action', 'will-change', 'appearance', 'scrollbar-color', 'scrollbar-width', 'overscroll-behavior', 'color-scheme', 'caret-color', '-webkit-tap-highlight-color', '-webkit-touch-callout', '-webkit-overflow-scrolling', 'list-style', 'box-sizing', 'overflow-wrap', 'break-inside', 'background-attachment', 'font-variant-numeric']);
function abre(p, v) {
  const o = {}; const imp = / *!important$/.test(v); v = v.replace(/ *!important$/, '');
  if (p.startsWith('--')) o[p] = v; else switch (p) {
    case 'margin': case 'padding': cuatro(v).forEach((x, i) => o[`${p}-${LADOS[i]}`] = x); break;
    case 'inset': cuatro(v).forEach((x, i) => o[LADOS[i]] = x); break; case 'margin-inline': o['margin-left'] = o['margin-right'] = v; break;
    case 'border': case 'border-top': case 'border-right': case 'border-bottom': case 'border-left': { let w = '3px', s = 'none', c = 'currentColor'; for (const t of parte(v, ' ')) if (ESTILOB.test(t)) s = t; else if (esLargo(t)) w = t; else c = t; if (v === '0') w = '0'; for (const l of p === 'border' ? LADOS : [p.slice(7)]) { o[`border-${l}-width`] = s === 'none' && v !== '0' ? '0' : w; o[`border-${l}-style`] = s; o[`border-${l}-color`] = c; } break; }
    case 'border-color': cuatro(v).forEach((x, i) => o[`border-${LADOS[i]}-color`] = x); break; case 'border-style': cuatro(v).forEach((x, i) => o[`border-${LADOS[i]}-style`] = x); break;
    case 'font': { if (v === 'inherit') { o['font-family'] = 'inherit'; break; } const t = parte(v, ' '); o['font-weight'] = '400'; o['font-style'] = 'normal'; o['line-height'] = 'normal'; let i = 0; for (; i < t.length; i++) { if (/^\d00$|^bold$/.test(t[i])) o['font-weight'] = t[i]; else if (t[i] === 'italic') o['font-style'] = 'italic'; else if (t[i] !== 'normal') break; } const [z, lh] = parte(t[i], '/'); o['font-size'] = z; if (lh) o['line-height'] = lh; o['font-family'] = t.slice(i + 1).join(' '); break; }
    case 'flex': { const t = parte(v, ' '); if (v === 'none') [o['flex-grow'], o['flex-shrink'], o['flex-basis']] = ['0', '0', 'auto']; else if (t.length === 1) [o['flex-grow'], o['flex-shrink'], o['flex-basis']] = [t[0], '1', '0px']; else [o['flex-grow'], o['flex-shrink'], o['flex-basis']] = [t[0], t[1], t[2] || '0px']; break; }
    case 'gap': { const t = parte(v, ' '); o['row-gap'] = t[0]; o['column-gap'] = t[1] || t[0]; break; }
    case 'place-content': o['align-content'] = o['justify-content'] = v; break;
    case 'outline': { for (const t of parte(v, ' ')) if (t === 'none') o['outline-width'] = '0'; else if (esLargo(t)) o['outline-width'] = t; else if (!ESTILOB.test(t)) o['outline-color'] = t; break; }
    case 'background': o.background = v; o['background-color'] = ''; o['background-image'] = ''; o['background-size'] = ''; break;
    default: if (!fuera.has(p)) o[p] = v;
  }
  return [o, imp];
}
// selector -> lista de compuestos de derecha a izquierda: [combinador, {tag,id,cls,attr,pse,...}]
function compuesto(s) {
  const o = {}; let i = 0; const lee = () => { const m = /^[\w-]+/.exec(s.slice(i)); i += m[0].length; return m[0]; };
  while (i < s.length) { const c = s[i]; if (c === '*') { i++; } else if (c === '#') { i++; o.id = lee(); } else if (c === '.') { i++; (o.cls ||= []).push(lee()); }
    else if (c === '[') { const j = s.indexOf(']', i), [k, v] = s.slice(i + 1, j).split('='); (o.attr ||= []).push(v === undefined ? [k] : [k, v.replace(/^["']|["']$/g, '')]); i = j + 1; }
    else if (c === ':') { const dos = s[i + 1] === ':'; i += dos ? 2 : 1; const n = lee(); let arg = null; if (s[i] === '(') { let q = 1, j = i + 1; while (q) { if (s[j] === '(') q++; if (s[j] === ')') q--; j++; } arg = s.slice(i + 1, j - 1); i = j; }
      if (dos) o.el = n; else if (n === 'root') o.tag = 'html'; else if (n === 'is' || n === 'where') (o.is ||= []).push(parte(arg, ',').map(selector)); else if (n === 'not') (o.no ||= []).push(...parte(arg, ',').map(selector)); else if (n === 'has') (o.has ||= []).push(...parte(arg, ',').map(selector)); else (o.pse ||= []).push(n === 'focus-visible' ? 'focus' : n); }
    else o.tag = lee().toLowerCase(); }
  return o;
}
function selector(s) { s = s.trim().replace(/\s*([>~+])\s*/g, ' $1 '); const t = parte(s, ' '), o = []; let comb = ''; for (const x of t) { if (/^[>~+]$/.test(x)) { comb = x; continue; } o.push([o.length ? comb || ' ' : '', compuesto(x)]); comb = ''; } return o.map((x, i) => [i + 1 < o.length ? o[i + 1][0] : '', x[1]]).reverse(); }
const mas = (a, b) => a.map((v, i) => v + b[i]), peor = L => L.reduce((a, b) => (a[0] - b[0] || a[1] - b[1] || a[2] - b[2]) >= 0 ? a : b, [0, 0, 0]);
const peso = S => S.reduce((a, [, c]) => { let p = [c.id ? 1 : 0, (c.cls || []).length + (c.attr || []).length + (c.pse || []).length + (c.tag === 'html' ? 1 : 0), (c.tag && c.tag !== 'html' ? 1 : 0) + (c.el ? 1 : 0)]; for (const L of c.is || []) p = mas(p, peor(L.map(peso))); for (const L of c.no || []) p = mas(p, peso(L)); for (const L of c.has || []) p = mas(p, peso(L)); return mas(a, p); }, [0, 0, 0]);
const reglas = [], cuadros = {}; let n = 0;
function lee(css, media) { let i = 0; while (i < css.length) { const a = css.indexOf('{', i); if (a < 0) break; const cab = css.slice(i, a).trim(); let q = 1, j = a + 1; while (q) { if (css[j] === '{') q++; if (css[j] === '}') q--; j++; } const cue = css.slice(a + 1, j - 1); i = j;
  if (cab.startsWith('@media')) lee(cue, cab.slice(6).trim()); else if (cab.startsWith('@keyframes')) { const F = []; let k = 0; const re = /([^{}]+)\{([^}]*)\}/g; let m; while ((m = re.exec(cue))) { const d = Object.assign({}, ...decl(m[2]).map(x => x[0])); for (const p of m[1].split(',')) { const t = p.trim(); F.push([t === 'from' ? 0 : t === 'to' ? 1 : parseFloat(t) / 100, d]); } } cuadros[cab.slice(10).trim()] = F.sort((a, b) => a[0] - b[0]); }
  else if (cab.startsWith('@')) continue; else { const D = {}, I = {}; for (const [o, imp] of decl(cue)) Object.assign(imp ? I : D, o); for (const s of parte(cab, ',')) { if (/::-(webkit|moz)/.test(s)) continue; const S = selector(s), p = peso(S); reglas.push({ s: S, d: D, ...(Object.keys(I).length ? { i: I } : {}), ...(media ? { m: media } : {}), p: p[0] * 10000 + p[1] * 100 + p[2], n: n++ }); } } } }
const decl = t => parte(t, ';').map(d => { const k = d.indexOf(':'); return abre(d.slice(0, k).trim(), d.slice(k + 1).trim().replace(/\s+/g, ' ')); });
for (const f of ['base', 'pantallas', 'fogata', 'hud', 'tactil']) lee(fs.readFileSync(path.join(R, 'css', f + '.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, ''), '');
lee(fs.readFileSync(path.join(__dirname, 'godot.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, ''), ''); // añadidos de esta edición
reglas.sort((a, b) => a.p - b.p || a.n - b.n); fs.mkdirSync(OUT, { recursive: true });
const attrs = new Set(); JSON.stringify(reglas, (k, v) => { if (k === 'attr') v.forEach(a => attrs.add(a[0])); return v; });
fs.writeFileSync(path.join(OUT, 'estilos.json'), '{"attrs":' + JSON.stringify([...attrs]) + ',\n"reglas":[\n' + reglas.map(r => JSON.stringify(r)).join(',\n') + '\n],\n"cuadros":' + JSON.stringify(cuadros, null, 1) + '}\n');
// Cuerpo de la página, tal cual, sin los scripts
fs.writeFileSync(path.join(OUT, 'pantallas.html'), fs.readFileSync(path.join(R, 'index.html'), 'utf8').replace(/[\s\S]*<body[^>]*>/, '').replace(/<script[\s\S]*?<\/script>|<!--[\s\S]*?-->/g, '').replace(/<\/body>[\s\S]*/, '').replace(/\n{2,}/g, '\n').trim() + '\n');
console.log(reglas.length, 'reglas', Object.keys(cuadros).length, 'animaciones', [...attrs].join(' '));
