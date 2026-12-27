class_name Decor
extends RefCounted
## DECORADO DE LAS SALAS: hornea cada sala (roca, plataformas, piezas) con el estilo de su ambiente, las capas de fondo,
## los objetos con los que se interactúa y la penumbra. La arena original sigue saliendo de scenery.js, intacta.
# «Decor» en js/art/decorado.js

static var cache
static var backs
static var arenaSet = null
static var flames = []
static var fires = []
static var hearts = []
static var glows = []
static var hangs = []
static var biome = null
static var own
static var lamps


static var _borde: El


static func _arranca():
	cache = {}
	backs = {}
	own = { canvas = null, lit = null, stain = null }



# --- Selección ---
static func use(s = null):
	for k in ["canvas", "lit", "stain", "lamps", "layer", "smoke"]:
		JS.put(Scenery, k, s.get(k))
	Decor.flames = s.get("flames") if s.get("flames") != null else []
	Decor.fires = s.get("fires") if s.get("fires") != null else []
	Decor.hearts = s.get("hearts") if s.get("hearts") != null else []
	Decor.glows = s.get("glows") if s.get("glows") != null else []
	Decor.hangs = s.get("hangs") if s.get("hangs") != null else []

static func keep():
	var S = Scenery
	if not arenaSet != null:
		Decor.arenaSet = { canvas = S.canvas, lit = S.lit, stain = S.stain, lamps = S.lamps, layer = S.layer, smoke = S.smoke }

static func arena():
	Decor.keep()
	Decor.biome = null
	Decor.use(arenaSet)

static func room(r = null):
	Decor.keep()
	Decor.biome = MDataBiomas.BIOME.get(r.get("biome"))
	var B = biome
	if Pintor.skyFor:
		Pintor.skyFor(r.get("biome"))
	var s = cache.get(r.get("id"))
	if s != null:
		cache.erase(r.get("id"))
		JS.mete(cache, r.get("id"), s)
		return Decor.use(s)
	Decor.flames = []
	Decor.fires = []
	Decor.hearts = []
	Decor.glows = []
	Decor.hangs = []
	Decor.lamps = []
	s = Decor.bakeArena() if r.get("arena") else Decor.bake(r, B)
	JS.asigna(s, [{
		layer = arenaSet.get("layer") if B.get("back") == "original" else Decor.back(r.get("biome"), B),
		smoke = arenaSet.get("smoke") if B.get("back") == "original" else [], flames = flames, fires = fires, hearts = hearts, glows = glows, hangs = hangs,
	 }])
	JS.mete(cache, r.get("id"), s)
	if cache.size() > (1 if JS.t(Equipo.movil) else 4):
		var _d = JS.g(JS.metodo(JS.entradas(cache), "next", []), "value")
		var k = JS.at(_d, 0)
		var old = JS.at(_d, 1)
		cache.erase(k)
		for c in [JS.g(old, "canvas"), JS.g(old, "lit"), JS.g(JS.g(old, "stain"), 0)]:
			JS.put(c, "height", 1)
			JS.put(c, "width", 1)
	Decor.use(s)


# En la campaña el muro este de la arena está abierto: se copia el decorado y se recorta el paso
static func bakeArena():
	var A0 = arenaSet
	var _f_cp = func(c = null):
		var _d = MArtPixel.mkCanvas(JS.g(c, "width"), JS.g(c, "height"))
		var d = _d[0]
		var g = _d[1]
		g.drawImage(c, 0, 0)
		g.clearRect((76 - 2) * MArtScenery.Q, 0, 2 * MArtScenery.Q, 17 * MArtScenery.Q)
		var x = 74 * MArtScenery.Q
		for i in range(2 * MArtScenery.Q):
			var h = int(6 + sin(i * 0.2) * 2)
			MArtPixel.R(g, x + i, 17 * MArtScenery.Q, 1, h, MArtPalette.PAL.earth[4])
		MArtPixel.R(g, x, 17 * MArtScenery.Q, 2 * MArtScenery.Q, 1, MArtPalette.PAL.sand[4])
		return d
	var cp = _f_cp
	var canvas = cp.call(A0.get("canvas"))
	return { canvas = canvas, lit = cp.call(A0.get("lit")), stain = MArtPixel.mkCanvas(canvas.width, canvas.height), lamps = A0.get("lamps") }


# top: de dónde cuelga; entonces lo pinta Entorno, que lo balancea
static func lamp(x = null, y = null, r = null, col = null, kind = null, top = null):
	lamps.append({ x = float(x) / MArtPixel.A, y = float(y) / MArtPixel.A, i = lamps.size(), r = r, col = col, kind = kind, top = top })

static func cuelga(k = null, x = null, y = null, o = null):
	hangs.append(JS.une([{"k": k, "x": x, "y": y}, o]))

static func glow(x = null, y = null, r = null, col = null):
	glows.append([x, y, r, col])

