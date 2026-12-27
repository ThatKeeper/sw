class_name Jugador
extends RefCounted
# «Player» en js/player.js

var x
var y
var inv = 0
var dead = false
var muzzle = 0
var aim = 0
var dashT = 0
var vx
var vy = 0
var roped = 0
var gun
var duel = 0
var coins = 0
var ground = false
var dive
var cut = false
var pesado = 0
var slide = 0
var whipT = 0
var guns
var dashes = 0
var still = 0
var face = 0
var swap = 0
var flaskT = 0
var lassoCd = 0
var combo = 0
var comboT = 0
var fresh = 0
var stepD = 0
var holster = false
var calm = 0
var drawT = 0
var mx0 = 0
var my0 = 0
var kick = 0
var hurtT = 0
var coyote = 0
var jumpBuf = 0
var drop = 0
var whipCd = 0
var flash = 0
var handT = 0
var blessT = 0
var fanT = 0
var fanHold = 0
var guard = 0
var onPlat = false
var dropY
var embargo
var dashBuf = 0
var hook
var dashN = 0
var drinking = false
var flowT = 0
var steer = 0
var steerX = 0
var airJumps = 0
var spin = 0
var dashEnd = 0
var fallV = 0
var bump = 0
var run = 0
var gunAng = 0
var gunDist = 0
var hp = 0
var maxHp = 0
var gulped = false
var flaskMax = 0
var pour = 0
var pourV = 0
var rope
var whipDone
var whipOpen = false
var whipDir = 0
var whipDown = false
var ram = 0
var ramK = 0
var trick
var h = 0
var w = 0
var sobre
var id
var hand
var under
var wall = 0
var wave = 0
var wallN = 0
var wallSide = 0
var crash = 0
var slideCd = 0
var dashV = 0
var dashX = 0
var dashDown = false
var bumpK = 0
var slid
var crashV = 0
var agarre = 0
var agarreT = 0
var fatiga = 0
var pared = 0
var paredT = 0
var alto
var qlazo = 0
var qtiro = 0
var qgolpe = 0
var noGrav
var maxDash:
	get:
		return _get_maxDash()
var sx:
	get:
		return _get_sx()
var sy:
	get:
		return _get_sy()
var sipTime:
	get:
		return _get_sipTime()
var sipHeal:
	get:
		return _get_sipHeal()


func _get_maxDash():
	var P = MConfig.CFG.player
	return P.dashMax if Juego.camp and Campana.up("espuela") or Asist.dash == 1 else P.dashCharges

func _get_sx():
	return x + face

func _get_sy():
	return y - 18

func _get_sipTime():
	return MConfig.CFG.flask.time * (0.67 if Campana.up("licor") else 1)

func _get_sipHeal():
	return MConfig.CFG.flask.heal + (15 if Campana.up("licor") else 0) + Campana.count("solera:") * 10 + (25 if Exped.done("eclipse") else 0)

func _init(x2 = null, y2 = null):
	var P = MConfig.CFG.player
	JS.asigna(self, [{
		x = x2, y = y2, w = P.w, h = P.h, vx = 0, vy = 0, face = 1, hp = P.hp, maxHp = P.hp, ground = true, drop = 0, coyote = 0, jumpBuf = 0, airJumps = 0,
		dashT = 0, dashes = P.dashCharges, inv = 0, whipT = 0, whipCd = 0, hurtT = 0, kick = 0, flash = 0, run = 0, aim = 0, gunAng = 0, gunDist = 9,
		handT = 0, spin = 0, dead = false,
	 }])
	self.gun = Revolver.new(func(ev = null, d = null): return self.onGun(ev, d))
	self.guns = { revolver = gun }
	self.swap = 0
	self.flaskT = 0
	self.lassoCd = 0
	self.combo = 0
	self.comboT = 0
	self.fresh = 0
	self.stepD = 0
	Feats.reset(self)

