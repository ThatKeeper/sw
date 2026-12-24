// Máquina de estados del revólver. No sabe nada de gráficos, sonido ni jugador:
// recibe acciones independientes y avisa de lo ocurrido con emit(evento, datos).
//
//   closed --R pulsar--> latched --R soltar--> opening --> open --R / disparo--> closing --> closed
//
// Ninguna acción bloquea al personaje y se puede salir de cualquier estado.
const EMPTY = 0, LIVE = 1, SPENT = 2, FINE = 3;

class Revolver {
  constructor(emit = () => {}, cap = 6) {
    this.emit = emit; this.cap = cap; this.kind = 'revolver'; this.mods = {};
    this.skill = 0;
    this.reset();
  }
  reset() {
    this.ch = Array(this.cap).fill(LIVE);
    this.idx = 0;          // cámara bajo el martillo / frente a la ventana de carga
    this.state = 'closed';
    this.t = 0;
    this.wantOpen = false;
    this.cool = 0;
    this.ejectT = 0;
    this.since = 9;        // tiempo desde la última bala introducida
    this.fumbleT = 0;
    this.chain = 0;        // balas seguidas en ritmo
    this.fan = false;      // el gatillo sigue apretado desde un disparo real
    this.buf = null;
  }
  count(kind) { return this.ch.filter(c => c === kind).length; }
  get loaded() { return this.count(LIVE) + this.count(FINE); }
  get seatMin() { return CFG.gun.seatMin[this.skill]; }
  get seatEnd() { return this.seatMin + CFG.gun.seatWindow[this.skill] + (CFG.gun.slack || 0); }
  get inRhythm() { return this.state === 'open' && this.since >= this.seatMin && this.since <= this.seatEnd; }

  // Guarda una acción pulsada un instante antes de tiempo.
  hold(action) { this.buf = { action, ttl: this.replayTtl ?? CFG.gun.buffer }; }

  // --- acciones del jugador ---
  latchPress() {
    if (this.state === 'closed') { this.state = 'latched'; this.t = 0; this.wantOpen = false; this.fan = false; this.emit('latch'); }
    else if (this.state === 'open' || this.state === 'opening') this.close();
  }
  latchRelease() { if (this.state === 'latched') this.wantOpen = true; }

  close() {
    this.state = 'closing'; this.t = 0; this.buf = null; this.emit('close');
  }
  slam() { // cierre instantáneo de un culatazo
    if (this.state !== 'open' && this.state !== 'opening') return false;
    this.buf = null; this.lock(); this.emit('slam');
    return true;
  }
  lock() {
    this.state = 'closed'; this.t = 0; this.chain = 0; this.since = 9;
    const n = this.nextLive(); if (n >= 0) this.idx = n;
  }

  eject() {
    if (this.state === 'latched' || this.state === 'opening') return this.hold('eject');
    if (this.state !== 'open') return this.emit('needOpen');
    if (this.ejectT > 0) return;
    const n = this.count(SPENT);
    this.ch = this.ch.map(c => c === SPENT ? EMPTY : c);
    this.ejectT = CFG.gun.eject;
    this.emit('eject', n);
  }

  insert() {
    if (this.state === 'latched' || this.state === 'opening') return this.hold('insert');
    if (this.state !== 'open') return this.emit('needOpen');
    if (this.ejectT > 0) return this.hold('insert');
    if (this.fumbleT > 0) return;
    let slot = -1;
    for (let i = 0; i < this.cap; i++) { const k = (this.idx + i) % this.cap; if (this.ch[k] === EMPTY) { slot = k; break; } }
    if (slot < 0) return this.emit(this.count(SPENT) ? 'blocked' : 'full');
    if (this.since < this.seatMin && !CFG.gun.sure) {
      this.fumbleT = CFG.gun.fumble; this.chain = 0; this.since = 9;
      return this.emit('fumble');
    }
    const fine = this.inRhythm || !!this.blessed || !!CFG.gun.sure; // blessed: habilidad que afina la carga
    this.chain = fine ? this.chain + 1 : 0;
    this.ch[slot] = fine ? FINE : LIVE;
    this.idx = slot;
    this.since = 0;
    this.emit('insert', { fine, chain: this.chain });
  }

  // Gasta una bala viva sin pasar por el gatillo (Ojo Muerto). Devuelve si había alguna.
  take() {
    if (this.state !== 'closed') this.lock();
    const k = this.nextLive(); if (k < 0) return false;
    this.ch[k] = SPENT; this.idx = (k + 1) % this.cap; this.cool = 0.12; return true;
  }
  // Rellena de golpe: descanso, ejecución con recarga...
  refill(kind = LIVE) { this.ch = this.ch.map(c => c === FINE ? FINE : kind); this.since = 9; }

  nextLive() {
    for (let i = 0; i < this.cap; i++) { const k = (this.idx + i) % this.cap; if (this.ch[k] === LIVE || this.ch[k] === FINE) return k; }
    return -1;
  }
  trigger(fanning = false) {
    if (this.state === 'open' || this.state === 'opening') return this.close();
    if (this.state === 'closing') return this.hold('trigger');
    if (this.state === 'latched') this.state = 'closed';
    if (this.cool > 0) return fanning ? undefined : this.hold('trigger');
    const k = this.nextLive();
    if (k < 0) { this.cool = 0.16; this.fan = false; return this.emit('dry'); }
    const fine = this.ch[k] === FINE;
    this.ch[k] = SPENT;
    this.idx = (k + 1) % this.cap;
    this.cool = (fanning ? CFG.gun.fanDelay : CFG.gun.fireDelay) * (this.mods.gatillo ? 0.68 : 1);
    this.fan = true;
    this.emit('shot', { fine, fanning });
  }

  update(dt) {
    this.t += dt; this.since += dt;
    this.cool = Math.max(0, this.cool - dt);
    this.ejectT = Math.max(0, this.ejectT - dt);
    this.fumbleT = Math.max(0, this.fumbleT - dt);
    if (this.state === 'latched' && this.wantOpen && this.t >= CFG.gun.latchMin) { this.state = 'opening'; this.t = 0; this.emit('swing'); }
    else if (this.state === 'opening' && this.t >= CFG.gun.swing) { this.state = 'open'; this.t = 0; this.since = 9; this.emit('open'); }
    else if (this.state === 'closing' && this.t >= CFG.gun.swing) { this.lock(); this.emit('closed'); }
    if (this.buf) {
      const b = this.buf; b.ttl -= dt; this.buf = null;
      if (b.ttl > 0) { this.replayTtl = b.ttl; this[b.action](); this.replayTtl = undefined; }
    }
  }
}
if (typeof module !== 'undefined') module.exports = { Revolver, EMPTY, LIVE, SPENT, FINE };
