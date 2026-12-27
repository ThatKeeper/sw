class_name Things
extends RefCounted
## OBJETOS VIVOS DE LAS SALAS: todo lo que cambia mientras juegas (cofres, puertas, verjas, cieno, prensas, vecinos)
## y la penumbra. Lee el estado del mundo y lo dibuja; nunca lo modifica.
# «Things» en js/art/objetos.js

static var big


static func _arranca():
	pass


static func icon(key = null, fn = null):
	return Scenery.item("o_" + JS.s(key), fn)

static func put(g = null, key = null, x = null, y = null, fn = null):
	g.drawImage(Things.icon(key, fn), floori(x + 0.5) - 40, floori(y + 0.5) - 60)

static func lit(g = null, x = null, y = null, t = null):
	var a = y + sin(t * 4) * 3
	MArtPixel.P(g, MArtPalette.PAL.ink, [x, a - 8, x + 7, a, x, a + 8, x - 7, a])
	MArtPixel.P(g, MArtPalette.PAL.ember[3], [x, a - 5, x + 4, a, x, a + 5, x - 4, a])

static func draw(g = null, t = null, inside = null):
	# detrás de los personajes
	var w = Mundo
	if Decor.biome != null:
		Things.tiles(g, t)
	for _d in Decor.flames:
		var x = _d[0]
		var y = _d[1]
		var p = _d[2]
		if inside.call(x, y, 20):
			var f = floori(t * 9 + p) % 3
			MArtPixel.P(g, MArtPalette.PAL.ember[2], [x - 3, y, x - 2 + f, y - 8 - f, x + 3, y])
			MArtPixel.R(g, x - 1, y - 4, 2, 4, MArtPalette.PAL.ember[4])
	for _d2 in Decor.fires:
		var x2 = _d2[0]
		var y2 = _d2[1]
		if inside.call(x2, y2, 60):
			Things.fire(g, x2, y2, t)
	for _d3 in Decor.hearts:
		var x3 = _d3[0]
		var y3 = _d3[1]
		if inside.call(x3, y3, 80):
			var b = pow(max(0, sin(t * 5)), 3)
			var r = 17 + b * 4
			MArtPixel.D(g, x3, y3, r + 3, MArtPalette.PAL.ink)
			MArtPixel.D(g, x3, y3, r, MArtPalette.PAL.crimson[1])
			MArtPixel.D(g, x3 - 3, y3 - 4, r * 0.65, MArtPalette.PAL.crimson[2])
			for i in 5:
				var a = i * 1.26 + 0.4
				MArtPixel.L(g, x3, y3, x3 + cos(a) * r, y3 + sin(a) * r, 2, JS.at(MArtPalette.PAL.violet, 2 + int(b > 0.4)))
			MArtPixel.D(g, x3 - 5, y3 - 7, 3, MArtPalette.PAL.crimson[4])
	for h in w.hooks if w.hooks != null else []:
		if inside.call(h.get("x", NAN) * MArtPixel.A, h.get("y", NAN) * MArtPixel.A, 30):
			Things.hook(g, h.get("x", NAN) * MArtPixel.A, h.get("y", NAN) * MArtPixel.A, t)
	if Juego.camp:
		Artes.draw(g, t, inside)
	for o in w.objs:
		if inside.call(o.get("x", NAN) * MArtPixel.A, o.get("y", NAN) * MArtPixel.A, 160):
			Things.obj(g, o, t)
	for q in Campana.pools:
		var x4 = q.get("x", NAN) * MArtPixel.A
		var y4 = q.get("y", NAN) * MArtPixel.A
		var k = min(1, q.get("t", NAN))
		MArtPixel.R(g, x4 - 22 * k, y4 - 3, 44 * k, 5, "#3d4a1e")
		MArtPixel.R(g, x4 - 19 * k, y4 - 3, 38 * k, 2, "#7a8f3a")
		if floori(t * 6 + q.get("x", NAN)) % 3 == 0:
			MArtPixel.D(g, x4 + sin(t * 5 + q.get("x", NAN)) * 12, y4 - 4, 2, "#c4d66a")
	for v in w.presses:
		if inside.call(v.get("x", NAN) * MArtPixel.A, v.get("top", NAN) * MArtPixel.A, 400):
			Things.press(g, v, t)
	for q2 in w.gates:
		if q2.get("y", NAN) < 1:
			var j = Entorno.temblon(q2)
			if j:
				g.translate(j, 0)
			Things.gate(g, q2, t)
			if j:
				g.translate(-j, 0)
	for s in Campana.seals if Campana.seals != null else []:
		Things.seal(g, s, t)
	if w.arena:
		return
	var all = w.barrels
	if all.size():
		w.gateY = 48
		Scenery.barrels(g, inside)

