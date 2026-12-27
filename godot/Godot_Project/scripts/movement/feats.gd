class_name Feats
extends RefCounted
## MAÑAS. Lo que pasa al juntar las piernas con la pólvora: inercia, rasantes, coces a la pared, plomadas y lo demás.
## Ninguna se compra: están siempre ahí y se apuntan en la alforja la primera vez que salen.
# «Feats» en js/manas.js

# [nombre, cómo se hace, lo que se dice de ella antes de encontrarla]
static var LIST
static var told = {}
static var got:
	get:
		return _get_got()


static func _arranca():
	LIST = {
		inercia = [
			"Inercia", "Salta en mitad de un dash. Conservas toda la carrera y ganas un poco más. Encadenándolos, cada salto suma.",
			"Un dash no se acaba si no lo dejas acabar.",
		],
		rasante = [
			"Rasante", "Dash en diagonal contra el suelo y salto al rozarlo: sales disparado a ras de tierra y recuperas parte de la espuela.",
			"La tierra también empuja, si le entras de lado.",
		],
		derrape = [
			"Derrape", "Con carrera, mantén {KeyS} en el suelo. Pasas por debajo de las balas y barres las piernas de quien pilles.",
			"Correr agachado es de cobardes. De cobardes vivos.",
		],
		coz = [
			"Coz de pólvora", "En el aire, pegado a una pared, dispárale. El retroceso te despide hacia el otro lado. La misma pared cede menos cada vez.",
			"Una pared es un enemigo muy ancho: dispárale también.",
		],
		plomada = [
			"Plomada", "Cayendo, dispara hacia abajo con la escopeta. Bajas como un ancla y revientas el suelo. Cuanto más alto, peor para ellos.",
			"La escopeta pesa. Úsala de peso.",
		],
		rebote = ["Rebote", "Salta justo al clavar una plomada: el golpe te devuelve más arriba de lo que saltas.", "Todo lo que cae fuerte quiere volver a subir."],
		estampida = ["Estampida", "Haz un dash justo al clavar una plomada. La altura se convierte en carrera.", "La caída es carrera mal orientada."],
		pisoton = [
			"Pisotón", "Salta cuando tengas a alguien justo debajo de las botas. No gasta el doble salto y te devuelve una espuela.",
			"Hay cabezas que son escalones.",
		],
		embestida = ["Embestida", "Culatazo en mitad de un dash o con mucha carrera. Pega más cuanto más deprisa vayas.", "La culata pesa lo mismo. Tú, corriendo, no."],
		pogo = [
			"Culatazo a plomo", "En el aire, mantén {KeyS} y da un culatazo: rebotas en lo que haya debajo, sean cabezas o pinchos.",
			"Con la culata por delante se puede caer sobre cualquier cosa.",
		],
		honda = ["Honda", "Suelta el lazo a medio camino con un salto. Te llevas toda la velocidad del tirón.", "El lazo no hay por qué recogerlo hasta el final."],
		contramarcha = [
			"Contramarcha", "Dispara el fusil en mitad de un dash: el culatazo te devuelve por donde venías.", "El fusil opina sobre la dirección en la que vas.",
		],
		palanca = [
			"Palanca en marcha", "Con carrera o derrapando, la carabina se amartilla sola casi al instante.",
			"Una carabina se trabaja mejor sin parar de moverse.",
		],
		acopio = [
			"Bala de rasante", "Haz una rasante o un derrape con el revólver o la escopeta abiertos: el tirón asienta una bala fina.",
			"Con el tambor abierto, el polvo del camino hace cosas raras.",
		],
		agarre = [
			"Uñas", "En el aire, empuja contra una pared y las botas se agarran un rato. Salta para despedirte de ella. La misma pared cansa.",
			"Las paredes no son de fiar. Pero algo sujetan.",
		],
		recogida = [
			"Recogida", "Si caes de muy alto, llega al suelo con {KeyS} y una dirección: ruedas en vez de clavarte, y sales con carrera.",
			"De las caídas largas no se levanta uno. Se sale rodando.",
		],
		contra = [
			"Contra", "Da el culatazo justo cuando te llega un golpe marcado en ámbar. Lo paras en seco, y lo siguiente que le hagas a ése vale el doble.",
			"El que pega primero enseña la mandíbula.",
		],
		devuelta = [
			"Devuelta limpia", "Culatazo en el último instante contra una bala: vuelve más deprisa, más fuerte y busca a quien la mandó.",
			"Hay balas con remite.",
		],
		carambola = [
			"Carambola", "Las balas rebotan en el hierro, y en la piedra si les entran de refilón. Dale a alguien de rebote.",
			"El camino recto lo está mirando todo el mundo.",
		],
		estampado = [
			"Estampado", "Manda a alguien por los aires contra una pared, o contra otro. El segundo golpe lo pone la pared.",
			"Los sitios estrechos también pegan.",
		],
		relevo = [
			"Relevo", "El arma que abre no es la que cierra: la carabina señala, el fusil abolla la chapa, el lazo levanta. Cambia y remata con otra.",
			"Cuatro armas son una sola, si no te paras a pensar.",
		],
		barreno = [
			"Salto de pólvora", "Tus propias explosiones te lanzan sin hacerte daño. Clava un barreno y ponte encima.",
			"Si vas a volar una cosa, vuela con ella.",
		],
	 }


