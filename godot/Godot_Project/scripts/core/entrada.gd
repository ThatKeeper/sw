class_name Entrada
extends RefCounted
## Teclado, ratón, mando y dedos acaban aquí como teclas con nombre («KeyA», «Mouse0»).
## «hit» guarda las pulsaciones pendientes y «up» las liberaciones: se gastan en el siguiente paso de simulación, así un toque muy rápido nunca se pierde.

static var down := {}
static var hit := {}
static var up := {}
static var mx = 300.0
static var my = 120.0
static var wheel = 0.0

const DEL_JUEGO := ["KeyA", "KeyD", "KeyW", "KeyS", "Space", "ShiftLeft", "ShiftRight", "KeyR", "KeyE", "KeyQ", "KeyF", "KeyH", "KeyG", "KeyV", "KeyC", "Digit1", "Digit2", "Digit3", "Digit4", "ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown", "Mouse0", "Mouse1", "Mouse2"]

static func press(c) -> void:
	if c == null: return
	if not down.get(c, false): hit[c] = true
	down[c] = true
static func release(c) -> void:
	if c == null: return
	if down.get(c, false): up[c] = true
	down[c] = false
static func take(...l: Array) -> bool:
	var r := false
	for c in l: if hit.get(c, false):
		hit[c] = false
		r = true
	return r
static func takeUp(c) -> bool:
	var r: bool = up.get(c, false)
	up[c] = false
	return r
static func held(...l: Array) -> bool:
	for c in l: if down.get(c, false): return true
	return false
static func flush() -> void:
	hit = {}
	up = {}
	wheel = 0.0
static func clear() -> void:
	down = {}
	flush()

## Todo lo que se pulsa pasa por aquí: teclado, botones del ratón y mando
static func onKey(e) -> bool:
	var code: String = JS.g(e, "code")
	var rep: bool = JS.t(JS.g(e, "repeat"))
	if Juego.mode == "debug" and code != "F2" and code != "Escape": return false
	var tg = JS.g(e, "target")
	var q := { code = Teclas.of(code), raw = code, repeat = rep, target = tg if tg else Dom.activeElement }
	if JS.t(Cine.key("Escape" if code == "Escape" else q.code)): return true
	if JS.t(Portada.key(q)) or JS.t(Menus.key(q)): return true
	if code == "Escape" or (code == "KeyP" and not JS.t(Teclas.back.get("KeyP"))):
		if not rep: Juego.togglePause()
		return true
	if Juego.mode != "play" or not q.code in DEL_JUEGO: return false
	if not rep: press(q.code)
	return true

# ---- De Godot a nombres de tecla ----
const _T := { KEY_SPACE: "Space", KEY_ENTER: "Enter", KEY_KP_ENTER: "NumpadEnter", KEY_ESCAPE: "Escape", KEY_TAB: "Tab", KEY_BACKSPACE: "Backspace", KEY_DELETE: "Delete", KEY_INSERT: "Insert", KEY_HOME: "Home", KEY_END: "End", KEY_PAGEUP: "PageUp", KEY_PAGEDOWN: "PageDown", KEY_LEFT: "ArrowLeft", KEY_RIGHT: "ArrowRight", KEY_UP: "ArrowUp", KEY_DOWN: "ArrowDown", KEY_CAPSLOCK: "CapsLock", KEY_COMMA: "Comma", KEY_PERIOD: "Period", KEY_SLASH: "Slash", KEY_MINUS: "Minus", KEY_EQUAL: "Equal", KEY_SEMICOLON: "Semicolon", KEY_APOSTROPHE: "Quote", KEY_BRACKETLEFT: "BracketLeft", KEY_BRACKETRIGHT: "BracketRight", KEY_BACKSLASH: "Backslash", KEY_QUOTELEFT: "Backquote", KEY_LESS: "IntlBackslash", KEY_KP_ADD: "NumpadAdd", KEY_KP_SUBTRACT: "NumpadSubtract", KEY_KP_MULTIPLY: "NumpadMultiply", KEY_KP_DIVIDE: "NumpadDivide", KEY_KP_PERIOD: "NumpadDecimal" }
static func codigo(e: InputEventKey) -> String:
	var k := e.physical_keycode if e.physical_keycode else e.keycode
	if k >= KEY_A and k <= KEY_Z: return "Key" + char(k)
	if k >= KEY_0 and k <= KEY_9: return "Digit" + char(k)
	if k >= KEY_F1 and k <= KEY_F12: return "F" + str(k - KEY_F1 + 1)
	if k >= KEY_KP_0 and k <= KEY_KP_9: return "Numpad" + str(k - KEY_KP_0)
	var d := "Right" if e.location == KEY_LOCATION_RIGHT else "Left"
	match k:
		KEY_SHIFT: return "Shift" + d
		KEY_CTRL: return "Control" + d
		KEY_ALT: return "Alt" + d
		KEY_META: return "Meta" + d
	return _T.get(k, "")
