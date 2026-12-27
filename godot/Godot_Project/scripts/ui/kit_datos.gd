class_name MUiKit
extends RefCounted
## PIEZAS DE LA INTERFAZ. Todo botón, sello, fotografía o pestaña del juego sale de aquí, para que se vean y suenen igual.
# Procede de js/ui/kit.js



static func _arranca():
	Kit._arranca()
	Navegacion._arranca()
	# Un solo cursor para ratón, teclado y mando: pasar por encima también selecciona. Y cada gesto suena.
	Dom.addEventListener("mouseover", _f)
	Dom.addEventListener("focusin", _preventScroll)
	Dom.addEventListener("click", _f_2, true)


static func el(tag = null, cls = null, ...kids: Array):
	var e = Dom.createElement(tag)
	if cls:
		e.className = cls
	JS.v(e.append, kids.filter(func(k = null): return k != null and k != null and not JS.eq(k, false)).duplicate())
	return e

static func _f(e = null):
	var b = JS.metodo(JS.g(e, "target"), "closest", [".menu button, .k-main, .k-side, .k-danger, .k-link, .slot, .menu [role=button]"]) if JS.g(JS.g(e, "target"), "closest") != null else null
	if b and Dom.activeElement != b and Juego.mode != "debug":
		b.focus({ preventScroll = true })

static func _preventScroll(e = null):
	if Kit.mute or Juego.mode == "play" or Juego.mode == "debug" or not JS.metodo(JS.g(e, "target"), "matches", ["button, select, input, [data-nav]"]):
		return
	var now = JS.ahora()
	if now - (Kit.said if Kit.said else 0) > 45:
		Kit.said = now
		Sonido.play("uiMueve")

static func _f_2(e = null):
	var b = JS.metodo(JS.g(e, "target"), "closest", ["button"]) if JS.g(JS.g(e, "target"), "closest") != null else null
	if b and JS.g(JS.g(b, "dataset"), "snd") and not JS.eq(b.getAttribute("aria-disabled"), "true"):
		Sonido.play(JS.g(JS.g(b, "dataset"), "snd"))

