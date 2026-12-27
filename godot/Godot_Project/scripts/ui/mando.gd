class_name Mando
extends RefCounted
# «Pad» en js/ui/controles.js

static var on = false
static var was = []
static var rep = 0
static var sens = 1
static var rumble = true
static var aim = null
static var ax = 1
static var ay = 0
static var grab = null
static var held
static var moving
static var gp:
	get:
		return _get_gp()


static func _arranca():
	pass


static func _get_gp():
	var _t = Navegador.getGamepads() if Navegador.getGamepads != null else null
	var _t2 = JS.busca(JS.lista(_t if JS.t(_t) else []), func(p = null): return JS.g(p, "connected") if JS.t(p) else p)
	return _t2 if JS.t(_t2) else null

static func use(v = null):
	if on == v:
		return
	if v:
		Tactil.use(false)
	Mando.on = v
	Dom.body.classList.toggle("pad", v)
	Teclas.paint()
	Interfaz.cache = {}

static func buzz(k = 0.4, ms = 90):
	if k == null:
		k = 0.4
	if ms == null:
		ms = 90
	if Tactil.on:
		return Tactil.tick(floori(ms * k * 0.6 + 0.5))
	if not on or not rumble:
		return
	var v = JS.g(gp, "vibrationActuator") if gp != null else null
	if JS.t(JS.g(v, "playEffect") if v != null else null):
		JS.metodo(JS.metodo(v, "playEffect", ["dual-rumble", { duration = ms, strongMagnitude = k, weakMagnitude = k * 0.6 }]), "catch", [func(): pass])

static func poll(dt = null):
	var p = gp
	if not JS.t(p):
		if held != null:
			for c in held:
				Entrada.release(c)
			Mando.held = null
		return
	var dead = func(v = null): return 0 if JS.lt(abs(JS.num(v)), Equipo.muerta) else v
	var X = dead.call(JS.g(JS.g(p, "axes"), 0) if JS.t(JS.g(JS.g(p, "axes"), 0)) else 0)
	var Y = dead.call(JS.g(JS.g(p, "axes"), 1) if JS.t(JS.g(JS.g(p, "axes"), 1)) else 0)
	var RX = dead.call(JS.g(JS.g(p, "axes"), 2) if JS.t(JS.g(JS.g(p, "axes"), 2)) else 0)
	var RY = dead.call(JS.g(JS.g(p, "axes"), 3) if JS.t(JS.g(JS.g(p, "axes"), 3)) else 0)
	var B = JS.metodo(JS.g(p, "buttons"), "map", [func(b = null): return JS.g(b, "pressed") if JS.g(b, "pressed") else JS.gt(JS.g(b, "value"), 0.45)])
	var hit = func(i = null): return not JS.t(JS.g(was, i)) if JS.t(JS.g(B, i)) else JS.g(B, i)
	if JS.t(JS.metodo(B, "some", [JS.Boolean])) or JS.t(X) or JS.t(Y) or JS.t(RX) or JS.t(RY):
		if not on:
			Sonido.init()
		Mando.use(true)
	if grab:
		var i2 = JS.metodo(B, "findIndex", [func(b = null, i3 = null): return not JS.t(JS.g(was, i3)) if b else b])
		if JS.ge(i2, 0):
			var g = grab
			Mando.grab = null
			g.call(i2)
		Mando.was = B
		return
	if on:
		(play if Juego.mode == "play" else menu).call({ X = X, Y = Y, RX = RX, RY = RY, B = B, hit = hit }, dt)
	Mando.was = B
	if Juego.mode != "play":
		Mando.held = null

