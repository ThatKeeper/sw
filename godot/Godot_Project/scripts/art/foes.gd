class_name Foes
extends RefCounted
# «Foes» en js/art/characters.js



static func _arranca():
	pass


# Devuelve [clave, función de dibujo] del fotograma que corresponde al estado del enemigo
static func frame(e = null, t = null):
	if Bestiario.has_.get(JS.k(e.get("kind"))):
		return Bestiario.frame(e, t)
	var mv = abs(e.get("vx")) > 8 and e.get("ground")
	var st = e.get("st")
	var ph = func(n = null): return (floori(e.get("anim") / MArtPixel.TAU_ * n) % n + n) % n
	var slow = floori((t + e.get("x") * 0.01) * 4) % 4
	var hurt = e.get("stun") > 0.1 or JS.gt(e.get("broken"), 0)
	if JS.eq(e.get("kind"), "dummy"):
		var w = floori(sin(t * 40) * e.get("wob") * 8 + 0.5) if e.get("wob") else 0
		return ["d" + JS.s(w), func(g = null): return Foes.dummy(g, w)]
	if JS.eq(e.get("kind"), "raider"):
		var a = "hurt" if hurt else "wind" if st == "windup" else "lunge" if st == "lunge" else "rest" if st == "rest" else "air" if not e.get("ground") else "run" if mv else "idle"
		var f = ph.call(8) if a == "run" else slow if a == "idle" or a == "rest" else 0
		return [("r" + a) + JS.s(f), func(g2 = null): return Foes.raider(g2, a, f)]
	if JS.eq(e.get("kind"), "gunner"):
		var a2 = "hurt" if hurt else "aim" if st == "aim" else "air" if not e.get("ground") else "run" if mv else "idle"
		var f2 = ph.call(8) if a2 == "run" else slow if a2 == "idle" else 0
		var n2 = floori(atan2(sin(e.get("aim")), cos(e.get("aim")) * e.get("dir")) / 0.12 + 0.5) if a2 == "aim" else 0
		return [((("g" + a2) + JS.s(f2)) + ",") + JS.s(n2), func(g3 = null): return Foes.gunner(g3, a2, f2, n2 * 0.12)]
	var a3 = "open" if e.get("exposed") else "up" if st == "slamUp" else "brace" if st == "chargeUp" else "charge" if st == "charge" else "walk" if mv else "idle"
	var f3 = ph.call(8) if a3 == "walk" else floori(t * 14) % 4 if a3 == "charge" else floori(t * 9) % 2 if a3 == "open" else slow
	return [("b" + a3) + JS.s(f3), func(g4 = null): return Foes.brute(g4, a3, f3)]