static func bake(r = null, B = null):
	var _d = MArtPixel.mkCanvas(MWorld.MW * MArtScenery.Q, MWorld.MH * MArtScenery.Q + 64)
	var c = _d[0]
	var g = _d[1]
	var rn = Salas.rand(r.get("id") + "arte")
	Decor.wall(g, rn, r, B)
	if Salas.sky(r):
		Decor.pockets(g, rn, B)
	var front = []
	for p in Salas.parse(r.get("d")):
		var fn = JS.g(PIECES, JS.at(p, 0))
		if not fn:
			continue
		if JS.at(p, 0) == "lamp":
			front.append(p)
			continue
		fn.call(g, rn, JS.num(JS.at(p, 1)) * MArtScenery.Q + MArtScenery.Q / 2.0, JS.num(JS.at(p, 2)) * MArtScenery.Q, B, p.slice(3))
	if r.get("town") or not Salas.sky(r):
		Decor.contact(g)
	Decor.tiles(g, rn, r, B)
	for p2 in front:
		PIECES.lamp(g, rn, JS.num(JS.at(p2, 1)) * MArtScenery.Q + MArtScenery.Q / 2.0, JS.num(JS.at(p2, 2)) * MArtScenery.Q, B)
	# Copia iluminada, igual que en la arena
	var _d2 = MArtPixel.mkCanvas(c.width, c.height)
	var l = _d2[0]
	var lg = _d2[1]
	lg.drawImage(c, 0, 0)
	l.brillo = Luz.brillo.call("#8f8a78" if B.get("style") == "ceniza" or B.get("style") == "sillar" else "#a8764a", "#26130a")
	Scenery.lit = l
	for k in lamps:
		Luz.reveal(g, k.get("x", NAN) * MArtPixel.A, k.get("y", NAN) * MArtPixel.A, min(256, k.get("r", NAN)), 0.6)
		if k.get("kind") and k.get("top") == null:
			Scenery.lantern(g, k.get("x", NAN) * MArtPixel.A, k.get("y", NAN) * MArtPixel.A)
	return { canvas = c, lit = l, stain = MArtPixel.mkCanvas(c.width, c.height), lamps = lamps }


# Pared del fondo en interiores: tablones, azulejos o sillares
static func wall(g = null, r = null, room2 = null, B = null):
	var w = MWorld.MW * MArtScenery.Q
	var h = MWorld.MH * MArtScenery.Q
	var W = MArtPalette.PAL.wood
	if B.get("style") == "tablas":
		Scenery.planks(g, r, 2 * MArtScenery.Q, 2 * MArtScenery.Q, w - 4 * MArtScenery.Q, h - 5 * MArtScenery.Q, [W[0], "#24160f", W[1]], 0)
		MArtPixel.R(g, 2 * MArtScenery.Q, h - 8 * MArtScenery.Q, w - 4 * MArtScenery.Q, 5, W[2])
		MArtPixel.R(g, 2 * MArtScenery.Q, h - 8 * MArtScenery.Q, w - 4 * MArtScenery.Q, 1, W[3])
		var x = 6 * MArtScenery.Q
		while x < w - 4 * MArtScenery.Q:
			MArtPixel.R(g, x, 2 * MArtScenery.Q, 12, h - 5 * MArtScenery.Q, W[1])
			MArtPixel.R(g, x, 2 * MArtScenery.Q, 2, h - 5 * MArtScenery.Q, W[2])
			x += 7 * MArtScenery.Q
		return
	if B.get("style") == "azulejo":
		var S = ["#162126", "#22333a", "#2d444a", "#3d575b"]
		for y in range(2 * MArtScenery.Q, ceili(h - 3 * MArtScenery.Q), 16):
			for x2 in range(2 * MArtScenery.Q, ceili(w - 2 * MArtScenery.Q), 16):
				if r.call() < 0.05:
					MArtPixel.R(g, x2, y, 16, 16, "#0a0f12")
					continue
				MArtPixel.R(g, x2, y, 16, 16, S[0])
				MArtPixel.R(g, x2 + 1, y + 1, 14, 14, JS.at(S, 1 + int(r.call() < 0.25)))
				if r.call() < 0.12:
					MArtPixel.L(g, x2 + 2, y + 3, x2 + 12, y + 13, 1, S[0])
				if r.call() < 0.02:
					MArtPixel.R(g, x2 + 3, y, 3, 16 + r.call() * 30, MArtPalette.PAL.violet[1])
		MArtPixel.R(g, 2 * MArtScenery.Q, h - 7 * MArtScenery.Q, w - 4 * MArtScenery.Q, 6, S[3])
		return
	if B.get("style") == "sillar":
		var S2 = ["#11181c", "#1c262c", "#243138", "#33434a"]
		var y2 = 0
		var j = 0
		while y2 < h:
			for x3 in range(-(j % 2) * 24, ceili(w), 48):
				if r.call() < 0.22:
					continue
				MArtPixel.R(g, x3 + 1, y2 + 1, 46, 22, JS.at(S2, 1 if r.call() < 0.7 else 2))
				MArtPixel.R(g, x3 + 1, y2 + 1, 46, 1, S2[3])
				if r.call() < 0.1:
					MArtPixel.L(g, x3 + 10, y2 + 3, x3 + 26, y2 + 20, 1, S2[0])
			y2 += 24
			j += 1


# A cielo abierto, los huecos con techo de roca enseñan tierra al fondo, no cielo
static func pockets(g = null, r = null, B = null):
	var K = B.get("rock")
	var x = 0
	while x < MWorld.MW:
		var y = 1
		while y < MWorld.MH - 1:
			if Mundo.at(x, y - 1) != MWorld.ROCK or Mundo.at(x, y) == MWorld.ROCK:
				y += 1
				continue
			var e = y
			while e < MWorld.MH and Mundo.at(x, e) != MWorld.ROCK:
				e += 1
			if e - y > 8 or e >= MWorld.MH:
				y = e
				y += 1
				continue
			MArtPixel.R(g, x * MArtScenery.Q, y * MArtScenery.Q - 2, MArtScenery.Q, (e - y) * MArtScenery.Q + 6, "#14191f" if B.get("style") == "ceniza" else "#23150f")
			for i in range((e - y) * 5):
				var a = x * MArtScenery.Q + r.call() * MArtScenery.Q
				var b = y * MArtScenery.Q + r.call() * (e - y) * MArtScenery.Q
				MArtPixel.L(g, a, b, a + 4 + r.call() * 7, b - 3, 1, K[1] if r.call() < 0.5 else K[0])
			y = e
			y += 1
		x += 1