static func front(g = null, t = null, inside = null):
	# delante de los personajes: gas y marea
	for q in Mundo.gas:
		var x0 = q.get("x0", NAN) * MArtPixel.A
		var x1 = q.get("x1", NAN) * MArtPixel.A
		var y0 = q.get("y0", NAN) * MArtPixel.A
		var y1 = q.get("y1", NAN) * MArtPixel.A
		var n = max(6, int((x1 - x0) * (y1 - y0) / 5200.0))
		g.globalAlpha = 0.38
		for i in n:
			var u = fmod(i * 0.618 + t * 0.03 * (1 + i % 3), 1)
			var x = x0 + fmod(i * 0.37, 1) * (x1 - x0) + sin(t * 0.7 + i) * 12
			var y = y1 - u * (y1 - y0)
			var r = 13 + i % 4 * 6
			if inside.call(x, y, 80):
				var q2 = max(16, floori(min(r, (y1 - y) * 0.5 + 6, (y - y0) * 0.5 + 8) * 2 / 8.0 + 0.5) * 8)
				g.drawImage(Luz.disc(q2, "#4d5a2a" if i % 3 else "#7a8f3a"), floori(x - q2 + 0.5), floori(y - q2 + 0.5))
		g.globalAlpha = 1
	if Mundo.flood > 0:
		var y2 = 15 * MArtScenery.Q - 5 * Mundo.flood
		g.globalAlpha = 0.75
		MArtPixel.R(g, 2 * MArtScenery.Q, y2, MWorld.WORLD_W * MArtPixel.A - 4 * MArtScenery.Q, 8, MArtPalette.PAL.violet[2])
		g.globalAlpha = 1
		var x2 = 2 * MArtScenery.Q
		while x2 < MWorld.WORLD_W * MArtPixel.A - 2 * MArtScenery.Q:
			if inside.call(x2, y2, 0):
				MArtPixel.R(g, x2, y2 + sin(x2 * 0.06 + t * 4) * 2 - 1, 4, 2, MArtPalette.PAL.violet[4])
			x2 += 4

static func fire(g = null, x = null, y = null, t = null):
	for i in 5:
		var f = sin(t * (7 + i) + i * 2) * 4
		var h = JS.at([18, 26, 34, 24, 15], i) + f
		MArtPixel.P(g, JS.at(MArtPalette.PAL.ember, 1 if i % 2 else 2), [x - 16 + i * 7, y - 5, x - 13 + i * 7 + f * 0.6, y - 5 - h, x - 6 + i * 7, y - 5])
	for i2 in 3:
		var f2 = sin(t * 11 + i2 * 2) * 3
		MArtPixel.P(g, JS.at(MArtPalette.PAL.ember, 3 + i2 % 2), [x - 9 + i2 * 6, y - 5, x - 6 + i2 * 6 + f2 * 0.5, y - 17 - f2, x - 2 + i2 * 6, y - 5])

static func tiles(g = null, t = null):
	# lo que puede romperse, hiere o solo existe a veces
	var x0 = max(0, JS.ent(float(Juego.cam.get("x", NAN)) / MWorld.T))
	var x1 = min(MWorld.MW - 1, JS.ent(float(Juego.cam.get("x", NAN) + Vista.w) / MWorld.T + 1))
	var y0 = max(0, JS.ent(float(Juego.cam.get("y", NAN)) / MWorld.T))
	var y1 = min(MWorld.MH - 1, JS.ent(float(Juego.cam.get("y", NAN) + Vista.h) / MWorld.T + 1))
	var B = Decor.biome
	for _d in JS.lista(Materia.sueltas.call(x0, y0, x1, y1)):
		var c = JS.at(_d, 0)
		var r = JS.at(_d, 1)
		var k = JS.at(_d, 2)
		var x = JS.num(c) * MArtScenery.Q
		var y = JS.num(r) * MArtScenery.Q
		var v = JS.mod(JS.num(c) * 7 + JS.num(r) * 13, 4)
		if JS.eq(k, MWorld.CRACK):
			var _f = func(q = null):
				var K = B.get("rock")
				MArtPixel.R(q, -40, -60, MArtScenery.Q, MArtScenery.Q, K[1])
				for i in 4:
					var a = i * 1.57 + v
					MArtPixel.P(q, JS.at(K, 2 + i % 2), [-24, -44, -24 + cos(a) * 15, -44 + sin(a) * 15, -24 + cos(a + 1.2) * 15, -44 + sin(a + 1.2) * 15])
					MArtPixel.L(q, -24, -44, -24 + cos(a) * 17, -44 + sin(a) * 17, 2, MArtPalette.PAL.ink)
				MArtPixel.R(q, -40, -60, MArtScenery.Q, 1, K[4])
				MArtPixel.R(q, -40, -60, 1, MArtScenery.Q, K[3])
			g.drawImage(Things.icon(("crack" + JS.s(v)) + B.get("style"), _f), 0, 0, MArtScenery.Q, MArtScenery.Q, x, y, MArtScenery.Q, MArtScenery.Q)
		elif JS.eq(k, MWorld.SEAL):
			var _f2 = func(q2 = null):
				var S = MArtPalette.PAL.bone
				for j in [0, 16]:
					MArtPixel.R(q2, -40, -60 + j, MArtScenery.Q, 16, MArtPalette.PAL.ink)
					var o = 16 if fmod(v + j / 16.0, 2) else 0
					MArtPixel.R(q2, -40, -59 + j, 15 if o else 31, 14, S[0])
					if o:
						MArtPixel.R(q2, -23, -59 + j, 15, 14, S[0])
					MArtPixel.R(q2, -40, -59 + j, 15 if o else 31, 1, S[2])
					if o:
						MArtPixel.R(q2, -23, -59 + j, 15, 1, S[2])
				if v < 2:
					MArtPixel.O(q2, -24, -44, 7, MArtPalette.PAL.crimson[2], 0, MArtPixel.TAU_, 2)
					MArtPixel.R(q2, -25, -55, 2, 22, MArtPalette.PAL.crimson[2])
			g.drawImage(Things.icon("seal" + JS.s(JS.mod(v, 2)), _f2), 0, 0, MArtScenery.Q, MArtScenery.Q, x, y, MArtScenery.Q, MArtScenery.Q)
		elif JS.eq(k, MWorld.PLANKS):
			var _f3 = func(q3 = null):
				for i2 in 4:
					MArtPixel.R(q3, -40, -60 + i2 * 8, MArtScenery.Q, 8, MArtPalette.PAL.ink)
					MArtPixel.R(q3, -40, -59 + i2 * 8, MArtScenery.Q, 6, JS.at(MArtPalette.PAL.wood, 2 + JS.mod(i2 + v, 2)))
					MArtPixel.R(q3, -40, -59 + i2 * 8, MArtScenery.Q, 1, MArtPalette.PAL.wood[4])
				MArtPixel.L(q3, -38, -30, -10, -58, 5, MArtPalette.PAL.wood[3])
				for a2 in [[-36, -56], [-12, -34]]:
					JS.v(MArtPixel.R, [q3] + a2 + [2, 2, MArtPalette.PAL.steel[3]])
			g.drawImage(Things.icon("planks" + JS.s(JS.mod(v, 2)), _f3), 0, 0, MArtScenery.Q, MArtScenery.Q, x, y, MArtScenery.Q, MArtScenery.Q)
		elif JS.eq(k, MWorld.GHOST):
			var s = Mundo.ghost
			var a3 = 1 if s else 0.32 + sin(t * 2 + JS.num(c) * 0.7) * 0.12
			g.globalAlpha = a3
			var V = MArtPalette.PAL.violet if s else ["", "", MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[3], MArtPalette.PAL.violet[3]]
			if s:
				MArtPixel.R(g, x, y, MArtScenery.Q, 9, MArtPalette.PAL.violet[1])
			MArtPixel.R(g, x, y, MArtScenery.Q, 2, V[4])
			for i3 in range(0, MArtScenery.Q, 8):
				MArtPixel.L(g, x + i3, y + 2, x + i3 + 4, y + 9 + sin(JS.num(JS.mas(JS.mas(t * 3, c), i3))) * 2, 1, V[3])
			g.globalAlpha = 1
		elif JS.eq(k, MWorld.OOZE):
			var hot = B.get("style") == "hierro"
			var V2 = [MArtPalette.PAL.ember[0], MArtPalette.PAL.ember[1], MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[4]] if hot else [MArtPalette.PAL.violet[0], MArtPalette.PAL.violet[1], MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[4]]
			var top = Mundo.at(c, JS.num(r) - 1) != MWorld.OOZE
			MArtPixel.R(g, x, y, MArtScenery.Q, MArtScenery.Q, V2[1])
			for i4 in 3:
				var u = fmod(t * 0.25 + i4 * 0.37 + JS.num(c) * 0.13, 1)
				MArtPixel.R(g, x + JS.mod(i4 * 11 + JS.num(c) * 5, 28), y + 28 - u * 26, 4, 2, V2[2])
			if top:
				for i5 in range(0, MArtScenery.Q, 4):
					var h = floori(sin((x + i5) * 0.07 + t * 2.2) * 3 + 0.5)
					MArtPixel.R(g, x + i5, y + 4 + h, 4, 6, V2[2])
					MArtPixel.R(g, x + i5, y + 3 + h, 4, 2, V2[3])
				var u2 = fmod(t * 0.6 + JS.num(c) * 0.31, 1)
				if JS.mod(JS.num(c), 3) == 0 and u2 < 0.5:
					MArtPixel.D(g, x + 14, y + 5 - u2 * 5, 2 + u2 * 6, V2[2])

