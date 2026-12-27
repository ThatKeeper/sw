class_name Scenery
extends RefCounted
## Escenarios: cielo grabado, capas de parallax, decorado de la arena y objetos. Se hornea al arrancar.
# «Scenery» en js/art/scenery.js

static var skyMap
static var smoke
static var layer
static var fog
static var lamps
static var canvas
static var lit
static var stain
static var tmp
static var items


static func _arranca():
	pass



# Un sol tapado por la humareda de los hornos, con rayos de buril; el mismo dibujo sirve para los dos registros con distinta tinta
# El dibujo del cielo es el mismo para todas las regiones y solo cambian las tintas: se calcula una vez por tamaño de pantalla
static func skyBase(w = null, h = null):
	var b = skyMap
	if b != null and b.w == w and b.h == h: return b
	var W: int = w
	var alto: int = h
	var sx := W * 0.66
	var sy := alto * 0.27
	var H := alto * 0.66
	var B: Array = MArtScenery.BAYER
	var fila := func(y: int) -> Array:
		var v0 := PackedFloat32Array()
		var v1 := PackedFloat32Array()
		v0.resize(W)
		v1.resize(W)
		var dy := y - sy
		var u := y / H
		var base := pow(minf(1, u), 0.95) * 6.3 + 0.5
		var n0 := sin(y * 0.031) * 2.2
		var raya := 1.0 if (y >> 1) % 3 else 0.35
		var fb := (y & 3) * 4
		for x in W:
			var dx := x - sx
			var r := sqrt(dx * dx + dy * dy)
			var sun := maxf(0, 1 - r / (alto * 0.5))
			var v := base + sun * 2.4
			var k := sun
			if r > 60 and sin(atan2(dy, dx) * 64 + sin(r * 0.02) * 0.6) > 0.55:
				var f := maxf(0, 1 - r / (alto * 0.95))
				v += 0.55 * f
				k += 0.35 * f
			if u < 0.85: # nubes a rayas
				var cl := sin(x * 0.006 + n0) + sin(x * 0.017 + y * 0.05) * 0.6 + sin(y * 0.11 + x * 0.002) * 0.9
				if cl > 0.9: v -= minf(1.5, (cl - 0.9) * 1.5) * raya
			v0[x] = v + B[fb + (x & 3)] / 16.0
			v1[x] = k
		return [v0, v1]
	Scenery.skyMap = { w = w, h = h, f = Hornos.filas(alto, fila) }
	return skyMap

static func sky(w = null, h = null, pal = null, heat = null, sun = false):
	var F: Array = skyBase(w, h).f
	var cols := PackedByteArray()
	for q in pal:
		var k := Color.html(q)
		cols.append_array([k.r8, k.g8, k.b8, 255])
	var W: int = w
	var calor := float(heat)
	var tonos := cols.to_int32_array()
	var c := Hornos.lamina(W, h, func(y: int) -> PackedByteArray:
		var v0: PackedFloat32Array = F[y][0]
		var v1: PackedFloat32Array = F[y][1]
		var d := PackedInt32Array()
		d.resize(W)
		for x in W: d[x] = tonos[clampi(int(v0[x] + v1[x] * calor), 0, 7)]
		return d.to_byte_array())
	var g = c.getContext("2d")
	var sx = w * 0.66
	var sy = h * 0.27
	if sun:
		MArtPixel.star(g, pal[6], sx, sy, 54, 84, 26, 3)
		MArtPixel.D(g, sx, sy, 52, pal[7])
		MArtPixel.D(g, sx, sy, 47, "#ffffff")
		return c
	var hot = MArtPalette.PAL.ember if heat else [0, 0, MArtPalette.PAL.sand[3], MArtPalette.PAL.sand[4], MArtPalette.PAL.sand[5]]
	var hr = MArtPixel.seeded(9)
	MArtPixel.D(g, sx, sy, 40, hot[2] if heat else pal[6])
	MArtPixel.D(g, sx, sy, 36, hot[3] if heat else pal[7])
	MArtPixel.D(g, sx + 4, sy - 5, 26, hot[3 if heat else 4])
	for i in 46: # el humo pasa por delante
		var y = sy - 46 + i * 2
		var n = 40 + hr.call() * 90
		var x = sx - n * (0.3 + hr.call() * 0.5)
		if i % 5 < 3 or i > 24:
			g.globalAlpha = 0.35 + hr.call() * 0.5
			MArtPixel.R(g, x, y, n, 1 + (1 if hr.call() < 0.4 else 0), pal[4 if i > 24 else 5])
	g.globalAlpha = 1
	return c

