class_name Fogata
extends RefCounted
## EL DESCANSO. No es un panel: el mundo sigue detrás y, delante, lo que se deja en el suelo al sentarse. Cada objeto es una acción.
## Mandan las seis velas, como en toda la partida; el fuego pequeño es solo para calentarse las manos.
# «Fogata» en js/ui/fogata.js

static var on = false
static var t = 0
static var W = 480
static var H = 270
static var sparks = []
static var hot = ""
static var SPOTS
static var c
static var g
static var ground


static func _arranca():
	SPOTS = [
		["almas", "Escuchar a las almas", "Aprende habilidades con lo que te han dejado los muertos", -92, 168, 64, 58],
		["viaje", "Viajar", "Ve a cualquier otra vela que hayas encendido", 104, 180, 58, 42],
		["equipo", "Revisar la alforja", "Armas, útiles y bolsa", -172, 204, 74, 48],
		["diario", "Leer el cuaderno", "Lo que has visto y lo que sospechas", -86, 240, 56, 28],
		["papeles", "Ordenar los expedientes", "Papeles, caras y casos abiertos", 84, 240, 58, 28],
		["mapa", "Mirar el mapa", "Dónde has estado y qué queda", 174, 216, 74, 34],
	]


static func view():
	Fogata.on = true
	Fogata.fit()
	var c2 = Dom.createElement("canvas")
	c2.id = "fogata"
	c2.setAttribute("aria-hidden", "true")
	c2.width = W
	c2.height = H
	Fogata.c = c2
	Fogata.g = c2.getContext("2d")
	g.imageSmoothingEnabled = false
	var S = Campana.S
	var tag = MUiKit.el("div", "tagline")
	var _f_say = func(q = null):
		Fogata.hot = JS.at(q, 0) if q != null else ""
		JS.v(tag.replaceChildren, ([MUiKit.el("b", "", JS.at(q, 1)), MUiKit.el("span", "", JS.at(q, 2))] if q != null else []).duplicate())
	var say = _f_say
	var _f_pads = func(q2 = null, i = null):
		var n = Chron.count(JS.at(q2, 0))
		var b = MUiKit.el("button", "spot", MUiKit.el("span", "lbl", JS.at(q2, 1)), MUiKit.el("b", "badge", JS.s(n)) if n else null)
		b.dataset.snd = "uiOk"
		b.dataset.id = JS.at(q2, 0)
		b.style.left = JS.s((W / 2.0 + Fogata.dx(JS.at(q2, 3)) - JS.num(JS.at(q2, 5)) / 2.0) / W * 100) + "%"
		b.style.top = JS.s((JS.num(JS.at(q2, 4)) - JS.num(JS.at(q2, 6)) / 2.0) / H * 100) + "%"
		b.style.width = JS.s(float(JS.num(JS.at(q2, 5))) / W * 100) + "%"
		b.style.height = JS.s(float(JS.num(JS.at(q2, 6))) / H * 100) + "%"
		b.onclick = func(): return Menus.open(JS.at(q2, 0))
		b.onfocus = func(): return say.call(q2)
		b.onmouseenter = func(): return b.focus({ preventScroll = true })
		if not i:
			b.dataset.first = 1
		return b
	var pads = JS.mapea(SPOTS, _f_pads)
	var _f = func():
		if JS.eq(Menus.tab, "rest"):
			Fogata.hot = "salir"
			tag.replaceChildren(MUiKit.el("b", "", "Levantarse"), MUiKit.el("span", "", "Los muertos ya se han vuelto a levantar"))
	var _o = Dom.id("menuBack")
	_o.onfocus = _f
	var F = Campana.S.get("flags")
	var _f_more = func(q3 = null):
		var b2 = Kit.btn("side", q3[1], func(_x = null): return Menus.open(q3[0]), { icon = q3[2], tone = q3[3] })
		b2.dataset.id = q3[0]
		return b2
	var more = [
		["velada", "La velada", "petaca", "bronce", true], ["revancha", "La revancha", "calavera", "rojo", Rematch.list().size() > 0],
		["caras", "Salas de maña", "bota", "bronce", true], ["espera", "Dormir un rato", "vela", "violeta", true],
		["muescas", "Las muescas", "cartucho", "hueso", true], ["votos", "Los votos", "sello", "rojo", Otra.on],
		["otra", "Otra vuelta", "atras", "violeta", not not F.get("f_final") != null],
	].filter(func(q3 = null): return q3[4] and not Campana.one("prologo")).map(_f_more)
	Fogata.draw(0)
	return [
		JS.v(MUiKit.el, ["div", "camp", c2] + pads), JS.v(MUiKit.el, ["nav", "restmore"] + more) if more.size() else null,
		MUiKit.el("div", "restinfo", MUiKit.el("p", "saved", Iconos.el("vela", "bronce"), "Partida guardada"), Kit.stat("herradura", "rojo", "Heridas cerradas"), Kit.stat("petaca", "bronce", JS.s(S.get("flasks")) + " " + ("trago" if S.get("flasks") == 1 else "tragos")), Kit.stat("tambor", "acero", "Armas cargadas"), Kit.stat("alma", "violeta", JS.s(S.get("souls")) + " almas")),
		tag,
	]

