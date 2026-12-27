class_name Lienzo
extends RefCounted
## Lienzo de píxeles: el mismo juego de órdenes que usaba el arte original (rectángulos y recortes), pintado sobre una Image.
## Los sprites, decorados y retratos se hornean aquí. Lo que cambia en cada fotograma se dibuja con LienzoPantalla.

var _c: WeakRef ## la pieza guarda el lienzo, y no al revés: si no, ninguno de los dos se soltaría nunca
var canvas: El:
	get:
		var c = _c.get_ref() if _c else null
		if c == null: # alguien se quedó solo con el pincel
			c = El.new("canvas")
			c._lienzo = self
			if img:
				c._w = img.get_width()
				c._h = img.get_height()
			_c = weakref(c)
		return c
var img: Image
var fillStyle = "#000000"
var strokeStyle = "#000000"
var globalAlpha = 1.0
var globalCompositeOperation := "source-over"
var imageSmoothingEnabled := true
var imageSmoothingQuality := "low"
var font := "10px sans-serif"
var textAlign := "start"
var textBaseline := "alphabetic"
var letterSpacing := "0px"
var filter := "none"
var lineWidth = 1.0
var m := Transform2D() ## transformación en curso
var v := 0 ## sube con cada pincelada: así se sabe si hay que subir la textura otra vez

var _pila: Array = []
var _tex: ImageTexture
var _tex_v := -1
static var _colores := {}
static var _gris: Image

static func color(c) -> Color:
	var r = _colores.get(c)
	if r != null: return r
	r = _lee(String(c)) if c != null else Color.BLACK
	_colores[c] = r
	return r

static func _lee(t: String) -> Color:
	t = t.strip_edges()
	if t.begins_with("#"): return Color.html(t) if Color.html_is_valid(t) else Color.BLACK
	if t.begins_with("rgb"):
		var p := t.substr(t.find("(") + 1).trim_suffix(")").replace("/", " ").replace(",", " ").split(" ", false)
		var a := 1.0
		if p.size() > 3: a = p[3].to_float() / 100.0 if p[3].ends_with("%") else p[3].to_float()
		return Color8(int(p[0].to_float()), int(p[1].to_float()), int(p[2].to_float())) * Color(1, 1, 1, a)
	if t == "transparent": return Color(0, 0, 0, 0)
	return Color.from_string(t, Color.BLACK)

func _init(c: El = null) -> void:
	if c: _c = weakref(c)

func talla(w: int, h: int) -> void:
	img = Image.create_empty(maxi(1, w), maxi(1, h), false, Image.FORMAT_RGBA8)
	m = Transform2D()
	globalAlpha = 1.0
	globalCompositeOperation = "source-over"
	fillStyle = "#000000"
	v += 1

## Cambia el dibujo entero de una vez
func pon(i: Image) -> void:
	img = i
	v += 1

func textura() -> Texture2D:
	if _tex_v != v:
		if _tex and _tex.get_width() == img.get_width() and _tex.get_height() == img.get_height(): _tex.update(img)
		else: _tex = ImageTexture.create_from_image(img)
		_tex_v = v
	return _tex

## La Image, si ahora mismo se puede pintar en ella sin mezclas ni giros (lo normal al hornear)
func directo() -> Image:
	if globalAlpha >= 1.0 and globalCompositeOperation == "source-over" and m.x == Vector2.RIGHT and m.y == Vector2.DOWN and fillStyle is String and color(fillStyle).a >= 1.0:
		v += 1
		return img
	return null

# ---- Estado ----
func save() -> void: _pila.append([m, globalAlpha, globalCompositeOperation, fillStyle, imageSmoothingEnabled, font, textAlign, textBaseline, filter, strokeStyle])
func restore() -> void:
	if _pila.is_empty(): return
	var q: Array = _pila.pop_back()
	m = q[0]
	globalAlpha = q[1]
	globalCompositeOperation = q[2]
	fillStyle = q[3]
	imageSmoothingEnabled = q[4]
	font = q[5]
	textAlign = q[6]
	textBaseline = q[7]
	filter = q[8]
	strokeStyle = q[9]
