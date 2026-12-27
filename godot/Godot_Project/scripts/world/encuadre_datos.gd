class_name MCampaignEncuadre
extends RefCounted
## ENCUADRE. La cámara mira lo que importa: a quién te enfrentas, dónde vas a caer, qué verja acaba de abrirse y con quién hablas.
## Game.camTarget sigue siendo la única cámara; aquí se le suman desvíos con tope. El acercamiento se aplica al dibujo terminado, antes del indicador,
## y Game.mouse lo deshace, así que apuntar es igual con él que sin él.
# Procede de js/campaign/encuadre.js



static func _arranca():
	Encuadre._arranca()
	Retrato._arranca()


