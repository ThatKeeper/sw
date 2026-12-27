class_name Tactil
extends RefCounted
## PANTALLA TÁCTIL. Una palanca que nace bajo el pulgar izquierdo y botones de hierro bajo el derecho.
## No añade reglas: pulsa las mismas acciones que el teclado (js/input.js) y apunta por quien juega cuando no arrastra el dedo.
## Un dedo puede resbalar de un botón a otro sin levantarse: de saltar a dash y de dash a saltar.
# «Touch» en js/ui/tactil.js

static var on = false
static var box = null
static var U = 66
static var W = 0
static var H = 0
static var in_
static var size = 1
static var flip = false
static var buzz = true
static var full = true
static var B = {}
static var id = null
static var stick = null
static var x = 0
static var y = 0
static var held = null
static var aim = null
static var latch = false
static var wheel = null
static var fingers
static var seen = null
# botón: [x, y desde la esquina de los botones, radio (en unidades), dibujo]
static var PLACE
static var KEY
# Cómo se llaman las cosas cuando no hay teclas
static var NAMES
static var SIGNS
static var GUNS
static var HELP
static var probe
static var base
static var pomo
static var last
static var lock
static var asked
static var home
static var shot
static var dir
static var app:
	get:
		return _get_app()


static func _arranca():
	in_ = { l = 0, r = 0, t = 0, b = 0 }
	fingers = {}
	PLACE = {
		fuego = [1.15, 1.15, 0.76, "mira"], salto = [2.62, 0.78, 0.58, "salto"], dash = [2.34, 2, 0.55, "quiebro"], culata = [1.02, 2.46, 0.5, "culata"],
		recarga = [3.78, 1.55, 0.54, "tambor"], cierre = [4.68, 0.92, 0.36, "cerrar"], truco = [3.76, 0.48, 0.42, "estrella"],
		arma = [2.14, 3.12, 0.44, "tambor"], lazo = [3.36, 2.76, 0.42, "soga"], ojo = [0.66, 3.5, 0.46, "ojo"], petaca = [-0.66, 3.05, 0.42, "petaca"],
		pausa = [0.52, -0.5, 0.36, "pausa"], mapa = [1.42, -0.5, 0.36, "mapa"],
	 }
	KEY = { salto = "Space", dash = "ShiftLeft", culata = "KeyF", lazo = "KeyC", ojo = "KeyV", petaca = "KeyG" }
	NAMES = {
		KeyA = "la palanca", KeyD = "la palanca", KeyS = "«abajo»", Space = "«Salto»", ShiftLeft = "«Dash»", Mouse0 = "«Disparo»", KeyF = "«Culata»",
		KeyR = "«Recarga»", KeyE = "«Recarga»", Mouse2 = "«Recarga»", Truco = "«Truco»", KeyV = "«Ojo»", KeyG = "«Petaca»", KeyH = "«Petaca»",
		KeyC = "«Lazo»", KeyM = "«Mapa»", KeyJ = "el Cuaderno", KeyQ = "«Arma»", Escape = "«Pausa»",
	 }
	SIGNS = {
		s_mover = [
			"*El pulgar izquierdo anda. «Salto» salta y «Dash» es el quiebro: hacia donde empujes la palanca, incluso en el aire. El dedo puede resbalar de un botón al otro.",
			"*Debajo, con otra letra: «Salta antes de que el quiebro acabe y te llevas la carrera. En diagonal contra el suelo, más todavía».",
		],
		s_disparo = [
			"*«Disparo» tira a quien tengas más a mano. Si arrastras el dedo desde el botón, apuntas tú. También puedes tocar un blanco.",
			"*«Culata» golpea con el arma. Si golpeas una bala enemiga en el momento justo, se la devuelves.",
		],
		s_recarga = [
			"*«Recarga» hace siempre lo que toca: abre el tambor, tira los casquillos, mete una bala, cierra. Mírale el dibujo.",
			"*Cuando la aguja cruza la franja dorada, la bala entra fina: pega más y atraviesa.",
		],
		s_plataforma = ["*Empuja la palanca hacia abajo para dejarte caer de una plataforma. Los barriles revientan. La campana llama."],
		s_ojo = [
			"*OJO MUERTO. Con «Ojo» el mundo se frena. Toca cada blanco y vuelve a pulsar «Ojo»: el arma los cobra todos.",
			"*El ojo se llena matando, acertando a la cabeza, devolviendo balas y ejecutando.",
			"*«Petaca» bebe un trago. Beber lleva su tiempo y te clava al suelo: busca un hueco. Se rellena al descansar.",
		],
		s_cruce = [
			"*AL ESTE, Última Agua. AL SUR, nada bueno. ARRIBA, la horca. El mapa está en la esquina, y el cuaderno, en sus pestañas.",
			"*Debajo, a navaja: «Al oeste no hay nada. No busquéis».",
		],
		p_mueve = [
			"*El pulgar izquierdo anda. «Salto» para saltar y «Dash» para esquivar hacia donde empujes.",
			"*Es la letra de Ruelas: «Y para salir, por la puerta, animales».",
			"*Debajo contesta Grillo: «El que salta en mitad del quiebro sale antes que la puerta».",
		],
		p_dispara = [
			"*Un blanco de paja con una cara pintada. «Disparo» tira al más cercano. Arrastra el dedo desde el botón para apuntar tú, o toca el blanco.",
			"*«Recarga» hace lo que toca en cada momento: abrir, tirar los casquillos, meter una bala y cerrar.",
		],
		p_salta = [
			"*Un mojón con una flecha hecha a navaja y una huella de coyote. La carreta espera arriba.",
			"*«Culata» da un culatazo. Devuelve balas, si se da a tiempo. «Petaca» echa un trago: cura, pero te deja quieto mientras bebes.",
		],
	 }
	GUNS = {
		revolver = "Seis cámaras. «Recarga» abre el tambor, expulsa, mete las balas de una en una y cierra. Atrápala en la franja dorada y la bala entra fina.",
		recortada = "Dos cañones. «Recarga» la quiebra, tira los casquillos y mete los cartuchos. Con los dos dentro, «Doble» dispara ambos a la vez. De cerca corta cualquier ataque y revienta la roca agrietada.",
		carabina = "Ocho balas y se rellena en cualquier momento. Tras cada tiro, «Recarga» acciona la palanca: a ritmo, cada tercera deja una bala fina.",
		fusil = "Atraviesa enemigos y tapias. «Recarga» abre el cerrojo, mete un peine entero y lo suelta. Suéltalo en el punto dorado.",
	 }
	HELP = [
		[
			"La mano de andar",
			[
				"Apoya el pulgar en cualquier punto de su lado: ahí nace la palanca.", "Hacia abajo: bajar de una plataforma o derrapar si llevas carrera.",
				"La palanca decide hacia dónde va el dash, también en diagonal.",
			],
		],
		[
			"La mano de disparar",
			[
				"Toca «Disparo»: tira al más cercano, a la pared en la que te apoyas o hacia abajo si empujas abajo en el aire.",
				"Arrastra desde «Disparo»: apuntas tú. Mantenlo y sigue disparando.", "Toca un blanco, o arrastra desde un hueco vacío y suelta.",
				"Resbala de «Dash» a «Salto» sin levantar el dedo.",
			],
		],
		[
			"Lo demás",
			[
				"«Recarga» cambia con el arma. Mantenla y mete balas sola, sin afinar.", "«Arma»: un toque vuelve a la anterior; mantener abre la rueda.",
				"Con el Ojo Muerto abierto, toca los blancos.", "El aviso de abajo se toca para hablar, abrir y leer.",
			],
		],
	]


