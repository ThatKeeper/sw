class_name Caras
extends RefCounted
## SALAS DE MAÑA. Lo que recuerdan las piernas cuando Sexto se duerme junto a la vela: ocho sitios que no están en ningún mapa, cada uno
## hecho alrededor de una sola maña. Al tocar un pincho se empieza otra vez, al instante. Al final hay un cilindro de fonógrafo con una canción.
## Cada sala: need = lo que hay que llevar; oro = tiempo que da la espuela de oro; tema = la canción del cilindro. ops, como en js/rooms.js
# «Caras» en js/campaign/caras.js

static var paid
static var now
static var got:
	get:
		return _get_got()


static func _arranca():
	pass


static func _get_got():
	return MCampaignCaras.CARAS.filter(func(c = null): return Campana.S.get("flags").get("cinta:" + c.get("id")) if Campana.S != null else Campana.S)

static func dame(id = null):
	return JS.busca(MCampaignCaras.CARAS, func(c = null): return JS.eq(c.get("id"), id))

static func key(c = null):
	return "t:cara:" + JS.s(JS.g(c, "id"))

static func shut(c = null):
	if JS.t(JS.g(c, "last")) and got.size() < 7:
		return "Antes, las otras siete. Llevas " + JS.s(got.size())
	if not JS.t(JS.g(c, "need")) or Campana.has_(JS.g(c, "need")):
		return ""
	return "Te falta " + JS.une_txt(JS.metodo(JS.g(c, "need"), "split", ["&"]).filter(func(k = null): return not Campana.one(k)).map(func(k = null): return MDataMejoras.ITEMS.get(k).get("name").to_lower()), " y ")

static func start(id = null):
	var c = Caras.dame(id)
	MRooms.ROOMS[JS.k(id)] = JS.une([{"ex": "", "foes": "", "inside": true, "trial": true}, JS.dic(c), {"obj": "meta m_" + JS.s(id) + " " + JS.s(c.get("meta")[0]) + " " + JS.s(c.get("meta")[1])}])
	var _f_begin = func():
		Campana.load(id, { x = c.get("at")[0] * MWorld.T + 8, y = c.get("at")[1] * MWorld.T })
		Campana.trans = { out = false, t = 0.3 }
		Interfaz.say(c.get("hint"))
	Trial.open({
		kind = "cara", id = id, sel = id, name = c.get("name"), c = c, hold = true, back = "caras", begin = _f_begin, lost = func(): return Caras.fall(),
		label = func(): return Trial.time(Trial.on.get("t")) + ("    " + JS.s(Trial.on.get("falls")) + " " + ("caída" if Trial.on.get("falls") == 1 else "caídas") if Trial.on.get("falls") else ""),
	 })

# Vuelta al principio, sin fundidos ni sermones
static func fall():
	var o = Trial.on
	var p = Juego.player
	var c = o.get("c")
	o.falls = o.get("falls") + 1
	o.t = 0
	o.hold = true
	VFX.puff(p.x, p.y, 6)
	Caras.place(p, c)
	p.inv = 0.4
	Perfil.add("caidas")
	Campana.trans = { out = false, t = 0.14 }
	VFX.puff(p.x, p.y, 5)
	Juego.snapCam()

static func place(p = null, c = null):
	p.dead = false
	p.hp = p.maxHp
	p.x = c.get("at")[0] * MWorld.T + 8
	p.y = c.get("at")[1] * MWorld.T
	p.vy = 0
	p.vx = 0
	p.hook = null
	p.rope = null
	p.whipT = 0
	p.whipCd = 0
	p.lassoCd = p.whipCd
	p.hurtT = p.lassoCd
	p.still = p.hurtT
	p.jumpBuf = p.still
	p.dashBuf = p.jumpBuf
	p.dashT = p.dashBuf
	p.dashes = p.maxDash
	p.ground = true
	Feats.reset(p)
	Juego.shots = []
	for g in p.guns.values():
		g.refill()
		if g.state == "open":
			g.slam()
	Ojo.v = Ojo.max_

