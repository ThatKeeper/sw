class_name MEnemies
extends RefCounted
## Base común de todos los enemigos y los tres de la arena original: saqueador, ahorcado (gunner) y coloso (brute).
## Los doce de la campaña están en foes.js y los jefes en bosses.js: cada uno añade su ficha a KINDS y su método de IA.
## Ficha: undead (sale de la tierra), heavy (no se aturde con balas), ghost, fly, big, boss, silver, name.
# Procede de js/enemies.js

static var KINDS
# también avisan con la voz
static var LOUD
static var TELLS
# la cuadrilla: véase el expediente «El turno que no terminó»
static var MINE


static func _arranca():
	KINDS = {
		dummy = { w = 12, h = 26, hp = 24, speed = 0, souls = 0 },
		raider = { w = 12, h = 24, hp = 24, speed = 98, souls = 2, silver = 2, undead = 1, name = "Saqueador" },
		gunner = { w = 12, h = 26, hp = 24, speed = 62, souls = 2, silver = 3, undead = 1, name = "Ahorcado" },
		brute = { w = 24, h = 38, hp = 150, speed = 42, souls = 7, silver = 12, undead = 1, heavy = 1, name = "Coloso" },
	 }
	LOUD = JS.conjunto(["aim", "blink", "scream", "duel", "tollUp", "dropUp", "burst", "charge"])
	TELLS = JS.conjunto(["windup", "slamUp", "chargeUp", "swingUp", "leapUp", "digUp", "throwUp", "castUp", "lassoUp"])
	MINE = JS.conjunto(["miner", "digger", "damned", "experiment", "horror"])


