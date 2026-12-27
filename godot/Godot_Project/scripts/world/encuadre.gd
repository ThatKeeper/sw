class_name Encuadre
extends RefCounted
## ENCUADRE. La cámara mira lo que importa: a quién te enfrentas, dónde vas a caer, qué verja acaba de abrirse y con quién hablas.
## Game.camTarget sigue siendo la única cámara; aquí se le suman desvíos con tope. El acercamiento se aplica al dibujo terminado, antes del indicador,
## y Game.mouse lo deshace, así que apuntar es igual con él que sin él.
# «Encuadre» en js/campaign/encuadre.js

static var modo = 2
static var z = 1
static var to = 1
static var x = 0
static var y = 0
static var suelo = null
static var foco = null
static var hold = 0
static var baja = 0
static var charla
static var copia


static func _arranca():
	pass


static func clear():
	Encuadre.to = 1
	Encuadre.z = 1
	Encuadre.y = 0
	Encuadre.x = 0
	Encuadre.suelo = null
	Encuadre.foco = null
	Encuadre.baja = 0


# Punto de interés que añadir a la cámara del jugador, en unidades
static func desvio(p = null):
	if not modo:
		return [0, 0]
	var S = Encuadre
	var dx = 0
	var dy = 0
	var B = Campana.boss
	if B != null and B.get("on") and not B.get("e").dead:
		dx = MWorld.clamp((B.get("e").x - p.x) * 0.36, -120, 120)
		dy = MWorld.clamp((B.get("e").y - B.get("e").h / 2.0 - (p.y - 20)) * 0.3, -50, 40)
	else:
		var n = 0
		var x2 = 0
		var y2 = 0
		for e in Juego.enemies:
			if not e.alert or e.dead or e.asleep or JS.eq(e.kind, "dummy"):
				continue
			var d = JS.hypot(e.x - p.x, e.y - p.y)
			if d > 330:
				continue
			var w = 1 - d / 330.0
			n += w
			x2 += (e.x - p.x) * w
			y2 += (e.y - p.y) * w
		if n > 0:
			var k = min(1, n) * 0.3 / n
			dx = MWorld.clamp(x2 * k, -56, 56)
			dy = MWorld.clamp(y2 * k, -34, 34)
	# En vertical: los saltos cortos no mueven la cámara, las caídas largas enseñan el suelo
	if S.suelo == null or p.ground or p.hook != null:
		S.suelo = p.y
	elif JS.gt(p.y, S.suelo):
		S.suelo = p.y
	elif JS.lt(p.y, S.suelo - 46):
		S.suelo = p.y + 46
	dy += (S.suelo - p.y) * 0.7
	var v = min(70, (p.vy - 330) * 0.35) if not p.ground and p.vy > 330 else 0
	S.baja += (v - S.baja) * 0.04
	return [dx, dy + S.baja]

static func tick(dt = null):
	var mode = Juego.mode
	var calm = VFX.calm or modo < 2
	var to2 = 1
	if mode == "talk" and Juego.camp and Campana.room != null and not Cine.on != null and not (Campana.boss != null and Campana.boss.get("on")):
		var o = JS.busca(Mundo.objs, func(o2 = null): return o2.get("k") == "npc" and o2.get("id") == Dialogo.who and not o2.get("off")) if Dialogo.who else Dialogo.who
		if JS.t(o):
			Encuadre.charla = { x = (JS.g(o, "x") + Juego.player.x) / 2.0, y = JS.g(o, "y") + 14 }
			to2 = 1.22
			Campana.focus = charla
			Juego.moveCam(dt * 0.7)
	elif charla != null:
		if JS.eq(Campana.focus, charla):
			Campana.focus = null
		Encuadre.charla = null
	if foco != null and mode == "play":
		foco.t = foco.get("t") - dt
		to2 = foco.get("z")
		if foco.get("t", NAN) <= 0:
			if JS.eq(Campana.focus, foco):
				Campana.focus = null
			Encuadre.foco = null
	elif mode == "play" and Juego.camp and Campana.focus != null and Campana.boss != null:
		to2 = 1.16
	elif mode == "play" and Juego.slow > 0.3 and Juego.player.whipT > 0:
		to2 = 1.08
	if mode == "title" or mode == "cine":
		to2 = 1
	Encuadre.to = 1 if calm else to2
	var k = 1 - pow(0.02 if to > z else 0.004, dt)
	Encuadre.z += (to - z) * k
	if abs(z - to) < 0.004:
		Encuadre.z = to


# Enseñar algo que acaba de cambiar en la sala. Se para el mundo lo justo y nunca en mitad de una pelea
static func ensena(x2 = null, y2 = null, t = 1.1, z2 = 1.1):
	if t == null:
		t = 1.1
	if z2 == null:
		z2 = 1.1
	var p = Juego.player
	if not modo or Juego.fighting or foco != null or not Juego.camp or Campana.focus != null or Juego.mode != "play" or abs(x2 - p.x) < Vista.w * 0.3 and abs(y2 - p.y) < Vista.h * 0.32:
		return
	if Juego.enemies.any(func(e = null): return e.alert and not e.dead and not JS.eq(e.kind, "dummy") and JS.hypot(e.x - p.x, e.y - p.y) < 260):
		return
	Campana.focus = { x = x2, y = y2, t = t, z = z2 }
	Encuadre.foco = Campana.focus
	p.still = t
	p.inv = max(p.inv, t + 0.4)
	p.vx = 0


# El punto que no se mueve al acercarse: el centro de lo que se ve, corrido hacia el jugador
static func ancla(w = null, h = null):
	var z2 = z
	return [(w - float(w) / z2) / 2.0, (h - float(h) / z2) / 2.0]

static func aplica(g = null, w = null, h = null):
	# drawImage de artC sobre sí mismo: LienzoPantalla lo resuelve copiando lo ya pintado
	if z <= 1:
		return
	var o = Encuadre.ancla(w, h)
	g.setTransform(1, 0, 0, 1, 0, 0)
	g.drawImage(Vista.artC, floori(o[0] + 0.5), floori(o[1] + 0.5), floori(w / z + 0.5), floori(h / z + 0.5), 0, 0, w, h)

static func raton(x2 = null, y2 = null):
	if z <= 1:
		return [x2, y2]
	var _d = Encuadre.ancla(Vista.w, Vista.h)
	var ox = _d[0]
	var oy = _d[1]
	return [ox + x2 / z, oy + y2 / z]
