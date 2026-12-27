class_name Opciones
extends RefCounted
## OPCIONES. Cada ajuste es una línea de esta tabla: cambia algo de verdad al momento y se guarda en el navegador.
## Las claves v, z, m, s, t y p vienen de versiones anteriores y conservan su significado.
# «Opts» en js/ui/ajustes.js

static var KEY = "seis-tumbas-opciones"
static var tab = "video"
static var now = {}
static var wait = null
static var TABS
static var LIST
static var wantFull
static var ready


static func _arranca():
	TABS = {
		video = ["Vídeo", "pantalla"], graf = ["Gráficos", "fuego"], audio = ["Sonido", "sonido"], tactil = ["Táctil", "mano"],
		controles = ["Controles", "tecla"], juego = ["Juego", "tambor"], asist = ["Asistido", "herradura"], acceso = ["Accesibilidad", "ojo"],
	 }
	LIST = [["fs", "video", "Pantalla completa", "on", false, "full", "El navegador la activa con la primera tecla o clic de cada visita."], [
		"rs", "graf", "Resolución", "sel", 1, [[1, "La de la pantalla"], [0.75, "Tres cuartos"], [0.5, "La mitad"]],
		"Bajarla alivia al equipo. El dibujo se ve menos nítido.",
	], [
		"fp", "video", "Fotogramas", "sel", 0, [[0, "Sincronizados con la pantalla"], [60, "Hasta 60"], [30, "Hasta 30"]],
		"La sincronización vertical la pone siempre el navegador.",
	], [
		"hs", "video", "Tamaño del indicador", "sel", 1, [[0.85, "Pequeño"], [1, "Normal"], [1.25, "Grande"], [1.5, "Muy grande"]],
		"Arma, salud y Ojo Muerto durante la partida.",
	], [
		"cm", "video", "Cámara", "sel", 2, [[0, "Fija en ti"], [1, "Sigue la acción"], [2, "Y se acerca en las escenas"]],
		"Se inclina hacia los enemigos, enseña el suelo en las caídas y mira lo que acaba de abrirse.",
	], [
		"q", "graf", "Detalle del decorado", "sel", 2, [[2, "Alto"], [1, "Medio"], [0, "Bajo"]],
		"Niebla pintada entre montañas, primer plano en sombra y marcas que se quedan en las paredes.",
	], [
		"luz", "graf", "Iluminación", "sel", 3, [[0, "Pintada"], [1, "Baja"], [2, "Media"], [3, "Alta"], [4, "Ultra"]],
		"Faroles, fuegos, balas y fogonazos alumbran de verdad. Pintada es la de siempre, sin tarjeta gráfica.",
	], [
		"sh", "graf", "Sombras", "sel", 2, [[0, "No"], [1, "Sencillas"], [2, "Suaves"], [3, "Muy suaves"]],
		"Paredes que tapan la luz. Desde Suaves, también las figuras proyectan la suya. Necesita la iluminación.",
	], ["gi", "graf", "Luz rebotada", "on", true, "gfxgi", "Lo iluminado tiñe lo que tiene cerca. Necesita la iluminación."], ["ao", "graf", "Oclusión ambiental", "on", true, "gfxao", "Rincones y bajos más oscuros."], ["nm", "graf", "Relieve", "on", true, "gfxnm", "La luz resbala por la roca, la madera y la ropa según de dónde venga."], [
		"mt", "graf", "Materiales", "on", true, "gfxmt",
		"Brillo del metal, piel y tela que dejan pasar la luz, contornos encendidos. Necesita la iluminación.",
	], ["rf", "graf", "Reflejos", "sel", 1, [[0, "No"], [1, "Agua y cáusticas"], [2, "Agua, charcos y suelos pulidos"]]], [
		"fo", "graf", "Niebla volumétrica", "sel", 1, [[0, "No"], [1, "Ligera"], [2, "Detallada"]],
		"Bancos que se mueven con el viento, cogen la luz y se abren con las explosiones.",
	], ["gr", "graf", "Rayos de luz", "on", true, "gfxgr", "Del sol y de la luna, al aire libre."], ["bl", "graf", "Resplandor", "vol", 55, "gfxbl", "Solo de lo que arde o brilla por sí mismo."], ["df", "graf", "Profundidad de campo", "sel", 1, [[0, "No"], [1, "En conversaciones y escenas"], [2, "También el fondo, sin combate"]]], [
		"pq", "graf", "Posproceso", "sel", 2, [[0, "No"], [1, "Tonos de película"], [2, "Completo"]],
		"Completo añade el color de cada lugar, el aire que tiembla y las ondas de choque.",
	], ["pc", "graf", "Color", "sel", 0, [[0, "El de cada lugar"], [1, "Neutro"], [2, "Sepia"], [3, "Tinta fría"]], "Con el posproceso completo."], ["vg", "graf", "Viñeta", "vol", 50, "gfxvg", "Bordes oscuros de la pantalla."], ["ca", "graf", "Aberración cromática", "on", false, "gfxca", "Colores que se separan hacia los bordes."], ["fx", "graf", "Partículas", "sel", 1, [[1, "Todas"], [0.5, "La mitad"], [0.15, "Las justas"]], "Polvo, chispas, astillas, ceniza y salpicaduras."], [
		"de", "graf", "Destrucción", "sel", 2, [[0, "No"], [1, "Pocos trozos"], [2, "Normal"], [3, "Todo por los suelos"]],
		"Cajas, botellas, faroles y cacharros que se rompen. No cambia el camino ni los combates.",
	], [
		"cl", "graf", "Clima", "sel", 2, [[0, "Solo el tono del cielo"], [1, "Ligero"], [2, "Completo"]],
		"Lluvia, polvo, niebla, charcos y relámpagos. Las reglas del tiempo son las mismas en los tres.",
	], [
		"ia", "graf", "Entorno que responde", "sel", 2, [[0, "No"], [1, "Lo cercano"], [2, "Todo"]],
		"Faroles, sogas y verjas que se mueven con los golpes y el viento. Polvo según lo que pisas.",
	], [
		"oc", "graf", "Focos y objetos que tapan la luz", "on", true, "gfxoc",
		"Cajas y barriles proyectan sombra y las pantallas de chapa alumbran hacia abajo. Necesita las sombras.",
	], [
		"an", "graf", "Anomalías", "sel", 2, [[0, "No"], [1, "Discretas"], [2, "Completas"]],
		"Lo que no encaja cerca de la veta. Discretas quita las franjas y los trozos de imagen descolocados.",
	], ["hf", "graf", "Parada de los golpes", "vol", 100, "gfxhf", "El instante en que todo se detiene al acertar. A cero, el juego no se para nunca."], [
		"im", "graf", "Fotogramas de impacto", "sel", 1, [[0, "No"], [1, "Breves"], [2, "Marcados"]],
		"Un destello en silueta en remates, contras y explosiones. Con movimiento reducido no salen.",
	], ["es", "graf", "Estelas", "sel", 2, [[0, "No"], [1, "Cortas"], [2, "Largas"]], "Rastro del impulso, de las mañas y de los proyectiles."], ["fi", "graf", "Intensidad de los efectos", "vol", 100, "gfxfi", "Fogonazos, ondas, estelas y golpes de color."], ["sk", "graf", "Fuerza de la sacudida", "vol", 100, "gfxsk", "Temblor y tirón de cada arma. Para quitarla del todo, también está en Accesibilidad."], ["ad", "graf", "Ajuste automático", "on", true, "gfxad", "Si el juego va a tirones, baja solo lo que más cuesta. No toca estas opciones."], ["g", "audio", "General", "vol", 100, "gen"], ["v", "audio", "Efectos", "vol", 70, "vol"], ["m", "audio", "Música", "vol", 50, "mus"], ["z", "audio", "Voces", "vol", 80, "voz"], ["a", "audio", "Ambiente", "vol", 80, "amb"], [
		"rv", "audio", "Eco de los lugares", "on", true, "reverb",
		"La mina, la nave y el cuarto suenan distinto, y lo que está detrás de una pared se oye sordo.",
	], ["u", "audio", "Interfaz", "vol", 80, "uiv"], [
		"tz", "tactil", "Tamaño de los botones", "sel", 1, [[0.85, "Pequeños"], [1, "Normales"], [1.12, "Grandes"], [1.25, "Muy grandes"]],
		"Crecen desde la esquina.",
	], ["to", "tactil", "Opacidad de los botones", "vol", 78, "topac"], ["tl", "tactil", "Cambiar de manos", "on", false, "tleft", "La palanca a la derecha y los botones a la izquierda."], ["tb", "tactil", "Vibración", "on", true, "tbuzz", "Un toque corto en cada botón. El iPhone no deja que una página vibre."], [
		"tf", "tactil", "Pantalla completa al jugar", "on", true, "tfull",
		"En iPhone hay que añadir el juego a la pantalla de inicio desde el menú de compartir.",
	], ["ps", "controles", "Velocidad de la mira con mando", "vol", 50, "psens", "El ratón apunta donde está el cursor y no necesita ajuste."], ["rb", "controles", "Vibración del mando", "on", true, "rumble"], [
		"ai", "juego", "Ayuda al apuntar", "sel", 0, [[0, "Ninguna"], [1, "Suave"], [2, "Fuerte"]],
		"Corrige el tiro hacia el enemigo más centrado. Con mando siempre hay algo de ayuda.",
	], ["gu", "juego", "Guía de recarga", "sel", 2, [[2, "Dibujos y texto"], [1, "Solo dibujos"], [0, "Oculta"]]], ["ob", "juego", "Encargo en pantalla", "sel", 1, [[2, "Siempre"], [1, "Al cambiar y al llegar"], [0, "Nunca"]]], [
		"cr", "juego", "Cronómetro de partida", "sel", 0, [[0, "No"], [1, "El tiempo"], [2, "El tiempo y los parciales"]],
		"Cuenta solo mientras juegas. Los parciales comparan cada jefe con tu mejor marca.",
	], ["wm", "juego", "Señales del mundo", "on", true, "wmarks", "Dibujos sobre lo que se puede leer, abrir o hablar, cuando está a la vista."], ["hn", "juego", "Salud en cifras", "on", false, "hpnum"], [
		"us", "acceso", "Tamaño de los textos", "sel", 1, [[0.9, "Pequeño"], [1, "Normal"], [1.15, "Grande"], [1.3, "Muy grande"]],
		"Menús, diálogos y avisos.",
	], ["co", "acceso", "Contraste alto", "on", false, "contrast", "Fondos lisos y oscuros detrás de los textos."], ["p", "acceso", "Letra sencilla en todas partes", "on", false, "plain", "Todos los personajes y cuadernos usan la misma letra."], ["t", "acceso", "Velocidad de los diálogos", "sel", 1, [[0.6, "Pausada"], [1, "Normal"], [1.8, "Rápida"], [99, "Al instante"]], "", "txtSpeed"], ["cc", "acceso", "Rótulos de los sonidos", "on", false, "captions", "Escribe los sonidos importantes: campanas, rejas, golpes, avisos."], ["ar", "acceso", "Señalar de dónde viene el ruido", "on", false, "arrows", "Marca en el borde los enemigos que suenan fuera de la pantalla."], ["s", "acceso", "Sacudidas y líneas de acción", "on", true, "shake"], ["rm", "acceso", "Reducir el movimiento", "on", false, "calm", "Los menús cambian sin deslizarse y el fuego no suelta chispas."]] + Asist.LIST


