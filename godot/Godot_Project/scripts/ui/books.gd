class_name Books
extends RefCounted
## CUADERNO, ENCARGOS, EXPEDIENTES Y ALFORJA. Cada vista tiene su papel, pero todas usan las mismas piezas (js/ui/kit.js).
# «Books» en js/ui/cuadernos.js

static var GUNTXT = "Seis cámaras. {KeyR} abre y cierra el tambor, {KeyE} expulsa y {Mouse2} carga. Atrápala en la franja dorada y la bala entra fina."


static func _arranca():
	pass


static func art(k = null, big = null):
	# '=persona', '@sala' o un icono
	if JS.eq(JS.g(k, 0), "="):
		return Kit.photo(JS.metodo(k, "slice", [1]))
	if JS.eq(JS.g(k, 0), "@"):
		return Kit.frame(Materiales.view(MRooms.ROOMS.get(JS.k(JS.metodo(k, "slice", [1])))), "land")
	return Kit.frame(Materiales.plate(k, 96 if big else 72, 72), "plate")

static func links(list = null, title = "Relacionado"):
	if title == null:
		title = "Relacionado"
	var L = JS.llenos(JS.llenos(JS.metodo(list, "split", [" "])).map(func(id = null): return Chron.link(id)))
	if not L.size():
		return null
	var _f = func(_p = null):
		var tab = JS.at(_p, 0)
		var id = JS.at(_p, 1)
		var name = JS.at(_p, 2)
		var icon = JS.at(_p, 3)
		return Kit.btn("link", name, func(_x = null): return Menus.open(tab, { sel = id }), { icon = icon, tone = "tinta", snd = "uiHoja" })
	return JS.v(MUiKit.el, ["div", "links", MUiKit.el("h5", "", title)] + L.map(_f))

# --- El cuaderno de Sexto ---
static func diario():
	var S = Campana.S
	var f = Menus.filter.get("diario") if Menus.filter.get("diario") else "todo"
	var _f_all = func(a = null, b = null):
		var _t = S.get("log").get("d:" + b, NAN) - S.get("log").get("d:" + a, NAN)
		return _t if _t else MDataArchivo.APUNTES.keys().find(b) - MDataArchivo.APUNTES.keys().find(a)
	var all = JS.ordena(MDataArchivo.APUNTES.keys().filter(func(k = null): return S.get("log").get("d:" + k) != null), _f_all)
	var list = all.filter(func(k2 = null): return f == "todo" or JS.at(MDataArchivo.APUNTES.get(k2), 0) == f)
	var people = MDataGente.NPC.keys().filter(func(id = null): return S.get("heard").get(id) != null and id != "sign" and not (id == "cipriano" and S.get("heard").get("sepulturero") != null)) if f == "gente" else []
	var places = MRooms.ROOMS.values().filter(func(r = null): return JS.g(S.get("seen"), r.get("id"))) if f == "lugar" else []
	var _f_bar = func(_p = null):
		var k3 = JS.at(_p, 0)
		var _d = JS.at(_p, 1)
		var n = JS.at(_d, 0)
		var ic = JS.at(_d, 1)
		var _f = func(_x = null):
			Menus.filter.diario = k3
			Menus.render(true)
		return Kit.btn("pick", n, _f, { icon = ic, tone = "tinta", on = f == k3, snd = "uiHoja" })
	var bar = JS.v(MUiKit.el, ["div", "filters"] + ([["todo", ["Todo", "diario"]]] + JS.entradas(MDataArchivo.APUNTE_CLASES)).map(_f_bar))
	var _f_rows = func(k4 = null):
		return {
			id = k4, label = JS.at(MDataArchivo.APUNTES.get(k4), 1), sub = JS.at(MDataArchivo.APUNTE_CLASES.get(JS.at(MDataArchivo.APUNTES.get(k4), 0)), 0),
			icon = JS.at(MDataArchivo.APUNTE_CLASES.get(JS.at(MDataArchivo.APUNTES.get(k4), 0)), 1), tone = "tinta", fresh = Chron.isNew("d:" + k4), k = k4,
		 }
	var rows = list.map(_f_rows)
	if people.size():
		rows.append_array([{ head = "Con quien he hablado" }] + people.map(func(id2 = null): return { id = "n:" + id2, label = MDataGente.NPC.get(id2).get("name"), icon = "persona", tone = "tinta", npc = id2 }))
	if places.size():
		rows.append_array([{ head = "Por donde he pasado: " + JS.s(places.size()) }] + places.map(func(r2 = null): return { id = "r:" + r2.get("id"), label = r2.get("name"), sub = MCampaignCamp.ZONES.get(r2.get("zone")), icon = "lugar", tone = "tinta", room = r2 }))
	return [
		bar,
		Kit.split(rows, {
			sel = Menus.sel, cls = "book",
			show = func(r2 = null): return Books.person(r2.get("npc")) if JS.t(r2.get("npc")) else Books.place(r2.get("room")) if JS.t(r2.get("room")) else Books.note(r2.get("k")),
		 }) if rows.size() else Kit.empty("Página en blanco. Aquí apuntarás lo que descubras."),
	]

