class_name Estelas
extends RefCounted
# «Estelas» en js/gfx/combate.js

static var pool
static var i = 0
static var last
static var trails
# vida, separación en unidades, opacidad
static var MODO
static var RED
static var HOT
static var DIM
static var FOE


static func _arranca():
	pool = JS.hazte(40, func(): return { life = 0 })
	last = {}
	trails = {}
	MODO = [null, [0.16, 13, 0.5], [0.3, 9, 0.62]]
	RED = [MArtPalette.PAL.crimson[4], MArtPalette.PAL.crimson[3], MArtPalette.PAL.crimson[1]]
	HOT = [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[0]]
	DIM = [MArtPalette.PAL.crimson[2], MArtPalette.PAL.crimson[1], MArtPalette.PAL.crimson[0]]
	FOE = [MArtPalette.PAL.violet[3], MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[1]]


static func drop(c = null, x = null, y = null, cols = null, life = null, alpha = null):
	Estelas.i = (i + 1) % pool.size()
	var e = JS.at(pool, i)
	e.c = c
	e.x = x
	e.y = y
	e.cols = cols
	e["max"] = life
	e.life = life
	e.al = alpha

static func step(who = null, c = null, cols = null, k = 1):
	if k == null:
		k = 1
	var M = JS.at(MODO, Perfiles.v.get("es", 1))
	if not M != null:
		return
	var q = last.get(who)
	if q != null and JS.hypot(JS.at(q, 0) - who.x, JS.at(q, 1) - who.y) < JS.at(M, 1):
		return
	JS.mete(last, who, [who.x, who.y])
	Estelas.drop(c, who.x * MArtPixel.A, who.y * MArtPixel.A, cols, JS.at(M, 0) * k, JS.at(M, 2) * Perfiles.power)

# Cuándo deja estela: impulso, picado, ventaja de velocidad, mañas y quiebros
static func player(p = null, body = null):
	if p.dead:
		return
	var v = JS.hypot(p.vx, p.vy)
	var hot = p.dive if p.dive != null else abs(p.vx) > 500
	if p.dashT > 0 or JS.t(hot) or abs(p.vx) > MConfig.CFG.moves.show or p.trick != null and v > 190 or p.spin > 0:
		Estelas.step(p, body, HOT if JS.t(hot) else RED if p.dashT > 0 else DIM, 1.15 if p.dashT > 0 or JS.t(hot) else 0.8)

static func enemy(e = null, c = null):
	if abs(e.vx) > 210 and not e.dead and e.stun <= 0:
		Estelas.step(e, c, FOE, 0.8)

static func tick(dt = null):
	for e in pool:
		if e.get("life", NAN) > 0:
			e.life = e.get("life") - dt
	if not Perfiles.v.get("es") or Juego.mode == "title":
		trails.clear()
		return
	var live = JS.conjunto(Juego.shots)
	for b in trails.keys():
		if not live.has(b):
			var q = trails.get(b)
			q.gone = q.get("gone", 0) + dt
			if q.get("gone", NAN) > 0.2:
				trails.erase(b)
	for b2 in Juego.shots:
		if b2.get("wave") or b2.get("wait") != null or b2.get("kind") == "spike" or b2.get("kind") == "pillar" or b2.get("kind") == "caballo" or JS.hypot(b2.get("vx", 0), b2.get("vy", 0)) < 60:
			continue
		var q2 = trails.get(b2)
		if not q2 != null:
			q2 = { p = [], c = Estelas.tone(b2) }
			JS.mete(trails, b2, q2)
		q2.get("p").append_array([b2.get("x", NAN) * MArtPixel.A, b2.get("y", NAN) * MArtPixel.A])
		if q2.get("p").size() > (24 if Perfiles.v.get("es", NAN) > 1 else 14):
			JS.empalma(q2.get("p"), 0, 2, [])

static func tone(b = null):
	var E = MArtPalette.PAL.ember
	var V = MArtPalette.PAL.violet
	return ["#3d4a1e", "#a4c24a"] if b.get("kind") == "acid" else ["#2c2a55", "#6a66d8"] if b.get("kind") == "tinta" else [E[1], E[3]] if b.get("mine") or ["holy", "coin", "brasa", "dyn", "barreno", "lead", "thrown", "sello"].has(b.get("kind")) else [MArtPalette.PAL.bone[1], MArtPalette.PAL.bone[3]] if ["navaja", "pick", "martillo", "contrato"].has(b.get("kind")) else [V[2], V[3]]

static func draw():
	for e in pool:
		if not e.get("life", NAN) > 0:
			continue
		var u = float(e.get("life", NAN)) / e.get("max", NAN)
		Actors.put(e.get("c"), e.get("x"), e.get("y"), { flat = JS.at(e.get("cols"), 0 if u > 0.66 else 1 if u > 0.33 else 2), alpha = e.get("al", NAN) * u })

static func ribbons(g = null):
	for q in trails.values():
		var n = q.get("p").size() / 2.0
		var k = max(0, 1 - q.get("gone", 0) / 0.2)
		for i2 in range(1, ceili(n)):
			var u = i2 / n
			if u > 0.92 and not q.get("gone"):
				continue
			g.globalAlpha = u * 0.75 * k * Perfiles.power
			MArtPixel.L(g, JS.at(q.get("p"), i2 * 2 - 2), JS.at(q.get("p"), i2 * 2 - 1), JS.at(q.get("p"), i2 * 2), JS.at(q.get("p"), i2 * 2 + 1), 3 if u > 0.6 else 2 if u > 0.3 else 1, JS.at(q.get("c"), 1 if u > 0.6 else 0))
	g.globalAlpha = 1

static func lights(add = null):
	var p = Juego.player
	if p and p.dashT > 0 and not p.dead:
		add.call(p.x * MArtPixel.A, p.y * MArtPixel.A - 26, 130, MArtPalette.PAL.crimson[4], 0.5, { sh = 0 })

static func clear():
	for e in pool:
		e.life = 0
	trails.clear()