static func contact(g = null):
	# sombra blanda donde la pared toca la roca: despega los planos. Es siempre la misma tira, así que se pinta una vez y se copia
	var Q := int(MArtScenery.Q)
	if _borde == null:
		var _d = MArtPixel.mkCanvas(Q, 12)
		_borde = _d[0]
		for i in Q: for j in 12:
			if (12 - j) * 1.1 > MArtScenery.BAYER[(j & 3) * 4 + (i & 3)]: MArtPixel.R(_d[1], i, j, 1, 1, "#07050699")
	for y in int(MWorld.MH): for x in int(MWorld.MW):
		if not MWorld.SOLID[Mundo.at(x, y)] and MWorld.SOLID[Mundo.at(x, y - 1)]: g.drawImage(_borde, x * Q, y * Q)

static func branch(g = null, r = null, x = null, y = null, a = null, l = null, w = null, c = null, e = null):
	if l < 6:
		return
	var nx = x + cos(a) * l
	var ny = y + sin(a) * l
	MArtPixel.L(g, x, y, nx, ny, max(1, w), c)
	if w > 2:
		MArtPixel.L(g, x + w / 2.0, y, nx + w / 2.0 - 1, ny, 1, e)
	Decor.branch(g, r, nx, ny, a - 0.35 - r.call() * 0.45, l * 0.72, w - 2.5, c, e)
	Decor.branch(g, r, nx, ny, a + 0.28 + r.call() * 0.5, l * 0.66, w - 2.5, c, e)

static func crate(g = null, r = null, px = null, py = null, s = null):
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.sand
	MArtPixel.R(g, px, py, s, s, MArtPalette.PAL.ink)
	MArtPixel.R(g, px + 1, py + 1, s - 2, s - 2, W[2])
	for i in range(7, s - 2, 7):
		MArtPixel.R(g, px + i, py + 2, 1, s - 4, W[0])
	MArtPixel.L(g, px + 5, py + 5, px + s - 6, py + s - 6, 5, W[3])
	MArtPixel.L(g, px + 6, py + 3, px + s - 5, py + s - 8, 1, W[4])
	for _d in [[1, 1, s - 2, 5], [1, s - 6, s - 2, 5], [1, 1, 5, s - 2], [s - 6, 1, 5, s - 2]]:
		var a = _d[0]
		var b = _d[1]
		var w = _d[2]
		var h = _d[3]
		MArtPixel.R(g, px + a, py + b, w, h, W[3])
	MArtPixel.R(g, px + 1, py + 1, s - 2, 1, S[4])
	MArtPixel.R(g, px + 1, py + 1, 1, s - 2, W[4])
	MArtPixel.R(g, px + 5, py + 6, s - 11, 1, W[0])
	for _d2 in [[3, 3], [s - 5, 3], [3, s - 4], [s - 5, s - 4]]:
		var a2 = _d2[0]
		var b2 = _d2[1]
		MArtPixel.R(g, px + a2, py + b2, 1, 1, MArtPalette.PAL.ink)
	if r.call() < 0.6:
		MArtPixel.P(g, MArtPalette.PAL.ink, [px + s * 0.55, py + s, px + s * 0.66, py + s - 6, px + s * 0.8, py + s])


