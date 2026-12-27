class_name Actors
extends RefCounted
## Puesta en escena de personajes, proyectiles y partículas: decide cómo se muestra cada sprite horneado
## (destello, estirado, contorno de aviso) según el estado del juego. No modifica ese estado.
# «Actors» en js/art/actors.js

static var t = 0
static var v
static var scarf = []


static func _arranca():
	v = { t = 0, land = 0 }


static func tick(dt = null, p = null):
	Actors.t += dt
	v.t = Juego.time
	v.land = max(0, v.get("land", NAN) - dt)
	for e in Juego.enemies:
		if e.sq > 0:
			e.sq -= dt
	# Pañuelo: cadena de puntos arrastrada por el cuello
	Porte.tick(dt, p)
	var q = Forastero.pose(p, v)
	var ax = p.x * MArtPixel.A + p.face * (Forastero.lean(q) - 5)
	var ay = p.y * MArtPixel.A - 39 + Forastero.lift(q)
	var S = scarf
	var n = min(dt, 0.033) * 60
	while S.size() < 8:
		S.append({ x = ax - S.size() * 5, y = ay, px = ax, py = ay })
	if JS.hypot(JS.at(S, 0).get("x", NAN) - ax, JS.at(S, 0).get("y", NAN) - ay) > 160:
		for s in S:
			s.px = ax
			s.x = ax
			s.py = ay
			s.y = ay
	JS.at(S, 0).x = ax
	JS.at(S, 0).y = ay
	for i in range(1, S.size()):
		var s2 = S[i]
		var vx = (s2.get("x", NAN) - s2.get("px", NAN)) * 0.86
		var vy = (s2.get("y", NAN) - s2.get("py", NAN)) * 0.86
		s2.px = s2.get("x")
		s2.py = s2.get("y")
		s2.x = s2.get("x") + (vx - p.face * 0.32 + sin(t * 5 + i * 0.8) * 0.2) * n
		s2.y = s2.get("y") + (vy + 0.2 + sin(t * 7 + i) * 0.26) * n
	for i2 in range(1, S.size()):
		var a = JS.at(S, i2 - 1)
		var b = S[i2]
		var _t = JS.hypot(b.get("x", NAN) - a.get("x", NAN), b.get("y", NAN) - a.get("y", NAN))
		var d = _t if _t else 1
		if d > 5:
			b.x = a.get("x", NAN) + float(b.get("x", NAN) - a.get("x", NAN)) / d * 5
			b.y = a.get("y", NAN) + float(b.get("y", NAN) - a.get("y", NAN)) / d * 5

# sq: estirado de impacto; sink: cuánto sigue enterrado; flat: silueta de un color
static func put(c = null, x = null, y = null, _p = null, _x2 = null):
	if _p == null:
		_p = {}
	var sq = JS.g(_p, "sq")
	if sq == null:
		sq = 0
	var sink = JS.g(_p, "sink")
	if sink == null:
		sink = 0
	var flat = JS.g(_p, "flat")
	if flat == null:
		flat = null
	var alpha = JS.g(_p, "alpha")
	if alpha == null:
		alpha = 1
	var OX = JS.g(c, "ox")
	var OY = JS.g(c, "oy")
	var W = JS.g(c, "width")
	var H = JS.g(c, "height")
	var img = Sprites.flat(c, flat) if JS.t(flat) else c
	x = floori(JS.num(x) + 0.5)
	y = floori(JS.num(y) + 0.5)
	Vista.G.globalAlpha = alpha
	if JS.t(sink):
		var h = max(0, JS.num(OY) - floori(JS.num(sink) + 0.5))
		if h:
			Vista.G.drawImage(img, 0, 0, W, h, JS.num(x) - JS.num(OX), JS.num(y) - h, W, h)
	elif JS.t(sq):
		var w = floori(W * JS.num(JS.mas(1, sq)) + 0.5)
		var h2 = floori(H * (1 - JS.num(sq)) + 0.5)
		Vista.G.drawImage(img, JS.num(x) - floori(float(JS.num(OX) * w) / W + 0.5), JS.num(y) - floori(float(JS.num(OY) * h2) / H + 0.5), w, h2)
	else:
		Vista.G.drawImage(img, JS.num(x) - JS.num(OX), JS.num(y) - JS.num(OY))
	Vista.G.globalAlpha = 1