static func layers():
	var _f_mk = func(fn = null, _p = null, base = null):
		var col = JS.at(_p, 0)
		var edge = JS.at(_p, 1)
		var _d = MArtPixel.mkCanvas(MArtScenery.SW, 640)
		var c = _d[0]
		var g = _d[1]
		fn.call(g, MArtPixel.seeded(base), col, edge, base)
		return c
	var mk = _f_mk
	var _f_cliffs = func(n = null, hi = null, streak = null):
		var _f = func(g = null, r = null, col = null, edge = null, base = null):
			# cañones erosionados columna a columna
			var ms = []
			for i in n:
				ms.append({ x = (i + r.call() * 0.6) * MArtScenery.SW / n, w = 60 + r.call() * 130, h = hi * (0.35 + r.call() * 0.65), s = 20 + r.call() * 50 })
			var j1 = 0
			var j2 = 0
			var mark = MArtPixel.rgb(col).map(func(v = null): return int(v * 0.72))
			var dark = "rgb(" + JS.s(mark) + ")"
			for x in MArtScenery.SW:
				if r.call() < 0.13:
					j1 = int(r.call() * 9)
				if r.call() < 0.3:
					j2 = int(r.call() * 3)
				var h = 12 + sin(x * 0.0092) * 8
				for m in ms:
					for o in [-MArtScenery.SW, 0, MArtScenery.SW]:
						var e = abs(x - m.get("x", NAN) - o) - m.get("w", NAN)
						var k = 1 if e <= 0 else 0.62 if e < 5 else 0.55 * pow(1 - (e - 5) / m.get("s", NAN), 1.4) if e < m.get("s", NAN) else 0
						h = max(h, m.get("h", NAN) * k)
				var top = floori(base - h + j1 * (1 if h > 30 else 0.2) + j2 + 0.5)
				MArtPixel.R(g, x, top, 1, 640 - top, col)
				MArtPixel.R(g, x, top, 1, 2 + j2, edge)
				if r.call() < streak:
					var y = top + 6 + r.call() * h * 0.5
					MArtPixel.R(g, x, y, 1, 8 + r.call() * h * 0.4, dark)
				if r.call() < 0.05:
					MArtPixel.R(g, x, top + 5 + r.call() * h * 0.6, 6 + r.call() * 24, 1, edge)
		return _f
	var cliffs = _f_cliffs
	var _f_rail = func(g = null, r = null, col = null, edge = null, base = null):
		# viaducto con una locomotora abandonada
		cliffs.call(6, 84, 0.3).call(g, r, col, edge, base)
		var y = base - 74
		var x0 = 640
		var x1 = 1330
		for x in range(x0, x1, 34):
			MArtPixel.L(g, x, y, x - 7, base + 10, 3, col)
			MArtPixel.L(g, x + 9, y, x + 16, base + 10, 3, col)
			MArtPixel.L(g, x - 2, y + 26, x + 12, y + 26, 2, col)
			MArtPixel.L(g, x + 14, y + 52, x - 6, y + 28, 2, col)
			MArtPixel.L(g, x + 9, y + 5, x + 34, y + 30, 1, col)
		MArtPixel.R(g, x0 - 14, y - 4, x1 - x0 + 10, 5, col)
		MArtPixel.R(g, x0 - 14, y - 5, x1 - x0 + 10, 1, edge)
		var x2 = 850
		var _f_wh = func(a = null, n = null, s = null):
			for i in n:
				MArtPixel.D(g, a + i * s, y - 9, 5, col)
				MArtPixel.O(g, a + i * s, y - 9, 5, edge, 3.4, 5.6)
		var wh = _f_wh
		MArtPixel.R(g, x2, y - 34, 62, 21, col)
		MArtPixel.R(g, x2, y - 34, 62, 1, edge)
		MArtPixel.P(g, col, [x2 + 62, y - 13, x2 + 78, y - 5, x2 + 62, y - 5])
		MArtPixel.P(g, col, [x2 + 46, y - 34, x2 + 44, y - 52, x2 + 41, y - 58, x2 + 57, y - 58, x2 + 54, y - 52, x2 + 52, y - 34])
		MArtPixel.R(g, x2 + 41, y - 58, 16, 1, edge)
		MArtPixel.D(g, x2 + 26, y - 35, 5, col)
		MArtPixel.R(g, x2 - 26, y - 48, 27, 36, col)
		MArtPixel.R(g, x2 - 30, y - 50, 35, 3, edge)
		MArtPixel.R(g, x2 - 20, y - 42, 9, 11, MArtPalette.PAL.layers.far[0])
		wh.call(x2 + 8, 4, 15)
		wh.call(x2 - 14, 1, 1)
		for _d in [[-96, 62, 26], [-172, 68, 34]]:
			var q = _d[0]
			var w = _d[1]
			var h = _d[2]
			MArtPixel.R(g, x2 + q, y - 12 - h, w, h, col)
			MArtPixel.R(g, x2 + q, y - 12 - h, w, 1, edge)
			for i2 in range(6, w, 9):
				MArtPixel.R(g, x2 + q + i2, y - 10 - h, 1, h - 4, edge)
			wh.call(x2 + q + 10, 2, w - 22)
		# castillete de mina
		var m = 1610
		MArtPixel.L(g, m, base + 8, m + 16, base - 108, 3, col)
		MArtPixel.L(g, m + 54, base + 8, m + 30, base - 108, 3, col)
		for i3 in 4:
			MArtPixel.L(g, m + 5 + i3 * 4, base - 14 - i3 * 25, m + 46 - i3 * 5, base - 32 - i3 * 23, 2, col)
		MArtPixel.O(g, m + 23, base - 114, 11, col, 0, MArtPixel.TAU_, 3)
		MArtPixel.L(g, m + 30, base - 116, m + 92, base - 6, 1, col)
		MArtPixel.R(g, m + 74, base - 34, 46, 44, col)
		MArtPixel.P(g, col, [m + 68, base - 33, m + 97, base - 50, m + 126, base - 33])
	var rail = _f_rail
	var _f_town = func(g2 = null, r2 = null, col2 = null, edge2 = null, base2 = null):
		var hill = func(x3 = null): return base2 + floori(sin(x3 * MArtPixel.TAU_ / MArtScenery.SW * 2) * 12 + sin(x3 * MArtPixel.TAU_ / MArtScenery.SW * 9) * 4 + sin(x3 * MArtPixel.TAU_ / MArtScenery.SW * 41) * 1.5 + 0.5)
		var lit2 = MArtPalette.PAL.ember[1]
		for x4 in MArtScenery.SW:
			MArtPixel.R(g2, x4, hill.call(x4), 1, 200, col2)
			if r2.call() < 0.6:
				MArtPixel.R(g2, x4, hill.call(x4), 1, 1, edge2)
			if r2.call() < 0.12:
				MArtPixel.L(g2, x4, hill.call(x4), x4 - 2 + r2.call() * 5, hill.call(x4) - 3 - r2.call() * 7, 1, col2)
		var branch = [null]
		var _f_branch = func(x5 = null, y2 = null, a2 = null, l = null, w2 = null):
			if l < 5:
				return
			var nx = x5 + cos(a2) * l
			var ny = y2 + sin(a2) * l
			MArtPixel.L(g2, x5, y2, nx, ny, max(1, w2), col2)
			branch[0].call(nx, ny, a2 - 0.35 - r2.call() * 0.45, l * 0.7, w2 - 1)
			branch[0].call(nx, ny, a2 + 0.25 + r2.call() * 0.55, l * 0.66, w2 - 1)
		branch[0] = _f_branch
		var _f_house = func(x6 = null, w3 = null, h2 = null):
			var y3 = hill.call(x6 + w3 / 2.0) + 6
			MArtPixel.R(g2, x6, y3 - h2, w3, h2, col2)
			if r2.call() < 0.6:
				MArtPixel.R(g2, x6 - 4, y3 - h2 - 16, w3 + 8, 18, col2)
				MArtPixel.R(g2, x6 - 4, y3 - h2 - 16, w3 + 8, 1, edge2)
				MArtPixel.R(g2, x6 + 5, y3 - h2 - 11, w3 - 10, 7, edge2)
			else:
				MArtPixel.P(g2, col2, [x6 - 7, y3 - h2 + 1, x6 + w3 * 0.45, y3 - h2 - 22, x6 + w3 + 7, y3 - h2 + 1])
				MArtPixel.L(g2, x6 - 6, y3 - h2, x6 + w3 * 0.45, y3 - h2 - 22, 1, edge2)
			MArtPixel.R(g2, x6 - 8, y3 - 24, w3 + 16, 3, col2)
			for i4 in range(-7, w3 + 8, 13):
				MArtPixel.R(g2, x6 + i4, y3 - 24, 2, 24, col2)
			for i5 in range(8, w3 - 8, 17):
				if r2.call() < 0.55:
					MArtPixel.R(g2, x6 + i5, y3 - h2 + 9, 7, 10, lit2 if r2.call() < 0.55 else edge2)
					MArtPixel.R(g2, x6 + i5 + 3, y3 - h2 + 9, 1, 10, col2)
			return [x6 + w3 - 9, y3 - h2 - 24]
		var house = _f_house
		Scenery.smoke = []
		for _d2 in [[60, 62, 50], [150, 46, 36], [420, 74, 44], [520, 44, 58], [980, 58, 42], [1060, 82, 52], [1500, 60, 46], [1720, 70, 40], [1830, 48, 60]]:
			var x7 = _d2[0]
			var w4 = _d2[1]
			var h3 = _d2[2]
			var s2 = house.call(x7, w4, h3)
			if r2.call() < 0.55:
				MArtPixel.R(g2, s2[0], s2[1], 7, 22, col2)
				JS.metodo(smoke, "push", [[s2[0] + 3, s2[1]]])
		# iglesia con la cruz vencida
		var x8 = 720
		var y4 = hill.call(x8) + 8
		MArtPixel.R(g2, x8, y4 - 56, 96, 60, col2)
		MArtPixel.P(g2, col2, [x8 - 8, y4 - 55, x8 + 48, y4 - 92, x8 + 104, y4 - 55])
		MArtPixel.L(g2, x8 - 7, y4 - 56, x8 + 48, y4 - 92, 1, edge2)
		MArtPixel.R(g2, x8 + 32, y4 - 126, 30, 80, col2)
		MArtPixel.P(g2, col2, [x8 + 27, y4 - 125, x8 + 47, y4 - 176, x8 + 67, y4 - 125])
		MArtPixel.L(g2, x8 + 27, y4 - 125, x8 + 47, y4 - 176, 1, edge2)
		MArtPixel.L(g2, x8 + 47, y4 - 174, x8 + 52, y4 - 198, 2, col2)
		MArtPixel.L(g2, x8 + 43, y4 - 191, x8 + 59, y4 - 188, 2, col2)
		MArtPixel.D(g2, x8 + 47, y4 - 112, 6, MArtPalette.PAL.crimson[1])
		MArtPixel.D(g2, x8 + 47, y4 - 112, 3, MArtPalette.PAL.crimson[2])
		for i6 in [10, 78]:
			MArtPixel.R(g2, x8 + i6, y4 - 42, 8, 20, edge2)
			MArtPixel.D(g2, x8 + i6 + 4, y4 - 42, 4, edge2)
		var x9 = 1300
		var y5 = hill.call(x9) + 6
		for i7 in [0, 84]:
			MArtPixel.R(g2, x9 + i7, y5 - 74, 5, 78, col2)
		MArtPixel.R(g2, x9 - 8, y5 - 76, 104, 5, col2)
		MArtPixel.R(g2, x9 - 8, y5 - 76, 104, 1, edge2)
		for i8 in [24, 48, 68]:
			MArtPixel.L(g2, x9 + i8, y5 - 72, x9 + i8, y5 - 50, 1, col2)
			MArtPixel.O(g2, x9 + i8, y5 - 45, 4, col2, 0, MArtPixel.TAU_, 2)
		MArtPixel.R(g2, x9 - 12, y5 - 26, 112, 5, col2)
		MArtPixel.L(g2, x9 + 4, y5 - 60, x9 + 18, y5 - 74, 3, col2)
		for x10 in [20, 350, 640, 900, 1230, 1440, 1650, 1980]:
			branch[0].call(x10, hill.call(x10) + 4, -1.5 + r2.call() * 0.3, 26 + r2.call() * 14, 5)
		var px = null
		for x11 in range(10, MArtScenery.SW, 170):
			var y6 = hill.call(x11) - 88
			MArtPixel.L(g2, x11, hill.call(x11) + 4, x11 + 3, y6, 3, col2)
			MArtPixel.R(g2, x11 - 9, y6 + 6, 25, 2, col2)
			if px != null:
				for i9 in 171:
					MArtPixel.R(g2, x11 - 170 + i9, px + (y6 - px) * i9 / 170.0 + 8 + sin(i9 / 170.0 * PI) * 13, 1, 1, col2)
			px = y6
		for i10 in 34:
			var x12 = 205 + i10 * 13 + r2.call() * 6 if i10 < 16 else r2.call() * MArtScenery.SW
			var y7 = hill.call(x12) + 3
			var h4 = 10 + r2.call() * 13
			if r2.call() < 0.55:
				MArtPixel.L(g2, x12, y7, x12 + r2.call() * 4 - 2, y7 - h4, 2, col2)
				MArtPixel.R(g2, x12 - 4, y7 - h4 + 4, 10, 2, col2)
			else:
				MArtPixel.R(g2, x12, y7 - h4 + 4, 9, h4, col2)
				MArtPixel.D(g2, x12 + 4, y7 - h4 + 4, 4, col2)
	var town = _f_town
	var rec = func(i4 = null): return Recursos.back("original-" + JS.s(i4))
	var _t = rec.call(0)
	var _t2 = rec.call(1)
	Scenery.layer = [
		[_t if _t else mk.call(cliffs.call(7, 128, 0.4), MArtPalette.PAL.layers.far, 418), 0.12, MArtPalette.PAL.layers.far[0]],
		[_t2 if _t2 else mk.call(rail, MArtPalette.PAL.layers.mid, 468), 0.27, MArtPalette.PAL.layers.mid[0]],
		[mk.call(town, MArtPalette.PAL.layers.near, 494), 0.46, MArtPalette.PAL.layers.near[0]],
	]
	# Banda de niebla tramada
	Scenery.fog = Scenery.niebla.call()