static func row(k = null):
	return JS.busca(LIST, func(r = null): return JS.eq(JS.at(r, 0), k))

static func id(r = null):
	return JS.at(r, 7) if JS.t(JS.at(r, 7)) else (JS.at(r, 5) if JS.es_txt(JS.at(r, 5)) else "opt-" + JS.s(JS.at(r, 0)))

static func dame(k = null):
	return now.get(JS.k(k))

# Los controles son la fuente: apply() lee cada uno y lo pone en marcha
static func read():
	for r in LIST:
		var q = Dom.id(Opciones.id(r))
		now[JS.k(JS.at(r, 0))] = q.checked if JS.eq(JS.at(r, 3), "on") else JS.num(q.value)

# Perfiles: un botón pone todos los valores de la pestaña; tocar uno suelto lo convierte en Personalizado
static func profile(i = null):
	var P = JS.at(JS.at(Perfiles.PERFILES, i), 1)
	for k in JS.claves(P):
		var q = Dom.id(Opciones.id(Opciones.row(k)))
		if JS.g(P, k) is bool:
			q.checked = JS.g(P, k)
		else:
			q.value = JS.g(P, k)
		q.sync()
	Opciones.apply()
	Opciones.save()
	Interfaz.say("Gráficos: " + JS.s(JS.at(JS.at(Perfiles.PERFILES, i), 0)))

