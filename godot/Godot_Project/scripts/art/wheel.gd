class_name Wheel
extends RefCounted
## MENÚ RADIAL DE ARMAS. Se mantiene Q: el mundo casi se detiene, el ratón elige sector y al soltar se desenfunda.
## Un toque corto de Q alterna con la última arma usada. Cada sector coincide con las teclas 1 a 4.
# «Wheel» en js/art/radial.js

static var on = false
static var t = 0
static var sel = -1
static var cx = 0
static var cy = 0
static var last = null
static var R
static var moved
static var pics
static var guns:
	get:
		return _get_guns()


static func _arranca():
	R = [44, 128]


static func _get_guns():
	return MConfig.WEAPON_ORDER.map(func(k = null): return Juego.player.guns.get(k) if Juego.player.guns.get(k) else null)

static func open():
	if not Juego.camp:
		return Interfaz.say("En Oleadas solo llevas el revólver")
	if Ojo.on or Ojo.firing:
		return
	if JS.llenos(guns).size() < 2:
		return Interfaz.say("Todavía no llevas otra arma")
	Wheel.on = true
	Wheel.t = 0
	Wheel.cx = Entrada.mx
	Wheel.cy = Entrada.my
	Wheel.sel = -1
	Wheel.moved = false
	Sonido.play("radial")
	Dom.body.dataset.wheel = 1

static func close(take = null):
	if not on:
		return
	var p = Juego.player
	var own = MConfig.WEAPON_ORDER
	var k = JS.at(own, sel) if sel >= 0 else null
	Wheel.on = false
	Dom.body.dataset.erase("wheel")
	Entrada.take("Mouse0", "Mouse2")
	if take and not k and t < 0.22:
		k = last if last and p.guns.get(JS.k(last)) and last != p.gun.kind else JS.busca(own, func(g = null): return g != p.gun.kind if p.guns.get(g) else p.guns.get(g))
	if take and k and p.guns.get(JS.k(k)):
		p.draw(k)
	else:
		Sonido.play("enfunda")

static func update(dt = null):
	# en tiempo real
	var I = Entrada
	if not on:
		if I.take("KeyQ") and not Juego.player.dead:
			Wheel.open()
		return
	Wheel.t += dt
	# el cursor real no se puede mover: se elige por el desplazamiento desde donde estaba al abrir
	I.take("KeyQ")
	var dx = I.mx - cx
	var dy = I.my - cy
	var d = JS.hypot(dx, dy)
	var s = sel
	if d > 26:
		s = floori((atan2(dy, dx) + PI / 2.0) / (MArtPixel.TAU_ / 4.0) + 0.5)
		s = (s % 4 + 4) % 4
	elif moved:
		s = -1
	if d > 26:
		Wheel.moved = true
	for i in 4:
		if I.take("Digit" + JS.s(i + 1)):
			Wheel.sel = i
			return Wheel.close(true)
	if I.wheel:
		var own = JS.mapea(guns, func(g = null, i2 = null): return i2 if g else -1).filter(func(i2 = null): return i2 >= 0)
		var at = own.find(s)
		s = JS.at(own, fmod(at + sign(I.wheel) + own.size(), own.size()))
		I.wheel = 0
		Wheel.cx = I.mx
		Wheel.cy = I.my
		Wheel.moved = false
	if s != sel:
		Wheel.sel = s
		if s >= 0:
			Sonido.play("marca", s)
	if Juego.player.dead:
		return Wheel.close(false)
	if not I.held("KeyQ") or I.take("Mouse0"):
		Wheel.close(true)
	elif I.take("Mouse2"):
		Wheel.close(false)

