class_name EnemigoBosses
extends EnemigoFoesConfines
## LOS TRES JEFES. Mismo contrato que los enemigos; además: fases, presentación y salida en BOSSES.
# «Enemy» en js/bosses.js



func phaseUp(at = null):
	# devuelve true una vez por umbral de vida
	if self.phase == null:
		self.phase = 1
	if phase <= at.size() and hp <= maxHp * JS.at(at, phase - 1):
		self.phase += 1
		return true
	return false

# EL PISTOLERO. Tiene tu mismo tambor: seis tiros y a recargar. Cuéntaselos. Al 55 % propone un duelo.
func cuervoSuyo(dt = null, p = null, dx = null, dy = null, ad = null):
	if self.ammo == null:
		self.ammo = 6
	self.rollCd = (rollCd if rollCd != null else 0) - dt
	var ph2 = phase > 1
	var L = 17 * 16
	if self.phaseUp([0.55]):
		self.go("duel")
		self.duelAt = MWorld.rnd(1.5, 3)
		self.duelDone = false
		self.vx = 0
		Juego.shots = []
		p.vx = 0
		Sonido.play("viento")
		Juego.banner("DUELO", "No dispares hasta que suene la campana")
		return 0
	if st == "duel":
		self.dir = 1 if dx > 0 else -1
		p.duel = 0.05
		if t > duelAt and not rang:
			self.rang = true
			Sonido.play("bell")
			VFX.word("¡AHORA!", x - float(dx) / -2, min(y, p.y) - 60, true)
			VFX.concentrate(x, y - 18, 0.3)
		if t > duelAt + 0.62:
			if not duelDone:
				self.aim = atan2(p.y - 14 - (y - 18), dx)
				for k in [-0.05, 0.05]:
					self.throwShot(aim + k, 620, { kind = "lead", dmg = 20, h = 18, d = 18 })
				Sonido.play("escopeta")
			self.go("move")
			self.cd = 0.8
			self.ammo = 6
		return 0
	if st == "roll":
		if t > 0.34:
			self.go("move")
			self.cd = min(cd, 0.1)
		if ph2 and JS.azar() < dt * 40:
			VFX.ghost(self)
		return null
	if st == "reload":
		self.vx *= 0.9
		var n2 = floori((t - 0.3) / 0.2)
		if n2 > ammo and ammo < 6:
			self.ammo += 1
			Sonido.play("insert", ammo)
		if t > (1.5 if ph2 else 1.8):
			self.ammo = 6
			Sonido.play("closed")
			self.go("move")
			self.cd = 0.3
		return 0
	if st == "aim":
		# tiro certero: línea larga, sale recto y muy rápido
		if t < 0.45:
			self.aim = atan2(p.y - 13 - (y - 18), dx)
			self.dir = 1 if dx > 0 else -1
		if t > 0.66:
			self.throwShot(aim, 560, { kind = "lead", dmg = 17, h = 18, d = 18 })
			Sonido.play("fine")
			VFX.muzzle(self, aim, 18, 1.3)
			self.ammo -= 1
			self.vx -= cos(aim) * 90
			self.go("move")
			self.cd = MWorld.rnd(0.25, 0.6)
		return 0
	if st == "castUp":
		# abanico
		if t < 0.3:
			self.aim = atan2(p.y - 13 - (y - 18), dx)
			self.dir = 1 if dx > 0 else -1
		var k2 = floori((t - 0.42) / 0.085)
		if k2 >= (n if n else 0) and t > 0.42 and ammo > 0:
			self.n = k2 + 1
			var s = (1 if n % 2 else -1) * ceili(n / 2.0) * 0.1
			self.throwShot(aim + s, 360, { kind = "lead", dmg = 11, h = 18, d = 18 })
			if ph2:
				self.throwShot(aim - s * 1.6, 300, { kind = "lead", dmg = 11, h = 18, d = 18 })
			Sonido.play("eshot")
			VFX.muzzle(self, aim, 18)
			self.ammo -= 1
		if t > 0.42 and ammo <= 0 or t > 1:
			self.go("move")
			self.cd = 0.3
		return 0
	if st == "leapUp":
		if t > 0.2:
			self.vy = -430
			self.vx = sign(dx) * MWorld.clamp(ad, 90, 260)
			self.ground = false
			self.go("leap")
			self.n = 0
		return 0
	if st == "leap":
		# pasa por encima disparando hacia abajo
		self.dir = 1 if dx > 0 else -1
		if vy > -160 and n < 3 and t > 0.2 + n * 0.13 and ammo > 0:
			self.n += 1
			self.aim = atan2(p.y - 10 - (y - 18), dx)
			self.throwShot(aim, 400, { kind = "lead", dmg = 12, h = 18, d = 16 })
			Sonido.play("eshot")
			VFX.muzzle(self, aim, 18)
			self.ammo -= 1
		if ground and t > 0.2:
			self.go("move")
			self.cd = 0.25
		return null
	if st == "windup":
		if t > 0.24:
			self.go("lunge")
			self.vx = dir * 350
			self.hitDone = false
			Sonido.play("whip")
		return 0
	if st == "lunge":
		if not hitDone:
			self.hitDone = self.meleeHit(16, 28)
		if t > 0.2:
			self.go("move")
			self.cd = 0.3
		return null
	self.dir = 1 if dx > 0 else -1
	if ammo <= 0 and ground:
		self.go("reload")
		self.ammo = 0
		VFX.word("¡CLIC!", x, y - 32)
		Sonido.play("dry")
		return 0
	if p.muzzle > 0 and rollCd <= 0 and ground and ad < 330 and JS.azar() < 0.55:
		self.go("roll")
		self.rollCd = 1.3 if ph2 else 2
		self.vx = (1 if JS.lt(x, 6 * MWorld.T) else -1 if JS.gt(x, MWorld.WORLD_W - 6 * MWorld.T) else MWorld.pick([-1, 1])) * 330
		Sonido.play("dash")
		return null
	if ad < 44 and abs(dy) < 28 and cd < 0.3 and ground:
		self.go("windup")
		Sonido.play("warn")
		return 0
	if cd <= 0 and ground:
		var o = ["leapUp", "aim"] if dy < -50 else ["aim", "castUp", "leapUp", "castUp"] if ph2 else ["aim", "aim", "castUp", "leapUp"]
		self.go(Habitos.elige(o, func(q = null): return Habitos.peso(q, null, ad)))
		self.n = 0
		self.aim = atan2(p.y - 13 - (y - 18), dx)
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 420)
	return dir * speed if ad > L * 0.7 else -dir * speed * (-1 if JS.lt(x, 5 * MWorld.T) or JS.gt(x, MWorld.WORLD_W - 5 * MWorld.T) else 1) if ad < 110 else 0

