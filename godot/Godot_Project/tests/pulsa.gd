extends SceneTree
## Teclado, ratón y mando con los mismos sucesos que manda el sistema
var mal := 0
var cap := ""
func _initialize() -> void:
	Almacen.dir = "user://prueba_pulsa/"
	DirAccess.make_dir_recursive_absolute(Almacen.dir + "datos")
	for f in DirAccess.get_files_at(Almacen.dir + "datos"): DirAccess.remove_absolute(Almacen.dir + "datos/" + f)
	for a in OS.get_cmdline_user_args(): if not a.begins_with("--"): cap = a
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func ok(b: bool, t: String) -> void:
	print("  bien  " if b else "  MAL   ", t)
	if not b: mal += 1
func cuadros(n: int) -> void: for i in n: await process_frame
func tecla(k: Key, abajo: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = abajo
	if k < 128 and k >= 32: e.unicode = String.chr(k).to_lower().unicode_at(0)
	Input.parse_input_event(e)
func pulsa(k: Key, n := 4) -> void:
	tecla(k, true)
	await cuadros(n)
	tecla(k, false)
	await cuadros(3)
func raton(p: Vector2, b := 0, abajo := true) -> void:
	var e: InputEventMouse
	if b:
		e = InputEventMouseButton.new()
		e.button_index = b
		e.pressed = abajo
	else:
		e = InputEventMouseMotion.new()
		e.relative = Vector2(5, 5)
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)
func clic(p: Vector2, b := MOUSE_BUTTON_LEFT) -> void:
	raton(p)
	raton(p, b, true)
	await cuadros(3)
	raton(p, b, false)
	await cuadros(3)
func centro(e: El) -> Vector2:
	var r := e.caja()
	return r.position + r.size / 2.0
func foto(n: String) -> void:
	if cap == "" or DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap + "-" + n + ".png")
var M := { index = 0, id = "Xbox Series Controller", connected = true, mapping = "standard", timestamp = 0.0, buttons = [], axes = [0.0, 0.0, 0.0, 0.0], vibrationActuator = null }
func boton(i: int, abajo: bool) -> void: M.buttons[i] = { pressed = abajo, value = 1.0 if abajo else 0.0 }
func da(i: int, n := 4) -> void:
	boton(i, true)
	await cuadros(n)
	boton(i, false)
	await cuadros(3)

