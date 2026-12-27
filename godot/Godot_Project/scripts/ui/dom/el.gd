class_name El
extends RefCounted
## Una pieza de la interfaz (botón, texto, lista, lienzo...). Forma un árbol que se viste con data/interfaz/estilos.json,
## se coloca con Maqueta y se dibuja con PintaDom. Tiene los mismos nombres que usaba la interfaz original.

const VARIOS := [&"append", &"prepend", &"replaceChildren", &"after", &"before", &"replaceWith"]
const SUELTAS := ["br", "img", "input", "hr", "link", "meta"]

var tag := "div"
var txt := "" ## solo en los trozos de texto (tag «#»)
var children_: Array = [] ## todos los hijos, texto incluido
var attrs := {}
var dataset := {}
var style := Estilo.new(self)
var classList := Clases.new(self)
var _padre: WeakRef
var oyentes := {}
var vale = "" ## valor de los controles
var checked := false:
	set(v):
		if checked != v:
			checked = v
			sucio()

# Lienzo (solo «canvas»)
var ox := 0
var oy := 0
var flat = null
var _lienzo = null
var brillo = null ## [por, mas]: el dibujo se enseña más encendido de lo que está guardado (Luz.brillo)
var _w := 300
var _h := 150
var directo_ := false ## se pinta en la tarjeta en cada fotograma (la partida), no punto a punto

# Lo que calculan la hoja de estilos y la maqueta
var cs: Computo
var antes: El ## ::before
var despues: El ## ::after
var pseudo := ""
var x := 0.0 ## respecto a la caja del padre
var y := 0.0
var w := 0.0
var h := 0.0
var lineas: Array = [] ## texto ya partido: [pieza, texto, x, y, ancho, computo]
var alto_dentro := 0.0
var ancho_dentro := 0.0
var scrollTop := 0.0:
	set(v):
		v = clampf(v, 0.0, maxf(0.0, alto_dentro - h))
		if v != scrollTop:
			scrollTop = v
			Dom.corre(self)
var scrollLeft := 0.0:
	set(v):
		v = clampf(v, 0.0, maxf(0.0, ancho_dentro - w))
		if v != scrollLeft:
			scrollLeft = v
			Dom.corre(self)
var rid: RID
var rid_dentro: RID ## recorta
var rid_corre: RID ## lo que se desplaza
var rid_barra: RID
var vuelta := 0 ## última pasada en la que se dibujó
var anim := {} ## animación en marcha
var trans := {} ## cambios suaves de opacidad y sitio
var reinicia := false
var firma := 0

func _init(t: String = "div", texto: String = "") -> void:
	tag = t
	txt = texto

func _notification(q: int) -> void:
	if q == NOTIFICATION_PREDELETE:
		for r in [rid, rid_dentro, rid_corre, rid_barra]: if r.is_valid(): RenderingServer.free_rid(r)

func sucio() -> void: Dom.toca(self)
func movido() -> void: Dom.descoloca(self)

# ---- Identidad ----
var tagName: String:
	get: return tag.to_upper()
var id: String:
	get: return attrs.get("id", "")
	set(v):
		attrs["id"] = v
		if isConnected: Dom.apunta(self)
		sucio()
var className: String:
	get: return " ".join(classList.l)
	set(v): classList.pon(v)
var type: String:
	get: return attrs.get("type", "")
	set(v): attrs["type"] = v; sucio()
var title: String:
	get: return attrs.get("title", "")
	set(v): attrs["title"] = v
var hidden: bool:
	get: return attrs.has("hidden")
	set(v): _marca("hidden", v)
var disabled: bool:
	get: return attrs.has("disabled")
	set(v): _marca("disabled", v)
var tabIndex: int:
	get: return int(attrs.get("tabindex", 0 if tag in ["button", "input", "select"] else -1))
	set(v): attrs["tabindex"] = str(v)
var min_: Variant:
	get: return attrs.get("min")
	set(v): attrs["min"] = v
