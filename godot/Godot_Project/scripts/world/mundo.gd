class_name Mundo
extends RefCounted
## Escenario: rejilla de casillas de 16 px, colisiones, trazado de balas y objetos interactivos.
## Las dimensiones cambian con cada sala (ver rooms.js); la arena original mide 76x27.
# «World» en js/world.js

static var grid
static var spawns
static var room = null
static var arena = true
static var ghost = false
static var objs = []
static var moviles = []
static var barrels
static var bell
static var target
static var bottle
static var relic
static var gateY
static var gates
static var presses
static var gas
static var hooks
static var cracks
static var flood


static func _arranca():
	grid = JS.u8(MWorld.MW * MWorld.MH)
	spawns = [[6, 22], [14, 22], [22, 22], [30, 22], [38, 24], [51, 22], [12, 18], [38, 18], [63, 17], [71, 17]].map(_Mundo_spawns)


static func fill(c0 = null, r0 = null, c1 = null, r1 = null, v = null):
	var r = r0
	while JS.le(r, r1):
		var c = c0
		while JS.le(c, c1):
			JS.put(grid, JS.mas(JS.num(r) * MWorld.MW, c), v)
			c = JS.num(c) + 1
		r = JS.num(r) + 1

static func resize(w = null, h = null):
	Mundo.moviles = []
	MWorld.MW = w
	MWorld.MH = h
	MWorld.WORLD_W = w * MWorld.T
	MWorld.WORLD_H = h * MWorld.T
	if grid.size() != w * h:
		Mundo.grid = JS.u8(w * h)
	JS.llena(grid, MWorld.AIR)

static func at(c = null, r = null):
	return Salas.outside(room, c, r) if JS.lt(c, 0) or JS.ge(c, MWorld.MW) or JS.lt(r, 0) or JS.ge(r, MWorld.MH) else JS.at(grid, JS.mas(JS.num(r) * MWorld.MW, c))

static func solid(c = null, r = null):
	return JS.at(MWorld.SOLID, Mundo.at(c, r))

static func isPlat(c = null, r = null):
	var t = Mundo.at(c, r)
	return t == MWorld.PLAT or t == MWorld.GHOST and ghost

static func solidPx(x = null, y = null):
	return Mundo.solid(floori(float(JS.num(x)) / MWorld.T), floori(float(JS.num(y)) / MWorld.T))

# La arena original: el pueblo de Seis Tumbas
static func build():
	Mundo.resize(76, 27)
	Mundo.arena = true
	Mundo.objs = []
	Mundo.room = null
	var f = JS.metodo(fill, "bind", [Mundo])
	f.call(0, 22, MWorld.MW - 1, MWorld.MH - 1, MWorld.ROCK)
	f.call(0, 0, 1, 21, MWorld.ROCK)
	# paredes del cañón
	f.call(MWorld.MW - 2, 0, MWorld.MW - 1, 21, MWorld.ROCK)
	# zanja de la vía
	f.call(33, 22, 43, 23, MWorld.AIR)
	f.call(58, 17, 73, 21, MWorld.ROCK)
	# meseta y túnel de la mina
	f.call(58, 19, 73, 21, MWorld.AIR)
	f.call(58, 19, 58, 21, MWorld.GATE)
	f.call(68, 19, 68, 21, MWorld.PLANKS)
	f.call(6, 18, 20, 18, MWorld.PLAT)
	# salón: balcón y tejado
	f.call(8, 14, 18, 14, MWorld.PLAT)
	f.call(23, 10, 28, 10, MWorld.PLAT)
	f.call(31, 18, 45, 18, MWorld.PLAT)
	# campanario central
	f.call(34, 14, 42, 14, MWorld.PLAT)
	f.call(53, 19, 57, 19, MWorld.PLAT)
	f.call(48, 13, 54, 13, MWorld.PLAT)
	f.call(61, 13, 69, 13, MWorld.PLAT)
	f.call(24, 21, 25, 21, MWorld.CRATE)
	f.call(25, 20, 25, 20, MWorld.CRATE)
	f.call(47, 21, 48, 21, MWorld.CRATE)
	f.call(66, 16, 66, 16, MWorld.CRATE)
	var _f = func(_p = null):
		var c = JS.at(_p, 0)
		var r = JS.at(_p, 1)
		return { x = c * MWorld.T + 8, y = r * MWorld.T, on = true, fuse = 0 }
	Mundo.barrels = [[17, 22], [28, 22], [36, 24], [50, 22], [62, 17], [38, 14], [10, 18]].map(_f)
	Mundo.bell = { x = 38 * MWorld.T + 8, y = 186, r = 10, swing = 0, cd = 0 }
	Mundo.target = { x = 71 * MWorld.T, y = 196, r = 8, hit = false }
	Mundo.bottle = { x = 63 * MWorld.T + 8, y = 22 * MWorld.T, on = true }
	Mundo.relic = { x = 71 * MWorld.T, y = 22 * MWorld.T, on = true }
	Mundo.gateY = 0

