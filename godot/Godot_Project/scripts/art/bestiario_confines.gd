class_name MArtBestiarioConfines
extends RefCounted
## Dibujo del coyote, el recaudador y del sereno. Mismas reglas que bestiario.js
# Procede de js/art/bestiario-confines.js



static func _arranca():
	JS.asigna(Bestiario.has_, [{ coyote = 1, recaudador = 1, sereno = 1 }])
	Bestiario._arranca_MArtBestiarioConfines()