static func hook(g = null, x = null, y = null, t = null):
	var near = Campana.has_("h_lazo") and JS.hypot(Juego.player.x * MArtPixel.A - x, Juego.player.y * MArtPixel.A - 36 - y) < MConfig.CFG.lasso["range"] * MArtPixel.A
	var _f = func(q = null):
		MArtPixel.L(q, 0, -20, 0, -8, 5, MArtPalette.PAL.ink)
		MArtPixel.L(q, 0, -20, 0, -8, 3, MArtPalette.PAL.steel[2])
		MArtPixel.O(q, 0, 0, 9, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 5)
		MArtPixel.O(q, 0, 0, 8, MArtPalette.PAL.steel[3], 0, MArtPixel.TAU_, 3)
		MArtPixel.O(q, 0, 0, 8, MArtPalette.PAL.steel[4], 3.6, 5, 2)
	Things.put(g, "hook", x, y, _f)
	if near:
		MArtPixel.O(g, x, y, 14 + sin(t * 6) * 2, MArtPalette.PAL.ember[3], 0, MArtPixel.TAU_, 2)

static func press(g = null, v = null, t = null):
	var S = MArtPalette.PAL.steel
	var x = v.get("x", NAN) * MArtPixel.A + (floori(sin(t * 70) * 1.5 + 0.5) if v.get("warn") else 0)
	var w = v.get("w", NAN) * MArtPixel.A
	var y = (v.get("top", NAN) + v.get("y", NAN)) * MArtPixel.A
	var top = v.get("top", NAN) * MArtPixel.A
	MArtPixel.R(g, x + w / 2.0 - 7, top - 8, 14, y - top, MArtPalette.PAL.ink)
	MArtPixel.R(g, x + w / 2.0 - 5, top - 8, 10, y - top, S[2])
	MArtPixel.R(g, x + w / 2.0 - 5, top - 8, 2, y - top, S[4])
	MArtPixel.R(g, x - 2, y - 28, w + 4, 30, MArtPalette.PAL.ink)
	MArtPixel.R(g, x, y - 26, w, 26, S[1])
	MArtPixel.R(g, x, y - 26, w, 2, S[3])
	for i in range(0, ceili(w), 16):
		MArtPixel.P(g, MArtPalette.PAL.ember[3] if v.get("warn") else MArtPalette.PAL.wood[3], [x + i, y - 8, x + i + 8, y - 8, x + i + 14, y - 1, x + i + 6, y - 1])
	for a in [6, w - 9]:
		MArtPixel.R(g, x + a, y - 19, 4, 4, S[4])
	if v.get("warn"):
		for i2 in range(0, ceili(w), 8):
			MArtPixel.R(g, v.get("x", NAN) * MArtPixel.A + i2, v.get("bot", NAN) * MArtPixel.A - 3, 4, 2, MArtPalette.PAL.crimson[4])