static func marks():
	var n = Perfiles.which(now)
	var box = Dom.id("gfxPerfiles")
	if not box:
		return
	var _l = box.children.duplicate()
	for i in _l.size():
		var b = _l[i]
		b.classList.toggle("on", i == n)
		b.setAttribute("aria-pressed", i == n)
	var _o = Dom.id("gfxNota")
	_o.textContent = ("Personalizado" if n < 0 else JS.at([
		"Lo esencial, como siempre se vio. Para equipos modestos.", "Luz viva, sombras y resplandor.",
		"Relieve, materiales, niebla, reflejos y escenas con foco.", "Todo al máximo. Pide una buena tarjeta gráfica.",
	], n)) + ((" Este navegador no deja usar los efectos avanzados." if JS.t(Composicion.dead) else "") if JS.t(Composicion.context()) else " Este equipo no tiene WebGL 2: se usa la luz pintada.")

static func apply():
	Opciones.read()
	var o = now
	Asist.apply(o)
	Encuadre.modo = o.get("cm")
	Orquesta.eco = o.get("rv")
	if Juego.camp and Campana.room != null:
		Orquesta.entra(Campana.room)
	var g = JS.num(o.get("g")) / 100.0
	var b = Dom.body
	var S = Dom.documentElement.style
	Sonido.setVol(JS.num(o.get("v")) / 100.0 * g, JS.num(o.get("m")) / 100.0 * g)
	Sonido.buses(JS.num(o.get("u")) / 100.0 * g, JS.num(o.get("a")) / 100.0 * g, JS.num(o.get("z")) / 114.0 * g)
	Dialogo.speed = o.get("t")
	Dialogo.plain = o.get("p")
	Juego.shakeOn = o.get("s")
	VFX.calm = not JS.t(o.get("s")) or o.get("rm")
	b.classList.toggle("calm", o.get("rm"))
	b.classList.toggle("contrast", o.get("co"))
	b.classList.toggle("plainfont", o.get("p"))
	S.setProperty("--ui", o.get("us"))
	b.dataset.guide = o.get("gu")
	Hud.guide = o.get("gu")
	Interfaz.goalMode = o.get("ob")
	Hud.marks = o.get("wm")
	Crono.mode = o.get("cr")
	Hud.numbers = o.get("hn")
	Aid.level = o.get("ai")
	Pistas.captions = o.get("cc")
	Pistas.arrows = o.get("ar")
	Mando.sens = 0.4 + o.get("ps", NAN) / 50.0
	Tactil.buzz = o.get("tb")
	Tactil.full = o.get("tf")
	S.setProperty("--to", 0.25 + o.get("to", NAN) / 133.0)
	if Tactil.size != o.get("tz") or Tactil.flip != o.get("tl"):
		Tactil.size = o.get("tz")
		Tactil.flip = o.get("tl")
		b.classList.toggle("zurdo", o.get("tl"))
		if Tactil.on:
			Tactil.measure()
	Mando.rumble = o.get("rb")
	MArtPalette.ART.halos = JS.gt(o.get("q"), 0)
	MArtPalette.ART.fog = JS.at([0, 0.3, 0.5], o.get("q"))
	MArtPalette.ART.stains = JS.gt(o.get("q"), 1)
	FX.keep = o.get("fx")
	Perfiles.apply(o)
	Opciones.marks()
	Juego.fpsMax = o.get("fp")
	var dust = floori(46 * JS.num(o.get("fx")) + 0.5)
	if Vista.res != o.get("rs") or Vista.hud != o.get("hs") or MArtPalette.ART.dust != dust:
		Vista.res = o.get("rs")
		Vista.hud = o.get("hs")
		MArtPalette.ART.dust = dust
		if Dom.body.classList.contains("ready"):
			Pintor.resize()
			if Juego.mode != "title":
				Juego.snapCam()

