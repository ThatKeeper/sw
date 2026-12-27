extends SceneTree
## Corre el juego entero cuadro a cuadro (lógica, escena, luces, HUD y sonido) por las 163 salas, los menús, las cinemáticas, la portada y las oleadas.
## Busca errores de guion y fugas: godot --headless -s tests/pinta.gd -- parte(0..3) [cuadros]
var n := 14
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func espera(k: int) -> void: for i in k: await process_frame
func limpia() -> void:
	for i in 9:
		if Juego.mode == "play": break
		if Juego.mode == "talk": Dialogo.close(true)
		elif Juego.mode == "menu": Menus.close()
		elif Juego.mode == "cine": Cine.skip()
		else: Juego.setMode("play")
	Campana.trans = null
func teclea(c: String, k := 3) -> void:
	for v in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = OS.find_keycode_from_string(c)
		e.keycode = e.physical_keycode
		e.pressed = v
		Input.parse_input_event(e)
		await espera(k)
func _va(a):
	var parte := int(a[0]) if a.size() else 0
	if a.size() > 1: n = int(a[1])
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Engine.max_fps = 0
	Opciones.profile(3)
	var S = Campana.blank()
	S.flags.m_prologo = true
	for k in ["w_recortada", "w_carabina", "w_fusil", "h_salto", "h_lazo", "h_abismo"]: S.flags[k] = true
	S.at = { obj = "r_seis" }
	S.silver = 900
	Campana.start(1, S)
	limpia()
	Juego.god = true
	var peor := [0.0, ""]
	var k := -1
	var el0 := 0
	var t0 := Time.get_ticks_msec()
	for id in MRooms.ROOMS:
		k += 1
		if k % 4 != parte: continue
		Secret.warp(id)
		limpia()
		await espera(3)
		var t := Time.get_ticks_usec()
		for e in Juego.enemies: e.alert = true
		await teclea(["F", "Space", "R", "Shift", "G"][k % 5], 2)
		await espera(n)
		var ms := (Time.get_ticks_usec() - t) / 1000.0 / (n + 4)
		if ms > peor[0]: peor = [ms, id]
		limpia()
		if el0 == 0: el0 = Performance.get_monitor(Performance.OBJECT_COUNT)
	print("salas en ", Time.get_ticks_msec() - t0, " ms; la más cara ", peor, "; objetos ", el0, " → ", Performance.get_monitor(Performance.OBJECT_COUNT), "; nodos ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), "; memoria ", int(OS.get_static_memory_usage() / 1048576.0), " MB")
	var C: Array = MCampaignCine.CINES.keys()
	for i in C.size():
		if i % 4 != parte: continue
		Cine.play(C[i])
		for q in Cine.on.shots.size():
			await espera(8)
			if Cine.on: Cine.shown = 1e4
			Cine.next()
		limpia()
	for t in ["mapa", "diario", "misiones", "papeles", "equipo", "rest", "mesa", "votos"]:
		Menus.open(t)
		await espera(4)
		await teclea("Down")
		await teclea("Right")
		limpia()
	Juego.setMode("pause")
	await espera(4)
	Portada.opts(true)
	for t in Opciones.TABS:
		Opciones.show(t)
		await espera(4)
	Portada.opts(false)
	Juego.toTitle()
	for v in ["partidas", "capitulos", "oleadas", "muescas", "creditos", "inicio"]:
		Portada.show(v)
		await espera(6)
	Juego.start(0)
	await espera(60)
	Juego.toTitle()
	if parte == 0:
		Campana.start(1, null)
		await espera(200)
	print("fin ", parte, " objetos ", Performance.get_monitor(Performance.OBJECT_COUNT), " memoria ", int(OS.get_static_memory_usage() / 1048576.0), " MB")
	Principal.yo.sale()
