// CONFIGURACIÓN GRÁFICA. Un único sitio con lo que cada sistema puede gastar. Las opciones (js/ui/ajustes.js) escriben en Gfx.v,
// y los demás módulos de js/gfx/ solo leen de aquí. Con todo apagado (perfil Bajo) no se crea ni una textura: dibuja el Canvas 2D de siempre.
const Gfx = {
  // luz: iluminación (0 pintada, 1 a 4) · sh sombras · ao oclusión · gi rebote · nm relieve · mt materiales · rf reflejos · fo niebla · gr rayos
  // bl resplandor · df profundidad · pq posproceso · ca aberración · vg viñeta · es estelas · de destrucción · fi intensidad · sk sacudida · fx partículas · q decorado
  // cl clima · ia entorno que responde · oc focos y objetos que tapan la luz · an anomalías. Aparte, porque no dependen del equipo: hf parada de los golpes · im fotogramas de impacto
  PERFILES: [
    ['Bajo',  { luz: 0, sh: 0, ao: false, gi: false, nm: false, mt: false, rf: 0, fo: 0, gr: false, bl: 0,  df: 0, pq: 0, ca: false, vg: 50, es: 1, de: 1, fi: 100, sk: 100, fx: 0.5, q: 1, cl: 1, ia: 1, oc: false, an: 1 }],
    ['Medio', { luz: 2, sh: 1, ao: true,  gi: false, nm: false, mt: false, rf: 0, fo: 0, gr: false, bl: 45, df: 0, pq: 1, ca: false, vg: 50, es: 1, de: 1, fi: 100, sk: 100, fx: 1, q: 2, cl: 2, ia: 1, oc: false, an: 1 }],
    ['Alto',  { luz: 3, sh: 2, ao: true,  gi: true,  nm: true,  mt: true,  rf: 1, fo: 1, gr: true,  bl: 55, df: 1, pq: 2, ca: false, vg: 50, es: 2, de: 2, fi: 100, sk: 100, fx: 1, q: 2, cl: 2, ia: 2, oc: true, an: 2 }],
    ['Ultra', { luz: 4, sh: 3, ao: true,  gi: true,  nm: true,  mt: true,  rf: 2, fo: 2, gr: true,  bl: 65, df: 2, pq: 2, ca: false, vg: 50, es: 2, de: 3, fi: 100, sk: 100, fx: 1, q: 2, cl: 2, ia: 2, oc: true, an: 2 }],
  ],
  v: {}, drop: 0, level: 0, gpu: '',
  // Lo que cuesta cada escalón de la luz: [escala del mapa de luz, luces a la vez, ángulos por sombra]
  LUZ: [null, [0.25, 10, 128], [0.334, 18, 256], [0.5, 30, 256], [0.5, 44, 512]],
  // ---- Elección de fábrica ----
  detect() { // sin tarjeta gráfica de verdad, Bajo; en el móvil, Medio; en lo demás, Alto. El ajuste automático hace el resto
    const gl = Compo.context(); if (!gl) { this.gpu = ''; return this.level = 0; }
    const x = gl.getExtension('WEBGL_debug_renderer_info'); this.gpu = String(gl.getParameter(x ? x.UNMASKED_RENDERER_WEBGL : gl.RENDERER)); this.soft = /swiftshader|llvmpipe|softpipe|software|basic render/i.test(this.gpu);
    return this.level = this.soft ? 0 : (navigator.maxTouchPoints > 0 && matchMedia('(pointer: coarse)').matches) || (navigator.hardwareConcurrency || 4) < 4 ? 1 : 2;
  },
  // Qué perfil dibujan los valores actuales; -1 si es una mezcla
  which(o) { return this.PERFILES.findIndex(([, p]) => Object.keys(p).every(k => o[k] === p[k])); },
  apply(o) {
    const was = this.on, v = this.v = {}; for (const k in this.PERFILES[0][1]) v[k] = o[k]; v.pc = o.pc; v.ad = o.ad; v.hf = o.hf; v.im = o.im; this.set(); this.drop = 0; this.watch.n = 0; this.watch.off = false; ART.vig = v.vg / 50;
    if (was && !this.on) Compo.sleep(); return this.on;
  },
  get wants() { const v = this.v; return !!(v.luz || v.sh || v.ao || v.gi || v.nm || v.mt || v.rf || v.fo || v.gr || v.bl || v.df || v.pq || v.ca); },
  get on() { return this.wants && this.drop < 5; },
  // Valores ya recortados por el ajuste automático: es lo que leen los sistemas en cada fotograma
  set() {
    const v = this.v, d = this.drop, L = Math.max(v.luz ? 1 : 0, v.luz - (d > 1 ? 1 : 0) - (d > 3 ? 1 : 0)), S = this.LUZ[L];
    this.now = { luz: L, scale: S ? S[0] * (d > 2 ? 0.75 : 1) : 0.25, lights: S ? S[1] : 0, rays: S ? S[2] : 128, sh: L ? Math.max(0, v.sh - (d > 1 ? 1 : 0) - (d > 3 ? 1 : 0)) : 0, ao: v.ao, gi: L && v.gi && d < 3, nm: v.nm && d < 4, mt: v.mt && d < 4,
      rf: d > 2 ? Math.min(1, v.rf) : v.rf, fo: d > 0 ? Math.min(1, v.fo) : v.fo, gr: v.gr && d < 3, bl: v.bl / 100, levels: d > 1 ? 3 : 4, df: d > 1 ? 0 : v.df, pq: v.pq, ca: v.ca, vg: v.vg / 100,
      cl: d > 3 ? Math.min(1, v.cl) : v.cl, ia: d > 3 ? Math.min(1, v.ia) : v.ia, oc: !!v.oc && L > 0 && v.sh > 0 && d < 2, an: d > 3 ? Math.min(1, v.an) : v.an };
  },
  // ---- Ajuste automático: si los fotogramas no llegan, suelta lastre por escalones; si soltarlo no arregla nada, lo devuelve ----
  watch: { n: 0, t: 0, was: 0, off: false },
  measure(ms) {
    const w = this.watch; if (!this.v.ad || !this.wants || w.off || document.hidden || ms > 250 || Game.mode !== 'play') { w.n = w.t = 0; return; } w.t += ms; if (++w.n < 90) return;
    const avg = w.t / w.n, want = Math.max(1000 / 50, Game.fpsMax ? 1000 / Game.fpsMax * 1.15 : 0); w.n = w.t = 0;
    if (w.was && avg > w.was * 0.93) { if (++w.fail >= 2) { this.drop = Math.max(0, this.drop - 2); w.off = true; this.set(); w.was = 0; return; } } else w.fail = 0;
    if (avg > want && this.drop < 5) { w.was = avg; this.drop++; this.set(); if (!this.on) Compo.sleep(); } else w.was = 0;
  },
  // ---- Identidad de color de cada ambiente ----
  // [sombras, luces altas, saturación, contraste, exposición, densidad de niebla]
  COLOR: {
    base: ['#1a1016', '#ffe9c4', 1.02, 1.05, 1, 0.35], polvo: ['#1c1014', '#ffe2ae', 1.02, 1.06, 1, 0.4], pueblo: ['#1e1018', '#ffdca4', 1.04, 1.05, 1.02, 0.35], cueva: ['#120c14', '#ffd9a8', 0.98, 1.07, 1.08, 0.55], interior: ['#160c0c', '#ffdfae', 1, 1.04, 1.06, 0.3],
    entranas: ['#100a1e', '#e8d4ff', 1.05, 1.07, 1.12, 0.75], candil: ['#180b10', '#ffd394', 1.06, 1.06, 1.06, 0.6], fundicion: ['#160a0c', '#ffd09a', 0.86, 1.05, 1.14, 0.55], lab: ['#08141a', '#dcf4e4', 0.94, 1.06, 1.1, 0.45], consagrada: ['#0a1220', '#e4eede', 0.88, 1.06, 1.06, 0.7], catacumba: ['#0a121a', '#e2ecd4', 0.86, 1.08, 1.14, 0.6],
    agua: ['#04141a', '#c8f4e0', 1, 1.06, 1.14, 0.7], villa: ['#0c0e1a', '#e4e8f8', 0.92, 1.05, 1.1, 0.4], huerto: ['#180e18', '#ffe0b4', 1, 1.05, 1.02, 0.5], reloj: ['#160e0a', '#ffe8b0', 0.98, 1.06, 1.1, 0.45], boveda: ['#0a120e', '#ffeaa8', 1, 1.06, 1.1, 0.4], huertohondo: ['#07140e', '#e4ffc8', 1.04, 1.05, 1.12, 0.7],
    noche: ['#080a1c', '#c8d8ff', 0.9, 1.05, 1.1, 0.55], nocheint: ['#140a14', '#ffd8a0', 1, 1.05, 1.08, 0.35], ruina: ['#140e10', '#f8e4bc', 0.9, 1.06, 1.04, 0.5], polvorin: ['#180a08', '#ffd090', 1.06, 1.07, 1.06, 0.6], tinta: ['#080a14', '#f4ecd4', 0.86, 1.08, 1.12, 0.4], linea: ['#061016', '#ffe8b0', 0.98, 1.07, 1.12, 0.6],
    direccion: ['#16080c', '#ffe0b0', 1.02, 1.07, 1.08, 0.35], linde: ['#220812', '#ffd8a0', 1.08, 1.05, 0.98, 0.45], cuevaroja: ['#180608', '#ffd0a4', 1.05, 1.07, 1.1, 0.6], desague: ['#04101a', '#c8f0f4', 1, 1.07, 1.14, 0.75],
    // Perfiles que se pueden forzar desde las opciones
    neutro: ['#0c0c0c', '#ffffff', 1, 1, 1, 0.45], sepia: ['#1c1008', '#ffe6b4', 0.45, 1.06, 1.04, 0.4], tinta_fria: ['#060c18', '#e6efff', 0.55, 1.1, 1.06, 0.5],
  },
  get color() { return this.COLOR[['', 'neutro', 'sepia', 'tinta_fria'][this.v.pc || 0] || Object.keys(BIOME).find(k => BIOME[k] === Decor.biome) || 'base'] || this.COLOR.base; },
  // Golpes de efecto: suben de golpe y se apagan solos. Los usan el posproceso y las opciones de intensidad
  hit: 0, warm: 0, focus: 0,
  pulse(n) { this.hit = Math.max(this.hit, n * (this.v.fi ?? 100) / 100 * (VFX.calm ? 0.3 : 1)); },
  tick(dt) { this.hit = Math.max(0, this.hit - dt * 3.2); const f = Game.mode === 'talk' || Game.mode === 'cine' ? 1 : Game.mode === 'menu' ? 0.7 : Game.camp && Camp.shade > 0 ? 0.8 : 0; this.focus = approach(this.focus, f, dt * 2.2); },
  get power() { return (this.v.fi ?? 100) / 100; },
};