static func player(p = null):
	var q = Forastero.pose(p, v)
	var body = Sprites.dame(((("h" + q.get("a")) + JS.s(q.get("f"))) + ",") + JS.s(q.get("sway")), p.face, func(g = null): return Forastero.draw(g, q))
	var x = p.x * MArtPixel.A
	var y = p.y * MArtPixel.A
	if p.rope != null and p.rope.get("t", NAN) > 0:
		p.rope.t = p.rope.get("t") - (Pintor.dt if Pintor.dt else 0)
		Actors.ropeLine(x + p.face * 8, y - 34, p.rope.get("x", NAN) * MArtPixel.A, p.rope.get("y", NAN) * MArtPixel.A, t)
	Estelas.player(p, body)
	if p.inv > 0 and p.inv < 0.55 and p.hurtT <= 0 and p.dashT <= 0 and floori(p.inv * 22) % 2:
		return
	if not p.dead:
		for _d in [[7, MArtPalette.PAL.ink, 0], [5, JS.g(Panuelos.tones, 0), 0], [3, JS.g(Panuelos.tones, 1), 1]]:
			var w = _d[0]
			var c = _d[1]
			var up = _d[2]
			for i in range(1, scarf.size()):
				var a = JS.at(scarf, i - 1)
				var b = scarf[i]
				MArtPixel.L(Vista.G, a.get("x"), a.get("y", NAN) - up, b.get("x"), b.get("y", NAN) - up, max(1, w - floori(i * 0.35)), c)
	Porte.detras(p, q, x, y)
	var sq = 0.1 if v.get("land", NAN) > 0 else 0.12 if p.hurtT > 0.12 else 0
	var flash = MArtPalette.PAL.bone[4] if p.flash > 0 else null
	if flash:
		for _d2 in MArtActors.CROSS:
			var a2 = _d2[0]
			var b2 = _d2[1]
			Porte.put(body, x + a2, y + b2, { flat = MArtPalette.PAL.ink, sq = sq }, q)
	Porte.put(body, x, y, { sq = sq, flat = flash }, q)
	Porte.correas(p, q, x, y)
	Impacto.pose(body, x, y, { sq = sq }, p)
	Anomalias.huella(body)
	if p.dead or p.spin > 0:
		p.hand = null
		return
	# Brazos y arma en vivo, con su propio contorno
	MArtActors.armG.setTransform(1, 0, 0, 1, 0, 0)
	MArtActors.armG.clearRect(0, 0, 200, 170)
	MArtActors.armG.translate(100, 130)
	var h = Forastero.arms(MArtActors.armG, p, v, q)
	p.hand = { x = p.x + float(h.get("gx", NAN) * p.face) / MArtPixel.A, y = p.y + float(h.get("gy", NAN)) / MArtPixel.A }
	MArtActors.armSG.globalCompositeOperation = "source-over"
	MArtActors.armSG.clearRect(0, 0, 200, 170)
	MArtActors.armSG.drawImage(MArtActors.armC, 0, 0)
	MArtActors.armSG.globalCompositeOperation = "source-in"
	MArtActors.armSG.fillStyle = MArtPalette.PAL.ink
	MArtActors.armSG.fillRect(0, 0, 200, 170)
	Vista.G.save()
	Vista.G.translate(floori(x + 0.5), floori(y + 0.5))
	if p.face < 0:
		Vista.G.scale(-1, 1)
	Porte.brazos(Vista.G, p, q)
	for _d3 in MArtActors.CROSS:
		var a3 = _d3[0]
		var b3 = _d3[1]
		Vista.G.drawImage(MArtActors.armS, a3 / 2.0 - 100, b3 / 2.0 - 130)
	Vista.G.drawImage(MArtActors.armC, -100, -130)
	if p.whipT > 0:
		# media luna del culatazo
		var k = max(0, 1 - p.whipT / 0.13)
		var r = 54 if p.ram > 0 else 46
		if p.whipDown:
			Vista.G.translate(-30, -22)
			Vista.G.rotate(PI / 2.0)
		var a1 = -1.6 + k * 2.5
		var a0 = a1 - 1.5
		var _f_arc = func(m = null):
			var u = []
			var n = 8
			for i2 in range(n + 1):
				var a4 = a0 + (a1 - a0) * i2 / n
				u.append_array([6 + cos(a4) * (r + m), -32 + sin(a4) * (r + m)])
			for i3 in range(n, -1, -1):
				var a5 = a0 + (a1 - a0) * i3 / n
				var d = r - i3 * 1.8 - m
				u.append_array([6 + cos(a5) * d, -32 + sin(a5) * d])
			return u
		var arc = _f_arc
		MArtPixel.P(Vista.G, MArtPalette.PAL.ink, arc.call(3))
		MArtPixel.P(Vista.G, MArtPalette.PAL.ember[3] if p.whipOpen or p.ram > 0 else MArtPalette.PAL.bone[4], arc.call(0))
	Vista.G.restore()

