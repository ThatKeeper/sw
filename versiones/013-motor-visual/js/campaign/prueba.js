// PRUEBAS. Una prueba es un paréntesis: la partida se guarda en un cajón, se juega con una copia y, al acabar, se devuelve tal cual.
// Lo usan la revancha de jefes y las salas de maña. Nada de lo que pase dentro (muertes, plata, banderas) cuenta fuera, salvo el premio.
const Trial = {
  on: null,
  // o: { kind, id, name, begin(), lost(), label(), back }
  open(o) {
    if (this.on) return; Camp.leave(); Camp.save(); Menus.base = null; Menus.ctx = null; Fogata.on = false; this.on = { t: 0, falls: 0, ...o, keep: JSON.stringify(Camp.S), dead: Camp.dead, real: 0 }; Camp.S = JSON.parse(this.on.keep);
    Camp.dead = {}; Camp.timer = null; this.fresh(); Game.setMode('play'); this.on.begin();
  },
  fresh() { Game.player = new Player(0, 0); Camp.gear(true); Camp.refresh(); Eye.v = Eye.max; Game.styleV = 0; Game.slow = Game.frozen = Game.acc = 0; Game.delayed = []; },
  // Copia de la partida, sin decirle nada a nadie: también vale para salir a la portada a mitad
  restore() {
    const o = this.on; if (!o) return null; this.on = null; if (o.kind === 'cara') delete ROOMS[o.id]; Camp.S = JSON.parse(o.keep); Camp.S.time += o.real; Camp.dead = o.dead; Camp.timer = null; Camp.boss = Camp.amb = null; Camp.room = null; Game.fighting = false; Hud.boss = null; UI.boss(null); this.fresh(); Camp.S.flasks = Camp.maxFlasks; return o;
  },
  // Fin de la prueba: vuelve a la vela de la que se salió y enseña el resultado
  close(res) {
    const o = this.restore(); if (!o) return; const S = Camp.S; Game.setMode('play'); Camp.load(S.rest.room, { obj: S.rest.id }); Camp.trans = { out: false, t: 0.4 }; if (res && res.prize) res.prize(); Camp.save(); Logros.look(); Menus.base = 'rest'; Menus.open(o.back, { sel: o.sel || o.id, res: res || null });
  },
  clock(dt) { const o = this.on; o.real += dt; if (!o.hold) o.t += dt; },
  time(t, fine = true) { const m = Math.floor(t / 60), s = t - m * 60, h = Math.floor(m / 60); return (h ? h + ':' + String(m % 60).padStart(2, '0') : m) + ':' + (fine ? s.toFixed(2).padStart(5, '0').replace('.', ',') : String(Math.floor(s)).padStart(2, '0')); },
};
