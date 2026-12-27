class_name Huellas
extends RefCounted
## HUELLAS Y RASTROS. Tierra, barro y ceniza guardan por dónde ha pasado cada uno, y la sala las recuerda mientras no se vaya lejos.
## Sirven: quien te pierde de vista sigue las tuyas (Sentidos), y las suyas dicen de dónde ha venido. Correr por hierro o tabla no deja nada.
# «Huellas» en js/gfx/huellas.js

static var salas
static var L = []
static var i = 0
static var id = ""
static var ult
static var MAX = 170
static var life


static func _arranca():
	salas = {}
	ult = {}


static func abre(id2 = null):
	Huellas.id = id2
	ult.clear()
	var q = salas.get(id2)
	if not q != null:
		q = []
		JS.mete(salas, id2, q)
		if salas.size() > 6:
			salas.erase(JS.g(JS.metodo(salas.keys(), "next", []), "value"))
	Huellas.L = q

static func marca(o = null, x = null, y = null, d = null, k = null):
	var w = ult.get(o)
	if w and abs(w - x) < k:
		return
	JS.mete(ult, o, x)
	var _d = Entorno.bajo(x, y)
	var m = JS.at(_d, 0)
	var wet = JS.at(_d, 1)
	if not JS.eq(m, "tierra") and not JS.eq(m, "ceniza") and not wet or JS.eq(m, "agua"):
		return
	var q = L
	if q.size() >= MAX:
		q.pop_front()
	var _t = i
	Huellas.i += 1
	q.append({
		x = floori(x + 0.5), y = floori(y + 0.5), d = d, t = Juego.time, yo = o == Juego.player, wet = wet, z = JS.eq(m, "ceniza"), g = 1 if o.w > 18 else 0,
		p = _t & 1,
	 })

static func tick(dt = null):
	if not Juego.camp or not Campana.room != null or Juego.mode != "play":
		return
	if id != Campana.room.get("id"):
		Huellas.abre(Campana.room.get("id"))
	var p = Juego.player
	if p.ground and abs(p.vx) > 25 and not p.dead:
		Huellas.marca(p, p.x, p.y, sign(p.vx), 9)
	for e in Juego.enemies:
		if e.ground and not e.dead and abs(e.vx) > 12 and not MEnemies.KINDS.get(JS.k(e.kind)).get("fly") and not MEnemies.KINDS.get(JS.k(e.kind)).get("ghost"):
			Huellas.marca(e, e.x, e.y, sign(e.vx), 11)
	var life2 = 40 if Cielo.wet else 28 if Clima.arena > 0.3 else 150
	while L.size() and Juego.time - JS.at(L, 0).get("t", NAN) > life2:
		L.pop_front()
	Huellas.life = life2

# La huella tuya más fresca que se ve desde (x, y) y que sea posterior a la hora t
static func sigue(x = null, y = null, t = null):
	var b = null
	for q in L:
		if q.get("yo") and q.get("t", NAN) > t and abs(q.get("y", NAN) - y) < 26 and abs(q.get("x", NAN) - x) < 130 and (not b != null or q.get("t", NAN) > b.get("t", NAN)):
			b = q
	return b

static func draw(g = null, inside = null):
	if not L.size():
		return
	var K = Decor.biome.get("rock") if Decor.biome != null else MArtPalette.PAL.earth
	var now = Juego.time
	for q in L:
		var x = q.get("x", NAN) * MArtPixel.A
		var y = q.get("y", NAN) * MArtPixel.A
		if not inside.call(x, y, 12):
			continue
		var a = 1 - float(now - q.get("t", NAN)) / (life if life else 150)
		if a <= 0:
			continue
		g.globalAlpha = min(1, a * 1.6) * (0.75 if q.get("yo") else 0.55)
		var w = 10 if q.get("g") else 6
		MArtPixel.R(g, x - w / 2.0 + (2 if q.get("p") else -2), y + 1, w, 2, "#6d7272" if q.get("z") else K[0])
		MArtPixel.R(g, x + q.get("d", NAN) * w / 2.0 - 1 + (2 if q.get("p") else -2), y, 2, 1, "#8d99b4" if q.get("wet") else K[1])
		if q.get("wet"):
			MArtPixel.R(g, x - 2, y + 2, 4, 1, "#6d7a94")
	g.globalAlpha = 1