# --- Casillas ---
static func tiles(g = null, r = null, room2 = null, B = null):
	var K = B.get("rock")
	var C = B.get("crust")
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.sand
	var at = func(x = null, y = null): return Mundo.at(x, y)
	var _f_solid = func(x = null, y = null):
		var t = at.call(x, y)
		return t == MWorld.ROCK
	var solid = _f_solid
	var st = B.get("style")
	var sky = Salas.sky(room2)
	var deep = func(x2 = null, y2 = null): return solid.call(x2 - 2, y2) and solid.call(x2 + 2, y2) and solid.call(x2, y2 - 2) and solid.call(x2, y2 + 2) and solid.call(x2 - 2, y2 - 2) and solid.call(x2 + 2, y2 - 2) and solid.call(x2 + 2, y2 + 2) and solid.call(x2 - 2, y2 + 2)
	var y3 = 0
	while y3 < MWorld.MH + 2:
		var x3 = 0
		while x3 < MWorld.MW:
			var px = x3 * MArtScenery.Q
			var py = y3 * MArtScenery.Q
			var t2 = at.call(x3, MWorld.MH - 1) if y3 >= MWorld.MH else at.call(x3, y3)
			if t2 == MWorld.CRATE:
				Decor.crate(g, r, px, py, MArtScenery.Q)
				x3 += 1
				continue
			if t2 != MWorld.ROCK:
				x3 += 1
				continue
			var far = deep.call(x3, y3)
			if st == "hierro":
				MArtPixel.R(g, px, py, MArtScenery.Q, MArtScenery.Q, K[1])
				MArtPixel.R(g, px, py, MArtScenery.Q, 1, K[2])
				MArtPixel.R(g, px, py, 1, MArtScenery.Q, K[2])
				MArtPixel.R(g, px + MArtScenery.Q - 1, py, 1, MArtScenery.Q, K[0])
				MArtPixel.R(g, px, py + MArtScenery.Q - 1, MArtScenery.Q, 1, K[0])
				if not far:
					for _d in [[4, 4], [26, 4], [4, 26], [26, 26]]:
						var a = _d[0]
						var b = _d[1]
						MArtPixel.R(g, px + a, py + b, 2, 2, K[3])
				for i in 3:
					MArtPixel.R(g, px + r.call() * 28, py + r.call() * 28, 2 + r.call() * 8, 2 + r.call() * 5, MArtPalette.PAL.ember[0] if r.call() < 0.4 else K[0])
			elif st == "azulejo":
				MArtPixel.R(g, px, py, MArtScenery.Q, MArtScenery.Q, K[0])
				if not far:
					for a2 in [0, 16]:
						for b2 in [0, 16]:
							if r.call() > 0.08:
								MArtPixel.R(g, px + a2 + 1, py + b2 + 1, 14, 14, K[2] if r.call() < 0.2 else K[1])
								MArtPixel.R(g, px + a2 + 1, py + b2 + 1, 14, 1, K[3])
								if r.call() < 0.12:
									MArtPixel.L(g, px + a2 + 3, py + b2 + 12, px + a2 + 11, py + b2 + 4, 1, K[0])
			elif st == "sillar":
				MArtPixel.R(g, px, py, MArtScenery.Q, MArtScenery.Q, K[0])
				for j in [0, 16]:
					var o = fmod(y3 * 2 + j / 16.0, 2) * 16
					var half = fmod(x3 * 32 + o, 64) < 32
					MArtPixel.R(g, px + (1 if half else 0), py + j + 1, 31 if half else 31, 14, K[0] if far else K[2] if r.call() < 0.3 else K[1])
					if not far:
						MArtPixel.R(g, px + (1 if half else 0), py + j + 1, 31, 1, K[3])
						if not half:
							MArtPixel.R(g, px + 31, py + j, 1, 16, K[0])
						if r.call() < 0.15:
							MArtPixel.L(g, px + r.call() * 20, py + j + 3, px + 8 + r.call() * 20, py + j + 13, 1, K[0])
						if r.call() < 0.12:
							MArtPixel.R(g, px + 4 + r.call() * 20, py + j + 5, 5, 3, "#3a4636")
			elif st == "tablas":
				MArtPixel.R(g, px, py, MArtScenery.Q, MArtScenery.Q, K[0])
				for b3 in [0, 11, 22]:
					MArtPixel.R(g, px, py + b3, MArtScenery.Q, 10, K[0] if far else K[2] if r.call() < 0.4 else K[1])
					if not far:
						MArtPixel.R(g, px, py + b3, MArtScenery.Q, 1, K[3])
						MArtPixel.L(g, px + 3 + r.call() * 6, py + b3 + 5, px + 14 + r.call() * 14, py + b3 + 5, 1, K[0])
			else:
				# tierra, veta, ceniza
				MArtPixel.R(g, px, py, MArtScenery.Q, MArtScenery.Q, K[0])
				if not far:
					for i2 in 6:
						var a3 = r.call() * 26
						var b4 = r.call() * 30
						var n = 3 + r.call() * 9
						MArtPixel.L(g, px + a3, py + b4, px + a3 + n * 0.8, py + b4 - n * 0.5, 1, K[1] if r.call() < 0.65 else MArtPalette.PAL.ink)
				if r.call() < (0.05 if far else 0.18):
					var sx = px + 4 + r.call() * 18
					var sy = py + 12 + r.call() * 12
					MArtPixel.P(g, K[2], [sx, sy, sx + 4, sy - 4, sx + 9, sy - 1, sx + 7, sy + 4, sx + 1, sy + 4])
					MArtPixel.L(g, sx + 1, sy - 1, sx + 5, sy - 4, 1, K[4])
				if st == "veta" and r.call() < 0.16:
					var a4 = px + r.call() * 30
					var b5 = py + r.call() * 30
					var n2 = r.call() * MArtPixel.TAU_
					for i3 in 6:
						var na = a4 + cos(n2) * 8
						var nb = b5 + sin(n2) * 8
						if not solid.call(int(na / MArtScenery.Q), int(nb / MArtScenery.Q)):
							break
						MArtPixel.L(g, a4, b5, na, nb, 2 if i3 < 3 else 1, JS.at(B.get("vein"), i3 % 2 + 1))
						a4 = na
						b5 = nb
						n2 += (r.call() - 0.5) * 1.6
					if solid.call(int(a4 / MArtScenery.Q), int(b5 / MArtScenery.Q)):
						MArtPixel.R(g, a4, b5, 2, 2, JS.at(B.get("vein"), 3))
			x3 += 1
		y3 += 1
	var hard = st == "hierro" or st == "azulejo" or st == "sillar" or st == "tablas"
	var _f_open = func(x4 = null, y4 = null):
		var t3 = at.call(x4, y4)
		return t3 != MWorld.ROCK
	var open = _f_open
	var y5 = 0
	while y5 < MWorld.MH:
		var x5 = 0
		while x5 < MWorld.MW:
			if at.call(x5, y5) != MWorld.ROCK:
				x5 += 1
				continue
			# cantos
			var px2 = x5 * MArtScenery.Q
			var py2 = y5 * MArtScenery.Q
			if x5 > 0 and open.call(x5 - 1, y5):
				if hard:
					MArtPixel.R(g, px2, py2, 3, MArtScenery.Q, C[0])
					MArtPixel.R(g, px2, py2, 1, MArtScenery.Q, C[1])
				else:
					var _f = func():
						for i4 in range(0, MArtScenery.Q, 2):
							MArtPixel.R(g, px2, py2 + i4, 2 + r.call() * 5, 2, K[3] if r.call() < 0.5 else K[2])
					_f.call()
			if x5 < MWorld.MW - 1 and open.call(x5 + 1, y5):
				if hard:
					MArtPixel.R(g, px2 + MArtScenery.Q - 3, py2, 3, MArtScenery.Q, K[2])
					MArtPixel.R(g, px2 + MArtScenery.Q - 1, py2, 1, MArtScenery.Q, K[0])
				else:
					var _f2 = func():
						for i5 in range(0, MArtScenery.Q, 2):
							var n3 = 2 + r.call() * 5
							MArtPixel.R(g, px2 + MArtScenery.Q - n3, py2 + i5, n3, 2, K[2] if r.call() < 0.6 else K[3])
					_f2.call()
			if y5 < MWorld.MH - 1 and open.call(x5, y5 + 1):
				if hard:
					MArtPixel.R(g, px2, py2 + MArtScenery.Q - 4, MArtScenery.Q, 4, K[0])
				else:
					for i6 in range(0, MArtScenery.Q, 2):
						var n4 = 2 + r.call() * 6
						MArtPixel.R(g, px2 + i6, py2 + MArtScenery.Q - 2, 2, n4, K[1])
						if r.call() < 0.04:
							MArtPixel.P(g, K[1], [px2 + i6 - 5, py2 + MArtScenery.Q, px2 + i6 + 5, py2 + MArtScenery.Q, px2 + i6, py2 + MArtScenery.Q + 12 + r.call() * 20])
			if y5 == 0 or not open.call(x5, y5 - 1):
				x5 += 1
				continue
			if hard:
				MArtPixel.R(g, px2, py2, MArtScenery.Q, 6, C[0])
				MArtPixel.R(g, px2, py2, MArtScenery.Q, 1, C[2])
				MArtPixel.R(g, px2, py2 + 1, MArtScenery.Q, 1, C[1])
				MArtPixel.R(g, px2, py2 + 6, MArtScenery.Q, 2, K[0])
				if st == "sillar" and r.call() < 0.25:
					for i7 in 4:
						MArtPixel.L(g, px2 + 6 + i7 * 4, py2, px2 + 3 + i7 * 5, py2 + 5 + r.call() * 9, 1, "#4a5a40")
				x5 += 1
				continue
			for i8 in MArtScenery.Q:
				var h = int(6 + sin((px2 + i8) * 0.13) * 2 + r.call() * 4)
				MArtPixel.R(g, px2 + i8, py2, 1, h, C[0])
				MArtPixel.R(g, px2 + i8, py2 + h, 1, 2 + r.call() * 5, K[2])
				if r.call() < 0.5:
					MArtPixel.R(g, px2 + i8, py2 + 1 + r.call() * 4, 1, 1, C[1] if r.call() < 0.5 else K[2])
			MArtPixel.R(g, px2, py2, MArtScenery.Q, 1, C[2])
			MArtPixel.R(g, px2, py2 + 1, MArtScenery.Q, 1, C[1])
			if r.call() < 0.3:
				var a5 = px2 + r.call() * 26
				MArtPixel.L(g, a5, py2 + 8, a5 + r.call() * 14 - 7, py2 + 22 + r.call() * 8, 1, K[3])
			if sky and r.call() < 0.45 and at.call(x5, y5 - 1) == MWorld.AIR:
				var a6 = px2 + 5 + r.call() * 22
				var c = ["#58616a", "#8b9191"] if st == "ceniza" else [S[1], S[2]]
				for i9 in 5:
					MArtPixel.L(g, a6 + i9, py2 - 1, a6 + i9 * 3 - 6 + r.call() * 3, py2 - 5 - r.call() * 7, 1, JS.at(c, 0 if r.call() < 0.5 else 1))
			if not sky and r.call() < 0.2:
				for i10 in 3:
					MArtPixel.P(g, K[3], [px2 + r.call() * 24, py2, px2 + 3 + r.call() * 24, py2 - 3 - r.call() * 3, px2 + 8 + r.call() * 20, py2])
			if st == "ceniza":
				MArtPixel.R(g, px2, py2 - 1, MArtScenery.Q, 2, "#a9ada3")
				if r.call() < 0.5:
					MArtPixel.P(g, "#8b9191", [px2 + r.call() * 8, py2, px2 + 12, py2 - 4, px2 + 22 + r.call() * 8, py2])
			x5 += 1
		y5 += 1
	var y6 = 0
	while y6 < MWorld.MH:
		var x6 = 0
		while x6 < MWorld.MW:
			var t4 = at.call(x6, y6)
			var px3 = x6 * MArtScenery.Q
			var py3 = y6 * MArtScenery.Q
			if t4 == MWorld.PLAT:
				Decor.plat(g, r, x6, y6, px3, py3, st)
			elif t4 == MWorld.SPIKE:
				Decor.spikes(g, r, px3, py3, B)
			x6 += 1
		y6 += 1

