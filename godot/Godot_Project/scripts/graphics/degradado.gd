class_name Degradado
extends RefCounted
## Relleno que pasa de un color a otro, en línea o en círculo.

var de: Vector2
var a: Vector2
var r0 := 0.0
var r1 := 0.0
var paradas: Array = []

func _init(p: Vector2, q: Vector2, r := 0.0, R := 0.0) -> void:
	de = p
	a = q
	r0 = r
	r1 = R

func addColorStop(k, c) -> void:
	paradas.append([float(k), Lienzo.color(c)])
	paradas.sort_custom(func(x, y): return x[0] < y[0])

func tono(k: float) -> Color:
	if paradas.is_empty(): return Color(0, 0, 0, 0)
	if k <= paradas[0][0]: return paradas[0][1]
	for i in range(1, paradas.size()):
		if k <= paradas[i][0]: return paradas[i - 1][1].lerp(paradas[i][1], (k - paradas[i - 1][0]) / maxf(0.0001, paradas[i][0] - paradas[i - 1][0]))
	return paradas[-1][1]

func pinta(r: Rect2i) -> Image:
	var i := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var d := a - de
	var l := maxf(0.0001, d.length_squared())
	if r1 <= 0.0 and is_zero_approx(d.x):
		for y in r.size.y: i.fill_rect(Rect2i(0, y, r.size.x, 1), tono((r.position.y + y + 0.5 - de.y) / d.y))
		return i
	if r1 <= 0.0 and is_zero_approx(d.y):
		for x in r.size.x: i.fill_rect(Rect2i(x, 0, 1, r.size.y), tono((r.position.x + x + 0.5 - de.x) / d.x))
		return i
	for y in r.size.y: for x in r.size.x:
		var p := Vector2(r.position) + Vector2(x + 0.5, y + 0.5) - de
		i.set_pixel(x, y, tono((p.length() - r0) / maxf(0.001, r1 - r0) if r1 > 0.0 else p.dot(d) / l))
	return i
