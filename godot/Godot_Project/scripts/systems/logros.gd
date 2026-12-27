class_name Logros
extends RefCounted
## LAS MUESCAS. Sexto hace una marca en la culata por cada cosa que merece recordarse: las grandes, las difíciles, las ridículas y las que no
## son de aquí. Son del jugador y no de la partida: viven en Perfil (js/cuenta.js) y siguen ahí al empezar de nuevo.
## [id, nombre, cómo se hace, icono, estante, secreta, prueba]. Con prueba se mira sola de vez en cuando; sin ella, la da did().
# «Logros» en js/campaign/logros.js

static var CATS
static var hits = 0
static var t = 0
static var n:
	get:
		return _get_n()
static var live:
	get:
		return _get_live()


static func _arranca():
	CATS = { historia = "La historia", mano = "La mano", risa = "La risa", raras = "Las raras" }


static func _get_n():
	return MCampaignLogros.MUESCAS.filter(func(m = null): return Logros.got(m.get("id"))).size()

# En la partida de pruebas no se marca nada: allí se hacen trampas
static func _get_live():
	return not not (Juego.camp and Campana.S != null and not JS.eq(Campana.slot, "pruebas") and Perfil.d != null)

static func got(id = null):
	return not not (Perfil.d != null and JS.g(Perfil.d.get("logros"), id))

static func give(m = null):
	if Logros.got(m.get("id")):
		return
	JS.put(Perfil.d.get("logros"), m.get("id"), JS.reloj())
	Perfil.save()
	Interfaz.news("Una muesca más", m.get("name"), m.get("how"))

static func look():
	if live:
		for m in MCampaignLogros.MUESCAS:
			if m.get("test") and not Logros.got(m.get("id")) and m.test.call():
				Logros.give(m)

static func tick(dt = null):
	Logros.t += dt
	if t > 3:
		Logros.t = 0
		Logros.look()
		if Perfil.dirty:
			Perfil.dirty = false
			Perfil.save()

static func top(k = null, v = null):
	if JS.gt(v, Perfil.n(k)):
		Perfil.mark(k, v)

# Lo que cuentan los demás archivos
static func did(ev = null, d = null):
	if not live:
		return
	var S = Campana.S
	if ev == "jefe" or ev == "bravo":
		var k = JS.g(d, "kind") if ev == "jefe" else d
		if not hits and not Asist.god:
			Perfil.mark("intacto:" + JS.s(k), 1)
			Logros.top("intactos", Rematch.ORDER.filter(func(q = null): return Perfil.n("intacto:" + q)).size())
		if ev == "jefe":
			Crono.split(k)
	elif ev == "revancha":
		if JS.eq(JS.g(d, "id"), "seguidos"):
			Logros.top("seguidos", JS.g(d, "n"))
		if JS.eq(JS.g(d, "n"), 1) and not JS.t(JS.g(d, "plus")) and not hits and not Asist.god:
			Perfil.mark("intacto:" + JS.s(JS.g(d, "id")), 1)
			Logros.top("intactos", Rematch.ORDER.filter(func(q = null): return Perfil.n("intacto:" + q)).size())
	elif ev == "vuelta":
		Logros.top("vuelta", d)
		S.get("flags")["panuelo:violeta"] = true
	elif ev == "final":
		Perfil.mark("final:" + JS.s(d), 1)
		Logros.top("finales", ["fin_alba", "fin_vigilia"].filter(func(k2 = null): return Perfil.n("final:" + k2)).size())
		if Otra.on:
			Logros.top("votado", JS.len(S.get("votos")))
		if JS.len(S.get("votos")) >= 3:
			S.get("flags")["panuelo:negro"] = true
		if not S.get("atajo") and not Otra.on:
			Perfil.mark("t:historia", S.get("time"))
	elif ev == "cara":
		Perfil.mark("hecha:" + JS.s(JS.g(d, "id")), 1)
		if not JS.t(JS.g(d, "falls")):
			Perfil.add("limpias")
		if JS.t(JS.g(d, "oro")):
			Perfil.mark("oro:" + JS.s(JS.g(d, "id")), 1)
		Logros.top("caras", MCampaignCaras.CARAS.filter(func(c = null): return Perfil.n("hecha:" + c.get("id"))).size())
		Logros.top("oros", MCampaignCaras.CARAS.filter(func(c = null): return Perfil.n("oro:" + c.get("id"))).size())
	elif ev == "mesa":
		if JS.lt(JS.g(d, "net"), 0) and not S.get("silver"):
			Perfil.add("limpio")
		if JS.gt(JS.g(d, "net"), 0) and not JS.t(JS.g(d, "bank")):
			Perfil.add("banca")
	elif ev == "guino":
		Perfil.mark("visto:" + JS.s(d), 1)
		Logros.top("guinos", MCampaignGuinos.GUINOS.filter(func(q = null): return Perfil.n("visto:" + JS.s(JS.at(q, 0)))).size())
	elif ev == "muere":
		Perfil.add("caidas:total")
	elif ev == "mata":
		Perfil.add("muertos")
		return
	elif ev == "espera":
		Perfil.add("esperas")
	elif ["guiso", "fresahuye", "perro"].has(ev):
		Perfil.add(ev)
	elif ["navaja", "piano", "difunto", "farol"].has(ev):
		Perfil.add("g:" + ev)
	else:
		return
	if MCampaignCielo.SENALES.keys().all(func(k2 = null): return Campana.one(k2)):
		S.get("flags")["panuelo:azul"] = true
	Logros.look()