static func _get_got():
	return LIST.keys().filter(func(k = null): return Feats.known(k))

static func known(id = null):
	return not not Campana.S.get("flags").get("mana:" + id) if Juego.camp else not not told.get(id)

# Sale una maña: puntúa como estilo y, la primera vez, se anuncia
static func did(id = null, pts = 10):
	if pts == null:
		pts = 10
	Juego.style(id, pts)
	if Feats.known(id):
		return
	if Juego.camp:
		Campana.S.get("flags")["mana:" + id] = true
		Campana.dirty = true
	told[id] = true
	Interfaz.news("Maña nueva", JS.at(LIST.get(id), 0), Teclas.text(JS.at(LIST.get(id), 1)))

static func pose(p = null, a = null, t = null):
	p.trick = {"a": a, "t": t, "max": t}

static func reset(p = null):
	p.dive = null
	p.trick = null
	p.slide = 0
	p.wave = 0
	p.bump = 0
	p.wallN = 0
	p.wallSide = 0
	p.steer = 0
	Soltura.reset(p)

static func sign_(p = null, dir = null):
	var _t = sign(p.vx)
	var _t2 = _t if _t else dir
	return _t2 if _t2 else p.face

static func tick(p = null, dt = null):
	for k in ["wave", "bump", "steer", "dashBuf", "dashEnd", "crash", "ram", "slideCd"]:
		p.set(k, max(0, (p.get(k) if p.get(k) else 0) - dt))
	if not p.whipT > 0:
		p.whipDown = false
	var _si = p.trick != null
	if _si:
		p.trick.t = p.trick.get("t") - dt
		_si = p.trick.get("t") <= 0
	if _si:
		p.trick = null
	if p.ground:
		p.wallN = 0
		p.wallSide = 0
		p.flowT = max(0, (p.flowT if p.flowT else 0) - dt)
	else:
		p.flowT = MConfig.CFG.moves.grace
	# Estela: la inercia se ve
	var v = abs(p.vx)
	if v > MConfig.CFG.moves.show and not p.dead and JS.azar() < dt * (v - 200) * 0.12:
		FX.add(p.x - sign(p.vx) * 6, p.y - MWorld.rnd(3, 24), -p.vx * 0.12, MWorld.rnd(-14, 6), 0.26, MWorld.pick([MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[3], MArtPalette.PAL.sand[3]]), 2, 0)