static func _get_app():
	var _t = JS.g(JS.matchMedia("(display-mode: standalone), (display-mode: fullscreen)"), "matches")
	return _t if JS.t(_t) else JS.eq(Navegador.standalone, true)

static func label(c = null):
	return NAMES.get(JS.k(c))

static func use(v = null):
	if on == v or v and not box:
		return
	Tactil.on = v
	Dom.body.classList.toggle("touch", v)
	if v:
		Mando.use(false)
		Tactil.measure()
		if not JS.t(JS.g(JS.g(JS.history, "state"), "dw") if JS.g(JS.history, "state") != null else null):
			JS.metodo(JS.history, "pushState", [{ dw = 1 }, ""])
	else:
		Tactil.drop()
	Teclas.paint()
	Interfaz.cache = {}
	if Dom.body.classList.contains("ready"):
		Pintor.resize()
		if Juego.mode != "title":
			Juego.snapCam()

# --- Montaje ---
static func boot():
	Tactil.box = MUiKit.el("div")
	var box2 = box
	box2.id = "touch"
	box2.setAttribute("aria-hidden", "true")
	Tactil.probe = MUiKit.el("i", "probe")
	var probe2 = probe
	box2.append(probe2)
	for k in PLACE:
		var c = Dom.createElement("canvas")
		c.height = 60
		c.width = 60
		c.className = "tb " + k
		box2.append(c)
		B[k] = { k = k, c = c, g = c.getContext("2d"), key = "", down = 0 }
	for k2 in ["base", "pomo"]:
		var _d = MArtPixel.mkCanvas(100 if k2 == "base" else 48, 100 if k2 == "base" else 48)
		var c2 = _d[0]
		var g = _d[1]
		c2.className = "ts " + k2
		if k2 == "base":
			MArtPixel.D(g, 50, 50, 48, "#0b060866")
			MArtPixel.O(g, 50, 50, 46, "#8a6748", 0, MArtPixel.TAU_, 2)
			for i in 8:
				var a = i * MArtPixel.TAU_ / 8.0
				var s = 1 if i % 2 else 2
				MArtPixel.P(g, "#8a6748" if i % 2 else "#d9b25c", MArtPixel.spin([-4 * s, 0, 4 * s, 0, 0, 4 * s], a - PI / 2.0, 50 + cos(a) * 40, 50 + sin(a) * 40))
		else:
			MArtPixel.D(g, 24, 24, 23, MArtPalette.PAL.ink)
			MArtPixel.D(g, 24, 24, 21, MArtPalette.PAL.wood[2])
			MArtPixel.D(g, 23, 22, 17, MArtPalette.PAL.wood[3])
			MArtPixel.D(g, 24, 24, 9, MArtPalette.PAL.ink)
			MArtPixel.star(g, MArtPalette.PAL.sand[3], 24, 24, 3, 8, 5, -1.57)
		JS.put(Tactil, k2, c2)
		box2.append(c2)
	Dom.body.append(box2, MUiKit.el("div", "", MUiKit.el("div", "girar"), MUiKit.el("b", "", "Tumba el teléfono"), MUiKit.el("span", "", "El oeste es ancho. De pie no cabe.")))
	JS.put(Dom.body.lastChild, "id", "gira")
	var O_ = { passive = false }
	box2.addEventListener("touchstart", func(e = null): return Tactil.start(e), O_)
	box2.addEventListener("touchmove", func(e = null): return Tactil.move(e), O_)
	for k3 in ["touchend", "touchcancel"]:
		box2.addEventListener(k3, func(e = null): return Tactil.end(e), O_)
	JS.addEventListener("resize", func(): return Tactil.measure() if on else on)
	var _f = func():
		if Sonido.ctx and not Sonido.ctx:
			JS.metodo(Sonido.ctx, "resume", [])
	JS.addEventListener("touchend", _f, { capture = true, passive = true })
	# El botón de atrás de Android pausa o cierra el menú en vez de tirar la partida
	var _f_passive = func():
		if not on:
			return
		JS.metodo(JS.history, "pushState", [{ dw = 1 }, ""])
		if Juego.mode != "title":
			Entrada.onKey({ code = "Escape", preventDefault = func(): pass })
	JS.addEventListener("popstate", _f_passive)
	if JS.t(JS.g(JS.matchMedia("(pointer: coarse)"), "matches")) and not JS.t(JS.g(JS.matchMedia("(any-pointer: fine)"), "matches")):
		Tactil.use(true)
	# Lo primero que se toque decide: dedo, y aparecen los botones; ratón o teclado, y se van
	var _f2 = func():
		Tactil.last = JS.ahora()
		Tactil.use(true)
	JS.addEventListener("touchstart", _f2, { capture = true, passive = true })
	var _f_passive2 = func(e = null):
		if JS.g(e, "pointerType") == "mouse" and on and JS.ahora() - (last if last else 0) > 1200 and abs(JS.g(e, "movementX")) + abs(JS.g(e, "movementY")) > 2:
			Tactil.use(false)
	JS.addEventListener("pointermove", _f_passive2)
	JS.addEventListener("click", func(): return Tactil.screen(), true)
	for k4 in ["gesturestart", "dblclick"]:
		var _f3 = func(e = null):
			if on:
				JS.metodo(e, "preventDefault", [])
		JS.addEventListener(k4, _f3, O_)
	Tactil.offline()
	var ios = JS.prueba(JS.re("iP(hone|od|ad)", ""), Navegador.userAgent) and not JS.t(Dom.documentElement.requestFullscreen)
	var _o = Dom.querySelector(".installs")
	_o.textContent = "" if JS.t(app) else "Para jugar a pantalla completa: Compartir, y «Añadir a pantalla de inicio»." if ios else "Se puede instalar desde el menú del navegador, y entonces funciona también sin conexión."
	var at2 = [0]
	# sin teclas, el número se escribe llamando a la puerta
	var _f4 = func():
		var n = JS.ahora()
		if n - at2[0] > 1200:
			Secret.typed = ""
		at2[0] = n
		Secret.key({ code = "Digit6" })
	Dom.querySelector("#title h1").addEventListener("click", _f4)

