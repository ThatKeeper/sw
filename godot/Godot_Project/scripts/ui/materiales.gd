class_name Materiales
extends RefCounted
## MATERIALES. Papel, cuero, madera y chapa: texturas pequeñas horneadas al arrancar y servidas al CSS como variables.
## También imprime: texto a píxel duro, fotografías en sepia y grabados, para carteles, carpetas y cuadernos.
# «Materials» en js/ui/materiales.js

static var grain


static func _arranca():
	pass


static func tile(w = null, h = null, fn = null, seed_ = null):
	var _d = MArtPixel.mkCanvas(w, h)
	var c = _d[0]
	var g = _d[1]
	fn.call(g, MArtPixel.seeded(seed_), w, h)
	return "url(" + c.toDataURL() + ")"

static func boot():
	var S = Dom.documentElement.style
	var _f_grain = func(base = null, spots = null, n = null):
		var _f = func(g = null, r = null, w = null, h = null):
			MArtPixel.R(g, 0, 0, w, h, base)
			for i in n:
				MArtPixel.R(g, r.call() * w, r.call() * h, 1 + r.call() * 3, 1, JS.at(spots, int(r.call() * spots.size())))
		return _f
	var grain2 = _f_grain
	var _f = func(g = null, r = null, w = null, h = null):
		grain2.call("#cbb78c", ["#c4af83", "#d2bf96", "#bfa97c", "#d6c49d"], 900).call(g, r, w, h)
		for i in 9:
			MArtPixel.L(g, r.call() * w, r.call() * h, r.call() * w, r.call() * h, 1, "#c2ad80")
	S.setProperty("--m-papel", Materiales.tile(128, 128, _f, 3))
	S.setProperty("--m-marfil", Materiales.tile(128, 128, grain2.call("#dccda6", ["#d6c69d", "#e2d5b1", "#d1c096"], 700), 5))
	S.setProperty("--m-carpeta", Materiales.tile(128, 128, grain2.call("#a58a5b", ["#9d8254", "#ad9363", "#957a4d", "#b09768"], 1100), 7))
	var _f2 = func(g2 = null, r2 = null, w2 = null, h2 = null):
		MArtPixel.R(g2, 0, 0, w2, h2, "#33201a")
		for i2 in 700:
			var x = r2.call() * w2
			var y = r2.call() * h2
			MArtPixel.R(g2, x, y, 2, 1, "#2a1914")
			MArtPixel.R(g2, x + 1, y - 1, 1, 1, "#402a20")
	S.setProperty("--m-cuero", Materiales.tile(96, 96, _f2, 11))
	var _f3 = func(g2 = null, r2 = null, w2 = null, h2 = null):
		for y in 4:
			MArtPixel.R(g2, 0, y * 24, w2, 24, JS.at(["#2d1b14", "#2a1912", "#301d15", "#291811"], y))
			MArtPixel.R(g2, 0, y * 24, w2, 1, "#1b0f0d")
			MArtPixel.R(g2, 0, y * 24 + 1, w2, 1, "#3a251a")
			for i2 in 16:
				var x = r2.call() * w2
				MArtPixel.R(g2, x, y * 24 + 3 + r2.call() * 19, 12 + r2.call() * 40, 1, "#22140e" if r2.call() < 0.6 else "#38241a")
	S.setProperty("--m-madera", Materiales.tile(192, 96, _f3, 13))
	var _f4 = func(g2 = null, r2 = null, w2 = null, h2 = null):
		MArtPixel.R(g2, 0, 0, w2, h2, "#26262a")
		for i2 in 420:
			MArtPixel.R(g2, r2.call() * w2, r2.call() * h2, 3 + r2.call() * 10, 1, "#2b2b30" if r2.call() < 0.5 else "#212125")
		for i3 in 26:
			MArtPixel.R(g2, r2.call() * w2, r2.call() * h2, 1, 1, "#4a3324")
	S.setProperty("--m-chapa", Materiales.tile(96, 96, _f4, 17))
	var _f5 = func(g2 = null, r2 = null, w2 = null, h2 = null):
		for i2 in range(0, 8, 2):
			MArtPixel.R(g2, i2, i2, 1, 1, "#0006")
	S.setProperty("--m-raya", Materiales.tile(8, 8, _f5, 1))


