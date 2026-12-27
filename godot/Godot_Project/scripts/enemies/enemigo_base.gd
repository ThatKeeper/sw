class_name EnemigoBase
extends RefCounted
# «Enemy» en js/enemies.js

var hp = 0
var maxHp = 0
var rising = 0
var kind
var st
var stun = 0
var t = 0
var voxT = 0
var quietT = 0
var x
var y
var dead = false
var under = false
var asleep = false
var solid = false
var alert = false
var dir = 0
var h = 0
var flash = 0
var lastHead = false
var wob = 0
var vx = 0
var vy = 0
var ground = false
var cd = 0
var wasBroken = false
var broken = 0
var w = 0
var idle = 0
var home
var step = 0
var wall = 0
var speed = 0
var trait_
var drop = 0
var hop = 0
var burn = 0
var tambaleo = 0
var mando
var cojo = 0
var noGrav = false
var vxAntes = 0
var skipMove = false
var anim = 0
var stepD = 0
var bumped
var onPlat = false
var hitDone = false
var aim = 0
var openFor = 0
var turn = 0
var ammo = 0
var fired = false
var rollCd = 0
var n = 0
var rope = 0
var caught = false
var downT = 0
var up = false
var noPick = 0
var cling = 0
var ball
var chainN = 0
var side = 0
var loot = 0
var flee = 0
var bellCd = 0
var phase = 0
var duelAt = 0
var duelDone = false
var rang = false
var arm
var tx
var wait = 0
var lastSt
var lift = 0
var turns = 0
var blew = false
var blinkCd = 0
var moved = false
var plus = false
var contraT = 0
var abierto = 0
var mv
var abollado = 0
var marca = 0
var marcaT = 0
var lanzado = 0
var lanzaCon
var arma
var armaT = 0
var manco = 0
var ciego = 0
var duda = 0
var cauto = false
var dudo = false
var oye
var busca
var visto
var sinVer = 0
var salta = false
var mision
var huye
var miraT = 0
var ve = false
var sinMiedo = false
var tag
var cubre
var cubreT = 0
var rodeaT = 0
var altoT = 0
var olio = false
var quiebro = 0
var fuera = false
var idx = 0
var shadow = 0
var minion = false
var dropped
var sobre
var id
var falls
var oro
var net
var bank
var sq = 0
var fallV = 0
var pose
var inv = 0
var last
var fury = false
var lastNew
var amb = false
var fuse = 0
var on
var life = 0
var was = 0
var herido = false
var elite = 0
var exposed:
	get:
		return _get_exposed()


func _get_exposed():
	return JS.eq(kind, "brute") and (st == "open" or stun > 0)

func _init(kind2 = null, x2 = null, y2 = null, o = null):
	if o == null:
		o = {}
	var k = MEnemies.KINDS.get(JS.k(kind2))
	JS.asigna(self, [
		{
			kind = kind2, x = x2, y = y2, w = k.get("w"), h = k.get("h"), hp = k.get("hp"), speed = k.get("speed", NAN) * MWorld.rnd(0.9, 1.1), vx = 0, vy = 0,
			dir = -1, st = "move", t = 0, cd = MWorld.rnd(0.5, 1.4), stun = 0, flash = 0, drop = 0, turn = 0, hop = 0, anim = MWorld.rnd(0, 6),
			rising = 0.75 if k.get("undead") else 0, ground = true, maxHp = k.get("hp"), home = x2, alert = not Juego.camp, broken = 0, burn = 0,
		 },
		o,
	])
	if o.get("elite"):
		self.hp = floori(k.get("hp", NAN) * o.get("elite", NAN) + 0.5)
		self.maxHp = hp
	if k.get("init"):
		k.init.call(self)
	if rising:
		Sonido.play("rise")

func go(st2 = null):
	self.st = st2
	self.t = 0
	if MEnemies.TELLS.has(st2) or MEnemies.LOUD.has(st2):
		self.cry("ataque")

func cry(ev = null):
	if JS.eq(kind, "dummy") or not Sonido.ctx:
		return
	var t2 = Juego.time
	if ev != "muerte" and t2 < (voxT if voxT else 0):
		return
	self.voxT = t2 + { calma = 1.2, alerta = 0.9, ataque = 0.7, dolor = 0.28, muerte = 9 }.get(ev, NAN)
	self.quietT = MWorld.rnd(2.4, 6)
	var from = Sonido.from
	Sonido.from = null
	Sonido.place(x, y, func(): return Sonido.foe(kind, ev))
	Sonido.from = from

