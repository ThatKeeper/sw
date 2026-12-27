class_name Forastero
extends RefCounted
## Personajes: ilustración gótica resuelta en píxeles. Todo se dibuja mirando a la derecha, pies en (0, 0),
## en píxeles de arte. Cada pose se hornea una vez; el estado del juego solo elige qué fotograma mostrar.
## Zancada: al avanzar la fase, el pie apoyado retrocede con el suelo (+len a -len) y vuelve por el aire hacia delante
# «Hero» en js/art/characters.js



static func _arranca():
	pass


static func _arranca_MArtArmas():
	pass


static func _arranca_MGfxPorte():
	pass


# Fotograma que toca de una maña con principio y fin
static func trick(k = null, sway = null):
	var n = MArtCharacters.MANAS.get(k.get("a")).size()
	return { a = k.get("a"), f = MWorld.clamp(floori((1 - k.get("t", NAN) / k.get("max", NAN)) * n), 0, n - 1), sway = sway }

# Elige pose y fotograma a partir del estado del jugador
static func poseBase(p = null, v = null):
	var vx = p.vx * p.face
	var sway = MWorld.clamp(floori(vx / 85.0 + 0.5), -2, 3)
	if p.dead:
		return { a = "dead", f = 1 if p.ground else 0, sway = 0 }
	if p.hurtT > 0:
		return { a = "hurt", f = 0, sway = -2 }
	if p.drinking:
		var u = 1 - p.flaskT / p.flaskMax
		return { a = "heal", f = 0 if u < 0.18 else 1 if u < 0.3 else 2 + floori(v.get("t", NAN) * 9) % 2 if u < 0.8 else 1, sway = 0 }
	var go = -2 if abs(vx) > 40 and vx < 0 else 3
	if p.trick != null and p.whipDown != true:
		return Forastero.trick(p.trick, 0 if ["kick", "slam", "stomp", "back"].has(p.trick.get("a")) else go)
	if p.dive != null:
		return { a = "dive", f = floori(v.get("t", NAN) * 20) % 2, sway = 0 }
	if p.slide > 0:
		return { a = "slide", f = floori(v.get("t", NAN) * 14) % 2, sway = go }
	if p.spin > 0:
		return { a = "spin", f = floori((1 - p.spin) * 8) % 8, sway = 0 }
	if p.dashT > 0:
		return { a = "dash", f = floori(v.get("t", NAN) * 24) % 2, sway = 3 }
	if not p.ground:
		return { a = "air", f = 0 if p.vy < -130 else 1 if p.vy < 90 else 2, sway = sway }
	if v.get("land", NAN) > 0:
		return { a = "land", f = 0, sway = sway }
	if abs(p.vx) > 15:
		return { a = "run", f = (floori(p.run * p.face / MArtPixel.TAU_ * 10) % 10 + 10) % 10, sway = sway }
	return { a = "idle", f = floori(v.get("t", NAN) * 5) % 6, sway = 0 }

# Altura del hombro respecto a los pies según la pose (el brazo se dibuja aparte)
static func lift(_p = null):
	var a = JS.g(_p, "a")
	var f = JS.g(_p, "f")
	if MArtCharacters.MANAS.get(JS.k(a)) != null:
		return JS.at(MArtCharacters.MANAS.get(JS.k(a)), f)[3]
	return JS.at([0, -2, -3, -2, 0, 0, -2, -3, -2, 0], f) if a == "run" else 6 if a == "land" else JS.at([0, 0, 1, 1, 1, 0], f) if a == "idle" else 5 if a == "dash" else JS.at([2, 1, 0, 1], f) if a == "heal" else 0

static func lean(_p = null):
	var a = JS.g(_p, "a")
	var f = JS.g(_p, "f")
	var sway = JS.g(_p, "sway")
	if MArtCharacters.MANAS.get(JS.k(a)) != null:
		return JS.at(MArtCharacters.MANAS.get(JS.k(a)), f)[2] * (-0.8 if JS.lt(sway, 0) else 1)
	return 9 if a == "dash" else 2 + sway if a == "run" else -6 if a == "hurt" else JS.at([1, -1, -4, -4], f) if a == "heal" else sway

