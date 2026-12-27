class_name Portada
extends RefCounted
## PORTADA. El pistolero espera junto a la zanja, el humo cruza por delante y un cartel clavado en un poste cuenta lo que se va a elegir.
# «Title» en js/portada.js

static var view = "inicio"
static var typed = ""
static var pick = ""
static var over
static var from
static var post


static func _arranca():
	pass


# La partida que ofrece «Continuar» es la última que se guardó
static func last():
	var best = null
	for n in [1, 2, 3]:
		var S = Campana.read(n)
		if S != null and (not best != null or JS.gt(S.get("when") if S.get("when") else 0, best.get("S").get("when") if best.get("S").get("when") else 0)):
			best = { n = n, S = S }
	return best

static func show(v = "inicio"):
	if v == null:
		v = "inicio"
	var from2 = view
	Portada.view = v
	var _o = Dom.id("title").dataset
	_o.view = v
	Poster.forget()
	Sonido.quiet = false
	var L = Portada.last()
	if JS.eq(v, "partidas"):
		Portada.slots()
	if JS.eq(v, "capitulos"):
		Acts.render()
	if JS.eq(v, "muescas"):
		Dom.id("notches").replaceChildren(Logros.view())
	if JS.eq(v, "inicio"):
		Portada.over = false
	if JS.eq(v, "registro"):
		Nube.open()
	var _o2 = Dom.id("go").querySelector(".lbl")
	_o2.textContent = "Continuar" if L != null else "Nueva partida"
	var _o3 = Dom.id("new")
	_o3.hidden = not L != null
	var _o4 = Dom.id("last")
	_o4.textContent = MRooms.ROOMS.get(JS.k(L.get("S").get("room"))).get("name") + ". " + JS.s(floori(JS.num(L.get("S").get("time")) / 3600.0)) + " h " + JS.s(floori(JS.num(L.get("S").get("time")) / 60.0) % 60) + " min, " + JS.s(Campana.percent(L.get("S"))) + " %" if L != null else JS.at(Covers.LIST, 0).get("line")
	var _t = JS.eq(v, "inicio") and not JS.eq(from2, "inicio")
	var back = Dom.querySelector("#title .home [data-go=" + JS.s(from2) + "]") if _t else _t
	var b = back if back else Dom.querySelector("#go" if JS.eq(v, "inicio") else "#title [data-name=" + JS.s(v) + "] button:not(.del)")
	Kit.mute = true
	if JS.eq(v, "registro"):
		Nube.focus()
	elif b:
		JS.metodo(b, "focus", [{ preventScroll = true }])
	Kit.mute = false
	if not JS.eq(v, "inicio"):
		Poster.pon(v)

static func go():
	var L = Portada.last()
	Sonido.init()
	Sonido.play("learn")
	if L != null:
		Campana.start(L.get("n"), L.get("S"))
	else:
		Campana.start(1, null)

# Partida nueva en la primera ranura libre; si no queda ninguna, se elige cuál sustituir
static func fresh():
	var n = JS.busca([1, 2, 3], func(n2 = null): return not Campana.read(n2) != null)
	Sonido.init()
	if n:
		Sonido.play("learn")
		return Campana.start(n, null)
	Portada.over = true
	Portada.show("partidas")

static func slots():
	var over2 = over
	var _o = Dom.id("slotNote")
	_o.textContent = "Las tres ranuras están ocupadas. Elige cuál se sustituye por una partida nueva." if over2 else "Cada ranura se guarda sola al descansar y al cambiar de sala."
	var _f_row = func(n = null, S = null, name = null):
		var _f_sure = func(b = null, txt = null, fn = null):
			if b.dataset.get("sure"):
				return fn.call()
			b.dataset.sure = 1
			var l = b.querySelector(".lbl")
			var old = l.childNodes.duplicate()
			l.textContent = txt
			Sonido.play("uiNo")
			var _f = func():
				b.dataset.erase("sure")
				JS.v(l.replaceChildren, old.duplicate())
			JS.setTimeout(_f, 2600)
		var sure = _f_sure
		var big = MUiKit.el("button", "slot", Kit.frame(Materiales.view(MRooms.ROOMS.get(JS.k(S.get("room"))), 96, 60) if S != null else Materiales.plate("diario", 96, 60), "land"), MUiKit.el("span", "lbl", MUiKit.el("b", "", MRooms.ROOMS.get(JS.k(S.get("room"))).get("name") if S != null else (name if name else "Ranura vacía")), MUiKit.el("small", "", JS.s(floori(JS.num(S.get("time")) / 3600.0)) + " h " + JS.s(floori(JS.num(S.get("time")) / 60.0) % 60) + " min, " + JS.s(Campana.percent(S)) + " %" + (". " + JS.fecha(S.get("when")).toLocaleDateString("es", { day = "numeric", month = "long" }) if S.get("when") else "") if S != null else "Empezar una partida nueva")))
		big.id = "slot" + JS.s(n)
		big.dataset.snd = ""
		var _f = func():
			Sonido.init()
			var _f_start = func(s = null):
				Sonido.play("learn")
				Campana.start(n, s)
			var start = _f_start
			if over2 and S != null:
				return sure.call(big, "¿Sustituir esta partida? Pulsa otra vez", func(): return start.call(null))
			start.call(S)
		big.onclick = _f
		if not S != null or JS.eq(n, "pruebas"):
			return MUiKit.el("div", "slotrow", big)
		var x = [null]
		var _f_x = func(_x2 = null):
			var _f2 = func():
				Campana.wipe(n)
				Sonido.play("uiCarpeta")
				Portada.slots()
				Dom.id("slot" + JS.s(n)).focus()
			return sure.call(x[0], "¿Seguro?", _f2)
		x[0] = Kit.btn("danger", "Borrar", _f_x, { snd = "" })
		x[0].classList.add("del")
		x[0].setAttribute("aria-label", "Borrar la partida de la ranura " + JS.s(n))
		return Equipo.ranura(n, MUiKit.el("div", "slotrow", big, x[0]))
	var row = _f_row
	JS.v(Dom.id("slots").replaceChildren, [1, 2, 3].map(func(n2 = null): return row.call(n2, Campana.read(n2))) + ([row.call("pruebas", Campana.read("pruebas"), "Partida de pruebas")] if Secret.on else []))