# --- Dash ---
static func dash(p = null, dx = null, dy = null, n = null):
	var P = MConfig.CFG.player
	var M = MConfig.CFG.moves
	var s = sign(dx)
	var was = abs(p.vx) if s and sign(p.vx) == s else 0
	if dy > 0 and dx and p.drop > 0 and p.y - p.dropY < 9 and JS.ge(p.y, p.dropY):
		p.y = p.dropY
		p.drop = 0
	p.dashV = min(M.cap, was)
	p.dashX = s
	p.dashDown = dy > 0 and not not dx
	p.vx = s * min(M.cap, max(abs(dx / n) * P.dashSpeed, was))
	p.vy = dy / n * P.dashSpeed * 0.85
	if dy > 0 and not dx:
		p.drop = P.dashTime
	p.dive = null
	if p.bump > 0 and dx:
		p.vx = s * min(M.cap, P.dashSpeed + 40 + p.bumpK * 100)
		p.dashV = abs(p.vx)
		p.bump = 0
		Feats.did("estampida", 20)
		VFX.streaks(p.x, p.y - 8, PI if s > 0 else 0, 0.3, 9, 130, MArtPalette.PAL.ember[3], 0.24)
		Sonido.play("rasante")

# Al acabar, un dash nunca te deja más lento de lo que ibas
static func dashDone(p = null):
	p.vx = sign(p.vx) * max(abs(p.vx) * MConfig.CFG.player.dashKeep, p.dashV if p.dashV else 0)
	p.vy *= 0.4
	p.dashEnd = MConfig.CFG.moves.late

# Dash en diagonal que toca suelo: la bajada se vuelve carrera
static func skim(p = null):
	if not p.dashDown or not p.ground:
		return
	p.dashDown = false
	p.wave = MConfig.CFG.moves.window + max(0, p.dashT)
	p.vx = p.dashX * max(abs(p.vx), MConfig.CFG.player.dashSpeed)
	p.dashV = max(p.dashV, 300)
	Sonido.play("derrape")
	VFX.puff(p.x, p.y, 5, -p.dashX)
	Feats.seat(p)

# El tirón asienta una bala fina si el arma va abierta
static func seat(p = null):
	var g = p.gun
	if g.state != "open" or g.kind != "revolver" and g.kind != "recortada":
		return
	var k = g.ch.find(MRevolver.EMPTY)
	if k < 0:
		k = g.ch.find(MRevolver.SPENT)
	if k < 0:
		return
	JS.put(g.ch, k, MRevolver.FINE)
	g.idx = k if g.kind == "revolver" else g.idx
	g.since = 0
	g.chain += 1
	g.emit.call("insert", { fine = true, chain = g.chain })
	Feats.did("acopio", 14)

