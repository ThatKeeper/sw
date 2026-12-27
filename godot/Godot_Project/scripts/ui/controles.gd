class_name MUiControles
extends RefCounted
## CONTROLES. Traduce lo que se pulsa (tecla, botón del ratón o del mando) a la acción que el juego entiende.
## El juego sigue preguntando por KeyR, Mouse0…: aquí se decide qué tecla física es «KeyR» para quien juega.
# Procede de js/ui/controles.js

static var ACTIONS


static func _arranca():
	ACTIONS = [
		["KeyA", "Ir a la izquierda", "Moverse"], ["KeyD", "Ir a la derecha", "Moverse"], ["Space", "Saltar", "Moverse", 0],
		["ShiftLeft", "Dash", "Moverse", 1], ["KeyS", "Bajar de una plataforma", "Moverse"], ["KeyC", "Lazo", "Moverse", 14],
		["Mouse0", "Disparar", "Arma", 7], ["KeyF", "Culatazo", "Arma", 5], ["KeyR", "Abrir y cerrar el arma", "Arma", 3],
		["KeyE", "Expulsar, palanca o usar", "Arma", 2], ["Mouse2", "Cargar una bala", "Arma", 6], ["KeyQ", "Rueda de armas", "Arma", 4],
		["Digit1", "Revólver", "Arma"], ["Digit2", "Escopeta", "Arma"], ["Digit3", "Carabina", "Arma"], ["Digit4", "Fusil", "Arma"],
		["KeyV", "Ojo Muerto", "Cuerpo", 11], ["KeyG", "Beber de la petaca", "Cuerpo", 12], ["KeyM", "Mapa", "Cuadernos", 8],
		["KeyJ", "Cuaderno", "Cuadernos", 13], ["KeyK", "Encargos", "Cuadernos"], ["KeyN", "Expedientes", "Cuadernos"], ["KeyI", "Alforja", "Cuadernos", 15],
	]
	Teclas._arranca()
	Mando._arranca()
	Aid._arranca()
	JS.addEventListener("gamepadconnected", _ACTIONS)
	JS.addEventListener("gamepaddisconnected", _f)


static func _ACTIONS():
	Interfaz.say("Mando conectado")

static func _f():
	Mando.use(false)
	if Juego.mode == "play":
		Juego.togglePause()

