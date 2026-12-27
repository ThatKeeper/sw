class_name Fondos
extends RefCounted
## Fondos: degradados rectos, radiales y repetidos, y texturas horneadas por el juego.
## Cada capa: { tipo, giro, paradas, rep, img, tam, pos, una }

static var _t := {}

static func lee(v: String, em: float) -> Array:
	var r := []
	for s in Selector._parte(v, ","):
		var c := { tipo = "", giro = 180.0, paradas = [], rep = false, img = null, tam = "", pos = "0 0", una = false, em = em, txt = s }
		var resto := ""
		for p in Selector._parte(s, " "):
			if p.contains("gradient("):
				c.rep = p.begins_with("repeating")
				c.tipo = "radial" if p.contains("radial") else "recto"
				var a := Selector._parte(p.substr(p.find("(") + 1).trim_suffix(")"), ",")
				if a[0].ends_with("deg"): c.giro = a.pop_front().to_float()
				elif c.tipo == "radial" and not a[0].begins_with("#"): a.pop_front()
				for q in a:
					var t := Selector._parte(q, " ")
					var col := Lienzo.color(t[0])
					c.paradas.append([col, Medida.pon(t[1], em) if t.size() > 1 else null])
					if t.size() > 2: c.paradas.append([col, Medida.pon(t[2], em)])
			elif p.begins_with("url("):
				c.tipo = "img"
				c.img = El.de_dir(p.substr(4).trim_suffix(")").replace("\"", ""))
			elif p.begins_with("#"): c.tipo = "recto"; c.paradas = [[Lienzo.color(p), null], [Lienzo.color(p), null]]
			elif p == "no-repeat": c.una = true
			else: resto += p + " "
		if resto.contains("/"):
			c.tam = resto.get_slice("/", 1).strip_edges()
			c.pos = resto.get_slice("/", 0).strip_edges()
		r.append(c)
	return r

## Largo de la línea del degradado para una caja
static func _largo(g: float, z: Vector2) -> float: return absf(z.x * sin(deg_to_rad(g))) + absf(z.y * cos(deg_to_rad(g)))

## Paradas con su sitio de 0 a 1
static func paradas(c: Dictionary, l: float) -> Array:
	var r := []
	var n: int = c.paradas.size()
	for i in n:
		var p = c.paradas[i][1]
		r.append([c.paradas[i][0], Medida.de(p, l) / maxf(l, 0.001) if p != null else 0.0 if i == 0 else 1.0 if i == n - 1 else -1.0])
	for i in n: if r[i][1] < 0.0 and i > 0: # sin sitio: a medio camino entre las vecinas
		var j := i
		while r[j][1] < 0.0: j += 1
		r[i][1] = r[i - 1][1] + (r[j][1] - r[i - 1][1]) / (j - i + 1)
	for i in range(1, n): r[i][1] = maxf(r[i][1], r[i - 1][1])
	return r

static func tono(p: Array, k: float) -> Color:
	if k <= p[0][1]: return p[0][0]
	for i in range(1, p.size()):
		if k < p[i][1]:
			var a: Color = p[i - 1][0]
			var b: Color = p[i][0]
			var u: float = (k - p[i - 1][1]) / maxf(0.00001, p[i][1] - p[i - 1][1])
			# mezcla con la opacidad ya multiplicada, como el navegador
			var al := lerpf(a.a, b.a, u)
			if al <= 0.0: return Color(0, 0, 0, 0)
			return Color((a.r * a.a * (1 - u) + b.r * b.a * u) / al, (a.g * a.a * (1 - u) + b.g * b.a * u) / al, (a.b * a.a * (1 - u) + b.b * b.a * u) / al, al)
	return p[-1][0]

## Textura de un degradado para una caja de z píxeles
static func textura(c: Dictionary, z: Vector2) -> Texture2D:
	var g: float = fposmod(c.giro, 360.0)
	var eje = c.tipo == "recto" and is_zero_approx(fmod(g, 90.0))
	var w := maxi(1, int(z.x))
	var h := maxi(1, int(z.y))
	if eje:
		if g == 0.0 or g == 180.0: w = 1
		else: h = 1
	var fijo: bool = eje and not c.paradas.any(func(q): return q[1] is float)
	if fijo: # solo porcentajes: basta una tira
		if w == 1: h = mini(h, 256)
		else: w = mini(w, 256)
	var k := str(w, "x", h, c.txt, c.em, Medida.rem)
	var r = _t.get(k)
	if r: return r
	var L := _largo(g, Vector2(w, h) if not eje else z)
	var im := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	if c.tipo == "radial":
		var p := paradas(c, z.x / 2.0)
		w = mini(w, 160)
		h = mini(h, 90)
		im = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		for y in h: for x in w: im.set_pixel(x, y, tono(p, Vector2((x + 0.5) / w * 2 - 1, (y + 0.5) / h * 2 - 1).length()))
	else:
		var p := paradas(c, L)
		var ult: float = p[-1][1]
		if eje:
			var n := maxi(w, h)
			for i in n:
				var u := (i + 0.5) / n
				if g == 0.0 or g == 270.0: u = 1.0 - u
				if c.rep: u = fmod(u, ult)
				im.set_pixel(0 if w == 1 else i, i if w == 1 else 0, tono(p, u))
		else:
			var d := Vector2(sin(deg_to_rad(g)), -cos(deg_to_rad(g)))
			for y in h: for x in w: im.set_pixel(x, y, tono(p, (Vector2(x + 0.5 - w / 2.0, y + 0.5 - h / 2.0).dot(d)) / L + 0.5))
	if _t.size() > 300: _t.clear()
	r = ImageTexture.create_from_image(im)
	_t[k] = r
	return r
