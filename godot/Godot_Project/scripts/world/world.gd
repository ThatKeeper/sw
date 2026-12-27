class_name MWorld
extends RefCounted
## Escenario: rejilla de casillas de 16 px, colisiones, trazado de balas y objetos interactivos.
## Las dimensiones cambian con cada sala (ver rooms.js); la arena original mide 76x27.
# Procede de js/world.js

static var T = 16
static var MW = 76
static var MH = 27
static var WORLD_W
static var WORLD_H
static var AIR = 0
static var ROCK = 1
static var CRATE = 2
static var PLAT = 3
static var GATE = 4
static var PLANKS = 5
static var CRACK = 6
static var SPIKE = 7
static var GHOST = 8
static var OOZE = 9
static var SEAL = 10
# Lo que frena cuerpos y balas. PLAT y GHOST solo sostienen desde arriba; SPIKE y OOZE hieren al tocarlos.
static var SOLID


static func _arranca():
	WORLD_W = MW * T
	WORLD_H = MH * T
	SOLID = [false, true, true, false, true, true, true, false, false, false, true]
	Mundo._arranca()
	FX._arranca()


static func rnd(a = null, b = null):
	return a + JS.azar() * (b - a)

static func pick(a = null):
	return JS.at(a, int(JS.azar() * a.size()))

static func clamp(v = null, a = null, b = null):
	return a if v < a else b if v > b else v

static func approach(v = null, to = null, d = null):
	return min(to, v + d) if v < to else max(to, v - d)