# --- Saltos. Devuelve true si el salto ya se ha gastado aquí ---
static func jump(p = null, dir = null):
	var P = MConfig.CFG.player
	var M = MConfig.CFG.moves
	var base = p.ground or p.coyote > 0
	var s = p.dashX if p.dashX else Feats.sign_(p, dir)
	var _f_go = func(vx = null, vy = null):
		p.vx = MWorld.clamp(vx, -M.cap, M.cap)
		p.vy = vy
		p.dashT = 0
		p.dashEnd = 0
		p.ground = false
		p.coyote = 0
		p.jumpBuf = 0
		p.cut = true
		p.slide = 0
	var go = _f_go
	if p.hook != null:
		if p.hook.get("t", NAN) < 0.07:
			return true
		var h = p.hook
		p.hook = null
		go.call(p.vx * 1.12, min(p.vy, -P.jump * 0.8))
		p.airJumps = 1 if Juego.skills.get("jump") else 0
		Feats.pose(p, "boost", 0.3)
		Sonido.play("rasante")
		VFX.streaks(p.x, p.y - 14, atan2(-p.vy, -p.vx), 0.3, 7, 90, MArtPalette.PAL.sand[4], 0.2, false)
		Feats.did("honda", 16)
		return true
	if base and p.wave > 0:
		go.call(s * max(abs(p.vx), P.dashSpeed) + s * M.wave, -P.jump * M.waveJump)
		p.wave = 0
		p.dashes = min(p.maxDash, p.dashes + M.refund)
		Feats.pose(p, "wave", 0.36)
		Sonido.play("rasante")
		VFX.streaks(p.x, p.y - 4, PI if s > 0 else 0, 0.22, 10, 140, MArtPalette.PAL.sand[4], 0.24)
		VFX.puff(p.x, p.y, 7, -s)
		Feats.did("rasante", 14)
		return true
	if base and p.bump > 0:
		var k = p.bumpK
		go.call(p.vx, -P.jump * (1.2 + k * 0.18))
		p.bump = 0
		p.cut = false
		p.airJumps = 1 if Juego.skills.get("jump") else 0
		Feats.pose(p, "boost", 0.34)
		Sonido.play("jump2")
		VFX.jump(p, true)
		VFX.streaks(p.x, p.y, PI / 2.0, 0.5, 8, 80, MArtPalette.PAL.ember[3], 0.2)
		Feats.did("rebote", 16)
		return true
	if not base:
		var e = Feats.under(p)
		if e:
			go.call(p.vx, -P.jump * 0.96)
			p.dive = null
			p.dashes = min(p.maxDash, p.dashes + 1)
			p.airJumps = max(p.airJumps, 1 if Juego.skills.get("jump") else 0)
			Feats.pose(p, "stomp", 0.28)
			e.damage(9, { dir = p.face, melee = true, x = e.x, y = e.y - e.h })
			e.stun = max(e.stun if e.stun else 0, 0 if MEnemies.KINDS.get(JS.k(e.kind)).get("boss") else 0.45)
			Sonido.play("thud")
			Juego.freeze(0.04)
			VFX.burst(e.x, e.y - e.h, 18, [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]], 0.12, 8, 1.4)
			Feats.did("pisoton", 16)
			return true
	if not base and Soltura.jump(p, dir):
		return true
	# salto adelantado: espera a tocar tierra
	if not base and p.dashDown and p.dashT > 0 and Feats.suelo_(p, 30):
		return true
	var dashed = p.dashT > 0 or p.dashEnd > 0
	if dashed and p.dashX and (base or p.airJumps > 0):
		# salto en mitad de un dash
		var v = max(abs(p.vx), MConfig.CFG.player.dashSpeed * 0.94)
		if not base:
			p.airJumps -= 1
		go.call(p.dashX * (v + (M.flow if base else 0)), -P.jump * (1 if base else 0.94))
		Feats.pose(p, "boost", 0.3)
		VFX.jump(p, not base)
		Sonido.play("jump" if base else "jump2")
		VFX.streaks(p.x, p.y - 12, PI if p.dashX > 0 else 0, 0.25, 6, 90, MArtPalette.PAL.bone[4], 0.18, false)
		if base:
			Feats.did("inercia", 8)
		return true
	if base and p.slide > 0:
		go.call(p.vx + s * 24, -P.jump)
		Feats.pose(p, "boost", 0.26)
		VFX.jump(p, false)
		Sonido.play("jump")
		return true
	return false

static func suelo_(p = null, n = null):
	for d in range(1, n + 1, 5):
		for h in [-p.w / 2.0, p.w / 2.0]:
			if Mundo.solidPx(p.x + h, p.y + d) or Mundo.isPlat(floori((p.x + h) / MWorld.T), floori(float(p.y + d) / MWorld.T)):
				return true
	return false

# Quién hay justo bajo las botas
static func under(p = null, reach = 24):
	if reach == null:
		reach = 24
	return null if p.vy < -120 else JS.busca(Juego.enemies, func(e = null): return not e.dead and not e.under and not e.asleep and not e.rising > 0 and not JS.eq(e.kind, "dummy") and not (MEnemies.KINDS.get(JS.k(e.kind)).get("ghost") and not e.solid) and abs(e.x - p.x) < e.w / 2.0 + 11 and JS.gt(p.y, e.y - e.h - reach) and JS.lt(p.y, e.y - e.h * 0.45))

