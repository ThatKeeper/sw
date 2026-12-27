class_name VFX
extends RefCounted
## Lenguaje de cómic: destellos, impactos, tinta, líneas de velocidad y onomatopeyas.
## Solo recibe avisos del juego (VFX.algo(...)) y dibuja. Nunca modifica reglas, daño ni tiempos.
## Intensidad por niveles: impacto normal < crítico < ejecución / explosión.
# «VFX» en js/art/comic.js

static var list = []
static var focus = null
static var wordCd = 0
static var calm = false
static var tilts
static var vocabulary
static var cone


static func _arranca():
	tilts = [-0.18, -0.12, -0.07]
	vocabulary = [
		["¡CRAC!", false], ["¡TOC!", false], ["¡BANG!", false], ["¡BUUM!", true], ["¡CLANG!", true], ["¡BROOM!", true], ["¡KRAKOOM!", true],
		["¡TOLÓN!", true],
	]


static func clear():
	VFX.list = []
	VFX.focus = null
	Luz.flashes = []
	Scenery.clean()
	for m in [Luces, Composicion, Motas, Impactos, Tiron, Estelas, Destrozos, Ambiente, Clima, Entorno, Impacto, Anomalias]:
		m.clear()

static func add(life = null, draw2 = null, o = null):
	if o == null:
		o = {}
	if list.size() > 90:
		list.pop_front()
	list.append(JS.une([{"t": 0, "life": life, "draw": draw2}, o]))

static func update(dt = null):
	VFX.wordCd -= dt
	for f in list:
		f.t = f.get("t") + dt
	VFX.list = list.filter(func(f2 = null): return f2.get("t", NAN) < f2.get("life", NAN))
	var _si = focus != null
	if _si:
		focus.t = focus.get("t") + dt
		_si = focus.get("t") > focus.get("life", NAN)
	if _si:
		VFX.focus = null
	Luz.update(dt)

static func draw(g = null, back = null):
	for f in list:
		if (not not f.get("back")) == back:
			JS.v(f.draw, [g, f.get("t", NAN) / f.get("life", NAN), f])


# Estallido en tres tintas: contorno negro, color y núcleo. Cambia de dibujo cada fotograma de animación.
static func burst(x = null, y = null, r = null, cols = null, life = 0.12, n = 8, sx = 1):
	x = [x]
	y = [y]
	if life == null:
		life = 0.12
	if n == null:
		n = 8
	if sx == null:
		sx = 1
	var s = MArtPixel.vr.call() * 99
	var rot = MArtPixel.vrnd(0, 1)
	x[0] = x[0] * MArtPixel.A
	y[0] = y[0] * MArtPixel.A
	var _f = func(g = null, k = null, _x2 = null):
		var f = floori(k * 3)
		var q = r * JS.at([0.75, 1, 0.8], f)
		MArtPixel.star(g, MArtPalette.PAL.ink, x[0], y[0], q * 0.5 + 3, q + 5, n, s + f, rot, sx)
		if f < 2:
			MArtPixel.star(g, cols[0], x[0], y[0], q * 0.45, q, n, s + f, rot, sx)
			MArtPixel.star(g, cols[1], x[0], y[0], q * 0.25, q * 0.6, n, s + f, rot, sx)
		else:
			MArtPixel.star(g, cols[0], x[0], y[0], q * 0.2, q * 0.6, n, s + f, rot, sx)
	VFX.add(life, _f)


# Trazos afilados que salen despedidos
static func streaks(x = null, y = null, a = null, spread = null, n = null, len_ = null, col = null, life = 0.14, ink2 = true):
	x = [x]
	y = [y]
	if life == null:
		life = 0.14
	if ink2 == null:
		ink2 = true
	var ls = []
	for i in range(ceili(n)):
		ls.append([a + MArtPixel.vrnd(-spread, spread), MArtPixel.vrnd(0.5, 1) * len_, MArtPixel.vrnd(2, 5)])
	x[0] = x[0] * MArtPixel.A
	y[0] = y[0] * MArtPixel.A
	var _f = func(g = null, k = null, _x2 = null):
		for _d in ls:
			var q = _d[0]
			var l = _d[1]
			var w = _d[2]
			var c = cos(q)
			var s = sin(q)
			var d0 = l * k * 1.1 + 4
			var d1 = l * (0.45 + k * 0.9) + 6
			var u = w * (1 - k)
			for _d2 in [[u + 3, MArtPalette.PAL.ink], [u, col]] if ink2 else [[u, col]]:
				var m = _d2[0]
				var cc = _d2[1]
				MArtPixel.P(g, cc, [x[0] + c * d0 - s * m / 2.0, y[0] + s * d0 + c * m / 2.0, x[0] + c * d1, y[0] + s * d1, x[0] + c * d0 + s * m / 2.0, y[0] + s * d0 - c * m / 2.0])
	VFX.add(life, _f)


