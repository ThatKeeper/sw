class_name JS
extends RefCounted
## Las reglas de JavaScript de las que dependía el juego original (redondeos, comparaciones, listas, textos, relojes).
## El código traducido solo pasa por aquí cuando Godot se comporta de otra manera; lo demás es GDScript directo.

const REN := {"get": "dame", "set": "pon", "call": "llama", "new": "nuevo", "free": "libre_", "match": "match_", "connect": "conecta", "script": "guion", "is_class": "is_class_", "class": "clase", "in": "in_", "is": "is_", "as": "as_", "if": "if_", "for": "for_", "self": "self_", "pass": "pass_", "func": "func_", "signal": "senal", "var": "var_", "null": "null_", "true": "true_", "PI": "PI_", "TAU": "TAU_", "notification": "aviso_", "reference": "ref_", "has": "has_", "max": "max_", "min": "min_", "floor": "suelo_", "round": "round_", "print": "print_", "str": "str_", "range": "range_", "len": "len_", "extends": "extends_", "super": "super_", "return": "return_", "to_string": "to_string_", "tr": "tr_", "static": "static_", "reload": "reload_", "source_code": "source_code_", "const": "const_", "when": "when_", "trait": "trait_", "assert": "assert_", "void": "void_", "yield": "yield_", "await": "await_", "hash": "hash_", "seed": "seed_", "sign": "sign_", "break": "break_"}
const ANCHO := 4294967296

static var glob = Dom
static var _azar := RandomNumberGenerator.new()
static var _semilla := -1 ## con semilla (pruebas) el azar se repite

# ---- Lectura y escritura sin tipo conocido ----
static func g(o, k):
	match typeof(o):
		TYPE_NIL: return null
		TYPE_DICTIONARY:
			if o.has(k): return o[k]
			if (k is String or k is StringName): return null
			return o.get(JS.k(k))
		TYPE_ARRAY, TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY:
			if k is int: return o[k] if k >= 0 and k < o.size() else null
			if k is float: return o[int(k)] if k >= 0 and k < o.size() and k == floorf(k) else null
			if (k is String or k is StringName):
				if k == "length": return o.size()
				if k.is_valid_int(): return g(o, int(k))
			return null
		TYPE_STRING, TYPE_STRING_NAME:
			if k is int or k is float: return String(o)[int(k)] if k >= 0 and k < o.length() else null
			if (k is String or k is StringName):
				if k == "length": return o.length()
				if k.is_valid_int(): return g(o, int(k))
			return null
		TYPE_OBJECT:
			var n = REN.get(k, k)
			return o.get(n if (n is String or n is StringName) else s(n))
	return null

static func put(o, k, v):
	match typeof(o):
		TYPE_DICTIONARY: o[k if (k is String or k is StringName) else JS.k(k)] = v
		TYPE_ARRAY, TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY:
			if (k is String or k is StringName):
				if k == "length": o.resize(int(v)); return
				k = int(k)
			k = int(k)
			if k < 0: return
			if k >= o.size(): o.resize(k + 1)
			o[k] = v
		TYPE_OBJECT:
			o.set(REN.get(k, k), v)
		TYPE_NIL: push_error("Se escribe «%s» en nada" % str(k))

## Elemento de una lista, o nulo si no existe
static func at(a, i):
	if a is Array:
		if i is int:
			return a[i] if i >= 0 and i < a.size() else null
		if i is float:
			return a[int(i)] if i >= 0.0 and i < a.size() and i == floorf(i) else null
	return g(a, i)

static func en(a, i):
	i = int(i)
	if i < 0: i += a.size()
	return a[i] if i >= 0 and i < a.size() else null

static func len(o):
	match typeof(o):
		TYPE_NIL: return 0
		TYPE_STRING, TYPE_STRING_NAME: return o.length()
		TYPE_ARRAY, TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY: return o.size()
		TYPE_DICTIONARY: return o.get("length")
		TYPE_CALLABLE: return o.get_argument_count()
		TYPE_OBJECT: return o.get("length")
	return null

