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
  'ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown']);
addEventListener('keydown', e => {
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  if (Game.mode === 'debug' && e.code !== 'F2' && e.code !== 'Escape') return;
  if (Title.key(e) || Menus.key(e)) return e.preventDefault();
  if (e.code === 'Escape' || e.code === 'KeyP') { if (!e.repeat) Game.togglePause(); e.preventDefault(); return; }
  if (Game.mode !== 'play' || !GAME_KEYS.has(e.code)) return;
  e.preventDefault();
  if (!e.repeat) Input.press(e.code);
});
addEventListener('keyup', e => Input.release(e.code));
addEventListener('mousemove', e => { Input.mx = e.clientX; Input.my = e.clientY; });
addEventListener('mousedown', e => {
  if (Game.mode !== 'play') return;
  e.preventDefault(); window.focus();
  Input.mx = e.clientX; Input.my = e.clientY;
  Input.press('Mouse' + e.button);
});
addEventListener('wheel', e => { if (Game.mode === 'play' && Game.camp) Input.wheel = e.deltaY; }, { passive: true });
addEventListener('mouseup', e => Input.release('Mouse' + e.button));
addEventListener('contextmenu', e => e.preventDefault());
addEventListener('blur', () => { Input.clear(); if (Game.mode === 'play') Game.togglePause(); });
