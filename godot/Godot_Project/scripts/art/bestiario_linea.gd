class_name MArtBestiarioLinea
extends RefCounted
## Dibujo de la plantilla: guarda, fogonero, escribiente y buitre. Mismas reglas que bestiario.js
# Procede de js/art/bestiario-linea.js



static func _arranca():
	JS.asigna(Bestiario.has_, [{ guarda = 1, fogonero = 1, escribiente = 1, buitre = 1 }])
	Bestiario._arranca_MArtBestiarioLinea()