static func draw(g = null, q = null):
	var a = q.get("a")
	var f = q.get("f")
	var sway = q.get("sway")
	var C = MArtPalette.PAL.crimson
	var S = MArtPalette.PAL.sand
	var W = MArtPalette.PAL.wood
	var U = MArtPalette.PAL.earth
	var dy = Forastero.lift(q)
	var ln = Forastero.lean(q)
	var hy = -21 + dy * 0.7
	var t = f * 1.05
	if a == "dead":
		return Forastero.corpse(g, f)
	if a == "spin":
		return Forastero.ball(g, f)
	var b = null
	var r = null
	# pie trasero y delantero
	var M = JS.at(MArtCharacters.MANAS.get(JS.k(a)), f) if MArtCharacters.MANAS.get(JS.k(a)) != null else MArtCharacters.MANAS.get(JS.k(a))
	if M != null:
		var s = -1 if JS.lt(sway, 0) else 1
		r = [JS.g(JS.at(M, 0 if s > 0 else 1), 0) * s, JS.g(JS.at(M, 0 if s > 0 else 1), 1)]
		b = [JS.g(JS.at(M, 1 if s > 0 else 0), 0) * s, JS.g(JS.at(M, 1 if s > 0 else 0), 1)]
	elif a == "run":
		var ph = f / 10.0 * MArtPixel.TAU_
		r = MArtCharacters.step(ph, 15, 12)
		b = MArtCharacters.step(ph + PI, 15, 12)
	elif a == "dash":
		r = [-14, -6 - f]
		b = [-23, -1]
	elif a == "hurt":
		r = [12, -6]
		b = [3, 0]
	elif a == "air":
		r = JS.at([[9, -13], [9, -8], [7, -2]], f)
		b = JS.at([[-9, 1], [-8, -4], [-6, -8]], f)
	elif a == "land":
		r = [11, 0]
		b = [-11, 0]
	else:
		r = [7, 0]
		b = [-7, 0]
	# Faldón trasero del abrigo
	var back = -sway * 5 - (8 if a == "dash" else 0)
	var up = JS.at(M, 4) if M != null else JS.at([6, -2, -12], f) if a == "air" else -9 if a == "dash" else sin(t) * 2 - max(0, sway) * 2 if a == "run" else 0
	MArtPixel.P(g, U[1], [-6 + ln, -36 + dy, 5, -34 + dy, 6, hy + 4] + MArtCharacters.rag(3 + back * 0.4, JS.mas(-7, up), -15 + back, JS.mas(-9, up), 5, 3, t) + [-9 + back * 0.4, hy])
	MArtCharacters.thinLeg(g, -2, hy, b, 10, U[1], U[0], W[1], W[2], 7, true)
	MArtCharacters.thinLeg(g, 3, hy, r, 10, U[3], U[2], W[3], W[4], 7, true)
	MArtPixel.P(g, U[2], [4, hy - 3, 8, hy, 11 + back * 0.3, hy + 9 + JS.num(up) * 0.4, 6 + back * 0.4, hy + 12 + JS.num(up) * 0.5, 2, hy + 2])
	# Cinturón con cartuchos
	MArtPixel.P(g, W[1], [-7, hy - 3, 8, hy - 5, 8, hy - 1, -7, hy + 1])
	for i in range(-6, 6, 3):
		MArtPixel.R(g, i, hy - 3 - (1 if i > 0 else 0), 2, 3, MArtPalette.PAL.ember[3])
	MArtPixel.R(g, 6, hy - 5, 3, 4, S[4])
	# Poncho: masa roja con pliegues entintados
	var T = -40 + dy
	var hem = -20 + dy * 0.7
	var bl = -15 + back * 0.55
	var fr = 12 + ln * 0.4
	MArtPixel.P(g, C[2], [-4 + ln, T - 2, 6 + ln, T - 2, 12 + ln, T + 4, fr + 1, hem - 5] + MArtCharacters.rag(fr, hem, bl, hem + 1 + JS.num(up) * 0.35, 7, 2.5, t) + [-12 + ln * 0.5 + back * 0.2, T + 7])
	MArtPixel.P(g, C[1], [-9 + ln * 0.6, T + 5, -3 + ln, T + 1, -5, hem - 4, bl + 6, hem, bl + 1, hem - 1])
	MArtPixel.P(g, C[3], [5 + ln, T, 11 + ln, T + 4, fr - 1, hem - 8, 7 + ln * 0.5, T + 10])
	MArtPixel.L(g, 1 + ln, T + 5, 1 + back * 0.15, hem - 2, 1, C[0])
	MArtPixel.L(g, 6 + ln * 0.8, T + 9, 6, hem - 3, 1, C[0])
	MArtPixel.L(g, -6 + ln * 0.7, T + 7, bl * 0.6, hem - 2, 1, C[0])
	MArtPixel.P(g, S[3], [bl + 2, hem - 6, fr, hem - 9, fr, hem - 7, bl + 2, hem - 4])
	for i2 in 6:
		MArtPixel.R(g, bl + 5 + i2 * (fr - bl) / 6.0, hem - 6 - i2 * 0.6, 2, 2, C[0])
	MArtPixel.R(g, -7 + ln, T + 9, 4, 4, U[2])
	# remiendo
	MArtPixel.R(g, -7 + ln, T + 9, 1, 1, S[3])
	# Cabeza: cara en sombra, barba y un solo ojo encendido
	var hx = 3 + ln * 1.15
	var tip = a == "heal" and JS.gt(f, 1)
	var H = T - 3 + (-2 if a == "hurt" else 0)
	if tip:
		return Forastero.tilted(g, hx, H)
	MArtPixel.P(g, MArtPalette.PAL.skin[1], [hx - 5, H - 9, hx + 5, H - 9, hx + 8, H - 4, hx + 5, H - 3, hx + 5, H + 1, hx + 1, H + 4, hx - 4, H + 2])
	MArtPixel.P(g, MArtPalette.PAL.skin[2], [hx + 3, H - 6, hx + 7, H - 4, hx + 4, H - 3])
	MArtPixel.P(g, U[1], [hx - 5, H - 9, hx + 6, H - 9, hx + 5, H - 6, hx - 2, H - 5, hx - 3, H + 2, hx - 6, H])
	MArtPixel.P(g, U[2], [hx - 1, H - 1, hx + 6, H - 2, hx + 3, H + 4, hx - 1, H + 4])
	MArtPixel.R(g, hx + 3, H - 6, 2, 1, MArtPalette.PAL.bone[4])
	MArtPixel.P(g, C[4], [hx - 7, H + 1, hx + 4, H + 2, hx + 6, H + 5, hx - 1, H + 8, hx - 8, H + 5])
	MArtPixel.L(g, hx - 5, H + 4, hx + 3, H + 5, 1, C[2])
	Forastero.hat(g, hx, H - 9, -3 if a == "air" and f == 2 else 1 if a == "land" else 0)