# Gotas de tinta con caída
static func ink(x = null, y = null, dir = null, n = null, col = null, pow_ = 1):
	x = [x]
	y = [y]
	if pow_ == null:
		pow_ = 1
	var ds = []
	for i in n:
		ds.append([dir * MArtPixel.vrnd(20, 230) * pow_ + MArtPixel.vrnd(-50, 50), MArtPixel.vrnd(-190, 40) * pow_, MArtPixel.vrnd(1.5, 5) * min(1.5, pow_)])
	x[0] = x[0] * MArtPixel.A
	y[0] = y[0] * MArtPixel.A
	var _f = func(g = null, k = null, f = null):
		for _d in ds:
			var vx = _d[0]
			var vy = _d[1]
			var r = _d[2]
			var t = f.get("t")
			var px = x[0] + vx * t
			var py = y[0] + vy * t + 520 * t * t
			var q = r * (1 - k * 0.6)
			var _t = JS.hypot(vx, vy + 1040 * t)
			var sp = _t if _t else 1
			MArtPixel.L(g, px, py, px - vx / sp * q * 2.2, py - (vy + 1040 * t) / sp * q * 2.2, max(1, q), col)
			MArtPixel.D(g, px, py, q, col)
	VFX.add(0.42, _f)

static func puff(x = null, y = null, n = null, dir = 0, cols = null):
	x = [x]
	y = [y]
	if dir == null:
		dir = 0
	if cols == null:
		cols = [MArtPalette.PAL.sand[2], MArtPalette.PAL.earth[4]]
	var ds = []
	for i in n:
		ds.append([dir * MArtPixel.vrnd(20, 90) + MArtPixel.vrnd(-34, 34), MArtPixel.vrnd(-34, -4), MArtPixel.vrnd(3, 7), MArtPixel.vpick(cols)])
	x[0] = x[0] * MArtPixel.A
	y[0] = y[0] * MArtPixel.A
	var _f = func(g = null, k = null, f = null):
		for _d in ds:
			var vx = _d[0]
			var vy = _d[1]
			var r = _d[2]
			var c = _d[3]
			var q = r * (0.6 + k * 1.6 if k < 0.25 else 1.15 - k)
			var px = x[0] + vx * f.get("t", NAN) * 2
			var py = y[0] + vy * f.get("t", NAN) * 2
			if q > 1:
				MArtPixel.D(g, px, py, q + 1, MArtPalette.PAL.earth[1])
				MArtPixel.D(g, px, py - 1, q, c)
	VFX.add(0.36, _f)

static func lettering(txt = null, big = null, tilt = null):
	return Rotulos.dame(txt, 38 if big else 28, MArtPalette.PAL.ember[4], { th = 3, tilt = tilt, low = MArtPalette.PAL.ember[2] })

static func word(txt = null, x = null, y = null, big = false):
	if big == null:
		big = false
	# una sola cada cierto tiempo: énfasis, no ruido
	if not MArtPalette.ART.words or wordCd > 0:
		return
	VFX.wordCd = 0.35 if big else 0.7
	var c = VFX.lettering(txt, big, MArtPixel.vpick(tilts))
	var dx = MArtPixel.vrnd(-10, 10)
	var _f = func(g = null, k = null, _x2 = null):
		var s = 1.25 if k < 0.1 else 1
		var w = c.width * s
		var h = c.height * s
		if k > 0.8 and floori(k * 40) % 2:
			return
		g.drawImage(c, floori(x * MArtPixel.A - w / 2.0 + dx + 0.5), floori(y * MArtPixel.A - h - 20 - min(1, k * 5) * 12 + 0.5), w, h)
	VFX.add(0.48 if big else 0.4, _f)

static func concentrate(x = null, y = null, life = null, col = null):
	if col == null:
		col = MArtPalette.PAL.ink
	if MArtPalette.ART.focusLines and not calm:
		VFX.focus = {"x": x * MArtPixel.A, "y": y * MArtPixel.A, "t": 0, "life": life, "col": col, "seed": MArtPixel.vr.call() * 99}


