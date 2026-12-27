class_name Secretos
extends RefCounted
# «Secretos» en js/gfx/huellas.js

static var src = null
static var L = []
static var silba = 0
static var dt0 = 0
static var sala
static var rotos
static var w


static func _arranca():
	pass


static func busca():
	Secretos.src = Mundo.grid
	Secretos.sala = Campana.room.get("id")
	Secretos.L = []
	var vis = {}
	var r = 1
	while r < MWorld.MH - 1:
		var c = 1
		while c < MWorld.MW - 1:
			if Mundo.at(c, r) != MWorld.CRACK:
				c += 1
				continue
			var id = Salas.chunk(c, r)
			if vis.has(id):
				c += 1
				continue
			JS.mete(vis, id, true)
			var S = []
			var y = 1
			while y < MWorld.MH - 1:
				var x = 1
				while x < MWorld.MW - 1:
					if Mundo.at(x, y) == MWorld.CRACK and Salas.chunk(x, y) == id:
						for _d in [[-1, 0], [1, 0], [0, -1], [0, 1]]:
							var dx = _d[0]
							var dy = _d[1]
							if Mundo.at(x + dx, y + dy) == MWorld.AIR:
								S.append([x, y, dx, dy])
					x += 1
				y += 1
			if S.size():
				L.append({
					id = id, S = S, x = float(JS.reduce(S, func(a = null, q = null): return a + q[0], 0)) / S.size() * MWorld.T + 8,
					y = float(JS.reduce(S, func(a = null, q = null): return a + q[1], 0)) / S.size() * MWorld.T + 8,
				 })
			c += 1
		r += 1

static func clave():
	var n = 0
	for o in L:
		n += 1 if Campana.has_((("roto:" + JS.s(sala)) + ":") + o.get("id")) else 0
	return n

static func tick(dt = null):
	if not Juego.camp or not Campana.room != null or Juego.mode != "play":
		return
	if sala != Campana.room.get("id") or not JS.eq(src, Mundo.grid):
		Secretos.busca()
		Secretos.rotos = Secretos.clave()
	var p = Juego.player
	Secretos.silba -= dt
	var w2 = p.whipT > 0
	if w2 and not w:
		Secretos.toca(p.x + p.face * 22, p.y - 14)
	Secretos.w = w2
	for o in L:
		if Campana.has_((("roto:" + JS.s(sala)) + ":") + o.get("id")):
			continue
		var d = JS.hypot(o.get("x", NAN) - p.x, o.get("y", NAN) - p.y + 14)
		if d > 300:
			continue
		if JS.azar() < dt * 9:
			Secretos.polvo(o)
		if d < 130 and silba <= 0 and not Juego.fighting:
			Secretos.silba = MWorld.rnd(2.6, 5)
			var _f = func():
				Sonido.noise(1.5, 900, 0.2, "bandpass", 7, 1300)
				Sonido.noise(1.2, 220, 0.18, "lowpass", 1, 120, 0.1)
			Sonido.place(o.get("x"), o.get("y"), _f, 1.1)

static func polvo(o = null):
	var _d = JS.at(o.get("S"), int(JS.azar() * o.get("S").size()))
	var x = _d[0]
	var y = _d[1]
	var dx = _d[2]
	var dy = _d[3]
	var d = MWorld.rnd(16, 40)
	var sx = x * MWorld.T + 8 + dx * d + (MWorld.rnd(-14, 14) if dy else 0)
	var sy = y * MWorld.T + 8 + dy * d + (MWorld.rnd(-10, 10) if dx else 0)
	FX.add(sx, sy, -dx * d * 1.1, -dy * d * 1.1, 0.8, MWorld.pick([MArtPalette.PAL.sand[3], MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[2]]), 1, 0)

# Golpear cerca suena a hueco
static func toca(x = null, y = null):
	if not Juego.camp:
		return
	for o in L:
		if JS.hypot(o.get("x", NAN) - x, o.get("y", NAN) - y) < 46 and not Campana.has_((("roto:" + JS.s(sala)) + ":") + o.get("id")):
			var _f = func():
				Sonido.tone(120, 0.3, 0.5, "triangle", 70)
				Sonido.noise(0.35, 300, 0.4, "lowpass", 2, 120)
			Sonido.place(o.get("x"), o.get("y"), _f)
			if not Campana.one("sabe_hueco"):
				Campana.pon("sabe_hueco")
				Interfaz.say("Suena a hueco")
			for i in 8:
				Secretos.polvo(o)
			return

static func draw(g = null, inside = null):
	for o in L:
		if Campana.has_((("roto:" + JS.s(sala)) + ":") + o.get("id")):
			continue
		var r = MArtPixel.seeded(o.get("id").length() * 31 + floori(o.get("x", NAN) + 0.5))
		for i in range(min(5, o.get("S").size() * 2)):
			var _d = JS.at(o.get("S"), int(r.call() * o.get("S").size()))
			var x = _d[0]
			var y = _d[1]
			var dx = _d[2]
			var dy = _d[3]
			var X = (x * MWorld.T + 8 + dx * 6) * MArtPixel.A + (int(r.call() * 20 - 10) if dy else -dx * 3)
			var Y = (y * MWorld.T + 8 + dy * 6) * MArtPixel.A + (int(r.call() * 20 - 10) if dx else -dy * 3)
			if not inside.call(X, Y, 20):
				continue
			for k in 3:
				MArtPixel.L(g, X + k * 3 - 3, Y - 4, X + k * 3 - 5, Y + 3 + k, 1, Decor.biome.get("crust")[2] if Decor.biome != null else MArtPalette.PAL.sand[4])

