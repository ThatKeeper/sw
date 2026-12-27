class_name Chron
extends RefCounted
## LA CRÓNICA. Une lo que pasa en la partida con lo que cuentan el cuaderno, los expedientes, los encargos y el mapa.
## No hay una segunda copia de nada: todo se deduce de las banderas. Solo se guarda cuándo se supo cada cosa (S.log), qué se ha leído (S.read) y el encargo que se sigue (S.track).
# «Chron» en js/campaign/cronica.js

static var STATES
static var track:
	get:
		return _get_track()


static func _arranca():
	STATES = ["Desconocido", "Descubierto", "Investigado en parte", "Completo"]


static func _get_track():
	if Campana.one("prologo"):
		return Chron.mission("prologo")
	var _t = Chron.mission(Campana.S.get("track"))
	return _t if _t != null else JS.at(MDataMisiones.MISSIONS, 0)

static func one(t = null):
	var S = Campana.S
	var k = JS.trozo(t, 1)
	return not not JS.g(S.get("seen"), k) if JS.g(t, 0) == "@" else S.get("heard").get(k) != null if JS.g(t, 0) == "~" else S.get("docs").has(k) if JS.g(t, 0) == "%" else Campana.one(t)

static func has_(q = null):
	return not JS.t(q) or JS.metodo(q, "split", ["|"]).any(func(a = null): return JS.corta(a, "&").all(func(b = null): return not Chron.one(JS.trozo(b, 1)) if JS.g(b, 0) == "!" else Chron.one(b)))

# Se llama al guardar: apunta lo nuevo y lo anuncia una sola vez
static func sync():
	var S = Campana.S
	var quiet = not S.get("log") != null
	var _t = S.get("log")
	if not _t != null:
		S["log"] = {}
		_t = S.get("log")
	var L = _t
	var _t2 = S.get("read")
	if not _t2 != null:
		S.read = {}
		_t2 = S.get("read")
	var R0 = _t2
	var t = floori(JS.num(S.get("time")) + 0.5)
	var fresh = []
	var _f_add = func(k = null, kind = null, name = null):
		if L.get(k) != null:
			return
		L[k] = t
		if quiet:
			JS.put(R0, k, Chron.depth(k))
		else:
			fresh.append([kind, name, k])
	var add = _f_add
	for k2 in MDataArchivo.APUNTES:
		if Chron.has_(JS.at(MDataArchivo.APUNTES.get(k2), 2)):
			add.call("d:" + k2, "diario", JS.at(MDataArchivo.APUNTES.get(k2), 1))
	for k3 in MDataArchivo.FICHAS:
		if Chron.has_(JS.at(MDataArchivo.FICHAS.get(k3), 3)):
			add.call("f:" + k3, "papeles", JS.at(MDataArchivo.FICHAS.get(k3), 1))
	for m in MDataMisiones.MISSIONS:
		if JS.ge(Missions.step(m), 0):
			add.call("m:" + m.get("id"), "misiones", m.get("title"))
	if not MDataMisiones.MISSIONS.any(func(m2 = null): return JS.eq(m2.get("id"), S.get("track"))):
		S.track = "historia"
	if not JS.eq(S.get("track"), "historia") and Missions.done(JS.busca(MDataMisiones.MISSIONS, func(m3 = null): return JS.eq(m3.get("id"), S.get("track")))):
		S.track = "historia"
	Acts.note(S.get("flags"))
	if fresh.size():
		Interfaz.jot(fresh)

static func depth(k = null):
	var _d = JS.corta(k, ":")
	var c = JS.at(_d, 0)
	var id = JS.at(_d, 1)
	return Chron.notes(id).filter(func(n = null): return JS.at(n, 2)).size() if c == "f" else 1

static func notes(id = null):
	return JS.metodo(JS.at(MDataArchivo.FICHAS.get(JS.k(id)), 4), "map", [func(n = null): return [n[0], n[1], Chron.has_(n[0])]])

static func isNew(k = null):
	return Campana.S.get("log").get(k) != null and (JS.g(Campana.S.get("read"), k) if JS.g(Campana.S.get("read"), k) else 0) < Chron.depth(k)

static func seen(k = null):
	if Campana.S.get("log").get(k) != null:
		JS.put(Campana.S.get("read"), k, Chron.depth(k))

static func count(tab = null):
	var p = { diario = "d:", papeles = "f:", misiones = "m:" }.get(JS.k(tab))
	if not p:
		return 0
	var n = 0
	for k in JS.claves(Campana.S.get("log")):
		if k.begins_with(p) and (p != "f:" or MDataArchivo.FICHAS.get(JS.trozo(k, 2)) != null) and (p != "d:" or MDataArchivo.APUNTES.get(JS.trozo(k, 2)) != null) and Chron.isNew(k):
			n += 1
	return n

# Estado de una ficha: 0 desconocida, 1 descubierta, 2 investigada en parte, 3 completa
static func state(id = null):
	if Campana.S.get("log").get("f:" + JS.s(id)) == null:
		return 0
	var n = Chron.notes(id)
	var k = n.filter(func(q = null): return JS.at(q, 2)).size()
	return 3 if k == n.size() else 2 if k > 1 else 1

# Cuándo: sin sol ni relojes, se cuenta desde la tumba
static func when_(k = null):
	var t = Campana.S.get("log").get(k, 0)
	var h = floori(t / 3600.0)
	var m = floori(t / 60.0) % 60
	return "Recién salido de la tumba" if t < 60 else "A " + (JS.s(h) + " h " if h else "") + JS.s(m) + " min de la tumba"

static func mission(id = null):
	return JS.busca(MDataMisiones.MISSIONS, func(m = null): return JS.eq(m.get("id"), id))

static func status(m = null):
	var i = Missions.step(m)
	return "oculto" if JS.lt(i, 0) else "cumplido" if Missions.done(m) else "abierto"

# Una relación lleva a otra página: 'nela' es una ficha, 'm:pozo' un encargo
static func link(id = null):
	var _t = id.begins_with("m:")
	var m = Chron.mission(JS.trozo(id, 2)) if _t else _t
	if JS.t(m):
		return null if JS.lt(Missions.step(m), 0) else ["misiones", JS.g(m, "id"), JS.g(m, "title"), "encargo"]
	return ["papeles", id, JS.at(MDataArchivo.FICHAS.get(id), 1), JS.at(MDataArchivo.CLASES.get(JS.k(JS.at(MDataArchivo.FICHAS.get(id), 0))), 1)] if MDataArchivo.FICHAS.get(id) != null and Chron.state(id) else null

