class_name MArtGente
extends RefCounted
## PERSONAJES NO JUGADORES. Un solo dibujante y una ficha por persona (look, en data/gente.js): así cada vecino
## tiene silueta propia sin repetir código. f: 0-3, respiración.
# Procede de js/art/gente.js



static func _arranca():
	Gente._arranca()


