class_name Bestiario
extends RefCounted
## BESTIARIO de la campaña. Mismas reglas que characters.js: mirando a la derecha, pies en (0, 0), píxeles de arte.
## Beasts.frame(enemigo, reloj) -> [clave de caché, función de dibujo, opciones de horneado].
# «Beasts» en js/art/bestiario.js

static var has_
static var BASE


static func _arranca():
	has_ = {
		bandit = 1, pistolero = 1, heavy = 1, hunter = 1, miner = 1, digger = 1, stalker = 1, experiment = 1, damned = 1, wraith = 1, guardian = 1, abom = 1,
		cuervo = 1, horror = 1, custodio = 1,
	 }


static func _arranca_MArtJefesSeis():
	BASE = { throw = "idle", cast = "idle", scream = "idle", slam = "wind", slam2 = "lunge", crouch = "duck", brace = "duck", charge = "run", leap = "air" }


static func _arranca_MArtBestiarioConfines():
	pass


static func _arranca_MArtJefes():
	pass


static func _arranca_MArtBestiarioLinea():
	pass


static func frame(e = null, t = null):
	var mv = abs(e.get("vx")) > 8 and e.get("ground")
	var st = e.get("st")
	var ph = func(n = null): return (floori(e.get("anim") / MArtPixel.TAU_ * n) % n + n) % n
	var slow = floori((t + e.get("x") * 0.01) * 4) % 4
	var hurt = e.get("stun") > 0.1
	var broken = JS.gt(e.get("broken"), 0)
	var k = e.get("kind")
	var aimed = func(): return floori(atan2(sin(e.get("aim") if e.get("aim") else 0), cos(e.get("aim") if e.get("aim") else 0) * e.get("dir")) / 0.12 + 0.5)
	var big = JS.eq(k, "abom") or JS.eq(k, "horror") or JS.eq(k, "custodio") or JS.eq(k, "ventura") or JS.eq(k, "guardian") or JS.eq(k, "sujeto") or JS.eq(k, "maquinista")
	var a = ["broken" if broken else "hurt" if hurt else (e.get("pose") if e.get("pose") else {
		windup = "wind", lunge = "lunge", rest = "rest", aim = "aim", duck = "duck", reload = "reload", roll = "roll", throwUp = "throw", swingUp = "up",
		swing = "swing", open = "open", lassoUp = "up2", lasso = "aim", down = "down", digUp = "dig", burst = "dig", hang = "hang", dropUp = "hang2",
		drop = "drop", climb = "drop", castUp = "cast", chargeUp = "brace", charge = "charge", scream = "scream", blink = "blink", slamUp = "slam",
		leapUp = "crouch", leap = "leap", duel = "duel", roar = "scream", dive = "dive", rise = "dive", fase = "cast", tollUp = "toll", summon = "cast",
	 }.get(st))]
	var f = [0]
	if not a[0]:
		a[0] = "air" if not e.get("ground") and not MEnemies.KINDS.get(JS.k(k)).get("fly") else "run" if mv else "idle"
		f[0] = ph.call(8) if a[0] == "run" else slow
	elif e.get("pose") and a[0] == "run":
		f[0] = floori(t * 18) % 8
	elif ["roll", "charge", "leap"].has(a[0]):
		f[0] = floori(t * 16) % 4
	elif ["open", "reload", "rest", "duck", "cast", "scream", "toll", "hang", "swing", "broken", "duel"].has(a[0]):
		f[0] = slow
	if JS.eq(k, "cuervo") and a[0] == "leap":
		a[0] = "aim"
		f[0] = 1
	if JS.eq(k, "cuervo") and a[0] == "cast":
		a[0] = "aim"
	if JS.eq(k, "heavy") and a[0] == "up":
		a[0] = "aim"
	var aim = MWorld.clamp(aimed.call(), -13, 13) if a[0] == "aim" else 0
	var v = min(3, e.get("phase") if e.get("phase") else 1) if JS.eq(k, "horror") or JS.eq(k, "falsario") or JS.eq(k, "sujeto") or JS.eq(k, "maquinista") else 1 if JS.eq(k, "miner") and e.get("up") else 0
	var solid = 1 if JS.eq(k, "wraith") and not e.get("solid") else 0
	return [
		(((JS.s(JS.mas(JS.mas(k, a[0]), f[0])) + ",") + JS.s(aim)) + ("v" + JS.s(v) if v else "")) + ("s" if solid else ""),
		func(g = null): return JS.metodo(Bestiario, k, [g, a[0], f[0], aim * 0.12, v if v else solid]),
		{ big = true } if big else { line = MArtPalette.PAL.violet[0], rim = MArtPalette.PAL.violet[4] } if JS.eq(k, "wraith") else { rim = MArtPalette.PAL.crimson[4] } if JS.eq(k, "traidor") else {},
	]

# --- Esqueleto común de los vivos ---
# o: tinte de abrigo, pantalón, altura extra. Devuelve anclas para brazos, cabeza y arma.
static func body(g = null, a = null, f = null, o = null):
	var t = f / 8.0 * MArtPixel.TAU_
	var C = JS.g(o, "coat")
	var U = JS.g(o, "pants") if JS.g(o, "pants") != null else [MArtPalette.PAL.earth[1], MArtPalette.PAL.earth[2]]
	var low = a == "duck" or a == "reload"
	var kneel = a == "broken" or a == "down"
	var H = JS.g(o, "tall") if JS.g(o, "tall") else 0
	var _t5
	if low:
		_t5 = 13
	else:
		var _t4
		if kneel:
			_t4 = 15
		else:
			var _t3
			if a == "run":
				_t3 = abs(sin(t)) * -3
			else:
				var _t2
				if a == "open" or a == "rest":
					_t2 = 3 + (int(f) & 1)
				else:
					var _t = JS.at([0, 1, 1, 0], f)
					_t2 = _t if _t else 0
				_t3 = _t2
			_t4 = _t3
		_t5 = _t4
	var c = _t5
	var ln = -7 if a == "hurt" else 5 if a == "broken" else 10 if a == "lunge" else -5 if a == "wind" else 4 if a == "run" else 6 if a == "open" or a == "rest" else 0
	var hip = -21 - H * 0.6 + c
	var sy = -40 - H + c
	var sx = ln
	var r = MArtCharacters.step(t, 13, 9) if a == "run" else [8, -9] if a == "air" else [16, 0] if a == "lunge" else [10, 0] if low else [10, 0] if kneel else [9, 0] if a == "aim" else [6, 0]
	var b = MArtCharacters.step(t + PI, 13, 9) if a == "run" else [-8, -2] if a == "air" else [-14, 0] if a == "lunge" else [-11, 0] if low or kneel else [-10, 0] if a == "aim" else [-6, 0]
	if JS.g(o, "tail"):
		MArtPixel.P(g, C[0], [sx - 7, sy + 8, 5, hip] + MArtCharacters.rag(4, hip + 13 + H * 0.4 - c * 0.6, -13 - (6 if a == "run" else 0), hip + 15 + H * 0.4 - c * 0.6, 5, 3, f) + [-8, hip])
	MArtCharacters.thinLeg(g, -2, hip, b, 10 + H * 0.3, U[0], U[0], JS.g(o, "boot") if JS.g(o, "boot") else MArtPalette.PAL.wood[0], MArtPalette.PAL.wood[2], 6)
	MArtCharacters.thinLeg(g, 3, hip, r, 10 + H * 0.3, U[1], U[0], JS.g(o, "boot") if JS.g(o, "boot") else MArtPalette.PAL.wood[1], MArtPalette.PAL.wood[3], 6)
	return { c = c, ln = ln, hip = hip, sx = sx, sy = sy, hx = sx + 4 + ln * 0.15, hy = sy - 9, C = C, f = f, t = t }

static func arm(g = null, x = null, y = null, hx = null, hy = null, c = null, w = 6, side = -1):
	if w == null:
		w = 6
	if side == null:
		side = -1
	var _d = MArtPixel.joint(x, y, hx, hy, 12, side)
	var ex = _d[0]
	var ey = _d[1]
	MArtPixel.limb(g, c, x, y, w, ex, ey, w - 1)
	MArtPixel.limb(g, c, ex, ey, w - 1, hx, hy, w - 2)
	MArtPixel.D(g, hx, hy, 2.5, MArtPalette.PAL.skin[2])

static func head(g = null, x = null, y = null, skin = null):
	if skin == null:
		skin = MArtPalette.PAL.skin
	MArtPixel.P(g, skin[1], [x - 5, y - 7, x + 4, y - 8, x + 8, y - 3, x + 5, y - 2, x + 5, y + 3, x + 1, y + 5, x - 4, y + 3])
	MArtPixel.P(g, skin[2], [x + 2, y - 6, x + 7, y - 3, x + 4, y - 1])
	MArtPixel.R(g, x + 3, y - 4, 2, 2, MArtPalette.PAL.ink)

static func gunShape(g = null, x = null, y = null, an = null, l = 18, c = null):
	if l == null:
		l = 18
	if c == null:
		c = MArtPalette.PAL.steel
	var q = func(...p: Array): return MArtPixel.spin(p, an, x, y)
	MArtPixel.P(g, MArtPalette.PAL.wood[3], q.call(-3, -2, 2, -1, 0, 7, -6, 7))
	MArtPixel.P(g, c[2], q.call(-2, -5, 7, -5, 7, 2, -1, 2))
	MArtPixel.P(g, c[3], q.call(5, -5, l, -5, l, -2, 5, -2))
	MArtPixel.P(g, c[4], q.call(5, -5, l, -5, l, -4, 5, -4))

# Bandido fronterizo: sarape a rayas, sombrero de paja ancho y pañuelo hasta los ojos
static func bandit(g = null, a = null, f = null, aim = null):
	var M = MArtBestiario.DYE.mostaza
	var V = MArtBestiario.DYE.verde
	var q = Bestiario.body(g, a, f, { coat = V, pants = [MArtPalette.PAL.earth[0], MArtPalette.PAL.earth[2]] })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy")
	var low = a == "duck" or a == "reload"
	if a != "aim" and a != "reload":
		Bestiario.arm(g, sx - 6, sy + 3, sx - 7 + (sin(q.get("t", NAN)) * 6 if a == "run" else 0), hip + 2, V[0])
	MArtPixel.P(g, V[1], [sx - 8, sy - 1, sx + 5, sy - 2, 7, hip + 2, -7, hip + 3])
	MArtPixel.P(g, M[1], [sx - 6, sy - 3, sx + 6, sy - 4, sx + 10, sy + 5, 10, hip - 2] + MArtCharacters.rag(9, hip + 4, -11, hip + 5, 6, 2.5, f) + [sx - 11, sy + 7])
	MArtPixel.P(g, M[0], [sx - 6, sy - 3, sx - 2, sy - 3, -4, hip + 4, -11, hip + 5, sx - 11, sy + 7])
	for _d in [[8, V[2]], [12, MArtPalette.PAL.bone[2]], [16, V[1]]]:
		var u = _d[0]
		var c = _d[1]
		MArtPixel.L(g, sx - 10, sy + u, sx + 9, sy + u - 2, 1 if c == MArtPalette.PAL.bone[2] else 2, c)
	Bestiario.head(g, hx, hy)
	MArtPixel.P(g, MArtBestiario.DYE.rojo[1], [hx - 5, hy - 3, hx + 7, hy - 3, hx + 6, hy + 2, hx + 2, hy + 7, hx - 5, hy + 4])
	MArtPixel.L(g, hx - 5, hy, hx - 10, hy + 4, 2, MArtBestiario.DYE.rojo[1])
	var S = MArtPalette.PAL.sand
	MArtPixel.P(g, S[2], [hx - 8, hy - 7, hx - 5, hy - 17, hx + 1, hy - 20, hx + 5, hy - 16, hx + 8, hy - 7])
	MArtPixel.P(g, S[3], [hx + 1, hy - 19, hx + 5, hy - 16, hx + 7, hy - 8, hx + 2, hy - 8])
	MArtPixel.R(g, hx - 7, hy - 10, 14, 2, V[0])
	MArtPixel.P(g, S[2], [hx - 21, hy - 10, hx - 13, hy - 6, hx + 11, hy - 6, hx + 21, hy - 11, hx + 17, hy - 4, hx - 15, hy - 3])
	MArtPixel.L(g, hx - 15, hy - 6, hx + 14, hy - 7, 1, S[4])
	if a == "reload":
		Bestiario.gunShape(g, sx + 12, sy + 9, 0.9, 16)
		Bestiario.arm(g, sx + 3, sy + 4, sx + 12, sy + 9, V[2])
		Bestiario.arm(g, sx, sy + 5, sx + 15 - (int(f) & 1) * 5, sy + 3 + (int(f) & 1) * 5, V[1])
	else:
		var an = aim if a == "aim" else -2.2 if a == "wind" else 0.1 if a == "lunge" else -1 if a == "hurt" else 0.7
		var l = 20 if a == "aim" else 15
		var x = sx + 3 + cos(an) * l
		var y = sy + 5 + sin(an) * l
		Bestiario.gunShape(g, x, y, aim if a == "aim" else an)
		Bestiario.arm(g, sx + 3, sy + 4, x, y, V[2])
		if a == "aim":
			Bestiario.arm(g, sx - 4, sy + 4, x - 3, y + 3, V[1], 5)
	if low:
		return