static func gate(g = null, q = null, t = null):
	# verjas de hierro; las de zonas futuras llevan cadenas y un sello que las distingue
	var x = JS.num(q.get("c0")) * MArtScenery.Q
	var w = (JS.num(q.get("c1")) - JS.num(q.get("c0")) + 1) * MArtScenery.Q
	var y = JS.num(q.get("r0")) * MArtScenery.Q
	var full = (JS.num(q.get("r1")) - JS.num(q.get("r0")) + 1) * MArtScenery.Q
	var S = MArtPalette.PAL.steel
	var lying = w > full
	if lying:
		var k = 1 - q.get("y", NAN)
		for _d in [[x, 1], [x + w, -1]]:
			var a = _d[0]
			var d = _d[1]
			var l = w / 2.0 * k
			MArtPixel.R(g, a if d > 0 else a - l, y, l, 14, MArtPalette.PAL.ink)
			MArtPixel.R(g, a if d > 0 else a - l, y + 2, l, 9, S[2])
			MArtPixel.R(g, a if d > 0 else a - l, y + 2, l, 1, S[4])
			for i in range(10, ceili(l), 18):
				MArtPixel.R(g, a + d * i, y + 5, 3, 3, S[4])
		if q.get("id").begins_with("f_"):
			Things.lit(g, x + w / 2.0, y + 7, t)
		return
	var h = floori(full * (1 - q.get("y", NAN)) + 0.5)
	var fut = q.get("id").begins_with("futuro")
	MArtPixel.R(g, x + 4, y, w - 8, h, "#07050699")
	var n = max(3, floori(w / 13.0 + 0.5))
	for i2 in n:
		var a2 = x + 5 + float(i2 * (w - 14)) / (n - 1)
		MArtPixel.R(g, a2, y, 5, h, S[2])
		MArtPixel.R(g, a2, y, 1, h, S[4])
		MArtPixel.R(g, a2 + 4, y, 1, h, S[0])
		MArtPixel.P(g, S[2], [a2 - 1, y + h - 1, a2 + 6, y + h - 1, a2 + 2, y + h + 6 * int(q.get("y", NAN) > 0.03)])
	for j in range(22, h, 54):
		MArtPixel.R(g, x, y + j, w, 6, S[1])
		MArtPixel.R(g, x, y + j, w, 1, S[3])
	if fut:
		var m = y + full - 90
		var c = MArtPalette.PAL.crimson if q.get("id") == "futuro_rojo" else MArtPalette.PAL.bone
		for s in [1, -1]:
			for i3 in 17:
				MArtPixel.O(g, x - 8 + (w + 16) * i3 / 16.0, m + s * (i3 - 8) * 6, 4, S[4] if i3 % 2 else S[2], 0, MArtPixel.TAU_, 2)
		MArtPixel.D(g, x + w / 2.0, m, 19, MArtPalette.PAL.ink)
		MArtPixel.D(g, x + w / 2.0, m, 16, c[1])
		if JS.eq(c, MArtPalette.PAL.crimson):
			MArtPixel.D(g, x + w / 2.0, m, 8, c[4])
			MArtPixel.D(g, x + w / 2.0, m, 3, MArtPalette.PAL.ink)
		else:
			MArtPixel.O(g, x + w / 2.0, m, 10, c[4], 0, MArtPixel.TAU_, 2)
			MArtPixel.L(g, x + w / 2.0, m, x + w / 2.0, m - 7, 2, c[4])
			MArtPixel.L(g, x + w / 2.0, m, x + w / 2.0 + 5, m, 2, c[4])

static func seal(g = null, s = null, t = null):
	# barrera de almas durante emboscadas y jefes
	var v = s.get("side") == "L" or s.get("side") == "R"
	var a = max(0, s.get("g").get("a", NAN)) * MArtScenery.Q
	var b = (s.get("g").get("b", NAN) + 1) * MArtScenery.Q
	var V = MArtPalette.PAL.violet
	g.globalAlpha = 0.55
	for i in 9:
		var u = i / 8.0
		var o = sin(t * 3 + i * 1.9) * 7
		if v:
			var x = (4 if s.get("side") == "L" else MWorld.WORLD_W * MArtPixel.A - 4) + o * 0.8 + (i if s.get("side") == "L" else -i) * 3
			var y = max(a, b - 9 * MArtScenery.Q)
			while y < b:
				MArtPixel.L(g, x + sin(y * 0.05 + t * 4 + i) * 5, y, x + sin((y + 12) * 0.05 + t * 4 + i) * 5, y + 12, 2, JS.at(V, 2 + i % 3))
				y += 12
		else:
			var y2 = (6 if s.get("side") == "U" else MWorld.WORLD_H * MArtPixel.A - 3 * MArtScenery.Q) + i * 2
			var x2 = a
			while x2 < b:
				MArtPixel.L(g, x2, y2 + sin(x2 * 0.05 + t * 4 + i) * 4, x2 + 12, y2 + sin((x2 + 12) * 0.05 + t * 4 + i) * 4, 2, JS.at(V, 2 + i % 3))
				x2 += 12
	g.globalAlpha = 1

