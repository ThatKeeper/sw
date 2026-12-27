class_name Rematch
extends RefCounted
## LA REVANCHA. Desde cualquier vela se puede volver a llamar a quien ya cayó. De uno en uno, todos seguidos con el reloj en marcha,
## o en el Panteón: la versión brava de cada jefe (js/bravos.js), en tandas y con descansos contados.
# «Rematch» en js/campaign/revancha.js

static var ORDER
# [id, nombre, texto, jefes, premio en almas, tanda del Panteón]
static var RUNS
static var paid


static func _arranca():
	ORDER = ["cuervo", "ruelas", "luna", "prieto", "horror", "custodio", "ventura", "grillo", "rosaura", "jonas", "maquinista", "sujeto", "falsario", "traidor"]
	RUNS = [
		["seguidos", "El paseíllo", "Todos los que te deben una, en el orden en que cayeron. Entre uno y otro recuperas algo de salud y un trago.", null, 60],
		[
			"mesa", "La mesa de los seis", "Los cinco que se sentaban contigo. Han tenido tiempo de pensar en lo que harían de otra manera.",
			["cuervo", "ruelas", "luna", "prieto", "grillo"], 80, 1,
		],
		["abajo", "Los de abajo", "Lo que sube cuando nadie cierra la mina.", ["horror", "ventura", "maquinista", "sujeto", "custodio"], 100, 1],
		[
			"cobran", "Los que cobran", "Doce pesos, quince pesos, una plaza en una carreta. Y tú, que saliste más caro.",
			["jonas", "rosaura", "falsario", "traidor"], 120, 1,
		],
		[
			"panteon", "El Panteón de Seis Tumbas",
			"Los catorce, bravos, sin salir a tomar el aire. Un descanso de verdad cada cinco. En el valle hay sitio para uno más.", null, 300, 1,
		],
	]


static func won(k = null):
	return Campana.one("jefe_" + JS.s(k))

static func list():
	return ORDER.filter(func(k = null): return Rematch.won(k))

static func room(k = null):
	return JS.busca(MRooms.ROOMS.values(), func(r = null): return JS.eq(r.get("boss").get("id"), k) if r.get("boss") != null else r.get("boss"))

static func names(k = null):
	return MEnemies.KINDS.get(k).get("name") if Rematch.won(k) else "Alguien que no conoces"

# La versión brava suelta se abre al ganarle una revancha normal o al verla en el Panteón
static func brave(k = null):
	return Perfil.n("t:rev:" + JS.s(k)) > 0 or Perfil.n("bravo:" + JS.s(k)) > 0

static func cast(run = null):
	return Rematch.list() if JS.eq(JS.g(run, 0), "seguidos") else (JS.g(run, 3) if JS.t(JS.g(run, 3)) else ORDER)

static func shut(run = null):
	# motivo por el que una tanda sigue cerrada
	var L = Rematch.cast(run)
	if JS.eq(JS.g(run, 0), "seguidos"):
		return "Hacen falta tres jefes vencidos" if JS.lt(JS.len(L), 3) else ""
	var miss = JS.metodo(L, "filter", [func(k = null): return not Rematch.won(k)]).size()
	if miss:
		return "Te falta uno por conocer" if miss == 1 else "Te faltan " + JS.s(miss) + " por conocer"
	return "Antes, las tres tandas" if JS.eq(JS.g(run, 0), "panteon") and ["mesa", "abajo", "cobran"].any(func(t = null): return not Perfil.n("t:run:" + t)) else ""

static func start(id = null, list2 = null, plus = null, name = null):
	Trial.open({
		kind = "jefe", id = id, sel = id, name = name, list = list2, plus = plus, i = 0, back = "revancha", begin = func(): return Rematch.next(),
		lost = func(): return Rematch.lost(),
		label = func(): return (JS.s(min(Trial.on.get("i", NAN) + 1, JS.num(JS.len(list2)))) + " de " + JS.s(JS.len(list2)) + "    " if JS.gt(JS.len(list2), 1) else "") + Trial.time(Trial.on.get("t"), false),
	 })

static func next():
	var o = Trial.on
	var k = JS.g(o.get("list"), o.get("i"))
	var r = Rematch.room(k)
	var F = Campana.S.get("flags")
	F.erase("jefe_" + JS.s(k))
	F["visto_" + JS.s(k)] = true
	o.hold = true
	var b = Salas.live(r).get("boss")
	var at = { x = (b.get("from", NAN) + 2) * MWorld.T, y = b.get("r", NAN) * MWorld.T }
	var _f_then = func():
		o.hold = false
		Dom.id("place").classList.remove("on")
	var then = _f_then
	if Campana.room != null:
		Campana.trans = { out = true, t = 0.3, id = r.get("id"), at = at, then = then }
	else:
		Campana.load(r.get("id"), at)
		Campana.trans = { out = false, t = 0.4 }
		then.call()