# Sin conexión: solo donde el navegador lo permite (https). En file:// y en local no se guarda nada, para no jugar una versión vieja mientras se programa
static func offline():
	var S = Navegador.serviceWorker
	var save = JS.g(Navegador.connection, "saveData") if Navegador.connection != null else null
	if not JS.t(S) or not (JS.eq(Lugar.protocol, "https:") or JS.t(JS.metodo(Lugar.search, "includes", ["sw"]))):
		return
	var _f = func(r = null):
		if not JS.t(save):
			JS.metodo(JS.g(r, "active"), "postMessage", ["musica"])
	JS.metodo(JS.metodo(JS.metodo(JS.metodo(S, "register", ["sw.js", { updateViaCache = "none" }]), "then", [func(): return JS.g(S, "ready")]), "then", [_f]), "catch", [func(): pass])

# Pantalla completa y tumbada: solo se puede pedir al tocar algo. iPhone no la da; allí hay que añadir el juego a la pantalla de inicio
# que no se apague la pantalla en mitad de un diálogo
static func sleepless():
	if lock or not JS.t(Navegador.wakeLock) or Dom.hidden:
		return
	Tactil.lock = true
	JS.metodo(JS.metodo(Navegador.wakeLock, "request", ["screen"]), "then", [func(l = null): return JS.metodo(l, "addEventListener", ["release", func(): Tactil.lock = false]), func(): Tactil.lock = false])

static func screen():
	if on:
		Tactil.sleepless()
	if not on or not full or JS.t(app) or Dom.fullscreenElement or asked > 2:
		return
	var r = Dom.documentElement.requestFullscreen
	if not JS.t(r):
		return
	Tactil.asked = (asked if asked else 0) + 1
	var _f_navigationUI = func():
		Tactil.asked = 0
		if Pantalla.orientation != null:
			(JS.metodo(JS.metodo(Pantalla.orientation, "lock", ["landscape"]), "catch", [func(): pass]) if JS.g(Pantalla.orientation, "lock") != null else null)
	JS.metodo(JS.metodo(JS.metodo(r, "call", [Dom.documentElement, { navigationUI = "hide" }]), "then", [_f_navigationUI]), "catch", [func(): pass])