# --- Suelo: derrape ---
static func ground(p = null, dir = null, dt = null):
	var v = abs(p.vx)
	var M = MConfig.CFG.moves
	var want = Entrada.held("KeyS", "ArrowDown") and not p.drinking and not p.still > 0 and not p.roped > 0
	if not p.slide > 0:
		if not want or not p.ground or p.dashT > 0 or v < 140 or p.slideCd > 0:
			return false
		p.slide = 0.01
		p.slid = {}
		p.vx = sign(p.vx) * max(v, M.slide)
		Sonido.play("derrape")
		VFX.puff(p.x, p.y, 4, -sign(p.vx))
		Feats.seat(p)
	if not want or not p.ground or p.dashT > 0 or v < 90 or dir and dir != sign(p.vx):
		p.slide = 0
		p.slideCd = 0.35
		return false
	p.slide += dt
	if p.slide > 0.12 and p.slide - dt <= 0.12:
		Feats.did("derrape", 6)
	p.vx = MWorld.approach(p.vx, 0, (M.slideDrag * 0.7 if v > 380 else M.slideDrag) * dt)
	if not Entorno.on and JS.azar() < dt * 40:
		FX.add(p.x - sign(p.vx) * 5, p.y - 1, -p.vx * 0.2, MWorld.rnd(-60, -10), 0.35, MWorld.pick([MArtPalette.PAL.sand[3], MArtPalette.PAL.earth[4]]), 2, 160)
	for e in Juego.enemies:
		if not e.dead and not e.under and not e.asleep and not e.rising > 0 and not p.slid.has(e) and abs(e.x - p.x) < e.w / 2.0 + 11 and abs(e.y - p.y) < 14:
			JS.mete(p.slid, e, true)
			e.damage(8, { dir = sign(p.vx), melee = true, x = e.x, y = e.y - 6 })
			if not MEnemies.KINDS.get(JS.k(e.kind)).get("heavy") and not MEnemies.KINDS.get(JS.k(e.kind)).get("boss") and not JS.eq(e.kind, "dummy"):
				e.vx = sign(p.vx) * 60
				e.vy = -170
				e.ground = false
				e.stun = max(e.stun if e.stun else 0, 0.6)
			p.inv = max(p.inv, 0.12)
			Sonido.play("thud")
			Juego.freeze(0.03)
			Juego.style("barrido", 10)
	return true

# Cuánto ocupa el cuerpo para una bala
static func tall(p = null):
	return 12 if p.slide > 0 else p.h

# --- Retroceso: aquí se cruzan las armas con las piernas ---
static func recoil(p = null, a = null, W = null, _p = null):
	var both = JS.g(_p, "both")
	var burst = JS.g(_p, "burst")
	var up = JS.g(_p, "up")
	var dx = cos(a)
	var dy = sin(a)
	var k = p.gun.kind
	var r = W.get("air", NAN) * (1.5 if both else 1) * (1.5 if up else 1)
	var side = sign(dx)
	if k == "carabina" and p.gun.lever > 0 and (p.slide > 0 or abs(p.vx) > 270):
		p.gun.lever = min(p.gun.lever, 0.17)
		Feats.did("palanca", 6)
	if k == "fusil" and p.dashT > 0 and abs(dx) > 0.5 and p.dashX == side:
		p.vx = -side * max(abs(p.vx) * 0.9, 380)
		p.vy = min(p.vy, -190)
		p.dashT = 0
		p.dashX = -side
		p.ground = false
		p.inv = max(p.inv, 0.14)
		Feats.pose(p, "back", 0.36)
		VFX.streaks(p.x, p.y - 14, 0 if side > 0 else PI, 0.3, 8, 110, MArtPalette.PAL.ember[3], 0.2)
		Feats.did("contramarcha", 20)
		return
	if p.ground and not (p.dashT > 0 and p.dashX):
		if W.get("push", NAN) > 1.5 and not burst:
			p.vx = p.vx - dx * (r * 0.7 if p.slide > 0 and side != sign(p.vx) else 60)
		return
	if not burst and abs(dx) > 0.42 and dy < 0.86:
		var w = Feats.wall(p, side)
		if w:
			return Feats.kick(p, side, W, up)
	if k == "recortada" and not burst and dy > 0.72 and not p.ground and p.vy > MConfig.CFG.moves.diveAt:
		return Feats.dive(p, both)
	p.vx = MWorld.clamp(p.vx - dx * r * 0.6, -MConfig.CFG.moves.cap, MConfig.CFG.moves.cap)
	if dy > 0.3:
		p.vy = min(p.vy, 40) - dy * r

