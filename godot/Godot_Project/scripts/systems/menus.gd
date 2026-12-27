class_name Menus
extends RefCounted
## MENÚS DE LA CAMPAÑA. Aquí está el marco común (abrir, cerrar, pestañas, teclado) y las pantallas de compra, aprendizaje, viaje y lectura.
## El cuaderno, los encargos, los expedientes y la alforja viven en js/ui/cuadernos.js; el mapa en js/ui/mapa.js; el descanso en js/ui/fogata.js.
# «Menus» en js/campaign/menus.js

static var tab = null
static var ctx = null
static var sel = null
static var base = null
static var filter = {}
static var TABS
static var SOUND
static var kept
static var std:
	get:
		return _get_std()


static func _arranca():
	TABS = [
		["mapa", "Mapa", "mapa", "KeyM"], ["diario", "Cuaderno", "diario", "KeyJ"], ["misiones", "Encargos", "encargo", "KeyK"],
		["papeles", "Expedientes", "carpeta", "KeyN"], ["equipo", "Alforja", "alforja", "KeyI"],
	]
	SOUND = {
		mapa = "uiMapa", diario = "uiCuaderno", misiones = "uiHoja", papeles = "uiCarpeta", equipo = "uiHebilla", rest = "uiFuego", doc = "uiHoja",
		shop = "uiHebilla", almas = "uiFuego", viaje = "uiMapa",
	 }


static func _get_std():
	return TABS.any(func(k = null): return JS.eq(k[0], tab))

static func open(tab2 = null, ctx2 = null):
	Menus.ctx = ctx2 if ctx2 != null else null
	var _t = ctx2.get("sel") if ctx2 != null else ctx2
	Menus.sel = _t if JS.t(_t) else null
	Menus.kept = false
	if JS.eq(tab2, "rest"):
		Menus.base = "rest"
	elif Juego.mode != "menu":
		Menus.base = null
	if Juego.mode != "menu":
		Juego.setMode("menu")
	Menus.tab = tab2
	Sonido.play(SOUND.get(JS.k(tab2)) if SOUND.get(JS.k(tab2)) else "uiHoja")
	Menus.render()

static func close():
	var c = ctx
	if JS.eq(tab, "mesa"):
		if Mesa.on:
			Mesa.quit()
			Sonido.play("uiAtras")
			return Menus.render()
	Sonido.play("uiAtras")
	Menus.ctx = null
	if c != null and c.get("back"):
		return Menus.open(c.get("back"), { sel = c.get("sel") })
	if base and not JS.eq(tab, base):
		return Menus.open(base)
	var rest = JS.eq(tab, "rest")
	Menus.base = null
	Fogata.on = false
	Juego.setMode("play")
	if rest:
		Campana.go(Campana.room.get("id"), { obj = JS.g(Campana.S.get("rest"), "id") })

# Teclado y mando: devuelve true si el menú o el diálogo se queda la tecla. e.code ya viene traducido a la acción
static func key(e = null):
	var c = JS.g(e, "code")
	var m = Juego.mode
	if not Juego.camp:
		return false
	if m == "talk":
		var d = JS.caza(JS.re("^Digit([1-9])$", ""), JS.g(e, "raw") if JS.g(e, "raw") else c)
		if d != null:
			Dialogo.pick(JS.num(JS.at(d, 1)) - 1)
			return true
		if Dialogo.asking != null:
			if c == "ArrowDown" or c == "ArrowUp" or c == "KeyS" or c == "KeyW":
				Menus.move(1 if c == "ArrowDown" or c == "KeyS" else -1, Dom.id("talkAsk"))
				return true
			if c == "KeyE":
				if Dom.activeElement != null:
					(Dom.activeElement.click() if Dom.activeElement.click != null else null)
				return true
			return false
		if ["KeyE", "Space", "Enter", "Escape"].has(c):
			if not JS.g(e, "repeat") or c == "Escape":
				Dialogo.tap()
			return true
		return false
	var _t2
	if c == "Tab":
		_t2 = "mapa"
	else:
		var _t = JS.busca(TABS, func(k = null): return k[3] == c)
		_t2 = JS.at((_t if _t != null else []), 0)
	var t = _t2
	var D = { ArrowDown = [0, 1], ArrowUp = [0, -1], ArrowRight = [1, 0], ArrowLeft = [-1, 0] }.get(JS.k(c))
	if m == "play":
		if t and not Campana.trans != null and not Juego.player.dead and not Ojo.on:
			Menus.open(t)
			return true
		return c == "Tab"
	if m == "menu":
		if c == "Escape" or t and JS.eq(t, tab):
			if not JS.g(e, "repeat"):
				Menus.close()
			return true
		if D != null:
			JS.v(Navegacion.go, JS.lista(D))
			return true
		if std:
			if t and c != "Tab":
				Menus.open(t)
				return true
			if c == "PageDown" or c == "PageUp":
				Menus.turn(1 if c == "PageDown" else -1)
				return true
	return false

