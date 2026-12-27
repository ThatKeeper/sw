class_name Destrozos
extends RefCounted
## DESTRUCCIÓN. Cacharros de atrezo que se rompen, ruedan, se balancean o caen. No frenan a nadie, no dan nada y las balas los atraviesan:
## el mapa, los atajos y los combates son exactamente los mismos con esto encendido o apagado.
# «Destrozos» en js/gfx/destrozos.js

static var ver = 0
static var list = []
static var bits
static var bi = 0
static var broken
static var src = null
static var hush = 0
static var cans = {}
# ancho y alto en unidades, materia, golpes que aguanta, cuelga, rueda
static var TIPO
static var SITIO
static var pon
static var guarda
static var tv
static var tsrc
static var tl
static var lv
static var firma:
	get:
		return _get_firma()


static func _arranca():
	bits = JS.hazte(280, func(): return { on = false })
	broken = {}
	TIPO = {
		caja = { w = 15, h = 14, m = "madera", hp = 2 }, cajon = { w = 20, h = 10, m = "madera", hp = 2 },
		botellas = { w = 11, h = 11, m = "vidrio", hp = 1 }, tinaja = { w = 11, h = 14, m = "loza", hp = 1 }, urna = { w = 10, h = 13, m = "hueso", hp = 1 },
		cubo = { w = 10, h = 9, m = "metal", hp = 99, roll = 1 }, lata = { w = 5, h = 6, m = "metal", hp = 99, roll = 1 },
		tonel = { w = 14, h = 14, m = "madera", hp = 3, roll = 1 }, frasco = { w = 8, h = 12, m = "vidrio", hp = 1 },
		saco = { w = 14, h = 10, m = "ceniza", hp = 2 }, farol = { w = 9, h = 13, m = "vidrio", hp = 1, hang = 1 },
		letrero = { w = 26, h = 12, m = "madera", hp = 2, hang = 2 },
	 }
	SITIO = {
		tierra = ["caja", "caja", "cajon", "botellas", "lata", "cubo", "saco", "tonel"],
		tablas = ["caja", "botellas", "botellas", "tinaja", "cubo", "cajon", "tonel"], veta = ["caja", "cajon", "cubo", "saco", "lata", "tonel"],
		hierro = ["caja", "cubo", "cubo", "lata", "cajon", "tonel"], azulejo = ["frasco", "frasco", "botellas", "cubo"],
		sillar = ["urna", "urna", "tinaja", "caja"], ceniza = ["urna", "saco", "caja", "tinaja"],
	 }


# Bultos quietos que tapan la luz, en píxeles de arte
static func _get_firma():
	var n = 0
	for b in Mundo.barrels:
		if b.get("on"):
			n += 1
	return (JS.s(ver) + ".") + JS.s(n)

static func can(k = null, w = null, h = null, fn = null):
	var c = cans.get(k)
	if not c:
		var g = null
		var _d = MArtPixel.mkCanvas(w, h)
		c = _d[0]
		g = _d[1]
		g.translate(w / 2.0, h)
		fn.call(g)
		cans[k] = c
	return c

