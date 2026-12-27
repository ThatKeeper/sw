class_name Trama
extends RefCounted
## Relleno que repite una imagen pequeña.

var img: Image

func _init(i: Image) -> void: img = i

func pinta(r: Rect2i) -> Image:
	var o := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var y := -posmod(r.position.y, h)
	while y < r.size.y:
		var x := -posmod(r.position.x, w)
		while x < r.size.x:
			o.blit_rect(img, Rect2i(0, 0, w, h), Vector2i(x, y))
			x += w
		y += h
	return o