static func plat(g = null, r = null, x = null, y = null, px = null, py = null, st = null):
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.steel
	var e = Mundo.at(x + 1, y) != MWorld.PLAT
	var s = Mundo.at(x - 1, y) != MWorld.PLAT
	if st == "hierro" or st == "azulejo":
		MArtPixel.R(g, px, py, MArtScenery.Q, 10, MArtPalette.PAL.ink)
		MArtPixel.R(g, px, py, MArtScenery.Q, 3, S[3])
		MArtPixel.R(g, px, py, MArtScenery.Q, 1, S[4])
		for i in range(1, MArtScenery.Q, 5):
			MArtPixel.L(g, px + i, py + 3, px + i + 3, py + 8, 1, S[2])
		MArtPixel.R(g, px, py + 7, MArtScenery.Q, 2, S[2])
		if e or s:
			MArtPixel.L(g, px + (4 if s else 27), py + 9, px + (4 if s else 27), py + 24, 2, S[1])
		return
	if st == "sillar" or st == "ceniza":
		var K = ["#11161a", "#2b363b", "#46555a", "#8b9790", "#cfd0be"]
		MArtPixel.R(g, px, py, MArtScenery.Q, 13, MArtPalette.PAL.ink)
		MArtPixel.R(g, px, py, MArtScenery.Q, 10, K[2])
		MArtPixel.R(g, px, py, MArtScenery.Q, 1, K[4])
		MArtPixel.R(g, px, py + 1, MArtScenery.Q, 1, K[3])
		MArtPixel.R(g, px, py + 7, MArtScenery.Q, 3, K[1])
		if x % 2:
			MArtPixel.R(g, px, py + 2, 1, 8, K[0])
		if r.call() < 0.3:
			MArtPixel.L(g, px + r.call() * 20, py + 2, px + 6 + r.call() * 20, py + 8, 1, K[0])
		if e or s:
			var a = px + (0 if s else MArtScenery.Q)
			var d = 1 if s else -1
			MArtPixel.P(g, K[1], [a, py + 12, a + d * 14, py + 12, a + d * 3, py + 26, a, py + 26])
		return
	MArtPixel.R(g, px, py, MArtScenery.Q, 11, MArtPalette.PAL.ink)
	MArtPixel.R(g, px, py, MArtScenery.Q, 7, W[3])
	MArtPixel.R(g, px, py, MArtScenery.Q, 1, MArtPalette.PAL.sand[4])
	MArtPixel.R(g, px, py + 1, MArtScenery.Q, 1, W[5])
	MArtPixel.R(g, px, py + 7, MArtScenery.Q, 2, W[1])
	var j = int(5 + r.call() * 20)
	MArtPixel.R(g, px + j, py + 1, 1, 7, W[0])
	MArtPixel.R(g, px + j - 2, py + 3, 1, 1, MArtPalette.PAL.ink)
	MArtPixel.L(g, px + 2, py + 4, px + 5 + r.call() * 18, py + 4, 1, W[2])
	if r.call() < 0.3:
		MArtPixel.R(g, px + r.call() * 28, py + 9, 2, 2 + r.call() * 6, W[1])
	if e:
		MArtPixel.R(g, px + 30, py + 1, 2, 7, W[4])
	if s:
		MArtPixel.R(g, px, py + 1, 2, 7, W[4])
	if e or s:
		var a2 = px + (5 if s else MArtScenery.Q - 5)
		var b = py + 9
		var k = y + 1
		while k < MWorld.MH and not JS.at(MWorld.SOLID, Mundo.at(x, k)) and Mundo.at(x, k) != MWorld.PLAT:
			b = (k + 1) * MArtScenery.Q
			k += 1
		if b - py < 9 * MArtScenery.Q:
			MArtPixel.R(g, a2 - 3, py + 9, 6, b - py - 9, W[1])
			MArtPixel.R(g, a2 - 3, py + 9, 1, b - py - 9, W[2])
			MArtPixel.L(g, a2, py + 32, a2 + (18 if s else -18), py + 11, 3, W[1])
		else:
			MArtPixel.L(g, a2, py + 9, a2, py - 60, 1, MArtPalette.PAL.sand[1])

