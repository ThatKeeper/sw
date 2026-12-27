class_name MGfxLuces
extends RefCounted
## GESTOR DE LUCES. Reúne las que ya existen en el juego (faroles, fuegos, balas, almas, fogonazos), descarta las que no llegan a la pantalla,
## se queda con las más importantes y calcula hasta dónde ve cada una. Las sombras son mapas polares: una fila de distancias por luz.
# Procede de js/gfx/luces.js



static func _arranca():
	Luces._arranca()


