extends SceneTree
## PARIDAD. Juega en Godot las mismas partidas que Migration_Tools/paridad/web.js jugó en la versión web, con el mismo azar, y guarda la traza:
## godot --headless -s tests/partidas.gd -- salida.json [filtro]     Luego: node Migration_Tools/paridad/compara.js web.json godot.json
var P
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func F(x): return snappedf(x, 0.001) if x is float or x is int else x
func foto() -> Array:
	var q = Juego.player
	return [F(q.x), F(q.y), F(q.vx), F(q.vy), F(q.hp), "".join(q.gun.ch.map(func(c): return JS.s(c))), Juego.enemies.filter(func(e): return not e.dead).map(func(e): return [e.kind, F(e.x), F(e.y), F(e.hp), F(e.vx)]), Juego.shots.size(), JS.usos]
func mira(at) -> void:
	Pintor.t += 1 / 120.0
	Impacto.tick(1 / 120.0)
	var k: float = Vista.s / float(Vista.dpr)
	if at == null: at = { x = Juego.player.x + 60, y = Juego.player.y - 18 }
	Entrada.mx = (at.x - Juego.cam.x) * k
	Entrada.my = (at.y - Juego.cam.y) * k
func _va(args):
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	get_root().size = Vector2i(1280, 720)
	Principal.yo._mide()
	print("vista ", Vista.w, "x", Vista.h, " s ", Vista.s, " dpr ", Vista.dpr)
	Principal.yo.set_process(false)
	Sonido.ctx = false # en la web de las pruebas tampoco hay sonido, y los gritos gastan azar
	Cine.off = true
	Idioma.pon("es")
	Opciones.profile(2)
	var L: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/partidas.json"))
	var re := RegEx.create_from_string(args[1] if args.size() > 1 else ".")
	var out := {}
	var parte := int(args[2]) if args.size() > 2 else 0 # de cuatro, para repartirlas entre procesos
	var i := -1
	for g in L:
		if not re.search(g.id): continue
		i += 1
		if args.size() > 2 and i % 4 != parte: continue
		var t := Time.get_ticks_msec()
		out[g.id] = juega(g)
		print(g.id, " ", Time.get_ticks_msec() - t, " ms, órdenes ", out[g.id].T.size())
	FileAccess.open(args[0], FileAccess.WRITE).store_string(JSON.stringify(out, "", false, true))
	print(out.size(), " partidas; ganadas ", out.values().filter(func(v): return v.gana).size())
	Principal.yo.sale()
