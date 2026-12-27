class_name Campana
extends RefCounted
## LA CAMPAÑA: estado persistente, paso de una sala a otra, interacciones, emboscadas, jefes y peligros.
## Todo lo que el mundo recuerda son banderas (S.flags): las condiciones de salas, misiones y diálogos son expresiones sobre ellas.
## 'a&!b|c'  y, o, no        '#q_nombre>=6'  cuenta banderas con ese prefijo
# «Camp» en js/campaign/camp.js

static var S = null
static var slot = 0
static var near = null
static var trans = null
static var amb = null
static var boss = null
static var timer = null
static var focus = null
static var pools = []
static var seals = null
static var safe = null
static var suelo_ = 0
static var said
static var dirty
static var room
static var dead
static var onBell
static var queue
static var safeT
static var gasIn
static var gasT
static var floodT
static var saveFail
static var execAt:
	get:
		return _get_execAt()
static var maxHp:
	get:
		return _get_maxHp()
static var maxFlasks:
	get:
		return _get_maxFlasks()
static var pieces:
	get:
		return _get_pieces()
static var shade:
	get:
		return _get_shade()
static var exitTo:
	get:
		return _get_exitTo()


static func _arranca():
	pass


static func _get_execAt():
	return 0.45 if Campana.up("verdugo") or Otra.has_("ciego") else MConfig.CFG.exec.at

static func _get_maxHp():
	return floori((MConfig.CFG.player.hp + Campana.count("vida:") * 25 + (30 if Campana.one("seis_reliquia") else 0)) * (0.5 if Otra.has_("cristal") else 1) + 0.5)

static func _get_maxFlasks():
	return 0 if Otra.has_("seco") else MConfig.CFG.flask.base + Campana.count("petaca:")

static func _get_pieces():
	return max(0, Campana.count("pieza:") - S.get("mods").size())

static func _get_shade():
	var t = trans
	return 0 if not t != null else 1 - max(0, t.get("t", NAN)) / 0.22 if t.get("out") else min(1, t.get("t", NAN) / 0.3)

# Dejarlo estar: de vuelta a la última vela y, si ya estás en su sala, a Seis Tumbas. Así ningún atajo deja a nadie encerrado
static func _get_exitTo():
	var R = S.get("rest")
	return R if not JS.eq(room.get("id"), JS.g(R, "room")) or JS.eq(JS.g(R, "room"), "seis") else { room = "seis", id = "r_seis" }

# --- Estado ---
static func blank():
	return {
		"v": 1, "flags": {}, "silver": 0, "souls": 0, "gun": "revolver", "up": [], "mods": [], "hp": 100, "flasks": MConfig.CFG.flask.base, "room": "seis",
		"at": null, "rest": { room = "seis", id = "r_seis" }, "seen": {}, "heard": {}, "docs": [], "time": 0, "kills": 0, "deaths": 0, "relics": 1, "eye": 40,
		"lastStand": false, "easy": false, "log": {}, "read": {}, "track": "historia", "vuelta": 0, "votos": [], "mem": {}, "rotos": {}, "prep": "",
	}

static func one(f = null):
	var F = S.get("flags")
	if JS.eq(JS.g(f, 0), "#"):
		var _d = JS.metodo(JS.metodo(f, "slice", [1]), "split", [">="])
		var k = JS.at(_d, 0)
		var n = JS.at(_d, 1)
		return Campana.count(k) >= JS.num(n)
	if JS.eq(JS.g(f, 0), "%"):
		return S.get("docs").has(JS.metodo(f, "slice", [1]))
	if JS.metodo(f, "startsWith", ["antes:"]):
		return not not (S.get("antes") != null and JS.g(S.get("antes"), "f").get(JS.k(JS.metodo(f, "slice", [6]))))
	if JS.eq(f, "vuelta"):
		return S.get("vuelta", NAN) > 0
	if Cielo.FLAGS.get(JS.k(f)):
		return Cielo.is_(f)
	if JS.eq(f, "verdad_entera"):
		return not not (F.get("expedientes_todos") and F.get("f_libros") != null)
	if JS.eq(f, "nave"):
		return not not (F.get("f_campana") != null and F.get("f_nombre") != null and JS.t(F.get("f_hora")))
	return not not F.get(JS.k(f))

static func has_(q = null):
	if not JS.t(q):
		return true
	if not JS.t(q) or not JS.prueba(JS.re("[|&!]", ""), q):
		return Campana.one(q)
	return JS.metodo(q, "split", ["|"]).any(func(a = null): return JS.corta(a, "&").all(func(b = null): return not Campana.one(JS.trozo(b, 1)) if JS.g(b, 0) == "!" else Campana.one(b)))

static func count(prefix = null):
	var F = S.get("flags")
	var n = 0
	for k in F:
		if k.begins_with(prefix) and F.get(k):
			n += 1
	return n

static func up(id = null):
	return JS.metodo(S.get("up"), "includes", [id])

static func pon(f = null, v = true):
	if v == null:
		v = true
	if S.get("flags").get(JS.k(f)) == v:
		return
	S.get("flags")[JS.k(f)] = v
	if v and MDataMejoras.ITEMS.get(JS.k(f)) != null:
		Campana.gear()
	Missions.check()
	Campana.dirty = true

static func start(slot2 = null, S2 = null, _x = null):
	Campana.slot = slot2
	Campana.S = S2 if S2 != null else Campana.blank()
	Asist.fresh()
	Asist.adopt(S)
	Juego.camp = true
	Juego.styleV = 0
	Juego.kills = 0
	Juego.recent = []
	Juego.acc = 0
	Juego.frozen = 0
	Juego.slow = Juego.frozen
	Juego.wave = 0
	Campana.dead = {}
	Campana.trans = null
	Campana.focus = null
	Campana.timer = focus
	Campana.boss = timer
	Campana.amb = boss
	Campana.room = null
	Campana.onBell = false
	Campana.queue = []
	Special.reset()
	Interfaz.gunEvent("")
	Juego.player = Jugador.new(0, 0)
	Ojo.v = S.get("eye")
	Campana.gear(true)
	Juego.player.hp = MWorld.clamp(S.get("hp"), 1, maxHp)
	Missions.sync()
	Juego.setMode("play")
	var at = S.get("at") if JS.t(S.get("at")) else ({ obj = JS.g(S.get("rest"), "id") } if S2 != null else { x = 31 * MWorld.T, y = 22 * MWorld.T })
	Campana.load(S.get("room") if MRooms.ROOMS.get(JS.k(S.get("room"))) != null else "seis", at)
	Campana.trans = { out = false, t = 0.5 }
	if not S2 != null:
		Prologo.begin()
	elif S2.get("moved"):
		Interfaz.news("Partida puesta al día", "Ya no hay calderilla por el suelo", "Lo que llevabas de más se te ha pagado: " + JS.s(S2.get("moved")) + " de plata")
		S2.erase("moved")

