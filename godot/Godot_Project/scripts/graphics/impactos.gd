class_name Impactos
extends RefCounted
## COMBATE VISUAL: qué deja cada bala según dónde pega, el tirón de cámara de cada arma y las estelas del forastero.
## Solo mira y dibuja: la puntería usa la cámara sin tirón, y ninguna regla, daño ni tiempo cambia aquí.
# «Impactos» en js/gfx/combate.js

# Mella dibujada en la capa de manchas del decorado; sobre tablas y roca rota, que se pintan aparte, va en una lista corta
static var live = []
static var seq = 0


static func _arranca():
	pass


# Por materia: [color de la mella, borde, partículas...], ángulo hacia fuera de la pared
static func hit(x = null, y = null, a = null, tile = null, k = 1):
	if k == null:
		k = 1
	var m = Materia.of(tile)
	Entorno.choca(x, y, tile)
	var M = Motas
	var E = MArtPalette.PAL.ember
	var out = Impactos.normal(x, y, a)
	var nx = cos(out)
	var ny = sin(out)
	var px = x + nx * 2
	var py = y + ny * 2
	var _f_F = func(kind = null, n = null, v = null, life = null, cols = null, s = null, sp = 0.75):
		if sp == null:
			sp = 0.75
		return M.fan(kind, n * k, px, py, out, sp, v, life, cols, s)
	var F = _f_F
	var K = Decor.biome.get("rock") if Decor.biome != null else MArtPalette.PAL.earth
	match m:
		"madera":
			F.call(0, 7, 190, 0.9, [MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4], MArtPalette.PAL.wood[5]], 2.6)
			F.call(2, 2, 40, 0.5, [MArtPalette.PAL.wood[2], MArtPalette.PAL.wood[3]], 3)
		"metal":
			F.call(1, 9, 300, 0.42, [E[3], E[4]], 2, 0.55)
			var r = 2 * out - a - PI
			M.fan(1, 3 * k, px, py, r, 0.12, 460, 0.3, [E[4]], 2.4)
			Luces.spark(px, py, 105, E[3], 0.9 * k, 0.09)
			if k >= 1 and MArtPixel.vr.call() < 0.5:
				Sonido.play("casing")
		"loza", "vidrio":
			F.call(3, 7, 210, 0.9, ["#c9dcd2", "#8fb0a8", "#e8f4ec"], 2.2)
			F.call(2, 2, 36, 0.4, ["#9fb4ac"], 2.4)
			Luces.spark(px, py, 60, "#d8f0e8", 0.35 * k, 0.07)
		"hueso":
			F.call(0, 5, 170, 0.8, [MArtPalette.PAL.bone[2], MArtPalette.PAL.bone[3]], 2.2)
			F.call(2, 4, 44, 0.6, [MArtPalette.PAL.bone[1], MArtPalette.PAL.bone[2]], 3.2)
		"piedra":
			F.call(0, 5, 200, 0.8, [K[3], K[4]], 2)
			F.call(2, 4, 50, 0.6, [K[3], K[4]], 3.4)
			F.call(1, 3, 240, 0.22, [E[3]], 1.4)
			Luces.spark(px, py, 60, E[3], 0.4 * k, 0.06)
		"ceniza":
			F.call(2, 6, 60, 0.8, [K[3], K[4]], 4)
			F.call(6, 6, 60, 1.6, [K[4], "#cfd0be"], 1.6, 1.3)
		_:
			F.call(2, 5, 58, 0.7, [K[3], K[4], MArtPalette.PAL.sand[2]], 4)
			F.call(0, 4, 150, 0.7, [K[2], K[3]], 1.8)
			# tierra: terrones
			F.call(4, 4, 170, 0.8, [K[2], K[3]], 1.6)
	if tile == MWorld.SEAL:
		F.call(1, 3, 120, 0.5, [MArtPalette.PAL.crimson[4]], 1.6)
		Luces.spark(px, py, 90, MArtPalette.PAL.crimson[4], 0.6, 0.25)
	Impactos.mark(x, y, a, out, m, tile, min(1.5, k))

# Hacia dónde mira la superficie: se prueba el aire de los cuatro lados
static func normal(x = null, y = null, a = null):
	var best = a + PI
	var bk = -2
	for q in [0, PI / 2.0, PI, -PI / 2.0]:
		if Mundo.solidPx(x + cos(q) * 6, y + sin(q) * 6):
			continue
		var k = -cos(q - a)
		if k > bk:
			bk = k
			best = q
	return best