static func measure():
	var n = func(k = null): return Equipo.borde(k)
	Tactil.in_ = { l = n.call("paddingLeft"), r = n.call("paddingRight"), t = n.call("paddingTop"), b = n.call("paddingBottom") }
	Tactil.W = Dom.innerWidth
	Tactil.H = Dom.innerHeight
	var wide = W - JS.num(in_.get("l")) - JS.num(in_.get("r"))
	Tactil.U = min(MWorld.clamp(H * 0.17, 46, 92), wide / 11.2) * size
	var U2 = U
	var f = flip
	var L = JS.mas(in_.get("l"), 6)
	var R_ = JS.mas(in_.get("r"), 6)
	var T_ = JS.mas(in_.get("t"), 6)
	var B_ = max(6, JS.num(in_.get("b")) * 0.6)
	for k in PLACE:
		var _d = PLACE.get(k)
		var x2 = JS.at(_d, 0)
		var y2 = JS.at(_d, 1)
		var r = JS.at(_d, 2)
		var b = B.get(k)
		var left = JS.lt(x2, 0) != f
		var dx = abs(JS.num(x2)) * U2
		b.x = JS.mas(L, dx) if left else W - JS.num(R_) - dx
		b.y = JS.num(T_) - JS.num(y2) * U2 if JS.lt(y2, 0) else H - B_ - JS.num(y2) * U2
		b.r = JS.num(r) * U2
		var d = b.get("r", NAN) * 60 / 26.0
		b.get("c").style.cssText = "width:" + JS.s(d) + "px;height:" + JS.s(d) + "px;left:" + JS.s(JS.num(b.get("x")) - d / 2.0) + "px;top:" + JS.s(b.get("y", NAN) - d / 2.0) + "px"
	Tactil.home = { x = W - JS.num(R_) - 1.5 * U2 if f else JS.mas(L, 1.5 * U2), y = H - B_ - 1.4 * U2 }
	for _d2 in [[base, 2.3], [pomo, 1.05]]:
		var c = _d2[0]
		var k2 = _d2[1]
		c.style.height = JS.s(k2 * U2) + "px"
		c.style.width = c.style.height
	Tactil.knob()
	var S = Dom.documentElement.style
	S.setProperty("--tu", JS.s(U2) + "px")
	S.setProperty("--pc", JS.s(JS.mas(JS.mas(R_, 5.1 * U2), (W - JS.num(L) - 2.7 * U2 - JS.num(R_) - 5.1 * U2) / 2.0) if f else (JS.num(JS.mas(JS.mas(L, 2.7 * U2), W)) - JS.num(R_) - 5.1 * U2) / 2.0) + "px")
	for k3 in in_:
		S.setProperty("--in-" + k3, JS.s(in_.get(k3)) + "px")

static func knob():
	var s = stick if stick != null else home
	var U2 = U
	base.style.transform = "translate(" + JS.s(JS.num(s.get("x")) - U2 * 1.15) + "px, " + JS.s(s.get("y", NAN) - U2 * 1.15) + "px)"
	pomo.style.transform = "translate(" + JS.s(JS.num(JS.mas(s.get("x"), x * U2 * 0.75)) - U2 * 0.525) + "px, " + JS.s(s.get("y", NAN) + y * U2 * 0.75 - U2 * 0.525) + "px)"
	box.classList.toggle("go", not not stick != null)

# --- Dedos ---
static func hit(x2 = null, y2 = null, slack = 1.18):
	if slack == null:
		slack = 1.18
	var best = null
	for k in B:
		var b = B.get(k)
		if b.get("off"):
			continue
		var d = JS.hypot(x2 - JS.num(b.get("x")), y2 - b.get("y", NAN)) / b.get("r", NAN)
		if d < slack and (not best != null or d < best.get("d", NAN)):
			best = { b = b, d = d }
	return best.get("b") if best != null else best

static func start(e = null):
	JS.metodo(e, "preventDefault", [])
	# un gesto del sistema puede llevarse un dedo sin avisar
	for id2 in fingers:
		var f = fingers[id2]
		if not JS.lista(JS.g(e, "touches")).any(func(t = null): return JS.g(t, "identifier") == id2):
			Tactil.lift(id2, f, false)
	Tactil.last = JS.ahora()
	if not on:
		Tactil.use(true)
	if Juego.mode != "play":
		return
	for t2 in JS.lista(JS.g(e, "changedTouches")):
		var x2 = JS.g(t2, "clientX")
		var y2 = JS.g(t2, "clientY")
		var f2 = { x = x2, y = y2, x0 = x2, y0 = y2, at = JS.ahora(), b = null }
		var b = Tactil.hit(x2, y2)
		JS.mete(fingers, JS.g(t2, "identifier"), f2)
		# con el Ojo abierto manda el blanco, aunque lo tape un botón
		if b != null and not (Ojo.on and not "ojo fuego salto dash pausa".contains(b.get("k")) and Ojo.under(Tactil.world(x2, y2)) != null):
			Tactil.press(f2, b)
			continue
		var q = Dom.id("prompt")
		var _t = q.classList.contains("on")
		var r = q.getBoundingClientRect() if _t else _t
		if JS.t(r) and JS.gt(x2, JS.g(r, "left") - 14) and JS.lt(x2, JS.g(r, "right") + 14) and JS.gt(y2, JS.num(JS.g(r, "top")) - 14) and JS.lt(y2, JS.g(r, "bottom") + 20):
			Entrada.press("KeyE")
			f2.key = "KeyE"
			Tactil.tick()
			continue
		var mine = JS.gt(x2, W * 0.58) if flip else JS.lt(x2, W * 0.42)
		if mine and not stick != null and JS.gt(y2, H * 0.3) and not (Ojo.on and Ojo.under(Tactil.world(x2, y2)) != null):
			var U2 = U
			var m = U2 * 0.9
			Tactil.stick = { x = MWorld.clamp(x2, JS.mas(in_.get("l"), m), W - JS.num(in_.get("r")) - m), y = MWorld.clamp(y2, m, H - m * 0.8), id = JS.g(t2, "identifier") }
			f2.stick = true
			Tactil.steer(x2, y2)
			continue
		f2.free = true
		if Ojo.on:
			Ojo.mark(Tactil.world(x2, y2))
			f2.free = false