static func wall(p = null, side = null):
	var x = p.x + side * p.w / 2.0
	for h in [5, 14, 22]:
		for d in range(1, MConfig.CFG.moves.wall + 1, 3):
			if Mundo.solidPx(x + side * d, p.y - h):
				return true
	return false

# Coz: disparar a la pared de al lado despide como un salto de pared
static func kick(p = null, side = null, W = null, up = null):
	var M = MConfig.CFG.moves
	p.wallN = p.wallN + 1 if p.wallSide == side else 0
	p.wallSide = side
	var f = JS.at(M.fade, min(p.wallN, M.fade.size() - 1))
	var in_ = p.crashV if p.crash > 0 else 0
	p.vx = -side * min(M.cap, max(M.kick + W.get("air", NAN) * 0.35, in_ * 0.95))
	if f > 0:
		p.vy = min(p.vy, -(M.kickUp + W.get("air", NAN) * 0.22 * (1.4 if up else 1)) * f)
	p.dashT = 0
	p.dashX = -side
	p.dashEnd = 0
	p.dive = null
	p.cut = false
	p.steer = 0.16
	p.steerX = side
	p.dashes = min(p.maxDash, p.dashes + (0 if p.wallN else 0.5))
	Feats.pose(p, "kick", 0.34)
	p.trick.side = side
	var x = p.x + side * 9
	var y = p.y - 13
	Sonido.play("coz")
	Juego.shake(3)
	VFX.burst(x, y, 24, [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]], 0.13, 9)
	VFX.puff(x, y, 6, -side)
	VFX.streaks(x, y, PI if side > 0 else 0, 0.7, 7, 80, MArtPalette.PAL.ember[3], 0.18)
	Scenery.splat((x + side * 3) * MArtPixel.A, y * MArtPixel.A, 10, MArtPalette.PAL.ink)
	Feats.did("coz", 14)

# Plomada: escopeta hacia abajo mientras se cae
static func dive(p = null, both = null):
	var n = p.dive.get("n", NAN) + 1 if p.dive != null else 2 if both else 1
	p.dive = { y = p.dive.get("y") if p.dive != null else p.y, n = n, t = 0 }
	p.vy = max(p.vy, MConfig.CFG.moves.diveV * (1.12 if n > 1 else 1))
	p.vx = p.vx * 0.45
	p.dashT = 0
	p.dashV = 0
	p.cut = false
	Sonido.play("plomada")
	VFX.streaks(p.x, p.y - 16, -PI / 2.0, 0.35, 9, 110, MArtPalette.PAL.bone[4], 0.22, false)

