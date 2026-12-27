class_name MArtActors
extends RefCounted
## Puesta en escena de personajes, proyectiles y partículas: decide cómo se muestra cada sprite horneado
## (destello, estirado, contorno de aviso) según el estado del juego. No modifica ese estado.
# Procede de js/art/actors.js

static var armC
static var armG
static var armS
static var armSG
static var CROSS


static func _arranca():
	var _d205 = MArtPixel.mkCanvas(200, 170)
	armC = _d205[0]
	armG = _d205[1]
	var _d240 = MArtPixel.mkCanvas(200, 170)
	armS = _d240[0]
	armSG = _d240[1]
	CROSS = [[2, 0], [-2, 0], [0, 2], [0, -2]]
	Actors._arranca()


