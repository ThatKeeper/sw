// QUÉ SE TRADUCE Y CÓMO SE LLAMA. Lo que toca al navegador (sonido, teclado, WebGL, carga de archivos) está escrito a mano en Godot.
const { K, T, INT, FLT, STR, BOOL, NUL, ANY, arr, obj, cls, join } = require('./analisis');
const Eq = 0, nul = t => join(t, NUL), fn = ret => T(K.FN, { ret }), El = obj('El'), L = obj('Lienzo');
// carpeta de Godot para cada archivo original
const DIR = [
  [/^data\/salas-|^rooms\.js|^data\/biomas/, 'data/salas'], [/^data\//, 'data/historia'], [/^config\.js|^art\/palette/, 'data/ajustes'], [/^(revolver|weapons|especiales)\.js/, 'scripts/weapons'], [/^player\.js/, 'scripts/player'], [/^(manas|soltura)\.js/, 'scripts/movement'], [/^contra\.js/, 'scripts/combat'],
  [/^(enemies|foes|foes-.*)\.js/, 'scripts/enemies'], [/^(bosses|boss-.*|bravos)\.js/, 'scripts/enemies/jefes'], [/^sentidos\.js/, 'scripts/ai'], [/^(world|trastorno)\.js/, 'scripts/world'], [/^(game|asistido)\.js/, 'scripts/core'],
  [/^campaign\/(cielo|pueblo|mecanismos|rutina|encuadre|guinos|prologo)/, 'scripts/world'], [/^campaign\/(dialogo|menus|cantina|velada|logros|revancha|otravida|caras)/, 'scripts/systems'], [/^campaign\//, 'scripts/systems'], [/^gfx\//, 'scripts/graphics'], [/^art\/|^render\.js/, 'scripts/art'], [/^ui|^portada|^secreto/, 'scripts/ui'],
];
const MANO = ['assets.js', 'audio.js', 'audio-campana.js', 'voces.js', 'orquesta.js', 'ui/sonidos.js', 'input.js', 'gfx/compositor.js', 'gfx/sombreadores.js', 'cuenta.js', 'art/view.js'];
const COMPAT = {
  Lienzo: { canvas: El, fillStyle: STR, strokeStyle: STR, globalAlpha: FLT, lineWidth: FLT, globalCompositeOperation: STR, imageSmoothingEnabled: BOOL, font: STR, textAlign: STR, textBaseline: STR, filter: STR, letterSpacing: STR, measureText: fn(T(K.DICT)), getImageData: fn(obj('Pixeles')), createImageData: fn(obj('Pixeles')), createLinearGradient: fn(obj('Degradado')), createRadialGradient: fn(obj('Degradado')), createPattern: fn(ANY), getTransform: fn(ANY) },
  Pixeles: { data: arr(INT), width: INT, height: INT },
  Degradado: { addColorStop: fn(NUL) },
  El: { ox: INT, oy: INT, flat: T(K.DICT, { e: El }), getContext: fn(L), width: INT, height: INT, style: obj('Estilo'), dataset: T(K.DICT, { e: STR }), classList: obj('Clases'), value: ANY, checked: BOOL, type: STR, id: STR, tagName: STR, className: STR, textContent: STR, innerHTML: STR, title: STR, hidden: BOOL, disabled: BOOL, tabIndex: INT, scrollTop: FLT, scrollHeight: FLT, scrollLeft: FLT, scrollWidth: FLT, clientHeight: FLT, clientWidth: FLT, offsetWidth: FLT, offsetHeight: FLT, offsetTop: FLT, offsetLeft: FLT, offsetParent: nul(El), parentElement: nul(El), parentNode: nul(El), firstChild: nul(El), firstElementChild: nul(El), lastElementChild: nul(El), nextElementSibling: nul(El), previousElementSibling: nul(El), children: arr(El), childNodes: arr(El), options: arr(El), selectedIndex: INT, isConnected: BOOL, naturalWidth: INT,
    querySelector: fn(nul(El)), querySelectorAll: fn(arr(El)), closest: fn(nul(El)), matches: fn(BOOL), contains: fn(BOOL), getBoundingClientRect: fn(T(K.DICT, { e: FLT })), getAttribute: fn(nul(STR)), hasAttribute: fn(BOOL), cloneNode: fn(El), toDataURL: fn(STR), getClientRects: fn(arr(ANY)) },
  Dom: { body: El, documentElement: El, head: El, activeElement: nul(El), hidden: BOOL, fullscreenElement: nul(El), createElement: fn(El), createTextNode: fn(El), getElementById: fn(El), querySelector: fn(nul(El)), querySelectorAll: fn(arr(El)), hasFocus: fn(BOOL), exitFullscreen: fn(ANY), fonts: ANY, readyState: STR },
  Fecha: { getMinutes: fn(INT), getHours: fn(INT), getMonth: fn(INT), getDate: fn(INT), getFullYear: fn(INT), getTime: fn(FLT), toLocaleDateString: fn(STR), toLocaleTimeString: fn(STR) },
  Clases: { contains: fn(BOOL), toggle: fn(BOOL) }, Estilo: { getPropertyValue: fn(STR) },
  Entrada: { mx: FLT, my: FLT, wheel: FLT, down: T(K.DICT, { e: BOOL }), hit: T(K.DICT, { e: BOOL }), up: T(K.DICT, { e: BOOL }), take: fn(BOOL), takeUp: fn(BOOL), held: fn(BOOL), press: fn(NUL), release: fn(NUL), flush: fn(NUL), clear: fn(NUL) },
  Vista: { s: FLT, w: INT, h: INT, sx: FLT, sy: FLT, W: FLT, H: FLT, res: FLT, hud: FLT, off: FLT, ox: FLT, oy: FLT, cv: El, g: L, fit: fn(NUL) },
};
// singletons escritos a mano: nombre en JS -> clase en Godot
const HECHOS = { Input: 'Entrada', Sfx: 'Sonido', Assets: 'Recursos', Orquesta: 'Orquesta', Compo: 'Composicion', Cloud: 'Nube', Perfil: 'Perfil', Equipo: 'Equipo', Idioma: 'Idioma', Botones: 'Botones', Cues: 'Pistas', View: 'Vista', Reel: 'Carrete', document: 'Dom' };
const N = fn(NUL), En = nul(obj('Enemy')), Q = T(K.DICT);
const TIPOS = {
  Sonido: { from: En, ctx: BOOL, quiet: BOOL, heat: FLT, theme: STR, menu: STR, names: arr(STR), step: INT, vol: FLT, musicVol: FLT, out: ANY, init: N, buses: N, foe: N, noise: N, place: N, play: N, scene: N, setVol: N, talk: N, tone: N, ambience: N, menuTheme: N },
  Recursos: { back: fn(BOOL), deck: nul(Q), frame: fn(nul(Q)), hush: fn(NUL), load: N, off: BOOL, sheets: Q },
  Orquesta: { descubre: N, eco: BOOL, entra: N, tick: N },
  Composicion: { on: BOOL, begin: N, end: N, lit: BOOL },
  Nube: { name: STR, tail: STR, view: fn(arr(El)), uid: fn(STR), back: N, boot: N, focus: N, gone: N, open: N, start: N, tick: N, touch: N },
  Perfil: { n: fn(INT), add: fn(INT), mark: fn(BOOL), save: N, load: N, d: Q, dirty: BOOL }, Carrete: { frame: fn(ANY) }, Idioma: { t: fn(STR) },
};
const FVOX = T(K.DICT, { e: Q });
const mano = {}; for (const [a, b] of Object.entries(HECHOS)) mano[a] = cls(b);
Object.assign(mano, { innerWidth: FLT, innerHeight: FLT, devicePixelRatio: FLT, navigator: cls('Navegador'), location: cls('Lugar'), screen: cls('Pantalla'), artC: El, G: L, screenG: L, THEMES: T(K.DICT, { e: Q }), FOE_VOX: FVOX });
const ref = { ...HECHOS, innerWidth: 'Dom.innerWidth', innerHeight: 'Dom.innerHeight', devicePixelRatio: 'Dom.devicePixelRatio', navigator: 'Navegador', location: 'Lugar', screen: 'Pantalla', artC: 'Vista.artC', G: 'Vista.G', screenG: 'Vista.screenG', FOE_VOX: 'Voces.FOE_VOX', THEMES: 'Orquesta.THEMES', onKey: 'Entrada.onKey' };
const RENOMBRA = { Player: 'Jugador', Enemy: 'Enemigo', World: 'Mundo', Game: 'Juego', Camp: 'Campana', Render: 'Pintor', UI: 'Interfaz', Kit: 'Kit', Icons: 'Iconos', Light: 'Luz', Light2D: 'Luz2', Materials: 'Materiales', Sprites: 'Sprites', Rooms: 'Salas', Menus: 'Menus', Talk: 'Dialogo', Title: 'Portada', Touch: 'Tactil', Pad: 'Mando', Keys: 'Teclas', Opts: 'Opciones', Gfx: 'Perfiles', Particles: 'Particulas', Words: 'Rotulos', Hero: 'Forastero', Beasts: 'Bestiario', Folk: 'Vecinos', Moves: 'Movimientos', Nav: 'Navegacion', Eye: 'Ojo', Map: 'Mapa' };
// La copia iluminada del decorado no se calcula punto a punto: la enciende el sombreador al mostrarla (Luz.brillo, asoma)
const LUZ = [/lg\.globalCompositeOperation = 'color-dodge'; lg\.fillStyle = (.*?); lg\.fillRect\(0, 0, c\.width, c\.height\); lg\.globalCompositeOperation = 'lighter'; lg\.fillStyle = '#26130a'; lg\.fillRect\(0, 0, c\.width, c\.height\); lg\.globalCompositeOperation = 'destination-in'; lg\.drawImage\(c, 0, 0\);/, "l.brillo = Light.brillo($1, '#26130a');"];
module.exports = {
  MANO, HECHOS, mano, ref, COMPAT,
  manoClase: new Set([...Object.values(HECHOS), ...Object.keys(COMPAT), 'Navegador', 'Lugar', 'Pantalla', 'Nube', 'Perfil', 'Pistas']),
  mod: f => 'M' + f.replace(/\.js$/, '').split(/[\/-]/).map(s => s[0].toUpperCase() + s.slice(1)).join(''),
  ruta: f => (DIR.find(d => d[0].test(f)) || [0, 'scripts/core'])[1],
  archivo: f => f.replace(/\.js$/, '').split('/').pop().replace(/-/g, '_'),
  clase(nm) { return HECHOS[nm] || RENOMBRA[nm] || (this.choca.has(nm) ? nm + 'DG' : nm); },
  manoNew: {}, choca: new Set(), clases: new Set([]), datos: new Set(['CFG', 'WEAPON', 'KINDS', 'BOSSES', 'SCRIPTS', 'NPC', 'SPOTS', 'DOCS']), reserv: new Set(['JS', 'El', 'Lienzo', 'Dom', 'Almacen']),
  manoProp(c, n) { if (COMPAT[c]) return COMPAT[c][n] || ANY; if (TIPOS[c]) return TIPOS[c][n] || ANY; if (this.manoClase.has(c)) return ANY; return null; },
  fijo: () => false,
  // Tipos que se saben y que la deducción ensucia
  fija: { 'Player.gun': T(K.OBJ, { c: new Set(['Revolver', 'Carbine', 'Shotgun', 'BoltRifle']) }), 'Player.guns': T(K.DICT, { e: T(K.OBJ, { c: new Set(['Revolver', 'Carbine', 'Shotgun', 'BoltRifle']) }) }), 'Enemy.st': STR, 'Game.player': obj('Player'), 'Game.enemies': arr(obj('Enemy')) },
  // Retoques al original antes de traducir: solo lo que en JS reescribe métodos sobre la marcha
  parches: {
    'art/scenery.js': [[/const \[f, g\] = mkCanvas\(SW, 110\).*\n.*\n    g\.putImageData\(im, 0, 0\); this\.fog = f;/, 'this.fog = this.niebla();'], LUZ],
    'art/decorado.js': [LUZ, [/this\.cache\.size > 4/, 'this.cache.size > (Equipo.movil ? 1 : 4)']],
    'art/pixel.js': [[/this\.cache\.size > 900/, 'this.cache.size > (Equipo.movil ? 450 : 900)']],
    // Un enemigo no tiene «life»: en la web undefined <= 0 es falso
    'campaign/ojo.js': [[/m\.o\.life <= 0\)/, '(m.o.life ?? 1) <= 0)']],
    'campaign/dialogo.js': [[/this\.full = s;/, 's = Idioma.t(s); this.full = s;'], [/typeof script === 'string' \? SCRIPTS\[script\]/, "script === 'censo' ? Pueblo.census() : typeof script === 'string' ? SCRIPTS[script]"]], // el censo se escribe al leerlo
    // El texto se escribe letra a letra: se traduce antes de empezar
    'campaign/cine.js': [[/Kit\.btn\('side', 'Saltar'/, "Kit.btn('side', 'Saltar la escena'"], [/this\.on\.shots\[this\.i\]\.txt/g, 'Idioma.t(this.on.shots[this.i].txt)'], [/\bs\.txt\b/g, 'Idioma.t(s.txt)']],
    'render.js': [[/screenG\.drawImage\(Hud\.over, 0, 0, View\.cv\.width, View\.cv\.height\)/, 'Hud.encima()']],
    'art/objetos.js': [[/for \(let r = y0; r <= y1; r\+\+\) for \(let c = x0; c <= x1; c\+\+\) \{\s*const k = World\.grid\[r \* MW \+ c\]; if \(k < PLANKS\) continue; const x/, 'for (const [c, r, k] of Materia.sueltas(x0, y0, x1, y1)) { const x']],
    'art/actors.js': [[/armSG\.globalCompositeOperation = 'source-over'; armSG\.clearRect\(0, 0, 200, 170\); armSG\.drawImage\(armC, 0, 0\); armSG\.globalCompositeOperation = 'source-in'; armSG\.fillStyle = PAL\.ink; armSG\.fillRect\(0, 0, 200, 170\);/, ''], [/G\.drawImage\(armS, a \/ 2 - 100, b \/ 2 - 130\)/, 'G.sombra(armC, a / 2 - 100, b / 2 - 130, PAL.ink)']],
    'ui.js': [[/\$\('restart'\)\.hidden = !!Game\.camp;/, "$('restart').hidden = !!Game.camp; const gu = $('guarda'); if (gu) gu.hidden = !Game.camp || !!Trial.on;"], [/\+localStorage\.getItem\('seis-tumbas-mejor'\) \|\| 0/, "parseInt(localStorage.getItem('seis-tumbas-mejor') || 0)"], [/c\.setAttribute\('aria-label', txt\);/, "c.set_meta('rotulo', [id, txt, size, hi, low, th]); c.setAttribute('aria-label', Idioma.t(String(txt)));"]],
    'ui/cuadernos.js': [[/\(m\.reward \|\| \[\]\)\.map\(r => \{ const \[k, v\]/, "(m.reward || []).map(r => { const [k, v = '']"]],
    // En la web, abrir el mapa dentro de una sala de maña rompía: ninguna puerta lleva a ella. Se marca la última hoguera
    // Opciones propias de un programa instalado: ventana, sincronización, idioma, mandos, disposición táctil y copias de seguridad
    'ui/ajustes.js': [
      [/'El navegador la activa con la primera tecla o clic de cada visita\.'\],/, "'También con F11 o Alt e Intro.'],\n    ...Equipo.VIDEO,"],
      [/\[\[0, 'Sincronizados con la pantalla'\], \[60, 'Hasta 60'\], \[30, 'Hasta 30'\]\], 'La sincronización vertical la pone siempre el navegador\.'/, "[[0, 'Sin tope'], [240, 'Hasta 240'], [165, 'Hasta 165'], [144, 'Hasta 144'], [120, 'Hasta 120'], [90, 'Hasta 90'], [60, 'Hasta 60'], [30, 'Hasta 30']], 'Un tope bajo gasta menos batería y calienta menos.'"],
      [/ El iPhone no deja que una página vibre\./, ''], [/, \['tf', 'tactil'.*?\],$/m, ', ...Equipo.TACTIL,'],
      [/\['ai', 'juego'/, "...Equipo.MANDO, ...Equipo.JUEGO, ['ai', 'juego'"],
      [/ Touch\.full = o\.tf;/, ' Touch.full = false;'], [/ Game\.fpsMax = o\.fp;/, ' Equipo.aplica(o);'],
      [/Keys\.PADS\[i\]/g, 'Botones.nombre(i)'], [/ para que el navegador lo vea/, ''], [/El navegador no deja guardar las opciones/, 'No se han podido guardar las opciones'], [/Este equipo no tiene WebGL 2: se usa la luz pintada\./, 'Este equipo usa la luz pintada.'], [/Este navegador no permite la pantalla completa/, 'Este equipo no permite la pantalla completa'],
      [/' Este navegador no deja usar los efectos avanzados\.'/, "' Este equipo no puede con los efectos avanzados.'"],
      [/(this\.row\(k\)\[4\] = P\[k\];)/, '$1 Equipo.fabrica(this.LIST);'], [/( this\.keys\(\); this\.show\(this\.tab\);)/, ' Equipo.monta(box);$1'],
    ],
    'ui/controles.js': [[/return this\.PADS\[b\]; if \(code === 'Escape'\) return 'Inicio';/, "return Botones.nombre(b); if (code === 'Escape') return Botones.nombre(9);"], [/k\.textContent = this\.label\(k\.dataset\.key\);/, 'k.textContent = this.label(k.dataset.key); Botones.pon(k);'], [/Math\.abs\(v\) < 0\.28/, 'Math.abs(v) < Equipo.muerta']],
    'ui/kit.js': [[/k\.dataset\.key = code; return k;/, 'k.dataset.key = code; Botones.pon(k); return k;']],
    'ui/tactil.js': [[/const s = getComputedStyle\(this\.probe\), n = k => parseFloat\(s\[k\]\) \|\| 0;/, 'const n = k => Equipo.borde(k);'], [/const n = Math\.hypot\(this\.x, this\.y\), on = n > 0\.28/, 'const n = Math.hypot(this.x, this.y), on = n > Equipo.palanca'], [/far > this\.U \* 0\.3/, 'far > this.U * Equipo.arrastre']],
    'campaign/camp.js': [[/El navegador no deja guardar datos/, 'No se ha podido guardar. Mira si queda sitio en el disco']],
    'portada.js': [[/\+localStorage\.getItem\(this\.KEY\) \|\| 1/g, '(parseInt(localStorage.getItem(this.KEY) || 1))'], [/El navegador no deja que una página se cierre sola\. Tus partidas ya están guardadas: puedes cerrar esta pestaña\./, 'Tus partidas ya están guardadas. Puedes cerrar el juego.'], [/return el\('div', 'slotrow', big, x\);/, "return Equipo.ranura(n, el('div', 'slotrow', big, x));"]],
    'ui/materiales.js': [[/Assets\.sheets\['fondo:' \+ key \+ '-' \+ i\]/, "Assets.back(key + '-' + i)"]], // los fondos se cargan al pedirlos
    'ui/mapa.js': [[/B = box\.getBoundingClientRect\(\), Q = q\.getBoundingClientRect\(\)/, 'B = box.caja_quieta(), Q = q.caja_quieta()'], [/here\(\) \{ const r = Camp\.room,/, 'here() { const r = Camp.room.trial ? ROOMS[Camp.S.rest.room] : Camp.room,'], [/let pinch = 0; box/, 'let pinch = 0, flip = null; box'], [/const flip = z =>/, 'flip = z =>']],
    'bosses.js': [[/^  (cuervo|horror|custodio)\((dt[^)]*)\)/gm, '  $1Suyo($2)']],
    'boss-ventura.js': [[/^  ventura\((dt[^)]*)\)/gm, '  venturaSuyo($1)']],
    'bravos.js': [[/return f\.call\(e, dt, p, dx, dy, ad\)/, 'return e[f](dt, p, dx, dy, ad)'], [/^for \(const k of \['cuervo'.*$/m, 'Object.assign(Enemy.prototype, {\n' + ['cuervo', 'horror', 'custodio', 'ventura'].map(k => `  ${k}(dt, p, dx, dy, ad) { return this.plus ? Bravo.own(this, '${k}Suyo', dt, p, dx, dy, ad) : this.${k}Suyo(dt, p, dx, dy, ad); },`).join('\n') + '\n});']],
    'boss-seis.js': [[/^for \(const k of Object\.keys\(SCORE\)\) Enemy.*$/m, 'Object.assign(Enemy.prototype, {\n' + 'ruelas luna prieto grillo rosaura jonas maquinista sujeto falsario traidor'.split(' ').map(k => `  ${k}(dt, p, dx, dy, ad) { return Seis.think(this, dt, p, dx, dy, ad); },`).join('\n') + '\n});']],
    'art/characters.js': [[/^  pose\(/m, '  poseBase('], [/^  arms\(/m, '  armsBase(']],
    'gfx/porte.js': [[/^\{ const base = Hero\.pose; Hero\.pose = function \(p, v\) \{(.*)return base\.call\(this, p, v\); \}; \}/m, 'Object.assign(Hero, { pose(p, v) {$1return this.poseBase(p, v); } });']],
    'art/armas.js': [[/^\{ const base = Hero\.arms; Hero\.arms = function \(g, p, v, q\) \{(.*)base\.call\(this, g, p, v, q\); \}; \}/m, 'Object.assign(Hero, { arms(g, p, v, q) {$1this.armsBase(g, p, v, q); } });']],
    // Las cuentas que el original escribía como «get» en las fichas de los juegos pasan a ser funciones
    'campaign/cantina.js': [
      [/this\.w = pick\(this\.WORDS\)/, 'this.w = Idioma.t(pick(this.WORDS))'], [/for \(const ch of String\(s\)\.toUpperCase\(\)\)/, 'for (const ch of Idioma.t(String(s)).toUpperCase())'], [/x - String\(s\)\.length \* 2 \* k/, 'x - Idioma.t(String(s)).length * 2 * k'],
      [/begin\(id, n\) \{ this\.id = id;/, 'begin(id, n) { this.id = id; this._estrena(id);'], [/get mx\(\)/, 'mx()'], [/get my\(\)/, 'my()'], [/x = this\.mx, y = this\.my/g, 'x = this.mx(), y = this.my()'], [/get w\(\) \{ return 0\.13/, 'ancho() { return 0.13'], [/get pos\(\)/, 'pos()'], [/this\.pos\b(?!\()/g, 'this.pos()'],
      [/^(    (?:push|draw|step)\(.*this\.z.*)$/gm, m => m.replace(/this\.w\b/g, 'this.ancho()')], [/get x\(\) \{ const p/, 'hoja() { const p'], [/get mul\(\)/, 'paga()'],
      [/const x = this\.x, (i = this\.F|y = 80)/g, 'const x = this.hoja(), $1'], [/String\(this\.mul\)/, 'String(this.paga())'], [/M\.end\(this\.mul, `\$\{this\.n\} huecos/, 'M.end(this.paga(), `${this.n} huecos'], [/off: this\.mul \? '' : 'Al menos/, "off: this.paga() ? '' : 'Al menos"],
    ],
    'campaign/pueblo.js': [[/Object\.defineProperty\(SCRIPTS, 'censo'.*?\}\);/, "SCRIPTS.censo = [];"]],
    'gfx/destrozos.js': [[/s\.add = n => \{.*?\}; return s; \}/, 'this.guarda = { L, Z, id }; return s; } this.guarda = null;'], [/^  at\(q\) \{/m, "  // Apunta un cacharro roto: en la campaña, además, en la partida guardada\n  apunta(n) { const G = this.guarda; if (G && !this.set.has(n) && G.L.length < 40) { G.L.push(n); G.Z[G.id] = G.L; } this.set.add(n); },\n  at(q) {"], [/this\.set\.add\(q\.n\)/g, 'this.apunta(q.n)']],
    'revolver.js': [[/^if \(typeof module.*$/m, '']], 'weapons.js': [[/^if \(typeof module.*$/m, '']],
  },
};