static func tick(p = null):
	# el reloj arranca con el primer paso y se para al tocar el cilindro
	var o = Trial.on
	if o.get("done"):
		return
	if o.get("hold") and (abs(p.vx) > 5 or not p.ground):
		o.hold = false
	var c = o.get("c")
	if abs(p.x - c.get("meta")[0] * MWorld.T - 8) < 16 and abs(p.y - 12 - (c.get("meta")[1] * MWorld.T - 14)) < 26:
		Caras.win()

static func win():
	var o = Trial.on
	var c = o.get("c")
	var t = o.get("t")
	var k = Caras.key(c)
	var was = Perfil.n(k)
	var best = not was or t < was
	var falls = o.get("falls")
	o.hold = true
	o.done = true
	Juego.player.still = 2
	Juego.slow = 0.7
	Sonido.play("learn")
	Sonido.play("bell")
	VFX.concentrate(Juego.player.x, Juego.player.y - 14, 0.5, MArtPalette.PAL.ember[1])
	Perfil.mark(k, t)
	Perfil.save()
	Logros.did("cara", { id = c.get("id"), t = t, falls = falls, oro = t <= c.get("oro", NAN) })
	var _f_oro = func():
		var _f_prize = func():
			var f = "cinta:" + c.get("id")
			if Campana.one(f):
				return
			Campana.S.get("flags")[f] = true
			Campana.S.souls = JS.mas(Campana.S.get("souls"), 80 if c.get("last") else 20)
			Caras.paid = 80 if c.get("last") else 20
			if c.get("last"):
				Campana.S.get("flags")["panuelo:blanco"] = true
		return Trial.close({ win = true, t = t, best = best, was = was, falls = falls, oro = t <= c.get("oro", NAN), prize = _f_prize })
	Juego.later(1.1, _f_oro)

# El cilindro suena junto al fuego hasta que se quita o te levantas
static func spin(c = null):
	Caras.now = null if JS.eq(now, JS.g(c, "id")) else JS.g(c, "id")
	var r = Campana.room
	if JS.t(now):
		Sonido.scene(JS.une([JS.dic(MDataBiomas.BIOME.get(r.get("biome"))), {"theme": JS.g(c, "tema"), "raw": true}]))
	else:
		Sonido.scene(r)
	Logros.did("cilindro", JS.g(c, "id"))

# Lo que recuerda la almohada: la sala a lápiz, sin decir cómo se hace
static func sketch(c = null):
	var k = 2 if JS.num(JS.g(c, "w")) * 32 > 100 else 3
	var _d = MArtPixel.mkCanvas(JS.num(JS.g(c, "w")) * 32 * k, JS.num(JS.g(c, "h")) * 18 * k)
	var cv = _d[0]
	var g = _d[1]
	MArtPixel.R(g, 0, 0, cv.width, cv.height, "#1b1226")
	var floor_ = JS.num(JS.g(c, "h")) * 18 - 3
	MArtPixel.R(g, 0, floor_ * k, cv.width, 3 * k, "#4c3a66")
	for q in Salas.parse(JS.g(c, "ops")):
		var o = JS.at(q, 0)
		var _d2 = JS.mapea(q.slice(1), JS.num)
		var a = JS.at(_d2, 0)
		var b = JS.at(_d2, 1)
		var x = JS.at(_d2, 2)
		var y = JS.at(_d2, 3)
		if o == "R":
			MArtPixel.R(g, JS.num(a) * k, JS.num(b) * k, (JS.num(x) - JS.num(a) + 1) * k, (JS.num(y) - JS.num(b) + 1) * k, "#4c3a66")
		elif o == "A":
			MArtPixel.R(g, JS.num(a) * k, JS.num(b) * k, (JS.num(x) - JS.num(a) + 1) * k, (JS.num(y) - JS.num(b) + 1) * k, "#1b1226")
		elif o == "P":
			MArtPixel.R(g, JS.num(a) * k, JS.num(b) * k, (JS.num(x) - JS.num(a) + 1) * k, 1, "#8a74ad")
		elif o == "S":
			var i = a
			while JS.le(i, x):
				MArtPixel.P(g, "#e4d4a8", [JS.num(i) * k, JS.num(b) * k, JS.num(i) * k + k / 2.0, JS.num(b) * k - k, JS.num(i) * k + k, JS.num(b) * k])
				i = JS.num(i) + 1
		elif o == "H":
			MArtPixel.D(g, JS.num(a) * k, JS.num(b) * k, k, "#ffb93e")
		elif o == "V":
			MArtPixel.R(g, JS.num(a) * k, JS.num(x) * k, JS.num(b) * k, 3 * k, "#a81d2a")
	MArtPixel.D(g, JS.num(JS.g(JS.g(c, "at"), 0)) * k, JS.num(JS.g(JS.g(c, "at"), 1)) * k - k, k, "#e0384a")
	MArtPixel.D(g, JS.num(JS.g(JS.g(c, "meta"), 0)) * k, JS.num(JS.g(JS.g(c, "meta"), 1)) * k - k, k, "#ffb93e")
	return Kit.frame(cv, "plano")

