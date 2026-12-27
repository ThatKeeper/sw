class_name MArtObjetos
extends RefCounted
## OBJETOS VIVOS DE LAS SALAS: todo lo que cambia mientras juegas (cofres, puertas, verjas, cieno, prensas, vecinos)
## y la penumbra. Lee el estado del mundo y lo dibuja; nunca lo modifica.
# Procede de js/art/objetos.js



static func _arranca():
	Things._arranca()
	Gloom._arranca()


