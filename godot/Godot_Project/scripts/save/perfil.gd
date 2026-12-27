class_name Perfil
extends RefCounted
## Lo que no pertenece a una partida: logros, mejores marcas y cuentas de toda la vida. Al juntar dos copias nunca se pierde nada.

const KEY := "seis-tumbas-perfil"
static var d = blank()
static var dirty := false

static func blank() -> Dictionary: return { v = 1, logros = {}, marcas = {}, cuentas = {} }
static func clean(o) -> Dictionary:
	var b := blank()
	if not o is Dictionary: return b
	for k in ["logros", "marcas", "cuentas"]:
		if o.get(k) is Dictionary: for i in o[k]: if JS.finito(o[k][i]): b[k][i] = o[k][i]
	return b
static func load():
	d = clean(JS.json_lee(Almacen.lee(KEY + Nube.tail)))
	if JS.t(Juego.best): d.marcas["oleadas"] = maxi(int(d.marcas.get("oleadas", 0)), int(Juego.best))
static func save():
	Almacen.guarda(KEY + Nube.tail, JS.json_txt(d))
	dirty = false
	Nube.touch(0)
## Las marcas de tiempo (t:...) mejoran bajando; las demás, subiendo
static func join(o):
	o = clean(o)
	for k in o.logros: d.logros[k] = minf(d.logros.get(k, INF), o.logros[k])
	for k in o.marcas:
		var a = d.marcas.get(k)
		var b = o.marcas[k]
		d.marcas[k] = b if a == null else min(a, b) if k.begins_with("t:") else max(a, b)
	for k in o.cuentas: d.cuentas[k] = max(d.cuentas.get(k, 0), o.cuentas[k])
static func mark(k, v) -> bool:
	var a = d.marcas.get(k)
	var mejor: bool = a == null or (v < a if k.begins_with("t:") else v > a)
	if mejor:
		d.marcas[k] = v
		save()
	return mejor
static func add(k, n = 1):
	d.cuentas[k] = d.cuentas.get(k, 0) + (1 if n == null else n)
	dirty = true
	return d.cuentas[k]
static func n(k):
	var a = d.marcas.get(k)
	return a if a != null else d.cuentas.get(k, 0)
