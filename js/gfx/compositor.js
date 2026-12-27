// COMPOSITOR. El Canvas 2D sigue dibujándolo todo; aquí se recogen sus capas (fondo, decorado, personajes, efectos), se iluminan en WebGL2
// a la resolución del arte y se devuelven al mismo lienzo, para que la interfaz se pinte encima como siempre.
// Si no hay WebGL2, se pierde el contexto o el navegador prohíbe leer los dibujos, se apaga solo y el juego continúa con el dibujo clásico.
const Compo = {
  gl: undefined, cv: null, prog: {}, tex: {}, rt: {}, dead: false, shocks: [], gusts: [], w: 0, h: 0, ms: 0,
  context() {
    if (this.gl !== undefined) return this.gl; const c = this.cv = document.createElement('canvas'); c.width = c.height = 4; let gl = null;
    try { gl = c.getContext('webgl2', { alpha: false, antialias: false, depth: false, stencil: false, powerPreference: 'high-performance' }); } catch { /* sin WebGL2 */ }
    if (gl) { c.addEventListener('webglcontextlost', e => { e.preventDefault(); this.lost = true; this.on = false; }); c.addEventListener('webglcontextrestored', () => { this.lost = false; this.wipe(); }); this.setup(gl); } return this.gl = gl;
  },
  setup(gl) { this.half = !!(gl.getExtension('EXT_color_buffer_float') || gl.getExtension('EXT_color_buffer_half_float')); gl.getExtension('OES_texture_float_linear'); },
  wipe() { this.prog = {}; this.jobs = null; this.muros = this.tapasol = ''; this.tex = {}; this.rt = {}; this.vao = this.lvao = this.lbuf = null; this.inked = false; this.w = this.h = 0; this.gridV = -1; Luces.map = null; if (this.gl) this.setup(this.gl); },
  sleep() { this.on = false; const gl = this.gl; if (!gl || this.lost) return; for (const k in this.rt) this.drop(this.rt[k]); for (const k in this.tex) gl.deleteTexture(this.tex[k]); this.rt = {}; this.tex = {}; this.muros = this.tapasol = ''; this.inked = false; this.w = 0; this.gridV = -1; Luces.map = null; this.cv.width = this.cv.height = 4; },
  // ¿Se compone este fotograma con WebGL?
  begin() { this.on = Gfx.on && !this.dead && !this.lost && !!this.context(); if (this.on) { const w = artC.width, h = artC.height; if (w !== this.w || h !== this.h) this.size(w, h); this.t0 = performance.now(); } return this.on; },
  fail(e) { this.dead = true; this.on = false; this.why = String(e && e.message || e); console.warn('Gráficos avanzados desactivados: ' + this.why); },

  // ---- Piezas de WebGL ----
  // Encarga todos los sombreadores a la vez y sin esperar: el controlador los compila en paralelo y no hay tirón al llegar a la primera charca
  order() { const gl = this.gl, S = Sombreadores, sh = (t, src) => { const s = gl.createShader(t); gl.shaderSource(s, src); gl.compileShader(s); return s; }; gl.getExtension('KHR_parallel_shader_compile'); this.jobs = {};
    for (const k in S) { if (k === 'vs' || k === 'comun' || k === 'luzV') continue; const p = gl.createProgram(), v = sh(gl.VERTEX_SHADER, k === 'luz' ? S.luzV : S.vs), f = sh(gl.FRAGMENT_SHADER, S.comun + S[k]); gl.attachShader(p, v); gl.attachShader(p, f); gl.linkProgram(p); this.jobs[k] = { p, v, f }; } },
  program(k) {
    const P = this.prog[k]; if (P) return P; const gl = this.gl; if (!this.jobs) this.order(); const { p, v, f } = this.jobs[k]; if (!gl.getProgramParameter(p, gl.LINK_STATUS) && !gl.isContextLost()) throw new Error(k + ': ' + (gl.getShaderInfoLog(f) || gl.getShaderInfoLog(v) || gl.getProgramInfoLog(p)));
    const u = {}; for (let i = 0, n = gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS); i < n; i++) { const a = gl.getActiveUniform(p, i); u[a.name.replace('[0]', '')] = [gl.getUniformLocation(p, a.name), a.type, a.size]; } return this.prog[k] = { p, u };
  },
  texture(lin) { const gl = this.gl, t = gl.createTexture(), f = lin ? gl.LINEAR : gl.NEAREST; gl.bindTexture(gl.TEXTURE_2D, t); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, f); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, f); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE); return t; },
  // Lienzo de trabajo: n salidas de color, con coma flotante si hay
  target(k, w, h, { n = 1, hdr = true, lin = true } = {}) {
    w = Math.max(1, Math.round(w)); h = Math.max(1, Math.round(h)); let r = this.rt[k]; if (r && r.w === w && r.h === h) return r; if (r) this.drop(r); const gl = this.gl, hf = hdr && this.half; r = this.rt[k] = { w, h, t: [], f: gl.createFramebuffer() }; gl.bindFramebuffer(gl.FRAMEBUFFER, r.f);
    for (let i = 0; i < n; i++) { const t = this.texture(lin); gl.texImage2D(gl.TEXTURE_2D, 0, hf ? gl.RGBA16F : gl.RGBA8, w, h, 0, gl.RGBA, hf ? gl.HALF_FLOAT : gl.UNSIGNED_BYTE, null); gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0 + i, gl.TEXTURE_2D, t, 0); r.t.push(t); } gl.drawBuffers(r.t.map((_, i) => gl.COLOR_ATTACHMENT0 + i));
    if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE && !gl.isContextLost()) { if (!this.half) throw new Error('sin superficies de dibujo'); this.half = false; this.drop(r); delete this.rt[k]; return this.target(k, w, h, { n, hdr, lin }); } return r;
  },
  drop(r) { const gl = this.gl; for (const t of r.t) gl.deleteTexture(t); gl.deleteFramebuffer(r.f); },
  // Una pasada: sombreador, destino y uniformes. Las texturas se numeran solas
  pass(k, to, U, draw) {
    const gl = this.gl, { p, u } = this.program(k); gl.useProgram(p); gl.bindFramebuffer(gl.FRAMEBUFFER, to ? to.f : null); gl.viewport(0, 0, to ? to.w : this.w, to ? to.h : this.h); let n = 0;
    for (const q in U) { const a = u[q], v = U[q]; if (!a) continue; const [l, t] = a; switch (t) { case gl.SAMPLER_2D: gl.activeTexture(gl.TEXTURE0 + n); gl.bindTexture(gl.TEXTURE_2D, v); gl.uniform1i(l, n++); break; case gl.INT: gl.uniform1i(l, +v); break; case gl.FLOAT: gl.uniform1f(l, v); break; case gl.FLOAT_VEC2: gl.uniform2fv(l, v); break; case gl.FLOAT_VEC3: gl.uniform3fv(l, v); break; case gl.FLOAT_VEC4: gl.uniform4fv(l, v); } }
    if (draw) draw(gl); else gl.drawArrays(gl.TRIANGLES, 0, 3);
  },
  size(w, h) { for (const k of 'BDAF') if (this.tex[k]) { this.gl.deleteTexture(this.tex[k]); delete this.tex[k]; } this.w = w; this.h = h; this.cv.width = w; this.cv.height = h; const gl = this.gl; gl.bindFramebuffer(gl.FRAMEBUFFER, null); },

  // ---- Recogida ----
  // Sube a la tarjeta lo dibujado hasta ahora y deja el lienzo limpio para la capa siguiente
  layer(k) {
    if (!this.on) return; const gl = this.gl; try { gl.activeTexture(gl.TEXTURE0); let t = this.tex[k]; if (t) gl.bindTexture(gl.TEXTURE_2D, t); else { t = this.tex[k] = this.texture(true); gl.texStorage2D(gl.TEXTURE_2D, 1, gl.RGBA8, this.w, this.h); } // memoria fija: subir la capa no la reserva de nuevo
      gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true); gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, gl.RGBA, gl.UNSIGNED_BYTE, artC); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false); }
    catch (e) { return this.fail(e); } if (k !== 'F') { G.save(); G.setTransform(1, 0, 0, 1, 0, 0); G.clearRect(0, 0, this.w, this.h); G.restore(); }
  },
  grid() {
    const gl = this.gl; if (!Materia.sync() && this.gridV === Materia.version) return; this.gridV = Materia.version; const t = this.tex.grid || (this.tex.grid = this.texture(true)); gl.bindTexture(gl.TEXTURE_2D, t); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, MW, MH, 0, gl.RGBA, gl.UNSIGNED_BYTE, Materia.texels());
  },
  shadows() {
    const gl = this.gl, L = Luces, n = L.n; if (!L.map) { if (!this.tex.map) { this.tex.map = this.texture(false); gl.texImage2D(gl.TEXTURE_2D, 0, gl.R32F, 1, 1, 0, gl.RED, gl.FLOAT, new Float32Array(1)); } return; }
    if (!this.tex.map || L.all) { if (!this.tex.map) this.tex.map = this.texture(false); gl.bindTexture(gl.TEXTURE_2D, this.tex.map); gl.texImage2D(gl.TEXTURE_2D, 0, gl.R32F, n, L.N, 0, gl.RED, gl.FLOAT, L.map); }
    else if (L.fresh.length) { gl.bindTexture(gl.TEXTURE_2D, this.tex.map); for (const r of L.fresh) gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, r, n, 1, gl.RED, gl.FLOAT, L.map.subarray(r * n, r * n + n)); }
  },
  shock(x, y, k = 1) { if (VFX.calm) return; if (this.shocks.length > 2) this.shocks.shift(); this.shocks.push({ x: x * A, y: y * A, t: 0, k: k * Gfx.power }); },
  gust(x, y, r) { if (this.gusts.length > 3) this.gusts.shift(); this.gusts.push({ x: x * A, y: y * A, r, t: 0 }); },
  tick(dt) { for (const s of this.shocks) s.t += dt; this.shocks = this.shocks.filter(s => s.t < 0.38); for (const s of this.gusts) s.t += dt; this.gusts = this.gusts.filter(s => s.t < 2.4); },
  clear() { this.shocks = []; this.gusts = []; },

  // ---- Fotograma ----
  frame(cam, t) { try { this.compose(cam, t); } catch (e) { if (this.gl.isContextLost()) this.on = false; else this.fail(e); } },
  compose(cam, t) {
    const gl = this.gl, N = Gfx.now, { w, h, tex } = this, X = Gfx.color, E = Luces.ambient(this.env || (this.env = {})), size = [w, h], cm = [cam.x, cam.y], world = [MW, MH], inv = r => [1 / r.w, 1 / r.h]; if (!this.vao) this.vao = gl.createVertexArray();
    this.grid(); gl.bindVertexArray(this.vao); gl.disable(gl.BLEND); const black = tex.black || (tex.black = this.texture(true)); if (!this.inked) { gl.bindTexture(gl.TEXTURE_2D, black); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, 1, 1, 0, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array(4)); this.inked = true; }
    // 1. Siluetas borrosas: relieve inflado, sombra y contacto de los personajes
    const s0 = this.target('sil', w / 3, h / 3, { hdr: false }), s1 = this.target('sil2', w / 3, h / 3, { hdr: false }); this.pass('silueta', s0, { uD: tex.D, uA: tex.A, uInv: inv(s0) }); this.pass('borrar', s1, { uS: s0.t[0], uInv: inv(s0), uDir: [1 / s0.w, 0] }); this.pass('borrar', s0, { uS: s1.t[0], uInv: inv(s0), uDir: [0, 1 / s0.h] });
    // Lo que depende solo de las paredes, una vez por sala
    const room = Materia.version + ',' + MW + ',' + MH; if ((N.nm || N.ao) && this.muros !== room) { this.pass('muros', this.target('muros', MW * 4, MH * 4), { uGrid: tex.grid, uWorld: world }); this.muros = room; } const mur = this.rt.muros ? this.rt.muros.t[0] : black;
    // 2. Luces
    let L0 = black, L1 = black, gi = black; if (N.luz) {
      const a = Math.round(Math.atan2(E.sunAt[1] - h * 0.95, E.sunAt[0] - w * 0.5) * 100) / 100, dir = [Math.cos(a), Math.sin(a)], sk = room + ',' + a + ',' + N.sh; let tapa = black; if (E.sun > 0.02 && N.sh) { const M = this.target('tapasol', MW * 4, MH * 4, { hdr: false }); if (this.tapasol !== sk) { this.pass('tapasol', M, { uGrid: tex.grid, uWorld: world, uDir: dir, uSteps: N.sh > 1 ? 14 : 8 }); this.tapasol = sk; } tapa = M.t[0]; }
      const L = this.target('luz', w * N.scale, h * N.scale, { n: 2 }), n = (Luces.gather(cam, w, h, t), Luces.pack(cam)); this.lit = n; this.shadows(); gl.bindFramebuffer(gl.FRAMEBUFFER, L.f); gl.viewport(0, 0, L.w, L.h); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE);
      if (E.sun > 0.02) this.pass('sol', L, { uTapa: tapa, uCam: cm, uWorld: world, uDir: dir, uSun: E.sunCol.map(v => v * E.sun * 0.62), uScale: L.w / w });
      if (n) this.pass('luz', L, { uSize: size, uMap: tex.map, uRays: Luces.n || 1, uT: t, uTaps: [1, 3, 5, 9][N.sh] }, () => this.lights(n)); gl.disable(gl.BLEND); L0 = L.t[0]; L1 = L.t[1];
      if (N.gi) { const a = this.target('gi', w / 8, h / 8), b = this.target('gi2', w / 8, h / 8); this.pass('rebote', a, { uL: L0, uD: tex.D, uA: tex.A, uInv: inv(a) }); for (const k of [1, 2.2]) { this.pass('borrar', b, { uS: a.t[0], uInv: inv(a), uDir: [k / a.w, 0] }); this.pass('borrar', a, { uS: b.t[0], uInv: inv(a), uDir: [0, k / a.h] }); } gi = a.t[0]; }
    }
    // 3. Niebla
    let fog = black; if (N.fo) { const F = this.target('niebla', w / 4, h / 4), col = rgb(Decor.biome ? Decor.biome.fog : PAL.sand[2]).map(v => Math.pow(v / 255, 1.6)), g = new Float32Array(16); this.gusts.forEach((q, i) => g.set([q.x, q.y, q.r * (0.5 + q.t * 0.7), Math.max(0, 1 - q.t / 2.4) * 1.3], i * 4)); this.pass('niebla', F, { uL: L0, uGrid: tex.grid, uInv: inv(F), uCam: cm, uWorld: world, uScale: F.w / w, uT: t, uDen: Math.min(0.85, X[5] * 0.62 + (E.fogW || 0) * 0.25), uWind: 1, uPaso: t + Clima.paso * 1.6, uCol: col, uAmb: E.amb, uGust: g, uOct: N.fo > 1 ? 5 : 2 }); fog = F.t[0]; }
    // 4. Composición con materiales
    const talk = N.df ? Gfx.focus : 0, S = this.target('escena', w, h, { lin: true }), amb = N.luz ? E.amb.map((v, i) => v * (1 - Math.min(0.26, E.sun * 0.34))) : [1, 1, 1];
    this.pass('compo', S, { uB: tex.B, uD: tex.D, uA: tex.A, uF: tex.F, uL0: L0, uL1: L1, uGi: gi, uSil: s0.t[0], uGrid: tex.grid, uFog: fog, uMur: mur, uSize: size, uCam: cm, uWorld: world, uAmb: amb, uSun: E.sunCol.map(v => v * E.sun), uMat: Materia.table(), uT: t, uHot: Materia.hot ? 1 : 0, uBand: N.luz > 2 ? 14 : 9, uDofBg: N.df > 1 && !Game.fighting ? 0.85 : 0, uLowF: 0.62, uWall: E.sun || Decor.biome && Decor.biome.sky ? 0.2 : 0.62, uLit: N.luz ? 1 : 0, uNm: N.nm, uMt: N.mt, uAo: N.ao, uGiOn: N.gi, uSh: N.sh, uFo: N.fo }); let cur = S;
    // 5. Agua, suelos pulidos y charcos
    if (N.rf) {
      const pools = Materia.pools.filter(q => q.x1 > cam.x - 80 && q.x0 < cam.x + w + 80 && q.y < cam.y + h + 90 && q.y1 > cam.y).slice(0, 7); if (World.flood > 0) pools.push({ x0: 2 * Q, x1: WORLD_W * A - 2 * Q, y: 15 * Q - 5 * World.flood, y1: 17 * Q }); const gloss = N.rf > 1 ? Materia.FISICO[Materia.suelo][3] : 0, wet = N.rf > 1 ? E.wet : 0;
      if (pools.length || gloss > 0.1 || wet > 0.02) { const W = this.target('agua', w, h), a = new Float32Array(32); pools.forEach((q, i) => a.set([q.x0, q.x1, q.y, q.y1], i * 4)); const some = !(gloss > 0.1 || wet > 0.02); // solo agua: se copia la escena y se dibuja nada más que alrededor de las charcas
        if (some) { let x0 = w, x1 = 0, y0 = h, y1 = 0; for (const q of pools) { x0 = Math.min(x0, q.x0 - cam.x - 72); x1 = Math.max(x1, q.x1 - cam.x + 72); y0 = Math.min(y0, q.y - cam.y - 97); y1 = Math.max(y1, Math.max(q.y1, q.y + 162) - cam.y); } x0 = clamp(Math.floor(x0), 0, w); y0 = clamp(Math.floor(y0), 0, h); x1 = clamp(Math.ceil(x1), x0, w); y1 = clamp(Math.ceil(y1), y0, h); gl.bindFramebuffer(gl.READ_FRAMEBUFFER, cur.f); gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER, W.f); gl.blitFramebuffer(0, 0, w, h, 0, 0, w, h, gl.COLOR_BUFFER_BIT, gl.NEAREST); gl.enable(gl.SCISSOR_TEST); gl.scissor(x0, y0, x1 - x0, y1 - y0); }
        const c = Luces.tint(Materia.hot ? PAL.ember[2] : Decor.biome && Decor.biome.vein ? Decor.biome.vein[4] : PAL.violet[4]); this.pass('agua', W, { uS: cur.t[0], uL0: L0, uGrid: tex.grid, uSize: size, uCam: cm, uWorld: world, uPool: a, uPools: pools.length, uWetOn: gloss > 0.1 || wet > 0.02, uT: t, uHot: Materia.hot ? 1 : 0, uGloss: gloss, uWet: wet, uCau: c }); gl.disable(gl.SCISSOR_TEST); cur = W; }
    }
    // 6. Resplandor en cascada
    let glow = black; if (N.bl > 0) {
      const q = []; let src = cur.t[0]; for (let i = 0; i < N.levels; i++) { const r = this.target('b' + i, w >> i + 1, h >> i + 1); this.pass(i ? 'bajar' : 'umbral', r, { uS: src, uInv: inv(r) }); q.push(r); src = r.t[0]; }
      gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE); for (let i = q.length - 1; i > 0; i--) this.pass('subir', q[i - 1], { uS: q[i].t[0], uInv: inv(q[i - 1]), uE: inv(q[i]), uK: 0.72 }); gl.disable(gl.BLEND); glow = q[0].t[0];
    }
    // 7. Rayos
    let rays = black, rk = 0; if (N.gr && E.sun > 0.05) { const r = this.target('rayos', w / 4, h / 4); this.pass('rayos', r, { uB: tex.B, uSil: s0.t[0], uInv: inv(r), uAt: [E.sunAt[0] / w, E.sunAt[1] / h], uCol: E.sunCol, uAsp: w / h, uN: N.luz > 3 ? 36 : 22 }); rays = r.t[0]; rk = 0.55 * Math.min(1, E.sun * 1.4) * Gfx.power; }
    // 8. Revelado
    const wr = new Float32Array(24); let nw = 0; if (N.pq > 1 && !VFX.calm) { for (const s of this.shocks) { const k = s.t / 0.38; wr.set([s.x, s.y, 20 + k * 230, (1 - k) * s.k], nw++ * 4); } for (const [x, y] of Decor.fires || []) if (nw < 6 && x > cam.x - 60 && x < cam.x + w + 60 && y > cam.y - 10 && y < cam.y + h + 160) wr.set([x, y, 0, -0.8], nw++ * 4); }
    const L4 = Anomalias.grietas(cam, w, h), gr = new Float32Array(16); L4.forEach((q, i) => gr.set(q, i * 4)); const p = Game.player, low = p && Game.mode === 'play' && !p.dead ? clamp(1 - p.hp / 28, 0, 1) : 0, tone = h2 => rgb(h2).map(v => v / 255), sh = tone(X[0]), m = (sh[0] + sh[1] + sh[2]) / 3;
    this.pass('final', null, { uS: cur.t[0], uG: glow, uR: rays, uSize: size, uCam: cm, uWarp: wr, uWarps: nw, uGri: gr, uGris: L4.length, uCorte: Anomalias.corte(h) || [0, 0, 0, 0], uShadow: sh.map(v => v - m * 0.8), uHigh: tone(X[1]), uT: t, uBloom: N.bl * 0.95, uRays: rk, uDof: talk * (N.df > 1 ? 1 : 0.7), uExpo: (N.pq ? X[4] : 1) * (N.pq ? 1.12 : 1), uSat: X[2], uCon: X[3], uAces: 0.6, uVig: N.pq ? N.vg : 0, uCa: N.ca ? 0.55 : 0, uHit: Gfx.hit * (N.pq > 1 ? 1 : 0), uHurt: N.pq > 1 ? low : 0, uPq: N.pq, uTaps: N.df > 1 ? 20 : 12 });
    G.setTransform(1, 0, 0, 1, 0, 0); G.drawImage(this.cv, 0, 0); this.ms = performance.now() - this.t0;
  },
  lights(n) {
    const gl = this.gl; if (!this.lvao) { this.lvao = gl.createVertexArray(); this.lbuf = gl.createBuffer(); gl.bindVertexArray(this.lvao); gl.bindBuffer(gl.ARRAY_BUFFER, this.lbuf); gl.bufferData(gl.ARRAY_BUFFER, Luces.N * 48, gl.DYNAMIC_DRAW); for (let i = 0; i < 3; i++) { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, 4, gl.FLOAT, false, 48, i * 16); gl.vertexAttribDivisor(i, 1); } }
    gl.bindVertexArray(this.lvao); gl.bindBuffer(gl.ARRAY_BUFFER, this.lbuf); gl.bufferSubData(gl.ARRAY_BUFFER, 0, Luces.buf.subarray(0, n * 12)); gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, n); gl.bindVertexArray(this.vao);
  },
};