# Armas, mejoras y límites que se deducen del estado
static func gear(fresh = null):
	var p = Juego.player
	var S2 = S
	Juego.skills = { jump = Campana.one("h_salto"), hands = Campana.up("manos"), fan = Campana.up("abanico") }
	for k in MConfig.WEAPON_ORDER:
		if k != "revolver" and not Campana.one("w_" + k):
			continue
		var M = {}
		for m in S2.get("mods"):
			if MDataMejoras.MODS.get(m).get("gun") == k:
				M[m] = true
		var old = p.guns.get(k)
		if not old or k == "carabina" and M.get("tubo") != null and old.cap < 10:
			p.guns[k] = MWeapons.makeGun(k, func(ev = null, d = null): return p.onGun(ev, d), M)
		p.guns.get(k).mods = M
		p.guns.get(k).skill = 1 if Juego.skills.get("hands") else 0
	p.gun = p.guns.get(JS.k(S2.get("gun"))) if p.guns.get(JS.k(S2.get("gun"))) and fresh else p.guns.get(p.gun.kind)
	var m2 = maxHp
	if m2 > p.maxHp and not fresh:
		p.hp += m2 - p.maxHp
	p.maxHp = m2
	p.hp = min(p.hp, m2)
	Ojo.v = min(JS.num(Ojo.v), Ojo.max_)

static func give(what = null, where = null):
	# 'plata:40' 'almas:8' 'vida' 'petaca' 'ojo' 'pieza' 'flag:x'
	var _d = JS.metodo(what, "split", [":"])
	var k = JS.at(_d, 0)
	var v = JS.at(_d, 1)
	var S2 = S
	if k == "plata":
		S2.silver = S2.get("silver") + JS.num(v)
		Sonido.play("moneda")
		return [("+" + v) + " de plata", ""]
	if k == "almas":
		S2.souls = JS.mas(S2.get("souls"), JS.num(v))
		Sonido.play("soul", 3)
		return [("+" + v) + " almas", ""]
	if k == "flag":
		Campana.pon(v)
		return ["", ""]
	if k == "trago":
		S2.flasks = min(maxFlasks, S2.get("flasks", NAN) + 1)
		Sonido.play("petaca")
		return ["Un trago", "La petaca pesa un poco más"]
	if S.get("vuelta") and Campana.one((k + ":") + JS.s(where)):
		S2.silver = S2.get("silver") + 80
		Sonido.play("moneda")
		return ["+80 de plata", "Lo que había aquí ya lo llevas puesto"]
	Campana.pon((k + ":") + JS.s(where))
	Campana.gear()
	if k == "solera":
		Sonido.play("learn")
		return ["Aguardiente de solera", "Cada trago cura 10 más"]
	if k == "petaca":
		S2.flasks = S2.get("flasks") + 1
	if k == "ojo":
		Ojo.v = Ojo.max_
	if k == "vida":
		Juego.player.heal(200)
	Sonido.play("learn")
	return {
		vida = ["Herradura", "+25 de salud máxima"], petaca = ["Petaca de cobre", "Un trago más entre descansos"],
		ojo = ["Moneda de párpado", "El Ojo Muerto guarda más almas"], pieza = ["Pieza de armero", "Quiroga y Chispa pueden montarla en un arma"],
	 }.get(k)

# --- Salas ---
static func load(id = null, at = null):
	var r = Salas.live(MRooms.ROOMS.get(JS.k(id)))
	var p = Juego.player
	var S2 = S
	if room != null:
		Campana.leave()
	Logros.hits = 0
	p.coins = 0
	p.drinking = false
	p.pour = 0
	Special.seq = null
	var from = room
	Campana.room = r
	S2.room = id
	var first = not JS.g(S2.get("seen"), id)
	JS.put(S2.get("seen"), id, 1)
	Hud.boss = null
	Juego.enemies = []
	Juego.shots = []
	Juego.souls = []
	Juego.dummyBack = []
	Juego.queue = []
	Juego.delayed = []
	Juego.fighting = false
	Juego.wave = 0
	FX.clear()
	Campana.pools = []
	Campana.seals = null
	Campana.focus = null
	Campana.boss = null
	Campana.amb = boss
	Campana.near = null
	Mundo.flood = 0
	Ojo.reset()
	Mundo.hooks = []
	Salas.build(r, func(f = null): return Campana.has_(f))
	for x in MDataHistoria.EXTRAS.get(JS.k(id)) if MDataHistoria.EXTRAS.get(JS.k(id)) != null else []:
		if Campana.has_(x.get("cond")):
			Mundo.objs.append_array(Salas.parse(x.get("obj")).map(func(o = null): return { k = JS.at(o, 0), id = JS.at(o, 1), x = JS.num(JS.at(o, 2)) * MWorld.T + 8, y = JS.num(JS.at(o, 3)) * MWorld.T, arg = o.slice(4) }))
	for o in Mundo.objs:
		if o.get("k") == "npc":
			var at2 = MDataGente.NPC.get(o.get("id")).get("at")
			o.off = not not (at2 != null and at2.get(JS.k(id)) and not Campana.has_(at2.get(JS.k(id))))
	Artes.monta()
	Rutina.entra()
	Velada.ayer = JS.une([Velada.ayer, JS.de_entradas(JS.entradas(Habitos.v).filter(func(q = null): return q[1] > 1))])
	Habitos.clear()
	VFX.clear()
	Decor.room(r)
	Campana.suelo_ = { sillar = 2, azulejo = 2, hierro = 3, tablas = 1 }.get(MDataBiomas.BIOME.get(r.get("biome")).get("style"), 0)
	var list = Salas.parse(r.get("foes"))
	for x2 in MDataHistoria.EXTRAS.get(JS.k(id)) if MDataHistoria.EXTRAS.get(JS.k(id)) != null else []:
		if x2.get("foe") and Campana.has_(x2.get("cond")):
			list.append_array(Salas.parse(x2.get("foe")))
	var dead2 = dead.get(JS.k(id)) if dead.get(JS.k(id)) != null else {}
	var _l = Otra.foes(id, Cielo.foes(r, list))
	for i in _l.size():
		var f = _l[i]
		if not (Trial.on != null and Trial.on.get("kind") == "jefe") and not dead2.get(str(i)) and not (JS.eq(JS.at(f, 0), "dummy") and S2.get("flags").get("w_recortada") != null):
			Campana.spawn(f, { idx = i, rising = 0 })
	var b = r.get("boss")
	if b != null and not Campana.one("jefe_" + b.get("id")) and (Campana.has_(b.get("cond")) or Trial.on != null):
		var e = Enemigo.new(b.get("id"), b.get("c", NAN) * MWorld.T + 8, b.get("r", NAN) * MWorld.T, { asleep = true, rising = 0, alert = true, dir = -1 })
		e.phase = 1
		if Trial.on.get("plus") if Trial.on != null else Otra.on:
			Bravo.make(e)
		Juego.enemies.append(e)
		Campana.boss = JS.une([JS.dic(b), {"e": e, "on": false}])
	# Colocar al jugador
	p.hook = null
	p.vy = 0
	p.vx = 0
	p.dashT = 0
	p.dead = false
	p.duel = 0
	p.roped = 0
	p.embargo = null
	var x3 = 3 * MWorld.T
	var y = 15 * MWorld.T
	if JS.t(JS.g(at, "side")):
		var g = Salas.gap(r, at)
		if JS.eq(JS.g(at, "side"), "L"):
			x3 = 10
			y = g.get("floor", NAN) * MWorld.T
		elif JS.eq(JS.g(at, "side"), "R"):
			x3 = MWorld.WORLD_W - 10
			y = (17 if r.get("arena") else g.get("floor")) * MWorld.T
		elif JS.eq(JS.g(at, "side"), "U"):
			x3 = (g.get("a", NAN) + 2) * MWorld.T
			y = 28
		else:
			x3 = (g.get("a", NAN) + 2) * MWorld.T
			y = (r.get("h", NAN) * MRooms.CH - 3) * MWorld.T
			p.vy = -330
		# en una repisa no se entra lanzado
		if JS.g(at, "keep"):
			p.vx = MWorld.clamp(JS.g(at, "keep"), -MConfig.CFG.player.run, MConfig.CFG.player.run) if JS.lt(JS.g(at, "n"), r.get("h", NAN) - 1) else JS.g(at, "keep")
	elif JS.t(JS.g(at, "obj")):
		var o2 = JS.busca(Mundo.objs, func(o3 = null): return JS.eq(o3.get("id"), JS.g(at, "obj")))
		if o2 != null:
			x3 = o2.get("x")
			y = o2.get("y")
	elif JS.g(at, "door"):
		var o4 = JS.busca(Mundo.objs, func(o5 = null): return o5.get("k") == "door" and o5.get("id") == JS.g(at, "door"))
		if o4 != null:
			x3 = o4.get("x")
			y = o4.get("y")
	else:
		x3 = JS.g(at, "x")
		y = JS.g(at, "y")
	p.x = x3
	p.y = y
	Campana.safe = { x = x3, y = y }
	S2.at = { side = JS.g(at, "side"), n = JS.g(at, "n") } if JS.t(JS.g(at, "side")) else at
	Actors.scarf = []
	Memoria.entra(r)
	Encuadre.clear()
	Trastorno.monta(r)
	Velada.golpe = null
	Velada.usada = null
	Juego.snapCam()
	Entrada.wheel = 0
	Sonido.scene(r)
	if first or not from != null or from.get("zone") != r.get("zone") or r.get("town"):
		Interfaz.place(Pueblo.name(r), JS.une_txt(JS.llenos([MCampaignCamp.ZONES.get(r.get("zone")) if r.get("zone") else "", Cielo.text()]), ", "))
	if JS.eq(id, "seis"):
		Pueblo.enter()
	Campana.save()
	Missions.check()
	Interfaz.goalAt = Juego.time
	var rc = MCampaignCine.ROOM_CINE.get(JS.k(id))
	if rc and not Campana.one("cine_" + JS.s(rc)):
		Campana.pon("cine_" + JS.s(rc))
		Cine.play(rc)