static func art(k = null, hurt = null):
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.steel
	var I = MArtPalette.PAL.ink
	var E = MArtPalette.PAL.ember
	var B = MArtPalette.PAL.bone
	var D0 = TIPO.get(JS.k(k))
	var _f = func(g = null):
		match k:
			"caja":
				MArtPixel.R(g, -15, -28, 30, 28, I)
				MArtPixel.R(g, -13, -26, 26, 24, W[0])
				for i in 3:
					MArtPixel.R(g, -13, -26 + i * 8, 26, 7, JS.at(W, 1 + (i & 1)))
					MArtPixel.R(g, -13, -26 + i * 8, 26, 1, W[3])
				MArtPixel.L(g, -8, -4, 8, -23, 3, W[2])
				MArtPixel.L(g, -8, -5, 8, -24, 1, W[4])
				MArtPixel.R(g, -13, -26, 4, 24, W[2])
				MArtPixel.R(g, -13, -26, 1, 24, W[4])
				MArtPixel.R(g, 9, -26, 4, 24, W[2])
				MArtPixel.R(g, 12, -26, 1, 24, W[0])
				MArtPixel.R(g, -13, -26, 26, 2, W[3])
				for a in [[-12, -25], [10, -25], [-12, -5], [10, -5]]:
					MArtPixel.R(g, a[0], a[1], 2, 2, S[3])
				if hurt:
					MArtPixel.P(g, I, [2, -26, 7, -26, 4, -17, 9, -12, 1, -9, 3, -17])
					MArtPixel.L(g, -10, -14, -3, -8, 1, W[5])
			"cajon":
				MArtPixel.R(g, -20, -20, 40, 20, I)
				for i2 in 2:
					MArtPixel.R(g, -18, -18 + i2 * 9, 36, 7, JS.at(W, 2 - i2))
					MArtPixel.R(g, -18, -18 + i2 * 9, 36, 1, W[4])
				MArtPixel.R(g, -14, -18, 3, 16, W[1])
				MArtPixel.R(g, 11, -18, 3, 16, W[1])
				MArtPixel.R(g, -4, -13, 8, 6, B[2])
				MArtPixel.R(g, -2, -11, 4, 2, MArtPalette.PAL.crimson[2])
				if hurt:
					MArtPixel.P(g, I, [4, -18, 10, -18, 7, -10, 9, -3, 3, -8])
			"botellas":
				for _d in [[-7, 17, MArtPalette.PAL.ember[1], E[3]], [1, 21, "#2f5c3a", "#8fc46a"], [8, 15, "#3d545a", "#a9b9cc"]]:
					var x = _d[0]
					var h = _d[1]
					var c = _d[2]
					var d = _d[3]
					MArtPixel.R(g, x - 4, -h + 6, 8, h - 6, I)
					MArtPixel.R(g, x - 2, -h, 4, 8, I)
					MArtPixel.R(g, x - 3, -h + 7, 6, h - 8, c)
					MArtPixel.R(g, x - 1, -h + 1, 2, 7, c)
					MArtPixel.R(g, x - 3, -h + 8, 1, h - 10, d)
					MArtPixel.R(g, x - 2, -h + 11, 4, 4, B[3])
			"tinaja", "urna":
				var C = B if k == "urna" else ["#3a1c14", "#6b3a26", "#93563a", "#bd7d4e", "#dcb978"]
				MArtPixel.P(g, I, [-6, 0, -11, -9, -10, -19, -5, -25, -7, -28, 7, -28, 5, -25, 10, -19, 11, -9, 6, 0])
				MArtPixel.P(g, C[1], [-5, -2, -9, -9, -8, -18, -4, -23, 4, -23, 8, -18, 9, -9, 5, -2])
				MArtPixel.P(g, C[2], [-7, -9, -6, -18, -2, -22, 2, -22, 2, -4, -4, -4])
				MArtPixel.R(g, -6, -27, 12, 2, C[3])
				MArtPixel.R(g, -6, -17, 2, 8, C[4])
				if k == "urna":
					MArtPixel.R(g, -3, -15, 2, 3, I)
					MArtPixel.R(g, 2, -15, 2, 3, I)
					MArtPixel.R(g, -1, -10, 3, 1, I)
				else:
					MArtPixel.R(g, -8, -13, 16, 2, C[0])
			"cubo":
				MArtPixel.P(g, I, [-7, 0, -10, -16, 10, -16, 7, 0])
				MArtPixel.P(g, S[2], [-5, -2, -8, -14, 8, -14, 5, -2])
				MArtPixel.P(g, S[3], [-4, -2, -6, -13, -2, -13, -1, -2])
				MArtPixel.R(g, -8, -15, 16, 2, S[4])
				MArtPixel.R(g, -7, -8, 14, 1, S[1])
				MArtPixel.O(g, 0, -15, 8, S[3], 3.5, 5.9)
			"tonel":
				MArtPixel.D(g, 0, -14, 14, I)
				MArtPixel.D(g, 0, -14, 12, W[2])
				for i3 in range(-10, 11, 5):
					var l = sqrt(144 - i3 * i3) - 1
					MArtPixel.L(g, i3, -14 - l, i3, -14 + l, 1, JS.at(W, 1 if i3 % 2 else 0))
				MArtPixel.O(g, 0, -14, 12, W[4], 3.3, 5.6, 1)
				MArtPixel.O(g, 0, -14, 9, S[2], 0, MArtPixel.TAU_, 2)
				MArtPixel.O(g, 0, -14, 9, S[4], 3.4, 4.8, 1)
				MArtPixel.R(g, -7, -15, 14, 3, W[3])
				MArtPixel.D(g, 4, -18, 2, I)
				if hurt:
					MArtPixel.L(g, -6, -22, 3, -9, 1, I)
			"lata":
				MArtPixel.R(g, -5, -12, 10, 12, I)
				MArtPixel.R(g, -4, -11, 8, 10, S[2])
				MArtPixel.R(g, -4, -8, 8, 4, MArtPalette.PAL.crimson[2])
				MArtPixel.R(g, -3, -11, 1, 10, S[4])
				MArtPixel.R(g, -4, -11, 8, 1, S[4])
			"frasco":
				var c2 = Decor.biome.get("vein") if Decor.biome != null and Decor.biome.get("vein") != null else MArtPalette.PAL.violet
				MArtPixel.P(g, I, [-8, 0, -8, -8, -3, -15, -3, -24, 3, -24, 3, -15, 8, -8, 8, 0])
				MArtPixel.P(g, "#2b3b41", [-6, -1, -6, -8, -1, -15, -1, -22, 1, -22, 1, -15, 6, -8, 6, -1])
				MArtPixel.P(g, JS.at(c2, 2), [-6, -1, -6, -7, 6, -7, 6, -1])
				MArtPixel.R(g, -6, -8, 12, 1, JS.at(c2, 4))
				MArtPixel.R(g, -5, -7, 1, 5, JS.at(c2, 4))
				MArtPixel.R(g, -3, -24, 6, 2, W[4])
			"saco":
				MArtPixel.P(g, I, [-14, 0, -13, -12, -6, -17, -4, -21, 5, -21, 6, -16, 13, -11, 14, 0])
				MArtPixel.P(g, MArtPalette.PAL.sand[1], [-12, -1, -11, -11, -5, -15, 5, -15, 11, -10, 12, -1])
				MArtPixel.P(g, MArtPalette.PAL.sand[2], [-10, -4, -9, -11, -3, -14, 2, -14, 0, -4])
				MArtPixel.R(g, -4, -17, 9, 2, MArtPalette.PAL.crimson[1])
				MArtPixel.L(g, -6, -8, 6, -7, 1, MArtPalette.PAL.sand[0])
				if hurt:
					MArtPixel.P(g, I, [3, -10, 8, -8, 5, -3])
			"farol":
				MArtPixel.R(g, -7, -24, 14, 24, I)
				MArtPixel.R(g, -5, -20, 10, 16, E[1])
				MArtPixel.R(g, -3, -17, 6, 11, E[3])
				MArtPixel.R(g, -1, -13, 2, 6, E[4])
				MArtPixel.R(g, -7, -4, 14, 3, S[2])
				MArtPixel.P(g, S[2], [-8, -20, 0, -27, 8, -20])
				MArtPixel.R(g, -7, -20, 14, 1, S[4])
				MArtPixel.R(g, -1, -19, 1, 15, S[1])
			"letrero":
				MArtPixel.R(g, -26, -23, 52, 22, I)
				MArtPixel.R(g, -24, -21, 48, 8, W[3])
				MArtPixel.R(g, -24, -12, 48, 9, W[2])
				MArtPixel.R(g, -24, -21, 48, 1, W[5])
				for i4 in 6:
					MArtPixel.R(g, -18 + i4 * 6, -16 + (i4 & 1) * 2, 4, 6, JS.at(B, 2 if i4 % 3 else 3))
				MArtPixel.R(g, -23, -19, 2, 2, S[4])
				MArtPixel.R(g, 21, -19, 2, 2, S[4])
	return Destrozos.can(JS.s(k) + ("!" if hurt else ""), D0.get("w", NAN) * MArtPixel.A + 6, D0.get("h", NAN) * MArtPixel.A + 6, _f)