# Pistolero: guardapolvo largo, ala plana, dos revólveres
static func pistolero(g = null, a = null, f = null, aim = null):
	if a == "roll":
		return Bestiario.ball(g, f, MArtBestiario.DYE.gris, MArtBestiario.DYE.azul)
	var C = MArtBestiario.DYE.gris
	var q = Bestiario.body(g, a, f, { coat = C, pants = [MArtBestiario.DYE.negro[1], MArtBestiario.DYE.negro[2]], tall = 5, tail = 1 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy")
	MArtPixel.P(g, C[1], [sx - 8, sy - 1, sx + 5, sy - 2, sx + 8, sy + 6, 7, hip, 11, hip + 14, 5, hip + 13, 3, hip - 2, -3, hip + 12] + MArtCharacters.rag(-4, hip + 17, -13, hip + 16, 3, 3, f) + [-9, hip, sx - 10, sy + 7])
	MArtPixel.P(g, MArtBestiario.DYE.azul[1], [sx + 1, sy, sx + 5, sy - 1, 6, hip, 1, hip + 1])
	MArtPixel.L(g, sx + 3, sy + 1, 3, hip, 1, MArtPalette.PAL.sand[3])
	MArtPixel.P(g, C[2], [sx + 4, sy - 1, sx + 8, sy + 6, 9, hip, 7, hip])
	MArtPixel.P(g, MArtPalette.PAL.wood[2], [-8, hip - 2, 8, hip - 5, 8, hip - 1, -8, hip + 2])
	Bestiario.head(g, hx, hy)
	MArtPixel.L(g, hx + 2, hy + 1, hx + 7, hy + 1, 1, MArtPalette.PAL.ink)
	# melena
	MArtPixel.P(g, MArtPalette.PAL.earth[0], [hx - 5, hy - 7, hx - 1, hy - 7, hx - 2, hy + 2, hx - 7, hy + 5])
	MArtPixel.P(g, C[0], [hx - 8, hy - 7, hx - 7, hy - 16, hx + 7, hy - 17, hx + 8, hy - 7])
	MArtPixel.R(g, hx - 7, hy - 10, 15, 2, MArtPalette.PAL.steel[4])
	MArtPixel.P(g, C[0], [hx - 17, hy - 8, hx + 17, hy - 9, hx + 16, hy - 5, hx - 16, hy - 5])
	MArtPixel.L(g, hx - 13, hy - 8, hx + 15, hy - 9, 1, C[2])
	var an = aim if a == "aim" else -1 if a == "hurt" else 0.4 if a == "air" else 0.9
	var l = 21 if a == "aim" else 14
	for _d in [[-5, -3, C[0], 0.1 if a == "aim" else 0.9], [4, 0, C[2], 0]]:
		var ox = JS.at(_d, 0)
		var dl = JS.at(_d, 1)
		var c = JS.at(_d, 2)
		var da = JS.at(_d, 3)
		var x = JS.mas(JS.mas(sx, ox), cos(JS.num(JS.mas(an, da))) * JS.num(JS.mas(l, dl)))
		var y = sy + 4 + sin(JS.num(JS.mas(an, da))) * JS.num(JS.mas(l, dl))
		Bestiario.gunShape(g, x, y, an + (0 if a == "aim" else JS.num(da) * 0.4), 17)
		Bestiario.arm(g, JS.mas(sx, ox), sy + 4, x, y, c)

static func ball(g = null, f = null, C = null, M = null):
	var r = f / 4.0 * MArtPixel.TAU_
	var q = func(...p: Array): return MArtPixel.spin(p, r, 0, -15)
	MArtPixel.P(g, C[1], q.call(-15, -4, -5, -14, 9, -13, 15, 0, 8, 12, -8, 13))
	MArtPixel.P(g, C[0], q.call(-15, -4, -5, -14, -6, 0, -8, 13))
	MArtPixel.P(g, M[1], q.call(3, -11, 13, -5, 8, 5))
	MArtPixel.P(g, MArtPalette.PAL.wood[2], q.call(6, 9, 16, 4, 14, 0, 4, 5))
	MArtPixel.P(g, C[2], q.call(-11, -12, -2, -18, 6, -15, -8, -7))

# Proscrito pesado: peto hecho con la puerta de una estufa, bombín pequeño, trabuco
static func heavy(g = null, a = null, f = null, aim = null):
	var t = f / 8.0 * MArtPixel.TAU_
	var S = MArtPalette.PAL.steel
	var N = MArtBestiario.DYE.marron
	var open = a == "open"
	var _t4
	if a == "run":
		_t4 = abs(sin(t)) * -3
	else:
		var _t3
		if open:
			_t3 = 4 + (int(f) & 1)
		else:
			var _t2
			if a == "broken":
				_t2 = 16
			else:
				var _t = JS.at([0, 1, 1, 0], f)
				_t2 = _t if _t else 0
			_t3 = _t2
		_t4 = _t3
	var c = _t4
	var ln = -5 if a == "hurt" else 7 if open or a == "broken" else -6 if a == "throw" else 0
	var sy = -50 + c
	var hip = -22 + c
	var sx = ln
	var r = MArtCharacters.step(t, 11, 7) if a == "run" else [11, 0]
	var b = MArtCharacters.step(t + PI, 11, 7) if a == "run" else [-10, 0]
	for _d in [[b, -7, 0], [r, 7, 1]]:
		var p = _d[0]
		var x = _d[1]
		var k = _d[2]
		var _d2 = MArtPixel.joint(x, hip, JS.at(p, 0), JS.at(p, 1) - 6, 11, 1)
		var kx = _d2[0]
		var ky = _d2[1]
		MArtPixel.limb(g, JS.at(N, k), x, hip, 14, kx, ky, 11)
		MArtPixel.limb(g, N[0], kx, ky, 11, JS.at(p, 0), JS.at(p, 1) - 6, 9)
		MArtPixel.P(g, JS.at(MArtPalette.PAL.wood, k), [
			JS.at(p, 0) - 7, JS.at(p, 1) - 9, JS.at(p, 0) + 5, JS.at(p, 1) - 9, JS.at(p, 0) + 11, JS.at(p, 1) - 3, JS.at(p, 0) + 11, JS.at(p, 1), JS.at(p, 0) - 7,
			JS.at(p, 1),
		])
	if a == "throw":
		var hx = sx - 19
		var hy = sy - 13
		MArtPixel.limb(g, N[1], sx - 10, sy + 8, 11, hx, hy, 8)
		MArtPixel.D(g, hx, hy, 4, MArtPalette.PAL.skin[2])
		for i in [-3, 0, 3]:
			MArtPixel.limb(g, MArtPalette.PAL.crimson[2], hx + i, hy - 3, 4, hx + i, hy - 13, 4)
		MArtPixel.L(g, hx, hy - 14, hx + 4, hy - 20, 1, MArtPalette.PAL.sand[4])
		MArtPixel.star(g, MArtPalette.PAL.ember[3], hx + 4, hy - 21, 2, 5, 5, f)
	MArtPixel.P(g, N[1], [sx - 19, sy + 6, sx - 11, sy - 5, sx + 9, sy - 6, sx + 18, sy + 5, 17, hip - 4, 14, hip + 7, -14, hip + 7, -19, hip - 6])
	# barriga
	MArtPixel.P(g, N[0], [sx - 19, sy + 6, sx - 11, sy - 5, sx - 6, sy - 5, -10, hip + 7, -14, hip + 7, -19, hip - 6])
	MArtPixel.P(g, S[1], [sx - 8, sy - 1, sx + 13, sy - 2, sx + 17, sy + 6, 15, hip - 7, -7, hip - 6])
	MArtPixel.P(g, S[2], [sx + 2, sy, sx + 12, sy - 1, sx + 15, sy + 6, 13, hip - 9, 3, hip - 8])
	for i2 in 4:
		MArtPixel.R(g, sx - 2 + i2 * 4, sy + 7, 2, 11, S[0])
	for _d3 in [[-5, 2], [11, 2], [-4, 20], [11, 20]]:
		var x2 = _d3[0]
		var y = _d3[1]
		MArtPixel.R(g, sx + x2, sy + y, 2, 2, S[4])
	MArtPixel.R(g, sx + 1, sy + 21, 9, 2, S[3])
	MArtPixel.L(g, sx - 14, sy - 2, 14, hip + 1, 4, MArtPalette.PAL.wood[3])
	# bandolera de dinamita
	for i3 in 5:
		MArtPixel.limb(g, MArtPalette.PAL.crimson[2], -9 + i3 * 5, hip + 1, 4, -9 + i3 * 5, hip + 6, 4)
	var hx2 = sx + 6
	var hy2 = sy - 10
	Bestiario.head(g, hx2, hy2)
	MArtPixel.P(g, MArtPalette.PAL.earth[1], [hx2 - 5, hy2 - 1, hx2 + 6, hy2, hx2 + 7, hy2 + 6, hx2, hy2 + 12, hx2 - 6, hy2 + 6])
	MArtPixel.L(g, hx2 + 1, hy2 + 1, hx2 + 7, hy2 + 1, 1, MArtPalette.PAL.skin[1])
	MArtPixel.P(g, MArtBestiario.DYE.negro[1], [hx2 - 7, hy2 - 7, hx2 - 6, hy2 - 14, hx2, hy2 - 17, hx2 + 6, hy2 - 14, hx2 + 7, hy2 - 7])
	MArtPixel.R(g, hx2 - 11, hy2 - 8, 22, 3, MArtBestiario.DYE.negro[2])
	MArtPixel.R(g, hx2 - 7, hy2 - 10, 14, 2, MArtPalette.PAL.sand[2])
	var an = aim if a == "aim" else 1.05 if open else 0.9 if a == "throw" else 0.45
	var x3 = sx + 8 + cos(an) * 12
	var y2 = sy + 14 + sin(an) * 11
	var k2 = func(...p2: Array): return MArtPixel.spin(p2, an, x3, y2)
	MArtPixel.P(g, MArtPalette.PAL.wood[3], k2.call(-18, 1, -6, -4, 4, -4, 4, 3, -7, 4, -17, 9))
	MArtPixel.P(g, S[2], k2.call(2, -4, 18, -4, 28, -9, 28, 8, 18, 3, 2, 3))
	MArtPixel.P(g, MArtPalette.PAL.sand[3], k2.call(24, -8, 28, -9, 28, 8, 24, 6))
	MArtPixel.P(g, S[4], k2.call(3, -4, 18, -4, 18, -3, 3, -3))
	MArtPixel.limb(g, N[2], sx + 10, sy + 6, 11, x3, y2 + 2, 8)
	MArtPixel.D(g, x3, y2 + 2, 4, MArtPalette.PAL.skin[2])
	if open:
		for i4 in 2:
			MArtPixel.D(g, sx - 6 - i4 * 5, sy - 15 - i4 * 4 - f, 2, MArtPalette.PAL.bone[3])

# Cazarrecompensas: cuello de piel, sombrero con pluma, lazo al cinto y machete
static func hunter(g = null, a = null, f = null, aim = null):
	var C = MArtBestiario.DYE.azul
	var F = MArtPalette.PAL.wood
	var q = Bestiario.body(g, a, f, { coat = C, pants = [MArtPalette.PAL.earth[1], MArtPalette.PAL.earth[3]], tall = 6, tail = 1 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy")
	MArtPixel.P(g, C[1], [sx - 9, sy, sx + 6, sy - 1, sx + 9, sy + 7, 9, hip + 3, 11, hip + 11] + MArtCharacters.rag(8, hip + 12, -11, hip + 14, 4, 3, f) + [-10, hip, sx - 11, sy + 8])
	MArtPixel.P(g, C[2], [sx + 2, sy, sx + 6, sy - 1, sx + 9, sy + 7, 9, hip + 3, 4, hip + 2])
	MArtPixel.P(g, F[2], [-9, hip - 2, 10, hip - 4, 10, hip, -9, hip + 3])
	for r in [6, 4]:
		MArtPixel.O(g, -7, hip + 6, r, MArtPalette.PAL.sand[3], 0, MArtPixel.TAU_, 2)
	MArtPixel.P(g, F[2], [sx - 13, sy + 5, sx - 10, sy - 6, sx, sy - 9, sx + 10, sy - 5, sx + 12, sy + 4] + MArtCharacters.rag(sx + 10, sy + 6, sx - 12, sy + 8, 7, 3, f))
	for i in 7:
		MArtPixel.L(g, sx - 9 + i * 3, sy - 4 + i % 2 * 3, sx - 11 + i * 3, sy + 3, 1, F[4])
	Bestiario.head(g, hx, hy)
	MArtPixel.P(g, MArtPalette.PAL.steel[3], [hx + 2, hy + 1, hx + 7, hy, hx + 5, hy + 4, hx, hy + 7, hx - 4, hy + 3])
	# perilla y cicatriz
	MArtPixel.L(g, hx + 3, hy - 7, hx + 5, hy - 1, 1, MArtPalette.PAL.crimson[2])
	MArtPixel.P(g, F[1], [hx - 9, hy - 7, hx - 7, hy - 18, hx - 2, hy - 15, hx + 5, hy - 19, hx + 8, hy - 7])
	MArtPixel.P(g, F[2], [hx - 19, hy - 6, hx - 10, hy - 9, hx + 10, hy - 9, hx + 19, hy - 5, hx + 12, hy - 5, hx - 12, hy - 4])
	MArtPixel.R(g, hx - 7, hy - 11, 14, 2, C[2])
	MArtPixel.P(g, MArtPalette.PAL.bone[4], [hx - 6, hy - 11, hx - 15, hy - 22, hx - 9, hy - 21])
	MArtPixel.L(g, hx - 6, hy - 11, hx - 13, hy - 20, 1, MArtPalette.PAL.bone[1])
	if a == "up2":
		var x = sx + 2
		var y = sy - 18
		Bestiario.arm(g, sx + 3, sy + 4, x, y, C[2])
		for i2 in 22:
			var u = i2 / 22.0 * MArtPixel.TAU_
			MArtPixel.R(g, x + cos(u) * 21, y - 9 + sin(u) * 6, 2, 2, MArtPalette.PAL.sand[4])
	elif a == "aim":
		Bestiario.arm(g, sx + 3, sy + 4, sx + 3 + cos(aim) * 20, sy + 5 + sin(aim) * 20, C[2])
	else:
		var an = -2.3 if a == "wind" else 0 if a == "lunge" else -1.2 if a == "hurt" else 0.8
		var x2 = sx + 3 + cos(an) * 18
		var y2 = sy + 5 + sin(an) * 16
		var m = -1.9 if a == "wind" else 0 if a == "lunge" else -0.5
		var k = func(...p: Array): return MArtPixel.spin(p, m, x2, y2)
		MArtPixel.P(g, F[3], k.call(-5, -2, 3, -2, 3, 2, -5, 2))
		MArtPixel.P(g, MArtPalette.PAL.steel[3], k.call(3, -3, 22, -4, 27, 0, 22, 3, 3, 3))
		MArtPixel.P(g, MArtPalette.PAL.steel[4], k.call(3, 1, 22, 2, 27, 0, 22, 3, 3, 3))
		Bestiario.arm(g, sx + 3, sy + 4, x2, y2, C[2])

# Minero corrompido: casco con vela, cristales violeta reventándole la espalda. v = 1: ya se ha levantado una vez
static func miner(g = null, a = null, f = null, _n = null, up = null):
	var K = MArtPalette.PAL.dead
	var V = MArtPalette.PAL.violet
	var B = MArtBestiario.DYE.gris
	if a == "down":
		MArtPixel.P(g, B[1], [-20, 0, -15, -9, 2, -11, 14, -6, 18, 0])
		MArtPixel.P(g, V[3], [-10, -8, -8, -20, -4, -10])
		MArtPixel.P(g, V[2], [-5, -9, 1, -17, 2, -8])
		MArtPixel.D(g, 17, -5, 6, K[2])
		MArtPixel.P(g, MArtPalette.PAL.sand[2], [10, -8, 14, -14, 22, -13, 25, -7])
		MArtPixel.R(g, 18, -5, 3, 1, V[2])
		return
	var q = Bestiario.body(g, a, f, { coat = B, pants = [MArtBestiario.DYE.azul[0], MArtBestiario.DYE.azul[1]] })
	var sy = q.get("sy")
	var hip = q.get("hip")
	var t = q.get("t")
	var sx = q.get("sx", NAN) + 4
	for _d in [[-9, 8, 19, -2.5, V[2]], [-8, 2, 24, -2.1, V[3]], [-3, -1, 17, -1.75, V[2]]]:
		var x = _d[0]
		var y = _d[1]
		var l = _d[2]
		var an = _d[3]
		var c = _d[4]
		var p = func(...z: Array): return MArtPixel.spin(z, an, sx + x, sy + y)
		MArtPixel.P(g, c, p.call(-2, -4, l * 0.7, -3, l, 0, l * 0.7, 3, -2, 4))
		MArtPixel.P(g, JS.at(V, 4 if c == V[3] else 3), p.call(0, -3, l * 0.7, -3, l, 0, 0, -1))
	var bx = sx - 5 + (sin(t) * 6 if a == "run" else 0)
	MArtPixel.limb(g, K[1], sx - 5, sy + 4, 6, bx, hip + 6, 4)
	MArtPixel.P(g, B[1], [sx - 12, sy + 4, sx - 5, sy - 5, sx + 4, sy - 3, sx + 6, sy + 6, 7, hip + 2, -7, hip + 3, -11, hip - 7])
	MArtPixel.P(g, MArtPalette.PAL.bone[1], [sx - 3, sy - 2, sx + 4, sy - 2, 5, hip - 2, -2, hip])
	for x2 in [sx - 4, sx + 3]:
		MArtPixel.L(g, x2, sy - 3, x2 - sx * 0.6, hip + 1, 2, MArtPalette.PAL.wood[2])
	for i in 3:
		MArtPixel.L(g, sx - 1, sy + 4 + i * 4, sx + 3, sy + 6 + i * 4, 1, MArtPalette.PAL.wood[1])
	var hx = sx + 6
	var hy = sy - 6
	MArtPixel.P(g, K[2], [hx - 5, hy - 6, hx + 5, hy - 7, hx + 9, hy - 1, hx + 6, hy + 5, hx - 2, hy + 6, hx - 5, hy + 1])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx + 1, hy - 4, hx + 7, hy - 3, hx + 6, hy, hx + 1, hy])
	MArtPixel.R(g, hx + 3, hy - 3, 3, 2, MArtPalette.PAL.crimson[4] if up else V[4])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx + 1, hy + 2, hx + 7, hy + 1, hx + 5, hy + 7, hx + 1, hy + 6])
	MArtPixel.R(g, hx + 3, hy + 2, 1, 2, MArtPalette.PAL.bone[3])
	var S = MArtPalette.PAL.sand
	MArtPixel.P(g, S[1], [hx - 9, hy - 5, hx - 6, hy - 13, hx, hy - 16, hx + 7, hy - 13, hx + 12, hy - 5])
	MArtPixel.P(g, S[2], [hx, hy - 15, hx + 6, hy - 12, hx + 9, hy - 7, hx + 2, hy - 8])
	if not up:
		MArtPixel.R(g, hx + 7, hy - 16, 3, 6, MArtPalette.PAL.bone[3])
		MArtPixel.P(g, MArtPalette.PAL.ember[3], [hx + 6, hy - 17, hx + 8, hy - 23 - JS.mod(f, 2), hx + 10, hy - 17])
	else:
		MArtPixel.P(g, V[3], [hx - 2, hy - 15, hx + 1, hy - 25, hx + 4, hy - 14])
	var an2 = -2.3 if a == "wind" or a == "throw" else 0.9 if a == "rest" else -0.8 if a == "hurt" else 0.5
	var x3 = sx + 1 + cos(an2) * 17
	var y2 = sy + 5 + sin(an2) * 15
	var m = -2 if a == "wind" or a == "throw" else 0.6 if a == "rest" else -0.9
	var k = func(...p2: Array): return MArtPixel.spin(p2, m, x3, y2)
	MArtPixel.P(g, MArtPalette.PAL.wood[3], k.call(-10, -1.5, 21, -1.5, 21, 1.5, -10, 1.5))
	MArtPixel.P(g, MArtPalette.PAL.steel[3], k.call(17, -14, 20, -6, 24, 0, 20, 6, 17, 13, 18, 4, 18, -4))
	MArtPixel.limb(g, K[1], sx, sy + 4, 6, (sx + x3) / 2.0 + 2, (sy + y2) / 2.0 + 6, 5)
	MArtPixel.limb(g, K[2], (sx + x3) / 2.0 + 2, (sy + y2) / 2.0 + 6, 5, x3, y2, 4)
	MArtPixel.D(g, x3, y2, 2.5, K[3])

# Excavador: torso bajo, brazos convertidos en palas de hueso y hierro, boca en estrella
static func digger(g = null, a = null, f = null):
	var K = MArtPalette.PAL.dead
	var U = MArtPalette.PAL.earth
	var S = MArtPalette.PAL.steel
	var t = f / 8.0 * MArtPixel.TAU_
	var open = a == "open" or a == "broken"
	var _t4
	if a == "run":
		_t4 = abs(sin(t)) * -3
	else:
		var _t3
		if open:
			_t3 = 6
		else:
			var _t2
			if a == "dig":
				_t2 = 9
			else:
				var _t = JS.at([0, 1, 1, 0], f)
				_t2 = _t if _t else 0
			_t3 = _t2
		_t4 = _t3
	var c = _t4
	var y = -26 + c
	var w = sin(t) * 9 if a == "run" else 0
	var _f_claw = func(x0 = null, y0 = null, x = null, y1 = null, an = null, k = null):
		MArtPixel.limb(g, JS.at(K, k), x0, y0, 11, (x0 + x) / 2.0 + 3, min(y0, y1) - 3, 9)
		MArtPixel.limb(g, JS.at(K, k), (x0 + x) / 2.0 + 3, min(y0, y1) - 3, 9, x, y1, 8)
		var q = func(...p: Array): return MArtPixel.spin(p, an, x, y1)
		MArtPixel.P(g, JS.at(S, k + 1), q.call(-6, -7, 4, -9, 19, -5, 13, -2, 20, 1, 13, 3, 17, 8, 3, 8, -6, 6))
		MArtPixel.P(g, S[4], q.call(4, -9, 19, -5, 13, -3, 4, -6))
	var claw = _f_claw
	var dig = a == "dig"
	var wd = a == "wind"
	claw.call(-6, y + 1, -10 if dig else -13 - w, -8 if dig else -9 + c * 0.3, 1.6 if dig else 1.2, 1)
	for x2 in [-15, -6, 3]:
		MArtPixel.limb(g, U[1], x2, -12 + c * 0.6, 8, x2 + (sin(t + x2) * 5 if a == "run" else 0), -3, 5)
	MArtPixel.P(g, K[1], [-26, -6 + c * 0.4, -21, y + 2, -8, y - 9, 6, y - 7, 14, y + 3, 11, -7 + c * 0.5, -10, -3])
	MArtPixel.P(g, K[2], [-8, y - 9, 6, y - 7, 14, y + 3, 9, y + 5, -2, y - 2])
	for i in 6:
		MArtPixel.P(g, MArtPalette.PAL.bone[1], [-21 + i * 5, y + 2 - i * 1.6, -21 + i * 5, y - 7 - i * 1.4 + (i - 3 if i > 3 else 0) * 3, -17 + i * 5, y - i * 1.6])
	MArtPixel.P(g, MArtBestiario.DYE.marron[1], [-16, y + 6, 4, y + 2, 5, -6 + c * 0.5] + MArtCharacters.rag(5, -4, -15, -3, 5, 2, f))
	var hx = 16
	var hy = y + 4 + (5 if open else 0)
	MArtPixel.limb(g, K[2], 6, y + 1, 13, hx - 2, hy, 12)
	MArtPixel.D(g, hx, hy, 9, K[2])
	for i2 in 5:
		var u = -0.9 + i2 * 0.55
		var l = 14 if open or wd else 10
		MArtPixel.P(g, K[3], [hx + 3 + cos(u - 0.35) * 6, hy + sin(u - 0.35) * 7, hx + 3 + cos(u) * l, hy + sin(u) * l, hx + 3 + cos(u + 0.35) * 6, hy + sin(u + 0.35) * 7])
	MArtPixel.D(g, hx + 4, hy, 5, MArtPalette.PAL.ink)
	MArtPixel.D(g, hx + 4, hy, 4 if open else 2, MArtPalette.PAL.ember[2] if open else MArtPalette.PAL.crimson[3])
	MArtPixel.R(g, hx - 3, hy - 7, 2, 2, MArtPalette.PAL.violet[4])
	claw.call(5, y + 4, 12 if dig else 14 if wd else 14 if open else 13 + w, -7 if dig else y - 15 if wd else -8 + c * 0.3, 1.4 if dig else -0.7 if wd else 0.7, 2)

# Acechador: araña de cuatro miembros humanos. En el techo se dibuja del revés
static func stalker(g = null, a = null, f = null):
	var K = ["#17131c", "#2a2333", "#463a50", "#6c5b74"]
	var t = f / 8.0 * MArtPixel.TAU_
	var up = a == "hang" or a == "hang2"
	var air = a == "drop" or a == "air" or a == "lunge"
	var s = -1 if up else 1
	var oy = -33 if up else 0
	var Y = func(y = null): return oy + y * s
	var c = -4 if air else 5 if a == "wind" else 7 if a == "broken" else JS.at([0, 1, 1, 0], JS.mod(f, 4))
	var _f_leg = func(x = null, dx = null, k = null, ph = null):
		var w = sin((f / 4.0 * MArtPixel.TAU_ if a == "hang" else t) + ph) * 6 if a == "run" or a == "hang" else 0
		var fx = x + dx * 1.35 if air else x + dx + w
		var fy = -2 if air else -max(0, w) * 0.5
		var kx = x + dx * 0.75
		var ky = -29 + c
		MArtPixel.limb(g, JS.at(K, k), x, Y.call(-15 + c), 5, kx, Y.call(ky), 4)
		MArtPixel.limb(g, JS.at(K, k), kx, Y.call(ky), 4, fx, Y.call(fy), 3)
		for i in range(-1, 2):
			MArtPixel.L(g, fx, Y.call(fy), fx + i * 3 + sign(dx) * 2, Y.call(1), 1, MArtPalette.PAL.bone[2])
	var leg = _f_leg
	leg.call(-9, -15, 1, 0)
	leg.call(6, 14, 1, 2)
	MArtPixel.P(g, K[2], [-17, Y.call(-14 + c), -10, Y.call(-23 + c), 3, Y.call(-21 + c), 11, Y.call(-14 + c), 4, Y.call(-7 + c), -10, Y.call(-8 + c)])
	MArtPixel.P(g, K[1], [-17, Y.call(-14 + c), -10, Y.call(-8 + c), 4, Y.call(-7 + c), 8, Y.call(-11 + c), -6, Y.call(-13 + c)])
	for i2 in 5:
		MArtPixel.R(g, -12 + i2 * 4, Y.call(-21 + c + abs(i2 - 2)) - 1, 2, 2, MArtPalette.PAL.bone[1])
	leg.call(-11, -20, 3, 3)
	leg.call(8, 21, 3, 5)
	var hx = 15 + (4 if a == "lunge" else 0)
	var hy = Y.call(-13 + c + (5 if a == "hang2" else 0))
	MArtPixel.D(g, hx, hy, 7, K[3])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx - 1, hy + s, hx + 8, hy, hx + 6, hy + 6 * s, hx, hy + 5 * s])
	for i3 in 4:
		MArtPixel.R(g, hx + i3 * 2, hy + (1 if i3 % 2 else 3) * s, 1, 2, MArtPalette.PAL.bone[4])
	for _d in [[1, -4], [4, -3], [-2, -2], [5, -5]]:
		var x2 = _d[0]
		var y2 = _d[1]
		MArtPixel.R(g, hx + x2, hy + y2 * s, 2, 2, MArtPalette.PAL.crimson[4] if a == "hang2" or a == "wind" else MArtPalette.PAL.violet[4])

# Experimento fallido: costuras, tubos y un tarro de cristal donde debía ir la cabeza
static func experiment(g = null, a = null, f = null):
	var K = ["#25302f", "#465652", "#71837a", "#a3b09c"]
	var V = MArtPalette.PAL.violet
	var t = f / 8.0 * MArtPixel.TAU_
	var wild = a == "scream" or a == "cast" or a == "brace"
	var c = abs(sin(t)) * -4 if a == "run" else 7 if a == "open" else 18 if a == "broken" else JS.at([0, 1, 2, 1], JS.mod(f, 4))
	var ln = 14 if a == "charge" else -8 if a == "hurt" else 8 if a == "open" or a == "broken" else -4 if wild else 2
	var hip = -29 + c
	var sy = -52 + c
	var sx = ln
	if a == "blink":
		for i in 9:
			MArtPixel.R(g, -14 + i * 7 % 26, -60 + i * 7, 4 + i % 3 * 5, 2, V[4] if i % 2 else K[2])
		return
	var r = MArtCharacters.step(t, 14, 11) if a == "run" else MArtCharacters.step(f / 4.0 * MArtPixel.TAU_, 19, 12) if a == "charge" else [9, 0]
	var b = MArtCharacters.step(t + PI, 11, 5) if a == "run" else MArtCharacters.step(f / 4.0 * MArtPixel.TAU_ + 3, 19, 12) if a == "charge" else [-8, 0]
	var _f_arm = func(x = null, y = null, hx = null, hy = null, k = null, w = null, l = null):
		var _d = MArtPixel.joint(x, y, hx, hy, l, -1)
		var ex = _d[0]
		var ey = _d[1]
		MArtPixel.limb(g, JS.at(K, k), x, y, w, ex, ey, w - 1)
		MArtPixel.limb(g, JS.at(K, k), ex, ey, w - 1, hx, hy, w - 1)
		MArtPixel.L(g, ex - 2, ey - 2, ex + 3, ey + 2, 1, MArtPalette.PAL.ink)
		for i2 in 3:
			MArtPixel.L(g, hx, hy, hx + 5, hy - 2 + i2 * 3, 1, K[3])
	var arm2 = _f_arm
	arm2.call(sx - 7, sy + 5, sx - 26 if wild else sx - 12, sy - 14 if wild else hip + 9, 1, 6, 16)
	MArtCharacters.thinLeg(g, -3, hip, b, 14, K[1], K[0], K[0], K[1], 6)
	MArtCharacters.thinLeg(g, 3, hip, r, 14, K[2], K[1], K[0], K[2], 7)
	MArtPixel.P(g, K[1], [sx - 11, sy, sx + 8, sy - 3, sx + 12, sy + 7, 8, hip - 1, -7, hip + 1, sx - 13, sy + 9])
	MArtPixel.P(g, K[2], [sx, sy - 1, sx + 8, sy - 3, sx + 12, sy + 7, 8, hip - 1, 2, hip])
	MArtPixel.L(g, sx + 1, sy, 2, hip - 1, 1, MArtPalette.PAL.ink)
	for i3 in 5:
		MArtPixel.L(g, sx - 2, sy + 2 + i3 * 5, sx + 4, sy + 3 + i3 * 5, 1, MArtPalette.PAL.ink)
	MArtPixel.P(g, MArtPalette.PAL.bone[2], [-8, hip - 3, 9, hip - 4, 11, hip + 10] + MArtCharacters.rag(8, hip + 12, -9, hip + 11, 4, 3, f))
	MArtPixel.R(g, -2, hip + 1, 5, 3, MArtPalette.PAL.crimson[1])
	for _d2 in [[-12, 9], [-7, 14]]:
		var x2 = _d2[0]
		var d = _d2[1]
		MArtPixel.L(g, sx + x2, sy + 6, sx + x2 - d, sy - 6, 2, MArtPalette.PAL.steel[2])
		MArtPixel.L(g, sx + x2 - d, sy - 6, sx - 2, sy - 13, 2, MArtPalette.PAL.steel[2])
	var hx2 = sx + 1
	var hy2 = sy - 11
	MArtPixel.R(g, hx2 - 8, hy2 + 5, 17, 4, MArtPalette.PAL.sand[2])
	MArtPixel.P(g, V[1], [hx2 - 7, hy2 + 5, hx2 - 8, hy2 - 8, hx2 - 4, hy2 - 14, hx2 + 5, hy2 - 14, hx2 + 9, hy2 - 8, hx2 + 8, hy2 + 5])
	MArtPixel.P(g, V[2], [hx2 - 5, hy2 + 4, hx2 - 6, hy2 - 4, hx2 + 7, hy2 - 4, hx2 + 6, hy2 + 4])
	MArtPixel.P(g, K[3], [hx2 - 3, hy2 + 2, hx2 - 4, hy2 - 7, hx2 + 2, hy2 - 9, hx2 + 6, hy2 - 5, hx2 + 5, hy2 + 1, hx2 + 1, hy2 + 3])
	MArtPixel.R(g, hx2 + 1, hy2 - 5, 2, 2, MArtPalette.PAL.crimson[4] if wild else V[4])
	MArtPixel.R(g, hx2 + 4, hy2 - 5, 2, 2, MArtPalette.PAL.crimson[4] if wild else V[4])
	MArtPixel.R(g, hx2 + 1, hy2 - 1, 4, 3 if wild else 1, MArtPalette.PAL.ink)
	MArtPixel.L(g, hx2 - 5, hy2 - 10, hx2 - 5, hy2 + 1, 1, V[4])
	if a == "open":
		MArtPixel.L(g, hx2 + 4, hy2 - 13, hx2 + 8, hy2 - 3, 1, "#ffffff")
	arm2.call(sx + 8, sy + 5, sx + 27 if wild else sx + 25 if a == "charge" else sx + 13, sy - 12 if wild else sy + 8 if a == "charge" else hip + 14, 2, 8, 17)
	if a == "cast":
		MArtPixel.star(g, V[4], sx + 27, sy - 13, 4, 11, 7, f)