func damage(n2 = null, o = null):
	var K = MEnemies.KINDS.get(JS.k(kind))
	if dead or rising > 0 or under or asleep:
		return false
	if K.get("ghost") and not solid and not Ojo.on:
		VFX.puff(o.get("x", x), o.get("y") if o.get("y") != null else y - 14, 2, 0, [MArtPalette.PAL.violet[3], MArtPalette.PAL.violet[2]])
		return null
	# primer golpe por sorpresa
	if not alert:
		self.wake()
		n2 = JS.num(n2) * Otra.sneak
	if o.get("eye"):
		n2 = JS.num(n2) * MConfig.CFG.eye.bonus
	if Juego.camp and MEnemies.MINE.has(kind) and Exped.done("turno"):
		n2 = JS.num(n2) * 1.3
	var clean = true
	var head = false
	Contra.antes(self, o)
	if JS.eq(kind, "brute"):
		var front = o.get("dir") != dir if o.get("dir") else o.get("dir")
		if exposed:
			n2 = JS.num(n2) * 1.5
		elif front and not o.get("blast"):
			clean = not not o.get("fine")
			n2 = JS.num(n2) * 0.5 if o.get("fine") else 0 if o.get("melee") else JS.num(n2) * 0.15
	elif K.get("guard"):
		var g = K.guard.call(self, n2, o)
		n2 = g.get("n")
		clean = g.get("clean")
		head = not not g.get("head")
		if head:
			n2 = JS.num(n2) * (o.get("head") if o.get("head") else MConfig.CFG.dmg.head)
	elif not o.get("melee") and not o.get("blast") and o.get("y", NAN) < y - h + 9:
		head = true
		n2 = JS.num(n2) * (o.get("head") if o.get("head") else MConfig.CFG.dmg.head)
	if JS.gt(n2, 0):
		n2 = JS.num(Contra.suma(self, n2, o)) * Velada.suma(self, o)
	n2 = Asist.bite(Otra.dmg(self, n2, JS.une([o, {"headshot": true}]) if head else o))
	self.hp = self.hp - JS.num(n2)
	self.flash = 0.08 if clean else 0
	self.lastHead = head
	if JS.eq(kind, "dummy"):
		self.wob = 0.4
	elif not K.get("heavy"):
		self.stun = max(stun, 0.45 if o.get("melee") else 0.7 if o.get("blast") else 0.13)
		if o.get("melee") or o.get("blast") or head:
			self.go("move")
		self.vx = o.get("dir", NAN) * (230 if o.get("melee") else 95 * (1 if o.get("a") == null else max(0.15, abs(cos(o.get("a", NAN))))))
		if o.get("melee") or o.get("blast"):
			self.vy = -130
			self.ground = false
	elif o.get("blast"):
		self.stun = max(stun, 1.3)
		self.go("move")
	# Interrupción: la recortada a quemarropa y el fusil a la cabeza cortan cualquier ataque anunciado
	if o.get("stop") and MEnemies.TELLS.has(st) and not K.get("boss"):
		self.go("move")
		self.stun = max(stun, 1)
		self.cd = 1
		VFX.word("¡CRAC!", x, y - h)
		Juego.style("stop", 20)
	if K.get("onHurt"):
		K.onHurt.call(self, n2, o, head)
	if clean:
		Contra.miembro(self, n2, o, head)
	if Juego.camp and not K.get("boss") and K.get("hp", NAN) >= 30 and hp > 0 and not wasBroken and hp <= maxHp * Campana.execAt:
		self.wasBroken = true
		self.broken = MConfig.CFG.exec.time
		self.stun = MConfig.CFG.exec.time
		self.go("move")
		self.vx = 0
		Sonido.play("broken")
		Campana.onBroken(self)
	VFX.hurt(self, n2, o, clean, head)
	if head:
		Sonido.play("head")
		Juego.style("head", 12)
		Ojo.gain("head")
	if hp <= 0:
		self.die(o)
	elif clean:
		self.cry("dolor")
	return clean