# ---- Conversión ----
static func s(v) -> String:
	match typeof(v):
		TYPE_STRING: return v
		TYPE_STRING_NAME: return String(v)
		TYPE_INT: return str(v)
		TYPE_FLOAT:
			if v == floorf(v) and absf(v) < 1e18: return str(int(v))
			if is_nan(v): return "NaN"
			if is_inf(v): return "Infinity" if v > 0 else "-Infinity"
			return _corto(v)
		TYPE_BOOL: return "true" if v else "false"
		TYPE_NIL: return "undefined"
		TYPE_ARRAY:
			var t := PackedStringArray()
			for x in v: t.append("" if x == null else s(x))
			return ",".join(t)
		TYPE_DICTIONARY: return "[object Object]"
	return str(v)

static func _corto(v: float) -> String:
	for n in [6, 9, 12, 15, 17]:
		var t := String.num(v, n)
		if t.to_float() == v: return t
	return str(v)

## Clave de tabla: en JS todas son texto
static func k(v) -> String:
	return str(v) if (v is String or v is StringName) else ("null" if v == null else s(v))

## Clave numérica de un Map: 1 y 1.0 son la misma
static func ki(v):
	return int(v) if v is float and v == floorf(v) and absf(v) < 1e15 else v

static func num(v):
	match typeof(v):
		TYPE_INT, TYPE_FLOAT: return v
		TYPE_BOOL: return 1 if v else 0
		TYPE_NIL: return NAN
		TYPE_STRING, TYPE_STRING_NAME:
			var t: String = v.strip_edges()
			if t == "": return 0
			if t.is_valid_int(): return t.to_int()
			if t.is_valid_float(): return t.to_float()
			if t.begins_with("0x") and t.is_valid_hex_number(true): return t.hex_to_int()
			return NAN
		TYPE_OBJECT:
			if v.has_method("getTime"): return v.getTime()
	return NAN

## v | 0 con valores que pueden faltar
static func ent(v) -> int:
	if v is int: return v
	if v is float: return 0 if is_nan(v) or is_inf(v) else int(v)
	return ent(num(v))

static func t(v) -> bool:
	match typeof(v):
		TYPE_NIL: return false
		TYPE_BOOL: return v
		TYPE_INT: return v != 0
		TYPE_FLOAT: return v != 0.0 and not is_nan(v)
		TYPE_STRING, TYPE_STRING_NAME: return v != ""
	return true

static func mas(a, b):
	var x := typeof(a)
	var y := typeof(b)
	if x == TYPE_STRING_NAME: x = TYPE_STRING
	if y == TYPE_STRING_NAME: y = TYPE_STRING
	if (x == TYPE_INT or x == TYPE_FLOAT) and (y == TYPE_INT or y == TYPE_FLOAT): return a + b
	if x == TYPE_STRING or y == TYPE_STRING or x == TYPE_ARRAY or y == TYPE_ARRAY: return s(a) + s(b)
	return num(a) + num(b)

static func eq(a, b) -> bool:
	var x := typeof(a)
	var y := typeof(b)
	if x == TYPE_STRING_NAME: x = TYPE_STRING
	if y == TYPE_STRING_NAME: y = TYPE_STRING
	if x == y:
		if x == TYPE_DICTIONARY or x == TYPE_ARRAY: return is_same(a, b)
		return a == b
	if (x == TYPE_INT or x == TYPE_FLOAT) and (y == TYPE_INT or y == TYPE_FLOAT): return a == b
	return false

static func lt(a, b) -> bool:
	if (a is String or a is StringName) and (b is String or b is StringName): return a < b
	return num(a) < num(b)
static func gt(a, b) -> bool:
	if (a is String or a is StringName) and (b is String or b is StringName): return a > b
	return num(a) > num(b)
static func le(a, b) -> bool:
	if (a is String or a is StringName) and (b is String or b is StringName): return a <= b
	return num(a) <= num(b)
static func ge(a, b) -> bool:
	if (a is String or a is StringName) and (b is String or b is StringName): return a >= b
	return num(a) >= num(b)

static func mod(a, b):
	if a is int and b is int: return a % b if b != 0 else NAN
	return fmod(num(a), num(b))

static func hypot(a, b) -> float: return sqrt(a * a + b * b)
static func hypot_de(l) -> float:
	var r := 0.0
	for x in l: r += x * x
	return sqrt(r)
static func min_de(l):
	var r = INF
	for x in l:
		x = num(x)
		if is_nan(x): return NAN
		if x < r: r = x
	return r