# Cuñas desde el borde; el centro queda siempre despejado. Cambian 24 veces por segundo: se pintan en memoria, de una vez y solo lo que
# cae en pantalla, y entre cambio y cambio se mueve el dibujo hecho. A rectángulos sueltos eran más de diez mil por fotograma
static func drawFocus(g = null, cam = null, w = null, h = null):
	var f = focus
	if not f != null:
		return
	var M = 48
	var W = w + M * 2
	var H = h + M * 2
	var X = floori(f.get("x", NAN) - cam.get("x", NAN) + 0.5)
	var Y = floori(f.get("y", NAN) - cam.get("y", NAN) + 0.5)
	var n = floori(f.get("t", NAN) * 24)
	if X < -60 or Y < -60 or X > w + 60 or Y > h + 60:
		return
	var c = cone
	if not c != null or c.get("W") != W or c.get("H") != H:
		var _d = MArtPixel.mkCanvas(W, H)
		var cv = _d[0]
		var q = _d[1]
		var im = q.createImageData(W, H)
		VFX.cone = { W = W, H = H, cv = cv, q = q, im = im, px = JS.i32a(JS.g(im.data, "buffer")) }
		c = cone
	if not JS.eq(c.get("f"), f) or c.get("n") != n or abs(X - c.get("X", NAN)) > M or abs(Y - c.get("Y", NAN)) > M:
		c.f = f
		c.n = n
		c.X = X
		c.Y = Y
		VFX.cones(c, f, X + M, Y + M, w, h, n)
	g.drawImage(c.get("cv"), X - c.get("X", NAN) - M, Y - c.get("Y", NAN) - M)

static func cones(c = null, f = null, x = null, y = null, w = null, h = null, n = null):
	var W: int = c.W
	var H: int = c.H
	var m: float = JS.hypot(w, h) + 100
	var s = MArtPixel.seeded(f.seed * 100 + n)
	var g: Lienzo = c.q
	g.clearRect(0, 0, W, H)
	for i in 44:
		var a: float = i / 44.0 * TAU + s.call() * 0.12
		var d: float = h * (0.4 + s.call() * 0.22)
		var q: float = 0.008 + s.call() * 0.02
		MArtPixel.P(g, f.col, [x + cos(a) * d, y + sin(a) * d, x + cos(a - q) * m, y + sin(a - q) * m, x + cos(a + q) * m, y + sin(a + q) * m])


# --- Avisos del juego ---
static func shot(p = null, a = null, end = null, fine = null):
	var W = MConfig.WEAPON.get(p.gun.kind) if MConfig.WEAPON.get(p.gun.kind) != null else MConfig.WEAPON.revolver
	var lk = 0 if p.gun.kind == "revolver" else W.get("reach", NAN) - 33
	var big = 1.5 if W.get("shake", NAN) > 4.5 else 1
	var q = 25 + lk + (3 if fine else 0)
	var x = (p.sx + cos(a) * q) * MArtPixel.A
	var y = (p.sy + sin(a) * q - 1) * MArtPixel.A
	var s = MArtPixel.vr.call() * 99
	var r = (30 if fine else 21) * big
	var _f = func(g = null, k = null, _x2 = null):
		var f = floori(k * 2)
		var cone2 = func(l = null, w = null): return MArtPixel.spin([0, -w, l, 0, 0, w, -6, 0], a, x, y)
		if not f:
			MArtPixel.star(g, MArtPalette.PAL.ink, x, y, r * 0.5 + 3, r + 4, 9, s)
			MArtPixel.P(g, MArtPalette.PAL.ink, cone2.call(r * 2.5 + 7, r * 0.42 + 3))
			MArtPixel.star(g, MArtPalette.PAL.ember[2], x, y, r * 0.45, r, 9, s)
			MArtPixel.P(g, MArtPalette.PAL.ember[3], cone2.call(r * 2.5, r * 0.42))
			MArtPixel.star(g, MArtPalette.PAL.ember[4], x, y, r * 0.25, r * 0.6, 7, s)
			MArtPixel.P(g, MArtPalette.PAL.ember[4], cone2.call(r * 1.7, r * 0.2))
		else:
			MArtPixel.star(g, MArtPalette.PAL.ink, x, y, r * 0.35, r * 0.75, 7, s + 1)
			MArtPixel.star(g, MArtPalette.PAL.ember[3], x, y, r * 0.22, r * 0.55, 7, s + 1)
	VFX.add(0.075, _f)
	VFX.puff(p.sx + cos(a) * (28 + lk), p.sy + sin(a) * (28 + lk), 6 if big > 1 else 2, cos(a) * 0.5, [MArtPalette.PAL.bone[1], MArtPalette.PAL.bone[0]])
	Luz.flash(p.sx + cos(a) * 26, p.sy + sin(a) * 26, 224 if fine else 176)
	if fine:
		VFX.streaks(p.sx + cos(a) * 26, p.sy + sin(a) * 26, a, 0.5, 5, 60, MArtPalette.PAL.ember[3])
	Tiron.kick(a, p.gun.kind, 1.3 if fine else 1)
	if end.get("tile") != null:
		VFX.burst(end.get("x"), end.get("y"), 9, [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]], 0.07, 6)
		Impactos.hit(end.get("x"), end.get("y"), a, end.get("tile"), big)
	Luces.spark(p.sx + cos(a) * 14, p.sy + sin(a) * 14, 460 if fine or big > 1 else 360, MArtPalette.PAL.ember[3], 0.42, 0.09, 0.4, Luces.cono(a, 0.62 if big > 1 else 0.4))

