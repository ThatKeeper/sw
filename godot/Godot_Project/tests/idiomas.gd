extends "res://tests/recorre.gd"
## Recorre el juego en inglés y apunta lo que se queda en español: godot --headless -s tests/idiomas.gd -- salida.txt [filtro] [parte 0..3]
func _barre(e: El) -> void:
	if e.attrs.get("id", "") in Maqueta.DICHO: return
	for h in e.children_:
		if h.tag == "#": Idioma.t(h.txt)
		else: _barre(h)
func mira() -> String:
	_barre(Dom.body)
	return super()
func _va(args):
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	get_root().size = Vector2i(1280, 720)
	Principal.yo._mide()
	Principal.yo.set_process(false)
	Sonido.ctx = false
	Cine.off = true
	Opciones.profile(2)
	Idioma.apunta = {}
	Idioma.pon("en")
	var t0 := Time.get_ticks_msec()
	todas = JSON.parse_string(FileAccess.get_file_as_string("res://tests/banderas.json"))
	var re := RegEx.create_from_string(args[1] if args.size() > 1 and args[1] != "" else ".")
	var parte := int(args[2]) if args.size() > 2 else -1
	if parte <= 0: await _menus()
	var k := -1
	for id in MRooms.ROOMS:
		k += 1
		if not re.search(id) or parte >= 0 and k % 4 != parte: continue
		for w in 3: _sala(String(id), k, w)
		await process_frame
	var L: Array = Idioma.apunta.keys()
	L.sort()
	FileAccess.open(args[0], FileAccess.WRITE).store_string("\n".join(L) + "\n")
	print(L.size(), " sin traducir, ", Idioma._dic.size(), " textos, ", Idioma._plantillas.size(), " plantillas, ", Time.get_ticks_msec() - t0, " ms")
	Principal.yo.sale()
func _menus() -> void:
	_barre(Dom.body)
	for i in 3:
		mundo(i, 5 + i)
		for t in Menus.TABS if "TABS" in Menus else PESTANAS:
			Menus.open(t if t is String else t[0])
			mira()
			for b in Dom.id("menuBody").querySelectorAll("button"):
				if b.isConnected and not b.disabled and b.onclick: b.click(); mira()
				if Juego.mode != "menu": break
			limpia()
	for g in MCampaignCantina.JUEGOS:
		mundo(1, 3)
		Mesa.begin(g, 20)
		mira()
		for n in 25:
			var L = Dom.id("menuBody").querySelectorAll("button")
			if L.is_empty() or Juego.mode != "menu": break
			L[n % L.size()].click()
			for f in 20: Mesa.draw(1 / 60.0)
			mira()
		limpia()

	for c in MCampaignCine.CINES.values(): for s in c.shots: Idioma.t(s.txt)
	for K in [MDataGente.NPC, MRooms.ROOMS]: for q in K.values(): Idioma.t(JS.s(q.name))
	for s in MDataHistoria.SCRIPTS.values(): _dichos(s)
	await process_frame
func _dichos(s) -> void:
	if s is Array: for q in s: _dichos(q)
	elif s is String and (s.contains(" ") or s.begins_with("*")):
		var x: String = Teclas.text(s)
		var m := RegEx.create_from_string("(?s)^@\\w+\\|(.*)$").search(x)
		if m: x = m.get_string(1)
		Idioma.t(x.trim_prefix(">").trim_prefix("*"))
	elif s is Dictionary and s.get("ask"): _dichos(s.ask)
