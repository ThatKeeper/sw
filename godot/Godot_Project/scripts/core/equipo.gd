class_name Equipo
extends RefCounted
## El aparato: ventana, sincronización, idioma, mando, disposición táctil y copias de seguridad.
## Las opciones de aquí se añaden a la tabla de js/ui/ajustes.js, que ya sabe dibujarlas, leerlas y guardarlas.

const MEDIDAS := [Vector2i.ZERO, Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]
static var VIDEO := [
	["pf", "video", "Tipo de pantalla completa", "sel", 0, [[0, "Sin bordes"], [1, "Exclusiva"]], "Sin bordes deja cambiar de programa al momento. Exclusiva reduce el retraso en algunos equipos."],
	["mv", "video", "Tamaño de la ventana", "sel", 0, [[0, "El que le des"], [1, "960 × 540"], [2, "1280 × 720"], [3, "1600 × 900"], [4, "1920 × 1080"], [5, "2560 × 1440"], [6, "3840 × 2160"]], "La imagen se adapta a cualquier forma: a lo ancho se ve más sala."],
	["pn", "video", "Pantalla", "sel", 0, [[0, "La actual"], [1, "Primera"], [2, "Segunda"], [3, "Tercera"]]],
	["vs", "video", "Sincronización vertical", "sel", 1, [[1, "Sí"], [2, "Adaptable"], [0, "No"]], "Sin ella puede verse un corte horizontal, pero responde antes."],
]
static var TACTIL := [
	["ts", "tactil", "Recorrido de la palanca", "vol", 50, "tsens", "A la derecha basta con mover poco el pulgar."],
	["ta", "tactil", "Sensibilidad al apuntar", "vol", 50, "taim", "Cuánto hay que arrastrar desde «Disparo» para apuntar tú."],
	["td", "tactil", "Disposición de los botones", "sel", 0, [[0, "La del juego"], [1, "Mía 1"], [2, "Mía 2"], [3, "Mía 3"]], "Cada una guarda el sitio y el tamaño de todos los botones."],
]
static var MANDO := [
	["mz", "controles", "Zona muerta del mando", "vol", 28, "mzona", "Súbela si el personaje anda solo."],
	["mb", "controles", "Dibujos de los botones", "sel", 0, [[0, "Los del mando conectado"], [1, "Xbox"], [2, "PlayStation"], [3, "Nintendo"]]],
]
static var JUEGO := [["lg", "juego", "Idioma", "sel", 0, [[0, "El del sistema"], [1, "Español"], [2, "English"]], "Se aplica al momento."]]

static var movil := OS.has_feature("mobile")
static var muerta := 0.28
static var palanca := 0.28
static var arrastre := 0.3
static var _antes := {}

static func arranca() -> void:
	Input.joy_connection_changed.connect(func(_i, si): Dom.ventana.dispatchEvent(Evento.new("gamepadconnected" if si else "gamepaddisconnected")))

## Valores de fábrica que dependen del aparato
static func fabrica(lista: Array) -> void:
	if not movil: return
	for r in lista:
		if r[0] == "fp": r[4] = 60
		if r[0] == "ts" : r[4] = 55

static func aplica(o: Dictionary) -> void:
	var d := func(k: String) -> bool: return _antes.get(k) != o.get(k)
	muerta = clampf(float(o.mz) / 100.0, 0.05, 0.9)
	palanca = lerpf(0.42, 0.14, float(o.ts) / 100.0)
	arrastre = lerpf(0.5, 0.1, float(o.ta) / 100.0)
	Juego.fpsMax = 0
	Engine.max_fps = int(o.fp)
	if d.call("mb"): Botones.fuerza(int(o.mb))
	if d.call("lg"): idioma(int(o.lg))
	if d.call("td") : disposicion(int(o.td))
	if not movil and DisplayServer.get_name() != "headless":
		if d.call("vs"): DisplayServer.window_set_vsync_mode([DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE][int(o.vs)])
		if d.call("pn") and int(o.pn) > 0 and int(o.pn) <= DisplayServer.get_screen_count(): DisplayServer.window_set_current_screen(int(o.pn) - 1)
		if d.call("pf") and Dom.fullscreenElement: Dom.pantalla_completa(true)
		if d.call("mv") and int(o.mv) > 0 and not Dom.fullscreenElement: _ventana(MEDIDAS[int(o.mv)])
	_antes = o.duplicate()

static func _ventana(m: Vector2i) -> void:
	var util := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	if util.size.x > 0: m = Vector2i(mini(m.x, util.size.x), mini(m.y, util.size.y))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(m)
	if util.size.x > 0: DisplayServer.window_set_position(util.position + (util.size - m) / 2)

static func modo_completo() -> int:
	return DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if int(_antes.get("pf", 0)) == 1 else DisplayServer.WINDOW_MODE_FULLSCREEN

# ---- Idioma ----
static func idioma(n: int) -> void:
	var s := OS.get_locale_language()
	var l := ["es" if s in ["es", "ca", "gl", "eu"] else "en", "es", "en"][n] as String
	Idioma.pon(l)

