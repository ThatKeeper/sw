class_name Navegador
extends RefCounted
## Lo que el juego quiere saber del aparato en el que está.

static var tactil := "--tactil" in OS.get_cmdline_user_args() or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
static var maxTouchPoints := 5 if tactil else 0
static var hardwareConcurrency := OS.get_processor_count()
static var connection = null
static var serviceWorker = null
static var standalone := true
static var userAgent := "Godot " + OS.get_name()
static var wakeLock = null
static func vibrate(ms = 0):
	if ms is Array: ms = ms[0] if ms else 0
	if JS.t(ms): Input.vibrate_handheld(int(JS.num(ms)))
	return true
## Mandos con la forma de la API del navegador: ejes y diecisiete botones
static func getGamepads(): return mandos()

const BOTONES := [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, -1, -2, JOY_BUTTON_BACK, JOY_BUTTON_START, JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_GUIDE]
static var _de_prueba = null ## un mando fingido, para las pruebas
static func mandos() -> Array:
	if _de_prueba != null: return [_de_prueba]
	var r := []
	for i in Input.get_connected_joypads():
		var b := []
		for q in BOTONES:
			var v := Input.get_joy_axis(i, JOY_AXIS_TRIGGER_LEFT) if q == -1 else Input.get_joy_axis(i, JOY_AXIS_TRIGGER_RIGHT) if q == -2 else float(Input.is_joy_button_pressed(i, q))
			b.append({ pressed = v > 0.4, value = v })
		r.append({ index = i, id = Input.get_joy_name(i), connected = true, mapping = "standard", timestamp = JS.ahora(), buttons = b,
			axes = [Input.get_joy_axis(i, JOY_AXIS_LEFT_X), Input.get_joy_axis(i, JOY_AXIS_LEFT_Y), Input.get_joy_axis(i, JOY_AXIS_RIGHT_X), Input.get_joy_axis(i, JOY_AXIS_RIGHT_Y)],
			vibrationActuator = Vibra.new(i) })
	return r
class Vibra extends RefCounted:
	var i: int
	func _init(n: int) -> void: i = n
	func playEffect(_t, o):
		Input.start_joy_vibration(i, JS.g(o, "weakMagnitude") if JS.g(o, "weakMagnitude") else 0.0, JS.g(o, "strongMagnitude") if JS.g(o, "strongMagnitude") else 0.0, float(JS.g(o, "duration")) / 1000.0)
		return null
