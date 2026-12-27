static var _bordes := {} ## sala -> salidas con su hueco ya medido
static func outside(r = null, c = null, row = null):
	# qué hay más allá del borde
	if r == null: return MWorld.ROCK if c < 0 or c >= MWorld.MW else MWorld.AIR if row < 0 else MWorld.ROCK
	var L = _bordes.get(r.id)
	if L == null or not is_same(L[0], r):
		L = [r, exits(r).map(func(e): return [e.side, gap(r, e), e.n]), sky(r)]
		_bordes[r.id] = L
	for e in L[1]:
		var g: Dictionary = e[1]
		match e[0]:
			"L", "R":
				if (c < 0 if e[0] == "L" else c >= MWorld.MW) and (row >= g.a and row <= g.b or g.get("open") and row < 0 and e[2] == 0): return MWorld.AIR
			"U", "D":
				if (row < 0 if e[0] == "U" else row >= MWorld.MH) and c >= g.a and c <= g.b: return MWorld.AIR
	# A cielo abierto, lo que toca el borde superior (acantilados, verjas) sigue hacia arriba: no se salta por encima
	return MWorld.AIR if row < 0 and c >= 0 and c < MWorld.MW and L[2] and not MWorld.SOLID[Mundo.grid[int(c)]] else MWorld.ROCK