static func draw(G = null, w = null, h = null):
	var k = min(1, t / 0.09) if on else 0
	if not k:
		return
	var cx2 = w >> 1
	var cy2 = floori(h * 0.45 + 0.5)
	var e = 1 - (1 - k) * (1 - k)
	var r0 = R[0] * e
	var r1 = R[1] * e
	var p = Juego.player
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	G.globalAlpha = 0.55 * k
	MArtPixel.R(G, 0, 0, w, h, MArtPalette.PAL.ink)
	G.globalAlpha = 1
	MArtPixel.D(G, cx2, cy2, r1 + 9, MArtPalette.PAL.ink)
	MArtPixel.O(G, cx2, cy2, r1 + 6, S[2], 0, MArtPixel.TAU_, 3)
	MArtPixel.O(G, cx2, cy2, r1 + 7, S[4], 3.6, 5.4, 1)
	for i in 4:
		var own = p.guns.get(JS.at(MConfig.WEAPON_ORDER, i))
		var hot = i == sel
		var cur = own == p.gun
		var a = i * MArtPixel.TAU_ / 4.0 - PI / 2.0
		var pts = []
		var n = 14
		var half = MArtPixel.TAU_ / 8.0 - 0.035
		var out = r1 + (7 if hot and own else 0)
		for j in range(n + 1):
			var u = a - half + 2 * half * j / n
			pts.append_array([cx2 + cos(u) * out, cy2 + sin(u) * out])
		for j2 in range(n, -1, -1):
			var u2 = a - half + 2 * half * j2 / n
			pts.append_array([cx2 + cos(u2) * r0, cy2 + sin(u2) * r0])
		MArtPixel.P(G, MArtPalette.PAL.crimson[2] if hot and own else W[1] if own else "#120a09", pts)
		for j3 in 7:
			var u3 = a - half * 0.8 + j3 * half * 0.26
			MArtPixel.L(G, cx2 + cos(u3) * (r0 + 8), cy2 + sin(u3) * (r0 + 8), cx2 + cos(u3 + 0.02) * (out - 6), cy2 + sin(u3 + 0.02) * (out - 6), 1, MArtPalette.PAL.crimson[1] if hot and own else W[0] if own else "#0b0606")
		if cur:
			MArtPixel.O(G, cx2, cy2, r0 + 4, MArtPalette.PAL.ember[3], a - half, a + half, 3)
		var mx = cx2 + cos(a) * (r0 + r1) / 2.0
		var my = cy2 + sin(a) * (r0 + r1) / 2.0
		Wheel.gun(G, JS.at(MConfig.WEAPON_ORDER, i), own, mx, my - 6, hot)
		var num = Rotulos.dame(JS.s(i + 1), 16, MArtPalette.PAL.ember[4] if hot else JS.at(MArtPalette.PAL.bone, 3 if own else 1), { th = 2 })
		G.drawImage(num, floori(mx - num.width / 2.0 + 0.5), floori(my - (48 if i else 40) + 0.5))
		if own:
			Wheel.ammo(G, own, mx, my + 18)
	MArtPixel.D(G, cx2, cy2, r0 - 4, MArtPalette.PAL.ink)
	MArtPixel.O(G, cx2, cy2, r0 - 5, S[2], 0, MArtPixel.TAU_, 2)
	if sel >= 0:
		var a2 = sel * MArtPixel.TAU_ / 4.0 - PI / 2.0
		var q = func(...z: Array): return MArtPixel.spin(z, a2, cx2, cy2)
		MArtPixel.P(G, MArtPalette.PAL.ember[3], q.call(r0 - 9, 0, r0 - 20, -8, r0 - 20, 8))
	else:
		MArtPixel.D(G, cx2, cy2, 5, S[3])
	var g = JS.at(guns, sel) if sel >= 0 else p.gun
	var name = MConfig.WEAPON.get(g.kind).get("name") if g else "Sin encontrar"
	var c = Rotulos.dame(name, 26, MArtPalette.PAL.bone[4] if g else MArtPalette.PAL.steel[4], { low = MArtPalette.PAL.sand[3] if g else null, th = 3 })
	G.drawImage(c, floori(cx2 - c.width / 2.0 + 0.5), floori(cy2 + r1 + 12 + 0.5))

# Cada arma se dibuja con el mismo arte que en la mano; la que falta, en silueta
static func gun(G = null, kind = null, own = null, x = null, y = null, hot = null):
	if not pics != null:
		Wheel.pics = {}
	if not pics.get(JS.k(kind)) != null:
		pics[JS.k(kind)] = Recursos.frame("w:" + JS.s(kind))
	if not pics.get(JS.k(kind)) != null:
		var _d = MArtPixel.mkCanvas(100, 60, true)
		var c = _d[0]
		var g = _d[1]
		var len_ = { revolver = 34, recortada = 30, carabina = 48, fusil = 58 }.get(JS.k(kind))
		var _t = { carabina = 22, fusil = 26 }.get(JS.k(kind))
		var ox = 50 - (len_ - (_t if _t else 8)) / 2.0
		var fake = { ch = [MRevolver.LIVE, MRevolver.LIVE], idx = 0 }
		if kind == "revolver":
			Forastero.revolver(g, fake, ox, 32, -0.12, 0, 0, null)
		else:
			JS.metodo(Forastero, kind, [g, fake, func(...p: Array): return MArtPixel.spin(p, -0.12, ox, 32), 0, 0, -0.12, ox, 32])
		var _d2 = MArtPixel.mkCanvas(100, 60)
		var s = _d2[0]
		var sg = _d2[1]
		for _d3 in MArtActors.CROSS:
			var a = _d3[0]
			var b = _d3[1]
			sg.drawImage(c, a / 2.0, b / 2.0)
		sg.globalCompositeOperation = "source-in"
		sg.fillStyle = MArtPalette.PAL.ink
		sg.fillRect(0, 0, 100, 60)
		sg.globalCompositeOperation = "source-over"
		sg.drawImage(c, 0, 0)
		s.oy = 0
		s.ox = 0
		pics[JS.k(kind)] = s
		if Sprites.spy:
			Sprites.spy.call("w:" + JS.s(kind), s)
	var c2 = pics.get(JS.k(kind)) if own else Sprites.flat(pics.get(JS.k(kind)), "#2a1a18")
	var b2 = 2 if hot and own else 0
	G.drawImage(c2, floori(x - 50 + 0.5), floori(y - 30 - b2 + 0.5))

static func ammo(G = null, g = null, x = null, y = null):
	var n = g.cap
	var w = min(9, 60.0 / n)
	for i in n:
		var c = JS.at(g.ch, i)
		var X = floori(x - n * w / 2.0 + i * w + 0.5)
		MArtPixel.R(G, X, y, w - 2, 9, MArtPalette.PAL.ink)
		MArtPixel.R(G, X + 1, y + 1, w - 4, 7, MArtPalette.PAL.ember[3] if c == MRevolver.LIVE else "#ffffff" if c == MRevolver.FINE else MArtPalette.PAL.wood[3] if c == MRevolver.SPENT else MArtPalette.PAL.steel[1])

