class_name MArtBestiario
extends RefCounted
## BESTIARIO de la campaña. Mismas reglas que characters.js: mirando a la derecha, pies en (0, 0), píxeles de arte.
## Beasts.frame(enemigo, reloj) -> [clave de caché, función de dibujo, opciones de horneado].
# Procede de js/art/bestiario.js

static var DYE


static func _arranca():
	DYE = {
		gris = ["#1f1d22", "#35323a", "#524d57"], marron = ["#2d1b14", "#4d3120", "#70492c"], claro = ["#5a4632", "#83704f", "#b7a175"],
		verde = ["#1f2419", "#363d28", "#565c3a"], azul = ["#171d28", "#28334a", "#43526b"], rojo = ["#34120f", "#5f211b", "#8a3a2a"],
		negro = ["#100d12", "#1d1920", "#322c36"], morado = ["#1e1424", "#38243f", "#573c5e"], naranja = ["#4a2411", "#7d431c", "#ad692e"],
		mostaza = ["#3d2c12", "#6f5220", "#a07c36"],
	 }
	Bestiario._arranca()


