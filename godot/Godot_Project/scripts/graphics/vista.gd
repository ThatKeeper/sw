class_name Vista
extends RefCounted
## Encuadre de la partida: w x h en unidades de juego, s píxeles de pantalla por unidad.
## El lienzo interno (artC) tiene ART.density píxeles por unidad; Compositor lo amplía a la ventana.

static var s: float = 3.0
static var dpr: float = 1.0
static var res: float = 1.0
static var hud: float = 1.0
static var w := 480
static var h := 270
static var cv: El ## la ventana, a su resolución
static var artC: El
static var G: LienzoPantalla
static var screenG: LienzoPantalla

static func _arranca() -> void:
	cv = Dom.getElementById("game")
	cv.directo_ = true
	screenG = cv.getContext("2d")
	artC = El.new("canvas")
	artC.directo_ = true
	artC.width = 960
	artC.height = 540
	G = artC.getContext("2d")
