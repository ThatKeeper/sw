// PIEZAS DE LA INTERFAZ. Todo botón, sello, fotografía o pestaña del juego sale de aquí, para que se vean y suenen igual.
const el = (tag, cls, ...kids) => { const e = document.createElement(tag); if (cls) e.className = cls; e.append(...kids.filter(k => k !== null && k !== undefined && k !== false)); return e; };
const Kit = {
  // kind: main, side, danger, link, tab, pick. snd: lo que suena al pulsar. off: motivo por el que no se puede (se lee y se ve)
  btn(kind, label, fn, { icon, tone, snd = 'uiOk', off, note, sub, badge, id, on } = {}) {
    const b = el('button', 'k-' + kind + (on ? ' on' : ''), icon && Icons.el(icon, tone || (kind === 'main' ? 'hueso' : 'bronce')), el('span', 'lbl', label, sub && el('small', '', sub)), note && el('i', 'note', note), badge && el('b', 'badge', String(badge)));
    if (id) b.id = id; b.dataset.snd = snd; if (off) { b.setAttribute('aria-disabled', 'true'); b.dataset.off = off; b.title = off; } b.onclick = e => { if (off) { Sfx.play('uiNo'); Kit.shake(b); UI.say(off); return; } fn && fn(e); }; return b;
  },
  shake(b) { b.classList.remove('nope'); void b.offsetWidth; b.classList.add('nope'); },
  frame(cv, cls = '', cap) { cv.classList.add('pix'); return el('figure', 'photo ' + cls, cv, cap && el('figcaption', '', cap)); },
  photo(id, cap, dark) { return this.frame(Materials.portrait(id, dark), 'face' + (dark ? ' dark' : ''), cap); },
  stamp(txt, tone = 'rojo') { return el('span', 'stamp s-' + tone, txt); },
  redact(n) { return el('span', 'redact', ...Array.from({ length: n }, (_, i) => { const s = el('i'); s.style.width = 3 + (i * 37 + n * 13) % 6 + 'em'; return s; })); },
  meter(v, max, tone = 'bronce') { const m = el('span', 'meter t-' + tone), k = el('i'); k.style.width = clamp(v / max, 0, 1) * 100 + '%'; m.append(k); return m; },
  kbd(code) { const k = el('kbd', '', Keys.label(code)); k.dataset.key = code; return k; },
  stat(icon, tone, txt) { return el('span', 'stat', Icons.el(icon, tone), txt); },
  empty(txt) { return el('p', 'empty', txt); },
  // Lista a la izquierda y ficha a la derecha: al elegir una fila cambia la ficha sin rehacer la lista
  split(rows, { sel, show, cls = '' }) {
    const side = el('div', 'side'), page = el('div', 'page'); let cur = null; const open = (b, r, quiet) => { if (cur === b) return; if (cur) { cur.classList.remove('on'); cur.setAttribute('aria-current', 'false'); } cur = b; b.classList.add('on'); b.setAttribute('aria-current', 'true'); b.querySelector('.badge')?.remove(); page.replaceChildren(...[show(r)].flat().filter(Boolean)); page.scrollTop = 0; page.classList.remove('turn'); void page.offsetWidth; page.classList.add('turn'); if (!quiet) Sfx.play('uiHoja'); };
    let first = null; for (const r of rows) { if (r.el) { side.append(r.el); continue; } if (r.head) { side.append(el('h4', '', r.head)); continue; } const b = el('button', 'rowbtn ' + (r.cls || ''), r.pic || r.icon && Icons.el(r.icon, r.tone || 'hueso'), el('span', 'lbl', r.label, r.sub && el('small', '', r.sub)), r.fresh && el('b', 'badge', 'nuevo')); b.dataset.snd = ''; b.onclick = () => open(b, r); b.addEventListener('focus', () => open(b, r, !b.matches(':focus') || Kit.mute)); b.dataset.id = r.id; if (r.css) b.style.cssText = r.css; (r.into || side).append(b); if (!first || r.id === sel) first = first && r.id !== sel ? first : [b, r]; }
    if (first) { open(first[0], first[1], true); first[0].dataset.first = 1; } return el('div', 'split ' + cls, side, page);
  },
};
// NAVEGACIÓN con flechas o cruceta: busca el control más cercano en esa dirección; si no hay, sigue el orden de lectura.
const Nav = {
  items(root) { return [...root.querySelectorAll('button, input, select, [data-nav]')].filter(b => !b.disabled && !b.hidden && b.offsetParent && b.tabIndex >= 0); },
  root() { const d = document.body.dataset; if (d.opts) return $('opts'); return { title: document.querySelector(Title.view === 'inicio' ? '#title .home' : `#title [data-name=${Title.view}]`), pause: $('pause'), dead: $('dead'), menu: $('menu'), talk: $('talkAsk'), fin: $('fin'), debug: $('debug') }[Game.mode] || null; },
  go(dx, dy, root = this.root()) {
    if (!root) return false; const L = this.items(root), a = document.activeElement; if (!L.length) return false; if (!L.includes(a)) { L[0].focus(); return true; }
    if (dx && a.type === 'range') { a.value = +a.value + dx * (+a.step > 1 ? +a.step : 5); a.dispatchEvent(new Event('input', { bubbles: true })); return true; } if (dx && a.tagName === 'SELECT') { const n = clamp(a.selectedIndex + dx, 0, a.options.length - 1); if (n !== a.selectedIndex) { a.selectedIndex = n; a.dispatchEvent(new Event('input', { bubbles: true })); a.dispatchEvent(new Event('change', { bubbles: true })); Sfx.play('uiMueve'); } return true; }
    const r = a.getBoundingClientRect(), cx = r.left + r.width / 2, cy = r.top + r.height / 2; let best = null; for (const b of L) { if (b === a) continue; const q = b.getBoundingClientRect(), x = q.left + q.width / 2 - cx, y = q.top + q.height / 2 - cy, ov = dx ? Math.min(r.bottom, q.bottom) - Math.max(r.top, q.top) : Math.min(r.right, q.right) - Math.max(r.left, q.left), f = dx ? x * dx : y * dy, off = ov > 4 ? 0 : -ov; const gap = dx ? (dx > 0 ? q.left - r.right : r.left - q.right) : (dy > 0 ? q.top - r.bottom : r.top - q.bottom); if (gap < -Math.min(dx ? r.width : r.height, dx ? q.width : q.height) * 0.5 || f <= 2) continue; const d = Math.max(0, gap) + off * 3 + (dx ? Math.abs(y) : Math.abs(x)) * 0.12; if (!best || d < best.d) best = { b, d }; }
    if (!best) { if (dx) return false; const i = L.indexOf(a); best = { b: L[(i + dy + L.length) % L.length] }; } best.b.focus(); best.b.scrollIntoView({ block: 'nearest', inline: 'nearest' }); return true;
  },
};
// Un solo cursor para ratón, teclado y mando: pasar por encima también selecciona. Y cada gesto suena.
document.addEventListener('mouseover', e => { const b = e.target.closest?.('.menu button, .k-main, .k-side, .k-danger, .k-link, .slot, .menu [role=button]'); if (b && document.activeElement !== b && Game.mode !== 'debug') b.focus({ preventScroll: true }); });
document.addEventListener('focusin', e => { if (Kit.mute || Game.mode === 'play' || Game.mode === 'debug' || !e.target.matches('button, select, input, [data-nav]')) return; const now = performance.now(); if (now - (Kit.said || 0) > 45) { Kit.said = now; Sfx.play('uiMueve'); } });
document.addEventListener('click', e => { const b = e.target.closest?.('button'); if (b && b.dataset.snd && b.getAttribute('aria-disabled') !== 'true') Sfx.play(b.dataset.snd); }, true);