static func leave():
	Guinos.garlic = 0
	var p = Juego.player
	for s in Juego.souls:
		S.souls = JS.num(S.get("souls")) + 1
	S.hp = max(1, floori(p.hp + 0.5))
	S.gun = p.gun.kind
	S.eye = floori(JS.num(Ojo.v) + 0.5)

static func spawn(f = null, o = null):
	if o == null:
		o = {}
	var el = MDataMejoras.ELITES.get(JS.k(JS.at(f, 3)))
	var e = Enemigo.new(JS.at(f, 0), JS.num(JS.at(f, 1)) * MWorld.T + 8, JS.num(JS.at(f, 2)) * MWorld.T, JS.une([{"tag": JS.at(f, 3), "elite": el.get("hp") if el != null else 0}, o]))
	if el != null and Campana.has_("elite_" + JS.s(JS.at(f, 3))):
		return null
	Otra.arm(e, f)
	if MEnemies.KINDS.get(JS.k(JS.at(f, 0))).get("ghost"):
		e.y = e.y - 10
	Juego.enemies.append(e)
	return e

static func go(id = null, at = null):
	if trans != null and trans.get("out"):
		return
	Campana.trans = { out = true, t = 0.22, id = id, at = at }

# Devuelve true mientras la simulación debe esperar (fundido)
static func busy(dt = null):
	var t = trans
	if not t != null:
		return false
	t.t = t.get("t") - dt
	if t.get("out"):
		if t.get("t", NAN) <= 0:
			var to = t
			Campana.trans = { out = false, t = 0.3 }
			Campana.load(to.get("id"), to.get("at"))
			if to.get("then"):
				to.then.call()
		return true
	if t.get("t", NAN) <= 0:
		Campana.trans = null
	return false

