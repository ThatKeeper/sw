class_name Salas
extends RefCounted
## Salas de la campaña. Cada sala ocupa celdas de 32x18 casillas en la cuadrícula del mundo (como el mapa del jugador),
## así las conexiones se deducen por vecindad: basta con declarar qué lados están abiertos ("L0 R1 U0 D2").
## La geometría y los objetos se escriben con un lenguaje mínimo en js/data/salas-*.js (ver docs/ARQUITECTURA.md).
# «Rooms» en js/rooms.js

static var cells = null


static var _bordes := {} ## sala -> salidas con su hueco ya medido


static func _arranca():
	pass


static func index():
	Salas.cells = {}
	for r in MRooms.ROOMS.values():
		if not r.get("inside"):
			for j in range(r.get("h")):
				for i in range(r.get("w")):
					var _k = (JS.s(r.get("x", NAN) + i) + ",") + JS.s(r.get("y", NAN) + j)
					cells[_k] = r

static func exits(r = null):
	var _t = JS.g(r, "exits")
	if not JS.t(_t):
		JS.put(r, "exits", JS.llenos(JS.metodo(JS.g(r, "ex") if JS.t(JS.g(r, "ex")) else "", "split", [" "])).map(func(s = null): return { side = JS.g(s, 0), n = JS.num(JS.trozo(s, 1)) }))
		_t = JS.g(r, "exits")
	return _t


# Algunas salas tienen variante viva durante el prólogo (r.pro)
static func live(r = null):
	var _t2
	if r != null and r.get("pro") != null and Juego.camp and Campana.S != null and Campana.one("prologo"):
		var _t = r.get("alive")
		if not _t != null:
			r.alive = JS.asigna({}, [r, { boss = null, amb = null }, r.get("pro"), { exits = null }])
			_t = r.get("alive")
		_t2 = _t
	else:
		_t2 = r
	return _t2

static func sky(r = null):
	return MDataBiomas.BIOME.get(JS.k(JS.g(r, "biome"))).get("sky")


# Sala y salida al otro lado
static func across(r = null, e = null):
	if not cells != null:
		Salas.index()
	var S = { L = [-1, JS.g(e, "n")], R = [JS.g(r, "w"), JS.g(e, "n")], U = [JS.g(e, "n"), -1], D = [JS.g(e, "n"), JS.g(r, "h")] }.get(JS.k(JS.g(e, "side")))
	var x = JS.mas(JS.g(r, "x"), JS.at(S, 0))
	var y = JS.mas(JS.g(r, "y"), JS.at(S, 1))
	var to = Salas.live(cells.get((JS.s(x) + ",") + JS.s(y)))
	if not to != null:
		return null
	var side = { L = "R", R = "L", U = "D", D = "U" }.get(JS.k(JS.g(e, "side")))
	var n = JS.num(y) - to.get("y", NAN) if side == "L" or side == "R" else JS.num(x) - to.get("x", NAN)
	return { room = to, exit = JS.metodo(Salas.exits(to), "find", [func(q = null): return q.get("side") == side and q.get("n") == n]) }


# Hueco de una salida en casillas: rango [a, b] (filas o columnas) y fila del suelo
static func gap(r = null, e = null):
	if JS.t(JS.g(r, "arena")):
		return {"a": 0, "b": 16, "floor": 17}
	if JS.eq(JS.g(e, "side"), "U") or JS.eq(JS.g(e, "side"), "D"):
		return { a = JS.num(JS.g(e, "n")) * MRooms.CW + 14, b = JS.num(JS.g(e, "n")) * MRooms.CW + 17 }
	# si justo encima hay otra entrada, el hueco no se come su suelo
	var top = JS.num(JS.g(e, "n")) * MRooms.CH
	var to = Salas.across(r, e)
	var _t = Salas.sky(r)
	var _t2 = to if _t else _t
	var open = Salas.sky(to.get("room")) if JS.t(_t2) else _t2
	var over = JS.metodo(Salas.exits(r), "some", [func(q = null): return JS.eq(q.get("side"), JS.g(e, "side")) and q.get("n") == JS.num(JS.g(e, "n")) - 1])
	return {"a": (top - (0 if over else 3) if JS.t(JS.g(e, "n")) else 0) if open else top + 11, "b": top + 14, "floor": top + MRooms.FLOOR, "open": open}