static func note(k = null):
	var _d = MDataArchivo.APUNTES.get(JS.k(k))
	var c = JS.at(_d, 0)
	var title = JS.at(_d, 1)
	var txt = JS.at(_d, 3)
	var art2 = JS.at(_d, 4)
	var rel = JS.at(_d, 5)
	Chron.seen("d:" + JS.s(k))
	Menus.badges()
	return [
		MUiKit.el("p", "date", Chron.when_("d:" + JS.s(k))), Books.art(art2), MUiKit.el("h3", "", title), MUiKit.el("p", "hand", txt),
		MUiKit.el("p", "state", "Apuntado en " + JS.at(MDataArchivo.APUNTE_CLASES.get(c), 0).to_lower()), Books.links(rel, "Mirar también"),
	]

static func person(id = null):
	var file2 = JS.busca(MDataArchivo.FICHAS.keys(), func(k = null): return Chron.state(k) if JS.eq(JS.at(MDataArchivo.FICHAS.get(k), 2), "=" + JS.s(id)) else JS.eq(JS.at(MDataArchivo.FICHAS.get(k), 2), "=" + JS.s(id)))
	var at = MRooms.ROOMS.values().filter(func(r = null): return Salas.parse(r.get("obj")).any(func(o = null): return JS.at(o, 0) == "npc" and JS.eq(JS.at(o, 1), id)) if JS.g(Campana.S.get("seen"), r.get("id")) else JS.g(Campana.S.get("seen"), r.get("id")))
	return [
		Kit.photo(id), MUiKit.el("h3", "", MDataGente.NPC.get(JS.k(id)).get("name")),
		MUiKit.el("p", "hand", ("Anda por " + JS.une_txt(at.map(func(r2 = null): return r2.get("name")), ", ")) + ".") if at.size() else at.size(),
		Books.links(file2, "Su expediente") if file2 else file2,
	]

static func place(r = null):
	var _f = func(o = null):
		var _t = JS.at(o, 0) == "npc" and Campana.S.get("heard").get(JS.at(o, 1)) != null
		return MDataGente.NPC.get(JS.at(o, 1)) if _t else _t
	var who = Salas.parse(JS.g(r, "obj")).filter(_f).map(func(o = null): return JS.at(JS.corta(MDataGente.NPC.get(JS.at(o, 1)).get("name"), ","), 0))
	var file2 = JS.busca(MDataArchivo.FICHAS.keys(), func(k = null): return Chron.state(k) if JS.eq(JS.at(MDataArchivo.FICHAS.get(k), 2), "@" + JS.s(JS.g(r, "id"))) else JS.eq(JS.at(MDataArchivo.FICHAS.get(k), 2), "@" + JS.s(JS.g(r, "id"))))
	return [
		Kit.frame(Materiales.view(r), "land"), MUiKit.el("h3", "", JS.g(r, "name")),
		MUiKit.el("p", "hand", JS.s(MCampaignCamp.ZONES.get(JS.k(JS.g(r, "zone")))) + ((". Aquí hablé con " + JS.une_txt(who, ", ")) + "." if who.size() else ".")),
		Kit.btn("link", "Ver en el mapa", func(_x = null): return Menus.open("mapa", { sel = JS.g(r, "id") }), { icon = "mapa", tone = "tinta", snd = "uiMapa" }),
		Books.links(file2, "Su expediente") if file2 else file2,
	]

