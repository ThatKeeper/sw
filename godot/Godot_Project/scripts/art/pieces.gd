class_name PIECES
extends RefCounted
## PIEZAS del decorado fijo de las salas (lista "d" de data/salas-*.js). Cada una: (g, r, x, y, B, arg)
## x = centro de su casilla, y = línea de suelo de la fila, en píxeles de arte. r: azar sembrado; B: ambiente (BIOME).
## Las que dan luz apuntan un farol con Decor.lamp(x, y, radio, color).
# «PIECES» en js/art/piezas.js



static func _arranca():
	pass


# --- Luz ---
static func lamp(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var top = y
	for k in range(floori(float(y) / MArtScenery.Q) - 1, floori(float(y) / MArtScenery.Q) - 9, -1):
		var t = Mundo.at(floori(x / MArtScenery.Q), k)
		if JS.at(MWorld.SOLID, t) or t == MWorld.PLAT:
			top = (k + 1) * MArtScenery.Q
			break
		top = k * MArtScenery.Q
	Decor.lamp(x, y, 104, MArtPalette.PAL.violet[2] if B.get("style") == "azulejo" else MArtPalette.PAL.ember[1], "lantern", top)

static func lampara(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	MArtPixel.L(g, x, 0, x, y - 4, 2, MArtPalette.PAL.steel[2])
	MArtPixel.O(g, x, y + 8, 34, MArtPalette.PAL.wood[2], 0.2, PI - 0.2, 4)
	for i in [-32, -16, 0, 16, 32]:
		var h = y + 8 + sqrt(34 * 34 - i * i) * 0.6
		MArtPixel.R(g, x + i - 2, h - 10, 4, 10, MArtPalette.PAL.bone[3])
		MArtPixel.P(g, MArtPalette.PAL.ember[3], [x + i - 2, h - 10, x + i, h - 17, x + i + 2, h - 10])
	Decor.lamp(x, y + 10, 200, MArtPalette.PAL.ember[1])

static func candles(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	for i in 7:
		var a = x - 18 + i * 6
		var h = 5 + r.call() * 12
		MArtPixel.R(g, a - 1, y - h, 5, h, MArtPalette.PAL.ink)
		MArtPixel.R(g, a, y - h, 3, h, MArtPalette.PAL.bone[3])
		MArtPixel.R(g, a, y - h, 1, h, MArtPalette.PAL.bone[4])
		MArtPixel.R(g, a, y - h + 3 + r.call() * 3, 3, 1, MArtPalette.PAL.bone[1])
		Decor.flames.append([a + 1, y - h, i + r.call() * 5])
	Decor.lamp(x, y - 14, 88, MArtPalette.PAL.ember[1])

static func fire(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	for i in 5:
		MArtPixel.L(g, x - 16 + i * 5, y - 2, x + 12 - i * 5, y - 8, 5, MArtPalette.PAL.wood[1] if i % 2 else MArtPalette.PAL.wood[2])
	for i2 in 9:
		MArtPixel.D(g, x - 24 + i2 * 6, y - 2, 4, JS.at(MArtPalette.PAL.steel, 1 + i2 % 2))
	Decor.fires.append([x, y - 7])
	Decor.lamp(x, y - 14, 176, MArtPalette.PAL.ember[1])

static func crystal(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var V = MArtPalette.PAL.violet
	for i in 7:
		var i_c = [i]
		var a = -PI / 2.0 + (i_c[0] - 3) * 0.24 + r.call() * 0.1
		var l = (42 if i_c[0] % 2 else 27) * (0.7 + r.call() * 0.5)
		var q = func(...p: Array): return MArtPixel.spin(p, a, x + (i_c[0] - 3) * 6, y + 3)
		MArtPixel.P(g, MArtPalette.PAL.ink, q.call(-3, -7, l * 0.75, -6, l + 4, 0, l * 0.75, 6, -3, 7))
		MArtPixel.P(g, JS.at(V, 1 + i_c[0] % 2), q.call(0, -5, l * 0.75, -4, l, 0, l * 0.75, 4, 0, 5))
		MArtPixel.P(g, V[3], q.call(2, -4, l * 0.75, -4, l, 0, 4, -1))
	Decor.glow(x, y - 20, 64, V[2])

static func heartvein(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var V = MArtPalette.PAL.violet
	var C = MArtPalette.PAL.crimson
	for i in 12:
		var a = i / 12.0 * MArtPixel.TAU_
		var px = x
		var py = y - 52
		for k in 6:
			var nx = px + cos(a) * 15
			var ny = py + sin(a) * 13
			var _t = int(5 - k * 0.7)
			MArtPixel.L(g, px, py, nx, ny, _t if _t else 1, C[1] if k % 2 else V[1])
			MArtPixel.L(g, px, py, nx, ny, 1, V[2])
			px = nx
			py = ny
			a += r.call() - 0.5
	MArtPixel.D(g, x, y - 52, 24, MArtPalette.PAL.ink)
	MArtPixel.D(g, x, y - 52, 21, C[1])
	MArtPixel.D(g, x + 3, y - 55, 14, C[2])
	MArtPixel.D(g, x + 5, y - 58, 6, V[3])
	Decor.glow(x, y - 52, 96, C[1])
	Decor.hearts.append([x, y - 52])

static func forge(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	MArtPixel.P(g, S[1], [x - 34, y, x - 34, y - 40, x - 16, y - 52, x - 12, 60, x + 12, 60, x + 16, y - 52, x + 34, y - 40, x + 34, y])
	for j in 7:
		for i in 5:
			if r.call() < 0.6:
				MArtPixel.R(g, x - 30 + i * 13 + j % 2 * 5, y - 50 + j * 7, 11, 5, JS.at(S, 2 if r.call() < 0.5 else 1))
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 20, y - 4, x - 20, y - 24, x, y - 34, x + 20, y - 24, x + 20, y - 4])
	Decor.fires.append([x, y - 6])
	Decor.lamp(x, y - 18, 160, MArtPalette.PAL.ember[1])

static func shrine(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	MArtPixel.R(g, x - 16, y - 40, 32, 40, MArtPalette.PAL.wood[1])
	MArtPixel.P(g, MArtPalette.PAL.wood[3], [x - 22, y - 38, x, y - 58, x + 22, y - 38])
	MArtPixel.R(g, x - 11, y - 33, 22, 26, MArtPalette.PAL.ink)
	MArtPixel.P(g, MArtPalette.PAL.bone[2], [x - 5, y - 8, x - 6, y - 24, x, y - 30, x + 6, y - 24, x + 5, y - 8])
	MArtPixel.D(g, x, y - 26, 3, MArtPalette.PAL.bone[3])
	MArtPixel.O(g, x, y - 27, 7, MArtPalette.PAL.ember[3])
	PIECES.candles(g, r, x, y)

# --- Vegetación y tierra ---
static func tree(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	Decor.branch(g, r, x, y, -1.5 + r.call() * 0.3 - 0.15, 48, 11, MArtPalette.PAL.earth[1], MArtPalette.PAL.earth[3])

static func deadtree(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var c = "#14181d"
	var e = "#3c464c"
	Decor.branch(g, r, x, y, -1.57 + r.call() * 0.5 - 0.25, 58, 13, c, e)
	for s in [-1, 1]:
		MArtPixel.L(g, x, y - 4, x + s * 22, y + 2, 5, c)
	if r.call() < 0.45:
		var a = x + 14 + r.call() * 20
		var b = y - 96
		MArtPixel.L(g, a, b, a, b + 34, 1, MArtPalette.PAL.sand[2])
		MArtPixel.O(g, a, b + 40, 6, MArtPalette.PAL.sand[2], 0, MArtPixel.TAU_, 2)

static func cactus(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var c = "#262c1b"
	var m = "#3f4a28"
	var h = "#717a45"
	var _f_col = func(a = null, b = null, x0 = null, y0 = null, w = null):
		MArtPixel.limb(g, MArtPalette.PAL.ink, a, b, w + 3, x0, y0, w + 3)
		MArtPixel.limb(g, c, a, b, w, x0, y0, w)
		MArtPixel.limb(g, m, a + 1, b, w - 5, x0 + 1, y0, w - 5)
		MArtPixel.L(g, a + w * 0.28, b, x0 + w * 0.28, y0, 1, h)
	var col = _f_col
	var t = 62 + r.call() * 18
	col.call(x - 19, y - 30, x - 19, y - 46, 9)
	col.call(x - 19, y - 28, x, y - 25, 8)
	col.call(x + 18, y - 38, x + 18, y - 60, 9)
	col.call(x + 18, y - 36, x, y - 32, 8)
	col.call(x, y, x, y - t, 14)
	for i in 16:
		MArtPixel.R(g, x - 6 + r.call() * 12, y - 4 - r.call() * t, 2, 1, h)
	MArtPixel.R(g, x - 2, y - t - 8, 4, 3, MArtPalette.PAL.crimson[2])

static func root(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	for i in 6:
		var px = x - 20 + i * 8
		var py = y - 6
		var a = 1.57 + (r.call() - 0.5) * 0.6
		for k in 8:
			var nx = px + cos(a) * 11
			var ny = py + sin(a) * 11
			MArtPixel.L(g, px, py, nx, ny, max(1, int(5 - k * 0.7)), MArtPalette.PAL.earth[1])
			MArtPixel.L(g, px, py, nx, ny, 1, MArtPalette.PAL.earth[3])
			px = nx
			py = ny
			a += (r.call() - 0.5) * 0.9

static func bones(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	for i in 5:
		Scenery.bone(g, x - 26 + i * 11, y - 8 - r.call() * 3, i % 3)

static func skeleton(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var B = MArtPalette.PAL.bone
	MArtPixel.D(g, x - 2, y - 27, 6, B[2])
	MArtPixel.R(g, x, y - 29, 3, 3, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 4, y - 23, 7, 2, B[1])
	MArtPixel.L(g, x - 4, y - 20, x - 9, y - 4, 2, B[1])
	for i in 4:
		MArtPixel.O(g, x - 5 - i, y - 15 + i * 3, 6, B[2], -0.8, 1.4)
	MArtPixel.L(g, x - 9, y - 3, x + 8, y - 9, 3, B[1])
	MArtPixel.L(g, x + 8, y - 9, x + 14, y - 1, 2, B[2])
	MArtPixel.L(g, x - 5, y - 17, x + 5, y - 8, 2, B[1])
	MArtPixel.P(g, MArtPalette.PAL.wood[2], [x - 13, y - 29, x - 7, y - 33, x - 4, y - 40, x + 3, y - 39, x + 5, y - 32, x + 11, y - 30])

static func rail(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	for i in range(-70, 80, 19):
		MArtPixel.R(g, x + i, y - 3, 12, 4, MArtPalette.PAL.wood[1])
	MArtPixel.R(g, x - 80, y - 6, 164, 3, MArtPalette.PAL.steel[2])
	MArtPixel.R(g, x - 80, y - 6, 164, 1, MArtPalette.PAL.steel[4])
	for i2 in 9:
		MArtPixel.R(g, x - 78 + r.call() * 150, y - 6, 6, 2, MArtPalette.PAL.ember[0])

# --- Muerte ---
static func grave(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var S = ["#2b3339", "#4b585c", "#7e8a86"] if B.get("back") == "consagrada" else [MArtPalette.PAL.steel[1], MArtPalette.PAL.steel[2], MArtPalette.PAL.steel[3]]
	var k = r.call()
	MArtPixel.P(g, B.get("rock")[2], [x - 22, y + 2, x - 13, y - 5, x + 12, y - 6, x + 22, y + 2])
	if k < 0.65:
		MArtPixel.P(g, MArtPalette.PAL.ink, [x - 11, y, x - 10, y - 26, x - 5, y - 34, x + 5, y - 34, x + 11, y - 26, x + 12, y])
		MArtPixel.P(g, S[0], [x - 9, y, x - 8, y - 25, x - 4, y - 32, x + 4, y - 32, x + 9, y - 25, x + 10, y])
		MArtPixel.P(g, S[1], [x - 1, y - 32, x + 4, y - 32, x + 9, y - 25, x + 9, y - 3, x + 4, y - 23])
		MArtPixel.R(g, x - 1, y - 26, 2, 11, S[2])
		MArtPixel.R(g, x - 4, y - 23, 8, 2, S[2])
		MArtPixel.L(g, x - 7, y - 11, x + 1, y - 4, 1, MArtPalette.PAL.ink)
	else:
		PIECES.cross(g, r, x, y, B)

static func cross(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var st = B.get("back") == "consagrada" or B.get("back") == "cripta"
	var c = "#3a454a" if st else MArtPalette.PAL.wood[2]
	var h = "#7e8a86" if st else MArtPalette.PAL.wood[4]
	var t = r.call() * 8 - 4
	MArtPixel.L(g, x, y, x + t, y - 46, 8, MArtPalette.PAL.ink)
	MArtPixel.L(g, x - 14 + t, y - 31 - t * 0.6, x + 15 + t, y - 33 + t * 0.6, 8, MArtPalette.PAL.ink)
	MArtPixel.L(g, x, y, x + t, y - 45, 5, c)
	MArtPixel.L(g, x - 13 + t, y - 31 - t * 0.6, x + 14 + t, y - 33 + t * 0.6, 5, c)
	MArtPixel.L(g, x - 2, y, x + t - 2, y - 45, 1, h)
	MArtPixel.L(g, x - 13 + t, y - 33 - t * 0.6, x + 14 + t, y - 35 + t * 0.6, 1, h)
	if not st:
		MArtPixel.L(g, x + t - 4, y - 28, x + t + 4, y - 36, 2, MArtPalette.PAL.sand[2])

static func coffin(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	Scenery.coffin(g, r, x - 30, y - 24)

static func mausoleum(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var S = ["#1b2126", "#2f3a3f", "#4e5b5e", "#7e8a86"]
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 54, y, x - 54, y - 72, x - 60, y - 74, x, y - 112, x + 60, y - 74, x + 54, y - 72, x + 54, y])
	MArtPixel.P(g, S[1], [x - 50, y, x - 50, y - 70, x + 50, y - 70, x + 50, y])
	MArtPixel.P(g, S[2], [x - 56, y - 73, x, y - 108, x + 56, y - 73])
	MArtPixel.P(g, S[0], [x - 38, y - 76, x, y - 100, x + 38, y - 76])
	for i in [-46, -24, 16, 38]:
		MArtPixel.R(g, x + i, y - 68, 9, 64, S[2])
		MArtPixel.R(g, x + i, y - 68, 2, 64, S[3])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 12, y, x - 12, y - 42, x, y - 54, x + 12, y - 42, x + 12, y])
	for i2 in range(-8, 12, 6):
		MArtPixel.R(g, x + i2, y - 44, 2, 44, S[2])
	MArtPixel.R(g, x - 58, y - 5, 116, 6, S[2])
	MArtPixel.R(g, x - 58, y - 5, 116, 1, S[3])
	PIECES.skull(g, x, y - 84)

static func skull(g = null, x = null, y = null, _x2 = null, _x3 = null, _x4 = null):
	var B = MArtPalette.PAL.bone
	MArtPixel.D(g, x, y, 7, B[1])
	MArtPixel.D(g, JS.num(x) + 1, y - 1, 5, B[2])
	MArtPixel.R(g, JS.num(x) - 4, y - 1, 3, 4, MArtPalette.PAL.ink)
	MArtPixel.R(g, JS.num(x) + 2, y - 1, 3, 4, MArtPalette.PAL.ink)
	MArtPixel.R(g, JS.num(x) - 3, y + 6, 7, 3, B[1])

static func gallows(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.R(g, x - 40, y - 26, 80, 6, W[2])
	MArtPixel.R(g, x - 40, y - 26, 80, 1, W[4])
	for i in [-36, 30]:
		MArtPixel.R(g, x + i, y - 22, 6, 22, W[1])
	MArtPixel.L(g, x - 34, y - 2, x + 32, y - 20, 2, W[0])
	MArtPixel.R(g, x - 30, y - 122, 9, 98, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 29, y - 121, 7, 96, W[2])
	MArtPixel.R(g, x - 29, y - 121, 1, 96, W[4])
	MArtPixel.R(g, x - 36, y - 126, 74, 8, W[2])
	MArtPixel.R(g, x - 36, y - 126, 74, 1, W[4])
	MArtPixel.L(g, x - 22, y - 96, x - 4, y - 118, 5, W[1])
	for _d in [[4, 30], [26, 42]]:
		var i2 = _d[0]
		var l = _d[1]
		Decor.cuelga("soga", x + i2, y - 118, {"len": l, "lazo": 1})

static func niche(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = ["#0b0e10", "#26302f", "#4c5a56"]
	for j in 2:
		for i in 3:
			var a = x - 56 + i * 40
			var b = y - 58 + j * 38
			MArtPixel.P(g, S[1], [a - 3, b + 32, a - 3, b + 6, a + 15, b - 5, a + 34, b + 6, a + 34, b + 32])
			MArtPixel.P(g, S[0], [a, b + 29, a, b + 8, a + 15, b - 1, a + 31, b + 8, a + 31, b + 29])
			if r.call() < 0.75:
				PIECES.skull(g, a + 9, b + 20)
				MArtPixel.L(g, a + 17, b + 26, a + 29, b + 23, 3, MArtPalette.PAL.bone[1])
				MArtPixel.L(g, a + 17, b + 21, a + 29, b + 27, 2, MArtPalette.PAL.bone[0])
			MArtPixel.R(g, a - 3, b + 30, 38, 3, S[2])

static func tombs(_x = null, _x2 = null, _x3 = null, _x4 = null, _x5 = null, _x6 = null):
	pass

# --- Mina y taller ---
static func beam(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	var top = y - 6 * MArtScenery.Q
	var k = floori(float(y) / MArtScenery.Q) - 1
	while k >= 0 and k > float(y) / MArtScenery.Q - 11:
		top = (k + 1) * MArtScenery.Q
		if JS.at(MWorld.SOLID, Mundo.at(floori(x / MArtScenery.Q), k)):
			break
		k -= 1
	var h = y - top
	for s in [-1, 1]:
		var a = x + s * 38 - 5
		MArtPixel.R(g, a - 1, top, 12, h, MArtPalette.PAL.ink)
		MArtPixel.R(g, a, top, 10, h, W[1])
		MArtPixel.R(g, a, top, 2, h, W[3])
		var i = 8
		while i < h:
			MArtPixel.R(g, a + 3 + r.call() * 5, top + i, 1, 8 + r.call() * 10, W[0])
			i += 14 + r.call() * 20
		MArtPixel.L(g, a + 5, top + 34, a + 5 - s * 26, top + 8, 5, W[1])
		MArtPixel.L(g, a + 5, top + 32, a + 5 - s * 26, top + 6, 1, W[3])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 56, top - 1, x + 57, top - 1, x + 54, top + 13, x - 53, top + 13])
	MArtPixel.P(g, W[2], [x - 54, top, x + 55, top, x + 52, top + 11, x - 51, top + 11])
	MArtPixel.R(g, x - 53, top, 107, 1, W[4])

static func cart(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 26, y - 33, x + 28, y - 33, x + 21, y - 6, x - 19, y - 6])
	MArtPixel.P(g, S[1], [x - 24, y - 30, x + 26, y - 30, x + 19, y - 8, x - 17, y - 8])
	MArtPixel.P(g, S[2], [x + 6, y - 30, x + 26, y - 30, x + 19, y - 8, x + 4, y - 8])
	MArtPixel.R(g, x - 26, y - 32, 54, 3, S[3])
	for i in 7:
		MArtPixel.D(g, x - 18 + i * 6, y - 34 - i % 2 * 3, 5, MArtPalette.PAL.violet[2] if i % 3 == 1 else MArtPalette.PAL.earth[2])
	for i2 in [-10, 12]:
		MArtPixel.D(g, x + i2, y - 5, 6, MArtPalette.PAL.ink)
		MArtPixel.D(g, x + i2, y - 5, 5, S[2])
		MArtPixel.D(g, x + i2, y - 5, 2, MArtPalette.PAL.ink)

static func crates(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	for _d in [[-22, 0, 24], [4, 0, 28], [-10, -25, 22]]:
		var a = _d[0]
		var b = _d[1]
		var s = _d[2]
		Decor.crate(g, r, x + a, y + b - s, s)

static func cable(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	MArtPixel.R(g, x - 1, y, 3, (MWorld.MH - 5) * MArtScenery.Q - y, MArtPalette.PAL.ink)
	var i = y
	while i < (MWorld.MH - 5) * MArtScenery.Q:
		MArtPixel.R(g, x - 1, i, 2, 3, MArtPalette.PAL.steel[2])
		i += 6

static func chain(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	for i in 26:
		if i % 2:
			MArtPixel.R(g, x, y + i * 7, 2, 7, MArtPalette.PAL.steel[3])
		else:
			MArtPixel.O(g, x, y + 3 + i * 7, 4, MArtPalette.PAL.steel[2], 0, MArtPixel.TAU_, 2)
	MArtPixel.P(g, MArtPalette.PAL.steel[2], [x - 7, y + 182, x + 1, y + 178, x + 9, y + 184, x + 5, y + 194, x - 3, y + 192, x + 3, y + 187])

static func wheel(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.O(g, x, y, 40, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 8)
	MArtPixel.O(g, x, y, 39, W[2], 0, MArtPixel.TAU_, 5)
	MArtPixel.O(g, x, y, 41, W[4], 3.3, 6)
	for i in 4:
		var a = i * MArtPixel.TAU_ / 8.0
		MArtPixel.L(g, x - cos(a) * 36, y - sin(a) * 36, x + cos(a) * 36, y + sin(a) * 36, 4, W[2])
	MArtPixel.D(g, x, y, 8, MArtPalette.PAL.steel[2])
	MArtPixel.D(g, x, y, 4, MArtPalette.PAL.ink)

static func gear(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	var q = 34
	for i in 12:
		MArtPixel.P(g, S[1], MArtPixel.spin([q - 4, -6, q + 10, -4, q + 10, 4, q - 4, 6], i * MArtPixel.TAU_ / 12.0, x, y))
	MArtPixel.D(g, x, y, q, MArtPalette.PAL.ink)
	MArtPixel.D(g, x, y, q - 2, S[1])
	MArtPixel.D(g, x + 1, y - 1, q - 6, MArtPalette.PAL.wood[1])
	MArtPixel.O(g, x, y, q - 5, MArtPalette.PAL.ember[0], 3.4, 5.8, 2)
	for i2 in 5:
		var a = i2 * MArtPixel.TAU_ / 5.0
		MArtPixel.D(g, x + cos(a) * 18, y + sin(a) * 18, 7, MArtPalette.PAL.ink)
	MArtPixel.D(g, x, y, 7, S[2])
	MArtPixel.D(g, x, y, 3, MArtPalette.PAL.ink)

static func pipe(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var C = [MArtPalette.PAL.wood[1], MArtPalette.PAL.wood[2], MArtPalette.PAL.sand[1], MArtPalette.PAL.sand[2]]
	var _f_run = func(a = null, b = null, l = null, v = null):
		if v:
			MArtPixel.R(g, a - 1, b, 12, l, MArtPalette.PAL.ink)
			MArtPixel.R(g, a, b, 10, l, C[0])
			MArtPixel.R(g, a + 2, b, 4, l, C[1])
			MArtPixel.R(g, a + 3, b, 1, l, C[3])
		else:
			MArtPixel.R(g, a, b - 1, l, 12, MArtPalette.PAL.ink)
			MArtPixel.R(g, a, b, l, 10, C[0])
			MArtPixel.R(g, a, b + 2, l, 4, C[1])
			MArtPixel.R(g, a, b + 3, l, 1, C[3])
	var run = _f_run
	run.call(x - 130, y + 4, 290, 0)
	run.call(x + 40, y + 14, 90, 1)
	run.call(x - 80, y + 14, 42, 1)
	for i in [-90, -10, 80, 150]:
		MArtPixel.R(g, x + i, y + 1, 8, 16, C[1])
		MArtPixel.R(g, x + i, y + 1, 1, 16, C[3])
	MArtPixel.R(g, x + 36, y + 100, 18, 7, C[1])
	MArtPixel.O(g, x + 45, y + 60, 9, MArtPalette.PAL.crimson[1], 0, MArtPixel.TAU_, 3)
	MArtPixel.D(g, x + 45, y + 60, 2, MArtPalette.PAL.steel[3])
	MArtPixel.O(g, x - 75, y + 60, 3, JS.at(B.get("vein"), 2) if B.get("vein") != null else MArtPalette.PAL.steel[2])

static func machine(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 46, y, x - 46, y - 56, x - 30, y - 74, x + 30, y - 74, x + 46, y - 56, x + 46, y])
	MArtPixel.P(g, S[1], [x - 43, y, x - 43, y - 54, x - 28, y - 71, x + 28, y - 71, x + 43, y - 54, x + 43, y])
	MArtPixel.P(g, S[2], [x + 6, y - 71, x + 28, y - 71, x + 43, y - 54, x + 43, y - 3, x + 12, y - 3])
	for i in range(-36, 40, 12):
		MArtPixel.R(g, x + i, y - 58, 2, 2, S[4])
		MArtPixel.R(g, x + i, y - 8, 2, 2, S[4])
	MArtPixel.D(g, x - 16, y - 32, 15, MArtPalette.PAL.ink)
	MArtPixel.D(g, x - 16, y - 32, 12, MArtPalette.PAL.ember[0])
	for i2 in range(-26, -4, 6):
		MArtPixel.R(g, x + i2, y - 44, 2, 25, S[0])
	for _d in [[16, -48], [32, -48]]:
		var a = _d[0]
		var b = _d[1]
		MArtPixel.D(g, x + a, y + b, 7, MArtPalette.PAL.bone[2])
		MArtPixel.L(g, x + a, y + b, x + a + 4, y + b - 4, 1, MArtPalette.PAL.crimson[2])
	MArtPixel.L(g, x + 12, y - 24, x + 34, y - 24, 6, MArtPalette.PAL.ink)
	MArtPixel.L(g, x + 22, y - 24, x + 28, y - 38, 3, MArtPalette.PAL.crimson[2])
	MArtPixel.R(g, x + 18, y - 104, 14, 32, S[1])
	MArtPixel.R(g, x + 15, y - 108, 20, 6, S[2])
	Decor.glow(x - 16, y - 32, 48, MArtPalette.PAL.ember[0])

static func crucible(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	MArtPixel.L(g, x, 0, x, y - 60, 3, S[1])
	MArtPixel.O(g, x, y - 50, 26, S[2], 3.2, 6.2, 4)
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 32, y - 50, x + 32, y - 50, x + 24, y - 14, x - 24, y - 14])
	MArtPixel.P(g, S[1], [x - 29, y - 48, x + 29, y - 48, x + 22, y - 17, x - 22, y - 17])
	MArtPixel.P(g, S[2], [x + 8, y - 48, x + 29, y - 48, x + 22, y - 17, x + 8, y - 17])
	MArtPixel.P(g, MArtPalette.PAL.ember[2], [x - 26, y - 48, x + 26, y - 48, x + 22, y - 43, x - 24, y - 42])
	MArtPixel.R(g, x - 20, y - 47, 36, 2, MArtPalette.PAL.ember[4])
	MArtPixel.L(g, x + 27, y - 46, x + 29, y - 30, 3, MArtPalette.PAL.ember[2])
	Decor.lamp(x, y - 48, 128, MArtPalette.PAL.ember[1])

static func tank(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	var V = MArtPalette.PAL.violet
	MArtPixel.R(g, x - 21, y - 84, 42, 84, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 18, y - 74, 36, 62, V[0])
	for j in 62:
		for i in 36:
			if j / 62.0 * 10 > JS.at(MArtScenery.BAYER, (j & 3) * 4 + (i & 3)) + 2:
				MArtPixel.R(g, x - 18 + i, y - 74 + j, 1, 1, V[1])
	if r.call() < 0.8:
		var K = "#8d7ba0"
		MArtPixel.D(g, x, y - 54, 7, K)
		MArtPixel.limb(g, K, x, y - 45, 11, x - 2, y - 30, 8)
		MArtPixel.L(g, x - 4, y - 44, x - 11, y - 31, 3, K)
		MArtPixel.L(g, x + 4, y - 44, x + 9, y - 34, 3, K)
		MArtPixel.L(g, x - 3, y - 28, x - 5, y - 15, 3, K)
		MArtPixel.R(g, x - 3, y - 55, 2, 2, MArtPalette.PAL.ink)
		MArtPixel.R(g, x + 2, y - 55, 2, 2, MArtPalette.PAL.ink)
	else:
		MArtPixel.P(g, MArtPalette.PAL.ink, [x - 18, y - 74, x + 5, y - 74, x - 4, y - 50, x + 6, y - 38, x - 18, y - 30])
	MArtPixel.L(g, x - 14, y - 70, x - 14, y - 18, 2, V[4])
	MArtPixel.R(g, x - 23, y - 86, 46, 12, S[1])
	MArtPixel.R(g, x - 23, y - 86, 46, 2, S[3])
	MArtPixel.R(g, x - 23, y - 12, 46, 12, S[1])
	MArtPixel.R(g, x - 23, y - 12, 46, 2, S[3])
	for i2 in [-12, 6]:
		MArtPixel.limb(g, S[1], x + i2, y - 86, 6, x + i2 * 1.6, y - 104, 6)
	Decor.glow(x, y - 44, 64, V[1])

static func elevator(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	for s in [-34, 28]:
		MArtPixel.R(g, x + s, 0, 7, y, MArtPalette.PAL.ink)
		MArtPixel.R(g, x + s + 1, 0, 5, y, S[1])
		MArtPixel.R(g, x + s + 1, 0, 1, y, S[3])
	MArtPixel.R(g, x - 26, y - 78, 52, 78, "#0a0709")
	for i in range(-24, 26, 8):
		MArtPixel.R(g, x + i, y - 76, 2, 72, S[2])
	for j in 3:
		MArtPixel.R(g, x - 26, y - 76 + j * 24, 52, 3, S[1])
	MArtPixel.R(g, x - 30, y - 84, 60, 8, W[2])
	MArtPixel.R(g, x - 30, y - 84, 60, 1, W[4])
	MArtPixel.R(g, x - 30, y - 5, 60, 5, W[2])
	MArtPixel.L(g, x, 0, x, y - 84, 2, S[3])

static func bunk(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	for i in [-34, 30]:
		MArtPixel.R(g, x + i, y - 58, 5, 58, W[2])
		MArtPixel.R(g, x + i, y - 58, 1, 58, W[4])
	for h in [-16, -46]:
		MArtPixel.R(g, x - 34, y + h, 69, 5, W[2])
		MArtPixel.P(g, MArtPalette.PAL.bone[0], [x - 29, y + h, x - 30, y + h - 8, x + 28, y + h - 6, x + 30, y + h])
		MArtPixel.P(g, MArtPalette.PAL.bone[1], [x - 30, y + h - 1, x - 29, y + h - 10, x - 16, y + h - 9, x - 15, y + h - 1])
		MArtPixel.L(g, x + 6, y + h, x + 9, y + h + 12, 5, MArtPalette.PAL.bone[0])

static func desk(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.R(g, x - 28, y - 25, 56, 5, W[3])
	MArtPixel.R(g, x - 28, y - 25, 56, 1, W[5])
	MArtPixel.R(g, x - 25, y - 20, 14, 20, W[2])
	MArtPixel.R(g, x + 18, y - 20, 5, 20, W[1])
	for i in 2:
		MArtPixel.R(g, x - 20, y - 15 + i * 8, 4, 2, MArtPalette.PAL.sand[3])
	MArtPixel.P(g, MArtPalette.PAL.bone[2], [x - 12, y - 25, x - 8, y - 29, x + 7, y - 28, x + 9, y - 25])
	for i2 in 3:
		MArtPixel.R(g, x + 12, y - 28 - i2 * 4, 13, 3, JS.at([MArtPalette.PAL.crimson[1], MArtPalette.PAL.violet[1], MArtPalette.PAL.earth[4]], i2))
	MArtPixel.R(g, x - 23, y - 34, 3, 9, MArtPalette.PAL.bone[3])
	Decor.flames.append([x - 22, y - 34, r.call() * 5])
	Decor.lamp(x - 20, y - 32, 80, MArtPalette.PAL.ember[1])

# siempre las doce
static func clock(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	MArtPixel.D(g, x, y, 19, MArtPalette.PAL.ink)
	MArtPixel.D(g, x, y, 17, MArtPalette.PAL.wood[2])
	MArtPixel.D(g, x, y, 14, MArtPalette.PAL.bone[2])
	for i in 12:
		MArtPixel.R(g, x + cos(i * MArtPixel.TAU_ / 12.0) * 11, y + sin(i * MArtPixel.TAU_ / 12.0) * 11, 2, 2, MArtPalette.PAL.ink)
	MArtPixel.L(g, x, y, x, y - 10, 2, MArtPalette.PAL.ink)
	MArtPixel.L(g, x, y, x, y - 7, 3, MArtPalette.PAL.ink)
	MArtPixel.D(g, x, y, 2, MArtPalette.PAL.crimson[2])

static func train(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 90, y - 10, x - 90, y - 60, x - 20, y - 62, x - 20, y - 96, x + 40, y - 96, x + 40, y - 10])
	MArtPixel.P(g, S[1], [x - 87, y - 13, x - 87, y - 57, x - 18, y - 59, x - 18, y - 92, x + 36, y - 92, x + 36, y - 13])
	MArtPixel.R(g, x - 87, y - 57, 70, 3, S[3])
	MArtPixel.R(g, x - 20, y - 98, 64, 7, S[2])
	MArtPixel.R(g, x - 6, y - 82, 28, 22, MArtPalette.PAL.ink)
	MArtPixel.P(g, S[1], [x - 74, y - 58, x - 77, y - 92, x - 82, y - 100, x - 54, y - 100, x - 60, y - 92, x - 62, y - 58])
	MArtPixel.P(g, MArtPalette.PAL.crimson[1], [x - 90, y - 12, x - 118, y - 2, x - 90, y - 2])
	for i in [-70, -44, -16, 16]:
		MArtPixel.D(g, x + i, y - 12, 13, MArtPalette.PAL.ink)
		MArtPixel.O(g, x + i, y - 12, 11, S[2], 0, MArtPixel.TAU_, 3)
		MArtPixel.D(g, x + i, y - 12, 3, S[3])
	MArtPixel.R(g, x - 72, y - 13, 90, 3, S[3])
	MArtPixel.D(g, x - 90, y - 44, 8, S[2])
	MArtPixel.D(g, x - 90, y - 44, 5, MArtPalette.PAL.violet[3])
	Decor.glow(x - 94, y - 44, 80, MArtPalette.PAL.violet[2])

# --- Pueblo ---
static func house(g = null, r = null, X = null, y = null, B = null, _p = null):
	var w = JS.at(_p, 0)
	var name = JS.at(_p, 1)
	if name == null:
		name = ""
	# fachada: X borde izquierdo, w casillas de ancho
	var x = X - MArtScenery.Q / 2.0
	var W0 = JS.num(w) * MArtScenery.Q
	var W = MArtPalette.PAL.wood
	var h = 7 * MArtScenery.Q
	var dark = [W[0], W[1], W[2]]
	Scenery.planks(g, r, x, y - h, W0, h, dark, 0)
	MArtPixel.P(g, W[1], [x - 10, y - h + 4, x - 6, y - h - 8, x + W0 + 6, y - h - 6, x + W0 + 10, y - h + 5])
	MArtPixel.R(g, x - 6, y - h - 8, W0 + 12, 1, W[4])
	var fw = W0 * 0.72
	Scenery.planks(g, r, x + (W0 - fw) / 2.0, y - h - 58, fw, 56, [W[1], W[2], W[3]], 0)
	MArtPixel.R(g, x + (W0 - fw) / 2.0 - 5, y - h - 62, fw + 10, 5, W[3])
	MArtPixel.R(g, x + (W0 - fw) / 2.0 - 5, y - h - 62, fw + 10, 1, W[5])
	if name:
		var s = Rotulos.dame(name, 28, MArtPalette.PAL.sand[4], { line = W[0], low = MArtPalette.PAL.sand[2] })
		g.drawImage(s, floori(x + W0 / 2.0 - s.width / 2.0 + 0.5), floori(y - h - 56 + 0.5))
	for i in range(0, ceili(JS.num(w) - 1), 3):
		if abs(i * MArtScenery.Q + 60 - W0 / 2.0) > 62:
			Scenery.window(g, r, x + i * MArtScenery.Q + 26, y - 5 * MArtScenery.Q, 38, 48, r.call() < 0.65)
	var dx = x + W0 / 2.0
	MArtPixel.R(g, dx - 30, y - 88, 60, 88, W[2])
	MArtPixel.R(g, dx - 26, y - 84, 52, 84, MArtPalette.PAL.ink)
	for j in 84:
		for i2 in 52:
			if j / 84.0 * 8 > JS.at(MArtScenery.BAYER, (j & 3) * 4 + (i2 & 3)):
				MArtPixel.R(g, dx - 26 + i2, y - 84 + j, 1, 1, MArtPalette.PAL.ember[0])
	for s2 in [-25, 2]:
		MArtPixel.R(g, dx + s2, y - 58, 23, 36, W[1])
		for i3 in range(3, 34, 5):
			MArtPixel.R(g, dx + s2 + 2, y - 58 + i3, 19, 3, W[3])
	MArtPixel.R(g, x - 14, y - 4 * MArtScenery.Q + 26, W0 + 28, 7, W[2])
	MArtPixel.R(g, x - 14, y - 4 * MArtScenery.Q + 26, W0 + 28, 1, W[5])
	for i4 in range(0, floori(JS.num(w)) + 1, 4):
		MArtPixel.R(g, x + i4 * MArtScenery.Q - 3, y - 4 * MArtScenery.Q + 32, 7, 4 * MArtScenery.Q - 32, W[1])
		MArtPixel.R(g, x + i4 * MArtScenery.Q - 3, y - 4 * MArtScenery.Q + 32, 1, 4 * MArtScenery.Q - 32, W[3])
	Decor.lamp(x + W0 * 0.2, y - 74, 110, MArtPalette.PAL.ember[1], "lantern")
	Decor.lamp(x + W0 * 0.8, y - 74, 110, MArtPalette.PAL.ember[1], "lantern")
	if r.call() < 0.8:
		Scenery.poster(g, r, dx + 44, y - 66)

static func well(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	for i in [-22, 18]:
		MArtPixel.R(g, x + i, y - 66, 5, 48, W[2])
	MArtPixel.P(g, W[3], [x - 34, y - 62, x, y - 82, x + 34, y - 62])
	MArtPixel.R(g, x - 20, y - 50, 40, 4, W[1])
	MArtPixel.L(g, x, y - 48, x, y - 26, 1, MArtPalette.PAL.sand[3])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 28, y, x - 30, y - 24, x + 30, y - 24, x + 28, y])
	for j in 3:
		for i2 in 5:
			MArtPixel.R(g, x - 27 + i2 * 11 + j % 2 * 4 - 2, y - 22 + j * 7, 9, 6, JS.at(S, 1 + (i2 + j) % 2))
	MArtPixel.R(g, x - 30, y - 25, 60, 3, S[3])

static func tower(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	for s in [-1, 1]:
		MArtPixel.L(g, x + s * 34, y, x + s * 22, y - 130, 6, MArtPalette.PAL.ink)
		MArtPixel.L(g, x + s * 34, y, x + s * 22, y - 130, 4, W[2])
	for i in 4:
		MArtPixel.L(g, x - 32 + i * 3, y - i * 32, x + 28 - i * 3, y - 32 - i * 32, 2, W[1])
		MArtPixel.L(g, x + 32 - i * 3, y - i * 32, x - 28 + i * 3, y - 32 - i * 32, 2, W[1])
	Scenery.planks(g, r, x - 32, y - 188, 64, 60, [W[1], W[2], W[3]], 0)
	for h in [-180, -138]:
		MArtPixel.R(g, x - 33, y + h, 66, 3, MArtPalette.PAL.steel[2])
	MArtPixel.P(g, W[2], [x - 38, y - 188, x, y - 212, x + 38, y - 188])
	MArtPixel.L(g, x - 38, y - 188, x, y - 212, 1, W[4])

static func tent(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var c = [MArtPalette.PAL.bone[0], MArtPalette.PAL.bone[1], MArtPalette.PAL.bone[2]] if r.call() < 0.5 else ["#33251c", "#5a4026", "#8a6438"]
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 58, y, x - 3, y - 72, x + 5, y - 72, x + 58, y])
	MArtPixel.P(g, c[0], [x - 54, y, x - 1, y - 68, x + 2, y - 68, x + 10, y])
	MArtPixel.P(g, c[1], [x + 2, y - 68, x + 54, y, x + 10, y])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 4, y - 50, x + 9, y, x - 18, y])
	MArtPixel.P(g, c[2], [x + 2, y - 66, x + 30, y - 27, x + 24, y - 26])
	for s in [-1, 1]:
		MArtPixel.L(g, x + s * 40, y - 24, x + s * 70, y - 1, 1, MArtPalette.PAL.sand[2])
	MArtPixel.L(g, x, y - 80, x + 1, y - 66, 3, MArtPalette.PAL.wood[3])
	MArtPixel.R(g, x - 40, y - 18, 9, 8, c[2])

static func coach(g = null, r = null, x = null, y = null, B = null, _p = null):
	if _p == null:
		_p = []
	var tilt = JS.at(_p, 0)
	if tilt == null:
		tilt = 0
	# vagón de pasajeros; tilt inclina los descarrilados (décimas de radián)
	var W = MArtPalette.PAL.wood
	var C = MArtPalette.PAL.crimson
	var k = JS.num(tilt) / 10.0
	var q = func(...p: Array): return MArtPixel.spin(p, k, x, y)
	var E = MArtPalette.PAL.ember
	MArtPixel.P(g, MArtPalette.PAL.ink, q.call(-108, -18, -108, -84, -100, -96, 100, -96, 108, -84, 108, -18))
	MArtPixel.P(g, C[1], q.call(-105, -20, -105, -78, 105, -78, 105, -20))
	MArtPixel.P(g, W[1], q.call(-110, -80, -98, -93, 98, -93, 110, -80))
	MArtPixel.P(g, W[3], q.call(-98, -93, 98, -93, 101, -90, -101, -90))
	MArtPixel.P(g, W[2], q.call(-105, -26, 105, -26, 105, -18, -105, -18))
	MArtPixel.P(g, MArtPalette.PAL.sand[2], q.call(-105, -44, 105, -44, 105, -42, -105, -42))
	MArtPixel.P(g, MArtPalette.PAL.sand[1], q.call(-105, -76, 105, -76, 105, -75, -105, -75))
	for i in 6:
		var u = -92 + i * 33
		var on = r.call() < (0.25 if tilt else 0.8)
		if not tilt and abs(u + 11) < 24:
			continue
		MArtPixel.P(g, MArtPalette.PAL.ink, q.call(u, -71, u + 20, -71, u + 20, -48, u, -48))
		MArtPixel.P(g, E[1] if on else MArtPalette.PAL.steel[1], q.call(u + 2, -69, u + 18, -69, u + 18, -50, u + 2, -50))
		MArtPixel.P(g, E[2] if on else MArtPalette.PAL.steel[2], q.call(u + 2, -69, u + 9, -69, u + 9, -60, u + 2, -60))
		if on and not tilt:
			var _d = q.call(u + 10, -58)
			var a = JS.at(_d, 0)
			var b = JS.at(_d, 1)
			Decor.glow(a, b, 46, E[1])
	for i2 in [-78, -52, 52, 78]:
		var _d2 = q.call(i2, -13)
		var a2 = JS.at(_d2, 0)
		var b2 = JS.at(_d2, 1)
		MArtPixel.D(g, a2, b2, 13, MArtPalette.PAL.ink)
		MArtPixel.O(g, a2, b2, 11, MArtPalette.PAL.steel[2], 0, MArtPixel.TAU_, 3)
		MArtPixel.D(g, a2, b2, 3, MArtPalette.PAL.steel[3])

static func wagon(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	var B = MArtPalette.PAL.bone
	for i in 4:
		MArtPixel.O(g, x - 34 + i * 22, y - 40, 26, B[0], 3.3, 6.1, 2)
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 58, y - 36, x - 50, y - 72, x - 20, y - 82, x + 24, y - 80, x + 50, y - 68, x + 56, y - 36])
	MArtPixel.P(g, B[1], [x - 55, y - 37, x - 47, y - 69, x - 20, y - 78, x + 22, y - 76, x + 14, y - 37])
	MArtPixel.P(g, B[2], [x + 6, y - 77, x + 24, y - 76, x + 47, y - 65, x + 52, y - 37, x + 20, y - 37])
	for i2 in [-30, -6, 18]:
		MArtPixel.L(g, x + i2, y - 76, x + i2 - 4, y - 38, 1, B[0])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 40, y - 60, x - 26, y - 63, x - 32, y - 44])
	MArtPixel.R(g, x - 56, y - 37, 112, 15, W[2])
	MArtPixel.R(g, x - 56, y - 37, 112, 1, W[4])
	for i3 in [-34, 34]:
		MArtPixel.O(g, x + i3, y - 15, 15, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 5)
		MArtPixel.O(g, x + i3, y - 15, 14, W[3], 0, MArtPixel.TAU_, 3)
		for k in 4:
			MArtPixel.L(g, x + i3 - cos(k * 0.785) * 13, y - 15 - sin(k * 0.785) * 13, x + i3 + cos(k * 0.785) * 13, y - 15 + sin(k * 0.785) * 13, 2, W[2])

static func post(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.L(g, x, y, x + 2, y - 60, 6, W[2])
	MArtPixel.L(g, x - 2, y, x, y - 60, 1, W[4])
	for _d in [[1, -56, 0.1], [-1, -42, -0.08]]:
		var d = _d[0]
		var h = _d[1]
		var t = _d[2]
		MArtPixel.P(g, W[3], MArtPixel.spin([-4, -6, 30 * d, -6, 38 * d, 0, 30 * d, 6, -4, 6], t, x, y + h))

static func fence(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var st = B.get("back") == "consagrada"
	var c = "#2b3339" if st else MArtPalette.PAL.wood[2]
	var h = "#7e8a86" if st else MArtPalette.PAL.wood[4]
	for i in range(-58, 60, 13):
		var k = 22 + r.call() * 9
		MArtPixel.R(g, x + i, y - k, 3 if st else 5, k, c)
		MArtPixel.R(g, x + i, y - k, 1, k, h)
		if st:
			MArtPixel.P(g, h, [x + i - 2, y - k, x + i + 1, y - k - 6, x + i + 5, y - k])
	for j in [-18, -8]:
		MArtPixel.R(g, x - 60, y + j, 118, 3, c)

static func poster(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	MArtPixel.L(g, x - 9, y, x - 9, y - 58, 4, MArtPalette.PAL.wood[2])
	MArtPixel.L(g, x + 10, y, x + 10, y - 58, 4, MArtPalette.PAL.wood[2])
	Scenery.poster(g, r, x - 10, y - 54)

static func banner(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	MArtPixel.L(g, x, y, x, y - 92, 4, MArtPalette.PAL.wood[2])
	MArtPixel.L(g, x - 1, y, x - 1, y - 92, 1, MArtPalette.PAL.wood[4])
	var c = MArtPalette.PAL.crimson[2] if B.get("back") == "consagrada" else MArtPalette.PAL.crimson[1]
	Decor.cuelga("bandera", x, y - 89, { c = c })

static func bar(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	Scenery.planks(g, r, x - 90, y - 32, 210, 32, [W[1], W[2], W[3]], 0)
	MArtPixel.R(g, x - 96, y - 37, 222, 6, W[3])
	MArtPixel.R(g, x - 96, y - 37, 222, 1, W[5])
	MArtPixel.R(g, x - 88, y - 6, 206, 2, MArtPalette.PAL.sand[2])
	for j in [-86, -112]:
		MArtPixel.R(g, x - 70, y + j, 170, 4, W[2])
		for i in 15:
			var a = x - 66 + i * 11
			var h = 11 + r.call() * 8
			var c = JS.at([MArtPalette.PAL.ember[1], "#3f4a28", MArtPalette.PAL.crimson[2], MArtPalette.PAL.sand[2]], int(r.call() * 4))
			MArtPixel.R(g, a, y + j - h, 6, h, c)
			MArtPixel.R(g, a + 2, y + j - h - 4, 2, 4, c)
			MArtPixel.R(g, a + 1, y + j - h + 1, 1, h - 3, MArtPalette.PAL.bone[3])
	for i2 in [-60, 20, 60]:
		MArtPixel.R(g, x + i2, y - 45, 6, 8, MArtPalette.PAL.bone[2])

static func table(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.R(g, x - 26, y - 25, 52, 5, W[3])
	MArtPixel.R(g, x - 26, y - 25, 52, 1, W[5])
	MArtPixel.R(g, x - 3, y - 20, 6, 20, W[2])
	MArtPixel.R(g, x - 12, y - 3, 24, 3, W[2])
	MArtPixel.R(g, x - 14, y - 34, 6, 9, MArtPalette.PAL.ember[1])
	MArtPixel.R(g, x + 6, y - 31, 5, 6, MArtPalette.PAL.bone[2])
	for i in 4:
		MArtPixel.R(g, x - 4 + i * 3, y - 27, 3, 2, MArtPalette.PAL.bone[4] if i % 2 else MArtPalette.PAL.crimson[2])

static func piano(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	MArtPixel.R(g, x + 6, y - 58, 54, 58, MArtPalette.PAL.ink)
	MArtPixel.R(g, x + 8, y - 56, 50, 54, W[1])
	MArtPixel.R(g, x + 8, y - 56, 50, 3, W[3])
	MArtPixel.R(g, x + 4, y - 32, 56, 6, W[3])
	for i in 17:
		MArtPixel.R(g, x + 7 + i * 3, y - 32, 2, 3, MArtPalette.PAL.ink if i % 3 == 1 else MArtPalette.PAL.bone[4])
	MArtPixel.R(g, x + 20, y - 48, 26, 12, MArtPalette.PAL.bone[2])
	MArtPixel.R(g, x - 16, y - 16, 20, 4, W[2])
	MArtPixel.R(g, x - 8, y - 12, 4, 12, W[2])

static func stairs(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	for i in 9:
		MArtPixel.R(g, x - 30 + i * 13, y - 12 - i * 11, 18, 5, W[3])
		MArtPixel.R(g, x - 30 + i * 13, y - 12 - i * 11, 18, 1, W[5])
	MArtPixel.L(g, x - 30, y - 2, x + 84, y - 98, 5, W[1])

static func rack(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.steel
	MArtPixel.R(g, x - 50, y - 62, 100, 54, W[1])
	for j in [-56, -36]:
		MArtPixel.R(g, x - 50, y + j, 100, 4, W[3])
	for i in 6:
		var a = x - 42 + i * 16
		MArtPixel.limb(g, W[3], a, y - 14, 7, a, y - 32, 4)
		MArtPixel.R(g, a - 1, y - 58, 3, 30, S[2])
		MArtPixel.R(g, a - 1, y - 58, 1, 30, S[4])

static func window(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	Scenery.window(g, r, x - 20, y, 40, 52, true)
	Decor.lamp(x, y + 40, 90, MArtPalette.PAL.ember[0])

# --- Sagrado ---
static func arch(g = null, r = null, x = null, y = null, B = null, _x2 = null):
	var S = (["#1b2126", "#38444a", "#7e8a86"] if B.get("back") == "consagrada" else [MArtPalette.PAL.wood[1], MArtPalette.PAL.wood[2], MArtPalette.PAL.wood[4]]) if B.get("sky") else ["#10151a", "#2f3a3f", "#6c7a77"] if B.get("back") == "cripta" else [MArtPalette.PAL.wood[1], MArtPalette.PAL.wood[2], MArtPalette.PAL.wood[4]]
	for s in [-1, 1]:
		MArtPixel.R(g, x + s * 44 - 9, y - 110, 18, 110, MArtPalette.PAL.ink)
		MArtPixel.R(g, x + s * 44 - 7, y - 110, 14, 110, S[1])
		MArtPixel.R(g, x + s * 44 - 7, y - 110, 2, 110, S[2])
		for i in 5:
			MArtPixel.R(g, x + s * 44 - 7, y - 20 - i * 21, 14, 1, S[0])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 62, y - 108, x - 54, y - 126, x, y - 150, x + 54, y - 126, x + 62, y - 108])
	MArtPixel.P(g, S[1], [x - 57, y - 110, x - 51, y - 123, x, y - 146, x + 51, y - 123, x + 57, y - 110])
	MArtPixel.L(g, x - 51, y - 124, x, y - 146, 1, S[2])
	PIECES.skull(g, x, y - 124)

static func arcade(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = ["#0e1316", "#2a353a", "#4d5b5e", "#8b9790"]
	for i in 4:
		var a = x + i * 92
		MArtPixel.R(g, a - 9, y - 96, 18, 96, S[1])
		MArtPixel.R(g, a - 9, y - 96, 3, 96, S[2])
		MArtPixel.R(g, a - 13, y - 8, 26, 8, S[2])
		MArtPixel.R(g, a - 13, y - 100, 26, 7, S[2])
		if i < 3:
			for k in 24:
				var u = k / 23.0
				var q = sin(u * PI)
				MArtPixel.R(g, a + 9 + u * 74 - 2, y - 128, 5, 30 - pow(q, 0.5) * 22, S[1])
				MArtPixel.R(g, a + 9 + u * 74 - 2, y - 99 - pow(q, 0.5) * 22, 4, 2, S[2])
	MArtPixel.R(g, x - 14, y - 134, 304, 9, S[2])
	MArtPixel.R(g, x - 14, y - 134, 304, 2, S[3])

static func column(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = ["#0e1316", "#27333a", "#46555a", "#8b9790"]
	var top = 0
	MArtPixel.R(g, x - 15, top, 30, y, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 13, top, 26, y, S[1])
	MArtPixel.R(g, x - 13, top, 3, y, S[3])
	MArtPixel.R(g, x - 5, top, 5, y, S[2])
	MArtPixel.R(g, x + 4, top, 3, y, S[0])
	for h in [y - 12, y - 6]:
		MArtPixel.R(g, x - 19 - (4 if h > y - 9 else 0), h, 38 + (8 if h > y - 9 else 0), 6, S[2])
	for i in range(60, ceili(y), 74):
		MArtPixel.R(g, x - 15, i, 30, 3, S[0])

static func statue(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = ["#161c20", "#313d42", "#566469", "#96a098"]
	MArtPixel.R(g, x - 20, y - 16, 40, 16, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 18, y - 14, 36, 13, S[1])
	MArtPixel.R(g, x - 18, y - 14, 36, 2, S[3])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 15, y - 15, x - 13, y - 62, x - 7, y - 74, x + 7, y - 74, x + 13, y - 62, x + 15, y - 15])
	MArtPixel.P(g, S[1], [x - 13, y - 16, x - 11, y - 60, x - 5, y - 66, x + 6, y - 66, x + 11, y - 60, x + 13, y - 16])
	MArtPixel.P(g, S[2], [x + 1, y - 66, x + 6, y - 66, x + 11, y - 60, x + 13, y - 16, x + 4, y - 16])
	MArtPixel.D(g, x, y - 73, 8, S[2])
	MArtPixel.P(g, S[1], [x - 10, y - 62, x - 9, y - 80, x, y - 87, x + 9, y - 80, x + 10, y - 62, x + 5, y - 66, x + 4, y - 77, x - 5, y - 77, x - 5, y - 66])
	MArtPixel.R(g, x - 4, y - 77, 8, 9, MArtPalette.PAL.ink)
	MArtPixel.P(g, S[3], [x - 4, y - 38, x, y - 50, x + 5, y - 38])
	for i in [-7, 0, 7]:
		MArtPixel.L(g, x + i, y - 34, x + i * 1.3, y - 17, 1, S[0])

static func angel(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = ["#1b2328", "#3d4b50", "#6b7b7b", "#aeb5a6"]
	for s in [-1, 1]:
		MArtPixel.P(g, MArtPalette.PAL.ink, [x + s * 6, y - 70, x + s * 40, y - 116, x + s * 48, y - 84, x + s * 38, y - 48, x + s * 16, y - 38])
		MArtPixel.P(g, S[1], [x + s * 7, y - 68, x + s * 38, y - 110, x + s * 45, y - 84, x + s * 36, y - 51, x + s * 16, y - 42])
		for i in 4:
			MArtPixel.L(g, x + s * (12 + i * 5), y - 62 - i * 9, x + s * (20 + i * 7), y - 46 - i * 3, 1, S[2])
	PIECES.statue(g, r, x, y)

static func altar(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = ["#1b2328", "#3d4b50", "#6b7b7b", "#aeb5a6"]
	MArtPixel.R(g, x - 44, y - 30, 88, 30, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 41, y - 26, 82, 26, S[1])
	for i in range(-34, 34, 17):
		MArtPixel.R(g, x + i, y - 22, 12, 18, S[0])
		MArtPixel.R(g, x + i + 5, y - 20, 2, 13, S[2])
		MArtPixel.R(g, x + i + 2, y - 16, 8, 2, S[2])
	MArtPixel.R(g, x - 48, y - 33, 96, 7, S[2])
	MArtPixel.R(g, x - 48, y - 33, 96, 1, S[3])
	MArtPixel.P(g, MArtPalette.PAL.crimson[1], [x - 16, y - 33, x + 16, y - 33, x + 14, y - 12, x, y - 6, x - 14, y - 12])
	MArtPixel.R(g, x - 1, y - 74, 4, 40, MArtPalette.PAL.sand[2])
	MArtPixel.R(g, x - 11, y - 63, 24, 4, MArtPalette.PAL.sand[2])
	for i2 in [-36, -26, 26, 36]:
		MArtPixel.R(g, x + i2, y - 45, 4, 12, MArtPalette.PAL.bone[3])
		Decor.flames.append([x + i2 + 2, y - 45, i2])
	Decor.lamp(x, y - 48, 120, MArtPalette.PAL.ember[1])

static func pew(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = ["#1d1714", "#34291f", "#574630"]
	MArtPixel.R(g, x - 26, y - 14, 52, 4, W[2])
	MArtPixel.R(g, x - 26, y - 36, 5, 36, W[1])
	MArtPixel.R(g, x + 20, y - 14, 5, 14, W[1])
	MArtPixel.R(g, x - 26, y - 36, 7, 3, W[2])
	if r.call() < 0.4:
		MArtPixel.L(g, x - 4, y - 10, x + 22, y - 2, 4, W[1])

static func rose(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var S = ["#0c1013", "#36434a", "#6b7b7b"]
	MArtPixel.D(g, x, y, 50, MArtPalette.PAL.ink)
	MArtPixel.D(g, x, y, 47, S[1])
	MArtPixel.D(g, x, y, 42, S[0])
	var C = ["#7f1420", "#371b49", "#b8400f", "#28334a"]
	for k in 2:
		for i in 12:
			var a = i * MArtPixel.TAU_ / 12.0 + k * 0.26
			var d = 18 if k else 33
			MArtPixel.D(g, x + cos(a) * d, y + sin(a) * d, 4 if k else 7, JS.at(C, (i + k) % 4))
			MArtPixel.D(g, x + cos(a) * d + 1, y + sin(a) * d - 1, 2 if k else 4, JS.at(["#b71d2a", "#633079", "#ee7a22", "#57708f"], (i + k) % 4))
	MArtPixel.D(g, x, y, 9, MArtPalette.PAL.ember[1])
	MArtPixel.D(g, x, y, 5, MArtPalette.PAL.ember[3])
	MArtPixel.O(g, x, y, 25, S[1], 0, MArtPixel.TAU_, 2)
	MArtPixel.O(g, x, y, 44, S[2], 3.3, 6)
	Decor.lamp(x, y, 150, MArtPalette.PAL.crimson[2])

static func shelf(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	var W = ["#15100f", "#2b2019", "#4b3827", "#6f5434"]
	MArtPixel.R(g, x - 50, y - 110, 100, 110, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 47, y - 107, 94, 107, W[1])
	for j in 4:
		var b = y - 6 - j * 26
		var i = -44
		while i < 42:
			var w = int(4 + r.call() * 5)
			var h = 13 + r.call() * 9
			if r.call() < 0.88:
				MArtPixel.R(g, x + i, b - h, w - 1, h, JS.at([MArtPalette.PAL.crimson[1], MArtPalette.PAL.earth[3], "#28334a", "#3d4b3a", MArtPalette.PAL.bone[1]], int(r.call() * 5)))
				MArtPixel.R(g, x + i, b - h + 3, w - 1, 1, MArtPalette.PAL.sand[2])
			i += w
		MArtPixel.R(g, x - 47, b, 94, 4, W[2])
		MArtPixel.R(g, x - 47, b, 94, 1, W[3])

static func church(g = null, r = null, X = null, y = null, B = null, _p = null):
	var w = JS.at(_p, 0)
	var x = X - MArtScenery.Q / 2.0
	var W0 = JS.num(w) * MArtScenery.Q
	var S = ["#1b2126", "#2d383d", "#4a575a", "#7e8a86"]
	var h = 9 * MArtScenery.Q
	MArtPixel.R(g, x, y - h, W0, h, S[1])
	for j in range(0, h, 14):
		for i in range(0, ceili(W0), 30):
			if r.call() < 0.5:
				MArtPixel.R(g, x + i + fmod(j / 14.0, 2) * 12, y - h + j, 26, 1, S[0])
				if r.call() < 0.4:
					MArtPixel.R(g, x + i + fmod(j / 14.0, 2) * 12, y - h + j + 2, 22, 10, S[2] if r.call() < 0.5 else "#26303a")
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 20, y - h + 6, x + W0 / 2.0, y - h - 116, x + W0 + 20, y - h + 6])
	MArtPixel.P(g, S[0], [x - 14, y - h + 2, x + W0 / 2.0, y - h - 108, x + W0 + 14, y - h + 2])
	for i2 in range(1, 9):
		MArtPixel.L(g, x - 14 + i2 * W0 / 18.0, y - h + 2 - i2 * 12, x + W0 + 14 - i2 * W0 / 18.0, y - h + 2 - i2 * 12, 1, S[1])
	MArtPixel.L(g, x - 14, y - h + 1, x + W0 / 2.0, y - h - 108, 3, S[2])
	MArtPixel.R(g, x + W0 / 2.0 - 3, y - h - 154, 6, 48, S[2])
	MArtPixel.R(g, x + W0 / 2.0 - 16, y - h - 140, 32, 6, S[2])
	PIECES.rose(g, r, x + W0 / 2.0, y - h + 56)
	MArtPixel.P(g, MArtPalette.PAL.ink, [x + W0 / 2.0 - 34, y, x + W0 / 2.0 - 34, y - 72, x + W0 / 2.0, y - 104, x + W0 / 2.0 + 34, y - 72, x + W0 / 2.0 + 34, y])
	for i3 in [0.16, 0.84]:
		var a = x + W0 * i3
		MArtPixel.P(g, MArtPalette.PAL.ink, [a - 14, y - 52, a - 14, y - 110, a, y - 130, a + 14, y - 110, a + 14, y - 52])
		MArtPixel.P(g, MArtPalette.PAL.ember[0], [a - 10, y - 56, a - 10, y - 108, a, y - 122, a + 10, y - 108, a + 10, y - 56])
		MArtPixel.R(g, a - 1, y - 122, 2, 66, MArtPalette.PAL.ink)
		MArtPixel.R(g, a - 10, y - 88, 20, 2, MArtPalette.PAL.ink)
		Decor.lamp(a, y - 84, 90, MArtPalette.PAL.ember[1])

# campana ciega: los ojos tachados
static func bigbell(g = null, r = null, x = null, y = null, _x2 = null, _x3 = null):
	MArtPixel.L(g, x, 0, x, y, 6, MArtPalette.PAL.wood[2])
	var C = [MArtPalette.PAL.wood[1], MArtPalette.PAL.wood[2], MArtPalette.PAL.sand[1], MArtPalette.PAL.sand[2]]
	for i in 92:
		var q = 16 + i * 1.6 if i < 14 else 38 + (i - 14) * 0.22 + pow((i - 14) / 58.0, 3) * 9 if i < 72 else 60 + (i - 72) * 0.7
		MArtPixel.R(g, x - q - 2, y + i, q * 2 + 4, 1, MArtPalette.PAL.ink)
		MArtPixel.R(g, x - q, y + i, q * 2, 1, C[1])
		MArtPixel.R(g, x - q * 0.1, y + i, q, 1, C[2])
		MArtPixel.R(g, x + q * 0.55, y + i, 5, 1, C[3])
		if i == 20 or i == 70:
			MArtPixel.R(g, x - q, y + i, q * 2, 3, C[0])
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 20, y + 36, x + 20, y + 32, x + 20, y + 44, x - 20, y + 48])
	MArtPixel.D(g, x, y + 97, 9, MArtPalette.PAL.steel[2])