static func turn(d = null):
	var i = JS.busca_i(TABS, func(k = null): return JS.eq(k[0], tab))
	Menus.open(JS.at(TABS, (i + d + TABS.size()) % TABS.size())[0])

static func move(d = null, root = null):
	var b = root.querySelectorAll("button:not([hidden]):not(:disabled)").duplicate().filter(func(q = null): return q.offsetParent)
	if not b.size():
		return
	var i = b.find(Dom.activeElement)
	JS.at(b, (i + d + b.size()) % b.size()).focus()

static func title():
	var t = tab
	var c = ctx if ctx != null else {}
	var _t = JS.busca(TABS, func(k = null): return JS.eq(k[0], t))
	var _t2 = JS.at((_t if _t != null else []), 1)
	var _t3 = _t2 if _t2 else {
		rest = "Descanso", revancha = "La revancha", otra = "Otra vuelta", votos = "Los votos", caras = "Salas de maña", velada = "La velada",
		muescas = "Las muescas", mesa = "La mesa del fondo", espera = "Dormir un rato", almas = "Las almas", viaje = "Viajar",
		shop = MDataGente.SHOPS.get(JS.k(c.get("shop"))).get("name") if MDataGente.SHOPS.get(JS.k(c.get("shop"))) != null else "Armero",
		doc = JS.at(MDataTextos.DOCS.get(JS.k(c.get("doc"))), 0) if c.get("doc") else "", found = c.get("it").get("name") if c.get("it") != null else "",
	 }.get(JS.k(t))
	return _t3 if _t3 else ""

static func render(keep = null):
	var t = tab
	var body = Dom.id("menuBody")
	var was = Dom.activeElement if keep else keep
	var id = (JS.g(was, "dataset").get("id") if JS.t(JS.g(was, "dataset").get("id")) else JS.g(was, "textContent")) if was else was
	var side = body.querySelector(".side")
	var y = [body.scrollTop, side.scrollTop if side else 0]
	var _o = Dom.id("menu").dataset
	_o.tab = t
	Kit.mute = true
	var _t
	if std:
		var _f = func(_p = null):
			var k = JS.at(_p, 0)
			var n = JS.at(_p, 1)
			var ic = JS.at(_p, 2)
			var code = JS.at(_p, 3)
			var b = Kit.btn("tab", n, func(_x = null): return Menus.open(k), { icon = ic, tone = "bronce" if JS.eq(k, t) else "gris", on = JS.eq(k, t), snd = "" })
			b.dataset.tab = k
			b.append(Kit.kbd(code))
			if JS.eq(k, t):
				b.setAttribute("aria-current", "page")
			return b
		_t = TABS.map(_f)
	else:
		_t = []
	JS.v(Dom.id("menuTabs").replaceChildren, _t.duplicate())
	Menus.badges()
	Interfaz.paint("menuT", "" if std else Menus.title(), 34, MArtPalette.PAL.bone[4], MArtPalette.PAL.sand[3])
	JS.v(Dom.id("menuPurse").replaceChildren, ([] if ["doc", "found", "rest"].has(t) else [
		Kit.stat("moneda", "bronce", JS.s(Campana.S.get("silver")) + " de plata"), Kit.stat("alma", "violeta", JS.s(Campana.S.get("souls")) + " almas"),
		Kit.stat("pieza", "acero", JS.s(Campana.pieces) + " " + ("pieza" if Campana.pieces == 1 else "piezas")),
	]).duplicate())
	body.className = "b-" + JS.s(t)
	JS.v(body.replaceChildren, JS.llenos(JS.plano([JS.metodo(Books, t, []) if JS.g(Books, t) else JS.metodo(Menus, "v_" + JS.s(t), [])])).duplicate())
	var _t2 = { rest = "Levantarse", doc = "Guardar", found = "Seguir" }.get(JS.k(t))
	var _o2 = Dom.id("menuBack").querySelector(".lbl")
	_o2.textContent = _t2 if _t2 else ("Volver al fuego" if base and not JS.eq(t, base) else "Volver" if ctx != null and ctx.get("back") else "Cerrar")
	var f = JS.busca(body.querySelectorAll("button").duplicate(), func(b2 = null): return JS.eq(b2.dataset.get("id") if JS.t(b2.dataset.get("id")) else b2.textContent, id)) if keep else keep
	var _t3 = f if f else body.querySelector("[data-first]")
	var _t4 = _t3 if _t3 else body.querySelector("button:not(:disabled):not(.k-pick)")
	f = _t4 if _t4 else Dom.id("menuBack")
	JS.metodo(f, "focus", [{ preventScroll = not (JS.g(f, "dataset").get("first") or keep) }])
	if JS.g(f, "dataset").get("first") and not keep:
		JS.metodo(f, "scrollIntoView", [{ block = "center" }])
	if keep:
		body.scrollTop = JS.at(y, 0)
		var s = body.querySelector(".side")
		if s:
			s.scrollTop = JS.at(y, 1)
	Kit.mute = false
	if not keep:
		var s2 = Dom.querySelector("#menu .sheet")
		s2.classList.remove("in")
		s2.classList.add("in")