static func opts(on = null):
	if on:
		Portada.from = Dom.activeElement
		Dom.body.dataset.opts = 1
		Opciones.show(Opciones.tab)
		var b = Dom.id("optTabs").querySelector(".on")
		b.focus({ preventScroll = true })
		Sonido.play("uiEngrane")
	else:
		Opciones.stop()
		Dom.body.dataset.erase("opts")
		Opciones.save()
		Sonido.play("uiAtras")
		if from:
			from.focus({ preventScroll = true })

static func leave():
	# cerrar de verdad solo es posible en una ventana propia; si no, se despide y lo dice
	JS.metodo(JS.glob, "close", [])
	var _f_preventScroll = func():
		if JS.t(JS.g(JS.glob, "closed")):
			return
		var _o = Dom.id("bye")
		_o.textContent = "El navegador no deja que una página se cierre sola. Tus partidas ya están guardadas: puedes cerrar esta pestaña."
		Sonido.quiet = true
		if Recursos.hush != null:
			Recursos.hush()
	JS.setTimeout(_f_preventScroll, 150)

# Teclado y mando: flechas para moverse, Escape para volver y, si alguien teclea lo que no debe, la puerta de atrás
static func key(e = null):
	var c = JS.g(e, "raw")
	var o = not not Dom.body.dataset.get("opts")
	var D = { ArrowDown = [0, 1], ArrowUp = [0, -1], ArrowRight = [1, 0], ArrowLeft = [-1, 0] }.get(JS.k(c))
	if Opciones.wait != null:
		return Opciones.grab(c)
	if Secret.key({ code = c, repeat = JS.g(e, "repeat") }):
		return true
	if o:
		if c == "Escape":
			Portada.opts(false)
			return true
		if c == "PageDown" or c == "PageUp":
			Opciones.turn(1 if c == "PageDown" else -1)
			return true
		if D != null:
			JS.v(Navegacion.go, JS.lista(D))
			return true
		return not ["Tab", "Enter", "Space", "F5", "F11", "F12"].has(c)
	if (Juego.mode == "pause" or Juego.mode == "dead" or Juego.mode == "fin") and D != null:
		JS.v(Navegacion.go, JS.lista(D))
		return true
	if Juego.mode != "title":
		return false
	Sonido.init()
	if c == "Escape" and JS.eq(view, "registro") and JS.eq(Nube.view, "palabras"):
		return true
	if c == "Escape" and not JS.eq(view, "inicio"):
		Sonido.play("uiAtras")
		Portada.show()
		return true
	if D != null:
		JS.v(Navegacion.go, JS.lista(D))
		return true
	return false

# Lo que se mueve en la portada: rayos, polvo a ras de suelo, el poste, su trapo y el cartel
static func fx(g = null, w = null, h = null, dt = null):
	var t = Juego.time
	var calm = VFX.calm
	Covers.air(g, w, h, t, dt)
	if w < 620:
		return
	var x = floori(max(w * 0.82, w - 250) + 0.5)
	var top = floori(h * 0.5 - 134 + 0.5)
	if not post:
		var _d = MArtPixel.mkCanvas(40, 700)
		var c = _d[0]
		var q = _d[1]
		var r = MArtPixel.seeded(6)
		MArtPixel.R(q, 2, 0, 36, 700, MArtPalette.PAL.ink)
		MArtPixel.R(q, 5, 0, 30, 700, MArtPalette.PAL.wood[1])
		MArtPixel.R(q, 5, 0, 4, 700, MArtPalette.PAL.wood[2])
		for i in 90:
			MArtPixel.R(q, 6 + r.call() * 27, r.call() * 700, 1, 10 + r.call() * 46, MArtPalette.PAL.wood[0] if r.call() < 0.6 else MArtPalette.PAL.wood[2])
		Portada.post = c
	g.drawImage(post, x - 20, 0, 40, h, x - 20, 0, 40, h)
	MArtPixel.R(g, x - 23, top - 26, 46, 12, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 21, top - 24, 42, 8, MArtPalette.PAL.sand[1])
	for i2 in range(-20, 20, 5):
		MArtPixel.L(g, x + i2, top - 24, x + i2 + 4, top - 17, 1, MArtPalette.PAL.sand[0])
	var n = 13
	var k = 0.2 if calm else 1
	# el pañuelo atado al poste
	for _d2 in [[3, MArtPalette.PAL.ink], [0, MArtPalette.PAL.crimson[2]]]:
		var d = _d2[0]
		var col = _d2[1]
		var a = []
		var b = []
		for i3 in range(n + 1):
			var X = x + 18 + i3 * 8
			var Y = top - 20 + i3 * 1.5 + sin(t * 4.2 - i3 * 0.55) * i3 * 0.9 * k
			a.append_array([X, Y - d - (0 if i3 else 2)])
			JS.delante(b, [X, Y + 13 - i3 * 0.55 + d])
		var q2 = []
		for i4 in range(0, b.size(), 2):
			q2.append_array([b[i4], JS.at(b, i4 + 1)])
		MArtPixel.P(g, col, a + q2)
	if not JS.eq(view, "capitulos"):
		Poster.draw(g, x, top, dt, t)

