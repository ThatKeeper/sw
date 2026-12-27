class_name Aid
extends RefCounted
# «Aid» en js/ui/controles.js

static var level = 0
static var k:
	get:
		return _get_k()


static func _arranca():
	pass


static func _get_k():
	return 3 if Asist.seek else max(level, 1 if Mando.on or Tactil.on else 0)

static func aim(p = null, a = null):
	var k2 = k
	if not k2 or Ojo.on:
		return a
	var cone = JS.at([0, 0.11, 0.2, 0.7], k2)
	var best = null
	for e in Juego.enemies:
		if e.dead or e.under or e.asleep or e.rising > 0:
			continue
		var x = e.x - p.sx
		var y = e.y - e.h * 0.55 - p.sy
		var d = JS.hypot(x, y)
		if d > (460 if k2 > 2 else 340):
			continue
		var q = atan2(y, x)
		var u = atan2(sin(q - a), cos(q - a))
		if abs(u) < cone + 6.0 / d and (not best != null or abs(u) < abs(best.get("u", NAN))) and Mundo.sees(p.sx, p.sy, e.x, e.y - e.h * 0.55):
			best = { u = u }
	return a + best.get("u", NAN) * JS.at([0, 0.6, 0.9, 1], k2) if best != null else a