static func badges():
	for b in Dom.id("menuTabs").children:
		var n = Chron.count(b.dataset.get("tab"))
		var q = b.querySelector(".badge")
		if not n:
			if q:
				q.remove()
			continue
		if not q:
			q = MUiKit.el("b", "badge")
			b.append(q)
		q.textContent = n

static func doc(id = null):
	Menus.open("doc", { doc = id })

static func found(it = null):
	Menus.open("found", { it = it })

static func shop(id = null):
	Menus.open("shop", { shop = id })

# --- Leer y encontrar ---
static func v_doc():
	var id = ctx.get("doc")
	var _d = MDataTextos.DOCS.get(JS.k(id))
	var t = JS.at(_d, 0)
	var z = JS.at(_d, 1)
	var ps = _d.slice(2)
	var k = MDataExpedientes.PAGE_OF.get(JS.k(id))
	var hand = JS.prueba(JS.re("Bajo|Oración|Carta|Cruz|Observaciones|Papel|fondo", ""), t)
	return [JS.v(MUiKit.el, ["div", "letter " + ("hand" if hand else "typed"), Kit.stamp(MCampaignCamp.ZONES.get(z), "bronce"), MUiKit.el("h3", "", t)] + ps.map(func(p = null): return MUiKit.el("p", "", p)) + [MUiKit.el("p", "ref", MDataExpedientes.EXPEDIENTES.get(JS.k(k)).get("name") + ". Papel " + JS.s(MDataExpedientes.EXPEDIENTES.get(JS.k(k)).get("docs").find(id) + 1) + " de " + JS.s(MDataExpedientes.EXPEDIENTES.get(JS.k(k)).get("docs").size()))])]

static func v_found():
	var it = ctx.get("it")
	var pic = null
	if it.get("gun"):
		var _d = MArtPixel.mkCanvas(130, 64)
		var c = _d[0]
		var g = _d[1]
		for i in range(0, 64, 4):
			MArtPixel.L(g, 0, i, 130, i, 1, "#4d3120")
		Wheel.gun(g, it.get("gun"), true, 65, 36, false)
		pic = Kit.frame(c, "gunpic")
	else:
		var k = JS.busca(MDataMejoras.ITEMS.keys(), func(q = null): return JS.eq(MDataMejoras.ITEMS.get(q), it))
		var _t = {
			k_ficha = "moneda", h_salto = "bota", h_lazo = "soga", h_mascara = "gas", h_abismo = "ojo", k_mina = "llave", k_sello = "sello",
			a_revolver = "tambor", a_recortada = "cartucho", a_carabina = "bala", a_fusil = "fuego",
		 }.get(JS.k(k))
		pic = Kit.frame(Materiales.plate(_t if _t else "objeto", 96, 72), "plate")
	return [MUiKit.el("div", "letter find", pic, MUiKit.el("p", "", Books.gunTxt(it.get("gun")) if it.get("gun") else Teclas.text(it.get("txt"))), MUiKit.el("p", "ref", "Guardado en la alforja"))]

