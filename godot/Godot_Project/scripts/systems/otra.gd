class_name Otra
extends RefCounted
## OTRA VUELTA. Al acabar la historia, Sexto puede volver a tumbarse en la sexta tumba y salir otra vez con las armas puestas.
## Los muertos han tenido tiempo de cambiar de sitio, los jefes pelean con su versión brava y hay quien jura que ya te conoce.
## LOS VOTOS son lo que se promete no hacer, y lo que se recibe a cambio. Solo existen aquí.
# «Otra» en js/campaign/otravida.js

# Quién ocupa ahora el sitio de quién
static var RELEVO
static var KEEP
static var bled
static var on:
	get:
		return _get_on()
static var n:
	get:
		return _get_n()
static var slots:
	get:
		return _get_slots()
static var sneak:
	get:
		return _get_sneak()
static var sense:
	get:
		return _get_sense()
static var speed:
	get:
		return _get_speed()
static var regen:
	get:
		return _get_regen()
static var souls:
	get:
		return _get_souls()


static func _arranca():
	RELEVO = {
		raider = "sereno", gunner = "damned", bandit = "pistolero", pistolero = "guarda", miner = "digger", digger = "stalker", damned = "stalker",
		stalker = "experiment", recaudador = "escribiente", escribiente = "recaudador", guarda = "hunter", hunter = "fogonero", sereno = "guarda",
		heavy = "fogonero", fogonero = "heavy", brute = "heavy", coyote = "buitre",
	 }
	KEEP = ["w_", "a_", "mana:", "vida:", "petaca:", "ojo:", "pieza:", "solera:", "cinta:", "panuelo", "rev:", "pro_", "guino:", "visto_", "eco_ya"]


static func _get_on():
	return not not (Juego.camp and Campana.S != null and Campana.S.get("vuelta", NAN) > 0)

static func _get_n():
	return Campana.S.get("vuelta") if on else 0

static func _get_slots():
	return min(6, 1 + n + floori(Rematch.list().size() / 4.0)) if on else 0

static func _get_sneak():
	return 3 if Otra.has_("luto") else 1.5

static func _get_sense():
	return 0.65 if Otra.has_("luto") else 1

static func _get_speed():
	return 1.25 if Otra.has_("jauria") else 1

static func _get_regen():
	return 0.5 if Otra.has_("espuela") else 1

static func _get_souls():
	return (2 if Otra.has_("pobreza") else 1) * (1.6 if Otra.has_("silencio") else 1)

static func has_(v = null):
	return on and JS.metodo(Campana.S.get("votos"), "includes", [v])

# --- Lo que pregunta el combate ---
static func dmg(e = null, n2 = null, o = null):
	if not on:
		return n2
	var k = 1
	if Otra.has_("seco"):
		k *= 1.35
	if Otra.has_("cristal"):
		k *= 1.5
	if Otra.has_("una") and not o.get("melee") and not o.get("blast"):
		k *= 1.7
	if Otra.has_("mecha") and o.get("blast"):
		k *= 2
	if Otra.has_("ciego") and o.get("headshot"):
		k *= 1.6
	if Otra.has_("sangre") and not e.dead and not JS.eq(e.kind, "dummy") and abs(e.x - Juego.player.x) < 64 and (o.get("melee") or not o.get("blast")):
		var t = Juego.time
		if t > (bled if bled else 0):
			Otra.bled = t + 0.12
			Juego.player.heal(30 if o.get("exec") else 5 if o.get("melee") else 2)
	return JS.num(n2) * k

static func ouch(n2 = null):
	return ceili(n2 * (1.18 + min(4, n) * 0.12)) if on else n2

static func gun(k = null):
	return not Otra.has_("una") or k == "revolver"

static func foul():
	Sonido.play("nope")
	Interfaz.say("Una sola palabra: solo el revólver")

static func pay(n2 = null):
	return floori(n2 * (0 if Otra.has_("pobreza") else 1) * (2 if Otra.has_("deuda") else 1) * (1.6 if Otra.has_("silencio") else 1) + 0.5)

static func died():
	if Otra.has_("deuda") and Campana.S.get("silver"):
		Interfaz.news("Pagaré a la muerte", "Se cobra " + JS.s(Campana.S.get("silver")) + " de plata", "Estaba firmado")
		Campana.S.silver = 0