# --- Piezas del decorado ---
static func planks(g = null, r = null, x = null, y = null, w = null, h = null, ramp = null, gone = 0.06):
	if gone == null:
		gone = 0.06
	# tablones viejos: tono propio, veta, clavos, astillas y huecos
	MArtPixel.R(g, x, y, w, h, MArtPalette.PAL.ink)
	var i = 0
	while i < w:
		var bw = min(w - i, int(9 + r.call() * 7))
		var c = JS.at(ramp, 0 if r.call() < 0.6 else 1)
		var top = r.call() * 9 if r.call() < 0.2 else 0
		var cut = h * (0.2 + r.call() * 0.4) if r.call() < gone else 0
		MArtPixel.R(g, x + i, y + top, bw - 1, h - top - cut, c)
		MArtPixel.R(g, x + i, y + top, 1, h - top - cut, ramp[2])
		for k in range(ceili(h / 26.0)):
			var vy = y + top + r.call() * (h - cut - 24)
			var vh = 6 + r.call() * 20
			MArtPixel.R(g, x + i + 2 + r.call() * (bw - 4), vy, 1, vh, MArtPalette.PAL.ink if r.call() < 0.6 else ramp[2])
		if cut:
			for k2 in range(0, ceili(bw - 1), 2):
				MArtPixel.R(g, x + i + k2, y + h - cut, 2, r.call() * 8, c)
		if r.call() < 0.7:
			MArtPixel.R(g, x + i + bw / 2.0, y + top + 4, 1, 1, ramp[2])
			MArtPixel.R(g, x + i + bw / 2.0, y + h - cut - 6, 1, 1, ramp[2])
		if r.call() < 0.12:
			var ky = y + h * r.call() * 0.6 + 6
			MArtPixel.D(g, x + i + bw / 2.0, ky, 2, MArtPalette.PAL.ink)
		i += bw

static func window(g = null, r = null, x = null, y = null, w = null, h = null, lit2 = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.R(g, x - 5, y - 5, w + 10, h + 10, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 4, y - 4, w + 8, h + 8, W[2])
	MArtPixel.R(g, x - 4, y - 4, w + 8, 1, W[4])
	MArtPixel.R(g, x - 6, y + h + 3, w + 12, 4, W[3])
	MArtPixel.R(g, x, y, w, h, MArtPalette.PAL.ember[0] if lit2 else "#0e080a")
	if lit2:
		for j in h:
			for i in w:
				if float(j) / h * 13 + 1 > JS.at(MArtScenery.BAYER, (j & 3) * 4 + (i & 3)):
					MArtPixel.R(g, x + i, y + j, 1, 1, MArtPalette.PAL.ember[1])
		MArtPixel.D(g, x + w * 0.6, y + h * 0.72, 5, MArtPalette.PAL.ember[2])
		MArtPixel.D(g, x + w * 0.6, y + h * 0.72, 2, MArtPalette.PAL.ember[3])
		if r.call() < 0.6:
			MArtPixel.P(g, MArtPalette.PAL.ink, [x + w * 0.2, y + h, x + w * 0.2, y + h * 0.5, x + w * 0.32, y + h * 0.35, x + w * 0.45, y + h * 0.5, x + w * 0.5, y + h])
	else:
		MArtPixel.P(g, "#241a1c", [x, y, x + w * 0.6, y, x + w * 0.35, y + h * 0.3, x + w * 0.45, y + h * 0.42, x, y + h * 0.7])
		MArtPixel.L(g, x + w * 0.35, y + h * 0.3, x + w, y + h * 0.15, 1, MArtPalette.PAL.steel[2])
		MArtPixel.L(g, x - 4, y + h * 0.75, x + w + 4, y + h * 0.35, 5, W[2])
		MArtPixel.L(g, x - 4, y + h * 0.75 - 2, x + w + 4, y + h * 0.35 - 2, 1, W[4])
	MArtPixel.R(g, x + w / 2.0 - 1, y, 2, h, W[1])
	MArtPixel.R(g, x, y + h * 0.45, w, 2, W[1])

static func web(g = null, x = null, y = null, s = null, d = 1):
	if d == null:
		d = 1
	for i in 4:
		var a = i * 0.5
		MArtPixel.L(g, x, y, x + cos(a) * s * d, y + sin(a) * s, 1, MArtPalette.PAL.steel[2])
	for k in [0.4, 0.7, 0.95]:
		for i2 in 3:
			MArtPixel.L(g, x + cos(i2 * 0.5) * s * k * d, y + sin(i2 * 0.5) * s * k, x + cos(i2 * 0.5 + 0.5) * s * k * d, y + sin(i2 * 0.5 + 0.5) * s * k, 1, MArtPalette.PAL.steel[2])

static func poster(g = null, r = null, x = null, y = null):
	MArtPixel.P(g, MArtPalette.PAL.bone[1], [x, y, x + 19, y + 1, x + 20, y + 22, x + 13, y + 27, x + 8, y + 24, x - 1, y + 26])
	MArtPixel.P(g, MArtPalette.PAL.bone[2], [x + 1, y + 1, x + 18, y + 2, x + 18, y + 20, x + 1, y + 22])
	MArtPixel.R(g, x + 3, y + 3, 14, 2, MArtPalette.PAL.crimson[1])
	MArtPixel.D(g, x + 9, y + 12, 4, MArtPalette.PAL.earth[2])
	MArtPixel.R(g, x + 3, y + 9, 13, 1, MArtPalette.PAL.earth[1])
	for i in 2:
		MArtPixel.R(g, x + 4, y + 18 + i * 2, 5 + r.call() * 6, 1, MArtPalette.PAL.earth[2])

static func lantern(g = null, x = null, y = null):
	MArtPixel.L(g, x, y - 12, x, y - 6, 1, MArtPalette.PAL.steel[2])
	MArtPixel.R(g, x - 3, y - 7, 7, 2, MArtPalette.PAL.steel[1])
	MArtPixel.R(g, x - 3, y - 5, 7, 8, MArtPalette.PAL.ember[2])
	MArtPixel.R(g, x - 1, y - 4, 3, 6, MArtPalette.PAL.ember[4])
	MArtPixel.R(g, x - 4, y + 3, 9, 2, MArtPalette.PAL.steel[1])
	MArtPixel.R(g, x - 4, y - 5, 1, 8, MArtPalette.PAL.steel[1])
	MArtPixel.R(g, x + 4, y - 5, 1, 8, MArtPalette.PAL.steel[1])

static func bone(g = null, x = null, y = null, k = null):
	var B = MArtPalette.PAL.bone
	if k == 0:
		MArtPixel.P(g, B[1], [x, y, x + 9, y - 3, x + 14, y + 1, x + 13, y + 7, x + 9, y + 8, x + 3, y + 8])
		MArtPixel.D(g, x + 5, y + 3, 2, MArtPalette.PAL.ink)
		MArtPixel.D(g, x + 10, y + 3, 1.5, MArtPalette.PAL.ink)
		MArtPixel.R(g, x + 4, y + 8, 7, 2, B[0])
	elif k == 1:
		MArtPixel.L(g, x, y, x + 13, y + 4, 2, B[1])
		MArtPixel.D(g, x, y, 2, B[1])
		MArtPixel.D(g, x + 13, y + 4, 2, B[1])
	else:
		for i in 4:
			MArtPixel.O(g, x + i * 5, y + 5, 6, B[0], 3.4, 5.6)

static func coffin(g = null, r = null, x = null, y = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 2, y + 6, x + 12, y - 2, x + 62, y + 3, x + 62, y + 21, x + 12, y + 26, x - 2, y + 18])
	MArtPixel.P(g, W[1], [x, y + 7, x + 12, y, x + 60, y + 5, x + 60, y + 19, x + 12, y + 24, x, y + 17])
	MArtPixel.L(g, x + 2, y + 9, x + 12, y + 2, 1, W[3])
	MArtPixel.L(g, x + 12, y + 1, x + 59, y + 6, 1, W[3])
	MArtPixel.L(g, x + 6, y + 14, x + 56, y + 13, 1, W[0])
	MArtPixel.R(g, x + 17, y + 6, 2, 12, W[3])
	MArtPixel.R(g, x + 12, y + 9, 12, 2, W[3])
	if r.call() < 0.6:
		MArtPixel.P(g, MArtPalette.PAL.ink, [x + 34, y + 4, x + 45, y + 6, x + 42, y + 13, x + 36, y + 11])
		MArtPixel.L(g, x + 39, y + 9, x + 42, y - 3, 2, MArtPalette.PAL.dead[2])
		for i in 3:
			MArtPixel.L(g, x + 42, y - 3, x + 39 + i * 3, y - 8, 1, MArtPalette.PAL.dead[2])