static func hurt(e = null, n = null, o = null, clean = null, head = null):
	var x = o.get("x", e.x)
	var y = o.get("y") if o.get("y") != null else e.y - e.h / 2.0
	var d = o.get("dir") if o.get("dir") else 1
	e.sq = 0.1
	Impacto.da(e, n, o, clean, head)
	if not clean:
		VFX.burst(x, y, 15, [MArtPalette.PAL.bone[4], "#ffffff"], 0.1, 6)
		VFX.streaks(x, y, PI if d > 0 else 0, 1, 6, 46, MArtPalette.PAL.ember[3], 0.16)
		return
	if JS.eq(e.kind, "dummy"):
		VFX.burst(x, y, 13, [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]], 0.1, 7)
		return
	if head:
		VFX.burst(x, y, 27, [MArtPalette.PAL.crimson[4], MArtPalette.PAL.ember[4]], 0.15, 10)
		VFX.streaks(x, y, 0 if d > 0 else PI, 0.7, 7, 70, MArtPalette.PAL.crimson[4], 0.18)
		VFX.ink(x, y, d, 9, MArtPalette.PAL.ink, 1.2)
	else:
		VFX.burst(x, y, 24 if o.get("melee") else 21 if e.exposed else 15, [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[4]] if e.exposed else [MArtPalette.PAL.crimson[3], MArtPalette.PAL.bone[4]], 0.11, 8)
		VFX.ink(x, y, d, 8 if o.get("melee") else 5, MArtPalette.PAL.ink if MArtPixel.vr.call() < 0.6 else MArtPalette.PAL.crimson[1], 0.9)
	if o.get("melee"):
		VFX.streaks(x, y, 0 if d > 0 else PI, 0.5, 5, 54, MArtPalette.PAL.bone[4])
	Scenery.splat(x * MArtPixel.A + d * 14, y * MArtPixel.A + 4, 15 if head else 8, MArtPalette.PAL.ink if MArtPixel.vr.call() < 0.5 else MArtPalette.PAL.crimson[0])

