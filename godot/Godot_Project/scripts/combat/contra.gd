class_name Contra
extends RefCounted
## CONTRA. Lo que pasa cuando dos golpes se encuentran: parar uno a tiempo, devolver una bala limpia, dónde ha dado, en qué rebota
## y qué hace la segunda arma después de la primera. Enemy.damage, Player.hurt, Player.deflect y Game.trace preguntan aquí.
# «Contra» en js/contra.js

# ---- Parar golpes. Solo valen las armas con hierro para aguantarlo: la recortada es demasiado corta y ya interrumpe a quemarropa ----
# ventana (s) desde que sale el culatazo, y con qué te deja el arma al salir bien
static var ARMAS
# el golpe ya viene
static var GOLPES
# los jefes con partitura pegan en «act»
static var CUERPO
# Cómo encaja una contra cada clase de enemigo (la misma clase que en FOE_VOX): [segundos vendido, qué le pasa]
static var ENCAJE
# Player.deflect: la bala devuelta. En el primer instante del culatazo vuelve con nombre y apellidos
static var DEVUELVE
# ---- Balas contra balas ----
static var DURAS


static func _arranca():
	ARMAS = {
		revolver = { t = 0.12, premio = _Contra_ARMAS_revolver_premio }, carabina = { t = 0.12, premio = _Contra_ARMAS_carabina_premio },
		fusil = { t = 0.17, premio = _Contra_ARMAS_fusil_premio },
	 }
	GOLPES = JS.conjunto(["lunge", "swing", "charge", "leap"])
	CUERPO = JS.conjunto(["cut", "dash", "leap"])
	ENCAJE = {
		humano = [1, _Contra_ENCAJE_humano], muerto = [1.1, _Contra_ENCAJE_muerto], bestia = [1.3, _Contra_ENCAJE_bestia],
		bicho = [0.9, _Contra_ENCAJE_bicho], perro = [0.8, _Contra_ENCAJE_perro], roto = [1.4, _Contra_ENCAJE_roto],
		espectro = [1.1, _Contra_ENCAJE_espectro], santo = [1.2, _Contra_ENCAJE_santo],
	 }
	DEVUELVE = {
		brasa = _Contra_DEVUELVE_brasa, tinta = _Contra_DEVUELVE_tinta, contrato = _Contra_DEVUELVE_contrato, acid = _Contra_DEVUELVE_acid,
		holy = _Contra_DEVUELVE_holy,
	 }
	DURAS = JS.conjunto(["pillar", "spike", "martillo", "barreno", "dyn", "thrown"])


static func golpea(e = null):
	return GOLPES.has(e.st) or e.st == "act" and not not e.mv != null and CUERPO.has(e.mv.get("k"))

# cuánto hace que salió el culatazo
static func edad(p = null):
	return 0.13 - p.whipT

static func ventana(p = null):
	var W = ARMAS.get(p.gun.kind)
	return W.get("t", NAN) + (0.09 if Asist.wide else 0) if W != null else 0

# Player.hurt pregunta antes de restar vida: ¿había un culatazo a tiempo y mirando hacia el golpe?
static func para(p = null, fromX = null, trap = null):
	if trap or not (p.whipT > 0 or p.guard > 0) or p.whipDown:
		return false
	var e = Sonido.from
	if not e or e.dead or not Contra.golpea(e) and not MEnemies.TELLS.has(e.st) or (1 if JS.gt(fromX, p.x) else -1) != p.whipDir or Contra.edad(p) > Contra.ventana(p):
		return false
	Contra.golpe(p, e)
	return true

# Player.whipHits: el culatazo alcanza a alguien que ya estaba soltando el suyo
static func cruza(p = null, e = null):
	if e.contraT > Juego.time or not ARMAS.get(p.gun.kind) != null or p.whipDown or p.ram > 0 or not Contra.golpea(e) or (1 if JS.gt(e.x, p.x) else -1) != p.whipDir:
		return false
	Contra.golpe(p, e)
	return true