# Condenado: saco de penitente, jaula en la cabeza, cadena y bola
static func damned(g = null, a = null, f = null):
	var B = MArtPalette.PAL.bone
	var S = MArtPalette.PAL.steel
	var E = MArtPalette.PAL.violet
	var q = Bestiario.body(g, a, f, { coat = ["#2a2622", "#4a3d30", "#83704f"], pants = ["#23211c", "#454136"], tall = 4 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy", NAN) - 2
	var up = a == "up"
	MArtPixel.limb(g, MArtPalette.PAL.dead[1], sx - 6, sy + 4, 6, sx - 9, hip + 4, 4)
	MArtPixel.P(g, B[0], [sx - 10, sy + 3, sx - 4, sy - 4, sx + 6, sy - 3, sx + 9, sy + 6, 9, hip, 12, -10 + q.get("c", NAN) * 0.5] + MArtCharacters.rag(11, -7, -12, -6, 7, 3, f) + [-9, hip])
	MArtPixel.P(g, B[1], [sx + 1, sy - 3, sx + 6, sy - 3, sx + 9, sy + 6, 9, hip, 12, -11 + q.get("c", NAN) * 0.5, 4, -9])
	MArtPixel.L(g, -9, hip, 9, hip - 2, 2, MArtPalette.PAL.sand[2])
	for i in 6:
		MArtPixel.R(g, sx - 8 + i * 3, sy + 6 + i * 2, 3, 2, S[3])
	for i2 in 6:
		MArtPixel.R(g, sx + 7 - i2 * 3, sy + 6 + i2 * 2, 3, 2, S[2])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx - 7, hy + 6, hx - 7, hy - 9, hx + 7, hy - 9, hx + 7, hy + 6])
	MArtPixel.D(g, hx, hy - 1, 5, MArtPalette.PAL.dead[2])
	MArtPixel.R(g, hx + 1, hy - 3, 2, 3, E[4])
	MArtPixel.R(g, hx + 4, hy - 3, 1, 3, E[4])
	MArtPixel.R(g, hx + 1, hy + 2, 4, 1, MArtPalette.PAL.ink)
	for i3 in range(-8, 9, 4):
		MArtPixel.R(g, hx + i3, hy - 10, 1, 17, S[3])
	MArtPixel.R(g, hx - 9, hy - 11, 19, 3, S[2])
	MArtPixel.R(g, hx - 9, hy + 6, 19, 3, S[2])
	MArtPixel.P(g, S[2], [hx - 4, hy - 11, hx, hy - 16, hx + 4, hy - 11])
	for i4 in 3:
		MArtPixel.P(g, JS.at(E, 3 + JS.mod(i4 + f, 2)), [hx - 5 + i4 * 4, hy - 15, hx - 4 + i4 * 4, hy - 21 - JS.mod(i4 + f, 3) * 2, hx - 2 + i4 * 4, hy - 15])
	var an = -2.1 if up else 0.2 if a == "swing" else 0.9 if a == "open" else 0.7
	var x = sx + 3 + cos(an) * 19
	var y = sy + 5 + sin(an) * 17
	MArtPixel.limb(g, MArtPalette.PAL.dead[2], sx + 3, sy + 4, 7, x, y, 5)
	MArtPixel.D(g, x, y, 3, MArtPalette.PAL.dead[3])
	if up:
		MArtPixel.L(g, x, y, x - 13, y + 5, 2, S[3])
		MArtPixel.D(g, x - 17, y + 7, 9, S[1])
		MArtPixel.D(g, x - 16, y + 5, 6, S[2])
		MArtPixel.D(g, x - 14, y + 3, 2, S[4])
	elif a != "swing" and a != "open":
		MArtPixel.L(g, x, y, x + 3, -8, 2, S[3])
		MArtPixel.D(g, x + 4, -8, 8, S[1])
		MArtPixel.D(g, x + 5, -9, 5, S[2])

# Espectro fronterizo: sudario sin piernas, farol en la mano. v = 1: intangible
static func wraith(g = null, a = null, f = null, _n = null, soft = null):
	var V = MArtPalette.PAL.violet
	var C = ["#241a30", "#3a2b4a", "#57406b"] if soft else ["#3a2b4a", "#6b5280", "#a893b8"]
	var ch = a == "charge"
	var w = func(i = null): return sin(f / 4.0 * MArtPixel.TAU_ + i) * 3
	var ln = 14 if ch else -7 if a == "brace" else 0
	var sy = -40
	MArtPixel.P(g, C[0], [-9 + ln, sy + 6, 7 + ln, sy + 4, 10, -20, 4 + w.call(1), -8, 7 + w.call(2), 2, -3 + w.call(3), -4, -9 + w.call(4), 5, -14 + w.call(2), -9, -12, -22])
	MArtPixel.P(g, C[1], [-8 + ln, sy + 3, 7 + ln, sy + 2, 9, -22, 1 + w.call(1), -11, -4 + w.call(3), -5, -10, -22])
	MArtPixel.L(g, -3 + ln, sy + 8, -4 + w.call(3), -8, 1, C[0])
	MArtPixel.L(g, 3 + ln, sy + 8, 2 + w.call(1), -12, 1, C[0])
	var hx = 2 + ln * 1.2
	var hy = sy - 6
	MArtPixel.P(g, C[2], [hx - 10, hy + 9, hx - 9, hy - 5, hx - 2, hy - 12, hx + 6, hy - 9, hx + 9, hy, hx + 7, hy + 9])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx - 3, hy + 6, hx - 3, hy - 4, hx + 3, hy - 7, hx + 8, hy - 2, hx + 6, hy + 7])
	MArtPixel.R(g, hx, hy - 3, 2, 3, MArtPalette.PAL.crimson[4] if ch or a == "brace" else V[4])
	MArtPixel.R(g, hx + 4, hy - 3, 2, 3, MArtPalette.PAL.crimson[4] if ch or a == "brace" else V[4])
	MArtPixel.P(g, C[1], [hx - 17, hy - 5, hx - 9, hy - 9, hx + 9, hy - 10, hx + 17, hy - 6, hx + 8, hy - 6, hx - 9, hy - 5])
	MArtPixel.P(g, C[0], [hx - 7, hy - 8, hx - 6, hy - 16, hx + 6, hy - 17, hx + 7, hy - 9])
	var x = hx + 21 if ch else 15 + ln
	var y = sy + 6 if ch else sy + 15
	MArtPixel.limb(g, C[2], 5 + ln, sy + 6, 5, x, y, 3)
	MArtPixel.L(g, x, y, x, y + 5, 1, MArtPalette.PAL.steel[3])
	MArtPixel.R(g, x - 4, y + 5, 9, 11, MArtPalette.PAL.steel[1])
	MArtPixel.R(g, x - 2, y + 7, 5, 7, V[3] if soft else V[4])
	MArtPixel.R(g, x - 4, y + 4, 9, 2, MArtPalette.PAL.steel[3])

# Guardián consagrado: armadura de retablo, aureola de púas, maza-relicario
static func guardian(g = null, a = null, f = null):
	var S = ["#1b1f22", "#363d40", "#5d6662", "#93998a", "#cfd0be"]
	var E = MArtPalette.PAL.ember
	var G1 = MArtPalette.PAL.sand
	var t = f / 8.0 * MArtPixel.TAU_
	var slam = a == "slam"
	var open = a == "open" or a == "broken"
	var c = abs(sin(t)) * -3 if a == "run" else 9 if open else JS.at([0, 1, 1, 0], JS.mod(f, 4))
	var ln = 9 if open else -7 if slam else -3 if a == "cast" else 0
	var sy = -66 + c
	var hip = -31 + c
	var sx = ln
	var hx = sx + 4
	var hy = sy - 12 + (5 if open else 0)
	if not open:
		for i in 14:
			var u = i / 14.0 * MArtPixel.TAU_ + (f * 0.1 if a == "cast" else 0)
			MArtPixel.P(g, G1[3] if i % 2 else E[3], [
				hx - 2 + cos(u - 0.12) * 17, hy - 3 + sin(u - 0.12) * 17, hx - 2 + cos(u) * (24 if i % 2 else 30), hy - 3 + sin(u) * (24 if i % 2 else 30),
				hx - 2 + cos(u + 0.12) * 17, hy - 3 + sin(u + 0.12) * 17,
			])
	MArtPixel.O(g, hx - 2, hy - 3, 17, G1[1] if open else E[3], 0, MArtPixel.TAU_, 3)
	MArtPixel.P(g, MArtBestiario.DYE.rojo[0], [sx - 16, sy + 4, -4, hip] + MArtCharacters.rag(-6, -5, -25, -4, 5, 4, f) + [sx - 21, sy + 20])
	var r = MArtCharacters.step(t, 12, 7) if a == "run" else [11, 0]
	var b = MArtCharacters.step(t + PI, 12, 7) if a == "run" else [-10, 0]
	for _d in [[b, -7, 1], [r, 7, 2]]:
		var p = _d[0]
		var x = _d[1]
		var k = _d[2]
		var _d2 = MArtPixel.joint(x, hip, JS.at(p, 0), JS.at(p, 1) - 7, 13, 1)
		var kx = _d2[0]
		var ky = _d2[1]
		MArtPixel.limb(g, JS.at(S, k), x, hip, 14, kx, ky, 11)
		MArtPixel.D(g, kx, ky, 6, JS.at(S, k + 1))
		MArtPixel.limb(g, JS.at(S, k), kx, ky, 10, JS.at(p, 0), JS.at(p, 1) - 6, 9)
		MArtPixel.P(g, JS.at(S, k), [
			JS.at(p, 0) - 7, JS.at(p, 1) - 9, JS.at(p, 0) + 5, JS.at(p, 1) - 9, JS.at(p, 0) + 13, JS.at(p, 1) - 3, JS.at(p, 0) + 13, JS.at(p, 1), JS.at(p, 0) - 8,
			JS.at(p, 1),
		])
	MArtPixel.limb(g, S[1], sx - 14, sy + 8, 12, sx - 20, hip - 1, 9)
	MArtPixel.D(g, sx - 20, hip, 5, S[2])
	MArtPixel.P(g, S[1], [sx - 19, sy + 4, sx - 10, sy - 6, sx + 10, sy - 7, sx + 20, sy + 4, 15, hip - 8, 12, hip + 5, -11, hip + 5, -15, hip - 8])
	MArtPixel.P(g, S[2], [sx, sy - 6, sx + 10, sy - 7, sx + 20, sy + 4, 15, hip - 8, 11, hip + 3, 2, hip + 3])
	MArtPixel.P(g, S[3], [sx + 9, sy - 5, sx + 18, sy + 4, 14, hip - 9, 11, hip - 9])
	for i2 in 3:
		MArtPixel.L(g, -13, hip - 7 + i2 * 4, 13, hip - 9 + i2 * 4, 1, S[0])
	MArtPixel.D(g, sx + 3, sy + 10, 8, MArtPalette.PAL.ink)
	MArtPixel.D(g, sx + 3, sy + 10, 6, E[4] if open else G1[1])
	if open:
		MArtPixel.star(g, E[3], sx + 3, sy + 10, 5, 13, 8, f)
	else:
		MArtPixel.R(g, sx + 2, sy + 5, 2, 11, G1[3])
		MArtPixel.R(g, sx - 1, sy + 8, 8, 2, G1[3])
	MArtPixel.P(g, MArtPalette.PAL.bone[2], [-8, hip + 3, 9, hip + 2, 11, -10] + MArtCharacters.rag(8, -9, -7, -8, 4, 3, f))
	for _d3 in [[-15, 1], [15, 3]]:
		var x2 = _d3[0]
		var k2 = _d3[1]
		MArtPixel.D(g, sx + x2, sy + 2, 9, JS.at(S, k2))
		MArtPixel.O(g, sx + x2, sy + 2, 9, G1[2], 3.3, 6, 2)
	MArtPixel.P(g, S[2], [hx - 9, hy + 8, hx - 10, hy - 7, hx - 2, hy - 15, hx + 7, hy - 10, hx + 10, hy, hx + 5, hy + 10])
	MArtPixel.P(g, S[4], [hx + 2, hy - 13, hx + 7, hy - 9, hx + 9, hy, hx + 5, hy + 8])
	MArtPixel.R(g, hx + 3, hy - 4, 7, 3, MArtPalette.PAL.ink)
	MArtPixel.R(g, hx + 5, hy - 4, 3, 2, MArtPalette.PAL.crimson[4] if open else E[3])
	for i3 in 3:
		MArtPixel.R(g, hx + 4, hy + 1 + i3 * 3, 4, 1, MArtPalette.PAL.ink)
	var an = -2 if slam else 1.15 if open else -1.1 if a == "cast" else 0.7
	var x3 = sx + 14 + cos(an) * 18
	var y = sy + 8 + sin(an) * 20
	var m = -2 if slam else 0.85 if open else -1.5 if a == "cast" else -0.95
	var k3 = func(...p2: Array): return MArtPixel.spin(p2, m, x3, y)
	MArtPixel.P(g, MArtPalette.PAL.wood[2], k3.call(-12, -2, 34, -2, 34, 2, -12, 2))
	MArtPixel.P(g, S[2], k3.call(29, -9, 45, -11, 50, 0, 45, 11, 29, 9))
	MArtPixel.P(g, S[4], k3.call(31, -8, 45, -10, 49, -1, 31, -2))
	MArtPixel.P(g, E[3], k3.call(35, -4, 42, -4, 42, 4, 35, 4))
	MArtPixel.limb(g, S[2], sx + 15, sy + 5, 12, x3, y, 9)
	MArtPixel.D(g, x3, y, 5, S[3])

# Abominación: varios cuerpos fundidos que no se ponen de acuerdo
static func abom(g = null, a = null, f = null):
	var K = ["#231418", "#432229", "#6d3a3c", "#98605a"]
	var D4 = MArtPalette.PAL.dead
	var V = MArtPalette.PAL.violet
	var t = f / 8.0 * MArtPixel.TAU_
	var open = a == "open" or a == "broken"
	var crouch = a == "crouch"
	var leap = a == "leap"
	var c = abs(sin(t)) * -5 if a == "run" else 10 if open else 12 if crouch else -4 if leap else JS.at([0, 1, 2, 1], JS.mod(f, 4))
	var y = -34 + c
	var _f_leg = func(x = null, dx = null, k = null):
		var w = sin(t + dx) * 9 if a == "run" else dx * 0.5 if leap else 0
		var kx = x + dx * 0.8
		var ky = y - 2
		MArtPixel.limb(g, JS.at(K, k), x, y + 12, 12, kx, ky, 9)
		MArtPixel.limb(g, JS.at(K, k), kx, ky, 9, x + dx + w, 0 if leap else -3, 7)
		MArtPixel.P(g, JS.at(D4, k), [x + dx + w - 6, 0, x + dx + w - 3, -6, x + dx + w + 9, -2, x + dx + w + 9, 0])
	var leg = _f_leg
	leg.call(-20, -17, 1)
	leg.call(12, 14, 1)
	var _f_arm = func(x2 = null, yy = null, hx = null, hy = null, c1 = null, w2 = null):
		var _d = MArtPixel.joint(x2, yy, hx, hy, 17, -1)
		var ex = _d[0]
		var ey = _d[1]
		MArtPixel.limb(g, c1, x2, yy, w2, ex, ey, w2 - 2)
		MArtPixel.limb(g, c1, ex, ey, w2 - 2, hx, hy, w2 - 3)
		for i in 3:
			MArtPixel.L(g, hx, hy, hx + 5, hy - 3 + i * 3, 2, D4[3])
	var arm2 = _f_arm
	arm2.call(-16, y - 14, -30, -4 if a == "cast" else y - 34 + JS.mod(f, 2) * 3, D4[1], 8)
	MArtPixel.P(g, K[1], [-38, -12 + c * 0.5, -36, y - 8, -22, y - 26, -2, y - 32, 20, y - 26, 33, y - 8, 33, -12 + c * 0.6, 14, -5, -20, -5])
	MArtPixel.P(g, K[2], [-14, y - 27, -2, y - 32, 20, y - 26, 33, y - 8, 31, y + 6, 8, y - 8])
	for i2 in 7:
		var x3 = -30 + i2 * 9
		MArtPixel.O(g, x3, y - 4 + i2 % 3 * 5, 7, K[0], 3.5, 6, 2)
	for _d2 in [[-24, y - 22, 14], [-11, y - 28, 17], [4, y - 30, 12]]:
		var x4 = _d2[0]
		var yy2 = _d2[1]
		var l = _d2[2]
		MArtPixel.P(g, V[2], [x4 - 4, yy2 + 3, x4 - 3, yy2 - l, x4 + 4, yy2 + 2])
		MArtPixel.P(g, V[3], [x4 - 1, yy2, x4 - 3, yy2 - l, x4 + 4, yy2 + 2])
	var _f_face = func(x5 = null, yy3 = null, r = null, k2 = null, m = null):
		MArtPixel.D(g, x5, yy3, r, JS.at(D4, k2))
		MArtPixel.R(g, x5 - r * 0.4, yy3 - r * 0.4, 3, 3, MArtPalette.PAL.ink)
		MArtPixel.R(g, x5 + r * 0.35, yy3 - r * 0.4, 3, 3, MArtPalette.PAL.ink)
		MArtPixel.P(g, MArtPalette.PAL.ink, [x5 - r * 0.4, yy3 + r * 0.2, x5 + r * 0.6, yy3 + r * 0.2, x5 + r * 0.3, yy3 + r * 0.2 + m, x5 - r * 0.2, yy3 + r * 0.2 + m])
		MArtPixel.R(g, x5 + r * 0.35 + 1, yy3 - r * 0.4 + 1, 1, 1, V[4])
	var face = _f_face
	face.call(-23, y - 6, 8, 1, 3 + JS.mod(f, 2))
	face.call(-8, y - 17, 7, 2, 5 - JS.mod(f, 2))
	face.call(-9, y + 7, 7, 1, 3)
	if open:
		MArtPixel.P(g, MArtPalette.PAL.ink, [2, y - 14, 22, y - 18, 30, y, 22, y + 17, 6, y + 14])
		MArtPixel.D(g, 16, y, 11, MArtPalette.PAL.crimson[3])
		MArtPixel.D(g, 17, y - 1, 7, MArtPalette.PAL.ember[2])
		MArtPixel.D(g, 18, y - 2, 3 + JS.mod(f, 2), MArtPalette.PAL.ember[4])
		for i3 in 5:
			MArtPixel.L(g, 3 + i3 * 5, y - 15 - i3 % 2, 6 + i3 * 4, y - 7, 2, MArtPalette.PAL.bone[3])
			MArtPixel.L(g, 6 + i3 * 4, y + 14, 8 + i3 * 4, y + 7, 2, MArtPalette.PAL.bone[3])
	else:
		face.call(17, y - 9, 13, 3, 13 if a == "throw" else 6)
		if a == "throw":
			MArtPixel.D(g, 20, y, 5, "#c4d66a")
		for i4 in 4:
			MArtPixel.R(g, 13 + i4 * 3, y - 6, 2, 3, MArtPalette.PAL.bone[4])
	leg.call(-9, -10, 2)
	leg.call(20, 15, 2)
	arm2.call(18, y + 2, 34 if a == "cast" else 38, -3 if a == "cast" else -6 if crouch else y + 8 + JS.mod(f, 2) * 2, D4[2], 10)

# --- de js/art/bestiario-confines.js ---
# Dibujo del coyote, el recaudador y del sereno. Mismas reglas que bestiario.js

# Coyote de ceniza: puro costillar, brasas en las rendijas y lomo erizado
static func coyote(g = null, a = null, f = null):
	var K = ["#1c1613", "#3a2d25", "#5d4a3b", "#8b7259"]
	var E = MArtPalette.PAL.ember
	var t = f / 8.0 * MArtPixel.TAU_
	var run = a == "run"
	var leap = a == "leap" or a == "air"
	var wind = a == "wind"
	var rest = a == "rest" or a == "hurt" or a == "broken"
	var c = abs(sin(t)) * -3 if run else 5 if wind else -3 if leap else JS.at([0, 1, 1, 0], JS.mod(f, 4))
	var y = -19 + c
	var _f_leg = func(x = null, ph = null, k = null):
		var s = sin(t + ph) * 10 if run else (11 if x > 0 else -12) if leap else (5 if x > 0 else -3) if wind else 0
		var up = max(0, cos(t + ph)) * -5 if run else -6 if leap else 0
		var kx = x + s * 0.4 + (1 if x > 0 else -3)
		var ky = (y + 3) * 0.45
		MArtPixel.limb(g, JS.at(K, k), x, y + 3, 6, kx, ky, 4)
		MArtPixel.limb(g, JS.at(K, k), kx, ky, 3.5, x + s, up - 1, 2.5)
		MArtPixel.P(g, JS.at(K, k), [x + s - 2, up, x + s, up - 3, x + s + 5, up - 1, x + s + 5, up])
	var leg = _f_leg
	leg.call(-13, 2.6, 0)
	leg.call(11, 0.6, 0)
	var w = sin(f / 4.0 * MArtPixel.TAU_) * 3
	MArtPixel.P(g, K[1], [-15, y - 3, -25, y - 6 + w, -35, y + (-7 if run or leap else 6) + w, -27, y + 3 + w, -15, y + 3])
	MArtPixel.P(g, K[3], [-30, y - 2 + w, -35, y + (-7 if run or leap else 6) + w, -28, y + 2 + w])
	MArtPixel.P(g, K[1], [-17, y - 4, -8, y - 8, 9, y - 9, 16, y - 5, 15, y + 5, 7, y + 7, -5, y + 1, -14, y + 4])
	MArtPixel.P(g, K[2], [-15, y - 4, -7, y - 7, 9, y - 8, 14, y - 5, 5, y - 3, -9, y - 2])
	for i in 7:
		MArtPixel.P(g, K[0], [-12 + i * 4, y - 6, -13 + i * 4, y - 11 - i % 2 * 2 - (3 if wind else 0), -8 + i * 4, y - 6])
	for i2 in 4:
		MArtPixel.L(g, -4 + i2 * 4, y - 2, -3 + i2 * 4, y + 4, 1, E[2] if i2 % 2 else E[1])
	leg.call(-10, 0, 2)
	leg.call(13, 3.4, 2)
	var hx = 21 + (-3 if wind else 3 if leap else 0)
	var hy = y - 9 + (5 if wind else 5 if rest else 0)
	var open = 5 if wind or leap else 0
	MArtPixel.P(g, K[1], [9, y - 7, hx - 4, hy - 5, hx + 1, hy + 4, 12, y + 4])
	MArtPixel.P(g, K[2], [hx - 5, hy - 5, hx + 2, hy - 7, hx + 7, hy - 2, hx + 16, hy, hx + 16, hy + 2, hx + 4, hy + 4, hx - 4, hy + 3])
	MArtPixel.P(g, K[1], [hx, hy + 3 + open * 0.3, hx + 13, hy + 3 + open, hx + 11, hy + 5 + open, hx - 2, hy + 5])
	if open:
		for i3 in 3:
			MArtPixel.R(g, hx + 6 + i3 * 3, hy + 2, 1, 3, MArtPalette.PAL.bone[4])
	for _d in [[-3, 1], [1, 2]]:
		var x2 = _d[0]
		var k2 = _d[1]
		MArtPixel.P(g, JS.at(K, k2), [hx + x2 - 3, hy - 4, hx + x2 - 4 - open * 0.6, hy - 14 + open, hx + x2 + 3, hy - 6])
	MArtPixel.R(g, hx + 14, hy - 1, 3, 2, MArtPalette.PAL.ink)
	MArtPixel.R(g, hx + 4, hy - 3, 3, 2, E[3])
	MArtPixel.R(g, hx + 5, hy - 3, 1, 1, E[4])

