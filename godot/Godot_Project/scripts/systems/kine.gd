class_name Kine
extends RefCounted
## CINEMÁTICAS. Láminas en silueta con texto debajo. Cada escena es una lista de planos: { d: segundos, txt, art(g, t, u) },
## donde t es el tiempo dentro del plano y u va de 0 a 1. Se avanza con clic o E, y Escape salta la escena entera.
# «Kine» en js/campaign/cine.js

static var skies = {}
static var NOCHE
static var ALBA
static var LATON
static var ROJO
static var TINTA
static var AZUL
# Bocanada de humo tramada: densa en el centro, deshilachada en el borde y con luz por arriba
static var puffs = {}


static func _arranca():
	NOCHE = ["#0b0c18", "#10132a", "#191d3c", "#262a4c", "#38395c", "#544c66"]
	ALBA = ["#1c1430", "#43233f", "#7c3a45", "#b85f45", "#e39a58", "#f7d695"]
	LATON = ["#1d1212", "#37261a", "#5a4027", "#7f5d35", "#a8824c", "#c9a665"]
	ROJO = ["#14070b", "#300b12", "#571119", "#86241d", "#b34a26", "#db8537"]
	TINTA = ["#070713", "#0d0e20", "#161733", "#212349", "#30326a", "#4d4a8c"]
	AZUL = ["#2a4a6a", "#3f6a8a", "#6a94a6", "#9dbcb8", "#d6d9bd", "#f4e6b8"]


static func sky(g = null, pal = null, x = 0):
	if x == null:
		x = 0
	var k = JS.une_txt(pal, ",")
	if not skies.get(k):
		var _d = MArtPixel.mkCanvas(MCampaignCine.CW2 + 60, MCampaignCine.CH2)
		var c = _d[0]
		var q = _d[1]
		var n = pal.size()
		var r = MArtPixel.seeded(4)
		for y in MCampaignCine.CH2:
			for i in range(MCampaignCine.CW2 + 60):
				var v = float(y) / MCampaignCine.CH2 * (n - 1) + sin(i * 0.013 + sin(y * 0.05) * 2) * 0.35 + JS.at(MArtScenery.BAYER, (y & 3) * 4 + (i & 3)) / 16.0 - 0.5
				q.fillStyle = JS.at(pal, MWorld.clamp(floori(v + 0.5), 0, n - 1))
				q.fillRect(i, y, 1, 1)
		skies[k] = c
	g.drawImage(skies.get(k), -30 + floori(x + 0.5), 0)

static func hills(g = null, y = null, amp = null, c = null, s = null, x = 0):
	if x == null:
		x = 0
	var p = [0, MCampaignCine.CH2]
	for i in 25:
		p.append_array([i * 20.5, y + sin((i * 20 + x) * 0.011 + s) * amp + sin((i * 20 + x) * 0.031 + s * 3) * amp * 0.45])
	p.append_array([MCampaignCine.CW2 + 12, MCampaignCine.CH2])
	MArtPixel.P(g, c, p)

static func stars(g = null, t = null, n = 60, h = 130):
	if n == null:
		n = 60
	if h == null:
		h = 130
	var r = MArtPixel.seeded(3)
	for i in n:
		var x = r.call() * MCampaignCine.CW2
		var y = r.call() * h
		var k = sin(t * 1.5 + i * 2)
		MArtPixel.R(g, x, y, 1, 1, "#dcd9e8" if k > 0.2 else "#7c7a9c")

static func moon(g = null, x = null, y = null, r = 15):
	if r == null:
		r = 15
	MArtPixel.D(g, x, y, r, "#cfcde0")
	MArtPixel.D(g, x + r * 0.35, y - r * 0.2, r * 0.85, "#0f1226")

static func sun(g = null, x = null, y = null, r = null, c = null, c2 = null):
	MArtPixel.star(g, c2, x, y, r * 1.1, r * 1.5, 22, 2)
	MArtPixel.D(g, x, y, r, c)