# Texto de imprenta sin suavizar
static func type(g = null, txt = null, x = null, y = null, _p = null):
	if _p == null: _p = {}
	txt = Idioma.t(JS.s(txt))
	var s: int = int(_p.get("size", 16))
	var font: String = _p.get("font", "Rye")
	var align: String = _p.get("align", "center")
	var weight: String = JS.s(_p.get("weight", ""))
	var tope: float = _p.get("max", 999)
	var F := func(n: int) -> String: return weight + " " + str(n) + "px \"" + font + "\", \"IM Fell English\", serif"
	while Letras.ancho(Letras.lee(F.call(s)), txt) > tope and s > 6: s -= 1
	var w := ceili(Letras.ancho(Letras.lee(F.call(s)), txt)) + 6
	var h := ceili(s * 1.6)
	var c: El = Dom.createElement("canvas")
	c.width = w
	c.height = h
	var q: Lienzo = c.getContext("2d")
	q.font = F.call(s)
	q.textBaseline = "middle"
	q.fillText(txt, 3, h / 2.0)
	var d := q.img.get_data()
	var k := Color.html(_p.get("col", "#2c1a13"))
	for i in range(0, d.size(), 4):
		if d[i + 3] > 105:
			d[i] = k.r8
			d[i + 1] = k.g8
			d[i + 2] = k.b8
			d[i + 3] = 255
		else: d[i + 3] = 0
	q.pon(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d))
	g.drawImage(c, floori((x - w / 2.0 if align == "center" else x - w if align == "right" else x) + 0.5), floori(y - h / 2.0 + 0.5))
	return w


# Revelado: con doble clic (file://) el navegador no deja leer los píxeles de una imagen, así que se tiñe solo con mezclas
static func sepia(c = null, grain2 = 0.22):
	if grain2 == null:
		grain2 = 0.22
	var g = c.getContext("2d")
	var w = c.width
	var h = c.height
	var _f_on = func(mode = null, col = null, k = 1):
		if k == null:
			k = 1
		g.globalCompositeOperation = mode
		g.globalAlpha = k
		g.fillStyle = col
		g.fillRect(0, 0, w, h)
	var on = _f_on
	var _d = MArtPixel.mkCanvas(w, h)
	var t = _d[0]
	t.getContext("2d").drawImage(c, 0, 0)
	g.globalCompositeOperation = "lighter"
	g.globalAlpha = 0.55
	g.drawImage(t, 0, 0)
	on.call("saturation", "#808080")
	on.call("multiply", "#f0d6a2")
	on.call("screen", "#25170f")
	if not grain:
		var _d2 = MArtPixel.mkCanvas(4, 4)
		var q = _d2[0]
		var z = _d2[1]
		for i in 16:
			if JS.at(MArtScenery.BAYER, i) < 6:
				MArtPixel.R(z, i & 3, i >> 2, 1, 1, "#1d120d")
		Materiales.grain = q
	on.call("source-over", g.createPattern(grain, "repeat"), grain2)
	g.globalAlpha = 1
	g.globalCompositeOperation = "source-over"
	return c


