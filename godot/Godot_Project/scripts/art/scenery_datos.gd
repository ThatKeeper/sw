class_name MArtScenery
extends RefCounted
## Escenarios: cielo grabado, capas de parallax, decorado de la arena y objetos. Se hornea al arrancar.
# Procede de js/art/scenery.js

# casilla en píxeles de arte
static var Q
static var BAYER
# ancho de las capas, que se repiten en horizontal
static var SW = 2048


static func _arranca():
	Q = MWorld.T * MArtPixel.A
	BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	Scenery._arranca()