static func obj(g = null, o = null, t = null):
	var x = floori(o.get("x", NAN) * MArtPixel.A + 0.5)
	var y = floori(o.get("y", NAN) * MArtPixel.A + 0.5)
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	var E = MArtPalette.PAL.ember
	var B = MArtPalette.PAL.bone
	var on = Campana.active(o)
	match o.get("k"):
		"npc":
			if o.get("off"):
				return
			var _d = Rutina.pose(o, t, Juego.player)
			var f = _d[0]
			var d = _d[1]
			var low = _d[2]
			var c = Vecinos.sprite(o.get("id"), f, d)
			var bob = f * 2 if o.get("anda") else 0
			var h = floori(c.get("height") * (1 - low) + 0.5)
			g.drawImage(c, x - JS.num(c.get("ox")) + (floori(sin(t * 40) + 0.5) if low else 0), y - floori(JS.num(c.get("oy")) * (1 - low) + 0.5) - bob, c.get("width"), h)
			if Vecinos.news(o.get("id")) and not Hud.marks:
				Things.lit(g, x, y - (58 if MDataGente.NPC.get(o.get("id")).get("look").get("child") or MDataGente.NPC.get(o.get("id")).get("look").get("dog") else 84), t)
			return
		"chest":
			var _f = func(q = null):
				MArtPixel.R(q, -17, -21, 34, 21, MArtPalette.PAL.ink)
				MArtPixel.R(q, -15, -13, 30, 11, W[2])
				for a in [-15, -2, 11]:
					MArtPixel.R(q, a, -19, 4, 17, S[2])
				if on:
					MArtPixel.P(q, W[3], [-15, -13, -12, -19, 12, -19, 15, -13])
					MArtPixel.R(q, -15, -14, 30, 2, S[1])
					MArtPixel.R(q, -3, -15, 6, 7, E[3])
					MArtPixel.R(q, -1, -12, 2, 3, MArtPalette.PAL.ink)
					MArtPixel.R(q, -12, -19, 24, 1, W[5])
				else:
					MArtPixel.P(q, MArtPalette.PAL.ink, [-17, -20, -20, -33, 14, -33, 17, -20])
					MArtPixel.P(q, W[1], [-15, -21, -17, -30, 12, -30, 15, -21])
					MArtPixel.R(q, -13, -14, 26, 3, MArtPalette.PAL.ink)
			return Things.put(g, "chest" if on else "chest0", x, y, _f)
		"doc":
			var read = Campana.S.get("docs").has(o.get("id"))
			var _f2 = func(q2 = null):
				MArtPixel.R(q2, -11, -13, 22, 13, MArtPalette.PAL.ink)
				MArtPixel.R(q2, -9, -11, 18, 11, W[2])
				MArtPixel.R(q2, -11, -14, 22, 3, W[3])
				MArtPixel.P(q2, JS.at(B, 1 if read else 3), [-7, -15, 6, -17, 9, -14, -5, -13])
				MArtPixel.L(q2, -3, -15, 5, -16, 1, B[0])
			Things.put(g, "doc" + JS.s(read), x, y, _f2)
			if not read:
				Things.lit(g, x, y - 32, t)
			return
		"sign":
			var _f3 = func(q3 = null):
				MArtPixel.R(q3, -3, -34, 6, 34, MArtPalette.PAL.ink)
				MArtPixel.R(q3, -2, -34, 4, 34, W[2])
				MArtPixel.P(q3, MArtPalette.PAL.ink, [-21, -44, 18, -46, 24, -36, 18, -26, -20, -25])
				MArtPixel.P(q3, W[3], [-19, -42, 17, -44, 21, -36, 17, -28, -18, -27])
				MArtPixel.L(q3, -18, -42, 16, -43, 1, W[5])
				for a2 in [-37, -32]:
					MArtPixel.L(q3, -14, a2, 12, a2 - 1, 2, W[0])
			return Things.put(g, "sign", x, y, _f3)
		"lever":
			var _f_u = func(q4 = null):
				MArtPixel.R(q4, -11, -8, 22, 8, MArtPalette.PAL.ink)
				MArtPixel.R(q4, -9, -6, 18, 6, S[2])
				MArtPixel.R(q4, -9, -6, 18, 1, S[4])
			var u = Things.icon("lever", _f_u)
			g.drawImage(u, x - 40, y - 60)
			var a3 = -2.2 if on else -0.9
			var ex = x + cos(a3) * 27
			var ey = y - 5 + sin(a3) * 27
			MArtPixel.L(g, x, y - 5, ex, ey, 6, MArtPalette.PAL.ink)
			MArtPixel.L(g, x, y - 5, ex, ey, 3, S[3])
			MArtPixel.D(g, ex, ey, 5, MArtPalette.PAL.ink)
			MArtPixel.D(g, ex, ey, 3, MArtPalette.PAL.crimson[4] if on else S[2])
			if on:
				Things.lit(g, x, y - 46, t)
			return
		"lock":
			var _t
			if on:
				var _f4 = func(q5 = null):
					MArtPixel.R(q5, -10, -48, 20, 20, MArtPalette.PAL.ink)
					MArtPixel.O(q5, 0, -49, 8, S[3], PI, MArtPixel.TAU_, 3)
					MArtPixel.R(q5, -8, -46, 16, 16, E[1])
					MArtPixel.R(q5, -8, -46, 16, 2, E[3])
					MArtPixel.D(q5, 0, -39, 3, MArtPalette.PAL.ink)
					MArtPixel.R(q5, -1, -38, 2, 5, MArtPalette.PAL.ink)
				Things.put(g, "lock", x, y, _f4)
				_t = null
			else:
				_t = null
			return _t
		"rest":
			return Things.rest(g, o, x, y, t)
		"door":
			var _f5 = func(q6 = null):
				MArtPixel.R(q6, -17, -56, 34, 56, MArtPalette.PAL.ink)
				MArtPixel.R(q6, -14, -53, 28, 53, W[1])
				for a4 in [-13, -4, 5]:
					MArtPixel.R(q6, a4, -52, 8, 52, W[3])
					MArtPixel.R(q6, a4, -52, 1, 52, W[4])
				MArtPixel.R(q6, -13, -40, 26, 3, W[1])
				MArtPixel.R(q6, -13, -16, 26, 3, W[1])
				MArtPixel.D(q6, 8, -26, 2, E[3])
				MArtPixel.R(q6, -7, -50, 14, 8, E[2])
				MArtPixel.R(q6, -1, -50, 1, 8, W[1])
			Things.put(g, "door", x + Entorno.temblon(o), y, _f5)
			return
		"vecindad":
			return Pueblo.draw(g, o, x, y, t)
		"juegos":
			var _f6 = func(q7 = null):
				var v = MArtPalette.PAL.get("verdigris") if MArtPalette.PAL.get("verdigris") else ["#122", "#1d3a2c", "#2c5a42", "#3f7a58"]
				MArtPixel.R(q7, -4, -20, 8, 20, MArtPalette.PAL.ink)
				MArtPixel.R(q7, -2, -20, 4, 18, W[2])
				MArtPixel.P(q7, MArtPalette.PAL.ink, [-15, 0, -4, -8, 4, -8, 15, 0])
				MArtPixel.P(q7, W[2], [-11, -1, -3, -6, 3, -6, 11, -1])
				MArtPixel.R(q7, -31, -27, 62, 9, MArtPalette.PAL.ink)
				MArtPixel.R(q7, -29, -23, 58, 4, W[3])
				MArtPixel.R(q7, -29, -25, 58, 3, v[2])
				MArtPixel.R(q7, -29, -25, 58, 1, v[3])
				for _d2 in [[-23, 0], [-17, 1], [-11, 0]]:
					var a5 = _d2[0]
					var h2 = _d2[1]
					MArtPixel.R(q7, a5 - 1, -30 - h2, 8, 5, MArtPalette.PAL.ink)
					MArtPixel.R(q7, a5, -29 - h2, 6, 3, MArtPalette.PAL.crimson[3] if h2 else B[4])
				for a6 in [2, 9]:
					MArtPixel.R(q7, a6 - 1, -32, 7, 7, MArtPalette.PAL.ink)
					MArtPixel.R(q7, a6, -31, 5, 5, B[4])
					MArtPixel.R(q7, a6 + 2, -29, 1, 1, MArtPalette.PAL.crimson[2])
				for i in 4:
					MArtPixel.R(q7, 18, -29 - i * 3, 9, 3, MArtPalette.PAL.ink)
					MArtPixel.R(q7, 19, -28 - i * 3, 7, 1, JS.at(E, 3 + i % 2))
			Things.put(g, "juegos", x, y, _f6)
			return
		"meta":
			var a7 = y - 22 + sin(t * 3) * 3
			MArtPixel.O(g, x, a7, 17 + sin(t * 4) * 2, MArtPalette.PAL.violet[3], 0, MArtPixel.TAU_, 1)
			MArtPixel.R(g, x - 9, a7 - 7, 18, 14, MArtPalette.PAL.ink)
			MArtPixel.R(g, x - 7, a7 - 5, 14, 10, E[1])
			for i2 in 5:
				MArtPixel.R(g, x - 7 + int(i2 * 3 + t * 9) % 14, a7 - 5, 1, 10, E[3])
			MArtPixel.R(g, x - 9, a7 - 7, 3, 14, W[4])
			MArtPixel.R(g, x + 6, a7 - 7, 3, 14, W[4])
			return
		"item":
			if not on:
				return
			var a8 = y - 26 + sin(t * 3) * 3
			MArtPixel.star(g, E[0], x, a8, 15, 25, 9, 2, t * 0.5)
			MArtPixel.star(g, E[1], x, a8, 9, 17, 9, 5, -t * 0.7)
			if o.get("id").begins_with("w_"):
				MArtPixel.L(g, x - 20, a8 + 5, x + 18, a8 - 5, 7, MArtPalette.PAL.ink)
				MArtPixel.L(g, x - 6, a8 + 1, x + 18, a8 - 5, 3, S[4])
				MArtPixel.L(g, x - 20, a8 + 5, x - 7, a8 + 1, 5, W[4])
			else:
				MArtPixel.D(g, x, a8, 9, MArtPalette.PAL.ink)
				MArtPixel.O(g, x, a8, 7, E[3], 0, MArtPixel.TAU_, 3)
				MArtPixel.D(g, x, a8, 2, E[4])
			MArtPixel.R(g, x - 16, y - 6, 32, 6, MArtPalette.PAL.ink)
			MArtPixel.R(g, x - 14, y - 5, 28, 4, S[2])
			return
		"tombs":
			var _f7 = func(q8 = null):
				for i3 in 6:
					var a9 = -88 + i3 * 35
					var h3 = 34 + i3 * 7 % 9
					var open = i3 != 5
					MArtPixel.R(q8, a9 - 2, -h3 - 2, 24, h3 + 2, MArtPalette.PAL.ink)
					MArtPixel.R(q8, a9, -h3, 20, h3, S[2])
					MArtPixel.R(q8, a9, -h3, 20, 1, S[4])
					MArtPixel.R(q8, a9, -h3, 1, h3, S[3])
					MArtPixel.R(q8, a9 + 9, -h3 + 5, 3, 13, S[0])
					MArtPixel.R(q8, a9 + 5, -h3 + 9, 11, 3, S[0])
					if open:
						MArtPixel.P(q8, MArtPalette.PAL.ink, [a9 - 6, 0, a9 + 2, -5, a9 + 20, -5, a9 + 27, 0])
			return Things.put2(g, "tombs", x, y, 200, 70, _f7)
		"eyewall":
			return Things.eyewall(g, x, y, t)
		"spot":
			var a10 = MDataHistoria.SPOTS.get(o.get("id")).get("art")
			if JS.metodo(a10, "startsWith", ["g_"]):
				if on or o.get("gone"):
					Guinos.draw(g, a10, x, y, t, o)
			elif on:
				Things.spot(g, a10, x, y, t)
			return

