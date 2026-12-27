class_name Sprites
extends RefCounted
## Herramientas de dibujo en píxeles de arte, siempre sin suavizado, y horneado de sprites entintados.
# «Sprites» en js/art/pixel.js

static var cache
static var override = {}
static var W = 200
static var H = 170
static var OX = 100
static var OY = 130
static var spy


static func _arranca():
	cache = {}


static func dame(key = null, dir = null, fn = null, o = null):
	if o == null:
		o = {}
	if override.get(JS.k(key)):
		var c = override.get(JS.k(key))
		if c.ox == null:
			c.ox = OX
		if c.oy == null:
			c.oy = OY
		return c
	var k = (JS.s(key) + ("<" if dir < 0 else ">")) + (JS.g(o, "line") if JS.g(o, "line") else "")
	var c2 = cache.get(k)
	if not c2 != null:
		if cache.size() > (450 if JS.t(Equipo.movil) else 900):
			cache.clear()
		var _t = Recursos.frame(k)
		c2 = _t if _t != null else Sprites.bake(fn, dir, o)
		if spy:
			Sprites.spy.call(k, c2)
		JS.mete(cache, k, c2)
	return c2

static func bake(fn = null, dir = null, _p = null):
	var line = _p.get("line") if _p else null
	var rim = _p.get("rim") if _p else null
	if line == null: line = MArtPalette.PAL.ink
	if rim == null: rim = MArtPalette.PAL.sand[5]
	var gran: bool = _p != null and JS.t(_p.get("big"))
	var an: int = 400 if gran else W
	var al: int = 340 if gran else H
	var ox: int = 200 if gran else OX
	var oy: int = 270 if gran else OY
	var c: El = Dom.createElement("canvas")
	c.width = an
	c.height = al
	c.ox = ox
	c.oy = oy
	var pre: Lienzo = MArtPixel.preG
	pre.setTransform(1, 0, 0, 1, 0, 0)
	pre.clearRect(0, 0, 420, 360)
	pre.translate(ox, oy)
	fn.call(pre)
	pre.setTransform(1, 0, 0, 1, 0, 0)
	var im := pre.img.get_region(Rect2i(0, 0, mini(an, 420), mini(al, 360)))
	if dir < 0: im.flip_x()
	c.getContext("2d").pon(entinta(im, 1 if dir >= 0 else -1, Color.html(rim), Color.html(line)))
	return c


# Versión de un solo color para destellos y siluetas
static func flat(c = null, col = null):
	if c.flat == null: c.flat = {}
	var m: Dictionary = c.flat
	if m.has(col): return m[col]
	var f: El = Dom.createElement("canvas")
	f.width = c.width
	f.height = c.height
	f.ox = c.ox
	f.oy = c.oy
	f.getContext("2d").pon(tine(c.imagen(), col))
	m[col] = f
	return f

## Luz de contorno, sombra, rayado de grabado y línea de tinta de grosor variable
static func entinta(im: Image, dir: int, rim: Color, line: Color) -> Image:
	var w := im.get_width()
	var h := im.get_height()
	var u := im.get_used_rect()
	if u.size.x <= 0: return im
	var s := im.get_data()
	var d := s.duplicate()
	# Opacidad con un marco de seis puntos: así ninguna consulta se sale
	var W2 := w + 14
	var op := PackedByteArray()
	op.resize(W2 * (h + 14))
	for y in range(u.position.y, u.end.y):
		var i := (y * w + u.position.x) * 4 + 3
		var j := (y + 7) * W2 + u.position.x + 7
		for x in u.size.x:
			if s[i]: op[j] = 1
			i += 4
			j += 1
	var rk := float(MArtPalette.ART.rim)
	var sh := float(MArtPalette.ART.shade)
	var ht := float(MArtPalette.ART.hatch)
	var rr := rim.r8
	var rg := rim.g8
	var rb := rim.b8
	var emite: Dictionary = MArtPixel.EMIT
	for y in range(maxi(0, u.position.y - 2), mini(h, u.end.y + 2)):
		var x0 := maxi(0, u.position.x - 2)
		var j := (y + 7) * W2 + x0 + 7
		var i := (y * w + x0) * 4
		for x in range(x0, mini(w, u.end.x + 2)):
			if op[j]:
				if not emite.has(s[i] << 16 | s[i + 1] << 8 | s[i + 2]):
					var k := 1.0
					if not op[j - W2 + 1] or not op[j - W2]:
						k = rk * (0.45 if op[j + 1] else 1.0)
						d[i] = clampi(roundi(s[i] + (rr - s[i]) * k), 0, 255)
						d[i + 1] = clampi(roundi(s[i + 1] + (rg - s[i + 1]) * k), 0, 255)
						d[i + 2] = clampi(roundi(s[i + 2] + (rb - s[i + 2]) * k), 0, 255)
					else:
						if not op[j + W2 - 2] or not op[j + W2 * 2 - 1]: k = sh
						elif (not op[j + W2 * 2 - 6] or not op[j + W2 * 6 - 2]) and (x * dir + y) % 3 == 0: k = ht
						if k != 1.0:
							d[i] = mini(255, roundi(s[i] * k))
							d[i + 1] = mini(255, roundi(s[i + 1] * k))
							d[i + 2] = mini(255, roundi(s[i + 2] * k))
			elif op[j + 1] or op[j - 1] or op[j + W2] or op[j - W2] or op[j - W2 + 2] or op[j - W2 + 1]:
				d[i] = line.r8
				d[i + 1] = line.g8
				d[i + 2] = line.b8
				d[i + 3] = 255
			i += 4
			j += 1
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)

## El mismo dibujo en un solo color
static func tine(i: Image, col) -> Image:
	var t := Image.create_empty(i.get_width(), i.get_height(), false, Image.FORMAT_RGBA8)
	var r := Rect2i(Vector2i.ZERO, i.get_size())
	var k := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	k.fill(Lienzo.color(col))
	t.blit_rect_mask(k, i, r, Vector2i.ZERO)
	return t