static func max_de(l):
	var r = -INF
	for x in l:
		x = num(x)
		if is_nan(x): return NAN
		if x > r: r = x
	return r

# ---- Azar y enteros de 32 bits ----
static func semilla(n: int): _semilla = n & 0xffffffff
static var usos := 0 ## cuántas veces se ha pedido azar (pruebas de paridad)
static func azar() -> float:
	usos += 1
	if _semilla < 0: return _azar.randf()
	# mulberry32, el mismo que usan las pruebas de la versión web
	_semilla = (_semilla + 0x6d2b79f5) & 0xffffffff
	var x := _semilla
	var r := _mul(x ^ (x >> 15), 1 | x)
	r = ((r + _mul(r ^ (r >> 7), 61 | r)) & 0xffffffff) ^ r
	return ((r ^ (r >> 14)) & 0xffffffff) / 4294967296.0
static func _mul(a: int, b: int) -> int:
	a &= 0xffffffff
	b &= 0xffffffff
	return ((a * (b & 0xffff)) + (((a * (b >> 16)) & 0xffff) << 16)) & 0xffffffff
static func imul(a: int, b: int) -> int: return i32(_mul(a, b))
static func i32(v) -> int:
	var n := ent(v) & 0xffffffff
	return n - ANCHO if n >= 0x80000000 else n
static func ushr(a, b) -> int: return (ent(a) & 0xffffffff) >> int(b)

# ---- Texto ----
static var _res := {}
static func re(p: String, f: String = ""):
	var c := f + "/" + p
	if _res.has(c): return _res[c]
	var r := RegEx.new()
	var m := ""
	if f.contains("i"): m += "i"
	if f.contains("s"): m += "s"
	if f.contains("m"): m += "m"
	r.compile(("(?" + m + ")" if m else "") + "(*UCP)" + p if m == "" else "(*UCP)(?" + m + ")" + p)
	r.set_meta("g", f.contains("g"))
	return _res.get_or_add(c, r)
static func prueba(r, v) -> bool: return r.search(s(v)) != null
static func caza(r, v):
	if v == null: return null
	if r.get_meta("g"):
		var l := []
		for m in r.search_all(s(v)): l.append(m.get_string())
		return l if l else null
	var m = r.search(s(v))
	return _grupos(m) if m else null
static func _grupos(m) -> Array:
	var l := []
	for i in m.get_group_count() + 1: l.append(m.get_string(i) if m.get_start(i) >= 0 else null)
	return l
static func cazas(r, v) -> Array: return r.search_all(s(v)).map(func(m): return _grupos(m))
static func parte(v, r) -> Array:
	var out := []
	var de := 0
	var x := s(v)
	for m in r.search_all(x):
		if m.get_end() == m.get_start(): continue
		out.append(x.substr(de, m.get_start() - de))
		for i in m.get_group_count(): out.append(m.get_string(i + 1))
		de = m.get_end()
	out.append(x.substr(de))
	return out
static func corta(v, sep) -> Array: return Array(s(v).split(s(sep)))
static func letras(v) -> Array:
	var l := []
	for c in s(v): l.append(c)
	return l
static func letra(v, i):
	i = ent(i)
	if i < 0: i += v.length()
	return v[i] if i >= 0 and i < v.length() else ""
static func trozo(v, a, b = null) -> String:
	var n: int = v.length()
	a = ent(a)
	b = n if b == null else ent(b)
	if a < 0: a = max(0, a + n)
	if b < 0: b = max(0, b + n)
	return v.substr(a, min(b, n) - a) if a < min(b, n) else ""
static func relleno(v, n, c) -> String:
	v = s(v)
	while v.length() < n: v = c + v
	return v
static func relleno_d(v, n, c) -> String:
	v = s(v)
	while v.length() < n: v += c
	return v
static func cambia(v, que, por) -> String:
	if que is RegEx:
		if not (por is Callable) and que.get_meta("g"): return _sub(v, que, por, true)
		return _sub(v, que, por, que.get_meta("g"))
	var i: int = v.find(que)
	if i < 0: return v
	return v.substr(0, i) + (s(por.call(que)) if por is Callable else s(por)) + v.substr(i + que.length())