static func put2(g = null, key = null, x = null, y = null, w = null, h = null, fn = null):
	var _t = big
	if not _t != null:
		Things.big = {}
		_t = big
	var m = _t
	if not m.get(key) != null:
		m[key] = Recursos.frame("g:" + key)
	if not m.get(key) != null:
		var _d = MArtPixel.mkCanvas(w, h)
		var c = _d[0]
		var q = _d[1]
		if Sprites.spy:
			Sprites.spy.call("g:" + key, c)
		q.translate(w / 2.0, h)
		fn.call(q)
		m[key] = c
	g.drawImage(m.get(key), x - w / 2.0, y - h)

static func rest(g = null, o = null, x = null, y = null, t = null):
	# seis velas: las que has encendido siguen ardiendo
	var lit2 = Campana.one((("desc:" + Campana.room.get("id")) + ":") + o.get("id"))
	var S = MArtPalette.PAL.steel
	var _f = func(q = null):
		MArtPixel.R(q, -23, -9, 46, 9, MArtPalette.PAL.ink)
		MArtPixel.R(q, -21, -7, 42, 7, S[2])
		MArtPixel.R(q, -21, -7, 42, 1, S[4])
		MArtPixel.R(q, -15, -14, 30, 6, MArtPalette.PAL.ink)
		MArtPixel.R(q, -13, -12, 26, 5, S[3])
		var _l = [9, 15, 11, 20, 13, 7]
		for i in _l.size():
			var h = _l[i]
			var a = -18 + i * 7
			MArtPixel.R(q, a - 1, -7 - h, 6, h, MArtPalette.PAL.ink)
			MArtPixel.R(q, a, -6 - h, 4, h, MArtPalette.PAL.bone[2])
			MArtPixel.R(q, a, -6 - h, 1, h, MArtPalette.PAL.bone[4])
	Things.put(g, "rest", x, y, _f)
	if not lit2:
		return
	var _l2 = [9, 15, 11, 20, 13, 7]
	for i2 in _l2.size():
		var h2 = _l2[i2]
		var a2 = x - 16 + i2 * 7
		var f = floori(t * 8 + i2 * 1.7) % 3
		MArtPixel.P(g, MArtPalette.PAL.ember[2], [a2 - 3, y - 7 - h2, a2 - 1 + f, y - 15 - h2 - f, a2 + 3, y - 7 - h2])
		MArtPixel.R(g, a2 - 1, y - 11 - h2, 2, 4, MArtPalette.PAL.ember[4])

