class_name MUiAjustes
extends RefCounted
## OPCIONES. Cada ajuste es una línea de esta tabla: cambia algo de verdad al momento y se guarda en el navegador.
## Las claves v, z, m, s, t y p vienen de versiones anteriores y conservan su significado.
# Procede de js/ui/ajustes.js



static func _arranca():
	Opciones._arranca()
	JS.addEventListener("mousedown", _f, true)
	Dom.addEventListener("fullscreenchange", _f_2)
	_paso_19165()


static func _paso_19165():
	for k in ["pointerdown", "keydown"]:
		JS.addEventListener(k, _f_4)

static func _eat(q = null):
	JS.metodo(q, "preventDefault", [])
	JS.metodo(q, "stopPropagation", [])

static func _f(e = null):
	if Opciones.wait != null:
		JS.metodo(e, "preventDefault", [])
		JS.metodo(e, "stopPropagation", [])
		if not JS.g(e, "button"):
			var eat = _eat
			JS.addEventListener("click", eat, { capture = true, once = true })
			JS.setTimeout(func(): return JS.removeEventListener("click", eat, true), 400)
		Opciones.grab("Mouse" + JS.s(JS.g(e, "button")))

static func _f_2():
	var q = Dom.id("full")
	if q:
		q.checked = not not Dom.fullscreenElement
		Opciones.wantFull = false

static func _f_3():
	pass

static func _f_4():
	if Opciones.wantFull and not Dom.fullscreenElement:
		Opciones.wantFull = false
		if Dom.documentElement.requestFullscreen != null:
			JS.metodo(Dom.documentElement.requestFullscreen(), "catch", [_f_3])

