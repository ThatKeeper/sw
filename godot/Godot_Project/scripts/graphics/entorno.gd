class_name Entorno
extends RefCounted
## EL SITIO RESPONDE. Lo que cuelga se balancea, lo que está cerca de un golpe tiembla, y cada suelo suelta lo suyo al pisarlo.
## Todo es de atrezo: ni frena, ni tapa, ni cambia el mapa. Los cacharros sueltos siguen en Destrozos; el aire, en Clima y Ambiente.
# «Entorno» en js/gfx/entorno.js

static var src = null
static var faroles = []
static var telas = []
static var sogas = []
static var golpes
static var cae = []
static var t = 0
static var andar
static var on:
	get:
		return _get_on()
static var todo:
	get:
		return _get_todo()


static func _arranca():
	golpes = {}
	andar = { d = 0 }


static func _get_on():
	return not not Perfiles.now != null and Perfiles.now.get("ia", NAN) > 0

static func _get_todo():
	return Perfiles.now.get("ia", NAN) > 1 if Perfiles.now != null else Perfiles.now

# el mismo golpe abre el mismo ángulo a una cadena larga que a una corta
static func ritmo(q = null):
	return sqrt(420.0 / (float(q.get("len", NAN)) / MArtPixel.A + 8)) * 0.13

# ---- Montaje: lo que el decorado ha dejado colgado ----
static func build():
	Entorno.src = Scenery.canvas
	golpes.clear()
	Entorno.faroles = []
	for l in JS.lista(Scenery.lamps):
		JS.put(l, "dy", 0)
		JS.put(l, "dx", 0)
		if JS.g(l, "top") != null:
			faroles.append({
				"l": l, "x": JS.num(JS.g(l, "x")) * MArtPixel.A, "y0": JS.g(l, "top"),
				"len": max(14, JS.num(JS.g(l, "y")) * MArtPixel.A - 12 - JS.num(JS.g(l, "top"))), "a": 0, "va": 0, "s": JS.num(JS.g(l, "i")) * 1.7,
			})
	Entorno.telas = (Decor.hangs if Decor.hangs != null else []).filter(func(q = null): return q.get("k") == "bandera").map(func(q = null): return JS.une([q, {"b": 0, "v": 0, "s": q.get("x", NAN) * 0.013}]))
	Entorno.sogas = (Decor.hangs if Decor.hangs != null else []).filter(func(q = null): return q.get("k") == "soga").map(func(q = null): return JS.une([q, {"a": 0, "va": 0, "s": q.get("x", NAN) * 0.03}]))

static func cerca(x = null, y = null, m = 80):
	if m == null:
		m = 80
	return x > Juego.cam.get("x", NAN) - m and x < Juego.cam.get("x", NAN) + Vista.w + m and JS.gt(y, Juego.cam.get("y", NAN) - m) and JS.lt(y, Juego.cam.get("y", NAN) + Vista.h + m)

