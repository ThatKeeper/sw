class_name Porte
extends RefCounted
## PORTE. El cuerpo entero responde: se echa adelante al arrancar y atrás al frenar, encaja las caídas, se estira al saltar, y lo que cuelga
## de él (sombrero, correas, las armas a la espalda) llega un poco más tarde. Los cuadros son los de siempre: aquí se inclinan por franjas,
## a saltos de un píxel, y encima se colocan los brazos que ya apuntaban en vivo. No cambia por dónde se te puede dar.
# «Porte» en js/gfx/porte.js

static var l = 0
static var lv = 0
static var q = 0
static var qv = 0
static var hx = 0
static var hv = 0
static var hy = 0
static var hyv = 0
static var c = 0
static var cv = 0
static var slow = 0
static var vy = 0
static var lastX = 0
static var was = true
static var sale = 0
static var gun = ""
static var cans = {}
static var on = true
# Cómo se planta con cada arma: [echado adelante, hombros más bajos, cuánto lo mueve el retroceso]
static var ARMA
static var VALE
static var dash
static var vivo:
	get:
		return _get_vivo()


static func _arranca():
	ARMA = { revolver = [0, 0, 1], carabina = [1, 1, 1.4], recortada = [2, 2, 3.4], fusil = [-1, 1, 4] }
	VALE = JS.conjunto(["idle", "run", "air", "land", "dash", "hurt"])


static func _get_vivo():
	return on and not VFX.calm

static func muelle(v = null, x = null, to = null, f = null, z = null, dt = null):
	JS.put(Porte, v, JS.mas(JS.g(Porte, v), ((to - JS.num(JS.g(Porte, x))) * f - JS.num(JS.g(Porte, v)) * z) * dt))
	JS.put(Porte, x, JS.mas(JS.g(Porte, x), JS.num(JS.g(Porte, v)) * dt))

static func tick(dt = null, p = null):
	if not dt:
		return
	dt = min(dt, 0.033)
	if abs(p.x - lastX) > 90:
		Porte.cv = 0
		Porte.c = 0
		Porte.hyv = c
		Porte.hy = hyv
		Porte.hv = hy
		Porte.hx = hv
		Porte.qv = hx
		Porte.q = qv
		Porte.lv = q
		Porte.l = lv
		Porte.slow = p.vx
	Porte.lastX = p.x
	Porte.slow = Porte.slow + (p.vx - slow) * min(1, dt * 7)
	var W = ARMA.get(p.gun.kind) if ARMA.get(p.gun.kind) != null else ARMA.get("revolver")
	var acc = MWorld.clamp((p.vx - slow) * 0.045, -7, 7)
	var air = 0 if p.ground else MWorld.clamp(p.vx * 0.012, -4, 4)
	var _t = cos(p.aim if p.aim else 0)
	var kick = -sign(_t if _t else 1) * (p.kick if p.kick else 0) * JS.at(W, 2)
	var to = acc + air + kick + p.face * (JS.at(W, 0) if p.ground and abs(p.vx) < 30 else 0)
	if p.agarre:
		to = -p.agarre * 5
	if p.pesado > 0:
		to = p.face * 6
	Porte.muelle("lv", "l", to, 260, 24, dt)
	if p.ground and not was:
		Porte.qv += MWorld.clamp(vy / 620.0, 0.1, 1) * 3.6
	if not p.ground and was and p.vy < -120:
		Porte.qv -= 1.9
	if p.dashT > 0 and not dash:
		Porte.qv += 1.2
	Porte.dash = p.dashT > 0
	Porte.was = p.ground
	Porte.vy = p.vy
	Porte.muelle("qv", "q", 0.12 if p.pesado > 0 else 0.02 if p.drinking else 0, 420, 26, dt)
	Porte.q = MWorld.clamp(q, -0.12, 0.2)
	Porte.muelle("hv", "hx", MWorld.clamp(-(p.vx - slow) * 0.022, -3, 3), 300, 15, dt)
	Porte.muelle("hyv", "hy", MWorld.clamp((p.vy - 120) * 0.007, -1, 4), 240, 15, dt)
	Porte.muelle("cv", "c", MWorld.clamp(-p.vx * 0.0024, -0.8, 0.8) + (0 if p.ground else MWorld.clamp(-p.vy * 0.0012, -0.6, 0.6)) * p.face, 130, 8, dt)
	if p.gun.kind != gun:
		Porte.gun = p.gun.kind
		Porte.sale = 0.2
	Porte.sale = max(0, sale - dt)

# El cuerpo: franjas de cuatro píxeles, cada una corrida según su altura; la del sombrero, con vida propia
static func put(c2 = null, x = null, y = null, o = null, q2 = null):
	o = JS.une([o, {"sq": 0}])
	var l2 = l
	var sq = q
	if not vivo or not VALE.has(q2.get("a")) or abs(l2) < 0.6 and abs(sq) < 0.012 and abs(hx) < 0.6 and abs(hy) < 0.6:
		return Actors.put(c2, x, y, o)
	var img = Sprites.flat(c2, o.get("flat")) if o.get("flat") else c2
	var W = c2.get("width")
	var OX = c2.get("ox")
	var OY = c2.get("oy")
	var k = 1 - sq
	var w = floori(W * (1 + sq * 0.8) + 0.5)
	var ox = floori(float(JS.num(OX) * w) / W + 0.5)
	x = floori(x + 0.5)
	y = floori(y + 0.5)
	var hat = JS.num(OY) - 48 + Forastero.lift(q2)
	var hy2 = hy
	var hx2 = hx
	var low = y + floori((c2.get("height") - JS.num(OY)) * k + 0.5)
	var b = c2.get("height")
	while b > 0:
		var top = max(hat, b - 4) if b > hat else max(0, b - 40)
		var h = b - top
		var up = max(0, JS.num(OY) - (b + top) / 2.0)
		var Y = y - floori((JS.num(OY) - top) * k + 0.5)
		var sombrero = b <= hat
		var s = floori(l2 * pow(min(up, 48) / 48.0, 1.3) + 0.5) + (hx2 if sombrero else 0)
		var yy = Y - hy2 if sombrero else Y
		Vista.G.drawImage(img, 0, top, W, h, x - ox + s, yy, w, max(1, low - yy))
		low = Y
		b = top