# --- Un paso de simulación ---
static func update(dt = null, real = null):
	var p = Juego.player
	var r = room
	var w = Mundo
	if p.dead:
		return
	# Salidas. También durante el fundido de entrada: si no, volver atrás enseguida te deja fuera del mapa
	if not trans != null or not trans.get("out"):
		var side = [null]
		if JS.lt(p.x, 0):
			side[0] = "L"
		elif JS.gt(p.x, MWorld.WORLD_W):
			side[0] = "R"
		elif p.y - p.h < -6 and not Salas.sky(r):
			side[0] = "U"
		elif JS.gt(p.y, MWorld.WORLD_H + 6):
			side[0] = "D"
		if side[0]:
			var n = MWorld.clamp(floori(float(p.y) / MWorld.T / MRooms.CH), 0, r.get("h", NAN) - 1) if side[0] == "L" or side[0] == "R" else MWorld.clamp(floori(float(p.x) / MWorld.T / MRooms.CW), 0, r.get("w", NAN) - 1)
			var _t = JS.metodo(Salas.exits(r), "find", [func(e3 = null): return e3.get("side") == side[0] and e3.get("n") == n])
			var e = _t if _t != null else JS.metodo(Salas.exits(r), "find", [func(e2 = null): return e2.get("side") == side[0]])
			var to = Salas.across(r, e) if e != null else e
			if to != null and to.get("exit") != null:
				Campana.go(to.get("room").get("id"), { side = to.get("exit").get("side"), n = to.get("exit").get("n"), keep = p.vx if side[0] == "L" or side[0] == "R" else 0 })
			else:
				p.x = MWorld.clamp(p.x, 10, MWorld.WORLD_W - 10)
				if JS.gt(p.y, MWorld.WORLD_H):
					Campana.unsafe(0)
	# Verjas que se abren al cumplirse su condición
	for g in w.gates:
		if not g.get("open") and Campana.has_(g.get("id")):
			g.open = true
			w.fill(g.get("c0"), g.get("r0"), g.get("c1"), g.get("r1"), MWorld.AIR)
			Sonido.play("gate")
			Juego.shake(3)
			Encuadre.ensena(JS.num(JS.mas(JS.mas(g.get("c0"), g.get("c1")), 1)) * 8, JS.num(JS.mas(JS.mas(g.get("r0"), g.get("r1")), 1)) * 8, 1.2)
		if g.get("open") and g.get("y", NAN) < 1:
			g.y = min(1, g.get("y", NAN) + dt * 1.4)
	Campana.hazards(dt, p)
	Campana.fight(dt, p)
	Cielo.storm(dt)
	Habitos.tick(dt)
	Rutina.tick(dt)
	if Trial.on != null and Trial.on.get("kind") == "cara":
		Caras.tick(p)
	if not Juego.camp or not JS.eq(room, r):
		return
	Guinos.tick(dt)
	Logros.tick(dt)
	# Suelo seguro para volver tras púas o cieno
	Campana.safeT = (safeT if safeT else 0) - dt
	if safeT <= 0 and p.ground and p.hurtT <= 0:
		Campana.safeT = 0.2
		var c = floori(float(p.x) / MWorld.T)
		var q = floori(float(p.y) / MWorld.T)
		var ok = JS.at(MWorld.SOLID, w.at(c, q)) or w.at(c, q) == MWorld.PLAT
		for i in range(-1, 2):
			for j in range(-1, 1):
				var t = w.at(c + i, q + j)
				if t == MWorld.SPIKE or t == MWorld.OOZE:
					ok = false
		if not JS.at(MWorld.SOLID, w.at(c - 1, q)) and w.at(c - 1, q) != MWorld.PLAT or not JS.at(MWorld.SOLID, w.at(c + 1, q)) and w.at(c + 1, q) != MWorld.PLAT:
			ok = false
		if ok and not w.presses.any(func(v = null): return JS.gt(p.x, v.get("x", NAN) - 12) and JS.lt(p.x, v.get("x", NAN) + v.get("w", NAN) + 12)):
			Campana.safe = { x = p.x, y = p.y }
	if Campana.up("ojo4") and not Ojo.on and JS.lt(Ojo.v, Ojo.max_ / 2.0):
		Ojo.v = JS.mas(Ojo.v, dt * 2)
	# Interacción más cercana
	Campana.near = null
	var best = 24
	if not Juego.fighting or w.arena:
		for o in w.objs:
			if not Campana.active(o):
				continue
			var d = abs(o.get("x", NAN) - p.x) + abs(o.get("y", NAN) - p.y) * 0.6
			if d < best:
				best = d
				Campana.near = o
	if timer != null:
		timer.t = timer.get("t") - real
		if timer.get("t", NAN) <= 0:
			var f = timer
			Campana.timer = null
			if f.get("fail"):
				f.fail.call()
	if dirty:
		Campana.dirty = false
		Campana.save()

static func unsafe(n = null):
	if Trial.on != null and Trial.on.get("kind") == "cara":
		return Caras.fall()
	var p = Juego.player
	var s = safe
	p.x = s.get("x")
	p.y = s.get("y")
	p.vy = 0
	p.vx = 0
	p.hook = null
	p.still = 0.25
	if n:
		p.inv = 0
		p.hurt(n, s.get("x"), true)
		p.vy = 0
		p.vx = 0
	p.inv = max(p.inv, 1)
	Campana.trans = trans if trans != null else { out = false, t = 0.25 }
	VFX.puff(s.get("x"), s.get("y"), 5)

static func hazards(dt = null, p = null):
	var w = Mundo
	if Juego.god or Asist.god:
		return
	for dx in [-4, 0, 4]:
		var t = w.at(floori(float(p.x + dx) / MWorld.T), floori(float(p.y - 2) / MWorld.T))
		if t == MWorld.SPIKE:
			Sonido.play("pua")
			VFX.ink(p.x, p.y, 0, 10, MArtPalette.PAL.crimson[2])
			return Campana.unsafe(MConfig.CFG.spikes)
		if t == MWorld.OOZE:
			Sonido.play("escupe")
			return Campana.unsafe(MConfig.CFG.ooze)
	Campana.gasIn = false
	if not Campana.one("h_mascara"):
		for g in w.gas:
			if JS.gt(p.x, g.get("x0")) and JS.lt(p.x, g.get("x1")) and p.y - 10 > g.get("y0", NAN) and p.y - 10 < g.get("y1", NAN):
				Campana.gasIn = true
				Campana.gasT = (gasT if gasT else 0) + dt
				p.hp -= MConfig.CFG.gas * dt * (Asist.v.get("xp") if Asist.on else 1)
				if gasT > 0.5:
					Campana.gasT = 0
					Sonido.play("tos")
					p.flash = 0.05
				if p.hp <= 0:
					p.hp = 1
					p.inv = 0
					p.hurt(5, p.x + 1, true)
	for q in pools:
		q.t = q.get("t") - dt
		if abs(p.x - q.get("x", NAN)) < 12 and abs(p.y - q.get("y", NAN)) < 6:
			p.hurt(8, p.x + (p.vx if p.vx else 1), true)
	if pools.size():
		Campana.pools = pools.filter(func(q2 = null): return q2.get("t", NAN) > 0)
	for v in w.presses:
		var was = v.get("y")
		var u = JS.mod(JS.num(JS.mas(Juego.time, v.get("ph"))), JS.num(v.get("per"))) / JS.num(v.get("per"))
		var len_ = v.get("bot", NAN) - v.get("top", NAN)
		v.warn = u > 0.42 and u < 0.6
		v.y = 0 if u < 0.6 else (u - 0.6) / 0.08 * len_ if u < 0.68 else len_ if u < 0.78 else (1 - (u - 0.78) / 0.22) * len_
		if was < len_ and v.get("y", NAN) >= len_:
			Sonido.play("slam")
			if abs(p.x - v.get("x", NAN)) < 260:
				Juego.shake(3)
			VFX.puff(v.get("x", NAN) + v.get("w", NAN) / 2.0, v.get("bot"), 6)
		if u > 0.6 and u < 0.78:
			if JS.gt(p.x, v.get("x", NAN) - 3) and JS.lt(p.x, v.get("x", NAN) + v.get("w", NAN) + 3) and p.y - p.h < v.get("top", NAN) + v.get("y", NAN) and JS.gt(p.y, v.get("top")):
				return Campana.unsafe(24)
			for e in Juego.enemies:
				if not MEnemies.KINDS.get(JS.k(e.kind)).get("heavy") and not e.dead and JS.gt(e.x, v.get("x")) and JS.lt(e.x, v.get("x", NAN) + v.get("w", NAN)) and e.y - e.h < v.get("top", NAN) + v.get("y", NAN) and JS.gt(e.y, v.get("top")):
					e.damage(80, { dir = 1, blast = true })
	if w.flood > 0:
		w.flood = min(1, w.flood + dt / 1.5)
		if JS.gt(p.y, 15 * MWorld.T - 3) and p.ground and w.flood >= 1:
			Campana.floodT = (floodT if floodT else 0) + dt
			if floodT > 0.45:
				Campana.floodT = 0
				p.hurt(9, p.x + 1, true)
				p.vy = -180
		else:
			Campana.floodT = 0