func draw(kind = null):
	var g = guns.get(JS.k(kind))
	if not g or g == gun or Ojo.on:
		return
	if gun.state != "closed" and gun.latchRelease:
		gun.slam()
	Wheel.last = gun.kind
	self.gun = g
	g.cool = max(g.cool, 0.1)
	self.swap = 0.16
	self.fresh = 1
	self.twirl(JS.eq(kind, "revolver"))
	Hud.rot = null
	Sonido.play("desenfunda")
	Interfaz.weapon(kind)

func twirl(on = true):
	if on == null:
		on = true
	self.holster = false
	self.calm = 0
	self.drawT = MConfig.CFG.gun.draw if on else 0
	if on:
		Sonido.play("giro")

func holsters(dt = null, m = null):
	var g = gun
	var moved = JS.hypot(Entrada.mx - (mx0 if mx0 != null else Entrada.mx), Entrada.my - (my0 if my0 != null else Entrada.my))
	if moved > 14:
		self.mx0 = Entrada.mx
		self.my0 = Entrada.my
	if self.mx0 == null:
		self.mx0 = Entrada.mx
	if self.my0 == null:
		self.my0 = Entrada.my
	var busy = g.kind != "revolver" or g.state != "closed" or g.fan or kick > 0.2 or whipT > 0 or hurtT > 0 or Juego.fighting or Ojo.on or moved > 14 or Entrada.held("Mouse0", "KeyR") or Juego.enemies.any(func(e = null): return e.alert and not e.dead and not JS.eq(e.kind, "dummy"))
	self.calm = 0 if busy else (calm if calm else 0) + dt
	if holster and busy:
		self.twirl(g.state == "closed" and kick < 0.2 and not Entrada.held("Mouse0"))
	elif calm > 4 and not holster:
		self.holster = true
		Sonido.play("enfunda")

