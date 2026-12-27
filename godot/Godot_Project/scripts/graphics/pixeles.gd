class_name Pixeles
extends RefCounted
## Puntos sueltos de un lienzo: cuatro octetos por punto (rojo, verde, azul, opacidad).

var width: int
var height: int
var data: PackedByteArray

func _init(w = 1, h = 1) -> void:
	width = int(w)
	height = int(h)
	data.resize(width * height * 4)

func imagen() -> Image: return Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, data)