static func kill(e = null, o = null):
	var x = e.x
	var y = e.y - e.h / 2.0
	var d = o.get("dir") if o.get("dir") else 1
	var big = not not MEnemies.KINDS.get(JS.k(e.kind)).get("heavy")
	var _t = e.lastHead if e.lastHead else o.get("melee")
	var _t2 = _t if _t else o.get("fine")
	var exec = _t2 if _t2 else big
	if JS.eq(e.kind, "dummy"):
		VFX.burst(x, y, 24, [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]], 0.14, 9)
		VFX.puff(x, y, 7)
		return
	# El cuerpo se parte: primero silueta, luego dos mitades que se vuelven tinta
	var F = Foes.frame(e, Juego.time)
	var spr = Sprites.dame(JS.at(F, 0), e.dir, JS.at(F, 1), JS.at(F, 2))
	var cut = -e.h * MArtPixel.A + 16 if e.lastHead and not MEnemies.KINDS.get(JS.k(e.kind)).get("big") else -e.h * MArtPixel.A * 0.5
	var X = x * MArtPixel.A
	var Y = e.y * MArtPixel.A
	var up = MArtPixel.vrnd(120, 210)
	var inkS = Sprites.flat(spr, MArtPalette.PAL.ink)
	var hot = Sprites.flat(spr, MArtPalette.PAL.crimson[4] if exec else MArtPalette.PAL.bone[4])
	var _f = func(g = null, k = null, f = null):
		var OX = spr.get("ox")
		var OY = spr.get("oy")
		var w = spr.get("width")
		if f.get("t", NAN) < (0.09 if exec else 0.05):
			g.drawImage(inkS, X - JS.num(OX) + 2, Y - JS.num(OY) + 2)
			g.drawImage(hot, X - JS.num(OX), Y - JS.num(OY))
			return
		# la mitad inferior se hunde, la superior vuela
		var t = f.get("t", NAN) - 0.05
		var img = spr if k < 0.45 else inkS
		var c = JS.mas(OY, cut)
		var lose = floori(k * 5) * 3
		var ox = X - JS.num(OX) + d * 150 * t
		var oy = Y - JS.num(OY) - up * t + 620 * t * t
		if k < 0.8 or floori(k * 30) % 2:
			g.drawImage(img, 0, 0, w, c, ox, oy, w, c)
			g.drawImage(img, 0, c, w, JS.num(OY) - JS.num(c) - lose + 2, X - JS.num(OX) - d * 20 * t, Y + cut + lose, w, JS.num(OY) - JS.num(c) - lose + 2)
	VFX.add(0.6 if exec else 0.42, _f)
	Impacto.mata(e, o, exec, spr)
	VFX.ink(x, y, d, 34 if big else 20 if exec else 11, MArtPalette.PAL.ink, 1.8 if big else 1.45 if exec else 1)
	VFX.ink(x, y, d, 16 if big else 7, MArtPalette.PAL.crimson[2], 1.2)
	VFX.burst(x, y, 62 if big else 40 if exec else 25, [MArtPalette.PAL.crimson[3], MArtPalette.PAL.ember[3]] if exec else [MArtPalette.PAL.crimson[2], MArtPalette.PAL.bone[3]], 0.16, 12)
	Scenery.splat(x * MArtPixel.A, e.y * MArtPixel.A - 5, 40 if big else 22, MArtPalette.PAL.ink)
	Scenery.splat((x + d * 14) * MArtPixel.A, y * MArtPixel.A, 34 if big else 17, MArtPalette.PAL.crimson[0])
	if exec:
		VFX.streaks(x, y, 0 if d > 0 else PI, 0.9, 11, 120, MArtPalette.PAL.ember[3], 0.22)
		VFX.concentrate(x, y, 0.3 if big else 0.15)
		Perfiles.pulse(1 if big else 0.35)
		VFX.word("¡KRAKOOM!" if big else "¡CRAC!" if e.lastHead else "¡TOC!" if o.get("melee") else "¡BANG!", x, e.y - e.h, big)
		Luz.flash(x, y, 256 if big else 160, 0.14)

static func explosion(x = null, y = null, r = null):
	var s = MArtPixel.vr.call() * 99
	var X = x * MArtPixel.A
	var Y = y * MArtPixel.A
	var q = r * MArtPixel.A
	Luz.flash(x, y, 256, 0.32)
	Impactos.explosion(x, y, r)
	Entorno.temblor(x, y, r, 1)
	Impacto.marco("claro", x, y)
	Impacto.golpe(0.9)
	var _f = func(g = null, k = null, _x2 = null):
		var f = floori(k * 6)
		if f < 1:
			MArtPixel.star(g, MArtPalette.PAL.ink, X, Y, q * 0.6, q * 1.05, 14, s)
			MArtPixel.star(g, "#ffffff", X, Y, q * 0.5, q * 0.92, 14, s)
		elif f < 3:
			MArtPixel.star(g, MArtPalette.PAL.ink, X, Y, q * 0.62, q * 1.15, 15, s + f)
			MArtPixel.star(g, MArtPalette.PAL.ember[1], X, Y, q * 0.55, q * 1.02, 15, s + f)
			MArtPixel.star(g, MArtPalette.PAL.ember[2], X, Y, q * 0.42, q * 0.78, 12, s + f)
			MArtPixel.star(g, MArtPalette.PAL.ember[4], X, Y, q * 0.2, q * 0.45, 9, s + f)
		else:
			for i in 11:
				var a = i * 2.4 + s
				var d = q * (0.25 + i % 4 * 0.17 + k * 0.25)
				var w = q * 0.24 * (1.25 - k)
				var px = X + cos(a) * d
				var py = Y + sin(a) * d - k * 26
				if w > 2:
					MArtPixel.D(g, px, py, w + 2, MArtPalette.PAL.ink)
					MArtPixel.D(g, px + 2, py - 2, w - 2, MArtPalette.PAL.ember[1] if f < 4 and i % 3 == 0 else MArtPalette.PAL.earth[2])
					MArtPixel.O(g, px + 2, py - 2, w - 4, MArtPalette.PAL.earth[4], 4.2, 5.8)
	VFX.add(0.38, _f)
	VFX.streaks(x, y, 0, PI, 16, 170, MArtPalette.PAL.ember[3], 0.24)
	VFX.ink(x, y, 0, 18, MArtPalette.PAL.ink, 1.9)
	VFX.puff(x, y + 6, 9, 0)
	VFX.word("¡BUUM!", x, y - 24, true)
	VFX.concentrate(x, y, 0.16)
	Scenery.splat(X, Y + 12, 46, MArtPalette.PAL.ink)