# --- Emboscadas y jefes ---
static func fight(dt = null, p = null):
	var r = room
	var A0 = r.get("amb")
	var B = boss
	if A0 != null and not amb != null and not Campana.one(A0.get("id")) and Campana.has_(A0.get("cond")) and JS.gt(p.x, A0.get("from", NAN) * MWorld.T) and JS.lt(p.x, A0.get("to", NAN) * MWorld.T) and not Juego.fighting:
		Campana.amb = JS.une([JS.dic(A0), {"n": 0, "wait": 0.7}])
		Juego.fighting = true
		Campana.seal(true)
		Juego.banner(A0.get("say"), "")
		Sonido.play("warn")
	var m = amb
	if m != null:
		var left = Juego.enemies.filter(func(e = null): return e.amb).size()
		if not left:
			m.wait = m.get("wait") - dt
			if m.get("wait") <= 0:
				if m.get("n", NAN) < m.get("waves").size():
					for f in Salas.parse(JS.at(m.get("waves"), m.get("n"))):
						var e = Campana.spawn(f, { amb = true, alert = true, cd = MWorld.rnd(0.5, 1.4) })
						if e and not e.rising:
							VFX.vanish(e)
						if e and e.tag:
							Juego.banner(MDataMejoras.ELITES.get(JS.k(e.tag)).get("name"), "")
					m.n = m.get("n") + 1
					m.wait = 0.9
				else:
					Campana.amb = null
					Juego.fighting = false
					Juego.slow = 0.5
					Campana.seal(false)
					Campana.pon(m.get("id"))
					Sonido.play("learn")
					if m.get("done"):
						m.done.call()
					elif not MDataMejoras.ITEMS.get(JS.k(m.get("prize"))) != null:
						Juego.toast("Silencio", "Los muertos han vuelto a acostarse")
	if B != null and not B.get("on") and JS.gt(p.x, B.get("from", NAN) * MWorld.T) and JS.lt(p.x, B.get("to", NAN) * MWorld.T) and p.ground:
		B.on = true
		Campana.meet(B)
	if B != null and B.get("on") and Mundo.flood and B.get("id") == "horror" and B.get("e").dead:
		Mundo.flood = 0

static func meet(B = null):
	# presentación: cámara al jefe, unas palabras y a sellar la sala
	var K = MBosses.BOSSES.get(B.get("id"))
	var seen = Campana.one("visto_" + B.get("id"))
	var e = B.get("e")
	Campana.seal(true)
	Juego.fighting = true
	Sonido.scene(JS.une([JS.dic(MDataBiomas.BIOME.get(room.get("biome"))), {"theme": K.get("theme"), "raw": true}]))
	Campana.focus = { x = (e.x + Juego.player.x) / 2.0, y = e.y - 50 }
	Juego.player.still = 0.4
	var _f_go = func():
		Campana.focus = null
		e.asleep = false
		e.cd = 1
		Campana.pon("visto_" + B.get("id"))
		JS.v(Interfaz.boss, [e] + Bravo.name(e))
		Sonido.play("grito")
		VFX.concentrate(e.x, e.y - e.h / 2.0, 0.5)
	var go2 = _f_go
	if seen:
		Juego.later(0.5, go2)
	else:
		Juego.player.vx = 0
		Campana.focus = { x = e.x - 40, y = e.y - 60 }
		Juego.later(0.7, func(): return Campana.say(K.get("intro"), go2))

static func seal(on = null):
	var w = Mundo
	var r = room
	if w.arena:
		return
	if not on:
		if seals != null:
			for s in seals:
				for _d in s.get("old"):
					var q = JS.at(_d, 0)
					var t = JS.at(_d, 1)
					JS.put(w.grid, q, t)
			Campana.seals = null
			Sonido.play("gate")
		return
	if seals != null:
		return
	Campana.seals = []
	for e in JS.lista(Salas.exits(r)):
		var g = Salas.gap(r, e)
		var old = []
		var _f_put = func(c = null, q2 = null):
			var i = q2 * MWorld.MW + c
			if c >= 0 and c < MWorld.MW and q2 >= 0 and q2 < MWorld.MH and JS.at(w.grid, i) != MWorld.ROCK:
				old.append([i, JS.at(w.grid, i)])
				JS.put(w.grid, i, MWorld.GATE)
		var put = _f_put
		var v = JS.eq(JS.g(e, "side"), "L") or JS.eq(JS.g(e, "side"), "R")
		var k = max(0, g.get("a", NAN)) if v else g.get("a")
		while k <= g.get("b", NAN):
			if v:
				put.call(0 if JS.eq(JS.g(e, "side"), "L") else MWorld.MW - 1, k)
			else:
				put.call(k, 0 if JS.eq(JS.g(e, "side"), "U") else MWorld.MH - 1)
			k += 1
		seals.append(JS.une([JS.dic(e), {"g": g, "old": old}]))

static func onBroken(e = null):
	if JS.eq(e.tag, "salcedo2") and not Campana.one("q_salcedo2"):
		var _f_old = func():
			if not e.dead:
				e.broken = 6
				e.stun = 6
				Campana.said = e
				Campana.say("salcedo_rinde")
		Juego.later(0.25, _f_old)