static func down(e = null):
	var o = Trial.on
	var k = e.kind
	o.hold = true
	if o.get("plus"):
		Perfil.mark("bravo:" + JS.s(k), 1)
		Logros.did("bravo", k)
	o.i = o.get("i") + 1
	var p = Juego.player
	if JS.ge(o.get("i"), JS.len(o.get("list"))):
		Juego.later(2.2, func(): return Rematch.win())
		return
	var rest = o.get("i", NAN) % 5 == 0
	var _f = func():
		p.heal(999 if rest else p.maxHp * (0.3 if o.get("plus") else 0.4))
		Campana.S.flasks = Campana.maxFlasks if rest else min(Campana.maxFlasks, Campana.S.get("flasks", NAN) + 1)
		for g in p.guns.values():
			g.refill()
		Juego.toast("Un respiro" if rest else "El siguiente", "Salud, balas y petaca. No te acostumbres" if rest else JS.at(Bravo.LIST.get(JS.k(JS.g(o.get("list"), o.get("i")))), 0) if o.get("plus") else MEnemies.KINDS.get(JS.k(JS.g(o.get("list"), o.get("i")))).get("name"))
	Juego.later(1.5, _f)
	Juego.later(4.4 if rest else 3.2, func(): return Rematch.next())

static func win():
	var o = Trial.on
	var t = o.get("t")
	var solo = JS.eq(JS.len(o.get("list")), 1)
	var key = "t:" + (("bra:" if o.get("plus") else "rev:") + JS.s(JS.g(o.get("list"), 0)) if solo else ("run:" + JS.s(o.get("id"))) + JS.s(JS.len(o.get("list")) if JS.eq(o.get("id"), "seguidos") else ""))
	var was = Perfil.n(key)
	var best2 = not was or t < was
	Perfil.mark(key, t)
	if not solo:
		Perfil.mark("t:run:" + JS.s(o.get("id")), t)
	Perfil.save()
	var run = JS.busca(RUNS, func(r = null): return JS.eq(JS.at(r, 0), o.get("id")))
	var flag = ("rev:" + JS.s(o.get("id"))) + ("+" if o.get("plus") else "")
	Logros.did("revancha", { id = o.get("id"), plus = o.get("plus"), n = JS.len(o.get("list")), t = t })
	var _f_prize = func():
		if Campana.one(flag):
			return
		Campana.S.get("flags")[flag] = true
		var n = JS.at(run, 4) if run != null else 20 if o.get("plus") else 8
		Campana.S.souls = JS.mas(Campana.S.get("souls"), n)
		if JS.eq(o.get("id"), "panteon"):
			Campana.S.get("flags")["panuelo:oro"] = true
		Rematch.paid = n
	Trial.close({ win = true, t = t, best = best2, was = was, prize = _f_prize })

static func lost():
	var o = Trial.on
	var k = JS.g(o.get("list"), o.get("i"))
	Trial.close({
		win = false, who = JS.at(Bravo.LIST.get(JS.k(k)), 0) if o.get("plus") else MEnemies.KINDS.get(JS.k(k)).get("name"), i = o.get("i"),
		n = JS.len(o.get("list")), again = { id = o.get("id"), list = o.get("list"), plus = o.get("plus"), name = o.get("name") },
	 })

# --- La pantalla ---
static func result(r = null):
	if not r != null:
		return null
	if not r.get("win"):
		var _f_name = func(_x = null):
			var a = r.get("again")
			Rematch.start(a.get("id"), a.get("list"), a.get("plus"), a.get("name"))
		return MUiKit.el("div", "verdict lost", MUiKit.el("b", "", "Has caído"), MUiKit.el("span", "", ("Ante " + JS.s(r.get("who")) + ".") + (" Ibas por el " + JS.s(r.get("i", NAN) + 1) + " de " + JS.s(r.get("n")) + "." if JS.gt(r.get("n"), 1) else "")), Kit.btn("main", "Otra vez", _f_name, { icon = "calavera", id = "again2" }))
	var paid2 = paid
	Rematch.paid = 0
	return MUiKit.el("div", "verdict", MUiKit.el("b", "", Trial.time(r.get("t"))), MUiKit.el("span", "", ("Marca nueva. La anterior era " + Trial.time(r.get("was")) + "." if r.get("was") else "Primera marca.") if r.get("best") else "Tu mejor marca sigue siendo " + Trial.time(r.get("was")) + "."), Kit.stat("alma", "violeta", "+" + JS.s(paid2) + " almas") if JS.t(paid2) else null)