func update(dt = null):
	var P = MConfig.CFG.player
	var I = Entrada
	for k in [
		"coyote", "jumpBuf", "drop", "inv", "whipT", "whipCd", "hurtT", "flash", "handT", "swap", "lassoCd", "comboT", "fresh", "roped", "duel", "blessT",
		"still", "drawT", "fanT", "fanHold", "guard",
	]:
		self.set(k, max(0, (self.get(k) if self.get(k) else 0) - dt))
	self.kick *= pow(0.0008, dt)
	var m = Juego.mouse()
	if not Wheel.on:
		self.aim = Aid.aim(self, atan2(m.get("y", NAN) - sy, m.get("x", NAN) - sx))
	if not Wheel.on and abs(m.get("x", NAN) - x) > 2:
		self.face = 1 if JS.gt(m.get("x"), x) else -1
	self.sip(dt)
	var bound = roped > 0 or duel > 0 or still > 0
	var dir = 0 if bound else int(I.held("KeyD", "ArrowRight")) - int(I.held("KeyA", "ArrowLeft"))
	Feats.tick(self, dt)
	Soltura.tick(self, dir, dt)
	if duel > 0:
		I.take("Space", "KeyW", "ArrowUp", "ShiftLeft", "ShiftRight", "KeyS", "ArrowDown")
	if I.take("Space", "KeyW", "ArrowUp"):
		self.jumpBuf = P.jumpBuffer
	if I.take("KeyS", "ArrowDown") and onPlat:
		self.dropY = y
		self.drop = 0.16
		self.y = self.y + 1
	# Dash en ocho direcciones
	var _si = embargo != null
	if _si:
		embargo.t = embargo.get("t") - dt
		_si = embargo.get("t") <= 0
	if _si:
		self.embargo = null
	self.dashes = min(maxDash, dashes + dt / P.dashRegen * Otra.regen * (1.5 if Juego.camp and Campana.up("galope") else 1) * (1 if dashT > 0 else P.dashGround if ground else P.dashAir))
	if I.take("ShiftLeft", "ShiftRight"):
		self.dashBuf = P.dashBuffer
	if dashBuf > 0 and not bound and dashes >= 1 and dashT <= 0:
		self.stopSip()
		self.dashBuf = 0
		var dx = dir
		var dy = int(I.held("KeyS", "ArrowDown")) - int(I.held("KeyW", "ArrowUp"))
		if not dx and not dy:
			dx = face
		var n = JS.hypot(dx, dy)
		self.hook = null
		if JS.lt(Asist.dash, 2):
			self.dashes -= 1
		self.dashN = (dashN if dashN else 0) + 1
		self.dashT = P.dashTime
		self.inv = max(inv, P.dashInv)
		Feats.dash(self, dx, dy, n)
		self.slide = 0
		Sonido.play("dash")
		VFX.dash(self)
		if gun.state != "closed":
			Juego.style("dash", 4)
	if hook != null:
		self.reel(dt, dir)
	elif dashT > 0:
		if Juego.camp and Campana.up("sombra"):
			for e in Juego.enemies:
				if not e.dead and not e.rising > 0 and e.shadow != dashN and abs(e.x - x) < e.w / 2.0 + 9 and abs(e.y - y) < 30:
					e.shadow = dashN
					var _t = sign(vx)
					e.damage(12, { dir = _t if _t else 1, melee = true, x = e.x, y = e.y - 12 })
		self.dashT -= dt
		if dashT <= 0:
			Feats.dashDone(self)
	elif dive != null:
		Feats.diving(self, dt)
	elif Feats.ground(self, dir, dt):
		self.vy = min(MConfig.CFG.maxFall, vy + MConfig.CFG.gravity * Trastorno.peso(self) * dt)
	else:
		var _d = Soltura.suelo(self) if ground else [1, 1]
		var ag = JS.at(_d, 0)
		var fr = JS.at(_d, 1)
		var torpe = Soltura.torpe if ground else 1
		var top = P.run * (MConfig.CFG.flask.slow if drinking else 1)
		var over = abs(vx) > top and sign(vx) == dir and not drinking
		if over:
			self.vx = MWorld.approach(vx, dir * P.run, ((0 if flowT > 0 else MConfig.CFG.moves.landDrag) if ground else MConfig.CFG.moves.airDrag) * dt)
		elif steer > 0 and dir == steerX:
			# recién salido de una coz: la pared no te vuelve a atrapar
			pass
		else:
			self.vx = MWorld.approach(vx, dir * top, ((P.accel * ag * torpe if ground else P.airAccel) if dir else P.friction * fr if ground else P.airAccel * 0.5) * dt)
		if torpe < 1 and dir:
			self.vx = MWorld.clamp(vx, -top * 0.45, top * 0.45)
		self.vy = min(MConfig.CFG.maxFall, vy + MConfig.CFG.gravity * Trastorno.peso(self) * dt)
	# Salto: con margen al dejar el borde y al pulsar antes de aterrizar
	if Asist.jumps:
		self.airJumps = max(1, airJumps)
	if jumpBuf > 0 and not drinking and not Feats.jump(self, dir):
		var base = ground or coyote > 0
		if base or airJumps > 0:
			if not base:
				self.airJumps -= 1
				self.spin = 1
			VFX.jump(self, not base)
			self.dashT = 0
			self.dive = null
			self.slide = 0
			self.vy = -P.jump * (1 if base else 0.94)
			self.ground = false
			self.coyote = 0
			self.jumpBuf = 0
			self.cut = true
			Sonido.play("jump" if base else "jump2")
	if cut and vy < 0 and not I.held("Space", "KeyW", "ArrowUp"):
		self.vy *= P.jumpCut
		self.cut = false
	if vy >= 0:
		self.cut = false
	var was = ground
	if dive != null and jumpBuf > 0:
		self.jumpBuf += dt
	Feats.corners(self, dt)
	Mundo.move(self, dt)
	if ground and dive != null:
		Feats.slam(self)
	if dashT > 0 or dashEnd > 0:
		Feats.skim(self)
	if ground:
		self.coyote = P.coyote
		self.airJumps = 1 if Juego.skills.get("jump") else 0
		if not was:
			Soltura.land(self, dir)
		if not was and fallV > 180 and not bump > 0:
			Sonido.play("land")
			VFX.land(self, fallV)
			Pintor.v.land = max(Pintor.v.get("land", NAN), 0.09)
		self.run += vx * dt * 0.085
		self.stepD += abs(vx) * dt
		if stepD > 46:
			self.stepD = 0
			Sonido.play("paso", Campana.suelo_ if Juego.camp else 0)
		if not Entorno.on and abs(vx) > 120 and JS.azar() < dt * 14:
			FX.add(x, y - 1, -vx * 0.15, MWorld.rnd(-30, -5), 0.35, "#b08a58", 2, 60)
	self.spin = max(0, spin - dt * 3.2)
	# Manos: cada tecla es una acción física independiente
	var g = gun
	if I.take("KeyR"):
		g.latchPress()
	if I.takeUp("KeyR") or not I.held("KeyR"):
		g.latchRelease()
	if Juego.camp:
		self.campKeys(I, m)
	if I.take("KeyE"):
		g.eject()
	if drinking:
		I.take("Mouse2", "KeyF", "Mouse1", "Mouse0")
	if I.take("Mouse2") and not (Juego.camp and Special.press(self)):
		g.insert()
	if Juego.camp:
		Special.update(dt, self)
	if I.take("KeyF", "Mouse1"):
		if whipCd > 0 and not drinking:
			Soltura.apunta(self, "golpe")
		self.whip()
	elif whipCd <= 0 and Soltura.toma(self, "golpe"):
		self.whip()
	if Ojo.on or swap > 0:
		if I.take("Mouse0"):
			if Ojo.on:
				if not Ojo.firing:
					Ojo.mark(m)
			else:
				Soltura.apunta(self, "tiro")
	elif embargo != null and embargo.get("k") == g.kind:
		if I.take("Mouse0"):
			Sonido.play("nope")
			Interfaz.say("Arma embargada: cambia a otra")
	elif I.take("Mouse0") or Soltura.toma(self, "tiro"):
		if Otra.gun(g.kind):
			g.trigger()
		else:
			Otra.foul()
	elif Juego.skills.get("fan") and I.held("Mouse0") and g.fan and g.state == "closed":
		g.trigger(true)
	if not I.held("Mouse0"):
		g.fan = false
	g.update(dt)
	self.holsters(dt, m)
	if g.state != "closed" or kick > 0.5:
		self.drawT = 0
	if whipT > 0:
		self.whipHits()
	elif guard > 0:
		self.deflect(14)
	# Pose del arma (solo visual)
	var open = g.state == "open" or g.state == "opening"
	var loose = g.state == "latched"
	var flat = atan2(sin(aim), cos(aim) * face)
	var target = (-1.75 if g.ejectT > 0 else -0.75) if open else flat * 0.6 - 0.35 if loose else flat
	self.gunAng += (target - gunAng) * min(1, dt * (28 if open else 45))
	self.gunDist += ((7 if open else 9) - gunDist) * min(1, dt * 25)
	var W = Mundo
	if not W.arena:
		return
	if W.bottle.get("on") and hp < maxHp and JS.hypot(x - W.bottle.get("x", NAN), y - W.bottle.get("y", NAN)) < 14:
		W.bottle.on = false
		self.heal(50)
		Sonido.play("learn")
		Juego.toast("Whisky del minero", "+50 de salud")
	if W.relic.get("on") and JS.hypot(x - W.relic.get("x", NAN), y - W.relic.get("y", NAN)) < 16:
		W.relic.on = false
		if Juego.camp:
			Campana.pon("seis_reliquia")
		self.maxHp += 30
		self.heal(130)
		Sonido.play("learn")
		Juego.toast("Herradura de Seis Tumbas", "+30 de salud máxima")