# --- La culata: se abre desde la portada y desde cualquier vela ---
static func row(m = null):
	var on = Logros.got(m.get("id"))
	var hush = not on if m.get("secret") else m.get("secret")
	return MUiKit.el("li", "muesca" + (" on" if on else ""), Iconos.el(m.get("icon") if on else "candado" if hush else m.get("icon"), "bronce" if on else "gris"), MUiKit.el("div", "", MUiKit.el("b", "", "¿?" if hush else m.get("name")), MUiKit.el("span", "", "Secreta. Se consigue sin buscarla, o buscando mucho." if hush else m.get("how")), MUiKit.el("small", "", JS.fecha(JS.g(Perfil.d.get("logros"), m.get("id"))).toLocaleDateString("es", { day = "numeric", month = "long", year = "numeric" })) if on else null))

static func view(inside = null):
	var out = [MUiKit.el("div", "culata", MUiKit.el("b", "", JS.s(n) + " de " + JS.s(MCampaignLogros.MUESCAS.size())), Kit.meter(n, MCampaignLogros.MUESCAS.size()), MUiKit.el("p", "", "No queda culata." if n == MCampaignLogros.MUESCAS.size() else "Una marca en la madera por cada cosa que no quieres olvidar."))]
	if inside:
		var S = Campana.S
		var _f = func(p = null):
			var has = Panuelos.has_(p[0])
			var on = (S.get("panuelo") if S.get("panuelo") else "rojo") == p[0]
			var _f_b = func(_x = null):
				S.panuelo = p[0]
				Sonido.play("uiSello")
				Campana.save()
				Menus.render(true)
			var b = Kit.btn("side", p[1] if has else "¿?", _f_b, { on = on, snd = "", off = "" if has else p[3] })
			var q = MUiKit.el("i", "trapo")
			q.style.background = "linear-gradient(" + p[2][1] + " 45%, " + p[2][0] + " 45%)"
			b.prepend(q)
			b.dataset.id = "p" + p[0]
			if on:
				b.setAttribute("aria-pressed", "true")
			return b
		out.append(MUiKit.el("div", "trapos", MUiKit.el("h4", "", "El pañuelo"), JS.v(MUiKit.el, ["div", "paleta"] + MCampaignGuinos.PANUELOS.map(_f))))
	var T0 = Perfil.n("t:historia")
	if T0:
		out.append(MUiKit.el("p", "ctx", "Tu historia más corta: " + Trial.time(T0, false) + "."))
	for c in CATS:
		var L = MCampaignLogros.MUESCAS.filter(func(m = null): return m.get("cat") == c)
		out.append_array([MUiKit.el("h4", "", CATS.get(c), MUiKit.el("small", "", " " + JS.s(L.filter(func(m2 = null): return Logros.got(m2.get("id"))).size()) + " de " + JS.s(L.size()))), JS.v(MUiKit.el, ["ul", "muescas"] + L.map(func(m2 = null): return Logros.row(m2)))])
	var box = JS.v(MUiKit.el, ["div", "culatas"] + out)
	box.tabIndex = 0
	box.dataset.nav = 1
	return box

