// Graba los assets del juego a archivos: node herramientas/exportar-assets.js [sprites] [musica] [sonidos] [fondos] [--todo]
// Abre el juego en Chromium (Playwright) con los assets apagados, hace sonar y dibujar cada cosa y guarda el resultado.
// Lo que hayas sustituido a mano NO se pisa: se reconoce porque su huella ya no coincide con assets/generado.json. Con --todo se rehace todo.
// Necesita: npm i -g playwright (con Chromium) y ffmpeg en el PATH.
const fs = require('fs'), path = require('path'), crypto = require('crypto'), { execFileSync } = require('child_process'), zlib = require('zlib'), root = path.join(__dirname, '..'), A = path.join(root, 'assets');
const { chromium } = require('playwright'), pack = require('./empaquetar-assets.js'), args = process.argv.slice(2), all = args.includes('--todo'), only = args.filter(a => a[0] !== '-'), want = k => !only.length || only.includes(k);
{ const odd = args.filter(a => !['sprites', 'musica', 'sonidos', 'fondos', '--todo', '--firma'].includes(a)); if (odd.length) { console.error(`No conozco ${odd.join(', ')}. Vale: sprites musica sonidos fondos --todo --firma. Sin nada, exporta todo lo que no hayas sustituido.`); process.exit(1); } }
const md5 = b => crypto.createHash('md5').update(b).digest('hex').slice(0, 12), genF = path.join(A, 'generado.json'), gen = fs.existsSync(genF) ? JSON.parse(fs.readFileSync(genF)) : {}, kept = [];
const mine = rel => { const f = path.join(A, rel); return !all && gen[rel] && fs.existsSync(f) && md5(fs.readFileSync(f)) !== gen[rel]; };
const put = (rel, buf) => { if (mine(rel)) { kept.push(rel); return; } const f = path.join(A, rel); fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, buf); gen[rel] = md5(buf); };
const TMP = fs.mkdtempSync(path.join(require('os').tmpdir(), 'assets-')), mp3 = (rel, b64, rate, kbps) => { if (mine(rel)) { kept.push(rel); return; } const i = path.join(TMP, 'x.raw'), o = path.join(TMP, 'x.mp3'); fs.writeFileSync(i, Buffer.from(b64, 'base64')); execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-f', 's16le', '-ar', String(rate), '-ac', '1', '-i', i, '-map_metadata', '-1', '-b:a', kbps + 'k', o]); put(rel, fs.readFileSync(o)); };

// PNG con paleta (tipo 3) escrito a mano: cabecera, colores, transparencia y filas comprimidas
const crcT = Array.from({ length: 256 }, (_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1; return n >>> 0; }), crc = b => { let c = 0xffffffff; for (const v of b) c = crcT[(c ^ v) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
const png = q => { if (q.png) return Buffer.from(q.png, 'base64'); const part = (t, d) => { const n = Buffer.alloc(4), c = Buffer.alloc(4), x = Buffer.concat([Buffer.from(t), d]); n.writeUInt32BE(d.length); c.writeUInt32BE(crc(x)); return Buffer.concat([n, x, c]); }, hd = Buffer.alloc(13); hd.writeUInt32BE(q.w); hd.writeUInt32BE(q.h, 4); hd[8] = 8; hd[9] = 3; const px = Buffer.from(q.px, 'base64'), raw = Buffer.alloc((q.w + 1) * q.h); for (let y = 0; y < q.h; y++) px.copy(raw, y * (q.w + 1) + 1, y * q.w, (y + 1) * q.w); return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), part('IHDR', hd), part('PLTE', Buffer.from(q.pal.flatMap(v => [v & 255, v >> 8 & 255, v >> 16 & 255]))), part('tRNS', Buffer.from(q.pal.map(v => v >>> 24))), part('IDAT', zlib.deflateSync(raw, { level: 9 })), part('IEND', Buffer.alloc(0))]); };