static func nombre(e: InputEventKey) -> String:
	var c := codigo(e)
	if c in ["Enter", "NumpadEnter"]: return "Enter"
	if c == "Space": return " "
	if e.unicode >= 32: return char(e.unicode)
	return c

static var _boton := [0, 0, 2, 1]
static func _escribiendo() -> bool:
	var a := Dom.activeElement
	return a != null and a.tag == "input" and not a.type in ["checkbox", "range"]

static func suceso(e: InputEvent, escala: float) -> void:
	var listo := Dom.body.classList.contains("ready")
	if e is InputEventKey:
		var c := codigo(e)
		if c == "": return
		if e.pressed and not e.echo and (c == "F11" or (c in ["Enter", "NumpadEnter"] and e.alt_pressed)):
			Opciones.full(Dom.fullscreenElement == null)
			return
		if e.pressed:
			var ev := Evento.new("keydown", { bubbles = true, isTrusted = true, code = c, key = nombre(e), repeat = e.echo, ctrlKey = e.ctrl_pressed, shiftKey = e.shift_pressed, altKey = e.alt_pressed, metaKey = e.meta_pressed })
			(Dom.activeElement if Dom.activeElement else Dom.body).dispatchEvent(ev)
			if not listo or ev.defaultPrevented or e.ctrl_pressed or e.meta_pressed or e.alt_pressed: return
			if _escribiendo() and not c in ["Escape", "ArrowUp", "ArrowDown"]:
				Dom.tecla(ev, char(e.unicode) if e.unicode else "")
				return
			if Colocador.abierto():
				if c == "Escape": Colocador.atras()
				return
			Mando.use(false)
			Tactil.use(false)
			if not onKey(ev): Dom.tecla(ev, "")
		else:
			Dom.ventana.dispatchEvent(Evento.new("keyup", { code = c, key = nombre(e) }))
			release(Teclas.of(c))
		return
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		_dedo(e, e.position / escala, listo)
		return
	if e is InputEventMouse:
		if e.device == InputEvent.DEVICE_ID_EMULATION: return
		var p: Vector2 = e.position / escala
		var ev := Evento.new("", { clientX = p.x, clientY = p.y, isTrusted = true })
		if e is InputEventMouseMotion:
			ev.movementX = e.relative.x
			ev.movementY = e.relative.y
			ev.buttons = int(e.button_mask)
			Dom.raton(p, "mousemove", ev)
			if not listo or (Tactil.on and Navegador.tactil): return
			if Mando.on and absf(e.relative.x) + absf(e.relative.y) < 3: return
			Mando.use(false)
			mx = p.x
			my = p.y
		elif e is InputEventMouseButton:
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
				if not e.pressed: return
				var d = 100.0 * (e.factor if e.factor else 1.0)
				var dy: float = -d if e.button_index == MOUSE_BUTTON_WHEEL_UP else d if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.0
				var dx: float = -d if e.button_index == MOUSE_BUTTON_WHEEL_LEFT else d if e.button_index == MOUSE_BUTTON_WHEEL_RIGHT else 0.0
				if Juego.mode == "play" and Juego.camp: wheel = dy
				else: Dom.rueda(p, dx, dy)
				return
			ev.button = _boton[e.button_index] if e.button_index < 4 else e.button_index - 5
			var modo = Juego.mode
			Dom.raton(p, "mousedown" if e.pressed else "mouseup", ev)
			if not e.pressed:
				release(Teclas.of("Mouse" + str(ev.button)))
				return
			if not listo: return
			if modo == "cine":
				var b := Dom.pulsado
				if b == null or b.tag != "button": Cine.next()
				return
			if modo != "play": return
			mx = p.x
			my = p.y
			press(Teclas.of("Mouse" + str(ev.button)))

