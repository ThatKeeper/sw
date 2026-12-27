class_name Teclas
extends RefCounted
## CONTROLES. Traduce lo que se pulsa (tecla, botón del ratón o del mando) a la acción que el juego entiende.
## El juego sigue preguntando por KeyR, Mouse0…: aquí se decide qué tecla física es «KeyR» para quien juega.
# «Keys» en js/ui/controles.js

static var map = {}
static var pad = {}
# map: acción -> tecla física. pad: acción -> botón. Solo se guarda lo que cambia
static var back = {}
static var NAMES
static var PADS
static var FIXED


static func _arranca():
	NAMES = {
		Space = "Espacio", ShiftLeft = "Mayús", ShiftRight = "Mayús dcha.", ControlLeft = "Ctrl", ControlRight = "Ctrl dcho.", AltLeft = "Alt",
		AltRight = "Alt Gr", Tab = "Tab", Enter = "Intro", Backspace = "Retroceso", Escape = "Esc", ArrowLeft = "Izq.", ArrowRight = "Dcha.",
		ArrowUp = "Arriba", ArrowDown = "Abajo", Mouse0 = "Clic izq.", Mouse1 = "Rueda", Mouse2 = "Clic der.", Mouse3 = "Ratón 4", Mouse4 = "Ratón 5",
		Minus = "-", Equal = "=", Comma = ",", Period = ".", Slash = "/", Semicolon = "Ñ", Quote = "´", BracketLeft = "`", BracketRight = "+",
		Backquote = "º", IntlBackslash = "<", CapsLock = "Bloq Mayús",
	 }
	PADS = ["A", "B", "X", "Y", "LB", "RB", "LT", "RT", "Atrás", "Inicio", "L3", "R3", "Cruceta arriba", "Cruceta abajo", "Cruceta izq.", "Cruceta dcha."]
	FIXED = JS.conjunto(["Escape", "F2", "F5", "F11", "F12", "MetaLeft", "MetaRight", "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight"])


static func phys(code = null):
	return map.get(JS.k(code)) if map.get(JS.k(code)) else code

static func button(code = null):
	var _t2 = pad.get(JS.k(code))
	if _t2 == null:
		var _t = JS.busca(MUiControles.ACTIONS, func(a = null): return JS.eq(JS.at(a, 0), code))
		_t2 = JS.at((_t if _t != null else []), 3)
	return _t2

static func name(c = null):
	return NAMES.get(JS.k(c)) if NAMES.get(JS.k(c)) else JS.cambia(JS.metodo(c, "replace", [JS.re("^(Key|Digit)", ""), ""]), JS.re("^Numpad", ""), "Num ")

static func label(code = null):
	if Mando.on:
		var b = Teclas.button(code)
		if b != null:
			return Botones.nombre(b)
		if JS.eq(code, "Escape"):
			return Botones.nombre(9)
	if Tactil.on and Tactil.label(code):
		return Tactil.label(code)
	if JS.eq(code, "Truco"):
		code = "Mouse2"
	return Teclas.name(Teclas.phys(code))

static func rebuild():
	Teclas.back = {}
	for _d in MUiControles.ACTIONS:
		var c = JS.at(_d, 0)
		var _k = JS.k(Teclas.phys(c))
		back[_k] = c
	Teclas.paint()

# Tecla física -> acción. Una tecla cuya acción se ha mudado deja de hacerla; flechas y Mayús derecha son siempre alternativas
static func of(phys2 = null):
	if back.get(JS.k(phys2)):
		return back.get(JS.k(phys2))
	return "" if MUiControles.ACTIONS.any(func(a = null): return JS.at(a, 0) == phys2) else phys2

static func pon(code = null, phys2 = null):
	# si la tecla ya tenía dueño, se intercambian: nunca queda una acción sin tecla
	var was = Teclas.phys(code)
	var other = JS.busca(MUiControles.ACTIONS, func(a = null): return not JS.eq(JS.at(a, 0), code) and JS.eq(Teclas.phys(JS.at(a, 0)), phys2))
	if FIXED.has(phys2):
		return false
	map[JS.k(code)] = phys2
	if other != null:
		map[JS.k(JS.at(other, 0))] = was
	for k in map:
		if JS.eq(map.get(k), k):
			map.erase(k)
	Teclas.rebuild()
	return JS.at(other, 1) if other != null else true

static func setPad(code = null, b = null):
	var was = Teclas.button(code)
	var other = JS.busca(MUiControles.ACTIONS, func(a = null): return not JS.eq(JS.at(a, 0), code) and JS.eq(Teclas.button(JS.at(a, 0)), b))
	pad[JS.k(code)] = b
	if other != null:
		pad[JS.k(JS.at(other, 0))] = was if was != null else -1
	Teclas.paint()
	return JS.at(other, 1) if other != null else true

static func reset():
	Teclas.map = {}
	Teclas.pad = {}
	Teclas.rebuild()

static func paint():
	for k in Dom.querySelectorAll("kbd[data-key]"):
		k.textContent = Teclas.label(k.dataset.get("key"))
		Botones.pon(k)

# Sustituye «R», «clic derecho»… en los textos del juego por la tecla que toque
static func text(s = null):
	return JS.metodo(s, "replace", [JS.re("\\{(\\w+)\\}", "g"), func(_n = null, c = null): return Teclas.label(c)])

static func help():
	if Tactil.on:
		return Tactil.help()
	var G = {}
	for _d in MUiControles.ACTIONS:
		var c = JS.at(_d, 0)
		var n = JS.at(_d, 1)
		var g = JS.at(_d, 2)
		if G.get(JS.k(g)) == null:
			G[JS.k(g)] = []
		G.get(JS.k(g)).append(MUiKit.el("li", "", Teclas.kbd(c), n))
	var _f = func(_p = null):
		var g2 = JS.at(_p, 0)
		var L = JS.at(_p, 1)
		return MUiKit.el("div", "keygroup", MUiKit.el("h4", "", g2), JS.v(MUiKit.el, ["ul", ""] + L))
	return JS.entradas(G).map(_f)

static func kbd(c = null):
	return Kit.kbd(c)