# ---- Colocación: siempre la misma para cada sala ----
static func build():
	Destrozos.ver += 1
	Destrozos.src = Scenery.canvas
	Destrozos.list = []
	for b in bits:
		b.on = false
	if not Perfiles.v.get("de"):
		return
	var id = Mundo.room.get("id") if Mundo.room != null else Campana.room.get("id") if Juego.camp and Campana.room != null else "arena"
	var r = MArtPixel.seeded(JS.reduce(JS.lista(id), func(a = null, c = null): return JS.i32(a * 31 + c.unicode_at(0)), 7))
	var B = Decor.biome
	var _t = SITIO.get(B.get("style") if B != null else "tierra")
	var kinds = _t if _t != null else SITIO.get("tierra")
	var gone2 = Destrozos.gone(id)
	var avoid = Mundo.objs.map(func(o = null): return [o.get("x"), o.get("y"), 40]) + Mundo.barrels.map(func(o = null): return [o.get("x"), o.get("y"), 28]) + JS.filtra(Mundo.spawns, func(): return Mundo.arena).map(func(o = null): return [o.get("x"), o.get("y"), 0]) + (Mundo.gates if Mundo.gates != null else []).map(func(q = null): return [JS.num(JS.mas(JS.mas(q.get("c0"), q.get("c1")), 1)) * 8, JS.num(JS.mas(q.get("r1"), 1)) * MWorld.T, 44]) + (Mundo.presses if Mundo.presses != null else []).map(func(q = null): return [q.get("x", NAN) + q.get("w", NAN) / 2.0, q.get("bot"), q.get("w")])
	var _f_free = func(x = null, y = null):
		var _f = func(_p = null):
			var a = JS.at(_p, 0)
			var b2 = JS.at(_p, 1)
			var d = JS.at(_p, 2)
			return JS.gt(abs(a - x), d) or abs(b2 - y) > 50
		return avoid.all(_f)
	var free = _f_free
	var max_ = min(26, int(6 + MWorld.MW * MWorld.MH / 90.0))
	var floors = []
	var roofs = []
	var y2 = 3
	while y2 < MWorld.MH:
		var x2 = 3
		while x2 < MWorld.MW - 3:
			var t = Mundo.at(x2, y2)
			var up = Mundo.at(x2, y2 - 1)
			if (t == MWorld.ROCK or t == MWorld.PLAT) and up == MWorld.AIR and Mundo.at(x2, y2 - 2) == MWorld.AIR and Mundo.at(x2 - 1, y2 - 1) == MWorld.AIR and Mundo.at(x2 + 1, y2 - 1) == MWorld.AIR:
				floors.append([x2, y2, t])
			if t == MWorld.AIR and up == MWorld.ROCK and Mundo.at(x2, y2 + 1) == MWorld.AIR and Mundo.at(x2, y2 + 2) == MWorld.AIR and Mundo.at(x2, y2 + 3) == MWorld.AIR:
				roofs.append([x2, y2])
			x2 += 1
		y2 += 1
	var _f_add = func(k = null, x3 = null, y3 = null, o = null):
		var n = ((k + JS.s(floori(x3 + 0.5))) + ".") + JS.s(floori(y3 + 0.5))
		var q = JS.une([{"n": n, "k": k, "d": TIPO.get(k), "x": x3, "y": y3, "vx": 0, "vy": 0, "a": 0, "va": 0, "hp": TIPO.get(k).get("hp"), "rest": true, "off": gone2.has(n)}, JS.dic(o)])
		list.append(q)
		return q
	var add = _f_add
	var i = 0
	while i < 160 and list.size() < max_ and floors.size():
		var _d = JS.at(floors, int(r.call() * floors.size()))
		var c = JS.at(_d, 0)
		var y4 = JS.at(_d, 1)
		var t2 = JS.at(_d, 2)
		var x4 = c * MWorld.T + 8 + int(r.call() * 7 - 3)
		var Y = y4 * MWorld.T
		if not free.call(x4, Y) or list.any(func(q2 = null): return abs(q2.get("x", NAN) - x4) < 34 and abs(q2.get("y", NAN) - Y) < 40):
			i += 1
			continue
		var k2 = JS.at(kinds, int(r.call() * kinds.size()))
		add.call(k2, x4, Y)
		if k2 == "caja" and r.call() < 0.4 and Mundo.at(c, y4 - 3) == MWorld.AIR:
			add.call("caja", x4 + int(r.call() * 4 - 2), Y - 14, { on = list.size() - 1 })
		elif k2 == "caja" and r.call() < 0.35:
			add.call("lata", x4 + 1, Y - 14, { on = list.size() - 1 })
		i += 1
	var i2 = 0
	var n2 = 0
	while i2 < 80 and n2 < min(5, 1 + MWorld.MW * MWorld.MH / 500.0) and roofs.size():
		var _d2 = JS.at(roofs, int(r.call() * roofs.size()))
		var c2 = _d2[0]
		var y5 = _d2[1]
		var x5 = c2 * MWorld.T + 8
		if list.any(func(q3 = null): return abs(q3.get("x", NAN) - x5) < 90 if q3.get("d").get("hang") else q3.get("d").get("hang")) or JS.metodo(Scenery.lamps, "some", [func(l = null): return JS.hypot(JS.num(JS.g(l, "x")) - x5, JS.num(JS.g(l, "y")) - y5 * MWorld.T) < 90]) or not free.call(x5, y5 * MWorld.T + 40):
			i2 += 1
			continue
		var k3 = "farol" if r.call() < 0.7 else "letrero"
		add.call(k3, x5, y5 * MWorld.T, {"ax": x5, "ay": y5 * MWorld.T, "len": 12 + r.call() * 14, "a": 0, "va": 0, "hung": true, "rest": false})
		n2 += 1
		i2 += 1

