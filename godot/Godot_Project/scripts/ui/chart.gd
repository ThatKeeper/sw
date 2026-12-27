class_name Chart
extends RefCounted
## EL MAPA. Carta de agrimensor sobre papel viejo: lo andado va a tinta, lo que se adivina a trazos y lo que falta, en blanco.
# «Chart» en js/ui/mapa.js

static var CW = 32
static var CH = 24
static var Y0 = -2
static var X1 = 57
static var Y1 = 16
static var PAD = 22
static var zoom = 1
static var Z
# Lo que Sexto apunta a lápiz sobre la carta: [sala, condición, texto, dx, dy]
static var NOTES
static var track
static var sheet
static var stop
static var w:
	get:
		return _get_w()
static var h:
	get:
		return _get_h()


static func _arranca():
	Z = {
		polvo = ["#c9a062", "#6e4522"], entranas = ["#a791ab", "#4d2a5c"], consagrada = ["#9eae97", "#3c4f45"], linea = ["#a9a78f", "#4a4632"],
		direccion = ["#9aa0b8", "#2f3560"], linde = ["#d99a68", "#8c2f1a"], desague = ["#8fb3ac", "#1f5a58"],
	 }
	NOTES = [
		["patibulo", "jefe_cuervo", "Cuervo. Lo siento.", 20, -58], ["despacho", "k_sello", "huele a tinta", 0, 30],
		["nave", "f_registro", "28 de junio", 10, -20], ["observatorio", "f_hora", "aún parado", 0, -20],
		["terminal", "f_direccion", "fin de la vía", 0, -20], ["vestibulo", "f_direccion", "las doce, siempre", 116, -22],
		["mirador", "f_libros", "por aquí se fue ella", 80, -20], ["aliviadero", "f_vado", "lo último", 62, -10],
	]


static func _get_w():
	return X1 * CW + PAD * 2

static func _get_h():
	return (Y1 - Y0) * CH + PAD * 2 + 34

static func X(v = null):
	return PAD + JS.num(v) * CW

static func Y(v = null):
	return PAD + 8 + (JS.num(v) - Y0) * CH

# Qué se sabe de una sala: 'visto', 'mapa' (comprado), 'cerca' (se adivina desde al lado) o nada
static func know(r = null):
	var S = Campana.S
	var _t2
	if JS.g(S.get("seen"), r.get("id")):
		_t2 = "visto"
	else:
		var _t
		if Asist.map or Campana.has_("mapa_" + JS.s(r.get("zone"))):
			_t = "mapa"
		else:
			var _f = func(e = null):
				var a = Salas.across(r, e)
				return JS.g(S.get("seen"), a.get("room").get("id")) if a != null else a
			_t = "cerca" if JS.metodo(Salas.exits(r), "some", [_f]) else ""
		_t2 = _t
	return _t2

static func shut(r = null):
	var ops = Salas.parse(r.get("ops"))
	return ops.any(func(o = null): return JS.at(o, 0) == "G" and not Campana.has_(JS.at(o, 1)) and not JS.at(o, 1).begins_with("futuro") and not JS.at(o, 1).begins_with("amb")) or ops.any(func(o = null): return (JS.at(o, 0) == "K" or JS.at(o, 0) == "Z") and not Campana.has_((((("roto:" + r.get("id")) + ":") + JS.at(o, 1)) + "_") + JS.at(o, 2)))

static func icons(r = null, k = null, goals = null):
	var L = []
	var obj = Salas.parse(r.get("obj"))
	if k == "visto":
		if r.get("future"):
			L.append("futuro")
		if r.get("town"):
			L.append("pueblo")
		if obj.any(func(o = null): return JS.at(o, 0) == "rest"):
			L.append("descanso")
		if r.get("boss") != null and not Campana.has_("jefe_" + r.get("boss").get("id")):
			L.append("jefe")
		if Chart.shut(r):
			L.append("cierre")
	if goals.get(r.get("id")) != null:
		L.append("sigue" if r.get("id") == track else "meta" if goals.get(r.get("id")) else "encargo")
	return L