static func golpe(p = null, e = null):
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	var V = Voces.FOE_VOX.get(JS.k(e.kind))
	var _d = ENCAJE.get(JS.k(V.get("type") if V != null else "muerto"))
	var t = JS.at(_d, 0)
	var fn = JS.at(_d, 1)
	var x = (p.x + e.x) / 2.0
	var y = p.y - 16
	e.contraT = Juego.time + 0.5
	e.hitDone = true
	e.abierto = 1.8
	if K.get("boss"):
		if e.mv != null:
			Movimientos.end(e)
			e.mv.rest = max(e.mv.get("rest", NAN), 0.9)
		elif JS.eq(e.kind, "cuervo"):
			e.go("move")
			e.tambaleo = 0.6
		else:
			e.go("open")
		e.cd = max(e.cd, 0.6)
	else:
		e.go("move")
		fn.call(e)
		e.stun = max(e.stun, JS.num(JS.num(t) * 0.8 if K.get("heavy") else t))
	ARMAS.get(p.gun.kind).premio.call(p.gun)
	p.inv = max(p.inv, 0.35)
	p.dashes = min(p.maxDash, p.dashes + 1)
	p.whipCd = min(p.whipCd, 0.08)
	Ojo.gain("parry")
	p.heal(MConfig.CFG.parryHeal)
	Sonido.play("parry")
	Sonido.play("clang")
	Juego.freeze(0.13 if K.get("heavy") else 0.1)
	Juego.shake(5)
	VFX.parry(p, { x = x, y = y })
	VFX.word("¡CONTRA!", x, y - 16, true)
	Juego.style("contra", 40)
	Feats.did("contra", 0)
	Habitos.nota("culata", 2)

static func bala(p = null, b = null):
	var clean = Contra.edad(p) < (0.12 if Asist.wide else 0.062)
	b.de = b.get("from")
	b.golpe = MConfig.CFG.dmg.parry
	if not clean or not p.whipT > 0:
		return
	var e = b.get("from") if b.get("from") and not b.get("from").dead else null
	b.golpe = b.get("golpe") * 1.5
	b.limpia = true
	var a = atan2(e.y - e.h / 2.0 - b.get("y", NAN), e.x - b.get("x", NAN)) if e else p.aim
	b.vx = cos(a) * 820
	b.vy = sin(a) * 820
	b.busca = e
	VFX.word("¡DEVUELTA!", b.get("x"), b.get("y", NAN) - 14)
	Juego.style("devuelta", 24)
	Feats.did("devuelta", 0)

static func guia(b = null, dt = null):
	var e = b.get("busca")
	if not e or e.dead or e.under:
		return
	var v = JS.hypot(b.get("vx", NAN), b.get("vy", NAN))
	var a = atan2(e.y - e.h / 2.0 - b.get("y", NAN), e.x - b.get("x", NAN))
	var k = min(1, dt * 9)
	b.vx = b.get("vx") + (cos(a) * v - b.get("vx", NAN)) * k
	b.vy = b.get("vy") + (sin(a) * v - b.get("vy", NAN)) * k

static func acierta(b = null, e = null):
	var f = DEVUELVE.get(JS.k(b.get("kind")))
	if f and not e.dead:
		f.call(e)

static func tiraBala(x = null, y = null, shots = null):
	# un tiro del jugador se lleva por delante un proyectil enemigo
	for b in shots:
		if not b.get("mine") and not b.get("wave") and b.get("life", NAN) > 0 and not DURAS.has(b.get("kind")) and abs(x - b.get("x", NAN)) < 5 and abs(y - b.get("y", NAN)) < 5:
			b.life = 0
			Sonido.play("clang")
			Luces.spark(b.get("x"), b.get("y"), 80, MArtPalette.PAL.ember[4], 0.8, 0.1)
			VFX.burst(b.get("x"), b.get("y"), 12, [MArtPalette.PAL.ember[4], MArtPalette.PAL.bone[4]], 0.1, 7)
			if b.get("kind") == "acid":
				Juego.pool(b.get("x"), b.get("y"))
			if b.get("kind") == "brasa":
				for e in Juego.enemies:
					if not e.dead and JS.hypot(e.x - b.get("x", NAN), e.y - 14 - b.get("y", NAN)) < 26:
						e.burn = 1.6
			Juego.style("chispa", 10)
			return b
	return null