static func load():
	var o = {}
	var _t = JS.json_lee(Almacen.lee(KEY))
	o = _t if _t != null else {}
	if JS.t(JS.g(JS.matchMedia("(prefers-reduced-motion: reduce)"), "matches")):
		if o.get("s") == null:
			o.s = false
		if o.get("rm") == null:
			o.rm = true
	Opciones.build()
	for r in LIST:
		var q = Dom.id(Opciones.id(r))
		var v = o.get(JS.k(JS.at(r, 0)))
		if v == null:
			continue
		if JS.eq(JS.at(r, 3), "on"):
			q.checked = not not v
		else:
			q.value = v
			if JS.eq(q.value, ""):
				q.value = JS.at(r, 4)
	var ok = func(c = null): return MUiControles.ACTIONS.any(func(a = null): return JS.eq(JS.at(a, 0), c))
	for _d in [["km", Teclas.map], ["kp", Teclas.pad]]:
		var k = JS.at(_d, 0)
		var m = JS.at(_d, 1)
		if o.get(JS.k(k)) and JS.is_obj(o.get(JS.k(k))):
			for c in JS.claves(o.get(JS.k(k))):
				if ok.call(c) and (JS.es_txt(JS.g(o.get(JS.k(k)), c)) if JS.eq(k, "km") else JS.es_entero(JS.g(o.get(JS.k(k)), c))):
					JS.put(m, c, JS.g(o.get(JS.k(k)), c))
	Teclas.rebuild()
	Opciones.apply()
	Opciones.wantFull = now.get("fs")
	var _o = Dom.id("full")
	_o.checked = not not Dom.fullscreenElement if not not Dom.fullscreenElement else now.get("fs")

