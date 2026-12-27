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

## Pone al día datos escritos por versiones anteriores del formato
static func migra(v: int, datos: String) -> String:
	if v < 2: datos = Marshalls.base64_to_utf8(datos) if datos.is_valid_identifier() == false and not datos.begins_with("{") and not datos.begins_with("[") and Marshalls.base64_to_utf8(datos) != "" else datos
	return datos

static func guarda(k, v):
	k = str(k)
	v = JS.s(v)
	if _mem.get(k) == v: return
	_mem[k] = v
	var r := _ruta(k)
	DirAccess.make_dir_recursive_absolute(r.get_base_dir())
	var f := FileAccess.open(r + ".nuevo", FileAccess.WRITE)
	if f == null:
		falla = "No se pudo escribir (%s)" % error_string(FileAccess.get_open_error())
		push_warning(falla)
		return
	f.store_string(JSON.stringify({ formato = FORMATO, suma = v.md5_text(), fecha = Time.get_datetime_string_from_system(true), juego = ProjectSettings.get_setting("application/config/version", "") }) + "\n" + v)
	f.close()
	if _abre(r + ".nuevo") == null: # disco lleno o escritura a medias: lo anterior se queda como estaba
		falla = "La copia nueva no se lee bien"
		push_warning(falla)
		return
	falla = ""
	if _partida(k) and _abre(r) != null and _toca_copia(r): _rueda(r)
	DirAccess.rename_absolute(r + ".nuevo", r)

## Una copia cada pocos minutos: si no, cinco guardados seguidos las gastarían todas
static func _toca_copia(r: String) -> bool:
	return not FileAccess.file_exists(r + ".1") or Time.get_unix_time_from_system() - FileAccess.get_modified_time(r + ".1") > 240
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