static func icon(g = null, k = null, x = null, y = null):
	var I = "#2c1a13"
	var B = "#f0e3bd"
	var C = "#8c1a22"
	if k == "descanso":
		MArtPixel.R(g, x - 3, y - 3, 6, 9, I)
		MArtPixel.R(g, x - 2, y - 2, 4, 7, B)
		MArtPixel.P(g, C, [x, y - 8, x + 3, y - 4, x - 3, y - 4])
	elif k == "pueblo":
		MArtPixel.P(g, I, [x - 8, y, x, y - 8, x + 8, y])
		MArtPixel.R(g, x - 6, y, 12, 6, I)
		MArtPixel.R(g, x - 4, y, 8, 5, B)
		MArtPixel.R(g, x - 1, y + 1, 3, 4, I)
	elif k == "jefe":
		MArtPixel.D(g, x, y - 1, 6, I)
		MArtPixel.D(g, x, y - 1, 4.5, C)
		MArtPixel.R(g, x - 3, y - 2, 2, 2, B)
		MArtPixel.R(g, x + 1, y - 2, 2, 2, B)
		MArtPixel.R(g, x - 2, y + 3, 4, 3, C)
	elif k == "meta" or k == "sigue":
		if k == "sigue":
			MArtPixel.D(g, x, y, 9, C)
		MArtPixel.star(g, I, x, y, 4, 9, 5, 0, -1.57)
		MArtPixel.star(g, B if k == "sigue" else "#d9a24a", x, y, 2.5, 6.5, 5, 0, -1.57)
	elif k == "encargo":
		MArtPixel.D(g, x, y, 5.5, I)
		MArtPixel.D(g, x, y, 4, "#c794dc")
	elif k == "cierre":
		MArtPixel.R(g, x - 5, y - 2, 10, 8, I)
		MArtPixel.O(g, x, y - 3, 3.5, I, PI, MArtPixel.TAU_, 2)
		MArtPixel.R(g, x - 1, y, 2, 3, B)
	elif k == "futuro":
		MArtPixel.L(g, x - 5, y - 5, x + 5, y + 5, 2, C)
		MArtPixel.L(g, x + 5, y - 5, x - 5, y + 5, 2, C)

static func here():
	var r = MRooms.ROOMS.get(JS.k(JS.g(Campana.S.get("rest"), "room"))) if Campana.room.get("trial") else Campana.room
	var p = Juego.player
	var all = MRooms.ROOMS.values().filter(func(q = null): return not q.get("inside"))
	if r.get("inside"):
		var o = JS.busca(all, func(q = null): return Salas.parse(q.get("obj")).any(func(d = null): return JS.at(d, 0) == "door" and JS.at(d, 1) == r.get("id")))
		var d2 = JS.busca(Salas.parse(o.get("obj")), func(d3 = null): return JS.at(d3, 1) == r.get("id"))
		return [Chart.X(o.get("x", NAN) + float(JS.num(JS.at(d2, 2))) / MRooms.CW), Chart.Y(o.get("y", NAN) + float(JS.num(JS.at(d2, 3))) / MRooms.CH), o.get("id")]
	return [
		Chart.X(r.get("x", NAN) + (float(p.x) / MWorld.T / 76.0 * 2 if r.get("arena") else float(p.x) / MWorld.T / MRooms.CW)),
		Chart.Y(r.get("y", NAN) + (0.75 if r.get("arena") else float(p.y) / MWorld.T / MRooms.CH)), r.get("id"),
	]

# El papel solo se dibuja una vez: bordes comidos, pliegues, manchas de café y de otra cosa
static func paper():
	if sheet:
		return sheet
	var w2 = w
	var h2 = h
	var _d = MArtPixel.mkCanvas(w2, h2, true)
	var c = _d[0]
	var g = _d[1]
	var r = MArtPixel.seeded(9)
	var E = []
	for x in range(0, w2 + 1, 11):
		E.append_array([x, 2 + r.call() * 5 + (7 if r.call() < 0.06 else 0)])
	for y in range(0, h2 + 1, 11):
		E.append_array([w2 - 2 - r.call() * 5 - (8 if r.call() < 0.06 else 0), y])
	for x2 in range(w2, -1, -11):
		E.append_array([x2, h2 - 2 - r.call() * 5 - (8 if r.call() < 0.07 else 0)])
	for y2 in range(h2, -1, -11):
		E.append_array([2 + r.call() * 5 + (8 if r.call() < 0.06 else 0), y2])
	MArtPixel.P(g, "#cdb98d", E)
	g.globalCompositeOperation = "source-atop"
	for i in 5200:
		MArtPixel.R(g, r.call() * w2, r.call() * h2, 1 + r.call() * 7, 1, "#c5b083" if r.call() < 0.5 else "#d6c49a")
	for i2 in 1500:
		var e = int(r.call() * 4)
		var d = r.call() * r.call() * 30
		MArtPixel.R(g, r.call() * w2 if e < 2 else d if e == 2 else w2 - d, (d if e else h2 - d) if e < 2 else r.call() * h2, 2 + r.call() * 5, 1, "#8a6c43" if r.call() < 0.4 else "#ae9565")
	var _f_ring = func(x3 = null, y3 = null, q = null, a = null, b = null):
		for i3 in 3:
			MArtPixel.O(g, x3 + i3 * 0.7, y3, q - i3 * 2, JS.at(["#9c7b4c", "#a98a59", "#b99c6b"], i3), a, b, 1)
	var ring = _f_ring
	ring.call(w2 * 0.63, h2 * 0.88, 44, 0.4, 5.6)
	ring.call(w2 * 0.655, h2 * 0.9, 42, 2, 5)
	for _d2 in [[w2 * 0.045, h2 * 0.2, 9], [w2 * 0.05, h2 * 0.255, 5], [w2 * 0.058, h2 * 0.23, 3], [w2 * 0.04, h2 * 0.29, 2]]:
		var x4 = _d2[0]
		var y4 = _d2[1]
		var q2 = _d2[2]
		MArtPixel.D(g, x4, y4, q2, "#8c4a34")
		MArtPixel.D(g, x4 - 1, y4 - 1, q2 * 0.7, "#9b5a40")
	# Cuadrícula de agrimensor y pliegues con su sombra
	var x5 = 0
	while x5 < w2:
		for y5 in range(0, h2, 4):
			MArtPixel.R(g, x5 + PAD, y5, 1, 1, "#a8926a")
		x5 += CW * 4
	var y6 = PAD + 8
	while y6 < h2:
		for x6 in range(0, w2, 4):
			MArtPixel.R(g, x6, y6, 1, 1, "#a8926a")
		y6 += CH * 4
	for i4 in range(1, 8):
		var x7 = floori(w2 * i4 / 8.0 + 0.5)
		var s = i4 % 2
		for d2 in 16:
			g.globalAlpha = 0.1 * (1 - d2 / 16.0)
			MArtPixel.R(g, x7 - d2 if s else x7 + d2, 0, 1, h2, "#2c1a13")
		g.globalAlpha = 1
		MArtPixel.R(g, x7, 0, 1, h2, "#a48d61")
		MArtPixel.R(g, x7 + (1 if s else -1), 0, 1, h2, "#e2d3aa")
		for y7 in [h2 / 2.0]:
			MArtPixel.P(g, "#a48d61", [x7 - 4, y7, x7, y7 - 3, x7 + 4, y7, x7, y7 + 3])
			MArtPixel.R(g, x7 - 1, y7 - 1, 2, 2, "#4a3520")
	MArtPixel.R(g, 0, h2 / 2.0, w2, 1, "#a48d61")
	MArtPixel.R(g, 0, h2 / 2.0 + 1, w2, 1, "#e2d3aa")
	Chart.sheet = c
	return c

