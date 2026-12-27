class_name Maqueta
extends RefCounted
## Coloca las piezas: bloques con texto corrido y flotantes, filas y columnas flexibles, rejillas y piezas absolutas.
## Todas las cajas se miden por fuera del borde. x, y son respecto a la caja del padre.

static var _max := {}
static var _min := {}
static var _abs: Array = [] ## pila de listas: absolutas pendientes de su contenedor

static var _corridas := {} ## con desplazamiento: el tope se mira al acabar, porque a media cuenta la caja mide otra cosa
static func acaba() -> void:
	for e in _corridas:
		e.scrollTop = e.scrollTop
		e.scrollLeft = e.scrollLeft
	_corridas.clear()
static func empieza() -> void:
	_max.clear()
	_min.clear()
	_abs.clear()

static func _fuera_de_flujo(e: El) -> bool: return e.cs.position == "absolute" or e.cs.position == "fixed"
static func _en_linea(e: El) -> bool: return e.cs.display.begins_with("inline") and e.cs.flota == ""

## Hijos que ocupan sitio (con ::before y ::after)
static func _hijos(e: El) -> Array:
	var r := []
	if e.antes: r.append(e.antes)
	for c in e.children_: if c.tag == "#" or (c.cs and c.cs.display != "none"): r.append(c)
	if e.despues: r.append(e.despues)
	return r

static func _pb(c: Computo) -> Vector2: return Vector2(c.relleno[1] + c.relleno[3] + c.borde[1] + c.borde[3], c.relleno[0] + c.relleno[2] + c.borde[0] + c.borde[2])
static func _rell(c: Computo, base: float) -> void: for i in 4: c.relleno[i] = Medida.de(c.relleno_[i], base)
static func _mg(c: Computo, i: int, base: float) -> float: return 0.0 if c.margen[i] == null else Medida.de(c.margen[i], base)

# ---- Anchos naturales ----
static func ancho_max(e: El) -> float: return _natural(e, true)
static func ancho_min(e: El) -> float: return _natural(e, false)
static func _pct(v) -> bool: return v is Array
static func _natural(e: El, mx: bool) -> float:
	var m := _max if mx else _min
	var r = m.get(e)
	if r != null: return r
	var c := e.cs
	_rell(c, 0.0)
	if c.ancho != null and not _pct(c.ancho): r = Medida.de(c.ancho, 0.0)
	elif e.tag == "canvas" or e.tag == "img": r = (e._w if mx or c.ancho == null else 0) + _pb(c).x if c.alto == null or _pct(c.alto) or e._h == 0 else (Medida.de(c.alto, 0.0) - _pb(c).y) * e._w / e._h + _pb(c).x
	elif e.tag == "input": r = (13.0 if e.type == "checkbox" else c.cuerpo * 12.0) + _pb(c).x
	elif e.tag == "select":
		r = 0.0
		for o in e.children: r = maxf(r, Letras.ancho_t(c, Idioma.t(o.textContent)))
		r += _pb(c).x + c.cuerpo * 1.4
	else: r = _nat_dentro(e, mx) + _pb(c).x
	if c.max_w != null and not _pct(c.max_w): r = minf(r, Medida.de(c.max_w, 0.0))
	if c.min_w != null and not _pct(c.min_w): r = maxf(r, Medida.de(c.min_w, 0.0))
	m[e] = r
	return r

static func _nat_dentro(e: El, mx: bool) -> float:
	var c := e.cs
	var L := _hijos(e).filter(func(q): return q.tag == "#" or not _fuera_de_flujo(q))
	if c.display.ends_with("flex") or c.display == "grid": L = L.filter(func(q): return q.tag != "#" or q.txt.strip_edges() != "")
	if c.display.ends_with("flex"):
		var r := 0.0
		var g := Medida.de(c.hueco_c, 0.0)
		for q in L:
			var a := _nat_hijo(q, c, mx)
			if c.fila and (mx or not c.envuelve): r += a + (g if r > 0.0 else 0.0)
			else: r = maxf(r, a)
		return r
	if c.display == "grid":
		var t := _pistas(c, 0.0, L.size())
		var g := Medida.de(c.hueco_c, 0.0)
		var an := []
		an.resize(t.size())
		an.fill(0.0)
		var pl := _reparte(L, t.size())
		for i in L.size():
			var p: Array = pl[i]
			var a := _nat_hijo(L[i], c, mx)
			if p[2] == 1: an[p[1]] = maxf(an[p[1]], a)
			else:
				var ya = g * (p[2] - 1)
				for k in p[2]: ya += an[p[1] + k]
				if a > ya: for k in p[2]: an[p[1] + k] += (a - ya) / p[2]
		var s := g * (t.size() - 1)
		for i in t.size():
			var f := float(t[i][0]) if t[i][0] is float else 0.0
			s += maxf(an[i] if t[i][0] == null or t[i][2] > 0.0 else 0.0, maxf(f, t[i][1] if mx and t[i][1] is float else 0.0))
		return s
	# Bloque: lo más ancho de sus líneas
	var tope := 0.0
	var lin := 0.0
	for q in L:
		if q.tag == "#" or _en_linea(q):
			if mx:
				lin += _nat_linea(q, c, true)
				tope = maxf(tope, lin)
			else: tope = maxf(tope, _nat_linea(q, c, false))
			if q.tag == "br": lin = 0.0
		else:
			if q.cs.flota: lin += _nat_hijo(q, c, mx) if mx else 0.0
			else: lin = 0.0
			tope = maxf(tope, maxf(lin, _nat_hijo(q, c, mx)))
	return tope
static func _nat_hijo(q: El, c: Computo, mx: bool) -> float:
	if q.tag == "#": return _nat_linea(q, c, mx)
	if _en_linea(q) and q.cs.display == "inline" and q.tag != "canvas" and not c.display.ends_with("flex") and c.display != "grid": return _nat_linea(q, c, mx)
	return _natural(q, mx) + _mg(q.cs, 1, 0.0) + _mg(q.cs, 3, 0.0)
