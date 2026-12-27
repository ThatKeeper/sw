class_name MRevolver
extends RefCounted
## Máquina de estados del revólver. No sabe nada de gráficos, sonido ni jugador:
## recibe acciones independientes y avisa de lo ocurrido con emit(evento, datos).
##
## closed --R pulsar--> latched --R soltar--> opening --> open --R / disparo--> closing --> closed
##
## Ninguna acción bloquea al personaje y se puede salir de cualquier estado.
# Procede de js/revolver.js

static var EMPTY = 0
static var LIVE = 1
static var SPENT = 2
static var FINE = 3


static func _arranca():
	pass


