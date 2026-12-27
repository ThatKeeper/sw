class_name MArtPixel
extends RefCounted
## Herramientas de dibujo en píxeles de arte, siempre sin suavizado, y horneado de sprites entintados.
# Procede de js/art/pixel.js

static var A
static var TAU_
# Azar visual propio: el arte no consume Math.random, que pertenece a la simulación.
static var vr
static var _discos := {}


# --- Horneado ---
# Pinta fn una vez, añade luz de contorno, rayado de grabado y línea de tinta de grosor variable, y guarda el resultado.
# Para usar sprites definitivos basta con llenar Sprites.override[clave] con una imagen del mismo tamaño y origen.
static var EMIT
static var preC
static var preG


static func _arranca():
	A = MArtPalette.ART.density
	TAU_ = PI * 2
	vr = seeded(1234)
	EMIT = JS.conjunto((MArtPalette.PAL.ember.slice(2) + MArtPalette.PAL.violet.slice(3) + [MArtPalette.PAL.crimson[4]]).map(func(h = null): return JS.entero(JS.trozo(h, 1), 16)))
	var _d4183 = mkCanvas(420, 360, true)
	preC = _d4183[0]
	preG = _d4183[1]
	Sprites._arranca()
	Rotulos._arranca()


static func mkCanvas(w = null, h = null, read = false):
	if read == null:
		read = false
	var c = Dom.createElement("canvas")
	c.width = max(1, ceili(w))
	c.height = max(1, ceili(h))
	var g = c.getContext("2d", { willReadFrequently = read })
	g.imageSmoothingEnabled = false
	return [c, g]

static func rgb(h = null):
	var c := Color.html(h)
	return [c.r8, c.g8, c.b8]

static func seeded(s = null):
	var e := PackedInt64Array([JS.ent(JS.num(s)) & 0xffffffff])
	var q := [e] # las listas viajan por referencia dentro de la función
	return func() -> float:
		var a: int = (q[0][0] + 0x6d2b79f5) & 0xffffffff
		q[0][0] = a
		var t: int = ((a ^ (a >> 15)) * (1 | a)) & 0xffffffff
		t = ((t + (((t ^ (t >> 7)) * (61 | t)) & 0xffffffff)) & 0xffffffff) ^ t
		return float((t ^ (t >> 14)) & 0xffffffff) / 4294967296.0

static func vrnd(a = null, b = null):
	return a + vr.call() * (b - a)

static func vpick(a = null):
	return a[int(vr.call() * a.size())]

static func R(g = null, x = null, y = null, w = null, h = null, c = null, _x2 = null, _x3 = null, _x4 = null):
	if g is LienzoPantalla:
		g.tira(Rect2(floori(x + 0.5), floori(y + 0.5), floori(w + 0.5), floori(h + 0.5)), c)
		return
	g.fillStyle = c
	g.fillRect(floori(x + 0.5), floori(y + 0.5), floori(w + 0.5), floori(h + 0.5))

static func L(g = null, x0 = null, y0 = null, x1 = null, y1 = null, th = null, c = null, _x = null, _x2 = null, _x3 = null, _x4 = null):
	if is_nan(x0 + x1 + y0 + y1): return
	var n := maxi(1, ceili(maxf(absf(x1 - x0), absf(y1 - y0))))
	var o: float = (th - 1) / 2.0
	var l := []
	var t := Vector2i(floori(th + 0.5), floori(th + 0.5))
	var dx: float = float(x1 - x0) / n
	var dy: float = float(y1 - y0) / n
	var ax: float = x0 - o + 0.5
	var ay: float = y0 - o + 0.5
	if (dx == 0.0 or dy == 0.0) and g.globalAlpha >= 1.0 and g.globalCompositeOperation == "source-over" and JS.es_txt(c) and Lienzo.color(c).a >= 1.0: # recta y opaca: un solo rectángulo
		var p0 := Vector2i(floori(minf(ax, ax + dx * n)), floori(minf(ay, ay + dy * n)))
		_tira(g, c, [Rect2i(p0, Vector2i(floori(maxf(ax, ax + dx * n)), floori(maxf(ay, ay + dy * n))) - p0 + t)])
		return
	for i in n + 1: l.append(Rect2i(Vector2i(floori(ax + dx * i), floori(ay + dy * i)), t))
	_tira(g, c, l)

static func D(g = null, x = null, y = null, r = null, c = null, _x2 = null, _x3 = null):
	if r < 0 or is_nan(x + y + r): return
	var X := floori(x + 0.5)
	var Y := floori(y + 0.5)
	var q = _discos.get(r)
	if q == null:
		q = PackedInt32Array() # semiancho, primera fila, filas
		for j in range(-floori(r), floori(r) + 1):
			var w := floori(sqrt(r * r - j * j) + 0.3)
			if q.size() and q[q.size() - 3] == w: q[q.size() - 1] += 1
			else: q.append_array([w, j, 1])
		if _discos.size() > 600: _discos.clear()
		_discos[r] = q
	var l := []
	for i in range(0, q.size(), 3): l.append(Rect2i(X - q[i], Y + q[i + 1], q[i] * 2 + 1, q[i + 2]))
	_tira(g, c, l)