func die(o = null):
	var K = MEnemies.KINDS.get(JS.k(kind))
	# hay quien no muere a la primera
	if K.get("onDie") and K.onDie.call(self, o) == false:
		return
	self.dead = true
	self.cry("muerte")
	Sonido.play("die")
	VFX.kill(self, o)
	if JS.eq(kind, "dummy"):
		Juego.dummyBack.append({ x = x, y = y, t = 2.5 })
		return
	var big = not not K.get("heavy")
	Juego.freeze(0.12 if big else 0.035)
	Juego.shake(8 if big else 3)
	Juego.kills += 1
	Juego.style("kill-" + ("melee" if o.get("melee") else "blast" if o.get("blast") else "fine" if o.get("fine") else "shot"), 50 if big else 18)
	var n2 = floori(MEnemies.KINDS.get(JS.k(kind)).get("souls", NAN) * (MConfig.CFG.souls * Otra.souls if Juego.camp else 1) + 0.5) + (1 if o.get("melee") else 0) + (2 if Juego.camp and o.get("fine") and not o.get("melee") and Campana.up("hambriento") else 0)
	if Juego.camp and (o.get("melee") or o.get("exec")) and Campana.up("sangria"):
		Juego.player.heal(4)
	for i in n2:
		Juego.souls.append({ x = x, y = y - h / 2.0, vx = MWorld.rnd(-90, 90), vy = MWorld.rnd(-150, -40), t = 7 })
	Ojo.gain("kill")
	if Juego.camp:
		Otra.kill(self)
		Campana.killed(self, o)

func wake():
	if alert:
		return
	self.alert = true
	Sentidos.despierta(self)
	self.cry("alerta")
	self.cd = max(cd, 0.35)
	VFX.alert(self)
	for e in Juego.enemies:
		if not e.alert and JS.hypot(e.x - x, e.y - y) < 170:
			e.alert = true
			e.cd = MWorld.rnd(0.5, 1.2)

func edge(dir2 = null, d = 10):
	if d == null:
		d = 10
	var c = floori((x + dir2 * (w / 2.0 + d)) / MWorld.T)
	var r = floori(float(y) / MWorld.T)
	for i in 2:
		var t2 = Mundo.at(c, r + i)
		if JS.at(MWorld.SOLID, t2) or t2 == MWorld.PLAT:
			return false
		if t2 == MWorld.SPIKE or t2 == MWorld.OOZE:
			return true
	return true

func patrol(dt = null):
	# antes de verte: ronda corta alrededor de su sitio
	if Sentidos.nota(self, dt):
		self.wake()
	self.idle = (idle if idle != null else MWorld.rnd(0, 2)) - dt
	if idle <= 0:
		self.idle = MWorld.rnd(1.2, 3)
		self.step = 0 if JS.azar() < 0.45 else -1 if JS.gt(x, home + 40) else 1 if JS.lt(x, home - 40) else MWorld.pick([-1, 1])
	if not step or self.edge(step) or wall:
		if wall:
			self.step = -step
		return 0
	self.dir = step
	return step * speed * 0.38

func throwShot(a = null, v = null, o = null):
	if o == null:
		o = {}
	if Cielo.aim and not MEnemies.KINDS.get(JS.k(kind)).get("boss"):
		a += MWorld.rnd(-Cielo.aim, Cielo.aim)
	var h2 = o.get("h", 18)
	var d = o.get("d", 12)
	Juego.shots.append(JS.une([{"x": x + cos(a) * d, "y": y - h2 + sin(a) * d, "vx": cos(a) * v, "vy": sin(a) * v, "life": 3, "dmg": 12, "from": self}, o]))

func meleeHit(dmg = null, reach = null, tall = 28):
	if tall == null:
		tall = 28
	var p = Juego.player
	var dx = p.x - x
	var dy = p.y - y
	return p.hurt(dmg, x) if dx * dir > -10 and abs(dx) < reach and abs(dy) < tall else false