static func enemy(e = null):
	var t2 = Juego.time
	var stun = e.stun > 0.2
	var tell = (MEnemies.TELLS.has(e.st) or e.st == "tollUp" or e.st == "dropUp" or e.st == "burst") and e.stun <= 0
	var broken = e.broken > 0
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	if e.under and e.st != "burst":
		return
	var _d = Foes.frame(e, t2)
	var key = JS.at(_d, 0)
	var fn = JS.at(_d, 1)
	var opt = JS.at(_d, 2)
	if opt == null:
		opt = {}
	var c = Sprites.dame(key, e.dir, fn, JS.une([JS.dic(opt), {"line": MArtPalette.PAL.crimson[4]}]) if tell else JS.une([JS.dic(opt), {"line": MCampaignOtravida.RASGOS.get(JS.k(e.trait_)).get("col")}]) if e.trait_ else JS.une([JS.dic(opt), {"rim": MArtPalette.PAL.crimson[4]}]) if e.plus and e.phase > 1 else opt)
	var x = e.x * MArtPixel.A + (floori(sin(t2 * 60) + 0.5) if stun else 0)
	var y = e.y * MArtPixel.A
	var top = y - e.h * MArtPixel.A
	if e.aim != null and (e.st == "aim" or e.st == "lassoUp" or JS.eq(e.kind, "cuervo") and e.st == "castUp") and e.stun <= 0:
		Actors.aimLine(e, x, y - 36)
	if e.st == "lasso":
		var a = e.aim
		var r = e.rope if e.rope else 0
		Actors.ropeLine(x, y - 36, Juego.player.x * MArtPixel.A if e.caught else x + cos(a) * r * MArtPixel.A, Juego.player.y * MArtPixel.A - 26 if e.caught else y - 36 + sin(a) * r * MArtPixel.A, t2)
	if e.ball != null:
		var bx = e.ball.get("x", NAN) * MArtPixel.A
		var by = e.ball.get("y", NAN) * MArtPixel.A
		var hx = x + e.dir * 10
		var hy = y - 68 if JS.eq(e.kind, "custodio") else y - 30
		for i in range(1, 12):
			MArtPixel.O(Vista.G, hx + (bx - hx) * i / 12.0, hy + (by - hy) * i / 12.0, 3, MArtPalette.PAL.steel[3] if i % 2 else MArtPalette.PAL.steel[1], 0, MArtPixel.TAU_, 2)
		MArtPixel.D(Vista.G, bx, by, 14, MArtPalette.PAL.ink)
		if JS.eq(e.kind, "custodio"):
			MArtPixel.D(Vista.G, bx, by, 12, MArtPalette.PAL.sand[2])
			MArtPixel.D(Vista.G, bx, by, 7, MArtPalette.PAL.ember[3])
			MArtPixel.D(Vista.G, bx, by, 3, MArtPalette.PAL.ember[4])
		else:
			MArtPixel.D(Vista.G, bx, by, 12, MArtPalette.PAL.steel[1])
			MArtPixel.D(Vista.G, bx - 2, by - 3, 7, MArtPalette.PAL.steel[2])
			MArtPixel.D(Vista.G, bx - 4, by - 5, 2, MArtPalette.PAL.steel[4])
	if JS.eq(e.kind, "horror") and e.st == "slamUp":
		var X = e.tx * MArtPixel.A
		var k = MWorld.clamp(e.t / 0.62, 0, 1)
		for i2 in range(-4, 5):
			MArtPixel.R(Vista.G, X + i2 * 15 - 5, y - 3, 10, 3, "#ffffff" if k > 0.58 else MArtPalette.PAL.crimson[4])
		var top2 = y - 190 + ((k - 0.8) * 5 * 150 if k > 0.8 else 0)
		MArtPixel.limb(Vista.G, MArtPalette.PAL.ink, x + sign(X - x) * 40, y - 90, 26, X, top2, 18)
		MArtPixel.limb(Vista.G, MArtPalette.PAL.violet[0], x + sign(X - x) * 40, y - 90, 20, X, top2, 13)
		MArtPixel.D(Vista.G, X, top2, 16, MArtPalette.PAL.ink)
		MArtPixel.D(Vista.G, X, top2, 13, MArtPalette.PAL.violet[1])
		for i3 in range(-1, 2):
			MArtPixel.L(Vista.G, X + i3 * 8, top2 + 6, X + i3 * 11, top2 + 20, 4, MArtPalette.PAL.bone[2])
	var o = { sq = (0.05 if K.get("heavy") else 0.13) if e.sq > 0 else 0, sink = e.rising / 0.75 * e.h * MArtPixel.A if e.rising > 0 else 0 }
	var flash = e.flash > 0
	Estelas.enemy(e, c)
	if flash:
		for _d2 in MArtActors.CROSS:
			var a2 = _d2[0]
			var b = _d2[1]
			Actors.put(c, x + a2, y + b, JS.une([o, {"flat": MArtPalette.PAL.ink}]))
	Actors.put(c, x, y, JS.une([o, {"flat": MArtPalette.PAL.bone[4] if flash else MArtPalette.PAL.crimson[4] if tell and floori(e.t * 16) % 4 == 0 else null}]))
	Impacto.pose(c, x, y, o, e)
	if JS.eq(e.kind, "brute") and not e.rising > 0 and not broken:
		Actors.furnace(e, x, top, tell, t2)
	if Juego.camp and not K.get("boss") and (K.get("heavy") or e.tag) and not JS.eq(e.kind, "brute") and e.hp < e.maxHp:
		Actors.bar(e, x, top - 22 - (26 if tell else 0))
	if broken:
		Actors.bow(x, top, e.broken)
		return
	if tell:
		var ty = top - (38 if JS.eq(e.kind, "brute") else 42)
		MArtPixel.P(Vista.G, MArtPalette.PAL.ink, [x - 7, ty - 2, x + 7, ty - 2, x + 5, ty + 17, x + 5, ty + 27, x - 5, ty + 27, x - 5, ty + 17])
		MArtPixel.P(Vista.G, MArtPalette.PAL.crimson[4], [x - 4, ty, x + 4, ty, x + 2, ty + 15, x - 2, ty + 15])
		MArtPixel.R(Vista.G, x - 2, ty + 19, 4, 5, MArtPalette.PAL.crimson[4])
	if stun:
		for i4 in 3:
			var a3 = t2 * 6 + i4 * 2.1
			var px = x + cos(a3) * 19
			var py = top - 16 + sin(a3) * 6
			MArtPixel.star(Vista.G, MArtPalette.PAL.ink, px, py, 3, 8, 5, 1)
			MArtPixel.star(Vista.G, MArtPalette.PAL.ember[3], px, py, 2, 5, 5, 1)

static func aimLine(e = null, x = null, y = null):
	# violeta mientras apunta, blanca y gruesa al fijarse
	var ca = cos(e.aim)
	var sa = sin(e.aim)
	var lock = e.t > (e.mv.get("tell", NAN) - 0.14 if e.mv != null else { bandit = 0.42, pistolero = 0.3, hunter = 0.42, cuervo = 0.45 }.get(JS.k(e.kind), 0.5))
	var n = 6 if lock else 4
	var end = Mundo.ray(e.x, e.y - 18, ca, sa, 320).get("d", NAN) * MArtPixel.A
	var d = 44
	while d < end:
		var px = x + ca * d
		var py = y + sa * d
		MArtPixel.L(Vista.G, px, py, px + ca * n, py + sa * n, 4 if lock else 3, MArtPalette.PAL.ink)
		MArtPixel.L(Vista.G, px, py, px + ca * n, py + sa * n, 2 if lock else 1, "#ffffff" if lock else MArtPalette.PAL.violet[4])
		d += 9 if lock else 15