func setTransform(a = 1, b = 0, c = 0, d = 1, e = 0, f = 0) -> void: m = Transform2D(Vector2(a, b), Vector2(c, d), Vector2(e, f))
func resetTransform() -> void: m = Transform2D()
func translate(x, y) -> void: m = m.translated_local(Vector2(x, y))
func scale(x, y) -> void: m = m.scaled_local(Vector2(x, y))
func rotate(a) -> void: m = m.rotated_local(a)
func getTransform(): return { a = m.x.x, b = m.x.y, c = m.y.x, d = m.y.y, e = m.origin.x, f = m.origin.y }

func _recto() -> bool: return is_zero_approx(m.x.y) and is_zero_approx(m.y.x)
func _caja(x: float, y: float, w: float, h: float) -> Rect2i:
	var a := m * Vector2(x, y)
	var b := m * Vector2(x + w, y + h)
	var x0 := floori(minf(a.x, b.x) + 0.5)
	var y0 := floori(minf(a.y, b.y) + 0.5)
	return Rect2i(x0, y0, floori(maxf(a.x, b.x) + 0.5) - x0, floori(maxf(a.y, b.y) + 0.5) - y0)

# ---- Pincel ----
func fillRect(x, y, w, h) -> void:
	v += 1
	if not (fillStyle is String):
		_relleno_raro(x, y, w, h)
		return
	var c := color(fillStyle)
	if not _recto():
		_poligono([m * Vector2(x, y), m * Vector2(x + w, y), m * Vector2(x + w, y + h), m * Vector2(x, y + h)], c)
		return
	_mancha(_caja(x, y, w, h), c)

func _mancha(r: Rect2i, c: Color) -> void:
	r = r.intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	if r.size.x <= 0 or r.size.y <= 0: return
	c.a *= globalAlpha
	match globalCompositeOperation:
		"source-over":
			if c.a >= 1.0: img.fill_rect(r, c)
			elif c.a > 0.0: img.blend_rect(_plano(r.size, c), Rect2i(Vector2i.ZERO, r.size), r.position)
		"copy": img.fill_rect(r, c)
		"source-in":
			if c.a >= 1.0 and img.detect_alpha() != Image.ALPHA_BLEND:
				var hueco := img.get_region(r)
				img.fill_rect(r, Color(0, 0, 0, 0))
				img.blit_rect_mask(_plano(r.size, c), hueco, Rect2i(Vector2i.ZERO, r.size), r.position)
			else: _mezcla(r, _plano(r.size, c))
		"destination-out":
			if c.a >= 1.0: img.fill_rect(r, Color(0, 0, 0, 0))
			else: _mezcla(r, _plano(r.size, c))
		_: _mezcla(r, _plano(r.size, c))

static var _planos := {}
static func _plano(t: Vector2i, c: Color) -> Image:
	var k := [t, c]
	var i = _planos.get(k)
	if i: return i
	if _planos.size() > 80: _planos.clear()
	i = Image.create_empty(t.x, t.y, false, Image.FORMAT_RGBA8)
	i.fill(c)
	_planos[k] = i
	return i

func _poligono(p: Array, c: Color) -> void:
	c.a *= globalAlpha
	var y0 := INF
	var y1 := -INF
	for q in p:
		y0 = minf(y0, q.y)
		y1 = maxf(y1, q.y)
	for y in range(maxi(0, floori(y0 + 0.5)), mini(img.get_height(), floori(y1 + 0.5))):
		var xs := []
		for i in p.size():
			var a: Vector2 = p[i]
			var b: Vector2 = p[(i + 1) % p.size()]
			if (a.y <= y + 0.5) != (b.y <= y + 0.5): xs.append(a.x + (y + 0.5 - a.y) / (b.y - a.y) * (b.x - a.x))
		if xs.size() > 1:
			var x0 := floori(minf(xs[0], xs[1]) + 0.5)
			var r := Rect2i(x0, y, maxi(1, floori(maxf(xs[0], xs[1]) + 0.5) - x0), 1)
			if c.a >= 1.0: img.fill_rect(r, c)
			else: img.blend_rect(_plano(r.size, c), Rect2i(Vector2i.ZERO, r.size), r.position)