func campKeys(I = null, m = null):
	if I.take("KeyV"):
		Ojo.toggle()
	if I.take("KeyG", "KeyH"):
		self.drink()
	if I.take("KeyC"):
		if lassoCd > 0:
			Soltura.apunta(self, "lazo")
		else:
			self.lasso(m)
	elif lassoCd <= 0 and Soltura.toma(self, "lazo"):
		self.lasso(m)
	for i in MConfig.WEAPON_ORDER.size():
		var k = MConfig.WEAPON_ORDER[i]
		if I.take("Digit" + JS.s(i + 1)):
			self.draw(k)
	var w2 = I.wheel
	if w2:
		I.wheel = 0
		var own = MConfig.WEAPON_ORDER.filter(func(k2 = null): return guns.get(k2))
		var i2 = own.find(gun.kind)
		self.draw(JS.at(own, fmod(i2 + sign(w2) + own.size(), own.size())))
	gun.blessed = blessT > 0
	if Campana.near != null and I.take("KeyE"):
		Campana.interact(Campana.near)

func drink():
	if drinking or hp >= maxHp or hook != null or dashT > 0 or Ojo.on:
		return
	if Campana.S.get("flasks", NAN) <= 0 and not Asist.flask:
		Sonido.play("nope")
		return Interfaz.say("No queda nada en la petaca. Descansa o compra un trago")
	if gun.state != "closed":
		if gun.kind == "fusil":
			gun.latchRelease()
		else:
			gun.slam()
	self.drinking = true
	self.gulped = false
	self.flaskMax = sipTime
	self.flaskT = flaskMax
	self.holster = false
	Sonido.play("petaca")

