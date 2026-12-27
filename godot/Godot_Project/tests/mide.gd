extends SceneTree
## Cuánto cuesta cada pieza de un paso de simulación: godot --headless -s tests/mide.gd -- sala
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func m(n: String, f: Callable, v := 200) -> void:
	var t := Time.get_ticks_usec()
	for i in v: f.call()
	print("%-22s %8.1f us" % [n, (Time.get_ticks_usec() - t) / float(v)])
func _va(a):
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Principal.yo.set_process(false)
	Cine.off = true
	Idioma.pon("es")
	Opciones.profile(2)
	var S = Campana.blank()
	S.flags.m_prologo = true
	Campana.start(1, S)
	Dialogo.close(true)
	Juego.setMode("play")
	Secret.warp(a[0])
	Campana.trans = null
	Dialogo.close(true)
	Juego.setMode("play")
	Juego.god = true
	var p = Juego.player
	var d := 1 / 120.0
	m("paso entero", func(): Juego.step(d), 400)
	m("Campana.busy", func(): Campana.busy(d))
	m("Asist.hold", func(): Asist.hold(d))
	m("Wheel+Ojo", func():
		Wheel.update(d)
		Ojo.update(d))
	m("jugador", func(): p.update(d))
	for e in Juego.enemies: m("enemigo " + e.kind + (" alerta" if e.alert else ""), func(): e.update(d))
	m("Mundo.update", func(): Mundo.update(d))
	m("balas", func(): Juego.updateShots(d))
	m("almas", func(): Juego.updateSouls(d))
	m("FX", func(): FX.update(d))
	m("Campana.update", func(): Campana.update(d, d))
	m("moveCam", func(): Juego.moveCam(d))
	if a.size() > 1:
		for q in a.slice(1):
			var e := Expression.new()
			if e.parse(q, ["J", "P", "d"]) == OK: m(q, func(): e.execute([Juego, p, d], self))
	Principal.yo.sale()