# Persona: h altura; o: hat, walk (fase), sit, kneel, arms ('up','out','gun','give','box'), coat, dress, c, skin
static func man(g = null, x = null, y = null, h = null, o = null):
	if o == null:
		o = {}
	var c = o.get("c") if o.get("c") else "#07050a"
	var k = h / 60.0
	var s = o.get("f") if JS.t(o.get("f")) else 1
	var X = func(a = null): return JS.mas(x, a * k * JS.num(s))
	var Y = func(a2 = null): return y - a2 * k
	var w = sin(o.get("walk", NAN)) * 9 if o.get("walk") != null else 0
	var top = 40 if o.get("sit") else 42 if o.get("kneel") else 60
	var lean = o.get("lean", 0)
	var hx = 0 + lean
	var sh = top - 13
	if o.get("dress"):
		MArtPixel.P(g, c, [X.call(-5), Y.call(top - 26), X.call(5), Y.call(top - 26), X.call(12 + w * 0.3), Y.call(0), X.call(-12 + w * 0.3), Y.call(0)])
	elif o.get("sit"):
		MArtPixel.limb(g, c, X.call(0), Y.call(18), 8 * k, X.call(12), Y.call(17), 7 * k)
		MArtPixel.limb(g, c, X.call(12), Y.call(17), 7 * k, X.call(12), Y.call(0), 5 * k)
	elif o.get("kneel"):
		MArtPixel.limb(g, c, X.call(0), Y.call(16), 8 * k, X.call(10), Y.call(12), 7 * k)
		MArtPixel.limb(g, c, X.call(10), Y.call(12), 6 * k, X.call(9), Y.call(0), 5 * k)
		MArtPixel.limb(g, c, X.call(-1), Y.call(14), 8 * k, X.call(-6), Y.call(1), 6 * k)
		MArtPixel.limb(g, c, X.call(-6), Y.call(2), 5 * k, X.call(-18), Y.call(2), 4 * k)
	else:
		MArtPixel.limb(g, c, X.call(-1), Y.call(top - 34), 8 * k, X.call(-4 - w), Y.call(1), 5 * k)
		MArtPixel.limb(g, c, X.call(2), Y.call(top - 34), 8 * k, X.call(4 + w), Y.call(1), 5 * k)
		MArtPixel.R(g, min(JS.num(X.call(-4 - w)), JS.num(X.call(1 - w))), Y.call(2), 6 * k, 2 * k, c)
	MArtPixel.P(g, c, [
		X.call(-8 + lean), Y.call(sh), X.call(8 + lean), Y.call(sh), X.call(7), Y.call(top - 38), X.call(11 if o.get("coat") else 6),
		Y.call(top - 50 if o.get("coat") else top - 40), X.call(-12 if o.get("coat") else -7), Y.call(top - 50 if o.get("coat") else top - 40),
	])
	MArtPixel.D(g, X.call(hx + 1), Y.call(top - 6), 5.4 * k, c)
	if o.get("hat"):
		MArtPixel.P(g, c, [X.call(hx - 14), Y.call(top - 1), X.call(hx + 15), Y.call(top - 1), X.call(hx + 11), Y.call(top - 4), X.call(hx - 11), Y.call(top - 4)])
		MArtPixel.P(g, c, [
			X.call(hx - 7), Y.call(top - 2), X.call(hx - 6), Y.call(top + 8), X.call(hx + 1), Y.call(top + 6), X.call(hx + 7), Y.call(top + 8), X.call(hx + 7),
			Y.call(top - 2),
		])
	if o.get("braid"):
		MArtPixel.limb(g, c, X.call(hx - 3), Y.call(top - 4), 4 * k, X.call(hx - 9), Y.call(top - 26), 2 * k)
	if o.get("bun"):
		MArtPixel.D(g, X.call(hx - 5), Y.call(top - 2), 3 * k, c)
	var _f_arm = func(ex = null, ey = null, hx2 = null, hy2 = null):
		MArtPixel.limb(g, c, X.call(5 + lean), Y.call(sh - 1), 5 * k, X.call(ex), Y.call(ey), 4 * k)
		MArtPixel.limb(g, c, X.call(ex), Y.call(ey), 4 * k, X.call(hx2), Y.call(hy2), 3 * k)
	var arm = _f_arm
	var a3 = o.get("arms")
	if a3 == "up":
		arm.call(12, sh + 6, 14, sh + 18)
		arm.call(-12, sh + 6, -14, sh + 18)
	elif a3 == "gun":
		arm.call(14, sh - 4, 24, sh - 2)
		MArtPixel.R(g, min(JS.num(X.call(24)), JS.num(X.call(34))), Y.call(sh), 10 * k, 2 * k, c)
	elif a3 == "give":
		arm.call(13, sh - 8, 22, sh - 6)
	elif a3 == "out":
		arm.call(14, sh - 1, 25, sh + 2)
		arm.call(-12, sh - 1, -24, sh + 2)
	elif a3 == "back":
		arm.call(-9, sh - 10, -4, sh - 18)
	else:
		arm.call(8 + w * 0.5, sh - 12, 9 + w, sh - 22)
		arm.call(-9 - w * 0.4, sh - 12, -8 - w * 0.8, sh - 22)
	if o.get("rope"):
		MArtPixel.L(g, X.call(hx), Y.call(top - 10), X.call(hx), o.get("rope"), 1, o.get("rc") if o.get("rc") else "#3b2a1c")