# --- El descanso y lo que se hace en él ---
static func v_rest():
	return Fogata.view()

static func v_almas():
	# siete ramas de cuatro
	var S = Campana.S
	var ic = ["mano", "bala", "ojo", "herradura", "bota", "cartucho", "alma"]
	var _f2 = func(n = null, b = null):
		var _f_list = func(_p = null):
			var u = JS.at(_p, 1)
			return u.get("b") == b
		var list = JS.entradas(MDataMejoras.UPGRADES).filter(_f_list)
		var _f_got = func(_p2 = null):
			var id = JS.at(_p2, 0)
			return Campana.up(id)
		var got = list.filter(_f_got).size()
		var _f = func(_p2 = null, i = null):
			var id = JS.at(_p2, 0)
			var u2 = JS.at(_p2, 1)
			var own = Campana.up(id)
			var lock = i > 0 and not Campana.up(JS.at(list, i - 1)[0])
			var poor = JS.lt(S.get("souls"), u2.get("cost"))
			var _f_q = func(_x = null):
				S.souls = JS.num(S.get("souls")) - u2.get("cost", NAN)
				JS.metodo(S.get("up"), "push", [id])
				Campana.gear()
				Campana.save()
				Sonido.play("learn")
				Menus.render(true)
			var q = Kit.btn("skill", u2.get("name"), _f_q, {
				sub = u2.get("txt"), note = "Aprendida" if own else "Antes, la anterior" if lock else JS.s(u2.get("cost")) + " almas",
				off = "Ya la conoces" if own else "Aprende antes la anterior" if lock else "Te faltan " + JS.s(u2.get("cost", NAN) - JS.num(S.get("souls"))) + " almas" if poor else "",
				snd = "",
			 })
			q.classList.add("own" if own else "lock" if lock else "poor" if poor else "can")
			q.dataset.id = id
			return q
		return JS.v(MUiKit.el, ["div", "branch", MUiKit.el("h3", "", Iconos.el(JS.at(ic, b), "bronce" if got == list.size() else "hueso"), n, MUiKit.el("small", "", JS.s(got) + " de " + JS.s(list.size())))] + JS.mapea(list, _f))
	return [
		MUiKit.el("p", "lead", "Los tuyos saben cosas. Cada rama se aprende en orden."),
		JS.v(MUiKit.el, ["div", "tree"] + JS.mapea(MDataMejoras.BRANCHES, _f2)),
	]

static func v_viaje():
	if not Campana.has_("viaje"):
		return [Kit.empty("Las velas no se hablan entre ellas. Todavía. Quizá cuando descanse de verdad alguno de los seis.")]
	var rows = []
	for z in MCampaignCamp.ZONES:
		var L = []
		for r in MRooms.ROOMS.values():
			if r.get("zone") == z:
				for o in Salas.parse(r.get("obj")):
					if JS.at(o, 0) == "rest" and Campana.one((("desc:" + r.get("id")) + ":") + JS.at(o, 1)):
						L.append([r, JS.at(o, 1)])
		if L.size():
			var _f_head = func(_p = null):
				var r2 = JS.at(_p, 0)
				var id = JS.at(_p, 1)
				return {
					id = JS.g(r2, "id") + JS.s(id), label = JS.g(r2, "name"),
					sub = "Estás aquí" if JS.g(r2, "id") == Campana.room.get("id") and JS.eq(id, JS.g(Campana.S.get("rest"), "id")) else "", icon = "vela",
					tone = "tinta", r = r2, rest = id,
				 }
			rows.append_array([{ head = MCampaignCamp.ZONES.get(z) }] + L.map(_f_head))
	var _f_show = func(q = null):
		var here = JS.eq(JS.g(q.get("r"), "id"), Campana.room.get("id")) and JS.eq(q.get("rest"), JS.g(Campana.S.get("rest"), "id"))
		var _f = func(_x = null):
			Menus.base = null
			Menus.ctx = null
			Fogata.on = false
			Campana.travel(JS.g(q.get("r"), "id"), q.get("rest"))
		return [
			Kit.frame(Materiales.view(q.get("r"), 160, 96), "land"), MUiKit.el("h3", "", JS.g(q.get("r"), "name")),
			MUiKit.el("p", "ctx", "Es la vela que tienes delante." if here else MCampaignCamp.ZONES.get(JS.k(JS.g(q.get("r"), "zone")))),
			Kit.btn("main", "Viajar", _f, { icon = "viaje", off = "Ya estás aquí" if here else "", snd = "uiFuego" }),
		]
	return [Kit.split(rows, { sel = Campana.room.get("id") + JS.s(JS.g(Campana.S.get("rest"), "id")), cls = "trip", show = _f_show })]