static func eyewall(g = null, x = null, y = null, t = null):
	# el Durmiente: un párpado del tamaño de una casa
	var _f = func(q = null):
		var V = MArtPalette.PAL.violet
		for k in 4:
			var w = 172 - k * 13
			var h = 92 - k * 12
			var p = []
			var c = JS.at(["#0b0710", V[0], "#2a1636", V[1]], k)
			for i in 31:
				p.append_array([-w + i / 30.0 * w * 2, -112 - sin(i / 30.0 * PI) * h])
			for i2 in range(30, -1, -1):
				p.append_array([-w + i2 / 30.0 * w * 2, -112 + sin(i2 / 30.0 * PI) * h * 0.72])
			MArtPixel.P(q, c, p)
		for i3 in 30:
			var u = i3 / 29.0
			var a = -140 + u * 280
			var b = -112 + sin(u * PI) * 38
			if i3 < 29:
				MArtPixel.L(q, a, b, a + 9.6, -112 + sin((i3 + 1) / 29.0 * PI) * 38, 5, MArtPalette.PAL.ink)
			if i3 % 2:
				MArtPixel.L(q, a, b, a + (u - 0.5) * 22, b + 17 + sin(u * PI) * 12, 2, V[2])
		for i4 in 9:
			var a2 = -120 + i4 * 30
			MArtPixel.L(q, a2, -112 - sin((i4 + 1) / 10.0 * PI) * 58, a2 + 24, -114 - sin((i4 + 1.6) / 10.0 * PI) * 60, 1, V[2])
	Things.put2(g, "eye", x, y, 360, 230, _f)
	var u = JS.mod(t, 7) / 7.0
	if u < 0.12:
		var k = sin(u / 0.12 * PI)
		for i in 28:
			var a = -130 + i * 10 - 5
			MArtPixel.R(g, x + a, y - 112 + sin((a + 140) / 280.0 * PI) * 38 - k * 3, 10, 2 + k * 4, JS.at(MArtPalette.PAL.ember, 3 if k > 0.6 else 1))

