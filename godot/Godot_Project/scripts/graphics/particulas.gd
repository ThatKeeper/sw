class_name MGfxParticulas
extends RefCounted
## PARTÍCULAS FÍSICAS. Una reserva fija que se reutiliza: nada se crea ni se tira en mitad de un tiroteo. Cada materia suelta lo suyo.
## Posiciones en unidades de juego, tamaños en píxeles de arte. Las apagadas reciben la luz del sitio; las chispas dan la suya.
# Procede de js/gfx/particulas.js



static func _arranca():
	Motas._arranca()