static func tilted(g = null, x = null, H = null):
	# la cabeza echada atrás para el trago, con el ala del sombrero apuntando al cielo
	var q = func(...p: Array): return MArtPixel.spin(p, -0.62, x, H)
	var C = MArtPalette.PAL.crimson
	var B = MArtPalette.PAL.bone
	var U = MArtPalette.PAL.earth
	MArtPixel.P(g, MArtPalette.PAL.skin[1], q.call(-5, -9, 5, -9, 8, -4, 5, -3, 5, 1, 1, 4, -4, 2))
	MArtPixel.P(g, MArtPalette.PAL.skin[2], q.call(3, -6, 7, -4, 4, -3))
	MArtPixel.P(g, U[1], q.call(-5, -9, 6, -9, 5, -6, -2, -5, -3, 2, -6, 0))
	MArtPixel.P(g, U[2], q.call(-1, -1, 6, -2, 3, 4, -1, 4))
	MArtPixel.P(g, C[4], [x - 7, H + 1, x + 4, H + 2, x + 6, H + 5, x - 1, H + 8, x - 8, H + 5])
	MArtPixel.L(g, x - 5, H + 4, x + 3, H + 5, 1, C[2])
	MArtPixel.P(g, B[3], q.call(-10, -10, -8, -20, -3, -22, 1, -19, 5, -22, 9, -19, 9, -10))
	MArtPixel.P(g, B[2], q.call(-10, -10, -8, -20, -4, -21, -5, -10))
	MArtPixel.P(g, C[1], q.call(-10, -13, 9, -13, 9, -10, -10, -10))
	MArtPixel.P(g, B[3], q.call(-20, -13, -14, -10, 12, -10, 21, -14, 18, -8, 8, -6, -9, -6, -17, -8))
	MArtPixel.P(g, B[1], q.call(-17, -8, 18, -8, 8, -6, -9, -6))

# El trago: la izquierda guarda el arma pegada a la cadera y la derecha levanta la petaca
static func drink(g = null, p = null, v = null, q = null):
	var u = 1 - p.flaskT / p.flaskMax
	var dy = Forastero.lift(q)
	var ln = Forastero.lean(q)
	var sx = 4 + ln
	var sy = -35 + dy
	var C = MArtPalette.PAL.crimson
	var sk = MArtPalette.PAL.skin
	var E = MArtPalette.PAL.ember
	var ease_ = func(x = null): return x * x * (3 - 2 * x)
	var up = ease_.call(u / 0.3) if u < 0.3 else 1 - ease_.call((u - 0.8) / 0.2) if u > 0.8 else 1
	var gx = 8 + ln * up + up * 7
	var gy = -20 - up * 31 + dy
	var turn = -0.1 - up * 2.25 + (sin(v.get("t", NAN) * 18) * 0.05 if up >= 1 else 0)
	var z = func(...a: Array): return MArtPixel.spin(a, turn, gx, gy)
	Forastero.revolver(g, p.gun, ln * 0.5 - 7, -19 + dy * 0.7, 2.2, 0, 0, v)
	var _d = MArtPixel.joint(-4 + ln, sy + 1, -6 + ln * 0.5, -20 + dy, 11, -1)
	var bx = _d[0]
	var by = _d[1]
	MArtPixel.limb(g, C[1], -4 + ln, sy + 1, 7, bx, by, 5)
	MArtPixel.limb(g, C[2], bx, by, 5, -6 + ln * 0.5, -20 + dy, 4)
	MArtPixel.D(g, -6 + ln * 0.5, -20 + dy, 2.5, sk[1])
	MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-6, -9, 6, -9, 7, 7, -7, 7))
	MArtPixel.P(g, MArtPalette.PAL.sand[2], z.call(-5, -8, 5, -8, 6, 6, -6, 6))
	MArtPixel.P(g, MArtPalette.PAL.sand[3], z.call(-4, -7, -1, -7, -1, 5, -5, 5))
	MArtPixel.P(g, E[2], z.call(-2, -13, 2, -13, 2, -8, -2, -8))
	MArtPixel.P(g, MArtPalette.PAL.ink, z.call(-3, -3, 3, -3, 3, -2, -3, -2))
	JS.v(MArtPixel.R, [g] + z.call(2, 2) + [2, 2, E[4]])
	var _d2 = MArtPixel.joint(sx, sy, gx, gy + 2, 13, 1 if up > 0.5 else -1)
	var ex = _d2[0]
	var ey = _d2[1]
	MArtPixel.limb(g, C[1], sx, sy, 8, ex, ey, 6)
	MArtPixel.limb(g, C[2], ex, ey, 6, gx, gy + 2, 5)
	MArtPixel.L(g, sx + 1, sy - 2, ex, ey - 1, 1, C[3])
	MArtPixel.D(g, gx, gy + 1, 3, sk[1])
	MArtPixel.R(g, gx - 1, gy - 1, 3, 2, sk[2])
	# lo que se escapa por la barba
	if up >= 1:
		for i in 3:
			var k = fmod(v.get("t", NAN) * 2.2 + i / 3.0, 1)
			MArtPixel.R(g, 9 + ln + sin(i * 4) * 3, -44 + dy + k * 22, 2, 3 - k * 2, E[3])
	return { gx = gx, gy = gy, ang = turn, open = false }

static func hat(g = null, x = null, y = null, up = 0):
	if up == null:
		up = 0
	var B = MArtPalette.PAL.bone
	y += up
	MArtPixel.P(g, B[3], [x - 10, y - 1, x - 8, y - 11, x - 3, y - 13, x + 1, y - 10, x + 5, y - 13, x + 9, y - 10, x + 9, y - 1])
	MArtPixel.P(g, B[2], [x - 10, y - 1, x - 8, y - 11, x - 4, y - 12, x - 5, y - 1])
	MArtPixel.R(g, x - 10, y - 4, 20, 3, MArtPalette.PAL.crimson[1])
	MArtPixel.R(g, x + 3, y - 4, 3, 3, MArtPalette.PAL.sand[4])
	MArtPixel.L(g, x + 1, y - 10, x + 1, y - 6, 1, B[1])
	MArtPixel.R(g, x + 5, y - 8, 2, 2, MArtPalette.PAL.ink)
	MArtPixel.P(g, B[3], [x - 20, y - 4, x - 14, y - 1, x + 12, y - 1, x + 21, y - 5, x + 18, y + 1, x + 8, y + 3, x - 9, y + 3, x - 17, y + 1])
	MArtPixel.P(g, B[1], [x - 17, y + 1, x + 18, y + 1, x + 8, y + 3, x - 9, y + 3])
	MArtPixel.R(g, x - 15, y - 1, 3, 2, MArtPalette.PAL.ink)
	MArtPixel.L(g, x - 6, y, x + 10, y, 1, B[4])