# Recaudador: levita negra, chistera, visera verde de contable y maletín que muerde
static func recaudador(g = null, a = null, f = null):
	var C = MArtBestiario.DYE.negro
	var q = Bestiario.body(g, a, f, { coat = C, pants = [MArtBestiario.DYE.gris[0], MArtBestiario.DYE.gris[1]], tall = 4, tail = 1 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy")
	var S = MArtPalette.PAL.sand
	var B = MArtPalette.PAL.bone
	Bestiario.arm(g, sx - 5, sy + 4, sx - 9 + (sin(q.get("t", NAN)) * 6 if a == "run" else 0), hip + 1, C[0])
	MArtPixel.P(g, C[1], [sx - 8, sy - 1, sx + 5, sy - 2, sx + 8, sy + 6, 8, hip + 3, -9, hip + 4, sx - 10, sy + 7])
	MArtPixel.P(g, B[3], [sx + 1, sy - 1, sx + 5, sy - 1, sx + 5, sy + 8, sx + 2, sy + 10])
	MArtPixel.L(g, sx + 3, sy, sx + 4, sy + 9, 2, MArtBestiario.DYE.verde[2])
	MArtPixel.P(g, C[2], [sx + 5, sy - 1, sx + 8, sy + 6, 9, hip + 2, 6, hip + 2])
	for i in [0, 5]:
		MArtPixel.R(g, sx + 3, sy + 12 + i, 2, 2, S[4])
	Bestiario.head(g, hx, hy, [MArtPalette.PAL.dead[1], MArtPalette.PAL.dead[2], MArtPalette.PAL.dead[3]])
	MArtPixel.R(g, hx + 1, hy - 4, 8, 2, "#5f8f4a")
	MArtPixel.P(g, "#7fb562", [hx - 1, hy - 7, hx + 12, hy - 6, hx + 10, hy - 3, hx - 1, hy - 4])
	MArtPixel.P(g, C[0], [hx - 7, hy - 7, hx - 8, hy - 25, hx + 7, hy - 26, hx + 7, hy - 7])
	MArtPixel.P(g, C[2], [hx + 2, hy - 25, hx + 6, hy - 25, hx + 6, hy - 8, hx + 3, hy - 8])
	MArtPixel.R(g, hx - 7, hy - 11, 14, 3, MArtBestiario.DYE.verde[2])
	MArtPixel.P(g, C[0], [hx - 13, hy - 9, hx + 13, hy - 10, hx + 12, hy - 6, hx - 12, hy - 6])
	var _t = { wind = [-15, 3], lunge = [24, 9], cast = [16, -4], hurt = [-10, 2] }.get(JS.k(a))
	var w = _t if _t != null else [9, 19]
	var x = sx + JS.at(w, 0)
	var y = sy + JS.at(w, 1)
	Bestiario.arm(g, sx + 3, sy + 4, x, y, C[2])
	if a == "cast":
		for i2 in 3:
			MArtPixel.P(g, B[3] if i2 % 2 else B[4], [x + i2 * 3, y - 9 + i2 * 4, x + 9 + i2 * 3, y - 11 + i2 * 4, x + 11 + i2 * 3, y - 5 + i2 * 4, x + 2 + i2 * 3, y - 3 + i2 * 4])
	else:
		MArtPixel.R(g, x - 8, y + 2, 18, 13, MArtPalette.PAL.wood[2])
		MArtPixel.R(g, x - 8, y + 2, 18, 3, MArtPalette.PAL.wood[4])
		MArtPixel.R(g, x - 1, y + 6, 4, 4, S[4])
		MArtPixel.O(g, x + 1, y + 2, 4, MArtPalette.PAL.wood[3], PI, MArtPixel.TAU_, 2)
		if a == "lunge" or a == "wind":
			for i3 in 4:
				MArtPixel.P(g, B[4], [x - 7 + i3 * 4, y + 2, x - 5 + i3 * 4, y - 3, x - 3 + i3 * 4, y + 2])

# Sereno: capote con esclavina, gorra, chuzo y farol. Donde debería haber cara hay una esfera de reloj sin agujas
static func sereno(g = null, a = null, f = null):
	var C = ["#17191f", "#2b3038", "#4a515a"]
	var q = Bestiario.body(g, a, f, { coat = C, pants = [MArtPalette.PAL.earth[0], MArtPalette.PAL.earth[1]], tall = 5, tail = 1 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy")
	var E = MArtPalette.PAL.ember
	var S = MArtPalette.PAL.steel
	var cast = a == "cast"
	var lx = sx - 13 if cast else sx - 13
	var ly = sy - 16 if cast else sy + 14
	Bestiario.arm(g, sx - 5, sy + 4, lx, ly, C[0])
	MArtPixel.P(g, C[1], [sx - 8, sy, sx + 6, sy - 1, sx + 8, sy + 8, 10, hip + 8] + MArtCharacters.rag(9, hip + 10, -11, hip + 12, 5, 3, f) + [sx - 10, sy + 8])
	MArtPixel.L(g, sx + 1, sy + 8, 1, hip + 8, 1, C[0])
	MArtPixel.P(g, C[2], [sx - 11, sy + 8, sx - 8, sy - 4, sx + 6, sy - 5, sx + 11, sy + 8, sx, sy + 11])
	MArtPixel.P(g, C[1], [sx - 11, sy + 8, sx - 8, sy - 4, sx - 3, sy - 4, sx - 4, sy + 10])
	for i in [0, 4]:
		MArtPixel.R(g, sx + 3, sy + i, 2, 2, MArtPalette.PAL.sand[4])
	MArtPixel.D(g, hx + 1, hy - 2, 9, MArtPalette.PAL.sand[1])
	MArtPixel.D(g, hx + 1, hy - 2, 7, E[4] if cast else MArtPalette.PAL.bone[4])
	for i2 in 8:
		var u = i2 / 8.0 * MArtPixel.TAU_
		MArtPixel.R(g, hx + cos(u) * 5.5, hy - 3 + sin(u) * 5.5, 1, 1 if i2 % 2 else 2, MArtPalette.PAL.ink)
	MArtPixel.D(g, hx + 1, hy - 2, 1.5, MArtPalette.PAL.ink)
	MArtPixel.P(g, C[0], [hx - 9, hy - 8, hx - 8, hy - 15, hx + 8, hy - 16, hx + 9, hy - 8])
	MArtPixel.P(g, C[2], [hx + 1, hy - 15, hx + 8, hy - 16, hx + 9, hy - 9, hx + 2, hy - 9])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx - 9, hy - 9, hx + 14, hy - 9, hx + 12, hy - 6, hx - 8, hy - 6])
	MArtPixel.R(g, lx - 5, ly + 2, 11, 14, S[1])
	MArtPixel.R(g, lx - 3, ly + 4, 7, 10, E[4] if cast else E[3])
	MArtPixel.R(g, lx - 1, ly + 7, 3, 5, E[4])
	MArtPixel.R(g, lx - 5, ly + 1, 11, 2, S[3])
	MArtPixel.O(g, lx, ly, 4, S[3], PI, MArtPixel.TAU_, 2)
	var _t = { wind = [-7, 8, 0], lunge = [21, 9, 0], cast = [14, 6, -1.45], hurt = [6, 8, -0.8], open = [12, 14, 0.5] }.get(JS.k(a))
	var k = _t if _t != null else [13, 10, -1.35]
	var x = sx + JS.at(k, 0)
	var y = sy + JS.at(k, 1)
	var r = func(...p: Array): return MArtPixel.spin(p, JS.at(k, 2), x, y)
	MArtPixel.P(g, MArtPalette.PAL.wood[3], r.call(-24, -1, 26, -1, 26, 2, -24, 2))
	MArtPixel.P(g, S[4], r.call(26, -5, 39, 0, 26, 5, 29, 0))
	Bestiario.arm(g, sx + 4, sy + 4, x, y, C[2])

# --- de js/art/jefes.js ---
# Los tres jefes. Cuervo usa el lienzo normal; el Turno y el Custodio, el grande (400x340, pies en 200,270).

# ABEL CUERVO: levita de plumas, chistera hundida, media cara de hueso y la marca de la soga
static func cuervo(g = null, a = null, f = null, aim = null):
	if a == "roll":
		Bestiario.ball(g, f, ["#0d0a10", "#1c1722", "#3a3145"], MArtBestiario.DYE.rojo)
		return
	var C = ["#0d0a10", "#1c1722", "#3a3145"]
	var W = MArtPalette.PAL.crimson
	var q = Bestiario.body(g, "idle" if a == "duel" else a, f, { coat = C, pants = [MArtBestiario.DYE.negro[0], MArtBestiario.DYE.negro[2]], tall = 7, boot = MArtPalette.PAL.ink })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var t = q.get("t")
	var hy = q.get("hy", NAN) - 1
	var fl = 9 if a == "run" or a == "lunge" else 0
	# faldón de plumas
	for i in 6:
		var x = -12 + i * 3 - fl
		var y = hip + 12 + i % 2 * 6 + sin(t + f + i) * 1.5
		MArtPixel.P(g, C[1] if i % 2 else C[0], [sx - 8 + i * 1.5, sy + 8, sx - 2 + i * 1.5, sy + 8, x + 5, y - 6, x, y, x - 3, y - 7])
	MArtPixel.P(g, C[1], [sx - 8, sy - 1, sx + 5, sy - 2, sx + 8, sy + 6, 7, hip, 10, hip + 9, 4, hip + 8, 2, hip - 1, -8, hip + 1, sx - 10, sy + 7])
	MArtPixel.P(g, W[1], [sx, sy, sx + 5, sy - 1, 6, hip, 1, hip + 1])
	for i2 in 4:
		MArtPixel.R(g, 3 + sx * (1 - i2 / 4.0), sy + 4 + i2 * 5, 2, 2, MArtPalette.PAL.steel[4])
	MArtPixel.P(g, C[2], [sx + 4, sy - 1, sx + 8, sy + 6, 9, hip + 4, 7, hip + 3])
	MArtPixel.P(g, MArtPalette.PAL.wood[1], [-8, hip - 2, 8, hip - 5, 8, hip - 1, -8, hip + 2])
	MArtPixel.R(g, 4, hip - 5, 4, 4, MArtPalette.PAL.steel[4])
	# hombreras de plumas
	for i3 in 6:
		MArtPixel.P(g, C[2] if i3 % 2 else C[1], [sx - 13 + i3 * 4, sy + 6 - i3 % 2 * 2, sx - 11 + i3 * 4, sy - 4, sx - 7 + i3 * 4, sy - 3])
	MArtPixel.P(g, MArtPalette.PAL.skin[0], [sx, sy - 1, sx + 5, sy - 1, hx + 3, hy + 2, hx - 3, hy + 2])
	MArtPixel.L(g, hx - 4, hy + 5, hx + 4, hy + 4, 1, W[3])
	MArtPixel.P(g, MArtPalette.PAL.bone[2], [hx - 5, hy - 8, hx + 5, hy - 8, hx + 9, hy - 3, hx + 5, hy - 1, hx + 5, hy + 4, hx, hy + 6, hx - 5, hy + 2])
	MArtPixel.P(g, MArtPalette.PAL.bone[4], [hx + 2, hy - 7, hx + 8, hy - 3, hx + 4, hy - 2])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx + 1, hy - 5, hx + 5, hy - 5, hx + 5, hy - 1, hx + 1, hy - 2])
	MArtPixel.R(g, hx + 3, hy - 4, 2, 2, W[4])
	MArtPixel.L(g, hx + 1, hy + 2, hx + 6, hy + 1, 1, MArtPalette.PAL.ink)
	for i4 in 3:
		MArtPixel.R(g, hx + 1 + i4 * 2, hy + 1, 1, 3, MArtPalette.PAL.ink)
	MArtPixel.P(g, "#0d0a10", [hx - 6, hy - 8, hx - 1, hy - 8, hx - 3, hy + 2, hx - 9, hy + 9, hx - 7, hy])
	MArtPixel.P(g, C[1], [hx - 7, hy - 8, hx - 9, hy - 25, hx + 7, hy - 27, hx + 7, hy - 8])
	MArtPixel.P(g, C[2], [hx + 2, hy - 9, hx + 2, hy - 25, hx + 7, hy - 26, hx + 6, hy - 9])
	MArtPixel.R(g, hx - 8, hy - 12, 15, 3, W[2])
	MArtPixel.P(g, C[1], [hx - 14, hy - 10, hx + 15, hy - 11, hx + 14, hy - 7, hx - 13, hy - 6])
	MArtPixel.L(g, hx - 11, hy - 10, hx + 13, hy - 11, 1, C[2])
	for _d in [[-17, -31], [-12, -35], [-7, -34]]:
		var dx = _d[0]
		var dy = _d[1]
		MArtPixel.P(g, C[2], [hx - 7, hy - 12, hx + dx, hy + dy, hx - 3, hy - 13])
	if a == "reload":
		Bestiario.gunShape(g, sx + 13, sy + 8, -0.6, 20, ["", "", "#57545a", "#d3cdc0", "#ffffff"])
		Bestiario.arm(g, sx + 3, sy + 4, sx + 12, sy + 9, C[2])
		Bestiario.arm(g, sx - 3, sy + 5, sx + 16 - f % 2 * 7, sy + 12, C[1])
		return
	if a == "duel":
		Bestiario.gunShape(g, 10, hip + 4, 1.4, 18, ["", "", "#57545a", "#d3cdc0", "#ffffff"])
		Bestiario.arm(g, sx + 4, sy + 4, 14, hip - 1, C[2])
		return
	var an = aim if a == "aim" else -2.2 if a == "wind" else 0.1 if a == "lunge" else 1.2 if a == "hurt" or a == "broken" else 0.7
	var l = 22 if a == "aim" else 16
	var x2 = sx + 4 + cos(an) * l
	var y2 = sy + 5 + sin(an) * l
	Bestiario.gunShape(g, x2, y2, an, 22, ["", "", "#57545a", "#d3cdc0", "#ffffff"])
	Bestiario.arm(g, sx + 4, sy + 4, x2, y2, C[2], 7)
	if a == "aim":
		Bestiario.arm(g, sx - 4, sy + 4, x2 - 3, y2 - 5, C[1], 5)

# EL TURNO: ciento trece mineros fundidos en una pared de carne y veta. v = fase
static func horror(g = null, a = null, f = null, _n = null, v = 1):
	if v == null:
		v = 1
	if a == "dive":
		for i in 9:
			MArtPixel.P(g, MArtPalette.PAL.violet[2] if i % 2 else "#2a1a2c", [-52 + i * 12, 0, -46 + i * 12, -14 - i * 7 % 5 * 7 - f * 3, -38 + i * 12, 0])
		return
	var K = ["#170d14", "#2f1923", "#532b34", "#7e4a48", "#a87263"]
	var V = MArtPalette.PAL.violet
	var B = MArtPalette.PAL.bone
	var Z = MArtPalette.PAL.dead
	var open = a == "open" or a == "hurt"
	var br = JS.at([0, 2, 4, 2], JS.mod(f, 4))
	var slam = a == "slam"
	var thr = a == "throw"
	var cast = a == "cast"
	var roar = a == "scream"
	var top = -116 + br + (10 if open else -10 if roar else 0)
	# raíces de carne
	for i2 in 11:
		var x = -80 + i2 * 16
		MArtPixel.limb(g, K[1], x * 0.5, -22, 18, x, -3, 7)
		MArtPixel.limb(g, JS.at(K, i2 % 2 + 1), x, -4, 8, x + sign(x if x else 1) * 13, 0, 3)
	# cristales de veta en la espalda: crecen con la fase
	for i3 in range(5 + v * 2):
		var u = -2.75 + i3 * 0.27
		var l = 26 + i3 * 37 % 23 + v * 7
		var x2 = -8 + cos(u) * 40
		var y = -62 + sin(u) * 42
		var p = func(...z: Array): return MArtPixel.spin(z, u, x2, y)
		MArtPixel.P(g, JS.at(V, 1 + i3 % 2), p.call(0, -8, l * 0.7, -5, l, 0, l * 0.7, 5, 0, 8))
		MArtPixel.P(g, V[3], p.call(0, -6, l * 0.7, -5, l, 0, 0, -1))
		if v > 1:
			MArtPixel.P(g, V[4], p.call(l * 0.6, -3, l * 0.8, -3, l, 0, l * 0.7, 0))
	# brazo gigante trasero
	var _f_big = func(sx = null, sy = null, hx = null, hy = null, k = null, w = null):
		var _d = MArtPixel.joint(sx, sy, hx, hy, 46, -1)
		var ex = _d[0]
		var ey = _d[1]
		MArtPixel.limb(g, JS.at(K, k), sx, sy, w, ex, ey, w - 5)
		MArtPixel.limb(g, JS.at(K, k + 1), ex, ey, w - 5, hx, hy, w - 7)
		for i4 in 4:
			var d = 0.2 + i4 * 0.2
			MArtPixel.D(g, ex + (hx - ex) * d, ey + (hy - ey) * d, 3, JS.at(K, k))
		for i5 in 4:
			MArtPixel.limb(g, Z[2], hx - 6 + i5 * 6, hy, 6, hx - 11 + i5 * 9, hy + 11, 3)
	var big = _f_big
	big.call(-42, -74, -84 if roar or cast else -74, -120 if roar else -14 if cast else -14 + br, 1, 24)
	# masa
	MArtPixel.P(g, K[1], [-64, -8, -62, -46, -50, -82, -28, top + 8, 6, top, 34, top + 12, 54, -76, 64, -44, 66, -8, 40, 0, -44, 0])
	MArtPixel.P(g, K[2], [-20, top + 8, 6, top, 34, top + 12, 54, -76, 64, -44, 62, -16, 30, -30, -6, -60])
	MArtPixel.P(g, K[3], [10, top + 3, 34, top + 13, 53, -76, 58, -58, 38, -74])
	var r = MArtPixel.seeded(9)
	for i6 in 40:
		var x3 = -56 + r.call() * 112
		var y2 = -10 - r.call() * 80
		MArtPixel.O(g, x3, y2, 4 + r.call() * 8, JS.at(K, 0 if r.call() < 0.5 else 1), 3.4, 5.9, 2)
	for i7 in range(7 + v * 3):
		var x4 = -56 + r.call() * 108
		var y3 = -12 - r.call() * 74
		var l2 = 8 + r.call() * 14
		var n = r.call() * 6
		MArtPixel.L(g, x4, y3, x4 + cos(n) * l2, y3 + sin(n) * l2, 2, JS.at(V, 2 + JS.mod(i7 + f, 2)))
		MArtPixel.L(g, x4 + cos(n) * l2, y3 + sin(n) * l2, x4 + cos(n + 1) * l2, y3 + sin(n + 1) * l2 + 4, 1, V[3])
	# cabezas de mineros con casco y brazos pidiendo salir
	var _f_man = func(x5 = null, y4 = null, s = null, k2 = null, m = null, lit = null):
		MArtPixel.D(g, x5, y4, s, JS.at(Z, k2))
		MArtPixel.P(g, MArtPalette.PAL.ink, [x5 - s * 0.5, y4 - s * 0.3, x5 - 1, y4 - s * 0.3, x5 - 1, y4 + s * 0.15, x5 - s * 0.5, y4 + s * 0.15])
		MArtPixel.P(g, MArtPalette.PAL.ink, [x5 + 2, y4 - s * 0.3, x5 + s * 0.7, y4 - s * 0.3, x5 + s * 0.7, y4 + s * 0.15, x5 + 2, y4 + s * 0.15])
		MArtPixel.P(g, MArtPalette.PAL.ink, [x5 - s * 0.4, y4 + s * 0.4, x5 + s * 0.5, y4 + s * 0.4, x5 + s * 0.3, y4 + s * 0.4 + m, x5 - s * 0.2, y4 + s * 0.4 + m])
		MArtPixel.R(g, x5 + s * 0.3, y4 - s * 0.2, 2, 2, V[4])
		MArtPixel.P(g, MArtPalette.PAL.sand[1], [x5 - s - 2, y4 - s * 0.5, x5 - s * 0.6, y4 - s * 1.35, x5 + s * 0.6, y4 - s * 1.35, x5 + s + 3, y4 - s * 0.5])
		if lit:
			MArtPixel.D(g, x5 + s * 0.6, y4 - s, 3, MArtPalette.PAL.ember[3])
			MArtPixel.D(g, x5 + s * 0.6, y4 - s, 1, MArtPalette.PAL.ember[4])
	var man = _f_man
	for _d2 in [[-40, -50, -20, -16], [-50, -26, -22, 4], [44, -28, 24, 2], [-10, top + 20, -8, -28]]:
		var x6 = _d2[0]
		var y5 = _d2[1]
		var dx = _d2[2]
		var dy = _d2[3]
		var w2 = sin(f + x6) * 4
		MArtPixel.limb(g, Z[1], x6, y5, 7, x6 + dx, y5 + dy + w2, 5)
		for i8 in 3:
			MArtPixel.L(g, x6 + dx, y5 + dy + w2, x6 + dx + sign(dx) * 4, y5 + dy + w2 - 4 + i8 * 3, 1, Z[3])
	man.call(-44, -62, 11, 1, 4 + br, 0)
	man.call(-26, -88, 10, 1, 6, 1)
	man.call(-30, -28, 12, 2, 5 - br * 0.5, 0)
	man.call(46, -58, 10, 2, 5, 0)
	man.call(34, -92, 9, 2, 4 + br, 1)
	# costillar: cerrado como una reja, abierto deja ver el corazón de veta
	var cx = 10
	var cy = -40
	if open:
		MArtPixel.P(g, MArtPalette.PAL.ink, [cx - 26, cy - 26, cx + 8, cy - 32, cx + 32, cy - 14, cx + 30, cy + 18, cx + 4, cy + 28, cx - 24, cy + 18])
		MArtPixel.D(g, cx + 3, cy, 21, MArtPalette.PAL.crimson[2])
		MArtPixel.D(g, cx + 4, cy - 1, 16 + br * 0.5, MArtPalette.PAL.crimson[4])
		MArtPixel.star(g, V[3], cx + 4, cy - 1, 7, 18, 9, f + 2)
		MArtPixel.D(g, cx + 4, cy - 1, 7, V[4])
		MArtPixel.D(g, cx + 5, cy - 2, 3, "#ffffff")
		for i9 in 5:
			MArtPixel.P(g, B[3], [cx - 27, cy - 22 + i9 * 10, cx - 24, cy - 26 + i9 * 10, cx - 12, cy - 20 + i9 * 9, cx - 13, cy - 18 + i9 * 9])
			MArtPixel.P(g, B[3], [cx + 34, cy - 20 + i9 * 9, cx + 32, cy - 24 + i9 * 9, cx + 20, cy - 18 + i9 * 8, cx + 21, cy - 16 + i9 * 8])
	else:
		MArtPixel.P(g, K[0], [cx - 22, cy - 22, cx + 24, cy - 24, cx + 28, cy + 14, cx - 20, cy + 18])
		MArtPixel.D(g, cx + 3, cy, 9, V[1])
		MArtPixel.D(g, cx + 3, cy, 5, JS.at(V, 2 + JS.mod(f, 2)))
		for i10 in 5:
			MArtPixel.limb(g, B[1], cx - 24, cy - 20 + i10 * 9, 5, cx + 1, cy - 16 + i10 * 8, 4)
			MArtPixel.limb(g, B[2], cx + 28, cy - 22 + i10 * 9, 5, cx + 5, cy - 16 + i10 * 8, 4)
		MArtPixel.L(g, cx + 3, cy - 20, cx + 3, cy + 20, 4, B[2])
	# cabeza mayor: el capataz
	var hx2 = 16
	var hy2 = top - 2 + (8 if open else 0)
	var jw = 22 if roar or thr else 12 if open else 7 + br * 0.6
	MArtPixel.limb(g, K[2], 8, top + 20, 26, hx2, hy2 + 6, 22)
	MArtPixel.P(g, Z[1], [hx2 - 12, hy2 + 8, hx2 + 18, hy2 + 6, hx2 + 15, hy2 + 10 + jw, hx2 - 8, hy2 + 12 + jw])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx2 - 8, hy2 + 6, hx2 + 17, hy2 + 5, hx2 + 13, hy2 + 5 + jw, hx2 - 5, hy2 + 6 + jw])
	if thr:
		MArtPixel.D(g, hx2 + 5, hy2 + 14, 7, "#c4d66a")
	MArtPixel.P(g, Z[3], [hx2 - 18, hy2 - 12, hx2 - 4, hy2 - 24, hx2 + 14, hy2 - 20, hx2 + 24, hy2 - 4, hx2 + 20, hy2 + 7, hx2 - 12, hy2 + 9])
	MArtPixel.P(g, Z[2], [hx2 - 18, hy2 - 12, hx2 - 6, hy2 - 22, hx2 - 4, hy2 + 8, hx2 - 12, hy2 + 9])
	for i11 in 7:
		MArtPixel.R(g, hx2 - 6 + i11 * 4, hy2 + 6, 3, 5, B[4])
	for x7 in [-4, 11]:
		MArtPixel.D(g, hx2 + x7, hy2 - 4, 6, MArtPalette.PAL.ink)
		MArtPixel.D(g, hx2 + x7 + 1, hy2 - 4, 3, MArtPalette.PAL.crimson[4] if roar or v > 2 else V[4])
	MArtPixel.P(g, MArtPalette.PAL.sand[1], [hx2 - 24, hy2 - 12, hx2 - 16, hy2 - 30, hx2 + 2, hy2 - 38, hx2 + 18, hy2 - 30, hx2 + 28, hy2 - 11])
	MArtPixel.P(g, MArtPalette.PAL.sand[2], [hx2 + 2, hy2 - 36, hx2 + 16, hy2 - 29, hx2 + 22, hy2 - 15, hx2 + 4, hy2 - 17])
	MArtPixel.D(g, hx2 + 17, hy2 - 24, 7, MArtPalette.PAL.ink)
	MArtPixel.D(g, hx2 + 17, hy2 - 24, 5, MArtPalette.PAL.ember[3])
	MArtPixel.D(g, hx2 + 18, hy2 - 25, 2, MArtPalette.PAL.ember[4])
	# brazo gigante delantero
	big.call(48, -72, 60 if slam else 70 if cast else 88 if roar else 82, -132 if slam else -12 if cast else -112 if roar else -16 + br, 2, 28)