static func furnace(e = null, x = null, top = null, tell = null, t2 = null):
	# humo de las chimeneas y barra de vida
	for i in 4:
		var u = fmod(t2 * 0.9 + i / 4.0, 1)
		MArtPixel.D(Vista.G, x - e.dir * (14 + u * 12) + sin(u * 7 + i) * 4, top - 8 - u * 38, 3 + u * 5 * (1 - u * 0.6), MArtPalette.PAL.earth[3] if e.exposed else MArtPalette.PAL.earth[1])
	var y = top - 32 - (22 if tell else 0)
	MArtPixel.R(Vista.G, x - 31, y - 2, 62, 8, MArtPalette.PAL.ink)
	MArtPixel.R(Vista.G, x - 29, y, 58, 4, MArtPalette.PAL.crimson[0])
	MArtPixel.R(Vista.G, x - 29, y, ceili(float(58 * max(0, e.hp)) / e.maxHp), 4, MArtPalette.PAL.ember[3] if e.exposed else MArtPalette.PAL.bone[2])

static func bar(e = null, x = null, y = null):
	MArtPixel.R(Vista.G, x - 27, y - 2, 54, 8, MArtPalette.PAL.ink)
	MArtPixel.R(Vista.G, x - 25, y, 50, 4, MArtPalette.PAL.crimson[0])
	MArtPixel.R(Vista.G, x - 25, y, ceili(50 * MWorld.clamp(float(e.hp) / e.maxHp, 0, 1)), 4, MArtPalette.PAL.ember[3] if e.tag else MArtPalette.PAL.bone[2])
	if e.tag:
		for s in [-30, 30]:
			MArtPixel.star(Vista.G, MArtPalette.PAL.ember[3], x + s, y + 2, 2, 5, 4, 1)

static func bow(x = null, top = null, left = null):
	# rendido: la calavera cuenta el tiempo y F remata
	var y = top - 24
	var near = abs(Juego.player.x * MArtPixel.A - x) < 92
	MArtPixel.O(Vista.G, x, y, 17, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 5)
	MArtPixel.O(Vista.G, x, y, 17, MArtPalette.PAL.crimson[4], -1.57, -1.57 + MArtPixel.TAU_ * MWorld.clamp(left / MConfig.CFG.exec.time, 0, 1), 3)
	MArtPixel.D(Vista.G, x, y, 12, MArtPalette.PAL.ink)
	if near:
		MArtPixel.R(Vista.G, x - 4, y - 7, 3, 14, "#ffffff")
		MArtPixel.R(Vista.G, x - 4, y - 7, 9, 3, "#ffffff")
		MArtPixel.R(Vista.G, x - 4, y - 1, 7, 3, "#ffffff")
	else:
		MArtPixel.D(Vista.G, x, y - 2, 6, MArtPalette.PAL.bone[3])
		MArtPixel.R(Vista.G, x - 3, y + 3, 7, 4, MArtPalette.PAL.bone[3])
		MArtPixel.R(Vista.G, x - 4, y - 3, 3, 3, MArtPalette.PAL.ink)
		MArtPixel.R(Vista.G, x + 2, y - 3, 3, 3, MArtPalette.PAL.ink)

static func ropeLine(x0 = null, y0 = null, x1 = null, y1 = null, t2 = null):
	var d = JS.hypot(x1 - x0, y1 - y0)
	var n = max(2, int(d / 8.0))
	var px = float(-(y1 - y0)) / (d if d else 1)
	var py = float(x1 - x0) / (d if d else 1)
	var a = x0
	var b = y0
	for _d in [[5, MArtPalette.PAL.ink], [3, MArtPalette.PAL.sand[3]]]:
		var w = _d[0]
		var c = _d[1]
		a = x0
		b = y0
		for i in range(1, n + 1):
			var u = float(i) / n
			var s = sin(u * 9 + t2 * 30) * 4 * (1 - u)
			var nx = x0 + (x1 - x0) * u + px * s
			var ny = y0 + (y1 - y0) * u + py * s
			MArtPixel.L(Vista.G, a, b, nx, ny, w, c)
			a = nx
			b = ny
	MArtPixel.O(Vista.G, x1, y1, 9, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 4)
	MArtPixel.O(Vista.G, x1, y1, 9, MArtPalette.PAL.sand[4], 0, MArtPixel.TAU_, 2)