static func move(e = null):
	JS.metodo(e, "preventDefault", [])
	if Juego.mode != "play":
		return
	for t in JS.lista(JS.g(e, "changedTouches")):
		var f = fingers.get(JS.g(t, "identifier"))
		if not f != null:
			continue
		f.x = JS.g(t, "clientX")
		f.y = JS.g(t, "clientY")
		if f.get("stick"):
			Tactil.steer(f.get("x"), f.get("y"))
			continue
		if JS.eq(wheel, f):
			Entrada.mx = f.get("x")
			Entrada.my = f.get("y")
			continue
		var dx = f.get("x", NAN) - f.get("x0", NAN)
		var dy = f.get("y", NAN) - f.get("y0", NAN)
		var far = JS.hypot(dx, dy)
		if f.get("free") or f.get("b") != null and f.get("b").get("k") == "fuego":
			if far > U * JS.num(Equipo.arrastre) or aim != null and JS.eq(aim.get("f"), f):
				Tactil.aim = { f = f, a = atan2(dy, dx) }
			continue
		if f.get("b") != null and "salto dash culata".contains(f.get("b").get("k")):
			var b = Tactil.hit(f.get("x"), f.get("y"), 1.05)
			if b != null and not JS.eq(b, f.get("b")) and "salto dash culata".contains(b.get("k")):
				Tactil.release(f)
				Tactil.press(f, b)

static func end(e = null):
	JS.metodo(e, "preventDefault", [])
	for t in JS.lista(JS.g(e, "changedTouches")):
		var f = fingers.get(JS.g(t, "identifier"))
		if f != null:
			Tactil.lift(JS.g(t, "identifier"), f, JS.g(e, "type") == "touchend")

static func lift(id2 = null, f = null, clean = null):
	fingers.erase(id2)
	# un toque breve en un blanco dispara aunque caiga en el lado de andar
	if f.get("stick"):
		Tactil.stick = null
		Tactil.y = 0
		Tactil.x = 0
		Tactil.knob()
		Tactil.keys()
		var w = Tactil.world(f.get("x"), f.get("y"))
		if clean and Juego.mode == "play" and not Ojo.on and JS.ahora() - f.get("at", NAN) < 200 and JS.hypot(f.get("x", NAN) - f.get("x0", NAN), f.get("y", NAN) - f.get("y0", NAN)) < 12 and Tactil.foes().any(func(q = null): return abs(q.get("x", NAN) - w.get("x", NAN)) < q.get("e").w / 2.0 + 16 and abs(q.get("y", NAN) - w.get("y", NAN)) < q.get("e").h / 2.0 + 16):
			Entrada.mx = f.get("x")
			Entrada.my = f.get("y")
			Tactil.shot = 0.12
			Entrada.hit.Mouse0 = true
		return
	if f.get("key"):
		Entrada.release(f.get("key"))
	if f.get("b") != null:
		Tactil.release(f)
	if f.get("free") and Juego.mode == "play" and clean:
		if aim != null and JS.eq(aim.get("f"), f):
			Tactil.point(aim.get("a"))
		else:
			Entrada.mx = f.get("x")
			Entrada.my = f.get("y")
			Tactil.shot = 0.12
		Entrada.hit.Mouse0 = true
	if aim != null and JS.eq(aim.get("f"), f):
		Tactil.aim = null

# la palanca sigue al pulgar si se va lejos
static func steer(x2 = null, y2 = null):
	var s = stick
	var R0 = U * 0.85
	var dx = x2 - s.get("x", NAN)
	var dy = y2 - s.get("y", NAN)
	var d = JS.hypot(dx, dy)
	if d > R0 * 1.35:
		var k = d - R0 * 1.35
		s.x = s.get("x") + dx / d * k
		s.y = s.get("y") + dy / d * k
		dx = x2 - s.get("x", NAN)
		dy = y2 - s.get("y", NAN)
		d = JS.hypot(dx, dy)
	var k2 = float(min(1, d / R0)) / (d if d else 1)
	Tactil.x = dx * k2
	Tactil.y = dy * k2
	Tactil.knob()
	Tactil.keys()

# La palanca pulsa como una cruceta de ocho direcciones
static func keys():
	var n = JS.hypot(x, y)
	var on2 = JS.gt(n, Equipo.palanca)
	var X = x / n if on2 else 0
	var Y = y / n if on2 else 0
	var want = { KeyA = X < -0.38, KeyD = X > 0.38, KeyS = Y > 0.5 and n > 0.5, KeyW = Y < -0.5 and JS.gt(JS.g(B.get("dash"), "down"), 0) }
	Tactil.dir = [X, Y]
	# en diagonal no se cae de la plataforma, solo apunta el dash
	for c in want:
		if want.get(c) == (not not Entrada.down.get(c)):
			continue
		if not want.get(c):
			Entrada.release(c)
			continue
		Entrada.press(c)
		if c == "KeyW" or c == "KeyS" and abs(X) > 0.38:
			Entrada.hit[c] = false

static func tick(ms = 9):
	if ms == null:
		ms = 9
	if buzz and JS.t(Navegador.vibrate):
		Navegador.vibrate(ms)

static func press(f = null, b = null):
	f.b = b
	f.x0 = f.get("x")
	f.y0 = f.get("y")
	b.down = b.get("down") + 1
	Tactil.tick()
	var g = Juego.player.gun
	Tactil.keys()
	match b.get("k"):
		"fuego":
			if Ojo.on:
				var m = Tactil.next()
				if m != null:
					Ojo.mark(m)
				else:
					Sonido.play("nope")
				return
			Tactil.look()
			Entrada.press("Mouse0")
			f.rep = 0
		"recarga":
			var s = Tactil.step()
			if not s != null:
				return
			f.code = JS.at(s, 2)
			f.rep = 0
			if g.kind == "fusil" and JS.eq(JS.at(s, 2), "KeyR"):
				if g.state == "open":
					Tactil.libre_()
				else:
					Tactil.latch = true
					Entrada.press("KeyR")
				f.code = null
			else:
				Entrada.press(JS.at(s, 2))
		"cierre":
			if g.kind == "recortada" and g.state == "closed":
				f.code = "KeyE"
				Entrada.press("KeyE")
			elif g.kind == "fusil":
				Tactil.libre_()
			else:
				f.code = "KeyR"
				Entrada.press("KeyR")
		"truco":
			f.code = "Mouse2"
			Entrada.press("Mouse2")
			if g.kind == "carabina" and not Juego.player.coins > 0:
				Entrada.hit.Mouse2 = false
		"arma":
			Tactil.wheel = f
			Entrada.mx = f.get("x")
			Entrada.my = f.get("y")
			Entrada.press("KeyQ")
		"pausa":
			Tactil.drop()
			Juego.togglePause()
		"mapa":
			Tactil.drop()
			if Juego.camp:
				Entrada.onKey({ code = Teclas.phys("KeyM") })
		_:
			f.code = KEY.get(b.get("k"))
			Entrada.press(f.get("code"))