func _relleno_raro(x, y, w, h) -> void:
	var r := _caja(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	if r.size.x <= 0 or r.size.y <= 0 or fillStyle == null: return
	var t: Image = fillStyle.pinta(r)
	if globalAlpha < 1.0: t = _tenue(t, globalAlpha)
	if globalCompositeOperation == "source-over": img.blend_rect(t, Rect2i(Vector2i.ZERO, r.size), r.position)
	else: _mezcla(r, t)

func clearRect(x, y, w, h) -> void:
	v += 1
	img.fill_rect(_caja(x, y, w, h), Color(0, 0, 0, 0))

static func _tenue(i: Image, a: float) -> Image:
	i = i.duplicate()
	# sin tocar el color: solo baja la opacidad
	var d := i.get_data()
	for k in range(3, d.size(), 4): if d[k]: d[k] = int(d[k] * a)
	return Image.create_from_data(i.get_width(), i.get_height(), false, Image.FORMAT_RGBA8, d)

## Mezclas poco frecuentes, punto por punto
func _mezcla(r: Rect2i, s: Image) -> void:
	var o := globalCompositeOperation
	if o == "destination-in":
		# Fuera de lo que se pinta no queda nada
		var todo := Rect2i(0, 0, img.get_width(), img.get_height())
		if r != todo:
			var t := img.get_region(r)
			img.fill(Color(0, 0, 0, 0))
			img.blit_rect(t, Rect2i(Vector2i.ZERO, r.size), r.position)
	var A := img.get_region(r)
	if A.get_format() != Image.FORMAT_RGBA8: A.convert(Image.FORMAT_RGBA8)
	var d := A.get_data()
	var q := s.get_data()
	for i in range(0, d.size(), 4):
		var da := d[i + 3]
		var sa := q[i + 3]
		match o:
			"source-in":
				d[i] = q[i]; d[i + 1] = q[i + 1]; d[i + 2] = q[i + 2]; d[i + 3] = da * sa / 255
			"destination-in": d[i + 3] = da * sa / 255
			"destination-out": d[i + 3] = da * (255 - sa) / 255
			"source-atop":
				if da and sa: for j in 3: d[i + j] = (q[i + j] * sa + d[i + j] * (255 - sa)) / 255
			"lighter":
				if sa:
					var fa := mini(255, da + sa)
					for j in 3: d[i + j] = mini(255, (d[i + j] * da + q[i + j] * sa) / fa)
					d[i + 3] = fa
			_:
				if not sa: continue
				var fin := da + sa - da * sa / 255
				var S := Vector3(q[i], q[i + 1], q[i + 2]) / 255.0
				var D := Vector3(d[i], d[i + 1], d[i + 2]) / 255.0
				var B := S
				match o:
					"multiply": B = S * D
					"screen": B = S + D - S * D
					"color-dodge": for j in 3: B[j] = 0.0 if D[j] <= 0.0 else 1.0 if S[j] >= 1.0 else minf(1.0, D[j] / (1.0 - S[j]))
					"saturation":
						var l := D.x * 0.3 + D.y * 0.59 + D.z * 0.11
						B = Vector3(l, l, l)
						var sat := maxf(S.x, maxf(S.y, S.z)) - minf(S.x, minf(S.y, S.z))
						if sat > 0.0:
							var mx := maxf(D.x, maxf(D.y, D.z))
							var mn := minf(D.x, minf(D.y, D.z))
							if mx > mn: B = (D - Vector3(mn, mn, mn)) * (sat / (mx - mn))
							B += Vector3.ONE * (l - (B.x * 0.3 + B.y * 0.59 + B.z * 0.11))
				var fs := sa / 255.0
				var fd := da / 255.0
				var R := (S * fs * (1.0 - fd) + B * fs * fd + D * fd * (1.0 - fs)) / maxf(0.001, fin / 255.0)
				d[i] = clampi(int(R.x * 255.0 + 0.5), 0, 255); d[i + 1] = clampi(int(R.y * 255.0 + 0.5), 0, 255); d[i + 2] = clampi(int(R.z * 255.0 + 0.5), 0, 255); d[i + 3] = fin
	img.blit_rect(Image.create_from_data(r.size.x, r.size.y, false, Image.FORMAT_RGBA8, d), Rect2i(Vector2i.ZERO, r.size), r.position)

# ---- Copias ----
## drawImage(imagen, x, y) · (imagen, x, y, ancho, alto) · (imagen, sx, sy, sw, sh, x, y, ancho, alto)
func drawImage(c, a, b, w = null, h = null, x = null, y = null, dw = null, dh = null) -> void:
	if c == null: return
	var S: Image = c.imagen()
	if S == null: return
	var fuente: Rect2
	var dest: Rect2
	if x != null:
		fuente = Rect2(a, b, w, h)
		dest = Rect2(x, y, dw, dh)
	else:
		fuente = Rect2(0, 0, S.get_width(), S.get_height())
		dest = Rect2(a, b, S.get_width() if w == null else w, S.get_height() if h == null else h)
	_copia(S, fuente, dest)

func _copia(S: Image, f: Rect2, q: Rect2) -> void:
	v += 1
	if f.size.x <= 0 or f.size.y <= 0 or q.size.x == 0 or q.size.y == 0: return
	if S.get_format() != Image.FORMAT_RGBA8:
		S = S.duplicate()
		S.convert(Image.FORMAT_RGBA8)
	if not _recto():
		_girada(S, f, q)
		return
	var r := _caja(q.position.x, q.position.y, q.size.x, q.size.y)
	var fi := Rect2i(floori(f.position.x + 0.5), floori(f.position.y + 0.5), maxi(1, floori(f.size.x + 0.5)), maxi(1, floori(f.size.y + 0.5)))
	var volteo_x := m.x.x * q.size.x < 0
	var volteo_y := m.y.y * q.size.y < 0
	var o := globalCompositeOperation
	var simple := fi.size == r.size and not volteo_x and not volteo_y
	if simple and globalAlpha >= 1.0 and o == "source-over":
		img.blend_rect(S, fi, r.position)
		return
	if simple and globalAlpha >= 1.0 and o == "copy":
		img.fill(Color(0, 0, 0, 0))
		img.blit_rect(S, fi, r.position)
		return
	if r.size.x <= 0 or r.size.y <= 0: return
	var t := Image.create_empty(fi.size.x, fi.size.y, false, Image.FORMAT_RGBA8)
	t.blit_rect(S, fi, Vector2i.ZERO)
	if volteo_x: t.flip_x()
	if volteo_y: t.flip_y()
	if t.get_size() != r.size: t.resize(r.size.x, r.size.y, Image.INTERPOLATE_BILINEAR if imageSmoothingEnabled else Image.INTERPOLATE_NEAREST)
	if globalAlpha < 1.0: t = _tenue(t, globalAlpha)
	if o == "source-over": img.blend_rect(t, Rect2i(Vector2i.ZERO, r.size), r.position)
	elif o == "copy":
		img.fill(Color(0, 0, 0, 0))
		img.blit_rect(t, Rect2i(Vector2i.ZERO, r.size), r.position)
	else:
		var todo := Rect2i(0, 0, img.get_width(), img.get_height())
		if o == "source-in" or o == "destination-in":
			# Lo que no se pinta desaparece: se trabaja con el lienzo entero
			var g := Image.create_empty(todo.size.x, todo.size.y, false, Image.FORMAT_RGBA8)
			g.blit_rect(t, Rect2i(Vector2i.ZERO, r.size), r.position)
			if t.detect_alpha() != Image.ALPHA_BLEND and img.detect_alpha() != Image.ALPHA_BLEND:
				var n := Image.create_empty(todo.size.x, todo.size.y, false, Image.FORMAT_RGBA8)
				if o == "source-in": n.blit_rect_mask(g, img, todo, Vector2i.ZERO)
				else: n.blit_rect_mask(img, g, todo, Vector2i.ZERO)
				img.blit_rect(n, todo, Vector2i.ZERO)
			else: _mezcla(todo, g)
			return
		var k := r.intersection(todo)
		if k.size.x > 0 and k.size.y > 0: _mezcla(k, t.get_region(Rect2i(k.position - r.position, k.size)) if k != r else t)

func _girada(S: Image, f: Rect2, q: Rect2) -> void:
	var e := [m * q.position, m * Vector2(q.end.x, q.position.y), m * q.end, m * Vector2(q.position.x, q.end.y)]
	var lo: Vector2 = e[0]
	var hi: Vector2 = e[0]
	for p in e:
		lo = lo.min(p)
		hi = hi.max(p)
	var inv := m.affine_inverse()
	var W := img.get_width()
	var H := img.get_height()
	for y in range(maxi(0, floori(lo.y)), mini(H, ceili(hi.y))):
		for x in range(maxi(0, floori(lo.x)), mini(W, ceili(hi.x))):
			var u := (inv * Vector2(x + 0.5, y + 0.5) - q.position) / q.size
			if u.x < 0.0 or u.y < 0.0 or u.x >= 1.0 or u.y >= 1.0: continue
			var sx := int(f.position.x + u.x * f.size.x)
			var sy := int(f.position.y + u.y * f.size.y)
			if sx < 0 or sy < 0 or sx >= S.get_width() or sy >= S.get_height(): continue
			var c := S.get_pixel(sx, sy)
			c.a *= globalAlpha
			if c.a <= 0.0: continue
			img.set_pixel(x, y, c if c.a >= 1.0 else img.get_pixel(x, y).blend(c))

func createImageData(w, h) -> Pixeles: return Pixeles.new(w, h)
func getImageData(x, y, w, h) -> Pixeles:
	var p := Pixeles.new(w, h)
	var r := Rect2i(x, y, w, h)
	p.data = img.get_data() if r == Rect2i(0, 0, img.get_width(), img.get_height()) else img.get_region(r).get_data()
	return p
func putImageData(p, x, y, _a = null, _b = null, _c = null, _d = null) -> void:
	v += 1
	img.blit_rect(p.imagen(), Rect2i(0, 0, p.width, p.height), Vector2i(x, y))

func createLinearGradient(x0, y0, x1, y1) -> Degradado: return Degradado.new(Vector2(x0, y0), Vector2(x1, y1))
func createRadialGradient(x0, y0, r0, _x1, _y1, r1) -> Degradado: return Degradado.new(Vector2(x0, y0), Vector2(x0, y0), r0, r1)
func createPattern(c, _modo = "repeat") -> Trama: return Trama.new(c.imagen())

# ---- Letra ----
func measureText(t) -> Dictionary:
	var f := Letras.lee(font)
	return { width = Letras.ancho(f, str(t)) }
func fillText(t, x, y, _max = null) -> void:
	v += 1
	var f := Letras.lee(font)
	var c := color(fillStyle)
	c.a *= globalAlpha
	var w := Letras.ancho(f, str(t))
	if textAlign == "center": x -= w / 2.0
	elif textAlign == "right" or textAlign == "end": x -= w
	match textBaseline:
		"middle": y += Letras.medio(f)
		"top", "hanging": y += Letras.alto(f)
		"bottom": y -= Letras.bajo(f)
	Letras.pinta(img, f, str(t), m, Vector2(x, y), c)

## Enseña c a través de un círculo tramado (Luz.disc), como si lo alumbraran
func asoma(c: El, x: int, y: int, r: int, k: float) -> void:
	var S := c.imagen()
	var R := Rect2i(x, y, r * 2, r * 2).intersection(Rect2i(Vector2i.ZERO, S.get_size())).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if R.size.x <= 0 or R.size.y <= 0: return
	var a := S.get_region(R).get_data()
	var q: PackedByteArray = Luz.disc(r, "").imagen().get_region(Rect2i(R.position - Vector2i(x, y), R.size)).get_data()
	var L = c.brillo
	for i in range(3, a.size(), 4):
		if L and q[i]: for j in 3: a[i - 3 + j] = mini(255, int(minf(255.0, a[i - 3 + j] * L[0][j]) + L[1][j] * 255.0 + 0.5))
		a[i] = int(a[i] * q[i] * k / 255.0)
	img.blend_rect(Image.create_from_data(R.size.x, R.size.y, false, Image.FORMAT_RGBA8, a), Rect2i(Vector2i.ZERO, R.size), R.position)
	v += 1
