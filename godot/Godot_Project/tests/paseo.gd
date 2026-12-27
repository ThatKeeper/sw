extends SceneTree
## Pasea por todos los menús con los mismos clics que Migration_Tools/paridad/paseo.js y apunta lo que se lee:
## godot --headless -s tests/paseo.gd -- salida.json [filtro] [parte 0..3]
var todas: Array
var z := 0
var blancos := RegEx.create_from_string("\\s+")
var NO := RegEx.create_from_string("(?i)pantalla completa|Salir|registro|Instalar|Descargar|ventana|Exportar|Importar|Copiar|nube|mapa entero")
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred(OS.get_cmdline_user_args())
func mul(a: int, b: int) -> int: return (a * b) & 0xffffffff
func az() -> float:
	z = (z + 0x6d2b79f5) & 0xffffffff
	var r := mul(z ^ (z >> 15), 1 | z)
	r = ((r + mul(r ^ (r >> 7), 61 | r)) & 0xffffffff) ^ r
	return ((r ^ (r >> 14)) & 0xffffffff) / 4294967296.0
func L(t) -> String: return blancos.sub(JS.s(t) if t != null else "", " ", true).strip_edges()
func orden(l) -> Array:
	var r: Array = l.map(func(k): return String(k))
	r.sort()
	return r
func limpia() -> void:
	for i in 9:
		if Juego.mode == "play": break
		if Juego.mode == "talk": Dialogo.close(true)
		elif Juego.mode == "menu":
			Mesa.on = false
			Menus.ctx = null
			Menus.base = null
			Menus.tab = "x"
			Menus.close()
		else: Juego.setMode("play")
	Campana.trans = null
	Campana.queue = []
	Entrada.clear()
func caja():
	match String(Juego.mode):
		"talk": return "talk"
		"menu": return "menu"
		"pause": return "opts" if Dom.id("opts").dataset.get("open") else "pause"
		"title": return "title"
	return null
func lee(c: String) -> String:
	if c == "talk": return Dialogo.full + "?" + "/".join((Dialogo.asking if Dialogo.asking else []).map(func(a): return a[0]))
	if c == "menu": return String(Menus.tab) + " " + L(Dom.id("menuBody").textContent) + " $ " + L(Dom.id("menuPurse").textContent)
	return blancos.sub(Dom.id(c).textContent, "", true)
func abre(q: String) -> void:
	var p := q.split(":")
	match p[0]:
		"menu": Menus.open(p[1])
		"tienda": Menus.shop(p[1])
		"juego":
			Menus.open("mesa")
			Mesa.begin(p[1], 10)
		"pausa": Juego.setMode("pause")
func _va(args):
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	get_root().size = Vector2i(1280, 720)
	Principal.yo._mide()
	Principal.yo.set_process(false)
	Sonido.ctx = false
	Cine.off = true
	Idioma.pon("es")
	Dom.id("guarda").parentNode.removeChild(Dom.id("guarda")) # no existe en la web: aquí se compara con ella
	Opciones.profile(2)
	todas = JSON.parse_string(FileAccess.get_file_as_string("res://tests/banderas.json"))
	var re := RegEx.create_from_string(args[1] if args.size() > 1 and args[1] != "" else ".")
	var Q := []
	for t in ["mapa", "diario", "misiones", "papeles", "equipo", "rest", "mesa", "votos"]: Q.append("menu:" + t)
	for t in ["armero", "baltasar", "economato", "guardagujas", "mercader", "peregrino", "portero", "postera", "tornero"]: Q.append("tienda:" + t)
	for t in MCampaignCantina.JUEGOS: Q.append("juego:" + String(t))
	Q.append("pausa")
	var out := {}
	var k := -1
	for q in Q:
		for v in 3:
			k += 1
			if not re.search(q) or args.size() > 2 and k % 4 != int(args[2]): continue
			out["%s/%d" % [q, v]] = _paseo(q, v, k)
			await process_frame
	FileAccess.open(args[0], FileAccess.WRITE).store_string(JSON.stringify(out, "", false, true))
	print(out.size(), " paseos")
	Principal.yo.sale()
func _paseo(q: String, v: int, k: int) -> Array:
	var T := []
	var S = Campana.blank()
	S.flags.m_prologo = true
	for i in todas.size(): if v == 0 or (i * 5 + k) % (v + 1) == 0: S.flags[todas[i]] = true
	for c in ["seis-tumbas-perfil", "seis-tumbas"]: Almacen._mem[c] = null
	Perfil.d = Perfil.blank()
	S.silver = 3000
	S.souls = 3000
	if v < 2:
		S.docs = MDataTextos.DOCS.keys()
		for r in MRooms.ROOMS: S.seen[r] = true
	S.at = { obj = "r_seis" }
	JS.semilla(k * 97 + 5)
	z = k * 97 + 5
	JS.usos = 0
	if Trial.on: Trial.restore()
	Campana.start(1, S)
	limpia()
	Juego.time = 1000
	T.append("azar %d" % JS.usos)
	abre(q)
	T.append("azar %d" % JS.usos)
	for i in 45:
		var c = caja()
		if c == null:
			limpia()
			abre(q)
			c = caja()
			if c == null:
				T.append("no abre " + String(Juego.mode))
				break
		if c == "title":
			T.append("título")
			break
		T.append(lee(c))
		var B: Array = Dom.id(c).querySelectorAll("button").filter(func(b): return not b.disabled and not NO.search(b.textContent) and not b.closest("[hidden]"))
		if B.is_empty():
			if c == "talk":
				Dialogo.shown = Dialogo.full.length()
				Dialogo.tap()
				T.append("sigue")
				continue
			T.append("sin botones")
			limpia()
			continue
		var b = B[int(az() * B.size())]
		T.append("→ %s de %d" % [L(b.textContent), B.size()])
		b.click()
		if Mesa.on: for j in 25: Mesa.draw(1 / 30.0)
	T.append(JSON.stringify([int(Campana.S.silver), int(Campana.S.souls), orden(Campana.S.up), orden(Campana.S.mods), String(Campana.S.gun), Campana.S.flags.size(), 0 if Juego.mode == "title" else JS.usos]))
	limpia()
	return T