static func cambia_todo(v, que, por) -> String:
	if que is RegEx: return _sub(v, que, por, true)
	return v.replace(que, s(por))
static func _sub(v: String, r: RegEx, por, todo: bool) -> String:
	var out := ""
	var de := 0
	for m in r.search_all(v):
		out += v.substr(de, m.get_start() - de)
		if por is Callable: out += s(v_(por, _grupos(m)))
		else:
			var q := s(por)
			for i in m.get_group_count(): q = q.replace("$" + str(i + 1), m.get_string(i + 1))
			out += q.replace("$&", m.get_string())
		de = m.get_end()
		if not todo: break
	return out + v.substr(de)
static func fijo(v, n) -> String: return String.num(num(v), int(n)).pad_decimals(int(n)) if int(n) > 0 else str(int(floorf(num(v) + 0.5)))
static func miles(v) -> String:
	var x := s(absf(num(v)) if num(v) is float else absi(num(v)))
	var d := x.split(".")
	var e := d[0]
	var out := ""
	while e.length() > 3:
		out = "." + e.right(3) + out
		e = e.left(-3)
	return ("-" if num(v) < 0 else "") + (e + out if d[0].length() > 4 else d[0]) + ("," + d[1] if d.size() > 1 else "")
static func base(v, b) -> String: return String.num_int64(ent(v), int(b))
static func entero(v, b = 10):
	if v is int: return v
	if v is float: return int(v) if is_finite(v) else NAN
	var x := s(v).strip_edges()
	if int(b) == 16: return x.hex_to_int() if x.is_valid_hex_number(false) else NAN
	var m = re("^[+-]?\\d+").search(x)
	return m.get_string().to_int() if m else NAN
static func decimal(v):
	if v is int or v is float: return v
	var m = re("^[+-]?(\\d+\\.?\\d*|\\.\\d+)").search(s(v).strip_edges())
	return m.get_string().to_float() if m else NAN
static func encodeURIComponent(v) -> String: return s(v).uri_encode()
static func atob(v) -> String: return Marshalls.base64_to_utf8(v)
static func btoa(v) -> String: return Marshalls.utf8_to_base64(v)

# ---- Preguntas de tipo ----
static func tipo(v) -> String:
	match typeof(v):
		TYPE_NIL: return "undefined"
		TYPE_BOOL: return "boolean"
		TYPE_INT, TYPE_FLOAT: return "number"
		TYPE_STRING, TYPE_STRING_NAME: return "string"
		TYPE_CALLABLE: return "function"
	return "object"
static func is_num(v) -> bool: return v is int or v is float
static func is_obj(v) -> bool: return v is Dictionary or v is Array or v is Object or v == null
static func es_lista(v) -> bool: return v is Array
static func es_entero(v) -> bool: return v is int or (v is float and v == floorf(v) and is_finite(v))
static func finito(v) -> bool: return v is int or (v is float and is_finite(v))

# ---- Listas ----
static func lista(o) -> Array:
	match typeof(o):
		TYPE_NIL: return []
		TYPE_ARRAY: return o.duplicate()
		TYPE_DICTIONARY: return o.keys() if o.has("\u0001") else _lista_dic(o)
		TYPE_STRING, TYPE_STRING_NAME: return letras(o)
		TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_INT32_ARRAY: return Array(o)
	return []
static func _lista_dic(o: Dictionary) -> Array:
	if o.has("length"): return nueva(o.length)
	# Un conjunto guarda «true» en cada clave; un Map, sus pares
	for v in o.values(): if not (v is bool and v): return entradas(o)
	return o.keys()
static func dic(o) -> Dictionary:
	if o is Dictionary: return o
	return {}
static func une(l) -> Dictionary:
	var r := {}
	for d in l: if d is Dictionary: r.merge(d, true)
	return r
static func sin(o, fuera) -> Dictionary:
	var r: Dictionary = o.duplicate()
	for x in fuera: r.erase(x)
	return r
static func asigna(o, l):
	for d in l:
		if d == null: continue
		if o is Dictionary: o.merge(d, true)
		else: for c in d: put(o, c, d[c])
	return o
static func claves(o) -> Array:
	if o is Dictionary: return o.keys()
	if o is Array: return range(o.size()).map(func(i): return str(i))
	return []
static func valores(o) -> Array:
	if o is Dictionary: return o.values()
	return lista(o)
