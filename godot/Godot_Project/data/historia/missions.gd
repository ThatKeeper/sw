class_name Missions
extends RefCounted
## Misiones. El progreso se deduce de las banderas: la etapa actual es la primera sin cumplir. No hay estado aparte que pueda desajustarse.
## steps: [texto, sala objetivo, condición cumplida]. reward usa Camp.give.
# «Missions» en js/data/misiones.js

static var state = {}
static var busy


static func _arranca():
	pass


static func step(m = null):
	if not Campana.has_(JS.g(m, "start")):
		return -1
	for i in range(ceili(JS.len(JS.g(m, "steps")))):
		if not Campana.has_(JS.g(JS.g(JS.g(m, "steps"), i), 2)):
			if JS.t(JS.g(m, "main")):
				if JS.metodo(JS.g(m, "steps"), "slice", [i + 1]).any(func(s = null): return JS.prueba(JS.re("jefe_", ""), s[2]) and Campana.has_(s[2])):
					continue
			return i
	return JS.len(JS.g(m, "steps"))

static func done(m = null):
	return Campana.one("m_" + JS.s(JS.g(m, "id")))

static func text(m = null):
	var i = Missions.step(m)
	var s = JS.at(m.get("steps"), MWorld.clamp(i, 0, m.get("steps").size() - 1))
	return s[0] + (" (" + JS.s(Campana.count(JS.at(m.get("count"), 0))) + " de " + JS.s(JS.at(m.get("count"), 1)) + ")" if m.get("count") != null and JS.eq(i, 0) else "")

static func sync():
	Missions.state = {}
	for m in MDataMisiones.MISSIONS:
		state[m.get("id")] = Missions.step(m)

static func check():
	# tras cada bandera: anuncia novedades y paga lo cumplido
	if busy:
		return
	Missions.busy = true
	for m in MDataMisiones.MISSIONS:
		var i = Missions.step(m)
		var old = state.get(m.get("id"))
		if JS.eq(i, old) and not (JS.eq(i, m.get("steps").size()) and not Missions.done(m)):
			continue
		state[m.get("id")] = i
		if JS.eq(i, m.get("steps").size()) and not Missions.done(m):
			Campana.S.get("flags")["m_" + m.get("id")] = true
			Campana.dirty = true
			var got = JS.une_txt((m.get("reward") if m.get("reward") != null else []).map(func(r = null): return JS.at(Campana.give(r, (("mision_" + m.get("id")) + "_") + JS.at(JS.corta(r, ":"), 0)), 0)), ", ")
			if not m.get("main"):
				Sonido.play("mision")
				Interfaz.news("Encargo cumplido", m.get("title"), got)
		elif JS.ge(i, 0) and JS.lt(i, m.get("steps").size()) and old != null:
			Interfaz.news(("Historia" if m.get("main") else "Encargo nuevo") if JS.lt(old, 0) else "Historia" if m.get("main") else m.get("title"), m.get("title") if JS.lt(old, 0) else Missions.text(m), Missions.text(m) if JS.lt(old, 0) else "")
	Missions.busy = false

# Salas marcadas en el mapa: {sala: principal?}
static func goals():
	var g = {}
	for m in MDataMisiones.MISSIONS:
		var i = Missions.step(m)
		if JS.lt(i, 0) or JS.ge(i, m.get("steps").size()) or Missions.done(m):
			continue
		var r = JS.at(m.get("steps"), i)[1]
		if r:
			g[r] = not not (g.get(r) or m.get("main")) if g.get(r) or m.get("main") else false
	return g

