class_name Ambiente
extends RefCounted
## AMBIENTE VIVO. Viento, matojos y raíces que se mecen y se apartan al pasar, bichos que huyen de los tiros, humo, ceniza y un primer plano
## en sombra que solo asoma por el suelo y el techo de la sala, donde nunca hay nada que apuntar.
# «Ambiente» en js/gfx/ambiente.js

static var CENIZA
static var wind = 0
static var gusts = []
static var plants = []
static var bugs = []
static var fore = []
static var src = null
static var t = 0
static var ash
static var smoke


static func _arranca():
	CENIZA = ["#8b9191", "#58616a", 26]


static func gust(x = null, y = null, r = null, k = 1):
	if k == null:
		k = 1
	if gusts.size() > 5:
		gusts.pop_front()
	gusts.append({ x = x, y = y, r = r, k = k, t = 0 })
	for b in bugs:
		var d = JS.hypot(JS.num(b.get("x")) - x, JS.num(b.get("y")) - y)
		if d < r:
			b.fx = b.get("fx") + (JS.num(b.get("x")) - x) / (d + 4) * 130 * k
			b.fy = b.get("fy") + ((JS.num(b.get("y")) - y) / (d + 4) - 0.4) * 110 * k

static func push(x = null, y = null):
	var f = 0
	for q in gusts:
		var dx = x - q.get("x", NAN)
		var d = JS.hypot(dx, JS.num(y) - q.get("y", NAN))
		var front2 = q.get("t", NAN) * 420
		if d < q.get("r", NAN):
			f += sign(dx if dx else 1) * q.get("k", NAN) * max(0, 1 - abs(d - front2) / 60.0) * (1 - d / q.get("r", NAN)) * 3
	return f

static func build():
	Ambiente.src = Scenery.canvas
	Ambiente.plants = []
	Ambiente.bugs = []
	Ambiente.fore = []
	var B = Decor.biome
	var st = B.get("style") if B != null else "tierra"
	var name = JS.busca(MDataBiomas.BIOME.keys(), func(k = null): return JS.eq(MDataBiomas.BIOME.get(k), B)) if B != null else "polvo"
	var sky = not B != null or not not B.get("sky")
	var id = Mundo.room.get("id") if Mundo.room != null else "arena"
	var r = MArtPixel.seeded(JS.reduce(JS.lista(id), func(a = null, c = null): return JS.i32(a * 33 + c.unicode_at(0)), 99))
	var K = B.get("rock") if B != null else MArtPalette.PAL.earth
	var C = B.get("crust") if B != null else [MArtPalette.PAL.sand[1], MArtPalette.PAL.sand[2], MArtPalette.PAL.sand[4]]
	var green = name == "huertohondo"
	var grow = sky and ["tierra", "ceniza"].has(st) or green
	var hang = "raiz" if not sky and ["tierra", "veta"].has(st) else "cadena" if ["hierro", "sillar"].has(st) else "tela" if st == "tablas" and not sky else ""
	var y = 1
	while y < MWorld.MH:
		var x = 1
		while x < MWorld.MW - 1:
			var t2 = Mundo.at(x, y)
			var up = Mundo.at(x, y - 1)
			if grow and t2 == MWorld.ROCK and up == MWorld.AIR and r.call() < (0.5 if green else 0.3):
				plants.append({
					k = "mata", x = x * MWorld.T + r.call() * 14 + 1, y = y * MWorld.T, n = int(4 + r.call() * 4), h = (12 if green else 8) + r.call() * 11,
					c = [K[3], C[0], C[1], C[2] if green else C[1]], s = r.call() * 9, b = 0, v = 0,
				 })
			if hang and t2 == MWorld.AIR and up == MWorld.ROCK and r.call() < (0.16 if hang == "raiz" else 0.05) and Mundo.at(x, y + 1) == MWorld.AIR:
				plants.append({
					k = hang, x = x * MWorld.T + 3 + r.call() * 10, y = y * MWorld.T, h = 14 + r.call() * 30,
					c = [MArtPalette.PAL.steel[1], MArtPalette.PAL.steel[2], MArtPalette.PAL.steel[3]] if hang == "cadena" else [K[1], K[3], C[0]], s = r.call() * 9,
					b = 0, v = 0,
				 })
			x += 1
		y += 1
	var F = {
		huerto = ["luz", 9], huertohondo = ["luz", 14], agua = ["luz", 9], noche = ["luz", 9], linde = ["luz", 7], catacumba = ["mosca", 7],
		ruina = ["mosca", 5], desague = ["mosca", 7], pueblo = ["mosca", 3],
	 }.get(JS.k(name))
	var bug = func(k2 = null, x2 = null, y2 = null): bugs.append({ k = k2, x = x2, y = y2, hx = x2, hy = y2, s = r.call() * 99, fx = 0, fy = 0 })
	if F != null:
		var i = 0
		while i < JS.num(JS.at(F, 1)) * min(3, MWorld.MW / 32.0):
			for j in 8:
				var x3 = int(r.call() * MWorld.MW)
				var y3 = int(r.call() * MWorld.MH)
				if Mundo.at(x3, y3) == MWorld.AIR:
					bug.call(JS.at(F, 0), x3 * MWorld.T + 8, y3 * MWorld.T + 8)
					break
			i += 1
	for l in JS.metodo(Scenery.lamps, "slice", [0, 12]):
		if r.call() < 0.6:
			for i2 in 2:
				bug.call("polilla", JS.g(l, "x"), JS.g(l, "y"))
	Ambiente.foreground(B, name, sky, r)
	var _t = {
		consagrada = ["#8b9191", "#58616a", 34], fundicion = [MArtPalette.PAL.ember[2], "#6b4636", 40], huerto = ["#9a8560", "#6b5b48", 20],
		linde = ["#f0a058", "#a24632", 26], cuevaroja = ["#f0a058", "#8c4632", 16], candil = [MArtPalette.PAL.ember[1], "#5f4a45", 14],
	 }.get(JS.k(name))
	Ambiente.ash = _t if _t != null else null