static func best(key = null):
	var t = Perfil.n(key)
	return Trial.time(t) if t else "Sin marca"

static func view():
	var c = Menus.ctx if Menus.ctx != null else {}
	var res = c.get("res")
	if c.get("res") != null:
		c.res = null
	var rows = [{ head = "De corrido" }]
	for r in RUNS:
		var _t = Rematch.shut(r)
		rows.append({
			id = JS.at(r, 0), label = JS.at(r, 1),
			sub = _t if _t else (Rematch.best("t:run:" + JS.s(JS.at(r, 0))) if Perfil.n("t:run:" + JS.s(JS.at(r, 0))) else "Versiones bravas" if JS.t(JS.at(r, 5)) else "Con el reloj en marcha"),
			icon = "candado" if Rematch.shut(r) else "estrella" if JS.eq(JS.at(r, 0), "panteon") else "calavera" if JS.t(JS.at(r, 5)) else "viaje",
			tone = "gris" if Rematch.shut(r) else "rojo" if JS.t(JS.at(r, 5)) else "bronce", run = r,
		 })
	rows.append({ head = "De uno en uno" })
	for k in ORDER:
		rows.append({
			id = k, label = Rematch.names(k), sub = MBosses.BOSSES.get(k).get("sub") if Rematch.won(k) else "Todavía no",
			icon = "calavera" if Rematch.won(k) else "candado", tone = "hueso" if Rematch.won(k) else "gris", k = k,
		 })
	return [
		Rematch.result(res),
		Kit.split(rows, {
			sel = c.get("sel"), cls = "rematch", show = func(q = null): return Rematch.page(q.get("run")) if JS.t(q.get("run")) else Rematch.sheet(q.get("k")),
		 }),
	]

static func page(r = null):
	var L = Rematch.cast(r)
	var shut2 = Rematch.shut(r)
	var _f = func(k = null):
		var f = Kit.photo(k, "", not Rematch.won(k))
		f.title = Rematch.names(k)
		return f
	return [
		Kit.stamp("Panteón" if JS.t(JS.g(r, 5)) else "Seguidos", "rojo" if JS.t(JS.g(r, 5)) else "bronce"), MUiKit.el("h3", "", JS.g(r, 1)),
		MUiKit.el("p", "", JS.g(r, 2)), JS.v(MUiKit.el, ["div", "faces"] + JS.metodo(L, "map", [_f])),
		MUiKit.el("p", "ctx", (JS.s(JS.len(L)) + " peleas. Mejor marca: " + Rematch.best("t:run:" + JS.s(JS.g(r, 0))).to_lower() + ".") + (" Avisan menos, descansan menos y saben cosas nuevas." if JS.t(JS.g(r, 5)) else "")),
		Kit.btn("main", "Empezar", func(_x = null): return Rematch.start(JS.g(r, 0), L, not not JS.t(JS.g(r, 5)), JS.g(r, 1)), { icon = "calavera", off = shut2, snd = "uiFuego" }),
	]

static func sheet(k = null):
	if not Rematch.won(k):
		return [
			Kit.photo(k, "", true), MUiKit.el("h3", "", "Alguien que no conoces"),
			MUiKit.el("p", "", "Para pedirle la revancha a alguien, primero hay que haberle ganado."),
		]
	var b = Rematch.brave(k)
	var L = Bravo.LIST.get(JS.k(k))
	return [
		Kit.photo(k, JS.at(JS.corta(MEnemies.KINDS.get(JS.k(k)).get("name"), ","), 0)), MUiKit.el("h3", "", MEnemies.KINDS.get(JS.k(k)).get("name")),
		MUiKit.el("p", "", MBosses.BOSSES.get(JS.k(k)).get("sub") + "."),
		Kit.btn("main", "Pelear", func(_x = null): return Rematch.start(k, [k], false, MEnemies.KINDS.get(JS.k(k)).get("name")), { icon = "calavera", sub = Rematch.best("t:rev:" + JS.s(k)), snd = "uiFuego" }),
		MUiKit.el("p", "ctx", ((JS.s(JS.at(L, 0)) + ". ") + JS.s(JS.at(L, 1))) + "." if b else "Dicen que se guarda algo."),
		Kit.btn("side", "Pelear con la versión brava", func(_x2 = null): return Rematch.start(k, [k], true, JS.at(L, 0)), {
			icon = "estrella", tone = "rojo", sub = Rematch.best("t:bra:" + JS.s(k)) if b else "", off = "" if b else "Gánale antes la revancha normal",
			snd = "uiFuego",
		 }),
	]

