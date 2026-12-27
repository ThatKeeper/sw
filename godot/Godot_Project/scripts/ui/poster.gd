class_name Poster
extends RefCounted
## EL CARTEL DE LA PORTADA. Un papel clavado en un poste que cambia con lo que se tiene seleccionado en el menú.
# «Poster» en js/ui/cartel.js

static var W = 184
static var H = 244
static var cache = {}
static var cur = ""
static var old = ""
static var t = 1
static var ang = 0
static var vel = 0


static func _arranca():
	pass


static func sheet(tone = "#c8b287"):
	if tone == null:
		tone = "#c8b287"
	# papel con esquinas gastadas y clavo
	var _d = Poster
	var W2 = _d.W
	var H2 = _d.H
	var _d2 = MArtPixel.mkCanvas(W2, H2, true)
	var c = _d2[0]
	var g = _d2[1]
	var r = MArtPixel.seeded(tone.length() * 7 + 3)
	var edge = []
	for x in range(4, W2 - 4, 9):
		edge.append_array([x, 3 + r.call() * 3])
	for y in range(6, H2 - 6, 11):
		edge.append_array([W2 - 3 - r.call() * 3, y])
	for x2 in range(W2 - 5, 4, -9):
		edge.append_array([x2, H2 - 3 - r.call() * 4])
	for y2 in range(H2 - 8, 6, -11):
		edge.append_array([3 + r.call() * 3, y2])
	MArtPixel.P(g, MArtPalette.PAL.ink, JS.mapea(edge, func(v = null, i = null): return (v - 2 if v < H2 / 2.0 else v + 2) if i % 2 else v - 2 if v < W2 / 2.0 else v + 2))
	MArtPixel.P(g, tone, edge)
	for i2 in 620:
		var x3 = 6 + r.call() * (W2 - 14)
		var y3 = 6 + r.call() * (H2 - 12)
		var d = min(x3, y3, W2 - x3, H2 - y3)
		MArtPixel.R(g, x3, y3, 1 + r.call() * 3, 1, "#a98e60" if d < 20 and r.call() < 0.6 else "#bfa87b" if r.call() < 0.5 else "#d2bf96")
	MArtPixel.R(g, 5, H2 * 0.5, W2 - 10, 1, "#b59d70")
	MArtPixel.R(g, W2 * 0.5, 6, 1, H2 - 12, "#bba478")
	return [c, g]

static func rule(g = null, y = null, w = 150):
	if w == null:
		w = 150
	MArtPixel.R(g, (W - w) / 2.0, y, w, 2, "#2c1a13")
	MArtPixel.R(g, (W - w) / 2.0, y + 3, w, 1, "#2c1a13")

static func put(g = null, c = null, x = null, y = null, s = 1):
	if s == null:
		s = 1
	var w = c.width * s
	var h = c.height * s
	MArtPixel.R(g, x - 3, y - 3, w + 6, h + 6, "#2c1a13")
	MArtPixel.R(g, x - 2, y - 2, w + 4, h + 4, "#e2d5b1")
	g.drawImage(c, x, y, w, h)

