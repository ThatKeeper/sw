class_name Dom
extends RefCounted
## El árbol de la interfaz: quién hay, qué está enfocado, qué se ha tocado, y cuándo hay que volver a vestir, colocar y pintar.

static var documentElement := El.new("html")
static var body := El.new("body")
static var ventana := El.new("ventana")
static var activeElement: El = null
static var fullscreenElement = null
static var hidden := false
static var fonts = { ready = null, load = func(_a = null, _b = null): return null }
static var readyState := "complete"
static var innerWidth := 1280.0
static var innerHeight := 720.0
static var devicePixelRatio := 1.0
static var raiz: RID ## elemento de lienzo del que cuelga todo

static var encima: Array = [] ## piezas bajo el ratón, de dentro afuera
static var pulsado: El = null
static var agarrado: El = null
static var con_rid := {}

static var _ids := {}
static var _dobles := {}
static var _todo := true
static var _sucias := {}
static var _movidas := {}
static var _animadas := {}
static var _huella := 0
static var _listo := false

static func monta(rid: RID) -> void:
	raiz = rid
	body._padre = weakref(documentElement)
	documentElement.children_ = [body]
	Hojas.carga()
	body.innerHTML = FileAccess.get_file_as_string("res://data/interfaz/pantallas.html")
	body.dataset["mode"] = "title"
	_listo = true

# ---- Buscar ----
static func createElement(t) -> El: return El.new(t)
static func createTextNode(t) -> El: return El.new("#", JS.s(t))
static func getElementById(i) -> El:
	var e = _ids.get(i)
	return e
static func id(i): return getElementById(i)
static func querySelector(q) -> El: return documentElement.querySelector(q)
static func querySelectorAll(q) -> Array: return documentElement.querySelectorAll(q)
static func addEventListener(n, f, o = null) -> void: documentElement.addEventListener(n, f, o)
static func removeEventListener(n, f, o = null) -> void: documentElement.removeEventListener(n, f, o)
static func hasFocus() -> bool: return not hidden
static func apunta(e: El) -> void:
	if e.attrs.has("id"):
		var i = e.attrs.id
		if _ids.has(i) and _ids[i] != e: _dobles[i] = _dobles.get(i, []) + [e] # el mentiroso tiene un botón «go», como la portada
		else: _ids[i] = e
	for c in e.children_: if c.tag != "#": apunta(c)
static func suelta(e: El) -> void:
	if e.tag == "#": return
	if activeElement and e.contains(activeElement): activeElement = null
	if pulsado and e.contains(pulsado): pulsado = null
	encima = encima.filter(func(q): return not e.contains(q))
	_desapunta(e)
	_idos.append([e, JS.ahora()])
## Un botón cuyo «onclick» se nombra a sí mismo no se soltaría nunca. A los pocos segundos de salir de la pantalla se le quita lo que escuchaba
static var _idos: Array = []
static func _olvida(e: El) -> void:
	e.oyentes = {}
	e._suyo = {}
	for c in e.children_: _olvida(c)
static func _desapunta(e: El) -> void:
	if e.attrs.has("id"):
		var i = e.attrs.id
		if _dobles.has(i):
			var l: Array = _dobles[i]
			l.erase(e)
			if _ids.get(i) == e and not l.is_empty(): _ids[i] = l.pop_front()
			if l.is_empty(): _dobles.erase(i)
		if _ids.get(i) == e: _ids.erase(i)
	_animadas.erase(e)
	_sucias.erase(e)
	_movidas.erase(e)
	if con_rid.has(e):
		con_rid.erase(e)
		if e.rid.is_valid(): RenderingServer.canvas_item_set_parent(e.rid, RID())
	for c in e.children_: if c.tag != "#": _desapunta(c)

static func media(q: String) -> bool:
	for o in q.split(","):
		var bien := true
		for p in o.split(" and "):
			p = p.strip_edges().trim_prefix("(").trim_suffix(")")
			var n := p.get_slice(":", 0).strip_edges()
			var v := p.get_slice(":", 1).strip_edges()
			var x := v.to_float()
			match n:
				"max-width": bien = bien and innerWidth <= x
				"min-width": bien = bien and innerWidth >= x
				"max-height": bien = bien and innerHeight <= x
				"min-height": bien = bien and innerHeight >= x
				"orientation": bien = bien and (innerHeight > innerWidth) == (v == "portrait")
				"max-aspect-ratio": bien = bien and innerWidth / innerHeight <= v.get_slice("/", 0).to_float() / v.get_slice("/", 1).to_float()
				"pointer": bien = bien and (v == "coarse") == Navegador.tactil
				"hover": bien = bien and (v == "none") == Navegador.tactil
				"display-mode": bien = bien and v in ["standalone", "fullscreen"]
				"prefers-reduced-motion", "prefers-contrast": bien = false
				_: bien = false
		if bien: return true
	return false

