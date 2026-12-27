class_name Hojas
extends RefCounted
## Hoja de estilos: qué reglas tocan a cada pieza y en qué quedan. Sale de css/*.css con Migration_Tools/css2json.js.

const RUTA := "res://data/interfaz/estilos.json"
const BLOQUES := ["html", "body", "div", "section", "nav", "p", "h1", "h2", "h3", "h4", "h5", "ul", "ol", "li", "header", "footer", "aside", "figure", "figcaption", "form", "fieldset", "main"]
static var ATRIBUTOS: Array = []
static var reglas: Array = []
static var cuadros := {}
static var _por_id := {}
static var _por_cl := {}
static var _por_tag := {}
static var _todas: Array = []
static var _ps := { "before": [], "after": [] }
static var _cache := {}
static var _datos: Array = [] ## [atributo, clave en dataset]

static func carga() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RUTA))
	ATRIBUTOS = d.attrs
	for a in ATRIBUTOS: if a.begins_with("data-"): _datos.append(El._dato(a))
	cuadros = d.cuadros
	reglas = d.reglas
	for i in reglas.size():
		var r: Dictionary = reglas[i]
		var c: Dictionary = r.s[0][1]
		if c.has("el"): _ps[c.el].append(i)
		elif c.has("id"): _por_id.get_or_add(c.id, []).append(i)
		elif c.has("cls"): _por_cl.get_or_add(c.cls[0], []).append(i)
		elif c.has("tag"): _por_tag.get_or_add(c.tag, []).append(i)
		else: _todas.append(i)
	medios()

## Vuelve a mirar los @media: al cambiar el tamaño de la ventana
static func medios() -> void:
	_cache.clear()
	var ya := {}
	for r in reglas:
		if r.has("m"): r.on = ya.get_or_add(r.m, Dom.media(r.m))
		else: r.on = true
static func olvida() -> void: _cache.clear()

static func _firma(e: El, pc: Computo) -> String:
	var t := str(pc.n) + e.tag + "#" + e.id + "." + " ".join(e.classList.l)
	if e.attrs.has("hidden"): t += "|h"
	if e.attrs.has("disabled"): t += "|d"
	if e.checked: t += "|c"
	if e.attrs.has("type"): t += e.attrs.type
	if e.attrs.has("aria-disabled"): t += "|a" + str(e.attrs["aria-disabled"])
	if e.attrs.get("aria-label") == "": t += "|l"
	if e.dataset: for k in _datos: if e.dataset.has(k): t += "|" + k + "=" + str(e.dataset[k])
	if Dom.activeElement == e: t += "|f"
	elif Dom.activeElement and e.contains(Dom.activeElement): t += "|w"
	if e in Dom.encima: t += "|o"
	if Dom.pulsado and e.contains(Dom.pulsado): t += "|p"
	if e.children_.is_empty(): t += "|e"
	var p := e.padre()
	if p and p.children_.size() < 400:
		var a: El = null
		for h in p.children_:
			if h == e: break
			if h.tag == "#": continue
			a = h
			var l = h.classList.l
			if l and (l.has("stamp") or l.has("cinta")): t += "|~"
		if a: t += "|+" + a.tag + a.id
		else: t += "|1"
	return t

static func viste(e: El, pc: Computo) -> Computo:
	var guarda: bool = e.style.p.is_empty() and not e.id in ["talk", "goal", "caption"] and e.tag != "html" and e.tag != "h2" and e.pseudo == ""
	var k := ""
	if guarda:
		k = _firma(e, pc)
		var r = _cache.get(k)
		if r: return r
	var D := {}
	var I := {}
	var L := _cand(e)
	for i in L:
		var r: Dictionary = reglas[i]
		if not r.on or not Selector.casa(r.s, 0, e): continue
		D.merge(r.d, true)
		if r.has("i"): I.merge(r.i, true)
	D.merge(e.style.p, true)
	D.merge(I, true)
	if e.attrs.has("hidden"): D["display"] = "none"
	var c := computa(e.tag, D, pc)
	if e.tag == "input" and e.type in ["checkbox", "range"] and c.display == "inline": c.display = "inline-block"
	if guarda:
		if _cache.size() > 4000: _cache.clear()
		_cache[k] = c
	return c