# Las entradas altas siguen rectas: tablones desde la repisa hasta la columna 10, o hasta la entrada de enfrente si la sala es un pozo
static func ledge(r = null, e = null, at = null):
	if not JS.eq(JS.g(e, "side"), "L") and not JS.eq(JS.g(e, "side"), "R") or JS.ge(JS.g(e, "n"), JS.num(JS.g(r, "h")) - 1):
		return null
	var W = JS.num(JS.g(r, "w")) * MRooms.CW
	var y = JS.num(JS.g(e, "n")) * MRooms.CH + MRooms.FLOOR
	var pair = JS.eq(JS.g(r, "w"), 1) and JS.metodo(Salas.exits(r), "some", [func(q = null): return q.get("side") == ("R" if JS.eq(JS.g(e, "side"), "L") else "L") and JS.eq(q.get("n"), JS.g(e, "n"))])
	if pair:
		return [5, W - 6, y]
	var s = 1 if JS.eq(JS.g(e, "side"), "L") else -1
	var c0 = 5 if s > 0 else W - 6
	var n = [0]
	while n[0] < 6 and [-2, -1, 0, 1, 2].all(func(d = null): return at.call(c0 + s * n[0], y + d) == MWorld.AIR):
		n[0] += 1
	return ([c0, c0 + n[0] - 1, y] if s > 0 else [c0 - n[0] + 1, c0, y]) if n[0] else null

static func outside(r = null, c = null, row = null):
	# qué hay más allá del borde
	if r == null: return MWorld.ROCK if c < 0 or c >= MWorld.MW else MWorld.AIR if row < 0 else MWorld.ROCK
	var L = _bordes.get(r.id)
	if L == null or not is_same(L[0], r):
		L = [r, exits(r).map(func(e): return [e.side, gap(r, e), e.n]), sky(r)]
		_bordes[r.id] = L
	for e in L[1]:
		var g: Dictionary = e[1]
		match e[0]:
			"L", "R":
				if (c < 0 if e[0] == "L" else c >= MWorld.MW) and (row >= g.a and row <= g.b or g.get("open") and row < 0 and e[2] == 0): return MWorld.AIR
			"U", "D":
				if (row < 0 if e[0] == "U" else row >= MWorld.MH) and c >= g.a and c <= g.b: return MWorld.AIR
	# A cielo abierto, lo que toca el borde superior (acantilados, verjas) sigue hacia arriba: no se salta por encima
	return MWorld.AIR if row < 0 and c >= 0 and c < MWorld.MW and L[2] and not MWorld.SOLID[Mundo.grid[int(c)]] else MWorld.ROCK

static func parse(s = null):
	return JS.llenos(JS.metodo(s if JS.t(s) else "", "split", [";"]).map(func(q = null): return q.strip_edges())).map(func(q = null): return JS.parte(q, JS.re("\\s+", "")))