static func diving(p = null, dt = null):
	var d = p.dive
	d.t = d.get("t") + dt
	p.vy = min(MConfig.CFG.moves.diveMax, p.vy + 1800 * dt)
	if Entrada.held("KeyS", "ArrowDown"):
		p.drop = max(p.drop, 0.04)
	if JS.azar() < dt * 70:
		FX.add(p.x + MWorld.rnd(-7, 7), p.y - MWorld.rnd(0, 20), 0, -MWorld.rnd(80, 200), 0.22, MWorld.pick([MArtPalette.PAL.ember[3], MArtPalette.PAL.bone[4]]), 2, 0)
	var e = JS.busca(Juego.enemies, func(e2 = null): return not e2.dead and not e2.under and not e2.asleep and not e2.rising > 0 and not (MEnemies.KINDS.get(JS.k(e2.kind)).get("ghost") and not e2.solid) and abs(e2.x - p.x) < e2.w / 2.0 + 9 and JS.gt(p.y, e2.y - e2.h - 4) and JS.lt(p.y - p.h, e2.y))
	if e:
		Feats.slam(p, e)

static func slam(p = null, on = null):
	var d = p.dive
	var h = p.y - d.get("y", NAN)
	var k = MWorld.clamp(h / 170.0, 0, 1)
	var rad = 38 + k * 26 + (10 if d.get("n", NAN) > 1 else 0)
	var x = p.x
	var y = p.y
	p.dive = null
	p.bump = 0.24
	p.bumpK = k
	p.inv = max(p.inv, 0.16)
	p.vx = p.vx * 0.5
	Feats.pose(p, "slam", 0.26)
	var dmg = (24 + k * 34) * (1.45 if d.get("n", NAN) > 1 else 1) * (1 + Campana.S.get("temple", 0) * TEMPLE.dmg if Juego.camp else 1)
	for e in Juego.enemies:
		if not e.dead and not e.under and not e.asleep and not e.rising > 0 and JS.hypot(e.x - x, (e.y - y) * 1.3) < rad + e.w / 2.0:
			e.damage(dmg * 1.3 if e == on else dmg, { dir = -1 if JS.lt(e.x, x) else 1, blast = true, x = e.x, y = e.y - 8 })
			if not e.dead and not MEnemies.KINDS.get(JS.k(e.kind)).get("heavy") and not MEnemies.KINDS.get(JS.k(e.kind)).get("boss") and not JS.eq(e.kind, "dummy"):
				e.vy = -190 - k * 90
				var _t = sign(e.x - x)
				e.vx = (_t if _t else 1) * 90
				e.ground = false
				e.stun = max(e.stun if e.stun else 0, 0.7)
	for b in Mundo.barrels if Mundo.barrels != null else []:
		if b.get("on") and not b.get("fuse") and JS.hypot(b.get("x", NAN) - x, b.get("y", NAN) - y) < rad:
			b.fuse = 0.12
	if Juego.camp:
		Campana.blastTiles(x, y + 6, rad * 0.6)
	if on:
		p.vy = -250
		p.ground = false
	Sonido.play("porrazo")
	Juego.shake(4 + k * 4)
	Juego.freeze(0.04 + k * 0.03)
	VFX.quake(x, y, rad, k)
	Feats.did("plomada", 18)

# Una explosión propia empuja
static func blown(x = null, y = null, rad = null, mine = null):
	var p = Juego.player
	var dx = p.x - x
	var dy = p.y - 13 - y
	var _t = JS.hypot(dx, dy)
	var d = _t if _t else 1
	if p.dead or d > rad * 1.15:
		return
	var f = 470 * (1 - float(d) / rad * 0.4)
	p.vx = MWorld.clamp(p.vx + float(dx) / d * f * 0.8, -MConfig.CFG.moves.cap, MConfig.CFG.moves.cap)
	p.vy = min(p.vy, 0) + min(-150, float(dy) / d * f)
	p.ground = false
	p.dive = null
	p.cut = false
	Feats.pose(p, "boost", 0.4)
	if mine:
		Feats.did("barreno", 20)

