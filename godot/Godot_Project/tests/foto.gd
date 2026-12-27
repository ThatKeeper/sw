extends SceneTree
## Capturas: godot -s tests/foto.gd -- salida.png fotogramas [tecla@fotograma...]
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	var a := OS.get_cmdline_user_args()
	_va.call_deferred(a)
func _va(a):
	RenderingServer.render_loop_enabled = false
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	var t := Time.get_ticks_msec()
	for i in int(a[1]):
		for q in a.slice(2):
			var p = q.split("@")
			if int(p[1]) == i or int(p[1]) == i - 4:
				var e := InputEventKey.new()
				e.physical_keycode = OS.find_keycode_from_string(p[0])
				e.keycode = e.physical_keycode
				e.pressed = int(p[1]) == i
				Input.parse_input_event(e)
		if i == int(a[1]) - 4: RenderingServer.render_loop_enabled = true
		await process_frame
	print("ms/cuadro ", (Time.get_ticks_msec() - t) / float(a[1]), " modo ", Juego.mode, " ordenes ", Vista.G.ordenes, " vista ", Vista.w, "x", Vista.h, " s", Vista.s)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[0])
	Principal.yo.sale()
