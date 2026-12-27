extends SceneTree
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func _va():
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	root.size = Vector2i(2400, 1080)
	await process_frame
	Tactil.use(true)
	await process_frame
	print(Tactil.in_, " ", Tactil.W, " ", Tactil.H, " ", Tactil.U, " ", Tactil.flip)
	for k in Tactil.B: print(k, " ", Tactil.B[k].x, " ", Tactil.B[k].y, " ", Tactil.PLACE[k], " ", Tactil.B[k].c.style.cssText, " -> ", Tactil.B[k].c.x)
	Principal.yo.sale()