static func horse(g = null, x = null, y = null, k = null, t = null, c = "#07050a"):
	if c == null:
		c = "#07050a"
	var _f_q = func(...p: Array):
		for i in range(0, p.size(), 2):
			p[i] = x + p[i] * k
			JS.put(p, i + 1, y + JS.at(p, i + 1) * k)
		return p
	var q = _f_q
	MArtPixel.P(g, c, q.call(-22, -34, 14, -36, 20, -30, 18, -20, -20, -19, -25, -26))
	MArtPixel.P(g, c, q.call(12, -34, 24, -52, 30, -54, 40, -44, 37, -40, 28, -43, 21, -26))
	MArtPixel.P(g, c, q.call(24, -52, 26, -58, 29, -53))
	for i2 in 4:
		var ph = t * 9 + JS.at([0, 2.2, 3.6, 5.2], i2)
		var bx = JS.at([-19, -14, 11, 16], i2)
		var sw = sin(ph) * 11
		MArtPixel.limb(g, c, x + bx * k, y - 22 * k, 6 * k, x + (bx + sw * 0.5) * k, y - 11 * k, 4 * k)
		MArtPixel.limb(g, c, x + (bx + sw * 0.5) * k, y - 11 * k, 4 * k, x + (bx + sw) * k, y - max(0, cos(ph)) * 6 * k, 3 * k)
	MArtPixel.limb(g, c, x - 23 * k, y - 30 * k, 5 * k, x - (34 + sin(t * 8) * 3) * k, y - 14 * k, 2 * k)

static func rider(g = null, x = null, y = null, k = null, t = null, c = null, o = null):
	if o == null:
		o = {}
	var b = abs(sin(t * 9)) * 3 * k
	Kine.horse(g, x, y - b * 0.4, k, t, c)
	Kine.man(g, x - 2 * k, y - 30 * k - b, 46 * k, JS.une([{"hat": true, "sit": true, "coat": true, "c": c}, o]))

static func wagon(g = null, x = null, y = null, k = null, t = null, c = "#07050a"):
	if c == null:
		c = "#07050a"
	MArtPixel.P(g, c, [x - 40 * k, y - 16 * k, x + 34 * k, y - 16 * k, x + 38 * k, y - 28 * k, x - 44 * k, y - 28 * k])
	MArtPixel.P(g, c, [x - 42 * k, y - 27 * k, x - 44 * k, y - 58 * k, x - 20 * k, y - 66 * k, x + 16 * k, y - 62 * k, x + 20 * k, y - 27 * k])
	for _d in [[-26, 14], [24, 11]]:
		var w = _d[0]
		var r = _d[1]
		MArtPixel.O(g, x + w * k, y - r * k, r * k, c, 0, MArtPixel.TAU_, max(2, 3 * k))
		for i in 6:
			var a = t * 3 + i * MArtPixel.TAU_ / 6.0
			MArtPixel.L(g, x + w * k, y - r * k, x + w * k + cos(a) * r * k, y - r * k + sin(a) * r * k, 1, c)
	MArtPixel.L(g, x + 34 * k, y - 18 * k, x + 62 * k, y - 22 * k, 2, c)

