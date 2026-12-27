class_name MSecreto
extends RefCounted
## LA PUERTA DE ATRÁS. Modo de pruebas: se abre tecleando seis seises en la portada y, desde entonces, con F2 en cualquier momento.
## Trabaja siempre en la ranura «pruebas»: si entras con una partida de verdad, sigue sobre una copia y la original no se toca.
# Procede de js/secreto.js



static func _arranca():
	Secret._arranca()
	_paso_16329()


static func _paso_16329():
	var _o = Dom.id("dbgClose")
	_o.onclick = func(): return Secret.hide()

