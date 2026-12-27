class_name Hornos
extends RefCounted
## Cuentas punto a punto repartidas entre los núcleos. Cada fila la calcula f(y) y devuelve sus octetos o decimales.

static func filas(alto: int, f: Callable) -> Array:
	var r := []
	r.resize(alto)
	if alto < 24000:
		for y in alto: r[y] = f.call(y)
		return r
	var t := WorkerThreadPool.add_group_task(func(y: int): r[y] = f.call(y), alto, -1, true, "hornos")
	WorkerThreadPool.wait_for_group_task_completion(t)
	return r

## Una lámina RGBA a partir de sus filas (PackedByteArray)
static func lamina(w: int, h: int, f: Callable) -> El:
	var d := PackedByteArray()
	for q in filas(h, f): d.append_array(q)
	var c: El = Dom.createElement("canvas")
	c.width = w
	c.height = h
	c.getContext("2d").pon(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d))
	return c