# EL CUSTODIO: santo de piedra con campana por cabeza. Flota: los pies quedan en el aire
static func custodio(g = null, a = null, f = null):
	var S = ["#20262a", "#3d474a", "#66726f", "#9aa195", "#d5d6c2"]
	var E = MArtPalette.PAL.ember
	var G1 = MArtPalette.PAL.sand
	var toll = a == "toll"
	var open = a == "open" or a == "hurt" or a == "broken"
	var cast = a == "cast"
	var ch = a == "charge" or a == "brace"
	var sw = a == "up" or a == "swing"
	var w = sin(f / 4.0 * MArtPixel.TAU_) * 3
	var ln = 20 if a == "charge" else 12 if open else -8 if a == "brace" else 0
	var sy = -104
	var hx = 4 + ln * 1.3
	var hy = -128 + (7 if open else 0)
	var tilt = JS.at([-0.35, 0, 0.35, 0], JS.mod(f, 4)) if toll else ln * 0.012
	# aureola de rayos: apagada cuando queda abierto
	for i in 24:
		var u = i / 24.0 * MArtPixel.TAU_ + (f * 0.065 if cast or toll else 0)
		var l = 40 if i % 2 else 54
		MArtPixel.P(g, G1[1] if open else G1[3] if i % 2 else E[3], [
			hx - 4 + cos(u - 0.06) * 27, hy - 2 + sin(u - 0.06) * 27, hx - 4 + cos(u) * l, hy - 2 + sin(u) * l, hx - 4 + cos(u + 0.06) * 27,
			hy - 2 + sin(u + 0.06) * 27,
		])
	MArtPixel.O(g, hx - 4, hy - 2, 27, G1[2] if open else E[4], 0, MArtPixel.TAU_, 3)
	MArtPixel.O(g, hx - 4, hy - 2, 33, G1[2], 0, MArtPixel.TAU_, 2)
	var _f_arm = func(x = null, y = null, ex = null, ey = null, hx2 = null, hy2 = null, k = null, wd = null):
		MArtPixel.limb(g, JS.at(S, k), x, y, wd, ex, ey, wd - 4)
		MArtPixel.limb(g, JS.at(S, k + 1), ex, ey, wd - 4, hx2, hy2, wd - 7)
		MArtPixel.P(g, JS.at(S, k), [ex - 9, ey - 4, ex + 9, ey - 6, ex + 6, ey + 20, ex, ey + 14, ex - 7, ey + 22])
		MArtPixel.D(g, hx2, hy2, 5, JS.at(S, k + 1))
	var arm2 = _f_arm
	# segundo par de brazos, abiertos en cruz
	arm2.call(-14 + ln, sy + 14, -44 + ln, sy + (-8 if cast else 24), -50 + ln, sy + (-40 if cast else 2), 1, 15)
	arm2.call(16 + ln, sy + 14, 46 + ln, sy + (-8 if cast else 26), 54 + ln, sy + (-40 if cast else 4), 1, 15)
	if cast:
		for x2 in [-50, 54]:
			MArtPixel.star(g, E[3], x2 + ln, sy - 46, 5, 13, 8, f)
			MArtPixel.D(g, x2 + ln, sy - 46, 4, E[4])
	# manto de piedra hasta el suelo, deshecho en ceniza
	MArtPixel.P(g, S[1], [-22 + ln, sy + 6, -10 + ln, sy - 4, 14 + ln, sy - 5, 26 + ln, sy + 6, 24 + ln * 0.5, -52, 34 - ln * 0.4, -14 + w] + MArtCharacters.rag(30 - ln * 0.4, -4 + w, -32 - ln, -5 - w, 9, 6, f) + [-30 - ln, -22, -22 + ln * 0.4, -54])
	MArtPixel.P(g, S[2], [2 + ln, sy - 4, 14 + ln, sy - 5, 26 + ln, sy + 6, 24 + ln * 0.5, -52, 34 - ln * 0.4, -14 + w, 12, -10, 8 + ln * 0.5, -54])
	MArtPixel.P(g, S[3], [16 + ln, sy - 3, 26 + ln, sy + 6, 24 + ln * 0.5, -50, 19 + ln * 0.5, -50])
	for _d in [[-18, 2], [-8, -4], [3, 3], [14, -2], [25, 4]]:
		var x3 = _d[0]
		var y2 = _d[1]
		MArtPixel.L(g, x3 * 0.7 + ln * 0.6, -58, x3 - ln * 0.4, -12 + y2, 2, S[0])
	MArtPixel.P(g, G1[2], [-3 + ln * 0.8, sy + 4, 12 + ln * 0.8, sy + 3, 16, -16 + w, 9, -10 + w, 1, -17 + w])
	MArtPixel.P(g, G1[3], [6 + ln * 0.8, sy + 4, 12 + ln * 0.8, sy + 3, 16, -16 + w, 11, -13 + w])
	for i2 in 3:
		var y3 = sy + 26 + i2 * 20
		var x4 = 5 + ln * 0.8 * (1 - i2 / 3.0)
		MArtPixel.R(g, x4, y3 - 6, 3, 13, MArtPalette.PAL.crimson[2])
		MArtPixel.R(g, x4 - 4, y3 - 3, 11, 3, MArtPalette.PAL.crimson[2])
	MArtPixel.L(g, -22 + ln * 0.6, -54, 25 + ln * 0.6, -57, 5, G1[1])
	MArtPixel.L(g, -22 + ln * 0.6, -56, 25 + ln * 0.6, -59, 1, G1[4])
	if open:
		MArtPixel.P(g, MArtPalette.PAL.ink, [-6 + ln, sy + 10, 16 + ln, sy + 8, 20 + ln, sy + 30, 6 + ln, sy + 38, -8 + ln, sy + 30])
		MArtPixel.D(g, 6 + ln, sy + 22, 9, E[2])
		MArtPixel.D(g, 6 + ln, sy + 22, 5, E[4])
		MArtPixel.star(g, E[3], 6 + ln, sy + 22, 6, 17, 9, f)
	# campana por cabeza
	var q = func(...p: Array): return MArtPixel.spin(p, tilt, hx, hy - 20)
	var B = [MArtPalette.PAL.wood[2], G1[1], G1[2], G1[3], G1[5]]
	MArtPixel.P(g, S[2], [hx - 8, hy + 30, hx + 8, hy + 28, hx + 5, hy + 8, hx - 5, hy + 8])
	MArtPixel.P(g, MArtPalette.PAL.ink, q.call(-13, 34, 14, 34, 10, 45, -9, 45))
	JS.v(MArtPixel.D, [g] + q.call(1 - tilt * 26, 41) + [5, S[3]])
	MArtPixel.P(g, B[1], q.call(-7, 0, 7, 0, 13, 7, 16, 24, 23, 36, -23, 36, -16, 24, -13, 7))
	MArtPixel.P(g, B[2], q.call(-2, 0, 7, 0, 13, 7, 16, 24, 23, 36, 0, 36))
	MArtPixel.P(g, B[3], q.call(7, 3, 12, 8, 15, 24, 21, 35, 14, 35, 10, 22))
	MArtPixel.P(g, B[4], q.call(9, 6, 11, 9, 13, 22, 11, 22))
	for y4 in [10, 29]:
		MArtPixel.P(g, B[0], q.call(-15 - (4 if y4 > 20 else 0), y4, 15 + (4 if y4 > 20 else 0), y4, 15 + (5 if y4 > 20 else 0), y4 + 2, -15 - (5 if y4 > 20 else 0), y4 + 2))
	MArtPixel.P(g, B[1], q.call(-4, -8, 4, -8, 5, 1, -5, 1))
	MArtPixel.P(g, MArtPalette.PAL.ink, q.call(3, 14, 13, 14, 13, 17, 3, 17))
	MArtPixel.P(g, "#ffffff" if toll else E[3], q.call(6, 14, 10, 14, 10, 17, 6, 17))
	JS.v(MArtPixel.L, [g] + q.call(-12, 34) + q.call(-7, 18) + [1, MArtPalette.PAL.ink])
	# brazos principales: báculo a un lado, incensario al otro
	if ch:
		arm2.call(20 + ln, sy + 10, 38 + ln, sy + 30, 52 + ln, sy + 44, 2, 18)
		var p2 = func(...z: Array): return MArtPixel.spin(z, 0.12, 52 + ln, sy + 44)
		MArtPixel.P(g, G1[2], p2.call(-54, -3, 52, -3, 52, 3, -54, 3))
		MArtPixel.P(g, E[4], p2.call(48, -9, 78, 0, 48, 9))
	else:
		var up = cast or toll
		arm2.call(20 + ln, sy + 10, 36 + ln, sy + (6 if up else 32), 42 + ln, sy + (-14 if up else 44), 2, 18)
		var x5 = 42 + ln
		var y5 = sy + (-14 if up else 44)
		MArtPixel.L(g, x5, y5 - 56, x5 + 2, y5 + 46, 5, G1[1])
		MArtPixel.L(g, x5 - 1, y5 - 56, x5 + 1, y5 + 46, 1, G1[4])
		MArtPixel.O(g, x5, y5 - 62, 11, G1[3], 0, MArtPixel.TAU_, 4)
		MArtPixel.D(g, x5, y5 - 62, 4, E[3])
	if not sw or a == "up":
		arm2.call(-20 + ln, sy + 12, -36 + ln, sy + 34, -34 + ln, sy + (22 if a == "up" else 54), 1, 17)
		var x6 = -34 + ln
		var y6 = sy + (22 if a == "up" else 54)
		MArtPixel.L(g, x6, y6, x6 - 4 + w, y6 + 24, 1, G1[4])
		MArtPixel.D(g, x6 - 4 + w, y6 + 32, 9, B[1])
		MArtPixel.D(g, x6 - 3 + w, y6 + 31, 6, B[2])
		MArtPixel.R(g, x6 - 9 + w, y6 + 30, 11, 2, E[3])
		MArtPixel.P(g, B[2], [x6 - 10 + w, y6 + 25, x6 - 4 + w, y6 + 18, x6 + 2 + w, y6 + 25])
	else:
		arm2.call(-20 + ln, sy + 12, -38 + ln, sy + 20, -30 + ln, sy + 46, 1, 17)

# --- de js/art/jefe-ventura.js ---
# EVARISTO VENTURA: frac verde, chistera, papada y una caja fuerte por vientre. Lienzo grande, pies en (0, 0)

static func ventura(g = null, a = null, f = null):
	var C = ["#0f1712", "#1f3024", "#34503a", "#587a55"]
	var G1 = MArtPalette.PAL.sand
	var S = MArtPalette.PAL.steel
	var E = MArtPalette.PAL.ember
	var K = MArtPalette.PAL.skin if MArtPalette.PAL.skin != null else MArtPalette.PAL.dead
	var B = MArtPalette.PAL.bone
	var t = f / 8.0 * MArtPixel.TAU_
	var open = a == "open" or a == "hurt" or a == "broken"
	var ch = a == "charge" or a == "brace"
	var roar = a == "scream"
	var slam = a == "slam"
	var thr = a == "throw" or a == "cast"
	var run = a == "run"
	var br = abs(sin(t)) * -4 if run else JS.at([0, 1, 2, 1], JS.mod(f, 4))
	var ln = 14 if ch else -4 if open else -6 if slam else 0
	var y0 = -74 + br + (12 if ch else 0)
	# piernas cortas con polainas
	for _d in [[-18, 0], [16, PI]]:
		var x = JS.at(_d, 0)
		var p = JS.at(_d, 1)
		var s = sin(t * (2 if a == "charge" else 1) + p) * 11 if run or a == "charge" else 0
		MArtPixel.limb(g, C[0], x + ln * 0.3, -30 + br, 20, x + s * 0.5, -15, 15)
		MArtPixel.limb(g, C[1], x + s * 0.5, -15, 14, x + s, -5, 11)
		MArtPixel.P(g, B[2], [x + s - 7, -10, x + s + 7, -10, x + s + 8, -4, x + s - 7, -4])
		MArtPixel.P(g, MArtPalette.PAL.ink, [x + s - 9, -5, x + s + 9, -5, x + s + 17, 0, x + s - 9, 0])
	# faldones del frac
	MArtPixel.P(g, C[0], [-38 + ln, y0 + 20, -20, -22] + MArtCharacters.rag(-24, -10, -50 - (12 if ch else 0), -14, 5, 4, f))
	var _f_arm = func(x2 = null, y = null, hx = null, hy = null, k = null, w = null):
		var _d2 = MArtPixel.joint(x2, y, hx, hy, 26, -1)
		var ex = _d2[0]
		var ey = _d2[1]
		MArtPixel.limb(g, JS.at(C, k), x2, y, w, ex, ey, w - 4)
		MArtPixel.limb(g, JS.at(C, k + 1), ex, ey, w - 4, hx, hy, w - 7)
		MArtPixel.P(g, B[4], [hx - 7, hy - 5, hx + 6, hy - 7, hx + 7, hy + 2, hx - 6, hy + 4])
		MArtPixel.D(g, hx + 1, hy + 4, 7, K[2])
		for i in 3:
			MArtPixel.D(g, hx - 3 + i * 4, hy + 9, 2, E[4] if i == 1 else (JS.at(K, 3) if JS.at(K, 3) else K[2]))
	var arm2 = _f_arm
	var back = [-44, y0 - 30] if thr else [-54, y0 - 34] if roar else [-18, y0 + 46] if ch else [-46, y0 + 48]
	arm2.call(-30 + ln, y0 + 4, back[0] + ln, back[1], 0, 22)
	if thr:
		for i2 in 4:
			MArtPixel.P(g, B[3] if i2 % 2 else B[4], [
				back[0] - 12 + i2 * 6, back[1] - 10 - i2 * 4, back[0] + i2 * 6, back[1] - 14 - i2 * 4, back[0] + 3 + i2 * 6, back[1] + 2 - i2 * 4,
				back[0] - 9 + i2 * 6, back[1] + 5 - i2 * 4,
			])
	# corpachón
	MArtPixel.P(g, C[1], [
		-34 + ln, y0 - 4, -12 + ln, y0 - 18, 18 + ln, y0 - 18, 36 + ln, y0 - 2, 44 + ln * 0.7, y0 + 30, 36, -26 + br, 6, -18 + br, -32, -24 + br,
		-44 + ln * 0.6, y0 + 28,
	])
	MArtPixel.P(g, C[2], [18 + ln, y0 - 18, 36 + ln, y0 - 2, 44 + ln * 0.7, y0 + 30, 36, -26 + br, 28, -26, 34, y0 + 26, 24 + ln, y0])
	MArtPixel.P(g, C[3], [26 + ln, y0 - 12, 36 + ln, y0 - 1, 41 + ln * 0.7, y0 + 16, 36 + ln, y0 + 10])
	MArtPixel.P(g, B[3], [-8 + ln, y0 - 17, 18 + ln, y0 - 17, 12 + ln, y0 + 2, 0 + ln, y0 + 2])
	MArtPixel.P(g, MArtPalette.PAL.crimson[2], [-2 + ln, y0 - 14, 6 + ln, y0 - 10, 14 + ln, y0 - 14, 14 + ln, y0 - 5, 6 + ln, y0 - 9, -2 + ln, y0 - 5])
	# la caja: marco de hierro remachado, puerta redonda con rueda
	var cx = 6 + ln * 0.6
	var cy = y0 + 28
	MArtPixel.P(g, MArtPalette.PAL.ink, [cx - 28, cy - 24, cx + 28, cy - 25, cx + 30, cy + 25, cx - 27, cy + 25])
	MArtPixel.P(g, S[1], [cx - 26, cy - 22, cx + 26, cy - 23, cx + 28, cy + 23, cx - 25, cy + 23])
	MArtPixel.P(g, S[2], [cx + 4, cy - 22, cx + 26, cy - 23, cx + 28, cy + 23, cx + 8, cy + 23])
	for _d3 in [[-22, -18], [22, -19], [24, 19], [-21, 19]]:
		var x3 = _d3[0]
		var y2 = _d3[1]
		MArtPixel.D(g, cx + x3, cy + y2, 2, S[4])
	if open:
		MArtPixel.D(g, cx, cy, 21, MArtPalette.PAL.ink)
		MArtPixel.D(g, cx, cy, 18, E[1])
		MArtPixel.D(g, cx + 1, cy + 2, 13, E[2])
		MArtPixel.star(g, E[3], cx, cy + 1, 6, 16, 9, f)
		MArtPixel.D(g, cx, cy + 1, 6, E[4])
		MArtPixel.D(g, cx, cy, 2, "#ffffff")
		for i3 in 6:
			MArtPixel.R(g, cx - 14 + i3 * 5, cy + 11 - i3 * 7 % 4, 5, 3, E[4] if i3 % 2 else G1[4])
		MArtPixel.P(g, MArtPalette.PAL.ink, [cx + 21, cy - 24, cx + 35, cy - 19, cx + 36, cy + 20, cx + 21, cy + 24])
		MArtPixel.P(g, S[3], [cx + 23, cy - 20, cx + 33, cy - 16, cx + 34, cy + 17, cx + 23, cy + 20])
		MArtPixel.P(g, S[4], [cx + 30, cy - 17, cx + 33, cy - 16, cx + 34, cy + 17, cx + 31, cy + 18])
	else:
		MArtPixel.D(g, cx, cy, 21, MArtPalette.PAL.ink)
		MArtPixel.D(g, cx, cy, 19, S[2])
		MArtPixel.D(g, cx + 1, cy - 1, 16, S[3])
		MArtPixel.O(g, cx, cy, 18, S[4], 4, 6, 2)
		var u = f * 0.8 if ch else f * 0.5 if roar else 0.4
		for i4 in 5:
			MArtPixel.L(g, cx, cy, cx + cos(u + i4 * MArtPixel.TAU_ / 5.0) * 13, cy + sin(u + i4 * MArtPixel.TAU_ / 5.0) * 13, 3, G1[2])
		MArtPixel.O(g, cx, cy, 10, G1[4], 0, MArtPixel.TAU_, 2)
		MArtPixel.D(g, cx, cy, 4, E[3])
		MArtPixel.D(g, cx, cy - 1, 2, E[4])
	# leontina
	MArtPixel.L(g, cx - 34, cy - 14, cx - 22, cy - 4, 2, G1[4])
	# cabeza
	var hx2 = 8 + ln * 1.4
	var hy2 = y0 - 32 + (5 if open else 0)
	var m = 9 if roar or slam else 7 if open else 2 + (int(f) & 1)
	MArtPixel.P(g, K[1], [hx2 - 18, hy2 + 8, hx2 - 14, hy2 + 20, hx2 + 14, hy2 + 20, hx2 + 20, hy2 + 8, hx2 + 10, hy2, hx2 - 12, hy2])
	MArtPixel.P(g, K[2], [hx2 - 15, hy2 - 14, hx2 + 13, hy2 - 15, hx2 + 18, hy2 - 2, hx2 + 17, hy2 + 11, hx2 + 4, hy2 + 16, hx2 - 13, hy2 + 10])
	MArtPixel.P(g, JS.at(K, 3) if JS.at(K, 3) else K[2], [hx2 + 4, hy2 - 14, hx2 + 13, hy2 - 14, hx2 + 18, hy2 - 2, hx2 + 16, hy2 + 7, hx2 + 8, hy2 + 2])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx2, hy2 + 7, hx2 + 15, hy2 + 6, hx2 + 13, hy2 + 7 + m, hx2 + 2, hy2 + 8 + m])
	for i5 in 3:
		MArtPixel.R(g, hx2 + 3 + i5 * 4, hy2 + 7, 2, 2, E[4] if i5 == 1 else B[4])
	MArtPixel.P(g, B[2], [hx2 - 4, hy2 + 6, hx2 + 8, hy2 + 1, hx2 + 21, hy2 + 5, hx2 + 23, hy2 + 1, hx2 + 9, hy2 - 2, hx2 - 5, hy2 + 2])
	MArtPixel.D(g, hx2 + 2, hy2 - 5, 4, MArtPalette.PAL.ink)
	MArtPixel.D(g, hx2 + 2, hy2 - 5, 2, E[3])
	MArtPixel.O(g, hx2 + 12, hy2 - 5, 6, G1[4], 0, MArtPixel.TAU_, 2)
	MArtPixel.D(g, hx2 + 12, hy2 - 5, 4, E[4])
	MArtPixel.L(g, hx2 + 17, hy2 - 2, hx2 + 21, hy2 + 16, 1, G1[3])
	MArtPixel.P(g, C[0], [hx2 - 3, hy2 - 10, hx2 + 7, hy2 - 8, hx2 + 7, hy2 - 11, hx2 - 3, hy2 - 13])
	MArtPixel.P(g, C[0], [hx2 - 15, hy2 - 12, hx2 - 18, hy2 - 44, hx2 + 15, hy2 - 47, hx2 + 14, hy2 - 13])
	MArtPixel.P(g, C[2], [hx2 + 5, hy2 - 14, hx2 + 5, hy2 - 45, hx2 + 14, hy2 - 46, hx2 + 13, hy2 - 14])
	MArtPixel.P(g, G1[3], [hx2 - 16, hy2 - 22, hx2 + 14, hy2 - 23, hx2 + 14, hy2 - 17, hx2 - 16, hy2 - 16])
	MArtPixel.P(g, C[0], [hx2 - 27, hy2 - 15, hx2 + 27, hy2 - 17, hx2 + 25, hy2 - 11, hx2 - 25, hy2 - 9])
	MArtPixel.L(g, hx2 - 24, hy2 - 15, hx2 + 25, hy2 - 17, 1, C[3])
	# brazo delantero y bastón con pomo de moneda
	var h = [30, y0 - 46] if slam else [58, y0 - 14] if thr else [60, y0 - 30] if roar else [56, y0 + 34] if ch else [66, y0 + 12] if open else [54, y0 + 38]
	var u2 = -2.2 if slam else 0.1 if ch else -1.1 if roar else -0.6 if thr else 1.2 if open else 1.5
	var q = func(...p2: Array): return MArtPixel.spin(p2, u2, h[0] + ln, h[1])
	MArtPixel.P(g, MArtPalette.PAL.ink, q.call(-12, -4, 46, -4, 46, 4, -12, 4))
	MArtPixel.P(g, MArtPalette.PAL.wood[3], q.call(-10, -2, 44, -2, 44, 2, -10, 2))
	JS.v(MArtPixel.D, [g] + q.call(-14, 0) + [8, MArtPalette.PAL.ink])
	JS.v(MArtPixel.D, [g] + q.call(-14, 0) + [6, E[3]])
	JS.v(MArtPixel.D, [g] + q.call(-15, -1) + [3, E[4]])
	arm2.call(30 + ln, y0 + 4, h[0] + ln, h[1], 1, 24)