static func world():
	var _d = MArtPixel.mkCanvas(MWorld.WORLD_W * MArtPixel.A, MWorld.WORLD_H * MArtPixel.A + 64)
	var c = _d[0]
	var g = _d[1]
	var r = MArtPixel.seeded(77)
	var W = MArtPalette.PAL.wood
	var U = MArtPalette.PAL.earth
	var dark = [W[0], W[1], W[2]]
	var mid = [W[1], W[2], W[3]]
	var _f = func(_p = null, i = null):
		var x = JS.at(_p, 0)
		var y = JS.at(_p, 1)
		return { x = x * MWorld.T, y = y * MWorld.T, i = i }
	Scenery.lamps = JS.mapea([[6.9, 19.6], [20.1, 19.6], [31.4, 19.5], [45.6, 19.5], [52.6, 18.6], [61, 20.2], [65.4, 20.2], [71.6, 20.2], [48.4, 14.4], [23.4, 11.4]], _f)
	# Salón
	Scenery.planks(g, r, 7 * MArtScenery.Q, 14 * MArtScenery.Q, 13 * MArtScenery.Q, 8 * MArtScenery.Q, dark)
	Scenery.planks(g, r, 9 * MArtScenery.Q, 11 * MArtScenery.Q, 8 * MArtScenery.Q, 3 * MArtScenery.Q, dark, 0.2)
	MArtPixel.P(g, W[2], [
		9 * MArtScenery.Q - 12, 11 * MArtScenery.Q + 2, 9 * MArtScenery.Q - 8, 11 * MArtScenery.Q - 8, 17 * MArtScenery.Q + 6, 11 * MArtScenery.Q - 4,
		17 * MArtScenery.Q + 12, 11 * MArtScenery.Q + 5,
	])
	MArtPixel.R(g, 9 * MArtScenery.Q - 8, 11 * MArtScenery.Q - 7, 8 * MArtScenery.Q + 12, 1, W[4])
	Scenery.planks(g, r, 9 * MArtScenery.Q + 22, 11 * MArtScenery.Q + 26, 8 * MArtScenery.Q - 40, 44, mid, 0.1)
	var s = Rotulos.dame("SALOON", 34, MArtPalette.PAL.sand[4], { line = W[0], low = MArtPalette.PAL.sand[2] })
	g.drawImage(s, int(13 * MArtScenery.Q - s.width / 2.0), 11 * MArtScenery.Q + 22)
	MArtPixel.L(g, 11 * MArtScenery.Q, 11 * MArtScenery.Q + 30, 12 * MArtScenery.Q, 11 * MArtScenery.Q + 62, 1, W[0])
	MArtPixel.L(g, 15 * MArtScenery.Q, 11 * MArtScenery.Q + 28, 14 * MArtScenery.Q + 20, 11 * MArtScenery.Q + 52, 1, W[0])
	Scenery.window(g, r, 9 * MArtScenery.Q, 15 * MArtScenery.Q + 6, 40, 52, true)
	Scenery.window(g, r, 12 * MArtScenery.Q + 12, 15 * MArtScenery.Q + 6, 40, 52, false)
	Scenery.window(g, r, 16 * MArtScenery.Q, 15 * MArtScenery.Q + 6, 40, 52, true)
	Scenery.window(g, r, 7 * MArtScenery.Q + 22, 19 * MArtScenery.Q + 10, 50, 48, true)
	Scenery.window(g, r, 17 * MArtScenery.Q, 19 * MArtScenery.Q + 10, 50, 48, true)
	MArtPixel.R(g, 11 * MArtScenery.Q + 26, 19 * MArtScenery.Q - 2, 72, 98, W[2])
	MArtPixel.R(g, 11 * MArtScenery.Q + 30, 19 * MArtScenery.Q + 2, 64, 94, MArtPalette.PAL.ink)
	for y in 94:
		for x in 64:
			if y / 94.0 * 9 > JS.at(MArtScenery.BAYER, (y & 3) * 4 + (x & 3)):
				MArtPixel.R(g, 11 * MArtScenery.Q + 30 + x, 19 * MArtScenery.Q + 2 + y, 1, 1, MArtPalette.PAL.ember[0])
	for x2 in [11 * MArtScenery.Q + 31, 12 * MArtScenery.Q + 31]:
		MArtPixel.R(g, x2, 20 * MArtScenery.Q + 2, 30, 40, W[0])
		for i in range(3, 38, 5):
			MArtPixel.R(g, x2 + 2, 20 * MArtScenery.Q + 2 + i, 26, 3, W[3])
		MArtPixel.R(g, x2, 20 * MArtScenery.Q + 2, 30, 2, W[4])
	Scenery.poster(g, r, 10 * MArtScenery.Q + 10, 19 * MArtScenery.Q + 22)
	Scenery.poster(g, r, 15 * MArtScenery.Q + 14, 19 * MArtScenery.Q + 26)
	Scenery.poster(g, r, 11 * MArtScenery.Q + 6, 15 * MArtScenery.Q + 20)
	Scenery.web(g, 7 * MArtScenery.Q + 2, 18 * MArtScenery.Q + 14, 30)
	Scenery.web(g, 20 * MArtScenery.Q - 2, 14 * MArtScenery.Q + 14, 26, -1)
	for x3 in range(6 * MArtScenery.Q, 21 * MArtScenery.Q, 18):
		MArtPixel.R(g, x3, 17 * MArtScenery.Q + 2, 3, 30, W[1])
	MArtPixel.R(g, 6 * MArtScenery.Q, 17 * MArtScenery.Q, 9 * MArtScenery.Q, 4, W[2])
	MArtPixel.R(g, 6 * MArtScenery.Q, 17 * MArtScenery.Q, 9 * MArtScenery.Q, 1, W[4])
	MArtPixel.L(g, 15 * MArtScenery.Q, 17 * MArtScenery.Q + 2, 17 * MArtScenery.Q, 17 * MArtScenery.Q + 26, 3, W[2])
	MArtPixel.R(g, 18 * MArtScenery.Q, 17 * MArtScenery.Q, 3 * MArtScenery.Q, 4, W[2])
	# Capilla en ruinas, con rosetón encendido
	var x4 = 47 * MArtScenery.Q + 10
	var w = 9 * MArtScenery.Q
	Scenery.planks(g, r, x4, 16 * MArtScenery.Q, w, 6 * MArtScenery.Q, dark, 0.14)
	MArtPixel.P(g, W[0], [x4 - 16, 16 * MArtScenery.Q + 6, x4 + w * 0.5, 12 * MArtScenery.Q + 8, x4 + w + 16, 16 * MArtScenery.Q + 6])
	for i2 in 9:
		MArtPixel.L(g, x4 - 10 + i2 * 9, 16 * MArtScenery.Q - i2 * 7, x4 + w + 10 - i2 * 9, 16 * MArtScenery.Q - i2 * 7, 1, W[1])
	MArtPixel.L(g, x4 - 16, 16 * MArtScenery.Q + 4, x4 + w * 0.5, 12 * MArtScenery.Q + 7, 3, W[2])
	MArtPixel.L(g, x4 + w * 0.5, 12 * MArtScenery.Q + 7, x4 + w + 16, 16 * MArtScenery.Q + 4, 3, W[2])
	var t = x4 + w * 0.5 - 34
	Scenery.planks(g, r, t, 8 * MArtScenery.Q, 68, 6 * MArtScenery.Q, dark, 0)
	MArtPixel.P(g, W[0], [t - 10, 8 * MArtScenery.Q + 4, t + 34, 4 * MArtScenery.Q, t + 78, 8 * MArtScenery.Q + 4])
	MArtPixel.L(g, t - 10, 8 * MArtScenery.Q + 3, t + 34, 4 * MArtScenery.Q, 3, W[2])
	MArtPixel.L(g, t + 36, 4 * MArtScenery.Q + 6, t + 43, 2 * MArtScenery.Q + 14, 4, W[1])
	MArtPixel.L(g, t + 27, 3 * MArtScenery.Q, t + 54, 3 * MArtScenery.Q + 8, 4, W[1])
	var ry = 10 * MArtScenery.Q
	MArtPixel.D(g, t + 34, ry, 19, MArtPalette.PAL.ink)
	MArtPixel.D(g, t + 34, ry, 17, MArtPalette.PAL.crimson[1])
	for i3 in 8:
		var a = i3 * MArtPixel.TAU_ / 8.0
		MArtPixel.D(g, t + 34 + cos(a) * 11, ry + sin(a) * 11, 3.5, MArtPalette.PAL.crimson[2] if i3 % 3 else MArtPalette.PAL.ink)
	MArtPixel.D(g, t + 34, ry, 5, MArtPalette.PAL.crimson[3])
	Scenery.window(g, r, x4 + 26, 18 * MArtScenery.Q, 28, 58, false)
	Scenery.window(g, r, x4 + w - 56, 18 * MArtScenery.Q, 28, 58, false)
	MArtPixel.R(g, x4 + w / 2.0 - 28, 19 * MArtScenery.Q - 8, 56, 104, W[2])
	MArtPixel.R(g, x4 + w / 2.0 - 23, 19 * MArtScenery.Q - 3, 46, 99, MArtPalette.PAL.ink)
	Scenery.web(g, x4 + w / 2.0 - 22, 19 * MArtScenery.Q - 2, 26)
	# Caballetes de las plataformas: postes, riostras y puntales
	var _f_post = func(cc = null, a2 = null, b = null):
		var x5 = cc * MArtScenery.Q + 11
		MArtPixel.R(g, x5, a2 * MArtScenery.Q, 10, (b - a2) * MArtScenery.Q, W[1])
		MArtPixel.R(g, x5, a2 * MArtScenery.Q, 2, (b - a2) * MArtScenery.Q, W[3])
		MArtPixel.R(g, x5 + 9, a2 * MArtScenery.Q, 1, (b - a2) * MArtScenery.Q, MArtPalette.PAL.ink)
		var y2 = a2 * MArtScenery.Q + 12
		while y2 < b * MArtScenery.Q - 8:
			MArtPixel.R(g, x5 + 3 + r.call() * 4, y2, 1, 7 + r.call() * 12, W[0])
			y2 += 24 + r.call() * 26
		MArtPixel.P(g, W[2], [x5 - 12, a2 * MArtScenery.Q + 10, x5, a2 * MArtScenery.Q + 24, x5, a2 * MArtScenery.Q + 30, x5 - 16, a2 * MArtScenery.Q + 10])
	var post = _f_post
	var _f_brace = func(a3 = null, b2 = null, y0 = null, y1 = null):
		MArtPixel.L(g, a3 * MArtScenery.Q + 16, y0 * MArtScenery.Q, b2 * MArtScenery.Q + 16, y1 * MArtScenery.Q, 4, W[0])
		MArtPixel.L(g, b2 * MArtScenery.Q + 16, y0 * MArtScenery.Q, a3 * MArtScenery.Q + 16, y1 * MArtScenery.Q, 4, W[0])
		MArtPixel.L(g, a3 * MArtScenery.Q + 16, y0 * MArtScenery.Q - 2, b2 * MArtScenery.Q + 16, y1 * MArtScenery.Q - 2, 1, W[2])
	var brace = _f_brace
	brace.call(23, 28, 12, 17)
	brace.call(23, 28, 17, 22)
	brace.call(34, 42, 18.4, 24)
	brace.call(61, 69, 13.4, 17)
	for p in [
		[6, 18, 22], [20, 18, 22], [23, 10, 22], [28, 10, 22], [31, 18, 22], [45, 18, 22], [34, 14, 24], [42, 14, 24], [48, 13, 22], [54, 13, 22],
		[57, 19, 22], [61, 13, 17], [69, 13, 17],
	]:
		post.callv(p.duplicate())
	# Cadalso de la campana
	for x6 in [35 * MArtScenery.Q + 26, 41 * MArtScenery.Q - 6]:
		MArtPixel.R(g, x6, 10 * MArtScenery.Q, 9, 4 * MArtScenery.Q, W[2])
		MArtPixel.R(g, x6, 10 * MArtScenery.Q, 2, 4 * MArtScenery.Q, W[4])
	MArtPixel.P(g, W[1], [34 * MArtScenery.Q + 20, 10 * MArtScenery.Q + 6, 38 * MArtScenery.Q + 16, 8 * MArtScenery.Q + 8, 42 * MArtScenery.Q + 12, 10 * MArtScenery.Q + 6])
	for i4 in 6:
		MArtPixel.L(g, 35 * MArtScenery.Q + i4 * 8, 10 * MArtScenery.Q - i4 * 7, 42 * MArtScenery.Q - i4 * 9, 10 * MArtScenery.Q - i4 * 7, 1, W[3])
	MArtPixel.L(g, 34 * MArtScenery.Q + 20, 10 * MArtScenery.Q + 4, 38 * MArtScenery.Q + 16, 8 * MArtScenery.Q + 8, 3, W[3])
	MArtPixel.L(g, 38 * MArtScenery.Q + 16, 8 * MArtScenery.Q + 8, 42 * MArtScenery.Q + 12, 10 * MArtScenery.Q + 4, 3, W[3])
	MArtPixel.R(g, 35 * MArtScenery.Q + 8, 10 * MArtScenery.Q - 2, 6 * MArtScenery.Q + 16, 8, W[3])
	MArtPixel.R(g, 35 * MArtScenery.Q + 8, 10 * MArtScenery.Q - 2, 6 * MArtScenery.Q + 16, 1, W[5])
	for _d2 in [[36.3, 26], [40.2, 34]]:
		var x7 = _d2[0]
		var l = _d2[1]
		MArtPixel.L(g, x7 * MArtScenery.Q, 14 * MArtScenery.Q + 10, x7 * MArtScenery.Q, 14 * MArtScenery.Q + 10 + l, 2, MArtPalette.PAL.sand[2])
		MArtPixel.O(g, x7 * MArtScenery.Q, 14 * MArtScenery.Q + 18 + l, 7, MArtPalette.PAL.sand[2], 0, MArtPixel.TAU_, 2)
		MArtPixel.R(g, x7 * MArtScenery.Q - 2, 14 * MArtScenery.Q + 6 + l, 5, 7, MArtPalette.PAL.sand[3])
	# Mina
	MArtPixel.R(g, 58 * MArtScenery.Q, 19 * MArtScenery.Q, 16 * MArtScenery.Q, 3 * MArtScenery.Q, "#0d0709")
	for i5 in 260:
		var x8 = 58 * MArtScenery.Q + r.call() * 16 * MArtScenery.Q
		var y3 = 19 * MArtScenery.Q + r.call() * 90
		MArtPixel.L(g, x8, y3, x8 + 4 + r.call() * 10, y3 + 2 + r.call() * 5, 1, U[0] if r.call() < 0.5 else U[1])
	for x9 in [60.2, 63.6, 66.6, 70.4]:
		var vx = x9 * MArtScenery.Q
		var vy = 19 * MArtScenery.Q + 20 + r.call() * 40
		for i6 in 5:
			MArtPixel.L(g, vx + i6 * 6, vy + sin(i6 * 2) * 6, vx + 6 + i6 * 6, vy + sin(i6 * 2 + 2) * 6, 2, JS.at(MArtPalette.PAL.violet, i6 % 2 + 1))
		MArtPixel.R(g, vx + 13, vy + 2, 2, 2, MArtPalette.PAL.violet[3])
	for i7 in range(59, 74, 4):
		MArtPixel.R(g, i7 * MArtScenery.Q, 19 * MArtScenery.Q, 10, 96, W[1])
		MArtPixel.R(g, i7 * MArtScenery.Q, 19 * MArtScenery.Q, 2, 96, W[3])
		MArtPixel.P(g, W[2], [
			i7 * MArtScenery.Q - 18, 19 * MArtScenery.Q, i7 * MArtScenery.Q + 28, 19 * MArtScenery.Q, i7 * MArtScenery.Q + 24, 19 * MArtScenery.Q + 9,
			i7 * MArtScenery.Q - 14, 19 * MArtScenery.Q + 8,
		])
		MArtPixel.L(g, i7 * MArtScenery.Q + 10, 19 * MArtScenery.Q + 30, i7 * MArtScenery.Q + 26, 19 * MArtScenery.Q + 8, 4, W[1])
	Scenery.web(g, 63 * MArtScenery.Q + 12, 19 * MArtScenery.Q + 10, 24)
	var x10 = 65 * MArtScenery.Q
	var y4 = 22 * MArtScenery.Q
	MArtPixel.P(g, MArtPalette.PAL.steel[1], [x10 - 24, y4 - 30, x10 + 26, y4 - 30, x10 + 19, y4 - 8, x10 - 17, y4 - 8])
	MArtPixel.R(g, x10 - 26, y4 - 32, 54, 3, MArtPalette.PAL.steel[2])
	for i8 in [-10, 12]:
		MArtPixel.D(g, x10 + i8, y4 - 6, 5, MArtPalette.PAL.steel[2])
		MArtPixel.D(g, x10 + i8, y4 - 6, 2, MArtPalette.PAL.ink)
	for i9 in 6:
		MArtPixel.D(g, x10 - 16 + i9 * 7, y4 - 33 - i9 % 2 * 3, 4, MArtPalette.PAL.violet[2] if i9 == 3 else U[2])
	# Tumbas en superficie y vegetación seca
	for x11 in [21.6, 27, 30.2, 46, 51, 55.4, 60.4, 64.6, 67.6, 72.4]:
		var px = x11 * MArtScenery.Q
		var y5 = (17 if x11 > 58 else 22) * MArtScenery.Q
		var k = r.call()
		MArtPixel.P(g, U[2], [px - 12, y5 + 2, px - 4, y5 - 5, px + 16, y5 - 6, px + 26, y5 + 2])
		if k < 0.5:
			MArtPixel.P(g, MArtPalette.PAL.steel[1], [px - 2, y5, px - 1, y5 - 24, px + 4, y5 - 31, px + 13, y5 - 31, px + 18, y5 - 24, px + 19, y5])
			MArtPixel.P(g, MArtPalette.PAL.steel[2], [px + 6, y5 - 31, px + 13, y5 - 31, px + 18, y5 - 24, px + 18, y5 - 3, px + 14, y5 - 22])
			MArtPixel.R(g, px + 7, y5 - 25, 2, 10, MArtPalette.PAL.ink)
			MArtPixel.R(g, px + 4, y5 - 22, 8, 2, MArtPalette.PAL.ink)
			MArtPixel.L(g, px + 1, y5 - 12, px + 8, y5 - 4, 1, MArtPalette.PAL.ink)
		else:
			MArtPixel.L(g, px + 8, y5, px + 5, y5 - 40, 5, W[2])
			MArtPixel.L(g, px - 6, y5 - 27, px + 18, y5 - 31, 5, W[2])
			MArtPixel.L(g, px - 6, y5 - 29, px + 18, y5 - 33, 1, W[4])
			MArtPixel.L(g, px + 1, y5 - 26, px + 10, y5 - 33, 2, MArtPalette.PAL.sand[2])
	var br = [null]
	var _f_br = func(x12 = null, y6 = null, a4 = null, l2 = null, w2 = null):
		if l2 < 5:
			return
		var nx = x12 + cos(a4) * l2
		var ny = y6 + sin(a4) * l2
		MArtPixel.L(g, x12, y6, nx, ny, max(1, w2), U[1])
		if w2 > 2:
			MArtPixel.L(g, x12 + w2 / 2.0, y6, nx + w2 / 2.0 - 1, ny, 1, U[3])
		br[0].call(nx, ny, a4 - 0.4 - r.call() * 0.4, l2 * 0.72, w2 - 2)
		br[0].call(nx, ny, a4 + 0.3 + r.call() * 0.5, l2 * 0.66, w2 - 2)
	br[0] = _f_br
	br[0].call(21.6 * MArtScenery.Q + 40, 22 * MArtScenery.Q, -1.7, 44, 10)
	br[0].call(3.6 * MArtScenery.Q, 22 * MArtScenery.Q, -1.4, 50, 10)
	Scenery.tiles(g, r)
	Scenery.canvas = c
	# Copia iluminada: los disparos y faroles revelan esta versión a través de una máscara
	var _d3 = MArtPixel.mkCanvas(c.width, c.height)
	var l3 = _d3[0]
	var lg = _d3[1]
	lg.drawImage(c, 0, 0)
	lg.globalCompositeOperation = "color-dodge"
	lg.fillStyle = "#a8764a"
	lg.fillRect(0, 0, c.width, c.height)
	lg.globalCompositeOperation = "lighter"
	lg.fillStyle = "#26130a"
	lg.fillRect(0, 0, c.width, c.height)
	lg.globalCompositeOperation = "destination-in"
	lg.drawImage(c, 0, 0)
	Scenery.lit = l3
	for k2 in JS.lista(lamps):
		Luz.reveal(g, JS.num(JS.g(k2, "x")) * MArtPixel.A, JS.num(JS.g(k2, "y")) * MArtPixel.A, 92, 0.62)
		Scenery.lantern(g, JS.num(JS.g(k2, "x")) * MArtPixel.A, JS.num(JS.g(k2, "y")) * MArtPixel.A)
	Scenery.stain = MArtPixel.mkCanvas(c.width, c.height)