static func parry(p = null, b = null):
	Impacto.marco("hueso", b.get("x"), b.get("y"), { force = Impacto.reposo < 0.6 })
	Ambiente.gust(b.get("x"), b.get("y"), 70, 0.5)
	VFX.burst(b.get("x"), b.get("y"), 40, [MArtPalette.PAL.ember[3], "#ffffff"], 0.17, 10)
	VFX.streaks(b.get("x"), b.get("y"), p.aim, 0.35, 8, 130, MArtPalette.PAL.ember[3], 0.2)
	VFX.concentrate(b.get("x"), b.get("y"), 0.14)
	VFX.word("¡CLANG!", b.get("x"), b.get("y", NAN) - 14, true)
	Luz.flash(b.get("x"), b.get("y"), 208, 0.14)
	Motas.fan(1, 14, b.get("x"), b.get("y"), p.aim, 0.6, 420, 0.45, [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]], 2.2)
	Composicion.shock(b.get("x"), b.get("y"), 0.6)
	Perfiles.pulse(0.5)

static func playerHurt(p = null, dir = null):
	VFX.burst(p.x, p.y - 14, 28, [MArtPalette.PAL.crimson[4], MArtPalette.PAL.bone[4]], 0.14, 9)
	VFX.ink(p.x, p.y - 14, dir, 9, MArtPalette.PAL.crimson[2], 1.1)
	VFX.streaks(p.x, p.y - 14, 0 if dir > 0 else PI, 0.6, 6, 60, MArtPalette.PAL.crimson[4])
	Perfiles.pulse(0.6)
	Luces.spark(p.x, p.y - 14, 170, MArtPalette.PAL.crimson[4], 1, 0.2)

static func dash(p = null):
	var a = atan2(p.vy, p.vx) + PI
	VFX.streaks(p.x, p.y - 13, a, 0.28, 8, 110, MArtPalette.PAL.bone[3], 0.2, false)
	VFX.puff(p.x, p.y, 5, -sign(p.vx))
	Ambiente.gust(p.x, p.y, 60, 0.4)
	Motas.blow(p.x, p.y - 10, 40, 90)

static func jump(p = null, air = null):
	if air:
		var x = p.x * MArtPixel.A
		var y = p.y * MArtPixel.A
		var _f = func(g = null, k = null, _x2 = null):
			var r = 9 + k * 22
			for i in 12:
				var a = i / 12.0 * MArtPixel.TAU_
				MArtPixel.L(g, x + cos(a) * r, y + sin(a) * r * 0.3, x + cos(a) * (r + 7), y + sin(a) * (r + 7) * 0.3, 2, MArtPalette.PAL.bone[3])
		VFX.add(0.2, _f)
	else:
		VFX.puff(p.x, p.y, 3)

static func land(p = null, v = 260):
	if v == null:
		v = 260
	VFX.puff(p.x - 5, p.y, 3, -1)
	VFX.puff(p.x + 5, p.y, 3, 1)
	Entorno.aterriza(p.x, p.y, v)

static func slam(e = null):
	VFX.burst(e.get("x") + e.get("dir") * 18, e.get("y") - 3, 46, [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]], 0.16, 12, 1.5)
	VFX.puff(e.get("x") + e.get("dir") * 16, e.get("y"), 10)
	VFX.streaks(e.get("x") + e.get("dir") * 18, e.get("y") - 2, -PI / 2.0, 1.2, 9, 90, MArtPalette.PAL.sand[3], 0.2)
	VFX.word("¡BROOM!", e.get("x") + e.get("dir") * 18, e.get("y") - 52, true)
	Scenery.splat((e.get("x") + e.get("dir") * 18) * MArtPixel.A, e.get("y") * MArtPixel.A + 6, 24, MArtPalette.PAL.ink)
	Luz.flash(e.get("x") + e.get("dir") * 18, e.get("y"), 176, 0.12)
	VFX.tremor(e.get("x") + e.get("dir") * 18, e.get("y"), 44, 0.8)


# Lo que un pisotón le hace al lugar: tierra que salta, matojos que se doblan y cacharros que se rompen
static func tremor(x = null, y = null, r = null, k = null):
	Entorno.temblor(x, y, r, k)
	var K = Decor.biome.get("rock") if Decor.biome != null else MArtPalette.PAL.earth
	Destrozos.blast(x, y - 6, r * 0.8)
	Ambiente.gust(x, y, r * 2, 0.6 + k * 0.4)
	Composicion.gust(x, y, r * 1.6)
	Composicion.shock(x, y - 4, 0.35 + k * 0.4)
	Motas.fan(0, 10, x, y - 3, -PI / 2.0, 1.1, 240, 0.9, [K[2], K[3], K[4]], 2.6)


