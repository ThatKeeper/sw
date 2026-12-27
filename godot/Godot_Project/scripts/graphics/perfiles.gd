class_name Perfiles
extends RefCounted
## CONFIGURACIÓN GRÁFICA. Un único sitio con lo que cada sistema puede gastar. Las opciones (js/ui/ajustes.js) escriben en Gfx.v,
## y los demás módulos de js/gfx/ solo leen de aquí. Con todo apagado (perfil Bajo) no se crea ni una textura: dibuja el Canvas 2D de siempre.
# «Gfx» en js/gfx/perfiles.js

# luz: iluminación (0 pintada, 1 a 4) · sh sombras · ao oclusión · gi rebote · nm relieve · mt materiales · rf reflejos · fo niebla · gr rayos
# bl resplandor · df profundidad · pq posproceso · ca aberración · vg viñeta · es estelas · de destrucción · fi intensidad · sk sacudida · fx partículas · q decorado
# cl clima · ia entorno que responde · oc focos y objetos que tapan la luz · an anomalías. Aparte, porque no dependen del equipo: hf parada de los golpes · im fotogramas de impacto
static var PERFILES
static var v = {}
static var drop = 0
static var level = 0
static var gpu = ""
# Lo que cuesta cada escalón de la luz: [escala del mapa de luz, luces a la vez, ángulos por sombra]
static var LUZ
# ---- Ajuste automático: si los fotogramas no llegan, suelta lastre por escalones; si soltarlo no arregla nada, lo devuelve ----
static var watch
# ---- Identidad de color de cada ambiente ----
# [sombras, luces altas, saturación, contraste, exposición, densidad de niebla]
static var COLOR
# Golpes de efecto: suben de golpe y se apagan solos. Los usan el posproceso y las opciones de intensidad
static var hit = 0
static var warm = 0
static var focus = 0
static var soft
static var now
static var wants:
	get:
		return _get_wants()
static var on:
	get:
		return _get_on()
static var color:
	get:
		return _get_color()
static var power:
	get:
		return _get_power()