# Siluetas a contraluz, casi negras, con el filo del ambiente
static func foreground(B = null, name = null, sky = null, r = null):
	var K = B.get("rock") if B != null else MArtPalette.PAL.earth
	var I = K[0]
	var E = K[1]
	var kind = ("cruz" if ["consagrada"].has(name) else "mata") if not B != null or sky else "tubo" if ["hierro", "azulejo"].has(B.get("style")) else "viga" if B.get("style") == "tablas" else "piedra" if B.get("style") == "sillar" else "roca"
	var W = MWorld.WORLD_W * MArtPixel.A * 1.35
	var _f_bake = func(w = null, h = null, fn = null):
		var _d = MArtPixel.mkCanvas(w, h)
		var c = _d[0]
		var g = _d[1]
		fn.call(g, w, h)
		return c
	var bake = _f_bake
	var x = 90 + r.call() * 200
	while x < W:
		var s = r.call() * 99
		var _f = func(g = null, w = null, h = null):
			var q = MArtPixel.seeded(int(s * 1000))
			if kind == "mata":
				for i in 26:
					var a = 20 + q.call() * 110
					var l = 14 + q.call() * 30
					var b = (q.call() - 0.5) * 26
					for j in range(ceili(l)):
						MArtPixel.R(g, a + b * pow(j / l, 2), h - j, 3 if j < l * 0.5 else 2, 1, I if i % 5 else E)
			elif kind == "cruz":
				MArtPixel.P(g, I, [18, h, 24, h - 26, 52, h - 30, 60, h])
				MArtPixel.R(g, 92, 4, 8, h, I)
				MArtPixel.R(g, 80, 14, 32, 7, I)
				MArtPixel.R(g, 92, 4, 1, h, E)
				MArtPixel.P(g, I, [110, h, 118, h - 14, 140, h])
			elif kind == "tubo":
				MArtPixel.R(g, 0, h - 16, w, 12, I)
				MArtPixel.R(g, 0, h - 15, w, 1, E)
				for a2 in [24, 100]:
					MArtPixel.R(g, a2, h - 20, 9, 20, I)
					MArtPixel.R(g, a2, h - 20, 1, 20, E)
			elif kind == "viga":
				MArtPixel.P(g, I, [4, h, 30, h - 34, 42, h - 34, 20, h])
				MArtPixel.P(g, I, [60, h, 60, h - 18, 140, h - 24, 140, h])
				MArtPixel.L(g, 60, h - 18, 140, h - 24, 1, E)
			else:
				var p = [6, h]
				for i2 in 8:
					p.append_array([10 + i2 * 18, h - 8 - q.call() * 28])
				p.append_array([144, h])
				MArtPixel.P(g, I, p)
				for i3 in range(1, 8):
					MArtPixel.L(g, JS.at(p, i3 * 2), JS.at(p, i3 * 2 + 1), JS.at(p, i3 * 2 + 2), JS.at(p, i3 * 2 + 3), 1, E)
		fore.append([x, 0, bake.call(150, 46, _f)])
		x += 330 + r.call() * 420
	if not sky:
		var x2 = 200 + r.call() * 260
		while x2 < W:
			var s2 = r.call() * 99
			var _f2 = func(g2 = null, w2 = null, _x3 = null):
				var q2 = MArtPixel.seeded(int(s2 * 1000))
				if kind == "tubo" or kind == "viga" or kind == "piedra":
					for a3 in [22, 34 + q2.call() * 50]:
						var j2 = 0
						while j2 < 22 + q2.call() * 16:
							MArtPixel.O(g2, a3, j2, 4, I, 0, MArtPixel.TAU_, 2)
							j2 += 7
				var p2 = [0, 0]
				for i4 in 9:
					p2.append_array([i4 * 15, 3 + q2.call() * (24 if kind == "roca" else 9)])
				p2.append_array([w2, 0])
				MArtPixel.P(g2, I, p2)
			fore.append([x2, 1, bake.call(120, 40, _f2)])
			x2 += 420 + r.call() * 520