static func marks(t2 = null):
	# blancos del Ojo Muerto
	if not Ojo.on and not Ojo.firing:
		return
	var _f_cross = func(x = null, y = null, c = null, r = null):
		for _d in [[1, 1], [1, -1]]:
			var a = _d[0]
			var b = _d[1]
			MArtPixel.L(Vista.G, x - a * r, y - b * r, x + a * r, y + b * r, 5, MArtPalette.PAL.ink)
			MArtPixel.L(Vista.G, x - a * r, y - b * r, x + a * r, y + b * r, 2, c)
	var cross = _f_cross
	for i in Ojo.marks.size():
		var m = Ojo.marks[i]
		var s = Ojo.spot(m)
		cross.call(s.get("x", NAN) * MArtPixel.A + (i % 3 - 1) * 5, s.get("y", NAN) * MArtPixel.A + i % 2 * 5, MArtPalette.PAL.crimson[4], 6)
	if Ojo.firing:
		return
	var u = Ojo.under(Juego.mouse())
	if u != null:
		var s2 = Ojo.spot(u)
		MArtPixel.O(Vista.G, s2.get("x", NAN) * MArtPixel.A, s2.get("y", NAN) * MArtPixel.A, 13 + sin(t2 * 14) * 2, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 4)
		MArtPixel.O(Vista.G, s2.get("x", NAN) * MArtPixel.A, s2.get("y", NAN) * MArtPixel.A, 13 + sin(t2 * 14) * 2, MArtPalette.PAL.ember[4] if u.get("head") else MArtPalette.PAL.crimson[4], 0, MArtPixel.TAU_, 2)

static func steed(b = null, x = null, y = null, t2 = null):
	# caballo de la cuadra: ceniza y brida azul. Se salta
	var s = sign(b.get("vx", NAN))
	var _f_q = func(...p: Array):
		for i in range(0, p.size(), 2):
			p[i] = x + p[i] * s * 1.25
			JS.put(p, i + 1, y + 8 + JS.at(p, i + 1) * 1.25)
		return p
	var q = _f_q
	for _d in [[2, MArtPalette.PAL.ink, 4], [0, "#4c5878", 0]]:
		var o = _d[0]
		var c = _d[1]
		var w = _d[2]
		MArtPixel.P(Vista.G, c, q.call(-26, -36 - o, 14, -38 - o, 26, -54 - o, 33, -53 - o, 45 + o, -43, 42 + o, -37, 31, -41, 22, -22, -20, -19 + o, -28 - o, -26))
		for i2 in 4:
			var p2 = JS.num(t2) * 17 + JS.at([0, 1.4, 3.4, 4.8], i2)
			var a = JS.at([-20, -14, 12, 18], i2)
			var k = sin(p2) * 15
			var u = max(0, cos(p2)) * 7
			var _d2 = q.call(a, -22, a + k, -u)
			var x0 = JS.at(_d2, 0)
			var y0 = JS.at(_d2, 1)
			var x1 = JS.at(_d2, 2)
			var y1 = JS.at(_d2, 3)
			MArtPixel.limb(Vista.G, c, x0, y0, 8 + w, x1, y1, 4 + w)
	MArtPixel.P(Vista.G, "#738c98", q.call(-24, -35, 14, -37, 20, -31, -20, -30))
	MArtPixel.P(Vista.G, "#a9b9cc", q.call(12, -38, 24, -55, 21, -40, 10, -31, 2, -36))
	var _d3 = q.call(34, -47)
	var ex = JS.at(_d3, 0)
	var ey = JS.at(_d3, 1)
	MArtPixel.R(Vista.G, ex, ey, 3, 3, "#ffffff")
	for i3 in 3:
		var _d4 = q.call(-34 - i3 * 12, -26 - i3 * 5 + sin(JS.num(t2) * 9 + i3) * 4)
		var a2 = JS.at(_d4, 0)
		var c2 = JS.at(_d4, 1)
		MArtPixel.D(Vista.G, a2, c2, 7 - i3 * 2, "#22304f" if i3 else "#4c5878")