# En la campaña lo roto se guarda con la partida; en el pueblo lo recogen mientras duermes (Camp.refresh)
static func gone(id = null):
	if Juego.camp and Campana.S != null and not Trial.on != null:
		var _t = Campana.S.get("rotos")
		if not _t != null:
			Campana.S.rotos = {}
			_t = Campana.S.get("rotos")
		var Z = _t
		var L = Z.get(JS.k(id)) if JS.t(Z.get(JS.k(id))) else []
		Destrozos.pon = JS.conjunto(L)
		var s = pon
		Destrozos.guarda = { L = L, Z = Z, id = id }
		return s
	Destrozos.guarda = null
	var s2 = broken.get(id)
	if not s2 != null:
		s2 = {}
		JS.mete(broken, id, s2)
		if broken.size() > 8:
			broken.erase(JS.g(JS.metodo(broken.keys(), "next", []), "value"))
	Destrozos.pon = s2
	return s2

# Apunta un cacharro roto: en la campaña, además, en la partida guardada
static func apunta(n = null):
	var G = guarda
	if G != null and not pon.has(n) and JS.lt(JS.len(G.get("L")), 40):
		JS.metodo(G.get("L"), "push", [n])
		G.get("Z")[JS.k(G.get("id"))] = G.get("L")
	JS.mete(pon, n, true)

static func at(q = null):
	return [q.get("ax", NAN) + sin(q.get("a", NAN)) * (q.get("len", NAN) + 7), q.get("ay", NAN) + cos(q.get("a", NAN)) * (q.get("len", NAN) + 7)] if q.get("hung") else [q.get("x"), q.get("y", NAN) - q.get("d").get("h", NAN) / 2.0]

# ---- Golpes ----
static func hit(q = null, dx = null, dy = null, k = null):
	if q.get("off") or q.get("grace", NAN) > 0:
		return
	var _d = Destrozos.at(q)
	var x = JS.at(_d, 0)
	var y = JS.at(_d, 1)
	var M = Motas
	var m = q.get("d").get("m")
	q.grace = 0.05
	if q.get("k") == "tonel":
		q.hp = q.get("hp") - max(1, floori(k + 0.5))
		if q.get("hp", NAN) <= 0:
			return Destrozos.smash(q, dx, dy, k)
		q.vx = q.get("vx") + dx * 130 * min(2, k)
		q.vy = min(q.get("vy", NAN), -50 * k)
		Destrozos.mueve(q)
		M.fan(0, 5, x, y, atan2(-dy, -dx), 0.9, 150, 0.7, [MArtPalette.PAL.wood[4], MArtPalette.PAL.wood[5]], 2.2)
		return Destrozos.snd("crack")
	if q.get("d").get("roll"):
		Destrozos.mueve(q)
		q.vx = q.get("vx") + dx * 150 * k
		q.vy = min(q.get("vy", NAN), -110 * min(1.6, k) + dy * 60)
		q.va = dx * 14
		q.rest = false
		M.fan(1, 5, x, y, atan2(-dy, -dx), 0.8, 210, 0.3, [MArtPalette.PAL.ember[3]], 1.8)
		Luces.spark(x, y, 70, MArtPalette.PAL.ember[3], 0.5, 0.07)
		return Destrozos.snd("clang")
	q.hp = q.get("hp") - max(1, floori(k + 0.5))
	if q.get("hung"):
		q.va = q.get("va") + dx * 5 * k
	if q.get("hp", NAN) > 0:
		M.fan(0, 5, x, y, atan2(-dy, -dx), 0.9, 150, 0.7, [MArtPalette.PAL.wood[4], MArtPalette.PAL.wood[5]], 2.2)
		q.jolt = 0.12
		if not q.get("hung") and Entorno.on:
			q.vx = q.get("vx") + dx * 46 * min(2.4, k)
			Destrozos.mueve(q)
		return
	if q.get("hung") and k < 3:
		q.hung = false
		q.x = x
		q.y = y + q.get("d").get("h", NAN) / 2.0
		q.vx = cos(q.get("a", NAN)) * q.get("va", NAN) * q.get("len", NAN) + dx * 40
		q.vy = 0
		q.fall = true
		q.rest = false
		q.hp = 1
		Destrozos.apunta(q.get("n"))
		Destrozos.snd("casing")
		return
	Destrozos.smash(q, dx, dy, k)

static func mueve(q = null):
	if q.get("rest"):
		q.rest = false
		Destrozos.ver += 1

static func tapas():
	var v = firma
	if tv == v and JS.eq(tsrc, list):
		return tl
	Destrozos.tv = v
	Destrozos.tsrc = list
	var _f = func(q = null):
		return [
			(q.get("x", NAN) - q.get("d").get("w", NAN) / 2.0 + 1) * MArtPixel.A, (q.get("y", NAN) - q.get("d").get("h", NAN) + 1.5) * MArtPixel.A,
			(q.get("x", NAN) + q.get("d").get("w", NAN) / 2.0 - 1) * MArtPixel.A, q.get("y", NAN) * MArtPixel.A,
		]
	Destrozos.tl = list.filter(func(q = null): return not q.get("off") and not q.get("hung") and q.get("rest") and q.get("d").get("h", NAN) > 8 and q.get("d").get("m") != "vidrio").map(_f) + Mundo.barrels.filter(func(b = null): return b.get("on")).map(func(b = null): return [(b.get("x", NAN) - 6) * MArtPixel.A, (b.get("y", NAN) - 15) * MArtPixel.A, (b.get("x", NAN) + 6) * MArtPixel.A, b.get("y", NAN) * MArtPixel.A])
	return tl

