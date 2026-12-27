static var _borde: El
static func contact(g = null):
	# sombra blanda donde la pared toca la roca: despega los planos. Es siempre la misma tira, así que se pinta una vez y se copia
	var Q := int(MArtScenery.Q)
	if _borde == null:
		var _d = MArtPixel.mkCanvas(Q, 12)
		_borde = _d[0]
		for i in Q: for j in 12:
			if (12 - j) * 1.1 > MArtScenery.BAYER[(j & 3) * 4 + (i & 3)]: MArtPixel.R(_d[1], i, j, 1, 1, "#07050699")
	for y in int(MWorld.MH): for x in int(MWorld.MW):
		if not MWorld.SOLID[Mundo.at(x, y)] and MWorld.SOLID[Mundo.at(x, y - 1)]: g.drawImage(_borde, x * Q, y * Q)

## Los letreros de las salas van horneados en el decorado: al cambiar de idioma se vuelve a hornear
static func cambia_letra() -> void:
	cache.clear()
	if Juego.camp and Campana.room != null and biome != null: Decor.room(Campana.room)