func duelHit(n2 = null, o = null):
	var p = Juego.player
	if not rang:
		self.duelDone = true
		self.go("move")
		self.cd = 0
		self.ammo = 6
		self.throwShot(atan2(p.y - 14 - (y - 18), p.x - x), 640, { kind = "lead", dmg = 18, h = 18, d = 18 })
		Juego.toast("Demasiado pronto", "Cuervo también tiene oído")
		return { n = 0, clean = false }
	self.duelDone = true
	self.stun = 2.6
	self.go("move")
	Juego.freeze(0.2)
	Juego.shake(8)
	VFX.concentrate(x, y - 18, 0.4, MArtPalette.PAL.crimson[3])
	Ojo.v = MConfig.CFG.eye["max"]
	Juego.toast("Más rápido que el muerto", "Ojo Muerto al máximo")
	return { n = 95, clean = true, head = true }

# EL HORROR DE LAS ENTRAÑAS. Una masa de mineros fundidos. Solo es blanda cuando abre el costillar para respirar.
func horrorSuyo(dt = null, p = null, dx = null, dy = null, ad = null):
	var gone = st == "gone"
	if self.phaseUp([0.66, 0.33]):
		self.go("roar")
		Sonido.play("grito")
		Juego.shake(10)
		Juego.toast("El turno se despierta" if phase == 2 else "La veta se desborda", "Los que cayeron vuelven al tajo" if phase == 2 else "El suelo quema: busca las pasarelas")
		return 0
	self.under = gone
	self.vx = 0
	var add = func(): return Juego.enemies.filter(func(e = null): return e.minion).size()
	if st == "roar":
		if t > 1.1:
			if phase == 2:
				for s in [-1, 1]:
					Juego.enemies.append(Enemigo.new("miner", MWorld.clamp(p.x + s * 130, 5 * MWorld.T, MWorld.WORLD_W - 5 * MWorld.T), y, { alert = true, minion = true, up = true, hp = 26 }))
			if phase == 3:
				Mundo.flood = 0.01
			self.go("move")
			self.cd = 0.4
		return 0
	if st == "open":
		if t > (2 if phase == 3 else 2.5):
			self.go("move")
			self.cd = 0.5
		return 0
	if st == "slamUp":
		self.arm = p.x
		if t > 0.62:
			var x2 = MWorld.clamp(tx, x - 210, x + 210)
			VFX.slamAt(x2, y)
			Sonido.play("slam")
			Juego.shake(8)
			if abs(p.x - x2) < 34 and JS.gt(p.y, y - 46):
				p.hurt(20, x2)
			for s2 in [-1, 1]:
				Juego.shots.append({ wave = true, x = x2 + s2 * 14, y = y - 5, vx = s2 * 190, vy = 0, life = 0.9, dmg = 14 })
			self.n = (n if n else 0) + 1
			if n < phase:
				self.t = 0.12
				self.tx = p.x
			else:
				self.go("open")
		elif t < 0.36:
			self.tx = p.x
		return 0
	if st == "throwUp":
		var k = floori((t - 0.45) / 0.16)
		if t > 0.45 and k >= (n if n else 0):
			self.n = k + 1
			var t2 = MWorld.rnd(0.8, 1.15)
			self.throwShot(0, 0, {
				kind = "acid", vx = (dx + MWorld.rnd(-60, 60)) / t2, vy = (dy + 46) / t2 - MConfig.CFG.gravity * 0.6 * t2 / 2.0, grav = 0.6, h = 52, d = 0, dmg = 13,
			 })
			Sonido.play("escupe")
		if t > 0.45 + 0.16 * (4 + phase * 2):
			self.go("move")
			self.cd = 0.6
		return 0
	if st == "castUp":
		if t > 0.6:
			var s3 = 1 if dx > 0 else -1
			for i in range(1, 14):
				for q in [1, -1] if phase > 1 else [1]:
					Juego.spike(x + q * s3 * (34 + i * 28), y, 0.085 * i)
			Sonido.play("cava")
			self.go("move")
			self.cd = 1.1
		return 0
	if st == "dive":
		if t > 0.8:
			self.go("gone")
			self.tx = MWorld.pick([22, 36, 48, 60, 74].map(func(c = null): return c * MWorld.T).filter(func(x3 = null): return abs(x3 - x) > 120))
		return 0
	if gone:
		self.x = MWorld.approach(x, tx, 330 * dt)
		if JS.azar() < dt * 60:
			FX.add(x + MWorld.rnd(-26, 26), y, MWorld.rnd(-50, 50), MWorld.rnd(-170, -40), 0.5, MWorld.pick([MArtPalette.PAL.violet[3], MArtPalette.PAL.earth[4]]), 3, 400)
		if x == tx:
			self.wait = (wait if wait else 0) + dt
			if wait > 0.5:
				self.wait = 0
				self.under = false
				self.go("rise")
				Sonido.play("slam")
				Juego.shake(8)
				VFX.slamAt(x, y)
				if abs(p.x - x) < 46 and JS.gt(p.y, y - 60):
					p.hurt(20, x)
		return 0
	if st == "rise":
		if t > 0.6:
			self.go("move")
			self.cd = 0.3
		return 0
	self.dir = 1 if dx > 0 else -1
	if cd <= 0:
		var o = ["dive", "castUp", "throwUp"] if ad > 260 else ["slamUp", "dive"] if ad < 60 else ["slamUp", "throwUp", "castUp", "slamUp", "dive"]
		var sel = func(): return Habitos.elige(o, func(q2 = null): return Habitos.peso(q2, null, ad))
		var c = sel.call()
		if JS.eq(c, lastSt):
			c = sel.call()
		self.lastSt = c
		self.go(c)
		self.n = 0
		self.tx = p.x
		Sonido.play("warn")
		if phase > 1 and add.call() < 1 and JS.azar() < 0.3:
			Juego.enemies.append(Enemigo.new("miner", MWorld.clamp(p.x + MWorld.pick([-1, 1]) * 150, 5 * MWorld.T, MWorld.WORLD_W - 5 * MWorld.T), y, { alert = true, minion = true, up = true, hp = 26 }))
	return 0

