class_name Gloom
extends RefCounted
# «Gloom» en js/art/objetos.js

static var c
static var q
static var fresh


static func _arranca():
	pass


static func draw(g = null, cam = null, w = null, h = null, k = null):
	var B = Decor.biome
	if not B != null or not B.get("dark"):
		return
	var a = B.get("dark", NAN) * k
	if not c or c.width != w or c.height != h:
		var _d = MArtPixel.mkCanvas(w, h)
		Gloom.c = _d[0]
		Gloom.q = _d[1]
	var q2 = q
	if k > 0.5 or not fresh:
		# se compone una vez por fotograma
		q2.globalCompositeOperation = "source-over"
		q2.globalAlpha = 1
		q2.clearRect(0, 0, w, h)
		q2.fillStyle = JS.at(B.get("bg"), 2)[0] if B.get("bg") != null else MArtPalette.PAL.ink
		q2.fillRect(0, 0, w, h)
		q2.globalCompositeOperation = "destination-out"
		var _f_hole = func(x = null, y = null, r = null, v = 1):
			if v == null:
				v = 1
			x -= cam.get("x", NAN)
			y -= cam.get("y", NAN)
			if x < -r or y < -r or x > w + r or y > h + r:
				return
			q2.globalAlpha = v
			q2.drawImage(Luz.disc(r, ""), floori(x - r + 0.5), floori(y - r + 0.5))
		var hole = _f_hole
		var p = Juego.player
		hole.call(p.x * MArtPixel.A, p.y * MArtPixel.A - 30, 208)
		hole.call(p.x * MArtPixel.A, p.y * MArtPixel.A - 30, 112, 0.7)
		for l in JS.lista(Scenery.lamps):
			hole.call(JS.num(JS.g(l, "x")) * MArtPixel.A, JS.num(JS.g(l, "y")) * MArtPixel.A, min(240, floori(JS.num(JS.g(l, "r") if JS.t(JS.g(l, "r")) else 150) * 1.35 / 16.0 + 0.5) * 16))
		for _d2 in Decor.fires:
			var x2 = _d2[0]
			var y2 = _d2[1]
			hole.call(x2, y2 - 14, 176)
		for s in Juego.shots:
			hole.call(s.get("x", NAN) * MArtPixel.A, s.get("y", NAN) * MArtPixel.A, 64)
		for s2 in Juego.souls:
			hole.call(s2.get("x", NAN) * MArtPixel.A, s2.get("y", NAN) * MArtPixel.A, 48, 0.8)
		for f in Luz.flashes:
			hole.call(f.get("x"), f.get("y"), min(240, floori(f.get("r", NAN) / 16.0 + 0.5) * 16), min(1, f.get("life", NAN) / f.get("max", NAN) * 1.4))
		for o in Mundo.objs:
			if o.get("k") == "rest" or o.get("k") == "item" and Campana.active(o):
				hole.call(o.get("x", NAN) * MArtPixel.A, o.get("y", NAN) * MArtPixel.A - 20, 128)
		for e in Juego.enemies:
			if MEnemies.KINDS.get(JS.k(e.kind)).get("boss"):
				hole.call(e.x * MArtPixel.A, e.y * MArtPixel.A - e.h, 208, 0.8)
		q2.globalAlpha = 1
	Gloom.fresh = k > 0.5
	g.globalAlpha = min(1, a)
	g.drawImage(c, 0, 0)
	g.globalAlpha = 1