static func spikes(g = null, r = null, px = null, py = null, B = null):
	var S = [MArtPalette.PAL.bone[0], MArtPalette.PAL.bone[2], MArtPalette.PAL.bone[4]] if B.get("style") == "sillar" or B.get("style") == "tierra" else [MArtPalette.PAL.steel[1], MArtPalette.PAL.steel[3], MArtPalette.PAL.steel[4]]
	for i in 4:
		var a = px + 4 + i * 8
		var h = 17 + r.call() * 11
		MArtPixel.P(g, MArtPalette.PAL.ink, [a - 6, py + MArtScenery.Q, a, py + MArtScenery.Q - h - 3, a + 6, py + MArtScenery.Q])
		MArtPixel.P(g, S[0], [a - 4, py + MArtScenery.Q, a, py + MArtScenery.Q - h, a + 4, py + MArtScenery.Q])
		MArtPixel.P(g, S[1], [a, py + MArtScenery.Q, a, py + MArtScenery.Q - h, a + 4, py + MArtScenery.Q])
		MArtPixel.R(g, a, py + MArtScenery.Q - h, 1, 5, S[2])
		if r.call() < 0.4:
			MArtPixel.R(g, a - 1, py + MArtScenery.Q - h, 2, 6, MArtPalette.PAL.crimson[2])


# --- Capas de fondo por ambiente (tres por sala, en caché) ---
static func back(key = null, B = null):
	var L3 = backs.get(key)
	if L3 != null:
		return L3
	var bg = B.get("bg")
	var img = [0, 1, 2].map(func(i = null): return Recursos.back((JS.s(key) + "-") + JS.s(i)))
	if JS.todos(img, JS.t):
		var _f = func(_p = null, i2 = null):
			var col = JS.at(_p, 0)
			return [JS.at(img, i2), JS.at([0.12, 0.27, 0.46], i2), col] if B.get("sky") else [JS.at(img, i2), JS.at([0.12, 0.27, 0.46], i2), col, true]
		L3 = JS.mapea(bg, _f)
	elif B.get("sky"):
		L3 = Decor.graves(bg)
	else:
		var _f2 = func(_p2 = null, i3 = null):
			var col2 = JS.at(_p2, 0)
			var edge = JS.at(_p2, 1)
			return [Decor.cave(i3, col2, edge, B), JS.at([0.12, 0.27, 0.46], i3), col2, true]
		L3 = JS.mapea(bg, _f2)
	JS.mete(backs, key, L3)
	if backs.size() > 3:
		var k = JS.g(JS.metodo(backs.keys(), "next", []), "value")
		for l in backs.get(k):
			JS.put(JS.at(l, 0), "width", 1)
		backs.erase(k)
		for id in cache:
			if not MRooms.ROOMS.get(JS.k(id)) != null or JS.eq(MRooms.ROOMS.get(JS.k(id)).get("biome"), k):
				cache.erase(id)
	return L3