# --- de js/art/bestiario-linea.js ---
# Dibujo de la plantilla: guarda, fogonero, escribiente y buitre. Mismas reglas que bestiario.js

# Guarda jurado: gabán azul de la Compañía, bandolera, quepis y bigote. Carabina de avancarga con ganas
static func guarda(g = null, a = null, f = null, aim = null):
	var C = ["#161a2c", "#273050", "#44527e"]
	var q = Bestiario.body(g, a, f, { coat = C, pants = [MArtBestiario.DYE.gris[1], MArtBestiario.DYE.gris[2]], tall = 2, tail = 1 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy")
	var S = MArtPalette.PAL.sand
	if a != "aim":
		Bestiario.arm(g, sx - 6, sy + 3, sx - 7 + (sin(q.get("t", NAN)) * 6 if a == "run" else 0), hip + 1, C[0])
	MArtPixel.P(g, C[1], [sx - 8, sy - 1, sx + 5, sy - 2, sx + 8, sy + 6, 8, hip + 5, -8, hip + 6, sx - 10, sy + 7])
	MArtPixel.P(g, C[2], [sx + 4, sy - 1, sx + 8, sy + 6, 8, hip + 5, 5, hip + 5])
	MArtPixel.L(g, sx - 7, sy + 1, 7, hip - 2, 3, S[1])
	MArtPixel.L(g, sx + 5, sy + 1, -6, hip, 3, S[2])
	MArtPixel.R(g, sx - 1, sy + 7, 5, 5, S[4])
	for i in [3, 9, 15]:
		MArtPixel.R(g, sx + 5, sy + i, 2, 2, S[4])
	MArtPixel.P(g, MArtPalette.PAL.wood[1], [-8, hip - 2, 8, hip - 4, 8, hip, -8, hip + 2])
	Bestiario.head(g, hx, hy)
	MArtPixel.P(g, MArtPalette.PAL.wood[2], [hx, hy + 1, hx + 8, hy, hx + 7, hy + 3, hx + 1, hy + 4])
	MArtPixel.P(g, C[0], [hx - 7, hy - 7, hx - 6, hy - 16, hx + 6, hy - 14, hx + 7, hy - 7])
	MArtPixel.P(g, C[1], [hx, hy - 8, hx, hy - 14, hx + 6, hy - 13, hx + 6, hy - 8])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx - 6, hy - 8, hx + 14, hy - 7, hx + 12, hy - 5, hx - 5, hy - 5])
	MArtPixel.D(g, hx + 5, hy - 10, 2, S[4])
	if a == "aim":
		var x = sx + 5 + cos(aim) * 14
		var y = sy + 5 + sin(aim) * 14
		var z = func(...p: Array): return MArtPixel.spin(p, aim, x, y)
		MArtPixel.P(g, MArtPalette.PAL.wood[2], z.call(-19, -2, -3, -4, 14, -3, 14, 2, -3, 3, -19, 6))
		MArtPixel.P(g, MArtPalette.PAL.steel[3], z.call(-2, -5, 25, -5, 25, -2, -2, -2))
		Bestiario.arm(g, sx - 3, sy + 4, x + cos(aim) * 8, y + sin(aim) * 8, C[1])
		Bestiario.arm(g, sx + 4, sy + 4, x - 5, y + 2, C[2])
	else:
		var _t = { wind = [-13, -8, -2.2], lunge = [21, 5, 0.3], hurt = [-8, 4, -1] }.get(JS.k(a))
		var w = _t if _t != null else [10, 15, 1.1]
		var x2 = sx + JS.at(w, 0)
		var y2 = sy + JS.at(w, 1)
		MArtPixel.L(g, x2, y2, x2 + cos(JS.at(w, 2)) * 19, y2 + sin(JS.at(w, 2)) * 19, 5, MArtPalette.PAL.ink)
		MArtPixel.L(g, x2, y2, x2 + cos(JS.at(w, 2)) * 18, y2 + sin(JS.at(w, 2)) * 18, 3, MArtPalette.PAL.wood[3])
		Bestiario.arm(g, sx + 3, sy + 4, x2, y2, C[2])

# Fogonero: torso desnudo tiznado, mandil de cuero, rejilla de fundidor con dos ascuas detrás y pala ancha
static func fogonero(g = null, a = null, f = null):
	var K = ["#1a1012", "#3a2220", "#64382c", "#94583c"]
	var E = MArtPalette.PAL.ember
	var q = Bestiario.body(g, a, f, { coat = K, pants = [MArtBestiario.DYE.negro[0], MArtBestiario.DYE.negro[1]], tall = 9 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx")
	var hy = q.get("hy")
	var up = a == "throw" or a == "wind"
	Bestiario.arm(g, sx - 9, sy + 4, sx - 4 if up else sx - 14, sy - 8 if up else hip, K[1])
	MArtPixel.P(g, K[1], [sx - 13, sy, sx - 4, sy - 5, sx + 8, sy - 4, sx + 13, sy + 4, 11, hip + 2, -10, hip + 3, sx - 13, sy + 8])
	MArtPixel.P(g, K[2], [sx + 1, sy - 4, sx + 8, sy - 4, sx + 13, sy + 4, 11, hip, 4, hip + 1])
	MArtPixel.P(g, K[3], [sx + 7, sy - 3, sx + 12, sy + 4, sx + 9, sy + 8])
	for i in [0, 5]:
		MArtPixel.L(g, sx - 5, sy + 9 + i, sx + 6, sy + 8 + i, 1, K[0])
	MArtPixel.P(g, MArtPalette.PAL.wood[1], [sx - 4, sy + 6, sx + 9, sy + 5, 11, hip + 15, -4, hip + 16])
	MArtPixel.P(g, MArtPalette.PAL.wood[2], [sx + 4, sy + 6, sx + 9, sy + 5, 11, hip + 15, 5, hip + 15])
	for _d in [[2, 6], [7, 11], [0, 14]]:
		var x = _d[0]
		var y = _d[1]
		MArtPixel.R(g, x, hip + y - 4, 2, 2, E[2])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx - 7, hy - 9, hx + 5, hy - 10, hx + 10, hy - 3, hx + 8, hy + 6, hx - 1, hy + 8, hx - 7, hy + 3])
	MArtPixel.P(g, MArtPalette.PAL.steel[2], [hx - 2, hy - 7, hx + 5, hy - 8, hx + 9, hy - 3, hx + 7, hy + 5, hx, hy + 6])
	for i2 in 4:
		MArtPixel.L(g, hx + i2 * 2.4, hy - 7, hx + i2 * 2.2, hy + 5, 1, MArtPalette.PAL.ink)
	MArtPixel.R(g, hx + 2, hy - 4, 5, 2, E[4])
	MArtPixel.P(g, K[0], [hx - 9, hy - 8, hx - 5, hy - 14, hx + 5, hy - 13, hx + 8, hy - 8])
	var _t = { throw = [2, -16, -1.9], wind = [-14, -10, -2.5], lunge = [22, 6, 0.1], hurt = [-6, 6, -1.4], rest = [15, 18, 1.2], open = [15, 18, 1.2] }.get(JS.k(a))
	var w = _t if _t != null else [13, 12, -1.2]
	var x2 = sx + JS.at(w, 0)
	var y2 = sy + JS.at(w, 1)
	var z = func(...p: Array): return MArtPixel.spin(p, JS.at(w, 2), x2, y2)
	MArtPixel.P(g, MArtPalette.PAL.wood[3], z.call(-20, -2, 22, -2, 22, 2, -20, 2))
	MArtPixel.P(g, MArtPalette.PAL.ink, z.call(20, -10, 40, -8, 45, 0, 40, 8, 20, 10))
	MArtPixel.P(g, MArtPalette.PAL.steel[2], z.call(22, -8, 39, -6, 43, 0, 39, 6, 22, 8))
	MArtPixel.P(g, MArtPalette.PAL.steel[3], z.call(22, -8, 39, -6, 40, -3, 22, -3))
	if up:
		for i3 in 3:
			JS.v(MArtPixel.D, [g] + z.call(30 + i3 * 5 - 4, -4 if i3 % 2 else 2) + [4, JS.at(E, 2 + i3 % 2)])
	Bestiario.arm(g, sx + 6, sy + 4, x2, y2, K[3], 8)

# Escribiente: levitín raído, manguitos, visera, cara de papel secante. Los dedos son plumillas
static func escribiente(g = null, a = null, f = null):
	if a == "blink":
		var k = JS.mod(f, 4)
		MArtPixel.D(g, 0, -14 + k * 3, 15 - k * 2, "#0c0b1e")
		for i in 6:
			MArtPixel.D(g, cos(i * 1.1) * (14 + k * 4), -14 + sin(i * 1.1) * 14, 4 - k * 0.7, "#212349" if i % 2 else "#4d4a8c")
		return
	var C = ["#0d0f1a", "#1c2036", "#343a5c"]
	var I = "#4d4a8c"
	var B = MArtPalette.PAL.bone
	var q = Bestiario.body(g, a, f, { coat = C, pants = [MArtBestiario.DYE.negro[0], MArtBestiario.DYE.negro[2]], tall = 5, tail = 1 })
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var hx = q.get("hx", NAN) + 2
	var hy = q.get("hy", NAN) + 2
	var cast = a == "cast"
	var bx = sx - 12 if cast else sx - 9
	var by = sy - 8 if cast else hip
	Bestiario.arm(g, sx - 5, sy + 4, bx, by, C[0])
	MArtPixel.P(g, B[2], [bx - 3, by - 6, bx + 4, by - 6, bx + 3, by - 1, bx - 3, by - 1])
	MArtPixel.P(g, C[1], [sx - 7, sy + 1, sx + 5, sy - 1, sx + 7, sy + 7, 6, hip + 3, -7, hip + 4, sx - 9, sy + 8])
	MArtPixel.P(g, B[3], [sx + 1, sy, sx + 5, sy - 1, sx + 5, sy + 7, sx + 2, sy + 10])
	MArtPixel.L(g, sx + 3, sy + 1, sx + 4, sy + 9, 2, I)
	MArtPixel.P(g, C[2], [sx + 5, sy, sx + 7, sy + 7, 6, hip + 2, 4, hip + 2])
	MArtPixel.D(g, hx, hy - 1, 7, B[2])
	MArtPixel.P(g, B[4], [hx + 1, hy - 7, hx + 6, hy - 3, hx + 5, hy + 4, hx + 1, hy + 3])
	for _d in [[3, -2, 2], [-2, -1, 2], [1, 3, 1.5]]:
		var x = JS.at(_d, 0)
		var y = JS.at(_d, 1)
		var r = JS.at(_d, 2)
		MArtPixel.D(g, hx + x, hy + y, r, "#0c0b1e")
	MArtPixel.L(g, hx + 3, hy, hx + 3, hy + 6 + JS.mod(f, 2), 1, "#212349")
	MArtPixel.L(g, hx - 7, hy - 6, hx + 6, hy - 7, 2, "#1c3a2a")
	MArtPixel.P(g, "#3f7a52", [hx - 1, hy - 8, hx + 13, hy - 7, hx + 11, hy - 4, hx, hy - 5])
	for i2 in 4:
		MArtPixel.L(g, hx - 6 + i2 * 2, hy - 6, hx - 9 + i2 * 3, hy - 12, 1, C[0])
	var w = [17, -6] if cast else [-8, 3] if a == "hurt" else [11, 12]
	var x2 = sx + w[0]
	var y2 = sy + w[1]
	Bestiario.arm(g, sx + 3, sy + 4, x2, y2, C[2])
	MArtPixel.P(g, B[3], [x2 - 5, y2 - 4, x2 - 1, y2 - 6, x2 + 1, y2 - 1, x2 - 3, y2 + 2])
	for i3 in 4:
		var u = (-0.5 if cast else 0.7) + i3 * 0.3
		MArtPixel.L(g, x2, y2, x2 + cos(u) * 10, y2 + sin(u) * 10, 2, MArtPalette.PAL.steel[2])
		MArtPixel.L(g, x2 + cos(u) * 7, y2 + sin(u) * 7, x2 + cos(u) * 13, y2 + sin(u) * 13, 1, MArtPalette.PAL.steel[4])
	if cast:
		MArtPixel.D(g, x2 + 17, y2, 6 + JS.mod(f, 2), "#0c0b1e")
		MArtPixel.D(g, x2 + 16, y2 - 1, 3, I)

static func buitre(g = null, a = null, f = null):
	var K = ["#170c10", "#33191c", "#58302c", "#8a5a48"]
	var B = MArtPalette.PAL.bone
	var dive = a == "leap"
	var w = 0.9 if a == "rest" or a == "broken" or a == "hurt" else -2.4 if dive else JS.at([-0.9, -0.3, 0.45, 0], JS.mod(f, 4))
	var y = -9
	for s in [0, 1]:
		var u = w + (0 if s else -0.12)
		var sx = -1 if s else 3
		var ex = sx + (-14 if dive else -19 if s else 13) * cos(u * 0.5)
		var ey = y - 4 + sin(u) * 17
		var tx = ex + (-22 if dive else -20 if s else 18)
		var ty = ey + sin(u) * 10 + (-4 if dive else 7)
		MArtPixel.P(g, JS.at(K, s), [sx - 5, y - 4, ex, ey - 4, tx, ty] + JS.aplana([0.75, 0.5, 0.25], func(v = null): return [ex + (tx - ex) * v, ey + 11 + v * 5, ex + (tx - ex) * v - 3, ey + 6]) + [sx + 5, y + 4])
		MArtPixel.L(g, sx, y - 3, ex, ey - 3, 2, K[2])
		MArtPixel.L(g, ex, ey - 3, tx, ty, 2, K[2])
	MArtPixel.P(g, K[1], [-14, y + 2, -5, y - 6, 8, y - 5, 12, y + 1, 5, y + 7, -6, y + 6])
	MArtPixel.P(g, K[2], [-3, y - 5, 8, y - 5, 11, y, 2, y + 1])
	MArtPixel.P(g, K[0], [-12, y, -25, y + 3, -23, y + 8, -10, y + 6])
	for x in [-1, 4]:
		MArtPixel.L(g, x, y + 6, x + 1, y + 10, 1, B[1])
		MArtPixel.L(g, x + 1, y + 10, x + 4, y + 9, 1, B[1])
	for i in 5:
		MArtPixel.D(g, 8 + cos(i * 1.3) * 4, y - 4 + sin(i * 1.3) * 4, 3, B[2] if i % 2 else B[3])
	MArtPixel.limb(g, "#a24632", 10, y - 5, 5, 17, y - 9, 4)
	MArtPixel.D(g, 19, y - 10, 4, "#b8553c")
	MArtPixel.P(g, B[2], [21, y - 12, 30, y - 9, 28, y - 4, 25, y - 8, 21, y - 8])
	MArtPixel.R(g, 20, y - 12, 2, 2, MArtPalette.PAL.ember[4])

# --- de js/art/jefes-seis.js ---
# LOS JEFES DE LA LEALTAD. Los de tamaño humano pasan por figure(): mismo esqueleto, cada uno con su ropa, su cabeza y lo que lleva en la mano.

# o: { coat, pants, tall, tail, boot, w (ancho), torso(q), head(q), tool(x, y, ángulo, q), off (otra mano) }
static func figure(g = null, a = null, f = null, aim = null, o = null):
	if a == "roll":
		return Bestiario.ball(g, f, JS.g(o, "coat"), JS.g(o, "trim") if JS.g(o, "trim") != null else MArtBestiario.DYE.rojo)
	var b = BASE.get(JS.k(a)) if BASE.get(JS.k(a)) else a
	var q = Bestiario.body(g, b, f, o)
	var sx = q.get("sx")
	var sy = q.get("sy")
	var hip = q.get("hip")
	var w = JS.g(o, "w") if JS.g(o, "w") else 0
	q.a = a
	q.f = f
	var C = JS.g(o, "coat")
	var T1 = {
		wind = [-14, -6, -2.3], lunge = [23, 6, 0.15], throw = [4 + JS.mod(f, 2) * 10, -13 + JS.mod(f, 2) * 5, -1.2], cast = [18, -9, -0.5],
		scream = [19, -12, -0.9], slam = [0, -19, -1.9], slam2 = [22, 17, 0.9], duck = [9, 6, 0.3], crouch = [-8, 9, 1], brace = [12, 8, 0],
		hurt = [-9, 4, 1.4], broken = [9, 14, 1.4], air = [13, -5, -0.4], reload = [10, -8, -1.2], run = [12, 10, 0.4], charge = [14, 6, 0],
	 }
	var h = [cos(aim) * 19, 3 + sin(aim) * 19, aim] if a == "aim" else (T1.get(JS.k(a)) if T1.get(JS.k(a)) != null else [11 + w * 0.5, 15 + (int(f) & 1), 1.1])
	var _t = {
		cast = [-14, -10], scream = [-19, -12], slam = [-5, -17], slam2 = [17, 15], throw = [-13, 6], aim = [JS.at(h, 0) * 0.62, JS.at(h, 1) * 0.62 + 2],
		air = [-14, 0], brace = [-11, 10], run = [-9 + sin(q.get("t", NAN)) * 6, 16],
	 }.get(JS.k(a))
	var T2 = _t if _t != null else [-10 - w * 0.5, 17]
	if a != "aim":
		Bestiario.arm(g, sx - 5 - w * 0.6, sy + 4, sx + JS.at(T2, 0), sy + JS.at(T2, 1), C[0], 6 + w * 0.5)
	if JS.g(o, "off") and a != "aim":
		JS.metodo(o, "off", [sx + JS.at(T2, 0), sy + JS.at(T2, 1), q])
	JS.metodo(o, "torso", [q])
	JS.metodo(o, "head", [q])
	var x = sx + JS.at(h, 0)
	var y = sy + JS.at(h, 1)
	if JS.g(o, "tool"):
		JS.metodo(o, "tool", [x, y, JS.at(h, 2), q])
	if a == "aim":
		Bestiario.arm(g, sx - 3, sy + 5, sx + JS.at(T2, 0) + 5, sy + JS.at(T2, 1) + 1, C[1])
	Bestiario.arm(g, sx + 4 + w * 0.6, sy + 4, x, y, C[2], 6 + w * 0.5)
	return q

static func coatOf(g = null, q = null, C = null, w = 0, long = 6):
	if w == null:
		w = 0
	if long == null:
		long = 6
	var sx = JS.g(q, "sx")
	var sy = JS.g(q, "sy")
	var hip = JS.g(q, "hip")
	MArtPixel.P(g, JS.g(C, 1), [sx - 8 - w, sy - 1, sx + 5 + w, sy - 2, sx + 8 + w, sy + 6, 8 + w, hip + long, -8 - w, hip + long + 1, sx - 10 - w, sy + 7])
	MArtPixel.P(g, JS.g(C, 0), [sx - 8 - w, sy - 1, sx - 4 - w, sy - 1, -4 - w, hip + long, -8 - w, hip + long + 1, sx - 10 - w, sy + 7])
	MArtPixel.P(g, JS.g(C, 2), [sx + 4 + w, sy - 1, sx + 8 + w, sy + 6, 8 + w, hip + long, 5 + w, hip + long])

static func brim(g = null, x = null, y = null, C = null, band = null, h = 12, w = 14):
	if h == null:
		h = 12
	if w == null:
		w = 14
	MArtPixel.P(g, C[0], [x - w, y - 9, x + w + 1, y - 9, x + w - 2, y - 5, x - w + 2, y - 5])
	MArtPixel.P(g, C[1], [x - 7, y - 8, x - 6, y - 8 - h, x + 1, y - 6 - h, x + 7, y - 8 - h, x + 7, y - 8])
	MArtPixel.P(g, C[2], [x + 2, y - 8, x + 2, y - 6 - h, x + 7, y - 8 - h, x + 7, y - 8])
	MArtPixel.R(g, x - 7, y - 11, 14, 3, band)