# --- La libreta de encargos ---
static func misiones():
	var st = func(m = null): return Chron.status(m)
	var rows = []
	var open = MDataMisiones.MISSIONS.filter(func(m = null): return st.call(m) == "abierto")
	var done = MDataMisiones.MISSIONS.filter(func(m2 = null): return st.call(m2) == "cumplido")
	var _f_row = func(m3 = null):
		return {
			id = m3.get("id"), label = m3.get("title"), sub = "" if st.call(m3) == "cumplido" else "Lo mío" if m3.get("main") else "Para " + m3.get("from"),
			cls = st.call(m3) + (" track" if JS.eq(Campana.S.get("track"), m3.get("id")) and st.call(m3) == "abierto" else ""),
			fresh = Chron.isNew("m:" + m3.get("id")), m = m3,
		 }
	var row = _f_row
	for _d in [["principal", "Lo mío"], ["encargo", "Lo que me han pedido"], ["caso", "Lo que no entiendo"], ["suceso", "Lo que he visto"]]:
		var k = _d[0]
		var n = _d[1]
		var L = open.filter(func(m4 = null): return MDataArchivo.MISION_INFO.get(m4.get("id")).get("k") == k)
		if L.size():
			rows.append_array([{ head = n }] + JS.mapea(L, row))
	if done.size():
		rows.append_array([{ head = "Hecho (" + JS.s(done.size()) + ")" }] + JS.mapea(done, row))
	return [Kit.split(rows, { sel = Menus.sel if JS.t(Menus.sel) else Campana.S.get("track"), cls = "libreta", show = func(r = null): return Books.bill(r.get("m")) })]

# Garabatos al margen, uno por encargo: los hace Sexto mientras piensa
static func doodle(m = null):
	var _d = MArtPixel.mkCanvas(64, 48, true)
	var c = _d[0]
	var g = _d[1]
	var r = MArtPixel.seeded(JS.num(JS.len(JS.g(m, "id"))) * 13 + JS.metodo(JS.g(m, "id"), "charCodeAt", [1]))
	var I = "#4a3b52"
	var _f_l = func(...q: Array):
		for i in range(0, q.size() - 2, 2):
			MArtPixel.L(g, JS.at(q, i) + r.call() * 1.4, JS.at(q, i + 1) + r.call() * 1.4, JS.at(q, i + 2), JS.at(q, i + 3), 1, I)
	var l = _f_l
	var n = JS.metodo(JS.g(m, "id"), "charCodeAt", [0]) + JS.metodo(JS.g(m, "id"), "charCodeAt", [JS.num(JS.len(JS.g(m, "id"))) - 1])
	var k = 5 if JS.t(JS.g(m, "main")) else JS.mod(JS.num(n), 5)
	if k == 0:
		l.call(12, 44, 12, 6, 44, 6, 44, 14)
		MArtPixel.O(g, 44, 19, 5, I, 0, MArtPixel.TAU_, 1)
		l.call(12, 14, 22, 6)
		l.call(4, 44, 26, 44)
	elif k == 1:
		l.call(8, 30, 20, 24, 40, 24, 48, 14, 54, 16, 50, 24, 46, 30, 46, 42)
		l.call(40, 32, 40, 43)
		l.call(20, 30, 18, 43)
		l.call(26, 32, 26, 42)
		l.call(8, 30, 6, 40)
		l.call(33, 32, 34, 43)
	elif k == 2:
		MArtPixel.star(g, I, 32, 24, 7, 19, 5, 0, -1.57)
		MArtPixel.star(g, "#dccfa6", 32, 24, 5, 15, 5, 0, -1.57)
	elif k == 3:
		l.call(8, 28, 56, 28)
		l.call(18, 28, 22, 14, 32, 18, 42, 14, 46, 28)
		l.call(8, 28, 4, 24)
		l.call(56, 28, 60, 24)
		l.call(19, 24, 45, 24)
	elif k == 4:
		MArtPixel.O(g, 32, 24, 17, I, 0, MArtPixel.TAU_, 1)
		MArtPixel.O(g, 32, 24, 15, I, 0, MArtPixel.TAU_, 1)
		l.call(32, 24, 32, 11)
		l.call(32, 24, 33, 14)
		MArtPixel.D(g, 32, 24, 2, I)
		for i2 in 12:
			MArtPixel.D(g, 32 + cos(i2 * MArtPixel.TAU_ / 12.0) * 13, 24 + sin(i2 * MArtPixel.TAU_ / 12.0) * 13, 0.8, I)
	else:
		for i3 in 6:
			var x = 6 + i3 * 9
			l.call(x, 40, x, 26, x + 3, 22, x + 6, 26, x + 6, 40)
			if i3 == 5:
				l.call(x - 1, 20, x + 8, 44)
				l.call(x + 8, 20, x - 1, 44)
	c.className = "pix doodle"
	c.setAttribute("aria-hidden", "true")
	return c