static func ball(g = null, f = null):
	# voltereta del doble salto
	var r = f / 8.0 * MArtPixel.TAU_
	var q = func(...p: Array): return MArtPixel.spin(p, r, 0, -26)
	var C = MArtPalette.PAL.crimson
	MArtPixel.P(g, MArtPalette.PAL.earth[2], q.call(-4, 6, 8, 12, 14, 6, 10, 0))
	MArtPixel.P(g, MArtPalette.PAL.wood[3], q.call(8, 12, 17, 8, 18, 3, 13, 4))
	MArtPixel.P(g, C[2], q.call(-14, -4, -4, -15, 9, -12, 14, 0, 6, 11, -8, 12))
	MArtPixel.P(g, C[1], q.call(-14, -4, -4, -15, -6, 0, -8, 12))
	MArtPixel.P(g, C[3], q.call(4, -12, 13, -4, 8, 3))
	MArtPixel.P(g, MArtPalette.PAL.sand[3], q.call(-10, 6, 6, 9, 5, 11, -10, 9))
	MArtPixel.P(g, MArtPalette.PAL.bone[3], q.call(-13, -14, -3, -25, 10, -22, 9, -13, 16, -11, 8, -8, -14, -9))
	MArtPixel.P(g, MArtPalette.PAL.crimson[1], q.call(-9, -15, 10, -14, 9, -12, -10, -12))

static func corpse(g = null, f = null):
	if not f:
		MArtPixel.P(g, MArtPalette.PAL.crimson[2], [-16, -30, 4, -38, 14, -20, -2, -10, -18, -16])
		MArtCharacters.thinLeg(g, 4, -16, [22, -14], 10, MArtPalette.PAL.earth[3], MArtPalette.PAL.earth[2], MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4])
		MArtPixel.P(g, MArtPalette.PAL.skin[1], [-20, -32, -10, -38, -8, -28])
		Forastero.hat(g, -22, -38)
		return
	MArtCharacters.thinLeg(g, 10, -6, [30, 0], 10, MArtPalette.PAL.earth[3], MArtPalette.PAL.earth[2], MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4], 7, true)
	MArtPixel.P(g, MArtPalette.PAL.crimson[2], [-18, -4, -10, -13, 6, -14, 14, -6, 12, 0, -20, 0])
	MArtPixel.P(g, MArtPalette.PAL.crimson[1], [-18, -4, -4, -8, 4, 0, -20, 0])
	MArtPixel.P(g, MArtPalette.PAL.sand[3], [6, -13, 9, -12, 8, 0, 5, 0])
	MArtPixel.P(g, MArtPalette.PAL.skin[1], [-28, -8, -18, -9, -18, -1, -27, 0])
	Forastero.hat(g, -36, -3)