# ---- Rebotes y materiales ----
static func normal(end = null, dx = null, dy = null):
	return "x" if not Mundo.solidPx(end.get("x", NAN) - dx * 4, end.get("y")) else "y" if not Mundo.solidPx(end.get("x"), end.get("y", NAN) - dy * 4) else null

static func hierro(end = null):
	return end.get("tile") == MWorld.GATE or Juego.camp and Campana.suelo_ == 3 and end.get("tile") == MWorld.ROCK

# Lo que hace la bala después de chocar: atravesar madera (fusil) o rebotar. Devuelve el tramo siguiente o nada
static func sigue(end = null, a = null, W = null, fine = null):
	if end.get("tile") == null or W.get("pellets", NAN) > 1:
		return null
	var dx = cos(a)
	var dy = sin(a)
	if W.get("pierce") and (end.get("tile") == MWorld.PLANKS or end.get("tile") == MWorld.CRATE):
		for d in range(2, 40, 2):
			var x = end.get("x", NAN) + dx * d
			var y = end.get("y", NAN) + dy * d
			if not Mundo.solidPx(x, y):
				return { x = x, y = y, a = a, k = 0.7, madera = true }
			var t = Mundo.at(floori(x / MWorld.T), floori(y / MWorld.T))
			if t != MWorld.PLANKS and t != MWorld.CRATE:
				return null
		return null
	if end.get("tile") == MWorld.SEAL or end.get("tile") == MWorld.CRACK or end.get("tile") == MWorld.PLANKS or end.get("tile") == MWorld.CRATE:
		return null
	var n = Contra.normal(end, dx, dy)
	if not n:
		return null
	var into = abs(dx if n == "x" else dy)
	var iron = Contra.hierro(end)
	if not iron and into > 0.4:
		return null
	var b = PI - a if n == "x" else -a
	return { x = end.get("x", NAN) - dx * 3, y = end.get("y", NAN) - dy * 3, a = b, k = 0.8 if iron else 0.6, iron = iron }

static func rebota(p = null, end = null, a = null, W = null, o = null):
	# el segundo tramo es un tiro normal desde otro sitio
	var e = end
	var ang = a
	var dmg = o.get("dmg")
	var i = 0
	while i < (2 if o.get("fine") else 1):
		var s = Contra.sigue(e, ang, W, o.get("fine"))
		if not s != null:
			return
		dmg *= s.get("k", NAN)
		var was = o.get("hits").size()
		var q = { sx = s.get("x"), sy = s.get("y"), gun = p.gun }
		e = Juego.trace(q, s.get("a"), W, JS.une([o, {"dmg": dmg}]))
		ang = s.get("a")
		FX.line(s.get("x"), s.get("y"), e.get("x"), e.get("y"), MArtPalette.PAL.ember[3] if o.get("fine") else MArtPalette.PAL.bone[4], 2 if o.get("fine") else 1, 0.1)
		if not s.get("madera"):
			var _f_dmg = func():
				Sonido.play("clang")
				if Sonido.tone and Sonido.ctx:
					Sonido.tone(2300, 0.16, 0.05, "sine", 900)
			Sonido.place(s.get("x"), s.get("y"), _f_dmg)
			Luces.spark(s.get("x"), s.get("y"), 70, MArtPalette.PAL.ember[4], 0.7, 0.08)
			VFX.streaks(s.get("x"), s.get("y"), s.get("a"), 0.4, 4, 40, MArtPalette.PAL.ember[4], 0.12)
		else:
			VFX.puff(s.get("x"), s.get("y"), 5, sign(cos(s.get("a", NAN))), [MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4]])
		Destrozos.ray(s.get("x"), s.get("y"), e.get("x"), e.get("y"), 1)
		Entorno.ray(s.get("x"), s.get("y"), e.get("x"), e.get("y"), 1)
		Impactos.hit(e.get("x"), e.get("y"), ang, e.get("tile"), 0.5)
		if o.get("hits").size() > was and not s.get("madera"):
			Juego.style("carambola", 26)
			Feats.did("carambola", 0)
		i += 1

