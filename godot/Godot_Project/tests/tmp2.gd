extends SceneTree
func _initialize():
	var a := OS.get_cmdline_user_args()[0]
	if a == "dom" or a == "vis":
		var n := Node2D.new()
		root.add_child(n)
		Dom.ventana_mide(1280, 720, 1)
		Dom.monta(n.get_canvas_item())
	if a == "vis": Vista._arranca()
	if a == "h":
		var h := Hojas
		pass
	quit()