static func dummy(g = null, w = null):
	# espantapájaros crucificado con saco cosido
	var S = MArtPalette.PAL.sand
	var W = MArtPalette.PAL.wood
	var h = w * 1.4
	MArtPixel.P(g, W[2], [-3, 0, 3, 0, 3, -46, -3, -46])
	MArtPixel.P(g, W[3], [-21 + w, -34, 22 + w, -37, 22 + w, -33, -21 + w, -30])
	for x in [-20, 21]:
		for i in 4:
			MArtPixel.L(g, x + w, -34, x + w + (-5 if x < 0 else 4), -30 + i * 3, 1, S[3])
	MArtPixel.P(g, W[1], [-9 + w, -38, 9 + w, -39, 12 + w, -14] + MArtCharacters.rag(12 + w, -12, -11 + w, -11, 6, 3) + [-11 + w, -15])
	MArtPixel.P(g, S[2], [-5 + w, -37, 5 + w, -37, 6 + w, -16, -6 + w, -15])
	for i2 in 6:
		MArtPixel.L(g, -3 + i2 * 1.5 + w, -14, -6 + i2 * 3 + w, -8, 1, S[3])
	MArtPixel.D(g, w, -26, 6, MArtPalette.PAL.bone[3])
	MArtPixel.D(g, w, -26, 4, MArtPalette.PAL.crimson[2])
	MArtPixel.D(g, w, -26, 1.5, MArtPalette.PAL.bone[3])
	MArtPixel.P(g, S[3], [-8 + h, -53, 7 + h, -54, 9 + h, -44, 4 + h, -38, -5 + h, -38, -9 + h, -45])
	MArtPixel.P(g, S[2], [-8 + h, -53, -3 + h, -53, -4 + h, -38, -9 + h, -45])
	for x2 in [-4, 3]:
		MArtPixel.L(g, x2 - 1 + h, -49, x2 + 2 + h, -46, 1, MArtPalette.PAL.ink)
		MArtPixel.L(g, x2 + 2 + h, -49, x2 - 1 + h, -46, 1, MArtPalette.PAL.ink)
	MArtPixel.L(g, -5 + h, -42, 5 + h, -42, 1, MArtPalette.PAL.ink)
	for i3 in range(-4, 6, 3):
		MArtPixel.R(g, i3 + h, -43, 1, 3, MArtPalette.PAL.ink)
	MArtPixel.P(g, W[2], [-15 + h, -53, 14 + h, -55, 13 + h, -52, -14 + h, -50])
	MArtPixel.P(g, W[3], [-8 + h, -53, -6 + h, -61, 1 + h, -64, 4 + h, -59, 7 + h, -54])