static func special(b = null, x = null, y = null, t2 = null):
	# peligros y proyectiles de la campaña; devuelve false si es una bala corriente
	var E = MArtPalette.PAL.ember
	var S = MArtPalette.PAL.steel
	match b.get("kind"):
		"pillar":
			if b.get("wait", NAN) > 0:
				var k = min(1, b.get("wait", NAN) / 0.6)
				for i in 9:
					MArtPixel.R(Vista.G, x - 26 + i * 6, y - 3, 4, 2, E[3] if i % 2 else E[4])
				for s in [-1, 1]:
					for j in range(0, 150, 14):
						MArtPixel.R(Vista.G, x + s * (10 + k * 22), y - j - 8, 2, 7, E[2])
			else:
				var w = 24 * min(1, b.get("life", NAN) * 8)
				MArtPixel.R(Vista.G, x - w - 4, y - 310, w * 2 + 8, 310, E[1])
				MArtPixel.R(Vista.G, x - w, y - 310, w * 2, 310, E[3])
				MArtPixel.R(Vista.G, x - w * 0.55, y - 310, w * 1.1, 310, "#ffffff")
				MArtPixel.star(Vista.G, E[4], x, y - 3, 14, 34, 11, floori(t2 * 20) % 3)
			return true
		"spike":
			if b.get("wait", NAN) > 0:
				if b.get("wait", NAN) < 0.35:
					for i2 in 4:
						MArtPixel.R(Vista.G, x - 14 + i2 * 8, y - 3 - floori(t2 * 24 + i2) % 3 * 2, 4, 3, MArtPalette.PAL.violet[3])
			else:
				var h = min(1, (0.37 - b.get("life", NAN) + 0.06) * 14, b.get("life", NAN) * 9) * 60
				MArtPixel.P(Vista.G, MArtPalette.PAL.ink, [x - 19, y + 2, x - 11, y - h * 0.7, x - 6, y - 4, x + 2, y - h - 5, x + 10, y - 6, x + 15, y - h * 0.6, x + 20, y + 2])
				MArtPixel.P(Vista.G, MArtPalette.PAL.violet[2], [x - 16, y + 1, x - 11, y - h * 0.62, x - 5, y, x + 2, y - h, x + 9, y, x + 15, y - h * 0.5, x + 17, y + 1])
				MArtPixel.L(Vista.G, x + 2, y - h, x + 5, y - 3, 2, MArtPalette.PAL.violet[4])
			return true
		"dyn":
			var a = t2 * 11 * sign(b.get("vx") if b.get("vx") else 1)
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, MArtPixel.spin([-13, -6, 13, -6, 13, 7, -13, 7], a, x, y))
			MArtPixel.P(Vista.G, E[2] if b.get("mine") else MArtPalette.PAL.crimson[3], MArtPixel.spin([-11, -4, 11, -4, 11, 5, -11, 5], a, x, y))
			JS.v(MArtPixel.L, [Vista.G] + MArtPixel.spin([-11, 0], a, x, y) + MArtPixel.spin([11, 0], a, x, y) + [1, MArtPalette.PAL.crimson[1]])
			JS.v(MArtPixel.star, [Vista.G, E[4]] + MArtPixel.spin([17, -2], a, x, y) + [2, 6 + floori(t2 * 20) % 3 * 2, 6, t2])
			if b.get("fuse", NAN) < 0.4 and floori(t2 * 18) % 2:
				MArtPixel.O(Vista.G, x, y, 17, "#ffffff", 0, MArtPixel.TAU_, 2)
			return true
		"barreno":
			var z = func(...p: Array): return MArtPixel.spin(p, b.get("a"), x, y)
			var hot = b.get("fuse", NAN) < 0.25 if b.get("fuse", NAN) < 0.25 else floori(t2 * 14) % 2
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, z.call(-26, -5, 4, -5, 12, 0, 4, 5, -26, 5))
			MArtPixel.P(Vista.G, S[3], z.call(-24, -3, 3, -3, 9, 0, 3, 3, -24, 3))
			MArtPixel.P(Vista.G, MArtPalette.PAL.crimson[3], z.call(-22, -3, -10, -3, -10, 3, -22, 3))
			JS.v(MArtPixel.star, [Vista.G, "#ffffff" if hot else E[4]] + z.call(-27, 0) + [2, 11 if hot else 7, 6, t2])
			MArtPixel.O(Vista.G, x, y, 10 + b.get("fuse", NAN) * 60, E[4] if hot else E[2], 0, MArtPixel.TAU_, 1)
			return true
		"thrown":
			var k2 = abs(cos(t2 * 16))
			var w2 = 7 * k2 + 1
			MArtPixel.D(Vista.G, x, y, 9, MArtPalette.PAL.ink)
			MArtPixel.P(Vista.G, E[3], [x - w2, y - 7, x + w2, y - 7, x + w2, y + 7, x - w2, y + 7])
			MArtPixel.R(Vista.G, x - 1, y - 5, 2, 10, E[4])
			MArtPixel.star(Vista.G, "#ffffff", x + 4, y - 5, 1, 7 + floori(t2 * 20) % 3 * 2, 4, t2 * 3)
			return true
		"tinta":
			var a2 = atan2(b.get("vy", NAN), b.get("vx", NAN))
			var z2 = func(...p2: Array): return MArtPixel.spin(p2, a2, x, y)
			MArtPixel.P(Vista.G, "#2c2a55", z2.call(9, 0, 3, -7, -20, 0, 3, 7))
			MArtPixel.D(Vista.G, x, y, 7, "#0c0b1e")
			MArtPixel.D(Vista.G, x - 2, y - 2, 3, "#4d4a8c")
			MArtPixel.R(Vista.G, x - 3, y - 4, 2, 2, "#b9b6e8")
			return true
		"navaja":
			var z3 = func(...p3: Array): return MArtPixel.spin(p3, t2 * 22 if b.get("spin") else atan2(b.get("vy", NAN), b.get("vx", NAN)), x, y)
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, z3.call(16, 0, 4, -6, -13, -5, -13, 5, 4, 5))
			MArtPixel.P(Vista.G, E[3] if b.get("mine") else S[4], z3.call(13, 0, 3, -4, -2, -4, -2, 3))
			MArtPixel.P(Vista.G, MArtPalette.PAL.wood[3], z3.call(-3, -3, -11, -3, -11, 3, -3, 3))
			return true
		"martillo":
			var z4 = func(...p4: Array): return MArtPixel.spin(p4, t2 * 13 * sign(b.get("vx") if b.get("vx") else 1), x, y)
			JS.v(MArtPixel.L, [Vista.G] + z4.call(0, -10) + z4.call(0, 24) + [7, MArtPalette.PAL.ink])
			JS.v(MArtPixel.L, [Vista.G] + z4.call(0, -10) + z4.call(0, 23) + [4, MArtPalette.PAL.wood[3]])
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, z4.call(-17, -20, 17, -20, 17, -3, -17, -3))
			MArtPixel.P(Vista.G, S[3], z4.call(-15, -18, 15, -18, 15, -5, -15, -5))
			MArtPixel.P(Vista.G, S[4], z4.call(-15, -18, 15, -18, 15, -15, -15, -15))
			return true
		"brasa":
			MArtPixel.D(Vista.G, x, y, 9, MArtPalette.PAL.ink)
			MArtPixel.D(Vista.G, x, y, 7, MArtPalette.PAL.crimson[3])
			MArtPixel.D(Vista.G, x, y, 4, E[4])
			MArtPixel.star(Vista.G, E[2], x, y, 5, 12, 5, 1, t2 * 6)
			return true
		"sello":
			var z5 = func(...p5: Array): return MArtPixel.spin(p5, t2 * 5, x, y)
			MArtPixel.star(Vista.G, MArtPalette.PAL.ink, x, y, 12, 17, 9, 2, t2 * 2)
			MArtPixel.star(Vista.G, MArtPalette.PAL.crimson[3], x, y, 10, 14, 9, 2, t2 * 2)
			MArtPixel.D(Vista.G, x, y, 8, MArtPalette.PAL.crimson[2])
			JS.v(MArtPixel.L, [Vista.G] + z5.call(-4, -5) + z5.call(0, 5) + [3, MArtPalette.PAL.crimson[4]])
			JS.v(MArtPixel.L, [Vista.G] + z5.call(4, -5) + z5.call(0, 5) + [3, MArtPalette.PAL.crimson[4]])
			return true
		"pick":
			var a3 = t2 * 14 * sign(b.get("vx") if b.get("vx") else 1)
			JS.v(MArtPixel.L, [Vista.G] + MArtPixel.spin([0, -14], a3, x, y) + MArtPixel.spin([0, 15], a3, x, y) + [6, MArtPalette.PAL.ink])
			JS.v(MArtPixel.L, [Vista.G] + MArtPixel.spin([0, -13], a3, x, y) + MArtPixel.spin([0, 14], a3, x, y) + [3, MArtPalette.PAL.wood[4]])
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, MArtPixel.spin([-18, -6, -8, -17, 8, -17, 18, -6, 6, -9, -6, -9], a3, x, y))
			MArtPixel.P(Vista.G, E[3] if b.get("mine") else S[4], MArtPixel.spin([-15, -8, -7, -15, 7, -15, 15, -8, 5, -11, -5, -11], a3, x, y))
			return true
		"acid":
			MArtPixel.D(Vista.G, x, y, 9, MArtPalette.PAL.ink)
			MArtPixel.D(Vista.G, x, y, 7, "#5b6b28")
			MArtPixel.D(Vista.G, x - 1, y - 2, 4, "#c4d66a")
			MArtPixel.D(Vista.G, x - b.get("vx", NAN) * 0.05, y - b.get("vy", NAN) * 0.05, 4, "#7a8f3a")
			return true
		"lead":
			var a4 = atan2(b.get("vy", NAN), b.get("vx", NAN))
			var c = E[3] if b.get("mine") else MArtPalette.PAL.bone[4]
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, MArtPixel.spin([10, 0, 4, -6, -34, 0, 4, 6], a4, x, y))
			MArtPixel.P(Vista.G, E[2] if b.get("mine") else MArtPalette.PAL.crimson[4], MArtPixel.spin([4, -3, -30, 0, 4, 3], a4, x, y))
			MArtPixel.D(Vista.G, x, y, 5, MArtPalette.PAL.ink)
			MArtPixel.D(Vista.G, x, y, 3, c)
			return true
		"contrato":
			var u = sin(t2 * 7 + b.get("x", NAN) * 0.05) * 0.4
			var q = func(...p6: Array): return MArtPixel.spin(p6, u, x, y)
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, q.call(-10, -13, 10, -13, 10, 13, -10, 13))
			MArtPixel.P(Vista.G, E[4] if b.get("mine") else MArtPalette.PAL.bone[4], q.call(-8, -11, 8, -11, 8, 11, -8, 11))
			for i3 in 4:
				JS.v(MArtPixel.L, [Vista.G] + q.call(-5, -7 + i3 * 4) + q.call(5 - i3 % 2 * 3, -7 + i3 * 4) + [1, MArtPalette.PAL.bone[1]])
			JS.v(MArtPixel.D, [Vista.G] + q.call(3, 7) + [4, MArtPalette.PAL.crimson[4]])
			return true
		"coin":
			var k3 = abs(cos(t2 * 12 + b.get("x", NAN) * 0.1))
			MArtPixel.P(Vista.G, MArtPalette.PAL.ink, [x - 7 * k3 - 2, y - 8, x + 7 * k3 + 2, y - 8, x + 7 * k3 + 2, y + 8, x - 7 * k3 - 2, y + 8])
			MArtPixel.P(Vista.G, MArtPalette.PAL.ember[3], [x - 6 * k3 - 1, y - 6, x + 6 * k3 + 1, y - 6, x + 6 * k3 + 1, y + 6, x - 6 * k3 - 1, y + 6])
			MArtPixel.R(Vista.G, x - 1, y - 4, 2, 8, MArtPalette.PAL.ember[4])
			return true
		"holy":
			MArtPixel.star(Vista.G, MArtPalette.PAL.ink, x, y, 9, 15, 6, 1, t2 * 5)
			MArtPixel.star(Vista.G, E[2] if b.get("mine") else E[3], x, y, 6, 12, 6, 1, t2 * 5)
			MArtPixel.D(Vista.G, x, y, 4, "#ffffff")
			return true
	return false