static func save():
	Opciones.read()
	var o = JS.une([now])
	if Teclas.map.keys().size():
		o.km = Teclas.map
	if Teclas.pad.keys().size():
		o.kp = Teclas.pad
	Almacen.guarda(KEY, JS.json_txt(o))
	var _o = Dom.id("optNote")
	_o.textContent = "Guardado"

static func reset():
	for r in LIST:
		var q = Dom.id(Opciones.id(r))
		if JS.eq(JS.at(r, 3), "on"):
			q.checked = JS.at(r, 4)
		else:
			q.value = JS.at(r, 4)
	Teclas.reset()
	Opciones.keys()
	Opciones.full(false)
	Opciones.apply()
	Opciones.save()
	Interfaz.say("Opciones de fábrica")

static func build():
	# de fábrica, lo que este equipo puede mover
	if not ready:
		Opciones.ready = true
		var P = JS.at(JS.at(Perfiles.PERFILES, Perfiles.detect()), 1)
		for k in JS.claves(P):
			var _o = Opciones.row(k)
			JS.put(_o, 4, JS.g(P, k))
	var box = Dom.id("optBody")
	var _f = func(t = null):
		var f = JS.v(MUiKit.el, ["fieldset", ""] + LIST.filter(func(r = null): return JS.eq(JS.at(r, 1), t)).map(func(r = null): return Opciones.control(r)))
		f.dataset.tab = t
		f.setAttribute("aria-label", JS.at(TABS.get(t), 0))
		return f
	JS.v(box.replaceChildren, TABS.keys().map(_f).duplicate())
	box.querySelector("[data-tab=graf]").prepend(MUiKit.el("div", "opt", MUiKit.el("span", "", "Perfil", JS.asigna(MUiKit.el("small", "", ""), [{ id = "gfxNota" }])), JS.asigna(MUiKit.el("div", "perfiles"), [{ id = "gfxPerfiles" }])))
	var _f_id = func(_p = null, i = null):
		var n = JS.at(_p, 0)
		return Kit.btn("pick", n, func(_x = null): return Opciones.profile(i), { snd = "uiOk" })
	JS.v(Dom.id("gfxPerfiles").append, JS.mapea(Perfiles.PERFILES, _f_id).duplicate())
	Asist.lay(box.querySelector("[data-tab=asist]"))
	var _f_id2 = func(_x = null):
		Teclas.reset()
		Opciones.keys()
		Opciones.save()
	box.querySelector("[data-tab=controles]").append(MUiKit.el("div", "keyhead", MUiKit.el("span", "", "Acción"), MUiKit.el("span", "", "Teclado y ratón"), MUiKit.el("span", "", "Mando")), JS.asigna(MUiKit.el("div", "keylist"), [{ id = "keylist" }]), Kit.btn("side", "Restablecer los controles", _f_id2, { icon = "atras" }))
	Opciones.keys()
	Opciones.show(tab)