static func tick(dt = null):
	if not JS.eq(src, Scenery.canvas):
		Entorno.build()
	Entorno.t += dt
	for k in golpes:
		var v = golpes[k]
		if v.get("t", NAN) - dt > 0:
			v.t = v.get("t") - dt
		else:
			golpes.erase(k)
	var on2 = on
	var W = Ambiente.wind
	var t2 = t
	var p = Juego.player
	var _f_pend = func(q = null, x = null, y = null, len_ = null, peso = null):
		# péndulo: gravedad, roce, viento a rachas y ondas de choque
		var raro = Anomalias.tuerce(x * MArtPixel.A, JS.num(y) * MArtPixel.A)
		q.va = q.get("va") + (-sin(q.get("a", NAN) - raro) * 420 / (float(len_) / MArtPixel.A + 8) - q.get("va", NAN) * 0.75 + W * (0.45 + 0.55 * sin(t2 * 1.3 + q.get("s", NAN))) * 0.55 / peso + Ambiente.push(x, y) * 4 / peso) * dt
		q.a = MWorld.clamp(q.get("a", NAN) + q.get("va", NAN) * dt, -1.1, 1.1)
	var pend = _f_pend
	for q2 in faroles:
		var x2 = float(q2.get("x", NAN)) / MArtPixel.A
		if not Entorno.cerca(x2, JS.g(q2.get("l"), "y")):
			continue
		if not on2:
			JS.put(q2.get("l"), "dy", 0)
			JS.put(q2.get("l"), "dx", 0)
			q2.va = JS.g(q2.get("l"), "dx")
			q2.a = q2.get("va")
			continue
		pend.call(q2, x2, JS.g(q2.get("l"), "y"), q2.get("len"), 1.6)
		var n = q2.get("len", NAN) + 12
		JS.put(q2.get("l"), "dx", float(floori(sin(q2.get("a", NAN)) * n + 0.5)) / MArtPixel.A)
		JS.put(q2.get("l"), "dy", float(floori(JS.num(JS.mas(q2.get("y0"), cos(q2.get("a", NAN)) * n)) - JS.num(JS.g(q2.get("l"), "y")) * MArtPixel.A + 0.5)) / MArtPixel.A)
		if p and abs(p.vx) > 300 and abs(p.x - x2) < 9 and JS.lt(p.y - 34, JS.g(q2.get("l"), "y")) and JS.gt(p.y, JS.num(JS.g(q2.get("l"), "y")) - 6):
			q2.va = q2.get("va") + sign(p.vx) * dt * 14
	for q3 in sogas:
		var x3 = q3.get("x", NAN) / MArtPixel.A
		var y2 = float(q3.get("y", NAN)) / MArtPixel.A
		if not Entorno.cerca(x3, y2):
			continue
		if not on2:
			q3.va = 0
			q3.a = 0
			continue
		pend.call(q3, x3, y2 + float(q3.get("len", NAN)) / MArtPixel.A, q3.get("len"), 0.3)
		if p and abs(p.x - x3) < 8 and JS.gt(p.y, y2) and p.y - 28 < y2 + float(q3.get("len", NAN)) / MArtPixel.A + 8:
			q3.va = q3.get("va") + MWorld.clamp(p.vx / 40.0, -5, 5) * dt
	for q4 in telas:
		var x4 = q4.get("x", NAN) / MArtPixel.A
		var y3 = float(q4.get("y", NAN)) / MArtPixel.A
		if not Entorno.cerca(x4, y3):
			continue
		var f = Ambiente.push(x4, y3) * 10 + (p.vx / 40.0 if p and abs(p.x - x4 - 8) < 14 and abs(p.y - y3 - 30) < 30 else 0)
		q4.v = q4.get("v") + (f * 7 - q4.get("b", NAN) * 40 - q4.get("v", NAN) * 4) * dt
		q4.b = MWorld.clamp(q4.get("b", NAN) + q4.get("v", NAN) * dt, -2, 2)
	if cae.size():
		for c in cae:
			c.t = c.get("t") - dt
		for c2 in cae:
			if c2.get("t", NAN) <= 0:
				Motas.fan(0 if c2.get("p") else 2, 2 if c2.get("p") else 3, c2.get("x"), c2.get("y"), PI / 2.0, 0.5, 60 if c2.get("p") else 34, 1.2, c2.get("c"), 1.8 if c2.get("p") else 3.2)
		Entorno.cae = cae.filter(func(c3 = null): return c3.get("t", NAN) > 0)
	var A1 = andar
	if on2 and p and not p.dead and Juego.mode == "play" and p.ground and abs(p.vx) > 40:
		A1.d = A1.get("d") + abs(p.vx) * dt
		if p.slide > 0:
			if A1.get("d", NAN) > 7:
				A1.d = 0
				Entorno.roza(p.x - sign(p.vx) * 6, p.y, -sign(p.vx), min(1.6, abs(p.vx) / 260.0))
		elif A1.get("d", NAN) > (27 if abs(p.vx) > 150 else 40):
			A1.d = 0
			Entorno.pisa(p.x - sign(p.vx) * 3, p.y, -sign(p.vx), min(1, abs(p.vx) / 230.0))

# ---- Suelos ----
static func polvo():
	var B = Decor.biome
	return [B.get("rock")[3], B.get("rock")[4], B.get("crust")[1]] if B != null else [MArtPalette.PAL.sand[2], MArtPalette.PAL.sand[3], MArtPalette.PAL.earth[4]]