static func shots():
	var f = floori(t * 20) % 3
	for b in Juego.shots:
		var x = b.get("x", NAN) * MArtPixel.A
		var y = b.get("y", NAN) * MArtPixel.A
		if b.get("kind") and Actors.special(b, x, y, t):
			continue
		if b.get("kind") == "caballo":
			Actors.steed(b, x, y, JS.t)
			continue
		if b.get("wave"):
			var s = sign(b.get("vx", NAN))
			for _d in [[3, MArtPalette.PAL.ink], [0, MArtPalette.PAL.sand[2]], [-4, MArtPalette.PAL.sand[4]]]:
				var k = _d[0]
				var c = _d[1]
				MArtPixel.P(Vista.G, c, [
					x - s * (22 + k), y + 10, x - s * 12, y - 6 - k, x - s * 5, y + 1, x + s * 2, y - 20 - k - f * 2, x + s * 7, y - 4, x + s * (13 + k), y - 10 - f,
					x + s * (18 + k), y + 10,
				])
			continue
		var a = atan2(b.get("vy", NAN), b.get("vx", NAN))
		var C = [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[3]] if b.get("mine") else [MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[4]]
		MArtPixel.P(Vista.G, MArtPalette.PAL.ink, MArtPixel.spin([10, 0, 4, -8, -26 - f * 4, 0, 4, 8], a, x, y))
		MArtPixel.D(Vista.G, x, y, 8, MArtPalette.PAL.ink)
		MArtPixel.P(Vista.G, C[0], MArtPixel.spin([4, -5, -21 - f * 4, 0, 4, 5], a, x, y))
		MArtPixel.D(Vista.G, x, y, 6, C[1])
		MArtPixel.D(Vista.G, x, y, 3, "#ffffff")