static func release(f = null):
	var b = f.get("b")
	b.down = max(0, b.get("down", NAN) - 1)
	f.b = null
	if b.get("k") == "fuego":
		Entrada.release("Mouse0")
	elif b.get("k") == "arma":
		Tactil.wheel = null
		Entrada.release("KeyQ")
	elif f.get("code"):
		Entrada.release(f.get("code"))
	f.code = null
	if b.get("k") == "dash":
		Tactil.keys()

static func libre_():
	Tactil.latch = false
	Entrada.release("KeyR")

static func drop():
	for f in fingers.values():
		if f.get("b") != null:
			Tactil.release(f)
	fingers.clear()
	Tactil.wheel = null
	Tactil.aim = null
	Tactil.stick = aim
	Tactil.latch = false
	Tactil.y = 0
	Tactil.x = 0
	for k in B:
		B.get(k).down = 0
	Entrada.clear()
	if box:
		Tactil.knob()

# --- Puntería ---
static func world(x2 = null, y2 = null):
	var k = JS.num(Vista.dpr) / Vista.s
	return { x = x2 * k + Juego.cam.get("x", NAN), y = y2 * k + Juego.cam.get("y", NAN) }

static func at(x2 = null, y2 = null):
	var k = Vista.s / JS.num(Vista.dpr)
	Entrada.mx = (x2 - Juego.cam.get("x", NAN)) * k
	Entrada.my = (y2 - Juego.cam.get("y", NAN)) * k

static func point(a = null):
	var p = Juego.player
	Tactil.at(p.sx + cos(a) * 105, p.sy + sin(a) * 105)
	Tactil.shot = 0.12

static func foes():
	var p = Juego.player
	var c = Juego.cam
	var s = 1 if x > 0.3 else -1 if x < -0.3 else 0
	var L = []
	for e in Juego.enemies:
		if e.dead or e.under or e.asleep or e.rising > 0:
			continue
		var x2 = e.x
		var y2 = e.y - e.h * 0.6
		if JS.lt(x2, c.get("x", NAN) - 10) or JS.gt(x2, c.get("x", NAN) + Vista.w + 10) or y2 < c.get("y", NAN) - 10 or y2 > c.get("y", NAN) + Vista.h + 10 or not Mundo.sees(p.sx, p.sy, x2, y2):
			continue
		var d = JS.hypot(x2 - p.sx, y2 - p.sy)
		L.append({ e = e, x = x2, y = y2, d = d * (1.5 if s and sign(x2 - p.x) != s else 1) * (2 if JS.eq(e.kind, "dummy") else 1) })
	return JS.ordena(L, func(a = null, b = null): return a.get("d", NAN) - b.get("d", NAN))

static func next():
	var _t = JS.busca(Tactil.foes(), func(q = null): return not Ojo.marks.any(func(m = null): return JS.eq(m.get("o"), q.get("e"))))
	return _t if _t != null else JS.at(Tactil.foes(), 0)

# Adónde mira el arma si nadie la guía: abajo si se cae empujando abajo, la pared en la que uno se apoya, la moneda en el aire, el más cercano
static func look():
	var p = Juego.player
	var _d = dir if dir != null else [0, 0]
	var X = JS.at(_d, 0)
	var Y = JS.at(_d, 1)
	var air = not p.ground
	if aim != null:
		return Tactil.point2(aim.get("a"))
	if shot > 0:
		return
	if air and Y > (0.5 if p.gun.kind == "recortada" else 0.85):
		return Tactil.at(p.sx + 0.5 * p.face, p.sy + 105)
	var s = sign(X)
	if air and abs(X) > 0.38 and Y < 0.6 and Feats.wall(p, s):
		return Tactil.at(p.sx + s * 60, p.sy + 4)
	var c = JS.busca(Juego.shots, func(b = null): return b.get("kind") == "coin" and b.get("mine") != false and JS.hypot(b.get("x", NAN) - p.x, b.get("y", NAN) - p.y) < 220)
	if c != null:
		return Tactil.at(c.get("x"), c.get("y"))
	var q = JS.at(Tactil.foes(), 0)
	if q != null:
		Tactil.seen = q.get("e")
		return Tactil.at(q.get("x"), q.get("y"))
	if Y < -0.85:
		return Tactil.at(p.sx + p.face * 2, p.sy - 105)
	var f = s if s else p.face
	Tactil.at(p.sx + f * 105, p.sy)

static func point2(a = null):
	var p = Juego.player
	Tactil.at(p.sx + cos(a) * 105, p.sy + sin(a) * 105)