static func _nat_linea(q: El, c: Computo, mx: bool) -> float:
	if q.tag == "#":
		var t := _junta(_txt(q))
		if mx or c.sin_corte:
			t = t.strip_edges() if q.padre() and q.padre().children_.size() == 1 else t
			var u := Letras.ancho_t(c, t)
			if c.sin_corte or not t.contains(" "): return u
			var suma := 0.0 # palabra a palabra, como luego se parte
			for p in t.split(" "): suma += Letras.ancho_t(c, p) if p else 0.0
			return maxf(u, suma + t.count(" ") * Letras.ancho_t(c, " "))
		var r := 0.0
		for p in t.split(" ", false): r = maxf(r, Letras.ancho_t(c, p))
		return r
	if q.cs.display != "inline" or q.tag == "canvas": return _nat_hijo(q, c, mx)
	if q.pseudo and q.cs.contenido: return Letras.ancho_t(q.cs, q.cs.contenido)
	var s := 0.0
	for h in _hijos(q):
		if h.tag != "#" and _fuera_de_flujo(h): continue
		if h.tag != "#" and not _en_linea(h): s = maxf(s, _nat_hijo(h, q.cs, mx))
		elif mx: s += _nat_linea(h, q.cs, true)
		else: s = maxf(s, _nat_linea(h, q.cs, false))
	return s + q.cs.relleno[1] + q.cs.relleno[3] + _mg(q.cs, 1, 0.0) + _mg(q.cs, 3, 0.0)

static var _esp: RegEx = RegEx.create_from_string("[ \\n\\t\\r]+")
static var _jt := {}
## Lo que se lee, en el idioma elegido. El diálogo y las cinemáticas llegan ya traducidos y a medio escribir
const DICHO := ["talkText", "cineText"]
static func _txt(q: El) -> String:
	if not Idioma.ingles: return q.txt
	var p := q.padre()
	return q.txt if p and p.attrs.get("id", "") in DICHO else Idioma.t(q.txt)
static func _junta(t: String) -> String:
	if not (t.contains("  ") or t.contains("\n") or t.contains("\t")): return t
	var r = _jt.get(t)
	if r == null:
		r = _esp.sub(t, " ", true)
		_jt[t] = r
	return r

# ---- Una caja ----
static func _tope_w(c: Computo, w: float, base: float) -> float:
	if c.max_w != null and not (base < 0.0 and _pct(c.max_w)): w = minf(w, Medida.de(c.max_w, base))
	if c.min_w != null: w = maxf(w, Medida.de(c.min_w, maxf(0.0, base)))
	return w
static func _tope_h(c: Computo, h: float, base: float) -> float:
	if c.max_h != null and not (base < 0.0 and _pct(c.max_h)): h = minf(h, Medida.de(c.max_h, base))
	if c.min_h != null: h = maxf(h, Medida.de(c.min_h, maxf(0.0, base)))
	return h

## aw, ah: hueco disponible (ah < 0 si no se sabe). fw, fh: medida impuesta (o -1). llena: ocupa todo el ancho si no dice otra cosa
static func coloca(e: El, aw: float, ah: float, fw := -1.0, fh := -1.0, llena := false) -> void:
	var c := e.cs
	_rell(c, aw)
	var pb := _pb(c)
	var h := fh
	if h < 0.0 and c.alto != null and not (_pct(c.alto) and ah < 0.0): h = Medida.de(c.alto, ah)
	var w := fw
	if w < 0.0:
		if c.ancho != null: w = Medida.de(c.ancho, aw)
		elif c.aspecto > 0.0 and h >= 0.0: w = h * c.aspecto
		elif e.tag in ["canvas", "img", "input", "select"]:
			if e.tag == "canvas" and h >= 0.0 and e._h: w = (h - pb.y) * e._w / e._h + pb.x
			else: w = ancho_max(e)
		elif llena: w = aw - _mg(c, 1, aw) - _mg(c, 3, aw)
		else: w = minf(ancho_max(e), maxf(aw - _mg(c, 1, aw) - _mg(c, 3, aw), ancho_min(e)))
		w = _tope_w(c, w, aw)
	w = maxf(w, pb.x)
	if h >= 0.0 and fh < 0.0: h = _tope_h(c, h, ah)
	if h < 0.0 and c.aspecto > 0.0: h = _tope_h(c, w / c.aspecto, ah)
	e.w = w
	e.lineas = []
	var pos = c.position != "static" or c.transform or c.filtro.begins_with("drop")
	if pos: _abs.append([])
	var iw := w - pb.x
	var ih := h - pb.y if h >= 0.0 else -1.0
	var ch := 0.0
	match e.tag:
		"canvas", "img": ch = iw * e._h / maxf(1.0, e._w)
		"input", "select":
			ch = c.linea()
			for q in [e.antes, e.despues]: if q and _fuera_de_flujo(q): _aparta(q, 0, 0)
		_:
			if c.display.ends_with("flex"): ch = _flex(e, iw, ih)
			elif c.display == "grid": ch = _rejilla(e, iw, ih)
			elif c.columnas: ch = _columnas(e, iw)
			else: ch = _flujo(e, iw, ih)
	if h < 0.0:
		h = _tope_h(c, ch + pb.y, ah)
		# Al toparse con el máximo, lo flexible se reparte otra vez con el alto ya sabido
		if h < ch + pb.y - 0.5 and c.display.ends_with("flex") and not c.fila: ch = _flex(e, iw, h - pb.y)
		elif h > ch + pb.y + 0.5 and c.display.ends_with("flex") and c.fila and not c.envuelve: _flex(e, iw, h - pb.y)
		elif h > ch + pb.y + 0.5 and e.tag == "button" and c.display in ["block", "inline-block"]: _baja(e, (h - ch - pb.y) / 2.0)
	elif e.tag == "button" and c.display in ["block", "inline-block"] and h > ch + pb.y + 0.5: _baja(e, (h - ch - pb.y) / 2.0)
	e.h = h
	e.alto_dentro = ch + pb.y - c.borde[0] - c.borde[2] if e.children_ else h
	if pos: _cierra(e)
	var dw := w
	if c.recorta:
		for q in e.children_: if q.tag != "#" and q.cs and q.cs.display != "none":
			dw = maxf(dw, q.x + q.w + (c.relleno[1] if q.cs.position != "absolute" else 0.0))
			if q.cs.position != "fixed": e.alto_dentro = maxf(e.alto_dentro, q.y + q.h)
	e.ancho_dentro = dw
	if e.scrollTop > 0.0 or e.scrollLeft > 0.0: _corridas[e] = true

