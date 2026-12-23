// Teclado y ratón. "hit" contiene pulsaciones pendientes y "up" las liberaciones:
// se consumen en el siguiente paso de simulación, así un toque muy rápido nunca se pierde.
const Input = {
  down: {}, hit: {}, up: {}, mx: 300, my: 120, wheel: 0,
  press(c) { if (!this.down[c]) this.hit[c] = true; this.down[c] = true; },
  release(c) { if (this.down[c]) this.up[c] = true; this.down[c] = false; },
  take(...codes) { let r = false; for (const c of codes) if (this.hit[c]) { this.hit[c] = false; r = true; } return r; },
  takeUp(c) { const r = !!this.up[c]; this.up[c] = false; return r; },
  held(...codes) { return codes.some(c => this.down[c]); },
  flush() { this.hit = {}; this.up = {}; this.wheel = 0; },
  clear() { this.down = {}; this.flush(); },
};
const GAME_KEYS = new Set(['KeyA', 'KeyD', 'KeyW', 'KeyS', 'Space', 'ShiftLeft', 'ShiftRight', 'KeyR', 'KeyE', 'KeyQ', 'KeyF', 'KeyH', 'KeyG', 'KeyV', 'KeyC', 'Digit1', 'Digit2', 'Digit3', 'Digit4',
  'ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Mouse0', 'Mouse1', 'Mouse2']);
// Todo lo que se pulsa pasa por aquí: teclado, botones del ratón y mando (js/ui/controles.js)
function onKey(e) {
  if (Game.mode === 'debug' && e.code !== 'F2' && e.code !== 'Escape') return false;
  const q = { code: Keys.of(e.code), raw: e.code, repeat: !!e.repeat, target: e.target || document.activeElement };
  if (Cine.key(e.code === 'Escape' ? 'Escape' : q.code)) return true;
  if (Title.key(q) || Menus.key(q)) return true;
  if (e.code === 'Escape' || (e.code === 'KeyP' && !Keys.back.KeyP)) { if (!e.repeat) Game.togglePause(); return true; }
  if (Game.mode !== 'play' || !GAME_KEYS.has(q.code)) return false;
  if (!e.repeat) Input.press(q.code); return true;
}
const typing = q => !!q && q.matches && q.matches('input:not([type=checkbox]):not([type=range]), textarea') && !q.closest('#debug'); // escribiendo en una casilla: las teclas son letras
addEventListener('keydown', e => { if (!document.body.classList.contains('ready') || e.ctrlKey || e.metaKey || e.altKey) return; if (typing(e.target) && !['Escape', 'ArrowUp', 'ArrowDown'].includes(e.code)) return; Pad.use(false); Touch.use(false); if (onKey(e)) e.preventDefault(); });
addEventListener('keyup', e => Input.release(Keys.of(e.code)));
addEventListener('mousemove', e => { if (!document.body.classList.contains('ready') || Touch.on) return; if (Pad.on && Math.abs(e.movementX) + Math.abs(e.movementY) < 3) return; Pad.use(false); Input.mx = e.clientX; Input.my = e.clientY; });
addEventListener('mousedown', e => {
  if (!document.body.classList.contains('ready')) return; if (Touch.on && Game.mode === 'play') return; if (Game.mode === 'cine') { if (e.target.closest('button')) return; e.preventDefault(); return Cine.next(); }
  if (Game.mode !== 'play') return;
  e.preventDefault(); window.focus();
  Input.mx = e.clientX; Input.my = e.clientY;
  const c = Keys.of('Mouse' + e.button); if (c) Input.press(c);
});
addEventListener('wheel', e => { if (Game.mode === 'play' && Game.camp) Input.wheel = e.deltaY; }, { passive: true });
addEventListener('mouseup', e => Input.release(Keys.of('Mouse' + e.button)));
addEventListener('contextmenu', e => e.preventDefault());
document.addEventListener('visibilitychange', () => { if (!document.hidden) return; Camp.save(); Input.clear(); if (Game.mode === 'play') Game.togglePause(); });
addEventListener('blur', () => { Input.clear(); if (Game.mode === 'play') Game.togglePause(); });
