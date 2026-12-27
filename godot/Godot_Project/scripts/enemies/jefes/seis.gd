class_name Seis
extends RefCounted
# «Seis» en js/boss-seis.js



static func _arranca():
	pass


static func think(e = null, dt = null, p = null, dx = null, dy = null, ad = null):
	var S = Bravo.score(e.kind) if e.plus else MBossSeis.SCORE.get(JS.k(e.kind))
	var ph = e.phase if e.phase != null else 1
	e.rollCd = (e.rollCd if e.rollCd != null else 0) - dt
	if e.phaseUp(S.get("at")):
		var w = JS.at(S.get("words"), e.phase - 2)
		e.go("roar")
		e.mv = null
		e.pose = "scream"
		e.under = false
		e.vx = 0
		Juego.shots = Juego.shots.filter(func(b = null): return b.get("mine"))
		Sonido.play("grito")
		Juego.shake(9)
		Juego.freeze(0.12)
		VFX.concentrate(e.x, e.y - e.h / 2.0, 0.6)
		Juego.banner(JS.at(w, 0), JS.at(w, 1))
		e.inv = 1
		return 0
	if e.st == "roar":
		if e.t > 1.05:
			e.go("move")
			e.pose = null
			e.cd = 0.2
		return 0
	if e.st == "roll":
		if e.t > 0.32:
			e.go("move")
			e.pose = null
			e.cd = min(e.cd, 0.15)
		if JS.azar() < dt * 30:
			VFX.ghost(e)
		return null
	var r = Movimientos.run(e, dt, p, dx, dy, ad)
	if r != null:
		return r
	e.dir = 1 if dx > 0 else -1
	if not e.ground:
		return null
	if S.get("dodge") and p.muzzle > 0 and e.rollCd <= 0 and ad < 340 and JS.azar() < S.get("dodge", NAN):
		e.go("roll")
		e.pose = "roll"
		e.rollCd = 2.4 - ph * 0.35
		e.vx = (1 if JS.lt(e.x, 6 * MWorld.T) else -1 if JS.gt(e.x, MWorld.WORLD_W - 6 * MWorld.T) else MWorld.pick([-1, 1])) * 320
		Sonido.play("dash")
		return null
	if e.cd <= 0:
		var _f_set = func(_p = null):
			var k = JS.at(_p, 0)
			var o = JS.at(_p, 1)
			return ad >= (JS.g(o, "min") if JS.g(o, "min") else 0) and ad <= (JS.g(o, "max") if JS.g(o, "max") else 1000000000)
		var set = JS.at(S.get("set"), ph - 1).filter(_f_set)
		var fresh = set.filter(func(m = null): return not JS.eq(m, e.last))
		var L = fresh if fresh.size() else set if set.size() else JS.at(S.get("set"), ph - 1)
		var m2 = Habitos.elige(L, func(q = null): return Habitos.peso(JS.g(q, 0), JS.g(q, 1), ad))
		e.last = m2
		Movimientos.start(e, JS.g(m2, 0), JS.g(m2, 1))
		Habitos.finta(e)
		return 0
	if dy < -40 and e.climb:
		e.climb(dx, dy, 420)
	var wall = JS.lt(e.x, 6 * MWorld.T) or JS.gt(e.x, MWorld.WORLD_W - 6 * MWorld.T)
	return e.dir * e.speed if ad > S.get("far", NAN) else (-e.dir * e.speed if S.get("near", NAN) > 80 else 0) if ad < S.get("near", NAN) and not wall else 0