static func make(k = null):
	var W2 = W
	var cx = W2 / 2.0
	var last = Portada.last()
	var I = "#2c1a13"
	var ty = func(g = null, t2 = null, y = null, size = null, o = null): return Materiales.type(g, t2, cx, y, JS.une([{"size": size, "max": W2 - 24}, JS.dic(o)]))
	var c = null
	var g2 = [null]
	if JS.eq(k, "go") and last != null:
		# la partida en curso
		var _d = Poster.sheet("#d2c096")
		c = _d[0]
		g2[0] = _d[1]
		var S = last.get("S")
		ty.call(g2[0], "El sexto hombre", 26, 20)
		Poster.rule(g2[0], 38)
		Poster.put(g2[0], Materiales.view(MRooms.ROOMS.get(JS.k(S.get("room"))), 144, 92), 20, 50)
		ty.call(g2[0], "Visto por última vez en", 160, 13, { font = "IM Fell English" })
		ty.call(g2[0], MRooms.ROOMS.get(JS.k(S.get("room"))).get("name"), 178, 17)
		Poster.rule(g2[0], 194, 110)
		ty.call(g2[0], JS.s(floori(JS.num(S.get("time")) / 3600.0)) + " h " + JS.s(floori(JS.num(S.get("time")) / 60.0) % 60) + " min fuera de la tumba", 209, 13, { font = "IM Fell English" })
		ty.call(g2[0], JS.s(Campana.percent(S)) + " % andado", 225, 13, { font = "IM Fell English" })
	elif JS.eq(k, "partidas"):
		var _d2 = Poster.sheet("#b89c6c")
		c = _d2[0]
		g2[0] = _d2[1]
		ty.call(g2[0], "Tres vidas a medias", 24, 17)
		var _l = [1, 2, 3]
		for i in _l.size():
			var n = _l[i]
			var S2 = Campana.read(n)
			var v = Materiales.view(MRooms.ROOMS.get(JS.k(S2.get("room"))), 96, 52) if S2 != null else Materiales.plate("persona", 96, 52)
			var x = JS.at([16, 66, 26], i)
			var y2 = 42 + i * 64
			Poster.put(g2[0], v, x, y2)
			MArtPixel.D(g2[0], x + 48, y2 - 1, 3, "#7f1420")
	elif JS.eq(k, "capitulos"):
		var _d3 = Poster.sheet()
		c = _d3[0]
		g2[0] = _d3[1]
		ty.call(g2[0], "En cinco actos", 26, 21)
		Poster.rule(g2[0], 42)
		for i2 in Acts.LIST.size():
			var _d4 = Acts.LIST[i2]
			var z = JS.at(_d4, 0)
			var name = JS.at(_d4, 1)
			var a = JS.at(_d4, 5)
			var ic = JS.at(_d4, 6)
			var y3 = 62 + i2 * 31
			var open = i2 < Acts.max_()
			g2[0].drawImage(Iconos.dame(ic if open else "candado", "tinta"), 18, y3 - 13, 24, 24)
			Materiales.type(g2[0], a, 50, y3 - 6, { size = 11, align = "left", font = "IM Fell English" })
			Materiales.type(g2[0], name if open else "Por contar", 50, y3 + 6, {"size": 13, "align": "left", "max": W2 - 62})
	elif JS.eq(k, "oleadas"):
		var _d5 = Poster.sheet("#cdb98d")
		c = _d5[0]
		g2[0] = _d5[1]
		ty.call(g2[0], "Función única", 24, 14, { font = "IM Fell English" })
		ty.call(g2[0], "LOS MUERTOS", 48, 26)
		Poster.rule(g2[0], 66)
		g2[0].drawImage(Iconos.dame("campana", "sangre"), cx - 36, 74, 72, 72)
		ty.call(g2[0], "se levantarán", 160, 18)
		ty.call(g2[0], "cuantas veces haga falta", 180, 14, { font = "IM Fell English" })
		Poster.rule(g2[0], 196, 90)
		ty.call(g2[0], "Mejor noche: oleada " + JS.s(Juego.best) if Juego.best else "Nadie ha aguantado aún", 214, 14, { font = "IM Fell English" })
	elif JS.eq(k, "opts"):
		var _d6 = Poster.sheet("#c4b48e")
		c = _d6[0]
		g2[0] = _d6[1]
		ty.call(g2[0], "Piezas y ajustes", 24, 18)
		Poster.rule(g2[0], 40)
		var _f_G0 = func(x2 = null, y4 = null, r = null, n2 = null, a2 = null):
			for i3 in n2:
				var q = a2 + i3 * MArtPixel.TAU_ / n2
				MArtPixel.D(g2[0], x2 + cos(q) * r, y4 + sin(q) * r, 5, I)
			MArtPixel.D(g2[0], x2, y4, r, I)
			MArtPixel.D(g2[0], x2, y4, r - 4, "#c4b48e")
			for i4 in 5:
				var q2 = a2 + i4 * MArtPixel.TAU_ / 5.0
				MArtPixel.L(g2[0], x2, y4, x2 + cos(q2) * (r - 3), y4 + sin(q2) * (r - 3), 4, I)
			MArtPixel.D(g2[0], x2, y4, 7, I)
			MArtPixel.D(g2[0], x2, y4, 3, "#c4b48e")
		var G0 = _f_G0
		G0.call(72, 104, 40, 14, 0)
		G0.call(130, 154, 25, 9, 0.2)
		G0.call(62, 178, 20, 7, 0.1)
		MArtPixel.L(g2[0], 16, 218, 168, 218, 1, I)
		for i5 in 20:
			MArtPixel.R(g2[0], 16 + i5 * 8, 218 - (4 if i5 % 5 else 8), 1, 4 if i5 % 5 else 8, I)
	elif JS.eq(k, "creditos"):
		var _d7 = Poster.sheet("#d6c8a2")
		c = _d7[0]
		g2[0] = _d7[1]
		ty.call(g2[0], "Deadwood Gospel", 26, 21)
		MArtPixel.R(g2[0], 14, 40, W2 - 28, 1, I)
		ty.call(g2[0], "Última Agua, 1877", 50, 13, { font = "IM Fell English" })
		MArtPixel.R(g2[0], 14, 58, W2 - 28, 1, I)
		var r2 = MArtPixel.seeded(8)
		Poster.put(g2[0], Materiales.view(MRooms.ROOMS.get("ultima"), 72, 58), 18, 70)
		for _d8 in [[100, 68, 68, 13], [16, 140, 72, 17], [100, 140, 68, 17]]:
			var x3 = _d8[0]
			var y5 = _d8[1]
			var w = _d8[2]
			var n3 = _d8[3]
			for i6 in n3:
				var q3 = x3
				while q3 < x3 + w - 8:
					var v2 = 4 + r2.call() * 12
					MArtPixel.R(g2[0], q3, y5 + i6 * 5, min(v2, x3 + w - q3), 2, "#6d5a42" if i6 % 6 else I)
					q3 += v2 + 3
		MArtPixel.R(g2[0], 94, 68, 1, 158, "#8a7550")
	elif JS.eq(k, "salir"):
		var _d9 = Poster.sheet("#b7a075")
		c = _d9[0]
		g2[0] = _d9[1]
		ty.call(g2[0], "Tu tumba", 28, 24)
		ty.call(g2[0], "sigue abierta", 50, 18)
		Poster.rule(g2[0], 68)
		for i7 in 6:
			var x4 = 22 + i7 % 3 * 50
			var y6 = 88 + int(i7 / 3.0) * 62
			MArtPixel.P(g2[0], I, [x4, y6 + 42, x4, y6 + 12, x4 + 8, y6, x4 + 26, y6, x4 + 34, y6 + 12, x4 + 34, y6 + 42])
			if i7 < 5:
				MArtPixel.P(g2[0], "#8a7550", [x4 + 3, y6 + 40, x4 + 3, y6 + 13, x4 + 9, y6 + 3, x4 + 25, y6 + 3, x4 + 31, y6 + 13, x4 + 31, y6 + 40])
				MArtPixel.R(g2[0], x4 + 9, y6 + 16, 16, 2, I)
				MArtPixel.R(g2[0], x4 + 12, y6 + 22, 10, 2, I)
			else:
				MArtPixel.R(g2[0], x4 + 3, y6 + 36, 28, 5, "#4d3120")
		ty.call(g2[0], "Por si quieres volver", 224, 14, { font = "IM Fell English" })
	elif JS.eq(k, "registro"):
		var _d10 = Poster.sheet("#d8c9a0")
		c = _d10[0]
		g2[0] = _d10[1]
		ty.call(g2[0], "Seis Tumbas", 26, 20)
		ty.call(g2[0], "Altas y bajas", 45, 14, { font = "IM Fell English" })
		Poster.rule(g2[0], 58)
		var N = ["Nela", "A. Cuervo", "T. Ruelas", "N. Luna", "E. Prieto", Nube.name if Nube.name else ""]
		for i8 in N.size():
			var n4 = N[i8]
			var y7 = 80 + i8 * 24
			MArtPixel.R(g2[0], 18, y7 + 9, W2 - 36, 1, "#8a7550")
			Materiales.type(g2[0], JS.s(i8 + 1), 22, y7, { size = 13, align = "left" })
			if n4:
				Materiales.type(g2[0], n4, 42, y7, {"size": 14, "align": "left", "font": "IM Fell English", "max": 118})
		g2[0].drawImage(Iconos.dame("pluma", "tinta"), 138 if Nube.name else 58, 188, 24, 24)
	else:
		# se busca: la cara la han rascado
		var _d11 = Poster.sheet()
		c = _d11[0]
		g2[0] = _d11[1]
		ty.call(g2[0], "SE BUSCA", 35, 34, {"max": 150})
		Poster.rule(g2[0], 54)
		var p = Materiales.portrait("me")
		var r3 = MArtPixel.seeded(44)
		Poster.put(g2[0], p, 44, 66, 2)
		for i9 in 34:
			var x5 = 66 + r3.call() * 48
			var y8 = 96 + r3.call() * 30
			MArtPixel.L(g2[0], x5, y8, x5 + 14 + r3.call() * 14, y8 - 9 - r3.call() * 10, 1 + int(r3.call() < 0.4), "#c8b287" if r3.call() < 0.5 else "#e2d5b1")
		ty.call(g2[0], "Vivo o muerto", 182, 20)
		ty.call(g2[0], "Sin nombre. Marca de soga", 201, 13, { font = "IM Fell English" })
		ty.call(g2[0], "Razón: sheriff Barragán", 218, 13, { font = "IM Fell English" })
	MArtPixel.D(g2[0], cx, 11, 4, MArtPalette.PAL.ink)
	MArtPixel.D(g2[0], cx, 10, 3, "#8f8b8c")
	MArtPixel.R(g2[0], cx - 1, 8, 2, 1, "#fff")
	return c