static func _arranca():
	PERFILES = [
		[
			"Bajo",
			{
				luz = 0, sh = 0, ao = false, gi = false, nm = false, mt = false, rf = 0, fo = 0, gr = false, bl = 0, df = 0, pq = 0, ca = false, vg = 50, es = 1,
				de = 1, fi = 100, sk = 100, fx = 0.5, q = 1, cl = 1, ia = 1, oc = false, an = 1,
			 },
		],
		[
			"Medio",
			{
				luz = 2, sh = 1, ao = true, gi = false, nm = false, mt = false, rf = 0, fo = 0, gr = false, bl = 45, df = 0, pq = 1, ca = false, vg = 50, es = 1,
				de = 1, fi = 100, sk = 100, fx = 1, q = 2, cl = 2, ia = 1, oc = false, an = 1,
			 },
		],
		[
			"Alto",
			{
				luz = 3, sh = 2, ao = true, gi = true, nm = true, mt = true, rf = 1, fo = 1, gr = true, bl = 55, df = 1, pq = 2, ca = false, vg = 50, es = 2, de = 2,
				fi = 100, sk = 100, fx = 1, q = 2, cl = 2, ia = 2, oc = true, an = 2,
			 },
		],
		[
			"Ultra",
			{
				luz = 4, sh = 3, ao = true, gi = true, nm = true, mt = true, rf = 2, fo = 2, gr = true, bl = 65, df = 2, pq = 2, ca = false, vg = 50, es = 2, de = 3,
				fi = 100, sk = 100, fx = 1, q = 2, cl = 2, ia = 2, oc = true, an = 2,
			 },
		],
	]
	LUZ = [null, [0.25, 10, 128], [0.334, 18, 256], [0.5, 30, 256], [0.5, 44, 512]]
	watch = { n = 0, t = 0, was = 0, off = false }
	COLOR = {
		base = ["#1a1016", "#ffe9c4", 1.02, 1.05, 1, 0.35], polvo = ["#1c1014", "#ffe2ae", 1.02, 1.06, 1, 0.4],
		pueblo = ["#1e1018", "#ffdca4", 1.04, 1.05, 1.02, 0.35], cueva = ["#120c14", "#ffd9a8", 0.98, 1.07, 1.08, 0.55],
		interior = ["#160c0c", "#ffdfae", 1, 1.04, 1.06, 0.3], entranas = ["#100a1e", "#e8d4ff", 1.05, 1.07, 1.12, 0.75],
		candil = ["#180b10", "#ffd394", 1.06, 1.06, 1.06, 0.6], fundicion = ["#160a0c", "#ffd09a", 0.86, 1.05, 1.14, 0.55],
		lab = ["#08141a", "#dcf4e4", 0.94, 1.06, 1.1, 0.45], consagrada = ["#0a1220", "#e4eede", 0.88, 1.06, 1.06, 0.7],
		catacumba = ["#0a121a", "#e2ecd4", 0.86, 1.08, 1.14, 0.6], agua = ["#04141a", "#c8f4e0", 1, 1.06, 1.14, 0.7],
		villa = ["#0c0e1a", "#e4e8f8", 0.92, 1.05, 1.1, 0.4], huerto = ["#180e18", "#ffe0b4", 1, 1.05, 1.02, 0.5],
		reloj = ["#160e0a", "#ffe8b0", 0.98, 1.06, 1.1, 0.45], boveda = ["#0a120e", "#ffeaa8", 1, 1.06, 1.1, 0.4],
		huertohondo = ["#07140e", "#e4ffc8", 1.04, 1.05, 1.12, 0.7], noche = ["#080a1c", "#c8d8ff", 0.9, 1.05, 1.1, 0.55],
		nocheint = ["#140a14", "#ffd8a0", 1, 1.05, 1.08, 0.35], ruina = ["#140e10", "#f8e4bc", 0.9, 1.06, 1.04, 0.5],
		polvorin = ["#180a08", "#ffd090", 1.06, 1.07, 1.06, 0.6], tinta = ["#080a14", "#f4ecd4", 0.86, 1.08, 1.12, 0.4],
		linea = ["#061016", "#ffe8b0", 0.98, 1.07, 1.12, 0.6], direccion = ["#16080c", "#ffe0b0", 1.02, 1.07, 1.08, 0.35],
		linde = ["#220812", "#ffd8a0", 1.08, 1.05, 0.98, 0.45], cuevaroja = ["#180608", "#ffd0a4", 1.05, 1.07, 1.1, 0.6],
		desague = ["#04101a", "#c8f0f4", 1, 1.07, 1.14, 0.75], neutro = ["#0c0c0c", "#ffffff", 1, 1, 1, 0.45],
		sepia = ["#1c1008", "#ffe6b4", 0.45, 1.06, 1.04, 0.4], tinta_fria = ["#060c18", "#e6efff", 0.55, 1.1, 1.06, 0.5],
	 }


static func _get_wants():
	var v2 = v
	return not not (v2.get("luz") or v2.get("sh") or v2.get("ao") or v2.get("gi") or v2.get("nm") or v2.get("mt") or v2.get("rf") or v2.get("fo") or v2.get("gr") or v2.get("bl") or v2.get("df") or v2.get("pq") or v2.get("ca"))

static func _get_on():
	return wants and drop < 5

static func _get_color():
	var _t = JS.at(["", "neutro", "sepia", "tinta_fria"], v.get("pc", 0))
	var _t2 = _t if _t else JS.busca(MDataBiomas.BIOME.keys(), func(k = null): return JS.eq(MDataBiomas.BIOME.get(k), Decor.biome))
	var _t3 = COLOR.get(_t2 if _t2 else "base")
	return _t3 if _t3 != null else COLOR.get("base")

static func _get_power():
	return v.get("fi", 100) / 100.0


# ---- Elección de fábrica ----
static func detect():
	# sin tarjeta gráfica de verdad, Bajo; en el móvil, Medio; en lo demás, Alto. El ajuste automático hace el resto
	Perfiles.gpu = RenderingServer.get_video_adapter_name()
	Perfiles.level = 0
	if not Composicion.context():
		return 0
	Perfiles.soft = RegEx.create_from_string("(?i)swiftshader|llvmpipe|softpipe|software|basic render").search(gpu) != null
	Perfiles.level = 0 if soft else 1 if Navegador.tactil or OS.get_processor_count() < 4 else 2
	return level