static func O(g = null, x = null, y = null, r = null, c = null, a0 = 0, a1 = null, th = 1, _x2 = null, _x3 = null, _x4 = null, _x5 = null):
	if a0 == null: a0 = 0
	if a1 == null: a1 = TAU
	if th == null: th = 1
	if is_nan(x + y + r): return
	var n := maxi(4, ceili(r * absf(a1 - a0)))
	var t := Vector2i(floori(th + 0.5), floori(th + 0.5))
	var l := []
	var ant := Vector2i(1 << 30, 0)
	for i in n:
		var a: float = a0 + float(a1 - a0) * i / n
		var p := Vector2i(floori(x + cos(a) * r + 0.5), floori(y + sin(a) * r + 0.5))
		if p != ant or g.globalAlpha < 1.0: l.append(Rect2i(p, t))
		ant = p
	_tira(g, c, l)

static func P(g = null, c = null, p = null):
	var n: int = p.size()
	var lo := INF
	var hi := -INF
	for i in range(1, n, 2):
		var q: float = p[i]
		if q < lo: lo = q
		if q > hi: hi = q
	if not is_finite(lo) or not is_finite(hi): return
	var l := []
	for y in range(floori(lo + 0.5), ceili(hi)):
		var v := y + 0.5
		var xs := PackedFloat64Array()
		var bx: float = p[n - 2]
		var by: float = p[n - 1]
		for i in range(0, n, 2):
			var ax := bx
			var ay := by
			bx = p[i]
			by = p[i + 1]
			if (ay <= v) != (by <= v): xs.append(ax + (v - ay) / (by - ay) * (bx - ax))
		if xs.size() > 2: xs.sort()
		elif xs.size() == 2 and xs[0] > xs[1]:
			var t := xs[0]
			xs[0] = xs[1]
			xs[1] = t
		for i in range(0, xs.size() - 1, 2):
			var a := floori(xs[i] + 0.5)
			var w := maxi(1, floori(xs[i + 1] + 0.5) - a)
			if xs.size() == 2 and l and l[-1].position.x == a and l[-1].size.x == w and l[-1].end.y == y: l[-1].size.y += 1
			else: l.append(Rect2i(a, y, w, 1))
	_tira(g, c, l)

static func spin(p = null, a = null, ox = 0, oy = 0, k = 1):
	if ox == null: ox = 0
	if oy == null: oy = 0
	if k == null: k = 1
	var c: float = cos(a) * k
	var s: float = sin(a) * k
	var q := []
	for i in range(0, p.size(), 2):
		q.append(ox + p[i] * c - p[i + 1] * s)
		q.append(oy + p[i] * s + p[i + 1] * c)
	return q

static func limb(g = null, c = null, x0 = null, y0 = null, w0 = null, x1 = null, y1 = null, w1 = null):
	var d := sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0))
	if d == 0.0: d = 1.0
	var nx: float = -(y1 - y0) / d / 2.0
	var ny: float = (x1 - x0) / d / 2.0
	P(g, c, [x0 + nx * w0, y0 + ny * w0, x1 + nx * w1, y1 + ny * w1, x1 - nx * w1, y1 - ny * w1, x0 - nx * w0, y0 - ny * w0])
	D(g, x0, y0, (w0 - 1) / 2.0, c)
	D(g, x1, y1, (w1 - 1) / 2.0, c)

static func joint(x0 = null, y0 = null, x1 = null, y1 = null, l = null, side = 1):
	if side == null: side = 1
	var dx: float = x1 - x0
	var dy: float = y1 - y0
	var d := sqrt(dx * dx + dy * dy)
	if d == 0.0: d = 1.0
	d = minf(d, l * 2 - 0.1)
	var h: float = sqrt(l * l - d * d / 4.0)
	return [(x0 + x1) / 2.0 + dy / d * h * side, (y0 + y1) / 2.0 - dx / d * h * side]

static func star(g = null, c = null, x = null, y = null, r0 = null, r1 = null, n = null, seed_ = 0, rot = 0, sx = 1, _x2 = null, _x3 = null):
	if seed_ == null:
		seed_ = 0
	if rot == null:
		rot = 0
	if sx == null:
		sx = 1
	var p = []
	for i in range(ceili(JS.num(n) * 2)):
		var a = JS.mas(rot, i * PI / JS.num(n))
		var k = fmod(abs(sin(JS.num(seed_) * 7.3 + i * 12.9898) * 43758.5), 1)
		var r = JS.num(r0) * (0.8 + k * 0.4) if i % 2 else JS.num(r1) * (0.6 + k * 0.55)
		p.append_array([JS.mas(x, cos(JS.num(a)) * r * JS.num(sx)), JS.mas(y, sin(JS.num(a)) * r)])
	P(g, c, p)

## Pinta en la Image sin rodeos cuando se puede; si no, por el camino largo. l: lista de Rect2i
static func _tira(g: Lienzo, c, l: Array) -> void:
	if g is LienzoPantalla:
		g.tiras(l, c)
		return
	g.fillStyle = c
	var i := g.directo()
	if i:
		var k := Lienzo.color(c)
		var o := Vector2i((g.m.origin + Vector2(0.5, 0.5)).floor())
		if o == Vector2i.ZERO:
			for r in l: i.fill_rect(r, k)
		else:
			for r in l: i.fill_rect(Rect2i(r.position + o, r.size), k)
	else:
		for r in l: g.fillRect(r.position.x, r.position.y, r.size.x, r.size.y)
