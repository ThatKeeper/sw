extends SceneTree
## Comprueba que todo lo que el juego puede hacer sonar existe y suena de verdad: godot --headless -s tests/audio.gd
var mal := 0
func ok(b: bool, t: String) -> void:
	if not b:
		mal += 1
		print("MAL  ", t)
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func pico(b: String) -> float: return AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index(b), 0)
func espera(s: float) -> void: # tiempo de verdad: los altavoces no saben de fotogramas
	var t := Time.get_ticks_msec() + s * 1000
	await process_frame
	while Time.get_ticks_msec() < t: await process_frame
func _va():
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Cine.off = true
	Idioma.pon("es")
	Campana.start("pruebas", null)
	Dialogo.live = false
	if Juego.mode == "talk": Dialogo.close(true)
	Campana.trans = null
	Juego.god = true
	Juego.setMode("play")
	# 1. todas las llamadas literales del código encuentran su archivo
	var re := RegEx.create_from_string('Sonido\\.play\\("(\\w+)"')
	var usados := {}
	var pila := ["res://scripts"]
	while pila:
		var d: String = pila.pop_back()
		for s in DirAccess.get_directories_at(d): pila.append(d + "/" + s)
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				for m in re.search_all(FileAccess.get_file_as_string(d + "/" + f)): usados[m.get_string(1)] = 1
	for n in usados: ok(n in Sonido.names, "efecto sin archivo: " + n)
	for t in Sonido.temas:
		for k in ["-calma", "-combate"]:
			if k == "-combate" and Sonido.temas[t].bpm[0] == Sonido.temas[t].bpm[1] or t == "portada": continue
			if k == "-calma" and Sonido.temas[t].get("gallop"): continue
			ok(Recursos.idx.musica.has(t + k), "tema sin archivo: " + t + k)
	for id in MEnemies.KINDS:
		if id == "dummy": continue
		for ev in ["alerta", "ataque", "dolor", "muerte", "calma"]: ok(Sonido._tomas.has("enemigos/%s-%s" % [id, ev]), "grito sin archivo: %s %s" % [id, ev])
	print("efectos usados ", usados.size(), " de ", Sonido.names.size(), "  temas ", Sonido.temas.size())
	# 2. suenan
	print(range(12).map(func(i): return "%s %.1f" % [AudioServer.get_bus_name(i), AudioServer.get_bus_volume_db(i)]), AudioServer.is_bus_mute(0))
	Secret.warp("camino")
	await espera(3)
	print("Musica %.1f  Ambiente %.1f  reverb %.2f sitio %s tema %s" % [pico("Musica"), pico("Ambiente"), AudioServer.get_bus_effect(AudioServer.get_bus_index("Efectos"), 0).wet, Orquesta.sitio, Sonido.theme])
	ok(pico("Musica") > -60, "la música no suena")
	ok(pico("Ambiente") > -60, "el ambiente no suena")
	Sonido.play("shot")
	await espera(0.06)
	print("Efectos %.1f" % pico("Efectos"))
	ok(pico("Efectos") > -40, "el disparo no suena")
	var p = Juego.player
	Sonido.place(p.x + 250, p.y, func(): Sonido.play("slam"))
	Sonido.talk("clara", "a", 1)
	Sonido.play("uiSello")
	await espera(0.06)
	print("Lejos %.1f/%.1f Muro %.1f  Voces %.1f  Interfaz %.1f" % [pico("EfectosLejos"), pico("EfectosMuyLejos"), pico("EfectosMuro"), pico("Voces"), pico("Interfaz")])
	ok(pico("Voces") > -60, "las voces no suenan")
	ok(pico("Interfaz") > -60, "la interfaz no suena")
	# 3. relevo del bucle
	var d = Sonido.deck
	var cur: int = d.cur
	d.a[cur].seek(d.bucle - 0.3)
	await espera(0.5)
	ok(d.cur != cur and d.a[d.cur].playing, "el bucle no se releva")
	print("tras el relevo ", d.a[d.cur].get_playback_position())
	Sonido.heat = 1
	await espera(0.4)
	print("tema en combate ", Sonido.deck.key, " viejos ", Sonido._viejos.size())
	Orquesta.descubre(2)
	for q in ["entranas", "linde"]: Sonido.ambience({ entranas = "maquina", linde = "viento" }[q])
	for q in 12:
		Orquesta._suelta()
	await espera(1.5)
	print("partituras hechas ", Sintesis._ya.size(), "  capas %.1f ambiente %.1f altavoces %d" % [pico("Capas"), pico("Ambiente"), Sonido._suenan.size()])
	print("audio: ", "BIEN" if mal == 0 else "%d fallos" % mal)
	Principal.yo.sale(mal)