# ---- Cambios ----
static func toca(e: El) -> void:
	if e.tag == "body" or e.tag == "html": _todo = true
	else: _sucias[e] = true
static func descoloca(e: El) -> void: _movidas[e if e.tag != "#" else e.padre()] = true
static func corre(e: El) -> void: PintaDom.corre(e)
static func gira(e: El, n: String) -> void:
	var t: String = e.style.p.get(n, "")
	if n == "opacity": e.cs.opacidad = t.to_float() if t else 1.0
	elif t == "": # vuelve a mandar la hoja
		toca(e)
		return
	else:
		if e.cs.transform == null: toca(e)
		e.cs.transform = null if t == "none" else Giros.lee(t, e.cs.cuerpo)
	PintaDom.mueve(e)
static func ventana_mide(w: float, h: float, dpr: float) -> void:
	innerWidth = w
	innerHeight = h
	devicePixelRatio = dpr
	Medida.vw = w / 100.0
	Medida.vh = h / 100.0
	if _listo: Hojas.medios()
	_todo = true
static func rehaz() -> void:
	Hojas.olvida()
	_todo = true

static func _datos_cambian() -> void:
	# Los «data-» se escriben a mano en la pieza: se nota mirando si han cambiado
	var h := body.dataset.hash()
	if h != _huella:
		_huella = h
		_todo = true
	for r in body.children_: if r.dataset:
		var q: int = r.dataset.hash()
		if q != r.firma:
			r.firma = q
			_sucias[r] = true

static var _poniendo := false
static func al_dia() -> void:
	if _poniendo or not _listo: return
	_datos_cambian()
	if not _todo and _sucias.is_empty() and _movidas.is_empty(): return
	_poniendo = true
	var raices := {}
	if _todo:
		documentElement.cs = Hojas.viste(documentElement, null)
		documentElement.w = innerWidth
		documentElement.h = innerHeight
		body.cs = Hojas.viste(body, documentElement.cs)
		body.w = innerWidth
		body.h = innerHeight
		for r in body.children_: if r.tag != "#":
			_viste(r, body.cs)
			raices[r] = true
	else:
		for e in _sucias:
			if not e.isConnected: continue
			var r := _raiz(e)
			if r == null: continue
			raices[r] = true
			var p: El = e.padre()
			if p == null or p.cs == null or p.cs.display == "none" and not r == e: continue
			_viste(e, p.cs)
			# Vecinas que dependen de esta (h3 + p, .cinta ~ .pegada)
			if p != body:
				var ya := false
				for h in p.children_:
					if ya and h.tag != "#" and not _sucias.has(h): _viste(h, p.cs)
					if h == e: ya = true
			elif e.id in ["news", "talk"]: _todo = true
		for e in _movidas:
			var r := _raiz(e)
			if r: raices[r] = true
	var otra := _todo and not _sucias.is_empty() and body.classList.contains("touch") and _sucias.has(id("news"))
	_todo = false
	_sucias = {}
	_movidas = {}
	for r in raices: _coloca(r)
	if otra and id("goal"): _sucias[id("goal")] = true
	_poniendo = false
static func _raiz(e: El) -> El:
	while e:
		var p := e.padre()
		if p == body: return e
		e = p
	return null

static func _viste(e: El, pc: Computo) -> void:
	var antes := e.cs
	var c := Hojas.viste(e, pc)
	e.cs = c
	if c.display == "none":
		e.anim = {}
		e.trans = {}
		_animadas.erase(e)
		return
	if e.pseudo == "":
		e.antes = _pseudo(e, "before", e.antes)
		e.despues = _pseudo(e, "after", e.despues)
	_anima(e, antes, c)
	for h in e.children_: if h.tag != "#": _viste(h, c)
