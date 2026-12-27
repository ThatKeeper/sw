class_name Medida
extends RefCounted
## Longitudes: 3px, .5rem, 50%, min(24rem, 100%), calc(100% - 2px), clamp(...), env(safe-area-inset-top).
## Lo que lleva «%» se deja a medio calcular hasta que se conoce la caja que lo contiene.

static var rem := 16.0
static var vw := 12.8
static var vh := 7.2
static var margenes := [0.0, 0.0, 0.0, 0.0] ## zona segura: arriba, derecha, abajo, izquierda
static var _c := {}

## Número en píxeles, o una lista [árbol, em] si depende de un porcentaje
static func pon(t: String, em: float) -> Variant:
	var a: Array = lee(t)
	if a[-1]: return [a, em]
	return _eval(a, em, 0.0)

static func de(v: Variant, base: float) -> float:
	if v is float: return v
	return _eval(v[0], v[1], base)

static func lee(t: String) -> Array:
	var r = _c.get(t)
	if r: return r
	var p := [0]
	r = _suma(t, p)
	_c[t] = r
	return r

# Nodo: [tipo, ..., lleva_porcentaje]
static func _hueco(t: String, p: Array) -> void: while p[0] < t.length() and t[p[0]] == " ": p[0] += 1
static func _suma(t: String, p: Array) -> Array:
	var a := _prod(t, p)
	while true:
		_hueco(t, p)
		if p[0] < t.length() and t[p[0]] in "+-":
			var o: String = t[p[0]]
			p[0] += 1
			var b := _prod(t, p)
			a = [o, a, b, a[-1] or b[-1]]
		else: return a
	return a
static func _prod(t: String, p: Array) -> Array:
	var a := _dato(t, p)
	while true:
		_hueco(t, p)
		if p[0] < t.length() and t[p[0]] in "*/":
			var o: String = t[p[0]]
			p[0] += 1
			var b := _dato(t, p)
			a = [o, a, b, a[-1] or b[-1]]
		else: return a
	return a
static var _num: RegEx = RegEx.create_from_string("^([+-]?(?:\\d+\\.?\\d*|\\.\\d+))([a-z%]*)")
static var _fun: RegEx = RegEx.create_from_string("^([a-z-]+)\\(")
static func _dato(t: String, p: Array) -> Array:
	_hueco(t, p)
	var s := t.substr(p[0])
	if s.begins_with("("):
		p[0] += 1
		var a := _suma(t, p)
		_hueco(t, p)
		p[0] += 1
		return a
	var m := _num.search(s)
	if m:
		p[0] += m.get_end()
		return ["n", m.get_string(1).to_float(), m.get_string(2), m.get_string(2) == "%"]
	m = _fun.search(s)
	if m:
		p[0] += m.get_end()
		var f := m.get_string(1)
		if f == "env":
			var q := t.find(")", p[0])
			var n := t.substr(p[0], q - p[0]).strip_edges()
			p[0] = q + 1
			return ["env", ["safe-area-inset-top", "safe-area-inset-right", "safe-area-inset-bottom", "safe-area-inset-left"].find(n), false]
		var l := []
		var pc := false
		while p[0] < t.length():
			var a := _suma(t, p)
			l.append(a)
			pc = pc or a[-1]
			_hueco(t, p)
			p[0] += 1
			if p[0] > t.length() or t[p[0] - 1] == ")": break
		return [f, l, pc]
	p[0] = t.length()
	return ["n", 0.0, "", false]

static func _eval(a: Array, em: float, base: float) -> float:
	match a[0]:
		"n":
			match a[2]:
				"px", "": return a[1]
				"rem": return a[1] * rem
				"em": return a[1] * em
				"%": return a[1] * base * 0.01
				"vw": return a[1] * vw
				"vh": return a[1] * vh
			return a[1]
		"+": return _eval(a[1], em, base) + _eval(a[2], em, base)
		"-": return _eval(a[1], em, base) - _eval(a[2], em, base)
		"*": return _eval(a[1], em, base) * _eval(a[2], em, base)
		"/": return _eval(a[1], em, base) / _eval(a[2], em, base)
		"env": return margenes[a[1]]
		"calc": return _eval(a[1][0], em, base)
		"min":
			var r := INF
			for x in a[1]: r = minf(r, _eval(x, em, base))
			return r
		"max":
			var r := -INF
			for x in a[1]: r = maxf(r, _eval(x, em, base))
			return r
		"clamp": return maxf(_eval(a[1][0], em, base), minf(_eval(a[1][1], em, base), _eval(a[1][2], em, base)))
	return 0.0