static func bajo(x = null, y = null):
	var c = floori(float(x) / MWorld.T)
	var r = floori(float(y + 3) / MWorld.T)
	var t2 = Mundo.at(c, r)
	if t2 == MWorld.OOZE or Mundo.at(c, r - 1) == MWorld.OOZE:
		return ["agua"]
	var tile = Mundo.at(c + (1 if JS.mod(x, MWorld.T) > 8 else -1), r) if t2 == MWorld.AIR else t2
	return [Materia.of(tile), Clima.fuera and Clima.mojado > 0.35 and Clima.suelo(x) == r]

static func gotas(x = null, y = null, n = null, d = null):
	var hot = Materia.hot
	Motas.fan(1 if hot else 4, n, x, y - 1, -PI / 2.0 + d * 0.5, 0.7, 90 + n * 6, 0.45, [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[3]] if hot else ["#6d7a94", "#8d99b4", "#aab4c8"], 1.6)

# Un paso: d hacia dónde salta la tierra, k con qué fuerza
static func pisa(x = null, y = null, d = null, k = null):
	if Juego.mode != "play":
		return
	var _d = Entorno.bajo(x, y)
	var m = JS.at(_d, 0)
	var wet = JS.at(_d, 1)
	var K = Entorno.polvo()
	var M = Motas
	var a = -PI / 2.0 + d * 0.9
	if JS.eq(m, "agua") or wet:
		return Entorno.gotas(x, y, 3 + k * 4, d)
	match m:
		"tierra":
			M.fan(2, 1 + k * 2, x, y - 1, a, 0.5, 34 * k + 8, 0.6, K, 2.6)
			if k > 0.6:
				M.fan(4, 2, x, y - 1, a, 0.5, 90, 0.5, K, 1.2)
		"ceniza":
			M.fan(6, 2 + k * 4, x, y - 1, a, 0.9, 46, 1.6, [K[1], "#cfd0be"], 1.5)
			M.fan(2, 1 + k, x, y - 1, a, 0.5, 26, 0.7, K, 2.6)
		"madera":
			if k > 0.5:
				M.fan(2, 1, x, y - 1, a, 0.4, 20, 0.4, [MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4]], 1.8)
		"metal":
			if k > 0.8 and MArtPixel.vr.call() < 0.25:
				M.fan(1, 1, x, y - 1, a, 0.4, 120, 0.2, [MArtPalette.PAL.ember[3]], 1.2)
		_:
			if k > 0.5:
				M.fan(2, 1, x, y - 1, a, 0.4, 24, 0.5, K, 2)

# Arrastre: derrape, frenazo, cuerpo que patina
static func roza(x = null, y = null, d = null, k = null):
	var _d = Entorno.bajo(x, y)
	var m = JS.at(_d, 0)
	var wet = JS.at(_d, 1)
	var K = Entorno.polvo()
	var M = Motas
	var a = -PI / 2.0 + d * 1.05
	if JS.eq(m, "agua") or wet:
		Entorno.gotas(x, y, 5 + k * 4, d)
		return
	if JS.eq(m, "metal"):
		M.fan(1, 3 * k + 1, x, y - 1, a, 0.35, 230, 0.3, [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]], 1.7)
		Luces.spark(x, y - 3, 60, MArtPalette.PAL.ember[3], 0.35, 0.08)
	elif JS.eq(m, "madera"):
		M.fan(0, 1 + k, x, y - 1, a, 0.4, 120, 0.5, [MArtPalette.PAL.wood[4], MArtPalette.PAL.wood[5]], 1.6)
		M.fan(2, 1, x, y - 1, a, 0.4, 40, 0.5, [MArtPalette.PAL.wood[3]], 2.4)
	elif JS.eq(m, "ceniza"):
		M.fan(6, 5 * k, x, y - 1, a, 0.6, 90, 1.7, [K[1], "#cfd0be"], 1.6)
		M.fan(2, 2, x, y - 1, a, 0.4, 60, 0.8, K, 3.6)
	elif JS.eq(m, "loza"):
		M.fan(3, 1, x, y - 1, a, 0.5, 90, 0.4, ["#8fb0a8"], 1)
	else:
		M.fan(2, 2 + k, x, y - 1, a, 0.4, 62, 0.75, K, 3.4)
		M.fan(4, 2, x, y - 1, a, 0.4, 130, 0.5, K, 1.3)