# Un golpe cercano que no llega a romper: tiembla, salta un poco o se corre
static func sacude(x = null, y = null, R = null, k = null):
	if not Entorno.on:
		return
	for q in list:
		if q.get("off") or q.get("grace", NAN) > 0:
			continue
		var _d = Destrozos.at(q)
		var a = JS.at(_d, 0)
		var b = JS.at(_d, 1)
		var d = JS.hypot(a - x, b - y)
		if d > R:
			continue
		var u = (1 - d / R) * k
		if q.get("hung"):
			q.va = q.get("va") + sign(a - x if a - x else 1) * u * 5
			continue
		q.jolt = max(q.get("jolt", 0), 0.1 + u * 0.2)
		if u > 0.22:
			q.vx = q.get("vx") + sign(a - x if a - x else 1) * u * (170 if q.get("d").get("roll") else 90)
			q.vy = min(q.get("vy", NAN), -u * (130 if q.get("d").get("roll") else 90))
			Destrozos.mueve(q)

static func smash(q = null, dx = null, dy = null, k = 1):
	if k == null:
		k = 1
	Destrozos.ver += 1
	var _d = Destrozos.at(q)
	var x = JS.at(_d, 0)
	var y = JS.at(_d, 1)
	var M = Motas
	var B = MArtPalette.PAL.bone
	q.off = true
	Destrozos.apunta(q.get("n"))
	Destrozos.shatter(Destrozos.art(q.get("k")), x, y + q.get("d").get("h", NAN) / 2.0, dx, dy, k, q.get("d").get("m"))
	var _f_F = func(kind = null, n = null, cols = null, s = null, v = 170):
		if v == null:
			v = 170
		return M.fan(kind, n, x, y, atan2(dy - 0.5, dx), 1.5, v, 1, cols, s)
	var F = _f_F
	if q.get("d").get("m") == "madera":
		F.call(0, 14, [MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4], MArtPalette.PAL.wood[5]], 3, 220)
		F.call(2, 5, [MArtPalette.PAL.wood[2], MArtPalette.PAL.wood[3]], 5, 60)
		Destrozos.snd("crack")
	elif q.get("d").get("m") == "vidrio":
		F.call(3, 14, [MArtPalette.PAL.ember[2], "#8fc46a", "#a9b9cc"] if q.get("k") == "botellas" else ["#c9dcd2", "#a9b9cc", "#e8f4ec"], 2.4, 240)
		F.call(4, 9, [MArtPalette.PAL.ember[1], MArtPalette.PAL.ember[2]] if q.get("k") == "botellas" else [JS.at(Decor.biome.get("vein"), 3), JS.at(Decor.biome.get("vein"), 4)] if q.get("k") == "frasco" and Decor.biome != null and Decor.biome.get("vein") != null else [MArtPalette.PAL.ember[2]], 2.2)
		if q.get("k") == "farol":
			F.call(1, 16, [MArtPalette.PAL.ember[3]], 2.2, 260)
			Luces.spark(x, y, 260, MArtPalette.PAL.ember[2], 1.5, 0.7, 0.6)
		Destrozos.snd("casing")
	elif q.get("d").get("m") == "ceniza":
		F.call(2, 12, [MArtPalette.PAL.sand[2], MArtPalette.PAL.sand[3], MArtPalette.PAL.sand[4]], 6, 80)
		F.call(4, 14, [MArtPalette.PAL.sand[3], MArtPalette.PAL.sand[4]], 1.6, 150)
		Destrozos.snd("thud")
	else:
		F.call(0, 9, [B[2], B[3]] if q.get("d").get("m") == "hueso" else ["#93563a", "#bd7d4e"], 2.4, 200)
		F.call(2, 6, [B[1], B[2]] if q.get("d").get("m") == "hueso" else ["#6b3a26", "#93563a"], 5, 60)
		Destrozos.snd("thud")

static func snd(n = null):
	if hush > 0:
		return
	Destrozos.hush = 0.07
	Sonido.play(n)

# El dibujo se parte en trozos y cada uno sale volando con su giro
static func shatter(c = null, x = null, y = null, dx = null, dy = null, k = null, m = null):
	var L0 = Perfiles.v.get("de")
	var step = 8 if JS.gt(L0, 2) else 10 if JS.gt(L0, 1) else 15
	var W = c.width
	var H = c.height
	var sy = 0
	while sy < H - 3:
		var h = min(H - sy, int(step * MArtPixel.vrnd(0.7, 1.3)))
		var sx = 0
		while sx < W - 3:
			var w = min(W - sx, int(step * MArtPixel.vrnd(0.7, 1.4)))
			var px = x + (sx + w / 2.0 - W / 2.0) / MArtPixel.A
			var py = y + (sy + h / 2.0 - H) / MArtPixel.A
			Destrozos.bit(c, sx, sy, w, h, px, py, dx * 110 * k * MArtPixel.vrnd(0.3, 1.2) + (px - x) * 9 * MArtPixel.vr.call(), dy * 70 * k + (py - y) * 5 - MArtPixel.vrnd(40, 150), m)
			sx += w
		sy += h

static func bit(c = null, sx = null, sy = null, w = null, h = null, x = null, y = null, vx = null, vy = null, m = null):
	var L0 = Perfiles.v.get("de")
	if not L0:
		return
	var max_ = JS.at([0, 60, 150, 280], L0)
	Destrozos.bi = (bi + 1) % max_
	var b = JS.at(bits, bi)
	b.on = true
	b.c = c
	b.sx = sx
	b.sy = sy
	b.w = w
	b.h = h
	b.x = x
	b.y = y
	b.vx = vx
	b.vy = vy
	b.a = 0
	b.va = MArtPixel.vrnd(-13, 13)
	b.b = 0.42 if m == "metal" else 0.3 if m == "madera" else 0.2
	b.life = JS.at([0, 3, 7, 14], L0) * MArtPixel.vrnd(0.7, 1.1)
	b.rest = false