# ---- Dedos ----
static var _dedos := {} ## número -> { x, y, juego }
static var _guia := -1 ## el dedo que hace de ratón en los menús
static func _lista(ids: Array) -> Array:
	return ids.map(func(i): return { identifier = i, clientX = _dedos[i].x, clientY = _dedos[i].y })
static func _dedo(e: InputEvent, p: Vector2, listo: bool) -> void:
	var i: int = e.index
	var nuevo: bool = e is InputEventScreenTouch and e.pressed
	var fin: bool = e is InputEventScreenTouch and not e.pressed
	if nuevo:
		Mando.use(false)
		if listo and not Tactil.on: Tactil.use(true)
		var en := Dom.bajo(p)
		_dedos[i] = { x = p.x, y = p.y, juego = listo and Juego.mode == "play" and (en == null or en == Tactil.box or Tactil.box.contains(en) or not en.closest("button, input, select, .screen")), en = en }
	elif not _dedos.has(i): return
	var d: Dictionary = _dedos[i]
	d.x = p.x
	d.y = p.y
	var ev := Evento.new("touchstart" if nuevo else ("touchcancel" if e.is_canceled() else "touchend") if fin else "touchmove", { bubbles = true, isTrusted = true, clientX = p.x, clientY = p.y })
	ev.changedTouches = _lista([i])
	ev.touches = _lista(_dedos.keys().filter(func(k): return k != i or not fin))
	if fin: _dedos.erase(i)
	if d.juego:
		match ev.type:
			"touchstart": Tactil.start(ev)
			"touchmove": Tactil.move(ev)
			_: Tactil.end(ev)
		return
	if d.en: d.en.dispatchEvent(ev)
	# Fuera de la partida el primer dedo toca, arrastra y desplaza
	if nuevo and _guia < 0: _guia = i
	if _guia != i: return
	if _dedos.size() > 1: return # dos dedos en el mapa: acercar, no arrastrar
	var q := Evento.new("", { clientX = p.x, clientY = p.y, isTrusted = true, pointerType = "touch", pointerId = i, buttons = 0 if fin else 1 })
	if not nuevo and not fin:
		q.movementX = e.relative.x
		q.movementY = e.relative.y
		Dom.raton(p, "mousemove", q)
		return
	if nuevo:
		Dom.raton(p, "mousedown", q)
		if listo and Juego.mode == "cine" and (Dom.pulsado == null or Dom.pulsado.tag != "button"): Cine.next()
	else:
		_guia = -1
		Dom.raton(p, "mouseup", q)
		Dom.sin_raton()

## La ventana pierde el foco o la app pasa a segundo plano: se guarda y se pausa
static func se_va(oculta: bool) -> void:
	if not Dom.body.classList.contains("ready"): return
	if oculta:
		Dom.hidden = true
		Dom.documentElement.dispatchEvent(Evento.new("visibilitychange"))
		Campana.save()
	clear()
	if Juego.mode == "play": Juego.togglePause()
static func vuelve() -> void:
	if not Dom.hidden: return
	Dom.hidden = false
	Dom.documentElement.dispatchEvent(Evento.new("visibilitychange"))
## El botón «atrás» de Android hace lo mismo que Escape
static func atras() -> void:
	if Colocador.abierto(): return Colocador.atras()
	onKey({ code = "Escape", repeat = false, target = Dom.activeElement })
