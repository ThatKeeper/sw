class_name Soltura
extends RefCounted
## SOLTURA. Lo que hay entre maña y maña: agarrarse a una pared, encajar una caída, notar el suelo que se pisa y no perder ninguna pulsación.
## No sustituye a js/manas.js: la coz sigue saltando más y más lejos, y las dos comparten el mismo cansancio (Feats: wallN), así que
## con una sola pared nunca se llega más arriba que antes.
# «Soltura» en js/soltura.js

# Agarre del suelo según lo que es (Camp.floor: 0 tierra, 1 tablas, 2 piedra lisa, 3 hierro): [arranque, frenada] en seco y mojado
static var SUELO
static var torpe:
	get:
		return _get_torpe()


static func _arranca():
	SUELO = [[[1, 1], [0.88, 0.8]], [[1, 1], [0.95, 0.78]], [[1, 0.92], [0.92, 0.55]], [[1, 0.86], [0.92, 0.5]]]


# Encajando un porrazo se arranca despacio, pero cualquier maña lo corta
static func _get_torpe():
	return 0.3 if Juego.player.pesado > 0 else 1

static func suelo(p = null):
	var f = Campana.suelo_ if Juego.camp else 0
	var wet = 1 if Juego.camp and Cielo.wet else 0
	return JS.at((JS.at(SUELO, f) if JS.at(SUELO, f) != null else SUELO[0]), 0 if p.onPlat and f == 0 else wet)

static func reset(p = null):
	p.agarre = 0
	p.agarreT = 0
	p.fatiga = 0
	p.pared = 0
	p.paredT = 0
	p.alto = p.y
	p.pesado = 0
	p.qlazo = 0
	p.qtiro = 0
	p.qgolpe = p.qtiro

# Antes de la gravedad: ¿hay pared a mano y se está empujando contra ella?
static func tick(p = null, dir = null, dt = null):
	p.paredT = max(0, (p.paredT if p.paredT else 0) - dt)
	p.pesado = max(0, (p.pesado if p.pesado else 0) - dt)
	for k in ["qgolpe", "qtiro", "qlazo"]:
		p.set(k, max(0, p.get(k) - dt))
	if p.ground:
		p.fatiga = 0
		p.agarre = 0
		p.alto = p.y
		p.paredT = 0
		return
	p.alto = min(p.alto if p.alto != null else p.y, p.y)
	if p.dive != null or p.hook != null or p.whipDown:
		p.alto = p.y
	var free = p.dashT <= 0 and not p.dive != null and not p.hook != null and not p.drinking and not p.hurtT > 0 and not p.roped > 0
	var s = dir if dir and free and not (p.steer > 0 and dir == p.steerX) and Soltura.toca(p, dir) else 0
	if s:
		if p.pared != s:
			p.fatiga = 0
		p.pared = s
		p.paredT = 0.1
	var M = MConfig.CFG.moves
	var was = p.agarre
	p.agarre = s if s and p.vy > 20 and p.fatiga < M.gripTime and not Entrada.held("KeyS", "ArrowDown") else 0
	if not p.agarre:
		return
	p.fatiga += dt / 2.0 if Velada.es("cafe") else dt
	p.alto = p.y
	var top = M.grip + (M.gripSlip - M.grip) * max(0, p.fatiga / M.gripTime - 0.45) / 0.55
	# se empieza agarrado y se acaba resbalando
	if p.vy > top:
		p.vy = MWorld.approach(p.vy, top, 2600 * dt)
	if not was:
		Sonido.play("derrape")
		Soltura.did("agarre", 4)
	if JS.azar() < dt * 22:
		FX.add(p.x + s * (p.w / 2.0 + 1), p.y - MWorld.rnd(2, 20), -s * MWorld.rnd(5, 30), MWorld.rnd(-30, 20), 0.4, MWorld.pick([MArtPalette.PAL.sand[3], MArtPalette.PAL.earth[4], MArtPalette.PAL.bone[2]]), 2, 160)

static func toca(p = null, s = null):
	var x = p.x + s * (p.w / 2.0 + 2)
	return Mundo.solidPx(x, p.y - 6) and Mundo.solidPx(x, p.y - 18)

static func did(id = null, pts = null):
	Feats.did(id, pts)

# Apoyo: saltar desde la pared. Con el doble salto en la recámara y empujando contra ella manda el doble salto, como siempre
static func jump(p = null, dir = null):
	if not p.paredT > 0 or p.dashT > 0 or p.dive != null or p.hook != null:
		return false
	var M = MConfig.CFG.moves
	var s = p.pared
	var into = dir == s
	if into and p.airJumps > 0:
		return false
	p.wallN = p.wallN + 1 if p.wallSide == s else 0
	p.wallSide = s
	var f = JS.at(M.fade, min(p.wallN, M.fade.size() - 1))
	if f <= 0:
		return false
	p.vx = -s * (M.apoyoIn if into else M.apoyo)
	p.vy = -M.apoyoUp * f
	p.steer = 0.11 if into else 0.15
	p.steerX = s
	p.paredT = 0
	p.agarre = 0
	p.jumpBuf = 0
	p.coyote = 0
	p.ground = false
	p.cut = true
	p.fatiga = 0
	Feats.pose(p, "kick", 0.24)
	p.trick.side = s
	Sonido.play("jump")
	VFX.puff(p.x + s * 6, p.y - 8, 5, -s)
	VFX.streaks(p.x + s * 6, p.y - 8, PI if s > 0 else 0, 0.5, 4, 50, MArtPalette.PAL.sand[4], 0.14, false)
	return true

# Al tocar suelo: cuenta lo que se ha caído, no lo deprisa que se llega (la caída tiene tope)
static func land(p = null, dir = null):
	var M = MConfig.CFG.moves
	var h = p.y - (p.alto if p.alto != null else p.y)
	p.alto = p.y
	if h < M.hardFall or p.bump > 0 or p.wave > 0 or p.dashT > 0:
		return false
	if Entrada.held("KeyS", "ArrowDown") and (dir or abs(p.vx) > 60):
		# recogida: rodar convierte la caída en carrera
		var s = dir if dir else sign(p.vx)
		p.vx = s * max(abs(p.vx), M.slide + min(120, (h - M.hardFall) * 0.6))
		p.slideCd = 0
		p.inv = max(p.inv, 0.14)
		p.spin = 0.75
		Sonido.play("derrape")
		VFX.puff(p.x, p.y, 8, -s)
		Soltura.did("recogida", 12)
		return true
	if Velada.es("cuero"):
		return false
	p.pesado = M.hardTime
	p.vx = p.vx * 0.35
	Sonido.play("pisada")
	Juego.shake(2.5)
	VFX.quake(p.x, p.y, 20, 0.15)
	Pintor.v.land = 0.2
	if Juego.camp:
		Sentidos.ruido(p.x, p.y, 150, "golpe")
	return true

# Pulsaciones adelantadas: el culatazo mientras vuelve el brazo, el tiro mientras se cambia de arma, el lazo mientras se recoge
static func apunta(p = null, k = null):
	p.set("q" + k, MConfig.CFG.moves.buffer)

static func toma(p = null, k = null):
	if not JS.gt(p.get("q" + k), 0):
		return false
	p.set("q" + k, 0)
	return true