static func _cand(e: El) -> Array:
	var l := _todas.duplicate()
	l.append_array(_por_tag.get(e.tag, []))
	if e.attrs.has("id"): l.append_array(_por_id.get(e.attrs.id, []))
	for c in e.classList.l: l.append_array(_por_cl.get(c, []))
	l.sort()
	return l

## ::before y ::after
static func viste_pseudo(e: El, q: String) -> Computo:
	var D := {}
	for i in _ps[q]:
		var r: Dictionary = reglas[i]
		if not r.on: continue
		var s: Array = r.s
		if _casa_ps(s, e): D.merge(r.d, true)
	if not D.has("content"): return null
	var c := computa("span", D, e.cs)
	c.contenido = String(D.content).trim_prefix("\"").trim_suffix("\"")
	return c
static func _casa_ps(s: Array, e: El) -> bool:
	var c: Dictionary = s[0][1].duplicate()
	c.erase("el")
	var t := [[s[0][0], c]]
	t.append_array(s.slice(1))
	return Selector.casa(t, 0, e)

static var _var_re: RegEx = RegEx.create_from_string("var\\((--[\\w-]+)\\s*(?:,\\s*((?:[^()]|\\([^()]*\\))*))?\\)")
static func _vars(v: String, m: Dictionary) -> String:
	var tope := 0
	while v.contains("var(") and tope < 9:
		tope += 1
		var q := _var_re.search(v)
		if q == null: break
		var x = m.get(q.get_string(1))
		v = v.substr(0, q.get_start()) + (str(x) if x != null else q.get_string(2)) + v.substr(q.get_end())
	return v

