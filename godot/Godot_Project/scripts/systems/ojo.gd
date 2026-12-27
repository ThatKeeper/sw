class_name Ojo
extends RefCounted
## OJO MUERTO. El mundo se frena, cada clic marca un blanco y, al cerrar el ojo, el arma los cobra todos seguidos.
## Con la Mirada del Abismo (h_abismo) sostiene además las plataformas espectrales mientras está abierto.
# «Eye» en js/campaign/ojo.js

static var v = 0
static var on = false
static var marks = []
static var firing = 0
static var k = 0
static var hot = 0
static var max_:
	get:
		return _get_max()


static func _arranca():
	pass


static func _get_max():
	return MConfig.CFG.eye["max"] + Campana.count("ojo:") * 18 + (40 if Exped.done("debajo") else 0) + (30 if Campana.up("ojo1") else 0) if Juego.camp and not Otra.has_("ciego") else 0

static func reset(full = null):
	Ojo.on = false
	Ojo.marks = []
	Ojo.firing = 0
	Mundo.ghost = false
	if full:
		Ojo.v = max_
	Ojo.v = min(JS.num(v), max_)

static func gain(kind = null):
	if Juego.camp and not on:
		Ojo.v = min(max_, JS.num(JS.mas(v, MConfig.CFG.eye.gain.get(kind, 0))))

static func toggle():
	if firing:
		return
	if on:
		return Ojo.release()
	if JS.lt(v, MConfig.CFG.eye["min"]) or not max_:
		Hud.no = 0.5
		Sonido.play("nope")
		return Interfaz.say("El Ojo Muerto necesita más almas")
	Ojo.on = true
	Ojo.marks = []
	Juego.player.gun.slam()
	Sonido.play("ojo")
	VFX.ringOut(Juego.player.x, Juego.player.y - 16, 230, MArtPalette.PAL.crimson[3])
	if Campana.has_("h_abismo"):
		Mundo.ghost = true

# Qué hay bajo la mira: enemigo (cabeza o cuerpo), bala enemiga o barril
static func under(m = null):
	var best = [null]
	var wide = 1.6 if Tactil.on else 1
	var p = Juego.player
	var _f_try1 = func(o = null, x = null, y = null, r = null, head = null):
		var d = JS.hypot(m.get("x", NAN) - x, m.get("y", NAN) - y)
		if d < r * wide and (not best[0] != null or d < best[0].get("d", NAN)) and Mundo.sees(p.sx, p.sy, x, y):
			best[0] = { o = o, d = d, head = head }
	var try1 = _f_try1
	for e in Juego.enemies:
		if not e.dead and not e.under and not e.asleep and not e.rising > 0:
			try1.call(e, e.x, e.y - e.h + 4, 11, true)
			try1.call(e, e.x, e.y - e.h * 0.45, max(16, e.h * 0.55), false)
	for b in Mundo.barrels if Mundo.barrels != null else []:
		if b.get("on"):
			try1.call(b, b.get("x"), b.get("y", NAN) - 8, 15, false)
	for s in Juego.shots:
		if not s.get("mine") and not s.get("wave") and s.get("kind") != "pillar":
			try1.call(s, s.get("x"), s.get("y"), 14, false)
	return best[0]

static func spot(m = null):
	var o = m.get("o")
	return { x = o.get("x"), y = o.get("y") - o.get("h") + 4 if m.get("head") else o.get("y") - o.get("h") * 0.45 } if m.get("o") is Enemigo else { x = o.get("x"), y = o.get("y") - 8 if o.get("fuse") != null and o.get("on") != null else o.get("y") }

static func mark(mouse = null):
	var g = Juego.player.gun
	var n = g.loaded
	if marks.size() >= n:
		return Sonido.play("dry")
	var t = Ojo.under(mouse)
	if not t != null:
		return Sonido.play("nope")
	marks.append({ o = t.get("o"), head = t.get("head") })
	Sonido.play("marca", marks.size())
	Mando.buzz(0.25, 50)
	if marks.size() >= n:
		Ojo.release()

