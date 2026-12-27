class_name EnemigoFoesLinea
extends EnemigoBossVentura
## LA PLANTILLA DE LA COMPAÑÍA: guarda, fogonero y escribiente. Y el buitre, que es autónomo. Mismo contrato que foes.js
# «Enemy» en js/foes-linea.js



# Carabina a media distancia y porra de cerca. El primero que te ve toca el silbato: los demás dejan de estar distraídos
func guarda(dt = null, p = null, dx = null, dy = null, ad = null):
	if not blew:
		self.blew = true
		if JS.azar() < 0.6:
			Sonido.play("silbato")
			VFX.word("¡PIII!", x, y - 36)
			for e in Juego.enemies:
				if JS.eq(e.kind, "guarda") and abs(e.x - x) < 330:
					e.alert = true
					e.blew = true
	if st == "aim":
		if t < 0.5:
			self.aim = atan2(p.y - 13 - (y - 18), dx)
			self.dir = 1 if dx > 0 else -1
		if t > 0.68:
			self.throwShot(aim, 380, { kind = "lead", dmg = 12, h = 18, d = 18 })
			Sonido.play("eshot")
			VFX.muzzle(self, aim, 18)
			self.vx -= cos(aim) * 60
			self.go("rest")
			self.cd = MWorld.rnd(1.3, 2.2)
		return 0
	if st == "windup":
		if t > 0.34:
			self.go("lunge")
			self.vx = dir * 210
			Sonido.play("whip")
			self.hitDone = false
		return 0
	if st == "lunge":
		if not hitDone:
			self.hitDone = self.meleeHit(11, 27)
		if t > 0.22:
			self.go("rest")
		return null
	if st == "rest":
		if t > 0.4:
			self.go("move")
		return 0
	self.dir = 1 if dx > 0 else -1
	if ad < 34 and abs(dy) < 24 and ground and cd < 0.8:
		self.go("windup")
		Sonido.play("warn")
		return 0
	if cd <= 0 and ad < 300 and ground and Mundo.sees(x, y - 18, p.x, p.y - 14):
		self.go("aim")
		self.aim = atan2(p.y - 13 - (y - 18), dx)
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 390)
	return dir * speed if ad > 190 else -dir * speed * 0.8 if ad < 84 and not self.edge(-dir) else 0