static func computa(tag: String, D: Dictionary, pc: Computo) -> Computo:
	var c := Computo.new()
	if pc: c.hereda(pc)
	if tag in BLOQUES: c.display = "block"
	elif tag in ["button", "input", "select", "canvas", "img"]: c.display = "inline-block"
	match tag:
		"b", "strong": c.peso = 700
		"i", "em": c.cursiva = true
		"small": c.cuerpo *= 0.83
		"button", "select": c.sin_corte = tag == "select"
		"script", "style", "option": c.display = "none"
	var prop := {}
	for k in D: if k.begins_with("--"): prop[k] = D[k]
	if prop:
		c.vars = c.vars.duplicate()
		for k in prop: c.vars[k] = _vars(str(prop[k]), c.vars)
	var S := {}
	for k in D:
		var v = D[k]
		if not v is String: v = str(v)
		S[k] = _vars(v, c.vars) if v.contains("var(") else v
	# La letra, lo primero: de ella salen los «em»
	if S.has("font-family") and S["font-family"] != "inherit": c.familia = S["font-family"]
	if S.has("font-size"): c.cuerpo = Medida.de(Medida.pon(S["font-size"], pc.cuerpo if pc else 16.0), pc.cuerpo if pc else 16.0)
	if S.has("font-weight"): c.peso = 700 if S["font-weight"] == "bold" else int(S["font-weight"])
	if S.has("font-style"): c.cursiva = S["font-style"] == "italic"
	var em := c.cuerpo
	if tag == "html": Medida.rem = em
	if S.has("line-height"):
		var v: String = S["line-height"]
		c.interlinea = 0.0
		c.inter_f = 0.0
		if v.is_valid_float(): c.inter_f = v.to_float()
		elif v != "normal": c.interlinea = Medida.de(Medida.pon(v, em), em)
	if c.inter_f > 0.0: c.interlinea = c.inter_f * em
	if S.has("color"): c.color = tinta(S.color, c.color)
	for k in S:
		var v: String = S[k]
		match k:
			"display": c.display = v
			"position": c.position = v
			"top": c.lados[0] = _aut(v, em)
			"right": c.lados[1] = _aut(v, em)
			"bottom": c.lados[2] = _aut(v, em)
			"left": c.lados[3] = _aut(v, em)
			"width": c.ancho = _aut(v, em)
			"height": c.alto = _aut(v, em)
			"min-width": c.min_w = _aut(v, em)
			"max-width": c.max_w = _aut(v, em)
			"min-height": c.min_h = _aut(v, em)
			"max-height": c.max_h = _aut(v, em)
			"margin-top": c.margen[0] = _aut(v, em)
			"margin-right": c.margen[1] = _aut(v, em)
			"margin-bottom": c.margen[2] = _aut(v, em)
			"margin-left": c.margen[3] = _aut(v, em)
			"padding-top": c.relleno_[0] = Medida.pon(v, em)
			"padding-right": c.relleno_[1] = Medida.pon(v, em)
			"padding-bottom": c.relleno_[2] = Medida.pon(v, em)
			"padding-left": c.relleno_[3] = Medida.pon(v, em)
			"border-top-width": c.borde[0] = Medida.de(Medida.pon(v, em), 0)
			"border-right-width": c.borde[1] = Medida.de(Medida.pon(v, em), 0)
			"border-bottom-width": c.borde[2] = Medida.de(Medida.pon(v, em), 0)
			"border-left-width": c.borde[3] = Medida.de(Medida.pon(v, em), 0)
			"border-top-color": c.borde_c[0] = tinta(v, c.color)
			"border-right-color": c.borde_c[1] = tinta(v, c.color)
			"border-bottom-color": c.borde_c[2] = tinta(v, c.color)
			"border-left-color": c.borde_c[3] = tinta(v, c.color)
			"border-top-style": c.borde_s[0] = v
			"border-right-style": c.borde_s[1] = v
			"border-bottom-style": c.borde_s[2] = v
			"border-left-style": c.borde_s[3] = v
			"background": _fondo(c, v, em)
			"background-image": if v: c.capas = Fondos.lee(v, em)
			"background-size": if v: for q in c.capas: q.tam = v
			"opacity": c.opacidad = clampf(v.to_float(), 0, 1)
			"transform": c.transform = null if v == "none" or v == "" else Giros.lee(v, em)
			"transform-origin": c.origen_izq = v == "left"
			"box-shadow": c.sombras = _sombras(v, c.color, em)
			"text-shadow": c.sombras_txt = _sombras(v, c.color, em)
			"border-radius": c.radio = [] if v == "0" else _radios(v, em)
			"outline-width": c.contorno = Medida.de(Medida.pon(v, em), 0)
			"outline-color": c.contorno_c = tinta(v, c.color)
			"outline-offset": c.contorno_d = Medida.de(Medida.pon(v, em), 0)
			"overflow":
				c.rueda = v == "auto" or v == "scroll"
				c.recorta = v != "visible"
			"z-index": c.zeta = int(v)
			"visibility": c.oculta = v == "hidden"
			"pointer-events": c.sin_raton = v == "none"
			"image-rendering": c.pixelada = v == "pixelated"
			"white-space": c.sin_corte = v == "nowrap"
			"text-align": c.alinea = v
			"text-decoration": c.tachado = tinta(v.get_slice(" ", 2), c.color) if v.begins_with("line-through") else null
			"float": c.flota = "" if v == "none" else v
			"clear": c.despeja = "" if v == "none" else v
			"flex-grow": c.crece = v.to_float()
			"flex-shrink": c.encoge = v.to_float()
			"flex-basis": c.base = _aut(v, em)
			"flex-direction": c.fila = v == "row"
			"flex-wrap": c.envuelve = v == "wrap"
			"justify-content": c.justifica = v
			"align-items": c.alinea_i = v
			"align-content": c.alinea_c = v
			"justify-items": c.justifica_i = v
			"align-self": c.alinea_s = v
			"row-gap": c.hueco_f = Medida.pon(v, em)
			"column-gap": c.hueco_c = Medida.pon(v, em)
			"grid-template-columns": c.pistas = v
			"grid-column": c.g_col = v
			"grid-row": c.g_fila = v
			"columns": c.columnas = v
			"aspect-ratio": c.aspecto = v.to_float()
			"clip-path": c.recorte = v
			"filter": c.filtro = "" if v == "none" else v
			"animation": c.anima = _anima(v)
			"transition": c.transita = _transita(v)
	if S.has("animation-duration") and c.anima: c.anima[1] = _seg(S["animation-duration"])
	if S.has("transition-duration"): for k in c.transita: c.transita[k] = _seg(S["transition-duration"])
	if S.has("animation-timing-function") and c.anima: c.anima[5] = S["animation-timing-function"]
	if c.position in ["absolute", "fixed"] or c.flota:
		if c.display == "inline" or c.display == "inline-block": c.display = "block"
		elif c.display == "inline-flex": c.display = "flex"
	return c

