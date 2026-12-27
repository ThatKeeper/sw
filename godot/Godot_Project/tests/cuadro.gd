extends SceneTree
## Reparto del tiempo de un fotograma: [xvfb-run] godot [--headless] -s tests/cuadro.gd -- perfil sala...
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func _va(a):
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Cine.off = true
	Idioma.pon("es")
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Opciones.profile(int(a[0]))
	Perfiles.watch.off = true
	var S = Campana.blank()
	S.flags.m_prologo = true
	Campana.start(1, S)
	Juego.god = true
	for id in a.slice(1):
		Secret.warp(id)
		Campana.trans = null
		if Juego.mode == "talk": Dialogo.close(true)
		Juego.setMode("play")
		for i in 60: await process_frame
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
		var n := 60
		var t := Time.get_ticks_usec()
		var P := {}
		for i in n:
			await process_frame
		var medio := (Time.get_ticks_usec() - t) / float(n) / 1000.0
		Principal.yo.set_process(false)
		var tab := {}
		for q in [["tick", func(): Pintor.tick(1 / 60.0)], ["frame", func(): Pintor.frame()], ["interfaz", func(): Interfaz.update()], ["dom", func(): Dom.cuadro()], ["sonido", func(): Sonido.cuadro(1 / 60.0)], ["pasos", func():
			Juego.step(1 / 120.0)
			Juego.step(1 / 120.0)]]:
			var s := 0
			for i in 20:
				await process_frame
				var t1 := Time.get_ticks_usec()
				q[1].call()
				s += Time.get_ticks_usec() - t1
			tab[q[0]] = snappedf(s / 20000.0, 0.01)
		Principal.yo.set_process(true)
		print(id, " fotograma ", snappedf(medio, 0.1), " ms ", tab, " órdenes ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " cpu dibujo ", snappedf(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()), 0.01), " gpu ", snappedf(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()), 0.01))
	Principal.yo.sale()