static func _pseudo(e: El, q: String, p: El) -> El:
	var c := Hojas.viste_pseudo(e, q)
	if c == null or c.display == "none":
		if p: _desapunta(p)
		return null
	var viejo: Computo = p.cs if p else null
	if p == null:
		p = El.new("span")
		p.pseudo = q
		p._padre = weakref(e)
	p.cs = c
	_anima(p, viejo, c)
	return p
static func _anima(e: El, a: Computo, c: Computo) -> void:
	if a and a != c and a.display != "none":
		for k in c.transita:
			var x = a.opacidad if k == "opacity" else a.transform
			var y = c.opacidad if k == "opacity" else c.transform
			if x != y:
				e.trans[k] = [x, JS.ahora(), c.transita[k]]
				_animadas[e] = true
	if c.anima.is_empty(): e.anim = {}
	elif e.anim.is_empty() or e.anim.def[0] != c.anima[0] or e.reinicia or a == null or a.display == "none":
		e.anim = { def = c.anima, t0 = JS.ahora() }
		_animadas[e] = true
	e.reinicia = false

static func _coloca(r: El) -> void:
	if r.cs == null: return
	if r.cs.display == "none" or r.id == "game":
		_limpia(r)
		return
	Maqueta.empieza()
	if r.cs.position in ["fixed", "absolute"]: Maqueta._abs = [[r]]
	else:
		Maqueta._abs = [[]]
		Maqueta.coloca(r, innerWidth, innerHeight, -1, -1, true)
	Maqueta._cierra(documentElement)
	Maqueta.acaba()
	PintaDom.vuelta += 1
	PintaDom._orden = 0
	PintaDom.pinta(r, raiz, Vector2.ZERO, true)
	RenderingServer.canvas_item_set_draw_index(r.rid, body.children_.find(r) + r.cs.zeta * 1000)
	_limpia(r)
## Esconde lo que ya no se dibuja
static func _limpia(r: El) -> void:
	var v := PintaDom.vuelta if r.cs.display != "none" else -1
	for e in con_rid.keys():
		if e.vuelta != v and _raiz(e) == r:
			con_rid.erase(e)
			RenderingServer.canvas_item_set_parent(e.rid, RID())

## Cada fotograma: relojes, estilos y animaciones
static func cuadro() -> void:
	al_dia()
	while _idos.size() and JS.ahora() - _idos[0][1] > 5000.0:
		var ido: El = _idos.pop_front()[0]
		if not ido.isConnected: _olvida(ido)
	var fin := []
	for e in _animadas:
		var viva := false
		for k in e.trans.keys():
			if JS.ahora() - e.trans[k][1] > e.trans[k][2] * 1000.0: e.trans.erase(k)
			else: viva = true
		if e.anim:
			var a: Array = e.anim.def
			if (JS.ahora() - e.anim.t0) / 1000.0 - a[2] < a[1] * a[3]: viva = true
		PintaDom.mueve(e)
		if not viva: fin.append(e)
	for e in fin: _animadas.erase(e)
	for e in lienzos: if e.cs and e._lienzo and e.isConnected and e.visible_():
		if e._lienzo is Lienzo: e.textura()

static var lienzos := {} ## lienzos a la vista que cambian solos

# ---- Foco y pulsación ----
static func enfoca(e: El, _o = null) -> void:
	if e == activeElement: return
	if e and (e.disabled or (e.tabIndex < 0 and not e.attrs.has("tabindex"))): return
	var a := activeElement
	activeElement = e
	if a:
		toca(a)
		for p in _suben(a): if p.cs: _sucias[p] = true
		a.dispatchEvent(Evento.new("blur"))
		a.dispatchEvent(Evento.new("focusout", { bubbles = true }))
	if e:
		toca(e)
		var r := _suben(e)
		if r: _sucias[r[-1]] = true
		e.dispatchEvent(Evento.new("focus"))
		e.dispatchEvent(Evento.new("focusin", { bubbles = true }))
		if e.tag == "input" and not e.type in ["checkbox", "range"] and DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD): DisplayServer.virtual_keyboard_show(JS.s(e.value))
static func _suben(e: El) -> Array: # solo .opt cambia con el foco de dentro
	var r := []
	var p := e.padre()
	while p and p != body:
		if p.classList.l.has("opt"): r.append(p)
		p = p.padre()
	return r