static func entradas(o) -> Array:
	var r := []
	if o is Dictionary: for c in o: r.append([c, o[c]])
	elif o is Array: for i in o.size(): r.append([str(i), o[i]])
	return r
static func pares(a) -> Array:
	var r := []
	for i in a.size(): r.append([i, a[i]])
	return r
static func de_entradas(l) -> Dictionary:
	var r := {}
	for p in l: r[k(p[0])] = p[1]
	return r
static func tiene(o, c) -> bool:
	if o is Dictionary: return o.has(k(c))
	return g(o, c) != null
static func borra(o, c):
	if o is Dictionary: o.erase(c if o.has(c) else k(c))
	elif o is Object: put(o, c, null)
static func mapa(l) -> Dictionary:
	if l is Dictionary: return l.duplicate()
	var r := {}
	for p in l: r[ki(p[0])] = p[1]
	return r
static func conjunto(l) -> Dictionary:
	if l is Dictionary: return l.duplicate()
	var r := {}
	for x in lista(l): r[ki(x)] = true
	return r
static func mete(m, c, v):
	m[c] = v
	return m
static var _moldes := {}
## Object.create(ficha): la misma ficha con su contenido de fábrica
static func hereda(o) -> Dictionary: return o.duplicate(false)

static func _n(f: Callable) -> int: return f.get_argument_count()
static func _ll(f: Callable, n: int, a, i, l):
	return f.call(a, i, l) if n >= 3 else f.call(a, i) if n == 2 else f.call(a) if n == 1 else f.call()
static func cada(l, f):
	var n := _n(f)
	for i in l.size(): _ll(f, n, l[i], i, l)
static func cada_m(m, f):
	var n := _n(f)
	for c in m.keys(): _ll(f, n, m[c], c, m)
static func alguno(l, f) -> bool:
	var n := _n(f)
	for i in l.size(): if t(_ll(f, n, l[i], i, l)): return true
	return false
static func todos(l, f) -> bool:
	var n := _n(f)
	for i in l.size(): if not t(_ll(f, n, l[i], i, l)): return false
	return true
static func filtra(l, f) -> Array:
	var n := _n(f)
	var r := []
	for i in l.size(): if t(_ll(f, n, l[i], i, l)): r.append(l[i])
	return r
static func mapea(l, f) -> Array:
	var n := _n(f)
	var r := []
	r.resize(l.size())
	for i in l.size(): r[i] = _ll(f, n, l[i], i, l)
	return r
static func busca(l, f):
	var n := _n(f)
	for i in l.size(): if t(_ll(f, n, l[i], i, l)): return l[i]
	return null
static func busca_i(l, f) -> int:
	var n := _n(f)
	for i in l.size(): if t(_ll(f, n, l[i], i, l)): return i
	return -1
static func aplana(l, f) -> Array:
	var n := _n(f)
	var r := []
	for i in l.size():
		var x = _ll(f, n, l[i], i, l)
		if x is Array: r.append_array(x)
		else: r.append(x)
	return r
static func plano(l) -> Array:
	var r := []
	for x in l:
		if x is Array: r.append_array(x)
		else: r.append(x)
	return r
static func llenos(l) -> Array:
	var r := []
	for x in l: if t(x): r.append(x)
	return r
## Orden estable, como el de los navegadores
static func ordena(l, f = null):
	if f == null: f = func(a, b): return -1 if s(a) < s(b) else 1 if s(a) > s(b) else 0
	var n: int = l.size()
	if n < 2: return l
	var a: Array = l.duplicate() if l is Array else Array(l)
	if f.get_argument_count() == 0: # «() => azar() - 0.5»: barajar
		var g: Callable = f
		f = func(_a, _b): return g.call()
	if n < 64: # las mismas comparaciones y en el mismo orden que el motor de la web, para que barajar dé lo mismo
		var r := 1
		if n >= 16:
			var c: float = num(f.call(a[1], a[0]))
			var baja := c < 0
			r = 2
			while r < n:
				c = num(f.call(a[r], a[r - 1]))
				if (c >= 0) if baja else (c < 0): break
				r += 1
			if baja:
				var v := a.slice(0, r)
				for i in r: a[i] = v[r - 1 - i]
		for i in range(r, n):
			var x = a[i]
			var izq := 0
			var der := i
			while izq < der:
				var m := izq + ((der - izq) >> 1)
				if num(f.call(x, a[m])) < 0: der = m
				else: izq = m + 1
			a.remove_at(i)
			a.insert(izq, x)
	else:
		var b := []
		b.resize(n)
		var paso_ := 1
		while paso_ < n:
			var i := 0
			while i < n:
				var m := mini(i + paso_, n)
				var h := mini(i + paso_ * 2, n)
				var p := i
				var q := m
				for o in range(i, h):
					if p < m and (q >= h or not (num(f.call(a[p], a[q])) > 0)):
						b[o] = a[p]
						p += 1
					else:
						b[o] = a[q]
						q += 1
				i = h
			var c := a
			a = b
			b = c
			paso_ *= 2
	for i in n: l[i] = a[i]
	return l