static func play(_p = null, dt = null):
	var X = JS.g(_p, "X")
	var Y = JS.g(_p, "Y")
	var RX = JS.g(_p, "RX")
	var RY = JS.g(_p, "RY")
	var B = JS.g(_p, "B")
	var hit = JS.g(_p, "hit")
	var now = {}
	if JS.lt(X, 0):
		JS.mete(now, "KeyA", true)
	if JS.gt(X, 0):
		JS.mete(now, "KeyD", true)
	if JS.gt(Y, 0.55):
		JS.mete(now, "KeyS", true)
	if JS.lt(Y, -0.55) and JS.t(JS.g(B, Teclas.button("ShiftLeft"))):
		JS.mete(now, "KeyW", true)
	for _d in MUiControles.ACTIONS:
		var c = JS.at(_d, 0)
		var b = Teclas.button(c)
		if JS.ge(b, 0) and JS.t(JS.g(B, b)):
			JS.mete(now, c, true)
	if JS.t(hit.call(9)):
		return Entrada.onKey({ code = "Escape" })
	for c2 in ["KeyM", "KeyJ", "KeyK", "KeyN", "KeyI"]:
		if now.has(c2) and not (held != null and held.has(c2)):
			Mando.held = now
			return Entrada.onKey({ code = c2 })
	for c3 in now:
		if not (held != null and held.has(c3)):
			Entrada.press(c3)
	if held != null:
		for c4 in held:
			if not now.has(c4):
				Entrada.release(c4)
	Mando.held = now
	# Puntería: el stick derecho; sin tocarlo, se apunta hacia donde se anda
	var P = Juego.player
	var k = Vista.s / JS.num(Vista.dpr)
	if Wheel.on:
		var a = [RX, RY] if JS.t(RX) or JS.t(RY) else [X, Y]
		Entrada.mx = Wheel.cx + JS.num(JS.at(a, 0)) * 90
		Entrada.my = Wheel.cy + JS.num(JS.at(a, 1)) * 90
		return
	var tx = ax
	var ty = ay
	if JS.t(RX) or JS.t(RY):
		var n = JS.hypot(JS.num(RX), JS.num(RY))
		tx = JS.num(RX) / n
		ty = JS.num(RY) / n
	elif JS.t(X) and not Juego.fighting:
		tx = sign(JS.num(X))
		ty = 0
	var f = 1 - pow(0.0001, dt * sens * 1.6)
	Mando.ax += (tx - ax) * f
	Mando.ay += (ty - ay) * f
	var _t = JS.hypot(ax, ay)
	var n2 = _t if _t else 1
	var R0 = 105
	Entrada.mx = (P.sx + float(ax) / n2 * R0 - Juego.cam.get("x", NAN)) * k
	Entrada.my = (P.sy + float(ay) / n2 * R0 - Juego.cam.get("y", NAN)) * k

static func menu(_p = null, dt = null):
	var X = JS.g(_p, "X")
	var Y = JS.g(_p, "Y")
	var B = JS.g(_p, "B")
	var hit = JS.g(_p, "hit")
	var dx = (1 if JS.t(JS.g(B, 15)) or JS.gt(X, 0.6) else 0) - (1 if JS.t(JS.g(B, 14)) or JS.lt(X, -0.6) else 0)
	var dy = (1 if JS.t(JS.g(B, 13)) or JS.gt(Y, 0.6) else 0) - (1 if JS.t(JS.g(B, 12)) or JS.lt(Y, -0.6) else 0)
	if dx or dy:
		Mando.rep -= dt
		if rep <= 0:
			Mando.rep = 0.11 if moving else 0.34
			Mando.moving = true
			Entrada.onKey({ code = ("ArrowDown" if dy > 0 else "ArrowUp") if dy else "ArrowRight" if dx > 0 else "ArrowLeft" })
	else:
		Mando.rep = 0
		Mando.moving = false
	if JS.t(hit.call(0)):
		if Juego.mode == "talk" and not Dialogo.asking != null:
			Dialogo.tap()
		else:
			var a = Dom.activeElement
			if a and a != Dom.body:
				if a.type == "checkbox" or a.tagName != "INPUT":
					a.click()
			else:
				Navegacion.go(0, 1)
	if JS.t(hit.call(1)) or JS.t(hit.call(9)) and Juego.mode == "pause":
		Entrada.onKey({ code = "Escape" })
	if JS.t(hit.call(4)):
		Entrada.onKey({ code = "PageUp" })
	if JS.t(hit.call(5)):
		Entrada.onKey({ code = "PageDown" })