var max_: Variant:
	get: return attrs.get("max")
	set(v): attrs["max"] = v
var step: Variant:
	get: return attrs.get("step")
	set(v): attrs["step"] = v
var placeholder: Variant:
	get: return attrs.get("placeholder", "")
	set(v): attrs["placeholder"] = v; movido()
var maxLength: Variant:
	get: return attrs.get("maxlength", 0)
	set(v): attrs["maxlength"] = v
var href: Variant:
	get: return attrs.get("href", "")
	set(v): attrs["href"] = v
var value: Variant:
	get:
		if tag == "select" and vale is String and vale == "" and children_.size(): return children[0].value
		if tag == "option" and vale is String and vale == "": return attrs.get("value", textContent)
		return vale
	set(v):
		v = JS.s(v) if tag != "option" else v
		if not JS.eq(vale, v):
			vale = v
			movido()
var valueAsNumber: float:
	get: return float(JS.num(vale))
var selected: bool:
	get: return padre() != null and padre().value == value
	set(v): if v and padre(): padre().value = value
var options: Array:
	get: return children
var selectedIndex: int:
	get:
		for i in children.size(): if children[i].value == value: return i
		return -1
	set(i): value = children[i].value

func _marca(n: String, v) -> void:
	if attrs.has(n) == JS.t(v): return
	if JS.t(v): attrs[n] = ""
	else: attrs.erase(n)
	sucio()
func getAttribute(n):
	if n.begins_with("data-"): return JS.s(dataset[_dato(n)]) if dataset.has(_dato(n)) else null
	if n == "class": return className
	return attrs.get(n)
func hasAttribute(n) -> bool: return getAttribute(n) != null
func setAttribute(n, v = "") -> void:
	v = JS.s(v)
	if n == "class": className = v
	elif n == "id": id = v
	elif n == "style": style.cssText = v
	elif n == "value": attrs[n] = v; vale = v
	elif n == "checked": checked = true
	elif n.begins_with("data-"): dataset[_dato(n)] = v
	elif attrs.get(n) != v:
		attrs[n] = v
		if n in Hojas.ATRIBUTOS or n == "disabled": sucio()
func removeAttribute(n) -> void:
	if n.begins_with("data-"): dataset.erase(_dato(n))
	elif attrs.erase(n): sucio()
func toggleAttribute(n, v = null) -> void: _marca(n, not attrs.has(n) if v == null else v)
static func _dato(n: String) -> String:
	var p := n.substr(5).split("-")
	for i in range(1, p.size()): p[i] = p[i].capitalize()
	return "".join(p)

# ---- Árbol ----
func padre() -> El: return _padre.get_ref() if _padre else null
var parentElement: El:
	get: return padre()
var parentNode: El:
	get: return padre()
var offsetParent: El:
	get: return padre() if isConnected and visible_() else null
var children: Array:
	get: return children_.filter(func(c): return c.tag != "#")
var childNodes: Array:
	get: return children_
var lastChild: El:
	get: return children_[-1] if children_ else null
var firstChild: El:
	get: return children_[0] if children_ else null
var firstElementChild: El:
	get:
		for c in children_: if c.tag != "#": return c
		return null
var lastElementChild: El:
	get:
		for i in range(children_.size() - 1, -1, -1): if children_[i].tag != "#": return children_[i]
		return null
var nextElementSibling: El:
	get: return _hermano(1)
var previousElementSibling: El:
	get: return _hermano(-1)
var isConnected: bool:
	get:
		var e: El = self
		while e:
			if e == Dom.documentElement: return true
			e = e.padre()
		return false

func _hermano(d: int) -> El:
	var p := padre()
	if p == null: return null
	var l := p.children
	var i := l.find(self) + d
	return l[i] if i >= 0 and i < l.size() else null
func visible_() -> bool:
	var e: El = self
	while e:
		if e.cs == null or e.cs.display == "none": return e == Dom.documentElement
		e = e.padre()
	return true