static func pulsa(e: El) -> void:
	if e.tag == "input" and e.type == "checkbox":
		e.checked = not e.checked
		e.dispatchEvent(Evento.new("click", { bubbles = true }))
		e.dispatchEvent(Evento.new("input", { bubbles = true }))
		e.dispatchEvent(Evento.new("change", { bubbles = true }))
		return
	if e.tag == "select": _siguiente(e, 1)
	e.dispatchEvent(Evento.new("click", { bubbles = true }))
static func _siguiente(e: El, d: int) -> void:
	var l := e.children
	if l.is_empty(): return
	e.selectedIndex = posmod(maxi(0, e.selectedIndex) + d, l.size())
	e.dispatchEvent(Evento.new("input", { bubbles = true }))
	e.dispatchEvent(Evento.new("change", { bubbles = true }))
static func _pon_barra(e: El, v: float) -> void:
	var a := float(JS.num(e.min_)) if e.min_ != null else 0.0
	var z := float(JS.num(e.max_)) if e.max_ != null else 100.0
	var s := float(JS.num(e.step)) if e.step != null else 1.0
	v = clampf(a + roundf((v - a) / s) * s, a, z)
	var t := JS.s(snappedf(v, 0.0001))
	if JS.s(e.value) == t: return
	e.value = t
	e.dispatchEvent(Evento.new("input", { bubbles = true }))

## Qué pieza hay en un punto de la ventana
static func bajo(p: Vector2) -> El:
	al_dia()
	var l := []
	for r in body.children_: if r.tag != "#" and r.cs and r.cs.display != "none" and r.id != "game": l.append(r)
	l.sort_custom(func(a, b): return a.cs.zeta < b.cs.zeta if a.cs.zeta != b.cs.zeta else body.children_.find(a) < body.children_.find(b))
	for i in range(l.size() - 1, -1, -1):
		var e = _bajo(l[i], p)
		if e: return e
	return null
static func _bajo(e: El, p: Vector2) -> El:
	var c := e.cs
	if c == null or c.display == "none": return null
	var q := e.propia().affine_inverse() * p
	var dentro := Rect2(0, 0, e.w, e.h).has_point(q)
	if c.recorta and not dentro: return null
	var d := q + Vector2(e.scrollLeft, e.scrollTop)
	var pos := []
	for i in range(e.children_.size() - 1, -1, -1):
		var h: El = e.children_[i]
		if h.tag == "#" or h.cs == null: continue
		pos.append(h)
	pos.sort_custom(func(a, b): return a.cs.zeta > b.cs.zeta if a.cs.zeta != b.cs.zeta else (a.cs.position != "static") and b.cs.position == "static")
	for h in pos:
		var r = _bajo(h, d)
		if r: return r
	return e if dentro and not c.oculta and not c.sin_raton else null

static func raton(p: Vector2, q: String, ev: Evento) -> void:
	var e := agarrado if agarrado else bajo(p)
	ev.target = e
	if not agarrado:
		var l := []
		var x := e
		while x and x != body:
			l.append(x)
			x = x.padre()
		if l != encima:
			var a := encima
			encima = l
			for y in a: if not y in l: toca(y)
			for y in l: if not y in a:
				toca(y)
				y.dispatchEvent(Evento.new("mouseenter"))
			if e: e.dispatchEvent(Evento.new("mouseover", { bubbles = true, clientX = p.x, clientY = p.y }))
	var o: El = e if e else body
	match q:
		"mousedown":
			var b := o
			while b and b != body and not b.tag in ["button", "input", "select"]: b = b.padre()
			pulsado = b if b != body else null
			o.dispatchEvent(_copia(ev, "pointerdown"))
			o.dispatchEvent(_copia(ev, "mousedown"))
			if pulsado and ev.button == 0:
				toca(pulsado)
				enfoca(pulsado)
				if pulsado and pulsado.tag == "input" and pulsado.type == "range":
					agarrado = pulsado
					_barra(p)
			_arrastra = null
			if ev.pointerType == "touch":
				var r := o
				while r and r != body:
					if r.cs and r.cs.rueda and (r.alto_dentro > r.h + 1 or r.ancho_dentro > r.w + 1):
						_arrastra = r
						_desde = p
						_tirado = false
						break
					r = r.padre()
		"mousemove":
			if agarrado and agarrado.tag == "input" and agarrado.type == "range": _barra(p)
			elif _arrastra:
				if _tirado or p.distance_to(_desde) > 9.0:
					_tirado = true
					_arrastra.scrollBy(_desde.x - p.x, _desde.y - p.y)
					_desde = p
			o.dispatchEvent(_copia(ev, "pointermove"))
			o.dispatchEvent(_copia(ev, "mousemove"))
		"mouseup":
			var b := pulsado
			pulsado = null
			if b: toca(b)
			o.dispatchEvent(_copia(ev, "pointerup"))
			o.dispatchEvent(_copia(ev, "mouseup"))
			var a := agarrado
			agarrado = null
			if a and a.tag == "input" and a.type == "range": a.dispatchEvent(Evento.new("change", { bubbles = true }))
			elif ev.button == 0 and not (_arrastra and _tirado):
				if b and b.contains(o): pulsa(b) if not b.disabled else null
				elif b == null: o.dispatchEvent(_copia(ev, "click"))
			_arrastra = null