static func line(name = null, ctl = null, help = null):
	return MUiKit.el("label", "opt", MUiKit.el("span", "", name, MUiKit.el("small", "", help) if JS.t(help) else help), ctl)

static func control(r = null):
	var k = JS.at(r, 0)
	var name = JS.at(r, 2)
	var type = JS.at(r, 3)
	var def = JS.at(r, 4)
	var args = JS.at(r, 5)
	var help = JS.at(r, 6)
	var id2 = Opciones.id(r)
	var q = [null]
	if JS.eq(type, "sel"):
		q[0] = MUiKit.el("select")
		for _d in JS.lista(args):
			var v = JS.at(_d, 0)
			var n = JS.at(_d, 1)
			var o = MUiKit.el("option", "", n)
			o.value = v
			q[0].append(o)
		q[0].value = def
	else:
		q[0] = MUiKit.el("input")
		if JS.eq(type, "on"):
			q[0].type = "checkbox"
			q[0].checked = def
		else:
			q[0].type = "range"
			q[0].min_ = 0
			q[0].max_ = 100
			q[0].value = def
	q[0].id = id2
	var out = MUiKit.el("output", "", JS.s(def)) if JS.eq(type, "vol") else JS.eq(type, "vol")
	var _f_sync = func():
		if out:
			JS.put(out, "textContent", q[0].value)
	var sync = _f_sync
	var _f = func():
		if JS.eq(k, "fs"):
			return Opciones.full(q[0].checked)
		sync.call()
		Opciones.apply()
		Opciones.save()
	q[0].addEventListener("input", _f)
	q[0].sync = sync
	var _f2 = func():
		Sonido.init()
		var _t = {
			v = func(): return Sonido.play("shot"),
			z = func(): return JS.cada(["o", "a", "e"], func(v2 = null, i = null): return JS.setTimeout(func(): return Sonido.talk("barragan", v2, 1 + i * 0.05), i * 110)),
			u = func(): return Sonido.play("uiHebilla"),
		 }.get(JS.k(k))
		JS.c(_t if _t else (func(): return Sonido.play("uiOk") if not JS.eq(type, "vol") else not JS.eq(type, "vol")), [])
	q[0].addEventListener("change", _f2)
	return Opciones.line(name, MUiKit.el("span", "slide", q[0], out) if out else q[0], help)

static func show(t = null):
	Opciones.tab = t
	var _o = Dom.id("opts").dataset
	_o.tab = t
	for f in Dom.id("optBody").children:
		f.hidden = not JS.eq(f.dataset.get("tab"), t)
	var _f = func(_p = null):
		var k = JS.at(_p, 0)
		var _d = JS.at(_p, 1)
		var n = JS.at(_d, 0)
		var ic = JS.at(_d, 1)
		var _f_b = func(_x = null):
			Opciones.show(k)
			Dom.id("optTabs").querySelector(".on").focus()
		var b = Kit.btn("tab", n, _f_b, { icon = ic, tone = "bronce" if k == t else "gris", on = k == t, snd = "uiEngrane" })
		b.dataset.tab = k
		return b
	JS.v(Dom.id("optTabs").replaceChildren, JS.entradas(TABS).map(_f).duplicate())
	var _o2 = Dom.id("optNote")
	_o2.textContent = ""
	var _o3 = Dom.id("optBody")
	_o3.scrollTop = 0
	for r in LIST:
		var _t = Dom.id(Opciones.id(r)).sync
		if _t != null:
			Dom.id(Opciones.id(r)).sync()

static func turn(d = null):
	var k = TABS.keys()
	Opciones.show(JS.at(k, (k.find(tab) + d + k.size()) % k.size()))
	Sonido.play("uiEngrane")
	Dom.id("optTabs").querySelector(".on").focus()