static func mark(x = null, y = null, a = null, out = null, m = null, tile = null, k = null):
	if not MArtPalette.ART.stains:
		return
	var X = floori(x * MArtPixel.A - cos(out) * 5 + 0.5)
	var Y = floori(y * MArtPixel.A - sin(out) * 5 + 0.5)
	var _t = seq
	Impactos.seq += 1
	var s = _t % 6
	if tile == MWorld.PLANKS or tile == MWorld.CRACK or tile == MWorld.SEAL:
		if live.size() > 30:
			live.pop_front()
		live.append([X, Y, m, s, k, floori(float(x) / MWorld.T), floori(float(y) / MWorld.T), tile])
		return
	var S = Scenery.stain
	if JS.t(S):
		Impactos.dent(JS.g(S, 1), X, Y, m, s, k)

static func dent(g = null, x = null, y = null, m = null, s = null, k = null):
	var K = Decor.biome.get("rock") if Decor.biome != null else MArtPalette.PAL.earth
	var I = MArtPalette.PAL.ink
	var r = 3 if JS.gt(k, 1.2) else 2
	var _f_ray = func(n = null, l = null, c = null, o = 0):
		if o == null:
			o = 0
		for i in n:
			var a = JS.mas(JS.mas(o, float(i) / n * MArtPixel.TAU_), fmod(JS.num(s) * 1.7 + i * 2.3, 0.7))
			var q = l * (0.6 + fmod(i * 0.37 + JS.num(s) * 0.21, 0.6))
			MArtPixel.L(g, JS.mas(x, cos(JS.num(a)) * r), JS.mas(y, sin(JS.num(a)) * r), JS.mas(x, cos(JS.num(a)) * q), JS.mas(y, sin(JS.num(a)) * q), 1, c)
	var ray = _f_ray
	if JS.eq(m, "madera"):
		for i2 in range(-2, 3):
			MArtPixel.L(g, JS.num(x) - 4 - JS.mod(JS.num(JS.mas(i2 * 3, s)), 5), JS.mas(y, i2), JS.mas(JS.mas(x, 4), JS.mod(JS.num(JS.mas(i2 * 5, s)), 6)), JS.mas(y, i2), 1, MArtPalette.PAL.wood[5] if i2 & 1 else MArtPalette.PAL.wood[1])
		MArtPixel.D(g, x, y, r, I)
		MArtPixel.R(g, JS.num(x) - r, JS.num(y) - r, 2, 1, MArtPalette.PAL.wood[5])
	elif JS.eq(m, "metal"):
		MArtPixel.O(g, x, y, r + 2, MArtPalette.PAL.steel[3], 3.4, 5.6)
		MArtPixel.D(g, x, y, r, MArtPalette.PAL.steel[1])
		MArtPixel.R(g, JS.num(x) - 1, JS.num(y) - 1, 2, 2, I)
		MArtPixel.R(g, JS.mas(x, 1), JS.mas(y, r), 2, 1, MArtPalette.PAL.steel[4])
		if JS.lt(s, 3):
			MArtPixel.L(g, JS.mas(x, 3), JS.num(y) - 2, JS.mas(JS.mas(x, 8), s), JS.num(y) - 4 - JS.num(s), 1, MArtPalette.PAL.steel[3])
	elif JS.eq(m, "loza") or JS.eq(m, "vidrio"):
		ray.call(6, 9 * JS.num(k), "#c9dcd2", s)
		MArtPixel.O(g, x, y, r + 2, "#8fb0a8")
		MArtPixel.D(g, x, y, r - 1, I)
	elif JS.eq(m, "tierra") or JS.eq(m, "ceniza"):
		MArtPixel.D(g, x, y, r + 1, K[0])
		MArtPixel.D(g, x, JS.mas(y, 1), r - 1, I)
		for i3 in 4:
			MArtPixel.R(g, JS.num(x) - 5 + JS.mod(i3 * 7 + JS.num(s) * 3, 11), JS.mas(JS.mas(y, 3), i3 % 2), 1, 1, K[4])
	else:
		var c2 = MArtPalette.PAL.bone if JS.eq(m, "hueso") else K
		MArtPixel.P(g, JS.at(c2, 1 if JS.eq(m, "hueso") else 2), [
			JS.num(x) - r - 2, y, JS.num(x) - 1, JS.num(y) - r - 2, JS.mas(JS.mas(x, r), 2), JS.num(y) - 1, JS.mas(x, r), JS.mas(JS.mas(y, r), 1), JS.num(x) - 2,
			JS.mas(JS.mas(y, r), 1),
		])
		MArtPixel.D(g, x, y, r - 1, I)
		ray.call(4, 7 * JS.num(k), I, s)
		MArtPixel.L(g, JS.num(x) - r - 1, JS.num(y) - 1, JS.num(x) - 1, JS.num(y) - r - 2, 1, c2[4] if c2[4] else c2[3])