(async () => {
  const b = await chromium.launch({ args: ['--autoplay-policy=no-user-gesture-required'] }), p = await b.newPage({ viewport: { width: 1280, height: 720 } }); p.on('pageerror', e => { console.error('ERROR', e.stack); process.exitCode = 1; });
  await p.route('**/assets/indice.js', r => r.abort()); await p.route('**/assets/sonidos/paquete.js', r => r.abort());
  await p.goto('file://' + path.join(root, 'index.html')); await p.waitForFunction(() => document.body.classList.contains('ready'));
  await p.evaluate(() => {
    Assets.off = true; Game.loop = () => {}; Sfx.quiet = true;
    // Graba lo que suene dentro de fn. music: pasa por el mismo compresor que en el juego
    window.grabar = async (dur, fn, { rate = 44100, music = false } = {}) => {
      const S = Sfx, keep = { ctx: S.ctx, out: S.out, music: S.music, plucks: S.plucks, noiseBuf: S.noiseBuf }, c = new OfflineAudioContext(1, Math.ceil(dur * rate), rate); S.ctx = c; S.plucks = {}; S.noiseBuf = c.createBuffer(1, rate, rate); const d = S.noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
      S.out = c.createGain(); S.music = c.createGain(); if (music) { const k = c.createDynamicsCompressor(); S.music.gain.value = 0.275; S.music.connect(k).connect(c.destination); } else S.music.connect(c.destination); S.out.connect(c.destination); fn(); Object.assign(S, keep); return (await c.startRendering()).getChannelData(0); // la mesa se devuelve antes de esperar: se pueden grabar varias a la vez
    };
    window.b64 = u => { let s = ''; for (let i = 0; i < u.length; i += 32768) s += String.fromCharCode(...u.subarray(i, i + 32768)); return btoa(s); };
    // Hasta 256 colores basta una paleta: el PNG ocupa la mitad
    window.indexada = c => { const d = new Uint32Array(c.getContext('2d').getImageData(0, 0, c.width, c.height).data.buffer), m = new Map([[0, 0]]), o = new Uint8Array(d.length); for (let i = 0; i < d.length; i++) { const v = d[i] >>> 24 ? d[i] : 0; let k = m.get(v); if (k === undefined) { if (m.size > 255) return { png: c.toDataURL().split(',')[1] }; m.set(v, k = m.size); } o[i] = k; } return { w: c.width, h: c.height, pal: [...m.keys()], px: b64(o) }; };
    window.crudo = (x, { gain = 1, trim = true, rms = 0 } = {}) => { if (rms) { let top = 0; for (let i = 0; i < x.length; i += 2205) { let e = 0; for (let j = i; j < i + 2205 && j < x.length; j++) e += x[j] * x[j]; top = Math.max(top, e / 2205); } gain = rms / Math.sqrt(top || 1); } let n = x.length, peak = 0; for (const v of x) peak = Math.max(peak, Math.abs(v * gain)); if (trim) while (n > 200 && Math.abs(x[n - 1] * gain) < 0.0015) n--; const k = peak > 0.98 ? 0.98 / peak : 1, o = new Int16Array(n); for (let i = 0; i < n; i++) o[i] = Math.round(x[i] * gain * k * 32767 * Math.min(1, (n - i) / 200)); return b64(new Uint8Array(o.buffer)); };
  });
  const loops = {};
  if (want('sonidos')) {
    const base = [...fs.readFileSync(path.join(root, 'js/audio.js'), 'utf8').matchAll(/case '(\w+)'/g)].map(m => m[1]), names = [...new Set([...base, ...await p.evaluate(() => Sfx.names)])], many = { paso: 4, insert: 6, insertFine: 6, soul: 6, marca: 9 };
    for (const n of names) for (let i = 0; i < (many[n] || 1); i++) mp3(`sonidos/efectos/${n}${many[n] ? '-' + i : ''}.mp3`, await p.evaluate(async ([n, i]) => crudo(await grabar(3.2, () => Sfx.play(n, i))), [n, i]), 44100, 64);
    const kinds = await p.evaluate(() => Object.keys(FOE_VOX)); for (const k of kinds) for (const ev of ['calma', 'alerta', 'ataque', 'dolor', 'muerte']) for (const t of [0, 1]) mp3(`sonidos/enemigos/${k}-${ev}-${t}.mp3`, await p.evaluate(async ([k, ev, t]) => crudo(await grabar(2.4, () => Sfx.cry(k, ev, t)), { rms: { calma: 0.08, alerta: 0.19, ataque: 0.18, dolor: 0.15, muerte: 0.19 }[ev] * Math.max(1, FOE_VOX[k].loud || 1) }), [k, ev, t]), 44100, 56);
    const ids = await p.evaluate(() => [...Object.keys(VOCES), 'nadie']); for (const id of ids) mp3(`sonidos/voces/${id}.mp3`, await p.evaluate(async id => crudo(await grabar(1.25, () => { const now = Sfx.vox; Sfx.vox = function (o, bus) { now.call(this, { ...o, at: this.slot }, bus); }; [...'aeiou'].forEach((v, i) => { Sfx.slot = i * 0.25; Sfx.syllable(id, v); }); Sfx.vox = now; }), { trim: false, rms: 0.13 }), id), 44100, 48);
    console.log('sonidos:', names.length, 'efectos,', kinds.length, 'enemigos,', ids.length, 'voces');
  }
  if (want('musica')) {
    const jobs = (await p.evaluate(() => [['oleadas', false], ...Object.entries(THEMES).map(([k, m]) => [k, !!m.gallop])])).flatMap(([id, boss]) => [false, true].filter(hot => !(boss && !hot) && !(hot && ['alba', 'portada'].includes(id))).map(hot => [id, hot]));
    const one = async ([id, hot]) => { const key = id + (hot ? '-combate' : '-calma');
      const r = await p.evaluate(async ([id, hot]) => { const M = THEMES[id], bpm = M ? M.bpm[+hot] : hot ? 138 : 104, n = hot && !(M && M.gallop) ? 128 : M ? 192 : 128, st = 60 / bpm / 4, loop = n * st, x = await grabar(loop + 4, () => { for (let s = 0; s < n; s++) M ? Sfx.beat(M, s, s * st, s * st, hot) : Sfx.beat0(s, s * st, s * st, hot); }, { music: true }); return [crudo(x, { gain: 2.1 }), loop]; }, [id, hot]); loops[key] = { src: `musica/${key}.mp3`, bucle: +r[1].toFixed(4) }; mp3(`musica/${key}.mp3`, r[0], 44100, 64); };
    while (jobs.length) await Promise.all(jobs.splice(0, 4).map(one)); console.log('musica:', Object.keys(loops).length, 'bucles');
  }
  const words = [...new Set(['enemies', 'foes', 'foes-confines', 'bosses', 'boss-ventura'].flatMap(f => [...fs.readFileSync(path.join(root, 'js', f + '.js'), 'utf8').matchAll(/'([a-z][A-Za-z]{2,10})'/g)].map(m => m[1])))];
  if (want('sprites')) {
    const res = await p.evaluate(words => {
      const got = {}, groups = {}; let group; Sprites.spy = (k, c) => { if (got[k] || !group) return; got[k] = true; (groups[group] ??= []).push([k, c]); }; Sprites.cache.clear(); Scenery.items = {}; Things.big = {}; Wheel.pics = {};
      const hero = (a, f, sway) => { for (const d of [1, -1]) Sprites.get('h' + a + f + ',' + sway, d, g => Hero.draw(g, { a, f, sway })); };
      group = 'personajes/sexto'; for (let s = -2; s < 4; s++) { for (let f = 0; f < 10; f++) hero('run', f, s); for (let f = 0; f < 3; f++) hero('air', f, s); hero('land', 0, s); } for (let f = 0; f < 6; f++) hero('idle', f, 0); for (let f = 0; f < 2; f++) { hero('dash', f, 3); hero('dead', f, 0); } hero('hurt', 0, -2); for (let f = 0; f < 8; f++) hero('spin', f, 0); for (const a in MANAS) for (let f = 0; f < MANAS[a].length; f++) for (const s of [-2, 0, 3]) hero(a, f, s);
      group = 'personajes/gente'; for (const id in NPC) for (let f = 0; f < 2; f++) for (const d of [1, -1]) Folk.sprite(id, f, d);
      for (const kind in KINDS) {
        group = (KINDS[kind].boss ? 'jefes/' : 'enemigos/') + kind; const src = String(Enemy.prototype[kind] || '') + String(Foes.frame) + String(Beasts.frame), sts = ['move', ...words.filter(w => src.includes("'" + w + "'"))];
        const shot = (o, time) => { const e = Object.assign(Object.create(Enemy.prototype), { kind, x: 0, y: 0, w: KINDS[kind].w, h: KINDS[kind].h, hp: 50, maxHp: 100, vx: 0, vy: 0, ground: true, st: 'move', stun: 0, broken: 0, anim: 0, t: 0, dir: 1, aim: 0, phase: 1, alert: true, home: 0, wob: 0 }, o); let r; try { r = Foes.frame(e, time); } catch { return; } const [k, fn, opt = {}] = r, tell = (TELLS.has(e.st) || ['tollUp', 'dropUp', 'burst'].includes(e.st)) && e.stun <= 0; for (const d of [1, -1]) for (const o2 of tell ? [{ ...opt, line: PAL.crimson[4] }, opt] : [opt]) if (!got[k + (d < 0 ? '<' : '>') + (o2.line || '')]) { try { Sprites.get(k, d, fn, o2); } catch { /* estado que este enemigo no usa */ } } };
        for (const st of sts) for (const ph of kind === 'sereno' || KINDS[kind].boss ? [1, 2, 3] : [1]) for (let i = 0; i < 16; i++) for (const vx of [0, 60]) for (const t of [0, 0.1, 0.2, 0.3, 0.45, 0.6, 0.8, 1.1, 1.6]) shot({ st, vx, phase: ph, anim: (i + 0.5) / 16 * TAU, t }, i / 7.9 + 0.01);
        for (const st of ['aim', 'lassoUp', 'lasso', 'swingUp', 'castUp', 'open']) if (sts.includes(st)) for (let n = -13; n <= 13; n++) for (const t of [0.1, 0.7]) for (const i of [0, 1, 2, 3]) shot({ st, aim: n * 0.12, t }, i / 4 + 0.01);
        for (const o of [{ stun: 0.5 }, { broken: 1 }, { ground: false, vy: -200 }, { ground: false, vy: 200 }, { up: true }, { flee: 1, vx: 90 }, { loot: 5 }, { under: true }, { solid: true }]) for (let i = 0; i < 8; i++) for (const st of ['move', 'lunge', 'leap', 'charge', 'drop', 'roll']) shot({ ...o, st, anim: (i + 0.5) / 8 * TAU, t: i / 8 }, i / 4 + 0.01);
        if (kind === 'dummy') for (let w = -4; w < 5; w++) for (const d of [1, -1]) Sprites.get('d' + w, d, g => Foes.dummy(g, w));
      }
      group = 'objetos/armas'; for (const k of WEAPON_ORDER) Wheel.gun(G, k, true, 0, 0, false);
      // Objetos: se visitan todas las salas dibujando lo que hay en ellas, antes y después de tocarlo
      group = 'objetos/objetos'; const S = Camp.blank(); Camp.S = S; Game.camp = true; Camp.pools = []; for (const r of Object.values(ROOMS)) { Rooms.build(r, () => false); Camp.room = r; for (const o of World.objs) for (const on of [0, 1]) { const real = Camp.active; Camp.active = () => !!on; if (on) S.docs.push(o.id); try { Things.obj(G, { ...o, x: 100, y: 100 }, 0); } catch { /* necesita la sala montada */ } Camp.active = real; } }
      Sprites.spy = null; const sheets = {}, cells = {};
      for (const [name, list] of Object.entries(groups)) { // recorta lo vacío y coloca por estantes
        const cut = list.map(([k, c]) => { const g = c.getContext('2d'), W = c.width, H = c.height, d = g.getImageData(0, 0, W, H).data; let a = W, b2 = H, e = -1, f = -1; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (d[(y * W + x) * 4 + 3]) { if (x < a) a = x; if (x > e) e = x; if (y < b2) b2 = y; if (y > f) f = y; } return e < 0 ? null : { k, c, x: a, y: b2, w: e - a + 1, h: f - b2 + 1 }; }).filter(Boolean);
        const W = cut.some(q => q.w > 200) ? 4096 : 2048; cut.sort((a, b) => b.h - a.h); let x = 0, y = 0, row = 0; for (const q of cut) { if (x + q.w + 1 > W) { x = 0; y += row + 1; row = 0; } q.sx = x; q.sy = y; x += q.w + 1; row = Math.max(row, q.h); }
        const s = document.createElement('canvas'); s.width = W; s.height = y + row; const sg = s.getContext('2d'); for (const q of cut) { sg.drawImage(q.c, q.x, q.y, q.w, q.h, q.sx, q.sy, q.w, q.h); cells[q.k] = [name, q.sx, q.sy, q.w, q.h, q.x, q.y, q.c.width, q.c.height, q.c.ox || 0, q.c.oy || 0]; } sheets[name] = [indexada(s), cut.length, s.width, s.height];
      } return [sheets, cells];
    }, words); const idx = { hojas: {}, cuadros: res[1] }; for (const [n, [b64, k, w, h]] of Object.entries(res[0])) { put(`sprites/${n}.png`, png(b64)); idx.hojas[n] = `sprites/${n}.png`; console.log('sprites:', n, k, 'cuadros', w + 'x' + h); } pack.parte('sprites', idx);
  }
  if (want('fondos')) {
    const f = await p.evaluate(() => { const o = {}, png = indexada; Decor.keep(); Decor.arenaSet.layer.slice(0, 2).forEach((l, i) => { o['original-' + i] = png(l[0]); }); for (const [k, B] of Object.entries(BIOME)) if (B.back !== 'original') Decor.back(k, B).forEach((l, i) => { o[k + '-' + i] = png(l[0]); }); return o; }), idx = {}; for (const [k, b64] of Object.entries(f)) { put(`fondos/${k}.png`, png(b64)); idx[k] = `fondos/${k}.png`; } pack.parte('fondos', { fondos: idx }); console.log('fondos:', Object.keys(f).length);
  }
  if (want('musica')) pack.parte('musica', { musica: loops });
  await b.close(); fs.rmSync(TMP, { recursive: true }); fs.writeFileSync(genF, JSON.stringify(gen, null, 1)); if (!only.length || args.includes('--firma')) fs.writeFileSync(path.join(A, 'firma.txt'), pack.firma() + '\n'); pack.sonidos(); pack.pinturas(); if (kept.length) console.log('Sustituidos a mano, no se tocan:', kept.join(', '));
})();
