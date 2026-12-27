class_name Special
extends RefCounted
## EL BOTÓN DERECHO CON EL ARMA CERRADA. Cada arma aprende un truco (objetos a_<arma>) que gasta balas y tarda en volver.
## También la moneda del Túnel de la Huida: tres monedas prestadas que se quedan en la sala cuando sales.
# «Special» en js/especiales.js

static var LIST
static var cd = {}
static var seq = null
static var held = 0
static var max_


static func _arranca():
	LIST = {
		revolver = { name = "Bala rebotada", cd = 4.5, need = 1, txt = "Gira y dispara: rebota de enemigo en enemigo, hasta cinco veces" },
		recortada = { name = "Tres ráfagas", cd = 6, need = 1, txt = "Tres descargas seguidas avanzando. Gasta los dos cartuchos" },
		carabina = { name = "Abanico de palanca", cd = 6, need = 4, txt = "Mantén el botón: cuatro tiros en abanico al ritmo de la palanca" },
		fusil = { name = "Barreno", cd = 7, need = 1, txt = "Clava una estaca que revienta. Si le disparas, revienta más" },
	 }


static func reset():
	Special.cd = {}
	Special.seq = null
	Special.held = 0

static func own(k = null):
	return Juego.camp and Campana.one("a_" + k)

static func ready(g = null):
	return Special.own(g.kind) and not cd.get(g.kind, NAN) > 0 and not seq != null and g.state == "closed" and g.loaded >= LIST.get(g.kind).get("need", NAN)

# Pulsación del botón derecho: devuelve true si se ha usado y ya no hay que cargar
static func press(p = null):
	var g = p.gun
	if p.coins > 0 and g.state == "closed":
		Coin.toss(p)
		return true
	# la carabina carga cerrada: su truco sale al mantener
	if not Special.own(g.kind) or g.kind == "carabina" or g.state != "closed":
		return false
	if seq != null:
		return true
	if cd.get(g.kind, NAN) > 0:
		Sonido.play("nope")
		return true
	if g.loaded < 1:
		return false
	Special.fire(p)
	return true

static func fire(p = null):
	var g = p.gun
	var k = g.kind
	Special.max_ = LIST.get(k).get("cd", NAN) * (0.6 if Exped.done("firma") else 1)
	cd[k] = max_
	p.holster = false
	p.calm = 0
	Juego.style("special", 26)
	if k == "revolver":
		p.drawT = 0.26
		Sonido.play("giro")
		Special.seq = { p = p, g = g, n = 1, t = 0.24, gap = 0, fn = func(): return Special.ricochet(p, g) }
	if k == "recortada":
		var fine = g.ch.has(MRevolver.FINE)
		g.ch = [MRevolver.SPENT, MRevolver.SPENT]
		g.cool = 0.75
		var _f_fn = func():
			Juego.shoot(p, { fine = fine, burst = true })
			p.vx = p.face * 210
		Special.seq = { p = p, g = g, n = 3, t = 0, gap = 0.15, fn = _f_fn, end = func(): p.still = 0.28 }
	if k == "carabina":
		var i = [0]
		var _f_fn2 = func():
			var fine2 = JS.at(g.ch, 0) == MRevolver.FINE
			if not g.take():
				return
			var a = p.aim
			var _t = i[0]
			i[0] += 1
			p.aim = a + (_t - 1.5) * 0.09
			Juego.shoot(p, { fine = fine2 or i[0] == 4 })
			p.aim = a
			Sonido.play("palancaBien" if i[0] == 4 else "palanca")
		Special.seq = { p = p, g = g, n = 4, t = 0, gap = 0.11, fn = _f_fn2 }
	if k == "fusil":
		g.take()
		Special.stake(p)

static func update(dt = null, p = null):
	for k in cd:
		var _si = cd.get(k, NAN) > 0
		if _si:
			cd[k] = cd.get(k) - dt
			_si = cd.get(k) <= 0
		if _si and k == p.gun.kind:
			Sonido.play("insertFine", 2)
	var q = seq
	if q != null:
		if q.get("p") != p or p.dead or q.get("g") != p.gun:
			Special.seq = null
		else:
			q.t = q.get("t") - dt
			if q.get("t") <= 0:
				q.t = q.get("t") + q.get("gap", NAN)
				q.fn.call()
				q.n = q.get("n") - 1
				if q.get("n") <= 0:
					Special.seq = null
					if q.get("end"):
						q.end.call()
	var g = p.gun
	if g.kind == "carabina" and Entrada.held("Mouse2") and Special.own("carabina"):
		Special.held += dt
		if held > 0.34 and Special.ready(g):
			Special.held = -9
			Special.fire(p)
	else:
		Special.held = 0

static func foes(x = null, y = null, r = null, seen = null):
	return JS.ordena(Juego.enemies.filter(func(e = null): return not e.dead and not e.under and not e.asleep and not e.rising > 0 and not seen.has(e) and not (MEnemies.KINDS.get(JS.k(e.kind)).get("ghost") and not e.solid) and JS.hypot(e.x - x, e.y - e.h / 2.0 - y) < r and Mundo.sees(x, y, e.x, e.y - e.h / 2.0)), func(a = null, b = null): return JS.hypot(a.x - x, a.y - y) - JS.hypot(b.x - x, b.y - y))

static func line(x0 = null, y0 = null, x1 = null, y1 = null, w = 3):
	if w == null:
		w = 3
	FX.line(x0, y0, x1, y1, MArtPalette.PAL.ember[4], w + 1, 0.2)
	FX.line(x0, y0, x1, y1, "#ffffff", 1, 0.12)

