class_name Giros
extends RefCounted
## transform: una lista de pasos [nombre, a, b] que se resuelve cuando se sabe cuánto mide la pieza.

static var _re: RegEx = RegEx.create_from_string("([a-zA-Z]+)\\(((?:[^()]|\\([^()]*\\))*)\\)")
static var _c := {}

static func lee(t: String, em: float) -> Array:
	var k := t + str(em)
	if _c.has(k) and not t.contains("vw") and not t.contains("rem"): return _c[k]
	var r := []
	for m in _re.search_all(t):
		var n := m.get_string(1)
		var a := Selector._parte(m.get_string(2), ",")
		match n:
			"translate": r.append(["m", Medida.pon(a[0], em), Medida.pon(a[1], em) if a.size() > 1 else 0.0])
			"translateX": r.append(["m", Medida.pon(a[0], em), 0.0])
			"translateY": r.append(["m", 0.0, Medida.pon(a[0], em)])
			"scale": r.append(["e", a[0].to_float(), a[1 if a.size() > 1 else 0].to_float()])
			"scaleX": r.append(["e", a[0].to_float(), 1.0])
			"scaleY": r.append(["e", 1.0, a[0].to_float()])
			"rotate": r.append(["g", deg_to_rad(a[0].to_float()) if a[0].ends_with("deg") else a[0].to_float(), 0.0])
			# De canto: visto de frente es un estrechamiento
			"rotateY": r.append(["e", cos(deg_to_rad(a[0].to_float())), 1.0])
			"rotateX": r.append(["e", 1.0, cos(deg_to_rad(a[0].to_float()))])
	if _c.size() > 800: _c.clear()
	_c[k] = r
	return r

static func matriz(l, w: float, h: float, izq := false) -> Transform2D:
	var t := Transform2D()
	if not l: return t
	for p in l:
		match p[0]:
			"m": t = t.translated_local(Vector2(Medida.de(p[1], w), Medida.de(p[2], h)))
			"e": t = t.scaled_local(Vector2(p[1], p[2]))
			"g": t = t.rotated_local(p[1])
	var o := Vector2(0.0 if izq else w / 2.0, h / 2.0)
	return Transform2D(0, o) * t * Transform2D(0, -o)