func _nodo(q): return q if q is El else El.new("#", JS.s(q))
func _mete(i: int, l: Array) -> void:
	for q in l:
		if q == null: q = "null"
		var n: El = _nodo(q)
		var p := n.padre()
		if p:
			var j := p.children_.find(n)
			if j >= 0:
				p.children_.remove_at(j)
				if p == self and j < i: i -= 1
		children_.insert(i, n)
		n._padre = weakref(self)
		i += 1
	if isConnected:
		for q in l: if q is El: Dom.apunta(q)
	sucio()
func append(...l: Array) -> void: _mete(children_.size(), l)
func appendChild(n): append(n); return n
func prepend(...l: Array) -> void: _mete(0, l)
func insertBefore(n, r): _mete(children_.find(r) if r else children_.size(), [n]); return n
func after(...l: Array) -> void: if padre(): padre()._mete(padre().children_.find(self) + 1, l)
func before(...l: Array) -> void: if padre(): padre()._mete(padre().children_.find(self), l)
func replaceWith(...l: Array) -> void:
	var p := padre()
	if p == null: return
	var i := p.children_.find(self)
	remove()
	p._mete(i, l)
func replaceChildren(...l: Array) -> void:
	_vacia()
	_mete(0, l)
func remove() -> void:
	var p := padre()
	if p == null: return
	p.children_.erase(self)
	_padre = null
	Dom.suelta(self)
	p.sucio()
func removeChild(n): n.remove(); return n
func _vacia() -> void:
	var l := children_
	children_ = []
	for c in l:
		c._padre = null
		Dom.suelta(c)
func contains(o) -> bool:
	while o:
		if o == self: return true
		o = o.padre()
	return false
func cloneNode(todo = false) -> El:
	var e := El.new(tag, txt)
	e.attrs = attrs.duplicate()
	e.dataset = dataset.duplicate()
	e.classList.l = classList.l.duplicate()
	e.style.p = style.p.duplicate()
	if tag == "canvas":
		e.width = width
		e.height = height
	if todo: for c in children_: e.append(c.cloneNode(true))
	return e

var textContent: Variant:
	get:
		if tag == "#": return txt
		var t := ""
		for c in children_: t += c.textContent
		return t
	set(v):
		v = "" if v == null else JS.s(v)
		if tag == "#":
			txt = v
			movido()
			return
		if children_.size() == 1 and children_[0].tag == "#" and v != "":
			if children_[0].txt != v:
				children_[0].txt = v
				movido()
			return
		if children_.is_empty() and v == "": return
		_vacia()
		if v != "": _mete(0, [v])
		else: sucio()
var innerText: Variant:
	get: return textContent
	set(v): textContent = v
var innerHTML: String:
	get: return ""
	set(v):
		_vacia()
		_mete(0, Html.lee(v))
var outerHTML: String:
	get: return "<" + tag + ">"

func querySelectorAll(q) -> Array:
	var s := Selector.lee(q)
	var r := []
	_busca(s, r, false)
	return r
func querySelector(q) -> El:
	if q.begins_with("#") and q.substr(1).is_valid_identifier() and isConnected:
		var e = Dom.getElementById(q.substr(1))
		return e if e and contains(e) else null
	var r := []
	_busca(Selector.lee(q), r, true)
	return r[0] if r else null
func _busca(s: Array, r: Array, uno: bool) -> void:
	for c in children_:
		if c.tag == "#": continue
		if Selector.casa_alguno(s, c):
			r.append(c)
			if uno: return
		c._busca(s, r, uno)
		if uno and r: return
func matches(q) -> bool: return Selector.casa_alguno(Selector.lee(q), self)
func closest(q) -> El:
	var s := Selector.lee(q)
	var e: El = self
	while e:
		if Selector.casa_alguno(s, e): return e
		e = e.padre()
	return null

# ---- Sucesos ----
var onclick: Variant:
	set(f): _on("click", f)
	get: return oyentes.get("on_click")
