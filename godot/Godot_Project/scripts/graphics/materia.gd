class_name Materia
extends RefCounted
## MATERIALES. De qué está hecha cada casilla: decide cómo le da la luz (aspereza, brillo, relieve, pulido) y qué suelta cuando recibe un tiro.
## También guarda en una textura diminuta la rejilla de la sala, que los sombreadores usan para la oclusión, el sol y los reflejos.
# «Materia» en js/gfx/materia.js

# [aspereza, brillo, relieve, pulido del suelo]
static var FISICO
static var ESTILO
static var copy
static var version = 0
static var w = 0
static var h = 0
static var pools = []
static var tkey
static var tab
static var key
static var src
static var suelo:
	get:
		return _get_suelo()
static var hot:
	get:
		return _get_hot()


## Losetas que se dibujan aparte (tablas, grietas, sellos, pinchos…) dentro de la vista. La lista se rehace solo si cambia la cuadrícula
static var _suelta := []
static var _suelta_de = null


static func _arranca():
	FISICO = {
		tierra = [0.95, 0.04, 1.1, 0], piedra = [0.8, 0.14, 1.25, 0.03], madera = [0.72, 0.14, 1, 0.02], metal = [0.32, 0.7, 0.9, 0.16],
		loza = [0.2, 0.55, 0.7, 0.34], vidrio = [0.08, 0.9, 0.5, 0.4], hueso = [0.6, 0.22, 1, 0], ceniza = [0.98, 0.02, 0.9, 0],
	 }
	ESTILO = { tierra = "tierra", veta = "piedra", ceniza = "ceniza", hierro = "metal", azulejo = "loza", sillar = "piedra", tablas = "madera" }
	copy = JS.u8(0)


static func _get_suelo():
	var _t = ESTILO.get(Decor.biome.get("style") if Decor.biome != null else "tierra")
	return _t if _t else "piedra"

static func _get_hot():
	return not not Decor.biome != null and Decor.biome.get("style") == "hierro"

static func of(t = null):
	return "madera" if t == MWorld.CRATE or t == MWorld.PLANKS else "metal" if t == MWorld.GATE else ("metal" if suelo == "metal" else "madera") if t == MWorld.PLAT else "hueso" if t == MWorld.SEAL else ("metal" if suelo == "metal" else "piedra") if t == MWorld.CRACK else "especial" if t == MWorld.GHOST or t == MWorld.OOZE else suelo


# Tabla para los sombreadores: once casillas por cuatro números
static func table():
	var k = suelo
	if tkey == k:
		return tab
	Materia.tkey = k
	Materia.tab = JS.f32(44)
	var o = tab
	for t in 11:
		var _t2
		if t == MWorld.AIR:
			_t2 = FISICO.get(k).slice(0, 3) + [0]
		else:
			var _t = FISICO.get(Materia.of(t))
			_t2 = _t if _t != null else FISICO.get("vidrio")
		var m = _t2
		JS.metodo(o, "set", [m, t * 4])
	return o


# Compara la rejilla con la del fotograma anterior: casi siempre es igual y no hay nada que rehacer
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


# Datos de la textura: r tipo, g macizo, b líquido, a plataforma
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


# Láminas de agua: tramos seguidos de superficie, para reflejos, cáusticas, luz y salpicaduras
static func scan():
	Materia.pools = []
	var L = pools
	var r = 0
	while r < MWorld.MH:
		var c = 0
		while c < MWorld.MW:
			if JS.at(Mundo.grid, r * MWorld.MW + c) != MWorld.OOZE or r and JS.at(Mundo.grid, (r - 1) * MWorld.MW + c) == MWorld.OOZE:
				c += 1
				continue
			var c0 = c
			while c < MWorld.MW and JS.at(Mundo.grid, r * MWorld.MW + c) == MWorld.OOZE and not (r and JS.at(Mundo.grid, (r - 1) * MWorld.MW + c) == MWorld.OOZE):
				c += 1
			var b = r
			while b + 1 < MWorld.MH and JS.at(Mundo.grid, (b + 1) * MWorld.MW + c0) == MWorld.OOZE:
				b += 1
			L.append({ x0 = c0 * MArtScenery.Q, x1 = c * MArtScenery.Q, y = r * MArtScenery.Q + 5, y1 = (b + 1) * MArtScenery.Q })
			c += 1
		r += 1

static func sueltas(x0: int, y0: int, x1: int, y1: int) -> Array:
	if _suelta_de == null or _suelta_de != Mundo.grid:
		_suelta_de = Mundo.grid.duplicate()
		_suelta = []
		var g: PackedByteArray = Mundo.grid
		for i in g.size(): if g[i] >= MWorld.PLANKS: _suelta.append([i % MWorld.MW, i / MWorld.MW, g[i]])
	return _suelta.filter(func(q): return q[0] >= x0 and q[0] <= x1 and q[1] >= y0 and q[1] <= y1)