static func raider(g = null, a = null, f = null):
	# saqueador: encorvado, brazos demasiado largos, mandíbula suelta
	var K = MArtPalette.PAL.dead
	var W = MArtPalette.PAL.wood
	var U = MArtPalette.PAL.earth
	var t = f / 8.0 * MArtPixel.TAU_
	var wind = a == "wind"
	var lu = a == "lunge"
	var _t4
	if wind:
		_t4 = 6
	else:
		var _t3
		if a == "rest":
			_t3 = 4
		else:
			var _t2
			if a == "run":
				_t2 = abs(sin(t)) * -3
			else:
				var _t = JS.at([0, 1, 1, 0], f)
				_t2 = _t if _t else 0
			_t3 = _t2
		_t4 = _t3
	var c = _t4
	var ln = 11 if lu else -7 if wind else -9 if a == "hurt" else 4 if a == "run" else 1
	var hipY = -21 + c
	var sx = 4 + ln
	var sy = -37 + c
	var r = MArtCharacters.step(t, 13, 9) if a == "run" else [9, -9] if a == "air" else [17, 0] if lu else [8, 0]
	var b = MArtCharacters.step(t + PI, 13, 9) if a == "run" else [-10, -3] if a == "air" else [-15, 0] if lu else [-8, 0]
	var _f_arm = func(g2 = null, x = null, y = null, ang = null, l = null, col = null, w = null):
		var hx = x + cos(ang) * l
		var hy = y + sin(ang) * l
		var _d = MArtPixel.joint(x, y, hx, hy, 14, -1)
		var ex = _d[0]
		var ey = _d[1]
		MArtPixel.limb(g2, col, x, y, w, ex, ey, w - 2)
		MArtPixel.limb(g2, col, ex, ey, w - 2, hx, hy, w - 2)
		return [hx, hy]
	var arm = _f_arm
	var _d = arm.call(g, sx - 9, sy + 3, 1.6 + sin(t) * 0.5 if a == "run" else 2.5 if lu else 1.5, 25, K[1], 5)
	var bx = JS.at(_d, 0)
	var by = JS.at(_d, 1)
	# brazo trasero con garra
	for i in 3:
		MArtPixel.L(g, bx, by, bx - 1 + i * 2, by + 5, 1, K[2])
	MArtCharacters.thinLeg(g, -3, hipY, b, 10, U[1], U[1], U[0], U[2], 6)
	MArtCharacters.thinLeg(g, 2, hipY, r, 10, U[3], U[2], U[1], U[3], 6)
	MArtPixel.P(g, K[1], [sx - 9, sy - 3, sx + 3, sy - 4, sx + 5, sy + 6, 6, hipY + 2, -7, hipY + 2, -10, hipY - 8])
	# costillas
	for i2 in 4:
		MArtPixel.L(g, sx - 3 - i2 * 1.5, sy + 2 + i2 * 4, sx + 4 - i2 * 1.5, sy + 4 + i2 * 4, 1, K[3])
	MArtPixel.P(g, W[2], [sx - 13, sy + 1, sx - 7, sy - 6, sx - 1, sy - 4, sx - 5, sy + 7, -2, hipY + 1] + MArtCharacters.rag(-2, hipY + 7, -14, hipY + 5, 4, 3, f) + [-13, hipY - 8])
	MArtPixel.P(g, W[1], [sx - 13, sy + 1, sx - 9, sy - 4, -9, hipY, -14, hipY + 3, -14, hipY - 8])
	MArtPixel.L(g, sx - 6, sy + 1, -5, hipY + 2, 1, W[0])
	# cabeza de cráneo adelantada con la mandíbula descolgada
	var hx = sx + 6
	var hy = sy - 8 + (3 if lu else 0)
	var jaw = 9 if lu else 7 if wind else 4 + JS.mod(f, 2)
	MArtPixel.limb(g, K[2], sx, sy - 2, 5, hx - 2, hy + 1, 4)
	MArtPixel.P(g, K[1], [hx - 2, hy + 2, hx + 7, hy + jaw - 1, hx + 6, hy + jaw + 3, hx - 1, hy + jaw])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx, hy + 1, hx + 8, hy + 1, hx + 6, hy + jaw, hx, hy + jaw - 2])
	MArtPixel.P(g, K[3], [hx - 7, hy - 7, hx + 4, hy - 9, hx + 10, hy - 4, hx + 9, hy + 1, hx + 3, hy + 2, hx - 4, hy + 2])
	MArtPixel.P(g, K[2], [hx - 7, hy - 7, hx - 2, hy - 8, hx - 1, hy + 2, hx - 4, hy + 2])
	for i3 in range(2, 9, 2):
		MArtPixel.R(g, hx + i3, hy + 1, 1, 2, MArtPalette.PAL.bone[4])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx + 2, hy - 6, hx + 8, hy - 5, hx + 7, hy - 1, hx + 2, hy - 2])
	MArtPixel.R(g, hx + 4, hy - 4, 3, 2, MArtPalette.PAL.violet[4])
	MArtPixel.P(g, W[1], [hx - 15, hy - 5, hx - 6, hy - 9, hx + 6, hy - 11, hx + 14, hy - 10, hx + 9, hy - 7, hx - 6, hy - 5])
	MArtPixel.P(g, W[2], [hx - 7, hy - 8, hx - 7, hy - 17, hx - 2, hy - 15, hx + 2, hy - 18, hx + 5, hy - 10])
	MArtPixel.R(g, hx - 7, hy - 11, 12, 2, MArtPalette.PAL.violet[2])
	# machete enorme y mellado
	var an = -2.5 if wind else 0.05 if lu else 0.9 + sin(t) * 0.25 if a == "run" else -1.4 if a == "hurt" else 1.1
	var _d2 = arm.call(g, sx, sy + 2, an, 26 if lu else 21, K[2], 6)
	var hhx = JS.at(_d2, 0)
	var hhy = JS.at(_d2, 1)
	var ma = -2.0 if wind else -0.05 if lu else -0.5 + sin(t) * 0.2 if a == "run" else -0.25
	var q = func(...p: Array): return MArtPixel.spin(p, ma, hhx, hhy)
	MArtPixel.P(g, W[3], q.call(-6, -2, 3, -2, 3, 2, -6, 2))
	MArtPixel.P(g, MArtPalette.PAL.steel[3], q.call(3, -3, 26, -7, 31, -1, 26, 3, 19, 2, 17, 4, 14, 2, 3, 3))
	MArtPixel.P(g, MArtPalette.PAL.steel[4], q.call(4, 1, 14, 1, 17, 3, 19, 1, 26, 2, 30, -1, 26, 3, 14, 2.5, 4, 3))
	MArtPixel.P(g, MArtPalette.PAL.crimson[2], q.call(20, -5, 27, -6, 28, -2, 23, -1))
	MArtPixel.D(g, hhx, hhy, 3, K[3])

