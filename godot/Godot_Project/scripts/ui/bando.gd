class_name Bando
extends RefCounted
## LA BANDOLERA. Las cuatro armas cuelgan de una correa de cuero con sus balas; la que se mira se descuelga un poco.
## Debajo, la alforja con lo demás. Al lado, una etiqueta atada con lo que sabe hacer cada arma.
# «Bando» en js/ui/bandolera.js

static var W = 360
static var H = 232
# centro y giro de cada funda
static var AT
static var base
static var cv


static func _arranca():
	AT = { revolver = [112, 32, -0.1], recortada = [134, 88, 0.06], carabina = [156, 144, -0.05], fusil = [176, 200, 0.05] }


# Correa: baja en diagonal, con pespunte, hebilla y cartucheras entre funda y funda
static func mid(y = null):
	return 88 + y * 0.42 + sin(y * 0.018) * 10

static func strap():
	if base:
		return base
	var _d = Bando
	var W2 = _d.W
	var H2 = _d.H
	var _d2 = MArtPixel.mkCanvas(W2, H2, true)
	var c = _d2[0]
	var g = _d2[1]
	var r = MArtPixel.seeded(41)
	var I = MArtPalette.PAL.ink
	var half = 31
	for y in H2:
		var x = Bando.mid(y)
		MArtPixel.R(g, x - half - 2, y, half * 2 + 6, 1, I)
		MArtPixel.R(g, x - half, y, half * 2, 1, "#5b3520")
		MArtPixel.R(g, x - half, y, 3, 1, "#7a4a2c")
		MArtPixel.R(g, x + half - 5, y, 5, 1, "#40241a")
		if y % 6 < 4:
			MArtPixel.R(g, x - half + 6, y, 1, 1, "#c79a5e")
			MArtPixel.R(g, x + half - 9, y, 1, 1, "#a87c48")
	for i in 420:
		var y2 = r.call() * H2
		var x2 = Bando.mid(y2) - half + 4 + r.call() * (half * 2 - 12)
		MArtPixel.R(g, x2, y2, 1 + r.call() * 4, 1, "#4d2c1c" if r.call() < 0.5 else "#6a3f27")
	for i2 in 9:
		var y3 = r.call() * H2
		var x3 = Bando.mid(y3) - 20 + r.call() * 34
		MArtPixel.L(g, x3, y3, x3 + 6 + r.call() * 9, y3 + 3 - r.call() * 6, 1, "#3a2016")
	var by = 6
	var bx = Bando.mid(by)
	MArtPixel.O(g, bx, by + 2, 25, I, 0, MArtPixel.TAU_, 9)
	MArtPixel.O(g, bx, by + 2, 25, "#b98a3e", 0, MArtPixel.TAU_, 5)
	MArtPixel.O(g, bx - 1, by + 1, 26, "#e8c678", 3.4, 5.2, 2)
	Bando.base = c
	return c

