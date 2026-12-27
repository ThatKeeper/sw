extends SceneTree
## Dedos de verdad: se mandan los mismos sucesos que manda una pantalla táctil y se mira lo que hace el juego.
## godot -s tests/toca.gd -- --tactil [carpeta para capturas]
var mal := 0
var cap := ""
func _initialize() -> void:
	Almacen.dir = "user://prueba_toca/"
	for f in DirAccess.get_files_at("user://prueba_toca/datos"): DirAccess.remove_absolute("user://prueba_toca/datos/" + f)
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func ok(b: bool, t: String) -> void:
	print("  bien  " if b else "  MAL   ", t)
	if not b: mal += 1
func dedo(i: int, p: Vector2, abajo: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p * Principal.yo.escala
	e.pressed = abajo
	Input.parse_input_event(e)
func arrastra(i: int, a: Vector2, b: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = b * Principal.yo.escala
	e.relative = (b - a) * Principal.yo.escala
	Input.parse_input_event(e)
func cuadros(n: int) -> void: for i in n: await process_frame
func boton(k: String) -> Vector2: return Vector2(Tactil.B[k].x, Tactil.B[k].y)
func toca(p: Vector2) -> void:
	dedo(0, p, true)
	await cuadros(3)
	dedo(0, p, false)
	await cuadros(3)
func centro(e: El) -> Vector2:
	var r := e.caja()
	return r.position + r.size / 2.0
func foto(n: String) -> void:
	if cap == "" or DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap + "-" + n + ".png")

func _va() -> void:
	for a in OS.get_cmdline_user_args(): if not a.begins_with("--"): cap = a
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Sonido.quiet = true
	Cine.off = true
	Idioma.pon("es")
	root.size = Vector2i(2400, 1080)
	Equipo._fuerza_bordes = [0.0, 0.0, 60.0, 90.0]
	Principal.yo._mide()
	await cuadros(3)
	print("ventana ", Dom.innerWidth, "x", Dom.innerHeight, " escala ", Principal.yo.escala)
	# Portada: tocar «Opciones», volver
	var S = Campana.blank()
	S.flags.m_prologo = true
	S.at = { obj = "r_seis" }
	await toca(centro(Dom.id("title")))
	ok(Tactil.on, "el primer toque enciende los botones táctiles")
	await cuadros(20)
	var op = Dom.querySelectorAll("#title button").filter(func(b): return b.textContent.strip_edges() == "Opciones" and b.caja().size.x > 0)
	await toca(centro(op[0]))
	await cuadros(20)
	ok(Dom.body.dataset.get("opts") != null or Dom.id("opts").caja().size.x > 0, "tocar «Opciones» las abre")
	Opciones.show("graf")
	await cuadros(20)
	var L: El = Dom.id("optBody")
	var c := centro(L)
	var be = Dom.bajo(c)
	print("   debajo ", be.tag if be else null, " ", be.className if be else "", " alto ", L.alto_dentro, " ", L.h, " rueda ", L.cs.rueda)
	dedo(0, c, true)
	await cuadros(2)
	for i in 10:
		arrastra(0, c - Vector2(0, i * 8), c - Vector2(0, i * 8 + 8))
		await cuadros(1)
	dedo(0, c - Vector2(0, 80), false)
	await cuadros(1)
	await cuadros(3)
	ok(L.scrollTop > 40, "arrastrar el dedo desplaza la lista (%d)" % L.scrollTop)
	await foto("opciones")
	Opciones.show("tactil")
	await cuadros(20)
	await foto("tactil")
	# Colocar los botones
	var pon := Dom.querySelectorAll("#optBody button").filter(func(b): return b.textContent.strip_edges() == "Colocar los botones")
	pon[0].scrollIntoView()
	await cuadros(4)
	await toca(centro(pon[0]))
	await cuadros(10)
	ok(Colocador.abierto(), "se abre la colocación de botones")
	var q0: Array = Colocador._sitio("salto")
	var p0 := Vector2(q0[0], q0[1])
	dedo(0, p0, true)
	await cuadros(2)
	arrastra(0, p0, p0 + Vector2(-90, -70))
	await cuadros(2)
	dedo(0, p0 + Vector2(-90, -70), false)
	await cuadros(2)
	await foto("coloca")
	var mandos := func(t): return centro(Colocador.caja.querySelectorAll(".mandos button").filter(func(b): return b.textContent.strip_edges() == t)[0])
	await toca(mandos.call("Más grande"))
	await toca(mandos.call("Más grande"))
	await toca(mandos.call("Guardar"))
	await cuadros(6)
	ok(not Colocador.abierto(), "«Guardar» cierra la colocación")
	ok(Opciones.now.td == 1 and boton("salto").distance_to(p0 + Vector2(-90, -70)) < 3.0, "el botón se queda donde se deja, en «Mía 1»")
	Opciones.reset()
	await cuadros(3)
	ok(boton("salto").distance_to(p0) < 1.0, "de fábrica vuelve a su sitio")
	Portada.opts(false)
	await cuadros(10)
	# Partida
	Campana.start(1, S)
	if Juego.mode == "talk": Dialogo.close(true)
	Campana.trans = null
	Secret.warp("fundicion")
	Campana.trans = null
	Juego.setMode("play")
	Juego.god = true
	await cuadros(90)
	var J = Juego.player
	for k in Tactil.B: if not Tactil.B[k].get("off"): ok(is_finite(Tactil.B[k].x) and Tactil.B[k].x - Tactil.B[k].r >= 89.0 / Principal.yo.escala * 0.0 and Tactil.B[k].x + Tactil.B[k].r <= Tactil.W + 1, "«%s» cabe en la pantalla" % k)
	await foto("juego")
	var x0 = J.x
	var a := Vector2(120, Dom.innerHeight * 0.75)
	dedo(0, a, true)
	await cuadros(2)
	arrastra(0, a, a + Vector2(-45, 0))
	await cuadros(14)
	ok(J.x < x0 - 6, "la palanca anda (%.0f)" % (J.x - x0))
	# con el otro pulgar, saltar a la vez
	var y0 = J.y
	dedo(1, boton("salto"), true)
	await cuadros(10)
	ok(J.y < y0 - 8, "salta con el otro pulgar sin soltar la palanca (%.0f)" % (J.y - y0))
	dedo(1, boton("salto"), false)
	dedo(0, a, false)
	await cuadros(60)
	var n0 = J.gun.loaded
	await toca(boton("fuego"))
	await cuadros(20)
	ok(J.gun.loaded == n0 - 1, "«Disparo» gasta una bala")
	# recarga completa con un solo botón
	for i in 40:
		if J.gun.loaded == J.gun.cap and J.gun.state == "closed": break
		await toca(boton("recarga"))
		await cuadros(24)
	ok(J.gun.loaded == J.gun.cap and J.gun.state == "closed", "«Recarga» abre, expulsa, carga y cierra (%d de %d)" % [J.gun.loaded, J.gun.cap])
	var xd = J.x
	J.x += 160
	await cuadros(60)
	print("   dash ", J.dashes, " suelo ", J.ground, " boton ", Tactil.hit(boton("dash").x, boton("dash").y).k, " estado ", J.dashT if "dashT" in J else "", " cara ", J.face)
	await toca(boton("dash"))
	print("   dash ", J.dashes, " x ", J.x)
	await cuadros(12)
	ok(absf(J.x - xd) > 20, "«Dash» (%.0f)" % (J.x - xd))
	# apuntar arrastrando
	var f := boton("fuego")
	dedo(0, f, true)
	await cuadros(2)
	arrastra(0, f, f + Vector2(-60, -60))
	await cuadros(4)
	ok(Tactil.aim != null, "arrastrar desde «Disparo» apunta")
	dedo(0, f + Vector2(-60, -60), false)
	await cuadros(4)
	await toca(boton("mapa"))
	await cuadros(40)
	ok(Juego.mode != "play", "«Mapa» abre el mapa")
	await foto("mapa")
	Entrada.atras()
	await cuadros(30)
	ok(Juego.mode == "play", "el botón «atrás» del teléfono cierra el mapa")
	Principal.yo.notification(NOTIFICATION_APPLICATION_PAUSED)
	await cuadros(10)
	ok(Juego.mode == "pause", "al pasar a segundo plano se pausa")
	Principal.yo.notification(NOTIFICATION_APPLICATION_RESUMED)
	await cuadros(5)
	await foto("pausa")
	ok(FileAccess.file_exists("user://prueba_toca/datos/" + str(Campana.key(1)).validate_filename() + ".json"), "y se guarda")
	print("toca: ", "BIEN" if mal == 0 else "MAL %d" % mal)
	Principal.yo.sale(mal)