# Construye la rejilla en World. flags: función que dice si una condición de la partida se cumple.
static func build(r = null, has = null):
	var w = Mundo
	w.ghost = false
	if r.get("arena"):
		w.build()
		w.room = r
		w.fill(MWorld.MW - 2, 0, MWorld.MW - 1, 16, MWorld.AIR)
		if has.call("seis_mina"):
			w.target.hit = true
			w.gateY = 48
			w.fill(58, 19, 58, 21, MWorld.AIR)
		if has.call("seis_tablas"):
			w.fill(68, 19, 68, 21, MWorld.AIR)
		w.relic.on = not has.call("seis_reliquia")
		w.gates = []
		w.presses = []
		w.gas = []
		Salas.objects(r)
		return
	w.resize(r.get("w", NAN) * MRooms.CW, r.get("h", NAN) * MRooms.CH)
	w.arena = false
	w.room = r
	w.barrels = []
	w.objs = []
	w.gates = []
	w.presses = []
	w.gas = []
	w.hooks = []
	w.relic = null
	w.bottle = null
	w.target = w.bottle
	w.bell = w.target
	w.cracks = {}
	var f = JS.metodo(w.fill, "bind", [w])
	var sky2 = Salas.sky(r)
	var rn = Salas.rand(r.get("id"))
	f.call(0, MWorld.MH - 3, MWorld.MW - 1, MWorld.MH - 1, MWorld.ROCK)
	f.call(0, 0, 1, MWorld.MH - 1, MWorld.ROCK)
	f.call(MWorld.MW - 2, 0, MWorld.MW - 1, MWorld.MH - 1, MWorld.ROCK)
	if not sky2:
		f.call(0, 0, MWorld.MW - 1, 1, MWorld.ROCK)
		if not r.get("inside") and not MDataBiomas.BIOME.get(r.get("biome")).get("flat"):
			var c = 2
			while c < MWorld.MW - 2:
				var n = int(2 + rn.call() * 5)
				var d = int(rn.call() * 2.6)
				if d:
					f.call(c, 2, min(MWorld.MW - 3, c + n), 1 + d, MWorld.ROCK)
				c += n
	var ex = Salas.exits(r)
	for e in JS.lista(ex):
		if (JS.eq(JS.g(e, "side"), "L") or JS.eq(JS.g(e, "side"), "R")) and JS.lt(JS.g(e, "n"), r.get("h", NAN) - 1):
			var y = JS.num(JS.g(e, "n")) * MRooms.CH + MRooms.FLOOR
			if JS.eq(JS.g(e, "side"), "L"):
				f.call(0, y, 4, y + 2, MWorld.ROCK)
			else:
				f.call(MWorld.MW - 5, y, MWorld.MW - 1, y + 2, MWorld.ROCK)
	for o in Salas.parse(r.get("ops")):
		var n2 = JS.mapea(o.slice(1), JS.num)
		var k = JS.at(o, 0)
		if MRooms.OP_TILE.has(k):
			f.call(JS.at(n2, 0), JS.at(n2, 1), JS.at(n2, 2) if JS.at(n2, 2) != null else JS.at(n2, 0), JS.at(n2, 3) if JS.at(n2, 3) != null else JS.at(n2, 1), MRooms.OP_TILE.get(k))
		elif k == "P":
			f.call(JS.at(n2, 0), JS.at(n2, 1), JS.at(n2, 2), JS.at(n2, 1), MWorld.PLAT)
		elif k == "E":
			f.call(JS.at(n2, 0), JS.at(n2, 1), JS.at(n2, 2), JS.at(n2, 1), MWorld.GHOST)
		elif k == "S":
			f.call(JS.at(n2, 0), JS.at(n2, 1), JS.at(n2, 2), JS.at(n2, 1), MWorld.SPIKE)
		elif k == "H":
			w.hooks.append({ x = JS.num(JS.at(n2, 0)) * MWorld.T + 8, y = JS.num(JS.at(n2, 1)) * MWorld.T + 8 })
		elif k == "B":
			w.barrels.append({ x = JS.num(JS.at(n2, 0)) * MWorld.T + 8, y = JS.num(JS.at(n2, 1)) * MWorld.T, on = true, fuse = 0 })
		elif k == "G":
			var g = JS.mapea(o.slice(2), JS.num)
			var open = has.call(JS.at(o, 1))
			w.gates.append({ id = JS.at(o, 1), c0 = JS.at(g, 0), r0 = JS.at(g, 1), c1 = JS.at(g, 2), r1 = JS.at(g, 3), open = open, y = 1 if open else 0 })
			if not open:
				f.callv(g + [MWorld.GATE])
		elif k == "V":
			w.presses.append({
				x = JS.num(JS.at(n2, 0)) * MWorld.T, w = JS.num(JS.at(n2, 1) if JS.t(JS.at(n2, 1)) else 3) * MWorld.T, top = JS.num(JS.at(n2, 2)) * MWorld.T,
				bot = JS.num(JS.at(n2, 3)) * MWorld.T, per = JS.at(n2, 4) if JS.t(JS.at(n2, 4)) else 2.4, ph = JS.at(n2, 5) if JS.t(JS.at(n2, 5)) else 0, y = 0,
			 })
		elif k == "N":
			w.gas.append({
				x0 = JS.num(JS.at(n2, 0)) * MWorld.T, y0 = JS.num(JS.at(n2, 1)) * MWorld.T, x1 = JS.num(JS.at(n2, 2)) * MWorld.T + MWorld.T,
				y1 = JS.num(JS.at(n2, 3)) * MWorld.T + MWorld.T,
			 })
	for e2 in JS.lista(ex):
		var g2 = Salas.gap(r, e2)
		if JS.eq(JS.g(e2, "side"), "L"):
			f.call(0, g2.get("a"), 1, g2.get("b"), MWorld.AIR)
		elif JS.eq(JS.g(e2, "side"), "R"):
			f.call(MWorld.MW - 2, g2.get("a"), MWorld.MW - 1, g2.get("b"), MWorld.AIR)
		elif JS.eq(JS.g(e2, "side"), "U"):
			for row in 5:
				var c2 = g2.get("a")
				while c2 <= g2.get("b", NAN):
					if w.at(c2, row) == MWorld.ROCK:
						JS.put(w.grid, row * MWorld.MW + c2, MWorld.AIR)
					c2 += 1
		else:
			f.call(g2.get("a"), MWorld.MH - 3, g2.get("b"), MWorld.MH - 1, MWorld.AIR)
			f.call(g2.get("a"), MWorld.MH - 3, g2.get("b"), MWorld.MH - 3, MWorld.PLAT)
	for e3 in JS.lista(ex):
		var g3 = Salas.ledge(r, e3, func(c3 = null, q = null): return w.at(c3, q))
		if g3 != null:
			var c4 = JS.at(g3, 0)
			while c4 <= JS.at(g3, 1):
				if w.at(c4, JS.at(g3, 2)) == MWorld.AIR:
					f.call(c4, JS.at(g3, 2), c4, JS.at(g3, 2), MWorld.PLAT)
				c4 += 1
	# Paredes y tapias ya rotas en la partida
	var q2 = 0
	while q2 < MWorld.MW * MWorld.MH:
		if JS.at(w.grid, q2) == MWorld.CRACK or JS.at(w.grid, q2) == MWorld.SEAL or JS.at(w.grid, q2) == MWorld.PLANKS:
			if has.call((("roto:" + r.get("id")) + ":") + Salas.chunk(JS.mod(q2, MWorld.MW), int(float(q2) / MWorld.MW))):
				JS.put(w.grid, q2, MWorld.AIR)
		q2 += 1
	Salas.objects(r)

