class_name Motas
extends RefCounted
## PARTÍCULAS FÍSICAS. Una reserva fija que se reutiliza: nada se crea ni se tira en mitad de un tiroteo. Cada materia suelta lo suyo.
## Posiciones en unidades de juego, tamaños en píxeles de arte. Las apagadas reciben la luz del sitio; las chispas dan la suya.
# «Motas» en js/gfx/particulas.js

static var ASTILLA = 0
static var CHISPA = 1
static var POLVO = 2
static var CRISTAL = 3
static var GOTA = 4
static var HUMO = 5
static var CENIZA = 6
# gravedad, freno, rebote, choca
static var REGLAS
static var pool
static var n = 0
static var x0 = -1000000000
static var x1 = 1000000000
static var y0 = -1000000000
static var y1 = 1000000000
static var cap:
	get:
		return _get_cap()


static func _arranca():
	REGLAS = [[620, 0.4, 0.28, 1], [430, 0.5, 0.45, 1], [-14, 3.2, 0, 0], [700, 0.2, 0.36, 1], [760, 0.1, 0, 1], [-34, 1.5, 0, 0], [16, 1.8, 0, 0]]
	pool = JS.hazte(640, func(): return {"k": 0, "x": 0, "y": 0, "vx": 0, "vy": 0, "a": 0, "va": 0, "life": 0, "max": 1, "col": "", "s": 1})


static func _get_cap():
	return max(60, floori(pool.size() * min(1, JS.num(FX.keep)) * (0.6 if Perfiles.drop > 2 else 1) + 0.5))

static func add(k = null, x = null, y = null, vx = null, vy = null, life = null, col = null, s = 2):
	if s == null:
		s = 2
	if JS.lt(FX.keep, 1) and JS.gt(MArtPixel.vr.call(), FX.keep):
		return
	# lejos de la pantalla no se ve
	if JS.num(x) * MArtPixel.A < x0 or JS.num(x) * MArtPixel.A > x1 or JS.num(y) * MArtPixel.A < y0 or JS.num(y) * MArtPixel.A > y1:
		return
	if n >= cap:
		var q = JS.at(pool, 0)
		JS.put(pool, 0, JS.at(pool, n - 1))
		JS.put(pool, n - 1, q)
		Motas.n -= 1
	var _t = n
	Motas.n += 1
	var p = JS.at(pool, _t)
	p.k = k
	p.x = x
	p.y = y
	p.vx = vx
	p.vy = vy
	p["max"] = life
	p.life = life
	p.col = col
	p.s = s
	p.a = MArtPixel.vr.call() * 6
	p.va = MArtPixel.vrnd(-16, 16)
	p.rest = false

# Abanico: a dirección, sp abertura, v velocidad
static func fan(k = null, n2 = null, x = null, y = null, a = null, sp = null, v = null, life = null, cols = null, s = 2):
	if s == null:
		s = 2
	n2 = floori(n2 * (0.5 + Perfiles.power * 0.5) + 0.5)
	for i in range(ceili(n2)):
		var q = a + MArtPixel.vrnd(-sp, sp)
		var u = v * MArtPixel.vrnd(0.25, 1)
		Motas.add(k, x, y, cos(q) * u, sin(q) * u, life * MArtPixel.vrnd(0.6, 1.1), MArtPixel.vpick(cols), s * MArtPixel.vrnd(0.7, 1.25))

static func view(cam = null, w = null, h = null):
	Motas.x0 = cam.get("x", NAN) - 220
	Motas.x1 = cam.get("x", NAN) + w + 220
	Motas.y0 = cam.get("y", NAN) - 220
	Motas.y1 = cam.get("y", NAN) + h + 220

# Un soplo empuja lo que está en el aire y levanta lo posado
static func blow(x = null, y = null, r = null, v = null):
	var i = 0
	while i < n:
		var p = JS.at(pool, i)
		var dx = JS.num(p.get("x")) - x
		var dy = JS.num(p.get("y")) - y
		var d = JS.hypot(dx, dy)
		if d < r:
			var k = (1 - d / r) * v / (d + 6)
			p.vx = p.get("vx") + dx * k
			p.vy = p.get("vy") + (dy * k - v * 0.25 * (1 - d / r))
			p.rest = false
		i += 1