# Cascotes genéricos para lo que rompe el propio juego: rocas agrietadas, tablas, barriles
static func chunk(m = null, i = null):
	var K = MArtPalette.PAL.wood if m == "madera" else MArtPalette.PAL.steel if m == "metal" else [MArtPalette.PAL.ink] + MArtPalette.PAL.crimson if m == "barril" else Decor.biome.get("rock") if Decor.biome != null else MArtPalette.PAL.earth
	var _f = func(g = null):
		if m == "madera" or m == "barril":
			MArtPixel.P(g, MArtPalette.PAL.ink, [-9, -4 - i, 8, -9, 9, -4, -8, 0])
			MArtPixel.P(g, K[3], [-7, -4 - i, 7, -8, 7, -5, -7, -2])
			MArtPixel.L(g, -6, -5 - i, 5, -8, 1, K[4])
		else:
			MArtPixel.P(g, MArtPalette.PAL.ink, [-7, 0, -8, -7 - i, -1, -12, 7, -8 + i, 6, 0])
			MArtPixel.P(g, K[2], [-5, -2, -6, -6 - i, -1, -10, 5, -7 + i, 4, -2])
			MArtPixel.P(g, K[4], [-6, -6 - i, -1, -10, 3, -8, -2, -6])
	return Destrozos.can((m + JS.s(i)) + (K[2] if K[2] else ""), 18, 14, _f)

static func tile(c = null, r = null, t = null):
	var m = Materia.of(t)
	var i = 0
	while i < (4 if Perfiles.v.get("de", NAN) > 1 else 2):
		var k = Destrozos.chunk(m if m == "madera" or m == "metal" else "roca", i)
		Destrozos.bit(k, 0, 0, 18, 14, c * MWorld.T + MArtPixel.vrnd(2, 14), r * MWorld.T + MArtPixel.vrnd(2, 14), MArtPixel.vrnd(-150, 150), MArtPixel.vrnd(-200, 10), m)
		i += 1
	Motas.fan(2, 3, c * MWorld.T + 8, r * MWorld.T + 8, -1.57, 3, 60, 0.9, [Decor.biome.get("rock")[3] if Decor.biome != null else MArtPalette.PAL.wood[3]], 5)

static func barrel(x = null, y = null):
	for i in 9:
		Destrozos.bit(Destrozos.chunk("barril", i % 3), 0, 0, 18, 14, x + MArtPixel.vrnd(-6, 6), y - MArtPixel.vrnd(0, 15), MArtPixel.vrnd(-260, 260), MArtPixel.vrnd(-340, -90), "madera")
	for i2 in 3:
		Destrozos.bit(Destrozos.chunk("metal", i2), 0, 0, 18, 14, x, y - 8, MArtPixel.vrnd(-200, 200), MArtPixel.vrnd(-300, -120), "metal")

# Balas: todo lo que cruza el segmento
static func ray(x0 = null, y0 = null, x1 = null, y1 = null, k = null):
	var dx = x1 - x0
	var dy = y1 - y0
	var n = JS.hypot(dx, dy)
	var ux = dx / n
	var uy = dy / n
	if n < 1:
		return
	for q in list:
		if q.get("off"):
			continue
		var _d = Destrozos.at(q)
		var x = JS.at(_d, 0)
		var y = JS.at(_d, 1)
		var u = (x - x0) * ux + (y - y0) * uy
		if u < 0 or u > n:
			continue
		var d = abs((x - x0) * uy - (y - y0) * ux)
		if d < max(q.get("d").get("w", NAN), q.get("d").get("h", NAN)) * 0.52:
			Destrozos.hit(q, ux, uy, k)

static func blast(x = null, y = null, r = null):
	for q in list:
		if q.get("off"):
			continue
		var _d = Destrozos.at(q)
		var a = JS.at(_d, 0)
		var b = JS.at(_d, 1)
		var d = JS.hypot(a - x, b - y)
		if d > r * 1.5:
			continue
		var dx = float(a - x) / (d if d else 1)
		var dy = float(b - y) / (d if d else 1)
		if d < r * 1.1:
			q.grace = 0
			Destrozos.hit(q, dx, dy - 0.4, 4 * (1 - d / r / 1.6) + 1)
		elif q.get("hung"):
			q.va = q.get("va") + dx * 7
	for b2 in bits:
		if b2.get("on"):
			var d2 = JS.hypot(b2.get("x", NAN) - x, b2.get("y", NAN) - y)
			if d2 < r * 1.4:
				b2.vx = b2.get("vx") + (b2.get("x", NAN) - x) / (d2 + 5) * 240
				b2.vy = b2.get("vy") - 190 * (1 - d2 / r / 1.4)
				b2.va = MArtPixel.vrnd(-14, 14)
				b2.rest = false

static func area(x = null, y = null, r = null, dir = null, k = null):
	for q in list:
		if not q.get("off"):
			var _d = Destrozos.at(q)
			var a = JS.at(_d, 0)
			var b = JS.at(_d, 1)
			if abs(a - x) < r + q.get("d").get("w", NAN) / 2.0 and abs(b - y) < r:
				Destrozos.hit(q, dir, -0.25, k)