# ---- Bordes de la pantalla ----
static var _fuerza_bordes = null ## para probar: [arriba, derecha, abajo, izquierda]
static func bordes(escala: float) -> void:
	var r := [0.0, 0.0, 0.0, 0.0]
	if _fuerza_bordes != null: r = _fuerza_bordes
	elif movil:
		var t := Vector2(DisplayServer.window_get_size())
		var s := Rect2(DisplayServer.get_display_safe_area())
		if s.size.x > 0 and s.size.y > 0:
			r = [maxf(0, s.position.y), maxf(0, t.x - s.end.x), maxf(0, t.y - s.end.y), maxf(0, s.position.x)]
	Medida.margenes = r.map(func(v): return v / escala)
static func borde(k: String) -> float:
	return Medida.margenes[["paddingTop", "paddingRight", "paddingBottom", "paddingLeft"].find(k)]

# ---- Disposición táctil ----
const CLAVE := "seis-tumbas-disposicion"
static var _fabrica := {}
static var actual := 0
static func _guardadas() -> Dictionary:
	var t = Almacen.lee(CLAVE)
	var d = JSON.parse_string(t) if t else null
	return d if d is Dictionary else {}
static func disposicion(n: int) -> void:
	actual = n
	if _fabrica.is_empty(): _fabrica = Tactil.PLACE.duplicate(true)
	var P: Dictionary = _fabrica.duplicate(true)
	var g = _guardadas().get(str(n)) if n > 0 else null
	if g is Dictionary: for k in g:
		var q = g[k]
		if P.has(k) and q is Array and q.size() == 3 and q.all(func(v): return v is float and is_finite(v)):
			P[k][0] = clampf(q[0], -20.0, 20.0)
			P[k][1] = clampf(q[1], -12.0, 12.0)
			P[k][2] = clampf(q[2], 0.25, 1.4)
	Tactil.PLACE = P
	if Tactil.box: Tactil.measure()
static func guarda_disposicion(n: int, P: Dictionary) -> void:
	var g := _guardadas()
	var r := {}
	for k in P: r[k] = [snappedf(P[k][0], 0.01), snappedf(P[k][1], 0.01), snappedf(P[k][2], 0.01)]
	g[str(n)] = r
	Almacen.guarda(CLAVE, JSON.stringify(g))
	disposicion(n)
static func olvida_disposicion(n: int) -> void:
	var g := _guardadas()
	g.erase(str(n))
	Almacen.guarda(CLAVE, JSON.stringify(g))
	disposicion(n)

# ---- Lo que se añade a la ventana de opciones ----
static func monta(box: El) -> void:
	for k in (["fs", "pf", "mv", "pn", "vs"] if movil else ["pn"] if DisplayServer.get_screen_count() < 2 else []):
		var q = Dom.id(Opciones.id(Opciones.row(k)))
		if q and q.closest(".opt"): q.closest(".opt").hidden = true
	var t := El.new("div")
	t.className = "dispone"
	t.append(Kit.btn("side", "Colocar los botones", func(_e = null): Colocador.abre(), { icon = "mano" }))
	box.querySelector("[data-tab=tactil]").append(t)

	var g: El = Kit.btn("side", "Guardar partida", func(_e = null):
		Campana.save()
		Interfaz.say("Partida guardada" if Almacen.falla == "" else "No se ha podido guardar. Mira si queda sitio en el disco"), { icon = "diario" })
	g.id = "guarda"
	Dom.id("quit").parentNode.insertBefore(g, Dom.id("restart"))

# ---- Copias de seguridad en «Cargar partida» ----
static func ranura(n, fila: El) -> El:
	var k = Campana.key(n)
	var L := Almacen.copias(k)
	if L.is_empty(): return fila
	var caja := El.new("div")
	var lista := El.new("div")
	lista.className = "copias"
	lista.hidden = true
	var nota := El.new("small")
	nota.textContent = "Volver a una copia anterior. La partida de ahora se queda guardada como copia."
	lista.append(nota)
	for c in L:
		var S = JSON.parse_string(c.datos)
		if not S is Dictionary or not S.has("room") or not MRooms.ROOMS.has(S.room): continue
		var b: El = Kit.btn("side", Idioma.t(MRooms.ROOMS[S.room].name) + ". " + hace(c.fecha), func(_e = null):
			Almacen.restaura(k, c.i)
			Portada.slots()
			Interfaz.say("Copia recuperada"), { icon = "diario" })
		lista.append(b)
	if lista.children.size() < 2: return fila
	var x: El = Kit.btn("side", "Copias", func(_e = null): lista.hidden = not lista.hidden, {})
	fila.insertBefore(x, fila.lastElementChild)
	caja.append(fila, lista)
	return caja
static func hace(f: float) -> String:
	var m := maxi(0, int((Time.get_unix_time_from_system() - f) / 60.0))
	if m < 1: return Idioma.t("Ahora mismo")
	if m < 60: return Idioma.t("Hace %d min" % m)
	if m < 60 * 24: return Idioma.t("Hace %d h" % (m / 60))
	return Idioma.t("Hace %d días" % (m / 1440))
## Al llegar a la portada: si hubo que tirar de una copia, se dice
static func avisa() -> void:
	if Almacen.recuperado.is_empty(): return
	Almacen.recuperado.clear()
	Interfaz.say("El último guardado estaba dañado. Se ha abierto la copia anterior.")
