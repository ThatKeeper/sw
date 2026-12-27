class_name Html
extends RefCounted
## Lee marcas sencillas (las de pantallas.html y los textos con <b>, <i>, <small>...) y devuelve las piezas.

const SIGNOS := { "&lt;": "<", "&gt;": ">", "&quot;": "\"", "&#39;": "'", "&nbsp;": " ", "&amp;": "&" }

static func limpia(t: String) -> String:
	if t.contains("&"): for k in SIGNOS: t = t.replace(k, SIGNOS[k])
	return t

static func lee(t: String) -> Array:
	var raiz: Array = []
	var pila: Array = []
	var i := 0
	var n := t.length()
	while i < n:
		var a := t.find("<", i)
		if a < 0: a = n
		if a > i:
			var s := limpia(t.substr(i, a - i))
			if s.strip_edges() != "" or (s.contains(" ") and not s.contains("\n")): _pon(raiz, pila, El.new("#", s))
		if a >= n: break
		var b := _cierre(t, a)
		var m := t.substr(a + 1, b - a - 1).strip_edges()
		i = b + 1
		if m.begins_with("!"): continue
		if m.begins_with("/"):
			var q := m.substr(1).strip_edges().to_lower()
			for j in range(pila.size() - 1, -1, -1):
				if pila[j].tag == q:
					pila.resize(j)
					break
			continue
		var e := _pieza(m.trim_suffix("/"))
		_pon(raiz, pila, e)
		if not e.tag in El.SUELTAS and not m.ends_with("/"): pila.append(e)
	return raiz

static func _cierre(t: String, a: int) -> int:
	var q := ""
	for i in range(a, t.length()):
		var c := t[i]
		if q: if c == q: q = ""
		if q == "" and c == ">": return i
		if q == "" and (c == "\"" or c == "'"): q = c if i == a or t[i - 1] == "=" else ""
	return t.length()

static func _pon(raiz: Array, pila: Array, e: El) -> void:
	if pila.is_empty(): raiz.append(e)
	else:
		pila[-1].children_.append(e)
		e._padre = weakref(pila[-1])

static var _re: RegEx
static func _pieza(m: String) -> El:
	if _re == null: _re = RegEx.create_from_string("([\\w:-]+)(?:=(?:\"([^\"]*)\"|'([^']*)'|([^\\s]+)))?")
	var l := _re.search_all(m)
	var e := El.new(l[0].get_string(1).to_lower())
	for i in range(1, l.size()):
		var x := l[i]
		e.setAttribute(x.get_string(1), limpia(x.get_string(2) + x.get_string(3) + x.get_string(4)))
	return e
