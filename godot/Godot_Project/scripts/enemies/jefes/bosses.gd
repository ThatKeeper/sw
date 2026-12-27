class_name MBosses
extends RefCounted
## LOS TRES JEFES. Mismo contrato que los enemigos; además: fases, presentación y salida en BOSSES.
# Procede de js/bosses.js

static var BOSSES


static func _arranca():
	JS.asigna(MEnemies.KINDS, [{
		cuervo = { w = 13, h = 28, hp = 1100, speed = 135, souls = 14, silver = 150, heavy = 1, boss = 1, human = 1, name = "Abel Cuervo", guard = _guard },
		horror = { w = 62, h = 58, hp = 1700, speed = 0, souls = 20, silver = 220, heavy = 1, boss = 1, big = 1, name = "El Turno", guard = _guard_2 },
		custodio = { w = 34, h = 74, hp = 2700, speed = 60, souls = 26, silver = 0, heavy = 1, boss = 1, big = 1, fly = 1, name = "El Custodio", guard = _guard_3 },
	 }])
	BOSSES = {
		cuervo = { sub = "La primera tumba", theme = "jefe1", flag = "jefe_cuervo", intro = "cuervo_intro", out = "cuervo_fin" },
		horror = { sub = "Ciento trece hombres que no fichan la salida", theme = "jefe2", flag = "jefe_horror", intro = "horror_intro", out = "horror_fin" },
		custodio = { sub = "El santo que apunta las fechas", theme = "jefe3", flag = "jefe_custodio", intro = "custodio_intro", out = "custodio_fin" },
	 }


static func _guard(e = null, n = null, o = null):
	if e.st == "roll" and not o.get("eye"):
		return { n = 0, clean = false }
	if e.st == "duel":
		return e.duelHit(n, o)
	var open = e.st == "reload" or e.stun > 0
	return { n = JS.num(n) * 1.6 if open else n, clean = true, head = not o.get("melee") and not o.get("blast") and o.get("y", NAN) < e.y - e.h + 9 }

static func _guard_2(e = null, n = null, o = null):
	var open = e.st == "open" or e.stun > 0
	if e.st == "dive" or e.st == "gone":
		return { n = 0, clean = false }
	return { n = JS.num(n) * 1.7 if open else JS.num(n) * 0.45, clean = open or not not o.get("fine") or not not o.get("pierce"), head = false }

static func _guard_3(e = null, n = null, o = null):
	var bell = not o.get("melee") and not o.get("blast") and o.get("y", NAN) < e.y - e.h + 22
	if bell and e.st == "tollUp":
		e.stun = 2.2
		e.go("move")
		Sonido.play("bell")
		Juego.style("stop", 40)
		VFX.word("¡CRAC!", e.x, e.y - e.h, true)
		Juego.shake(7)
		return { n = JS.num(n) * 2, clean = true }
	return { n = JS.num(n) * 1.6 if e.stun > 0 or e.st == "open" else JS.num(n) * 1.3 if bell else JS.num(n) * 0.8, clean = true }