static func box(g = null, x = null, y = null, w2 = null, h2 = null, col = null):
	MArtPixel.R(g, x, y, w2, 1, col)
	MArtPixel.R(g, x, y + h2 - 1, w2, 1, col)
	MArtPixel.R(g, x, y, 1, h2, col)
	MArtPixel.R(g, x + w2 - 1, y, 1, h2, col)

# Una sala vista: el terreno de verdad, entintado, sobre una aguada del color de la región
static func room(g = null, r = null):
	var cw = CW
	var ch = CH
	var _d = Z.get(r.get("zone"))
	var fill = JS.at(_d, 0)
	var ink = JS.at(_d, 1)
	var x0 = Chart.X(r.get("x"))
	var y0 = Chart.Y(r.get("y"))
	var W = r.get("w", NAN) * cw
	var H = r.get("h", NAN) * ch
	var s = MArtPixel.seeded(r.get("x", NAN) * 31 + r.get("y", NAN) * 7 + 3)
	var dark = 0.16 if Salas.sky(r) else 0.3
	g.globalAlpha = 0.85
	MArtPixel.R(g, x0 + 1, y0 + 1, W - 2, H - 2, fill)
	g.globalAlpha = 0.14
	for i in range(ceili(W * H / 60.0)):
		MArtPixel.R(g, x0 + 2 + s.call() * (W - 9), y0 + 2 + s.call() * (H - 4), 3 + s.call() * 5, 1, ink if s.call() < 0.6 else "#f6e9c4")
	g.globalAlpha = dark * 0.5
	for i2 in 3:
		Chart.box(g, x0 + 2 + i2, y0 + 2 + i2, W - 4 - i2 * 2, H - 4 - i2 * 2, ink)
	g.globalAlpha = 1
	if r.get("arena"):
		MArtPixel.R(g, x0 + 1, y0 + H - 13, W - 2, 12, ink)
		for i3 in 6:
			MArtPixel.R(g, x0 + 8 + i3 * 9, y0 + H - 18, 3, 5, ink)
	else:
		var _d2 = Materiales.model(r)
		var m = _d2.get("m")
		var MW2 = _d2.get("W")
		var MH2 = _d2.get("H")
		var k = float(ch) / MRooms.CH
		var at = func(x = null, y = null): return JS.at(m, min(MH2 - 1, y) * MW2 + x)
		for py in H:
			var ty = min(MH2 - 1, int(py / k))
			for x2 in range(ceili(MW2)):
				var v = at.call(x2, ty)
				if v == 1:
					var up = ty > 0 and at.call(x2, ty - 1) != 1 and (py == 0 or (py - 1) / k < ty)
					g.globalAlpha = 1 if up else 0.5 + (0.22 if x2 + py & 3 == 0 else 0)
					MArtPixel.R(g, x0 + x2, y0 + py, 1, 1, ink)
				elif v == 2 and (py == 0 or int((py - 1) / k) < ty):
					g.globalAlpha = 0.8
					MArtPixel.R(g, x0 + x2, y0 + py, 1, 1, ink)
		g.globalAlpha = 1
	var _f_wob = func(ax = null, ay = null, bx = null, by = null):
		var n = max(2, int(JS.hypot(bx - ax, by - ay) / 12.0))
		var px = ax
		var py2 = ay
		for i4 in range(1, n + 1):
			var e = 0 if i4 == n else 1
			var X2 = ax + float((bx - ax) * i4) / n + (s.call() - 0.5) * 1.6 * e
			var Y2 = ay + float((by - ay) * i4) / n + (s.call() - 0.5) * 1.6 * e
			MArtPixel.L(g, px, py2, X2, Y2, 1, ink)
			px = X2
			py2 = Y2
	var wob = _f_wob
	wob.call(x0, y0, x0 + W + 1, y0)
	wob.call(x0 + W, y0 - 1, x0 + W, y0 + H)
	wob.call(x0 + W + 1, y0 + H, x0 - 1, y0 + H)
	wob.call(x0, y0 + H, x0, y0)