static func release():
	if not marks.size():
		return Ojo.close()
	Ojo.firing = 0.05

static func close():
	Ojo.on = false
	Ojo.firing = 0
	Ojo.marks = []
	Mundo.ghost = false
	Sonido.play("ojofin")

static func fire():
	# cobra una marca
	var m = null
	while true:
		m = marks.pop_front()
		if not m != null:
			return Ojo.close()
		if not (m.get("o").get("dead") or JS.eq(m.get("o").get("on"), false) or (m.get("o").get("life") if m.get("o").get("life") != null else 1) <= 0):
			break
	var p = Juego.player
	var g = p.gun
	var s = Ojo.spot(m)
	var a = atan2(s.get("y", NAN) - p.sy, s.get("x", NAN) - p.sx)
	var W = MConfig.WEAPON.get(g.kind)
	if not g.take():
		return Ojo.close()
	p.aim = a
	p.gunAng = atan2(sin(a), cos(a) * p.face)
	if abs(s.get("x", NAN) - p.x) > 3:
		p.face = 1 if JS.gt(s.get("x"), p.x) else -1
	p.muzzle = 0.045
	p.kick = 1
	if g.kind == "revolver":
		p.fanT = MConfig.CFG.gun.fanDelay
		p.fanHold = 0.26
	VFX.shot(p, a, { x = s.get("x"), y = s.get("y") }, true)
	FX.line(p.sx + cos(a) * 21, p.sy + sin(a) * 21, s.get("x"), s.get("y"), MArtPalette.PAL.crimson[4], 3, 0.16)
	Sonido.play(Juego.gunSound(g.kind, true))
	Juego.shake(3.5)
	if m.get("o") is Enemigo:
		var base = (W.get("live", NAN) * 5 if g.kind == "recortada" else W.get("fine")) * (1.25 if Campana.up("ojo3") else 1)
		var e = m.get("o")
		JS.metodo(e, "damage", [base, {
			dir = 1 if JS.gt(s.get("x"), p.x) else -1, fine = true, eye = true, x = s.get("x"), y = e.get("y") - e.get("h") + 3 if m.get("head") else s.get("y"),
			head = W.get("head"), pierce = g.kind == "fusil",
		 }])
		Sonido.play("hit")
		Juego.style("eye", 14)
		Juego.freeze(0.03)
		if e.get("dead") and Campana.up("ojo2"):
			Ojo.v = min(max_, JS.num(JS.mas(v, 10)))
	elif m.get("o").get("on"):
		m.get("o").fuse = 0.001
	else:
		m.get("o").life = 0
		VFX.burst(m.get("o").get("x"), m.get("o").get("y"), 24, [MArtPalette.PAL.ember[3], "#ffffff"], 0.14, 9)
		if JS.eq(m.get("o").get("kind"), "dyn"):
			Juego.blast(m.get("o").get("x"), m.get("o").get("y"), 60, 60)
	Ojo.firing = MConfig.CFG.eye.step

static func update(dt = null):
	# en tiempo real
	if not Juego.camp:
		return
	var p = Juego.player
	if p.dead:
		if on:
			Ojo.close()
		return
	if firing > 0:
		Ojo.firing -= dt
		if firing <= 0:
			Ojo.fire()
		return
	if on:
		Ojo.v = JS.num(Ojo.v) - (MConfig.CFG.eye.drain if marks.size() or Juego.fighting else MConfig.CFG.eye.drain * 0.5) * dt
		if JS.le(v, 0):
			Ojo.v = 0
			Ojo.release()
	else:
		var cap = 60 if Campana.has_("h_abismo") else 35
		if JS.lt(v, cap):
			Ojo.v = min(cap, JS.num(JS.mas(v, (1.5 if Juego.fighting else 9) * dt)))