## Al levantar el dedo no queda nada «debajo del cursor»
static func sin_raton() -> void:
	var a := encima
	encima = []
	for y in a: toca(y)
static var _arrastra: El = null
static var _desde := Vector2.ZERO
static var _tirado := false
static func _copia(ev: Evento, t: String) -> Evento:
	return Evento.new(t, { bubbles = true, isTrusted = true, clientX = ev.clientX, clientY = ev.clientY, movementX = ev.movementX, movementY = ev.movementY, button = ev.button, buttons = ev.buttons, pointerId = ev.pointerId, pointerType = ev.pointerType, shiftKey = ev.shiftKey })
static func _barra(p: Vector2) -> void:
	var r := agarrado.caja()
	var a := float(JS.num(agarrado.min_)) if agarrado.min_ != null else 0.0
	var z := float(JS.num(agarrado.max_)) if agarrado.max_ != null else 100.0
	_pon_barra(agarrado, lerpf(a, z, clampf((p.x - r.position.x - 8) / maxf(1, r.size.x - 16), 0, 1)))

static func rueda(p: Vector2, dx: float, dy: float) -> void:
	var e := bajo(p)
	var ev := Evento.new("wheel", { bubbles = true, isTrusted = true, deltaX = dx, deltaY = dy, clientX = p.x, clientY = p.y })
	(e if e else body).dispatchEvent(ev)
	if ev.defaultPrevented: return
	while e and e != body:
		if e.cs and e.cs.rueda and (e.alto_dentro > e.h + 1 if dy else e.ancho_dentro > e.w + 1):
			e.scrollBy(dx, dy)
			return
		e = e.padre()

## Lo que hace una tecla por sí sola en un control. Devuelve si la ha gastado
static func tecla(ev: Evento, letra: String) -> bool:
	var e := activeElement
	if e == null: return false
	if e.tag == "button" and ev.key in ["Enter", " "] and not ev.repeat:
		if not e.disabled: pulsa(e)
		return true
	if e.tag == "select" and ev.key in ["ArrowLeft", "ArrowRight"]:
		_siguiente(e, 1 if ev.key == "ArrowRight" else -1)
		return true
	if e.tag != "input": return false
	if e.type == "checkbox":
		if ev.key in ["Enter", " "] and not ev.repeat:
			pulsa(e)
			return true
	elif e.type == "range":
		if ev.key in ["ArrowLeft", "ArrowRight"]:
			var s := float(JS.num(e.step)) if e.step != null else 1.0
			_pon_barra(e, float(JS.num(e.value)) + (s if ev.key == "ArrowRight" else -s))
			e.dispatchEvent(Evento.new("change", { bubbles = true }))
			return true
	else:
		var t: String = JS.s(e.value)
		if ev.key == "Backspace": t = t.left(-1)
		elif letra != "" and letra.unicode_at(0) >= 32 and (not int(e.maxLength) or t.length() < int(e.maxLength)): t += letra
		else: return false
		e.value = t
		e.dispatchEvent(Evento.new("input", { bubbles = true }))
		return true
	return false

# ---- Ventana ----
static func pantalla_completa(si: bool) -> void:
	if OS.has_feature("mobile"): return
	DisplayServer.window_set_mode(Equipo.modo_completo() if si else DisplayServer.WINDOW_MODE_WINDOWED)
	fullscreenElement = documentElement if si else null
	documentElement.dispatchEvent(Evento.new("fullscreenchange", { bubbles = true }))
static func exitFullscreen(): pantalla_completa(false); return null