static func draw(c = null):
	var all = MRooms.ROOMS.values().filter(func(r = null): return not r.get("inside"))
	c.width = w
	var w2 = c.width
	c.height = h
	var h2 = c.height
	var g = c.getContext("2d")
	var S = Campana.S
	var cw = CW
	var ch = CH
	var goals = Missions.goals()
	var rr = MArtPixel.seeded(19)
	var m = Chron.track
	var st = JS.at(m.get("steps"), Missions.step(m)) if m != null else m
	Chart.track = JS.at(st, 1) if st != null else st
	g.drawImage(Chart.paper(), 0, 0)
	# Sierra, matojos y agua donde no hay salas
	var _f_free = func(x = null, y = null, q = 14):
		if q == null:
			q = 14
		return all.all(func(r = null): return x < Chart.X(r.get("x")) - q or x > Chart.X(r.get("x", NAN) + r.get("w", NAN)) + q or y < Chart.Y(r.get("y")) - q or y > Chart.Y(r.get("y", NAN) + r.get("h", NAN)) + q)
	var free = _f_free
	var I2 = "#a08a60"
	var _f_hill = func(x2 = null, y2 = null, z = null):
		MArtPixel.L(g, x2 - z, y2 + z * 0.6, x2, y2 - z * 0.7, 1, I2)
		MArtPixel.L(g, x2, y2 - z * 0.7, x2 + z * 1.1, y2 + z * 0.6, 1, I2)
		for i in range(1, 4):
			MArtPixel.L(g, x2 + z * i * 0.2, y2 - z * 0.7 + z * i * 0.22, x2 + z * i * 0.26 + 1, y2 + z * 0.5, 1, "#b39d70")
	var hill = _f_hill
	for i2 in 190:
		var x3 = 26 + rr.call() * (w2 - 52)
		var y3 = 26 + rr.call() * (h2 - 60)
		var z2 = 6 + rr.call() * 9
		if not free.call(x3, y3, 16) or x3 > w2 * 0.72 and y3 > h2 * 0.62 or x3 < w2 * 0.2 and y3 > h2 * 0.72:
			continue
		if x3 > w2 * 0.7 and rr.call() < 0.55:
			MArtPixel.L(g, x3, y3 + 4, x3, y3 - 4, 1, I2)
			MArtPixel.L(g, x3 - 3, y3 - 1, x3 - 3, y3 - 3, 1, I2)
			MArtPixel.L(g, x3 - 3, y3, x3, y3, 1, I2)
			MArtPixel.L(g, x3, y3 + 1, x3 + 3, y3 + 1, 1, I2)
			MArtPixel.L(g, x3 + 3, y3 + 1, x3 + 3, y3 - 2, 1, I2)
		else:
			hill.call(x3, y3, z2)
	for i3 in 46:
		var x4 = Chart.X(rr.call() * 9.4)
		var y4 = Chart.Y(9.4 + rr.call() * 5.4)
		if free.call(x4, y4, 8):
			MArtPixel.L(g, x4 - 6, y4, x4 - 2, y4 - 2, 1, "#7f9c93")
			MArtPixel.L(g, x4 - 2, y4 - 2, x4 + 2, y4, 1, "#7f9c93")
			MArtPixel.L(g, x4 + 2, y4, x4 + 6, y4 - 2, 1, "#7f9c93")
	for r2 in all:
		# salas
		var k = Chart.know(r2)
		if not k:
			continue
		if k == "visto":
			Chart.room(g, r2)
			continue
		var ink = JS.at(Z.get(r2.get("zone")), 1)
		var x5 = Chart.X(r2.get("x")) + 2
		var y5 = Chart.Y(r2.get("y")) + 2
		var W = r2.get("w", NAN) * cw - 4
		var H = r2.get("h", NAN) * ch - 4
		var c2 = ink if k == "mapa" else "#9a8560"
		for i4 in range(0, W, 6):
			MArtPixel.R(g, x5 + i4, y5, 3, 1, c2)
			MArtPixel.R(g, x5 + i4, y5 + H - 1, 3, 1, c2)
		for i5 in range(0, H, 6):
			MArtPixel.R(g, x5, y5 + i5, 1, 3, c2)
			MArtPixel.R(g, x5 + W - 1, y5 + i5, 1, 3, c2)
		if k == "cerca":
			Materiales.type(g, "?", x5 + W / 2.0, y5 + H / 2.0, { size = 15, col = "#8a7550", font = "v-kalam" })
	# Pasos: abiertos si se conoce el otro lado, en rojo si falta por mirar
	for r3 in all:
		if JS.g(S.get("seen"), r3.get("id")):
			for e in JS.lista(Salas.exits(r3)):
				var a = Salas.across(r3, e)
				if not a != null:
					continue
				var v = JS.eq(JS.g(e, "side"), "L") or JS.eq(JS.g(e, "side"), "R")
				var px = Chart.X(r3.get("x", NAN) + (0 if JS.eq(JS.g(e, "side"), "L") else r3.get("w"))) if v else Chart.X(JS.mas(r3.get("x"), JS.g(e, "n"))) + cw / 2.0
				var py = Chart.Y(JS.mas(r3.get("y"), JS.g(e, "n"))) + ch * 0.62 if v else Chart.Y(r3.get("y", NAN) + (0 if JS.eq(JS.g(e, "side"), "U") else r3.get("h")))
				var seen = JS.g(S.get("seen"), a.get("room").get("id"))
				if seen:
					MArtPixel.R(g, px - (2 if v else 4), py - (5 if v else 2), 5 if v else 9, 9 if v else 5, JS.at(Z.get(r3.get("zone")), 0))
				else:
					var q2 = { L = [-1, 0], R = [1, 0], U = [0, -1], D = [0, 1] }.get(JS.k(JS.g(e, "side")))
					MArtPixel.P(g, "#8c1a22", [px + JS.at(q2, 0) * 8, py + JS.at(q2, 1) * 8, px - JS.at(q2, 1) * 5, py - JS.at(q2, 0) * 5, px + JS.at(q2, 1) * 5, py + JS.at(q2, 0) * 5])
	for r4 in all:
		var k2 = Chart.know(r4)
		if not k2 and goals.get(r4.get("id")) == null:
			continue
		var L = Chart.icons(r4, k2, goals)
		var cx = Chart.X(r4.get("x", NAN) + r4.get("w", NAN) / 2.0)
		var cy = Chart.Y(r4.get("y", NAN) + r4.get("h", NAN) / 2.0) - 1
		for i6 in L.size():
			var q3 = L[i6]
			var n = max(1, floori((r4.get("w", NAN) * cw - 4) / 18.0))
			var row = floori(float(i6) / n)
			var col = i6 % n
			var inRow = min(n, L.size() - row * n)
			Chart.icon(g, q3, cx + (col - (inRow - 1) / 2.0) * 18, cy + (row - (ceili(float(L.size()) / n) - 1) / 2.0) * 16)
	# Nombre de cada región, solo si se ha pisado, y lo que Sexto ha ido apuntando a lápiz
	for _d in [
		["polvo", 4.6, -1.1, 26], ["entranas", 5.6, 14.6, 26], ["consagrada", 21.6, -1.3, 26], ["linea", 33.4, 12, 22], ["direccion", 48.4, 10.4, 22],
		["linde", 47, 4.1, 26], ["desague", 4.4, 9.9, 22],
	]:
		var z3 = _d[0]
		var x6 = _d[1]
		var y6 = _d[2]
		var q4 = _d[3]
		if all.any(func(r5 = null): return JS.g(S.get("seen"), r5.get("id")) if r5.get("zone") == z3 else r5.get("zone") == z3):
			Materiales.type(g, MCampaignCamp.ZONES.get(z3), Chart.X(x6), Chart.Y(y6), { size = q4, col = JS.at(Z.get(z3), 1) })
	for _d2 in NOTES:
		var id = _d2[0]
		var cond = _d2[1]
		var txt = _d2[2]
		var dx = _d2[3]
		var dy = _d2[4]
		var r6 = MRooms.ROOMS.get(id)
		if not r6 != null or not JS.g(S.get("seen"), id) or not Campana.has_(cond):
			continue
		var x7 = Chart.X(r6.get("x", NAN) + r6.get("w", NAN) / 2.0) + dx
		var y7 = Chart.Y(r6.get("y", NAN) + r6.get("h", NAN) / 2.0) + dy
		var W2 = Materiales.type(g, txt, x7, y7, { size = 13, col = "#5a2230", font = "v-kalam" })
		MArtPixel.L(g, x7 - W2 / 2.0 + 4, y7 + 8, x7 + W2 / 2.0 - 4, y7 + 7, 1, "#5a2230")
	Chart.legendArt(g, w2, h2)
	var _d3 = Chart.here()
	var hx = JS.at(_d3, 0)
	var hy = JS.at(_d3, 1)
	MArtPixel.P(g, "#f0e3bd", [JS.num(hx) - 11, JS.num(hy) - 20, JS.mas(hx, 11), JS.num(hy) - 20, hx, JS.mas(hy, 3)])
	MArtPixel.P(g, "#2c1a13", [JS.num(hx) - 9, JS.num(hy) - 18, JS.mas(hx, 9), JS.num(hy) - 18, hx, hy])
	MArtPixel.P(g, "#d8262a", [JS.num(hx) - 6, JS.num(hy) - 16, JS.mas(hx, 6), JS.num(hy) - 16, hx, JS.num(hy) - 5])
	c.setAttribute("role", "img")
	c.setAttribute("aria-label", "Mapa. Estás en " + Campana.room.get("name"))