# --- Recarga de un solo botón: el paso que toca, con su dibujo ---
static func step():
	var L = JS.llenos(Interfaz.steps(Juego.player.gun))
	var g = Juego.player.gun
	if g.state == "opening" or g.state == "closing":
		return null
	var _t = JS.busca(L, func(s = null): return JS.at(s, 3) if JS.at(s, 4) else JS.at(s, 4))
	var _t2 = _t if _t != null else JS.busca(L, func(s = null): return not JS.eq(JS.at(s, 0), "cerrar") if JS.at(s, 3) else JS.at(s, 3))
	var _t3 = _t2 if _t2 != null else JS.busca(L, func(s = null): return JS.at(s, 3))
	return _t3 if _t3 != null else null

static func poll(dt = null):
	if not on:
		return
	if Juego.mode != "play":
		if fingers.size() or latch:
			Tactil.drop()
		return
	var p = Juego.player
	var g = p.gun
	Tactil.shot = max(0, (shot if shot else 0) - dt)
	if latch and (g.kind != "fusil" or p.dead):
		Tactil.libre_()
	if not wheel != null and not Wheel.on:
		Tactil.look()
	for f in fingers.values():
		if not f.get("b") != null:
			continue
		f.rep = f.get("rep", 0) + dt
		if f.get("b").get("k") == "fuego" and not Ojo.on and f.get("rep", NAN) > 0.26 and not (g.kind == "revolver" and Juego.skills.get("fan")) and g.state == "closed" and g.nextLive() >= 0 and not g.cool > 0 and not g.lever > 0:
			Entrada.hit.Mouse0 = true
		if f.get("b").get("k") == "recarga" and f.get("rep", NAN) > 0.4:
			var s = Tactil.step()
			if s != null and not JS.eq(JS.at(s, 0), "cerrar") and not JS.eq(JS.at(s, 0), "abrir") and JS.eq(JS.at(s, 2), "Mouse2") and g.since > g.seatEnd * 1.15 and not g.fumbleT > 0 and not g.lever > 0:
				Entrada.hit.Mouse2 = true
			if s != null and JS.eq(JS.at(s, 0), "mecanismo") and g.inLever:
				Entrada.hit.KeyE = true
	Tactil.paint(p, g)

# --- Dibujo: solo se repinta el botón que cambia ---
static func paint(p = null, g = null):
	var C = Juego.camp
	var s = Tactil.step()
	var own = C and Special.own(g.kind)
	var coin = p.coins > 0
	var cd = Special.cd.get(g.kind, 0) if own else 0
	var n = JS.llenos(p.guns.values()).size()
	var two = g.kind == "recortada" and g.state == "closed" and g.loaded == 2
	var open = g.state == "open"
	var _f_put = func(k = null, on2 = null, ic = null, tone = null, ring = -1, mark = "", col = null, zone = null):
		if ring == null:
			ring = -1
		if mark == null:
			mark = ""
		if col == null:
			col = MArtPalette.PAL.ember[3]
		var b = B.get(k)
		if b.get("off") != (not on2):
			b.off = not on2
			b.get("c").classList.toggle("off", not on2)
		if not on2:
			return
		var key = JS.une_txt([ic, tone, floori(ring * 40 + 0.5), mark, b.get("down", NAN) > 0, zone.map(func(z = null): return floori(z * 40 + 0.5)) if zone != null else zone], ",")
		if b.get("key") == key:
			return
		b.key = key
		var q = b.get("g")
		var d = b.get("down", NAN) > 0
		q.clearRect(0, 0, 60, 60)
		MArtPixel.D(q, 30, 30, 26, MArtPalette.PAL.ink)
		MArtPixel.D(q, 30, 30, 24, MArtPalette.PAL.crimson[2] if d else MArtPalette.PAL.wood[1])
		MArtPixel.D(q, 30, 29, 21, MArtPalette.PAL.crimson[3] if d else MArtPalette.PAL.wood[2])
		MArtPixel.O(q, 30, 30, 23, MArtPalette.PAL.ember[3] if d else MArtPalette.PAL.steel[2], 0, MArtPixel.TAU_, 2)
		if not d:
			MArtPixel.O(q, 30, 30, 23, MArtPalette.PAL.steel[4], 3.6, 5.4, 1)
		if zone != null:
			MArtPixel.O(q, 30, 30, 23, MArtPalette.PAL.ember[3], -1.571 + JS.at(zone, 0) * MArtPixel.TAU_, -1.571 + JS.at(zone, 1) * MArtPixel.TAU_, 5)
		if ring >= 0:
			if zone != null:
				var a = -1.571 + ring * MArtPixel.TAU_
				MArtPixel.L(q, 30 + cos(a) * 15, 30 + sin(a) * 15, 30 + cos(a) * 27, 30 + sin(a) * 27, 5, MArtPalette.PAL.ink)
				MArtPixel.L(q, 30 + cos(a) * 16, 30 + sin(a) * 16, 30 + cos(a) * 26, 30 + sin(a) * 26, 3, "#ffffff")
			else:
				MArtPixel.O(q, 30, 30, 23, col, -1.571, -1.571 + MArtPixel.TAU_ * min(0.999, ring), 4)
		if JS.g(ic, 0) == "=":
			var w = JS.metodo(ic, "slice", [1])
			q.imageSmoothingEnabled = false
			var _d = MArtPixel.mkCanvas(100, 50, true)
			var t = _d[0]
			var h = _d[1]
			Wheel.gun(h, w, p.guns.get(w), 50, 25, true)
			q.drawImage(t, 5, 18, 50, 25)
		else:
			q.drawImage(Iconos.outlined(ic, tone), 16, 16)
		if not JS.eq(mark, ""):
			var w2 = Rotulos.dame(JS.s(mark), 15, MArtPalette.PAL.bone[4], { th = 2 })
			q.drawImage(w2, 58 - w2.width, 59 - w2.height)
	var put = _f_put
	put.call("fuego", true, "mira", "violeta" if Ojo.on else "hueso" if g.loaded else "gris", float(g.loaded) / g.cap, "", MArtPalette.PAL.sand[3])
	put.call("salto", true, "salto", "hueso")
	put.call("dash", true, "quiebro", "bronce" if p.dashes >= 1 else "gris", min(1, float(p.dashes) / p.maxDash), "", MArtPalette.PAL.sand[4])
	put.call("culata", true, "culata", "gris" if p.whipCd > 0 else "hueso")
	var full2 = g.seatEnd * 1.45
	var _t = JS.eq(JS.at(s, 2), "Mouse2") if s != null else s
	var ritmo = g.since < full2 if _t else _t
	var lev = JS.eq(JS.at(s, 0), "mecanismo") if s != null else s
	var _t2 = g.kind == "fusil" and open
	var _t3 = s if _t2 else _t2
	var _t4 = JS.eq(JS.at(s, 0), "cerrar") if JS.t(_t3) else _t3
	var bolt = not g.busy if _t4 else _t4
	put.call("recarga", not not s != null or g.state != "closed", ("bala" if JS.eq(JS.at(s, 0), "peine") else JS.at(s, 0)) if s != null else "tambor", ("bronce" if JS.at(s, 4) else "hueso") if s != null else "gris", g.since / full2 if ritmo else g.leverT / MConfig.WEAPON.carabina.lever if lev else min(1, g.t / 0.5) if bolt else g.fumbleT / MConfig.CFG.gun.fumble if g.fumbleT > 0 else -1, g.loaded if s != null and JS.eq(JS.at(s, 2), "Mouse2") else "", MArtPalette.PAL.crimson[4], [g.seatMin / full2, g.seatEnd / full2] if ritmo else [g.W[0] / MConfig.WEAPON.carabina.lever, JS.num(g.W[1]) / MConfig.WEAPON.carabina.lever] if lev else [g.W[0] / 0.5, JS.num(g.W[1]) / 0.5] if bolt else null)
	var _t6 = two
	if not _t6:
		var _t5 = s if open else open
		_t6 = not JS.eq(JS.at(s, 0), "cerrar") if JS.t(_t5) else _t5
	put.call("cierre", _t6, "cartucho" if two else "cerrar", "rojo" if two else "hueso", -1, "x2" if two else "")
	put.call("truco", own or coin, "moneda" if coin else "estrella", "bronce" if coin or cd <= 0 else "gris", -1 if coin else 1 - float(cd) / (Special.max_ if Special.max_ else 5) if cd > 0 else 1, p.coins if coin else "")
	put.call("arma", n > 1, "=" + g.kind, "hueso")
	put.call("lazo", C and Campana.has_("h_lazo"), "soga", "gris" if p.lassoCd > 0 else "bronce")
	put.call("ojo", not not C, "ojo", "rojo" if Ojo.on else "violeta" if JS.ge(Ojo.v, MConfig.CFG.eye["min"]) else "gris", MWorld.clamp(float(JS.num(Ojo.v)) / Ojo.max_, 0, 1) if C else 0, "", MArtPalette.PAL.crimson[4] if Ojo.on else MArtPalette.PAL.violet[3])
	put.call("petaca", not not C, "petaca", "bronce" if C and Campana.S.get("flasks") else "gris", 1 - p.flaskT / p.flaskMax if p.drinking else -1, Campana.S.get("flasks") if C else "")
	put.call("pausa", true, "pausa", "hueso")
	put.call("mapa", not not C, "mapa", "hueso")