# Brazos y revólver: se dibujan en vivo porque siguen la mira y cada paso de la recarga
static func armsBase(g = null, p = null, v = null, q = null):
	if p.drinking:
		return Forastero.drink(g, p, v, q)
	var gun = p.gun
	var st = gun.state
	var dy = Forastero.lift(q)
	var ln = Forastero.lean(q)
	var sx = 4 + ln
	var sy = -35 + dy
	var C = MArtPalette.PAL.crimson
	var sk = MArtPalette.PAL.skin
	var k = max(0, 1 - p.whipT / 0.13)
	var whip = p.whipT > 0
	var swing = gun.t / MConfig.CFG.gun.swing if st == "opening" else 1 if st == "open" else 1 - gun.t / MConfig.CFG.gun.swing if st == "closing" else 0.12 if st == "latched" else 0
	var open = swing > 0.12
	var ang = (0.4 + k * 1.9 if p.whipDown else -2 + k * 2.7) if whip else p.gunAng - p.kick * (0.3 if p.fanHold > 0 else 0.75) + (-0.5 * (1 - abs(swing * 2 - 1)) if st == "closing" else 0)
	var dist = (26 if whip else p.gunDist * 2) - p.kick * 7
	# al abanicar baja el arma a la cintura
	var low = 0 if whip else min(1, (p.fanHold if p.fanHold else 0) * 8)
	var gx = [sx + cos(ang) * dist]
	var gy = [sy + sin(ang) * dist + low * 13]
	var turn = ang
	# desenfundar: sale de la cadera girando sobre el índice
	var hip = [ln * 0.5 + 5, -21 + dy * 0.7]
	var twirl = not whip and st == "closed" and p.drawT > 0
	if p.holster and not twirl:
		gx[0] = hip[0]
		gy[0] = hip[1]
		turn = 2.3
	elif twirl:
		var u = 1 - p.drawT / MConfig.CFG.gun.draw
		var e = 1 - pow(1 - u, 2.4)
		var lift2 = sin(u * PI) * 9
		gx[0] = hip[0] + (gx[0] - hip[0]) * e
		gy[0] = hip[1] + (gy[0] - hip[1]) * e - lift2
		turn = ang - (1 - e) * MArtPixel.TAU_ * 2.25
	var _d = MArtPixel.joint(sx, sy, gx[0], gy[0], 12, -1)
	var ex = _d[0]
	var ey = _d[1]
	MArtPixel.limb(g, C[1], sx, sy, 8, ex, ey, 6)
	MArtPixel.limb(g, C[2], ex, ey, 6, gx[0], gy[0], 5)
	MArtPixel.L(g, sx + 1, sy - 2, ex, ey - 1, 1, C[3])
	if twirl:
		# el arma gira alrededor del guardamonte y deja estela
		var pv = [gx[0] + 2, gy[0] - 1]
		var _d2 = MArtPixel.spin([-5, -4], turn, pv[0], pv[1])
		var ox = JS.at(_d2, 0)
		var oy = JS.at(_d2, 1)
		var left = p.drawT / MConfig.CFG.gun.draw
		var tail = 2.4 * left
		if left > 0.12:
			MArtPixel.O(g, pv[0], pv[1], 27, MArtPalette.PAL.steel[2], turn - 0.2 - tail, turn - 0.2, 2)
			MArtPixel.O(g, pv[0], pv[1], 24, MArtPalette.PAL.steel[4], turn - 0.2 - tail * 0.7, turn - 0.2, 2)
			MArtPixel.O(g, pv[0], pv[1], 13, MArtPalette.PAL.sand[3], turn + PI - tail * 0.6, turn + PI, 2)
		Forastero.revolver(g, gun, ox, oy, turn, swing, 0, v)
		if left < 0.3 and left > 0.05:
			JS.v(MArtPixel.star, [g, MArtPalette.PAL.bone[4]] + MArtPixel.spin([29, -6], turn, ox, oy) + [1, 9 * (1 - left), 4, 1])
	else:
		Forastero.revolver(g, gun, gx[0], gy[0], turn, swing, p.kick, v, p.fanT / MConfig.CFG.gun.fanDelay if p.fanT > 0 else 0)
	MArtPixel.D(g, gx[0], gy[0], 3, sk[1])
	MArtPixel.R(g, gx[0] - 1, gy[0] - 2, 3, 2, sk[2])
	if st != "closed" and not whip:
		# mano libre: seguro, varilla, cartucho o cinturón
		var cyl = MArtPixel.spin([7, 7 * swing], ang, gx[0], gy[0])
		var rod = MArtPixel.spin([24, 6], ang, gx[0], gy[0])
		var belt = [ln * 0.4 + 2, -21 + dy]
		var hx = null
		var hy = null
		var ins = p.handT > 0 and gun.ejectT <= 0
		var ej = gun.ejectT > 0
		if st == "latched":
			var _d3 = MArtPixel.spin([2, -6], ang, gx[0], gy[0])
			hx = JS.at(_d3, 0)
			hy = JS.at(_d3, 1)
		elif ej:
			var e2 = gun.ejectT / MConfig.CFG.gun.eject
			hx = JS.mas(JS.at(rod, 0), (JS.num(JS.at(cyl, 0)) - JS.num(JS.at(rod, 0))) * (0.2 + (1 - e2) * 0.5))
			hy = JS.mas(JS.at(rod, 1), (JS.num(JS.at(cyl, 1)) - JS.num(JS.at(rod, 1))) * (0.2 + (1 - e2) * 0.5))
		else:
			var m = 1 - p.handT / 0.12 * 0.35 if ins else MWorld.clamp(1 - gun.since * 5, 0, 1)
			hx = belt[0] + (JS.num(JS.mas(JS.at(cyl, 0), 2)) - belt[0]) * m
			hy = belt[1] + (JS.num(JS.mas(JS.at(cyl, 1), 6)) - belt[1]) * m
		var _d4 = MArtPixel.joint(-4 + ln, sy + 1, hx, hy, 12, -1)
		var ax = _d4[0]
		var ay = _d4[1]
		MArtPixel.limb(g, C[1], -4 + ln, sy + 1, 7, ax, ay, 5)
		MArtPixel.limb(g, C[2], ax, ay, 5, hx, hy, 4)
		MArtPixel.D(g, hx, hy, 2.5, sk[2])
		if not ej and st == "open" and gun.count(MRevolver.EMPTY):
			var fine = JS.at(gun.ch, gun.idx) == MRevolver.FINE and ins
			MArtPixel.P(g, MArtPalette.PAL.ember[4] if fine else MArtPalette.PAL.ember[3], [JS.mas(hx, 1), JS.num(hy) - 5, JS.mas(hx, 4), JS.num(hy) - 5, JS.mas(hx, 4), hy, JS.mas(hx, 1), hy])
			MArtPixel.R(g, JS.mas(hx, 1), JS.num(hy) - 7, 3, 2, MArtPalette.PAL.wood[4])
	elif p.fanHold > 0 and not whip and not twirl:
		# abanicado: la palma barre el martillo, de delante hacia atrás, con cada disparo
		var u2 = 1 - MWorld.clamp(p.fanT / MConfig.CFG.gun.fanDelay, 0, 1)
		var out = 1 - MWorld.clamp(p.fanHold / 0.12, 0, 1)
		var hit = u2 < 0.55
		var m2 = u2 / 0.55 if hit else (u2 - 0.55) / 0.45
		var o = [7 - 17 * m2, -17 + sin(m2 * PI) * 5] if hit else [-10 + 17 * m2, -14 - sin(m2 * PI) * 9 - 3 * m2]
		var h = MArtPixel.spin(o, ang, gx[0], gy[0])
		var hx2 = JS.mas(JS.at(h, 0), (ln * 0.4 - 4 - JS.num(JS.at(h, 0))) * out)
		var hy2 = JS.mas(JS.at(h, 1), (-22 + dy - JS.num(JS.at(h, 1))) * out)
		var _d5 = MArtPixel.joint(-4 + ln, sy + 1, hx2, hy2, 14, -1)
		var ax2 = _d5[0]
		var ay2 = _d5[1]
		MArtPixel.limb(g, C[1], -4 + ln, sy + 1, 7, ax2, ay2, 5)
		MArtPixel.limb(g, C[2], ax2, ay2, 5, hx2, hy2, 4)
		if hit and out < 0.5:
			for _d6 in [[4, MArtPalette.PAL.bone[4]], [7, MArtPalette.PAL.bone[2]]]:
				var d = _d6[0]
				var c = _d6[1]
				JS.v(MArtPixel.L, [g] + MArtPixel.spin([o[0] + d, o[1] - 3], ang, gx[0], gy[0]) + MArtPixel.spin([o[0] + d + 7, o[1] - 4], ang, gx[0], gy[0]) + [1, c])
		var f = func(z = null): return MArtPixel.spin([z[0] + o[0], z[1] + o[1]], ang, JS.num(JS.mas(gx[0], hx2)) - JS.num(JS.at(h, 0)), JS.num(JS.mas(gy[0], hy2)) - JS.num(JS.at(h, 1)))
		MArtPixel.P(g, sk[1], f.call([-4, -3]) + f.call([4, -4]) + f.call([5, 2]) + f.call([-3, 4]))
		MArtPixel.P(g, sk[2], f.call([-3, -3]) + f.call([4, -4]) + f.call([4, -2]) + f.call([-3, -1]))
		JS.v(MArtPixel.L, [g] + f.call([3, 0]) + f.call([8, 1]) + [2, sk[2]])
	return { gx = gx[0], gy = gy[0], ang = ang, open = open }