# Rebote: la bala busca al siguiente a la vista; si no hay nadie, sigue su camino por la pared
static func ricochet(p = null, g = null):
	if not g.take():
		return
	var W = MConfig.WEAPON.revolver
	var seen = {}
	var x = [p.sx]
	var y = [p.sy]
	var a = [p.aim]
	var n = [0]
	p.muzzle = 0.06
	p.kick = 1.3
	Sonido.play("fine")
	Juego.shake(4)
	var first = [true]
	var hop = [null]
	var _f_hop = func():
		var hit = [null]
		var dx = cos(a[0])
		var dy = sin(a[0])
		var _f_end = func(X = null, Y = null):
			for e in Juego.enemies:
				if not e.dead and not e.under and not e.asleep and not e.rising > 0 and not seen.has(e) and abs(X - e.x) <= e.w / 2.0 + 3 and Y < e.y + 1 and Y > e.y - e.h - 2:
					hit[0] = e
					return true
			for b in Mundo.barrels:
				if b.get("on") and abs(X - b.get("x", NAN)) < 8 and Y < b.get("y", NAN) and Y > b.get("y", NAN) - 17:
					b.fuse = 0.001
					return true
			return false
		var end = Mundo.ray(x[0] + dx * 3, y[0] + dy * 3, dx, dy, W["range"] if first[0] else 420, _f_end)
		Special.line(x[0], y[0], end.get("x"), end.get("y"))
		if MArtPixel.star:
			VFX.burst(end.get("x"), end.get("y"), 16, [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]], 0.12, 7)
		first[0] = false
		if hit[0]:
			JS.mete(seen, hit[0], true)
			var _t = sign(dx)
			var c = hit[0].damage(W.fine * (1.35 + n[0] * 0.25), { dir = _t if _t else 1, fine = true, x = end.get("x"), y = end.get("y"), head = W.head })
			Sonido.play("hit" if c else "clang")
			Juego.freeze(0.03)
			if n[0] > 0:
				VFX.word("¡PING!", end.get("x"), end.get("y", NAN) - 12)
		n[0] += 1
		if n[0] > 5:
			return
		var q = JS.at(Special.foes(end.get("x", NAN) - dx * 4, end.get("y", NAN) - dy * 4, 260, seen), 0)
		x[0] = end.get("x", NAN) - dx * 4
		y[0] = end.get("y", NAN) - dy * 4
		if q:
			a[0] = atan2(q.y - q.h * 0.6 - y[0], q.x - x[0])
		elif hit[0]:
			return
		else:
			var T0 = Mundo.solidPx(end.get("x", NAN) + dx * 4, y[0])
			var T1 = Mundo.solidPx(x[0], end.get("y", NAN) + dy * 4)
			a[0] = atan2(-dy if T1 else dy, -dx if T0 else dx)
		Sonido.play("clang")
		Juego.later(0.045, hop[0])
	hop[0] = _f_hop
	hop[0].call()

static func stake(p = null):
	var dx = cos(p.aim)
	var dy = sin(p.aim)
	var on = [null]
	var _f_end = func(X = null, Y = null):
		for e in Juego.enemies:
			if not e.dead and not e.under and not e.asleep and not e.rising > 0 and abs(X - e.x) <= e.w / 2.0 + 2 and Y < e.y + 1 and Y > e.y - e.h - 2:
				on[0] = e
				return true
		return false
	var end = Mundo.ray(p.sx, p.sy, dx, dy, 520, _f_end)
	if on[0]:
		var _t = sign(dx)
		on[0].damage(24, { dir = _t if _t else 1, x = end.get("x"), y = end.get("y"), head = 1.4 })
	p.muzzle = 0.06
	p.kick = 1.4
	Sonido.play("fusil")
	Juego.shake(5)
	if p.ground:
		p.vx = p.vx - dx * 90
	else:
		p.vx = p.vx - dx * 60
		p.vy -= dy * 110
	FX.line(p.sx, p.sy, end.get("x"), end.get("y"), MArtPalette.PAL.wood[4], 2, 0.12)
	Juego.shots.append({
		kind = "barreno", mine = true, x = end.get("x", NAN) - dx * 4, y = end.get("y", NAN) - dy * 4, ox = end.get("x", NAN) - on[0].x if on[0] else 0,
		oy = end.get("y", NAN) - on[0].y if on[0] else 0, on = on[0], a = p.aim, vx = 0, vy = 0, life = 9, fuse = 0.62,
	 })

# Un barreno en vuelo: sigue a quien lo lleva clavado y revienta
static func tick(b = null, dt = null):
	if b.get("on") and not b.get("on").dead:
		b.x = b.get("on").x + b.get("ox", NAN)
		b.y = b.get("on").y + b.get("oy", NAN)
	b.fuse = b.get("fuse") - dt
	if JS.azar() < dt * 40:
		FX.add(b.get("x"), b.get("y"), MWorld.rnd(-20, 20), -50, 0.3, MArtPalette.PAL.ember[3], 2, 0)
	if b.get("fuse", NAN) <= 0:
		b.life = 0
		var big = b.get("shot")
		Juego.blast(b.get("x"), b.get("y"), 96 if big else 66, 165 if big else 95, true)
		if big:
			VFX.word("¡BARRENO!", b.get("x"), b.get("y", NAN) - 24, true)