static func killed(e = null, o = null):
	var S2 = S
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	var el = MDataMejoras.ELITES.get(JS.k(e.tag))
	S2.kills = S2.get("kills") + 1
	Logros.did("mata")
	if e.idx != null and not e.minion:
		dead[room.get("id")] = dead.get(room.get("id")) if dead.get(room.get("id")) != null else {}
		dead[room.get("id")] = dead.get(room.get("id")) if dead.get(room.get("id")) != null else {}
		var _o = dead.get(room.get("id"))
		_o[str(e.idx)] = 1
	var plata = 0 if e.minion else floori(K.get("silver", 0) * MWorld.rnd(0.8, 1.2) * MConfig.CFG.silver * (1.4 if Campana.up("usura") else 1) * (1.4 if Exped.done("cuentas") else 1) + 0.5) + (floori(el.get("plata", NAN) * 1.5 + 0.5) if el != null else 0)
	plata = Otra.pay(plata)
	if plata:
		S2.silver = S2.get("silver") + plata
		Sonido.play("moneda")
		for i in range(ceili(min(8, 2 + plata / 6.0))):
			FX.add(e.x, e.y - 14, MWorld.rnd(-90, 90), MWorld.rnd(-200, -80), 1.2, MArtPalette.PAL.bone[3], 2, 700, 0.4)
		Interfaz.coin(plata)
	if el != null:
		Campana.pon("elite_" + JS.s(e.tag))
		var _t = { salcedo1 = "q_salcedo1", salcedo2 = "q_salcedo2" }.get(JS.k(e.tag))
		Campana.pon(_t if _t else "elite_" + JS.s(e.tag))
		if JS.eq(e.tag, "salcedo2") and not Campana.one("salcedo_libre"):
			Campana.pon("salcedo_muerto")
		S2.souls = JS.mas(S2.get("souls"), el.get("almas"))
		Juego.toast(el.get("name"), "Ya no cobra más vidas")
	if K.get("boss"):
		Campana.bossDown(e)

static func bossDown(e = null):
	var B = MBosses.BOSSES.get(JS.k(e.kind))
	for q in Juego.enemies:
		if q != e and not q.dead:
			q.minion = true
			q.hp = 0
			q.up = true
			q.lastHead = true
			q.die({ dir = 1, blast = true })
	Juego.shots = []
	Juego.slow = 1.4
	Juego.freeze(0.25)
	Sonido.play("boom")
	Sonido.play("bell")
	Mundo.flood = 0
	Interfaz.boss(null)
	Campana.boss = null
	var p = Juego.player
	p.inv = 4
	p.heal(MConfig.CFG.bossHeal)
	Ojo.v = Ojo.max_
	if Trial.on != null:
		return Rematch.down(e)
	Logros.did("jefe", e)
	Campana.pon(B.get("flag"))
	if not JS.eq(e.kind, "custodio"):
		Campana.pon("pieza:jefe_" + JS.s(e.kind))
	if JS.eq(e.kind, "cuervo"):
		Campana.pon("k_mina")
	var _f = func():
		Juego.fighting = false
		Campana.seal(false)
		Sonido.scene(room)
		Campana.say(B.get("out"))
		Campana.save()
	Juego.later(1.6, _f)

# Campana de Seis Tumbas: solo despierta a los muertos con el encargo activo
static func bell():
	if Campana.has_("q_campana&!q_campana_ok") and not Juego.fighting:
		Campana.onBell = true
		return true
	if Juego.wave == 0:
		Interfaz.say("La campana suena. Esta vez no se levanta nadie")
	return false

static func waveDone(n = null):
	if n < 3:
		Juego.brk = 5
		Juego.toast("Callan un momento", ("Quedan " + JS.s(3 - n)) + " toques")
		return
	Juego.wave = 0
	Juego.brk = 0
	Campana.onBell = false
	Campana.pon("q_campana_ok")
	Juego.toast("La campana calla", "Cipriano querrá saberlo")

# --- Romper paredes ---
static func breakTile(c = null, r = null):
	var id = Salas.chunk(c, r)
	var w = Mundo
	var t = w.at(c, r)
	var n = 0
	Campana.pon((("roto:" + room.get("id")) + ":") + id)
	var q = 0
	while q < MWorld.MW * MWorld.MH:
		if JS.at(w.grid, q) == t and Salas.chunk(JS.mod(q, MWorld.MW), int(float(q) / MWorld.MW)) == id:
			JS.put(w.grid, q, MWorld.AIR)
			if n < 24:
				Destrozos.tile(JS.mod(q, MWorld.MW), int(float(q) / MWorld.MW), t)
			var _t = n
			n += 1
			if _t < 40:
				for i in 3:
					FX.add(JS.mod(q, MWorld.MW) * MWorld.T + MWorld.rnd(0, 16), int(float(q) / MWorld.MW) * MWorld.T + MWorld.rnd(0, 16), MWorld.rnd(-120, 120), MWorld.rnd(-160, 20), MWorld.rnd(0.5, 1.2), MWorld.pick(MDataBiomas.BIOME.get(room.get("biome")).get("rock").slice(2)), 3, 700, 0.3)
		q += 1
	Sonido.play("crack")
	Sonido.play("slam")
	Juego.shake(7)
	Orquesta.descubre(2)
	if not Campana.one("sabe_grieta"):
		Campana.pon("sabe_grieta")
		Juego.toast("La pared cede", "")

static func blastTiles(x = null, y = null, rad = null):
	var w = Mundo
	if w.arena:
		return
	for r in range(floori(float(y - rad) / MWorld.T), floori(float(y + rad) / MWorld.T) + 1):
		for c in range(floori(float(x - rad) / MWorld.T), floori(float(x + rad) / MWorld.T) + 1):
			if w.at(c, r) == MWorld.CRACK and JS.hypot(c * MWorld.T + 8 - x, r * MWorld.T + 8 - y) < rad:
				return Campana.breakTile(c, r)

# --- Interacciones ---
static func cond(o = null, i = 0):
	if i == null:
		i = 0
	var a = JS.at(o.get("arg"), i)
	return not a or Campana.has_(a) or Campana.one("jefe_" + a)

static func active(o = null):
	match o.get("k"):
		"meta", "vecindad", "grua", "vagon", "puente":
			return false
		"alarma":
			return not o.get("rota") and not o.get("sonada") and not o.get("suena", NAN) > 0
		"monta":
			return not o.get("m").get("mov") and not o.get("m").get("wait", NAN) > 0 and abs(o.get("m").get("y", NAN) - Juego.player.y) > 40
		"chest":
			return not Campana.one(o.get("id")) and Campana.cond(o, 1)
		"lever", "item":
			return not Campana.one(o.get("id")) and Campana.cond(o)
		"lock":
			return not Campana.one(o.get("id"))
		"npc":
			return not o.get("off") and Campana.cond(o)
		"spot":
			var s = MDataHistoria.SPOTS.get(o.get("id"))
			var _t = not o.get("gone") if s != null else s
			var _t2 = not Campana.one(o.get("id")) if _t else _t
			var _t3 = Campana.cond(o) if _t2 else _t2
			return Campana.has_(s.get("when")) if _t3 else _t3
		"doc", "door", "sign", "rest", "juegos":
			return Campana.cond(o)
		_:
			return true

static func label(o = null):
	return MDataHistoria.SPOTS.get(o.get("id")).get("label") if o.get("k") == "spot" else MCampaignCamp.PROMPTS.get(o.get("k"))

