class_name Memoria
extends RefCounted
# «Memoria» en js/sentidos.js

static var M:
	get:
		return _get_M()


static func _arranca():
	pass


static func _get_M():
	var _t = Campana.S.get("mem")
	if not _t != null:
		Campana.S.mem = {}
		_t = Campana.S.get("mem")
	return _t

static func huye(e = null):
	# sale de la sala con vida: no cuenta como muerto, no suelta nada
	e.dead = true
	e.fuera = true
	var r = Campana.room
	var Z = M
	Z[r.get("zone")] = {
		n = min(3, (Z.get(r.get("zone")) if Z.get(r.get("zone")) != null else {}).get("n", 0) + 1), kind = e.kind, room = r.get("id"),
		hp = max(0.35, float(e.hp) / e.maxHp),
	 }
	if e.idx != null:
		Campana.dead[r.get("id")] = Campana.dead.get(r.get("id")) if Campana.dead.get(r.get("id")) != null else {}
		Campana.dead[r.get("id")] = Campana.dead.get(r.get("id")) if Campana.dead.get(r.get("id")) != null else {}
		var _o = Campana.dead.get(r.get("id"))
		_o[str(e.idx)] = 1
	Campana.pon("escapado")
	Interfaz.say("Se ha escapado. Lo va a contar" if MEnemies.KINDS.get(JS.k(e.kind)).get("human") else "Se ha escapado")
	Campana.save()

static func entra(r = null):
	# al cargar una sala con gente de la misma zona
	var a = Campana.S.get("mem").get(r.get("zone")) if Campana.S.get("mem") != null else Campana.S.get("mem")
	if not a != null or a.get("room") == r.get("id") or Trial.on != null or Campana.boss != null:
		return
	var _f_L = func(e = null):
		var _t = not e.dead if MSentidos.PERSONA.get(JS.k(e.kind)) != null else MSentidos.PERSONA.get(JS.k(e.kind))
		return (MEnemies.KINDS.get(JS.k(e.kind)).get("human") if MEnemies.KINDS.get(JS.k(e.kind)).get("human") else JS.eq(a.get("kind"), e.kind)) if _t else _t
	var L = Juego.enemies.filter(_f_L)
	if not L.size():
		return
	Campana.S.get("mem").erase(r.get("zone"))
	var p = Juego.player
	var far = JS.at(JS.ordena(L, func(q = null, w = null): return abs(w.x - p.x) - abs(q.x - p.x)), 0)
	for e2 in L:
		e2.cauto = true
		e2.dir = 1 if JS.gt(p.x, e2.x) else -1
		e2.idle = 6
		e2.step = 0
	if MEnemies.KINDS.get(JS.k(a.get("kind"))) != null:
		var e3 = Enemigo.new(a.get("kind"), far.x + (-14 if JS.gt(far.x, p.x) else 14), far.y, { rising = 0, cauto = true, herido = true })
		if Mundo.solidPx(e3.x, e3.y - 8):
			e3.x = far.x
		e3.hp = floori(e3.maxHp * min(0.7, a.get("hp", NAN) + 0.2) + 0.5)
		e3.sinMiedo = true
		Juego.enemies.append(e3)
	Interfaz.say("Alguien ha corrido a avisar. Te están esperando")

static func limpia(m = null):
	var o = {}
	if m != null and JS.is_obj(m) and not JS.es_lista(m):
		for z in m:
			var q = m.get(z)
			if q != null and JS.is_obj(q) and MEnemies.KINDS.get(JS.k(q.get("kind"))) != null and MRooms.ROOMS.get(JS.k(q.get("room"))) != null:
				o[z] = {
					n = MWorld.clamp(q.get("n"), 1, 3), kind = q.get("kind"), room = q.get("room"),
					hp = MWorld.clamp(q.get("hp"), 0.1, 1) if JS.finito(q.get("hp")) else 0.5,
				 }
	return o