static func tick(dt = null):
	if not JS.eq(src, Scenery.canvas):
		Ambiente.build()
	Ambiente.t += dt
	var t2 = t
	Ambiente.wind = Clima.viento
	for q in gusts:
		q.t = q.get("t") + dt
	Ambiente.gusts = gusts.filter(func(q2 = null): return q2.get("t", NAN) < 0.9)
	var p = Juego.player
	var cx = Juego.cam.get("x")
	var cy = Juego.cam.get("y")
	for q2 in plants:
		if q2.get("x", NAN) < cx - 30 or q2.get("x", NAN) > cx + Vista.w + 30 or q2.get("y", NAN) < cy - 30 or q2.get("y", NAN) > cy + Vista.h + 40:
			continue
		var f = Ambiente.push(q2.get("x"), q2.get("y")) * 9
		if p and abs(p.x - q2.get("x", NAN)) < 13 and (abs(p.y - q2.get("y", NAN)) < 12 if q2.get("k") == "mata" else p.y - 30 < q2.get("y", NAN) + q2.get("h", NAN) / MArtPixel.A and JS.gt(p.y, q2.get("y"))):
			var _t = MWorld.clamp(p.vx / 26.0, -9, 9)
			f += _t if _t else sign(q2.get("x", NAN) - p.x) * 2
		q2.v = q2.get("v") + (f * 9 - q2.get("b", NAN) * 60 - q2.get("v", NAN) * 5) * dt
		q2.b = MWorld.clamp(q2.get("b", NAN) + q2.get("v", NAN) * dt, -2.2, 2.2)
	for b in bugs:
		b.fx = b.get("fx") * max(0, 1 - dt * 1.6)
		b.fy = b.get("fy") * max(0, 1 - dt * 1.6)
		var s = b.get("s")
		var r = 15 if JS.eq(b.get("k"), "polilla") else 26
		b.hx = JS.mas(b.get("hx"), b.get("fx", NAN) * dt)
		b.hy = JS.mas(b.get("hy"), b.get("fy", NAN) * dt)
		var _t2 = b.get("ox")
		if _t2 == null:
			b.ox = b.get("hx")
			_t2 = b.get("ox")
		b.hx = JS.mas(b.get("hx"), JS.num(_t2) * dt * 0.4 - JS.num(b.get("hx")) * dt * 0.4)
		var _t3 = b.get("oy")
		if _t3 == null:
			b.oy = b.get("hy")
			_t3 = b.get("oy")
		b.hy = JS.mas(b.get("hy"), JS.num(_t3) * dt * 0.4 - JS.num(b.get("hy")) * dt * 0.4)
		var k = 0.6 if JS.eq(b.get("k"), "luz") else 2.6 if JS.eq(b.get("k"), "polilla") else 3.4
		b.x = JS.mas(JS.mas(b.get("hx"), sin(t2 * k + s) * r), sin(t2 * k * 2.3 + s * 2) * r * 0.4)
		b.y = JS.mas(b.get("hy"), cos(t2 * k * 1.2 + s * 3) * r * 0.7)
	Ambiente.smoke = (smoke if smoke else 0) - dt
	if smoke <= 0 and Juego.mode != "menu":
		Ambiente.smoke = 0.12
		for _d in Decor.fires if Decor.fires != null else []:
			var x = _d[0]
			var y = _d[1]
			Motas.add(5, x / MArtPixel.A + MArtPixel.vrnd(-5, 5), float(y) / MArtPixel.A - 20, MArtPixel.vrnd(-6, 6), MArtPixel.vrnd(-34, -20), MArtPixel.vrnd(1.6, 2.8), MArtPixel.vpick([MArtPalette.PAL.earth[2], MArtPalette.PAL.earth[3], MArtPalette.PAL.night]), MArtPixel.vrnd(3, 6))
		for _d2 in Decor.fires if Decor.fires != null else []:
			var x2 = _d2[0]
			var y2 = _d2[1]
			if MArtPixel.vr.call() < 0.6 and not VFX.calm:
				Motas.add(1, x2 / MArtPixel.A + MArtPixel.vrnd(-6, 6), float(y2) / MArtPixel.A - 14, MArtPixel.vrnd(-22, 22), MArtPixel.vrnd(-120, -60), MArtPixel.vrnd(0.5, 1.1), MArtPalette.PAL.ember[2], 1.6)
		if Materia.hot:
			for q3 in Materia.pools:
				if MArtPixel.vr.call() < 0.4:
					Motas.add(1, MArtPixel.vrnd(JS.g(q3, "x0"), JS.g(q3, "x1")) / MArtPixel.A, float(JS.g(q3, "y")) / MArtPixel.A - 2, MArtPixel.vrnd(-18, 18), MArtPixel.vrnd(-150, -70), MArtPixel.vrnd(0.5, 1), MArtPalette.PAL.ember[3], 1.8)