# Por dónde van los hombros, para que brazos y arma no se queden atrás. Y el arma recién sacada sube desde la cadera
static func hombro(q2 = null):
	return [floori(l * 0.68 + 0.5), floori(q * 35 + 0.5)] if vivo and VALE.has(q2.get("a")) else [0, 0]

static func brazos(g = null, p = null, q2 = null):
	var _d = Porte.hombro(q2)
	var x = _d[0]
	var y = _d[1]
	# el lienzo ya viene mirando a donde mira él
	g.translate(x * p.face, y)
	if sale > 0 and p.gun.kind != "revolver" and vivo:
		var k = sale / 0.2
		var u = k * k
		g.translate(4, -35)
		g.rotate(u * 1.5)
		g.translate(-4, 35 + u * 7)
	return [x, y]

# Lo que se lleva a la espalda y a la cintura
static func arma(k = null):
	if cans.get(k):
		return cans.get(k)
	var _d = MArtPixel.mkCanvas(90, 40)
	var a = _d[0]
	var ag = _d[1]
	var _d2 = MArtPixel.mkCanvas(90, 40)
	var b = _d2[0]
	var bg = _d2[1]
	var q2 = func(...v: Array): return JS.metodo(v, "map", [func(n = null, i = null): return n + (18 if int(i) & 1 else 34)])
	var gun2 = {}
	JS.metodo(Forastero, k, [ag, gun2, q2, 0, 0, 0, 34, 18])
	bg.drawImage(a, 0, 0)
	bg.globalCompositeOperation = "source-in"
	MArtPixel.R(bg, 0, 0, 90, 40, MArtPalette.PAL.ink)
	var _d3 = MArtPixel.mkCanvas(90, 40)
	var c2 = _d3[0]
	var g = _d3[1]
	for _d4 in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
		var i = _d4[0]
		var j = _d4[1]
		g.drawImage(b, i, j)
	g.drawImage(a, 0, 0)
	cans[k] = c2
	return c2

static func detras(p = null, q2 = null, x = null, y = null):
	if p.dead or p.spin > 0 or not VALE.has(q2.get("a")):
		return
	var _d = Porte.hombro(q2)
	var sx = _d[0]
	var sy = _d[1]
	var back = p.guns.keys().filter(func(k = null): return k != p.gun.kind and k != "revolver").slice(0, 2)
	var f = p.face
	for i in back.size():
		var k2 = back[i]
		Vista.G.save()
		Vista.G.translate(floori(x + 0.5) + sx - f * (7 + i * 3) + Forastero.lean(q2) * f * 0.6, floori(y + 0.5) - 30 + sy + Forastero.lift(q2))
		Vista.G.scale(f, 1)
		Vista.G.rotate(-2.05 + i * 0.32 + c * f * 0.35)
		Vista.G.drawImage(Porte.arma(k2), -34, -18)
		Vista.G.restore()

static func correas(p = null, q2 = null, x = null, y = null):
	if p.dead or p.spin > 0 or not VALE.has(q2.get("a")) or not vivo:
		return
	var f = p.face
	var by = floori(y + 0.5) - 21 + floori(Forastero.lift(q2) * 0.7 + 0.5)
	for _d in [[-7, 9, 1, MArtPalette.PAL.wood[4]], [-3, 6, 1.35, MArtPalette.PAL.wood[3]]]:
		var dx = JS.at(_d, 0)
		var n = JS.at(_d, 1)
		var k = JS.at(_d, 2)
		var col = JS.at(_d, 3)
		var a = c * JS.num(k) * 1.4 + sin(JS.num(JS.mas(Pintor.t * 3, dx))) * 0.05
		var X = floori(x + 0.5) + JS.num(dx) * f
		var ex = X + sin(a) * JS.num(n)
		var ey = by + cos(a) * JS.num(n)
		MArtPixel.L(Vista.G, X, by, ex, ey, 3, MArtPalette.PAL.ink)
		MArtPixel.L(Vista.G, X, by, ex, ey, 1, col)
		MArtPixel.R(Vista.G, floori(ex + 0.5) - 1, floori(ey + 0.5) - 1, 2, 2, MArtPalette.PAL.sand[4])
	# la mano en la pared
	if p.agarre:
		var s = p.agarre
		var hx2 = floori((p.x + s * (p.w / 2.0 + 1)) * MArtPixel.A + 0.5)
		var hy2 = floori(y + 0.5) - 46
		MArtPixel.limb(Vista.G, MArtPalette.PAL.ink, x + s * 3, y - 36, 9, hx2, hy2, 7)
		MArtPixel.limb(Vista.G, MArtPalette.PAL.crimson[2], x + s * 3, y - 36, 6, hx2, hy2, 4)
		MArtPixel.D(Vista.G, hx2, hy2, 4, MArtPalette.PAL.ink)
		MArtPixel.D(Vista.G, hx2, hy2, 3, MArtPalette.PAL.skin[2])