func sip(dt = null):
	if pour > 0:
		var n = min(pour, pourV * dt)
		self.pour -= n
		self.heal(n)
		if JS.azar() < dt * 26:
			FX.add(x + MWorld.rnd(-7, 7), y - MWorld.rnd(2, 22), 0, MWorld.rnd(-60, -25), 0.6, MWorld.pick([MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4], MArtPalette.PAL.crimson[4]]), 2, -30)
	if not drinking:
		return
	self.flaskT -= dt
	if not gulped and flaskT < flaskMax * (1 - MConfig.CFG.flask.gulp):
		self.gulped = true
		if not Asist.flask:
			Campana.S.flasks = Campana.S.get("flasks") - 1
		self.pour = sipHeal
		self.pourV = pour / MConfig.CFG.flask.pour
		if Exped.done("apuntar"):
			self.inv = max(inv, 1)
		Sonido.play("learn")
		VFX.streaks(x, y - 14, -PI / 2.0, 1.1, 9, 44, MArtPalette.PAL.ember[3], 0.3, false)
		VFX.ringOut(x, y - 14, 26, MArtPalette.PAL.ember[3])
	if flaskT <= 0:
		self.stopSip()

func stopSip():
	if not drinking:
		return
	if not gulped:
		Interfaz.say("Se derrama el trago")
	self.drinking = false
	self.flaskT = 0