# Qué perfil dibujan los valores actuales; -1 si es una mezcla
static func which(o = null):
	var _f = func(_p = null):
		var p = JS.at(_p, 1)
		return JS.claves(p).all(func(k = null): return JS.eq(o.get(k), JS.g(p, k)))
	return JS.busca_i(PERFILES, _f)

static func apply(o = null):
	var was = on
	Perfiles.v = {}
	var v2 = v
	for k in PERFILES[0][1]:
		v2[k] = o.get(k)
	v2.pc = o.get("pc")
	v2.ad = o.get("ad")
	v2.hf = o.get("hf")
	v2.im = o.get("im")
	Perfiles.pon()
	Perfiles.drop = 0
	watch.n = 0
	watch.off = false
	MArtPalette.ART.vig = v2.get("vg", NAN) / 50.0
	if was and not on:
		Composicion.sleep()
	return on


# Valores ya recortados por el ajuste automático: es lo que leen los sistemas en cada fotograma
static func pon():
	var v2 = v
	var d = drop
	var L = max(1 if v2.get("luz") else 0, v2.get("luz", NAN) - (1 if d > 1 else 0) - (1 if d > 3 else 0))
	var S = JS.at(LUZ, L)
	var _t = v2.get("gi") if L else L
	Perfiles.now = {
		luz = L, scale = JS.at(S, 0) * (0.75 if d > 2 else 1) if S != null else 0.25, lights = JS.at(S, 1) if S != null else 0,
		rays = JS.at(S, 2) if S != null else 128, sh = max(0, v2.get("sh", NAN) - (1 if d > 1 else 0) - (1 if d > 3 else 0)) if L else 0, ao = v2.get("ao"),
		gi = d < 3 if _t else _t, nm = d < 4 if v2.get("nm") else v2.get("nm"), mt = d < 4 if v2.get("mt") else v2.get("mt"),
		rf = min(1, v2.get("rf", NAN)) if d > 2 else v2.get("rf"), fo = min(1, v2.get("fo", NAN)) if d > 0 else v2.get("fo"),
		gr = d < 3 if v2.get("gr") else v2.get("gr"), bl = v2.get("bl", NAN) / 100.0, levels = 3 if d > 1 else 4, df = 0 if d > 1 else v2.get("df"),
		pq = v2.get("pq"), ca = v2.get("ca"), vg = v2.get("vg", NAN) / 100.0, cl = min(1, v2.get("cl", NAN)) if d > 3 else v2.get("cl"),
		ia = min(1, v2.get("ia", NAN)) if d > 3 else v2.get("ia"), oc = not not v2.get("oc") and L > 0 and v2.get("sh", NAN) > 0 and d < 2,
		an = min(1, v2.get("an", NAN)) if d > 3 else v2.get("an"),
	 }

static func measure(ms = null):
	var w = watch
	if not v.get("ad") or not wants or w.get("off") or Dom.hidden or JS.gt(ms, 250) or Juego.mode != "play":
		w.t = 0
		w.n = 0
		return
	w.t = w.get("t") + ms
	w.n = w.get("n") + 1
	if w.get("n") < 90:
		return
	var avg = float(w.get("t", NAN)) / w.get("n", NAN)
	var want = max(1000 / 50.0, 1000.0 / Juego.fpsMax * 1.15 if Juego.fpsMax else 0)
	w.t = 0
	w.n = 0
	if w.get("was") and avg > w.get("was", NAN) * 0.93:
		w.fail = w.get("fail") + 1
		if w.get("fail") >= 2:
			Perfiles.drop = max(0, drop - 2)
			w.off = true
			Perfiles.pon()
			w.was = 0
			return
	else:
		w.fail = 0
	if avg > want and drop < 5:
		w.was = avg
		Perfiles.drop += 1
		Perfiles.pon()
		if not on:
			Composicion.sleep()
	else:
		w.was = 0

static func pulse(n = null):
	Perfiles.hit = max(hit, n * v.get("fi", 100) / 100.0 * (0.3 if VFX.calm else 1))

static func tick(dt = null):
	Perfiles.hit = max(0, hit - dt * 3.2)
	var f = 1 if Juego.mode == "talk" or Juego.mode == "cine" else 0.7 if Juego.mode == "menu" else 0.8 if Juego.camp and Campana.shade > 0 else 0
	Perfiles.focus = MWorld.approach(focus, f, dt * 2.2)