# --- Tiendas ---
static func v_shop():
	var S = Campana.S
	var id = ctx.get("shop")
	var arm = id == "armero"
	var rows = []
	var _f_put = func(name = null, txt = null, cost = null, own = null, label = null, icon = null, tone = null, off = null, fn = null, key2 = null):
		var b = Kit.btn("ware", name, fn, { sub = txt, note = label if own else cost, icon = icon, tone = tone, snd = "" })
		b.classList.add("item")
		if own:
			b.classList.add("own")
		elif off:
			b.classList.add("poor")
			b.title = off
		b.disabled = own or not not off
		if off and not own:
			b.append(MUiKit.el("small", "why", off))
		b.dataset.id = key2
		return b
	var put = _f_put
	if arm:
		for k in MDataMejoras.MODS:
			var m = MDataMejoras.MODS[k]
			if Juego.player.guns.get(m.get("gun")):
				var own = S.get("mods").has(k)
				var c = MCampaignMenus.price(m.get("cost"))
				var _f = func(_x = null):
					S.silver = S.get("silver") - c
					S.get("mods").append(k)
					Campana.gear()
					Campana.save()
					Sonido.play("peine")
					Menus.render(true)
				rows.append(put.call(m.get("name"), (MConfig.WEAPON.get(m.get("gun")).get("short") + ". ") + m.get("txt"), "1 pieza y " + JS.s(c) + " de plata", own, "Montada", "pieza", "acero", "Falta una pieza de armero" if Campana.pieces < 1 else "Faltan " + JS.s(c - S.get("silver", NAN)) + " de plata" if S.get("silver", NAN) < c else "", _f, k))
		var n = S.get("temple", 0)
		var full = n >= TEMPLE.max_
		var c2 = MCampaignMenus.price(TEMPLE.cost(n))
		var _f2 = func(_x2 = null):
			S.silver = S.get("silver") - c2
			S.temple = n + 1
			Campana.save()
			Sonido.play("peine")
			Menus.render(true)
		rows.append(put.call("Temple", "Todas las armas: +3 % de daño. Llevas " + JS.s(n) + " de " + JS.s(TEMPLE.max_), JS.s(c2) + " de plata", full, "Al máximo", "fuego", "bronce", "Faltan " + JS.s(c2 - S.get("silver", NAN)) + " de plata" if S.get("silver", NAN) < c2 else "", _f2, "temple"))
	else:
		for i in MDataGente.SHOPS.get(JS.k(id)).get("items").filter(func(i = null): return Campana.has_(i.get("when"))):
			var own2 = not i.get("more") and Campana.one("tienda:" + i.get("id"))
			var c3 = MCampaignMenus.price(i.get("cost"))
			var k2 = JS.at(JS.corta(i.get("give"), ":"), 0)
			var _t = { vida = "herradura", petaca = "petaca", ojo = "ojo", pieza = "pieza", almas = "alma", flag = "mapa", trago = "petaca", solera = "petaca" }.get(k2)
			var _t2 = { vida = "rojo", ojo = "violeta", almas = "violeta", pieza = "acero" }.get(k2)
			var _f_pieza = func(_x3 = null):
				S.silver = S.get("silver") - c3
				if not i.get("more"):
					S.get("flags")["tienda:" + i.get("id")] = true
				var g = Campana.give(i.get("give"), i.get("id"))
				if JS.at(g, 0):
					Interfaz.say(JS.at(g, 0))
				Campana.save()
				Menus.render(true)
			rows.append(put.call(i.get("name"), i.get("txt"), JS.s(c3) + " de plata", own2, "Vendido", _t if _t else "objeto", _t2 if _t2 else "bronce", "La petaca está llena" if k2 == "trago" and S.get("flasks", NAN) >= Campana.maxFlasks else "Faltan " + JS.s(c3 - S.get("silver", NAN)) + " de plata" if S.get("silver", NAN) < c3 else "", _f_pieza, i.get("id")))
	var _t4
	if arm:
		_t4 = "chispa" if Dialogo.who == "chispa" else "quiroga"
	else:
		var _t3 = { economato = "ludovico" }.get(JS.k(id))
		_t4 = _t3 if _t3 else id
	var who = _t4
	var _t5 = Exped.done("valle")
	return [MUiKit.el("div", "counter", MUiKit.el("div", "keeper", Kit.photo(who, JS.at(JS.corta(MDataGente.NPC.get(JS.k(who)).get("name"), ","), 0)) if MDataGente.NPC.get(JS.k(who)) != null else MDataGente.NPC.get(JS.k(who)), Kit.stamp("Rebaja de los Ortega", "oliva") if _t5 else _t5), JS.v(MUiKit.el, ["div", "list"] + rows))]