static func _aut(v: String, em: float): return null if v == "auto" or v == "none" or v == "" else Medida.pon(v, em)
static func tinta(v: String, act: Color) -> Color:
	if v == "currentColor" or v == "inherit": return act
	return Lienzo.color(v)
static func _radios(v: String, em: float) -> Array:
	var p := v.split(" ", false)
	var r := []
	for i in 4: r.append(Medida.de(Medida.pon(p[i % p.size()], em), 0))
	return r
static func _seg(t: String) -> float: return t.trim_suffix("ms").to_float() / 1000.0 if t.ends_with("ms") else t.trim_suffix("s").to_float()

static func _fondo(c: Computo, v: String, em: float) -> void:
	c.capas = []
	c.fondo = Color(0, 0, 0, 0)
	if v == "none" or v == "": return
	if v.begins_with("#") or v == "transparent" or v.begins_with("rgb"): c.fondo = Lienzo.color(v)
	else: c.capas = Fondos.lee(v, em)

## [dx, dy, difuminado, extiende, color, dentro]
static func _sombras(v: String, act: Color, em: float) -> Array:
	var r := []
	if v == "none": return r
	for s in Selector._parte(v, ","):
		var n := []
		var col := act
		var dentro := false
		for t in Selector._parte(s, " "):
			if t == "inset": dentro = true
			elif t.begins_with("#") or t.begins_with("rgb") or t == "currentColor": col = tinta(t, act)
			else: n.append(Medida.de(Medida.pon(t, em), 0))
		while n.size() < 4: n.append(0.0)
		r.append([n[0], n[1], n[2], n[3], col, dentro])
	return r

## [nombre, dura, espera, veces, alterna, ritmo, se queda]
static func _anima(v: String) -> Array:
	if v == "none" or v == "": return []
	var r := ["", 0.0, 0.0, 1.0, false, "ease", false]
	var t := false
	for p in Selector._parte(v, " "):
		if p[0] in ".0123456789" and p.ends_with("s"):
			r[2 if t else 1] = _seg(p)
			t = true
		elif p.is_valid_float(): r[3] = p.to_float()
		elif p == "infinite": r[3] = INF
		elif p == "alternate": r[4] = true
		elif p in ["both", "forwards"]: r[6] = true
		elif p in ["ease", "linear", "ease-in-out", "ease-in", "ease-out", "step-end"] or p.begins_with("cubic"): r[5] = p
		else: r[0] = p
	return r
static func _transita(v: String) -> Dictionary:
	var r := {}
	for p in Selector._parte(v, ","):
		var q = p.split(" ", false)
		if q.size() > 1 and q[0] in ["opacity", "transform"]: r[q[0]] = _seg(q[1])
	return r
