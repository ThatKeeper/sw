extends SceneTree
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func _va():
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	root.size = Vector2i(1280, 720)
	Portada.opts(true)
	Opciones.show("audio")
	for i in 30: await process_frame
	var e = Dom.id("gen").closest(".opt")
	var p = func(f, e, h):
		print("  ".repeat(h), e.tag, ".", e.className, " x ", e.x, " w ", e.w, " max ", Maqueta.ancho_max(e) if e.cs else 0, " ", e.txt)
		for q in e.children_: f.call(f, q, h + 1)
	p.call(p, e, 0)
	print(e.padre().w, " ", e.padre().padre().w)
	Principal.yo.sale()
