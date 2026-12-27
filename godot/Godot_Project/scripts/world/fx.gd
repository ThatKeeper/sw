class_name FX
extends RefCounted
# «FX» en js/world.js

static var parts = []
static var lines = []
static var rings = []
static var keep = 1
# las partículas gastadas vuelven a la reserva y se reutilizan
static var spare = []


static func _arranca():
	pass


static func clear():
	spare.append_array(parts)
	parts.clear()
	FX.lines = []
	FX.rings = []

static func add(x = null, y = null, vx = null, vy = null, life = null, col = null, size = 2, grav = 500, bounce = 0, casing = false):
	if size == null:
		size = 2
	if grav == null:
		grav = 500
	if bounce == null:
		bounce = 0
	if casing == null:
		casing = false
	if JS.lt(keep, 1) and JS.gt(MArtPixel.vr.call(), keep):
		return
	if parts.size() > 420:
		spare.append(parts.pop_front())
	var _t = spare.pop_back()
	var p = _t if _t != null else {}
	p.x = x
	p.y = y
	p.vx = vx
	p.vy = vy
	p["max"] = life
	p.life = life
	p.col = col
	p.size = size
	p.grav = grav
	p.bounce = bounce
	p.casing = casing
	p.rang = 0
	parts.append(p)

static func burst(x = null, y = null, n = null, cols = null, spd = 120, life = 0.4, size = 2, grav = 400):
	if spd == null:
		spd = 120
	if life == null:
		life = 0.4
	if size == null:
		size = 2
	if grav == null:
		grav = 400
	for i in range(ceili(n)):
		var a = MWorld.rnd(0, 6.283)
		var s = MWorld.rnd(0.25, 1) * spd
		FX.add(x, y, cos(a) * s, sin(a) * s - spd * 0.2, MWorld.rnd(0.5, 1) * life, MWorld.pick(cols), size, grav)

static func line(x0 = null, y0 = null, x1 = null, y1 = null, col = null, w = null, life = null):
	lines.append({"x0": x0, "y0": y0, "x1": x1, "y1": y1, "col": col, "w": w, "life": life, "max": life})

static func ring(x = null, y = null, r = null, col = null, life = 0.3):
	if life == null:
		life = 0.3
	rings.append({"x": x, "y": y, "r": r, "col": col, "life": life, "max": life})

static func update(dt = null):
	for p in parts:
		p.life = p.get("life") - dt
		p.vy = p.get("vy") + p.get("grav", NAN) * dt
		var nx = p.get("x", NAN) + p.get("vx", NAN) * dt
		var ny = p.get("y", NAN) + p.get("vy", NAN) * dt
		if p.get("bounce"):
			if Mundo.solidPx(nx, p.get("y")):
				p.vx = p.get("vx") * -p.get("bounce", NAN)
			else:
				p.x = nx
			var hit = Mundo.solidPx(p.get("x"), ny) or p.get("vy", NAN) > 0 and Mundo.isPlat(floori(float(p.get("x", NAN)) / MWorld.T), floori(ny / MWorld.T)) and floori(float(p.get("y", NAN)) / MWorld.T) < floori(ny / MWorld.T)
			if hit:
				if p.get("casing") and p.get("vy", NAN) > 50 and p.get("rang", NAN) < 2:
					p.rang = p.get("rang") + 1
					Sonido.play("casing")
				p.vy = 0 if abs(p.get("vy", NAN)) < 40 else -p.get("vy", NAN) * p.get("bounce", NAN)
				p.vx = p.get("vx") * 0.6
				if not p.get("vy"):
					p.grav = 0
			else:
				p.y = ny
		else:
			p.x = nx
			p.y = ny
	var n = 0
	for p2 in parts:
		if p2.get("life", NAN) > 0:
			var _t = n
			n += 1
			var _k = _t
			JS.put(parts, _k, p2)
		else:
			spare.append(p2)
	parts.resize(n)
	for l in lines:
		l.life = l.get("life") - dt
	FX.lines = lines.filter(func(l2 = null): return l2.get("life", NAN) > 0)
	for r in rings:
		r.life = r.get("life") - dt
	FX.rings = rings.filter(func(r2 = null): return r2.get("life", NAN) > 0)