# Caída: v es la velocidad con que se llega al suelo
static func aterriza(x = null, y = null, v = null):
	if not on:
		return
	var k = MWorld.clamp((v - 160) / 420.0, 0.15, 1.3)
	var _d = Entorno.bajo(x, y)
	var m = JS.at(_d, 0)
	var wet = JS.at(_d, 1)
	for d in [-1, 1]:
		var i = 0
		while i < (1 if JS.eq(m, "agua") or wet else 1 + k * 2):
			Entorno.pisa(x + d * (4 + i * 3), y, d * 1.3, min(1, 0.6 + k))
			i += 1
	Ambiente.gust(x, y, 30 + k * 34, 0.25 + k * 0.3)
	if k > 0.75:
		Entorno.temblor(x, y, 44, k * 0.35)
	if JS.eq(m, "metal"):
		Sonido.play("casing")

# ---- Golpes ----
# Onda en el lugar: balancea, hace temblar, y del techo cae lo que estaba a punto de caer
static func temblor(x = null, y = null, r = null, k = null):
	if not on:
		return
	var R = r * 3
	var _f_emp = func(q = null, qx = null, qy = null, f = null):
		var d = JS.hypot(qx - x, JS.num(qy) - y)
		if d < R:
			q.va = q.get("va") + sign(qx - x if qx - x else 1) * (1 - d / R) * k * f * Entorno.ritmo(q)
	var emp = _f_emp
	for q2 in faroles:
		emp.call(q2, float(q2.get("x", NAN)) / MArtPixel.A, JS.g(q2.get("l"), "y"), 5)
	for q3 in sogas:
		emp.call(q3, q3.get("x", NAN) / MArtPixel.A, float(q3.get("y", NAN)) / MArtPixel.A + float(q3.get("len", NAN)) / MArtPixel.A, 6)
	Destrozos.sacude(x, y, R, k)
	for g in Mundo.gates if Mundo.gates != null else []:
		var d2 = JS.hypot(JS.num(JS.mas(JS.mas(g.get("c0"), g.get("c1")), 1)) * 8 - x, JS.num(JS.mas(JS.mas(g.get("r0"), g.get("r1")), 1)) * 8 - y)
		if d2 < R:
			Entorno.vibra(g, k * (1 - d2 / R) + 0.2)
	for o in Mundo.objs:
		if o.get("k") == "door" and JS.hypot(o.get("x", NAN) - x, o.get("y", NAN) - 14 - y) < R:
			Entorno.vibra(o, k)
	if not todo:
		return
	var C = Entorno.polvo()
	var i = 0
	var n = 0
	while i < 26 and n < 9 * k:
		var c = floori((x + MArtPixel.vrnd(-R, R)) / MWorld.T)
		var f2 = floori(float(y) / MWorld.T)
		while f2 > 0 and not JS.at(MWorld.SOLID, Mundo.at(c, f2)):
			f2 -= 1
		if f2 <= 0 or float(y) / MWorld.T - f2 > 14:
			i += 1
			continue
		n += 1
		cae.append({
			x = c * MWorld.T + MArtPixel.vr.call() * MWorld.T, y = (f2 + 1) * MWorld.T + 2,
			t = 0.03 + (float(y) / MWorld.T - f2) * 0.012 + MArtPixel.vr.call() * 0.25, p = MArtPixel.vr.call() < 0.35, c = C,
		 })
		i += 1
	if cae.size() > 40:
		JS.empalma(cae, 0, cae.size() - 40, [])

static func vibra(o = null, k = 1):
	if k == null:
		k = 1
	var q = golpes.get(o)
	if q != null:
		q.t = max(q.get("t", NAN), 0.3)
		q.k = min(1.4, q.get("k", NAN) + k * 0.5)
	else:
		JS.mete(golpes, o, { t = 0.36, k = min(1.4, k) })