func _va() -> void:
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	root.size = Vector2i(1280, 720)
	Sonido.quiet = true
	Cine.off = true
	Idioma.pon("es")
	await cuadros(30)
	# Portada con el teclado
	await pulsa(KEY_DOWN)
	await pulsa(KEY_DOWN)
	var a := Dom.activeElement
	ok(a != null and a.tag == "button", "las flechas recorren la portada: " + (a.textContent.strip_edges() if a else "nada"))
	var op = Dom.querySelectorAll("#title button").filter(func(b): return b.textContent.strip_edges() == "Opciones" and b.caja().size.x > 0)
	await clic(centro(op[0]))
	await cuadros(20)
	ok(Dom.id("opts").caja().size.x > 0, "el ratón abre «Opciones»")
	await foto("video")
	Opciones.show("controles")
	await cuadros(10)
	var b: El = Dom.querySelector("[data-k=KeyF]")
	b.scrollIntoView()
	await cuadros(5)
	print("   tecla ", b.caja(), " debajo ", Dom.bajo(centro(b)), " lista ", Dom.id("optBody").scrollTop)
	await clic(centro(b))
	print("   espera ", Opciones.wait)
	await pulsa(KEY_X)
	ok(Teclas.phys("KeyF") == "KeyX", "se reasigna el culatazo a la X")
	await foto("teclas")
	await pulsa(KEY_ESCAPE)
	await cuadros(20)
	var S = Campana.blank()
	S.flags.m_prologo = true
	S.at = { obj = "r_seis" }
	Campana.start(1, S)
	if Juego.mode == "talk": Dialogo.close(true)
	Campana.trans = null
	Secret.warp("fundicion")
	Campana.trans = null
	Juego.setMode("play")
	Juego.god = true
	await cuadros(80)
	var J = Juego.player
	J.x += 60
	var x0 = J.x
	tecla(KEY_D, true)
	await cuadros(12)
	ok(J.x > x0 + 8, "D anda (%.0f)" % (J.x - x0))
	tecla(KEY_D, false)
	J.x = x0
	await cuadros(40)
	var y0 = J.y
	tecla(KEY_SPACE, true)
	await cuadros(9)
	ok(J.y < y0 - 8, "Espacio salta (%.0f)" % (J.y - y0))
	tecla(KEY_SPACE, false)
	await cuadros(50)
	var n = J.gun.loaded
	await clic(Vector2(900, 300))
	await cuadros(15)
	ok(J.gun.loaded == n - 1, "el clic dispara")
	await clic(Vector2(900, 300))
	await cuadros(25)
	await pulsa(KEY_R)
	await cuadros(40)
	ok(J.gun.state == "open", "R abre el tambor (%s)" % J.gun.state)
	await pulsa(KEY_E)
	await cuadros(30)
	var c0 = J.gun.loaded
	await clic(Vector2(900, 300), MOUSE_BUTTON_RIGHT)
	await cuadros(30)
	ok(J.gun.loaded == c0 + 1, "el botón derecho mete una bala (%d a %d)" % [c0, J.gun.loaded])
	await pulsa(KEY_R)
	await cuadros(40)
	ok(J.gun.state == "closed", "R lo cierra")
	await pulsa(KEY_X)
	ok(J.whipCd > 0, "la X da el culatazo")
	await pulsa(KEY_M)
	await cuadros(30)
	ok(Juego.mode == "menu" or Juego.mode != "play", "M abre el mapa (%s)" % Juego.mode)
	await pulsa(KEY_ESCAPE)
	await cuadros(30)
	ok(Juego.mode == "play", "Esc lo cierra (%s)" % Juego.mode)
	# Mando
	for i in 17: M.buttons.append({ pressed = false, value = 0.0 })
	Navegador._de_prueba = M
	Dom.ventana.dispatchEvent(Evento.new("gamepadconnected"))
	x0 = J.x
	M.axes[0] = -1.0
	await cuadros(14)
	ok(Mando.on and J.x < x0 - 8, "la palanca del mando anda (%.0f)" % (J.x - x0))
	M.axes[0] = 0.15
	x0 = J.x
	await cuadros(20)
	x0 = J.x
	await cuadros(10)
	ok(absf(J.x - x0) < 1.0, "dentro de la zona muerta no anda")
	M.axes[0] = 0.0
	y0 = J.y
	boton(0, true)
	await cuadros(9)
	ok(J.y < y0 - 8, "A salta")
	boton(0, false)
	await cuadros(50)
	n = J.gun.loaded
	await da(7)
	await cuadros(10)
	ok(J.gun.loaded == n - 1, "RT dispara")
	await cuadros(30)
	await foto("mando")
	await da(9)
	await cuadros(30)
	ok(Juego.mode == "pause", "Menú pausa (%s)" % Juego.mode)
	ok(Teclas.label("Space") == "A" and Dom.querySelector("#pauseHelp kbd.boton canvas") != null, "la ayuda enseña los botones dibujados")
	await foto("pausa_xbox")
	M.id = "DualSense Wireless Controller"
	Teclas.paint()
	await cuadros(5)
	ok(Teclas.label("Space") == "Cruz", "con un DualSense, los de PlayStation")
	await foto("pausa_ps")
	Navegador._de_prueba = null
	Dom.ventana.dispatchEvent(Evento.new("gamepaddisconnected"))
	await cuadros(5)
	ok(not Mando.on and Teclas.label("Space") == "Espacio", "al desconectarlo vuelven las teclas")
	Campana.save()
	Principal.yo._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	# Ventanas de formas raras: nada se sale
	for t in [Vector2i(960, 540), Vector2i(3440, 1440), Vector2i(1024, 768), Vector2i(1280, 800)]:
		root.size = t
		await cuadros(10)
		var p: El = Dom.querySelector("#pause .board")
		var r := p.caja()
		ok(r.position.x >= 0 and r.end.x <= Dom.innerWidth + 1 and r.position.y >= -1, "la pausa cabe en %s" % t)
	print("pulsa: ", "BIEN" if mal == 0 else "MAL %d" % mal)
	Principal.yo.sale(mal)