# Retrato de estudio. dark: solo la silueta de quien todavía no se conoce
static func portrait(id = null, dark = null):
	var _d = MArtPixel.mkCanvas(48, 48, true)
	var c = _d[0]
	var g = _d[1]
	for y in 48:
		MArtPixel.R(g, 0, y, 48, 1, "#4a3a2a" if dark else JS.at(["#8a7354", "#7d6749", "#6f5a40", "#5d4a34"], int(y / 12.0)))
	var f = Vecinos.face(id)
	var L = MDataGente.NPC.get(JS.k(id)).get("look") if MDataGente.NPC.get(JS.k(id)) != null else MDataGente.NPC.get(JS.k(id))
	if f != null:
		var _d2 = MArtPixel.mkCanvas(48, 48)
		var t = _d2[0]
		var q = _d2[1]
		var _t2
		if JS.eq(id, "me"):
			_t2 = 2
		else:
			var _t = (2 if L.get("dog") else 14) if L != null else L
			_t2 = _t if _t else (8 if JS.eq(id, "cuervo") else 0)
		var up = _t2
		if JS.eq(id, "horror"):
			q.drawImage(f.get("c"), 0, 0, f.get("c").get("width"), f.get("c").get("height"), -52, -64, 150, float(150 * f.get("c").get("height")) / f.get("c").get("width"))
		else:
			q.drawImage(f.get("c"), f.get("x"), f.get("y", NAN) - up, 48, 48, 0, 0, 48, 48)
		if dark:
			q.globalCompositeOperation = "source-in"
			MArtPixel.R(q, 0, 0, 48, 48, "#14100c")
		g.drawImage(t, 0, 0)
	return Materiales.sepia(c, 0.1)


# Maqueta de una sala en casillas: el mismo lenguaje de js/data/salas-*.js, leído sin tocar el mundo en curso
static func model(r = null):
	var W = JS.num(JS.g(r, "w")) * MRooms.CW
	var H = JS.num(JS.g(r, "h")) * MRooms.CH
	var m = JS.u8(W * H)
	var _f_f = func(a = null, b = null, c = null, d = null, v = null):
		var y = max(0, JS.num(b))
		while y <= min(H - 1, JS.num(d)):
			var x = max(0, JS.num(a))
			while x <= min(W - 1, JS.num(c)):
				JS.put(m, y * W + x, v)
				x += 1
			y += 1
	var f = _f_f
	f.call(0, H - 3, W, H, 1)
	f.call(0, 0, 1, H, 1)
	f.call(W - 2, 0, W, H, 1)
	if not Salas.sky(r):
		f.call(0, 0, W, 1, 1)
	for e in JS.lista(Salas.exits(r)):
		if (JS.eq(JS.g(e, "side"), "L") or JS.eq(JS.g(e, "side"), "R")) and JS.lt(JS.g(e, "n"), JS.num(JS.g(r, "h")) - 1):
			var y2 = JS.num(JS.g(e, "n")) * MRooms.CH + MRooms.FLOOR
			if JS.eq(JS.g(e, "side"), "L"):
				f.call(0, y2, 4, y2 + 2, 1)
			else:
				f.call(W - 5, y2, W, y2 + 2, 1)
	for o in Salas.parse(JS.g(r, "ops")):
		var n = JS.mapea(o.slice(1), JS.num)
		var v2 = { R = 1, A = 0, X = 1, K = 1, O = 2, W = 2, Z = 1, P = 2, E = 2, S = 3 }.get(JS.at(o, 0))
		if v2 != null:
			var _t = JS.at(n, 1) if JS.at(o, 0) == "P" or JS.at(o, 0) == "E" or JS.at(o, 0) == "S" else JS.at(n, 3)
			f.call(JS.at(n, 0), JS.at(n, 1), JS.at(n, 2) if JS.at(n, 2) != null else JS.at(n, 0), _t if _t != null else JS.at(n, 1), v2)
	for e2 in JS.lista(Salas.exits(r)):
		var g = Salas.ledge(r, e2, func(x2 = null, y3 = null): return MWorld.ROCK if JS.at(m, y3 * W + x2) else MWorld.AIR)
		if g != null:
			var x3 = JS.at(g, 0)
			while x3 <= JS.at(g, 1):
				if not JS.at(m, JS.at(g, 2) * W + x3):
					JS.put(m, JS.at(g, 2) * W + x3, 2)
				x3 += 1
	for e3 in JS.lista(Salas.exits(r)):
		var g2 = Salas.gap(r, e3)
		if JS.eq(JS.g(e3, "side"), "L"):
			f.call(0, g2.get("a"), 1, g2.get("b"), 0)
		elif JS.eq(JS.g(e3, "side"), "R"):
			f.call(W - 2, g2.get("a"), W, g2.get("b"), 0)
		elif JS.eq(JS.g(e3, "side"), "U"):
			f.call(g2.get("a"), 0, g2.get("b"), 4, 0)
		else:
			f.call(g2.get("a"), H - 3, g2.get("b"), H, 0)
			f.call(g2.get("a"), H - 3, g2.get("b"), H - 3, 2)
	return { m = m, W = W, H = H }