# Cuánto se mueve ahora mismo una puerta o verja, en píxeles
static func temblon(o = null):
	var q = golpes.get(o)
	return floori(sin(q.get("t", NAN) * 95) * 3 * q.get("k", NAN) * q.get("t", NAN) / 0.36 + 0.5) if q != null else 0

# Una bala que pega en una verja o cruza por delante de una puerta, un farol o unas matas
static func choca(x = null, y = null, tile = null):
	if on and tile == MWorld.GATE:
		for g in Mundo.gates if Mundo.gates != null else []:
			if JS.gt(x, JS.num(g.get("c0")) * MWorld.T - 4) and JS.lt(x, JS.num(JS.mas(g.get("c1"), 1)) * MWorld.T + 4) and JS.gt(y, JS.num(g.get("r0")) * MWorld.T - 4) and JS.lt(y, JS.num(JS.mas(g.get("r1"), 1)) * MWorld.T + 4):
				Entorno.vibra(g, 0.6)

static func ray(x0 = null, y0 = null, x1 = null, y1 = null, k = null):
	if not on:
		return
	var dx = x1 - x0
	var dy = y1 - y0
	var _t = JS.hypot(dx, dy)
	var n = _t if _t else 1
	var ux = float(dx) / n
	var uy = float(dy) / n
	var _f_da = func(x = null, y = null, r = null):
		var u = (JS.num(x) - x0) * ux + (JS.num(y) - y0) * uy
		return u > 0 and u < n and abs((JS.num(x) - x0) * uy - (JS.num(y) - y0) * ux) < r
	var da = _f_da
	for q in faroles:
		var x2 = JS.mas(JS.g(q.get("l"), "x"), JS.g(q.get("l"), "dx"))
		var y2 = JS.mas(JS.g(q.get("l"), "y"), JS.g(q.get("l"), "dy"))
		if da.call(x2, y2, 5):
			q.va = q.get("va") + ux * 4 * min(2, k) * Entorno.ritmo(q)
			Motas.fan(1, 6, x2, y2, atan2(-uy, -ux), 0.7, 220, 0.3, [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]], 1.8)
			Sonido.play("clang")
		elif da.call(float(q.get("x", NAN)) / MArtPixel.A, float(JS.num(JS.mas(q.get("y0"), q.get("len", NAN) / 2.0))) / MArtPixel.A, 3):
			q.va = q.get("va") + ux * 1.6 * Entorno.ritmo(q)
	for q2 in sogas:
		if da.call(q2.get("x", NAN) / MArtPixel.A, (q2.get("y", NAN) + q2.get("len", NAN) * 0.7) / MArtPixel.A, 7):
			q2.va = q2.get("va") + ux * 4 * min(2, k) * Entorno.ritmo(q2)
	for q3 in telas:
		if da.call(q3.get("x", NAN) / MArtPixel.A + 9, float(q3.get("y", NAN)) / MArtPixel.A + 11, 13):
			q3.v = q3.get("v") + ux * 9
			Motas.fan(6, 3, q3.get("x", NAN) / MArtPixel.A + 9, float(q3.get("y", NAN)) / MArtPixel.A + 11, atan2(uy, ux), 0.6, 80, 0.9, [q3.get("c"), MArtPalette.PAL.crimson[0]], 1.6)
	for o in Mundo.objs:
		if o.get("k") == "door" and da.call(o.get("x"), o.get("y", NAN) - 14, 13):
			Entorno.vibra(o, 0.5 * k)
			Motas.fan(0, 5, o.get("x"), y0 + (o.get("x", NAN) - x0) * (uy / (ux if ux else 1.0e-3)), atan2(-uy, -ux), 0.7, 150, 0.7, [MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4]], 2)
	for q4 in Ambiente.plants:
		if Entorno.cerca(q4.get("x"), q4.get("y"), 0) and da.call(q4.get("x"), q4.get("y", NAN) + (-3 if q4.get("k") == "mata" else q4.get("h", NAN) / MArtPixel.A / 2.0), 5 if q4.get("k") == "mata" else 7):
			q4.v = q4.get("v") + ux * 14
			if q4.get("k") == "mata":
				Motas.fan(6, 2, q4.get("x"), q4.get("y", NAN) - 4, -1.57, 1, 60, 0.8, q4.get("c"), 1.4)

