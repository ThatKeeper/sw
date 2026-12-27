class_name Trastorno
extends RefCounted
## TRASTORNOS. Sitios, cerca de la veta, donde el mundo pesa o corre de otra manera. Tres clases, siempre las mismas y siempre a la vista:
## ligera  casi no pesas: se salta el doble y se cae despacio. A ellos también les pasa, y lo que lanzan vuela recto
## lenta   todo va a paso de entierro menos tú: enemigos, balas y trampas
## honda   pesa el doble: se salta poco, se cae a plomo, y a ellos les cuesta subir a por ti
## Van de suelo a techo, con los bordes marcados por motas quietas. Ninguna corta un camino: donde estorbarían, no hay.
# «Trastorno» en js/trastorno.js

static var DE
static var G
static var COL
static var NOMBRE
static var L = []
static var room = null
static var en = null
static var motas = []


static func _arranca():
	DE = {
		estacion7 = [["ligera", 38, 53], ["lenta", 70, 83]], extraccion = [["ligera", 38, 50]], vetas = [["ligera", 18, 31], ["lenta", 57, 74]],
		animas = [["ligera", 3, 28, 17, 32]], pozohondo = [["ligera", 14, 31], ["honda", 51, 63]], raizprofunda = [["lenta", 19, 33]],
	 }
	G = { ligera = 0.42, honda = 1.75, lenta = 1 }
	COL = { ligera = ["#b08cf0", "#e2d0ff"], lenta = ["#8fbf9a", "#d8f0d0"], honda = ["#c0553a", "#f0b078"] }
	NOMBRE = { ligera = "Aquí casi no pesas", lenta = "Aquí solo corres tú", honda = "Aquí todo pesa el doble" }


static func monta(r = null):
	Trastorno.room = r
	Trastorno.en = null
	var _t
	if Trial.on != null:
		_t = []
	else:
		var _f_honda = func(_p = null):
			var k = JS.at(_p, 0)
			var x0 = JS.at(_p, 1)
			var x1 = JS.at(_p, 2)
			var y0 = JS.at(_p, 3)
			var y1 = JS.at(_p, 4)
			return {
			k = k, x0 = x0 * MWorld.T, x1 = (x1 + 1) * MWorld.T, y0 = (y0 if y0 != null else 0) * MWorld.T,
			y1 = ((y1 if y1 != null else MWorld.MH - 1) + 1) * MWorld.T,
		 }
		_t = (DE.get(r.get("id")) if DE.get(r.get("id")) != null else []).map(_f_honda)
	Trastorno.L = _t
	Trastorno.motas = []
	for z in L:
		for i in 74:
			motas.append({
				z = z, x = MArtPixel.vrnd(z.get("x0"), z.get("x1")), y = MArtPixel.vrnd(z.get("y0"), z.get("y1")), p = MArtPixel.vr.call() * 9,
				b = (z.get("x0") if i & 1 else z.get("x1")) if i < 40 else 0,
			 })

static func de(x = null, y = null):
	if not L.size() or not Juego.camp or not JS.eq(Campana.room, room):
		return null
	for z in L:
		if JS.gt(x, z.get("x0")) and JS.lt(x, z.get("x1")) and JS.gt(y, z.get("y0")) and JS.le(y, z.get("y1")):
			return z
	return null

# Por cuánto se multiplica la gravedad en un sitio, y a qué paso corre lo que no eres tú
static func peso(o = null):
	var z = Trastorno.de(o.x, o.y)
	return G.get(z.get("k")) if z != null else 1

static func paso(x = null, y = null):
	var z = Trastorno.de(x, y)
	return 0.42 if z != null and z.get("k") == "lenta" else 1

static func tick(dt = null):
	if not L.size():
		return
	var p = Juego.player
	var z = Trastorno.de(p.x, p.y)
	if not JS.eq(z, en):
		Trastorno.en = z
		if z != null:
			Sonido.noise(0.8, 180 if z.get("k") == "honda" else 600, 0.2, "bandpass", 4, 1700 if z.get("k") == "ligera" else 160)
			Sonido.tone(220 if z.get("k") == "ligera" else 130, 0.9, 0.1, "sine", 440 if z.get("k") == "ligera" else 65)
			if not Campana.one("siente_" + z.get("k")):
				Campana.pon("siente_" + z.get("k"))
				Interfaz.say(NOMBRE.get(z.get("k")))
	if z != null and z.get("k") == "ligera" and not p.ground and p.vy > 240:
		p.vy = MWorld.approach(p.vy, 240, 1500 * dt)

static func draw(g = null, inside = null):
	if not L.size() or not JS.eq(Campana.room, room):
		return
	var t = Pintor.t
	var calm = VFX.calm
	for m in motas:
		var z = m.get("z")
		var H = z.get("y1", NAN) - z.get("y0", NAN)
		var v = -9 if z.get("k") == "ligera" else 60 if z.get("k") == "honda" else 0
		var y = m.get("y") if calm else z.get("y0", NAN) + fmod(fmod(m.get("y", NAN) - z.get("y0", NAN) + t * v * (0.6 + m.get("p", NAN) / 14.0), H) + H, H)
		var x = m.get("b", NAN) + sin(m.get("p", NAN) * 3) * 3 if m.get("b") else m.get("x", NAN) + (0 if z.get("k") == "lenta" else sin(t * 0.7 + m.get("p", NAN)) * 3)
		if not inside.call(x * MArtPixel.A, y * MArtPixel.A, 6) or Mundo.solidPx(x, y):
			continue
		var c = COL.get(z.get("k"))
		g.globalAlpha = 0.9 if m.get("b") else 0.5
		var X = floori(x * MArtPixel.A + 0.5)
		var Y = floori(y * MArtPixel.A + 0.5)
		if z.get("k") == "honda":
			MArtPixel.R(g, X, Y - 4, 1, 8, JS.at(c, 1 if m.get("b") else 0))
		elif z.get("k") == "lenta":
			MArtPixel.R(g, X - 2, Y, 5, 1, JS.at(c, 0))
			MArtPixel.R(g, X, Y - 2, 1, 5, JS.at(c, 1))
		else:
			MArtPixel.R(g, X, Y, 3 if m.get("b") else 2, 3 if m.get("b") else 2, JS.at(c, 1 if m.get("p", NAN) > 5 else 0))
	g.globalAlpha = 1

