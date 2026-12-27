class_name MEspeciales
extends RefCounted
## EL BOTÓN DERECHO CON EL ARMA CERRADA. Cada arma aprende un truco (objetos a_<arma>) que gasta balas y tarda en volver.
## También la moneda del Túnel de la Huida: tres monedas prestadas que se quedan en la sala cuando sales.
# Procede de js/especiales.js



static func _arranca():
	Special._arranca()
	Coin._arranca()