static func _baja(e: El, d: float) -> void:
	for l in e.lineas: l[3] += d
	for q in e.children_: if q.tag != "#" and q.cs and not _fuera_de_flujo(q): q.y += d

## Sitio de las absolutas, cuando su contenedor ya mide
static func _cierra(e: El) -> void:
	var l: Array = _abs.pop_back()
	var i := 0
	while i < l.size():
		var q: El = l[i]
		i += 1
		if q.cs.position == "fixed" and e.tag != "html" and not _abs.is_empty():
			_abs[-1].append(q)
			continue
		var o := Vector2.ZERO # del padre de la pieza a este contenedor
		var p := q.padre()
		while p and p != e:
			o += Vector2(p.x, p.y)
			p = p.padre()
		var c := q.cs
		var W = e.w - e.cs.borde[1] - e.cs.borde[3]
		var H = e.h - e.cs.borde[0] - e.cs.borde[2]
		var ox: float = e.cs.borde[3]
		var oy: float = e.cs.borde[0]
		if c.position == "fixed":
			W = Dom.innerWidth
			H = Dom.innerHeight
			ox = 0.0
			oy = 0.0
		var T = null if c.lados[0] == null else Medida.de(c.lados[0], H)
		var R = null if c.lados[1] == null else Medida.de(c.lados[1], W)
		var B = null if c.lados[2] == null else Medida.de(c.lados[2], H)
		var L = null if c.lados[3] == null else Medida.de(c.lados[3], W)
		var fw := -1.0
		var fh := -1.0
		if c.ancho == null and L != null and R != null and q.tag != "canvas": fw = _tope_w(c, maxf(0.0, W - L - R - _mg(c, 1, W) - _mg(c, 3, W)), W)
		if c.alto == null and T != null and B != null: fh = _tope_h(c, maxf(0.0, H - T - B - _mg(c, 0, W) - _mg(c, 2, W)), H)
		_abs.append([])
		var hueco: float = W - (L if L != null else 0.0) - (R if R != null else 0.0)
		coloca(q, hueco if c.ancho == null else W, H, fw, fh)
		l.append_array(_abs.pop_back())
		var X := q.x + o.x
		var Y := q.y + o.y
		if L != null: X = ox + L + _mg(c, 3, W)
		elif R != null: X = ox + W - R - q.w - _mg(c, 1, W)
		else: X += _mg(c, 3, W)
		if T != null: Y = oy + T + _mg(c, 0, W)
		elif B != null: Y = oy + H - B - q.h - _mg(c, 2, W)
		else: Y += _mg(c, 0, W)
		if L != null and R != null and c.margen[3] == null and c.margen[1] == null: X = ox + L + (W - L - R - q.w) / 2.0
		q.x = X - o.x
		q.y = Y - o.y
static func _aparta(q: El, x: float, y: float) -> void:
	q.x = x
	q.y = y
	if _abs: _abs[-1].append(q)
	else: _abs.append([q])

static func _relativa(q: El, iw: float) -> void:
	if q.cs.position != "relative": return
	if q.cs.lados[3] != null: q.x += Medida.de(q.cs.lados[3], iw)
	elif q.cs.lados[1] != null: q.x -= Medida.de(q.cs.lados[1], iw)
	if q.cs.lados[0] != null: q.y += Medida.de(q.cs.lados[0], 0.0)
	elif q.cs.lados[2] != null: q.y -= Medida.de(q.cs.lados[2], 0.0)

# ---- Bloques, texto y flotantes ----
static func _flujo(e: El, iw: float, ih: float) -> float:
	var c := e.cs
	var ox: float = c.borde[3] + c.relleno[3]
	var oy: float = c.borde[0] + c.relleno[0]
	var y := 0.0
	var mb := 0.0 # margen pendiente
	var fl: Array = [] # flotantes: [izquierda?, borde, arriba, abajo]
	var tira: Array = []
	if e.pseudo and c.contenido: tira.append(["t", c, c.contenido])
	for q in _hijos(e):
		if q.tag == "#":
			_trocea(_txt(q), c, tira)
			continue
		if _fuera_de_flujo(q):
			_aparta(q, ox, oy + y)
			continue
		if _en_linea(q):
			_en_tira(q, iw, tira)
			continue
		if tira:
			y = _lineas(e, tira, iw, y + mb, ox, oy, fl)
			mb = 0.0
			tira = []
		if q.cs.despeja:
			for f in fl: if q.cs.despeja == "both" or (q.cs.despeja == "left") == f[0]: y = maxf(y, f[3] - mb)
		if q.cs.flota:
			coloca(q, iw, ih)
			var izq: bool = q.cs.flota == "left"
			var fy := y + mb
			for f in fl: fy = maxf(fy, f[2])
			var an = q.w + _mg(q.cs, 1, iw) + _mg(q.cs, 3, iw)
			var b := _banda(fl, fy, 1.0, iw)
			while b[1] - b[0] < an and b[2] < INF:
				fy = b[2]
				b = _banda(fl, fy, 1.0, iw)
			q.x = ox + (b[0] + _mg(q.cs, 3, iw) if izq else b[1] - an + _mg(q.cs, 3, iw))
			q.y = oy + fy + _mg(q.cs, 0, iw)
			fl.append([izq, b[0] + an if izq else b[1] - an, fy, fy + q.h + _mg(q.cs, 0, iw) + _mg(q.cs, 2, iw)])
			continue
		var mt := _mg(q.cs, 0, iw)
		y += maxf(mb, mt) if mb >= 0.0 and mt >= 0.0 else mb + mt
		if y < 0.0 and false: y = 0.0
		var b2 := _banda(fl, y, 1.0, iw)
		# Lo que recorta o es flexible no se mete debajo de un flotante
		if fl and (q.cs.recorta or q.cs.display != "block"):
			coloca(q, b2[1] - b2[0], ih, -1.0, -1.0, true)
			q.x = ox + b2[0] + _mg(q.cs, 3, iw)
		else:
			_flot = _baja_f(fl, y) if fl else []
			coloca(q, iw, ih, -1.0, -1.0, q.tag != "button" and q.cs.display != "inline-block")
			_flot = []
			var ml := _mg(q.cs, 3, iw)
			if q.cs.margen[3] == null: ml = maxf(0.0, (iw - q.w - _mg(q.cs, 1, iw)) / (2.0 if q.cs.margen[1] == null else 1.0))
			q.x = ox + ml
		q.y = oy + y
		_relativa(q, iw)
		y += q.h
		mb = _mg(q.cs, 2, iw)
	if tira:
		y = _lineas(e, tira, iw, y + mb, ox, oy, fl)
		mb = 0.0
	y += mb
	if c.recorta or c.position != "static" or c.flota: for f in fl: y = maxf(y, f[3])
	return y