static func revolver(g = null, gun = null, x = null, y = null, a = null, swing = null, kick = null, v = null, fan = 0):
	if fan == null:
		fan = 0
	var S = MArtPalette.PAL.steel
	var q = func(...p: Array): return MArtPixel.spin(p, a, x, y)
	MArtPixel.P(g, MArtPalette.PAL.wood[3], q.call(-3, -3, 3, 0, 1, 5, -2, 12, -8, 11, -6, 4))
	MArtPixel.P(g, MArtPalette.PAL.wood[4], q.call(-3, -1, 0, 1, -3, 10, -5, 10))
	MArtPixel.P(g, S[2], q.call(-2, -8, 10, -8, 10, 2, 2, 3, -2, 0))
	MArtPixel.P(g, S[3], q.call(8, -8, 33, -8, 33, -4, 8, -4))
	MArtPixel.P(g, S[4], q.call(8, -8, 33, -8, 33, -7, 8, -7))
	MArtPixel.P(g, S[2], q.call(10, -4, 25, -4, 25, -2, 10, -2))
	MArtPixel.P(g, S[4], q.call(30, -10, 33, -10, 32, -8, 30, -8))
	JS.v(MArtPixel.R, [g] + q.call(33, -6) + [1, 1, MArtPalette.PAL.ink])
	MArtPixel.P(g, S[2], q.call(2, 2, 8, 2, 7, 6, 3, 6))
	# martillo: caído al disparar, atrás del todo al martillarlo
	var hm = (1 if fan > 0.6 else -8 + 9 * max(0, 0.3 - fan)) if fan else 0 if kick > 0.4 else -3
	MArtPixel.P(g, S[3], q.call(-3, -8, 0, -8, hm - 1, -13, hm - 4, -12))
	if swing <= 0.12:
		MArtPixel.P(g, S[1], q.call(1, -9, 11, -9, 11, 2, 1, 2))
		MArtPixel.P(g, S[3], q.call(2, -9 + swing * 20, 10, -9 + swing * 20, 10, 2 + swing * 20, 2, 2 + swing * 20))
		for u in [-6, -2]:
			MArtPixel.P(g, S[1], q.call(4, u, 10, u, 10, u + 1, 4, u + 1))
		if swing:
			JS.v(MArtPixel.R, [g] + q.call(1, -5) + [3, 3, MArtPalette.PAL.ember[3]])
		return
	# hueco del tambor
	MArtPixel.P(g, MArtPalette.PAL.ink, q.call(2, -8, 10, -8, 10, 1, 2, 1))
	var _d = q.call(7, 1 + 11 * swing)
	var cx = JS.at(_d, 0)
	var cy = JS.at(_d, 1)
	JS.v(MArtPixel.L, [g] + q.call(9, 0) + [cx, cy, 2, S[2]])
	MArtPixel.D(g, cx, cy, 8, MArtPalette.PAL.ink)
	MArtPixel.D(g, cx, cy, 7, S[3])
	MArtPixel.O(g, cx, cy, 7, S[4], 3.6, 5.6)
	for i in 6:
		var u2 = (i - gun.get("idx")) * MArtPixel.TAU_ / 6.0 - PI / 2.0
		var c = JS.at(gun.get("ch"), i)
		MArtPixel.R(g, JS.num(JS.mas(cx, cos(u2) * 4.6)) - 1, JS.num(JS.mas(cy, sin(u2) * 4.6)) - 1, 3, 3, MArtPalette.PAL.ember[3] if c == MRevolver.LIVE else MArtPalette.PAL.ember[4] if c == MRevolver.FINE else MArtPalette.PAL.wood[3] if c == MRevolver.SPENT else MArtPalette.PAL.ink)

# --- de js/art/armas.js ---
# Las otras tres armas en manos de Sexto. Mismo contrato que Hero.revolver: se dibujan en vivo, con origen en la empuñadura.