static func tiles(g = null, r = null):
	var U = MArtPalette.PAL.earth
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.sand
	var open = func(x = null, y = null): return Mundo.at(x, y) != MWorld.ROCK
	var y = 0
	while y < MWorld.MH + 2:
		var x = 0
		while x < MWorld.MW:
			var t = MWorld.ROCK if y >= MWorld.MH else Mundo.at(x, y)
			var px = x * MArtScenery.Q
			var py = y * MArtScenery.Q
			if t == MWorld.ROCK:
				MArtPixel.R(g, px, py, MArtScenery.Q, MArtScenery.Q, U[0])
				# trama de buril
				for i in 6:
					var a = r.call() * 26
					var b = r.call() * 30
					var n = 3 + r.call() * 9
					MArtPixel.L(g, px + a, py + b, px + a + n * 0.8, py + b - n * 0.5, 1, U[1] if r.call() < 0.65 else MArtPalette.PAL.ink)
				if r.call() < 0.16:
					var sx = px + 4 + r.call() * 18
					var sy = py + 12 + r.call() * 12
					MArtPixel.P(g, U[2], [sx, sy, sx + 4, sy - 4, sx + 9, sy - 1, sx + 7, sy + 4, sx + 1, sy + 4])
					MArtPixel.L(g, sx + 1, sy - 1, sx + 5, sy - 4, 1, U[4])
			elif t == MWorld.CRATE:
				MArtPixel.R(g, px, py, MArtScenery.Q, MArtScenery.Q, MArtPalette.PAL.ink)
				MArtPixel.R(g, px + 1, py + 1, 30, 30, W[2])
				for i2 in range(7, 30, 7):
					MArtPixel.R(g, px + i2, py + 2, 1, 28, W[0])
				MArtPixel.L(g, px + 5, py + 5, px + 26, py + 26, 5, W[3])
				MArtPixel.L(g, px + 6, py + 3, px + 27, py + 24, 1, W[4])
				for _d in [[1, 1, 30, 5], [1, 26, 30, 5], [1, 1, 5, 30], [26, 1, 5, 30]]:
					var a2 = _d[0]
					var b2 = _d[1]
					var w = _d[2]
					var h = _d[3]
					MArtPixel.R(g, px + a2, py + b2, w, h, W[3])
				MArtPixel.R(g, px + 1, py + 1, 30, 1, S[4])
				MArtPixel.R(g, px + 1, py + 1, 1, 30, W[4])
				MArtPixel.R(g, px + 5, py + 6, 21, 1, W[0])
				for _d2 in [[3, 3], [27, 3], [3, 28], [27, 28]]:
					var a3 = _d2[0]
					var b3 = _d2[1]
					MArtPixel.R(g, px + a3, py + b3, 1, 1, MArtPalette.PAL.ink)
				if r.call() < 0.6:
					MArtPixel.P(g, MArtPalette.PAL.ink, [px + 18, py + 31, px + 21, py + 26, px + 25, py + 31])
			x += 1
		y += 1
	var y2 = 1
	while y2 < MWorld.MH:
		var x2 = 0
		while x2 < MWorld.MW:
			# superficie: costra, raíces, hierba y paredes
			if Mundo.at(x2, y2) != MWorld.ROCK:
				x2 += 1
				continue
			var px2 = x2 * MArtScenery.Q
			var py2 = y2 * MArtScenery.Q
			if x2 > 0 and open.call(x2 - 1, y2):
				for i3 in range(0, MArtScenery.Q, 2):
					MArtPixel.R(g, px2, py2 + i3, 2 + r.call() * 5, 2, U[3] if r.call() < 0.5 else U[2])
			if x2 < MWorld.MW - 1 and open.call(x2 + 1, y2):
				for i4 in range(0, MArtScenery.Q, 2):
					var n2 = 2 + r.call() * 5
					MArtPixel.R(g, px2 + MArtScenery.Q - n2, py2 + i4, n2, 2, U[2] if r.call() < 0.6 else U[3])
			if not open.call(x2, y2 - 1):
				x2 += 1
				continue
			for i5 in MArtScenery.Q:
				var h2 = int(6 + sin((px2 + i5) * 0.13) * 2 + r.call() * 4)
				MArtPixel.R(g, px2 + i5, py2, 1, h2, U[4])
				MArtPixel.R(g, px2 + i5, py2 + h2, 1, 2 + r.call() * 5, U[2])
				if r.call() < 0.5:
					MArtPixel.R(g, px2 + i5, py2 + 1 + r.call() * 4, 1, 1, S[2] if r.call() < 0.5 else U[2])
			MArtPixel.R(g, px2, py2, MArtScenery.Q, 1, S[4])
			MArtPixel.R(g, px2, py2 + 1, MArtScenery.Q, 1, S[2])
			if r.call() < 0.3:
				var a4 = px2 + r.call() * 26
				MArtPixel.L(g, a4, py2 + 8, a4 + r.call() * 14 - 7, py2 + 22 + r.call() * 8, 1, U[3])
			if r.call() < 0.45 and Mundo.at(x2, y2 - 1) == MWorld.AIR:
				var a5 = px2 + 5 + r.call() * 22
				for i6 in 5:
					MArtPixel.L(g, a5 + i6, py2 - 1, a5 + i6 * 3 - 6 + r.call() * 3, py2 - 5 - r.call() * 7, 1, S[2] if r.call() < 0.5 else S[1])
			if r.call() < 0.2:
				MArtPixel.R(g, px2 + r.call() * 28, py2 - 2, 3, 2, U[3])
			x2 += 1
		y2 += 1
	# seis tumbas bajo el pueblo
	for _d3 in [[8, 24.2], [16.5, 24.8], [26, 24], [48, 24.4], [55.5, 24.9], [64, 23.6]]:
		var x3 = JS.at(_d3, 0)
		var y3 = JS.at(_d3, 1)
		Scenery.coffin(g, r, x3 * MArtScenery.Q, y3 * MArtScenery.Q)
	for i7 in 26:
		var x4 = 2 + r.call() * 71
		var y4 = 23.4 + r.call() * 4
		if x4 > 32 and x4 < 45 and y4 < 25.4:
			continue
		Scenery.bone(g, x4 * MArtScenery.Q, y4 * MArtScenery.Q, i7 % 3)
	var y5 = 0
	while y5 < MWorld.MH:
		var x5 = 0
		while x5 < MWorld.MW:
			if Mundo.at(x5, y5) == MWorld.PLAT:
				# tablones de plataforma
				var px3 = x5 * MArtScenery.Q
				var py3 = y5 * MArtScenery.Q
				var e = Mundo.at(x5 + 1, y5) != MWorld.PLAT
				var s = Mundo.at(x5 - 1, y5) != MWorld.PLAT
				MArtPixel.R(g, px3, py3, MArtScenery.Q, 11, MArtPalette.PAL.ink)
				MArtPixel.R(g, px3, py3, MArtScenery.Q, 7, W[3])
				MArtPixel.R(g, px3, py3, MArtScenery.Q, 1, S[4])
				MArtPixel.R(g, px3, py3 + 1, MArtScenery.Q, 1, W[5])
				MArtPixel.R(g, px3, py3 + 7, MArtScenery.Q, 2, W[1])
				var j = int(5 + r.call() * 20)
				MArtPixel.R(g, px3 + j, py3 + 1, 1, 7, W[0])
				MArtPixel.R(g, px3 + j - 2, py3 + 3, 1, 1, MArtPalette.PAL.ink)
				MArtPixel.L(g, px3 + 2, py3 + 4, px3 + 5 + r.call() * 18, py3 + 4, 1, W[2])
				if r.call() < 0.3:
					MArtPixel.R(g, px3 + r.call() * 28, py3 + 9, 2, 2 + r.call() * 6, W[1])
				if r.call() < 0.15:
					MArtPixel.L(g, px3 + 12, py3 + 9, px3 + 14, py3 + 20 + r.call() * 10, 1, MArtPalette.PAL.sand[1])
				if e:
					MArtPixel.R(g, px3 + 30, py3 + 1, 2, 7, W[4])
				if s:
					MArtPixel.R(g, px3, py3 + 1, 2, 7, W[4])
			x5 += 1
		y5 += 1
	for x6 in range(33 * MArtScenery.Q, 44 * MArtScenery.Q, 19):
		MArtPixel.R(g, x6, 24 * MArtScenery.Q + 1, 12, 5, W[1])
		MArtPixel.R(g, x6, 24 * MArtScenery.Q + 1, 12, 1, W[3])
	MArtPixel.R(g, 33 * MArtScenery.Q, 24 * MArtScenery.Q - 3, 11 * MArtScenery.Q, 3, MArtPalette.PAL.steel[2])
	MArtPixel.R(g, 33 * MArtScenery.Q, 24 * MArtScenery.Q - 3, 11 * MArtScenery.Q, 1, MArtPalette.PAL.steel[4])
	for i8 in 40:
		MArtPixel.R(g, 33 * MArtScenery.Q + r.call() * 11 * MArtScenery.Q, 24 * MArtScenery.Q - 3, 5, 2, MArtPalette.PAL.ember[0])
	var m = Rotulos.dame("MINA", 26, MArtPalette.PAL.sand[2], { line = MArtPalette.PAL.ink, low = W[3] })
	Scenery.planks(g, r, 59 * MArtScenery.Q - 4, 17 * MArtScenery.Q + 24, m.width + 6, 32, [W[1], W[2], W[3]], 0)
	g.drawImage(m, 59 * MArtScenery.Q, 17 * MArtScenery.Q + 20)


