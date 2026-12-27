class_name PintaDom
extends RefCounted
## Dibuja las piezas ya colocadas. Lo que gira, se desvanece o se desplaza tiene su propio elemento de lienzo:
## así una animación mueve la tarjeta gráfica y no obliga a redibujar.

static var vuelta := 0
static var _orden := 0
static var _filtro := Vector2.ONE ## color, brillo: lo hace un material, que alcanza también a los dibujos
static var _telas := {}
static func _tela() -> RID:
	if _filtro == Vector2.ONE: return RID()
	if not _telas.has(_filtro):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/apagado.gdshader")
		m.set_shader_parameter("q", _filtro)
		_telas[_filtro] = m
	return _telas[_filtro].get_rid()

static func propio(e: El, raiz: bool) -> bool:
	var c := e.cs
	return raiz or c.opacidad < 1.0 or c.transform != null or not c.anima.is_empty() or not c.transita.is_empty() or c.rueda or c.recorta or (c.filtro and not c.filtro.begins_with("drop")) or (c.position != "static" and c.zeta != 0) or c.position in ["absolute", "fixed"]

static func _nuevo(p: RID) -> RID:
	var r := RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(r, p)
	RenderingServer.canvas_item_set_default_texture_filter(r, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
	RenderingServer.canvas_item_set_default_texture_repeat(r, RenderingServer.CANVAS_ITEM_TEXTURE_REPEAT_ENABLED)
	return r

## Pinta una pieza y las de dentro. rid: dónde; o: sitio de su padre en ese dibujo
static func pinta(e: El, rid: RID, o: Vector2, raiz := false) -> void:
	var c := e.cs
	if c.display == "none": return
	var p := o + Vector2(e.x, e.y)
	var f := _filtro
	if c.filtro and not c.filtro.begins_with("drop"): _filtro *= _lee_filtro(c.filtro)
	if propio(e, raiz):
		if not e.rid.is_valid(): e.rid = _nuevo(rid)
		else: RenderingServer.canvas_item_set_parent(e.rid, rid)
		RenderingServer.canvas_item_clear(e.rid)
		RenderingServer.canvas_item_set_material(e.rid, _tela())
		_orden += 1
		RenderingServer.canvas_item_set_draw_index(e.rid, _orden + c.zeta * 100000)
		e.vuelta = vuelta
		e.set_meta("sitio", o)
		Dom.con_rid[e] = true
		rid = e.rid
		p = Vector2.ZERO
		mueve(e)
	if not c.oculta: _caja(e, rid, p)
	var dentro := rid
	var q := p
	if c.recorta and e.children_:
		if not e.rid_dentro.is_valid():
			e.rid_dentro = _nuevo(rid)
			e.rid_corre = _nuevo(e.rid_dentro)
			e.rid_barra = _nuevo(e.rid)
			RenderingServer.canvas_item_set_draw_index(e.rid_barra, 1 << 24)
		RenderingServer.canvas_item_clear(e.rid_dentro)
		RenderingServer.canvas_item_clear(e.rid_corre)
		RenderingServer.canvas_item_set_clip(e.rid_dentro, true) # vaciar un dibujo le quita también el recorte
		RenderingServer.canvas_item_set_custom_rect(e.rid_dentro, true, Rect2(c.borde[3], c.borde[0], maxf(0, e.w - c.borde[1] - c.borde[3]), maxf(0, e.h - c.borde[0] - c.borde[2])))
		RenderingServer.canvas_item_set_material(e.rid_corre, _tela())
		dentro = e.rid_corre
		corre(e)
	if not c.oculta or e.tag != "canvas": _texto(e, dentro, q)
	if e.antes and e.antes.cs.display != "none": pinta(e.antes, dentro, q)
	for h in e.children_: if h.tag != "#" and h.cs: pinta(h, dentro, q)
	if e.despues and e.despues.cs.display != "none": pinta(e.despues, dentro, q)
	_filtro = f

static func _lee_filtro(t: String) -> Vector2:
	var r := Vector2.ONE
	for p in t.split(" ", false):
		var n := p.get_slice("(", 1).to_float()
		if p.begins_with("saturate"): r.x = n
		elif p.begins_with("brightness"): r.y = n
	return r
static func _col(c: Color) -> Color: return c

static func corre(e: El) -> void:
	if not e.rid_corre.is_valid(): return
	RenderingServer.canvas_item_set_transform(e.rid_corre, Transform2D(0, Vector2(-e.scrollLeft, -e.scrollTop).round()))
	RenderingServer.canvas_item_clear(e.rid_barra)
	if e.cs.rueda and e.alto_dentro > e.h + 1.0:
		var l := maxf(24.0, e.h * e.h / e.alto_dentro)
		var y := (e.h - l - 4.0) * e.scrollTop / maxf(1.0, e.alto_dentro - e.h)
		RenderingServer.canvas_item_add_rect(e.rid_barra, Rect2(e.w - 6 - e.cs.borde[1], y + 2, 5, l), Color("8a6748"))
	if e.cs.rueda and e.ancho_dentro > e.w + 1.0:
		var l := maxf(24.0, e.w * e.w / e.ancho_dentro)
		RenderingServer.canvas_item_add_rect(e.rid_barra, Rect2((e.w - l - 4.0) * e.scrollLeft / maxf(1.0, e.ancho_dentro - e.w) + 2, e.h - 6 - e.cs.borde[2], l, 5), Color("8a6748"))

# ---- Movimiento ----
static func giro(e: El) -> Transform2D:
	var c := e.cs
	var t := Giros.matriz(c.transform, e.w, e.h, c.origen_izq)
	if e.trans.has("transform"):
		var q: Array = e.trans.transform
		t = Giros.matriz(q[0], e.w, e.h, c.origen_izq).interpolate_with(t, _ritmo("ease", clampf((JS.ahora() - q[1]) / 1000.0 / maxf(0.001, q[2]), 0, 1)))
	if e.anim:
		var a = _cuadro(e, "transform")
		if a != null: t = a
	return t
static func opacidad(e: El) -> float:
	var v := e.cs.opacidad
	if e.trans.has("opacity"):
		var q: Array = e.trans.opacity
		v = lerpf(q[0], v, _ritmo("ease", clampf((JS.ahora() - q[1]) / 1000.0 / maxf(0.001, q[2]), 0, 1)))
	if e.anim:
		var a = _cuadro(e, "opacity")
		if a != null: v = a
	return v
static func mueve(e: El) -> void:
	if not e.rid.is_valid(): return
	RenderingServer.canvas_item_set_transform(e.rid, Transform2D(0, (e.get_meta("sitio", Vector2.ZERO) + Vector2(e.x, e.y)).round()) * giro(e))
	RenderingServer.canvas_item_set_modulate(e.rid, Color(1, 1, 1, opacidad(e)))

## Valor de una propiedad en el punto de la animación en que está; nulo si no la toca
static func _cuadro(e: El, p: String):
	var a: Array = e.anim.def
	var F: Array = Hojas.cuadros.get(a[0], [])
	var t: float = (JS.ahora() - e.anim.t0) / 1000.0 - a[2]
	var k := t / maxf(0.0001, a[1])
	if k >= a[3]:
		if not a[6]: return null
		k = 1.0 if not (a[4] and int(a[3]) % 2 == 0) else 0.0
	elif k < 0.0: k = 0.0
	else:
		var n := int(k)
		k -= n
		if a[4] and n % 2: k = 1.0 - k
	var i0 = null
	var i1 = null
	for f in F:
		if not f[1].has(p): continue
		if f[0] <= k: i0 = f
		elif i1 == null: i1 = f
	if i0 == null and i1 == null: return null
	var t0: float = i0[0] if i0 else 0.0
	var t1: float = i1[0] if i1 else 1.0
	var u: float = _ritmo(a[5], clampf((k - t0) / maxf(0.0001, t1 - t0), 0, 1))
	if p == "opacity":
		var v0: float = i0[1].opacity.to_float() if i0 else e.cs.opacidad
		var v1: float = i1[1].opacity.to_float() if i1 else e.cs.opacidad if i0[0] < 1.0 else v0
		return lerpf(v0, v1, u)
	var c := e.cs
	var m0 := Giros.matriz(Giros.lee(i0[1].transform, c.cuerpo) if i0 and i0[1].transform != "none" else c.transform if i0 == null else null, e.w, e.h, c.origen_izq)
	var m1 := Giros.matriz(Giros.lee(i1[1].transform, c.cuerpo) if i1 and i1[1].transform != "none" else c.transform if i1 == null else null, e.w, e.h, c.origen_izq)
	if i1 == null and i0[0] >= 1.0: return m0
	return m0.interpolate_with(m1, u)
static func _ritmo(n: String, u: float) -> float:
	match n:
		"linear": return u
		"step-end": return 0.0 if u < 1.0 else 1.0
		"ease": return _bezier(0.25, 0.1, 0.25, 1.0, u)
		"ease-in-out": return _bezier(0.42, 0.0, 0.58, 1.0, u)
		"ease-in": return _bezier(0.42, 0.0, 1.0, 1.0, u)
		"ease-out": return _bezier(0.0, 0.0, 0.58, 1.0, u)
	if n.begins_with("cubic"):
		var p := n.substr(13).trim_suffix(")").split(",")
		return _bezier(p[0].to_float(), p[1].to_float(), p[2].to_float(), p[3].to_float(), u)
	return u
static func _bezier(a: float, b: float, c: float, d: float, x: float) -> float:
	var lo := 0.0
	var hi := 1.0
	for i in 14:
		var m := (lo + hi) / 2.0
		if 3 * (1 - m) * (1 - m) * m * a + 3 * (1 - m) * m * m * c + m * m * m < x: lo = m
		else: hi = m
	return 3 * (1 - lo) * (1 - lo) * lo * b + 3 * (1 - lo) * lo * lo * d + lo * lo * lo

# ---- Una caja ----
## Lo que queda de A al quitarle B, en hasta cuatro tiras
static func _resta(rid: RID, A: Rect2, B: Rect2, c: Color) -> void:
	B = A.intersection(B)
	if B.size.x <= 0.0 or B.size.y <= 0.0:
		if A.size.x > 0 and A.size.y > 0: RenderingServer.canvas_item_add_rect(rid, A, c)
		return
	if B.position.y > A.position.y: RenderingServer.canvas_item_add_rect(rid, Rect2(A.position, Vector2(A.size.x, B.position.y - A.position.y)), c)
	if B.end.y < A.end.y: RenderingServer.canvas_item_add_rect(rid, Rect2(A.position.x, B.end.y, A.size.x, A.end.y - B.end.y), c)
	if B.position.x > A.position.x: RenderingServer.canvas_item_add_rect(rid, Rect2(A.position.x, B.position.y, B.position.x - A.position.x, B.size.y), c)
	if B.end.x < A.end.x: RenderingServer.canvas_item_add_rect(rid, Rect2(B.end.x, B.position.y, A.end.x - B.end.x, B.size.y), c)

static func _caja(e: El, rid: RID, p: Vector2) -> void:
	var c := e.cs
	var R := Rect2(p.round(), Vector2(e.w, e.h).round())
	var b := c.borde
	var I := Rect2(R.position + Vector2(b[3], b[0]), (R.size - Vector2(b[1] + b[3], b[0] + b[2])).max(Vector2.ZERO))
	if c.filtro.begins_with("drop"): RenderingServer.canvas_item_add_rect(rid, Rect2(R.position + Vector2(7, 9), R.size), Color(0, 0, 0, 0.4))
	for s in range(c.sombras.size() - 1, -1, -1):
		var q: Array = c.sombras[s]
		if not q[5]: _sombra(rid, R, q)
	if c.recorte:
		_poligono(e, rid, R)
		return
	var cr := c.borde_c
	if c.radio:
		var s := StyleBoxFlat.new()
		s.bg_color = _col(c.fondo)
		s.draw_center = c.fondo.a > 0.0
		s.border_color = _col(cr[0])
		s.corner_radius_top_left = int(c.radio[0])
		s.corner_radius_top_right = int(c.radio[1])
		s.corner_radius_bottom_right = int(c.radio[2])
		s.corner_radius_bottom_left = int(c.radio[3])
		for i in 4: s.set_border_width([SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM, SIDE_LEFT][i], int(b[i]))
		if c.capas: # degradado dentro de un botón redondeado: se tiñe con su primer tono
			s.bg_color = _col(c.capas[0].paradas[0][0]) if c.capas[0].paradas else s.bg_color
			s.draw_center = true
		s.draw(rid, R)
	else:
		if c.fondo.a > 0.0: RenderingServer.canvas_item_add_rect(rid, R, _col(c.fondo))
		for i in range(c.capas.size() - 1, -1, -1): _capa(rid, I if c.borde_s[0] != "none" else R, c.capas[i])
		_borde(rid, R, c)
	for q in c.sombras: if q[5]: _dentro(rid, I, q)
	match e.tag:
		"canvas", "img":
			var t := e.textura()
			var Z := Rect2(I.position + Vector2(c.relleno[3], c.relleno[0]), I.size - Vector2(c.relleno[1] + c.relleno[3], c.relleno[0] + c.relleno[2]))
			if t: RenderingServer.canvas_item_add_texture_rect(rid, Z, t.get_rid(), false, Color.WHITE)
		"input": _control(e, rid, R)
		"select":
			var f := c.fuente()
			var z := c.cuerpo_i()
			var t := ""
			for o in e.children: if JS.eq(JS.s(o.value), JS.s(e.value)): t = Idioma.t(o.textContent)
			var y := R.position.y + (R.size.y + f.get_ascent(z) - f.get_descent(z)) / 2.0
			f.draw_string(rid, Vector2(I.position.x + c.relleno[3], y), t, HORIZONTAL_ALIGNMENT_LEFT, I.size.x - c.cuerpo * 1.6, z, _col(c.color))
			var a := Vector2(I.end.x - c.cuerpo * 0.75, R.get_center().y)
			RenderingServer.canvas_item_add_polygon(rid, PackedVector2Array([a + Vector2(-5, -3), a + Vector2(5, -3), a + Vector2(0, 4)]), PackedColorArray([_col(c.color)]))
	if c.contorno > 0.0:
		var g := c.contorno + c.contorno_d
		_resta(rid, R.grow(g), R.grow(c.contorno_d), c.contorno_c)

static func _borde(rid: RID, R: Rect2, c: Computo) -> void:
	var b := c.borde
	if b[0] + b[1] + b[2] + b[3] <= 0.0: return
	var L := [Rect2(R.position, Vector2(R.size.x, b[0])), Rect2(R.end.x - b[1], R.position.y + b[0], b[1], R.size.y - b[0] - b[2]), Rect2(R.position.x, R.end.y - b[2], R.size.x, b[2]), Rect2(R.position.x, R.position.y + b[0], b[3], R.size.y - b[0] - b[2])]
	for i in 4:
		var r: Rect2 = L[i]
		if b[i] <= 0.0 or c.borde_s[i] == "none" or r.size.x <= 0 or r.size.y <= 0: continue
		var k := _col(c.borde_c[i])
		if k.a <= 0.0: continue
		var hor := i % 2 == 0
		match c.borde_s[i]:
			"dashed", "dotted":
				var d: float = maxf(3.0, b[i] * 3.0)
				var x := 0.0
				var largo := r.size.x if hor else r.size.y
				while x < largo:
					var m := minf(d, largo - x)
					RenderingServer.canvas_item_add_rect(rid, Rect2(r.position + (Vector2(x, 0) if hor else Vector2(0, x)), Vector2(m, r.size.y) if hor else Vector2(r.size.x, m)), k)
					x += d * 1.8
			"double":
				var g := maxf(1.0, floorf(b[i] / 3.0))
				if hor:
					RenderingServer.canvas_item_add_rect(rid, Rect2(r.position, Vector2(r.size.x, g)), k)
					RenderingServer.canvas_item_add_rect(rid, Rect2(r.position.x, r.end.y - g, r.size.x, g), k)
				else:
					RenderingServer.canvas_item_add_rect(rid, Rect2(r.position, Vector2(g, r.size.y)), k)
					RenderingServer.canvas_item_add_rect(rid, Rect2(r.end.x - g, r.position.y, g, r.size.y), k)
			_: RenderingServer.canvas_item_add_rect(rid, r, k)

static func _capa(rid: RID, R: Rect2, q: Dictionary) -> void:
	if R.size.x < 1 or R.size.y < 1: return
	var m := Color.WHITE
	if q.tipo == "img":
		var t: Texture2D = q.img.textura() if q.img else null
		if t: RenderingServer.canvas_item_add_texture_rect(rid, R, t.get_rid(), true, m)
		return
	var z := R.size
	if q.tam:
		var a: PackedStringArray = Array(Selector._parte(q.tam, " "))
		z = Vector2(Medida.de(Medida.pon(a[0], q.em), R.size.x), Medida.de(Medida.pon(a[a.size() - 1], q.em), R.size.y))
	var t := Fondos.textura(q, z)
	if q.tam and not q.una:
		var i: Image = Fondos.textura(q, z).get_image()
		if i.get_size() != Vector2i(z.round()):
			i = i.duplicate()
			i.resize(maxi(1, int(z.x + 0.5)), maxi(1, int(z.y + 0.5)), Image.INTERPOLATE_NEAREST)
			var k: String = "t" + q.txt + str(z)
			t = Fondos._t.get(k) if Fondos._t.has(k) else ImageTexture.create_from_image(i)
			Fondos._t[k] = t
		RenderingServer.canvas_item_add_texture_rect(rid, R, t.get_rid(), true, m)
		return
	var o := Vector2.ZERO
	if q.una:
		var a: PackedStringArray = q.pos.split(" ", false)
		for i in 2:
			var s := a[i] if i < a.size() else "50%"
			if s == "center": s = "50%"
			o[i] = (R.size[i] - z[i]) * s.to_float() / 100.0 if s.ends_with("%") else 0.0
	RenderingServer.canvas_item_add_texture_rect(rid, Rect2(R.position + o, z), t.get_rid(), false, m)

static func _sombra(rid: RID, R: Rect2, q: Array) -> void:
	var A := Rect2(R.position + Vector2(q[0], q[1]), R.size).grow(q[3])
	if q[2] <= 2.0:
		_resta(rid, A, R, q[4])
		return
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.shadow_color = Color(q[4], q[4].a * 0.8)
	s.shadow_size = int(q[2] * 0.7)
	s.draw(rid, A)

static func _dentro(rid: RID, I: Rect2, q: Array) -> void:
	var c := _col(q[4])
	if q[2] <= 2.0:
		_resta(rid, I, Rect2(I.position + Vector2(q[0], q[1]), I.size).grow(-q[3]), c)
		return
	# Sombra difusa pegada a un canto (el lomo de los cuadernos)
	var borde: float = absf(q[0]) + q[3]
	var fin: float = borde + q[2] / 2.0
	var a: float = clampf(fin / q[2], 0, 1)
	var c0 := Color(c, c.a * a)
	var c1 := Color(c, 0)
	var x0 := I.position.x if q[0] > 0 else I.end.x
	var x1 := x0 + fin * signf(q[0])
	RenderingServer.canvas_item_add_polygon(rid, PackedVector2Array([Vector2(x0, I.position.y), Vector2(x1, I.position.y), Vector2(x1, I.end.y), Vector2(x0, I.end.y)]), PackedColorArray([c0, c1, c1, c0]))

static func _poligono(e: El, rid: RID, R: Rect2) -> void:
	var c := e.cs
	if c.borde[0] > 0.0: # solo las esquinas del marco
		var l := 1.1 * Medida.rem
		var g: float = c.borde[0]
		var k := _col(c.borde_c[0])
		for i in 2:
			var x := R.position.x if i == 0 else R.end.x - l
			RenderingServer.canvas_item_add_rect(rid, Rect2(x, R.position.y, l, g), k)
			RenderingServer.canvas_item_add_rect(rid, Rect2(x, R.end.y - g, l, g), k)
			RenderingServer.canvas_item_add_rect(rid, Rect2(R.position.x if i == 0 else R.end.x - g, R.position.y, g, R.size.y), k)
		return
	var P := PackedVector2Array()
	var U := PackedVector2Array()
	for t in Selector._parte(c.recorte.substr(8).trim_suffix(")"), ","):
		var a := Selector._parte(t, " ")
		var v := Vector2(Medida.de(Medida.pon(a[0], c.cuerpo), R.size.x), Medida.de(Medida.pon(a[1], c.cuerpo), R.size.y))
		P.append(R.position + v)
		U.append(v / R.size.max(Vector2.ONE))
	if c.capas: RenderingServer.canvas_item_add_polygon(rid, P, PackedColorArray([Color.WHITE]), U, Fondos.textura(c.capas[0], R.size).get_rid())
	elif c.fondo.a > 0.0: RenderingServer.canvas_item_add_polygon(rid, P, PackedColorArray([_col(c.fondo)]))

static func _control(e: El, rid: RID, R: Rect2) -> void:
	if e.type == "range":
		var a := float(JS.num(e.min_)) if e.min_ != null else 0.0
		var z := float(JS.num(e.max_)) if e.max_ != null else 100.0
		var k := clampf((float(JS.num(e.value)) - a) / maxf(0.0001, z - a), 0, 1)
		var t := Dom.body.classList.contains("touch")
		var w := (1.9 * Medida.rem if t else 0.95 * e.cs.cuerpo)
		var h := (2.4 * Medida.rem if t else 1.6 * e.cs.cuerpo)
		var r := Rect2(R.position.x + (R.size.x - w) * k, R.get_center().y - h / 2.0, w, h)
		RenderingServer.canvas_item_add_rect(rid, r, Color("0b0608"))
		RenderingServer.canvas_item_add_rect(rid, r.grow(-3), Color("c08a3e"))
		RenderingServer.canvas_item_add_rect(rid, Rect2(r.position + Vector2(3, 3), Vector2(2, r.size.y - 6)), Color("ffdc92"))
	elif e.type != "checkbox":
		var c := e.cs
		var f := c.fuente()
		var z := c.cuerpo_i()
		var t: String = JS.s(e.value)
		if e.type == "password": t = "•".repeat(t.length())
		var x = R.position.x + c.borde[3] + c.relleno[3]
		var y := R.position.y + (R.size.y + f.get_ascent(z) - f.get_descent(z)) / 2.0
		f.draw_string(rid, Vector2(x, y), t if t else Idioma.t(JS.s(e.placeholder)), HORIZONTAL_ALIGNMENT_LEFT, -1, z, _col(c.color if t else Color(c.color, 0.5)))
		if Dom.activeElement == e: RenderingServer.canvas_item_add_rect(rid, Rect2(x + f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x + 1, y - f.get_ascent(z), 2, f.get_height(z)), _col(c.color))

static func _texto(e: El, rid: RID, p: Vector2) -> void:
	for l in e.lineas:
		var c: Computo = l[5]
		if c.oculta: continue
		var q := (p + Vector2(l[2], l[3])).round()
		if l.size() > 6:
			var R := Rect2(q, Vector2(l[4], l[6]))
			if c.fondo.a > 0.0: RenderingServer.canvas_item_add_rect(rid, R, _col(c.fondo))
			for k in c.capas: _capa(rid, R, k)
			_borde(rid, R, c)
			continue
		var f := c.fuente()
		var z := c.cuerpo_i()
		var op := 1.0
		for i in range(c.sombras_txt.size() - 1, -1, -1):
			var s: Array = c.sombras_txt[i]
			var k: Color = s[4]
			if s[2] > 0.0:
				for g in [1.0, 0.5]: f.draw_string_outline(rid, q + Vector2(s[0], s[1]), l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, z, maxi(1, int(s[2] * g * 1.4)), Color(k, k.a * 0.3))
			else: f.draw_string(rid, q + Vector2(s[0], s[1]), l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, z, k)
		f.draw_string(rid, q, l[1], HORIZONTAL_ALIGNMENT_LEFT, -1, z, _col(Color(c.color, c.color.a * op)))
		if c.tachado != null: RenderingServer.canvas_item_add_rect(rid, Rect2(q.x, q.y - f.get_ascent(z) * 0.32, l[4], 2), c.tachado)