# Cartela y rosa de los vientos, abajo a la derecha, donde nadie ha medido nada
static func legendArt(g = null, w2 = null, h2 = null):
	var x = w2 - 250
	var y = h2 - 74
	var I = "#4a3322"
	MArtPixel.R(g, x - 128, y - 38, 256, 78, I)
	MArtPixel.R(g, x - 126, y - 36, 252, 74, "#d8c799")
	MArtPixel.R(g, x - 122, y - 32, 244, 66, I)
	MArtPixel.R(g, x - 121, y - 31, 242, 64, "#d8c799")
	Materiales.type(g, "Valle del Bermejo", x, y - 14, { size = 20 })
	Materiales.type(g, "Levantado por la Compañía Ventura", x, y + 6, { size = 13, font = "IM Fell English" })
	Materiales.type(g, "corregido por mí", x + 30, y + 22, { size = 13, font = "v-kalam", col = "#5a2230" })
	var rx = w2 - 74
	var ry = h2 - 92
	MArtPixel.O(g, rx, ry, 34, I, 0, MArtPixel.TAU_, 1)
	MArtPixel.O(g, rx, ry, 31, I, 0, MArtPixel.TAU_, 1)
	MArtPixel.star(g, I, rx, ry, 7, 40, 4, 0, -1.57)
	MArtPixel.star(g, "#d8c799", rx, ry, 5, 34, 4, 0, -1.57)
	MArtPixel.star(g, I, rx, ry, 5, 22, 4, 0, -0.785)
	MArtPixel.P(g, "#8c1a22", [rx, ry - 40, rx + 6, ry - 6, rx - 6, ry - 6])
	MArtPixel.D(g, rx, ry, 4, I)
	Materiales.type(g, "N", rx, ry - 50, { size = 14 })

