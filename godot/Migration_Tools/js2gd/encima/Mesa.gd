## En la web cada ronda usa una copia del juego (Object.create); aquí la ficha es la misma y hay que dejarla como estaba
static var _limpias := {}
static func _estrena(id2 = null):
	var k = JS.k(id2)
	var J: Dictionary = MCampaignCantina.JUEGOS.get(k)
	if not _limpias.has(k): _limpias[k] = J.duplicate(true)
	var L: Dictionary = _limpias[k]
	for c in J.keys():
		if not L.has(c): J.erase(c)
		elif not J[c] is Callable: J[c] = L[c].duplicate(true) if L[c] is Array or L[c] is Dictionary else L[c]
	return J