static func interact(o = null):
	var p = Juego.player
	p.vx = 0
	match o.get("k"):
		"alarma":
			Artes.rompe(o)
		"monta":
			Artes.llama(o)
		"chest":
			Orquesta.descubre()
			var g = Campana.give(JS.at(o.get("arg"), 0), o.get("id"))
			Campana.pon(o.get("id"))
			Sonido.play("cofre")
			VFX.burst(o.get("x"), o.get("y", NAN) - 14, 26, [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]], 0.2, 10)
			JS.v(Juego.toast, JS.lista(g))
		"item":
			Campana.take(o.get("id"))
		"doc":
			Sonido.play("papel")
			if not S.get("docs").has(o.get("id")):
				S.get("docs").append(o.get("id"))
				Campana.dirty = true
				Exped.read(o.get("id"))
			Menus.doc(o.get("id"))
		"sign":
			Sonido.play("papel")
			var _t = Tactil.SIGNS.get(o.get("id")) if Tactil.on else Tactil.on
			Campana.say([{ who = "sign" }] + JS.lista(_t if JS.t(_t) else MDataTextos.SIGNS.get(o.get("id"))))
		"npc":
			Vecinos.talk(o.get("id"))
		"door":
			Sonido.play("puerta")
			Campana.go(o.get("id"), { door = room.get("id") })
		"lever":
			Campana.pon(o.get("id"))
			Sonido.play("palanca")
			Juego.shake(2)
			Interfaz.say(MDataTextos.LEVERS.get(o.get("id")) if MDataTextos.LEVERS.get(o.get("id")) else "Algo pesado se ha movido")
		"lock":
			if Campana.has_(JS.at(o.get("arg"), 0)):
				Campana.pon(o.get("id"))
				Sonido.play("llave")
				Interfaz.say(MDataConfines.LOCKS.get(o.get("id")).get("open"))
			else:
				Sonido.play("nope")
				Campana.say(MDataConfines.LOCKS.get(o.get("id")).get("shut"))
		"rest":
			Campana.rest(o)
		"juegos":
			Sonido.play("papel")
			Campana.save()
			Menus.open("mesa")
		"spot":
			Campana.said = o
			Campana.say(MDataHistoria.SPOTS.get(o.get("id")).get("script"))
		"tombs":
			Campana.say("tumbas")
		"eyewall":
			Campana.say("durmiente")

static func take(id = null):
	var it = MDataMejoras.ITEMS.get(JS.k(id))
	Campana.pon(id)
	Sonido.play("learn")
	Juego.slow = 0.6
	VFX.concentrate(Juego.player.x, Juego.player.y - 14, 0.4, MArtPalette.PAL.ember[1])
	Menus.found(it)
	if it.get("gun"):
		Juego.player.draw(it.get("gun"))

static func rest(o = null):
	var p = Juego.player
	var S2 = S
	Sonido.play("descanso")
	S2.rest = { room = room.get("id"), id = o.get("id") }
	S2.at = { obj = o.get("id") }
	Campana.pon((("desc:" + room.get("id")) + ":") + o.get("id"))
	Campana.refresh()
	Campana.save()
	Menus.open("rest")

static func refresh():
	S.prep = ""
	for k in S.get("rotos"):
		if MRooms.ROOMS.get(k) != null and MRooms.ROOMS.get(k).get("town"):
			S.get("rotos").erase(k)
	Asist.fresh()
	S.banca = Mesa.BANK
	var p = Juego.player
	var S2 = S
	p.hp = p.maxHp + (25 if Exped.done("linde") else 0)
	S2.hp = p.hp
	S2.flasks = maxFlasks
	S2.lastStand = false
	Ojo.v = max(JS.num(Ojo.v), Ojo.max_ * 0.6)
	Campana.dead = {}
	for g in p.guns.values():
		g.refill()
		if g.state == "open":
			g.slam()
	p.dashes = p.maxDash

static func retreat():
	var S2 = S
	if Trial.on != null:
		return Trial.close(null)
	if Campana.one("prologo"):
		return
	var R = exitTo
	S2.rest = JS.une([JS.dic(R)])
	S2.deaths = S2.get("deaths") - 1
	Campana.respawn()
	Campana.save()

static func respawn():
	var S2 = S
	S2.deaths = S2.get("deaths") + 1
	Otra.died()
	Logros.did("muere")
	Juego.player.dead = false
	Campana.room = null
	Campana.timer = null
	Campana.refresh()
	Juego.styleV = 0
	Juego.setMode("play")
	Campana.load(JS.g(S2.get("rest"), "room"), { obj = JS.g(S2.get("rest"), "id") })
	Campana.trans = { out = false, t = 0.4 }

static func travel(room2 = null, id = null):
	Campana.refresh()
	S.rest = { room = room2, id = id }
	Juego.setMode("play")
	Campana.go(room2, { obj = id })

static func say(script = null, then = null):
	Dialogo.open(script, then)

# --- Guardado ---
static func key(n = null):
	return ("seis-tumbas-partida-" + JS.s(n)) + ("" if JS.eq(n, "pruebas") else Nube.tail)

static func save():
	if not Juego.camp or not S != null or Trial.on != null:
		return
	Chron.sync()
	var p = Juego.player
	var S2 = S
	if not p.dead:
		S2.hp = max(1, floori(p.hp + 0.5))
		S2.gun = p.gun.kind
		S2.eye = floori(JS.num(Ojo.v) + 0.5)
	S2.uid = S2.get("uid") if S2.get("uid") else Nube.uid()
	S2["when"] = JS.reloj()
	Almacen.guarda(Campana.key(slot), JS.json_txt(S2))
	Campana.saveFail = false
	Nube.touch(slot)

static func read(n = null):
	return Campana.check(JS.json_lee(Almacen.lee(Campana.key(n))))

