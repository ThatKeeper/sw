class_name Recursos
extends RefCounted
## Dibujos ya hechos: hojas con recortes, y fondos. Si falta alguno, el juego lo pinta con el mismo código con el que se exportó.

static var off := false
static var deck = null
static var sheets := {} ## nombre -> El con el dibujo entero
static var idx := {}
static var used := 0

static func load():
	idx = JSON.parse_string(FileAccess.get_file_as_string("res://assets/indice.json"))
static func _hoja(k: String, src: String) -> El:
	if sheets.has(k): return sheets[k]
	var t = ResourceLoader.load("res://assets/" + src)
	var e: El = null
	if t:
		var i: Image = t.get_image()
		if i.is_compressed(): i.decompress()
		i.convert(Image.FORMAT_RGBA8)
		e = El.new("canvas")
		e.width = i.get_width()
		e.height = i.get_height()
		e.getContext("2d").directo().blit_rect(i, Rect2i(Vector2i.ZERO, i.get_size()), Vector2i.ZERO)
	sheets[k] = e
	return e
## El cuadro con su origen, o nada
static func frame(key):
	if off: return null
	var q = idx.cuadros.get(key)
	if q == null: return null
	var h := _hoja(q[0], idx.hojas[q[0]])
	if h == null: return null
	var c := El.new("canvas")
	c.width = int(q[7])
	c.height = int(q[8])
	c.ox = int(q[9])
	c.oy = int(q[10])
	if q[3]: c.getContext("2d").directo().blit_rect(h.getContext("2d").directo(), Rect2i(q[1], q[2], q[3], q[4]), Vector2i(q[5], q[6]))
	used += 1
	return c
static func back(key):
	if off or not idx.fondos.has(key): return null
	return _hoja("fondo:" + key, idx.fondos[key])
static func hush(): Sonido.hush()
