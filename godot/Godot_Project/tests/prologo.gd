extends SceneTree
## El principio y el final, como tests/navegador/prologo.js: cinemáticas, prólogo jugable, captura, despertar, portadas y los dos finales.
##   godot --headless -s tests/prologo.gd
var mal := 0
func _initialize():
	Almacen.dir = "user://prueba_prologo"
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func ok(b: bool, q: String) -> void:
	print("  bien  " if b else "  MAL   ", q)
	if not b: mal += 1
func pasos(n: int) -> void:
	for i in n:
		if Juego.mode == "play": Juego.step(1 / 120.0)
		elif Juego.mode == "talk":
			Dialogo.tap()
			if Dialogo.asking: Dialogo.pick(0)
		elif Juego.mode == "cine": Cine.skip()
func gente() -> Array: return Mundo.objs.filter(func(o): return o.k == "npc")
func sala(id: String, c: float) -> void:
	Campana.load(id, { x = c * MWorld.T, y = 15 * MWorld.T })
	Campana.trans = null
func _va():
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Principal.yo.set_process(false)
	Idioma.pon("es")
	Campana.start(1, null)
	var cine: String = Juego.mode
	var id: String = Campana.room.id
	Cine.skip()
	var luego: String = Juego.mode
	pasos(30)
	ok(cine == "cine" and id == "escondite" and luego == "play" and gente().size() == 4 and Missions.text(Chron.mission("prologo")) != "", "una partida nueva empieza con la cinemática y en el escondite, con los otros cuatro")
	for o in gente():
		Campana.interact(o)
		pasos(200)
	sala("cuadra", 12)
	pasos(20)
	for o in gente():
		Campana.interact(o)
		pasos(200)
	var n := ["cuervo", "ruelas", "luna", "prieto", "grillo"].filter(func(k): return JS.t(Campana.has_("pro_" + k))).size()
	sala("vereda", 10)
	pasos(20)
	var c = Mundo.objs.filter(func(o): return o.k == "spot")
	if c.size():
		Campana.interact(c[0])
		pasos(600)
	ok(n == 5 and JS.t(Campana.has_("pro_carreta")), "se habla con todos (%d) y la carreta se lleva a Lucía" % n)
	sala("escondite", 40)
	pasos(200)
	Juego.player.inv = 0
	Juego.player.hurt(9999, 0)
	for i in 4000:
		if Campana.room.id == "seis": break
		pasos(1)
	pasos(400)
	ok(Campana.room.id == "seis" and JS.t(Campana.has_("m_prologo")) and not JS.t(Campana.has_("prologo")) and JS.t(Campana.has_("pro_carreta")) and Juego.mode == "play", "caer en el prólogo no es morir: te ahorcan y despiertas en Seis Tumbas")
	Campana.S.flags.h_salto = true
	sala("escondite", 40)
	pasos(60)
	ok(gente().filter(func(o): return str(o.id).begins_with("p_") and not o.get("off")).is_empty(), "al volver años después el escondite está vacío")
	var malas := []
	for k in MCampaignCine.CINES:
		Juego.setMode("play")
		var fin := [false]
		Cine.play(k, func(): fin[0] = true)
		for i in 40:
			if Juego.mode != "cine": break
			Cine.update(0.05)
			Cine.shown = 1e4
			Cine.t = 1
			Cine.next()
		if not fin[0]: malas.append(k)
	ok(malas.is_empty() and MCampaignCine.CINES.size() >= 13, "las %d cinemáticas se ven enteras y devuelven el mando %s" % [MCampaignCine.CINES.size(), malas])
	for f in ["fin_alba", "fin_vigilia"]:
		for q in ["fin_alba", "fin_vigilia", "f_final"]: Campana.S.flags[q] = false
		Finale.run(f)
		var a: String = Juego.mode
		Cine.skip()
		ok(a == "cine" and Juego.mode == "fin" and Dom.id("finText").children.size() >= 5, "el final «%s» tiene cinemática y epílogo de %d párrafos" % [f, Dom.id("finText").children.size()])
		Finale.end()
	var musica := {}
	for q in Covers.LIST:
		Covers.force = q.id
		Juego.toTitle()
		Pintor.frame()
		musica[q.music] = true
	Covers.force = ""
	ok(Covers.LIST.size() >= 5 and musica.size() >= 5, "%d portadas con %d temas" % [Covers.LIST.size(), musica.size()])
	print("prologo: ", "BIEN" if mal == 0 else "%d MAL" % mal)
	Principal.yo.sale(mal)