# ---- Física ----
static func tick(dt = null):
	if not JS.eq(src, Scenery.canvas) or lv != (not not Perfiles.v.get("de")):
		Destrozos.lv = not not Perfiles.v.get("de")
		Destrozos.build()
	if hush > 0:
		Destrozos.hush -= dt
	var p = Juego.player
	var play = Juego.mode == "play"
	if play and p and not p.dead:
		Destrozos.touch(p)
	for q in list:
		if q.get("off"):
			continue
		if q.get("grace", NAN) > 0:
			q.grace = q.get("grace") - dt
		if q.get("jolt", NAN) > 0:
			q.jolt = q.get("jolt") - dt
		if q.get("hung"):
			q.va = q.get("va") + (-sin(q.get("a", NAN)) * 420 / (q.get("len", NAN) + 8) - q.get("va", NAN) * 0.7 + Ambiente.wind * (0.5 + sin(Pintor.t * 1.3 + q.get("x", NAN)) * 0.5) * 0.7 + Ambiente.push(q.get("ax"), q.get("ay", NAN) + q.get("len", NAN)) * 5) * dt
			q.a = MWorld.clamp(q.get("a", NAN) + q.get("va", NAN) * dt, -1.5, 1.5)
			continue
		if q.get("rest"):
			if q.get("on") != null and (JS.at(list, q.get("on")).get("off") or not JS.at(list, q.get("on")).get("rest")):
				q.on = null
				Destrozos.mueve(q)
			if q.get("k") == "lata" and abs(Clima.viento) > 1.9 and Clima.nivel and MArtPixel.vr.call() < dt * 1.5 and not Clima.cubierto(q.get("x"), q.get("y", NAN) - 2):
				q.vx = q.get("vx") + Clima.viento * MArtPixel.vrnd(12, 34)
				q.vy = -30
				Destrozos.mueve(q)
			continue
		q.vy = min(480, q.get("vy", NAN) + 760 * dt)
		var nx = q.get("x", NAN) + q.get("vx", NAN) * dt
		var ny = q.get("y", NAN) + q.get("vy", NAN) * dt
		var hw = q.get("d").get("w", NAN) / 2.0
		if Mundo.solidPx(nx + sign(q.get("vx", NAN)) * hw, q.get("y", NAN) - 3):
			q.vx = q.get("vx") * -0.35
		else:
			q.x = nx
		if q.get("d").get("roll"):
			q.a = q.get("a") + q.get("vx", NAN) * dt / (q.get("d").get("h", NAN) / 2.0)
		var land = Mundo.solidPx(q.get("x"), ny) or q.get("vy", NAN) > 0 and Mundo.isPlat(floori(float(q.get("x", NAN)) / MWorld.T), floori(ny / MWorld.T)) and floori((q.get("y", NAN) - 0.01) / MWorld.T) < floori(ny / MWorld.T)
		if not land:
			q.y = ny
			if q.get("y", NAN) > MWorld.WORLD_H + 60:
				q.off = true
			continue
		q.y = floori(ny / MWorld.T) * MWorld.T
		if q.get("fall") or q.get("vy", NAN) > 210 and not q.get("d").get("roll"):
			Destrozos.smash(q, 0, -0.6, 0.8)
			continue
		if q.get("d").get("roll"):
			var T0 = q.get("k") == "tonel"
			if q.get("vy", NAN) > 120:
				Destrozos.snd("thud" if T0 else "casing")
			q.vy = -q.get("vy", NAN) * (0.22 if T0 else 0.4) if q.get("vy", NAN) > 60 else 0
			q.vx = q.get("vx") * exp(-dt * (0.9 if T0 else 6))
			if T0 and abs(q.get("vx", NAN)) > 60 and MArtPixel.vr.call() < dt * 14:
				Motas.add(2, q.get("x"), q.get("y", NAN) - 1, -q.get("vx", NAN) * 0.2, -14, 0.5, MArtPixel.vpick(Entorno.polvo()), 2.4)
			if not q.get("vy") and abs(q.get("vx", NAN)) < 9:
				q.vx = 0
				q.rest = true
				Destrozos.ver += 1
				if not T0:
					q.a = floori(q.get("a", NAN) / PI * 2 + 0.5) * PI / 2.0
		else:
			q.vy = 0
			q.vx = q.get("vx") * exp(-dt * 7)
			if abs(q.get("vx", NAN)) > 24 and MArtPixel.vr.call() < dt * 22:
				Motas.add(2, q.get("x", NAN) - sign(q.get("vx", NAN)) * hw, q.get("y", NAN) - 1, -q.get("vx", NAN) * 0.3, -10, 0.5, MArtPixel.vpick(Entorno.polvo()), 2.2)
			if abs(q.get("vx", NAN)) < 6:
				q.vx = 0
				q.rest = true
				Destrozos.ver += 1
	for b in bits:
		if not b.get("on"):
			continue
		b.life = b.get("life") - dt
		if b.get("life") <= 0:
			b.on = false
			continue
		if b.get("rest"):
			continue
		b.vy = b.get("vy") + 720 * dt
		b.a = b.get("a") + b.get("va", NAN) * dt
		var nx2 = b.get("x", NAN) + b.get("vx", NAN) * dt
		var ny2 = b.get("y", NAN) + b.get("vy", NAN) * dt
		if Mundo.solidPx(nx2, b.get("y")):
			b.vx = b.get("vx") * -b.get("b", NAN)
		else:
			b.x = nx2
		var land2 = Mundo.solidPx(b.get("x"), ny2) or b.get("vy", NAN) > 0 and Mundo.isPlat(floori(float(b.get("x", NAN)) / MWorld.T), floori(ny2 / MWorld.T)) and floori(float(b.get("y", NAN)) / MWorld.T) < floori(ny2 / MWorld.T)
		if not land2:
			b.y = ny2
			continue
		if abs(b.get("vy", NAN)) < 50:
			b.vy = 0
			b.vx = b.get("vx") * 0.4
			b.a = floori(b.get("a", NAN) / 1.571 + 0.5) * 1.571
			b.rest = abs(b.get("vx", NAN)) < 10
		else:
			b.vy = b.get("vy") * -b.get("b", NAN)
			b.vx = b.get("vx") * 0.6
			b.va = b.get("va") * 0.6
	if play:
		for b2 in Juego.shots:
			if not b2.get("wait", NAN) > 0:
				for q2 in list:
					if not q2.get("off"):
						var _d = Destrozos.at(q2)
						var x = JS.at(_d, 0)
						var y = JS.at(_d, 1)
						if abs(b2.get("x", NAN) - x) < q2.get("d").get("w", NAN) / 2.0 + 3 and abs(b2.get("y", NAN) - y) < q2.get("d").get("h", NAN) / 2.0 + 3:
							var _t = sign(b2.get("vx", NAN))
							Destrozos.hit(q2, _t if _t else 1, -0.2, 1.4)
	if play:
		for e in Juego.enemies:
			if not e.dead and abs(e.vx) > 170:
				Destrozos.area(e.x, e.y - 10, 9, sign(e.vx), 2)