static func dx(x = null):
	return JS.num(x) * min(1, (W - 40) / 420.0)

static func fit():
	var a = Dom.innerWidth / Dom.innerHeight
	Fogata.H = 270
	Fogata.W = floori(MWorld.clamp(270 * a, 300, 900) + 0.5)

static func resize():
	if on and JS.eq(Menus.tab, "rest"):
		Menus.render(true)

static func glow(k = null):
	return 1 if JS.eq(hot, k) else 0

static func still(g2 = null, W2 = null):
	# el suelo y los trastos, una sola vez por tamaño
	var cx = W2 / 2.0
	var r = MArtPixel.seeded(21)
	var H2 = H
	var ink = MArtPalette.PAL.ink
	var B = MArtPalette.PAL.wood
	for x in W2:
		var y = 150 + sin(x * 0.021) * 6 + sin(x * 0.07) * 2 + abs(x - cx) * -0.03
		MArtPixel.R(g2, x, y, 1, H2 - y, "#1a100c")
		MArtPixel.R(g2, x, y, 1, 2, "#3a2418")
	for i in 520:
		var x2 = r.call() * W2
		var y2 = 160 + r.call() * 110
		var d = JS.hypot(x2 - cx, (y2 - 200) * 1.8)
		MArtPixel.R(g2, x2, y2, 2 + r.call() * 7, 1, ("#5a3620" if r.call() < 0.5 else "#472a1a") if d < 90 else "#2e1c14" if d < 170 else "#21140f")
	for i2 in 26:
		var x3 = r.call() * W2
		var y3 = 166 + r.call() * 100
		MArtPixel.P(g2, ink, [x3 - 5, y3 + 3, x3 - 3, y3 - 3, x3 + 4, y3 - 3, x3 + 6, y3 + 3])
		MArtPixel.R(g2, x3 - 2, y3 - 2, 5, 1, "#4d3120")
	# piedras del fuego y troncos
	for i3 in 11:
		var a = i3 * MArtPixel.TAU_ / 11.0
		var x4 = cx + cos(a) * 31
		var y4 = 214 + sin(a) * 9
		MArtPixel.D(g2, x4, y4, 6, ink)
		MArtPixel.D(g2, x4, y4 - 1, 5, "#5b4a42" if i3 % 2 else "#4a3b35")
		MArtPixel.R(g2, x4 - 3, y4 - 4, 4, 1, "#a0785a")
	MArtPixel.L(g2, cx - 20, 215, cx + 16, 205, 7, ink)
	MArtPixel.L(g2, cx - 19, 214, cx + 15, 204, 4, B[2])
	MArtPixel.L(g2, cx + 20, 215, cx - 14, 204, 7, ink)
	MArtPixel.L(g2, cx + 19, 214, cx - 13, 203, 4, B[3])

