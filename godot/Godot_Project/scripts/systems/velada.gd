class_name Velada
extends RefCounted
## LA VELADA. Lo que se hace junto al fuego además de dormir: preparar algo para la salida, escuchar la noche y pensar en lo que ya saben de ti.
## La preparación dura hasta el próximo descanso (S.prep). Nada de esto se compra: es tiempo, y tiempo hay.
# «Velada» en js/campaign/velada.js

static var PREPARA
static var usada = null
static var golpe = null
static var SABEN
static var ayer


static func _arranca():
	PREPARA = {
		tizne = [
			"Tiznarse la cara", "ojo",
			"Ceniza en la cara y trapos en las espuelas. Tienes que estar más cerca para que te vean, y tus caídas y golpes se oyen menos.",
		],
		cafe = ["Café de puchero", "petaca", "Negro y con posos. Sales con el Ojo Muerto lleno y aguantas el doble colgado de una pared."],
		cuero = ["Engrasar el cuero", "bota", "Las caídas largas no te clavan al suelo, y el primer golpe de cada sala duele la mitad."],
		balas = ["Marcar las balas", "cartucho", "Una cruz en la punta. El primer tiro que acierte en cada sala pega el doble."],
	 }
	SABEN = {
		dash = "Esquivas al primer parpadeo. Algunos ya esperan un poco más antes de soltar el golpe.", salto = "Saltas mucho. Te apuntan más arriba.",
		culata = "Vas a la culata. Guardan las distancias y barren el suelo.", quieto = "Te quedas plantado. Te lo tiran encima.",
		recarga = "Saben cuándo tienes el arma abierta. Es entonces cuando vienen.", lejos = "Peleas de lejos. Los que mandan acortan.",
		cerca = "Te pegas a ellos. Los que mandan cortan en corto.",
	 }


static func es(k = null):
	var _t = Juego.camp and not Trial.on != null
	var _t2 = Campana.S if _t else _t
	return Campana.S.get("prep") == k if JS.t(_t2) else _t2

static func elige(k = null):
	Campana.S.prep = k
	if k == "cafe":
		Ojo.v = max(JS.num(Ojo.v), Ojo.max_)
	Campana.pon("velada")
	Campana.save()
	Interfaz.say(JS.at(PREPARA.get(k), 0))
	if JS.eq(Menus.tab, "velada") and Juego.mode == "menu":
		Menus.render(true)

static func suma(e = null, o = null):
	if not Velada.es("balas") or o.get("melee") or o.get("blast") or JS.eq(usada, Campana.room) or JS.eq(e.kind, "dummy"):
		return 1
	Velada.usada = Campana.room
	VFX.word("La marcada", e.x, e.y - e.h - 8)
	return 2

static func hiere(n = null):
	if not Velada.es("cuero") or JS.eq(golpe, Campana.room):
		return n
	Velada.golpe = Campana.room
	return ceili(n / 2.0)

# Lo que se oye en la noche: una pared que aún respira, en una sala que ya pisaste
static func oye():
	var L = []
	for id in JS.claves(Campana.S.get("seen")):
		var r = MRooms.ROOMS.get(id)
		if not r != null or r.get("arena") or not r.get("ops"):
			continue
		var n = {}
		for o in Salas.parse(r.get("ops")):
			if JS.at(o, 0) == "K" and not Campana.has_((((("roto:" + id) + ":") + JS.s(JS.num(JS.at(o, 1)))) + "_") + JS.s(JS.num(JS.at(o, 2)))):
				JS.mete(n, JS.at(o, 1) + JS.at(o, 2), true)
		if n.size():
			L.append([r, n.size()])
	return L

static func view():
	var S = Campana.S
	var L = Velada.oye()
	var a = JS.at(L, (floori(JS.num(S.get("time")) / 60.0) + S.get("deaths", NAN)) % L.size()) if L.size() else null
	var know = SABEN.keys().filter(func(k = null): return (ayer if ayer != null else {}).get(k, NAN) > 1.2).slice(0, 2)
	var M = (S.get("mem") if S.get("mem") != null else {}).keys()
	var _f = func(_p = null):
		var k = JS.at(_p, 0)
		var _d = JS.at(_p, 1)
		var n = JS.at(_d, 0)
		var ic = JS.at(_d, 1)
		var txt = JS.at(_d, 2)
		var b = Kit.btn("main" if S.get("prep") == k else "side", n, func(_x = null): return Velada.elige(k), { icon = ic })
		b.title = txt
		b.dataset.id = k
		b.setAttribute("aria-pressed", S.get("prep") == k)
		return MUiKit.el("div", "vela", b, MUiKit.el("p", "", txt))
	return JS.llenos(([MUiKit.el("p", "ctx", "Elige una cosa. Dura hasta que vuelvas a sentarte junto a una vela."), JS.v(MUiKit.el, ["div", "acts velada"] + JS.entradas(PREPARA).map(_f)), MUiKit.el("h3", "", "Escuchar la noche"), MUiKit.el("p", "", "El viento entra por donde no debe en " + JS.s(Pueblo.name(JS.at(a, 0))) + ". Hay " + ("una pared floja" if JS.eq(JS.at(a, 1), 1) else JS.s(JS.at(a, 1)) + " paredes flojas") + " que nadie ha tirado." if a != null else "Nada que no hayas oído ya. Por donde has pasado, las paredes están enteras o están abiertas."), MUiKit.el("h3", "", "Lo que ya saben de ti")] + (know.map(func(k2 = null): return MUiKit.el("p", "", SABEN.get(k2))) if know.size() else [MUiKit.el("p", "", "De momento, que no te quedas en la tumba. Es bastante.")]) + [MUiKit.el("p", "", "Alguien se te escapó en " + JS.une_txt(M.map(func(z = null): return MCampaignCamp.ZONES.get(z) if MCampaignCamp.ZONES.get(z) else z), " y ") + ". Habrá corrido a contarlo.") if M.size() else null]))