# RUELAS: flaco, chamuscado, cartuchos por todo el cuerpo y una sonrisa que no le cabe
static func ruelas(g = null, a = null, f = null, aim = null):
	var C = MArtBestiario.DYE.naranja
	var Z = [MArtPalette.PAL.dead[1], MArtPalette.PAL.dead[2], MArtPalette.PAL.dead[3]]
	var _f_tnt = func(x = null, y = null, n = null, u = 0):
		if u == null:
			u = 0
		var z = func(...p: Array): return MArtPixel.spin(p, u, x, y)
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-4, -8, 4, -8, 4, 8, -4, 8))
		MArtPixel.P(g, JS.at(MArtPalette.PAL.crimson, 2 + n % 2), z.call(-3, -7, 3, -7, 3, 7, -3, 7))
		JS.v(MArtPixel.R, [g] + z.call(-3, -2) + [5, 1, MArtPalette.PAL.bone[3]])
		JS.v(MArtPixel.L, [g] + z.call(0, -7) + z.call(3, -13) + [1, MArtPalette.PAL.sand[4]])
	var tnt = _f_tnt
	var _f_torso = func(q = null):
		Bestiario.coatOf(g, q, C, -1, 3)
		MArtPixel.P(g, MArtPalette.PAL.bone[1], [q.get("sx"), q.get("sy"), q.get("sx", NAN) + 5, q.get("sy", NAN) - 1, 5, q.get("hip"), 0, q.get("hip")])
		for i in 5:
			tnt.call(q.get("sx", NAN) - 6 + i * 3.5, q.get("sy", NAN) + 8 + i * 3, i, 0.5)
		for i2 in 4:
			tnt.call(-6 + i2 * 5, q.get("hip", NAN) + 3, i2)
		for i3 in 6:
			MArtPixel.R(g, q.get("sx", NAN) - 8 + i3 * 3, q.get("sy", NAN) + 3 + i3 * 5 % 13, 2, 2, MArtPalette.PAL.ink)
	var _f_head = func(q2 = null):
		var hx = q2.get("hx")
		var hy = q2.get("hy")
		Bestiario.head(g, hx, hy, Z)
		MArtPixel.P(g, MArtPalette.PAL.ink, [hx, hy - 1, hx + 8, hy - 3, hx + 7, hy + 3, hx + 1, hy + 4])
		for i4 in 4:
			MArtPixel.R(g, hx + 1 + i4 * 2, hy - 1 - (1 if i4 > 1 else 0), 1, 4, MArtPalette.PAL.bone[4])
		MArtPixel.R(g, hx + 3, hy - 5, 3, 2, MArtPalette.PAL.ember[4])
		for i5 in 7:
			MArtPixel.P(g, "#7a3412" if i5 % 2 else "#a24a1a", [hx - 6 + i5 * 2, hy - 5, hx - 11 + i5 * 3, hy - 15 - i5 % 3 * 4 - JS.mod(f + i5, 2) * 2, hx - 2 + i5 * 2, hy - 6])
		MArtPixel.L(g, hx - 5, hy + 7, hx + 4, hy + 6, 2, MArtPalette.PAL.sand[1])
		if JS.mod(f, 2):
			MArtPixel.R(g, hx + 5, hy - 19, 2, 2, MArtPalette.PAL.ember[3])
	var _f_tool = func(x2 = null, y2 = null, u2 = null, _x3 = null):
		tnt.call(x2, y2 - 5, 1, u2 * 0.4)
		MArtPixel.star(g, JS.at(MArtPalette.PAL.ember, 4 if JS.mod(f, 2) else 3), x2 + 4, y2 - 19, 2, 6 + JS.mod(f, 2) * 2, 6, f)
	Bestiario.figure(g, a, f, aim, {
		coat = C, pants = [MArtPalette.PAL.earth[0], MArtPalette.PAL.earth[2]], tall = 7, tail = 1, torso = _f_torso, head = _f_head, tool = _f_tool,
		off = func(x4 = null, y3 = null, _x5 = null): return tnt.call(x4, y3 - 5, 0, -0.4),
	 })

# LUNA: el más ancho de los seis. Casco con la vela apagada y una maza de vía
static func luna(g = null, a = null, f = null, aim = null):
	var C = ["#22242e", "#3b3f4e", "#5d6376"]
	var Z = [MArtPalette.PAL.dead[1], MArtPalette.PAL.dead[2], MArtPalette.PAL.dead[3]]
	var S = MArtPalette.PAL.steel
	var _f_torso = func(q = null):
		var sx = q.get("sx")
		var sy = q.get("sy")
		var hip = q.get("hip")
		Bestiario.coatOf(g, q, C, 6, 4)
		MArtPixel.P(g, Z[1], [sx - 2, sy - 1, sx + 7, sy - 2, sx + 5, sy + 9])
		for s in [-8, 9]:
			MArtPixel.L(g, sx + s, sy, s * 0.7, hip, 3, MArtPalette.PAL.wood[1])
		MArtPixel.P(g, MArtPalette.PAL.wood[1], [-14, hip - 1, 14, hip - 4, 14, hip + 2, -14, hip + 4])
		MArtPixel.R(g, 2, hip - 3, 6, 6, MArtPalette.PAL.sand[3])
		var V = MArtPalette.PAL.violet
		MArtPixel.L(g, sx - 9, sy + 12, sx - 2, sy + 17, 2, V[2])
		MArtPixel.L(g, sx - 2, sy + 17, sx + 3, sy + 13, 1, V[3])
	var _f_head = func(q2 = null):
		var hx = q2.get("hx", NAN) + 1
		var hy = q2.get("hy")
		MArtPixel.P(g, Z[1], [hx - 8, hy - 8, hx + 6, hy - 9, hx + 10, hy - 3, hx + 8, hy + 5, hx - 6, hy + 5])
		MArtPixel.P(g, Z[2], [hx + 2, hy - 7, hx + 9, hy - 3, hx + 5, hy])
		MArtPixel.R(g, hx + 4, hy - 4, 3, 2, MArtPalette.PAL.violet[4])
		MArtPixel.P(g, MArtPalette.PAL.earth[1], [hx - 7, hy, hx + 9, hy + 1, hx + 8, hy + 9, hx + 2, hy + 14, hx - 6, hy + 8])
		for i in 4:
			MArtPixel.L(g, hx - 3 + i * 3, hy + 4, hx - 3 + i * 3, hy + 10, 1, MArtPalette.PAL.earth[3])
		MArtPixel.P(g, MArtPalette.PAL.sand[1], [hx - 12, hy - 7, hx + 14, hy - 8, hx + 8, hy - 11, hx + 5, hy - 18, hx - 5, hy - 18, hx - 9, hy - 10])
		MArtPixel.P(g, MArtPalette.PAL.sand[3], [hx + 2, hy - 17, hx + 5, hy - 17, hx + 8, hy - 11, hx + 3, hy - 11])
		MArtPixel.R(g, hx + 5, hy - 21, 4, 8, MArtPalette.PAL.bone[2])
		MArtPixel.R(g, hx + 6, hy - 24, 1, 3, MArtPalette.PAL.ink)
	var _f_tool = func(x = null, y = null, u = null, _x2 = null):
		var z = func(...p: Array): return MArtPixel.spin(p, u, x, y)
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-18, -3, 26, -3, 26, 3, -18, 3))
		MArtPixel.P(g, MArtPalette.PAL.wood[3], z.call(-17, -2, 25, -2, 25, 2, -17, 2))
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(22, -17, 40, -17, 40, 17, 22, 17))
		MArtPixel.P(g, S[2], z.call(24, -15, 38, -15, 38, 15, 24, 15))
		MArtPixel.P(g, S[3], z.call(24, -15, 38, -15, 38, -9, 24, -9))
		MArtPixel.P(g, S[4], z.call(34, -15, 38, -15, 38, 15, 35, 15))
	Bestiario.figure(g, a, f, aim, { coat = C, pants = [MArtBestiario.DYE.marron[0], MArtBestiario.DYE.marron[1]], tall = 14, w = 6, torso = _f_torso, head = _f_head, tool = _f_tool })

# PRIETO: levita, quevedos, los brazos negros hasta el codo. La tinta le sale de los puños
static func prieto(g = null, a = null, f = null, aim = null):
	Bestiario.clerk(g, a, f, aim, { coat = ["#131a2a", "#24314c", "#425474"], ink = 1 })

static func clerk(g = null, a = null, f = null, aim = null, o = null):
	var C = JS.g(o, "coat")
	var B = MArtPalette.PAL.bone
	var I = "#4d4a8c"
	var K = "#0c0b1e"
	var _f_torso = func(q = null):
		var sx = q.get("sx")
		var sy = q.get("sy")
		var hip = q.get("hip")
		if JS.g(o, "ink"):
			for i in 5:
				var x = -12 + i * 6
				MArtPixel.P(g, "#212349" if i % 2 else K, [x - 4, hip + 8, x + 4, hip + 8, x + sin(f * 1.6 + i) * 4, -1 - i % 2 * 4])
		Bestiario.coatOf(g, q, C, -1, 7)
		MArtPixel.P(g, B[3], [sx, sy, sx + 5, sy - 1, sx + 5, sy + 9, sx + 2, sy + 13])
		MArtPixel.P(g, MArtPalette.PAL.crimson[2], [sx + 2, sy + 1, sx + 5, sy + 1, sx + 5, sy + 8])
		MArtPixel.L(g, sx + 1, sy + 14, 7, hip, 1, MArtPalette.PAL.sand[4])
	var _f_head = func(q2 = null):
		var hx = q2.get("hx")
		var hy = q2.get("hy")
		Bestiario.head(g, hx, hy, [MArtPalette.PAL.dead[1], MArtPalette.PAL.dead[2], MArtPalette.PAL.dead[3]])
		for x2 in [1, 6]:
			MArtPixel.D(g, hx + x2, hy - 3, 3, MArtPalette.PAL.steel[3])
			MArtPixel.D(g, hx + x2, hy - 3, 2, "#b9b6e8" if a == "cast" or a == "scream" else B[4])
			MArtPixel.R(g, hx + x2, hy - 4, 1, 2, K)
		MArtPixel.P(g, "#2a2430", [hx - 6, hy - 6, hx - 2, hy - 12, hx + 5, hy - 10, hx + 4, hy - 7, hx - 2, hy - 6, hx - 5, hy + 3, hx - 8, hy + 1])
		MArtPixel.P(g, "#4a4250", [hx + 1, hy + 2, hx + 6, hy + 1, hx + 5, hy + 10, hx + 2, hy + 8])
		MArtPixel.L(g, hx - 6, hy + 5, hx - 3, hy + 13, 2, I)
	var _f_off = func(x3 = null, y = null, _x4 = null):
		MArtPixel.D(g, x3, y, 4, K)
		MArtPixel.L(g, x3, y, x3 + (1 if JS.mod(f, 2) else -1), y + 9, 2, K)
	var _f_tool = func(x5 = null, y2 = null, u = null, _x6 = null):
		var z = func(...p: Array): return MArtPixel.spin(p, u, x5, y2)
		MArtPixel.D(g, x5, y2, 5, K)
		MArtPixel.D(g, x5 - 1, y2 - 1, 2, I)
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-7, -2, 17, -3, 25, 0, 17, 3, -7, 2))
		MArtPixel.P(g, B[4], z.call(-14, -1, -30, -9, -34, -2, -28, 5, -12, 2))
		JS.v(MArtPixel.L, [g] + z.call(-32, -2) + z.call(14, 0) + [1, B[1]])
		MArtPixel.P(g, MArtPalette.PAL.sand[4], z.call(12, -2, 24, 0, 12, 2))
		if a == "cast" or a == "scream":
			for i2 in 4:
				JS.v(MArtPixel.D, [g] + z.call(28 + i2 * 6, sin(f + i2 * 2) * 7) + [4 - i2 * 0.7, I if i2 % 2 else K])
	Bestiario.figure(g, "crouch" if a == "duck" else a, f, aim, {
		coat = C, pants = [MArtBestiario.DYE.negro[0], MArtBestiario.DYE.negro[2]], tall = 7, tail = 1, torso = _f_torso, head = _f_head, off = _f_off,
		tool = _f_tool,
	 })

# GRILLO: diecisiete años, camisa grande, sombrero de paja colgando a la espalda y una manta de caballo por capa
static func grillo(g = null, a = null, f = null, aim = null):
	var C = ["#1f2f2a", "#36544a", "#5c8270"]
	var M = ["#22304f", "#3a4f7a", "#738c98"]
	var S = MArtPalette.PAL.steel
	var _f_knife = func(x = null, y = null, u = null):
		var z = func(...p: Array): return MArtPixel.spin(p, u, x, y)
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-3, -3, 8, -4, 21, 0, 8, 4, -3, 3))
		MArtPixel.P(g, S[4], z.call(5, -2, 18, 0, 5, 2))
		MArtPixel.P(g, S[2], z.call(5, 0, 18, 0, 5, 2))
		JS.v(MArtPixel.R, [g] + z.call(3, -2) + [2, 4, MArtPalette.PAL.sand[3]])
	var knife = _f_knife
	var _f_torso = func(q = null):
		var sx = q.get("sx")
		var sy = q.get("sy")
		var hip = q.get("hip")
		var fl = 13 if a == "run" else 9 if a == "air" else 0
		MArtPixel.P(g, M[0], [sx - 6, sy - 3, sx + 2, sy - 3, -4 - fl, hip + 6] + MArtCharacters.rag(-6 - fl, hip + 15, -20 - fl * 1.5, hip + 10 - fl * 0.6, 4, 3, f) + [sx - 11, sy + 6])
		MArtPixel.P(g, M[1], [sx - 6, sy - 3, sx - 1, sy - 3, -8 - fl, hip + 5, -15 - fl, hip + 6])
		for i in 3:
			MArtPixel.L(g, sx - 6 - i * 2 - fl * i * 0.2, sy + 4 + i * 5, sx - 1 - i * 2 - fl * i * 0.2, sy + 5 + i * 5, 1, M[2])
		Bestiario.coatOf(g, q, C, -1, 2)
		MArtPixel.P(g, MArtPalette.PAL.bone[2], [sx, sy, sx + 5, sy - 1, sx + 3, sy + 8])
		MArtPixel.P(g, MArtPalette.PAL.wood[2], [-8, hip - 2, 8, hip - 4, 8, hip, -8, hip + 2])
		for i2 in 3:
			MArtPixel.R(g, -4 + i2 * 4, hip - 1, 2, 8, S[3])
		MArtPixel.P(g, "#d8b45c", [sx - 12, sy - 3, sx - 5, sy - 8, sx - 3, sy + 4, sx - 10, sy + 8])
		MArtPixel.O(g, sx - 8, sy, 4, "#8a6438")
	var _f_head = func(q2 = null):
		var hx = q2.get("hx")
		var hy = q2.get("hy")
		Bestiario.head(g, hx, hy, [MArtPalette.PAL.dead[2], MArtPalette.PAL.dead[3], MArtPalette.PAL.dead[4] if MArtPalette.PAL.dead[4] else MArtPalette.PAL.bone[2]])
		MArtPixel.P(g, "#1c1410", [hx - 7, hy - 5, hx - 5, hy - 12, hx + 2, hy - 13, hx + 8, hy - 9, hx + 4, hy - 7, hx + 1, hy - 4, hx - 3, hy - 5, hx - 4, hy + 2, hx - 8, hy + 1])
		MArtPixel.R(g, hx + 3, hy - 4, 2, 2, "#9fd0e8")
		MArtPixel.L(g, hx - 4, hy + 6, hx + 4, hy + 5, 2, "#a9b9cc")
	Bestiario.figure(g, a, f, aim, {
		coat = C, pants = [MArtPalette.PAL.wood[1], MArtPalette.PAL.wood[3]], tall = -2, trim = M, torso = _f_torso, head = _f_head,
		tool = func(x2 = null, y2 = null, u2 = null, _x3 = null): return knife.call(x2, y2, aim if a == "aim" else u2),
		off = func(x4 = null, y3 = null, _x5 = null): return knife.call(x4, y3, 0.4),
	 })

# ROSAURA: luto con falda de montar, velo, escopetilla de caza y el vestido de niña atado a la cintura
static func rosaura(g = null, a = null, f = null, aim = null):
	var C = ["#140b10", "#291620", "#472636"]
	var W = MArtPalette.PAL.crimson
	var S = MArtPalette.PAL.steel
	var _f_torso = func(q = null):
		var sx = q.get("sx")
		var sy = q.get("sy")
		var hip = q.get("hip")
		var fl = 12 if a == "run" else 8 if a == "air" else 0
		MArtPixel.P(g, C[0], [-7, hip - 4, 8, hip - 4, 15 - fl * 0.4, -4] + MArtCharacters.rag(14 - fl * 0.4, -1, -16 - fl, -2, 7, 3, f) + [-13 - fl, -8])
		MArtPixel.P(g, C[1], [1, hip - 4, 8, hip - 4, 15 - fl * 0.4, -4, 5, -3])
		MArtPixel.P(g, "#e8c6b0", [-9, hip - 2, -4, hip - 3, -6 - fl * 0.5, hip + 15, -15 - fl * 0.8, hip + 13])
		MArtPixel.P(g, "#b8806a", [-12 - fl * 0.6, hip + 9, -5 - fl * 0.4, hip + 10, -6 - fl * 0.5, hip + 15, -15 - fl * 0.8, hip + 13])
		MArtPixel.P(g, C[1], [sx - 7, sy - 1, sx + 5, sy - 2, sx + 7, sy + 6, 6, hip - 2, -6, hip - 1, sx - 9, sy + 6])
		MArtPixel.P(g, C[2], [sx + 4, sy - 1, sx + 7, sy + 6, 6, hip - 2, 3, hip - 2])
		for i in 4:
			MArtPixel.R(g, sx + 2 - i * 0.4, sy + 3 + i * 4, 1, 2, MArtPalette.PAL.sand[4])
		MArtPixel.L(g, sx - 7, sy + 1, 6, hip - 3, 2, MArtPalette.PAL.wood[2])
		for i2 in 4:
			MArtPixel.R(g, sx - 4 + i2 * 3, sy + 3 + i2 * 4, 2, 3, MArtPalette.PAL.sand[3])
	var _f_head = func(q2 = null):
		var hx = q2.get("hx")
		var hy = q2.get("hy")
		Bestiario.head(g, hx, hy)
		MArtPixel.L(g, hx + 2, hy + 2, hx + 6, hy + 1, 1, W[3])
		MArtPixel.P(g, "#4a4248", [hx - 7, hy - 6, hx - 2, hy - 10, hx + 5, hy - 8, hx, hy - 5, hx - 4, hy + 6, hx - 9, hy + 9])
		JS.put(g, "globalAlpha", 0.55)
		MArtPixel.P(g, C[0], [hx - 8, hy - 8, hx + 9, hy - 8, hx + 9, hy + 1, hx - 2, hy + 3, hx - 13, hy + 13])
		JS.put(g, "globalAlpha", 1)
		MArtPixel.R(g, hx + 3, hy - 4, 2, 2, W[4])
		Bestiario.brim(g, hx, hy, C, W[2], 8, 13)
	var _f_tool = func(x = null, y = null, u = null, _x2 = null):
		var z = func(...p: Array): return MArtPixel.spin(p, u, x, y)
		MArtPixel.P(g, MArtPalette.PAL.wood[2], z.call(-20, 0, -4, -4, 12, -3, 12, 2, -4, 3, -20, 8))
		MArtPixel.P(g, S[2], z.call(-3, -5, 30, -4, 30, -1, -3, -1))
		MArtPixel.P(g, S[4], z.call(-3, -5, 30, -4, 30, -3, -3, -4))
	Bestiario.figure(g, a, f, aim, { coat = C, pants = [MArtPalette.PAL.ink, C[0]], tall = 7, trim = C, torso = _f_torso, head = _f_head, tool = _f_tool })

# JONAS PIKE: guardapolvo hasta el suelo, dos escopetas y modales
static func jonas(g = null, a = null, f = null, aim = null):
	var C = ["#2e2318", "#54422c", "#84694a"]
	var S = MArtPalette.PAL.steel
	var _f_torso = func(q = null):
		var sx = q.get("sx")
		var sy = q.get("sy")
		var hip = q.get("hip")
		Bestiario.coatOf(g, q, C, 5, 14)
		MArtPixel.P(g, MArtBestiario.DYE.negro[1], [sx - 1, sy - 1, sx + 7, sy - 2, 7, hip + 3, 0, hip + 4])
		MArtPixel.L(g, sx - 11, sy + 2, 10, hip - 2, 4, MArtPalette.PAL.wood[1])
		for i in 6:
			MArtPixel.R(g, sx - 8 + i * 3.4, sy + 3 + i * 3.2, 3, 5, MArtPalette.PAL.crimson[2])
		MArtPixel.R(g, 1, hip - 2, 6, 5, MArtPalette.PAL.sand[3])
		MArtPixel.P(g, C[2], [sx - 14, sy + 5, sx - 8, sy - 4, sx + 9, sy - 5, sx + 14, sy + 4, sx + 5, sy + 7, sx - 6, sy + 8])
		MArtPixel.P(g, C[1], [sx - 14, sy + 5, sx - 8, sy - 4, sx - 3, sy - 4, sx - 6, sy + 8])
	var _f_head = func(q2 = null):
		var hx = q2.get("hx")
		var hy = q2.get("hy")
		Bestiario.head(g, hx, hy)
		MArtPixel.P(g, MArtPalette.PAL.bone[1], [hx - 5, hy, hx + 7, hy, hx + 7, hy + 5, hx + 3, hy + 7, hx - 4, hy + 5])
		MArtPixel.R(g, hx + 1, hy + 1, 6, 1, MArtPalette.PAL.ink)
		MArtPixel.L(g, hx + 5, hy - 7, hx + 2, hy - 1, 1, MArtPalette.PAL.crimson[2])
		Bestiario.brim(g, hx, hy, MArtBestiario.DYE.negro, MArtPalette.PAL.sand[2], 9, 16)
	var _f_tool = func(x = null, y = null, u = null, _x2 = null):
		var z = func(...p: Array): return MArtPixel.spin(p, u, x, y)
		MArtPixel.P(g, MArtPalette.PAL.wood[2], z.call(-17, 0, -2, -5, 9, -4, 9, 3, -3, 4, -17, 9))
		MArtPixel.P(g, S[1], z.call(0, -7, 25, -6, 25, 1, 0, 1))
		MArtPixel.P(g, S[3], z.call(0, -7, 25, -6, 25, -4, 0, -4))
		MArtPixel.P(g, S[4], z.call(0, -1, 25, -2, 25, 0, 0, 0))
	Bestiario.figure(g, a, f, aim, {
		coat = C, pants = [MArtBestiario.DYE.gris[0], MArtBestiario.DYE.gris[1]], tall = 11, w = 5, tail = 1, torso = _f_torso, head = _f_head,
		tool = _f_tool,
	 })

# EL TRAIDOR: tú, pero limpio. Donde tienes la marca de la soga lleva corbata
static func traidor(g = null, a = null, f = null, aim = null):
	var C = ["#17121a", "#332433", "#5c4456"]
	var W = MArtPalette.PAL.crimson
	var _f_torso = func(q = null):
		var sx = q.get("sx")
		var sy = q.get("sy")
		var hip = q.get("hip")
		var fl = 14 if a == "run" else 10 if a == "air" else 2
		Bestiario.coatOf(g, q, C, 0, 9)
		MArtPixel.P(g, MArtPalette.PAL.bone[4], [sx, sy - 1, sx + 5, sy - 2, sx + 5, sy + 8, sx + 2, sy + 11])
		MArtPixel.P(g, W[3], [sx + 2, sy, sx + 5, sy, sx + 6, sy + 10, sx + 3, sy + 10])
		MArtPixel.P(g, W[2], [sx - 5, sy - 2, sx + 1, sy - 2, sx - 8 - fl, sy + 4 + JS.mod(f, 2), sx - 18 - fl, sy + 3 - JS.mod(f, 2) * 2, sx - 9 - fl * 0.6, sy - 1])
		MArtPixel.P(g, MArtPalette.PAL.wood[1], [-8, hip - 2, 8, hip - 4, 8, hip, -8, hip + 2])
		MArtPixel.R(g, 3, hip - 4, 4, 4, MArtPalette.PAL.sand[4])
	var _f_head = func(q2 = null):
		var hx = q2.get("hx")
		var hy = q2.get("hy")
		MArtPixel.P(g, MArtPalette.PAL.ink, [hx - 6, hy - 8, hx + 5, hy - 8, hx + 8, hy - 3, hx + 5, hy + 4, hx, hy + 6, hx - 5, hy + 3])
		MArtPixel.R(g, hx + 1, hy - 4, 3, 2, W[4])
		MArtPixel.R(g, hx + 5, hy - 4, 2, 2, W[4])
		if a == "scream":
			MArtPixel.P(g, MArtPalette.PAL.bone[4], [hx, hy, hx + 7, hy - 1, hx + 5, hy + 4, hx + 1, hy + 4])
		else:
			MArtPixel.L(g, hx + 1, hy + 1, hx + 6, hy - 1, 1, MArtPalette.PAL.bone[4])
		Bestiario.brim(g, hx, hy, ["#241a22", "#3d2c38", "#6a4e5e"], W[3], 11, 15)
	var _f_tool = func(x = null, y = null, u = null, _x2 = null):
		if a == "reload":
			MArtPixel.P(g, MArtPalette.PAL.steel[3], [x - 4, y - 11, x + 5, y - 9, x + 3, y + 3, x - 6, y + 1])
			return
		Bestiario.gunShape(g, x, y, u, 22, ["", "", "#8a6438", "#f0d489", "#fff6cf"])
	Bestiario.figure(g, a, f, aim, {
		coat = C, pants = [MArtPalette.PAL.ink, MArtBestiario.DYE.negro[2]], tall = 2, tail = 1, trim = MArtBestiario.DYE.rojo, torso = _f_torso,
		head = _f_head, tool = _f_tool,
	 })

