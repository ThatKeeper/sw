class_name Botones
extends RefCounted
## Nombre y dibujo de los botones del mando que se esté usando. Se decide por el nombre que da el sistema y cambia solo al cambiar de mando.

const XBOX := ["A", "B", "X", "Y", "LB", "RB", "LT", "RT", "Vista", "Menú", "L3", "R3", "Cruceta arriba", "Cruceta abajo", "Cruceta izq.", "Cruceta dcha."]
const PLAY := ["Cruz", "Círculo", "Cuadrado", "Triángulo", "L1", "R1", "L2", "R2", "Crear", "Options", "L3", "R3", "Cruceta arriba", "Cruceta abajo", "Cruceta izq.", "Cruceta dcha."]
const NINT := ["B", "A", "Y", "X", "L", "R", "ZL", "ZR", "−", "+", "L3", "R3", "Cruceta arriba", "Cruceta abajo", "Cruceta izq.", "Cruceta dcha."]
const TONO := [["#3f8f4f", "#b0322f", "#2f62a8", "#c99a2e"], ["#4a74b8", "#b8443f", "#b0639a", "#3f8f6f"], ["#8a8a86", "#8a8a86", "#8a8a86", "#8a8a86"]]
static var _elegido := 0
static var _dib := {}

static func fuerza(n: int) -> void:
	_elegido = n
	if Dom.body.classList.contains("ready"): Teclas.paint()
static func tipo() -> int:
	if _elegido: return _elegido - 1
	if Navegador._de_prueba != null: return de(Navegador._de_prueba.id)
	for i in Input.get_connected_joypads(): return de(Input.get_joy_name(i))
	return 0
static func de(nombre_: String) -> int:
	var n := nombre_.to_lower()
	for k in ["ps3", "ps4", "ps5", "playstation", "dualshock", "dualsense", "sony", "wireless controller"]: if n.contains(k) and not n.contains("xbox"): return 1
	for k in ["nintendo", "switch", "joy-con", "joycon"]: if n.contains(k): return 2
	return 0
static func nombre(i) -> String:
	i = int(i)
	var l: Array = [XBOX, PLAY, NINT][tipo()]
	return Idioma.t(l[i]) if i >= 0 and i < l.size() else ""

## Cambia el recuadro de la tecla por el dibujo del botón
static func pon(k: El) -> void:
	var i = Teclas.button(k.dataset.get("key")) if Mando.on else null
	if i == null and Mando.on and k.dataset.get("key") == "Escape": i = 9
	var si: bool = i != null and int(i) >= 0
	k.classList.toggle("boton", si)
	if si:
		k.setAttribute("aria-label", nombre(i))
		k.replaceChildren(dibujo(tipo(), int(i)))
	else: k.removeAttribute("aria-label")

static func dibujo(t: int, i: int) -> El:
	var c := El.new("canvas")
	var ancho := 34 if i in [4, 5, 6, 7, 10, 11] else 24
	c.width = ancho
	c.height = 24
	c.style.width = "%.2fem" % (1.9 * ancho / 24.0)
	var g = c.getContext("2d")
	if i < 4: _cara(g, t, i)
	elif i in [12, 13, 14, 15]: _cruceta(g, i - 12)
	elif i in [8, 9]: _menu(g, t, i)
	else:
		MArtPixel.R(g, 1, 4, 32, 17, "#0b0608")
		MArtPixel.R(g, 3, 6, 28, 13, "#4b4038")
		MArtPixel.R(g, 3, 6, 28, 2, "#77716a")
		_letra(g, [XBOX, PLAY, NINT][t][i], 17, 13, "#ecdfb8")
	return c
static func _letra(g, l: String, x: float, y: float, col: String) -> void:
	g.fillStyle = col
	g.font = "700 12px 'Zilla Slab'"
	g.textAlign = "center"
	g.textBaseline = "middle"
	g.fillText(l, x, y)
static func _cara(g, t: int, i: int) -> void:
	MArtPixel.D(g, 12, 12, 11, "#0b0608")
	MArtPixel.D(g, 12, 12, 9, "#2a211d" if t == 1 else TONO[t][i])
	if t != 1:
		_letra(g, [XBOX, PLAY, NINT][t][i], 12, 12.5, "#fff6dc")
		return
	var c: String = TONO[1][i]
	match i:
		0:
			MArtPixel.L(g, 8, 8, 16, 16, 2, c)
			MArtPixel.L(g, 16, 8, 8, 16, 2, c)
		1: MArtPixel.O(g, 12, 12, 5, c, 0, TAU, 2)
		2:
			for q in [[8, 8, 8, 2], [8, 14, 8, 2], [8, 8, 2, 8], [14, 8, 2, 8]]: MArtPixel.R(g, q[0], q[1], q[2], q[3], c)
		3:
			MArtPixel.L(g, 12, 7, 17, 16, 2, c)
			MArtPixel.L(g, 12, 7, 7, 16, 2, c)
			MArtPixel.L(g, 7, 16, 17, 16, 2, c)
static func _cruceta(g, d: int) -> void:
	for q in [[8, 1, 8, 22], [1, 8, 22, 8]]: MArtPixel.R(g, q[0], q[1], q[2], q[3], "#0b0608")
	for q in [[9, 2, 6, 20], [2, 9, 20, 6]]: MArtPixel.R(g, q[0], q[1], q[2], q[3], "#4b4038")
	var q: Array = [[9, 2, 6, 7], [9, 15, 6, 7], [2, 9, 7, 6], [15, 9, 7, 6]][d]
	MArtPixel.R(g, q[0], q[1], q[2], q[3], "#f5a623")
static func _menu(g, t: int, i: int) -> void:
	MArtPixel.D(g, 12, 12, 10, "#0b0608")
	MArtPixel.D(g, 12, 12, 8, "#4b4038")
	if t == 2:
		MArtPixel.R(g, 8, 11, 8, 2, "#ecdfb8")
		if i == 9: MArtPixel.R(g, 11, 8, 2, 8, "#ecdfb8")
	elif i == 9: for y in [8, 11, 14]: MArtPixel.R(g, 8, y, 8, 1, "#ecdfb8")
	else: for q in [[7, 8, 6, 5], [11, 11, 6, 5]]: 
		MArtPixel.R(g, q[0], q[1], q[2], q[3], "#ecdfb8")
		MArtPixel.R(g, q[0] + 1, q[1] + 1, q[2] - 2, q[3] - 2, "#4b4038")