static var _flot: Array = [] ## flotantes del padre que invaden el bloque que se está colocando
static func _baja_f(fl: Array, y: float) -> Array: return fl.filter(func(f): return f[3] > y).map(func(f): return [f[0], f[1], f[2] - y, f[3] - y])

## Hueco libre entre flotantes a una altura: [izquierda, derecha, hasta dónde]
static func _banda(fl: Array, y: float, h: float, iw: float) -> Array:
	var a := 0.0
	var b := iw
	var s := INF
	for f in fl:
		if f[3] <= y or f[2] >= y + h: continue
		if f[0]: a = maxf(a, f[1])
		else: b = minf(b, f[1])
		s = minf(s, f[3])
	return [a, b, s]

static func _trocea(t: String, c: Computo, r: Array) -> void:
	t = _junta(t)
	if c.sin_corte:
		if t.begins_with(" "): r.append(["e", c])
		var u := t.strip_edges()
		if u: r.append(["t", c, u])
		if t.ends_with(" ") and u: r.append(["e", c])
		return
	var p := t.split(" ")
	for i in p.size():
		if i > 0: r.append(["e", c])
		if p[i] != "": r.append(["t", c, p[i]])

static func _en_tira(q: El, iw: float, r: Array) -> void:
	if q.tag == "br":
		r.append(["n", q.cs])
		return
	if q.cs.display == "inline" and q.tag != "canvas":
		_rell(q.cs, iw)
		q.w = 0.0
		q.h = 0.0
		r.append(["a", q, _mg(q.cs, 3, iw) + q.cs.relleno[3] + q.cs.borde[3]])
		if q.pseudo and q.cs.contenido: _trocea(q.cs.contenido, q.cs, r)
		for h in _hijos(q):
			if h.tag == "#": _trocea(_txt(h), q.cs, r)
			elif _fuera_de_flujo(h): _aparta(h, 0, 0)
			else: _en_tira(h, iw, r)
		r.append(["z", q, _mg(q.cs, 1, iw) + q.cs.relleno[1] + q.cs.borde[1]])
		return
	coloca(q, iw, -1.0)
	r.append(["c", q, q.w + _mg(q.cs, 1, iw) + _mg(q.cs, 3, iw)])

static func _sube(q: El) -> float: ## línea base de una caja, desde arriba
	if q.lineas: return q.lineas[0][3]
	for h in q.children_:
		if h.tag != "#" and h.cs and h.cs.display != "none" and not _fuera_de_flujo(h) and h.tag != "canvas":
			var b := _sube(h)
			if b >= 0.0: return h.y + b
	return -1.0

static func _lineas(e: El, tira: Array, iw: float, y: float, ox: float, oy: float, fl: Array) -> float:
	var c := e.cs
	if _flot: fl = fl + _flot
	var lh := c.linea()
	var i := 0
	var n := tira.size()
	while i < n:
		while i < n and tira[i][0] == "e": i += 1
		if i >= n: break
		var b := _banda(fl, y, lh, iw)
		var ini := i
		var x := 0.0
		var ancho: float = b[1] - b[0]
		var fin := -1 # último corte posible
		var x_fin := 0.0
		var salto := false
		while i < n:
			var t: Array = tira[i]
			match t[0]:
				"n":
					salto = true
					fin = i
					x_fin = x
					break
				"e":
					fin = i
					x_fin = x
					x += Letras.ancho_t(t[1], " ")
				"t": x += Letras.ancho_t(t[1], t[2])
				_:
					if t[0] == "c" and i > ini and (tira[i - 1][0] == "c" or t[1].tag != "canvas"):
						fin = i
						x_fin = x
					x += t[2]
			if x > ancho + 0.6 and fin > ini and not (c.sin_corte):
				break
			i += 1
		if i >= n:
			fin = n
			x_fin = x
			while fin > ini and tira[fin - 1][0] == "e":
				fin -= 1
				x_fin -= Letras.ancho_t(tira[fin][1], " ")
		elif not salto and b[2] < INF and fin <= ini and x > ancho:
			y = b[2]
			i = ini
			continue
		var H := _pone(e, tira, ini, fin, x_fin, b, y, ox, oy)
		y += H
		i = fin + (1 if salto or (fin < n and tira[fin][0] == "e") else 0)
		if fin == ini and not salto: i = ini + 1
	return y

## Escribe una línea y devuelve lo que mide de alto
static func _pone(e: El, tira: Array, a: int, z: int, largo: float, b: Array, y: float, ox: float, oy: float) -> float:
	var c := e.cs
	var f := c.fuente()
	var lh := c.linea()
	var alto := f.get_ascent(c.cuerpo_i())
	var bajo := f.get_descent(c.cuerpo_i())
	var sube := alto + (lh - alto - bajo) / 2.0
	var cae := lh - sube
	for i in range(a, z):
		var t: Array = tira[i]
		if t[0] == "t":
			var q: Computo = t[1]
			if q == c: continue
			var fa := q.fuente().get_ascent(q.cuerpo_i())
			var l := q.linea()
			var s := fa + (l - fa - q.fuente().get_descent(q.cuerpo_i())) / 2.0
			sube = maxf(sube, s)
			cae = maxf(cae, l - s)
		elif t[0] == "c":
			var q: El = t[1]
			var s := _sube(q)
			if s < 0.0 or q.tag == "canvas": s = q.h
			sube = maxf(sube, s + _mg(q.cs, 0, 0.0))
			cae = maxf(cae, q.h - s + _mg(q.cs, 2, 0.0))
	var x: float = b[0]
	if c.alinea == "center": x += maxf(0.0, (b[1] - b[0] - largo) / 2.0)
	elif c.alinea == "right": x += maxf(0.0, b[1] - b[0] - largo)
	var yb := oy + y + sube
	var ult = null
	var ab: Array = []
	for i in range(a, z):
		var t: Array = tira[i]
		match t[0]:
			"e":
				var w := Letras.ancho_t(t[1], " ")
				if ult != null and ult[5] == t[1]:
					ult[1] += " "
					ult[4] += w
				x += w
			"t":
				var w := Letras.ancho_t(t[1], t[2])
				if ult != null and ult[5] == t[1]:
					ult[1] += t[2]
					ult[4] += w
				else:
					ult = [null, t[2], ox + x, yb, w, t[1]]
					e.lineas.append(ult)
				x += w
			"c":
				var q: El = t[1]
				var s := _sube(q)
				if s < 0.0 or q.tag == "canvas": s = q.h
				q.x = ox + x + _mg(q.cs, 3, 0.0)
				q.y = yb - s
				_en_su_padre(e, q)
				_relativa(q, 0.0)
				x += t[2]
				ult = null
			"a":
				ab.append([t[1], x])
				x += t[2]
				ult = null
			"z":
				var q: El = t[1]
				var x0: float = b[0]
				for k in ab: if k[0] == q: x0 = k[1]
				_raya(e, q, ox + x0, ox + x + t[2], yb)
				x += t[2]
				ab = ab.filter(func(k): return k[0] != q)
				ult = null
	for k in ab: _raya(e, k[0], ox + k[1], ox + x, yb)
	return sube + cae