func lasso(m = null):
	if not Campana.has_("h_lazo") or lassoCd > 0:
		return
	var L = MConfig.CFG.lasso
	var best = null
	for h2 in Mundo.hooks if Mundo.hooks != null else []:
		var d = JS.hypot(h2.get("x", NAN) - x, h2.get("y", NAN) - y + 18)
		if d < L["range"] and d > 20 and JS.lt(h2.get("y"), y) and Mundo.sees(x, y - 18, h2.get("x"), h2.get("y")):
			var w2 = JS.hypot(h2.get("x", NAN) - m.get("x", NAN), h2.get("y", NAN) - m.get("y", NAN))
			if not best != null or w2 < best.get("w", NAN):
				best = { x = h2.get("x"), y = h2.get("y"), w = w2, t = 0 }
	var foe = null
	for e in Juego.enemies:
		if e.dead or e.under or e.rising > 0 or MEnemies.KINDS.get(JS.k(e.kind)).get("ghost") and not e.solid:
			continue
		var d2 = JS.hypot(e.x - x, e.y - y)
		var w3 = JS.hypot(e.x - m.get("x", NAN), e.y - e.h / 2.0 - m.get("y", NAN))
		if d2 < L["range"] and w3 < 42 and (not foe != null or w3 < foe.get("w", NAN)) and Mundo.sees(x, y - 18, e.x, e.y - e.h / 2.0):
			foe = { e = e, w = w3 }
	if not best != null and not foe != null:
		Sonido.play("nope")
		return
	self.lassoCd = L.cd
	Sonido.play("lazo")
	if foe != null and (not best != null or foe.get("w", NAN) < best.get("w", NAN)):
		var e2 = foe.get("e")
		var _t = sign(x - e2.x)
		var s = _t if _t else 1
		self.rope = { x = e2.x, y = e2.y - e2.h / 2.0, t = 0.22 }
		if MEnemies.KINDS.get(JS.k(e2.kind)).get("heavy"):
			self.hook = { x = e2.x - sign(e2.x - x) * (e2.w / 2.0 + 12), y = e2.y - 30, t = 0.3 }
		else:
			e2.vx = s * 420
			e2.vy = -150
			e2.ground = false
			e2.stun = max(e2.stun, 0.75)
			e2.wake()
			e2.go("move")
			Juego.style("lasso", 14)
		return
	self.hook = best
	self.dashT = 0
	self.dive = null
	self.slide = 0
	self.ground = false
	self.vy = min(vy, -60)

func reel(dt = null, dir = null):
	var h2 = hook
	var dx = h2.get("x", NAN) - x
	var dy = h2.get("y", NAN) - (y - 14)
	var d = JS.hypot(dx, dy)
	self.rope = { x = h2.get("x"), y = h2.get("y"), t = 0.05 }
	if d < 16 or h2.get("t", NAN) > 0.75:
		self.vy = -MConfig.CFG.lasso.pull * 0.72
		self.vx = (dir if dir else 0) * 150
		self.hook = null
		self.airJumps = 1 if Juego.skills.get("jump") else 0
		return
	self.vx = dx / d * MConfig.CFG.lasso.pull
	self.vy = dy / d * MConfig.CFG.lasso.pull
	h2.t = h2.get("t") + dt

func execute(e = null):
	# remate sobre un enemigo rendido
	self.whipCd = 0.5
	self.whipT = 0.13
	self.whipDone = JS.conjunto([e])
	self.whipOpen = true
	self.face = 1 if JS.gt(e.x, x) else -1
	self.whipDir = face
	self.inv = max(inv, 0.6)
	self.vx = face * 60
	self.dashes = maxDash
	self.dive = null
	self.whipDown = false
	Sonido.play("ejecuta")
	Juego.freeze(0.16)
	Juego.shake(7)
	Juego.slow = 0.35
	Ojo.gain("exec")
	Juego.style("exec", 45)
	self.heal(MConfig.CFG.exec.heal)
	if Campana.up("bendita"):
		self.blessT = 6
	if Campana.up("verdugo"):
		gun.refill()
	VFX.word("¡BANG!", e.x, e.y - e.h, true)
	VFX.concentrate(e.x, e.y - e.h / 2.0, 0.25, MArtPalette.PAL.crimson[2])
	e.lastHead = true
	e.damage(9999, { dir = face, melee = true, exec = true, fine = true, x = e.x, y = e.y - e.h + 4 })

func heal(n = null):
	self.hp = max(hp, min(maxHp, hp + n))