static func cave(n = null, col = null, edge = null, B = null):
	# galerías que se repiten en las dos direcciones; n: 0 lejos, 2 cerca
	var w = MArtScenery.SW / 2.0
	var h = 640
	var _d = MArtPixel.mkCanvas(w, h)
	var c = _d[0]
	var g = _d[1]
	var kx = MArtPixel.TAU_ / w
	var ky = MArtPixel.TAU_ / h
	var r = MArtPixel.seeded(31 + n * 7 + col.length())
	var lim = JS.at([-9, 0.15, 0.75], n)
	var v = func(x = null, y = null): return sin(x * kx * (3 + n) + sin(y * ky * 2 + n) * 1.4) + sin(y * ky * (2 + n) + sin(x * kx * 4 + n * 2) * 1.1) * 0.8 + sin(x * kx * 17 + y * ky * 5) * 0.16 + sin(x * kx * 9 - y * ky * 11) * 0.14
	if not n:
		MArtPixel.R(g, 0, 0, w, h, col)
		for i in 900:
			var x2 = r.call() * w
			var y2 = r.call() * h
			MArtPixel.L(g, x2, y2, x2 + 5 + r.call() * 14, y2 - 3 - r.call() * 6, 1, edge)
	else:
		for x3 in range(0, ceili(w), 2):
			var run = -1
			for y3 in range(0, h + 1, 2):
				var on = y3 < h and v.call(x3, y3) > lim
				if on and run < 0:
					run = y3
				if not on and run >= 0:
					MArtPixel.R(g, x3, run, 2, y3 - run, col)
					MArtPixel.R(g, x3, run, 2, 2, edge)
					run = -1
			if r.call() < 0.2:
				MArtPixel.R(g, x3, r.call() * h, 8, 1, col)
	if B.get("back") == "mina" and n < 2:
		for i2 in 4:
			var x4 = 60 + i2 * 256
			var C = edge if n else edge
			MArtPixel.R(g, x4, 0, 9, h, C)
			MArtPixel.R(g, x4 + 96, 0, 9, h, C)
			for j in 4:
				MArtPixel.R(g, x4 - 14, j * 160 + 20, 134, 8, C)
				MArtPixel.L(g, x4 + 8, j * 160 + 28, x4 + 96, j * 160 + 180, 3, C)
			if n:
				var y4 = 80 + i2 * 130 % 560
				MArtPixel.R(g, x4 + 46, y4, 8, 11, JS.at((B.get("vein") if B.get("vein") != null else MArtPalette.PAL.ember), 1))
				MArtPixel.R(g, x4 + 48, y4 + 2, 4, 7, JS.at((B.get("vein") if B.get("vein") != null else MArtPalette.PAL.ember), 2))
				MArtPixel.L(g, x4 + 50, y4, x4 + 50, y4 - 50, 1, col)
	if B.get("back") == "cripta":
		for i3 in 4:
			var x5 = i3 * 256
			var y0 = n * 60
			for y5 in [y0, y0 + 320]:
				var C2 = edge if n else edge
				MArtPixel.R(g, x5 + 6, y5, 14 + n * 5, 320, C2)
				for k in range(0, 236, 2):
					var u = k / 236.0
					var q = sqrt(1 - pow(abs(u * 2 - 1), 1.6)) * 96
					MArtPixel.R(g, x5 + 20 + k, y5, 2, 104 - q, C2 if n else edge)
				MArtPixel.R(g, x5, y5 + 100, 28 + n * 5, 7, C2)
				if n == 1 and i3 % 2:
					MArtPixel.D(g, x5 + 138, y5 + 150, 24, edge)
					for k2 in 6:
						MArtPixel.D(g, x5 + 138 + cos(k2 * 1.047) * 14, y5 + 150 + sin(k2 * 1.047) * 14, 5, MArtPalette.PAL.crimson[0])
	if B.get("back") == "cueva" and n == 1 or B.get("back") == "mina" and n == 2:
		for i4 in 26:
			var x6 = r.call() * w
			var y6 = r.call() * h
			if v.call(x6, y6) > lim:
				var vn = B.get("vein") if B.get("vein") != null else [0, MArtPalette.PAL.earth[2], MArtPalette.PAL.earth[3], MArtPalette.PAL.earth[4]]
				for k3 in 4:
					MArtPixel.L(g, x6 + k3 * 7, y6 + sin(k3 * 2) * 6, x6 + 7 + k3 * 7, y6 + sin(k3 * 2 + 2) * 6, 1, JS.at(vn, 1 + k3 % 2))
	if B.get("style") == "azulejo" or B.get("style") == "hierro":
		for i5 in 5:
			var y7 = 60 + i5 * 128
			MArtPixel.R(g, 0, y7, w, 7 + n * 3, edge)
			for x7 in range(40, ceili(w), 128):
				MArtPixel.R(g, x7, y7 - 3, 8, 13 + n * 3, edge)
	return c

