class_name MGame
extends RefCounted
## Reglas de la partida, comunes a la campaña y al modo Oleadas: oleadas, disparos, objetos, estilo y bucle principal.
# Procede de js/game.js

static var WAVES
static var LEARN
static var RANKS
static var STEP


static func _arranca():
	WAVES = [
		["raider", "raider", "raider", "raider"], ["raider", "raider", "gunner", "raider", "gunner", "raider", "gunner"],
		["brute", "raider", "gunner", "raider", "gunner", "raider", "raider", "gunner"],
		["raider", "raider", "gunner", "gunner", "raider", "raider", "brute", "gunner", "raider", "gunner", "raider", "raider"],
		["brute", "raider", "gunner", "gunner", "raider", "raider", "brute", "gunner", "raider", "gunner", "raider", "brute", "raider", "gunner"],
	]
	LEARN = {
		"1": ["jump", "Doble salto", "Pulsa saltar otra vez en el aire"],
		"2": ["hands", "Manos de pistolero", "La ventana de ritmo al cargar llega antes: sube el tempo"],
		"3": ["fan", "Abanicado", "Mantén el disparo para vaciar el tambor de golpe"],
	}
	RANKS = [[0, ""], [25, "Forastero"], [80, "Bandido"], [160, "Pistolero"], [260, "Forajido"], [380, "Leyenda"]]
	STEP = 1 / 120.0
	Juego._arranca()