static func things(g2 = null, W2 = null):
	var cx = W2 / 2.0
	var at = func(i = null): return cx + Fogata.dx(JS.at(JS.at(SPOTS, i), 3))
	var H2 = MArtPalette.PAL.bone
	var S = MArtPalette.PAL.steel
	var lift = func(k = null): return Fogata.glow(k) * 3
	var x = at.call(0)
	var y = 192 - lift.call("almas")
	MArtPixel.R(g2, x - 26, y - 6, 52, 9, MArtPalette.PAL.ink)
	MArtPixel.R(g2, x - 24, y - 5, 48, 6, S[2])
	MArtPixel.R(g2, x - 24, y - 5, 48, 1, S[4])
	var _l = [14, 22, 17, 28, 19, 11]
	for i2 in _l.size():
		var h = _l[i2]
		var a = x - 21 + i2 * 8
		MArtPixel.R(g2, a - 1, y - 6 - h, 7, h, MArtPalette.PAL.ink)
		MArtPixel.R(g2, a, y - 5 - h, 5, h, H2[2])
		MArtPixel.R(g2, a, y - 5 - h, 2, h, H2[4])
		var f = sin(t * 7 + i2 * 1.7) * 1.2
		var big = Fogata.glow("almas") * 2
		MArtPixel.P(g2, MArtPalette.PAL.ember[2], [a, y - 6 - h, a + 2.5 + f, y - 14 - h - big, a + 5, y - 6 - h])
		MArtPixel.R(g2, a + 2, y - 10 - h, 1, 4, MArtPalette.PAL.ember[4])
	var x2 = at.call(1)
	var y2 = 194 - lift.call("viaje")
	var c2 = MArtPalette.PAL.ember[3] if Fogata.glow("viaje") else MArtPalette.PAL.sand[3]
	for i3 in 2:
		var a2 = x2 - 16 + i3 * 22
		MArtPixel.P(g2, MArtPalette.PAL.ink, [a2 - 9, y2 - 34, a2 + 7, y2 - 34, a2 + 6, y2 - 9, a2 + 18, y2 - 5, a2 + 18, y2 + 3, a2 - 9, y2 + 3])
		MArtPixel.P(g2, "#5a3524" if i3 else "#4a2a1c", [a2 - 7, y2 - 32, a2 + 5, y2 - 32, a2 + 4, y2 - 8, a2 + 16, y2 - 3, a2 + 16, y2, a2 - 7, y2])
		MArtPixel.R(g2, a2 - 7, y2 - 32, 12, 3, "#7a4a30")
		MArtPixel.R(g2, a2 - 7, y2, 23, 2, "#1b0f0d")
		MArtPixel.star(g2, c2, a2 - 9, y2 - 6, 2, 5, 6, 0)
	var x3 = at.call(2)
	var y3 = 222 - lift.call("equipo")
	MArtPixel.P(g2, MArtPalette.PAL.ink, [x3 - 36, y3 + 12, x3 - 38, y3 - 12, x3 - 26, y3 - 22, x3 + 26, y3 - 22, x3 + 38, y3 - 12, x3 + 36, y3 + 12])
	MArtPixel.P(g2, "#5a3524", [x3 - 34, y3 + 10, x3 - 35, y3 - 11, x3 - 25, y3 - 19, x3 + 25, y3 - 19, x3 + 35, y3 - 11, x3 + 34, y3 + 10])
	for s in [-1, 1]:
		MArtPixel.P(g2, "#6f4430", [x3 + s * 5, y3 - 18, x3 + s * 32, y3 - 14, x3 + s * 30, y3 - 1, x3 + s * 7, y3 - 1])
		MArtPixel.R(g2, x3 + s * 19 - 3, y3 - 4, 6, 8, MArtPalette.PAL.ink)
		MArtPixel.R(g2, x3 + s * 19 - 2, y3 - 3, 4, 6, MArtPalette.PAL.ember[4] if Fogata.glow("equipo") else MArtPalette.PAL.sand[3])
	MArtPixel.R(g2, x3 - 3, y3 - 20, 6, 30, "#3a2018")
	MArtPixel.L(g2, x3 - 10, y3 - 24, x3 + 34, y3 - 30, 4, MArtPalette.PAL.ink)
	MArtPixel.L(g2, x3 - 9, y3 - 24, x3 + 33, y3 - 30, 2, S[3])
	var x4 = at.call(3)
	var y4 = 238 - lift.call("diario")
	MArtPixel.P(g2, MArtPalette.PAL.ink, [x4 - 27, y4 + 8, x4 - 20, y4 - 11, x4 + 24, y4 - 11, x4 + 27, y4 + 8])
	MArtPixel.P(g2, "#6b2a22", [x4 - 25, y4 + 7, x4 - 19, y4 - 9, x4 + 22, y4 - 9, x4 + 25, y4 + 7])
	MArtPixel.P(g2, H2[3], [x4 - 21, y4 + 4, x4 - 17, y4 - 8, x4, y4 - 6, x4, y4 + 6])
	MArtPixel.P(g2, H2[2], [x4, y4 + 6, x4, y4 - 6, x4 + 19, y4 - 8, x4 + 22, y4 + 4])
	for i4 in 4:
		MArtPixel.R(g2, x4 - 15, y4 - 5 + i4 * 3, 11, 1, "#5a4030")
		MArtPixel.R(g2, x4 + 4, y4 - 5 + i4 * 3, 12, 1, "#5a4030")
	MArtPixel.L(g2, x4 + 14, y4 - 14, x4 + 24, y4 - 1, 2, MArtPalette.PAL.ink)
	var x5 = at.call(4)
	var y5 = 238 - lift.call("papeles")
	MArtPixel.P(g2, MArtPalette.PAL.ink, [x5 - 28, y5 + 8, x5 - 24, y5 - 12, x5 + 25, y5 - 10, x5 + 28, y5 + 9])
	MArtPixel.P(g2, H2[4], [x5 - 20, y5 + 3, x5 - 17, y5 - 14, x5 + 18, y5 - 12, x5 + 19, y5 + 4])
	MArtPixel.P(g2, "#a58a5b", [x5 - 26, y5 + 6, x5 - 22, y5 - 7, x5 + 23, y5 - 6, x5 + 26, y5 + 7])
	MArtPixel.R(g2, x5 - 8, y5 - 3, 18, 5, H2[3])
	MArtPixel.L(g2, x5 - 24, y5 + 1, x5 + 25, y5 + 2, 1, "#7f1420")
	MArtPixel.D(g2, x5 + 14, y5 + 3, 3, "#7f1420")
	var x6 = at.call(5)
	var y6 = 222 - lift.call("mapa")
	MArtPixel.P(g2, MArtPalette.PAL.ink, [x6 - 37, y6 + 12, x6 - 31, y6 - 12, x6 + 30, y6 - 14, x6 + 37, y6 + 11])
	MArtPixel.P(g2, "#cdb98d", [x6 - 34, y6 + 10, x6 - 29, y6 - 10, x6 + 28, y6 - 12, x6 + 34, y6 + 9])
	MArtPixel.L(g2, x6 - 6, y6 - 11, x6 - 8, y6 + 10, 1, "#a8926a")
	MArtPixel.L(g2, x6 + 12, y6 - 12, x6 + 15, y6 + 10, 1, "#a8926a")
	for _d in [[-22, 3], [-17, 0], [-12, 1], [-3, -3], [3, -4], [9, -2], [18, 1]]:
		var a3 = _d[0]
		var b = _d[1]
		MArtPixel.R(g2, x6 + a3, y6 + b, 3, 1, "#7f1420")
	MArtPixel.L(g2, x6 + 22, y6 + 1, x6 + 27, y6 + 5, 2, "#7f1420")
	MArtPixel.L(g2, x6 + 27, y6 + 1, x6 + 22, y6 + 5, 2, "#7f1420")
	MArtPixel.O(g2, x6 - 22, y6 - 5, 5, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 1)

