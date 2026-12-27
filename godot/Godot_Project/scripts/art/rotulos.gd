class_name Rotulos
extends RefCounted
# «Words» en js/art/pixel.js

static var cache


static func _arranca():
	cache = {}


static func dame(txt = null, size = null, fill = null, _p = null):
	if _p == null: _p = {}
	txt = Idioma.t(JS.s(txt))
	var line = _p.get("line") if _p.get("line") != null else MArtPalette.PAL.ink
	var th: int = _p.get("th") if _p.get("th") != null else 2
	var tilt: float = _p.get("tilt") if _p.get("tilt") != null else 0.0
	var low = _p.get("low")
	var key := "%s|%s|%s|%s|%s|%s|%s" % [txt, size, fill, line, th, tilt, low]
	var c = cache.get(key)
	if c: return c
	if cache.size() > 120: cache.clear()
	var font := JS.s(size) + "px Rye, \"IM Fell English\", Georgia, serif"
	var w := ceili(Letras.ancho(Letras.lee(font), txt)) + 12 + th * 2
	var h := int(ceili(size * 1.5) + th * 2 + absf(tilt) * w)
	var t: El = Dom.createElement("canvas")
	t.width = w
	t.height = h
	var g: Lienzo = t.getContext("2d")
	g.font = font
	g.textBaseline = "middle"
	g.setTransform(1, tilt, 0, 1, 0, -tilt * w if tilt < 0 else 0.0)
	g.fillStyle = "#fff"
	g.fillText(txt, 6 + th, (h - absf(tilt) * w) / 2.0 + size * 0.04)
	g.setTransform(1, 0, 0, 1, 0, 0)
	g.pon(tinta(g.img, Color.html(fill), Color.html(low if low else fill), Lienzo.color(line), th))
	cache[key] = t
	return t

## Letra a píxel duro en dos tonos, con tinta alrededor
static func tinta(i: Image, alto: Color, bajo: Color, line: Color, th: int) -> Image:
	var w := i.get_width()
	var h := i.get_height()
	var u := i.get_used_rect()
	var a := i.get_data()
	var fuera := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	if u.size.x <= 0: return fuera
	var d := PackedByteArray()
	d.resize(w * h * 4)
	for y in range(u.position.y, u.end.y):
		var q := (y * w + u.position.x) * 4
		for x in range(u.position.x, u.end.x):
			if a[q + 3] > 118:
				var k := bajo if y > h * 0.52 and (y > h * 0.62 or (x + y) % 2) else alto
				d[q] = k.r8
				d[q + 1] = k.g8
				d[q + 2] = k.b8
				d[q + 3] = 255
			q += 4
	var letra := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)
	if th:
		var negro := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		negro.fill(line)
		var r := u.grow(1).intersection(Rect2i(0, 0, w, h))
		for y in range(-th, th + 1): for x in range(-th, th + 1):
			if x * x + y * y <= th * th + 1: fuera.blit_rect_mask(negro, letra, r, r.position + Vector2i(x, y))
	fuera.blend_rect(letra, Rect2i(0, 0, w, h), Vector2i.ZERO)
	return fuera
