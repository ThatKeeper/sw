class_name EnemigoFoesConfines
extends EnemigoFoes
## Los tres enemigos de los Confines. Mismo contrato que foes.js: ficha en KINDS y método de IA con el mismo nombre.
# «Enemy» en js/foes-confines.js



# Caza en manada: rodea a media distancia y solo muerde uno a la vez. Salta bajo: sáltalo tú o recíbelo con la culata.
func coyote(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "windup":
		if t > 0.34:
			self.go("leap")
			self.vx = dir * 300
			self.vy = -185
			self.ground = false
			self.hitDone = false
			Sonido.play("whip")
		return 0
	if st == "leap":
		if not hitDone and ad < 19 and abs(dy) < 20:
			self.hitDone = p.hurt(10, x)
		if ground and t > 0.12:
			self.go("rest")
			self.cd = MWorld.rnd(0.8, 1.8)
		return null
	if st == "rest":
		if t > 0.32:
			self.go("move")
		return 0
	var busy = Juego.enemies.any(func(e = null): return e != self and JS.eq(e.kind, "coyote") and not e.dead and (e.st == "windup" or e.st == "leap"))
	var face = 1 if dx > 0 else -1
	self.side = side if side else (-1 if JS.azar() < 0.5 else 1)
	if ground and cd <= 0 and not busy and ad > 24 and ad < 96 and abs(dy) < 34:
		self.dir = face
		self.go("windup")
		Sonido.play("warn")
		return 0
	var goal = p.x + side * 92 if cd > 0 or busy else p.x
	var gx = goal - x
	if bumped:
		self.side = -side
	if abs(gx) < 8:
		self.dir = face
		return 0
	self.dir = 1 if gx > 0 else -1
	self.climb(gx, dy, 370)
	return dir * speed

# Lanza recibos en abanico. Si llega a tocarte con el maletín te embarga plata y echa a correr: alcánzalo y paga el doble.
func recaudador(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "castUp":
		if t > 0.5:
			var a = atan2(p.y - 14 - (y - 18), dx)
			for k in [-0.2, 0, 0.2]:
				self.throwShot(a + k, 215, { kind = "lead", dmg = 9, h = 18, d = 14 })
			Sonido.play("papel")
			self.go("rest")
			self.cd = MWorld.rnd(1.4, 2.4)
		return 0
	if st == "windup":
		if t > 0.36:
			self.go("lunge")
			self.vx = dir * 250
			self.hitDone = false
			Sonido.play("whip")
		return 0
	if st == "lunge":
		if not hitDone and self.meleeHit(11, 26):
			self.hitDone = true
			var n2 = min(20, Campana.S.get("silver", NAN)) if Juego.camp else 0
			if n2:
				Campana.S.silver = Campana.S.get("silver") - n2
				self.loot = (loot if loot else 0) + n2
				self.flee = 3
				Sonido.play("moneda")
				Interfaz.say(("Te han embargado " + JS.s(n2)) + " de plata")
		if t > 0.3:
			self.go("rest")
		return null
	if st == "rest":
		if t > 0.45:
			self.go("move")
		return 0
	if flee > 0:
		self.flee -= dt
		self.dir = -1 if dx > 0 else 1
		if not bumped and not self.edge(dir):
			return dir * speed * 1.9
		self.flee = 0
	self.dir = 1 if dx > 0 else -1
	if ad < 46 and abs(dy) < 26 and ground:
		self.go("windup")
		Sonido.play("warn")
		return 0
	if cd <= 0 and ad > 70 and ad < 280 and ground and Mundo.sees(x, y - 18, p.x, p.y - 14):
		self.go("castUp")
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 390)
	return -dir * speed if loot and ad < 130 else dir * speed

# Guarda las horas. Pincha con el chuzo a dos cuerpos de distancia y, si le dejas dar la hora, levanta a los suyos y te vacía el Ojo.
func sereno(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "castUp":
		if t > 0.95:
			Sonido.play("bell")
			VFX.ringOut(x, y - 18, 150, MArtPalette.PAL.ember[3])
			if JS.hypot(dx, dy) < 150:
				Ojo.v = max(0, JS.num(Ojo.v) - 18)
				p.hurt(6, x)
			for e in Juego.enemies:
				if e != self and not e.dead and not e.asleep and JS.hypot(e.x - x, e.y - y) < 190:
					e.hp = min(e.maxHp, e.hp + e.maxHp * 0.12)
					VFX.puff(e.x, e.y - 10, 4, 0, [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]])
			self.go("open")
			self.bellCd = MWorld.rnd(5, 7)
		return 0
	if st == "open":
		if t > 1:
			self.go("move")
		return 0
	if st == "windup":
		if t > 0.48:
			self.go("lunge")
			self.vx = dir * 190
			Sonido.play("whip")
			self.meleeHit(16, 56, 24)
		return 0
	if st == "lunge":
		if t > 0.22:
			self.go("rest")
		return null
	if st == "rest":
		if t > 0.6:
			self.go("move")
			self.cd = MWorld.rnd(0.3, 0.9)
		return 0
	self.bellCd = (bellCd if bellCd != null else MWorld.rnd(1, 3)) - dt
	self.dir = 1 if dx > 0 else -1
	if ground and bellCd <= 0 and ad < 260:
		self.go("castUp")
		Sonido.play("warn")
		return 0
	if ground and cd <= 0 and ad < 54 and abs(dy) < 24:
		self.go("windup")
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 370)
	return 0 if ad < 36 else dir * speed

