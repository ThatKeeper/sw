// Las otras tres armas. Comparten con el revólver el contrato que usan jugador, HUD y Ojo Muerto
// (latchPress, latchRelease, eject, insert, trigger, slam, take, refill, update, loaded, ch, state),
// pero cada una se maneja con las manos de forma distinta.

// CARABINA: palanca. No hay que abrirla: se rellena por el costado en cualquier momento.
// Tras cada tiro la palanca vuelve sola, despacio; accionarla a mano en su punto la cierra al instante,
// y cada tercera palanca seguida a ritmo deja una bala fina en la recámara.
const loose = (W, top) => CFG.gun.slack ? [Math.max(0.03, W[0] - 0.04), Math.min(top, W[1] + 0.14)] : W; // franja ancha del modo asistido
class Carbine extends Revolver {
  constructor(emit, cap = WEAPON.carabina.cap) { super(emit, cap); this.kind = 'carabina'; this.lever = 0; this.leverT = 0; }
  reset() { super.reset(); this.lever = 0; this.leverT = 0; }
  get W() { return loose(this.mods.palanca ? [0.07, 0.31] : WEAPON.carabina.window, 0.4); }
  get inLever() { return this.lever > 0 && CFG.gun.sure || this.lever > 0 && this.leverT >= this.W[0] && this.leverT <= this.W[1]; }
  get inRhythm() { return this.since >= this.seatMin && this.since <= this.seatEnd; }
  latchPress() { this.eject(); }
  latchRelease() {}
  slam() { return false; }
  eject() {
    if (this.lever <= 0) return;
    if (this.leverT < this.W[0] && !CFG.gun.sure) { this.lever += 0.16; this.chain = 0; return this.emit('jam'); }
    const good = this.inLever; this.lever = 0; this.cool = 0;
    this.beat = good ? (this.beat || 0) + 1 : 0;
    if (good && this.beat % 3 === 0 && this.ch[0] === LIVE) this.ch[0] = FINE;
    this.emit('lever', { good, beat: this.beat });
  }
  insert() {
    if (this.fumbleT > 0) return;
    if (this.ch[this.cap - 1] !== EMPTY) return this.emit('full');
    if (this.since < this.seatMin && !CFG.gun.sure) { this.fumbleT = CFG.gun.fumble; this.chain = 0; this.since = 9; return this.emit('fumble'); }
    const fine = this.inRhythm || !!this.blessed || !!CFG.gun.sure; this.chain = fine ? this.chain + 1 : 0;
    this.ch.pop(); this.ch.unshift(fine ? FINE : LIVE); this.since = 0;
    this.emit('insert', { fine, chain: this.chain });
  }
  trigger(fanning) {
    if (fanning) return;
    if (this.lever > 0 || this.cool > 0) return this.hold('trigger');
    const c = this.ch[0]; if (c === EMPTY) { this.cool = 0.16; return this.emit('dry'); }
    this.ch.shift(); this.ch.push(EMPTY); this.lever = WEAPON.carabina.lever; this.leverT = 0;
    this.emit('shot', { fine: c === FINE });
  }
  take() { if (this.ch[0] === EMPTY) return false; this.ch.shift(); this.ch.push(EMPTY); this.lever = 0; return true; }
  nextLive() { return this.ch[0] === EMPTY ? -1 : 0; }
  update(dt) {
    if (this.lever > 0) { this.leverT += dt; if ((this.lever -= dt) <= 0) { this.lever = 0; this.beat = 0; this.emit('lever', { good: false, beat: 0 }); } }
    super.update(dt);
  }
}

// RECORTADA: dos cañones que se quiebran. Al abrirla saltan solos los casquillos.
// E con el arma cerrada descarga los dos cañones a la vez.
class Shotgun extends Revolver {
  constructor(emit) { super(emit, WEAPON.recortada.cap); this.kind = 'recortada'; }
  get swing() { return this.mods.expulsor ? 0.05 : WEAPON.recortada.swing; }
  latchPress() {
    if (this.state === 'closed') { this.state = 'opening'; this.t = 0; this.emit('latch'); }
    else if (this.state === 'open' || this.state === 'opening') this.close();
  }
  latchRelease() {}
  eject() {
    if (this.state !== 'closed') return;
    if (this.loaded < 2 || this.cool > 0) return this.trigger();
    const fine = this.ch.includes(FINE); this.ch = [SPENT, SPENT]; this.cool = 0.34; this.emit('shot', { fine, both: true });
  }
  trigger(fanning) {
    if (fanning) return;
    if (this.state === 'open' || this.state === 'opening') return this.close();
    if (this.state === 'closing' || this.cool > 0) return this.hold('trigger');
    const k = this.nextLive(); if (k < 0) { this.cool = 0.16; return this.emit('dry'); }
    const fine = this.ch[k] === FINE; this.ch[k] = SPENT; this.cool = WEAPON.recortada.fireDelay; this.emit('shot', { fine });
  }
  update(dt) {
    this.t += dt; this.since += dt; for (const k of ['cool', 'ejectT', 'fumbleT']) this[k] = Math.max(0, this[k] - dt);
    if (this.state === 'opening' && this.t >= this.swing) {
      this.state = 'open'; this.t = 0; this.since = 9; const n = this.count(SPENT);
      this.ch = this.ch.map(c => c === SPENT ? EMPTY : c); this.emit('open'); if (n) { this.ejectT = 0.05; this.emit('eject', n * 2); }
    } else if (this.state === 'closing' && this.t >= this.swing) { this.lock(); this.emit('closed'); }
    if (this.buf) { const b = this.buf; b.ttl -= dt; this.buf = null; if (b.ttl > 0) { this.replayTtl = b.ttl; this[b.action](); this.replayTtl = undefined; } }
  }
}