# Mancha de tinta que queda pegada solo donde hay decorado
static func splat(x = null, y = null, size = null, col = null):
	if not MArtPalette.ART.stains or not JS.t(stain):
		return
	var n = size * 2 + 60
	var _t = tmp
	if not _t != null:
		Scenery.tmp = MArtPixel.mkCanvas(220, 220)
		_t = tmp
	var _d = _t
	var t = _d[0]
	var g = _d[1]
	if n > 220:
		return
	g.globalCompositeOperation = "source-over"
	g.clearRect(0, 0, 220, 220)
	var m = n / 2.0
	MArtPixel.star(g, col, m, m, size * 0.35, size * 0.8, 9, MArtPixel.vr.call() * 50)
	for i in 9:
		var a = MArtPixel.vrnd(0, MArtPixel.TAU_)
		var d = size * MArtPixel.vrnd(0.5, 1.2)
		MArtPixel.D(g, m + cos(a) * d, m + sin(a) * d, MArtPixel.vrnd(0.5, 2.6), col)
	for i2 in 3:
		MArtPixel.R(g, m + MArtPixel.vrnd(-size, size) * 0.4, m, 2, size * MArtPixel.vrnd(0.5, 1), col)
	var ox = floori(x - m + 0.5)
	var oy = floori(y - m + 0.5)
	g.globalCompositeOperation = "destination-in"
	g.drawImage(canvas, -ox, -oy)
	JS.put(JS.g(stain, 1), "globalAlpha", 0.8)
	JS.metodo(JS.g(stain, 1), "drawImage", [t, 0, 0, n, n, ox, oy, n, n])
	JS.put(JS.g(stain, 1), "globalAlpha", 1)