# ---- Dónde ha dado y con qué ----
# Antes de la armadura: el fusil abolla la chapa y, mientras dure, cualquier bala entra
static func antes(e = null, o = null):
	if e.abollado > 0 and o.get("arma") and not MEnemies.KINDS.get(JS.k(e.kind)).get("boss"):
		o.pierce = true
	if o.get("arma") == "fusil" and MEnemies.KINDS.get(JS.k(e.kind)).get("heavy"):
		if not e.abollado > 0:
			VFX.word("¡CRAC!", e.x, e.y - e.h)
		e.abollado = 3.5

# Cada arma prepara a la siguiente. Los multiplicadores son cortos y se gastan
static func suma(e = null, n = null, o = null):
	if JS.eq(e.kind, "dummy"):
		return n
	var t = Juego.time
	var k = 1
	if e.abierto > 0 and not o.get("blast"):
		k *= 1 + (0.5 if MEnemies.KINDS.get(JS.k(e.kind)).get("boss") else 1)
		e.abierto = 0
		Juego.style("remate", 14)
	if o.get("arma") or o.get("melee"):
		var w = o.get("arma") if o.get("arma") else "culata"
		if e.marca > 0 and o.get("arma") and o.get("arma") != "carabina":
			k *= 1 + 0.16 * e.marca
			Ojo.gain("head")
			e.marca = 0
			Feats.did("relevo", 0)
			Juego.style("relevo", 16)
		if o.get("arma") == "carabina":
			e.marca = min(3, (e.marca if e.marca else 0) + 1)
			e.marcaT = 3.2
		if o.get("arma") and o.get("arma") != "recortada" and not e.ground and not MEnemies.KINDS.get(JS.k(e.kind)).get("fly") and (e.lanzado > 0 or e.stun > 0.2):
			k *= 1.25
			Juego.style("vuelo", 10)
			if e.lanzaCon and e.lanzaCon != o.get("arma"):
				Feats.did("relevo", 0)
		e.lanzaCon = w
		e.arma = w
		e.armaT = t
	if o.get("melee") or o.get("blast") or o.get("arma") == "recortada":
		e.lanzado = 0.55
	return JS.num(n) * k * Habitos.freno(e, o)

# Después del daño: piernas y brazos. La cabeza ya la cuenta el arma
static func miembro(e = null, n = null, o = null, head = null):
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	if head or not o.get("arma") or o.get("blast") or o.get("eye") or K.get("boss") or K.get("fly") or K.get("ghost") or JS.eq(e.kind, "dummy") or e.dead:
		return
	var h = float(e.y - o.get("y", NAN)) / e.h
	if h < 0.36:
		e.cojo = min(4, (e.cojo if e.cojo else 0) + (3 if o.get("arma") == "fusil" else 1.4))
		if not K.get("heavy") and GOLPES.has(e.st) and e.ground:
			e.go("move")
			e.stun = max(e.stun, 0.55)
			e.vx *= 0.4
			e.vy = -90
			e.ground = false
			e.cd = max(e.cd, 0.8)
			VFX.word("¡ZAS!", e.x, e.y - 8)
			Juego.style("piernas", 12)
	elif h > 0.45 and h < 0.75 and (e.st == "aim" or e.st == "castUp") and e.aim != null:
		e.aim += (o.get("dir") if o.get("dir") else 1) * (-1 if JS.azar() < 0.5 else 1) * 0.34
		if o.get("fine"):
			e.go("move")
			e.cd = max(e.cd, 1.3)
			e.manco = 1.6
			VFX.word("¡AY!", e.x, e.y - e.h)
		Juego.style("brazo", 10)