# Lo dibujado en el lienzo se muda: salud arriba, arma debajo y lejos de los pulgares
static func hud(g = null, t = null, w = null, h = null):
	var p = Juego.player
	var u = JS.num(Vista.dpr) / Vista.s * MArtPixel.A / Vista.hud
	var f = flip
	var l = JS.num(in_.get("l")) * u
	var r = JS.num(in_.get("r")) * u
	var _f_go = func(x2 = null, y2 = null, fn = null):
		g.save()
		g.translate(floori(x2 + 0.5), y2)
		fn.call()
		g.restore()
	var go = _f_go
	var W2 = floori(p.maxHp * 1.5 + 0.5)
	var X = w - r - 180 if f else l
	go.call(w - r - W2 - 200 if f else l - 134, 36 - (h - 28), func(): return Hud.vitals(g, p, h, Juego.camp))
	go.call(X, 56 - (h - 142), func(): return Hud.gun(g, t, h, w))
	go.call(w - r - 210 - 40 * 3 if f else l + 162, 84 - (h - 164), func(): return Hud.effects(g, p, h))
	if Juego.camp:
		Hud.foe(g, t, h, w)
	if aim != null and not Ojo.on:
		var k = MArtPixel.A / Vista.hud
		var x3 = (p.sx - Juego.cam.get("x", NAN)) * k
		var y3 = (p.sy - Juego.cam.get("y", NAN)) * k
		var c = cos(aim.get("a", NAN))
		var s = sin(aim.get("a", NAN))
		for i in range(3, 26):
			if (i + floori(t * 12)) % 3:
				MArtPixel.R(g, x3 + c * i * 11 - 1, y3 + s * i * 11 - 1, 3, 3, MArtPalette.PAL.ember[3] if i < 16 else MArtPalette.PAL.ember[1])

static func help():
	var _f = func(_p = null):
		var t = JS.at(_p, 0)
		var L = JS.at(_p, 1)
		return MUiKit.el("div", "keygroup", MUiKit.el("h4", "", t), JS.v(MUiKit.el, ["ul", ""] + L.map(func(s = null): return MUiKit.el("li", "", s))))
	return HELP.map(_f)