static func clean(k = 1):
	if k == null:
		k = 1
	var _d = stain if JS.t(stain) else []
	var c = JS.at(_d, 0)
	var g = JS.at(_d, 1)
	if not g != null:
		return
	if k >= 1:
		JS.metodo(g, "clearRect", [0, 0, JS.g(c, "width"), JS.g(c, "height")])
	else:
		JS.put(g, "globalCompositeOperation", "destination-out")
		JS.put(g, "fillStyle", "rgba(0,0,0," + JS.s(k) + ")")
		JS.metodo(g, "fillRect", [0, 0, JS.g(c, "width"), JS.g(c, "height")])
		JS.put(g, "globalCompositeOperation", "source-over")


# Objeto horneado una vez: fn dibuja con el origen en (40, 60)
static func item(key = null, fn = null):
	var _t = items
	if not _t != null:
		Scenery.items = {}
		_t = items
	var m = _t
	if not m.get(key) != null:
		var im = Recursos.frame("i:" + key)
		if im != null:
			m[key] = im
			return im
		var _d = MArtPixel.mkCanvas(80, 90)
		var c = _d[0]
		var g = _d[1]
		g.translate(40, 60)
		fn.call(g)
		m[key] = c
		if Sprites.spy:
			Sprites.spy.call("i:" + key, c)
	return m.get(key)