static func v_mapa():
	return Chart.view()

# --- de js/campaign/revancha.js ---
# LA REVANCHA. Desde cualquier vela se puede volver a llamar a quien ya cayó. De uno en uno, todos seguidos con el reloj en marcha,
# o en el Panteón: la versión brava de cada jefe (js/bravos.js), en tandas y con descansos contados.

static func v_revancha():
	return Rematch.view()

# --- de js/campaign/otravida.js ---
# OTRA VUELTA. Al acabar la historia, Sexto puede volver a tumbarse en la sexta tumba y salir otra vez con las armas puestas.
# Los muertos han tenido tiempo de cambiar de sitio, los jefes pelean con su versión brava y hay quien jura que ya te conoce.
# LOS VOTOS son lo que se promete no hacer, y lo que se recibe a cambio. Solo existen aquí.

static func v_otra():
	return Otra.view()

static func v_votos():
	return Otra.vows()

# --- de js/campaign/cielo.js ---
# EL CIELO. La hora corre sola (un día entero son 28 minutos de juego) y cada zona tiene su tiempo. A oscuras te ven peor y se levanta
# quien de día no puede; la lluvia borra los pasos y saca huellas del barro; la polvareda ciega a todos por igual. Bajo techo no cambia nada.

static func v_espera():
	return Cielo.view()

# --- de js/campaign/caras.js ---
# SALAS DE MAÑA. Lo que recuerdan las piernas cuando Sexto se duerme junto a la vela: ocho sitios que no están en ningún mapa, cada uno
# hecho alrededor de una sola maña. Al tocar un pincho se empieza otra vez, al instante. Al final hay un cilindro de fonógrafo con una canción.
# Cada sala: need = lo que hay que llevar; oro = tiempo que da la espuela de oro; tema = la canción del cilindro. ops, como en js/rooms.js

static func v_caras():
	return Caras.view()

# --- de js/campaign/cantina.js ---
# LA MESA DEL FONDO. Once maneras de perder plata en la cantina La Última. Todas se juegan con un botón o con pocos, igual con teclado, mando o dedo.
# Cada juego es un objeto: start(), acts() → botones, draw(g, t, dt) y, si se mueve solo, live. Al acabar llama a end(veces, texto): 0 pierde, 1 empata, 2 dobla…

static func v_mesa():
	return Mesa.view()

# --- de js/campaign/velada.js ---
# LA VELADA. Lo que se hace junto al fuego además de dormir: preparar algo para la salida, escuchar la noche y pensar en lo que ya saben de ti.
# La preparación dura hasta el próximo descanso (S.prep). Nada de esto se compra: es tiempo, y tiempo hay.

static func v_velada():
	return Velada.view()

# --- de js/campaign/logros.js ---
# LAS MUESCAS. Sexto hace una marca en la culata por cada cosa que merece recordarse: las grandes, las difíciles, las ridículas y las que no
# son de aquí. Son del jugador y no de la partida: viven en Perfil (js/cuenta.js) y siguen ahí al empezar de nuevo.
# [id, nombre, cómo se hace, icono, estante, secreta, prueba]. Con prueba se mira sola de vez en cuando; sin ella, la da did().

static func v_muescas():
	return Logros.view(true)