static func view():
	var c = Dom.createElement("canvas")
	c.id = "mapa"
	Chart.draw(c)
	var goals = Missions.goals()
	var _f_all = func(r = null):
		var _t2 = not r.get("inside")
		if not r.get("inside"):
			var _t = Chart.know(r)
			_t2 = _t if _t else goals.get(r.get("id")) != null
		return _t2
	var all = MRooms.ROOMS.values().filter(_f_all)
	var pan = MUiKit.el("div", "pan")
	var card2 = MUiKit.el("div", "card page")
	var at = JS.at(Chart.here(), 2)
	pan.append(c)
	var cur = [null]
	var _f_pickRoom = func(b = null, r2 = null, quiet = null):
		if cur[0] != null:
			cur[0].get("classList").remove("on")
		cur[0] = b
		b.get("classList").add("on")
		JS.v(card2.replaceChildren, JS.llenos(Chart.card(r2, goals)).duplicate())
		if not quiet:
			card2.classList.remove("turn")
	var pickRoom = _f_pickRoom
	var want = (at if MRooms.ROOMS.get(JS.k(Menus.sel)).get("inside") else Menus.sel) if JS.t(Menus.sel) and MRooms.ROOMS.get(JS.k(Menus.sel)) != null else at
	var first = null
	for r3 in all:
		var b2 = MUiKit.el("button", "room")
		b2.style.left = JS.s(float(Chart.X(r3.get("x"))) / w * 100) + "%"
		b2.style.top = JS.s(float(Chart.Y(r3.get("y"))) / h * 100) + "%"
		b2.style.width = JS.s(float(r3.get("w", NAN) * CW) / w * 100) + "%"
		b2.style.height = JS.s(float(r3.get("h", NAN) * CH) / h * 100) + "%"
		b2.setAttribute("aria-label", Chart.name(r3))
		b2.onclick = func(): return pickRoom.call(b2, r3)
		b2.addEventListener("mouseenter", func(): return b2.focus({ preventScroll = true }))
		b2.addEventListener("focus", func(): return pickRoom.call(b2, r3))
		pan.append(b2)
		if JS.eq(r3.get("id"), want):
			first = [b2, r3]
	if first != null:
		pickRoom.call(JS.at(first, 0), JS.at(first, 1), true)
		JS.at(first, 0).get("dataset").first = 1
	var box2 = MUiKit.el("div", "mapbox", pan)
	var _f_spot = func():
		var q = cur[0] if cur[0] != null else pan
		var B = box2.getBoundingClientRect()
		var Q = JS.metodo(q, "getBoundingClientRect", [])
		box2.scrollLeft += JS.num(JS.mas(JS.g(Q, "left"), JS.num(JS.g(Q, "width")) / 2.0)) - B.get("left", NAN) - B.get("width", NAN) / 2.0
		box2.scrollTop += JS.num(JS.mas(JS.g(Q, "top"), JS.num(JS.g(Q, "height")) / 2.0)) - JS.num(B.get("top")) - B.get("height", NAN) / 2.0
	var spot = _f_spot
	var _f_zoom = func(z = null):
		Chart.zoom = z
		pan.classList.toggle("all", not z)
		spot.call()
	var zoom2 = _f_zoom
	pan.classList.toggle("all", not zoom)
	if zoom:
		JS.requestAnimationFrame(spot)
	# El papel se arrastra con la mano y la rueda lo acerca
	var grab = [null]
	var _f = func(e = null):
		if JS.g(e, "button"):
			return
		grab[0] = [JS.g(e, "clientX"), JS.g(e, "clientY"), box2.scrollLeft, box2.scrollTop, false]
	box2.addEventListener("pointerdown", _f)
	var _f2 = func(e2 = null):
		if not grab[0] != null or not int(JS.g(e2, "buttons")) & 1:
			grab[0] = null
			return
		var dx = JS.g(e2, "clientX") - JS.num(JS.at(grab[0], 0))
		var dy = JS.g(e2, "clientY") - JS.num(JS.at(grab[0], 1))
		if abs(dx) + abs(dy) > 6:
			JS.put(grab[0], 4, true)
			box2.classList.add("held")
		if JS.at(grab[0], 4):
			box2.scrollLeft = JS.num(JS.at(grab[0], 2)) - dx
			box2.scrollTop = JS.num(JS.at(grab[0], 3)) - dy
	box2.addEventListener("pointermove", _f2)
	var _f3 = func():
		grab[0] = null
		box2.classList.remove("held")
	if JS.t(stop):
		JS.metodo(stop, "abort", [])
	Chart.stop = null
	JS.addEventListener("pointerup", _f3, {"once": false, "signal": JS.g(stop, "signal")})
	var pinch = [0]
	var flip = [null]
	var _f4 = func(e3 = null):
		if JS.len(JS.g(e3, "touches")) != 2:
			return
		JS.metodo(e3, "preventDefault", [])
		var _d = JS.g(e3, "touches")
		var a = JS.at(_d, 0)
		var b3 = JS.at(_d, 1)
		var d = JS.hypot(JS.g(a, "clientX") - JS.g(b3, "clientX"), JS.g(a, "clientY") - JS.g(b3, "clientY"))
		if not pinch[0]:
			pinch[0] = d
		if d > pinch[0] * 1.25 and not zoom or d < pinch[0] * 0.8 and zoom:
			pinch[0] = d
			flip[0].call(0 if zoom else 1)
			Sonido.play("uiMapa")
	box2.addEventListener("touchmove", _f4, { passive = false })
	# dos dedos lo acercan y lo alejan
	box2.addEventListener("touchend", func(): pinch[0] = 0)
	var _f5 = func(z2 = null):
		zoom2.call(z2)
		var b4 = Dom.querySelector(".mapside .k-side .lbl")
		if b4:
			b4.textContent = "Ver el papel entero" if z2 else "Acercar"
	flip[0] = _f5
	var _f6 = func(e4 = null):
		JS.metodo(e4, "preventDefault", [])
		if zoom and not JS.g(e4, "ctrlKey") and abs(JS.g(e4, "deltaX")) > abs(JS.g(e4, "deltaY")):
			box2.scrollLeft = box2.scrollLeft + JS.g(e4, "deltaX")
			return
		if JS.lt(JS.g(e4, "deltaY"), 0) and not zoom or JS.gt(JS.g(e4, "deltaY"), 0) and zoom:
			flip[0].call(0 if zoom else 1)
			Sonido.play("uiMapa")
	box2.addEventListener("wheel", _f6, { passive = false })
	var KEY = [
		["descanso", "Descanso"], ["pueblo", "Asentamiento"], ["sigue", "Encargo que sigues"], ["meta", "Historia"], ["encargo", "Otro encargo"],
		["jefe", "Jefe"], ["cierre", "Paso cerrado"], ["futuro", "Sin camino todavía"],
	]
	var _f_snd = func(_p = null):
		var k = JS.at(_p, 0)
		var n = JS.at(_p, 1)
		var _d2 = MArtPixel.mkCanvas(22, 22)
		var q2 = _d2[0]
		var g = _d2[1]
		Chart.icon(g, k, 11, 11)
		q2.className = "pix"
		return MUiKit.el("span", "", q2, n)
	var _f7 = func(z3 = null):
		var L = MRooms.ROOMS.values().filter(func(r4 = null): return r4.get("zone") == z3)
		var n = L.filter(func(r5 = null): return JS.g(Campana.S.get("seen"), r5.get("id"))).size()
		var i = MUiKit.el("i")
		i.style.background = JS.at(Z.get(z3), 1)
		return MUiKit.el("span", "", i, JS.s(MCampaignCamp.ZONES.get(z3)) + ": " + JS.s(n) + " de " + JS.s(L.size())) if n else null
	return [
		box2,
		MUiKit.el("div", "mapside", card2, Kit.btn("side", "Ver el papel entero" if zoom else "Acercar", func(_x = null): return flip[0].call(0 if zoom else 1), { icon = "lupa", snd = "uiMapa" }), JS.v(MUiKit.el, ["div", "legend"] + KEY.map(_f_snd) + MCampaignCamp.ZONES.keys().map(_f7))),
	]