static func kill(e = null):
	if not on or JS.eq(e.kind, "dummy"):
		return
	var p = Juego.player
	if e.trait_ and MCampaignOtravida.RASGOS.get(JS.k(e.trait_)).get("die") and not e.dropped:
		MCampaignOtravida.RASGOS.get(JS.k(e.trait_)).die.call(e)
	if Otra.has_("mecha") and e.trait_ != "mecha" and not MEnemies.KINDS.get(JS.k(e.kind)).get("boss"):
		MCampaignOtravida.RASGOS.mecha.die.call(e)
	if Otra.has_("espuela"):
		p.dashes = p.maxDash
	if Otra.has_("jauria"):
		Juego.styleV = min(460, Juego.styleV + 14)
		var g = p.gun
		var i = JS.busca_i(g.ch, func(c = null): return c == MRevolver.EMPTY or c == MRevolver.SPENT) if g.ch != null else -1
		if i >= 0:
			JS.put(g.ch, i, MRevolver.LIVE)

# Reparto de una sala: siempre el mismo dentro de la misma vuelta, para poder aprendérselo
static func foes(id = null, list = null):
	if not on or Trial.on != null:
		return list
	var r = MArtPixel.seeded(JS.reduce(JS.lista(id), func(a = null, c = null): return JS.i32(a * 31 + JS.metodo(c, "charCodeAt", [0])), 7) + n * 101)
	var _f = func(f = null):
		var a = r.call()
		var b = r.call()
		var c = r.call()
		if JS.at(f, 3) or JS.eq(JS.at(f, 0), "dummy") or MEnemies.KINDS.get(JS.k(JS.at(f, 0))).get("boss"):
			return f
		var q = f.duplicate()
		if a < 0.45 and RELEVO.get(JS.k(JS.at(f, 0))):
			JS.put(q, 0, RELEVO.get(JS.k(JS.at(f, 0))))
		if b < 0.42:
			JS.put(q, "trait", JS.at(MCampaignOtravida.RASGOS.keys(), int(c * 5)))
		return q
	return list.map(_f)

static func arm(e = null, f = null):
	if not on:
		return
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	var k = 1.3 + min(4, n - 1) * 0.3
	if f != null and JS.g(f, "trait"):
		e.trait_ = JS.g(f, "trait")
		k *= MCampaignOtravida.RASGOS.get(JS.k(JS.g(f, "trait"))).get("hp") if MCampaignOtravida.RASGOS.get(JS.k(JS.g(f, "trait"))).get("hp") else 1
	e.maxHp = floori(e.maxHp * k + 0.5)
	e.hp = e.maxHp
	if K.get("boss"):
		Bravo.make(e)

# --- Empezar ---
static func begin():
	var A = Campana.S
	var F = A.get("flags")
	var S = Campana.blank()
	for k in F:
		if F.get(k) and KEEP.any(func(p = null): return k.begins_with(p)):
			S.get("flags")[k] = F.get(k)
	for k2 in S.get("flags"):
		if k2.begins_with("visto_"):
			S.get("flags")[k2] = true
	JS.asigna(S, [{
		up = JS.metodo(A.get("up"), "slice", []), mods = A.get("mods").duplicate(), temple = A.get("temple", 0),
		silver = floori(A.get("silver", NAN) / 2.0 + 0.5), souls = A.get("souls"), easy = A.get("easy"), uid = A.get("uid"), gun = A.get("gun"), relics = 1,
		vuelta = A.get("vuelta", 0) + 1, votos = [], total = A.get("total", 0) + JS.num(A.get("time")),
	 }])
	S.get("flags").m_prologo = true
	var past = {}
	for k3 in F:
		if F.get(k3) and not JS.prueba(JS.re("^(roto|desc|c_|tienda|log|dialogo)", ""), k3):
			past[k3] = 1
	S.antes = { f = past, t = floori(JS.num(A.get("time")) + 0.5), d = A.get("deaths") }
	if F.get("seis_reliquia"):
		S.get("flags").seis_reliquia = true
	var slot = Campana.slot
	Menus.base = null
	Fogata.on = false
	Campana.dead = {}
	Campana.S = S
	Campana.slot = slot
	Campana.room = null
	Campana.timer = null
	Juego.player = Jugador.new(0, 0)
	Campana.gear(true)
	Juego.player.hp = Campana.maxHp
	S.flasks = Campana.maxFlasks
	if Missions.sync:
		Missions.sync()
	Juego.setMode("play")
	Campana.load("seis", { x = 31 * MWorld.T, y = 22 * MWorld.T })
	Campana.trans = { out = false, t = 1 }
	Logros.did("vuelta", S.get("vuelta"))
	var _f_t = func():
		if slots:
			Menus.open("votos")
	Campana.say("otravuelta", _f_t)

