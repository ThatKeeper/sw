class_name MGfxPorte
extends RefCounted
## PORTE. El cuerpo entero responde: se echa adelante al arrancar y atrás al frenar, encaja las caídas, se estira al saltar, y lo que cuelga
## de él (sombrero, correas, las armas a la espalda) llega un poco más tarde. Los cuadros son los de siempre: aquí se inclinan por franjas,
## a saltos de un píxel, y encima se colocan los brazos que ya apuntaban en vivo. No cambia por dónde se te puede dar.
# Procede de js/gfx/porte.js



static func _arranca():
	Porte._arranca()
	Forastero._arranca_MGfxPorte()