static func bill(m = null):
	var I = MDataArchivo.MISION_INFO.get(JS.k(JS.g(m, "id")))
	var S = Campana.S
	var i = Missions.step(m)
	var fin = Missions.done(m)
	var goal = JS.g(JS.g(m, "steps"), i) if not fin else not fin
	var room = MRooms.ROOMS.get(JS.k(JS.g(goal, 1))) if JS.t(goal) else goal
	var out = (I.get("out") if I.get("out") != null else []).filter(func(o = null): return Campana.has_(o[0])).map(func(o = null): return o[1])
	Chron.seen("m:" + JS.s(JS.g(m, "id")))
	Menus.badges()
	# La historia solo enseña lo hecho y lo de ahora; lo que falta no se adelanta
	var _f_steps = func(s = null, j = null):
		var ok = fin or JS.lt(j, i) or Campana.has_(s[2])
		return MUiKit.el("li", "ok" if ok else "now", MUiKit.el("span", "", s[0] + (" (" + JS.s(Campana.count(JS.g(JS.g(m, "count"), 0))) + " de " + JS.s(JS.g(JS.g(m, "count"), 1)) + ")" if not ok and JS.t(JS.g(m, "count")) and j == 0 else "")))
	var steps = JS.mapea(JS.metodo(JS.g(m, "steps"), "slice", [0, min(JS.num(JS.mas(i, 1)), JS.num(JS.len(JS.g(m, "steps"))))]), _f_steps).slice(-5 if JS.t(JS.g(m, "main")) else 0)
	var _f_mark = func(b = null):
		S.track = JS.g(m, "id")
		Campana.save()
		Sonido.play("uiPluma")
		Menus.render(true)
		Interfaz.goalAt = Juego.time
	var mark = _f_mark
	var _f_pay = func(r = null):
		var _d = JS.corta(r, ":")
		var k = JS.at(_d, 0)
		var v = JS.at(_d, 1)
		if v == null:
			v = ""
		return JS.v(Kit.stat, JS.lista({
			plata = ["moneda", "bronce", v + " de plata"], almas = ["alma", "violeta", v + " almas"], vida = ["herradura", "rojo", "Herradura"],
			petaca = ["petaca", "bronce", "Petaca"], ojo = ["ojo", "violeta", "Moneda de párpado"], pieza = ["pieza", "acero", "Pieza de armero"],
			solera = ["petaca", "bronce", "Aguardiente de solera"],
		 }.get(k)))
	var pay = JS.metodo(JS.g(m, "reward") if JS.t(JS.g(m, "reward")) else [], "map", [_f_pay])
	return [
		Kit.stamp("Hecho", "oliva") if fin else MUiKit.el("i", "cinta") if JS.eq(S.get("track"), JS.g(m, "id")) else null,
		Kit.frame(Materiales.view(room), "land pegada") if JS.t(room) and JS.g(Campana.S.get("seen"), JS.g(room, "id")) else Books.doodle(m),
		MUiKit.el("p", "kind", "Lo mío" if JS.t(JS.g(m, "main")) else "Me lo pidió " + JS.s(JS.g(m, "from"))), MUiKit.el("h3", "", JS.g(m, "title")),
		MUiKit.el("p", "ctx", I.get("ctx")), JS.v(MUiKit.el, ["ol", "steps"] + JS.lista(steps)),
		MUiKit.el("p", "hand", JS.une_txt(out, " ")) if out.size() else null,
		MUiKit.el("p", "where", Iconos.el("lugar", "tinta"), JS.g(room, "name") if JS.g(Campana.S.get("seen"), JS.g(room, "id")) else MCampaignCamp.ZONES.get(JS.k(JS.g(room, "zone")))) if JS.t(room) else room,
		MUiKit.el("div", "pay", MUiKit.el("h5", "", "Recompensa cobrada" if fin else "Recompensa"), JS.v(MUiKit.el, ["div", "stats"] + pay)) if pay.size() else null,
		Books.links(I.get("who"), "Implicados"),
		MUiKit.el("div", "acts", (MUiKit.el("p", "state", "Es el encargo que se muestra al jugar.") if JS.eq(S.get("track"), JS.g(m, "id")) else Kit.btn("main", "Seguir este encargo", mark, { icon = "estrella", snd = "" })) if not fin else not fin, Kit.btn("side", "Ver en el mapa", func(_x = null): return Menus.open("mapa", { sel = JS.g(room, "id") }), { icon = "mapa", snd = "uiMapa" }) if JS.t(room) else room),
	]