# Cartuchos en sus trabillas: tantos como lleva el arma cargados, y los demás huecos
static func shells(g = null, k = null, own = null, x = null, y = null):
	var n = own.cap
	var st = {
		revolver = [5, 13, "#c08a3e", "#e6d3a4"], recortada = [8, 17, "#9c2430", "#d9b25c"], carabina = [4, 14, "#c79243", "#b9bec4"],
		fusil = [6, 19, "#b87f37", "#8d9298"],
	 }.get(k)
	var step = JS.mas(JS.at(st, 0), 3)
	for i in n:
		var q = JS.at(own.ch, i)
		var X = floori(x + (i - (n - 1) / 2.0) * JS.num(step) + 0.5)
		var Y = floori(y - X * 0.02 + x * 0.02 + 0.5)
		MArtPixel.R(g, X - JS.num(JS.at(st, 0)) / 2.0 - 1, Y - 6, JS.mas(JS.at(st, 0), 2), JS.at(st, 1), MArtPalette.PAL.ink)
		if q == MRevolver.EMPTY:
			MArtPixel.R(g, X - JS.num(JS.at(st, 0)) / 2.0, Y - 5, JS.at(st, 0), JS.num(JS.at(st, 1)) - 2, "#23130d")
		else:
			MArtPixel.R(g, X - JS.num(JS.at(st, 0)) / 2.0, Y - 5, JS.at(st, 0), JS.num(JS.at(st, 1)) - 2, "#6b5330" if q == MRevolver.SPENT else JS.at(st, 2))
			MArtPixel.R(g, X - JS.num(JS.at(st, 0)) / 2.0, Y - 5, 1, JS.num(JS.at(st, 1)) - 2, "#f2dca0")
			MArtPixel.R(g, X - JS.num(JS.at(st, 0)) / 2.0, JS.num(JS.mas(Y, JS.at(st, 1))) - 11, JS.at(st, 0), 4, "#fff0b4" if q == MRevolver.FINE else "#23130d" if q == MRevolver.SPENT else JS.at(st, 3))
		MArtPixel.R(g, X - JS.num(JS.at(st, 0)) / 2.0 - 1, Y - 1, JS.mas(JS.at(st, 0), 2), 4, "#7a4a2c")
		MArtPixel.R(g, X - JS.num(JS.at(st, 0)) / 2.0 - 1, Y + 2, JS.mas(JS.at(st, 0), 2), 1, "#40241a")

static func draw(c = null, sel = null):
	var g = c.getContext("2d")
	var p = Juego.player
	var _d = Bando
	var W2 = _d.W
	var H2 = _d.H
	g.clearRect(0, 0, W2, H2)
	g.drawImage(Bando.strap(), 0, 0)
	for k in MConfig.WEAPON_ORDER:
		var own = p.guns.get(k)
		var _d2 = AT.get(k)
		var x0 = JS.at(_d2, 0)
		var y = JS.at(_d2, 1)
		var a = JS.at(_d2, 2)
		var on = JS.eq(sel, k)
		var x = x0 + (14 if on else 0)
		if not own:
			for d in [-26, 26]:
				MArtPixel.R(g, x0 + d - 5, y - 13, 10, 26, MArtPalette.PAL.ink)
				MArtPixel.R(g, x0 + d - 4, y - 12, 8, 24, "#3a2016")
			continue
		var _d3 = MArtPixel.mkCanvas(130, 60, true)
		var q = _d3[0]
		var h = _d3[1]
		Wheel.gun(h, k, own, 65, 32, false)
		var s = 2 if k == "revolver" or k == "recortada" else 1.5
		g.save()
		g.imageSmoothingEnabled = false
		g.translate(x, y)
		g.rotate(a + (-0.05 if on else 0))
		g.globalAlpha = 0.45
		g.globalCompositeOperation = "source-over"
		var _d4 = MArtPixel.mkCanvas(130, 60, true)
		var sh = _d4[0]
		var sg = _d4[1]
		sg.drawImage(q, 0, 0)
		sg.globalCompositeOperation = "source-in"
		MArtPixel.R(sg, 0, 0, 130, 60, "#0b0608")
		g.drawImage(sh, -65 * s + 4, -32 * s + (10 if on else 5), 130 * s, 60 * s)
		g.globalAlpha = 1
		g.drawImage(q, -65 * s, -32 * s, 130 * s, 60 * s)
		g.restore()
		if not on:
			var d2 = 8 if k == "revolver" else 0
			MArtPixel.P(g, MArtPalette.PAL.ink, [x + d2 - 8, y - 17, x + d2 + 7, y - 17, x + d2 + 9, y + 17, x + d2 - 6, y + 17])
			MArtPixel.P(g, "#70432a", [x + d2 - 6, y - 16, x + d2 + 5, y - 16, x + d2 + 7, y + 16, x + d2 - 4, y + 16])
			MArtPixel.R(g, x + d2 - 4, y - 14, 1, 26, "#c79a5e")
			MArtPixel.D(g, x + d2 + 1, y + 9, 3, MArtPalette.PAL.ink)
			MArtPixel.D(g, x + d2 + 1, y + 9, 2, "#d9b25c")
	for k2 in MConfig.WEAPON_ORDER:
		var own2 = p.guns.get(k2)
		var _d5 = AT.get(k2)
		var y2 = JS.at(_d5, 1)
		var gy = y2 + 29
		if own2 and gy < H2 - 12:
			Bando.shells(g, k2, own2, Bando.mid(gy) - 2, gy - 3)