static func reduce(l, f, ini = null):
	var n := _n(f)
	var i := 0
	var r = ini
	if ini == null:
		r = l[0] if l.size() else null
		i = 1
	while i < l.size():
		r = f.call(r, l[i], i, l) if n >= 4 else f.call(r, l[i], i) if n == 3 else f.call(r, l[i])
		i += 1
	return r
static func reves(l):
	l.reverse()
	return l
static func delante(l, m) -> int:
	for i in range(m.size() - 1, -1, -1): l.push_front(m[i])
	return l.size()
static func empalma(l, de, n, m) -> Array:
	de = ent(de)
	if de < 0: de = max(0, l.size() + de)
	de = min(de, l.size())
	n = l.size() - de if n == null else clampi(ent(n), 0, l.size() - de)
	var r: Array = l.slice(de, de + n)
	for i in n: l.remove_at(de)
	for i in m.size(): l.insert(de + i, m[i])
	return r
static func llena(l, v, a = 0, b = null):
	if b == null and ent(a) == 0:
		l.fill(v)
		return l
	for i in range(maxi(0, ent(a)), l.size() if b == null else mini(ent(b), l.size())): l[i] = v
	return l
static func indice(l, v) -> int:
	for i in l.size(): if eq(l[i], v): return i
	return -1
static func incluye(l, v) -> bool: return indice(l, v) >= 0
static func une_txt(l, sep) -> String:
	var q := PackedStringArray()
	for x in l: q.append("" if x == null else s(x))
	return sep.join(q)
static func hazte(n, f) -> Array:
	var c := _n(f)
	var r := []
	for i in int(n): r.append(f.call(null, i) if c >= 2 else f.call(null) if c == 1 else f.call())
	return r
static func nueva(n) -> Array:
	if n is Array: return n.duplicate()
	var r := []
	r.resize(int(n))
	return r
static func f32(n) -> PackedFloat32Array:
	if n is Array: return PackedFloat32Array(n)
	if n is PackedFloat32Array: return n.duplicate()
	var r := PackedFloat32Array()
	r.resize(int(n))
	return r
static func u8(n) -> PackedByteArray:
	if n is Array: return PackedByteArray(n)
	if n is PackedByteArray: return n.duplicate()
	var r := PackedByteArray()
	r.resize(int(n))
	return r
static func i32a(n) -> PackedInt32Array:
	if n is Array: return PackedInt32Array(n)
	if n is PackedByteArray: return n.to_int32_array()
	var r := PackedInt32Array()
	r.resize(int(n))
	return r

# ---- Llamadas ----
static func es_txt(v) -> bool: return v is String or v is StringName
static func nada(_v): pass
static func c(f, args: Array = []): return v_(f, args)
static func v(f, args: Array = []): return v_(f, args)
static func v_(f, args: Array):
	if f == null: return null
	if f is Callable:
		var n: int = f.get_argument_count()
		if args.size() > n and n >= 0 and not _resto(f): args = args.slice(0, n)
		return f.callv(args)
	return null
static var _varios := {}
## ¿Recoge esa función una lista abierta de argumentos? Solo se mira la primera vez
static func _resto(f: Callable) -> bool:
	if not f.is_standard(): return false
	var o = f.get_object()
	if o == null: return false
	var g = o if o is GDScript else o.get_script()
	var k := [g, f.get_method()]
	if _varios.has(k): return _varios[k]
	var r := false
	while g and not r:
		for m in g.get_script_method_list():
			if m.name == k[1]: r = r or (m.flags & METHOD_FLAG_VARARG) != 0
		g = g.get_base_script()
	_varios[k] = r
	return r