func juega(g) -> Dictionary:
	var gana := false
	var cae := false
	var T1 := []
	var D := []
	var S = Campana.blank()
	for k in ["m_prologo", "w_recortada", "w_carabina", "w_fusil", "h_salto", "h_lazo"]: S.flags[k] = true
	for c in MCampaignCaras.CARAS: if not c.get("last"): S.flags["cinta:" + c.id] = true
	if g.tipo == "jefe" or g.tipo == "todo":
		S.up = MDataMejoras.UPGRADES.keys()
		S.mods = MDataMejoras.MODS.keys()
		var b = MRooms.ROOMS[g.sala].get("boss")
		if b and b.get("cond"): for f in b.cond.replace("|", "&").split("&"): if f[0] != "!": S.flags[f] = true
	S.at = { obj = "r_seis" }
	JS.semilla(int(g.semilla))
	JS.usos = 0
	if Trial.on: Trial.restore()
	Campana.start(1, S)
	if Juego.mode == "talk": Dialogo.close(true)
	Juego.setMode("play")
	Entrada.clear()
	Juego.shots = []
	Juego.time = 1000
	mira(null)
	if g.tipo == "cara":
		Caras.start(g.id)
		Campana.trans = null
		for i in 40:
			mira(null)
			Juego.step(1 / 120.0)
		Trial.on.t = 0
		Trial.on.hold = false
	elif g.tipo == "oleadas":
		Juego.start(0)
		Juego.player.maxHp = 9999
		Juego.player.hp = 9999
	else:
		Secret.warp(g.sala)
		Campana.trans = null
		if Juego.mode != "play":
			Dialogo.close(true)
			Juego.setMode("play")
		Juego.player.maxHp = 9999
		Juego.player.hp = 9999
		if g.tipo == "jefe" and Campana.boss:
			Juego.player.x = Campana.boss.e.x - 90
			Juego.player.y = Campana.boss.e.y
	var prep: int = JS.usos
	JS.semilla(int(g.semilla))
	JS.usos = 0
	T1.append(foto())
	Impacto.clear()
	Impacto.ultimo = 0
	Pintor.t = 100.0
	for o in g.camino:
		var q = Juego.player
		var a = o[1]
		var sa: String = a if a is String else ""
		var n := int(o[2])
		var hold := {}
		var at = null
		if g.tipo == "cara":
			var d: float = o[0]
			if sa == "R":
				if not q.ground:
					T1.append(foto())
					continue
				n = 290
				d = 0
			if d > 0: hold.KeyD = 1
			if d < 0: hold.KeyA = 1
			if sa == "J": hold.Space = 1
			if sa.begins_with("D"):
				hold.ShiftLeft = 1
				if sa == "Du": hold.KeyW = 1
				if sa == "Dd": hold.KeyS = 1
			if sa == "S" or sa == "P": hold.KeyS = 1
			if sa == "L":
				var h: Array = Mundo.hooks.filter(func(z): return Vector2(z.x - q.x, z.y - q.y + 18).length() < 205)
				var lado := 1 if Caras.dame(g.id).meta[0] * 16 > q.x else -1
				var m = null
				for z in h: if m == null or (z.x - m.x) * lado > 0: m = z
				if m: at = { x = m.x, y = m.y }
				hold.KeyC = 1
			if sa == "B":
				q.gun = q.guns.get("recortada", q.gun)
				q.swap = 0
				at = { x = q.x, y = q.y + 90 }
				hold.Mouse0 = 1
			if sa == "l" or sa == "r":
				q.gun = q.guns.revolver
				q.swap = 0
				at = { x = q.x + (90 if sa == "r" else -90), y = q.y - 18 }
				hold.Mouse0 = 1
		else:
			for k in o[0]: hold[k] = 1
			if sa == "e":
				var m = null
				var md := INF
				for e in Juego.enemies:
					if e.dead: continue
					var w := Vector2(e.x - q.x, e.y - q.y).length()
					if w < md:
						md = w
						m = e
				if m: at = { x = m.x, y = m.y - 14 }
			else: at = { x = q.x + a[0], y = q.y - 18 + a[1] }
		for k in Entrada.down.keys():
			if Entrada.down[k] and (not hold.has(k) or (k != &"KeyA" and k != &"KeyD")): Entrada.release(k)
		for k in hold: Entrada.press(String(k))
		if sa == "P":
			Entrada.release("KeyF")
			Entrada.press("KeyF")
		if sa == "Du": Entrada.hit["KeyW"] = false
		if sa == "Dd": Entrada.hit["KeyS"] = false
		for i in n:
			mira(at)
			var antes = Trial.on.get("falls") if Trial.on else 0
			Juego.step(1 / 120.0)
			if OS.get_environment("FINO") == g.id: D.append([T1.size(), i] + foto() + [F(Juego.cam.x), F(Juego.cam.y), F(Entrada.mx), F(Entrada.my), Wheel.sel, Juego.enemies.map(func(e): return [F(e.y), F(e.vy), e.st, F(e.hop), e.ground, e.alert, F(e.duda), "%.17f" % e.cd, "%.14f" % e.x, "%.15f" % e.vx, "%.14f" % e.y, "%.15f" % e.speed, Mundo.sees(e.x, e.y - 17, Juego.player.x, Juego.player.y - 13), JS.t(e.bumped)]), "%.15f" % Juego.time, "%.17f" % Juego.frozen, "%.17f" % Juego.slow, "%.15f" % Ojo.v, Ojo.on])
			if Trial.on:
				if Trial.on.get("done"): gana = true
				if Trial.on.get("falls") != antes: cae = true
			if gana or cae: break
			if sa == "P" and i % 6 == 5:
				Entrada.release("KeyF")
				Entrada.press("KeyF")
		if sa == "R" and q.ground: q.guns.revolver.refill()
		T1.append(foto())
		if gana or cae or Juego.mode != "play": break
	return { prep = prep, D = D, gana = gana, cae = cae, modo = Juego.mode, T = T1 }