# --- Pantallas ---
static func view():
	var S = Campana.S
	var n2 = n + 1
	var _f = func():
		var b = [null]
		var _f_b = func(_x = null):
			if not b[0].dataset.get("sure"):
				b[0].dataset.sure = 1
				var _o = b[0].querySelector(".lbl")
				_o.textContent = "¿Seguro? Pulsa otra vez"
				Sonido.play("uiNo")
				return
			Sonido.play("bell")
			Otra.begin()
		b[0] = Kit.btn("main", "Tumbarse", _f_b, { icon = "soga", snd = "" })
		return b[0]
	return [
		MUiKit.el("div", "letter hand vow", Kit.stamp("Vuelta " + JS.s(n2 + 1) if n2 > 1 else "Otra vuelta", "rojo"), MUiKit.el("h3", "", "La sexta tumba sigue abierta"), MUiKit.el("p", "", "Puedes volver a tumbarte. La tierra te devolverá la misma noche, en el mismo sitio, como si no hubiera pasado nada. Tú sabrás que sí."), MUiKit.el("p", "", "Contigo suben tus armas y lo que llevan montado, lo que te enseñaron las almas, las mañas, las herraduras, las petacas y la mitad de la plata."), MUiKit.el("p", "", "Se quedan abajo el lazo, la máscara, las botas, los papeles y todo lo que hiciste por los demás. Habrá que volver a hacerlo."), MUiKit.el("p", "", "Los muertos se habrán cambiado de sitio y los que mandan pelearán sin guardarse nada. A cambio, podrás hacer votos."), MUiKit.el("p", "ref", "Esta partida se sustituye por la nueva. Lo que no hayas terminado, se queda sin terminar.")),
		_f.call(),
	]

static func vows():
	var S = Campana.S
	var left = slots - JS.len(S.get("votos"))
	var _f_put = func(v = null):
		var on2 = JS.metodo(S.get("votos"), "includes", [v[0]])
		var _f_b = func(_x = null):
			if on2:
				S.votos = JS.metodo(S.get("votos"), "filter", [func(k = null): return k != v[0]])
			else:
				JS.metodo(S.get("votos"), "push", [v[0]])
			Sonido.play("uiAtras" if on2 else "uiSello")
			Otra.settle()
			Campana.save()
			Menus.render(true)
		var b = Kit.btn("ware", v[1], _f_b, { sub = v[2], note = "Jurado" if on2 else "", icon = v[4], tone = v[5], snd = "", off = "No te caben más votos" if not on2 and left <= 0 else "" })
		b.append(MUiKit.el("small", "gain", v[3]))
		b.classList.add("item")
		if on2:
			b.classList.add("sworn")
		b.dataset.id = v[0]
		return b
	var put = _f_put
	return [
		MUiKit.el("p", "lead", "Lo que prometes no hacer, y lo que te dan a cambio. " + JS.s(JS.len(S.get("votos"))) + " de " + JS.s(slots) + ". Cada cuatro jefes cabe uno más, y se pueden cambiar en cualquier vela."),
		JS.v(MUiKit.el, ["div", "list vows"] + JS.mapea(MCampaignOtravida.VOTOS, put)),
	]

static func settle():
	var p = Juego.player
	Campana.gear()
	p.maxHp = Campana.maxHp
	p.hp = min(p.hp, p.maxHp)
	if p.hp < p.maxHp and Menus.base == "rest":
		p.hp = p.maxHp
	Campana.S.flasks = min(Campana.S.get("flasks", NAN), Campana.maxFlasks)
	if Menus.base == "rest":
		Campana.S.flasks = Campana.maxFlasks
	Ojo.v = min(JS.num(Ojo.v), Ojo.max_)
	if Otra.has_("una"):
		p.gun = p.guns.get("revolver")
	Otra.hush()

static func hush():
	if Otra.has_("silencio"):
		Dom.body.dataset.mudo = 1
	else:
		Dom.body.dataset.erase("mudo")