static func refill():
	for b in barrels:
		b.on = true
		b.fuse = 0
	bottle.on = true

static func update(dt = null):
	for k in barrels:
		var _si = k.get("on") and k.get("fuse", NAN) > 0
		if _si:
			k.fuse = k.get("fuse") - dt
			_si = k.get("fuse") <= 0
		if _si:
			Juego.explode(k)
	if Juego.camp:
		Artes.tick(dt)
	if not arena:
		return
	var b = bell
	b.cd = max(0, b.get("cd", NAN) - dt)
	b.swing = b.get("swing") * pow(0.35, dt)
	if target.get("hit"):
		Mundo.gateY = min(48, gateY + 60 * dt)

static func openGate():
	if target.get("hit"):
		return
	target.hit = true
	Mundo.fill(58, 19, 58, 21, MWorld.AIR)
	if Juego.camp:
		Campana.pon("seis_mina")
	Sonido.play("gate")
	Juego.toast("La mina se ha abierto", "Al este, bajo la meseta")

static func breakPlanks():
	if not arena or Mundo.at(68, 20) != MWorld.PLANKS:
		return
	Mundo.fill(68, 19, 68, 21, MWorld.AIR)
	for r in range(19, 22):
		Destrozos.tile(68, r, MWorld.PLANKS)
	Sonido.play("crack")
	Juego.shake(4)
	if Juego.camp:
		Campana.pon("seis_tablas")
	for i in 26:
		FX.add(68 * MWorld.T + 8, 19 * MWorld.T + JS.azar() * 48, MWorld.rnd(-120, 120), MWorld.rnd(-160, 20), MWorld.rnd(0.5, 1.2), MWorld.pick(["#8a6438", "#46301f", "#2d1b14"]), 3, 700, 0.3)

static func boxHits(l = null, t = null, r = null, b = null):
	for y in range(floori(float(t) / MWorld.T), floori(float(b) / MWorld.T) + 1):
		for x in range(floori(l / MWorld.T), floori(r / MWorld.T) + 1):
			if Mundo.solid(x, y):
				return true
	return false

# Mueve un cuerpo {x, y (pies), w, h, vx, vy}. Las plataformas solo frenan al caer.
static func move(e = null, dt = null):
	var hw = e.w / 2.0
	e.wall = 0
	if e.vx:
		var nx = e.x + e.vx * dt
		if Mundo.boxHits(nx - hw, e.y - e.h + 0.01, nx + hw, e.y - 0.01):
			e.wall = sign(e.vx)
			e.x = floori((nx + hw) / MWorld.T) * MWorld.T - hw - 0.01 if JS.gt(e.vx, 0) else (floori((nx - hw) / MWorld.T) + 1) * MWorld.T + hw + 0.01
			e.vx = 0
		else:
			e.x = nx
	var ny = e.y + e.vy * dt
	var y0 = e.y
	e.ground = false
	e.onPlat = false
	if e.vy >= 0:
		var r = floori(float(ny) / MWorld.T)
		var top = r * MWorld.T
		var land = false
		var plat = true
		for c in range(floori((e.x - hw) / MWorld.T), floori((e.x + hw) / MWorld.T) + 1):
			if Mundo.solid(c, r):
				land = true
				plat = false
			elif Mundo.isPlat(c, r) and not e.drop > 0 and JS.le(e.y, top + 0.01):
				land = true
		if land:
			e.y = top
			e.fallV = e.vy
			e.vy = 0
			e.ground = true
			e.onPlat = plat
		else:
			e.y = ny
	elif Mundo.boxHits(e.x - hw, ny - e.h, e.x + hw, e.y - 0.01):
		e.y = (floori(float(ny - e.h) / MWorld.T) + 1) * MWorld.T + e.h + 0.01
		e.vy = 0
	else:
		e.y = ny
	if moviles.size():
		Artes.pisa(e, y0)

# Recorre una línea; step(x, y) puede devolver true para detenerla.
static func ray(x = null, y = null, dx = null, dy = null, max_ = null, step = null):
	for d in range(0, ceili(max_), 2):
		var px = x + dx * d
		var py = y + dy * d
		if step and step.call(px, py):
			return { x = px, y = py, d = d }
		if Mundo.solidPx(px, py):
			return { x = px, y = py, d = d, tile = Mundo.at(floori(float(px) / MWorld.T), floori(float(py) / MWorld.T)) }
	return { x = x + dx * max_, y = y + dy * max_, d = max_ }

static func sees(x0 = null, y0 = null, x1 = null, y1 = null):
	var _t = JS.hypot(x1 - x0, y1 - y0)
	var d = _t if _t else 1
	return Mundo.ray(x0, y0, float(x1 - x0) / d, float(y1 - y0) / d, d).get("d", NAN) >= d

static func _Mundo_spawns(_p = null):
	var c = JS.at(_p, 0)
	var r = JS.at(_p, 1)
	return { x = c * MWorld.T + 8, y = r * MWorld.T }

