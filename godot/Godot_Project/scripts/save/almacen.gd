class_name Almacen
extends RefCounted
## Guarda en user://. Cada dato va en su archivo con versión y suma de comprobación; se escribe aparte y se cambia de golpe,
## y las partidas conservan varias copias anteriores: si la última está rota, se recupera la más reciente que sirva.

const FORMATO := 2
const COPIAS := 5
static var dir := "user://"
static var _mem := {}
static var recuperado: Array = [] ## lo que hubo que sacar de una copia, para avisar
static var falla := ""

static func _ruta(k: String) -> String: return dir + "datos/" + k.validate_filename() + ".json"
static func _partida(k: String) -> bool: return k.contains("partida") or k.contains("perfil")

static func lee(k):
	k = str(k)
	if _mem.has(k): return _mem[k]
	var r := _ruta(k)
	var v = _abre(r)
	if v == null and _partida(k):
		for i in COPIAS:
			v = _abre(r + ".%d" % (i + 1))
			if v != null:
				if FileAccess.file_exists(r): recuperado.append(k)
				break
	_mem[k] = v
	return v

static func _abre(r: String):
	if not FileAccess.file_exists(r): return null
	var t := FileAccess.get_file_as_string(r)
	var a := t.find("\n")
	if a < 0: return null
	var cab = JSON.parse_string(t.left(a))
	if not cab is Dictionary or not cab.has("formato"): return null
	var datos := t.substr(a + 1)
	if cab.get("suma") != datos.md5_text(): return null
	if int(cab.formato) > FORMATO: return null # de una versión posterior del juego: no se toca
	return migra(int(cab.formato), datos)

## Pone al día datos escritos por versiones anteriores del formato, de una en una. El contenido de la partida se pone al día aparte, en Campana.read
static func migra(v: int, datos: String) -> String:
	while v < FORMATO:
		match v:
			1: datos = Marshalls.base64_to_utf8(datos) # la primera versión guardaba el texto en base 64
		v += 1
	return datos

## Copias que se pueden recuperar, de la más nueva a la más vieja
static func copias(k) -> Array:
	var r := _ruta(str(k))
	var l := []
	for i in COPIAS:
		var q := r + ".%d" % (i + 1)
		var v = _abre(q)
		if v != null and v != lee(k): l.append({ i = i + 1, fecha = _fecha(q), datos = v })
	return l
static func _fecha(q: String) -> float:
	var cab = JSON.parse_string(FileAccess.get_file_as_string(q).get_slice("\n", 0))
	return Time.get_unix_time_from_datetime_string(cab.fecha) if cab is Dictionary and cab.get("fecha") is String else float(FileAccess.get_modified_time(q))
static func restaura(k, i: int) -> bool:
	k = str(k)
	var r := _ruta(k)
	var v = _abre(r + ".%d" % i)
	if v == null: return false
	if _abre(r) != null: _rueda(r) # lo de ahora pasa a ser una copia más
	_mem.erase(k)
	guarda(k, v)
	return lee(k) == v

static func guarda(k, v):
	k = str(k)
	v = JS.s(v)
	if _mem.get(k) == v and falla == "": return
	_mem[k] = v
	var r := _ruta(k)
	DirAccess.make_dir_recursive_absolute(r.get_base_dir())
	var f := FileAccess.open(r + ".nuevo", FileAccess.WRITE)
	if f == null:
		_falla("No se pudo escribir (%s)" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify({ formato = FORMATO, suma = v.md5_text(), fecha = Time.get_datetime_string_from_system(true), juego = ProjectSettings.get_setting("application/config/version", "") }) + "\n" + v)
	f.close()
	if _abre(r + ".nuevo") == null: # disco lleno o escritura a medias: lo anterior se queda como estaba
		_falla("La copia nueva no se lee bien")
		return
	falla = ""
	if _partida(k) and _abre(r) != null and _toca_copia(r): _rueda(r)
	elif FileAccess.file_exists(r) and _abre(r) == null: DirAccess.rename_absolute(r, r + ".ilegible") # dañada o de otra versión: se aparta, no se pisa
	DirAccess.rename_absolute(r + ".nuevo", r)

static func _falla(q: String) -> void:
	push_warning(q)
	if falla == "" and Principal.yo and Principal.yo._en_marcha: Interfaz.say("No se ha podido guardar. Mira si queda sitio en el disco")
	falla = q

## Una copia cada pocos minutos: si no, cinco guardados seguidos las gastarían todas
static func _toca_copia(r: String) -> bool:
	return not FileAccess.file_exists(r + ".1") or Time.get_unix_time_from_system() - _fecha(r + ".1") > 240
static func _rueda(r: String):
	for i in range(COPIAS - 1, 0, -1):
		if FileAccess.file_exists(r + ".%d" % i): DirAccess.rename_absolute(r + ".%d" % i, r + ".%d" % (i + 1))
	DirAccess.copy_absolute(r, r + ".1")

static func borra(k):
	k = str(k)
	_mem[k] = null
	var r := _ruta(k)
	if FileAccess.file_exists(r): DirAccess.rename_absolute(r, r + ".borrada") # se puede deshacer a mano
	if _partida(k): for i in COPIAS: if FileAccess.file_exists(r + ".%d" % (i + 1)): DirAccess.remove_absolute(r + ".%d" % (i + 1))
