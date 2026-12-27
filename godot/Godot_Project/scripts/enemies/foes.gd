class_name MFoes
extends RefCounted
## LOS DOCE DE LA CAMPAÑA. Cada enemigo: una ficha en KINDS y un método de IA con el mismo nombre en Enemy.prototype.
## El método devuelve la velocidad deseada, o null si él mismo controla su cuerpo ese instante.
# Procede de js/foes.js

static var TAU_G


static func _arranca():
	JS.asigna(MEnemies.KINDS, [{
		bandit = { w = 12, h = 25, hp = 32, speed = 70, souls = 2, silver = 6, name = "Bandido fronterizo", human = 1 },
		pistolero = { w = 11, h = 26, hp = 44, speed = 125, souls = 3, silver = 10, name = "Pistolero", human = 1, guard = _guard },
		heavy = { w = 20, h = 32, hp = 135, speed = 48, souls = 6, silver = 18, heavy = 1, name = "Proscrito pesado", human = 1 },
		hunter = { w = 12, h = 27, hp = 88, speed = 132, souls = 5, silver = 20, name = "Cazarrecompensas", human = 1 },
		miner = { w = 12, h = 24, hp = 46, speed = 58, souls = 3, silver = 5, undead = 1, name = "Minero corrompido", onDie = _onDie },
		digger = { w = 16, h = 24, hp = 74, speed = 95, souls = 4, silver = 8, undead = 1, name = "Excavador" },
		stalker = { w = 18, h = 16, hp = 40, speed = 140, souls = 3, silver = 5, name = "Acechador subterráneo", init = _init },
		experiment = { w = 14, h = 32, hp = 92, speed = 60, souls = 5, silver = 9, name = "Experimento fallido" },
		damned = { w = 13, h = 27, hp = 54, speed = 46, souls = 4, silver = 6, undead = 1, name = "Condenado", onDie = _onDie_2 },
		wraith = { w = 14, h = 26, hp = 42, speed = 80, souls = 4, silver = 7, ghost = 1, fly = 1, name = "Espectro fronterizo" },
		guardian = { w = 22, h = 40, hp = 175, speed = 40, souls = 8, silver = 16, heavy = 1, name = "Guardián consagrado", guard = _guard_2 },
		abom = { w = 34, h = 34, hp = 230, speed = 44, souls = 10, silver = 20, heavy = 1, name = "Abominación" },
	 }])
	TAU_G = PI * 2
	JS.put(MEnemies.KINDS.get("abom"), "guard", func(e = null, n = null, o = null): return { n = JS.num(n) * 1.5 if e.st == "open" else n, clean = true, head = false })
	JS.put(MEnemies.KINDS.get("stalker"), "init", _head)


static func _guard(e = null, n = null, o = null):
	return { n = 0, clean = false } if e.st == "roll" and not o.get("blast") and not o.get("eye") else { n = n, clean = true, head = not o.get("melee") and not o.get("blast") and o.get("y", NAN) < e.y - e.h + 9 }

static func _onDie(e = null, o = null):
	# --- Vivos ---
	# --- Minas ---
	if e.up or e.downT > 0 or o.get("melee") or o.get("blast") or o.get("exec") or e.lastHead or Juego.camp and Campana.has_("q_turno_paz"):
		return true
	e.hp = 1
	e.go("down")
	e.downT = 3
	e.stun = 0
	VFX.puff(e.x, e.y, 6)
	Sonido.play("die")
	return false

static func _init(e = null):
	e.cling = 0

static func _onDie_2(e = null, _x = null):
	# --- Sobrenaturales ---
	Juego.later(0.55, func(): return Juego.ghostBlast(e.x, e.y - 12))
	return true

static func _guard_2(e = null, n = null, o = null):
	var front = o.get("dir") != e.dir if o.get("dir") else o.get("dir")
	var up = e.st != "open" and e.stun <= 0
	if e.stun > 0 or e.st == "open":
		return { n = JS.num(n) * 1.4, clean = true }
	if up and front and not o.get("blast"):
		if not o.get("melee") and not o.get("fine") and not o.get("pierce"):
			Juego.bounce(e, o)
		return { n = JS.num(n) * 0.6 if o.get("fine") or o.get("pierce") else 0, clean = not not (o.get("fine") or o.get("pierce")) }
	return { n = n, clean = true }

static func _head(e = null):
	e.cling = 0

