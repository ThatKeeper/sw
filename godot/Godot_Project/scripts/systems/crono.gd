class_name Crono
extends RefCounted
# «Crono» en js/campaign/logros.js

static var mode = 0
static var note = null
static var text:
	get:
		return _get_text()
static var cut:
	get:
		return _get_cut()
static var ahead:
	get:
		return _get_ahead()


static func _arranca():
	pass


static func _get_text():
	return Trial.time(Campana.S.get("time"), true) if mode and Juego.camp and Campana.S != null and not Trial.on != null else ""

static func _get_cut():
	var q = note
	if mode < 2 or not q != null or Trial.on != null or Juego.time - q.get("at", NAN) > 9 or Juego.time < q.get("at", NAN):
		return ""
	var n = JS.at(JS.corta(MEnemies.KINDS.get(JS.k(q.get("k"))).get("name"), ","), 0)
	return n if q.get("d") == null else n + "  " + ("−" if q.get("d", NAN) < 0 else "+") + Trial.time(abs(q.get("d", NAN)))

static func _get_ahead():
	return not not note != null and note.get("d", NAN) < 0

# Los parciales se apuntan siempre; solo valen como marca los de una partida empezada desde el principio
static func split(k = null):
	var S = Campana.S
	var _t = S.get("cortes")
	if not _t != null:
		S.cortes = {}
		_t = S.get("cortes")
	var L = _t
	if L.get(JS.k(k)) or Trial.on != null:
		return
	L[JS.k(k)] = floori(JS.num(S.get("time")) * 100 + 0.5) / 100.0
	if S.get("atajo") or S.get("vuelta"):
		Crono.note = { k = k, t = S.get("time"), d = null, at = Juego.time }
		return note
	var key = "t:corte:" + JS.s(k)
	var was = Perfil.n(key)
	Crono.note = { k = k, t = S.get("time"), d = JS.num(S.get("time")) - was if was else null, at = Juego.time }
	Perfil.mark(key, S.get("time"))

