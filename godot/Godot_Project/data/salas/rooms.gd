class_name MRooms
extends RefCounted
## Salas de la campaña. Cada sala ocupa celdas de 32x18 casillas en la cuadrícula del mundo (como el mapa del jugador),
## así las conexiones se deducen por vecindad: basta con declarar qué lados están abiertos ("L0 R1 U0 D2").
## La geometría y los objetos se escriben con un lenguaje mínimo en js/data/salas-*.js (ver docs/ARQUITECTURA.md).
# Procede de js/rooms.js

# suelo de cada celda en la fila local 15
static var CW = 32
static var CH = 18
static var FLOOR = 15
static var ROOMS = {}
static var OP_TILE


static func _arranca():
	OP_TILE = { R = MWorld.ROCK, A = MWorld.AIR, X = MWorld.CRATE, K = MWorld.CRACK, O = MWorld.OOZE, W = MWorld.PLANKS, Z = MWorld.SEAL }
	Salas._arranca()


static func defRooms(list = null):
	for r in list:
		ROOMS[r.get("id")] = r