## Método por su nombre, también los de listas y textos
static func metodo(o, n, a: Array):
	n = s(n)
	match typeof(o):
		TYPE_NIL: return null
		TYPE_OBJECT:
			var m = REN.get(n, n)
			if o.has_method(m) or o is GDScript: return v_(Callable(o, m), a) # en la web sobran argumentos sin que pase nada
			var f = o.get(m)
			return v_(f, a) if f is Callable else null
		TYPE_CALLABLE:
			if n == "call": return v_(o, a.slice(1))
			if n == "bind": return o
			if n == "apply": return v_(o, a[1])
		TYPE_ARRAY: return _de_lista(o, n, a)
		TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_INT32_ARRAY:
			if n == "slice": return o.slice(int(a[0]), int(a[1]) if a.size() > 1 else o.size())
			if n == "fill": return llena(o, a[0])
			if n == "set":
				var d := int(a[1]) if a.size() > 1 else 0
				for i in a[0].size(): o[d + i] = a[0][i]
				return null
			return _de_lista(Array(o), n, a)
		TYPE_STRING, TYPE_STRING_NAME: return _de_texto(o, n, a)
		TYPE_INT, TYPE_FLOAT:
			if n == "toFixed": return fijo(o, a[0])
			return s(o)
		TYPE_DICTIONARY:
			if o.get(n) is Callable: return v_(o[n], a)
			match n:
				"get": return o.get(ki(a[0]))
				"set": o[ki(a[0])] = a[1]; return o
				"add": o[ki(a[0])] = true; return o
				"has": return o.has(ki(a[0]))
				"delete": return o.erase(ki(a[0]))
				"clear": o.clear(); return null
				"keys": return o.keys()
				"values": return o.values()
				"entries": return entradas(o)
				"forEach": cada_m(o, a[0]); return null
	return null
static func _x(a: Array, i: int, d = null): return a[i] if i < a.size() else d
static func _de_lista(o: Array, n: String, a: Array):
	match n:
		"slice":
			var de: int = ent(_x(a, 0, 0))
			var ha = _x(a, 1)
			return o.slice(de, o.size() if ha == null else ent(ha))
		"map": return mapea(o, a[0])
		"filter": return filtra(o, a[0])
		"some": return alguno(o, a[0])
		"every": return todos(o, a[0])
		"find": return busca(o, a[0])
		"findIndex": return busca_i(o, a[0])
		"flatMap": return aplana(o, a[0])
		"flat": return plano(o)
		"forEach": cada(o, a[0]); return null
		"push":
			o.append_array(a)
			return o.size()
		"pop": return o.pop_back()
		"shift": return o.pop_front()
		"unshift": return delante(o, a)
		"includes": return incluye(o, a[0])
		"indexOf": return indice(o, a[0])
		"join": return une_txt(o, _x(a, 0, ","))
		"splice": return empalma(o, a[0], _x(a, 1), a.slice(2))
		"sort": return ordena(o, _x(a, 0))
		"reverse": return reves(o)
		"reduce": return reduce(o, a[0], _x(a, 1))
		"concat": return o + lista(a[0])
		"fill": return llena(o, a[0], _x(a, 1, 0), _x(a, 2))
		"at": return en(o, a[0])
		"keys": return range(o.size())
		"values": return o
		"entries": return pares(o)
		"has": return incluye(o, a[0])
		"next": return { value = o[0] if o.size() else null, done = o.is_empty() }
	push_error("Lista sin método " + n)
	return null