static func gallows(g = null, x = null, y = null, w = null, n = null, drop = null, t = null, c = "#07050a"):
	if c == null:
		c = "#07050a"
	MArtPixel.R(g, x, y - 46, w, 5, c)
	for i in 7:
		MArtPixel.R(g, x + 4 + i * (w - 12) / 6.0, y - 46, 4, 50, c)
	MArtPixel.R(g, x + 2, y - 142, 5, 100, c)
	MArtPixel.R(g, x + w - 7, y - 142, 5, 100, c)
	MArtPixel.R(g, x - 4, y - 144, w + 8, 6, c)
	MArtPixel.L(g, x + 6, y - 122, x + 26, y - 140, 3, c)
	MArtPixel.L(g, x + w - 6, y - 122, x + w - 26, y - 140, 3, c)
	for i2 in n:
		var X = x + 26 + float(i2 * (w - 52)) / (n - 1)
		var d = min(20, drop * 200) if drop else 0
		var s = sin(t * 1.4 + i2) * 3 * min(1, drop) if drop else 0
		Kine.man(g, X + s, y - 46 + d, 58, { arms = "back", rope = y - 138, hat = false, c = c })

static func lamp(g = null, x = null, y = null, r = null, t = null, c = "#ffb93e"):
	if c == null:
		c = "#ffb93e"
	var f = r * (1 + sin(t * 9 + x) * 0.06)
	g.globalAlpha = 0.1
	MArtPixel.D(g, x, y, f * 2.2, c)
	g.globalAlpha = 0.18
	MArtPixel.D(g, x, y, f * 1.3, c)
	g.globalAlpha = 1
	MArtPixel.D(g, x, y, max(1.5, r * 0.12), "#fff0b4")

static func table(g = null, x = null, y = null, w = null, c = "#07050a"):
	if c == null:
		c = "#07050a"
	MArtPixel.R(g, x - w / 2.0, y - 26, w, 5, c)
	MArtPixel.R(g, x - w / 2.0 + 5, y - 22, 5, 22, c)
	MArtPixel.R(g, x + w / 2.0 - 10, y - 22, 5, 22, c)

static func house(g = null, x = null, y = null, k = null, c = null, roof = null, lit = null):
	MArtPixel.P(g, c, [x - 34 * k, y, x - 34 * k, y - 34 * k, x + 34 * k, y - 34 * k, x + 34 * k, y])
	MArtPixel.P(g, roof if roof else c, [x - 42 * k, y - 32 * k, x - 22 * k, y - 58 * k, x + 24 * k, y - 58 * k, x + 42 * k, y - 32 * k])
	MArtPixel.R(g, x + 12 * k, y - 68 * k, 8 * k, 14 * k, c)
	if lit:
		MArtPixel.R(g, x - 20 * k, y - 25 * k, 10 * k, 10 * k, lit)
		MArtPixel.R(g, x + 6 * k, y - 24 * k, 11 * k, 24 * k, "#1a0f0c")

static func puff(g = null, x = null, y = null, r = null, c = null, hi = null):
	r = max(4, floori(r / 4.0 + 0.5) * 4)
	var k = (c + hi) + JS.s(r)
	var q = puffs.get(k)
	if not q:
		var s = r * 2 + 8
		var _d = MArtPixel.mkCanvas(s, s)
		var cv = _d[0]
		var h = _d[1]
		for j in range(ceili(s)):
			for i in range(ceili(s)):
				var a = atan2(j - s / 2.0, i - s / 2.0)
				var d = JS.hypot(i - s / 2.0, j - s / 2.0) / (r * (0.86 + sin(a * 5 + r) * 0.07 + sin(a * 3 + 1) * 0.07))
				var n = JS.at(MArtScenery.BAYER, (j & 3) * 4 + (i & 3)) / 16.0
				if 1.25 - d * 1.05 > n:
					MArtPixel.R(h, i, j, 1, 1, hi if hi and (s / 2.0 - j) / r - d * 0.35 > n * 0.8 else c)
		puffs[k] = cv
		q = cv
	g.drawImage(q, floori(x - q.width / 2.0 + 0.5), floori(y - q.height / 2.0 + 0.5))

static func smoke(g = null, x = null, y = null, t = null, n = null, c = null, w = 40, hi = ""):
	if w == null:
		w = 40
	if hi == null:
		hi = ""
	for i in n:
		var u = fmod(t * 0.08 + float(i) / n, 1)
		g.globalAlpha = 0.9 * (1 - u * u * 0.8)
		Kine.puff(g, x + sin(u * 7 + i) * 8 + u * w, y - u * 150, 6 + u * 30, c, hi)
	g.globalAlpha = 1

