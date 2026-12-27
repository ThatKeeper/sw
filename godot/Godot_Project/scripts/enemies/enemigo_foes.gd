class_name EnemigoFoes
extends EnemigoBase
## LOS DOCE DE LA CAMPAÑA. Cada enemigo: una ficha en KINDS y un método de IA con el mismo nombre en Enemy.prototype.
## El método devuelve la velocidad deseada, o null si él mismo controla su cuerpo ese instante.
# «Enemy» en js/foes.js



# Dispara dos tiros y se agacha: agachado, las balas a la altura del pecho le pasan por encima. Recarga cada seis.
func bandit(dt = null, p = null, dx = null, dy = null, ad = null):
	self.h = 15 if st == "duck" or st == "reload" else 25
	if self.ammo == null:
		self.ammo = 6
	if st == "aim":
		if t < 0.42:
			self.aim = atan2(p.y - 13 - (y - 17), dx)
			self.dir = 1 if dx > 0 else -1
		if t > 0.56 and not fired or t > 0.76:
			self.throwShot(aim + MWorld.rnd(-0.03, 0.03), 330, { kind = "lead", dmg = 11, h = 17, d = 16 })
			Sonido.play("eshot")
			VFX.muzzle(self, aim, 17)
			self.ammo -= 1
			if fired:
				self.fired = false
				self.go("reload" if ammo <= 0 else "duck")
			else:
				self.fired = true
		return 0
	if st == "duck":
		if t > 0.85:
			self.go("move")
			self.cd = MWorld.rnd(0.35, 0.9)
		return 0
	if st == "reload":
		if t > 0.25 and JS.azar() < dt * 5:
			Sonido.play("insert", 1)
		if t > 1.5:
			self.ammo = 6
			self.go("move")
		return 0
	self.dir = 1 if dx > 0 else -1
	var sees = Mundo.sees(x, y - 17, p.x, p.y - 13)
	if ad < 26 and abs(dy) < 24 and cd < 0.4:
		self.go("windup")
		return 0
	if cd <= 0 and ground and sees and ad < 330:
		self.go("aim")
		self.fired = false
		self.aim = atan2(p.y - 13 - (y - 17), dx)
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 395)
	var w2 = dir if ad > 210 or not sees else -dir if ad < 80 else 0
	return 0 if w2 and self.edge(w2) and ground and dy < 20 else w2 * speed

# Duelista: rueda para esquivar cuando le apuntas y contesta con una ráfaga de tres. Busca tu espalda.
func pistolero(dt = null, p = null, dx = null, dy = null, ad = null):
	self.rollCd = (rollCd if rollCd != null else 0) - dt
	if st == "roll":
		if t > 0.32:
			self.go("move")
			self.cd = min(cd, 0.15)
		if self.edge(sign(vx)) and ground:
			self.vx = 0
		return null
	if st == "aim":
		if t < 0.3:
			self.aim = atan2(p.y - 13 - (y - 18), dx)
			self.dir = 1 if dx > 0 else -1
		var k = floori((t - 0.4) / 0.11)
		if t > 0.4 and k >= (n if n else 0) and k < 3:
			self.n = k + 1
			self.throwShot(aim + (k - 1) * 0.07, 380, { kind = "lead", dmg = 10, h = 18, d = 18 })
			Sonido.play("eshot")
			VFX.muzzle(self, aim, 18)
		if t > 0.9:
			self.go("move")
			self.cd = MWorld.rnd(0.9, 1.6)
		return 0
	self.dir = 1 if dx > 0 else -1
	var danger = p.muzzle > 0 and Mundo.sees(x, y - 16, p.x, p.y - 16) and abs(atan2(sin(p.aim - atan2(y - 14 - p.sy, -dx)), cos(p.aim - atan2(y - 14 - p.sy, -dx)))) < 0.3
	if danger and rollCd <= 0 and ground:
		self.go("roll")
		self.rollCd = 1.5
		var s = dir if ad < 110 else MWorld.pick([-1, 1])
		self.vx = s * 300
		Sonido.play("dash")
		return null
	if cd <= 0 and ground and ad < 300 and Mundo.sees(x, y - 18, p.x, p.y - 13):
		self.go("aim")
		self.n = 0
		self.aim = atan2(p.y - 13 - (y - 18), dx)
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 415)
	var w2 = dir if ad > 190 else -dir if ad < 100 else 1 if sin(Juego.time * 1.7 + home) > 0 else -1
	return 0 if self.edge(w2) and ground and dy < 20 else w2 * speed