func update(dt = null):
	dt *= Trastorno.paso(x, y)
	if asleep:
		return
	var p = Juego.player
	if trait_ == "veloz":
		dt *= 1.38
	self.flash = max(0, flash - dt)
	self.drop = max(0, drop - dt)
	self.cd -= dt
	self.t += dt
	self.hop -= dt
	var _si = broken > 0
	if _si:
		self.broken -= dt
		_si = broken <= 0
	if _si:
		self.hp = max(hp, maxHp * 0.4)
	if burn > 0:
		self.burn -= dt * (2.5 if Cielo.wet else 1)
		self.hp = self.hp - JS.num(Asist.bite(9 * dt))
		if JS.azar() < dt * 14:
			FX.add(x + MWorld.rnd(-6, 6), y - MWorld.rnd(4, h), MWorld.rnd(-10, 10), -40, 0.4, MWorld.pick([MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[3]]), 2, -60)
		if hp <= 0:
			return self.die({ dir = 1 })
	if wob:
		self.wob = max(0, wob - dt)
	if JS.eq(kind, "dummy"):
		return
	Contra.tick(self, dt)
	if rising > 0:
		self.rising -= dt
		self.dir = 1 if JS.gt(p.x, x) else -1
		if JS.azar() < dt * 50:
			FX.add(x + MWorld.rnd(-10, 10), y, MWorld.rnd(-30, 30), MWorld.rnd(-120, -40), 0.5, MWorld.pick(["#70492c", "#331f17", "#a363bb"]), 2, 400)
		return
	var wasStun = stun > 0
	self.stun = max(0, stun - dt)
	var dx = p.x - x
	var dy = p.y - y
	var ad = abs(dx)
	var want = 0
	if tambaleo > 0:
		want = 0
	elif not alert:
		var _t = Sentidos.calma(self, dt, p)
		want = _t if _t != null else self.patrol(dt)
	elif stun <= 0 and not p.dead and Sentidos.fuera(self, dt, p, dx, dy, ad):
		want = mando
	elif stun <= 0 and not p.dead:
		if wasStun and MEnemies.KINDS.get(JS.k(kind)).get("heavy"):
			self.go("move")
			self.cd = 0.6
		want = Sentidos.tactica(self, JS.metodo(self, kind, [dt, p, dx, dy, ad]), dt, p, dx, dy, ad)
	if cojo > 0 and want:
		want = want * 0.62
	if want != null:
		self.vx = MWorld.approach(vx, 0 if stun > 0 else want, (700 if ground else 260) * dt)
	if noGrav:
		self.noGrav = false
	else:
		self.vy = min(MConfig.CFG.maxFall, vy + MConfig.CFG.gravity * Trastorno.peso(self) * dt)
	var push = vx
	self.vxAntes = push
	if skipMove:
		self.skipMove = false
	else:
		Mundo.move(self, dt)
	# nadie sale de la sala por las puertas
	if not Mundo.arena:
		self.x = MWorld.clamp(x, w / 2.0 + 2, MWorld.WORLD_W - w / 2.0 - 2)
	if JS.gt(y, MWorld.WORLD_H + 60) and not dead:
		self.die({ dir = 1 })
	self.anim += abs(vx) * dt * 0.1
	self.quietT = (quietT if quietT != null else MWorld.rnd(0.5, 4)) - dt
	if quietT <= 0 and not under:
		self.cry("calma")
	var _si2 = ground and not MEnemies.KINDS.get(JS.k(kind)).get("fly")
	if _si2:
		self.stepD = (stepD if stepD else 0) + abs(vx) * dt
		_si2 = stepD > (34 if MEnemies.KINDS.get(JS.k(kind)).get("heavy") else 40)
	if _si2:
		self.stepD = 0
		Sonido.play("pisada" if MEnemies.KINDS.get(JS.k(kind)).get("heavy") else "paso", Campana.suelo_ if Juego.camp else 0)
	self.bumped = abs(push) > 5 if wall else wall

func detour(p = null):
	if not Mundo.arena:
		return 0
	var edge2 = 58 * MWorld.T
	if JS.lt(p.x, edge2):
		return 0
	if JS.ge(p.y, 18 * MWorld.T):
		return -1 if JS.gt(x, edge2 - 12) and JS.lt(y, 18 * MWorld.T) else 0
	if JS.lt(y, 18 * MWorld.T) or JS.lt(x, 53.5 * MWorld.T):
		return 0
	if JS.le(y, 19 * MWorld.T + 1):
		return 1
	if JS.gt(x, 56.5 * MWorld.T):
		return -1
	if ground and hop <= 0:
		self.vy = -405
		self.hop = 0.6
	return 1

func climb(dx = null, dy = null, power = null):
	if not ground or hop > 0:
		return
	if bumped:
		self.vy = -power * 0.86
		self.hop = 0.5
	elif dy < -40 and abs(dx) < 150 and JS.azar() < 0.035:
		var c = floori(float(x) / MWorld.T)
		var r = floori(float(y) / MWorld.T)
		for i in range(2, 6):
			if Mundo.isPlat(c, r - i):
				self.vy = -power
				self.hop = 1
				break
	elif dy > 24 and onPlat and JS.azar() < 0.025:
		self.drop = 0.2
		self.y = self.y + 1
		self.hop = 0.6