# --- Expedientes ---
static func papeles():
	var f = Menus.filter.get("papeles") if JS.t(Menus.filter.get("papeles")) else "casos"
	var ids = MDataArchivo.FICHAS.keys()
	var kinds = JS.entradas(MDataArchivo.CLASES)
	var S = Campana.S
	var sel = Menus.sel
	if JS.t(sel) and MDataArchivo.FICHAS.get(JS.k(sel)) != null and not Menus.kept:
		Menus.filter.papeles = JS.at(MDataArchivo.FICHAS.get(JS.k(sel)), 0)
	elif JS.t(sel) and MDataExpedientes.EXPEDIENTES.get(JS.k(sel)) != null:
		Menus.filter.papeles = "casos"
	var F = Menus.filter.get("papeles") if JS.t(Menus.filter.get("papeles")) else f
	var _f_bar = func(_p = null):
		var k = JS.at(_p, 0)
		var _d = JS.at(_p, 1)
		var n = JS.at(_d, 0)
		var ic = JS.at(_d, 1)
		var _f = func(_x = null):
			Menus.filter.papeles = k
			Menus.sel = null
			Menus.kept = true
			Menus.render(true)
		var _t = ids.filter(func(q = null): return JS.eq(JS.at(MDataArchivo.FICHAS.get(q), 0), k) and Chron.isNew("f:" + q)).size() if k != "casos" else k != "casos"
		return Kit.btn("pick", n, _f, { icon = ic, tone = "tinta", on = JS.eq(F, k), snd = "uiCarpeta", badge = _t if _t else null })
	var bar = JS.v(MUiKit.el, ["div", "filters"] + ([["casos", ["Investigaciones", "lupa"]]] + kinds).map(_f_bar))
	var rows = null
	if JS.eq(F, "casos"):
		var _f2 = func(_p2 = null):
			var k2 = JS.at(_p2, 0)
			var E = JS.at(_p2, 1)
			var n2 = Exped.got(k2)
			return {
				id = k2, label = E.get("name") if n2 else "Sin identificar",
				sub = ("Cerrado" if Exped.done(k2) else "Abierto, " + JS.s(n2) + " de " + JS.s(E.get("docs").size()) + " papeles") if n2 else "Desconocido",
				icon = "sello" if Exped.done(k2) else "carpeta" if n2 else "candado", tone = "tinta", cls = "" if n2 else "dark", c = k2,
			 }
		rows = JS.entradas(MDataExpedientes.EXPEDIENTES).map(_f2)
	else:
		var own = ids.filter(func(k2 = null): return Chron.state(k2) if JS.eq(JS.at(MDataArchivo.FICHAS.get(k2), 0), F) else JS.eq(JS.at(MDataArchivo.FICHAS.get(k2), 0), F))
		var left = ids.filter(func(k3 = null): return JS.eq(JS.at(MDataArchivo.FICHAS.get(k3), 0), F)).size() - own.size()
		var _f3 = func(k4 = null):
			return {
				id = k4, label = JS.at(MDataArchivo.FICHAS.get(k4), 1), sub = JS.at(Chron.STATES, Chron.state(k4)),
				icon = "sello" if Chron.state(k4) == 3 else JS.at(MDataArchivo.CLASES.get(JS.k(F)), 1), tone = "tinta", fresh = Chron.isNew("f:" + k4), k = k4,
			 }
		rows = own.map(_f3)
		if left:
			rows.append({
				id = "?", label = "Sin identificar", sub = "Queda una carpeta" if left == 1 else "Quedan " + JS.s(left) + " carpetas", icon = "candado",
				tone = "tinta", cls = "dark", none = left,
			 })
	return [
		bar,
		Kit.split(rows, {
			sel = Menus.sel, cls = "files",
			show = func(r = null): return Books.case(r.get("c")) if JS.t(r.get("c")) else Books.blank(r.get("none"), F) if JS.t(r.get("none")) else Books.file(r.get("k")),
		 }),
	]

