class_name MUiTactil
extends RefCounted
## PANTALLA TÁCTIL. Una palanca que nace bajo el pulgar izquierdo y botones de hierro bajo el derecho.
## No añade reglas: pulsa las mismas acciones que el teclado (js/input.js) y apunta por quien juega cuando no arrastra el dedo.
## Un dedo puede resbalar de un botón a otro sin levantarse: de saltar a dash y de dash a saltar.
# Procede de js/ui/tactil.js



static func _arranca():
	ICONS._arranca_MUiTactil()
	Tactil._arranca()