static func objects(r = null):
	for o in Salas.parse(r.get("obj")):
		Mundo.objs.append({ k = JS.at(o, 0), id = JS.at(o, 1), x = JS.num(JS.at(o, 2)) * MWorld.T + 8, y = JS.num(JS.at(o, 3)) * MWorld.T, arg = o.slice(4) })

static func rand(id = null):
	var h = [7]
	for ch in id:
		h[0] = JS.i32(h[0] * 31 + ch.unicode_at(0))
	var _f = func():
		h[0] = JS.i32(JS.imul(h[0] ^ JS.ushr(h[0], 15), 2246822519) + 0x9e3779b9)
		return JS.ushr(h[0], 0) / 4294967296.0
	return _f


# Identifica una pared rompible por su esquina superior izquierda declarada en ops
static func chunk(c = null, r = null):
	var room = Mundo.room
	for o in Salas.parse(room.get("ops")):
		if "KZW".contains(JS.at(o, 0)):
			var n = JS.mapea(o.slice(1), JS.num)
			if JS.ge(c, JS.at(n, 0)) and JS.le(c, JS.at(n, 2) if JS.at(n, 2) != null else JS.at(n, 0)) and JS.ge(r, JS.at(n, 1)) and JS.le(r, JS.at(n, 3) if JS.at(n, 3) != null else JS.at(n, 1)):
				return (JS.s(JS.at(n, 0)) + "_") + JS.s(JS.at(n, 1))
	return (JS.s(c) + "_") + JS.s(r)