# La pieza que ve el jugador: el lienzo con un botón invisible encima de cada funda
static func view():
	var c = Dom.createElement("canvas")
	c.width = W
	c.height = H
	c.className = "pix"
	var box = MUiKit.el("div", "bando", c)
	Bando.cv = c
	Bando.draw(c)
	return box

static func rows():
	var box = Bando.view()
	var _f_el = func(k = null):
		var own = Juego.player.guns.get(k)
		var _d = AT.get(k)
		var x = JS.at(_d, 0)
		var y = JS.at(_d, 1)
		return {
			id = "w:" + k, label = MConfig.WEAPON.get(k).get("name") if own else "Hueco vacío", sub = JS.s(own.loaded) + " de " + JS.s(own.cap) if own else "",
			gun = k, own = own, into = box, cls = "hang" + (" held" if own and Juego.player.gun == own else ""),
			css = "top:" + JS.s(float(y - 30) / H * 100) + "%;height:" + JS.s(60.0 / H * 100) + "%",
		 }
	return [{ el = box }] + MConfig.WEAPON_ORDER.map(_f_el)

# Lo que hay en las recámaras, dibujado como es el arma
static func chamber(own = null):
	var k = JS.g(own, "kind")
	var _d = MArtPixel.mkCanvas(150, 58, true)
	var c = _d[0]
	var g = _d[1]
	var I = MArtPalette.PAL.ink
	var S = MArtPalette.PAL.steel
	var col = func(q = null): return {str(MRevolver.EMPTY): "#0b0608", str(MRevolver.LIVE): "#c08a3e", str(MRevolver.SPENT): "#5a3b27", str(MRevolver.FINE): "#ffe9a8"}.get(str(q))
	if JS.eq(k, "revolver"):
		MArtPixel.D(g, 30, 29, 27, I)
		MArtPixel.D(g, 30, 29, 25, S[2])
		MArtPixel.D(g, 31, 28, 21, S[3])
		var _f = func(q = null, i = null):
			var a = i * MArtPixel.TAU_ / 6.0 - PI / 2.0
			var x = 30 + cos(a) * 15
			var y = 29 + sin(a) * 15
			MArtPixel.D(g, x, y, 6.5, I)
			MArtPixel.D(g, x, y, 5, col.call(q))
			if q != MRevolver.EMPTY:
				MArtPixel.D(g, x, y, 2, "#23130d" if q == MRevolver.SPENT else "#f6e4b0")
		JS.metodo(JS.g(own, "ch"), "forEach", [_f])
		MArtPixel.D(g, 30, 29, 4, I)
		MArtPixel.D(g, 30, 29, 2, S[4])
	elif JS.eq(k, "recortada"):
		var _f2 = func(q2 = null, i2 = null):
			var x2 = 20 + i2 * 34
			MArtPixel.D(g, x2, 29, 17, I)
			MArtPixel.D(g, x2, 29, 15, S[2])
			MArtPixel.D(g, x2, 29, 11, I)
			MArtPixel.D(g, x2, 29, 9, "#9c2430" if q2 == MRevolver.LIVE else col.call(q2))
			if q2 != MRevolver.EMPTY:
				MArtPixel.D(g, x2, 29, 4, "#23130d" if q2 == MRevolver.SPENT else "#d9b25c")
		JS.metodo(JS.g(own, "ch"), "forEach", [_f2])
	else:
		var n = JS.g(own, "cap")
		var w = 20 if JS.eq(k, "fusil") else 9
		MArtPixel.R(g, 2, 18, JS.num(n) * (w + 2) + 6, 22, I)
		MArtPixel.R(g, 4, 20, JS.num(n) * (w + 2) + 2, 18, S[1])
		var _f3 = func(q3 = null, i3 = null):
			var x3 = 6 + i3 * (w + 2)
			MArtPixel.R(g, x3, 23, w, 12, I)
			if q3 != MRevolver.EMPTY:
				MArtPixel.R(g, x3 + 1, 24, w - 2, 10, col.call(q3))
				MArtPixel.R(g, x3 + w - ceili(w / 3.0), 24, ceili(w / 3.0) - 1, 10, "#23130d" if q3 == MRevolver.SPENT else "#b9bec4")
		JS.metodo(JS.g(own, "ch"), "forEach", [_f3])
	c.className = "pix drum"
	c.setAttribute("role", "img")
	c.setAttribute("aria-label", JS.s(JS.g(own, "loaded")) + " balas cargadas")
	return c