func raider(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "windup":
		if t > 0.36:
			self.go("lunge")
			self.vx = dir * 285
			self.hitDone = false
			Sonido.play("whip")
		return 0
	if st == "lunge":
		if not hitDone and abs(dy) < 26 and dx * dir > -8 and ad < 24:
			self.hitDone = p.hurt(14, x)
		if t > 0.2:
			self.go("rest")
		return null
	if st == "rest":
		if t > 0.42:
			self.go("move")
		return 0
	var around = self.detour(p)
	self.dir = around if around else (1 if dx > 0 else -1)
	if not around and ad < 46 and abs(dy) < 26 and ground:
		self.go("windup")
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 405)
	var crowd = 0
	for e in Juego.enemies:
		if e != self and JS.eq(e.kind, kind) and abs(e.x - x) < 14 and abs(e.y - y) < 10:
			crowd += 25 if JS.lt(e.x, x) else -25
	return 0 if ad < 8 and not around else dir * speed + MWorld.clamp(crowd, -45, 45)

func gunner(dt = null, p = null, dx = null, dy = null, ad = null):
	var ex = x
	var ey = y - 18
	var ty = p.y - 13
	if st == "aim":
		if t < 0.5:
			self.aim = atan2(ty - ey, dx)
			self.dir = 1 if dx > 0 else -1
		if t > 0.72:
			Juego.shots.append({ x = ex + cos(aim) * 12, y = ey + sin(aim) * 12, vx = cos(aim) * 260, vy = sin(aim) * 260, life = 3, dmg = 12 })
			Sonido.play("eshot")
			VFX.burst(ex + cos(aim) * 16, ey + sin(aim) * 16, 17, [MArtPalette.PAL.violet[3], MArtPalette.PAL.violet[4]], 0.1, 7)
			Luz.flash(ex, ey, 112)
			self.vx -= cos(aim) * 60
			self.go("move")
			self.cd = MWorld.rnd(1.3, 2.2)
		return 0
	self.dir = 1 if dx > 0 else -1
	var sees = Mundo.sees(ex, ey, p.x, ty)
	if cd <= 0 and ground and ad < 310 and sees:
		self.go("aim")
		self.aim = atan2(ty - ey, dx)
		Sonido.play("warn")
		return 0
	self.climb(dx, dy, 405)
	# Termina de subir o bajar antes de pararse; sin línea de tiro no espera, va a buscarte
	var around = self.detour(p)
	if around:
		self.dir = around
		return around * speed
	if not sees:
		return dir * speed if not ground or ad >= 6 else 0
	return dir * speed if ad > 200 or not ground else -dir * speed if ad < 95 else 0

func brute(dt = null, p = null, dx = null, dy = null, ad = null):
	if st == "slamUp":
		if t > 0.62:
			Sonido.play("slam")
			Juego.shake(7)
			VFX.slam(self)
			if ad < 42 and abs(dy) < 30:
				p.hurt(24, x)
			for s in [-1, 1]:
				Juego.shots.append({ wave = true, x = x + s * 16, y = y - 5, vx = s * 185, vy = 0, life = 1.1, dmg = 16 })
			self.go("open")
			self.openFor = 1.35
		return 0
	if st == "chargeUp":
		if t > 0.6:
			self.go("charge")
			self.hitDone = false
		return 0
	if st == "charge":
		self.vx = dir * 245
		if JS.azar() < dt * 40:
			FX.add(x, y - 1, -dir * 60, MWorld.rnd(-60, -10), 0.4, "#92693a", 3, 100)
		if not hitDone and ad < 22 and dy > -34 and dy < 30:
			self.hitDone = p.hurt(20, x)
		for b in Mundo.barrels:
			if b.get("on") and not b.get("fuse") and abs(b.get("x", NAN) - x) < 20 and abs(b.get("y", NAN) - y) < 20:
				b.fuse = 0.01
		# se estrella: gran oportunidad
		if bumped:
			self.stun = 1.9
			Sonido.play("slam")
			VFX.slam(self)
			Juego.shake(7)
			self.go("move")
			return 0
		if t > 1:
			self.go("open")
			self.openFor = 1
		return null
	if st == "open":
		if t > openFor:
			self.go("move")
			self.cd = MWorld.rnd(0.5, 1)
		return 0
	# Gira despacio: se le puede rodear con un dash
	var _t = self.detour(p)
	var face = _t if _t else (1 if dx > 0 else -1)
	if face != dir:
		self.turn += dt
		if turn > 0.5:
			self.dir = face
			self.turn = 0
		return 0
	self.turn = 0
	if cd <= 0 and ground and abs(dy) < 34 and not self.detour(p):
		if ad < 62:
			self.go("slamUp")
			Sonido.play("warn")
			return 0
		if ad < 230:
			self.go("chargeUp")
			Sonido.play("warn")
			return 0
	self.climb(dx, dy, 420)
	return dir * speed

