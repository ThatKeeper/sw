class_name Computo
extends RefCounted
## Estilo ya resuelto de una pieza.

static var _n := 0
var n := 0

# Se heredan
var vars := {}
var color := Color.WHITE
var familia := "serif"
var cuerpo := 16.0
var peso := 400
var cursiva := false
var interlinea := 0.0 ## píxeles; 0 = la de la letra
var inter_f := 0.0 ## proporción heredable
var alinea := "left"
var sin_corte := false
var sombras_txt: Array = []
var oculta := false
var pixelada := false
var sin_raton := false
var tachado = null

# No se heredan
var display := "inline"
var position := "static"
var lados: Array = [null, null, null, null] ## top, right, bottom, left
var ancho = null
var alto = null
var min_w = null
var max_w = null
var min_h = null
var max_h = null
var margen: Array = [0.0, 0.0, 0.0, 0.0] ## null = auto
var relleno_: Array = [0.0, 0.0, 0.0, 0.0]
var relleno: Array = [0.0, 0.0, 0.0, 0.0] ## ya en píxeles
var borde: Array = [0.0, 0.0, 0.0, 0.0]
var borde_c: Array = [Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK]
var borde_s: Array = ["none", "none", "none", "none"]
var fondo := Color(0, 0, 0, 0)
var capas: Array = [] ## degradados y texturas
var opacidad := 1.0
var transform = null
var origen_izq := false
var sombras: Array = []
var radio: Array = [] ## cuatro esquinas, o nada
var contorno := 0.0
var contorno_c := Color.WHITE
var contorno_d := 0.0
var rueda := false ## se puede desplazar
var recorta := false
var zeta := 0
var flota := ""
var despeja := ""
var crece := 0.0
var encoge := 1.0
var base = null
var fila := true
var envuelve := false
var justifica := "normal"
var alinea_i := "normal"
var alinea_c := "normal"
var justifica_i := "stretch"
var alinea_s := ""
var hueco_f = 0.0
var hueco_c = 0.0
var pistas := ""
var g_col := ""
var g_fila := ""
var columnas := ""
var aspecto := 0.0
var recorte := ""
var filtro := ""
var anima: Array = []
var transita := {}
var contenido = null

func _init() -> void:
	_n += 1
	n = _n

func hereda(p: Computo) -> void:
	vars = p.vars
	color = p.color
	familia = p.familia
	cuerpo = p.cuerpo
	peso = p.peso
	cursiva = p.cursiva
	interlinea = p.interlinea
	inter_f = p.inter_f
	alinea = p.alinea
	sin_corte = p.sin_corte
	sombras_txt = p.sombras_txt
	oculta = p.oculta
	pixelada = p.pixelada
	sin_raton = p.sin_raton
	tachado = p.tachado

var _f: Font
func fuente() -> Font:
	if _f == null: _f = Letras.fuente(familia, peso, cursiva)
	return _f
func cuerpo_i() -> int: return maxi(1, int(cuerpo + 0.5))
func linea() -> float:
	if interlinea > 0.0: return interlinea
	return fuente().get_height(cuerpo_i())
