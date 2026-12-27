class_name Vecinos
extends RefCounted
# «Folk» en js/campaign/dialogo.js



static func _arranca():
	pass


# Lo que se dice por encima de la charla de siempre: ecos de otra vuelta y cosas del tiempo. No mueve los índices de lo ya oído
static func extra(id = null, ask = null):
	var F = Campana.S.get("flags")
	if Otra.on and MCampaignOtravida.ECOS.get(JS.k(id)) != null and not F.get("eco_" + JS.s(id)) and not JS.t(F.get("prologo")):
		return ask if ask else JS.lista(MCampaignOtravida.ECOS.get(JS.k(id))) + [{ do = "eco_" + JS.s(id) }]
	var c = Cielo.line(id)
	if c != null:
		return ask if ask else c
	return null

# ¿Tiene algo nuevo que decir? La línea que diría ahora no es la última que se le oyó
static func news(id = null):
	if JS.t(Vecinos.extra(id, true)):
		return true
	var n = MDataGente.NPC.get(JS.k(id))
	var i = JS.busca_i(n.get("say"), func(s = null): return Campana.has_(JS.at(s, 0)))
	return i >= 0 and Campana.S.get("heard").get(JS.k(id)) != i and not MDataGente.NPC.get(JS.k(id)).get("mute")

static func talk(id = null):
	if id == "perro":
		Logros.did("perro")
	var x = Vecinos.extra(id)
	if JS.t(x):
		return Dialogo.open(x, null, id)
	var n = MDataGente.NPC.get(JS.k(id))
	var i = JS.busca_i(n.get("say"), func(s = null): return Campana.has_(JS.at(s, 0)))
	var e = JS.at(n.get("say"), i)
	Campana.S.get("heard")[JS.k(id)] = i
	if id == "nela" or id == "nino":
		Sonido.play("soul", 2)
	Dialogo.open(JS.at(e, 1) if e != null else ["..."], null, id)

static func bet():
	# cartas con el tahúr
	if Campana.S.get("silver", NAN) < 20:
		return Dialogo.push("Con eso no se juega. Con eso se come.")
	var a = int(1 + JS.azar() * 12)
	var b = int(1 + JS.azar() * 12)
	var name = func(n = null): return JS.at(["as", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez", "jota", "reina", "rey"], n)
	Campana.S.silver = Campana.S.get("silver") + (20 if a > b else -20 if a < b else 0)
	Sonido.play("moneda" if a > b else "papel")
	Dialogo.push(("*Tú sacas un " + name.call(a) + ". Silvestre saca un " + name.call(b) + ". ") + ("Ganas 20 de plata." if a > b else "Pierdes 20 de plata." if a < b else "Empate. Nadie se fía de nadie."))

static func face(id = null, _x = null):
	if JS.eq(id, "me"):
		return { c = Sprites.dame("hidle0,0", 1, func(g = null): return Forastero.draw(g, { a = "idle", f = 0, sway = 0 })), x = 80, y = 58 }
	if JS.eq(id, "cuervo"):
		return { c = Sprites.dame("cuervoidle0,0", 1, func(g = null): return Bestiario.cuervo(g, "idle", 0, 0)), x = 78, y = 58 }
	if MEnemies.KINDS.get(JS.k(id)) != null and not JS.eq(id, "coyote"):
		var _d = Bestiario.frame({ kind = id, x = 0, vx = 0, ground = true, st = "move", stun = 0, anim = 0, t = 0, dir = 1 }, 0)
		var k = _d[0]
		var fn = _d[1]
		var o = _d[2]
		var c = Sprites.dame(k, 1, fn, o)
		var _t = {
			custodio = 156, ventura = 142, ruelas = 84, luna = 88, prieto = 76, grillo = 66, rosaura = 80, jonas = 82, falsario = 70, traidor = 76, horror = 118,
		 }.get(JS.k(id))
		return { c = c, x = JS.num(c.get("ox")) - 24, y = JS.num(c.get("oy")) - (_t if _t else 110) }
	var n = MDataGente.NPC.get(JS.k(id))
	if not n != null or JS.eq(id, "sign"):
		return null
	var y = 104 if n.get("look").get("dog") else 80 if n.get("look").get("child") else 60
	return { c = Vecinos.sprite(id, 0, 1), x = 78, y = y }

static func sprite(id = null, f = null, dir = null):
	var k = MDataGente.NPC.get(JS.k(id)).get("look")
	return Sprites.dame(("n" + JS.s(id)) + JS.s(f), dir, func(g = null): return Gente.draw(g, k, f))