## Lo colocado dentro de una pieza en línea se guarda respecto a esa pieza
static func _en_su_padre(e: El, q: El) -> void:
	var p := q.padre()
	while p and p != e:
		if p.w > 0.0 or p.h > 0.0:
			q.x -= p.x
			q.y -= p.y
		p = p.padre()
## Fondo o subrayado de una pieza en línea, tramo a tramo
static func _raya(e: El, q: El, x0: float, x1: float, yb: float) -> void:
	var c := q.cs
	if c.capas or c.fondo.a > 0.0 or c.borde[2] > 0.0 or c.borde[0] > 0.0:
		var f := c.fuente()
		var a = f.get_ascent(c.cuerpo_i()) + c.relleno[0] + c.borde[0]
		e.lineas.push_front([q, "", x0, yb - a, x1 - x0, c, a + f.get_descent(c.cuerpo_i()) + c.relleno[2] + c.borde[2]])

static func _columnas(e: El, iw: float) -> float:
	var c := e.cs
	var g := Medida.de(c.hueco_c, iw)
	var p := c.columnas.split(" ")
	var an := Medida.de(Medida.pon(p[1], c.cuerpo), iw)
	var n := clampi(int((iw + g) / (an + g)), 1, int(p[0]))
	var w := (iw - g * (n - 1)) / n
	var L := _hijos(e).filter(func(q): return q.tag != "#")
	var tot := 0.0
	var mayor := 0.0
	for q in L:
		coloca(q, w, -1.0, -1.0, -1.0, true)
		tot += q.h
		mayor = maxf(mayor, q.h)
	var H := maxf(mayor, tot / n)
	while true: # el alto más pequeño con el que caben en n columnas
		var k := 1
		var y := 0.0
		for q in L:
			if y > 0.0 and y + q.h > H + 0.5:
				k += 1
				y = 0.0
			y += q.h
		if k <= n: break
		H += 6.0
	var x := 0.0
	var y := 0.0
	var alto := 0.0
	for q in L:
		if y > 0.0 and y + q.h > H + 0.5:
			x += w + g
			y = 0.0
		q.x = c.borde[3] + c.relleno[3] + x
		q.y = c.borde[0] + c.relleno[0] + y
		y += q.h
		alto = maxf(alto, y)
	return alto

# ---- Filas y columnas flexibles ----
static func _flex(e: El, iw: float, ih: float) -> float:
	var c := e.cs
	var ox: float = c.borde[3] + c.relleno[3]
	var oy: float = c.borde[0] + c.relleno[0]
	var L := []
	e.lineas = []
	for q in _hijos(e):
		if q.tag == "#":
			if q.txt.strip_edges() == "": continue
			# Texto suelto: se envuelve en una caja sin nombre
			var s: El = q.get_meta("caja") if q.has_meta("caja") else El.new("span")
			q.set_meta("caja", s)
			s.cs = Computo.new()
			s.cs.hereda(c)
			s.cs.display = "block"
			s.children_ = [q]
			s._padre = weakref(e)
			L.append(s)
		elif _fuera_de_flujo(q): _aparta(q, ox, oy)
		else: L.append(q)
	var sueltas := L.filter(func(q): return q.tag == "span" and q.children_.size() == 1 and q.children_[0].tag == "#" and q.children_[0].has_meta("caja") and q.children_[0].get_meta("caja") == q)
	var r := _flex_f(e, L, iw, ih, ox, oy) if c.fila else _flex_c(e, L, iw, ih, ox, oy)
	for s in sueltas:
		for l in s.lineas: e.lineas.append([l[0], l[1], l[2] + s.x, l[3] + s.y, l[4], l[5]])
	return r

static func _ali(c: Computo, q: El) -> String:
	var a := q.cs.alinea_s if q.cs.alinea_s else c.alinea_i
	return "stretch" if a == "normal" else a

