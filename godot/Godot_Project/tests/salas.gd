extends SceneTree
## Capturas de salas: godot -s tests/salas.gd -- prefijo perfil sala[:x:y[:orden]] ...   (perfil 0..3, orden es una expresión)
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func espera(n: int, ver := false) -> void:
	for i in n:
		if ver and i == n - 5: RenderingServer.render_loop_enabled = true
		await process_frame
func foto(f: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(f)
	RenderingServer.render_loop_enabled = false
func _va(a):
	RenderingServer.render_loop_enabled = false
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Cine.off = true
	Idioma.pon("es")
	Sonido.quiet = true
	Opciones.profile(int(a[1]))
	Campana.start("pruebas", null)
	Campana.S.flags.m_prologo = true
	Dialogo.live = false
	if Juego.mode == "talk": Dialogo.close(true)
	Campana.trans = null
	Juego.god = true
	Juego.setMode("play")
	for q in a.slice(2):
		var p = q.split(":")
		Secret.warp(p[0])
		Campana.trans = null
		if Juego.mode != "play":
			Dialogo.close(true)
			Juego.setMode("play")
		Secret.still = true
		if p.size() > 2:
			Juego.player.x = float(p[1]) * 16
			Juego.player.y = float(p[2]) * 16
		Juego.snapCam()
		var t := Time.get_ticks_msec()
		await espera(40)
		if p.size() > 3:
			var e := Expression.new()
			if e.parse(p[3], ["J", "P"]) == OK: e.execute([Juego, Juego.player])
		print(p[0], " ms/cuadro ", (Time.get_ticks_msec() - t) / 40.0, " ordenes ", Vista.G.ordenes, " luces ", Composicion.lit)
		await espera(6, true)
		await foto(a[0] + "-" + p[0] + ".png")
	Principal.yo.sale()
