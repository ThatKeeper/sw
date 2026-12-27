extends SceneTree
func _initialize():
	var a := OS.get_cmdline_user_args()
	var n := Node2D.new()
	root.add_child(n)
	Dom.ventana_mide(1280, 720, 1)
	Dom.monta(n.get_canvas_item())
	Vista._arranca()
	for i in ArranqueDatos.PASOS: if i < int(a[0]): ArranqueDatos.paso(i)
	quit()