static func draw(dt = null):
	var g2 = g
	var W2 = W
	var H2 = H
	var cx = W2 / 2.0
	Fogata.t += dt
	if not ground or ground.width != W2:
		var _d = MArtPixel.mkCanvas(W2, H2)
		var c2 = _d[0]
		var q = _d[1]
		Fogata.still(q, W2)
		Fogata.ground = c2
	g2.clearRect(0, 0, W2, H2)
	var calm = VFX.calm
	var t2 = t
	var fl = 0.5 + sin(t2 * 9) * 0.06 + sin(t2 * 23) * 0.04
	g2.drawImage(ground, 0, 0)
	g2.globalCompositeOperation = "lighter"
	for _d2 in [[128, 0.42], [80, 0.45], [48, 0.5]]:
		var r = _d2[0]
		var k = _d2[1]
		g2.globalAlpha = k * fl
		var c3 = Luz.disc(r, MArtPalette.PAL.ember[1])
		g2.drawImage(c3, cx - r, 206 - r)
	g2.globalAlpha = 0.22
	var v = Luz.disc(48, MArtPalette.PAL.ember[1])
	g2.drawImage(v, cx + Fogata.dx(-92) - 48, 122)
	g2.globalAlpha = 1
	g2.globalCompositeOperation = "source-over"
	for i in 9:
		var u = fmod(t2 * 0.16 + i / 9.0, 1)
		g2.globalAlpha = 0.34 * (1 - u)
		MArtPixel.D(g2, cx + sin(u * 5 + i * 2 + t2 * 0.4) * (6 + u * 26), 186 - u * 170, 4 + u * 12, "#5a4034" if u < 0.3 else "#3a2c28")
	g2.globalAlpha = 1
	Things.fire(g2, cx + 1, 214, t2)
	for i2 in 9:
		MArtPixel.R(g2, cx - 16 + i2 * 4, 209 + i2 % 3 * 2, 3, 2, JS.at(MArtPalette.PAL.ember, 1 + floori(t2 * 3 + i2 * 1.7) % 3))
	Fogata.things(g2, W2)
	if not calm and JS.azar() < dt * 9:
		sparks.append({ x = cx + MArtPixel.vrnd(-12, 12), y = 200, vx = MArtPixel.vrnd(-9, 9), t = 1.6 })
		if JS.azar() < 0.5:
			Sonido.play("crepita")
	for s in sparks:
		s.t = s.get("t") - dt
		s.y = s.get("y") - 52 * dt
		s.x = s.get("x") + (s.get("vx", NAN) + sin(s.get("t", NAN) * 6) * 14) * dt
		MArtPixel.R(g2, s.get("x"), s.get("y"), 1 + int(s.get("t", NAN) > 0.9), 1 + int(s.get("t", NAN) > 0.9), MArtPalette.PAL.ember[4] if s.get("t", NAN) > 0.8 else MArtPalette.PAL.ember[2])
	Fogata.sparks = sparks.filter(func(s2 = null): return s2.get("t", NAN) > 0)