# Chapa y barriga. De lejos lanza dinamita (se le puede devolver a tiros); de cerca, trabuco. No se inmuta.
func heavy(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "throwUp":
		if t > 0.55:
			var t2 = 0.85
			var vx2 = dx / t2
			var vy2 = (dy - 10) / t2 - MConfig.CFG.gravity * 0.6 * t2 / 2.0
			self.throwShot(0, 0, { kind = "dyn", vx = MWorld.clamp(vx2, -300, 300), vy = vy2, grav = 0.6, bounce = 0.4, fuse = 1.25, life = 9, h = 26, d = 0, noHit = true })
			Sonido.play("whip")
			self.go("open")
			self.openFor = 0.7
		return 0
	if st == "swingUp":
		if t > 0.6:
			for i in range(-2, 3):
				self.throwShot(aim + i * 0.13, 340, { kind = "lead", dmg = 9, h = 19, d = 20, life = 0.42 })
			Sonido.play("escopeta")
			VFX.muzzle(self, aim, 19, 1.7)
			Juego.shake(4)
			self.vx = -dir * 130
			self.go("open")
			self.openFor = 1.15
		elif t < 0.4:
			self.aim = MWorld.clamp(atan2(p.y - 13 - (y - 19), abs(dx)), -0.6, 0.6) * dir + (PI if dir < 0 else 0)
		return 0
	if st == "open":
		if t > openFor:
			self.go("move")
			self.cd = MWorld.rnd(0.5, 1.1)
		return 0
	self.dir = 1 if dx > 0 else -1
	if cd <= 0 and ground:
		if ad < 120 and abs(dy) < 50:
			self.go("swingUp")
			self.aim = PI if dir < 0 else 0
			Sonido.play("warn")
			return 0
		if ad < 340:
			self.go("throwUp")
			Sonido.play("mecha")
			return 0
	self.climb(dx, dy, 380)
	return 0 if ad < 70 else 0 if self.edge(dir) and ground and dy < 20 else dir * speed

# Te estudia: si abres el arma, se te echa encima. Su lazo te arrastra hasta él; un dash a tiempo lo corta.
func hunter(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "lassoUp":
		if t < 0.42:
			self.aim = atan2(p.y - 14 - (y - 18), dx)
			self.dir = 1 if dx > 0 else -1
		if t > 0.6:
			self.go("lasso")
			self.rope = 0
			Sonido.play("lazo")
		return 0
	if st == "lasso":
		self.rope = min(200, rope + 760 * dt)
		var rx = x + cos(aim) * rope
		var ry = y - 18 + sin(aim) * rope
		if not caught and p.dashT <= 0 and p.inv <= 0 and JS.hypot(rx - p.x, ry - (p.y - 13)) < 18:
			self.caught = true
			Sonido.play("thud")
		if caught:
			if p.dashT > 0 or ad < 26 or t > 0.8:
				self.caught = false
				self.go("windup" if ad < 40 else "move")
				self.cd = 1.2
			else:
				p.vx = -sign(dx) * 300
				p.vy = min(p.vy, -20)
				p.roped = 0.05
		elif rope >= 200:
			self.go("move")
			self.cd = 1.4
		return 0
	if st == "windup":
		if t > 0.26:
			self.go("lunge")
			self.vx = dir * 330
			self.hitDone = false
			Sonido.play("whip")
		return 0
	if st == "lunge":
		if not hitDone:
			self.hitDone = self.meleeHit(16, 26)
		if t > 0.2:
			self.go("rest")
		return null
	if st == "rest":
		if t > 0.38:
			self.go("move")
			self.cd = MWorld.rnd(0.3, 0.8)
		return 0
	self.dir = 1 if dx > 0 else -1
	var busy = p.gun.state != "closed" or p.gun.loaded == 0
	if ad < 48 and abs(dy) < 28 and ground and cd < 0.5:
		self.go("windup")
		Sonido.play("warn")
		return 0
	if cd <= 0 and ad > 70 and ad < 195 and abs(dy) < 90 and ground and not busy and Mundo.sees(x, y - 18, p.x, p.y - 13):
		self.go("lassoUp")
		self.aim = atan2(p.y - 14 - (y - 18), dx)
		Sonido.play("warn")
		return 0
	if p.muzzle > 0 and ground and ad < 200 and JS.azar() < dt * 9:
		self.vy = -330
		self.ground = false
	self.climb(dx, dy, 420)
	return dir * speed * (1.45 if busy else 1) if busy or ad > 150 or cd > 0.6 else -dir * speed * 0.7 if ad < 90 else 0

# Lanza el pico en arco. Si no lo rematas (cabeza, golpe, explosión), el turno continúa: se levanta una vez.
func miner(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "down":
		self.h = 8
		self.downT -= dt
		if downT <= 0:
			self.h = 24
			self.up = true
			self.hp = maxHp * 0.6
			self.go("move")
			self.cd = 0.8
			Sonido.play("rise")
			VFX.puff(x, y, 6)
		return 0
	if st == "throwUp":
		if t > 0.5:
			var t2 = MWorld.clamp(ad / 210.0, 0.5, 1.05)
			self.throwShot(0, 0, { kind = "pick", vx = dx / t2, vy = (dy - 6) / t2 - MConfig.CFG.gravity * 0.7 * t2 / 2.0, grav = 0.7, h = 26, d = 0, dmg = 13 })
			Sonido.play("whip")
			self.go("move")
			self.cd = MWorld.rnd(1.5, 2.6)
			self.noPick = 1
		return 0
	if st == "windup":
		if t > 0.42:
			self.go("rest")
			Sonido.play("whip")
			self.vx = dir * 120
			self.meleeHit(15, 34)
		return 0
	if st == "rest":
		if t > 0.5:
			self.go("move")
		return 0
	self.noPick = max(0, (noPick if noPick else 0) - dt)
	self.dir = 1 if dx > 0 else -1
	if ad < 34 and abs(dy) < 26 and ground:
		self.go("windup")
		Sonido.play("warn")
		return 0
	if cd <= 0 and ad > 80 and ad < 290 and ground:
		self.go("throwUp")
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 390)
	return dir * speed

# Se hunde y persigue bajo tierra: sigue el surco de polvo y apártate antes de que rompa el suelo.
func digger(dt = null, p = null, dx = null, dy = null, ad = null):
	var floor_ = func(): return JS.at(MWorld.SOLID, Mundo.at(floori(float(x) / MWorld.T), floori(float(y + 2) / MWorld.T)))
	if st == "digUp":
		if t > 0.4:
			self.under = true
			self.go("under")
			Sonido.play("cava")
		return 0
	if st == "under":
		if JS.azar() < dt * 45:
			FX.add(x + MWorld.rnd(-8, 8), y - 1, MWorld.rnd(-40, 40), MWorld.rnd(-120, -30), 0.4, MWorld.pick([MArtPalette.PAL.earth[4], MArtPalette.PAL.sand[2]]), 3, 420)
		self.dir = 1 if dx > 0 else -1
		if ad < 9 and abs(dy) < 60 or t > 2.2:
			self.go("burst")
			self.vx = 0
			Sonido.play("warn")
			return 0
		return 0 if self.edge(dir, 4) else dir * 200
	if st == "burst":
		if JS.azar() < dt * 90:
			FX.add(x + MWorld.rnd(-12, 12), y, MWorld.rnd(-50, 50), MWorld.rnd(-190, -70), 0.5, MWorld.pick([MArtPalette.PAL.earth[4], MArtPalette.PAL.sand[2]]), 3, 420)
		if t > 0.42:
			self.under = false
			self.vy = -290
			self.ground = false
			VFX.slam(self)
			Sonido.play("slam")
			Juego.shake(4)
			if ad < 27 and dy < 6 and dy > -52:
				p.hurt(18, x)
				p.vy = -260
			self.go("open")
		return 0
	if st == "open":
		if t > 1.25:
			self.go("move")
			self.cd = MWorld.rnd(0.6, 1.4)
		return 0
	if st == "windup":
		var k = 2 if t > 0.52 else 1 if t > 0.28 else 0
		if k > (n if n else 0):
			self.n = k
			self.vx = dir * 200
			Sonido.play("whip")
			self.meleeHit(10, 32)
		if t > 0.8:
			self.go("move")
		return null if t > 0.28 else 0
	self.dir = 1 if dx > 0 else -1
	if ad < 36 and abs(dy) < 24 and ground:
		self.go("windup")
		self.n = 0
		Sonido.play("warn")
		return 0
	if cd <= 0 and ground and floor_.call() and ad < 320 and abs(dy) < 40:
		self.go("digUp")
		return 0
	self.climb(dx, dy, 380)
	return dir * speed

# Vive en el techo. Repta hasta quedar sobre ti y se deja caer. En el suelo es rápido y frágil, y vuelve a subir.
func stalker(dt = null, p = null, dx = null, dy = null, ad = null):
	var _f_up = func():
		var c = floori(float(x) / MWorld.T)
		var r = floori(float(y - 17) / MWorld.T)
		var n2 = 0
		while n2 < 13:
			if JS.at(MWorld.SOLID, Mundo.at(c, r)):
				return (r + 1) * MWorld.T
			r -= 1
			n2 += 1
		return null
	var up2 = _f_up
	if st == "hang":
		self.noGrav = true
		self.vy = 0
		var c = up2.call()
		if c == null or JS.lt(c, y - 40):
			self.go("drop")
			return 0
		self.y = c + 16
		self.dir = 1 if dx > 0 else -1
		if ad < 13 and dy > 10:
			self.go("dropUp")
			Sonido.play("warn")
			return 0
		return 0 if ad < 10 else dir * 105
	if st == "dropUp":
		self.noGrav = true
		self.vy = 0
		if t > 0.24:
			self.go("drop")
			self.vy = 330
			self.hitDone = false
			Sonido.play("whip")
		return 0
	if st == "drop":
		if not hitDone and ad < 17 and abs(p.y - 12 - y) < 22:
			self.hitDone = p.hurt(16, x)
		if ground:
			self.go("move")
			self.cling = MWorld.rnd(1.8, 3)
		return 0
	if st == "climb":
		self.noGrav = true
		self.vy = -330
		if vy >= 0 or t > 0.9:
			self.go("drop")
		var c2 = up2.call()
		if c2 != null and y - 16 <= c2 + 8:
			self.go("hang")
		return 0
	if st == "windup":
		if t > 0.26:
			self.go("lunge")
			self.vx = dir * 300
			self.vy = -170
			self.ground = false
			self.hitDone = false
			Sonido.play("whip")
		return 0
	if st == "lunge":
		if not hitDone and ad < 20 and abs(dy) < 26:
			self.hitDone = p.hurt(12, x)
		if t > 0.35 and ground:
			self.go("move")
		return null
	self.dir = 1 if dx > 0 else -1
	self.cling -= dt
	if cling <= 0 and ground and up2.call() != null:
		self.go("climb")
		self.vy = -330
		return 0
	if ad < 70 and abs(dy) < 30 and ground and cd <= 0:
		self.go("windup")
		self.cd = 1
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 400)
	return dir * speed

# Nada de lo que hace sigue una lógica: parpadea a otro sitio, estalla en esquirlas, grita o embiste.
func experiment(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "blink":
		if t > 0.3:
			var i = 0
			while i < 12:
				var nx = p.x + MWorld.rnd(-150, 150)
				var c = floori(nx / MWorld.T)
				var r = floori(float(p.y) / MWorld.T) - 3
				var k = 0
				while k < 7:
					if JS.at(MWorld.SOLID, Mundo.at(c, r)) and not JS.at(MWorld.SOLID, Mundo.at(c, r - 1)) and not JS.at(MWorld.SOLID, Mundo.at(c, r - 2)) and abs(nx - p.x) > 45 and c > 2 and c < MWorld.MW - 2:
						VFX.vanish(self)
						self.x = nx
						self.y = r * MWorld.T
						self.vx = 0
						VFX.vanish(self)
						i = 99
						break
					k += 1
					r += 1
				i += 1
			Sonido.play("parpadeo")
			self.go("move")
			self.cd = MWorld.rnd(0.1, 0.5)
		return 0
	if st == "castUp":
		if t > 0.6:
			var n2 = 9
			var o = MWorld.rnd(0, 1)
			for i2 in n2:
				self.throwShot(o + i2 * MFoes.TAU_G / n2, 150, { h = 20, d = 14, dmg = 11, life = 2 })
			Sonido.play("eshot")
			self.go("open")
			self.openFor = 0.55
		return 0
	if st == "chargeUp":
		if t > 0.45:
			self.go("charge")
			self.vx = dir * 330
			self.hitDone = false
			Sonido.play("grito")
		return 0
	if st == "charge":
		self.vx = dir * 330
		if not hitDone:
			self.hitDone = self.meleeHit(15, 22, 32)
		if t > 0.42 or bumped:
			self.go("open")
			self.openFor = 1.3 if bumped else 0.5
		return null
	if st == "scream":
		if t > 0.5 and not hitDone:
			self.hitDone = true
			Sonido.play("grito")
			VFX.ringOut(x, y - 18, 130, MArtPalette.PAL.violet[4])
			if JS.hypot(dx, dy) < 130:
				p.vx = sign(dx) * 360
				p.vy = -190
				Ojo.v = max(0, JS.num(Ojo.v) - 12)
			for b in Juego.shots:
				if b.get("mine"):
					b.life = 0
		if t > 0.8:
			self.go("move")
			self.cd = 0.4
		return 0
	if st == "open":
		if t > openFor:
			self.go("move")
			self.cd = MWorld.rnd(0.3, 1)
		return 0
	self.dir = 1 if dx > 0 else -1
	if cd <= 0 and ground and ad < 330:
		self.go(MWorld.pick(["blink", "scream", "chargeUp", "castUp"] if ad < 90 else ["blink", "blink", "castUp", "chargeUp"]))
		self.hitDone = false
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 390)
	return dir * speed if sin(Juego.time * 3 + home) > -0.3 else -dir * speed

# Arrastra su condena: una bola de hierro que barre medio círculo. Al caer deja un fuego azul que estalla.
func damned(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "swingUp":
		if t > 0.55:
			self.go("swing")
			self.hitDone = false
			Sonido.play("cadena")
		return 0
	if st == "swing":
		var a = -2.5 + t / 0.34 * 3
		var bx = x + dir * (cos(a) * 72)
		var by = y - 16 + sin(a) * 60
		self.ball = { x = bx, y = min(by, y - 4) }
		if not hitDone and JS.hypot(bx - p.x, by - (p.y - 13)) < 20:
			self.hitDone = p.hurt(18, x)
		if t > 0.34:
			VFX.puff(bx, y, 5)
			Sonido.play("thud")
			self.go("open")
		return 0
	if st == "open":
		if t > 0.85:
			self.ball = null
			self.go("move")
			self.cd = MWorld.rnd(0.4, 1.1)
		return 0
	self.dir = 1 if dx > 0 else -1
	if cd <= 0 and ad < 82 and abs(dy) < 60 and ground:
		self.go("swingUp")
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 370)
	return 0 if ad < 50 else dir * speed

# Las balas lo atraviesan salvo cuando ataca... o cuando lo miras con el Ojo Muerto.
func wraith(dt = null, p = null, dx = null, dy = null, ad = null):
	self.noGrav = true
	self.skipMove = true
	var t2 = Juego.time + home
	var _f_fly = func(tx2 = null, ty = null, v = null):
		var ax = tx2 - x
		var ay = ty - y
		var _t = JS.hypot(ax, ay)
		var d = _t if _t else 1
		self.vx += (float(ax) / d * v - vx) * min(1, dt * 2.4)
		self.vy += (float(ay) / d * v - vy) * min(1, dt * 2.4)
	var fly = _f_fly
	if st == "chargeUp":
		self.solid = true
		self.vx *= 0.93
		self.vy *= 0.93
		self.dir = 1 if dx > 0 else -1
		if t > 0.55:
			var _t2 = JS.hypot(dx, p.y - 2 - y)
			var d2 = _t2 if _t2 else 1
			self.vx = float(dx) / d2 * 330
			self.vy = float(p.y - 2 - y) / d2 * 330
			self.go("charge")
			self.hitDone = false
			Sonido.play("grito")
	elif st == "charge":
		self.solid = true
		if not hitDone and ad < 17 and abs(dy) < 28:
			self.hitDone = p.hurt(14, x)
		if t > 0.6:
			self.go("open")
	elif st == "open":
		self.solid = true
		self.vx *= 0.96
		self.vy *= 0.96
		if t > 0.8:
			self.solid = false
			self.go("move")
			self.cd = MWorld.rnd(1, 2)
	else:
		self.solid = false
		self.dir = 1 if dx > 0 else -1
		fly.call(p.x + cos(t2 * 0.9) * 120, p.y - 38 + sin(t2 * 1.3) * 34, speed * 1.5)
		if cd <= 0 and JS.hypot(dx, dy) < 210:
			self.go("chargeUp")
			Sonido.play("warn")
	self.x = MWorld.clamp(x + vx * dt, 20, MWorld.WORLD_W - 20)
	self.y = MWorld.clamp(y + vy * dt, 34, MWorld.WORLD_H - 50)
	return null

# Su aureola devuelve las balas de frente. Rodéalo, usa balas finas o espera a que clave la maza.
func guardian(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "slamUp":
		if t > 0.7:
			Sonido.play("slam")
			Sonido.play("bell")
			Juego.shake(6)
			VFX.slam(self)
			if ad < 50 and abs(dy) < 34:
				p.hurt(22, x)
			for s in [-1, 1]:
				Juego.shots.append({ wave = true, x = x + s * 18, y = y - 5, vx = s * 210, vy = 0, life = 0.9, dmg = 15 })
			self.go("open")
			self.openFor = 1.5
		return 0
	if st == "castUp":
		if t > 0.5 and not hitDone:
			self.hitDone = true
			for k in [0, 1, 2]:
				Juego.pillar(p.x + (k - 1) * 46 + p.vx * 0.25, p.y, 0.55 + k * 0.16)
		if t > 1.1:
			self.go("move")
			self.cd = MWorld.rnd(1.2, 2)
		return 0
	if st == "open":
		if t > openFor:
			self.go("move")
			self.cd = MWorld.rnd(0.5, 1.1)
		return 0
	var face = 1 if dx > 0 else -1
	if face != dir:
		self.turn += dt
		if turn > 0.55:
			self.dir = face
			self.turn = 0
		return 0
	self.turn = 0
	if cd <= 0 and ground:
		if ad < 66 and abs(dy) < 40:
			self.go("slamUp")
			Sonido.play("warn")
			return 0
		if ad < 320:
			self.go("castUp")
			self.hitDone = false
			Sonido.play("coro")
			return 0
	self.climb(dx, dy, 380)
	return 0 if self.edge(dir) and dy < 20 else dir * speed

# Encadena tres ataques: salto aplastante, vómito en abanico y púas que corren por el suelo. Queda abierta al terminar.
func abom(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "leapUp":
		if t > 0.5:
			self.go("leap")
			self.vy = -390
			self.vx = MWorld.clamp(dx / 0.78, -280, 280)
			self.ground = false
			Sonido.play("grito")
		return 0
	if st == "leap":
		if ground and t > 0.15:
			VFX.slam(self)
			Sonido.play("slam")
			Juego.shake(7)
			if ad < 44 and abs(dy) < 30:
				p.hurt(20, x)
			self.vx = 0
			self.next()
		return null
	if st == "throwUp":
		if t > 0.45:
			for i in 4:
				var t2 = 0.7 + i * 0.12
				self.throwShot(0, 0, {
					kind = "acid", vx = MWorld.clamp(dx, -260, 260) / t2 + (i - 1.5) * 34, vy = dy / t2 - MConfig.CFG.gravity * 0.6 * t2 / 2.0, grav = 0.6, h = 24, d = 0,
					dmg = 12,
				 })
			Sonido.play("escupe")
			self.next()
		return 0
	if st == "castUp":
		if t > 0.45:
			for i2 in range(1, 8):
				Juego.spike(x + dir * (18 + i2 * 27), y, 0.12 * i2)
			Sonido.play("cava")
			self.next()
		return 0
	if st == "open":
		if t > 1.7:
			self.go("move")
			self.cd = 0.5
			self.chainN = 0
		return 0
	self.dir = 1 if dx > 0 else -1
	if cd <= 0 and ground and ad < 330:
		self.chainN = chainN if chainN else 0
		self.go(JS.at(["leapUp", "throwUp", "castUp"], (chainN + int(home)) % 3))
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 390)
	return dir * speed

func next():
	self.chainN = (chainN if chainN else 0) + 1
	if chainN >= 3:
		self.go("open")
	else:
		self.go("move")
		self.cd = 0.35