static func view():
	var x = Menus.ctx if Menus.ctx != null else {}
	var r = x.get("res")
	if x.get("res") != null:
		x.res = null
	var paid2 = paid
	Caras.paid = 0
	var res = null if not r != null else MUiKit.el("div", "verdict", MUiKit.el("b", "", Trial.time(r.get("t"))), MUiKit.el("span", "", ("Con " + JS.s(r.get("falls")) + " " + ("caída" if r.get("falls") == 1 else "caídas") + ". " if r.get("falls") else "Sin caerte. ") + (("Antes: " + Trial.time(r.get("was")) + "." if r.get("was") else "Primera marca.") if r.get("best") else "Tu mejor marca sigue siendo " + Trial.time(r.get("was")) + ".")), Kit.stat("bota", "bronce", "Espuela de oro") if r.get("oro") else null, Kit.stat("alma", "violeta", "+" + JS.s(paid2) + " almas") if paid2 else null)
	var _f_rows = func(c = null):
		var shut2 = Caras.shut(c)
		var t = Perfil.n(Caras.key(c))
		var has = Campana.one("cinta:" + c.get("id"))
		return {
			id = c.get("id"), label = c.get("name"), sub = shut2 if shut2 else (Trial.time(t) if t else "Sin recorrer"),
			icon = "candado" if shut2 else "estrella" if t and t <= c.get("oro", NAN) else "sonido" if has else "bota",
			tone = "gris" if shut2 else "bronce" if t and t <= c.get("oro", NAN) else "violeta" if has else "hueso", c = c,
		 }
	var rows = MCampaignCaras.CARAS.map(_f_rows)
	var _f_show = func(_p = null):
		var c = JS.g(_p, "c")
		var shut2 = Caras.shut(c)
		var t = Perfil.n(Caras.key(c))
		var has = Campana.one("cinta:" + JS.s(JS.g(c, "id")))
		var _t
		if has:
			var _f_snd = func(_x3 = null):
				Caras.spin(c)
				Menus.ctx = { sel = JS.g(c, "id") }
				Menus.render(true)
			_t = Kit.btn("side", "Quitar el cilindro" if JS.eq(now, JS.g(c, "id")) else "Poner el cilindro", _f_snd, { icon = "sonido", tone = "violeta", snd = "" })
		else:
			_t = null
		return [
			Kit.stamp(JS.at(Feats.LIST.get(JS.k(JS.g(c, "mana"))), 0) if Feats.LIST.get(JS.k(JS.g(c, "mana"))) != null else "Todas", "violeta"),
			MUiKit.el("h3", "", JS.g(c, "name")), MUiKit.el("p", "", JS.g(c, "txt")), Caras.sketch(c),
			MUiKit.el("p", "ctx", "Marca: " + (Trial.time(t) if t else "ninguna") + ". Espuela de oro: " + Trial.time(JS.g(c, "oro")) + "."),
			Kit.btn("main", "Volver a soñarla" if has else "Cerrar los ojos", func(_x2 = null): return Caras.start(JS.g(c, "id")), { icon = "bota", off = shut2, snd = "uiFuego" }),
			_t,
		]
	return [res, Kit.split(rows, { sel = x.get("sel"), cls = "caras", show = _f_show })]