static func _de_texto(o: String, n: String, a: Array):
	match n:
		"slice", "substring": return trozo(o, a[0], _x(a, 1))
		"split": return parte(o, a[0]) if a[0] is RegEx else letras(o) if a[0] == "" else corta(o, a[0])
		"includes": return o.contains(a[0])
		"startsWith": return o.begins_with(a[0])
		"endsWith": return o.ends_with(a[0])
		"indexOf": return o.find(a[0])
		"toUpperCase": return o.to_upper()
		"toLowerCase": return o.to_lower()
		"trim": return o.strip_edges()
		"charCodeAt", "codePointAt": return o.unicode_at(ent(_x(a, 0, 0)))
		"charAt", "at": return letra(o, a[0])
		"replace": return cambia(o, a[0], a[1])
		"replaceAll": return cambia_todo(o, a[0], a[1])
		"match": return caza(a[0], o)
		"search":
			var m = a[0].search(o)
			return m.get_start() if m else -1
		"padStart": return relleno(o, a[0], _x(a, 1, " "))
		"padEnd": return relleno_d(o, a[0], _x(a, 1, " "))
		"repeat": return o.repeat(int(a[0]))
		"toString", "normalize": return o
	push_error("Texto sin método " + n)
	return null

# ---- Relojes ----
static var _tareas := {} ## id -> [cuándo, qué, cada cuánto]
static var _id := 0
static var _reloj := 0.0 ## milisegundos de juego abierto
static var _cuadro := []
static func setTimeout(f, ms = 0):
	_id += 1
	_tareas[_id] = [_reloj + max(0, num(ms) if ms != null else 0), f, 0]
	return _id
static func setInterval(f, ms = 0):
	_id += 1
	_tareas[_id] = [_reloj + ms, f, max(1, ms)]
	return _id
static func clearTimeout(i = null): if i != null: _tareas.erase(i)
static func clearInterval(i = null): if i != null: _tareas.erase(i)
static func cancelAnimationFrame(i = null): if i != null: _tareas.erase(i)
static func requestAnimationFrame(f):
	_cuadro.append(f)
	return 0
## Lo llama la escena principal en cada fotograma
static func late(dt: float):
	_reloj += dt * 1000.0
	var listos := []
	for i in _tareas: if _tareas[i][0] <= _reloj: listos.append(i)
	listos.sort_custom(func(a, b): return _tareas[a][0] < _tareas[b][0] or (_tareas[a][0] == _tareas[b][0] and a < b))
	for i in listos:
		var q = _tareas.get(i)
		if q == null: continue
		if q[2]: q[0] = maxf(q[0] + q[2], _reloj - q[2])
		else: _tareas.erase(i)
		v_(q[1], [])
static func cuadro():
	var l := _cuadro
	_cuadro = []
	for f in l: v_(f, [_reloj])
static func ahora() -> float: return _reloj
static func reloj() -> float: return floorf(Time.get_unix_time_from_system() * 1000.0)
static func fecha(a = null, b = null, c_ = null, d = null, e = null, f = null): return Fecha.new(a, b, c_, d, e, f)

# ---- Datos ----
static func json_lee(x):
	if x == null: return null
	var j := JSON.new()
	if j.parse(s(x)) != OK: return null
	return _enteros(j.data)
## JSON devuelve decimales: los que son enteros vuelven a serlo
static func _enteros(d):
	match typeof(d):
		TYPE_FLOAT: return int(d) if d == floorf(d) and absf(d) < 9e15 else d
		TYPE_ARRAY: for i in d.size(): d[i] = _enteros(d[i])
		TYPE_DICTIONARY: for c in d: d[c] = _enteros(d[c])
	return d
static func json_txt(o, _r = null, _e = null) -> String: return JSON.stringify(_limpio(o), "", false, true)
static func _limpio(o):
	match typeof(o):
		TYPE_FLOAT: return o if is_finite(o) else null
		TYPE_ARRAY: return o.map(_limpio)
		TYPE_DICTIONARY:
			var r := {}
			for c in o: if o[c] != null and not o[c] is Callable: r[c] = _limpio(o[c])
			return r
		TYPE_OBJECT, TYPE_CALLABLE: return null
	return o
static func structuredClone(o): return o.duplicate(true)
static func di(l): print(" ".join(PackedStringArray(l.map(func(x): return s(x)))))

# ---- Lo que preguntaba al navegador ----
static var Boolean = func(x = null): return t(x)
static var history = { state = { dw = 1 }, pushState = func(_a = null, _b = null): return null }
static func matchMedia(q) -> Dictionary: return { matches = Dom.media(q) }
static func addEventListener(n, f, o = null): Dom.ventana.addEventListener(n, f, o)
static func removeEventListener(n, f, o = null): Dom.ventana.removeEventListener(n, f, o)
static func getComputedStyle(e): return e.calculado()