func onGun(ev = null, d = null):
	var hx = x + face * 8
	var hy = y - 19
	match ev:
		"shot":
			self.drawT = 0
			self.holster = false
			if JS.g(d, "fanning"):
				self.fanT = MConfig.CFG.gun.fanDelay
				self.fanHold = 0.26
				Sonido.play("martillo")
			Juego.shoot(self, d)
		"lever":
			Sonido.play("palancaBien" if JS.g(d, "good") else "palanca")
			FX.add(hx, hy, -face * MWorld.rnd(20, 70), -130, 4, "#d9a441", 2, 700, 0.45, true)
		"bolt":
			Sonido.play("cerrojo")
		"clip":
			Sonido.play("peine")
		"jam", "needBolt":
			Sonido.play("nope")
		"latch", "swing", "open", "dry":
			Sonido.play(ev)
		"close":
			Sonido.play("swing")
		"closed", "slam":
			Sonido.play("closed")
		"eject":
			Sonido.play("eject")
			self.handT = 0.12
			for i in range(ceili(d)):
				FX.add(hx, hy + 2, -face * MWorld.rnd(10, 90) + vx * 0.4, MWorld.rnd(-150, -40), 5, "#d9a441", 2, 700, 0.45, true)
			if JS.t(d):
				Juego.hotBrass(self, d)
		"insert":
			Sonido.play("insertFine" if JS.g(d, "fine") else "insert", JS.g(d, "chain"))
			self.handT = 0.12
		"fumble":
			Sonido.play("fumble")
			FX.add(hx, hy, MWorld.rnd(-30, 30), -110, 3, "#f0c860", 2, 700, 0.4, true)
		"blocked", "full", "needOpen":
			Sonido.play("nope")
	VFX.gun(self, ev, d)
	Interfaz.gunEvent(ev)

func whip():
	if whipCd > 0:
		return
	if Juego.camp:
		var e = JS.busca(Juego.enemies, func(e2 = null): return e2.broken > 0 and not e2.dead and JS.hypot(e2.x - x, (e2.y - y) * 0.8) < 46)
		if e:
			return self.execute(e)
		self.combo = (combo + 1) % 3 if comboT > 0 else 0
		self.comboT = 0.75
	self.whipOpen = gun.slam()
	self.whipT = 0.13
	self.guard = 0.34 if Asist.wide else 0
	self.whipCd = 0.36
	self.whipDone = {}
	self.whipDir = face
	self.whipDown = false
	self.ram = 0
	Feats.whip(self)
	if not ram and not whipDown:
		self.vx = self.vx + face * 70
	Sonido.play("whip")

func reach(big = null):
	var dn = whipDown
	var cx = x + (0 if dn else whipDir * 18)
	var cy = y - (-9 if dn else 14)
	return func(x2 = null, y2 = null, hw = null, hh = null): return abs(x2 - cx) < 20 + big + hw and abs(y2 - cy) < 19 + hh

func deflect(big = null):
	var inside = self.reach(big)
	for b in Juego.shots:
		if not b.get("mine") and not b.get("wave") and inside.call(b.get("x"), b.get("y"), 4, 4):
			# devolver la bala con el arma
			if b.get("kind") == "pillar":
				continue
			b.mine = true
			b.vx = cos(aim) * 620
			b.vy = sin(aim) * 620
			b.life = 1.2
			b.grav = 0
			Contra.bala(self, b)
			Ojo.gain("parry")
			self.dashes = min(maxDash, dashes + 1)
			if Juego.camp and Campana.up("reflejos"):
				for i in 2:
					var g = gun
					var k = JS.busca_i(g.ch, func(c = null): return c == MRevolver.SPENT or c == MRevolver.EMPTY)
					if g.kind == "revolver" and k >= 0:
						JS.put(g.ch, k, MRevolver.FINE)
			Sonido.play("parry")
			Juego.freeze(0.09)
			Juego.shake(4)
			VFX.parry(self, b)
			Juego.style("parry", 30)
			self.heal(MConfig.CFG.parryHeal)
			self.inv = max(inv, 0.25)