static func blank(n = null, F = null):
	return [
		Kit.stamp("Desconocido", "tinta"), Kit.photo("barragan", "", true) if JS.eq(F, "persona") else Kit.frame(Materiales.plate("candado"), "plate"),
		MUiKit.el("h3", "", "Sin identificar"), Kit.redact(9),
		MUiKit.el("p", "ctx", "Las carpetas se abren solas al hablar con la gente, leer papeles y llegar a sitios nuevos."),
	]

static func file(id = null):
	var _d = MDataArchivo.FICHAS.get(JS.k(id))
	var c = JS.at(_d, 0)
	var name = JS.at(_d, 1)
	var art2 = JS.at(_d, 2)
	var rel = JS.at(_d, 5)
	var hand = JS.at(_d, 6)
	var notes = Chron.notes(id)
	var st = Chron.state(id)
	var _f = func(n = null):
		var _t = JS.metodo(JS.at(n, 0), "match", [JS.re("%\\w+", "g")])
		return (_t if _t != null else []).map(func(d = null): return JS.trozo(d, 1))
	var docs = JS.filtra(JS.aplana(notes, _f), func(d = null, i = null, a = null): return JS.metodo(a, "indexOf", [d]) == i and Campana.S.get("docs").has(d))
	var num = 1871 + MDataArchivo.FICHAS.keys().find(id) * 7
	var wasNew = Chron.isNew("f:" + JS.s(id))
	Chron.seen("f:" + JS.s(id))
	Menus.badges()
	var _f2 = func(_p = null):
		var txt = JS.at(_p, 1)
		var ok = JS.at(_p, 2)
		return MUiKit.el("p", "", txt) if ok else Kit.redact(5)
	return [
		Kit.stamp(JS.at(Chron.STATES, st), "oliva" if st == 3 else "bronce" if st == 2 else "rojo"), Books.art(art2, true),
		MUiKit.el("p", "kind", JS.at(MDataArchivo.CLASES.get(JS.k(c)), 0) + ", expediente " + JS.s(num)), MUiKit.el("h3", "", name),
		JS.v(MUiKit.el, ["div", "facts"] + notes.map(_f2)), MUiKit.el("p", "hand", hand) if JS.t(hand) else hand,
		JS.v(MUiKit.el, ["div", "links", MUiKit.el("h5", "", "Papeles adjuntos")] + docs.map(func(d = null): return Books.docBtn(d, id))) if docs.size() else null,
		Books.links(rel, "Relacionado con"),
	]

static func docBtn(d = null, back = null):
	return Kit.btn("link", JS.at(MDataTextos.DOCS.get(d), 0), func(_x = null): return Menus.open("doc", { doc = d, back = "papeles", sel = back }), { icon = "papel", tone = "tinta", snd = "uiHoja" })

static func case(k = null):
	var E = MDataExpedientes.EXPEDIENTES.get(JS.k(k))
	var S = Campana.S
	var n = Exped.got(k)
	var fin = Exped.done(k)
	var _f = func(d = null):
		var has = S.get("docs").has(d)
		var room = MRooms.ROOMS.get(JS.k(MDataExpedientes.DOC_ROOM.get(d)))
		if has:
			var b = Books.docBtn(d, k)
			b.classList.add("sheet1")
			return b
		return MUiKit.el("div", "sheet1 none", Kit.redact(2), MUiKit.el("small", "", "Falta. Está en " + room.get("name") if JS.g(S.get("seen"), room.get("id")) else "Falta. En " + JS.s(MCampaignCamp.ZONES.get(room.get("zone")))))
	return [
		Kit.stamp("Cerrado" if fin else "Abierto" if n else "Desconocido", "oliva" if fin else "rojo" if n else "tinta"),
		MUiKit.el("p", "kind", "Investigación"), MUiKit.el("h3", "", E.get("name") if n else "Sin identificar"),
		JS.v(MUiKit.el, ["div", "sheets"] + E.get("docs").map(_f)),
		MUiKit.el("p", "ctx", E.get("end") if fin else JS.s(n) + " de " + JS.s(E.get("docs").size()) + " papeles reunidos."),
		MUiKit.el("div", "perk" + (" on" if fin else ""), Iconos.el("estrella" if fin else "candado", "tinta"), MUiKit.el("p", "", MUiKit.el("b", "", E.get("perk") if n or fin else "Ventaja"), E.get("txt") if fin or n else "Se conoce al encontrar el primer papel.")),
	]