# Una partida dañada o ajena no debe romper el juego: se rellena lo que falte y se descarta lo que no encaje
static func check(d = null):
	if not d != null or not JS.eq(d.get("v"), 1) or not (JS.is_obj(d.get("flags"))) or not d.get("flags") != null:
		return null
	var F = d.get("flags")
	if F.get("f_boca") != null:
		F.f_presa = true
	if F.get("f_veta") and d.get("seen") != null and JS.g(d.get("seen"), "estomago") != null:
		F.f_ficha = true
	if F.get("f_nave") != null:
		F.f_hora = true
	if not JS.t(F.get("prologo")):
		F.m_prologo = true
	for k in ["sabe_lucia", "lucia_verdad"]:
		if F.get(k):
			var _k = JS.cambia(k, "lucia", "nela")
			F[_k] = F.get(k)
	# partidas anteriores a los Confines
	var S2 = JS.une([Campana.blank(), {"relics": 0, "log": null}, d])
	var num = func(k2 = null, lo = null, hi = null): S2[k2] = MWorld.clamp(S2.get(k2), lo, hi) if JS.finito(S2.get(k2)) else Campana.blank().get(k2)
	num.call("silver", 0, 1000000)
	num.call("souls", 0, 1000000)
	num.call("hp", 1, 999)
	num.call("flasks", 0, 20)
	num.call("time", 0, 100000000)
	num.call("eye", 0, 999)
	num.call("temple", 0, TEMPLE.max_)
	num.call("kills", 0, 10000000)
	num.call("deaths", 0, 1000000)
	S2.up = JS.metodo(S2.get("up") if JS.es_lista(S2.get("up")) else [], "filter", [func(u = null): return MDataMejoras.UPGRADES.get(u)])
	S2.mods = (S2.get("mods") if JS.es_lista(S2.get("mods")) else []).filter(func(m = null): return MDataMejoras.MODS.get(m))
	S2.docs = (S2.get("docs") if JS.es_lista(S2.get("docs")) else []).filter(func(k3 = null): return MDataTextos.DOCS.get(JS.k(k3)))
	S2.mem = Memoria.limpia(S2.get("mem"))
	if not (JS.is_obj(S2.get("rotos"))) or not S2.get("rotos") != null or JS.es_lista(S2.get("rotos")):
		S2.rotos = {}
	for k3 in S2.get("rotos"):
		if not MRooms.ROOMS.get(k3) != null or not JS.es_lista(S2.get("rotos").get(k3)):
			S2.get("rotos").erase(k3)
		else:
			S2.get("rotos")[k3] = JS.metodo(JS.metodo(S2.get("rotos").get(k3), "filter", [func(n = null): return JS.es_txt(n)]), "slice", [0, 40])
	if not Velada.PREPARA.get(S2.get("prep")) != null:
		S2.prep = ""
	S2.vuelta = MWorld.clamp(S2.get("vuelta"), 0, 99)
	S2.votos = JS.metodo(S2.get("votos") if JS.es_lista(S2.get("votos")) else [], "filter", [func(v = null): return MCampaignOtravida.VOTOS.any(func(q = null): return q[0] == v)])
	if S2.get("antes") != null and not (JS.is_obj(JS.g(S2.get("antes"), "f"))):
		S2.erase("antes")
	Campana.modernize(S2)
	if not MRooms.ROOMS.get(JS.k(S2.get("room"))) != null:
		S2.room = "seis"
		S2.at = null
	if not JS.t(S2.get("rest")) or not MRooms.ROOMS.get(JS.k(JS.g(S2.get("rest"), "room"))) != null:
		S2.rest = { room = "seis", id = "r_seis" }
	if not JS.t(S2.get("at")) or not (JS.t(JS.g(S2.get("at"), "side")) or JS.t(JS.g(S2.get("at"), "obj")) or JS.g(S2.get("at"), "door")):
		S2.room = JS.g(S2.get("rest"), "room")
		S2.at = { obj = JS.g(S2.get("rest"), "id") }
	if not MConfig.WEAPON.get(JS.k(S2.get("gun"))) != null:
		S2.gun = "revolver"
	if not (JS.is_obj(S2.get("seen"))) or not S2.get("seen") != null:
		S2.seen = {}
	if not (JS.is_obj(S2.get("heard"))) or not S2.get("heard") != null:
		S2.heard = {}
	if not (JS.is_obj(S2.get("log"))) or JS.es_lista(S2.get("log")):
		S2["log"] = null
	# sin registro: se apunta todo en silencio
	if not (JS.is_obj(S2.get("read"))) or not S2.get("read") != null:
		S2.read = {}
	if not (S2.get("track") is String):
		S2.track = "historia"
	return S2

# Partidas de la versión 004: los cofres que ya no existen se convierten en plata para que nadie se lleve el doble ni se quede sin nada
static func modernize(S2 = null):
	if S2.get("relics"):
		return
	S2.relics = 1
	var pay = 0
	var keep = func(id = null): return MDataExpedientes.RELICS.get(id) if MDataExpedientes.RELICS.get(id) else not id.begins_with("c_")
	for k in S2.get("flags").keys():
		var _d = JS.corta(k, ":")
		var w = JS.at(_d, 0)
		var id = JS.at(_d, 1)
		if id and ["vida", "petaca", "ojo", "pieza"].has(w) and (not keep.call(id) or MDataExpedientes.RELICS.get(id) and not Salas.parse(MRooms.ROOMS.get(JS.k(MDataExpedientes.RELICS.get(id))).get("obj")).any(func(o = null): return JS.at(o, 1) == id and JS.at(o, 4) == w)):
			S2.get("flags").erase(k)
			pay += 60
			if MDataExpedientes.RELICS.get(id):
				var _k = "ojo:" + id if w == "pieza" else k
				S2.get("flags")[_k] = true
		elif k.begins_with("c_") and not MDataExpedientes.RELICS.get(k):
			S2.get("flags").erase(k)
	for b in ["cuervo", "horror", "ventura"]:
		if S2.get("flags").get("jefe_" + b):
			S2.get("flags")["pieza:jefe_" + b] = true
	if JS.valores(S2.get("seen")).size() > 1 and pay:
		S2.silver = S2.get("silver") + pay
		S2.moved = pay

static func wipe(n = null):
	Almacen.borra(Campana.key(n))
	Nube.gone(n)

static func clock(dt = null, mode = null):
	if mode != "play":
		return
	S.time = JS.num(S.get("time")) + dt
	Cielo.tick(dt)
	if Trial.on != null:
		Trial.clock(dt)

# Porcentaje: salas, relicarios, papeles, encargos, jefes y objetos
static func percent(S2 = null):
	if S2 == null:
		S2 = S
	var n = 0
	var all = 0
	var F = S2.get("flags")
	for r in MRooms.ROOMS.values():
		all += 1
		if JS.g(S2.get("seen"), r.get("id")):
			n += 1
		for o in Salas.parse(r.get("obj")):
			if JS.at(o, 0) == "chest" or JS.at(o, 0) == "item" or JS.at(o, 0) == "spot":
				all += 1
				if F.get(JS.at(o, 1)):
					n += 1
			elif JS.at(o, 0) == "doc":
				all += 1
				if S2.get("docs").has(JS.at(o, 1)):
					n += 1
		if r.get("boss") != null:
			all += 3
			if F.get("jefe_" + r.get("boss").get("id")):
				n += 3
	for m in MDataMisiones.MISSIONS:
		all += 2
		if F.get("m_" + m.get("id")):
			n += 2
	return floori(float(n) / all * 100 + 0.5)

# El árbol de los tres sombreros: tres pistoleros, de uno en uno
static func duel():
	var r = Campana.room
	Juego.fighting = true
	Campana.seal(true)
	var _f_done = func():
		Campana.give("pieza", "duelo")
		Juego.toast("El árbol se queda sin sombreros", "Había una pieza de armero en el último")
	Campana.amb = { id = "q_duelo", n = 0, wait = 0.6, waves = ["pistolero 72 13 difunto1", "pistolero 70 13 difunto2", "pistolero 81 10 difunto3"], done = _f_done }
	Juego.banner("Uno a uno", "Sin testigos")