static func longArms(g = null, p = null, v = null, q = null):
	# brazos para armas de dos manos
	var gun = p.gun
	var K = gun.kind
	var dy = Forastero.lift(q)
	var ln = Forastero.lean(q)
	var sx = 4 + ln
	var sy = -35 + dy
	var C = MArtPalette.PAL.crimson
	var sk = MArtPalette.PAL.skin
	var whip = p.whipT > 0
	var k = 1 - p.whipT / 0.13
	var open = gun.state != "closed"
	var sw = p.swap / 0.16 if p.swap > 0 else 0
	var ang = -1.8 + k * 2.3 if whip else p.gunAng - p.kick * (1 if K == "recortada" else 0.4) + sw * 0.9 + (0.25 if open and K == "recortada" else 0)
	var dist = 20 if whip else 9 - p.kick * 8
	var gx = sx + cos(ang) * dist
	var gy = sy + 4 + sin(ang) * dist
	var at = func(...z: Array): return MArtPixel.spin(z, ang, gx, gy)
	var lever = sin(min(1, gun.leverT / 0.3) * PI) if K == "carabina" and gun.lever > 0 else 0
	var bolt = min(1, gun.t / 0.08) if K == "fusil" and open else 0
	var brk = (gun.t / gun.swing if gun.state == "opening" else 1 if gun.state == "open" else 1 - gun.t / gun.swing if gun.state == "closing" else 0) if K == "recortada" else 0
	var sup = at.call(15, 2) if K == "recortada" else at.call(24, 2)
	var load_ = p.handT > 0
	var belt = [ln * 0.4 + 2, -21 + dy]
	var port = at.call(9, 1) if K == "carabina" else at.call(6, -4) if K == "fusil" else at.call(6, 2)
	if load_:
		var m = p.handT / 0.12
		sup = [
			JS.mas(JS.at(port, 0), (belt[0] - JS.num(JS.at(port, 0))) * (1 - m) * 0.5),
			JS.mas(JS.at(port, 1), (belt[1] - JS.num(JS.at(port, 1))) * (1 - m) * 0.5),
		]
	elif K == "fusil" and gun.clipT > 0:
		var m2 = 1 - gun.clipT / MConfig.WEAPON.fusil.clip
		var u = min(1, m2 * 1.6)
		sup = [belt[0] + (JS.num(JS.at(port, 0)) - belt[0]) * u, belt[1] + (JS.num(JS.at(port, 1)) - 6 - belt[1]) * u + ((m2 - 0.65) * 14 if m2 > 0.65 else 0)]
	elif open and K == "recortada" and gun.count(MRevolver.EMPTY):
		sup = [belt[0] + 3, belt[1]]
	var _d = MArtPixel.joint(-4 + ln, sy + 1, JS.at(sup, 0), JS.at(sup, 1), 14, -1)
	var bx = _d[0]
	var by = _d[1]
	MArtPixel.limb(g, C[1], -4 + ln, sy + 1, 7, bx, by, 5)
	MArtPixel.limb(g, C[1], bx, by, 5, JS.at(sup, 0), JS.at(sup, 1), 4)
	var _t = lever if lever else bolt
	JS.metodo(Forastero, K, [g, gun, at, _t if _t else brk, p.kick, ang, gx, gy])
	JS.v(MArtPixel.D, [g] + sup + [2.5, sk[2]])
	if load_ or gun.clipT > 0:
		var n = 4 if gun.clipT > 0 else 1
		for i in n:
			MArtPixel.R(g, JS.num(JS.mas(JS.at(sup, 0), i * 2)) - 1, JS.num(JS.at(sup, 1)) - 6, 2, 6, MArtPalette.PAL.crimson[3] if K == "recortada" else MArtPalette.PAL.ember[3])
	var hand = at.call(1, 4 + lever * 7) if K == "carabina" else at.call(2 - bolt * 8, -5) if K == "fusil" and bolt else at.call(0, 3)
	var _d2 = MArtPixel.joint(sx, sy, JS.at(hand, 0), JS.at(hand, 1), 12, -1)
	var ex = _d2[0]
	var ey = _d2[1]
	MArtPixel.limb(g, C[1], sx, sy, 8, ex, ey, 6)
	MArtPixel.limb(g, C[2], ex, ey, 6, JS.at(hand, 0), JS.at(hand, 1), 5)
	MArtPixel.L(g, sx + 1, sy - 2, ex, ey - 1, 1, C[3])
	JS.v(MArtPixel.D, [g] + hand + [3, sk[1]])
	MArtPixel.R(g, JS.num(JS.at(hand, 0)) - 1, JS.num(JS.at(hand, 1)) - 2, 3, 2, sk[2])
	return { gx = gx, gy = gy, ang = ang, open = open }

static func carabina(g = null, gun = null, q = null, lv = null):
	# cajón de latón, palanca de aro
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	MArtPixel.P(g, W[3], q.call(-2, -4, -10, -3, -23, 1, -24, 9, -9, 5, -1, 3))
	JS.v(MArtPixel.L, [g] + JS.lista(q.call(-22, 2)) + JS.lista(q.call(-4, -3)) + [1, W[5]])
	MArtPixel.P(g, MArtPalette.PAL.sand[3], q.call(-3, -5, 13, -5, 13, 3, -2, 3))
	MArtPixel.P(g, MArtPalette.PAL.sand[5], q.call(-2, -5, 13, -5, 13, -4, -2, -4))
	JS.v(MArtPixel.R, [g] + JS.lista(q.call(7, -1)) + [3, 2, MArtPalette.PAL.ink])
	MArtPixel.P(g, W[3], q.call(13, -2, 30, -2, 30, 3, 13, 3))
	MArtPixel.P(g, S[3], q.call(12, -6, 47, -6, 47, -3, 12, -3))
	MArtPixel.P(g, S[4], q.call(12, -6, 47, -6, 47, -5, 12, -5))
	MArtPixel.P(g, S[2], q.call(30, -3, 44, -3, 44, 0, 30, 0))
	MArtPixel.P(g, S[4], q.call(43, -9, 46, -9, 46, -6, 43, -6))
	var c = lv * 1.1
	JS.v(MArtPixel.O, [g] + JS.lista(q.call(1 + lv * 3, 5 + lv * 6)) + [4, MArtPalette.PAL.sand[4], c, c + 5, 2])
	if JS.gt(lv, 0.4):
		JS.v(MArtPixel.R, [g] + JS.lista(q.call(5, -9 - lv * 5)) + [3, 2, MArtPalette.PAL.sand[3]])

