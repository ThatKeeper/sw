// MATERIALES. De qué está hecha cada casilla: decide cómo le da la luz (aspereza, brillo, relieve, pulido) y qué suelta cuando recibe un tiro.
// También guarda en una textura diminuta la rejilla de la sala, que los sombreadores usan para la oclusión, el sol y los reflejos.
const Materia = {
  // [aspereza, brillo, relieve, pulido del suelo]
  FISICO: { tierra: [0.95, 0.04, 1.1, 0], piedra: [0.8, 0.14, 1.25, 0.03], madera: [0.72, 0.14, 1, 0.02], metal: [0.32, 0.7, 0.9, 0.16], loza: [0.2, 0.55, 0.7, 0.34], vidrio: [0.08, 0.9, 0.5, 0.4], hueso: [0.6, 0.22, 1, 0], ceniza: [0.98, 0.02, 0.9, 0] },
  ESTILO: { tierra: 'tierra', veta: 'piedra', ceniza: 'ceniza', hierro: 'metal', azulejo: 'loza', sillar: 'piedra', tablas: 'madera' },
  get suelo() { return this.ESTILO[Decor.biome ? Decor.biome.style : 'tierra'] || 'piedra'; },
  of(t) { return t === CRATE || t === PLANKS ? 'madera' : t === GATE ? 'metal' : t === PLAT ? (this.suelo === 'metal' ? 'metal' : 'madera') : t === SEAL ? 'hueso' : t === CRACK ? (this.suelo === 'metal' ? 'metal' : 'piedra') : t === GHOST || t === OOZE ? 'especial' : this.suelo; },
  // Tabla para los sombreadores: once casillas por cuatro números
  table() { const k = this.suelo; if (this.tkey === k) return this.tab; this.tkey = k; const o = this.tab = new Float32Array(44); for (let t = 0; t < 11; t++) { const m = t === AIR ? [...this.FISICO[k].slice(0, 3), 0] : this.FISICO[this.of(t)] || this.FISICO.vidrio; o.set(m, t * 4); } return o; },

  copy: new Uint8Array(0), version: 0, w: 0, h: 0, pools: [],
  // Compara la rejilla con la del fotograma anterior: casi siempre es igual y no hay nada que rehacer
  sync() {
    const g = World.grid, n = g.length, c = this.copy, k = Render.skyKey + '|' + (Decor.biome ? Decor.biome.theme : ''); let same = c.length === n && this.w === MW && this.key === k && this.src === Scenery.canvas; for (let i = 0; same && i < n; i++) if (c[i] !== g[i]) same = false; if (same) return false;
    this.copy = g.slice(); this.w = MW; this.h = MH; this.key = k; this.src = Scenery.canvas; this.version++; this.scan(); return true;
  },
  // Datos de la textura: r tipo, g macizo, b líquido, a plataforma
  texels() { const n = MW * MH, o = new Uint8Array(n * 4); for (let i = 0; i < n; i++) { const t = World.grid[i]; o[i * 4] = t; o[i * 4 + 1] = SOLID[t] && t !== GATE ? 255 : 0; o[i * 4 + 2] = t === OOZE ? 255 : 0; o[i * 4 + 3] = t === PLAT ? 255 : 0; } return o; },
  // Láminas de agua: tramos seguidos de superficie, para reflejos, cáusticas, luz y salpicaduras
  scan() {
    const L = this.pools = []; for (let r = 0; r < MH; r++) for (let c = 0; c < MW; c++) {
      if (World.grid[r * MW + c] !== OOZE || (r && World.grid[(r - 1) * MW + c] === OOZE)) continue; const c0 = c; while (c < MW && World.grid[r * MW + c] === OOZE && !(r && World.grid[(r - 1) * MW + c] === OOZE)) c++;
      let b = r; while (b + 1 < MH && World.grid[(b + 1) * MW + c0] === OOZE) b++; L.push({ x0: c0 * Q, x1: c * Q, y: r * Q + 5, y1: (b + 1) * Q });
    }
  },
  get hot() { return !!Decor.biome && Decor.biome.style === 'hierro'; },
};