func whipHits():
	var dn = whipDown
	var big = 5 if Juego.camp and (combo == 2 or Campana.up("reflejos")) else 0
	var inside = self.reach(big)
	self.deflect(big + (14 if Asist.wide else 0))
	for e in Juego.enemies:
		if e.rising > 0 or e.dead or whipDone.has(e) or not inside.call(e.x, e.y - e.h / 2.0, e.w / 2.0, e.h / 2.0):
			continue
		JS.mete(whipDone, e, true)
		Contra.cruza(self, e)
		var k = (1.7 if combo == 2 else 1) * (1.5 if Campana.up("culata") else 1) * (2 if gun.loaded == 0 and Exped.done("sexto") else 1) if Juego.camp else 1
		var ram2 = ramK if ram > 0 else 1
		var hit = e.damage((MConfig.CFG.dmg.whipOpen if whipOpen else MConfig.CFG.dmg.whip) * k * ram2, { dir = whipDir, melee = true, x = e.x - whipDir * 5, y = y - 16 })
		Juego.freeze(0.05)
		Juego.shake(3)
		Sonido.play("thud" if hit else "clang")
		Juego.style("slam" if whipOpen else "whip", 14 if whipOpen else 8)
		if dn:
			return Feats.bounce(self)
		if ram2 > 1:
			Feats.rammed(self, e)
	if dn and vy > -60 and [-6, 0, 6].any(func(d = null): return Mundo.at(floori(float(x + d) / MWorld.T), floori(float(y + 9) / MWorld.T)) == MWorld.SPIKE):
		self.inv = max(inv, 0.1)
		Sonido.play("clang")
		VFX.burst(x, y + 6, 14, [MArtPalette.PAL.bone[4], "#ffffff"], 0.1, 7)
		return Feats.bounce(self)
	if Juego.camp:
		Artes.golpe(x + (0 if dn else whipDir * 18), y - 14, 12, 0 if dn else whipDir, 170)
	if Mundo.arena:
		if inside.call(68 * MWorld.T + 8, 20 * MWorld.T, 8, 24):
			Mundo.breakPlanks()

func hurt(n = null, fromX = null, trap = null):
	if inv > 0 or dead or Juego.god or Asist.god:
		return false
	if Contra.para(self, fromX, trap):
		return false
	n = Asist.wound(n if trap else Otra.ouch(n), trap)
	if not n:
		return false
	if not trap:
		n = Velada.hiere(n)
	if Juego.camp:
		if Campana.boss != null and Campana.boss.get("on"):
			var _t = MEnemies.KINDS.get(JS.k(Campana.boss.get("e").kind)).get("might")
			n = floori(n * (_t if _t else 1) * (Bravo.MIGHT if Campana.boss.get("e").plus else 1) + 0.5)
		if Campana.up("cuero"):
			n = ceili(n * 0.85)
		if hp - n <= 0 and Campana.up("aguante") and not Campana.S.get("lastStand"):
			Campana.S.lastStand = true
			n = max(0, hp - 1)
			Juego.toast("Todavía no", "La sexta tumba te rechaza una vez")
			Sonido.play("bell")
			Juego.slow = 0.6
	Logros.hits += 1
	self.stopSip()
	self.hook = null
	self.hp = self.hp - n
	self.inv = MConfig.CFG.player.hurtInv * (2 if Juego.camp and Campana.up("costra") else 1)
	self.hurtT = 0.2
	self.flash = 0.12
	self.dashT = 0
	self.dive = null
	self.slide = 0
	self.trick = null
	self.vx = (-1 if JS.lt(x, fromX) else 1) * 170
	self.vy = min(vy, -120)
	Sonido.play("hurt")
	Juego.shake(6)
	Juego.freeze(0.06)
	Juego.styleV *= 0.7
	VFX.playerHurt(self, -1 if JS.lt(x, fromX) else 1)
	# aquella noche no se muere: se cae preso
	if hp <= 0 and Juego.camp and Campana.one("prologo"):
		self.hp = 1
		self.inv = 2
		if Campana.amb != null:
			Campana.amb = null
			Juego.fighting = false
			Juego.enemies = Juego.enemies.filter(func(e = null): return not e.amb)
			Juego.slow = 0.8
			Campana.seal(false)
			Juego.later(0.5, func(): return Prologo.taken())
		return true
	if hp <= 0 and Asist.rise(self):
		return true
	if hp <= 0:
		self.hp = 0
		self.dead = true
		Juego.lose()
	return true