# --- Culatazo ---
static func whip(p = null, dir = null):
	var v = abs(p.vx)
	if not p.ground and Entrada.held("KeyS", "ArrowDown") and p.dashT <= 0:
		p.whipDown = true
		return
	if p.dashT > 0 or v > 300:
		p.ram = 0.2
		p.ramK = 1 + MWorld.clamp((v - 180) / 330.0, 0.25, 1.3)
		p.whipT = 0.18
		if p.dashT > 0 and p.dashX:
			p.whipDir = p.dashX
		else:
			p.whipDir = sign(p.vx)
		Feats.pose(p, "ram", 0.26)
		VFX.streaks(p.x + p.whipDir * 12, p.y - 14, PI if p.whipDir > 0 else 0, 0.3, 6, 80, MArtPalette.PAL.bone[4], 0.16, false)

static func rammed(p = null, e = null):
	Feats.did("embestida", 16)
	p.dashes = min(p.maxDash, p.dashes + 0.5)
	if not e.dead and not MEnemies.KINDS.get(JS.k(e.kind)).get("heavy") and not MEnemies.KINDS.get(JS.k(e.kind)).get("boss") and not JS.eq(e.kind, "dummy"):
		e.vx = p.whipDir * 330
		e.vy = -190
		e.ground = false
		e.stun = max(e.stun if e.stun else 0, 0.6)
	Juego.shake(5)
	VFX.streaks(e.x, e.y - e.h / 2.0, 0 if p.whipDir > 0 else PI, 0.5, 8, 110, MArtPalette.PAL.ember[3], 0.2)

static func bounce(p = null):
	p.vy = -MConfig.CFG.player.jump * 0.92
	p.cut = false
	p.ground = false
	p.dive = null
	p.airJumps = max(p.airJumps, 1 if Juego.skills.get("jump") else 0)
	p.whipDown = false
	p.whipT = 0
	Feats.pose(p, "stomp", 0.24)
	Feats.did("pogo", 12)

# --- Comodidad: esquinas que no frenan ---
static func corners(p = null, dt = null):
	var hw = p.w / 2.0
	var W = Mundo
	if p.vy < 0 and not p.hook != null:
		var y = p.y + p.vy * dt
		if W.boxHits(p.x - hw, y - p.h, p.x + hw, p.y - 0.01) and not W.boxHits(p.x - hw, p.y - p.h + 0.01, p.x + hw, p.y - 0.01):
			for n in range(1, MConfig.CFG.moves.nudge + 1):
				for s in [-1, 1] if JS.lt(p.vx, 0) else [1, -1]:
					if not W.boxHits(p.x + s * n - hw, y - p.h, p.x + s * n + hw, p.y - 0.01):
						p.x = p.x + s * n
						return
	if p.vx and (p.dashT > 0 or abs(p.vx) > 240):
		var x = p.x + p.vx * dt
		if W.boxHits(x - hw, p.y - p.h + 0.01, x + hw, p.y - 0.01):
			p.crash = 0.14
			p.crashV = abs(p.vx)
			if not p.ground or p.dashT > 0:
				for n2 in range(1, MConfig.CFG.moves.step + 1):
					if not W.boxHits(x - hw, p.y - n2 - p.h, x + hw, p.y - n2 - 0.01) and not W.boxHits(p.x - hw, p.y - n2 - p.h, p.x + hw, p.y - n2 - 0.01):
						p.y = p.y - n2
						if p.vy > 0:
							p.vy = 0
						return

# La lista, para la alforja
static func view():
	var _f = func(_p = null):
		var k = JS.at(_p, 0)
		var _d = JS.at(_p, 1)
		var n = JS.at(_d, 0)
		var how = JS.at(_d, 1)
		var hint = JS.at(_d, 2)
		var on = Feats.known(k)
		return MUiKit.el("li", "on" if on else "", Iconos.el("bota" if on else "candado", "bronce" if on else "gris"), MUiKit.el("span", "", MUiKit.el("b", "", n if on else "Sin descubrir"), Teclas.text(how) if on else hint))
	return JS.v(MUiKit.el, ["ul", "mods manas"] + JS.entradas(LIST).map(_f))