static func pon(k = null):
	if JS.eq(k, cur):
		return
	Poster.old = cur
	Poster.cur = k
	Poster.t = 0
	Poster.vel += 0 if VFX.calm else 0.5

static func forget():
	Poster.cache = {}

static func draw(g = null, x = null, y = null, dt = null, time = null):
	if not cur:
		return
	Poster.t = min(1, t + dt / (0.01 if VFX.calm else 0.28))
	Poster.vel += (-ang * 26 - vel * 2.6) * dt
	Poster.ang += vel * dt
	var a = 0 if VFX.calm else ang * 0.35 + sin(time * 0.8) * 0.012
	var _f_get = func(k = null):
		var _t = cache.get(JS.k(k))
		if not _t:
			cache[JS.k(k)] = Poster.make(k)
			_t = cache.get(JS.k(k))
		return _t
	var get = _f_get
	var _f_hang = func(c = null, dy = null):
		for j in range(0, c.height, 2):
			g.drawImage(c, 0, j, c.width, 2, floori(x - c.width / 2.0 + a * j + 0.5), floori(y + j + dy + 0.5), c.width, 2)
	var hang = _f_hang
	var e = t * t
	if t < 1 and old:
		hang.call(get.call(cur), 0)
		hang.call(get.call(old), e * 420)
	else:
		hang.call(get.call(cur), 0)

