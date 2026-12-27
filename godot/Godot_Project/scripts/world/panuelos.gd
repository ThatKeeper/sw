class_name Panuelos
extends RefCounted
# «Panuelos» en js/campaign/guinos.js

static var tones:
	get:
		return _get_tones()


static func _arranca():
	pass


static func _get_tones():
	var _t = Campana.S if Juego.camp else Juego.camp
	var _t2 = Campana.S.get("panuelo") if JS.t(_t) else _t
	var _t3 = Panuelos.has_(Campana.S.get("panuelo")) if _t2 else _t2
	var q = JS.busca(MCampaignGuinos.PANUELOS, func(p = null): return p[0] == Campana.S.get("panuelo")) if _t3 else _t3
	return JS.g(q, 2) if JS.t(q) else JS.at(MCampaignGuinos.PANUELOS, 0)[2]

static func has_(id = null):
	return id == "rojo" or not not (Campana.S != null and Campana.S.get("flags").get("panuelo:" + id))