static func recortada(g = null, gun = null, q = null, br = null, kick = null, ang = null, x = null, y = null):
	# dos cañones cortos que bajan al quebrarla
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	MArtPixel.P(g, W[3], q.call(-3, -4, 5, -4, 5, 3, 1, 3, -6, 13, -12, 11, -5, 2))
	MArtPixel.P(g, W[5], q.call(-4, -2, 0, -2, -7, 9, -9, 9))
	MArtPixel.P(g, S[2], q.call(1, -6, 8, -6, 8, 3, 1, 3))
	MArtPixel.P(g, S[3], q.call(-3, -9 + (3 if br else 0), 1, -6, -2, -5))
	var _d = q.call(8, 2)
	var hx = JS.at(_d, 0)
	var hy = JS.at(_d, 1)
	var a = ang + br * 0.95
	var k = func(...p: Array): return MArtPixel.spin(p, a, hx, hy)
	MArtPixel.P(g, S[2], k.call(0, -3, 22, -3, 22, 0, 0, 0))
	MArtPixel.P(g, S[3], k.call(0, -8, 22, -8, 22, -4, 0, -4))
	MArtPixel.P(g, S[4], k.call(0, -8, 22, -8, 22, -7, 0, -7))
	MArtPixel.P(g, W[4], k.call(2, -1, 14, -1, 13, 4, 3, 4))
	JS.v(MArtPixel.R, [g] + k.call(21, -7) + [2, 2, MArtPalette.PAL.ink])
	if br > 0.5:
		for _d2 in [[0, -6], [1, -2]]:
			var i = _d2[0]
			var o = _d2[1]
			var _d3 = k.call(-1, o)
			var u = JS.at(_d3, 0)
			var w = JS.at(_d3, 1)
			var c = JS.at(gun.get("ch"), i)
			MArtPixel.D(g, u, w, 2, MArtPalette.PAL.crimson[3] if c == MRevolver.LIVE else MArtPalette.PAL.ember[4] if c == MRevolver.FINE else MArtPalette.PAL.ink)

static func fusil(g = null, gun = null, q = null, bt = null):
	# largo, con mira de latón y cerrojo
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	MArtPixel.P(g, W[2], q.call(-1, -4, -9, -3, -26, 0, -27, 9, -10, 6, 0, 3, 34, 3, 36, -2))
	JS.v(MArtPixel.L, [g] + JS.lista(q.call(-24, 1)) + JS.lista(q.call(-8, -3)) + [1, W[4]])
	JS.v(MArtPixel.L, [g] + JS.lista(q.call(4, 0)) + JS.lista(q.call(33, -1)) + [1, W[4]])
	MArtPixel.P(g, S[2], q.call(-3, -6, 13, -6, 13, -2, -3, -2))
	if JS.gt(bt, 0.3):
		MArtPixel.P(g, MArtPalette.PAL.ink, q.call(1, -6, 10, -6, 10, -3, 1, -3))
	MArtPixel.P(g, S[3], q.call(12, -6, 57, -5, 57, -3, 12, -2))
	MArtPixel.P(g, S[4], q.call(12, -6, 57, -5, 57, -4, 12, -5))
	for i in [20, 32]:
		MArtPixel.P(g, S[1], q.call(i, -7, i + 2, -7, i + 2, 4, i, 4))
	MArtPixel.P(g, MArtPalette.PAL.sand[2], q.call(-1, -12, 21, -12, 21, -8, -1, -8))
	MArtPixel.P(g, MArtPalette.PAL.sand[4], q.call(-1, -12, 21, -12, 21, -11, -1, -11))
	MArtPixel.P(g, S[1], q.call(3, -8, 5, -8, 5, -6, 3, -6))
	MArtPixel.P(g, S[1], q.call(16, -8, 18, -8, 18, -6, 16, -6))
	MArtPixel.P(g, MArtPalette.PAL.ember[4], q.call(20, -11, 22, -11, 22, -9, 20, -9))
	var b = bt * 8
	MArtPixel.P(g, S[4], q.call(-2 - b, -6, 4 - b, -6, 4 - b, -4, -2 - b, -4))
	JS.v(MArtPixel.L, [g] + JS.lista(q.call(0 - b, -5)) + JS.lista(q.call(-1 - b, -10 if bt else -1)) + [2, S[4]])
	JS.v(MArtPixel.D, [g] + JS.lista(q.call(-1 - b, -11 if bt else 0)) + [2, S[4]])

static func arms(g = null, p = null, v = null, q = null):
	return Forastero.longArms(g, p, v, q) if p.gun.kind and p.gun.kind != "revolver" else Forastero.armsBase(g, p, v, q)

# --- de js/gfx/porte.js ---
# PORTE. El cuerpo entero responde: se echa adelante al arrancar y atrás al frenar, encaja las caídas, se estira al saltar, y lo que cuelga
# de él (sombrero, correas, las armas a la espalda) llega un poco más tarde. Los cuadros son los de siempre: aquí se inclinan por franjas,
# a saltos de un píxel, y encima se colocan los brazos que ya apuntaban en vivo. No cambia por dónde se te puede dar.

# Colgado de una pared el cuerpo se recoge; encajando un porrazo se queda clavado
static func pose(p = null, v = null):
	if not p.dead and not p.hurtT > 0:
		if p.agarre:
			return { a = "air", f = 1, sway = 0 }
		if p.pesado > 0 and p.ground:
			return { a = "land", f = 0, sway = 0 }
	return Forastero.poseBase(p, v)