# ---- Dibujo ----
static func draw(g = null, inside = null):
	for q in faroles:
		var l = q.get("l")
		var x = floori(JS.num(JS.mas(JS.g(l, "x"), JS.g(l, "dx"))) * MArtPixel.A + 0.5)
		var y = floori(JS.num(JS.mas(JS.g(l, "y"), JS.g(l, "dy"))) * MArtPixel.A + 0.5)
		if not inside.call(x, y, 60 + q.get("len", NAN)):
			continue
		MArtPixel.L(g, q.get("x"), q.get("y0"), x, y - 12, 1, MArtPalette.PAL.ink)
		MArtPixel.L(g, q.get("x", NAN) + 1, q.get("y0"), x + 1, y - 12, 1, MArtPalette.PAL.steel[1])
		Scenery.lantern(g, x, y)
		if JS.gt(JS.g(l, "apaga"), 0.55):
			MArtPixel.R(g, x - 3, y - 5, 7, 8, MArtPalette.PAL.ember[0])
			MArtPixel.R(g, x - 1, y - 2, 3, 3, MArtPalette.PAL.ember[1])
	for q2 in sogas:
		if not inside.call(q2.get("x"), q2.get("y", NAN) + q2.get("len", NAN), q2.get("len", NAN) + 20):
			continue
		var x2 = q2.get("x")
		var y2 = q2.get("y")
		var n = JS.ent(q2.get("len", NAN) / 6.0)
		for i in range(1, n + 1):
			var a = q2.get("a", NAN) * (0.5 + float(i) / n * 0.5)
			var nx = x2 + sin(a) * 6
			var ny = y2 + cos(a) * 6
			MArtPixel.L(g, x2, y2, nx, ny, 2, MArtPalette.PAL.sand[2] if i & 1 else MArtPalette.PAL.sand[1])
			x2 = nx
			y2 = ny
		if q2.get("lazo"):
			MArtPixel.O(g, x2 + sin(q2.get("a", NAN)) * 7, y2 + 7, 8, MArtPalette.PAL.sand[3], 0, MArtPixel.TAU_, 2)
	var w = Ambiente.wind
	for q3 in telas:
		if not inside.call(q3.get("x"), q3.get("y"), 60):
			continue
		var f = MWorld.clamp(w * 0.5 + q3.get("b", NAN), -2.2, 2.2)
		var s = -1 if f < -0.35 else 1
		var F = min(1, 0.35 + abs(f) * 0.6)
		var W2 = 34
		var last = 0
		for i2 in W2:
			var u = float(i2) / W2
			var h = 44 - abs(sin(u * 7 + 1)) * 6 * u
			var dy = sin(t * (2.4 + abs(w) * 1.6) - u * 5 + q3.get("s", NAN) * 9) * u * (2 + abs(w) * 2.4) + (1 - F) * u * 17
			var x3 = q3.get("x", NAN) + 2 * s + i2 * s * (0.45 + F * 0.55)
			var y3 = q3.get("y", NAN) + dy
			if floori(x3 + 0.5) == last:
				continue
			last = floori(x3 + 0.5)
			MArtPixel.R(g, x3, y3 - 1, 1, h + 2, MArtPalette.PAL.ink)
			MArtPixel.R(g, x3, y3, 1, h, MArtPalette.PAL.crimson[0] if dy - sin(t * (2.4 + abs(w) * 1.6) - (u - 0.06) * 5 + q3.get("s", NAN) * 9) * u * 3 > 1 else q3.get("c"))
			if i2 % 9 == 4 and i2 < 30:
				MArtPixel.R(g, x3, y3 + 14, 1, 13, MArtPalette.PAL.bone[1])
			if i2 > 10 and i2 < 24 and i2 % 9 != 4:
				MArtPixel.R(g, x3, y3 + 16 + i2 % 3, 1, 7, MArtPalette.PAL.bone[2])

static func clear():
	Entorno.src = null
	Entorno.cae = []
	golpes.clear()