static func gunner(g = null, a = null, f = null, aim = null):
	# el ahorcado: cuello estirado, soga colgando y levita de enterrador
	var K = MArtPalette.PAL.dead
	var C = MArtPalette.PAL.cloth
	var V = MArtPalette.PAL.violet
	var t = f / 8.0 * MArtPixel.TAU_
	var _t2
	if a == "run":
		_t2 = abs(sin(t)) * -2
	else:
		var _t = JS.at([0, 0, 1, 1], f)
		_t2 = _t if _t else 0
	var c = _t2
	var ln = -7 if a == "hurt" else -2 if a == "aim" else 1
	var hipY = -25 + c
	var sx = ln
	var sy = -43 + c
	var r = MArtCharacters.step(t, 10, 7) if a == "run" else [6, -8] if a == "air" else [11, 0] if a == "aim" else [5, 0]
	var b = MArtCharacters.step(t + PI, 10, 7) if a == "run" else [-6, -1] if a == "air" else [-10, 0] if a == "aim" else [-5, 0]
	MArtPixel.P(g, C[0], [sx - 6, sy + 6, 3, hipY] + MArtCharacters.rag(1, -5, -17, -7, 5, 3, f) + [-9, hipY])
	MArtCharacters.thinLeg(g, -2, hipY, b, 11.5, C[1], C[0], MArtPalette.PAL.ink, C[1], 5)
	MArtCharacters.thinLeg(g, 2, hipY, r, 11.5, C[2], C[1], C[0], C[2], 5)
	MArtPixel.P(g, C[2], [sx - 7, sy - 1, sx + 5, sy - 2, sx + 8, sy + 5, 7, hipY - 2, 10, hipY + 6] + MArtCharacters.rag(8, hipY + 10, -12, hipY + 12, 5, 3, f) + [-9, hipY - 3, sx - 9, sy + 6])
	MArtPixel.P(g, C[1], [sx - 7, sy - 1, sx - 2, sy - 1, -3, hipY, -5, hipY + 11, -12, hipY + 12, -9, hipY - 3, sx - 9, sy + 6])
	MArtPixel.P(g, C[3], [sx + 1, sy, sx + 5, sy - 1, sx + 7, sy + 6, sx + 3, sy + 10])
	MArtPixel.P(g, MArtPalette.PAL.bone[2], [sx, sy, sx + 4, sy, sx + 3, sy + 10, sx + 1, sy + 7])
	for i in 3:
		MArtPixel.R(g, 4, hipY - 6 + i * 4, 1, 1, MArtPalette.PAL.sand[4])
	MArtPixel.L(g, -1, hipY - 2, 7, hipY - 9, 1, MArtPalette.PAL.sand[3])
	# cuello roto y soga
	var hx = sx + 6
	var hy = sy - 13
	MArtPixel.limb(g, K[2], sx, sy, 5, sx - 1, sy - 6, 4)
	MArtPixel.limb(g, K[2], sx - 1, sy - 6, 4, hx - 3, hy + 3, 4)
	for i2 in 3:
		MArtPixel.L(g, sx - 5, sy - 3 + i2 * 2, sx + 3, sy - 4 + i2 * 2, 1, JS.at(MArtPalette.PAL.sand, 2 if i2 == 1 else 4))
	MArtPixel.L(g, sx - 4, sy - 1, sx - 11, sy + 9 + JS.mod(f, 2), 2, MArtPalette.PAL.sand[3])
	MArtPixel.L(g, sx - 11, sy + 9 + JS.mod(f, 2), sx - 10 - (6 if a == "run" else 0), sy + 21, 2, MArtPalette.PAL.sand[2])
	MArtPixel.L(g, sx - 12, sy + 21, sx - 8, sy + 24, 1, MArtPalette.PAL.sand[3])
	MArtPixel.P(g, K[3], [hx - 6, hy - 6, hx + 3, hy - 8, hx + 8, hy - 2, hx + 7, hy + 5, hx + 2, hy + 8, hx - 3, hy + 3])
	MArtPixel.P(g, K[1], [hx - 6, hy - 6, hx - 1, hy - 7, hx, hy + 5, hx - 3, hy + 3])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx + 1, hy - 4, hx + 7, hy - 3, hx + 6, hy + 1, hx + 1, hy])
	MArtPixel.R(g, hx + 3, hy - 2, 3, 2, V[4])
	MArtPixel.L(g, hx + 1, hy + 4, hx + 6, hy + 3, 1, MArtPalette.PAL.ink)
	MArtPixel.R(g, hx + 3, hy + 3, 1, 3, MArtPalette.PAL.ink)
	var h = func(...p: Array): return MArtPixel.spin(p, 0.16, hx, hy - 6)
	MArtPixel.P(g, C[1], h.call(-13, 1, -10, -2, 12, -2, 14, 1, 8, 2, -8, 2))
	MArtPixel.P(g, C[1], h.call(-7, -1, -8, -17, -3, -18, 1, -16, 8, -18, 7, -1))
	MArtPixel.P(g, C[2], h.call(2, -2, 3, -16, 8, -17, 7, -2))
	MArtPixel.P(g, V[2], h.call(-7, -5, 7, -5, 7, -2, -7, -2))
	# rifle
	var an = aim if a == "aim" else -0.9 if a == "hurt" else 0.35 if a == "run" else 0.6
	var gx = sx + 3 + cos(an) * 12
	var gy = sy + 7 + sin(an) * 12
	var q = func(...p2: Array): return MArtPixel.spin(p2, an, gx, gy)
	MArtPixel.P(g, MArtPalette.PAL.wood[2], q.call(-20, 0, -8, -3, 0, -3, 0, 2, -8, 2, -19, 6))
	MArtPixel.P(g, MArtPalette.PAL.steel[2], q.call(-3, -4, 7, -4, 7, 2, -3, 2))
	MArtPixel.P(g, MArtPalette.PAL.wood[3], q.call(6, -2, 18, -2, 17, 2, 6, 2))
	MArtPixel.P(g, MArtPalette.PAL.steel[3], q.call(6, -4, 29, -4, 29, -2, 6, -2))
	MArtPixel.P(g, MArtPalette.PAL.steel[4], q.call(27, -6, 29, -6, 29, -4, 27, -4))
	if a == "aim":
		JS.v(MArtPixel.R, [g] + q.call(30, -3) + [3, 3, V[4]])
	var m = q.call(12, 1)
	var n = q.call(-4, 2)
	var _d = MArtPixel.joint(sx + 3, sy + 4, JS.at(m, 0), JS.at(m, 1), 11, -1)
	var e1 = _d[0]
	var e2 = _d[1]
	MArtPixel.limb(g, C[3], sx + 3, sy + 4, 6, e1, e2, 5)
	MArtPixel.limb(g, C[3], e1, e2, 5, JS.at(m, 0), JS.at(m, 1), 4)
	JS.v(MArtPixel.D, [g] + m + [2.5, K[3]])
	JS.v(MArtPixel.D, [g] + n + [2.5, K[2]])

