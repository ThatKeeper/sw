class_name EnemigoBossVentura
extends EnemigoBosses
## CUARTO JEFE, opcional. EVARISTO VENTURA lleva la caja fuerte en el cuerpo: dura cerrada, blanda cuando la abre para contar.
## Sus contratos te persiguen y, si te alcanzan, te embargan el arma que lleves en la mano (Player.embargo): hay que cambiar.
# «Enemy» en js/boss-ventura.js



func venturaSuyo(dt = null, p = null, dx = null, dy = null, ad = null):
	var ph = phase if phase != null else 1
	var _f_end = func(cd2 = 0.4):
		if cd2 == null:
			cd2 = 0.4
		self.go("move")
		self.cd = cd2
		self.n = 0
	var end = _f_end
	if self.phaseUp([0.65, 0.3]):
		self.go("roar")
		self.vx = 0
		Juego.shots = []
		Sonido.play("grito")
		Sonido.play("gate")
		Juego.shake(9)
		Juego.banner("INTERESES" if phase == 2 else "BANCARROTA", "Los recaudadores acuden a su dueño" if phase == 2 else "Lo tira todo por la ventana. No hay ventana")
		return 0
	if st == "roar":
		if t > 1.1:
			if ph == 2:
				self.hire(p)
			end.call(0.3)
		return 0
	if st == "open":
		if t > (1.9 if ph == 3 else 2.3):
			Sonido.play("closed")
			end.call(0.45)
		return 0
	if st == "throwUp":
		# contratos que persiguen
		var k = floori((t - 0.5) / 0.32)
		if t > 0.5 and k >= (n if n else 0) and k < 1 + ph:
			self.n = k + 1
			self.throwShot(atan2(p.y - 14 - (y - 40), dx) + (k - ph / 2.0) * 0.5, 165, { kind = "contrato", home = 260, h = 40, d = 22, dmg = 9, life = 3.2 })
			Sonido.play("papel")
		if t > 0.6 + 0.32 * (1 + ph):
			self.go("open")
		return 0
	if st == "castUp":
		# lluvia de monedas en parábola
		var k2 = floori((t - 0.45) / 0.09)
		var max_ = 8 + ph * 4
		if t > 0.45 and k2 >= (n if n else 0) and k2 < max_:
			self.n = k2 + 1
			var t2 = 1.15
			var tx2 = p.x + (k2 - max_ / 2.0) * 30 + MWorld.rnd(-10, 10)
			self.throwShot(0, 0, { kind = "coin", vx = (tx2 - x) / t2, vy = (y - 8 - (y - 58)) / t2 - MConfig.CFG.gravity * 0.6 * t2 / 2.0, grav = 0.6, h = 58, d = 0, dmg = 10 })
			Sonido.play("moneda")
		if t > 0.7 + max_ * 0.09:
			self.go("open")
		return 0
	if st == "chargeUp":
		self.dir = 1 if dx > 0 else -1
		if t > 0.65:
			self.go("charge")
			self.hitDone = false
			self.turns = 1 if ph == 3 else 0
			Sonido.play("whip")
		return 0
	if st == "charge":
		# rueda como una caja cuesta abajo; al chocar se queda abierta
		if JS.azar() < dt * 50:
			FX.add(x - dir * 20, y, -dir * 60, MWorld.rnd(-90, -20), 0.35, MArtPalette.PAL.ember[3], 2, 400)
		if not hitDone and ad < 32 and JS.gt(p.y, y - 54):
			self.hitDone = p.hurt(19, x)
		var _t = JS.lt(x, 5 * MWorld.T) and dir < 0 or JS.gt(x, MWorld.WORLD_W - 5 * MWorld.T) and dir > 0
		var wall2 = _t if _t else bumped
		if wall2 or t > 1.5:
			if wall2:
				Sonido.play("slam")
				Juego.shake(8)
			var _t2 = turns
			self.turns -= 1
			if _t2 > 0:
				self.dir = 1 if dx > 0 else -1
				self.t = 0
				self.hitDone = false
				return dir * 330
			self.go("open")
			return 0
		return dir * 330
	if st == "slamUp":
		# bastonazo: dos ondas por el suelo
		if t > 0.6:
			Sonido.play("slam")
			Juego.shake(7)
			var x2 = x + dir * 36
			VFX.slamAt(x2, y)
			if abs(p.x - x2) < 32 and JS.gt(p.y, y - 46):
				p.hurt(18, x)
			for s in [-1, 1]:
				Juego.shots.append({ wave = true, x = x2 + s * 14, y = y - 5, vx = s * 200, vy = 0, life = 1, dmg = 13 })
			self.n = (n if n else 0) + 1
			if n < ph:
				self.t = 0.15
				self.dir = 1 if dx > 0 else -1
			else:
				end.call(0.7)
		return 0
	self.dir = 1 if dx > 0 else -1
	if cd <= 0:
		var o = ["slamUp", "slamUp", "chargeUp"] if ad < 80 else ["throwUp", "castUp", "chargeUp", "slamUp"]
		var sel = func(): return Habitos.elige(o, func(q = null): return Habitos.peso(q, null, ad))
		var c = sel.call()
		if JS.eq(c, lastSt):
			c = sel.call()
		self.lastSt = c
		self.go(c)
		self.n = 0
		Sonido.play("warn")
		if ph > 1 and JS.azar() < 0.22:
			self.hire(p)
		return 0
	return dir * speed if ad > 90 else 0

func hire(p = null):
	if Juego.enemies.filter(func(e = null): return e.minion).size() > 1:
		return
	for s in [-1, 1]:
		Juego.enemies.append(Enemigo.new("recaudador", MWorld.clamp(p.x + s * 160, 6 * MWorld.T, MWorld.WORLD_W - 6 * MWorld.T), y, { alert = true, minion = true, hp = 30 }))