static func tick(dt = null):
	var w = Ambiente.wind * 26 * Anomalias.aire
	var sube = 46 * Anomalias.k if Anomalias.viva else 0
	var i = 0
	while i < n:
		var p = JS.at(pool, i)
		var _d = JS.at(REGLAS, p.get("k"))
		var g = _d[0]
		var drag = _d[1]
		var b = _d[2]
		var hits = _d[3]
		p.life = p.get("life") - dt
		if p.get("life") <= 0:
			Motas.n -= 1
			JS.put(pool, i, JS.at(pool, n))
			JS.put(pool, n, p)
			i -= 1
			i += 1
			continue
		if p.get("rest"):
			i += 1
			continue
		p.vy = p.get("vy") + (g - sube if p.get("k") == 6 and sube else g) * dt
		var f = max(0, 1 - drag * dt)
		p.vx = p.get("vx") * f
		p.vy = p.get("vy") * f
		if not hits:
			p.vx = p.get("vx") + w * dt * (1 if p.get("k") == 2 else 1.6)
		p.a = p.get("a") + p.get("va", NAN) * dt
		var nx = JS.mas(p.get("x"), p.get("vx", NAN) * dt)
		var ny = JS.mas(p.get("y"), p.get("vy", NAN) * dt)
		if not hits:
			p.x = nx
			p.y = ny
			i += 1
			continue
		if Mundo.solidPx(nx, p.get("y")):
			p.vx = p.get("vx") * -b
		else:
			p.x = nx
		var floor_ = p.get("vy", NAN) > 0 and Mundo.isPlat(floori(float(JS.num(p.get("x"))) / MWorld.T), floori(float(JS.num(ny)) / MWorld.T)) and floori(float(JS.num(p.get("y"))) / MWorld.T) < floori(float(JS.num(ny)) / MWorld.T)
		if floor_ or Mundo.solidPx(p.get("x"), ny):
			if p.get("k") == 4:
				p.life = 0
				i += 1
				continue
			if abs(p.get("vy", NAN)) < 46:
				p.vy = 0
				p.vx = p.get("vx") * 0.5
				p.rest = abs(p.get("vx", NAN)) < 12
			else:
				p.vy = p.get("vy") * -b
				p.vx = p.get("vx") * 0.66
				p.va = p.get("va") * 0.6
		else:
			p.y = ny
		i += 1

static func draw(g = null, fire = null, inside = null):
	# fire: solo las que arden, o solo las demás
	var i = 0
	while i < n:
		var p = JS.at(pool, i)
		if (p.get("k") == 1) != fire:
			i += 1
			continue
		var x = JS.num(p.get("x")) * MArtPixel.A
		var y = JS.num(p.get("y")) * MArtPixel.A
		if not inside.call(x, y, 24):
			i += 1
			continue
		var u = float(p.get("life", NAN)) / p.get("max", NAN)
		var s = p.get("s")
		match p.get("k"):
			0:
				var c = cos(p.get("a", NAN)) * s * 2
				var e = sin(p.get("a", NAN)) * s * 2
				if u < 0.2 and i + int(u * 40) & 1:
					break
				MArtPixel.L(g, x - c, y - e, x + c, y + e, 2 if s > 2 else 1, p.get("col"))
			1:
				var _t = JS.hypot(p.get("vx", NAN), p.get("vy", NAN))
				var v = _t if _t else 1
				var l = min(11, v * 0.045) * u + 1
				MArtPixel.L(g, x, y, x - float(p.get("vx", NAN)) / v * l, y - float(p.get("vy", NAN)) / v * l, 2 if s * u > 1.4 else 1, MArtPalette.PAL.ember[4] if u > 0.7 else p.get("col") if u > 0.35 else MArtPalette.PAL.ember[1])
			3:
				var c2 = cos(p.get("a", NAN))
				var e2 = sin(p.get("a", NAN))
				MArtPixel.P(g, p.get("col"), [x + c2 * s * 1.6, y + e2 * s * 1.6, x - e2 * s, y + c2 * s, x - c2 * s, y - e2 * s])
				if sin(p.get("a", NAN) * 2) > 0.6:
					MArtPixel.R(g, x, y, 1, 1, "#ffffff")
			4:
				MArtPixel.R(g, x, y - 1, max(1, s * 0.8), max(2, min(5, abs(p.get("vy", NAN)) * 0.02)), p.get("col"))
			6:
				MArtPixel.R(g, x, y, 2 if s > 1.6 else 1, 1, p.get("col"))
			_:
				var q = s * (1.6 - u * 0.9 if p.get("k") == 5 else 1.25 - u * 0.45) * 2
				g.globalAlpha = min(1, u * 1.4) * (0.42 if p.get("k") == 5 else 0.55)
				MArtPixel.D(g, x, y, q, p.get("col"))
				g.globalAlpha = 1
		i += 1

static func clear():
	Motas.n = 0

