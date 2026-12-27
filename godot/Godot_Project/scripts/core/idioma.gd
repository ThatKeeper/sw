class_name Idioma
extends RefCounted
## Español o inglés. El texto en español es la clave (localization/textos.csv): lo que no tenga traducción se queda como está.
## La traducción se hace al medir y al pintar, nunca en los datos, así que se puede cambiar de idioma a mitad de partida.
## Una clave con «{}» vale para cualquier cosa que ocupe el hueco: «Quedan {} balas».

const CSV_EN := "res://localization/textos.en.translation"
const SEP := { ". ": ". ", " · ": " · ", ": ": ": ", ", y ": ", and ", ", ": ", ", " y ": " and " }
static var ingles := false
static var _dic := {} ## clave -> texto
static var _may := {} ## CLAVE -> TEXTO, para lo que el juego escribe en mayúsculas
static var _min := {} ## clave en minúsculas -> texto en minúsculas: «Lugares» dentro de «Apuntado en lugares»
static var _plantillas := [] ## [principio, final, RegEx, traducción]
static var _visto := {} ## lo ya buscado
static var _hay_letra := RegEx.create_from_string("\\p{L}{2}")
static var apunta = null ## Dictionary: si está puesto, se anota lo que no se encuentra (tests/idiomas.gd)

static func es() -> bool: return not ingles

static func _carga() -> void:
	if _dic: return
	var tr: Translation = load(CSV_EN)
	if tr == null: return
	for k in tr.get_message_list():
		var v := String(tr.get_message(k))
		var c := String(k)
		if v == "": continue
		if not c.contains("{}"):
			_dic[c] = v
			_may[c.to_upper()] = v.to_upper()
			if c[0] != c[0].to_lower(): _min.get_or_add(c[0].to_lower() + c.substr(1), v[0].to_lower() + v.substr(1))
			continue
		var p := c.split("{}")
		var r := "^"
		for i in p.size(): r += ("(.*?)" if i > 0 and i < p.size() - 1 else "(.*)" if i > 0 else "") + _llano(p[i])
		_plantillas.append([p[0], p[-1], RegEx.create_from_string("(?s)" + r + "$"), v, c.length() - 2 * p.size()])
	# Primero la que más texto fijo tiene: es la que mejor describe la frase
	_plantillas.sort_custom(func(a, b): return a[4] > b[4])
static func _llano(t: String) -> String:
	var r := ""
	for c in t: r += "\\" + c if c in "\\^$.|?*+()[]{}/" else c
	return r

static func t(x: String) -> String:
	if not ingles or x == "": return x
	var r = _visto.get(x)
	if r != null: return r
	if _hay_letra.search(x) == null: return x
	if _visto.size() > 4000: _visto.clear()
	var a := x.strip_edges()
	var i := x.find(a[0]) if a else 0
	var b = _busca(a, 0)
	if b == null and apunta != null: apunta[a] = true
	r = x if b == null else x.substr(0, i) + b + x.substr(i + a.length())
	_visto[x] = r
	return r

static func _busca(x: String, hondo: int):
	if _dic.has(x): return _dic[x]
	if x.contains("  ") or x.contains("\n") or x.contains("\t"):
		x = " ".join(x.replace("\n", " ").replace("\t", " ").split(" ", false))
		if _dic.has(x): return _dic[x]
	if _may.has(x): return _may[x]
	if _min.has(x): return _min[x]
	if _hay_letra.search(x) == null: return x
	if hondo > 16: return null
	for p in _plantillas:
		if not x.begins_with(p[0]) or not x.ends_with(p[1]): continue
		var m: RegExMatch = p[2].search(x)
		if m == null: continue
		var s: PackedStringArray = p[3].split("{}")
		var r := s[0]
		var vale := true
		for i in range(1, s.size()):
			var h = _hueco(m.get_string(i), hondo)
			# Una plantilla corta («{} de {}») encaja con casi todo: solo vale si se entiende lo que lleva dentro
			if h == null and p[4] < 9: vale = false
			if h == null and apunta != null and vale: apunta["{} " + m.get_string(i) + "   <-   " + x] = true
			r += (m.get_string(i) if h == null else h) + s[i]
		if vale: return r
	# Frases sueltas pegadas una detrás de otra
	for sep in SEP:
		var i := x.find(sep)
		while i > 0:
			var fin := i + (1 if sep == ". " else 0)
			var a = _busca_simple(x.substr(0, fin))
			if a == null and sep == ". ": a = _busca_simple(x.substr(0, i)); if a != null: a += "."
			if a != null:
				var b = _busca(x.substr(i + sep.length()), hondo + 1)
				if b != null: return a + SEP[sep].substr(fin - i) + b
			i = x.find(sep, i + 1)
	return null
static func _busca_simple(x: String):
	if _dic.has(x): return _dic[x]
	if _may.has(x): return _may[x]
	if _min.has(x): return _min[x]
	return x if _hay_letra.search(x) == null else null
static func _hueco(x: String, hondo: int): # null: no se conoce
	var a := x.strip_edges()
	if a == "": return x
	var b = _busca(a, hondo + 1)
	return null if b == null else x.replace(a, b)

static func pon(l: String) -> void:
	TranslationServer.set_locale(l)
	var i := not l.begins_with("es")
	if i: _carga()
	if i == ingles: return
	ingles = i
	_visto.clear()
	if Dom.body == null: return
	# Todo lo que tiene letra se vuelve a medir y a pintar
	Dom.rehaz()
	if not Dom.body.classList.contains("ready"): return
	Poster.cache.clear()
	MUi.rotulos()
	Teclas.paint()
	for c in Dom.querySelectorAll("canvas[data-txt]"):
		if not c.has_meta("rotulo"): continue
		c.dataset.txt = ""
		Interfaz.paint.callv(c.get_meta("rotulo"))
	Decor.cambia_letra()