# EL FALSARIO. v 1: el oficinista. v 2: con las cinco firmas encima. v 3: la tinta ya no necesita al hombre
static func falsario(g = null, a = null, f = null, aim = null, v = 1):
	if v == null:
		v = 1
	var C = ["#07070f", "#12132a", "#2c2f5c"] if v > 2 else ["#2a2028", "#4a3a44", "#76606a"]
	var B = MArtPalette.PAL.bone
	var I = "#4d4a8c"
	var K = "#0c0b1e"
	var IL = "#b9b6e8"
	var _f_torso = func(q = null):
		var sx = q.get("sx")
		var sy = q.get("sy")
		var hip = q.get("hip")
		if v > 2:
			for i in 7:
				var x = -20 + i * 7
				var s = sin(f * 1.6 + i * 1.3) * 5
				MArtPixel.P(g, "#212349" if i % 2 else K, [sx - 8 + i * 2, sy + 8, sx - 2 + i * 2, sy + 8, x + 6 + s, -3, x + s, -9 + i % 2 * 5, x - 5 + s, -1])
			for i2 in 5:
				var u = -2.7 + i2 * 0.5
				var l = 26 + i2 * 7 % 12 + JS.mod(f, 2) * 3
				MArtPixel.limb(g, K, sx - 3, sy + 4, 7, sx - 3 + cos(u) * l, sy + 4 + sin(u) * l, 3)
				MArtPixel.D(g, sx - 3 + cos(u) * (l + 3), sy + 4 + sin(u) * (l + 3), 4, I if i2 % 2 else K)
		Bestiario.coatOf(g, q, C, 0, 4)
		MArtPixel.P(g, B[4], [sx, sy, sx + 5, sy - 1, sx + 5, sy + 9, sx + 2, sy + 12])
		MArtPixel.P(g, IL if v > 2 else "#3f7a52", [sx + 1, sy + 1, sx + 6, sy, sx + 5, sy + 3, sx + 2, sy + 4])
		var i3 = 0
		while i3 < (6 if v > 1 else 2):
			var x2 = sx - 8 + i3 * 8 % 15
			var y = sy + 6 + i3 * 11 % 22
			MArtPixel.P(g, B[3] if i3 % 2 else B[4], [x2, y, x2 + 7, y - 1, x2 + 8, y + 8, x2 + 1, y + 9])
			MArtPixel.L(g, x2 + 2, y + 3, x2 + 6, y + 2, 1, K)
			MArtPixel.L(g, x2 + 2, y + 6, x2 + 6, y + 6, 1, MArtPalette.PAL.crimson[3])
			i3 += 1
	var _f_head = func(q2 = null):
		var hx = q2.get("hx")
		var hy = q2.get("hy")
		if v > 2:
			MArtPixel.P(g, B[4], [hx - 7, hy - 9, hx + 6, hy - 10, hx + 10, hy - 3, hx + 7, hy + 7, hx, hy + 9, hx - 7, hy + 4])
			for i4 in 5:
				MArtPixel.L(g, hx - 4 + i4 % 2 * 2, hy - 6 + i4 * 3, hx + 6 - i4 % 3 * 2, hy - 7 + i4 * 3, 1, MArtPalette.PAL.crimson[3] if i4 == 2 else K)
			MArtPixel.R(g, hx + 2, hy - 5, 3, 3, K)
			MArtPixel.R(g, hx + 7, hy - 5, 2, 3, K)
			MArtPixel.D(g, hx - 7, hy - 7, 5, K)
			MArtPixel.D(g, hx - 1, hy - 12, 6, K)
			MArtPixel.D(g, hx + 6, hy - 11, 4, "#212349")
			return
		Bestiario.head(g, hx, hy)
		MArtPixel.P(g, MArtPalette.PAL.skin[1], [hx - 5, hy - 7, hx - 2, hy - 13, hx + 4, hy - 12, hx + 6, hy - 7])
		MArtPixel.P(g, MArtPalette.PAL.skin[2], [hx, hy - 12, hx + 4, hy - 11, hx + 5, hy - 8, hx + 1, hy - 8])
		for x3 in [1, 6]:
			MArtPixel.O(g, hx + x3, hy - 3, 3, MArtPalette.PAL.sand[4])
			MArtPixel.R(g, hx + x3, hy - 4, 1, 2, K)
		MArtPixel.P(g, "#5a4a48", [hx - 7, hy - 6, hx - 4, hy - 8, hx - 3, hy + 2, hx - 7, hy + 1])
		MArtPixel.L(g, hx + 2, hy + 2, hx + 6, hy + 2, 1, MArtPalette.PAL.skin[0])
		if v > 1:
			for i5 in 3:
				MArtPixel.L(g, hx + 5 - i5 * 4, hy + 4, hx + 5 - i5 * 4, hy + 9 + JS.mod(f + i5, 3), 1, K)
	var _f_off = func(x4 = null, y2 = null, _x5 = null):
		MArtPixel.P(g, K, [x4 - 4, y2 - 7, x4 + 3, y2 - 8, x4 + 4, y2, x4 - 3, y2 + 1])
		if v < 2:
			MArtPixel.R(g, x4 - 4, y2, 9, 11, B[3])
			for i6 in 3:
				MArtPixel.R(g, x4 - 2, y2 + 3 + i6 * 2, 5, 1, K)
	var _f_tool = func(x6 = null, y3 = null, u2 = null, _x7 = null):
		var z = func(...p: Array): return MArtPixel.spin(p, u2, x6, y3)
		if a == "aim":
			Bestiario.gunShape(g, x6, y3, u2, 22, ["", "", K, I, IL])
			return
		MArtPixel.P(g, K, z.call(-8, -4, 2, -4, 2, 4, -8, 4))
		var n = 36 if v > 1 else 22
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-3, -3, n - 6, -4, n + 3, 0, n - 6, 4, -3, 3))
		MArtPixel.P(g, IL if v > 2 else MArtPalette.PAL.sand[4], z.call(n - 12, -2, n, 0, n - 12, 2))
		MArtPixel.P(g, MArtPalette.PAL.wood[3], z.call(-2, -2, n - 12, -2, n - 12, 2, -2, 2))
		if v > 1:
			MArtPixel.P(g, B[4], z.call(-6, -1, -26, -10, -32, -2, -24, 6))
		if a == "cast" or a == "slam2":
			for i7 in 4:
				JS.v(MArtPixel.D, [g] + z.call(n + 5 + i7 * 6, sin(f + i7 * 2) * 6) + [4 - i7 * 0.6, I if i7 % 2 else K])
	Bestiario.figure(g, "crouch" if a == "duck" else a, f, aim, {
		coat = C, pants = [MArtBestiario.DYE.negro[0], MArtBestiario.DYE.negro[2]], tall = 13 if v > 2 else 3 if v > 1 else -1, trim = [K, "#212349", I],
		tail = v > 1, torso = _f_torso, head = _f_head, off = _f_off, tool = _f_tool,
	 })

# EL MAQUINISTA: medio hombre, media caldera. Lienzo grande
static func maquinista(g = null, a = null, f = null, _n = null, v = 1):
	if v == null:
		v = 1
	var S = MArtPalette.PAL.steel
	var E = MArtPalette.PAL.ember
	var K = ["#0d1114", "#1b2329", "#33424a", "#566a72"]
	var ch = a == "charge" or a == "brace"
	var open = a == "rest" or a == "open" or a == "hurt"
	var run = a == "charge" or a == "run"
	var t = float(f) / (4 if a == "charge" else 8) * MArtPixel.TAU_
	var y = -58 + (9 if ch else 5 if open else JS.at([0, 1, 2, 1], JS.mod(f, 4)))
	var ln = 14 if ch else -4 if open else -7 if a == "slam" else 10 if a == "lunge" or a == "slam2" else 0
	for _d in [[-12, 0, 0], [12, PI, 1]]:
		var x = JS.at(_d, 0)
		var p = JS.at(_d, 1)
		var k = JS.at(_d, 2)
		var s = sin(t + p) * 13 if run else 0
		var u = max(0, cos(t + p)) * 7 if run else 0
		MArtPixel.limb(g, JS.at(K, k), x + ln * 0.3, y + 30, 16, x + s * 0.5 + 4, -16 - u, 12)
		MArtPixel.limb(g, JS.at(K, k + 1), x + s * 0.5 + 4, -16 - u, 12, x + s, -6 - u, 10)
		MArtPixel.P(g, MArtPalette.PAL.ink, [x + s - 8, -6 - u, x + s + 8, -6 - u, x + s + 15, -u, x + s - 9, -u])
		MArtPixel.O(g, x + s * 0.5 + 4, -17 - u, 5, S[3], 0, MArtPixel.TAU_, 2)
	var _f_arm = func(x2 = null, y0 = null, hx = null, hy = null, k2 = null):
		var _d2 = MArtPixel.joint(x2, y0, hx, hy, 26, -1)
		var ex = _d2[0]
		var ey = _d2[1]
		MArtPixel.limb(g, JS.at(K, k2), x2, y0, 15, ex, ey, 11)
		MArtPixel.limb(g, S[2], ex, ey, 6, hx, hy, 5)
		MArtPixel.limb(g, JS.at(K, k2 + 1), ex, ey, 11, (ex + hx) / 2.0, (ey + hy) / 2.0, 9)
		MArtPixel.D(g, hx, hy, 8, MArtPalette.PAL.ink)
		MArtPixel.D(g, hx, hy, 6, JS.at(S, 2 + k2 % 2))
		MArtPixel.O(g, ex, ey, 6, S[3], 0, MArtPixel.TAU_, 2)
	var arm2 = _f_arm
	var _t = {
		throw = [18, -34 + JS.mod(f, 2) * 14], cast = [30, -26], slam = [6, -46], slam2 = [44, 34], lunge = [48, 8], wind = [-30, -8], brace = [26, 18],
		charge = [30, 12], rest = [22, 40], scream = [40, -28],
	 }.get(JS.k(a))
	var H = _t if _t != null else [26, 22]
	arm2.call(-17 + ln, y, -44 if a == "cast" or a == "scream" else -8 if a == "slam" else -30, y + (-26 if a == "cast" or a == "scream" else -44 if a == "slam" else 32), 0)
	MArtPixel.P(g, MArtPalette.PAL.ink, [-26 + ln, y - 14, 24 + ln, y - 16, 30 + ln * 0.5, y + 10, 24, y + 36, -24, y + 36, -30 + ln * 0.5, y + 12])
	MArtPixel.P(g, K[1], [-24 + ln, y - 12, 22 + ln, y - 14, 28 + ln * 0.5, y + 10, 22, y + 34, -22, y + 34, -28 + ln * 0.5, y + 12])
	MArtPixel.P(g, K[2], [6 + ln, y - 13, 22 + ln, y - 14, 28 + ln * 0.5, y + 10, 22, y + 34, 10, y + 34])
	for i in 7:
		MArtPixel.D(g, -21 + i * 7 + ln * 0.6, y + 28, 2, S[3])
		MArtPixel.D(g, -20 + i * 7 + ln, y - 8, 2, S[3])
	var cx = 5 + ln * 0.7
	var cy = y + 10
	MArtPixel.D(g, cx, cy, 16, MArtPalette.PAL.ink)
	MArtPixel.D(g, cx, cy, 14, S[2])
	MArtPixel.D(g, cx, cy, 11, E[2] if open else K[0])
	if open:
		MArtPixel.star(g, E[3], cx, cy, 4, 11, 7, 2, f)
		MArtPixel.D(g, cx, cy, 5, E[4])
	else:
		for i2 in 4:
			MArtPixel.R(g, cx - 9, cy - 7 + i2 * 4, 18, 2, E[1] if i2 % 2 else JS.at(E, 2 + (int(f) & 1)))
	MArtPixel.O(g, cx, cy, 14, S[4], 3.6, 5.6, 2)
	for _d3 in [[-20, 26], [-10, 18]]:
		var x3 = _d3[0]
		var h = _d3[1]
		MArtPixel.R(g, x3 + ln - 5, y - 14 - h, 10, h, MArtPalette.PAL.ink)
		MArtPixel.R(g, x3 + ln - 3, y - 14 - h, 6, h, K[2])
		MArtPixel.R(g, x3 + ln - 6, y - 17 - h, 12, 5, S[2])
		for i3 in range(2 + v):
			MArtPixel.D(g, x3 + ln - i3 * 5 - (i3 * 7 if ch else 0), y - 22 - h - i3 * 8 - JS.mod(f, 2) * 2, 4 + i3 * 2, "#4a4448" if i3 % 2 else "#6b6264")
		if v > 1:
			MArtPixel.D(g, x3 + ln, y - 19 - h, 3, E[3])
	var hx2 = 9 + ln * 1.5
	var hy2 = y - 26
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx2 - 11, hy2 - 8, hx2 + 9, hy2 - 9, hx2 + 15, hy2, hx2 + 11, hy2 + 12, hx2 - 9, hy2 + 13])
	MArtPixel.P(g, S[2], [hx2 - 9, hy2 - 6, hx2 + 8, hy2 - 7, hx2 + 12, hy2, hx2 + 9, hy2 + 10, hx2 - 7, hy2 + 11])
	MArtPixel.R(g, hx2 + 1, hy2 - 3, 9, 4, E[4])
	MArtPixel.R(g, hx2 + 3, hy2 - 2, 2, 2, MArtPalette.PAL.ink)
	for i4 in 4:
		MArtPixel.L(g, hx2 - 1 + i4 * 3, hy2 + 4, hx2 - 1 + i4 * 3, hy2 + 10, 1, MArtPalette.PAL.ink)
	MArtPixel.P(g, "#1c2740", [hx2 - 13, hy2 - 7, hx2 - 11, hy2 - 19, hx2 + 8, hy2 - 20, hx2 + 11, hy2 - 8])
	MArtPixel.R(g, hx2 - 12, hy2 - 11, 23, 4, MArtPalette.PAL.sand[3])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx2 - 12, hy2 - 8, hx2 + 20, hy2 - 7, hx2 + 16, hy2 - 4, hx2 - 10, hy2 - 4])
	MArtPixel.star(g, E[3], hx2 + 3, hy2 - 14, 1, 4, 5)
	arm2.call(18 + ln, y, JS.at(H, 0) + ln, y + JS.at(H, 1), 1)
	if a != "throw":
		var x4 = JS.at(H, 0) + ln
		var Y = y + JS.at(H, 1)
		var u2 = { slam = -1.6, slam2 = 0.8, lunge = 0.2, wind = -2.4, cast = -1, scream = -1.2 }.get(JS.k(a), 0.5)
		var z = func(...p2: Array): return MArtPixel.spin(p2, u2, x4, Y)
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-10, -4, 34, -4, 34, 4, -10, 4))
		MArtPixel.P(g, S[3], z.call(-8, -2, 33, -2, 33, 2, -8, 2))
		MArtPixel.P(g, MArtPalette.PAL.ink, z.call(30, -9, 46, -11, 40, -2, 40, 2, 46, 11, 30, 9))
		MArtPixel.P(g, S[4], z.call(32, -7, 42, -8, 37, -2, 37, 2, 42, 8, 32, 7))
	else:
		MArtPixel.D(g, JS.at(H, 0) + ln, y + JS.at(H, 1) - 8, 7, JS.at(E, 2 + JS.mod(f, 2)))

# SUJETO CERO: una madre con nueve años de veta. Media persona sigue siendo ella. Lienzo grande
static func sujeto(g = null, a = null, f = null, _n = null, v = 1):
	if v == null:
		v = 1
	var V = MArtPalette.PAL.violet
	var Z = MArtPalette.PAL.dead
	var N = ["#3a3440", "#7a7284", "#c4bcc8"]
	var up = a == "slam" or a == "cast" or a == "scream" or a == "throw"
	var out = a == "lunge" or a == "slam2"
	var air = a == "air"
	var low = a == "duck" or a == "crouch"
	var open = a == "rest" or a == "open" or a == "hurt"
	var br = JS.at([0, 1, 2, 1], JS.mod(f, 4)) + (12 if low else 6 if open else 0)
	var y = -66 + br
	var ln = 9 if out else -8 if a == "wind" else 0
	# la espalda: brazos de veta que crecen con cada fase
	for i in range(2 + v):
		var u = (-2.1 + i * 0.36 if up else -0.7 + i * 0.28 if out else -2.7 + i * 0.42) + sin(f * 1.57 + i) * 0.08
		var l = 46 + i * 5 + (14 if out else 0)
		var sx = -10 + ln
		var sy = y + 10
		var ex = sx + cos(u) * l * 0.6
		var ey = sy + sin(u) * l * 0.6 - 9
		var hx = sx + cos(u + 0.25) * l * 1.35
		var hy = min(-2, sy + sin(u + 0.25) * l * 1.2)
		MArtPixel.limb(g, V[0], sx, sy, 13, ex, ey, 9)
		MArtPixel.limb(g, V[1], ex, ey, 9, hx, hy, 4)
		MArtPixel.L(g, sx, sy - 2, ex, ey - 2, 2, V[2])
		MArtPixel.L(g, ex, ey - 1, hx, hy, 1, V[3])
		for s in [-0.5, 0.1, 0.6]:
			MArtPixel.P(g, V[3], [hx - 2, hy, hx + cos(u + s) * 13, hy + sin(u + s) * 13, hx + 2, hy + 1])
		MArtPixel.D(g, ex, ey, 4, V[3])
	# camisón de paciente
	var w = 8 if air else 0
	MArtPixel.P(g, N[0], [-10 + ln, y + 8, 10 + ln, y + 6, 17, -8 - w] + MArtCharacters.rag(16, -2 - w, -18, -1 - w, 8, 4, f) + [-16, -10 - w])
	MArtPixel.P(g, N[1], [-2 + ln, y + 8, 10 + ln, y + 6, 17, -8 - w, 4, -5 - w])
	MArtPixel.P(g, N[2], [6 + ln, y + 8, 10 + ln, y + 6, 17, -9 - w, 12, -8 - w])
	for i2 in 3:
		MArtPixel.L(g, -8 + i2 * 5, y + 30, -12 + i2 * 7, -8 - w, 1, N[0])
	for x in [-6, 7]:
		MArtPixel.limb(g, Z[1], x, -9 - w, 5, x + 1, -2 - w, 4)
	MArtPixel.P(g, N[1], [-13 + ln, y - 1, 8 + ln, y - 4, 13 + ln, y + 8, 9 + ln * 0.5, y + 24, -9 + ln * 0.5, y + 26, -14 + ln, y + 8])
	MArtPixel.P(g, N[2], [3 + ln, y - 3, 8 + ln, y - 4, 13 + ln, y + 8, 9 + ln * 0.5, y + 24, 5 + ln * 0.5, y + 24])
	MArtPixel.R(g, 1 + ln, y + 6, 8, 5, MArtPalette.PAL.bone[4])
	MArtPixel.R(g, 4 + ln, y + 7, 2, 3, MArtPalette.PAL.ink)
	for i3 in range(4 + v):
		var r = i3 * 1.7
		MArtPixel.L(g, -10 + ln + i3 * 2, y + 4 + i3 * 4, -4 + ln + cos(r) * 7, y + 8 + i3 * 4, 2, V[2])
		if i3 % 2:
			MArtPixel.D(g, -9 + ln + i3 * 2, y + 6 + i3 * 4, 2, JS.at(V, 3 + JS.mod(f, 2)))
	# el brazo que sigue siendo suyo
	var h = [26, 12] if out else [16, -12] if up else [12, 32] if open else [14, 24]
	var x2 = 6 + ln + h[0]
	var Y = y + h[1]
	var _d = MArtPixel.joint(8 + ln, y + 3, x2, Y, 17, -1)
	var ex2 = _d[0]
	var ey2 = _d[1]
	MArtPixel.limb(g, N[1], 8 + ln, y + 3, 8, ex2, ey2, 6)
	MArtPixel.limb(g, Z[2], ex2, ey2, 5, x2, Y, 4)
	for i4 in 3:
		MArtPixel.L(g, x2, Y, x2 + 5, Y - 3 + i4 * 3, 1, Z[3])
	MArtPixel.R(g, x2 - 5, Y - 3, 5, 6, MArtPalette.PAL.bone[3])
	var hx2 = 4 + ln * 1.4
	var hy2 = y - 13
	for i5 in 7:
		MArtPixel.limb(g, "#8a8490" if i5 % 2 else "#5a5462", hx2 - 5, hy2 - 5, 4, hx2 - 15 - i5 * 1.5 - (6 if air else 0), hy2 + 4 + i5 * 5 + sin(f + i5) * 2, 1)
	MArtPixel.P(g, Z[1], [hx2 - 8, hy2 - 9, hx2 + 5, hy2 - 10, hx2 + 10, hy2 - 2, hx2 + 6, hy2 + 7, hx2 - 4, hy2 + 8, hx2 - 9, hy2])
	MArtPixel.P(g, Z[3], [hx2 + 1, hy2 - 8, hx2 + 9, hy2 - 2, hx2 + 5, hy2 + 5, hx2 + 1, hy2 + 3])
	MArtPixel.R(g, hx2 + 4, hy2 - 3, 2, 2, MArtPalette.PAL.ink)
	MArtPixel.P(g, V[1], [hx2 - 9, hy2 - 8, hx2 - 1, hy2 - 10, hx2, hy2 - 1, hx2 - 5, hy2 + 6, hx2 - 10, hy2])
	MArtPixel.star(g, V[4], hx2 - 3, hy2 - 3, 2, 5, 5, f)
	MArtPixel.P(g, "#a49ea8", [hx2 - 8, hy2 - 7, hx2 - 3, hy2 - 14, hx2 + 6, hy2 - 11, hx2 + 8, hy2 - 7, hx2 + 1, hy2 - 8])
	if a == "scream" or v > 2:
		MArtPixel.P(g, MArtPalette.PAL.ink, [hx2 + 3, hy2 + 1, hx2 + 8, hy2, hx2 + 6, hy2 + 6])
	else:
		MArtPixel.L(g, hx2 + 3, hy2 + 3, hx2 + 7, hy2 + 2, 1, MArtPalette.PAL.ink)
	for i6 in v:
		MArtPixel.P(g, JS.at(V, 2 + i6 % 2), [hx2 - 6 - i6 * 3, hy2 - 9, hx2 - 12 - i6 * 4, hy2 - 21 - i6 * 3, hx2 - 1 - i6 * 3, hy2 - 11])