var oninput: Variant:
	set(f): _on("input", f)
	get: return oyentes.get("on_input")
var onchange: Variant:
	set(f): _on("change", f)
	get: return oyentes.get("on_change")
var onfocus: Variant:
	set(f): _on("focus", f)
	get: return oyentes.get("on_focus")
var onblur: Variant:
	set(f): _on("blur", f)
	get: return oyentes.get("on_blur")
var onmouseenter: Variant:
	set(f): _on("mouseenter", f)
	get: return oyentes.get("on_mouseenter")
var onpointerdown: Variant:
	set(f): _on("pointerdown", f)
	get: return oyentes.get("on_pointerdown")
var onkeydown: Variant:
	set(f): _on("keydown", f)
	get: return oyentes.get("on_keydown")
var onsubmit: Variant:
	set(f): _on("submit", f)
	get: return oyentes.get("on_submit")
func _on(n: String, f) -> void:
	var v = oyentes.get("on_" + n)
	if v is Callable: removeEventListener(n, v)
	oyentes["on_" + n] = f
	if f is Callable: addEventListener(n, f)
func addEventListener(n, f, _o = null) -> void:
	if f is Callable: oyentes.get_or_add(n, []).append(f)
func removeEventListener(n, f, _o = null) -> void: if oyentes.has(n): oyentes[n].erase(f)
func dispatchEvent(e) -> bool:
	e.target = self if e.target == null else e.target
	var q: El = self
	while q:
		e.currentTarget = q
		for f in q.oyentes.get(e.type, []).duplicate(): JS.v_(f, [e])
		if e.parado or not e.bubbles: break
		q = q.padre()
	if e.bubbles and not e.parado and self != Dom.ventana:
		for f in Dom.ventana.oyentes.get(e.type, []).duplicate(): JS.v_(f, [e])
	return not e.defaultPrevented
func click() -> void: if not disabled: Dom.pulsa(self)
func focus(o = null) -> void: Dom.enfoca(self, o)
func blur() -> void: if Dom.activeElement == self: Dom.enfoca(null)
func select() -> void: pass
func setPointerCapture(_i) -> void: Dom.agarrado = self
func releasePointerCapture(_i) -> void: if Dom.agarrado == self: Dom.agarrado = null
func requestFullscreen(_o = null): Dom.pantalla_completa(true); return null

# ---- Medidas ----
func _coloca() -> void: Dom.al_dia()
var offsetWidth: float:
	get: _coloca(); return w
var offsetHeight: float:
	get: _coloca(); return h
var offsetTop: float:
	get: _coloca(); return y
var offsetLeft: float:
	get: _coloca(); return x
var clientWidth: float:
	get: _coloca(); return w - (cs.borde[1] + cs.borde[3] if cs else 0.0)
var clientHeight: float:
	get: _coloca(); return h - (cs.borde[0] + cs.borde[2] if cs else 0.0)
var scrollHeight: float:
	get: _coloca(); return maxf(alto_dentro, h)
var scrollWidth: float:
	get: _coloca(); return maxf(ancho_dentro, w)
func caja() -> Rect2:
	var t := matriz()
	return t * Rect2(0, 0, w, h)
## De la caja de la pieza a la ventana
func matriz() -> Transform2D:
	var t := propia()
	var p := padre()
	var e: El = self
	while p:
		if e.cs and e.cs.position == "fixed": break
		t = p.propia() * Transform2D(0, Vector2(-p.scrollLeft, -p.scrollTop)) * t
		e = p
		p = p.padre()
	return t
func propia() -> Transform2D:
	var t := Transform2D(0, Vector2(x, y))
	if cs and (cs.transform or anim or trans): t = t * PintaDom.giro(self)
	return t
## La caja sin contar los giros ni las entradas en marcha
func caja_quieta() -> Dictionary:
	_coloca()
	var t := Vector2(x, y)
	var p := padre()
	while p:
		t += Vector2(p.x - p.scrollLeft, p.y - p.scrollTop)
		p = p.padre()
	return { left = t.x, top = t.y, width = w, height = h }