# --- La alforja ---
static func equipo():
	var S = Campana.S
	var p = Juego.player
	var F = S.get("flags")
	var rows = Bando.rows()
	var _f_cell = func(id = null, label = null, icon = null, tone = null, o = null):
		if o == null:
			o = {}
		return JS.une([{"id": id, "label": label, "icon": icon, "tone": tone}, o])
	var cell = _f_cell
	var T = func(k = null, icon = null, tone = null, name = null, n = null, txt = null, cat = null, extra = null): return cell.call(k, name, icon, tone, { sub = n, item = { name = name, txt = txt, cat = cat, n = n, extra = extra } })
	rows.append_array([{ head = "La alforja" }, T.call("petaca", "petaca", "bronce", "Petaca", JS.s(S.get("flasks")) + " de " + JS.s(Campana.maxFlasks), "Cada trago cura " + JS.s(p.sipHeal) + " de salud. Mientras bebes vas a paso de entierro, y un golpe lo derrama. Se rellena al descansar o comprando un trago.", "Consumible"), T.call("plata", "moneda", "bronce", "Plata", S.get("silver"), "Para tiendas y armeros. La sueltan los muertos y la pagan los encargos.", "Recurso"), T.call("almas", "alma", "violeta", "Almas", S.get("souls"), "Se gastan en los descansos, para aprender habilidades.", "Recurso"), T.call("pieza", "pieza", "acero", "Piezas de armero", Campana.pieces, "Quiroga y Chispa las montan en las armas. Cada mejora gasta una.", "Recurso")])
	var _f_tools = func(_p = null):
		var k2 = JS.at(_p, 0)
		var v = JS.at(_p, 1)
		return not v.get("gun") and Campana.has_(k2)
	var tools = JS.entradas(MDataMejoras.ITEMS).filter(_f_tools)
	var ic = {
		k_ficha = "moneda", h_salto = "bota", h_lazo = "soga", h_mascara = "gas", h_abismo = "ojo", k_mina = "llave", k_sello = "sello",
		a_revolver = "tambor", a_recortada = "cartucho", a_carabina = "bala", a_fusil = "fuego",
	 }
	if tools.size():
		var _f_head = func(_p = null):
			var k2 = JS.at(_p, 0)
			var v = JS.at(_p, 1)
			return T.call(k2, ic.get(k2) if ic.get(k2) else "objeto", "hueso", v.get("name"), "Llave" if JS.g(k2, 0) == "k" else "Maña" if JS.g(k2, 0) == "a" else "Siempre a mano", v.get("txt"), "Objeto de historia" if JS.g(k2, 0) == "k" else "Maña de armas" if JS.g(k2, 0) == "a" else "Útil permanente")
		rows.append_array([{ head = "Útiles" }] + tools.map(_f_head))
	var _f_quest = func(q = null):
		var _t = Campana.count(q[0])
		return not Missions.done(Chron.mission(q[3])) if _t else _t
	var quest = [
		["b_dibujo", "papel", "Dibujos de Lucía", "dibujos"], ["q_nombre", "encargo", "Chapas del turno", "nombres"],
		["q_marca", "herradura", "Hierros de marcar", "hijos"], ["q_bill", "papel", "Billetes sin picar", "tren"],
		["q_rem", "petaca", "Ingredientes del remedio", "cura"], ["q_relo", "suceso", "Relojes parados", "relojes"],
	].filter(_f_quest)
	var one = [
		["q_jaula&!q_canario", "objeto", "Jaula de canario", "canario"], ["q_cuadernos", "diario", "Cuadernos de Reuel", "cuadernos"],
		["q_anillo", "moneda", "Anillo de Mercedes", "anillo"],
	].filter(func(q = null): return Campana.has_(q[0]) and not Missions.done(Chron.mission(q[3])))
	if quest.size() or one.size():
		rows.append_array([{ head = "De encargo" }] + quest.map(func(q = null): return T.call(q[0], q[1], "hueso", q[2], JS.s(Campana.count(q[0])) + " de 3", Missions.text(Chron.mission(q[3])), "Objeto de encargo", func(): return Books.links("m:" + q[3], "Encargo"))) + one.map(func(q2 = null): return T.call(q2[3], q2[1], "hueso", q2[2], "", Missions.text(Chron.mission(q2[3])), "Objeto de encargo", func(): return Books.links("m:" + q2[3], "Encargo"))))
	var rel = MDataExpedientes.RELICS.keys()
	var open = rel.filter(func(c = null): return F.get(c)).size()
	var left = func(z = null): return rel.filter(func(c2 = null): return MRooms.ROOMS.get(JS.k(MDataExpedientes.RELICS.get(c2))).get("zone") == z and not F.get(c2)).size()
	var _f = func(_p2 = null):
		var E = JS.at(_p2, 1)
		return E.get("perk") + ": " + E.get("txt")
	var _f2 = func(_p2 = null):
		var k3 = JS.at(_p2, 0)
		return Exped.done(k3)
	var _t = JS.une_txt(JS.entradas(MDataExpedientes.EXPEDIENTES).filter(_f2).map(_f), " ")
	rows.append_array([{ head = "Colección y aprendizaje" }, T.call("vida", "herradura", "rojo", "Herraduras", Campana.count("vida:"), ("Cada una añade 25 a la salud máxima. Ahora: " + JS.s(p.maxHp)) + ".", "Coleccionable"), T.call("ojo", "ojo", "violeta", "Monedas de párpado", Campana.count("ojo:"), ("Cada una amplía lo que guarda el Ojo Muerto. Ahora: " + JS.s(Ojo.max_)) + ".", "Coleccionable"), T.call("relic", "cofre", "bronce", "Relicarios", JS.s(open) + " de " + JS.s(rel.size()), ("Por abrir: " + JS.une_txt(MCampaignCamp.ZONES.keys().map(func(z2 = null): return JS.s(MCampaignCamp.ZONES.get(z2)) + ", " + JS.s(left.call(z2))), ". ")) + ".", "Coleccionable"), T.call("manas", "bota", "bronce", "Mañas del cuerpo", JS.s(Feats.got.size()) + " de " + JS.s(Feats.LIST.keys().size()), "Lo que las piernas y la pólvora hacen juntas. No se compran: salen solas al probarlas.", "Aprendizaje", func(): return Feats.view()), T.call("up", "pluma", "hueso", "Habilidades", JS.s(JS.len(S.get("up"))) + " de " + JS.s(MDataMejoras.UPGRADES.keys().size()), JS.une_txt(JS.metodo(S.get("up"), "map", [func(u = null): return MDataMejoras.UPGRADES.get(u).get("name")]), ", ") + "." if JS.len(S.get("up")) else "Ninguna todavía. Se aprenden de las almas, en un descanso.", "Aprendizaje"), T.call("perk", "sello", "hueso", "Ventajas de expediente", JS.s(MDataExpedientes.EXPEDIENTES.keys().filter(func(k3 = null): return Exped.done(k3)).size()) + " de 6", _t if _t else "Cada investigación cerrada deja una ventaja para siempre.", "Aprendizaje", func(): return Books.links("", ""))])
	var h = floori(JS.num(S.get("time")) / 3600.0)
	var mi = floori(JS.num(S.get("time")) / 60.0) % 60
	var _f_show = func(r = null):
		return Bando.card(r) if JS.t(r.get("gun")) else [
			Kit.frame(Materiales.plate(r.get("icon"), 96, 72), "plate"), MUiKit.el("p", "kind", JS.g(r.get("item"), "cat")),
			MUiKit.el("h3", "", JS.g(r.get("item"), "name")),
			MUiKit.el("p", "qty", JS.s(JS.g(r.get("item"), "n"))) if not JS.eq(JS.g(r.get("item"), "n"), "") else not JS.eq(JS.g(r.get("item"), "n"), ""),
			MUiKit.el("p", "ctx", Teclas.text(JS.g(r.get("item"), "txt"))),
			JS.metodo(r.get("item"), "extra", []) if JS.t(JS.g(r.get("item"), "extra")) else JS.g(r.get("item"), "extra"),
		]
	return [
		Kit.split(rows, { sel = Menus.sel if JS.t(Menus.sel) else "w:" + p.gun.kind, cls = "bag", show = _f_show }),
		MUiKit.el("p", "foot", "Tiempo: " + JS.s(h) + " h " + JS.s(mi) + " min. Completado: " + JS.s(Campana.percent()) + " %. Muertes: " + JS.s(S.get("deaths")) + "."),
	]

static func gunTxt(k = null):
	if Tactil.on:
		return Tactil.GUNS.get(JS.k(k))
	return Teclas.text(GUNTXT if JS.eq(k, "revolver") else MDataMejoras.ITEMS.get("w_" + JS.s(k)).get("txt"))