# La etiqueta del arma
static func card(_p = null):
	var k = JS.g(_p, "gun")
	var own = JS.g(_p, "own")
	if cv:
		Bando.draw(cv, k)
	if not JS.t(own):
		return [
			MUiKit.el("p", "kind", "Arma"), MUiKit.el("h3", "", "Hueco vacío"),
			MUiKit.el("p", "ctx", "Una funda corta y ancha. Lo que iba aquí hacía mucho ruido." if JS.eq(k, "recortada") else "La correa está hecha para algo más largo que un revólver."),
		]
	var w = MConfig.WEAPON.get(JS.k(k))
	var S = Campana.S
	var p = Juego.player
	var bar = func(n = null, v = null, m = null): return MUiKit.el("div", "bar", MUiKit.el("span", "", n), Kit.meter(v, m), MUiKit.el("b", "", JS.s(v)))
	var _f_mods = func(_p2 = null):
		var m = JS.at(_p2, 1)
		return JS.eq(m.get("gun"), k)
	var mods = JS.entradas(MDataMejoras.MODS).filter(_f_mods)
	var alt = Campana.has_("a_" + JS.s(k))
	var A = MDataMejoras.ITEMS.get("a_" + JS.s(k))
	var _f = func(_p3 = null):
		var id = JS.at(_p3, 0)
		var m2 = JS.at(_p3, 1)
		return MUiKit.el("li", "on" if S.get("mods").has(id) else "", Iconos.el("pieza", "bronce" if S.get("mods").has(id) else "gris"), MUiKit.el("span", "", MUiKit.el("b", "", m2.get("name")), m2.get("txt") if S.get("mods").has(id) else "Sin montar"))
	var _t = not JS.eq(p.gun, own)
	if not JS.eq(p.gun, own):
		var _f2 = func(_x = null):
			p.draw(k)
			Menus.sel = "w:" + JS.s(k)
			Sonido.play("uiHebilla")
			Menus.render(true)
		_t = Kit.btn("main", "Empuñar", _f2, { icon = "mano", snd = "" })
	return [
		MUiKit.el("div", "tagtop", MUiKit.el("div", "", MUiKit.el("p", "kind", "En la mano" if JS.eq(p.gun, own) else "En la correa"), MUiKit.el("h3", "", w.get("name"))), Bando.chamber(own)),
		MUiKit.el("p", "ctx", Books.gunTxt(k)),
		MUiKit.el("div", "trick" + (" on" if alt else ""), Iconos.el("tambor" if alt else "candado", "bronce" if alt else "gris"), MUiKit.el("p", "", MUiKit.el("b", "", A.get("name") if alt else "Una maña por aprender"), Teclas.text(A.get("txt")) if alt else "Quien usó antes un arma como ésta sabía algo más. Lo dejaría apuntado en algún sitio.")),
		MUiKit.el("div", "bars", bar.call("Daño por posta" if w.get("pellets", NAN) > 1 else "Daño", w.get("live"), 80), bar.call("Bala fina", w.get("fine"), 80), bar.call("Capacidad", JS.g(own, "cap"), 12), bar.call("Alcance", floori(w.get("range", NAN) / 16.0 + 0.5), 75)),
		MUiKit.el("h5", "", "Trabajo de armero"), JS.v(MUiKit.el, ["ul", "mods"] + mods.map(_f)), MUiKit.el("div", "acts", _t),
	]

