class_name Navegacion
extends RefCounted
# «Nav» en js/ui/kit.js



static func _arranca():
	pass


static func items(root2 = null):
	var _f = func(b = null):
		var _t = not b.disabled and not b.hidden
		var _t2 = b.offsetParent if _t else _t
		return b.tabIndex >= 0 if _t2 else _t2
	return JS.metodo(root2, "querySelectorAll", ["button, input, select, [data-nav]"]).duplicate().filter(_f)

static func root():
	var d = Dom.body.dataset
	if d.get("opts"):
		return Dom.id("opts")
	var _t = {
		title = Dom.querySelector("#title .home" if JS.eq(Portada.view, "inicio") else "#title [data-name=" + JS.s(Portada.view) + "]"),
		pause = Dom.id("pause"), dead = Dom.id("dead"), menu = Dom.id("menu"), talk = Dom.id("talkAsk"), fin = Dom.id("fin"), debug = Dom.id("debug"),
	 }.get(Juego.mode)
	return _t if _t else null

static func go(dx = null, dy = null, root2 = null):
	if root2 == null:
		root2 = Navegacion.root()
	if not root2:
		return false
	var L = Navegacion.items(root2)
	var a = Dom.activeElement
	if not L.size():
		return false
	if not L.has(a):
		JS.at(L, 0).focus()
		return true
	if dx and a.type == "range":
		a.value = JS.num(a.value) + dx * (JS.num(a.step) if JS.num(a.step) > 1 else 5)
		a.dispatchEvent(Evento.new("input", { bubbles = true }))
		return true
	if dx and a.tagName == "SELECT":
		var n = MWorld.clamp(a.selectedIndex + dx, 0, a.options.size() - 1)
		if n != a.selectedIndex:
			a.selectedIndex = n
			a.dispatchEvent(Evento.new("input", { bubbles = true }))
			a.dispatchEvent(Evento.new("change", { bubbles = true }))
			Sonido.play("uiMueve")
		return true
	var r = a.getBoundingClientRect()
	var cx = r.get("left", NAN) + r.get("width", NAN) / 2.0
	var cy = JS.num(r.get("top")) + r.get("height", NAN) / 2.0
	var best = null
	for b in L:
		if b == a:
			continue
		var q = b.getBoundingClientRect()
		var x = q.get("left", NAN) + q.get("width", NAN) / 2.0 - cx
		var y = JS.num(q.get("top")) + q.get("height", NAN) / 2.0 - cy
		var ov = min(r.get("bottom", NAN), q.get("bottom", NAN)) - max(JS.num(r.get("top")), JS.num(q.get("top"))) if dx else min(r.get("right", NAN), q.get("right", NAN)) - max(r.get("left", NAN), q.get("left", NAN))
		var f = x * dx if dx else y * dy
		var off = 0 if ov > 4 else -ov
		var gap = (q.get("left", NAN) - r.get("right", NAN) if dx > 0 else r.get("left", NAN) - q.get("right", NAN)) if dx else JS.num(q.get("top")) - r.get("bottom", NAN) if dy > 0 else JS.num(r.get("top")) - q.get("bottom", NAN)
		if gap < -min(r.get("width") if dx else r.get("height"), q.get("width") if dx else q.get("height")) * 0.5 or f <= 2:
			continue
		var d = max(0, gap) + off * 3 + (abs(y) if dx else abs(x)) * 0.12
		if not best != null or d < best.get("d", NAN):
			best = { b = b, d = d }
	if not best != null:
		if dx:
			return false
		var i = L.find(a)
		best = { b = JS.at(L, (i + dy + L.size()) % L.size()) }
	best.get("b").focus()
	best.get("b").scrollIntoView({ block = "nearest", inline = "nearest" })
	return true