# Cada enemigo, cada paso: relojes de lo de arriba y el golpe contra la pared
static func tick(e = null, dt = null):
	for k in ["abierto", "abollado", "cojo", "manco", "ciego", "lanzado", "tambaleo"]:
		if e.get(k) > 0:
			e.set(k, e.get(k) - dt)
	var _si = e.marcaT > 0
	if _si:
		e.marcaT -= dt
		_si = e.marcaT <= 0
	if _si:
		e.marca = 0
	# sin mano o con tinta en los ojos no se dispara
	if (e.manco > 0 or e.ciego > 0) and e.cd < 0.12:
		e.cd = 0.12
	if not e.lanzado > 0 or MEnemies.KINDS.get(JS.k(e.kind)).get("heavy") or MEnemies.KINDS.get(JS.k(e.kind)).get("boss"):
		return
	var v = abs(e.vxAntes if e.vxAntes else 0)
	if e.wall and v > 150:
		e.lanzado = 0
		Contra.choca(e, 8 + v * 0.05)
		return
	if v > 140:
		for q in Juego.enemies:
			if q != e and not q.dead and not q.asleep and not q.rising > 0 and abs(q.x - e.x) < (q.w + e.w) / 2.0 and abs(q.y - e.y) < 20:
				e.lanzado = 0
				q.lanzado = 0
				var s = sign(e.vxAntes)
				Contra.choca(e, 9)
				if not q.dead:
					q.damage(9, { dir = s, blast = not MEnemies.KINDS.get(JS.k(q.kind)).get("heavy") })
					q.lanzado = 0
				return

static func choca(e = null, n = null):
	Sonido.place(e.x, e.y, func(): return Sonido.play("thud"))
	Juego.shake(3)
	VFX.quake(e.x, e.y, 14, 0.12)
	VFX.word("¡PAF!", e.x, e.y - e.h)
	Juego.style("estampado", 18)
	Feats.did("estampado", 0)
	e.hp = e.hp - JS.num(Asist.bite(n))
	e.stun = max(e.stun, 0.6)
	e.flash = 0.08
	if e.hp <= 0:
		e.die({ dir = 1, blast = true })

static func _Contra_ARMAS_revolver_premio(g = null):
	var k = JS.busca_i(g.ch, func(c = null): return c == MRevolver.SPENT or c == MRevolver.EMPTY)
	if k >= 0:
		JS.put(g.ch, k, MRevolver.FINE)

static func _Contra_ARMAS_carabina_premio(g = null):
	g.lever = 0
	g.cool = 0

static func _Contra_ARMAS_fusil_premio(g = null):
	g.lever = 0
	g.cool = 0

static func _Contra_ENCAJE_humano(e = null):
	e.cd = max(e.cd, 1.6)
	e.manco = 2.2

static func _Contra_ENCAJE_muerto(e = null):
	e.vy = -150
	e.vx = -e.dir * 150
	e.ground = false

static func _Contra_ENCAJE_bestia(e = null):
	e.vx = -e.dir * 90

static func _Contra_ENCAJE_bicho(e = null):
	e.vy = -210
	e.vx = -e.dir * 240
	e.ground = false

static func _Contra_ENCAJE_perro(e = null):
	e.vx = -e.dir * 260
	e.vy = -140
	e.ground = false
	e.cd = max(e.cd, 2)

static func _Contra_ENCAJE_roto(_x = null):
	pass

static func _Contra_ENCAJE_espectro(e = null):
	e.solid = true

static func _Contra_ENCAJE_santo(e = null):
	e.vx = -e.dir * 60

static func _Contra_DEVUELVE_brasa(e = null):
	e.burn = max(e.burn if e.burn else 0, 2.2)

static func _Contra_DEVUELVE_tinta(e = null):
	e.ciego = 2

static func _Contra_DEVUELVE_contrato(e = null):
	e.stun = max(e.stun, 0 if MEnemies.KINDS.get(JS.k(e.kind)).get("boss") else 1)
	e.abierto = 1.5

static func _Contra_DEVUELVE_acid(e = null):
	e.abollado = 3

static func _Contra_DEVUELVE_holy(_x = null):
	Juego.player.heal(3)

