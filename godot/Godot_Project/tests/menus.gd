extends SceneTree
## Capturas de pantallas: godot -s tests/menus.gd -- prefijo ANCHOxALTO nombre=expresión ...  ($ = El de un id, M = Menus, P = Portada, O = Opciones, J = Juego)
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func _va(a):
	RenderingServer.render_loop_enabled = false
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	var t = a[1].split("x")
	root.size = Vector2i(int(t[0]), int(t[1]))
	Cine.off = true
	Idioma.pon("es")
	Sonido.quiet = true
	if OS.has_environment("EN"): Equipo.idioma(2)
	if OS.has_environment("HS"): Vista.hud = float(OS.get_environment("HS"))
	if OS.has_environment("ALTO"):
		Principal.yo._alto = float(OS.get_environment("ALTO"))
		Principal.yo._mide()
	if Navegador.tactil: Tactil.start(null)
	for q in a.slice(2):
		if q.begins_with("--"): continue
		var i: int = q.find("=")
		for e in q.substr(i + 1).split(";;"):
			if e == "partida":
				var S = Campana.blank()
				S.flags.m_prologo = true
				for f in ["jefe_cuervo", "d_raices", "w_recortada", "w_carabina", "k_mina", "f_boca", "visto_horror"]: S.flags[f] = true
				S.docs = MDataTextos.DOCS.keys().slice(0, 14)
				var k := 0
				for r in MRooms.ROOMS:
					k += 1
					if k < 60: S.seen[r] = true
				S.silver = 640
				S.souls = 320
				S.at = { obj = "r_seis" }
				Campana.start("pruebas", S)
				if Juego.mode == "talk": Dialogo.close(true)
				Campana.trans = null
				Juego.god = true
				Juego.setMode("play")
				continue
			var x := Expression.new()
			if x.parse(e, ["M", "P", "O", "J", "C", "S", "T", "D", "K", "R", "W", "U", "H", "E"]) != OK: print(e, " ", x.get_error_text())
			x.execute([Menus, Portada, Opciones, Juego, Campana, Secret, Tactil, Dialogo, Cine, null, Prologo, Mundo, MDataHistoria, Equipo])
			if x.has_execute_failed(): print(e, " ", x.get_error_text())
		for f in 40:
			if f == 35: RenderingServer.render_loop_enabled = true
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(a[0] + "-" + q.left(i) + ".png")
		RenderingServer.render_loop_enabled = false
	Principal.yo.sale()