# Plomada: el suelo se abre en abanico bajo las botas
static func quake(x = null, y = null, r = null, k = null):
	var X = x * MArtPixel.A
	var Y = y * MArtPixel.A
	var q = r * MArtPixel.A
	var s = MArtPixel.vr.call() * 99
	Luz.flash(x, y - 6, 176 + k * 60, 0.16)
	VFX.tremor(x, y, r, k)
	VFX.burst(x, y - 3, 26 + k * 20, [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[4]], 0.15, 12, 1.6)
	var _f = func(g = null, u = null, _x2 = null):
		var w = q * (0.45 + u * 0.75)
		var h = 10 * (1 - u) + 2
		for _d in [[4, MArtPalette.PAL.ink], [0, MArtPalette.PAL.ember[3] if u < 0.4 else MArtPalette.PAL.sand[3]]]:
			var m = _d[0]
			var c = _d[1]
			for d in [-1, 1]:
				for i in 4:
					var a = X + d * w * (0.35 + i * 0.22)
					var t = h * (2.6 - i * 0.5) * (1 + 0.3 * sin(s + i * 5)) + m
					MArtPixel.P(g, c, [a - 7 - m, Y + 2, a + d * 10, Y - t, a + 7 + m, Y + 2])
	VFX.add(0.3, _f)
	for d2 in [-1, 1]:
		VFX.puff(x + d2 * r * 0.4, y, 4 + floori(k * 4 + 0.5), d2 * 1.6)
	VFX.streaks(x, y - 2, -PI / 2.0, 1.1, 8, 60 + k * 70, MArtPalette.PAL.ember[3], 0.22)
	Scenery.splat(X, Y + 6, 20 + k * 18, MArtPalette.PAL.ink)
	if k > 0.45:
		VFX.word("¡BROOM!", x, y - 40, true)
		VFX.concentrate(x, y - 8, 0.12)
		Impacto.marco("negro", x, y - 8)
		Impacto.golpe(0.8)

static func bell(b = null, strong = null):
	var x = b.get("x", NAN) * MArtPixel.A
	var y = b.get("y", NAN) * MArtPixel.A
	var _f = func(g = null, k = null, _x2 = null):
		for i in 3:
			var r = (520 if strong else 90) * k - i * 26
			if r > 20:
				MArtPixel.O(g, x, y, r, MArtPalette.PAL.violet[3] if i else MArtPalette.PAL.bone[4], 0, MArtPixel.TAU_, 3 - i if strong else 2)
	VFX.add(0.6 if strong else 0.4, _f, { back = true })
	VFX.word("¡TOLÓN!", b.get("x"), b.get("y", NAN) - 26, strong)


# --- Campaña ---
static func muzzle(e = null, a = null, h = null, k = 1):
	if k == null:
		k = 1
	var x = e.x + cos(a) * 20
	var y = e.y - h + sin(a) * 20
	VFX.burst(x, y, 16 * k, [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[4]], 0.08, 7)
	VFX.puff(x, y, 2, cos(a) * 0.5, [MArtPalette.PAL.bone[1], MArtPalette.PAL.bone[0]])
	Luz.flash(x, y, 128)

static func alert(e = null):
	var X = func(): return e.x * MArtPixel.A
	var Y = func(): return (e.y - e.h) * MArtPixel.A - 22
	var _f = func(g = null, k = null, _x = null):
		if e.dead:
			return
		var x2 = X.call()
		var y = Y.call() - min(1, k * 6) * 10
		MArtPixel.P(g, MArtPalette.PAL.ink, [x2 - 6, y - 15, x2 + 7, y - 15, x2 + 4, y + 2, x2 - 3, y + 2])
		MArtPixel.P(g, MArtPalette.PAL.ember[3], [x2 - 3, y - 13, x2 + 4, y - 13, x2 + 2, y, x2 - 1, y])
		MArtPixel.R(g, x2 - 4, y + 3, 9, 8, MArtPalette.PAL.ink)
		MArtPixel.R(g, x2 - 2, y + 4, 5, 5, MArtPalette.PAL.ember[3])
	VFX.add(0.55, _f)