static func back(g = null, inside = null):
	# con el decorado, detrás de los personajes
	var t2 = t
	var w = wind
	for q in plants:
		var x = q.get("x", NAN) * MArtPixel.A
		var y = q.get("y", NAN) * MArtPixel.A
		if not inside.call(x, y, 50):
			continue
		if q.get("k") == "mata":
			for i in range(q.get("n")):
				var o = (i - q.get("n", NAN) / 2.0) * 2.6
				var l = q.get("h", NAN) * (0.6 + fmod(q.get("s", NAN) * 7 + i * 3.7, 1) * 0.55)
				var b = o * 0.5 + (sin(t2 * 2.1 + q.get("s", NAN) + i * 0.5) * 1.6 + 1.6) * w + q.get("b", NAN) * 7
				for j in range(0, ceili(l), 2):
					var u = j / l
					MArtPixel.R(g, x + o + b * u * u, y - j, 2 if u < 0.35 else 1, 2, JS.at(q.get("c"), 3 if u > 0.75 else 2 if u > 0.4 else i & 1))
		elif q.get("k") == "tela":
			var s = sin(t2 * 0.8 + q.get("s", NAN)) * (1 + abs(w)) + q.get("b", NAN) * 5
			for i2 in 4:
				MArtPixel.L(g, x - 14 + i2 * 9, y, x + s * 0.6 + i2 * 1.5, y + q.get("h", NAN) * 0.55, 1, MArtPalette.PAL.bone[0])
		else:
			var n = JS.ent(q.get("h", NAN) / 3.0)
			for i3 in n:
				var u2 = float(i3) / n
				var d = (sin(t2 * 1.1 + q.get("s", NAN) + u2 * 2) * (0.8 + abs(w) * 2) + w * 2 + q.get("b", NAN) * 9) * u2 * u2 * 2
				if q.get("k") == "cadena":
					MArtPixel.O(g, x + d, y + i3 * 4, 2, JS.at(q.get("c"), 1 + i3 % 2))
				else:
					MArtPixel.R(g, x + d + sin(i3 * 0.9 + q.get("s", NAN)) * 1.6, y + i3 * 3, 2 if u2 < 0.5 else 1, 3, JS.at(q.get("c"), 0 if u2 < 0.3 else 1))