static func _flex_f(_e: El, L: Array, iw: float, ih: float, ox: float, oy: float) -> float:
	var c := _e.cs
	var g := Medida.de(c.hueco_c, iw)
	var gf := Medida.de(c.hueco_f, maxf(0.0, ih))
	var b := []
	for q in L: # tamaño de partida, sin contar márgenes
		_rell(q.cs, iw)
		var k: Computo = q.cs
		var v := 0.0
		if k.base != null: v = maxf(Medida.de(k.base, iw), _pb(k).x)
		elif k.ancho != null: v = Medida.de(k.ancho, iw)
		elif k.aspecto > 0.0 and k.alto != null and not _pct(k.alto): v = Medida.de(k.alto, 0.0) * k.aspecto
		else: v = ancho_max(q)
		b.append(v)
	var filas := []
	var act := []
	var s := 0.0
	for i in L.size():
		var v := _tope_w(L[i].cs, b[i], iw) + _mg(L[i].cs, 1, iw) + _mg(L[i].cs, 3, iw)
		if c.envuelve and act and s + g + v > iw + 0.5:
			filas.append(act)
			act = []
			s = 0.0
		s += v + (g if act else 0.0)
		act.append(i)
	if act: filas.append(act)
	var y := 0.0
	for F in filas:
		var W := _estira(F.map(func(i): return L[i]), F.map(func(i): return b[i]), iw - g * (F.size() - 1), iw)
		var alto := 0.0
		var sube := 0.0
		for j in F.size():
			var q: El = L[F[j]]
			coloca(q, iw, ih, W[j])
			alto = maxf(alto, q.h + _mg(q.cs, 0, iw) + _mg(q.cs, 2, iw))
			if _ali(c, q) == "baseline": sube = maxf(sube, maxf(_sube(q), 0.0) + _mg(q.cs, 0, iw))
		if filas.size() == 1 and ih >= 0.0: alto = ih if not c.envuelve or ih > alto else alto
		var libre = iw - g * (F.size() - 1)
		var autos := 0
		for j in F.size():
			var k: Computo = L[F[j]].cs
			libre -= W[j] + _mg(k, 1, iw) + _mg(k, 3, iw)
			autos += int(k.margen[1] == null) + int(k.margen[3] == null)
		var hu := maxf(0.0, libre) / autos if autos else 0.0
		var x := 0.0
		var ent := 0.0
		if not autos and libre > 0.0 or (c.justifica in ["center", "flex-end"] and not autos):
			match c.justifica:
				"center": x = libre / 2.0
				"flex-end", "end": x = libre
				"space-between": if F.size() > 1: ent = libre / (F.size() - 1)
		for j in F.size():
			var q: El = L[F[j]]
			var k: Computo = q.cs
			x += hu if k.margen[3] == null else _mg(k, 3, iw)
			q.x = ox + x
			var mt := _mg(k, 0, iw)
			var mb := _mg(k, 2, iw)
			var a := _ali(c, q)
			if a == "stretch" and k.alto == null and k.margen[0] != null and k.margen[2] != null and q.tag != "canvas" and k.aspecto == 0.0:
				var hh := _tope_h(k, alto - mt - mb, ih)
				if absf(hh - q.h) > 0.5: coloca(q, iw, ih, W[j], hh)
				q.y = oy + y + mt
			elif k.margen[0] == null and k.margen[2] == null: q.y = oy + y + maxf(0.0, (alto - q.h) / 2.0)
			elif k.margen[0] == null: q.y = oy + y + alto - q.h - mb
			elif a == "center": q.y = oy + y + (alto - q.h - mt - mb) / 2.0 + mt
			elif a in ["flex-end", "end"]: q.y = oy + y + alto - q.h - mb
			elif a == "baseline": q.y = oy + y + sube - maxf(_sube(q), 0.0)
			else: q.y = oy + y + mt
			_relativa(q, iw)
			x += q.w + (hu if k.margen[1] == null else _mg(k, 1, iw)) + g + ent
		y += alto + gf
	if c.envuelve and ih > 0.0 and filas.size() > 1 and c.alinea_c == "center":
		for q in L: q.y += maxf(0.0, (ih - y + gf) / 2.0)
	return maxf(0.0, y - gf)

## Reparte lo que sobra o falta entre las piezas de una fila
static func _estira(Q: Array, B: Array, hueco: float, iw: float) -> Array:
	var n := Q.size()
	var W := []
	var fijo := []
	for i in n:
		W.append(_tope_w(Q[i].cs, B[i], iw))
		fijo.append(false)
	var mg := 0.0
	for q in Q: mg += _mg(q.cs, 1, iw) + _mg(q.cs, 3, iw)
	var sum := 0.0
	for v in B: sum += v
	var crece := sum + mg < hueco
	for vuelta in n + 1:
		var libre := hueco - mg
		var f := 0.0
		for i in n:
			libre -= W[i] if fijo[i] else B[i]
			if not fijo[i]: f += Q[i].cs.crece if crece else Q[i].cs.encoge * B[i]
		if f <= 0.0: break
		if crece and f < 1.0: libre *= f
		var mal := false
		for i in n:
			if fijo[i]: continue
			var k: Computo = Q[i].cs
			var v: float = B[i] + libre * (k.crece if crece else k.encoge * B[i]) / f
			if (libre > 0.0) != crece: v = B[i]
			var t := _tope_w(k, v, iw)
			if k.min_w == null and not k.recorta: # no encoge por debajo de su contenido
				var m := ancho_min(Q[i])
				if k.ancho != null: m = minf(m, Medida.de(k.ancho, iw))
				if k.max_w != null: m = minf(m, Medida.de(k.max_w, iw))
				t = maxf(t, m)
			if absf(t - v) > 0.01:
				fijo[i] = true
				mal = true
			W[i] = maxf(0.0, t)
		if not mal: break
	return W

