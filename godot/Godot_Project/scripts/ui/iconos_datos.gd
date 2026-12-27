class_name MUiIconos
extends RefCounted
## ICONOS. Grabados pequeños de 24x24 píxeles dibujados con las mismas primitivas que el resto del juego.
## Icons.el('candado', 'bronce') devuelve un lienzo para el HTML; Icons.put(g, ...) lo pinta en el HUD.
# Procede de js/ui/iconos.js

static var TONES


static func _arranca():
	TONES = {
		hueso = ["#dfcd9f", "#83704f"], bronce = ["#d9a24a", "#8a5a24"], rojo = ["#d8493c", "#7f1420"], oliva = ["#a3ad68", "#5d6a3a"],
		violeta = ["#c794dc", "#633079"], acero = ["#b9bab4", "#57545a"], gris = ["#8a8274", "#4a443c"], tinta = ["#2c1a13", "#6d4d37"],
		sangre = ["#7f1420", "#4c0c15"],
	 }
	ICONS._arranca()
	Iconos._arranca()