static func life(g = null, inside = null):
	# bichos y ceniza, entre los personajes
	var t2 = t
	for b in bugs:
		var x = JS.num(b.get("x")) * MArtPixel.A
		var y = JS.num(b.get("y")) * MArtPixel.A
		if not inside.call(x, y, 6):
			continue
		if JS.eq(b.get("k"), "luz"):
			continue
		var f = JS.ent(floori(t2 * 18 + b.get("s", NAN))) & 1
		MArtPixel.R(g, x, y, 2, 1, MArtPalette.PAL.bone[2] if JS.eq(b.get("k"), "polilla") else MArtPalette.PAL.ink)
		if f:
			MArtPixel.R(g, x - 1, y - 1, 4, 1, MArtPalette.PAL.bone[1] if JS.eq(b.get("k"), "polilla") else "#3a3640")

static func sparks(g = null, inside = null):
	for b in bugs:
		if JS.eq(b.get("k"), "luz") and sin(t * 1.4 + b.get("s", NAN)) > -0.2 and inside.call(JS.num(b.get("x")) * MArtPixel.A, JS.num(b.get("y")) * MArtPixel.A, 6):
			MArtPixel.R(g, JS.num(b.get("x")) * MArtPixel.A, JS.num(b.get("y")) * MArtPixel.A, 2, 2, MArtPalette.PAL.ember[3])

static func flakes(g = null, cam = null, w = null, h = null):
	var q = ash if ash != null else (CENIZA if Clima.ceniza > 0.05 else null)
	if not q != null or JS.lt(FX.keep, 0.3):
		return
	var t2 = t
	var n = JS.ent(JS.num(JS.at(q, 2)) * JS.num(FX.keep) * (0.45 + Clima.ceniza * 1.1 if Clima.nivel and Clima.fuera else 1))
	for i in n:
		var z = 0.5 + fmod(i * 0.618, 1) * 0.8
		var x = fmod(fmod(i * 97.7 + sin(t2 * 0.8 + i) * 16 + Clima.paso * 24 * z - cam.get("x", NAN) * z, w) + w, w)
		var y = fmod(fmod(i * 61.3 + t2 * 26 * z - cam.get("y", NAN) * z, h) + h, h)
		MArtPixel.R(g, x, y, 2 if z > 1 else 1, 1, JS.at(q, i & 1))

static func lights(add = null):
	if Perfiles.now.get("luz", NAN) > 2:
		var n = 0
		for b in bugs:
			if JS.eq(b.get("k"), "luz") and n < 8:
				var s = sin(t * 1.4 + b.get("s", NAN))
				if s > -0.2:
					n += 1
					add.call(JS.num(b.get("x")) * MArtPixel.A, JS.num(b.get("y")) * MArtPixel.A, 60, MArtPalette.PAL.ember[3], 0.35 * (s + 0.2), { sh = 0 })

# Primer plano: corre más que la cámara y se aparta (se vuelve transparente) si hay alguien detrás
static func front(g = null, cam = null, w = null, h = null):
	if Perfiles.v.get("q", 2) < 1:
		return
	var bot = h + (MWorld.WORLD_H * MArtPixel.A - h - cam.get("y", NAN)) * 1.35
	var top = -cam.get("y", NAN) * 1.35
	for _d in fore:
		var X = _d[0]
		var up = _d[1]
		var c = _d[2]
		var x = floori(X - cam.get("x", NAN) * 1.35 + 0.5)
		var y = floori((top if up else bot - c.height) + 0.5)
		if x > w or x + c.width < 0 or y > h or y + c.height < 0:
			continue
		var _f_near = func(q = null):
			var a = q.x * MArtPixel.A - cam.get("x", NAN)
			var b = q.y * MArtPixel.A - cam.get("y", NAN)
			return a > x - 20 and a < x + c.width + 20 and b > y - 6 and b - q.h * MArtPixel.A < y + c.height + 6
		var near = _f_near
		g.globalAlpha = 0.3 if near.call(Juego.player) or JS.alguno(Juego.enemies, near) else 0.94
		g.drawImage(c, x, y)
	g.globalAlpha = 1

static func clear():
	Ambiente.src = null
	Ambiente.gusts = []