static func full(on = null):
	var q = Dom.id("full")
	var _f_no = func():
		q.checked = not not Dom.fullscreenElement
		Interfaz.say("Este navegador no permite la pantalla completa")
	var no = _f_no
	if on and not Dom.fullscreenElement:
		if JS.t(Dom.documentElement.requestFullscreen):
			JS.metodo(Dom.documentElement.requestFullscreen(), "catch", [no])
		else:
			no.call()
	elif not on and Dom.fullscreenElement:
		Dom.exitFullscreen()
	q.checked = on
	Opciones.save()

# --- Reasignar ---
static func keys():
	var g = [""]
	var _f = func(_p = null):
		var c = JS.at(_p, 0)
		var n = JS.at(_p, 1)
		var grp = JS.at(_p, 2)
		var out = []
		if not JS.eq(grp, g[0]):
			g[0] = grp
			out.append(MUiKit.el("h4", "", grp))
		var b = [null]
		b[0] = Kit.btn("key", Teclas.name(Teclas.phys(c)), func(_x = null): return Opciones.ask(c, b[0], false), { snd = "uiOk" })
		var i = Teclas.button(c)
		var m = [null]
		m[0] = Kit.btn("key", JS.at(Teclas.PADS, i) if JS.ge(i, 0) else "Ninguno", func(_x2 = null): return Opciones.ask(c, m[0], true), { snd = "uiOk" })
		b[0].setAttribute("aria-label", JS.s(n) + ": " + Teclas.name(Teclas.phys(c)) + ". Cambiar tecla")
		m[0].setAttribute("aria-label", JS.s(n) + ", mando: " + (JS.at(Teclas.PADS, i) if JS.ge(i, 0) else "ninguno") + ". Cambiar botón")
		b[0].dataset.k = c
		m[0].dataset.p = c
		out.append(MUiKit.el("div", "keyrow", MUiKit.el("span", "", n), b[0], m[0]))
		return out
	JS.v(Dom.id("keylist").replaceChildren, JS.aplana(MUiControles.ACTIONS, _f).duplicate())

static func ask(c = null, b = null, pad = null):
	if pad and not JS.t(Mando.gp):
		var _o = Dom.id("optNote")
		_o.textContent = "Conecta un mando y pulsa uno de sus botones para que el navegador lo vea."
		return Sonido.play("uiNo")
	Opciones.stop()
	b.classList.add("ask")
	var _o2 = b.querySelector(".lbl")
	_o2.textContent = "Pulsa un botón" if pad else "Pulsa una tecla"
	var _o3 = Dom.id("optNote")
	_o3.textContent = "Esc para dejarlo como estaba."
	Opciones.wait = { c = c, pad = pad }
	if pad:
		var _f_pad = func(i = null):
			Teclas.setPad(c, i)
			Opciones.done(c, true)
		Mando.grab = _f_pad

static func stop():
	if not wait != null:
		return
	Opciones.wait = null
	Mando.grab = null
	Opciones.keys()

static func done(c = null, pad = null, other = null):
	Opciones.wait = null
	Mando.grab = null
	Opciones.keys()
	Opciones.save()
	Sonido.play("uiSello")
	if JS.es_txt(other):
		var _o = Dom.id("optNote")
		_o.textContent = "Intercambiada con: " + JS.s(other)
	Dom.id("keylist").querySelector("[data-" + ("p" if pad else "k") + "=" + JS.s(c) + "]").focus()

static func grab(code = null):
	# tecla o botón del ratón pulsado mientras se espera. Devuelve true si se lo queda
	var w = wait
	if not w != null:
		return false
	if code == "Escape":
		var c = w.get("c")
		Opciones.stop()
		Dom.id("keylist").querySelector("[data-" + ("p" if w.get("pad") else "k") + "=" + JS.s(c) + "]").focus()
		return true
	if w.get("pad"):
		return true
	var r = Teclas.pon(w.get("c"), code)
	if JS.eq(r, false):
		var _o = Dom.id("optNote")
		_o.textContent = "Esa tecla está reservada. Prueba con otra."
		Sonido.play("uiNo")
		return true
	Opciones.done(w.get("c"), false, r)
	return true

