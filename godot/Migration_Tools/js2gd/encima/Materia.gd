static func sync():
	var k: String = JS.s(Pintor.skyKey) + "|" + (Decor.biome.get("theme") if Decor.biome != null else "")
	if w == MWorld.MW and key == k and JS.eq(src, Scenery.canvas) and copy == Mundo.grid:
		return false
	Materia.copy = Mundo.grid.duplicate()
	Materia.w = MWorld.MW
	Materia.h = MWorld.MH
	Materia.key = k
	Materia.src = Scenery.canvas
	Materia.version += 1
	Materia.scan()
	return true
static func texels():
	var g = Mundo.grid
	var n: int = MWorld.MW * MWorld.MH
	var o := PackedByteArray()
	o.resize(n * 4)
	for i in n:
		var t: int = g[i]
		o[i * 4] = t
		o[i * 4 + 1] = 255 if MWorld.SOLID[t] and t != MWorld.GATE else 0
		o[i * 4 + 2] = 255 if t == MWorld.OOZE else 0
		o[i * 4 + 3] = 255 if t == MWorld.PLAT else 0
	return o