static func graves(bg = null):
	# Tierra Consagrada: catedral hundida, santos de rodillas y un bosque sin hojas
	var _f_mk = func(fn = null, _p = null, base = null, s = null):
		var col = JS.at(_p, 0)
		var edge = JS.at(_p, 1)
		var _d = MArtPixel.mkCanvas(MArtScenery.SW, 640)
		var c = _d[0]
		var g = _d[1]
		fn.call(g, MArtPixel.seeded(s), col, edge, base)
		return c
	var mk = _f_mk
	var _f_hill = func(g = null, r = null, col = null, edge = null, base = null, a = null):
		var y = func(x = null): return base + sin(x * MArtPixel.TAU_ / MArtScenery.SW * 2 + a) * 16 + sin(x * MArtPixel.TAU_ / MArtScenery.SW * 7 + a) * 7 + sin(x * MArtPixel.TAU_ / MArtScenery.SW * 31) * 2
		for x2 in MArtScenery.SW:
			var t = floori(y.call(x2) + 0.5)
			MArtPixel.R(g, x2, t, 1, 640 - t, col)
			MArtPixel.R(g, x2, t, 1, 1, edge)
		return y
	var hill = _f_hill
	var _f_far = func(g = null, r = null, col = null, edge = null, base = null):
		var y = hill.call(g, r, col, edge, base, 1)
		var _f_spire = func(x = null, w = null, h = null):
			var b = y.call(x) + 6
			MArtPixel.R(g, x - w / 2.0, b - h, w, h, col)
			MArtPixel.R(g, x - w / 2.0, b - h, 1, h, edge)
			MArtPixel.P(g, col, [x - w / 2.0 - 4, b - h, x, b - h - w * 2.4, x + w / 2.0 + 4, b - h])
			MArtPixel.L(g, x - w / 2.0 - 4, b - h, x, b - h - w * 2.4, 1, edge)
			MArtPixel.L(g, x, b - h - w * 2.4, x, b - h - w * 2.4 - 16, 2, col)
			MArtPixel.L(g, x - 5, b - h - w * 2.4 - 9, x + 5, b - h - w * 2.4 - 9, 2, col)
			for i in range(14, h - 10, 26):
				MArtPixel.P(g, edge, [x - 3, b - h + i + 14, x - 3, b - h + i + 4, x, b - h + i, x + 3, b - h + i + 4, x + 3, b - h + i + 14])
		var spire = _f_spire
		for _d in [
			[300, 26, 90], [352, 40, 130], [420, 30, 104], [472, 22, 70], [980, 20, 60], [1016, 30, 88], [1540, 34, 120], [1596, 24, 84], [1650, 44, 150],
			[1720, 24, 90],
		]:
			var x2 = _d[0]
			var w2 = _d[1]
			var h2 = _d[2]
			spire.call(x2, w2, h2)
		MArtPixel.R(g, 300, y.call(380) - 60, 180, 70, col)
		MArtPixel.R(g, 1540, y.call(1620) - 64, 180, 80, col)
		MArtPixel.O(g, 1650, y.call(1650) - 100, 15, edge, 0, MArtPixel.TAU_, 2)
	var far = _f_far
	var _f_mid = func(g2 = null, r2 = null, col2 = null, edge2 = null, base2 = null):
		var y2 = hill.call(g2, r2, col2, edge2, base2, 4)
		for X in [140, 1180]:
			for i2 in 7:
				var x3 = X + i2 * 62
				var b2 = y2.call(x3) + 10
				var h3 = 96
				if i2 == 4:
					continue
				MArtPixel.R(g2, x3, b2 - h3, 13, h3, col2)
				MArtPixel.R(g2, x3, b2 - h3, 1, h3, edge2)
				for k in 50:
					var q = sqrt(1 - pow(k / 25.0 - 1, 2)) * 24
					if i2 < 6 and i2 != 3:
						MArtPixel.R(g2, x3 + 13 + k, b2 - h3 - 8, 1, 34 - q, col2)
				MArtPixel.R(g2, x3 - 3, b2 - h3 - 10, 68, 5, col2)
				MArtPixel.R(g2, x3 - 3, b2 - h3 - 10, 68, 1, edge2)
		for _d2 in [[780, 1], [1790, 1.25]]:
			var x4 = JS.at(_d2, 0)
			var s = JS.at(_d2, 1)
			var b3 = y2.call(x4) + 8
			var q2 = func(...p: Array): return JS.mapea(p, func(v = null, i3 = null): return b3 + v * s if i3 % 2 else x4 + v * s)
			MArtPixel.P(g2, col2, q2.call(-46, 0, -40, -46, -20, -78, -16, -104, 0, -118, 14, -106, 14, -84, 34, -58, 50, -30, 48, 0))
			JS.v(MArtPixel.L, [g2] + q2.call(-20, -78) + q2.call(0, -118) + [1, edge2])
			JS.v(MArtPixel.L, [g2] + q2.call(-40, -46) + q2.call(-20, -78) + [1, edge2])
			MArtPixel.P(g2, edge2, q2.call(16, -70, 40, -84, 42, -78, 20, -60))
			MArtPixel.O(g2, x4 - 2 * s, b3 - 104 * s, 26 * s, edge2, 0, MArtPixel.TAU_, 2)
	var mid = _f_mid
	var _f_near = func(g3 = null, r3 = null, col3 = null, edge3 = null, base3 = null):
		var y3 = hill.call(g3, r3, col3, edge3, base3, 2)
		for i4 in 13:
			var x5 = 60 + i4 * 156 + r3.call() * 40
			Decor.branch(g3, r3, x5, y3.call(x5) + 5, -1.57 + r3.call() * 0.4 - 0.2, 40 + r3.call() * 16, 9, col3, edge3)
		for i5 in 44:
			var x6 = r3.call() * MArtScenery.SW
			var b4 = y3.call(x6) + 3
			var h4 = 12 + r3.call() * 16
			if r3.call() < 0.5:
				MArtPixel.L(g3, x6, b4, x6 + r3.call() * 4 - 2, b4 - h4, 3, col3)
				MArtPixel.R(g3, x6 - 5, b4 - h4 + 5, 12, 3, col3)
			else:
				MArtPixel.R(g3, x6, b4 - h4 + 5, 11, h4, col3)
				MArtPixel.D(g3, x6 + 5, b4 - h4 + 5, 5, col3)
				MArtPixel.R(g3, x6, b4 - h4 + 2, 10, 1, edge3)
	var near = _f_near
	return [
		[mk.call(far, JS.at(bg, 0), 420, 3), 0.12, JS.at(bg, 0)[0]], [mk.call(mid, JS.at(bg, 1), 470, 5), 0.27, JS.at(bg, 1)[0]],
		[mk.call(near, JS.at(bg, 2), 498, 8), 0.46, JS.at(bg, 2)[0]],
	]

## Los letreros de las salas van horneados en el decorado: al cambiar de idioma se vuelve a hornear
static func cambia_letra() -> void:
	cache.clear()
	if Juego.camp and Campana.room != null and biome != null: Decor.room(Campana.room)