# Palea brasas por encima de lo que haya en medio. De cerca, la pala. Lento: se le ve venir, pero no se para
func fogonero(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "throwUp":
		var k = floori((t - 0.55) / 0.12)
		if t > 0.55 and k >= (n if n else 0) and k < 4:
			self.n = k + 1
			var t2 = MWorld.rnd(0.75, 1.05)
			self.throwShot(0, 0, { kind = "brasa", vx = (dx + (k - 1.5) * 34) / t2, vy = (dy + 30) / t2 - MConfig.CFG.gravity * 0.6 * t2 / 2.0, grav = 0.6, h = 34, d = 0, dmg = 11 })
			Sonido.play("escupe")
		if t > 1.15:
			self.go("rest")
			self.cd = MWorld.rnd(1.4, 2.4)
		return 0
	if st == "windup":
		if t > 0.52:
			self.go("lunge")
			self.vx = dir * 230
			Sonido.play("whip")
			self.hitDone = false
		return 0
	if st == "lunge":
		if not hitDone:
			self.hitDone = self.meleeHit(19, 38, 34)
		if t > 0.26:
			self.go("rest")
			self.cd = max(cd, 0.5)
		return null
	if st == "rest":
		if t > 0.7:
			self.go("move")
		return 0
	self.dir = 1 if dx > 0 else -1
	if ad < 46 and abs(dy) < 30 and ground:
		self.go("windup")
		Sonido.play("warn")
		return 0
	if cd <= 0 and ad > 70 and ad < 290 and ground:
		self.go("throwUp")
		self.n = 0
		Sonido.play("warn")
		return 0
	return 0 if self.edge(dir) else dir * speed

# Salpica tinta que se lo piensa y gira. Si te acercas, tacha su sitio y aparece en otro
func escribiente(dt = null, p = null, dx = null, dy = null, ad = null):
	self.blinkCd = (blinkCd if blinkCd != null else 0) - dt
	if st == "blink":
		self.under = t > 0.18 and t < 0.5
		if t > 0.34 and not moved:
			self.moved = true
			VFX.puff(x, y - 12, 8, 0, ["#212349", "#4d4a8c"])
			var _f_at = func(x2 = null):
				var c = floori(float(x2) / MWorld.T)
				var r = floori(float(y - 4) / MWorld.T)
				return x2 > 4 * MWorld.T and x2 < MWorld.WORLD_W - 4 * MWorld.T and not JS.at(MWorld.SOLID, Mundo.at(c, r)) and not JS.at(MWorld.SOLID, Mundo.at(c, r - 1)) and (JS.at(MWorld.SOLID, Mundo.at(c, r + 1)) or Mundo.isPlat(c, r + 1))
			var at = JS.busca([140, -140, 90, -90].map(func(q = null): return p.x + q), _f_at)
			if at != null:
				self.x = at
			VFX.puff(x, y - 12, 8, 0, ["#212349", "#4d4a8c"])
		if t > 0.6:
			self.under = false
			self.go("move")
			self.cd = 0.25
		return 0
	if st == "castUp":
		var k = floori((t - 0.5) / 0.2)
		if t > 0.5 and k >= (n if n else 0) and k < 2:
			self.n = k + 1
			self.throwShot(atan2(p.y - 14 - (y - 18), dx) + (-0.45 if k else 0.45), 185, { kind = "tinta", home = 230, dmg = 10, h = 20, d = 14, life = 2.6 })
			Sonido.play("pluma")
			Sonido.play("escupe")
		if t > 1:
			self.go("rest")
			self.cd = MWorld.rnd(1.5, 2.4)
		return 0
	if st == "rest":
		if t > 0.35:
			self.go("move")
		return 0
	self.dir = 1 if dx > 0 else -1
	if ad < 62 and abs(dy) < 40 and blinkCd <= 0 and ground:
		self.go("blink")
		self.moved = false
		self.blinkCd = MWorld.rnd(3, 4.5)
		Sonido.play("papel")
		return 0
	if cd <= 0 and ad < 300:
		self.go("castUp")
		self.n = 0
		Sonido.play("warn")
		return 0
	return dir * speed if ad > 200 and not self.edge(dir) else 0

# Da vueltas en alto y cae en picado sobre donde estabas. Después del picado se queda un segundo en el suelo, con cara de haber fallado
func buitre(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "rest" and t < 0.9:
		return 0
	if st == "rest":
		self.go("move")
	self.noGrav = true
	var _f_to = func(x2 = null, y2 = null, v = null, k = null):
		var a = atan2(y2 - y, x2 - x)
		self.vx += (cos(a) * v - vx) * min(1, dt * k)
		self.vy += (sin(a) * v - vy) * min(1, dt * k)
	var to = _f_to
	if st == "leapUp":
		self.vx *= 0.9
		self.vy = -26
		self.dir = 1 if dx > 0 else -1
		if t > 0.45:
			self.aim = atan2(p.y - 8 - y, dx)
			self.go("leap")
			self.hitDone = false
			Sonido.play("whip")
		return null
	if st == "leap":
		self.vx = cos(aim) * 380
		self.vy = sin(aim) * 380
		if not hitDone and JS.hypot(dx, dy + 8) < 20:
			self.hitDone = p.hurt(12, x)
		if ground or wall or t > 0.75:
			self.vx *= 0.2
			self.vy = 0
			self.go("rest" if ground else "move")
			self.cd = MWorld.rnd(1.2, 2.2)
		return null
	self.side = side if side else MWorld.pick([-1, 1])
	if bumped or JS.azar() < dt * 0.25:
		self.side = -side
	to.call(p.x + side * (90 + sin(Juego.time * 1.3 + home) * 40), p.y - 96 + sin(Juego.time * 2 + home) * 14, speed, 2.6)
	self.dir = 1 if vx > 0 else -1
	if cd <= 0 and ad < 190 and dy > 30 and Mundo.sees(x, y - 6, p.x, p.y - 14):
		self.go("leapUp")
		Sonido.play("warn")
	return null

