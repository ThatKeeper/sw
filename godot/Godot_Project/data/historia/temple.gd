class_name TEMPLE
extends RefCounted
## Progresión: habilidades compradas con almas, piezas de armero, y qué es cada objeto importante.
## El efecto de cada habilidad vive donde ocurre (Camp.up('id')); aquí solo hay textos y precios.
# «TEMPLE» en js/data/mejoras.js

# Enemigos con nombre: vida multiplicada, tamaño de la recompensa y título
static var max_ = 15
static var dmg = 0.03


static func _arranca():
	pass


# sumidero de plata sobrante: sube todas las armas
static func cost(n = null):
	return 180 + n * 85