static func vanish(e = null):
	var x = e.get("x")
	var y = e.get("y") - e.get("h") / 2.0
	Anomalias.evento("hueco", x, y, 1.1, 0.7)
	VFX.burst(x, y, 30, [MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[4]], 0.16, 9)
	VFX.ink(x, y, 0, 10, MArtPalette.PAL.violet[1], 0.9)
	VFX.puff(x, e.get("y"), 5, 0, [MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[1]])

static func ringOut(x = null, y = null, r = null, col = null):
	var X = x * MArtPixel.A
	var Y = y * MArtPixel.A
	var _f = func(g = null, k = null, _x2 = null):
		var q = r * MArtPixel.A * (1 - pow(1 - k, 2))
		for _d in [[0, MArtPalette.PAL.ink, 6], [0, col, 3], [-9, col, 1]]:
			var d = _d[0]
			var c = _d[1]
			var w = _d[2]
			if q + d > 4:
				MArtPixel.O(g, X, Y, q + d, c, 0, MArtPixel.TAU_, max(1, floori(w * (1 - k * 0.7) + 0.5)))
	VFX.add(0.45, _f, { back = true })

static func ghost(e = null):
	var F = Foes.frame(e, Juego.time)
	var c = Sprites.flat(Sprites.dame(JS.at(F, 0), e.dir, JS.at(F, 1), JS.at(F, 2)), MArtPalette.PAL.violet[2])
	var x = floori(e.x * MArtPixel.A + 0.5) - JS.g(c, "ox")
	var y = floori(e.y * MArtPixel.A + 0.5) - JS.g(c, "oy")
	var _f = func(g = null, k = null, _x2 = null):
		g.globalAlpha = 0.6 * (1 - k)
		g.drawImage(c, x, y)
		g.globalAlpha = 1
	VFX.add(0.28, _f, { back = true })

static func slamAt(x = null, y = null):
	VFX.slam({ x = x, y = y, dir = 0 })

static func gun(p = null, ev = null, d = null):
	# cada paso de la recarga tiene su propio trazo junto al arma
	var h = p.hand
	if not h != null:
		return
	var x = h.get("x")
	var y = h.get("y")
	if ev == "latch":
		VFX.streaks(x, y, -PI / 2.0, 0.6, 3, 16, MArtPalette.PAL.bone[4], 0.1, false)
	elif ev == "open":
		var X = x * MArtPixel.A
		var Y = y * MArtPixel.A
		var f = p.face
		VFX.add(0.13, func(g = null, k = null, _x2 = null): return MArtPixel.O(g, X, Y, 20 + k * 4, MArtPalette.PAL.bone[4], 0.2 + k if f > 0 else 1.6, 1.7 if f > 0 else 2.9 - k, 2))
	elif ev == "eject" and JS.t(d):
		VFX.streaks(x, y, PI / 2.0, 0.8, JS.mas(4, d), 34, MArtPalette.PAL.ember[3], 0.14)
	elif ev == "lever":
		var X2 = x * MArtPixel.A
		var Y2 = y * MArtPixel.A
		if JS.g(d, "good"):
			VFX.burst(x, y, 11, [MArtPalette.PAL.ember[3], "#ffffff"], 0.1, 7)
		else:
			VFX.add(0.1, func(g2 = null, k2 = null, _x3 = null): return MArtPixel.O(g2, X2, Y2 + 6, 9 + k2 * 5, MArtPalette.PAL.bone[3], 0.3, 2.8, 2))
	elif ev == "bolt":
		VFX.streaks(x, y, PI if p.face > 0 else 0, 0.3, 3, 26, MArtPalette.PAL.bone[4], 0.1, false)
	elif ev == "clip":
		VFX.burst(x, y, 18, [MArtPalette.PAL.sand[4], MArtPalette.PAL.ember[4]], 0.12, 8)
	elif ev == "jam":
		VFX.streaks(x, y, PI / 2.0, 0.9, 4, 20, MArtPalette.PAL.crimson[4], 0.16)
	elif ev == "insert":
		VFX.burst(x, y, 17 if JS.g(d, "fine") else 8, [MArtPalette.PAL.ember[3], "#ffffff"] if JS.g(d, "fine") else [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]], 0.14 if JS.g(d, "fine") else 0.08, 8 if JS.g(d, "fine") else 5)
	elif ev == "closed" or ev == "slam":
		VFX.streaks(x, y, 0 if p.face > 0 else PI, 1.2, 5, 28, MArtPalette.PAL.bone[4], 0.1)
	elif ev == "fumble":
		VFX.streaks(x, y, PI / 2.0, 0.7, 3, 20, MArtPalette.PAL.crimson[4], 0.16)
	elif ev == "dry":
		VFX.puff(x + p.face * 12, y, 1, 0, [MArtPalette.PAL.bone[1]])