static func brute(g = null, a = null, f = null):
	# coloso: caldera viva, yelmo de minero y puerta de horno por escudo
	var K = MArtPalette.PAL.dead
	var S = MArtPalette.PAL.steel
	var E = MArtPalette.PAL.ember
	var U = MArtPalette.PAL.earth
	var open = a == "open"
	var up = a == "up"
	var ch = a == "charge" or a == "brace"
	var t = f / 8.0 * MArtPixel.TAU_
	var dn = 11 if open else 5 if ch else 0
	var c = abs(sin(t)) * -4 if a == "walk" else JS.mod(f, 2) * -4 if a == "charge" else 0
	var ln = 12 if ch else 8 if open else -5 if up else 0
	var y = c + dn
	var sy = -58 + y
	var r = MArtCharacters.step(t, 14, 9) if a == "walk" else MArtCharacters.step(f / 4.0 * MArtPixel.TAU_, 20, 12) if a == "charge" else [14, 0]
	var b = MArtCharacters.step(t + PI, 14, 9) if a == "walk" else MArtCharacters.step(f / 4.0 * MArtPixel.TAU_ + PI, 20, 12) if a == "charge" else [-13, 0]
	# chimeneas en la espalda
	for _d in [[-17, 24], [-9, 19]]:
		var x = _d[0]
		var h = _d[1]
		MArtPixel.P(g, S[1], [x + ln, sy + 8, x + 6 + ln, sy + 8, x + 5 + ln, sy - h, x - 1 + ln, sy - h - 2])
		MArtPixel.P(g, S[2], [x - 2 + ln, sy - h - 3, x + 7 + ln, sy - h - 1, x + 6 + ln, sy - h + 3, x - 2 + ln, sy - h + 2])
		if open or ch:
			MArtPixel.R(g, x + 1 + ln, sy - h - 3, 3, 2, E[2])
	var _f_leg = func(_p = null, hx = null, c1 = null, c2 = null):
		var fx = JS.at(_p, 0)
		var fy = JS.at(_p, 1)
		var _d2 = MArtPixel.joint(hx, -26 + y * 0.6, fx, fy - 6, 13, 1)
		var kx = _d2[0]
		var ky = _d2[1]
		MArtPixel.limb(g, c1, hx, -26 + y * 0.6, 15, kx, ky, 12)
		MArtPixel.limb(g, c2, kx, ky, 12, fx, fy - 6, 10)
		MArtPixel.P(g, S[1], [fx - 8, fy - 8, fx + 5, fy - 8, fx + 11, fy - 3, fx + 11, fy, fx - 8, fy])
		MArtPixel.R(g, fx - 8, fy - 8, 14, 2, S[3])
	var leg = _f_leg
	leg.call(b, -7, U[1], U[1])
	var bx = -20 + ln
	var by = sy + 12
	var hx2 = bx + 4 if open else bx - 5
	var hy = -6 if open else by + 27
	MArtPixel.limb(g, K[1], bx, by, 13, hx2 - 3, (by + hy) / 2.0, 10)
	MArtPixel.limb(g, K[1], hx2 - 3, (by + hy) / 2.0, 10, hx2, hy, 9)
	MArtPixel.D(g, hx2, hy + 2, 6, K[2])
	leg.call(r, 7, U[3], U[2])
	# torso de caldera remachada
	MArtPixel.P(g, S[1], [-24 + ln, sy + 6, -14 + ln, sy - 5, 10 + ln, sy - 5, 21 + ln * 0.8, sy + 8, 18, -24 + y * 0.7, -16, -22 + y * 0.7, -25 + ln * 0.7, sy + 22])
	MArtPixel.P(g, S[2], [2 + ln, sy - 4, 10 + ln, sy - 5, 21 + ln * 0.8, sy + 8, 18, -24 + y * 0.7, 8, -24 + y * 0.7])
	for u in [8, 24]:
		MArtPixel.L(g, -23 + ln * 0.8, sy + u, 19 + ln * 0.7, sy + u - 2, 2, S[0])
		for i in range(-20, 19, 6):
			MArtPixel.R(g, i + ln * 0.8, sy + u - 4, 2, 2, S[3])
	# mandil
	MArtPixel.P(g, MArtPalette.PAL.wood[2], [-9, -28 + y * 0.7, 15, -29 + y * 0.7, 13, -12 + y * 0.4] + MArtCharacters.rag(12, -10 + y * 0.3, -8, -11 + y * 0.3, 4, 3))
	var fx2 = -9 + ln
	var fy2 = sy + 17
	var q = 11 if open else 7
	MArtPixel.D(g, fx2, fy2, q + 2, MArtPalette.PAL.ink)
	MArtPixel.D(g, fx2, fy2, q, E[2] if open else E[0])
	if open:
		MArtPixel.star(g, E[3], fx2, fy2, 6, 14, 7, f + 1)
		MArtPixel.D(g, fx2, fy2, 5, E[4])
	else:
		for i2 in range(-5, 7, 4):
			MArtPixel.R(g, fx2 + i2, fy2 - 6, 2, 13, S[0])
		MArtPixel.R(g, fx2 - 3, fy2, 2, 3, E[2])
	# cabeza pequeña con yelmo y lámpara
	var hx3 = 9 + ln
	var hy2 = sy - 7 + (7 if open else 0)
	MArtPixel.P(g, K[2], [hx3 - 6, hy2 - 6, hx3 + 8, hy2 - 7, hx3 + 11, hy2 + 2, hx3 + 6, hy2 + 8, hx3 - 4, hy2 + 7])
	MArtPixel.P(g, MArtPalette.PAL.ink, [hx3, hy2 - 2, hx3 + 10, hy2 - 2, hx3 + 9, hy2 + 1, hx3, hy2 + 1])
	MArtPixel.R(g, hx3 + 5, hy2 - 2, 4, 2, E[3] if open else MArtPalette.PAL.violet[4])
	for i3 in 4:
		MArtPixel.R(g, hx3 + 1 + i3 * 2, hy2 + 3, 1, 3, MArtPalette.PAL.ink)
	MArtPixel.P(g, S[2], [hx3 - 10, hy2 - 4, hx3 - 7, hy2 - 13, hx3 + 1, hy2 - 17, hx3 + 9, hy2 - 12, hx3 + 13, hy2 - 5])
	MArtPixel.P(g, S[3], [hx3 + 1, hy2 - 16, hx3 + 8, hy2 - 12, hx3 + 9, hy2 - 7, hx3 + 3, hy2 - 9])
	MArtPixel.D(g, hx3 + 9, hy2 - 10, 3, MArtPalette.PAL.ink)
	MArtPixel.D(g, hx3 + 9, hy2 - 10, 2, E[1] if open else E[4])
	# brazo del escudo
	var bx2 = 17 + ln * 0.8
	var by2 = sy + 8
	var gx = 31 if open else 25 if up else 27 + (6 if ch else 0)
	var gy = -13 if open else sy - 20 if up else sy + 24
	MArtPixel.limb(g, K[2], bx2, by2, 14, (bx2 + gx) / 2.0 + 4, (by2 + gy) / 2.0 + 2, 11)
	MArtPixel.limb(g, K[3], (bx2 + gx) / 2.0 + 4, (by2 + gy) / 2.0 + 2, 10, gx, gy, 10)
	var q2 = func(...p: Array): return MArtPixel.spin(p, 1.25 if open else -0.35 if up else 0.12 if ch else 0, gx + 3, gy)
	MArtPixel.P(g, S[1], q2.call(-4, -30, 9, -28, 11, 24, -4, 27))
	MArtPixel.P(g, S[2], q2.call(-2, -27, 7, -25, 8, 21, -2, 24))
	MArtPixel.P(g, S[0], q2.call(0, -14, 6, -13, 6, 2, 0, 3))
	for i4 in range(-12, 2, 4):
		MArtPixel.P(g, JS.at(E, 2 if ch or up else 0), q2.call(1, i4, 5, i4, 5, i4 + 2, 1, i4 + 2))
	for u2 in [-24, 8, 20]:
		MArtPixel.P(g, S[4], q2.call(1, u2, 3, u2, 3, u2 + 2, 1, u2 + 2))
	MArtPixel.P(g, S[4], q2.call(9, -28, 11, -28, 11, 24, 10, 24))

