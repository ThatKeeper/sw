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

## Losetas que se dibujan aparte (tablas, grietas, sellos, pinchos…) dentro de la vista. La lista se rehace solo si cambia la cuadrícula
static var _suelta := []
static var _suelta_de = null
static func sueltas(x0: int, y0: int, x1: int, y1: int) -> Array:
	if _suelta_de == null or _suelta_de != Mundo.grid:
		_suelta_de = Mundo.grid.duplicate()
		_suelta = []
		var g: PackedByteArray = Mundo.grid
		for i in g.size(): if g[i] >= MWorld.PLANKS: _suelta.append([i % MWorld.MW, i / MWorld.MW, g[i]])
	return _suelta.filter(func(q): return q[0] >= x0 and q[0] <= x1 and q[1] >= y0 and q[1] <= y1)
