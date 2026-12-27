class_name MArtPiezas
extends RefCounted
## PIEZAS del decorado fijo de las salas (lista "d" de data/salas-*.js). Cada una: (g, r, x, y, B, arg)
## x = centro de su casilla, y = línea de suelo de la fila, en píxeles de arte. r: azar sembrado; B: ambiente (BIOME).
## Las que dan luz apuntan un farol con Decor.lamp(x, y, radio, color).
# Procede de js/art/piezas.js



static func _arranca():
	PIECES._arranca()