static func touch(p = null):
	# impulso, picado y culatazo rompen; andar solo empuja lo que rueda
	var _t = p.dashT > 0 if p.dashT > 0 else p.dive
	var fast = _t if JS.t(_t) else abs(p.vx) > 330
	if JS.t(fast):
		var _t2 = sign(p.vx)
		Destrozos.area(p.x, p.y - 12, 11, _t2 if _t2 else p.face, 2)
	elif abs(p.vx) > 40:
		for q in list:
			if not q.get("off") and q.get("d").get("roll") and abs(q.get("x", NAN) - p.x) < 9 and abs(q.get("y", NAN) - p.y) < 14 and abs(q.get("vx", NAN)) < 30:
				q.vx = p.vx * (0.8 if q.get("k") == "tonel" else 1.15)
				q.vy = 0 if q.get("k") == "tonel" else -60
				Destrozos.mueve(q)
				Destrozos.snd("thud" if q.get("k") == "tonel" else "casing")
	if p.whipT > 0:
		Destrozos.area(p.x + (0 if p.whipDown else p.face * 20), p.y - (0 if p.whipDown else 14), 17, 0 if p.whipDown else p.face, 2)

# ---- Dibujo ----
static func draw(g = null, inside = null):
	for q in list:
		if q.get("off"):
			continue
		var _d = Destrozos.at(q)
		var cx = JS.at(_d, 0)
		var cy = JS.at(_d, 1)
		if not inside.call(cx * MArtPixel.A, cy * MArtPixel.A, 70):
			continue
		var c = Destrozos.art(q.get("k"), q.get("hp", NAN) < q.get("d").get("hp", NAN) and not q.get("d").get("roll"))
		var jx = sin(q.get("jolt", NAN) * 150) * 2 if q.get("jolt", NAN) > 0 else 0
		var fl = Anomalias.flota(q) if q.get("rest") and not q.get("hung") else 0
		if q.get("hung"):
			var x0 = q.get("ax", NAN) * MArtPixel.A
			var y0 = q.get("ay", NAN) * MArtPixel.A
			var s = sin(q.get("a", NAN))
			var k = cos(q.get("a", NAN))
			var l = q.get("len", NAN) * MArtPixel.A
			var two = [-20, 20] if q.get("k") == "letrero" else [0]
			for o in two:
				for i in range(0, ceili(l), 5):
					var x = x0 + o + s * i
					var y = y0 + k * i
					MArtPixel.O(g, x, y, 2, MArtPalette.PAL.steel[1] if i % 10 else MArtPalette.PAL.steel[3])
			g.save()
			g.translate(floori(x0 + s * l + 0.5), floori(y0 + k * l + 0.5))
			g.rotate(-floori(q.get("a", NAN) * 12 + 0.5) / 12.0)
			g.drawImage(c, int(-c.width / 2.0), 0)
			g.restore()
			if q.get("k") == "farol" and not Composicion.on and MArtPalette.ART.get("halos"):
				Luz.halo(g, cx * MArtPixel.A, cy * MArtPixel.A, 48, MArtPalette.PAL.ember[1], 0.42)
			continue
		var x2 = floori(q.get("x", NAN) * MArtPixel.A + jx + 0.5)
		var y2 = floori(q.get("y", NAN) * MArtPixel.A + 0.5) - fl
		if not q.get("a"):
			g.drawImage(c, x2 - (c.width >> 1), y2 - c.height)
			continue
		g.save()
		g.translate(x2, y2 - q.get("d").get("h", NAN))
		g.rotate(floori(q.get("a", NAN) * 8 / PI + 0.5) * PI / 8.0)
		g.drawImage(c, -c.width >> 1, q.get("d").get("h", NAN) - c.height)
		g.restore()
	for b in bits:
		if not b.get("on") or b.get("life", NAN) < 0.7 and JS.ent(floori(b.get("life", NAN) * 16)) & 1:
			continue
		var x3 = b.get("x", NAN) * MArtPixel.A
		var y3 = b.get("y", NAN) * MArtPixel.A
		if not inside.call(x3, y3, 20):
			continue
		g.save()
		g.translate(floori(x3 + 0.5), floori(y3 - b.get("h", NAN) * 0.35 + 0.5))
		g.rotate(floori(b.get("a", NAN) * 8 / PI + 0.5) * PI / 8.0)
		g.drawImage(b.get("c"), b.get("sx"), b.get("sy"), b.get("w"), b.get("h"), JS.ent(-b.get("w", NAN)) >> 1, JS.ent(-b.get("h", NAN)) >> 1, b.get("w"), b.get("h"))
		g.restore()

static func lights(add = null):
	for q in list:
		if not q.get("off") and q.get("k") == "farol":
			var _d = Destrozos.at(q)
			var x = JS.at(_d, 0)
			var y = JS.at(_d, 1)
			add.call(x * MArtPixel.A, y * MArtPixel.A, 210, MArtPalette.PAL.ember[2], 0.85 + sin(Pintor.t * 10 + q.get("x", NAN)) * 0.05, { vol = 0.6 })

static func clear():
	Destrozos.src = null
	Destrozos.list = []