static func souls():
	# fuegos fatuos: curan al recogerlos
	for s in Juego.souls:
		if s.get("t", NAN) < 2 and floori(s.get("t", NAN) * 10) % 2:
			continue
		var x = s.get("x", NAN) * MArtPixel.A
		var y = s.get("y", NAN) * MArtPixel.A
		var f = floori(t * 12 + s.get("x", NAN)) % 3
		MArtPixel.P(Vista.G, MArtPalette.PAL.ink, [x - 7, y + 1, x - 4, y - 6, x - 1 + f, y - 16, x + 4, y - 7, x + 7, y + 1, x + 3, y + 7, x - 3, y + 7])
		MArtPixel.P(Vista.G, MArtPalette.PAL.ember[3], [x - 5, y + 1, x - 2, y - 5, x + f, y - 12, x + 3, y - 5, x + 5, y + 1, x + 2, y + 5, x - 2, y + 5])
		MArtPixel.D(Vista.G, x, y + 1, 3, MArtPalette.PAL.ember[4])
		MArtPixel.R(Vista.G, x - 2, y, 1, 2, MArtPalette.PAL.ink)
		MArtPixel.R(Vista.G, x + 1, y, 1, 2, MArtPalette.PAL.ink)

static func particles(inside = null):
	for l in FX.lines:
		# trazo de bala que se afila hacia el blanco
		var k = l.get("life", NAN) / l.get("max", NAN)
		var a = atan2(l.get("y1", NAN) - l.get("y0", NAN), l.get("x1", NAN) - l.get("x0", NAN))
		var n = JS.hypot(l.get("x1", NAN) - l.get("x0", NAN), l.get("y1", NAN) - l.get("y0", NAN)) * MArtPixel.A
		var w = (4 if l.get("w", NAN) > 1 else 2) * k + 0.6
		var s = n * (1 - k) * 0.6
		var q = func(...p: Array): return MArtPixel.spin(p, a, l.get("x0", NAN) * MArtPixel.A, l.get("y0", NAN) * MArtPixel.A)
		MArtPixel.P(Vista.G, MArtPalette.PAL.ink, q.call(s, -w - 1, n, -1.4, n, 1.4, s, w + 1))
		MArtPixel.P(Vista.G, l.get("col"), q.call(s, -w, n, -0.6, n, 0.6, s, w))
		var hd = min(n, s + n * 0.55)
		# trazadora: la cabeza corre por delante del rastro
		if n > 60 and k > 0.25:
			MArtPixel.P(Vista.G, MArtPalette.PAL.ember[4], q.call(hd - 26, -0.5, hd, -1.5, hd, 1.5, hd - 26, 0.5))
			MArtPixel.P(Vista.G, "#ffffff", q.call(hd - 8, -1, hd + 3, 0, hd - 8, 1))
	for p2 in FX.parts:
		var x = p2.get("x", NAN) * MArtPixel.A
		var y = p2.get("y", NAN) * MArtPixel.A
		if inside and not inside.call(x, y, 30):
			continue
		if p2.get("casing"):
			var a2 = p2.get("life", NAN) * 22 if p2.get("vy") else 0
			var c = cos(a2) * 4
			var s2 = sin(a2) * 4
			MArtPixel.L(Vista.G, x - c, y - 3 - s2, x + c, y - 3 + s2, 5, MArtPalette.PAL.ink)
			MArtPixel.L(Vista.G, x - c, y - 3 - s2, x + c, y - 3 + s2, 3, MArtPalette.PAL.wood[3] if p2.get("life", NAN) < 1 else MArtPalette.PAL.sand[3])
			MArtPixel.R(Vista.G, x + c, y - 4 + s2, 2, 2, MArtPalette.PAL.ember[4])
			continue
		var s3 = max(1, p2.get("size", NAN) * 1.5 * min(1, float(p2.get("life", NAN)) / p2.get("max", NAN) * 1.8))
		var v2 = JS.hypot(p2.get("vx", NAN), p2.get("vy", NAN))
		if v2 > 90 and s3 > 1.5:
			MArtPixel.L(Vista.G, x, y, x - p2.get("vx", NAN) / v2 * s3 * 2, y - p2.get("vy", NAN) / v2 * s3 * 2, max(1, s3 - 1), p2.get("col"))
		MArtPixel.R(Vista.G, x - s3 / 2.0, y - s3 / 2.0, s3, s3, p2.get("col"))