static func spot(g = null, art = null, x = null, y = null, t = null):
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	var E = MArtPalette.PAL.ember
	var B = MArtPalette.PAL.bone
	if JS.eq(art, "brillo") or JS.eq(art, "alma"):
		var a = y - 24 + sin(t * 3) * 3
		var C = MArtPalette.PAL.violet if JS.eq(art, "alma") else E
		MArtPixel.star(g, C[1], x, a, 7, 17, 6, 3, t)
		MArtPixel.star(g, C[3], x, a, 4, 10, 6, 5, -t)
		MArtPixel.D(g, x, a, 2, "#ffffff")
		return
	if JS.eq(art, "canario"):
		var a2 = y - 14 - (3 if sin(t * 3) > 0.8 else 0)
		MArtPixel.P(g, MArtPalette.PAL.ink, [x - 9, a2, x - 3, a2 - 8, x + 5, a2 - 8, x + 11, a2 - 3, x + 4, a2 + 5, x - 4, a2 + 5])
		MArtPixel.P(g, E[3], [x - 7, a2, x - 2, a2 - 5, x + 4, a2 - 6, x + 5, a2, x + 2, a2 + 3, x - 3, a2 + 3])
		MArtPixel.R(g, x + 6, a2 - 3, 3, 2, E[1])
		MArtPixel.R(g, x + 2, a2 - 4, 1, 2, MArtPalette.PAL.ink)
		MArtPixel.L(g, x, a2 + 4, x, y, 1, E[1])
		return
	if floori(t * 2.2 + x) % 5 == 0:
		MArtPixel.star(g, E[4], x + 8, y - 20, 1, 6, 4, 1)
	var _f = func(q = null):
		if JS.eq(art, "cuerpo"):
			MArtPixel.P(q, MArtPalette.PAL.ink, [-30, 0, -28, -9, -8, -14, 16, -10, 30, -4, 30, 0])
			MArtPixel.P(q, W[2], [-20, -2, -18, -9, -4, -11, 12, -8, 14, -2])
			MArtPixel.L(q, 12, -4, 27, -3, 4, S[1])
			MArtPixel.D(q, -24, -6, 5, MArtPalette.PAL.dead[2])
			MArtPixel.P(q, W[1], [-32, -9, -20, -12, -18, -9, -30, -5])
			MArtPixel.R(q, -8, -1, 20, 2, MArtPalette.PAL.crimson[1])
		elif JS.eq(art, "jaula"):
			MArtPixel.O(q, 0, -20, 12, S[3], PI, MArtPixel.TAU_, 2)
			for i in range(-12, 13, 6):
				MArtPixel.R(q, i, -20, 2, 18, S[3])
			MArtPixel.R(q, -13, -3, 28, 3, S[2])
			MArtPixel.R(q, -13, -12, 28, 1, S[2])
			MArtPixel.O(q, 1, -34, 3, S[4])
		elif JS.eq(art, "libros"):
			var _l = [[MArtPalette.PAL.crimson[2], 0], [MArtPalette.PAL.violet[1], 6], [W[3], 12]]
			for i2 in _l.size():
				var _d = _l[i2]
				var c = _d[0]
				var h = _d[1]
				MArtPixel.R(q, -14 + i2 * 2, -7 - h, 27, 7, MArtPalette.PAL.ink)
				MArtPixel.R(q, -13 + i2 * 2, -6 - h, 25, 5, c)
				MArtPixel.R(q, 9 + i2 * 2, -5 - h, 3, 3, B[3])
		elif JS.eq(art, "sombreros"):
			for a3 in [-24, 0, 24]:
				MArtPixel.R(q, a3 - 1, -26, 3, 26, W[1])
				MArtPixel.P(q, MArtPalette.PAL.ink, [a3 - 12, -24, a3 - 6, -27, a3 - 5, -36, a3 + 6, -36, a3 + 7, -27, a3 + 13, -24, a3 + 12, -21, a3 - 11, -21])
				MArtPixel.P(q, W[2] if a3 else S[2], [a3 - 10, -23, a3 - 4, -26, a3 - 3, -34, a3 + 5, -34, a3 + 5, -26, a3 + 11, -23])
		elif JS.eq(art, "farol"):
			MArtPixel.R(q, -2, -30, 4, 30, W[1])
			MArtPixel.R(q, -8, -52, 16, 22, MArtPalette.PAL.ink)
			MArtPixel.R(q, -6, -50, 12, 18, "#2f5c3a")
			MArtPixel.R(q, -4, -47, 5, 12, "#4b8a42")
			MArtPixel.P(q, S[2], [-10, -52, 0, -60, 10, -52])
			MArtPixel.O(q, 0, -61, 4, S[3], 3, 6.3, 2)
		elif JS.eq(art, "chapa"):
			MArtPixel.P(q, MArtPalette.PAL.ink, [-7, 0, -8, -5, 0, -8, 8, -5, 7, 0])
			MArtPixel.P(q, E[3], [-5, -1, -6, -4, 0, -6, 6, -4, 5, -1])
			MArtPixel.R(q, -1, -5, 2, 2, E[4])
		elif JS.eq(art, "papel"):
			MArtPixel.P(q, MArtPalette.PAL.ink, [-10, 0, -11, -16, 9, -18, 11, -1])
			MArtPixel.P(q, B[3], [-8, -2, -9, -14, 7, -16, 9, -3])
			MArtPixel.O(q, 0, -9, 4, MArtPalette.PAL.earth[2])
			MArtPixel.L(q, -5, -4, 5, -5, 1, MArtPalette.PAL.earth[2])
		else:
			MArtPixel.P(q, MArtPalette.PAL.ink, [-8, -3, -8, -15, 0, -19, 8, -15, 8, -3, 0, 0])
			MArtPixel.P(q, E[2], [-6, -4, -6, -14, 0, -17, 6, -14, 6, -4, 0, -2])
			MArtPixel.R(q, -3, -12, 6, 2, E[0])
			MArtPixel.R(q, -3, -8, 6, 2, E[0])
	Things.put(g, "spot_" + JS.s(art), x, y, _f)