# EL CUSTODIO. Santo de piedra con una campana por cabeza. Cuando la va a tañer, dispárale a la campana.
func custodioSuyo(dt = null, p = null, dx = null, dy = null, ad = null):
	self.noGrav = true
	self.skipMove = true
	var base = Salas.gap(Mundo.room, { side = "L", n = 0 }).get("floor", NAN) * MWorld.T
	var t2 = Juego.time
	if self.lift == null:
		self.lift = 0
	self.y = base - lift
	var hover = func(v = null): self.lift = MWorld.approach(lift, v, 90 * dt)
	if self.phaseUp([0.7, 0.35]):
		self.go("fase")
		Juego.shots = []
		Sonido.play("coro")
		Sonido.play("bell")
		Juego.shake(9)
		Juego.banner("VIGILIA" if phase == 2 else "AMANECER", "La nave se queda sin suelo: mira con el Ojo" if phase == 2 else "La luz también quema")
		return null
	if st == "fase":
		hover.call(40)
		if t > 1.5:
			self.go("move")
			self.cd = 0.3
		return null
	if stun > 0:
		hover.call(0)
		return null
	if st == "tollUp":
		hover.call(46)
		if t > 1.15:
			Sonido.play("bell")
			Juego.shake(6)
			VFX.ringOut(x, y - 62, 520, MArtPalette.PAL.ember[4])
			var n2 = 10 + phase * 3
			for i in n2:
				self.throwShot(i * MFoes.TAU_G / n2 + t, 165, { kind = "holy", h = 62, d = 20, dmg = 13, life = 3.4 })
			self.go("move")
			self.cd = 0.9
		return null
	if st == "castUp":
		hover.call(22)
		var k = floori((t - 0.4) / 0.24)
		if t > 0.4 and k >= (n if n else 0):
			self.n = k + 1
			Juego.pillar(p.x + p.vx * 0.35 * (n % 2), base, 0.62)
			Sonido.play("soul", n)
		if n > 3 + phase * 2:
			self.go("open")
			self.n = 0
		return null
	if st == "open":
		hover.call(0)
		if t > 1.35:
			self.go("move")
			self.cd = 0.4
		return null
	if st == "chargeUp":
		hover.call(4)
		self.dir = 1 if dx > 0 else -1
		if t > 0.6:
			self.go("charge")
			self.hitDone = false
			Sonido.play("whip")
		return null
	if st == "charge":
		self.x = self.x + dir * 430 * dt
		hover.call(4)
		if JS.azar() < dt * 60:
			FX.add(x, base - MWorld.rnd(0, 60), -dir * 50, MWorld.rnd(-40, 0), 0.4, MArtPalette.PAL.ember[4], 2, 0)
		if not hitDone and ad < 40 and JS.gt(p.y, y - 66):
			self.hitDone = p.hurt(21, x)
		if t > 0.75 or JS.lt(x, 5 * MWorld.T) or JS.gt(x, MWorld.WORLD_W - 5 * MWorld.T):
			self.x = MWorld.clamp(x, 5 * MWorld.T, MWorld.WORLD_W - 5 * MWorld.T)
			self.go("open")
		return null
	# incensario: arco amplio
	if st == "swingUp":
		hover.call(10)
		if t > 0.55:
			self.go("swing")
			self.hitDone = false
			Sonido.play("cadena")
		return null
	if st == "swing":
		var a = -0.3 + t / 0.6 * PI * 1.1
		var R0 = 112
		var bx = x - dir * cos(a) * R0
		var by = y - 34 + sin(a) * 62
		self.ball = { x = bx, y = min(by, base - 6) }
		if JS.azar() < dt * 60:
			FX.add(bx, by, MWorld.rnd(-20, 20), MWorld.rnd(-40, 0), 0.6, MArtPalette.PAL.ember[3], 3, -30)
		if not hitDone and JS.hypot(bx - p.x, by - (p.y - 13)) < 24:
			self.hitDone = p.hurt(18, x)
		if t > 0.6:
			self.ball = null
			self.go("move")
			self.cd = 0.35
		return null
	if st == "summon":
		hover.call(40)
		if t > 0.7:
			for s in [-1, 1]:
				if Juego.enemies.filter(func(e = null): return e.minion).size() < 3:
					Juego.enemies.append(Enemigo.new("wraith" if phase > 2 else "damned", MWorld.clamp(p.x + s * 150, 6 * MWorld.T, MWorld.WORLD_W - 6 * MWorld.T), base - (60 if phase > 2 else 0), { alert = true, minion = true, hp = 30 }))
			self.go("move")
			self.cd = 1.4
		return null
	self.dir = 1 if dx > 0 else -1
	hover.call(18 + sin(t2 * 2) * 8)
	var want = MWorld.clamp(dx, -1, 1) * (90 if ad > 170 else -70 if ad < 70 else 0)
	self.vx += (want - vx) * min(1, dt * 2)
	self.x = MWorld.clamp(x + vx * dt, 5 * MWorld.T, MWorld.WORLD_W - 5 * MWorld.T)
	if cd <= 0:
		var o = ["swingUp", "chargeUp", "tollUp", "castUp"] if ad < 125 else ["castUp", "chargeUp", "tollUp", "castUp"]
		if phase > 1:
			o.append_array(["tollUp", "summon"])
		var sel = func(): return Habitos.elige(o, func(q = null): return Habitos.peso(q, null, ad))
		var c = sel.call()
		if JS.eq(c, lastSt):
			c = sel.call()
		self.lastSt = c
		self.go(c)
		self.n = 0
		Sonido.play("coro" if JS.eq(c, "tollUp") else "warn")
	return null

