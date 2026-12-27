class_name Iconos
extends RefCounted
# «Icons» en js/ui/iconos.js

static var cache = {}


static func _arranca():
	pass


static func dame(name = null, tone = "hueso"):
	if tone == null:
		tone = "hueso"
	var k = (JS.s(name) + "|") + JS.s(tone)
	if cache.get(k):
		return cache.get(k)
	var _d = MArtPixel.mkCanvas(24, 24)
	var c = _d[0]
	var g = _d[1]
	var T = MUiIconos.TONES.get(JS.k(tone)) if MUiIconos.TONES.get(JS.k(tone)) != null else MUiIconos.TONES.hueso
	JS.c(JS.g(ICONS, name) if JS.g(ICONS, name) else ICONS.objeto, [g, JS.at(T, 0), JS.at(T, 1)])
	cache[k] = c
	return c

static func outlined(name = null, tone = null):
	# con contorno de tinta, para leerse sobre el mundo
	var k = (JS.s(name) + "!") + tone
	if cache.get(k):
		return cache.get(k)
	var s = Iconos.dame(name, tone)
	var _d = MArtPixel.mkCanvas(24, 24)
	var f = _d[0]
	var q = _d[1]
	q.drawImage(s, 0, 0)
	q.globalCompositeOperation = "source-in"
	MArtPixel.R(q, 0, 0, 24, 24, MArtPalette.PAL.ink)
	var _d2 = MArtPixel.mkCanvas(28, 28)
	var c = _d2[0]
	var g = _d2[1]
	for y in 5:
		for x in 5:
			if JS.hypot(x - 2, y - 2) < 2.4:
				g.drawImage(f, x, y)
	g.drawImage(s, 2, 2)
	cache[k] = c
	return c

static func put(g = null, name = null, x = null, y = null, tone = "hueso", size = 24, line = true):
	if tone == null:
		tone = "hueso"
	if size == null:
		size = 24
	if line == null:
		line = true
	var c = Iconos.outlined(name, tone) if line else Iconos.dame(name, tone)
	var s = size * 28 / 24.0 if line else size
	JS.metodo(g, "drawImage", [c, floori(x - s / 2.0 + 0.5), floori(y - s / 2.0 + 0.5), floori(s + 0.5), floori(s + 0.5)])

static func el(name = null, tone = null, cls = ""):
	if cls == null:
		cls = ""
	var s = Iconos.dame(name, tone)
	var c = Dom.createElement("canvas")
	c.height = 24
	c.width = 24
	c.className = ("ico " + cls).strip_edges()
	c.setAttribute("aria-hidden", "true")
	c.getContext("2d").drawImage(s, 0, 0)
	return c