static func _flex_c(_e: El, L: Array, iw: float, ih: float, ox: float, oy: float) -> float:
	var c := _e.cs
	var g := Medida.de(c.hueco_f, maxf(0.0, ih))
	var tot := 0.0
	var f := 0.0
	var enc := 0.0
	var B := []
	for q in L:
		var k: Computo = q.cs
		_rell(k, iw)
		var llena = _ali(c, q) == "stretch" and k.ancho == null and k.margen[1] != null and k.margen[3] != null and q.tag != "canvas" and k.aspecto == 0.0
		if k.aspecto > 0.0 and k.base != null and k.ancho == null:
			var hb := _tope_h(k, Medida.de(k.base, maxf(0.0, ih)), ih)
			coloca(q, iw, ih, minf(hb * k.aspecto, _tope_w(k, INF, iw)), hb)
		else: coloca(q, iw, ih, -1.0, -1.0, llena)
		var h = q.h
		if k.base != null and k.aspecto == 0.0 and ih >= 0.0: h = _tope_h(k, maxf(Medida.de(k.base, maxf(0.0, ih)), _pb(k).y), ih)
		B.append(h)
		tot += h + _mg(k, 0, iw) + _mg(k, 2, iw)
		f += k.crece
		enc += k.encoge * h
	tot += g * maxi(0, L.size() - 1)
	var libre := ih - tot if ih >= 0.0 else 0.0
	var H := B.duplicate()
	if libre > 0.5 and f > 0.0:
		for i in L.size(): H[i] = _tope_h(L[i].cs, B[i] + libre * L[i].cs.crece / maxf(1.0, f), ih)
	elif libre < -0.5 and enc > 0.0:
		# Encogen las que pueden: las que recortan bajan hasta cero; las demás no pasan de su contenido
		var falta := -libre
		for vuelta in 4:
			var pes := 0.0
			for i in L.size(): if _baja_hasta(L[i], ih) < H[i]: pes += L[i].cs.encoge * B[i]
			if pes <= 0.0 or falta < 0.5: break
			var quita := falta
			for i in L.size():
				var m := _baja_hasta(L[i], ih)
				if m < H[i]:
					var n: float = maxf(m, H[i] - quita * L[i].cs.encoge * B[i] / pes)
					falta -= H[i] - n
					H[i] = n
	var sobra := ih - g * maxi(0, L.size() - 1) if ih >= 0.0 else 0.0
	var autos := 0
	for i in L.size():
		sobra -= H[i] + _mg(L[i].cs, 0, iw) + _mg(L[i].cs, 2, iw)
		autos += int(L[i].cs.margen[0] == null) + int(L[i].cs.margen[2] == null)
	var hu := maxf(0.0, sobra) / autos if autos and ih >= 0.0 else 0.0
	var y := 0.0
	var ent := 0.0
	if ih >= 0.0 and not autos and sobra > 0.0:
		match c.justifica:
			"center": y = sobra / 2.0
			"flex-end", "end": y = sobra
			"space-between": if L.size() > 1: ent = sobra / (L.size() - 1)
	for i in L.size():
		var q: El = L[i]
		var k: Computo = q.cs
		if absf(H[i] - q.h) > 0.5: coloca(q, iw, ih, H[i] * k.aspecto if k.aspecto > 0.0 else q.w, H[i])
		y += hu if k.margen[0] == null else _mg(k, 0, iw)
		q.y = oy + y
		var ml := _mg(k, 3, iw)
		var mr := _mg(k, 1, iw)
		var a := _ali(c, q)
		if k.margen[3] == null and k.margen[1] == null: q.x = ox + maxf(0.0, (iw - q.w) / 2.0)
		elif k.margen[3] == null: q.x = ox + iw - q.w - mr
		elif a == "center": q.x = ox + (iw - q.w - ml - mr) / 2.0 + ml
		elif a in ["flex-end", "end"]: q.x = ox + iw - q.w - mr
		else: q.x = ox + ml
		_relativa(q, iw)
		y += q.h + (hu if k.margen[2] == null else _mg(k, 2, iw)) + g + ent
	return maxf(0.0, y - g - ent)
static func _baja_hasta(q: El, ih: float) -> float:
	var k := q.cs
	if k.min_h != null: return Medida.de(k.min_h, maxf(0.0, ih))
	if k.recorta: return _pb(k).y
	return q.h

# ---- Rejilla ----
## Pistas de columnas: [mínimo (número o null = contenido), máximo (número o null), fracción]
static func _pistas(c: Computo, iw: float, n: int) -> Array:
	if c.pistas == "": return [[null, null, 0.0]]
	var r := []
	for t in Selector._parte(c.pistas, " "):
		if t.begins_with("repeat("):
			var a := Selector._parte(t.substr(7).trim_suffix(")"), ",")
			var p := _pista(a[1], c, iw)
			var k := 1
			if a[0].is_valid_int(): k = int(a[0])
			else:
				var g := Medida.de(c.hueco_c, iw)
				var m: float = p[0] if p[0] is float else 100.0
				k = maxi(1, int((iw + g + 0.5) / maxf(1.0, m + g)))
				if a[0] == "auto-fit": k = clampi(k, 1, maxi(1, n))
			for i in k: r.append(p.duplicate())
		else: r.append(_pista(t, c, iw))
	return r
static func _pista(t: String, c: Computo, iw: float) -> Array:
	if t.begins_with("minmax("):
		var a := Selector._parte(t.substr(7).trim_suffix(")"), ",")
		var x := _pista(a[1], c, iw)
		return [Medida.de(Medida.pon(a[0], c.cuerpo), iw), x[1], x[2]]
	if t.ends_with("fr"): return [null, null, t.to_float()]
	if t == "auto": return [null, null, 0.0]
	var v := Medida.de(Medida.pon(t, c.cuerpo), iw)
	return [v, v, 0.0]

## Casilla de cada pieza: [fila, columna, ancho, alto]
static func _reparte(L: Array, n: int) -> Array:
	var r := []
	var oc := {}
	var f := 0
	var k := 0
	for q in L:
		var gc: String = q.cs.g_col if q.tag != "#" else ""
		var gf: String = q.cs.g_fila if q.tag != "#" else ""
		var col := -1
		var an := 1
		if gc.begins_with("span"): an = mini(n, int(gc.substr(5)))
		elif gc.contains("/"):
			col = int(gc.get_slice("/", 0)) - 1
			var z := int(gc.get_slice("/", 1))
			an = (n + 1 + z if z < 0 else z - 1) - col
		elif gc != "": col = int(gc) - 1
		var fi := -1
		var al := 1
		if gf.contains("/"):
			fi = int(gf.get_slice("/", 0)) - 1
			al = int(gf.get_slice("/", 1)) - 1 - fi
		an = maxi(1, an)
		if col >= 0:
			if fi < 0:
				if col < k: f += 1
				while _ocupada(oc, f, col, an, al): f += 1
				fi = f
			k = col + an
			f = fi if gf == "" else f
			col = mini(col, maxi(0, n - an))
		else:
			while true:
				if k + an > n:
					k = 0
					f += 1
				if not _ocupada(oc, f, k, an, al): break
				k += 1
			fi = f
			col = k
			k += an
		for a in al: for b in an: oc[Vector2i(fi + a, col + b)] = true
		r.append([fi, col, an, al])
	return r
static func _ocupada(oc: Dictionary, f: int, c: int, an: int, al: int) -> bool:
	for a in al: for b in an: if oc.has(Vector2i(f + a, c + b)): return true
	return false