# Vista del lugar: el fondo de la región y, delante, la silueta de la sala tal como es
static func view(room = null, w = 112, h = 72):
	if w == null:
		w = 112
	if h == null:
		h = 72
	var _d = MArtPixel.mkCanvas(w, h, true)
	var c = _d[0]
	var g = _d[1]
	var B = MDataBiomas.BIOME.get(JS.k(JS.g(room, "biome")))
	var key = "original" if B.get("back") == "original" else JS.g(room, "biome")
	var sky = B.get("calm") if B.get("calm") != null else MArtPalette.PAL.skyCalm
	for i in 8:
		MArtPixel.R(g, 0, h * i / 8.0, w, h / 8.0 + 1, JS.at(sky, i) if B.get("sky") else JS.at(B.get("bg"), min(2, i >> 2))[0] if B.get("bg") != null else "#1b120e")
	for i2 in [0, 1]:
		var im = Recursos.sheets.get((("fondo:" + JS.s(key)) + "-") + JS.s(i2))
		if not im:
			continue
		var s = 0.42 if B.get("sky") else 0.3
		var sx = JS.mod(JS.num(JS.g(room, "x")) * 97 + i2 * 60, max(1, JS.g(im, "width") - w / s))
		var sy = max(0, JS.g(im, "height") * 0.42) if B.get("sky") else JS.mod(JS.num(JS.mas(JS.g(room, "y"), 4)) * 31, max(1, JS.g(im, "height") - h / s))
		g.drawImage(im, sx, sy, w / s, h / s, 0, 0, w, h)
	g.globalAlpha = 0.25 if B.get("sky") else 0.42
	MArtPixel.R(g, 0, 0, w, h, "#a08a6c")
	g.globalAlpha = 1
	var ink = "#120b09"
	var T4 = 4
	var top = "#8a6f52"
	if JS.t(JS.g(room, "arena")):
		for i3 in 6:
			var x = 8 + i3 * w / 6.4
			MArtPixel.P(g, ink, [x, h - 10, x, h - 25, x + 4, h - 30, x + 9, h - 25, x + 9, h - 10])
		MArtPixel.R(g, 0, h - 11, w, 11, ink)
		MArtPixel.R(g, 0, h - 11, w, 1, top)
		return Materiales.sepia(c)
	var _d2 = Materiales.model(room)
	var m = _d2.get("m")
	var W = _d2.get("W")
	var H = _d2.get("H")
	var obj = Salas.parse(JS.g(room, "obj"))
	var _t = JS.busca(obj, func(o = null): return JS.at(o, 0) == "rest")
	var _t2 = _t if _t != null else JS.busca(obj, func(o = null): return JS.at(o, 0) == "npc")
	var _t3 = _t2 if _t2 != null else JS.busca(obj, func(o = null): return JS.at(o, 0) == "door")
	var _t4 = _t3 if _t3 != null else JS.at(obj, 0)
	var key2 = _t4 if _t4 != null else ["", "", W / 2.0, H - 4]
	var cw = ceili(float(w) / T4)
	var ch = ceili(float(h) / T4)
	var x0 = MWorld.clamp(floori(JS.num(key2[2]) - cw / 2.0 + 0.5), 0, max(0, W - cw))
	var y0 = MWorld.clamp(JS.num(key2[3]) - ch + 4, 0, max(0, H - ch))
	if JS.t(JS.g(room, "town")):
		var r = MArtPixel.seeded(JS.num(JS.len(JS.g(room, "name"))) * 7)
		var y = (JS.num(key2[3]) - y0) * T4
		for i4 in 5:
			var x2 = 2 + i4 * w / 4.6 + r.call() * 6
			var a = 14 + r.call() * 9
			var b = 14 + r.call() * 14
			MArtPixel.P(g, "#33231a", [x2, y, x2, y - b, x2 + a / 2.0, y - b - 7, x2 + a, y - b, x2 + a, y])
			MArtPixel.R(g, x2 + a * 0.35, y - b * 0.6, 3, 4, "#f2d489")
	for y2 in ch:
		for x3 in cw:
			var at = func(a2 = null, b2 = null): return JS.at(m, MWorld.clamp(b2, 0, H - 1) * W + MWorld.clamp(a2, 0, W - 1))
			var v = at.call(x3 + x0, y2 + y0)
			var X = x3 * T4
			var Y = y2 * T4
			if v == 1:
				MArtPixel.R(g, X, Y, 4, 4, ink)
				if at.call(x3 + x0, y2 + y0 - 1) != 1:
					MArtPixel.R(g, X, Y, 4, 1, top)
			elif v == 2:
				MArtPixel.R(g, X, Y, 4, 2, ink)
				MArtPixel.R(g, X, Y, 4, 1, top)
			elif v == 3:
				MArtPixel.P(g, ink, [X, Y + 4, X + 2, Y, X + 4, Y + 4])
	for o in obj:
		var x4 = (JS.num(JS.at(o, 2)) - x0) * T4 + 2
		var y3 = (JS.num(JS.at(o, 3)) - y0) * T4
		if x4 < -8 or x4 > w + 8 or y3 < 0 or y3 > h + 8:
			continue
		if JS.at(o, 0) == "rest":
			for i5 in range(-2, 4):
				MArtPixel.R(g, x4 + i5 * 2, y3 - 5, 1, 5, "#efe2bd")
				MArtPixel.R(g, x4 + i5 * 2, y3 - 7, 1, 1, "#ffffff")
		elif JS.at(o, 0) == "npc":
			MArtPixel.R(g, x4 - 2, y3 - 8, 4, 8, ink)
			MArtPixel.R(g, x4 - 1, y3 - 11, 3, 3, ink)
			MArtPixel.R(g, x4 - 3, y3 - 11, 6, 1, ink)
		elif JS.at(o, 0) == "door":
			MArtPixel.R(g, x4 - 4, y3 - 13, 9, 13, ink)
			MArtPixel.R(g, x4 - 2, y3 - 11, 5, 11, "#f2d489")
		elif JS.at(o, 0) == "sign":
			MArtPixel.R(g, x4, y3 - 7, 1, 7, ink)
			MArtPixel.R(g, x4 - 3, y3 - 9, 7, 4, ink)
	return Materiales.sepia(c)


# Grabado: un icono grande sobre fondo rayado
static func plate(name = null, w = 72, h = 72):
	if w == null:
		w = 72
	if h == null:
		h = 72
	var _d = MArtPixel.mkCanvas(w, h, true)
	var c = _d[0]
	var g = _d[1]
	MArtPixel.R(g, 0, 0, w, h, "#c9b58a")
	for i in range(-h, w, 4):
		MArtPixel.L(g, i, h, i + h, 0, 1, "#b9a478")
	var _t = floori(min(w, h) / 30.0) * 24
	var s = _t if _t else 24
	g.drawImage(Iconos.dame(name, "tinta"), floori((w - s) / 2.0 + 0.5), floori((h - s) / 2.0 + 0.5), s, s)
	MArtPixel.R(g, 0, 0, w, 2, "#6d4d37")
	MArtPixel.R(g, 0, h - 2, w, 2, "#6d4d37")
	MArtPixel.R(g, 0, 0, 2, h, "#6d4d37")
	MArtPixel.R(g, w - 2, 0, 2, h, "#6d4d37")
	return c