static func name(r = null):
	return "Sin explorar" if Chart.know(r) == "cerca" else r.get("name") if Chart.know(r) else "Sin explorar"

static func card(r = null, goals = null):
	# lo que se sabe de una sala. Nunca dice qué objeto abre un paso ni que quede algo escondido
	var k = Chart.know(r)
	var S = Campana.S
	var seen = k == "visto"
	var out = JS.llenos(JS.metodo(Salas.exits(r), "map", [func(e = null): return Salas.across(r, e)]))
	var unk = out.filter(func(a = null): return not JS.g(S.get("seen"), a.get("room").get("id"))).size() if seen else 0
	var state = "Sin explorar" if not seen else "Explorado en parte" if unk or Chart.shut(r) else "Explorado"
	var near = JS.lista(JS.conjunto(out.filter(func(a2 = null): return JS.g(S.get("seen"), a2.get("room").get("id"))).map(func(a2 = null): return a2.get("room").get("name"))))
	var _t2
	if seen:
		var _f = func(o = null):
			var _t = JS.at(o, 0) == "npc" and S.get("heard").get(JS.at(o, 1)) != null
			return MDataGente.NPC.get(JS.at(o, 1)) if _t else _t
		_t2 = Salas.parse(r.get("obj")).filter(_f).map(func(o = null): return JS.at(JS.corta(MDataGente.NPC.get(JS.at(o, 1)).get("name"), ","), 0))
	else:
		_t2 = []
	var who = _t2
	var _f_M = func(m = null):
		var i = Missions.step(m)
		return JS.ge(i, 0) and JS.lt(i, m.get("steps").size()) and not Missions.done(m) and JS.at(m.get("steps"), i)[1] == r.get("id")
	var M = MDataMisiones.MISSIONS.filter(_f_M)
	var file = JS.busca(MDataArchivo.FICHAS.keys(), func(q = null): return Chron.state(q) if JS.eq(JS.at(MDataArchivo.FICHAS.get(q), 2), "@" + r.get("id")) else JS.eq(JS.at(MDataArchivo.FICHAS.get(q), 2), "@" + r.get("id"))) if seen else seen
	var _t3 = seen and Chart.shut(r)
	return [Kit.frame(Materiales.view(r), "land") if seen else null, MUiKit.el("h3", "", Chart.name(r)), MUiKit.el("p", "state", "Se adivina desde al lado" if k == "cerca" or not k else JS.s(MCampaignCamp.ZONES.get(JS.k(r.get("zone")))) + ". " + state), MUiKit.el("p", "", "Hay un paso cerrado. Quizá más adelante.") if _t3 else _t3, MUiKit.el("p", "", "Una salida sin explorar." if unk == 1 else JS.s(unk) + " salidas sin explorar.") if unk else null, MUiKit.el("p", "dim", ("Lleva a " + JS.une_txt(near, ", ")) + ".") if near.size() and seen else null, MUiKit.el("p", "dim", ("Aquí está " + JS.une_txt(who, ", ")) + ".") if who.size() else null] + M.map(func(m2 = null): return MUiKit.el("p", "goal", Iconos.el("estrella" if JS.eq(m2.get("id"), S.get("track")) else "encargo", "tinta"), Missions.text(m2))) + [Books.links(file, "Expediente") if file else file]