static func _rejilla(e: El, iw: float, ih: float) -> float:
	var c := e.cs
	var ox: float = c.borde[3] + c.relleno[3]
	var oy: float = c.borde[0] + c.relleno[0]
	var L := []
	for q in _hijos(e):
		if q.tag == "#": continue
		if _fuera_de_flujo(q): _aparta(q, ox, oy)
		else: L.append(q)
	var gc := Medida.de(c.hueco_c, iw)
	var gf := Medida.de(c.hueco_f, maxf(0.0, ih))
	var T := _pistas(c, iw, L.size())
	var n := T.size()
	var P := _reparte(L, n)
	# Columnas
	var W := []
	var tope := []
	for t in T:
		W.append(t[0] if t[0] is float else 0.0)
		tope.append(t[1] if t[1] is float else (INF if t[2] > 0.0 else 0.0))
	for vuelta in 2: # primero las de una columna, luego las que cruzan varias
		for i in L.size():
			var p: Array = P[i]
			if (p[2] == 1) != (vuelta == 0): continue
			var q: El = L[i]
			var mg := _mg(q.cs, 1, iw) + _mg(q.cs, 3, iw)
			if vuelta == 0:
				var t: Array = T[p[1]]
				if t[0] == null: W[p[1]] = maxf(W[p[1]], (0.0 if q.cs.recorta else ancho_min(q)) + mg)
				if t[1] == null and t[2] == 0.0: tope[p[1]] = maxf(tope[p[1]], ancho_max(q) + mg)
			else:
				var fl := false
				for k in p[2]: if T[p[1] + k][2] > 0.0 or T[p[1] + k][0] is float: fl = true
				if fl: continue
				var ya = gc * (p[2] - 1)
				for k in p[2]: ya += tope[p[1] + k]
				var m := ancho_max(q) + mg
				if m > ya: for k in p[2]: tope[p[1] + k] += (m - ya) / p[2]
	var libre := iw - gc * (n - 1)
	for i in n:
		tope[i] = maxf(tope[i], W[i])
		libre -= W[i]
	# Hasta su máximo
	for vuelta in n:
		var q := range(n).filter(func(i): return T[i][2] == 0.0 and tope[i] - W[i] > 0.01)
		if q.is_empty() or libre <= 0.01: break
		var a: float = libre / q.size()
		for i in q:
			var d := minf(a, tope[i] - W[i])
			W[i] += d
			libre -= d
	var fr := 0.0
	for t in T: fr += t[2]
	if fr > 0.0:
		var hueco := libre
		for i in n: if T[i][2] > 0.0: hueco += W[i]
		var suelo := {}
		while true: # ninguna fracción baja de su mínimo
			var u := hueco / maxf(fr, 0.0001)
			var mal := -1
			for i in n: if T[i][2] > 0.0 and not suelo.has(i) and T[i][2] * u < W[i] - 0.01: mal = i
			if mal < 0:
				for i in n: if T[i][2] > 0.0 and not suelo.has(i): W[i] = maxf(0.0, T[i][2] * u)
				break
			suelo[mal] = true
			hueco -= W[mal]
			fr -= T[mal][2]
			if fr <= 0.0: break
	elif libre > 0.5 and c.justifica == "normal":
		var au := range(n).filter(func(i): return T[i][0] == null and T[i][2] == 0.0)
		for i in au: W[i] += libre / au.size()
	var X := [0.0]
	for i in n: X.append(X[-1] + W[i] + gc)
	# Filas
	var nf := 0
	for p in P: nf = maxi(nf, p[0] + p[3])
	var H := []
	H.resize(nf)
	H.fill(0.0)
	var blando := []
	blando.resize(nf)
	blando.fill(true)
	for vuelta in 2:
		for i in L.size():
			var p: Array = P[i]
			if (p[3] == 1) != (vuelta == 0): continue
			var q: El = L[i]
			var k: Computo = q.cs
			var w: float = X[p[1] + p[2]] - X[p[1]] - gc - _mg(k, 1, iw) - _mg(k, 3, iw)
			var est := (c.justifica_i == "stretch" or c.justifica_i == "normal") and k.ancho == null and q.tag != "canvas" and k.margen[1] != null and k.margen[3] != null
			coloca(q, w, ih if nf == 1 and (k.recorta or _pct(k.alto)) else -1.0, _tope_w(k, w, w) if est else -1.0)
			var h := q.h + _mg(k, 0, iw) + _mg(k, 2, iw)
			if vuelta == 0:
				H[p[0]] = maxf(H[p[0]], h)
				if not k.recorta: blando[p[0]] = false
			else:
				var ya = gf * (p[3] - 1)
				for a in p[3]: ya += H[p[0] + a]
				if h > ya: H[p[0] + p[3] - 1] += h - ya
	var sum := gf * maxi(0, nf - 1)
	for h in H: sum += h
	if ih >= 0.0 and nf:
		var d := ih - sum
		if d > 0.0 and c.alinea_c in ["normal", "stretch"]: for i in nf: H[i] += d / nf
		elif d < 0.0:
			var b := range(nf).filter(func(i): return blando[i])
			for i in b: H[i] = maxf(0.0, H[i] + d / b.size())
	sum = gf * maxi(0, nf - 1)
	for h in H: sum += h
	var y0 := (ih - sum) / 2.0 if c.alinea_c == "center" and ih > sum else 0.0
	var x0 := maxf(0.0, (iw - X[-1] + gc) / 2.0) if c.justifica == "center" else 0.0
	var Y := [y0]
	for h in H: Y.append(Y[-1] + h + gf)
	for i in L.size():
		var p: Array = P[i]
		var q: El = L[i]
		var k: Computo = q.cs
		var cw: float = X[p[1] + p[2]] - X[p[1]] - gc
		var ch: float = Y[p[0] + p[3]] - Y[p[0]] - gf
		var mt := _mg(k, 0, iw)
		var mb := _mg(k, 2, iw)
		var a := _ali(c, q)
		if a == "stretch" and k.alto == null and q.tag != "canvas":
			var hh := _tope_h(k, ch - mt - mb, ih)
			if absf(hh - q.h) > 0.5: coloca(q, cw, ch, q.w, hh)
			q.y = oy + Y[p[0]] + mt
		elif a == "center": q.y = oy + Y[p[0]] + (ch - q.h - mt - mb) / 2.0 + mt
		elif a in ["end", "flex-end"]: q.y = oy + Y[p[0]] + ch - q.h - mb
		else: q.y = oy + Y[p[0]] + mt
		var ml := _mg(k, 3, iw)
		if (k.margen[3] == null and k.margen[1] == null) or (c.justifica_i == "center"): q.x = ox + x0 + X[p[1]] + (cw - q.w) / 2.0
		elif k.margen[3] == null: q.x = ox + x0 + X[p[1]] + cw - q.w - _mg(k, 1, iw)
		else: q.x = ox + x0 + X[p[1]] + ml
		_relativa(q, iw)
	return sum