// FUSIL: cerrojo. R tira del cerrojo y soltarla lo cierra; soltar justo al llegar al tope deja una bala fina.
// Con el cerrojo atrás se cargan balas sueltas o, con E, un peine entero.
class BoltRifle extends Revolver {
  constructor(emit) { super(emit, WEAPON.fusil.cap); this.kind = 'fusil'; this.reset(); }
  reset() { super.reset(); this.mag = Array(WEAPON.fusil.cap - 1).fill(LIVE); this.chamber = LIVE; this.clipT = 0; this.sync(); }
  sync() { const m = this.mag || []; this.ch = [this.chamber ?? LIVE, ...m, ...Array(Math.max(0, this.cap - 1 - m.length)).fill(EMPTY)]; }
  get W() { return loose(this.mods.cerrojo ? [0.07, 0.36] : WEAPON.fusil.window, 0.46); }
  get inBolt() { return this.state === 'open' && CFG.gun.sure || this.state === 'open' && this.t >= this.W[0] && this.t <= this.W[1]; }
  get inRhythm() { return this.state === 'open' && this.since >= this.seatMin && this.since <= this.seatEnd; }
  latchPress() {
    if (this.state !== 'closed') return; this.state = 'open'; this.t = 0; this.since = 9; this.busy = false; this.emit('bolt');
    if (this.chamber === SPENT) { this.chamber = EMPTY; this.emit('eject', 1); } this.sync();
  }
  latchRelease() {
    if (this.state !== 'open') return; const good = this.inBolt && !this.busy; this.state = 'closed'; this.clipT = 0; this.buf = null;
    if (this.chamber === EMPTY && this.mag.length) this.chamber = this.mag.shift();
    if (good && this.chamber === LIVE) this.chamber = FINE; this.t = 0; this.sync(); this.emit('closed'); if (good) this.emit('lever', { good, beat: 1 });
  }
  slam() { if (this.state !== 'open') return false; this.latchRelease(); this.emit('slam'); return true; }
  eject() {
    if (this.state !== 'open') return this.emit('needBolt');
    if (this.mag.length >= this.cap - 1 && this.chamber !== EMPTY) return this.emit('full');
    if (!this.clipT) { this.clipT = WEAPON.fusil.clip; this.busy = true; this.emit('latch'); }
  }
  insert() {
    if (this.state !== 'open') return this.emit('needBolt'); if (this.fumbleT > 0 || this.clipT) return;
    if (this.mag.length >= this.cap - 1 && this.chamber !== EMPTY) return this.emit('full'); this.busy = true;
    if (this.since < this.seatMin && !CFG.gun.sure) { this.fumbleT = CFG.gun.fumble; this.chain = 0; this.since = 9; return this.emit('fumble'); }
    const fine = this.inRhythm || !!this.blessed || !!CFG.gun.sure, c = fine ? FINE : LIVE; this.chain = fine ? this.chain + 1 : 0;
    if (this.chamber === EMPTY) this.chamber = c; else this.mag.unshift(c); this.since = 0; this.sync(); this.emit('insert', { fine, chain: this.chain });
  }
  trigger(fanning) {
    if (fanning || this.state === 'open') return; if (this.cool > 0) return this.hold('trigger');
    if (this.chamber === LIVE || this.chamber === FINE) { const fine = this.chamber === FINE; this.chamber = SPENT; this.cool = WEAPON.fusil.fireDelay; this.sync(); return this.emit('shot', { fine }); }
    this.cool = 0.16; this.emit(this.mag.length ? 'needBolt' : 'dry');
  }
  take() { if (this.chamber === LIVE || this.chamber === FINE) this.chamber = this.mag.length ? this.mag.shift() : SPENT; else if (this.mag.length) this.mag.shift(); else return false; this.sync(); return true; }
  refill() { this.chamber = this.chamber === FINE ? FINE : LIVE; this.mag = Array(this.cap - 1).fill(LIVE); this.sync(); }
  nextLive() { return this.chamber === LIVE || this.chamber === FINE ? 0 : -1; }
  update(dt) {
    this.t += dt; this.since += dt; for (const k of ['cool', 'ejectT', 'fumbleT']) this[k] = Math.max(0, this[k] - dt);
    if (this.clipT > 0 && (this.clipT -= dt) <= 0) { this.clipT = 0; this.mag = Array(this.cap - 1).fill(LIVE); if (this.chamber === EMPTY) this.chamber = LIVE; this.sync(); this.emit('clip'); }
    if (this.buf) { const b = this.buf; b.ttl -= dt; this.buf = null; if (b.ttl > 0) { this.replayTtl = b.ttl; this[b.action](); this.replayTtl = undefined; } }
  }
}
const makeGun = (kind, emit, mods = {}) => {
  const g = kind === 'carabina' ? new Carbine(emit, WEAPON.carabina.cap + (mods.tubo ? 4 : 0)) : kind === 'recortada' ? new Shotgun(emit) : kind === 'fusil' ? new BoltRifle(emit) : new Revolver(emit);
  g.mods = mods; return g;
};
if (typeof module !== 'undefined') module.exports = { Carbine, Shotgun, BoltRifle, makeGun };