static func mine(g = null, x = null, y = null, k = null, c = null):
	MArtPixel.R(g, x - 5 * k, y - 80 * k, 4 * k, 80 * k, c)
	MArtPixel.R(g, x + 20 * k, y - 80 * k, 4 * k, 80 * k, c)
	MArtPixel.L(g, x - 3 * k, y - 70 * k, x + 22 * k, y - 30 * k, 2, c)
	MArtPixel.L(g, x + 22 * k, y - 70 * k, x - 3 * k, y - 30 * k, 2, c)
	MArtPixel.O(g, x + 9 * k, y - 84 * k, 11 * k, c, 0, MArtPixel.TAU_, 3)
	MArtPixel.L(g, x + 20 * k, y - 82 * k, x + 58 * k, y, 3, c)
	MArtPixel.R(g, x + 48 * k, y - 26 * k, 54 * k, 26 * k, c)
	for u in [62, 80]:
		MArtPixel.R(g, x + u * k, y - 60 * k, 8 * k, 40 * k, c)

static func water(g = null, y = null, t = null, c = null, hi = null):
	MArtPixel.R(g, 0, y, MCampaignCine.CW2, MCampaignCine.CH2 - y, c)
	for i in 40:
		var Y = y + 3 + JS.mod(i * 37, MCampaignCine.CH2 - y - 4)
		var X = JS.mod(i * 97 + t * (10 + i % 5 * 5), MCampaignCine.CW2 + 60) - 30
		MArtPixel.R(g, X, Y, 14 + i % 4 * 9, 1, hi)

static func paper(g = null, x = null, y = null, w = null, h = null, lines = null, k = null, seed_ = 1):
	if seed_ == null:
		seed_ = 1
	MArtPixel.P(g, "#0a0608", [x - 2, y - 2, x + w + 3, y - 3, x + w + 3, y + h + 3, x - 3, y + h + 2])
	MArtPixel.R(g, x, y, w, h, "#dfcd9f")
	MArtPixel.R(g, x, y, w, 3, "#f2e4bb")
	var r = MArtPixel.seeded(seed_)
	for i in lines:
		var n = (0.6 + r.call() * 0.3) * (w - 24)
		var q = MWorld.clamp(k * lines - i, 0, 1) * n
		for j in range(0, ceili(q), 3):
			MArtPixel.R(g, x + 12 + j, y + 14 + i * 12 + sin(j * 0.7 + i) * 1.4, 2, 1 + (1 if r.call() < 0.4 else 0), "#33241c")

# Mano que firma: arrastra el trazo y mueve la pluma
static func sign_(g = null, x = null, y = null, u = null, c = "#33241c"):
	if c == null:
		c = "#33241c"
	var px = x
	var py = y
	var n = floori(u * 90)
	for i in range(n + 1):
		var a = i * 0.36
		var nx = x + i * 1.35 + sin(a) * 5
		var ny = y + sin(a * 1.7) * 8 - cos(a * 0.6) * 4
		if i:
			MArtPixel.L(g, px, py, nx, ny, 1, c)
		px = nx
		py = ny
	MArtPixel.L(g, px, py, px + 26, py - 40, 3, "#0a0608")
	MArtPixel.L(g, px, py, px + 26, py - 40, 1, "#8f8b8c")
	MArtPixel.P(g, "#0a0608", [px + 8, py - 8, px + 30, py - 26, px + 90, py + 6, px + 120, py + 60, px + 60, py + 66, px + 22, py + 16])
	MArtPixel.P(g, "#8a5233", [px + 12, py - 8, px + 29, py - 22, px + 72, py, px + 60, py + 26, px + 26, py + 12])
	MArtPixel.P(g, "#1c1a24", [px + 58, py - 2, px + 90, py + 8, px + 118, py + 60, px + 62, py + 64])

static func dark(g = null, a = null):
	g.globalAlpha = MWorld.clamp(a, 0, 1)
	MArtPixel.R(g, 0, 0, MCampaignCine.CW2, MCampaignCine.CH2, "#07040a")
	g.globalAlpha = 1