static func draw(g = null, inside = null):
	var n = 0
	for q in live:
		if not JS.eq(Mundo.at(JS.at(q, 5), JS.at(q, 6)), JS.at(q, 7)):
			continue
		var _t = n
		n += 1
		var _k = _t
		JS.put(live, _k, q)
		if inside.call(JS.at(q, 0), JS.at(q, 1), 12):
			Impactos.dent(g, JS.at(q, 0), JS.at(q, 1), JS.at(q, 2), JS.at(q, 3), JS.at(q, 4))
	live.resize(n)

# Una bala que cruza el agua o el metal fundido
static func splash(x0 = null, y0 = null, x1 = null, y1 = null):
	for q in Materia.pools:
		var Y = float(JS.g(q, "y")) / MArtPixel.A
		if (y0 - Y) * (y1 - Y) >= 0:
			continue
		var u = (Y - y0) / (y1 - y0)
		var x = x0 + (x1 - x0) * u
		if JS.lt(x * MArtPixel.A, JS.g(q, "x0")) or JS.gt(x * MArtPixel.A, JS.g(q, "x1")):
			continue
		Impactos.drops(x, Y, 1)
		return

static func drops(x = null, y = null, k = null):
	var hot = Materia.hot
	var C = [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[3]] if hot else [MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[3], MArtPalette.PAL.violet[4]]
	Motas.fan(1 if hot else 4, 10 * k, x, y - 2, -PI / 2.0, 0.5, 260 * sqrt(k), 0.9, C, 2.4)
	Luces.spark(x, y - 4, 90, MArtPalette.PAL.ember[2] if hot else MArtPalette.PAL.violet[3], 0.5, 0.2)

static func explosion(x = null, y = null, r = null):
	var E = MArtPalette.PAL.ember
	var W = MArtPalette.PAL.wood
	Motas.blow(x, y, r * 2.2, 260)
	Motas.fan(1, 26, x, y, -PI / 2.0, 2.6, 420, 0.8, [E[2], E[3]], 2.6)
	Motas.fan(5, 9, x, y - 4, -PI / 2.0, 1.4, 70, 1.9, [MArtPalette.PAL.earth[1], MArtPalette.PAL.earth[2], MArtPalette.PAL.night], 7)
	Motas.fan(6, 14, x, y, -PI / 2.0, 2, 130, 2.6, [MArtPalette.PAL.earth[4], MArtPalette.PAL.bone[1]], 1.6)
	Luces.spark(x, y, r * MArtPixel.A * 4.6, E[3], 1.3, 0.2, 1)
	Luces.spark(x, y, r * MArtPixel.A * 3, E[1], 1.1, 0.8, 0.7)
	Composicion.shock(x, y, 1)
	Composicion.gust(x, y, r * 2.4)
	Ambiente.gust(x, y, r * 3, 1)
	Destrozos.blast(x, y, r)
	Perfiles.pulse(0.55)
	# la onda agujerea las paredes de alrededor
	for i in 7:
		var a = i / 7.0 * MArtPixel.TAU_ + 0.3
		var q = Mundo.ray(x, y, cos(a), sin(a), r)
		if q.get("tile") != null:
			Impactos.mark(q.get("x"), q.get("y"), a, Impactos.normal(q.get("x"), q.get("y"), a), Materia.of(q.get("tile")), q.get("tile"), 1.5)

# Donde cae un rayo
static func quemado(x = null, y = null):
	if MArtPalette.ART.stains and JS.t(Scenery.stain):
		var g = JS.g(Scenery.stain, 1)
		var X = floori(x * MArtPixel.A + 0.5)
		var Y = floori(y * MArtPixel.A + 0.5)
		for i in 9:
			MArtPixel.L(g, X, Y, X + MArtPixel.vrnd(-26, 26), Y + MArtPixel.vrnd(0, 9), 2 if i < 4 else 1, MArtPalette.PAL.ink)
		MArtPixel.D(g, X, Y + 1, 5, "#0a0709")

static func clear():
	Impactos.live = []

