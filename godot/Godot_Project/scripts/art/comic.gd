class_name MArtComic
extends RefCounted
## Lenguaje de cómic: destellos, impactos, tinta, líneas de velocidad y onomatopeyas.
## Solo recibe avisos del juego (VFX.algo(...)) y dibuja. Nunca modifica reglas, daño ni tiempos.
## Intensidad por niveles: impacto normal < crítico < ejecución / explosión.
# Procede de js/art/comic.js



static func _arranca():
	VFX._arranca()


