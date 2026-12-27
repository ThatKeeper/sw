class_name Kit
extends RefCounted
## PIEZAS DE LA INTERFAZ. Todo botón, sello, fotografía o pestaña del juego sale de aquí, para que se vean y suenen igual.
# «Kit» en js/ui/kit.js

static var mute
static var said


static func _arranca():
	pass


# kind: main, side, danger, link, tab, pick. snd: lo que suena al pulsar. off: motivo por el que no se puede (se lee y se ve)
static func btn(kind = null, label = null, fn = null, _p = null):
	if _p == null:
		_p = {}
	var icon = JS.g(_p, "icon")
	var tone = JS.g(_p, "tone")
	var snd = JS.g(_p, "snd")
	if snd == null:
		snd = "uiOk"
	var off = JS.g(_p, "off")
	var note = JS.g(_p, "note")
	var sub = JS.g(_p, "sub")
	var badge = JS.g(_p, "badge")
	var id = JS.g(_p, "id")
	var on = JS.g(_p, "on")
	var b = MUiKit.el("button", ("k-" + kind) + (" on" if on else ""), Iconos.el(icon, tone if tone else ("hueso" if kind == "main" else "bronce")) if JS.t(icon) else icon, MUiKit.el("span", "lbl", label, MUiKit.el("small", "", sub) if JS.t(sub) else sub), MUiKit.el("i", "note", note) if note else note, MUiKit.el("b", "badge", JS.s(badge)) if badge else badge)
	if id:
		b.id = id
	b.dataset.snd = snd
	if off:
		b.setAttribute("aria-disabled", "true")
		b.dataset.off = off
		b.title = off
	var _f = func(e = null):
		if off:
			Sonido.play("uiNo")
			Kit.shake(b)
			Interfaz.say(off)
			return
		if fn:
			fn.call(e)
	b.onclick = _f
	return b

static func shake(b = null):
	b.classList.remove("nope")
	b.classList.add("nope")

static func frame(cv = null, cls = "", cap = null):
	if cls == null:
		cls = ""
	cv.classList.add("pix")
	return MUiKit.el("figure", "photo " + cls, cv, MUiKit.el("figcaption", "", cap) if cap else cap)

static func photo(id = null, cap = null, dark = null):
	return Kit.frame(Materiales.portrait(id, dark), "face" + (" dark" if dark else ""), cap)

static func stamp(txt = null, tone = "rojo"):
	if tone == null:
		tone = "rojo"
	return MUiKit.el("span", "stamp s-" + tone, txt)

static func redact(n = null):
	var _f = func(_n = null, i = null):
		var s = MUiKit.el("i")
		s.style.width = JS.s(3 + (i * 37 + n * 13) % 6) + "em"
		return s
	return JS.v(MUiKit.el, ["span", "redact"] + JS.hazte(n, _f))

static func meter(v = null, max_ = null, tone = "bronce"):
	if tone == null:
		tone = "bronce"
	var m = MUiKit.el("span", "meter t-" + tone)
	var k = MUiKit.el("i")
	k.style.width = JS.s(MWorld.clamp(float(JS.num(v)) / max_, 0, 1) * 100) + "%"
	m.append(k)
	return m

static func kbd(code = null):
	var k = MUiKit.el("kbd", "", Teclas.label(code))
	k.dataset.key = code
	Botones.pon(k)
	return k

static func stat(icon = null, tone = null, txt = null):
	return MUiKit.el("span", "stat", Iconos.el(icon, tone), txt)

static func empty(txt = null):
	return MUiKit.el("p", "empty", txt)

# Lista a la izquierda y ficha a la derecha: al elegir una fila cambia la ficha sin rehacer la lista
static func split(rows = null, _p = null):
	var sel = JS.g(_p, "sel")
	var show = JS.g(_p, "show")
	var cls = JS.g(_p, "cls")
	if cls == null:
		cls = ""
	var side = MUiKit.el("div", "side")
	var page = MUiKit.el("div", "page")
	var cur = [null]
	var _f_open = func(b = null, r = null, quiet = null):
		if JS.eq(cur[0], b):
			return
		if cur[0] != null:
			cur[0].get("classList").remove("on")
			JS.metodo(cur[0], "setAttribute", ["aria-current", "false"])
		cur[0] = b
		b.get("classList").add("on")
		JS.metodo(b, "setAttribute", ["aria-current", "true"])
		var _t = JS.metodo(b, "querySelector", [".badge"])
		if _t != null:
			JS.metodo(_t, "remove", [])
		JS.v(page.replaceChildren, JS.llenos(JS.plano([show.call(r)])).duplicate())
		page.scrollTop = 0
		page.classList.remove("turn")
		page.classList.add("turn")
		if not quiet:
			Sonido.play("uiHoja")
	var open = _f_open
	var first = null
	for r2 in rows:
		if r2.get("el"):
			side.append(r2.get("el"))
			continue
		if r2.get("head"):
			side.append(MUiKit.el("h4", "", r2.get("head")))
			continue
		var b2 = MUiKit.el("button", "rowbtn " + (r2.get("cls") if r2.get("cls") else ""), r2.get("pic") if r2.get("pic") else (Iconos.el(r2.get("icon"), r2.get("tone") if r2.get("tone") else "hueso") if r2.get("icon") else r2.get("icon")), MUiKit.el("span", "lbl", r2.get("label"), MUiKit.el("small", "", r2.get("sub")) if JS.t(r2.get("sub")) else r2.get("sub")), MUiKit.el("b", "badge", "nuevo") if r2.get("fresh") else r2.get("fresh"))
		b2.dataset.snd = ""
		b2.onclick = func(): return open.call(b2, r2)
		b2.addEventListener("focus", func(): return open.call(b2, r2, not b2.matches(":focus") or Kit.mute))
		b2.dataset.id = r2.get("id")
		if r2.get("css"):
			b2.style.cssText = r2.get("css")
		(r2.get("into") if r2.get("into") else side).append(b2)
		if not first != null or JS.eq(r2.get("id"), sel):
			first = first if first != null and not JS.eq(r2.get("id"), sel) else [b2, r2]
	if first != null:
		open.call(JS.at(first, 0), JS.at(first, 1), true)
		JS.at(first, 0).get("dataset").first = 1
	return MUiKit.el("div", "split " + cls, side, page)

