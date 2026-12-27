extends SceneTree
## Recorre las 163 salas usando todo lo que hay en ellas y apunta lo mismo que Migration_Tools/paridad/recorre.js en la web, para compararlo:
## godot --headless -s tests/recorre.gd -- salida.json [filtro] [parte 0..3]
const PESTANAS := ["mapa", "diario", "misiones", "papeles", "equipo"]
var todas: Array
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func L(t) -> String:
	var r := RegEx.create_from_string("\\s+")
	return r.sub(String(t) if t != null else "", " ", true).strip_edges()
func E(id: String): return Dom.id(id)
func si(d) -> Array:
	var l: Array = d.keys().filter(func(k): return JS.t(d[k])).map(func(k): return String(k))
	l.sort()
	return l
func orden(l) -> Array:
	var r: Array = l.map(func(k): return String(k))
	r.sort()
	return r
func mira() -> String:
	var m := String(Juego.mode)
	if m == "talk": return "talk " + JS.s(Dialogo.who if Dialogo.who else "") + " " + Dialogo.full + (" ? " + " / ".join(Dialogo.asking.map(func(a): return a[0])) if Dialogo.asking else "")
	if m == "menu": return "menu " + String(Menus.tab) + " " + L(E("menuBody").textContent) + " $ " + L(E("menuPurse").textContent)
	return m
func estado() -> String:
	var S = Campana.S
	return JSON.stringify([si(S.flags), int(S.silver), int(S.souls), orden(S.docs), orden(S.up), int(S.flasks), roundi(Juego.player.hp), String(S.gun), S.log.size() if S.log else 0, S.read.size() if S.read else 0])
func limpia() -> void:
	for i in 9:
		if Juego.mode == "play": break
		if Juego.mode == "talk": Dialogo.close(true)
		elif Juego.mode == "menu":
			Mesa.on = null
			Menus.ctx = null
			Menus.base = null
			Menus.tab = "x"
			Menus.close()
		else: Juego.setMode("play")
	Campana.trans = null
	Campana.queue = []
	Entrada.clear()
func mundo(w: int, k: int) -> void:
	var S = Campana.blank()
	S.flags.m_prologo = true
	if w: for i in todas.size(): if w == 1 or (i * 7 + k) % 3 == 0: S.flags[todas[i]] = true
	if w:
		S.silver = 5000
		S.souls = 5000
	if w == 1:
		S.docs = MDataTextos.DOCS.keys()
		for r in MRooms.ROOMS: S.seen[r] = true
	S.at = { obj = "r_seis" }
	JS.semilla(k * 31 + w)
	JS.usos = 0
	if Trial.on: Trial.restore()
	Campana.start(1, S)
	limpia()
	Juego.time = 1000
func _va(args):
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	get_root().size = Vector2i(1280, 720)
	Principal.yo._mide()
	Principal.yo.set_process(false)
	Sonido.ctx = false
	Cine.off = true
	Idioma.pon("es")
	Opciones.profile(2)
	todas = JSON.parse_string(FileAccess.get_file_as_string("res://tests/banderas.json"))
	var re := RegEx.create_from_string(args[1] if args.size() > 1 and args[1] != "" else ".")
	var out := {}
	var k := -1
	for id in MRooms.ROOMS:
		k += 1
		if not re.search(id) or args.size() > 2 and k % 4 != int(args[2]): continue
		for w in 3: out["%s/%d" % [id, w]] = _sala(String(id), k, w)
		await process_frame
	FileAccess.open(args[0], FileAccess.WRITE).store_string(JSON.stringify(out, "", false, true))
	print(out.size(), " recorridos")
	Principal.yo.sale()
func _sala(id: String, k: int, w: int) -> Array:
	var T := []
	mundo(w, k)
	Secret.warp(id)
	T.append("entra " + mira())
	limpia()
	T.append("%d %s | %s" % [Mundo.grid.size(), " ".join(Mundo.objs.map(func(o): return "%s:%s@%d,%d%s" % [o.k, JS.s(o.id), roundi(o.x), roundi(o.y), "" if JS.t(Campana.active(o)) else "-"])), " ".join(Juego.enemies.map(func(e): return "%s@%d,%d %s" % [e.kind, roundi(e.x), roundi(e.y), JS.s(e.maxHp)]))])
	if w == 1:
		Menus.open(PESTANAS[k % 5])
		T.append(mira())
		limpia()
	for i in Mundo.objs.size():
		if Campana.room.id != id:
			Secret.warp(id)
			limpia()
		var o = Mundo.objs[i] if i < Mundo.objs.size() else null
		if o == null or not JS.t(Campana.active(o)): continue
		var a := estado()
		Juego.player.x = o.x
		Juego.player.y = o.y
		T.append("· %s:%s" % [o.k, JS.s(o.id)])
		Campana.interact(o)
		for q in 40:
			if Juego.mode != "talk": break
			T.append(mira())
			if Dialogo.asking: Dialogo.pick(int(JS.azar() * Dialogo.asking.size()))
			else:
				Dialogo.shown = Dialogo.full.length()
				Dialogo.tap()
		T.append(mira())
		if Juego.mode in ["debug", "title", "fin"]:
			T.append("sale")
			break
		limpia()
		for q in 3: Juego.step(1 / 120.0)
		limpia()
		var b := estado()
		if a != b: T.append(b)
		T.append("%s %d" % [Campana.room.id, JS.usos])
	return T
