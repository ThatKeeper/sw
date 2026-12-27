extends SceneTree
## La campaña entera por sus reglas, como tests/navegador/recorrido.js: todas las salas, objetos, diálogos, emboscadas, jefes y encargos, hasta un final.
## Salta de sala en sala y no recibe daño: demuestra que no falta contenido ni se corta la historia, no que se pueda jugar.
##   godot --headless -s tests/campana.gd -- [0 primera respuesta | 1 segunda]
var pick := 0
var kills := 0
var log_ := []
func _initialize():
	Almacen.dir = "user://prueba_campana%s/" % "".join(OS.get_cmdline_user_args())
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func F() -> int: return Campana.S.flags.size() + Campana.S.docs.size()
func uno(k) -> bool: return JS.t(Campana.one(k))
func tiene(k) -> bool: return JS.t(Campana.has_(k))
func habla() -> void:
	var n := 0
	while Juego.mode == "talk" and n < 400:
		n += 1
		if Dialogo.asking: Dialogo.pick(mini(pick, Dialogo.asking.size() - 1))
		else: Dialogo.tap()
	if n >= 400: log_.append("BUCLE diálogo " + Campana.room.id)
	for i in 2: if Juego.mode == "menu": Menus.close()
func anda(n: int) -> void:
	for i in n:
		if Juego.mode in ["talk", "menu"]: habla()
		if Juego.mode == "cine": Cine.skip()
		if Juego.mode == "play": Juego.step(1 / 120.0)
		if Juego.mode == "fin": break
func mata(tope: int) -> void:
	for k in tope:
		anda(30)
		for e in Juego.enemies.duplicate():
			if e.dead or e.under or JS.t(e.asleep) or JS.num(e.rising) > 0 or e.kind == "dummy": continue
			e.solid = true
			if JS.t(MEnemies.KINDS[e.kind].get("boss")): e.damage(e.maxHp / 14.0, { dir = -e.dir, fine = true, eye = true, blast = true })
			else: e.damage(400, { dir = e.dir, blast = true })
			kills += 1
		if not Juego.fighting and not Juego.enemies.any(func(e): return e.kind != "dummy"): break
func _va(args):
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Principal.yo.set_process(false)
	Sonido.ctx = false
	Cine.off = true
	Idioma.pon("es")
	pick = int(args[0]) if args.size() else 0
	Campana.start(1, null)
	Prologo.wake() # el prólogo tiene su propia prueba
	habla()
	Juego.god = true
	var T := float(MWorld.T)
	var R0 = MRooms.ROOMS
	var antes := -1
	var pase := 0
	var fines := []
	while F() != antes and pase < 14:
		antes = F()
		pase += 1
		for id in R0:
			if Juego.mode == "fin": Finale.end()
			var R = R0[id]
			Campana.trans = null
			Juego.fighting = false
			Campana.load(id, { x = 80, y = 200 })
			habla()
			Juego.setMode("play")
			var A = R.get("amb")
			mata(20)
			if A and not uno(A.id) and tiene(A.get("cond")):
				Juego.player.x = (A.from + A.to) / 2.0 * T
				mata(60)
				if not uno(A.id): log_.append("emboscada sin cerrar " + A.id)
			var B = R.get("boss")
			if B and not uno("jefe_" + B.id) and tiene(B.get("cond")) and not (id == "nave" and not uno("nave")):
				Juego.player.x = (B.from + B.to) / 2.0 * T
				Juego.player.y = B.r * T
				mata(240)
				anda(400)
				habla()
				if not uno("jefe_" + B.id): log_.append("jefe vivo " + B.id)
			for o in Mundo.objs.duplicate():
				if o.k == "door" or not JS.t(Campana.active(o)): continue
				if id != Campana.room.id: break
				if o.k == "spot" and o.id == "f_final" and pase < 8 and F() != antes: continue
				Campana.interact(o)
				habla()
				if Juego.mode == "cine": Cine.skip()
				if Juego.mode == "fin":
					fines.append(Dom.id("finStats").textContent)
					Finale.end()
					anda(200)
					break
				mata(30)
				anda(20)
				habla()
			if id == "seis" and tiene("q_campana&!q_campana_ok"):
				Juego.ringBell(1)
				for w in 40:
					if uno("q_campana_ok"): break
					mata(30)
					anda(300)
		print("pase %d: %d banderas y papeles, %d bajas, sala %s" % [pase, F(), kills, Campana.room.id])
	var S = Campana.S
	var pend: Array = MDataMisiones.MISSIONS.filter(func(m): return not JS.t(Missions.done(m))).map(func(m): return m.id)
	var faltan := []
	for id in R0:
		for o in Salas.parse(R0[id].obj):
			if (o[0] == "doc" and not S.docs.has(o[1])) or (o[0] in ["chest", "item", "spot", "lever", "lock"] and o[1] != "q_moneda" and not JS.t(S.flags.get(o[1]))): faltan.append(id + ":" + str(o[1]))
	print("pases %d, bajas %d, completado %s %%, papeles %d, finales %s" % [pase, kills, Campana.percent(), S.docs.size(), fines])
	print("encargos sin acabar ", pend, "  objetos sin recoger ", faltan, "  avisos ", log_)
	var bien: bool = log_.is_empty() and fines.size() > 0 and (pick != 0 or (pend.is_empty() and faltan.is_empty()))
	print("campana: ", "BIEN" if bien else "MAL")
	Principal.yo.sale(0 if bien else 1)
