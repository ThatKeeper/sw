class_name MAsistido
extends RefCounted
## MODO ASISTIDO. Mitad Celeste (ritmo, dashes, saltos, invencible), mitad Dead Cells (daño, trampas, ventanas, levantarse).
## Opts le entrega los valores; el resto del juego pregunta aquí. Apagado, cada pregunta responde lo mismo que si esto no existiera.
# Procede de js/asistido.js



static func _arranca():
	Asist._arranca()


static func de_la(f = null, id = null):
	return f.querySelector("#" + JS.s(id)).closest(".opt")