static func props(g = null, t = null, inside = null):
	var w = Mundo
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.steel
	if w.gateY < 48 and inside.call(58 * MArtScenery.Q, 20 * MArtScenery.Q, 60):
		var h = 96 - floori(w.gateY * MArtPixel.A + 0.5)
		var x = 58 * MArtScenery.Q
		var y = 19 * MArtScenery.Q
		MArtPixel.R(g, x, y, 32, h, "#0b060899")
		for i in 4:
			MArtPixel.R(g, x + i * 8 + 2, y, 4, h, S[2])
			MArtPixel.R(g, x + i * 8 + 2, y, 1, h, S[4])
			MArtPixel.P(g, S[2], [x + i * 8 + 2, y + h - 1, x + i * 8 + 6, y + h - 1, x + i * 8 + 4, y + h + 6 - (6 if h > 90 else 0)])
		for j in range(14, h, 28):
			MArtPixel.R(g, x, y + j, 32, 4, S[1])
			MArtPixel.R(g, x, y + j, 32, 1, S[3])
			for i2 in 4:
				MArtPixel.R(g, x + i2 * 8 + 3, y + j + 1, 2, 2, MArtPalette.PAL.ember[1])
	if w.at(68, 20) == MWorld.PLANKS and inside.call(68 * MArtScenery.Q, 20 * MArtScenery.Q, 60):
		for i3 in 6:
			var y2 = 19 * MArtScenery.Q + i3 * 16
			var k = i3 % 2
			MArtPixel.P(g, MArtPalette.PAL.ink, [68 * MArtScenery.Q - 5, y2, 69 * MArtScenery.Q + 5, y2 + 2, 69 * MArtScenery.Q + 4, y2 + 16, 68 * MArtScenery.Q - 4, y2 + 15])
			MArtPixel.P(g, JS.at(W, k + 2), [68 * MArtScenery.Q - 3 + k * 2, y2 + 1, 69 * MArtScenery.Q + 3, y2 + 3 - k, 69 * MArtScenery.Q + 2, y2 + 14, 68 * MArtScenery.Q - 3, y2 + 13])
			MArtPixel.L(g, 68 * MArtScenery.Q, y2 + 2, 69 * MArtScenery.Q, y2 + 3, 1, W[4])
			MArtPixel.L(g, 68 * MArtScenery.Q + 4, y2 + 8, 69 * MArtScenery.Q - 6, y2 + 7, 1, W[0])
			MArtPixel.R(g, 68 * MArtScenery.Q + 1, y2 + 6, 2, 2, S[3])
			MArtPixel.R(g, 69 * MArtScenery.Q - 3, y2 + 7, 2, 2, S[3])
	if w.bottle.get("on"):
		var _f = func(g2 = null):
			var x2 = 0
			var y3 = 0
			MArtPixel.P(g2, MArtPalette.PAL.ink, [x2 - 8, y3, x2 - 8, y3 - 17, x2 - 4, y3 - 21, x2 - 4, y3 - 30, x2 + 4, y3 - 30, x2 + 4, y3 - 21, x2 + 8, y3 - 17, x2 + 8, y3])
			MArtPixel.P(g2, MArtPalette.PAL.ember[1], [x2 - 6, y3 - 1, x2 - 6, y3 - 16, x2 - 2, y3 - 20, x2 - 2, y3 - 26, x2 + 2, y3 - 26, x2 + 2, y3 - 20, x2 + 6, y3 - 16, x2 + 6, y3 - 1])
			MArtPixel.R(g2, x2 - 6, y3 - 13, 12, 8, MArtPalette.PAL.bone[3])
			MArtPixel.R(g2, x2 - 2, y3 - 11, 4, 4, MArtPalette.PAL.ink)
			MArtPixel.R(g2, x2 - 2, y3 - 29, 4, 3, W[4])
			MArtPixel.R(g2, x2 - 5, y3 - 16, 2, 14, MArtPalette.PAL.ember[3])
		g.drawImage(Scenery.item("bottle", _f), w.bottle.get("x", NAN) * MArtPixel.A - 40, w.bottle.get("y", NAN) * MArtPixel.A - 60)
	if w.relic.get("on"):
		var x3 = w.relic.get("x", NAN) * MArtPixel.A
		var y4 = w.relic.get("y", NAN) * MArtPixel.A - 26 + sin(t * 3) * 3
		MArtPixel.star(g, MArtPalette.PAL.ember[0], x3, y4, 14, 22, 8, 2, t * 0.6)
		MArtPixel.O(g, x3, y4 - 2, 11, MArtPalette.PAL.ink, -0.8, 3.94, 6)
		MArtPixel.O(g, x3, y4 - 2, 10, MArtPalette.PAL.ember[3], -0.7, 3.84, 4)
		MArtPixel.O(g, x3, y4 - 2, 10, MArtPalette.PAL.ember[4], 1.6, 3.4, 1)
	if inside.call(w.target.get("x", NAN) * MArtPixel.A, w.target.get("y", NAN) * MArtPixel.A, 160):
		var x4 = w.target.get("x", NAN) * MArtPixel.A
		var y5 = w.target.get("y", NAN) * MArtPixel.A
		var B = MArtPalette.PAL.bone
		MArtPixel.R(g, x4 - 3, y5, 6, 17 * MArtScenery.Q - y5, W[1])
		MArtPixel.R(g, x4 - 3, y5, 1, 17 * MArtScenery.Q - y5, W[3])
		MArtPixel.D(g, x4, y5, 18, MArtPalette.PAL.ink)
		if w.target.get("hit"):
			MArtPixel.D(g, x4, y5, 16, W[1])
			MArtPixel.D(g, x4, y5, 10, W[2])
			MArtPixel.star(g, MArtPalette.PAL.ink, x4, y5, 2, 11, 6, 4)
		else:
			for _d in [[16, B[2]], [12, MArtPalette.PAL.crimson[2]], [8, B[3]], [4, MArtPalette.PAL.crimson[3]]]:
				var q = _d[0]
				var c = _d[1]
				MArtPixel.D(g, x4, y5, q, c)
			MArtPixel.L(g, x4 - 14, y5 - 6, x4 - 5, y5 - 3, 1, B[0])
			MArtPixel.R(g, x4 + 6, y5 + 7, 2, 2, MArtPalette.PAL.ink)
			if fmod(t, 1.2) < 0.6:
				MArtPixel.O(g, x4, y5, 21, MArtPalette.PAL.ember[3], 0, MArtPixel.TAU_, 2)
	if inside.call(w.bell.get("x", NAN) * MArtPixel.A, w.bell.get("y", NAN) * MArtPixel.A, 80):
		# campana
		var b = w.bell
		var sw = sin(t * 9) * b.get("swing", NAN) * 14
		var on = b.get("cd", NAN) <= 0
		var C = [MArtPalette.PAL.wood[2], MArtPalette.PAL.sand[2], MArtPalette.PAL.sand[3], MArtPalette.PAL.sand[5]] if on else [S[0], S[1], S[2], S[3]]
		var x5 = b.get("x", NAN) * MArtPixel.A
		var y6 = b.get("y", NAN) * MArtPixel.A
		MArtPixel.L(g, x5, 10 * MArtScenery.Q + 6, x5 + sw * 0.4, y6 - 20, 3, W[4])
		MArtPixel.R(g, x5 - 8, 10 * MArtScenery.Q + 4, 17, 5, S[1])
		var e = func(i4 = null): return 5 + i4 * 1.6 if i4 < 5 else 13 + (i4 - 5) * 0.12 + pow((i4 - 5) / 20.0, 3) * 3 if i4 < 25 else 18 + (i4 - 25) * 0.9
		for i4 in range(-1, 34):
			var q2 = e.call(max(0, i4))
			var ox = x5 + sw * (i4 + 14) / 40.0
			MArtPixel.R(g, ox - q2 - 2, y6 - 19 + i4, q2 * 2 + 4, 1, MArtPalette.PAL.ink)
		for i5 in 32:
			var q3 = e.call(i5)
			var ox2 = x5 + sw * (i5 + 14) / 40.0
			MArtPixel.R(g, ox2 - q3, y6 - 18 + i5, q3 * 2, 1, C[1])
			MArtPixel.R(g, ox2 - q3 * 0.2, y6 - 18 + i5, q3 * 1.2, 1, C[2])
			MArtPixel.R(g, ox2 + q3 * 0.45, y6 - 18 + i5, 3, 1, C[3])
			if i5 == 9 or i5 == 24:
				MArtPixel.R(g, ox2 - q3, y6 - 18 + i5, q3 * 2, 2, C[0])
		MArtPixel.L(g, x5 - 5 + sw * 0.6, y6 - 4, x5 - 1 + sw * 0.7, y6 + 6, 1, MArtPalette.PAL.ink)
		MArtPixel.D(g, x5 + sw * 1.5, y6 + 17, 4, MArtPalette.PAL.ink)
		MArtPixel.D(g, x5 + sw * 1.5, y6 + 17, 2.5, S[2])
		if Juego.mode == "play" and Juego.wave == 0:
			var ay = y6 + 40 + sin(t * 5) * 5
			MArtPixel.P(g, MArtPalette.PAL.ink, [x5, ay - 5, x5 + 15, ay + 13, x5 + 6, ay + 13, x5 + 6, ay + 25, x5 - 6, ay + 25, x5 - 6, ay + 13, x5 - 15, ay + 13])
			MArtPixel.P(g, MArtPalette.PAL.ember[3], [x5, ay - 1, x5 + 10, ay + 11, x5 + 3, ay + 11, x5 + 3, ay + 22, x5 - 3, ay + 22, x5 - 3, ay + 11, x5 - 10, ay + 11])
	Scenery.barrels(g, inside)

static func barrels(g = null, inside = null):
	var S = MArtPalette.PAL.steel
	for k in Mundo.barrels:
		if k.get("on") and inside.call(k.get("x", NAN) * MArtPixel.A, k.get("y", NAN) * MArtPixel.A, 40):
			var _f = func(g2 = null):
				var x = 0
				var y = 0
				var hot = k.get("fuse", NAN) > 0
				MArtPixel.P(g2, MArtPalette.PAL.ink, [x - 13, y, x - 15, y - 10, x - 15, y - 25, x - 12, y - 35, x + 12, y - 35, x + 15, y - 25, x + 15, y - 10, x + 13, y])
				MArtPixel.P(g2, MArtPalette.PAL.ember[4] if hot else MArtPalette.PAL.crimson[1], [x - 11, y - 1, x - 13, y - 10, x - 13, y - 25, x - 10, y - 33, x + 10, y - 33, x + 13, y - 25, x + 13, y - 10, x + 11, y - 1])
				if hot:
					return
				MArtPixel.P(g2, MArtPalette.PAL.crimson[2], [x, y - 1, x, y - 33, x + 10, y - 33, x + 13, y - 25, x + 13, y - 10, x + 11, y - 1])
				MArtPixel.R(g2, x + 7, y - 31, 2, 29, MArtPalette.PAL.crimson[3])
				for u in [-28, -9]:
					MArtPixel.R(g2, x - 14, y + u, 28, 4, S[1])
					MArtPixel.R(g2, x + 2, y + u, 11, 1, S[3])
				for u2 in [-6, 0]:
					MArtPixel.R(g2, x + u2, y - 32, 1, 31, MArtPalette.PAL.crimson[0])
				MArtPixel.P(g2, MArtPalette.PAL.bone[3], [x - 6, y - 21, x - 3, y - 24, x + 4, y - 24, x + 7, y - 20, x + 5, y - 15, x + 3, y - 12, x - 3, y - 12, x - 5, y - 15])
				MArtPixel.R(g2, x - 4, y - 19, 3, 3, MArtPalette.PAL.ink)
				MArtPixel.R(g2, x + 2, y - 19, 3, 3, MArtPalette.PAL.ink)
				MArtPixel.R(g2, x - 1, y - 14, 1, 2, MArtPalette.PAL.ink)
				MArtPixel.R(g2, x + 1, y - 14, 1, 2, MArtPalette.PAL.ink)
				MArtPixel.L(g2, x + 3, y - 34, x + 7, y - 40, 1, MArtPalette.PAL.sand[3])
			g.drawImage(Scenery.item("barrel!" if k.get("fuse", NAN) > 0 else "barrel", _f), floori(k.get("x", NAN) * MArtPixel.A + 0.5) - 40, floori(k.get("y", NAN) * MArtPixel.A + 0.5) - 60)

## Banda de niebla tramada
static func niebla() -> El:
	var W: int = MArtScenery.SW
	var B: Array = MArtScenery.BAYER
	var k := Color.html(MArtPalette.PAL.sand[2])
	var tono := PackedByteArray([k.r8, k.g8, k.b8, 130]).decode_s32(0)
	return Hornos.lamina(W, 110, func(y: int) -> PackedByteArray:
		var d := PackedInt32Array()
		d.resize(W)
		var t := TAU / W
		var s := sin(y / 110.0 * PI)
		for x in W:
			var n := sin(x * t * 3 + y * 0.05) + sin(x * t * 7 - y * 0.03) * 0.7 + sin(x * t * 17) * 0.3
			if s * (0.55 + n * 0.28) * 16 > B[(y & 3) * 4 + (x & 3)] + 2: d[x] = tono
		return d.to_byte_array())