func getBoundingClientRect() -> Dictionary:
	_coloca()
	var r := caja()
	return { x = r.position.x, y = r.position.y, left = r.position.x, top = r.position.y, right = r.end.x, bottom = r.end.y, width = r.size.x, height = r.size.y }
func getClientRects() -> Array: return [getBoundingClientRect()] if visible_() else []
func calculado() -> Dictionary:
	_coloca()
	if cs == null: return {}
	return { paddingTop = JS.s(cs.relleno[0]) + "px", paddingRight = JS.s(cs.relleno[1]) + "px", paddingBottom = JS.s(cs.relleno[2]) + "px", paddingLeft = JS.s(cs.relleno[3]) + "px", display = cs.display, color = cs.color.to_html(), fontSize = JS.s(cs.cuerpo) + "px" }
func scrollIntoView(_o = null) -> void:
	_coloca()
	var p := padre()
	var r := Rect2(x, y, w, h)
	while p:
		if p.cs and p.cs.rueda:
			if p.alto_dentro > p.h:
				if r.position.y < p.scrollTop: p.scrollTop = r.position.y
				elif r.end.y > p.scrollTop + p.h: p.scrollTop = r.end.y - p.h
			if p.ancho_dentro > p.w:
				if r.position.x < p.scrollLeft: p.scrollLeft = r.position.x
				elif r.end.x > p.scrollLeft + p.w: p.scrollLeft = r.end.x - p.w
			r.position -= Vector2(p.scrollLeft, p.scrollTop)
		r.position += Vector2(p.x, p.y)
		p = p.padre()
func scrollTo(a, b = null) -> void:
	if a is Dictionary:
		if a.has("top"): scrollTop = a.top
		if a.has("left"): scrollLeft = a.left
	else:
		scrollLeft = a
		scrollTop = b
func scrollBy(a, b = null) -> void:
	if a is Dictionary: scrollTo({ left = scrollLeft + a.get("left", 0), top = scrollTop + a.get("top", 0) })
	else: scrollTo(scrollLeft + a, scrollTop + b)
func animate(_a = null, _b = null): return null

# ---- Lienzo ----
var width: int:
	get: return _w
	set(v): _talla(int(v), _h)
var height: int:
	get: return _h
	set(v): _talla(_w, int(v))
var naturalWidth: int:
	get: return _w
var naturalHeight: int:
	get: return _h
func _talla(a: int, b: int) -> void:
	_w = maxi(0, a)
	_h = maxi(0, b)
	if _lienzo: _lienzo.talla(_w, _h)
	if cs: movido()
func getContext(_t = "2d", _o = null):
	if _t != "2d": return null
	if _lienzo == null:
		if directo_: _lienzo = LienzoPantalla.new(self)
		else: _lienzo = Lienzo.new(self)
		_lienzo.talla(_w, _h)
	return _lienzo
func imagen() -> Image:
	if _w < 1 or _h < 1: return null
	return getContext().img
func textura() -> Texture2D:
	if _w < 1 or _h < 1: return null
	return getContext().textura()
static var _por_dir := {}
static var _n_dir := 0
## Dirección para usar el lienzo como fondo: url(lienzo:N)
func toDataURL(_t = null, _q = null) -> String:
	_n_dir += 1
	_por_dir["lienzo:" + str(_n_dir)] = self
	return "lienzo:" + str(_n_dir)
static func de_dir(u: String): return _por_dir.get(u)

## Datos que las pantallas cuelgan de una pieza (sync, ayuda...)
var _suyo := {}
func _get(n: StringName): return _suyo.get(n)
func _set(n: StringName, v) -> bool:
	_suyo[n] = v
	return true
## Pone al día el rótulo de un mando de las opciones
func sync():
	if _suyo.has(&"sync"): return _suyo[&"sync"].call()
