class_name MCampaignCantina
extends RefCounted
## LA MESA DEL FONDO. Once maneras de perder plata en la cantina La Última. Todas se juegan con un botón o con pocos, igual con teclado, mando o dedo.
## Cada juego es un objeto: start(), acts() → botones, draw(g, t, dt) y, si se mueve solo, live. Al acabar llama a end(veces, texto): 0 pierde, 1 empata, 2 dobla…
# Procede de js/campaign/cantina.js

static var JUEGOS


static func _arranca():
	Mesa._arranca()
	Pix._arranca()
	JUEGOS = {
		veintiuna = {
			name = "Veintiuna", sub = "Cartas", who = "Silvestre, tahúr", icon = "papel",
			rules = [
				"Baraja de cuarenta. Las figuras valen diez y el as, uno u once. El que se pasa de veintiuna, paga.",
				"La casa pide hasta diecisiete. Veintiuna de mano se cobra a tres por dos.",
			],
			sum = _MCampaignCantina_JUEGOS_veintiuna_sum, start = _MCampaignCantina_JUEGOS_veintiuna_start, acts = _MCampaignCantina_JUEGOS_veintiuna_acts,
			stand = _MCampaignCantina_JUEGOS_veintiuna_stand, draw = _MCampaignCantina_JUEGOS_veintiuna_draw,
		 },
		dados = {
			name = "Póquer de dados", sub = "Dados", who = "Remedios", icon = "tambor",
			rules = [
				"Cinco dados y una segunda tirada: guarda los que te gusten y tira el resto. Luego tira ella.",
				"De menos a más: pareja, dobles parejas, trío, escalera, full, póquer y repóquer. Un repóquer se cobra a seis.",
			],
			RANK = ["nada", "pareja", "dobles parejas", "trío", "escalera", "full", "póquer", "repóquer"], hand = _MCampaignCantina_JUEGOS_dados_hand,
			start = _MCampaignCantina_JUEGOS_dados_start, cls = "five", acts = _MCampaignCantina_JUEGOS_dados_acts, tap = _MCampaignCantina_JUEGOS_dados_tap,
			draw = _MCampaignCantina_JUEGOS_dados_draw,
		 },
		mentiroso = {
			name = "El mentiroso", sub = "Dados y cara dura", who = "Silvestre, tahúr", icon = "calavera",
			rules = [
				"Cinco dados cada uno, tapados. Por turnos se dice cuántos hay de una cara entre los diez: siempre más que el otro. Los unos valen por cualquiera.",
				"Si no te lo crees, levanta el cubilete. Quien haya mentido, paga. Si era verdad, pagas tú.",
			],
			cls = "six", start = _MCampaignCantina_JUEGOS_mentiroso_start,
			cnt = func(d = null, f = null): return d.filter(func(n = null): return n == f or n == 1).size(), more = _MCampaignCantina_JUEGOS_mentiroso_more,
			txt = func(n = null, f = null): return JS.s(n) + " " + ("dado" if n == 1 else "dados") + " de " + JS.s(f),
			acts = _MCampaignCantina_JUEGOS_mentiroso_acts, mine = _MCampaignCantina_JUEGOS_mentiroso_mine, odds = _MCampaignCantina_JUEGOS_mentiroso_odds,
			call = _MCampaignCantina_JUEGOS_mentiroso_call, draw = _MCampaignCantina_JUEGOS_mentiroso_draw,
		 },
		trilero = {
			"name": "La bolita", "sub": "Tres cáscaras", "who": "Un señor que ya se iba", "icon": "ojo",
			"rules": ["Tres cáscaras de nuez y una bala debajo de una. No le quites el ojo.", "Si aciertas puedes cobrar o seguir: cada ronda paga más y va más deprisa."],
			"live": true, "start": _MCampaignCantina_JUEGOS_trilero_start, "round": _MCampaignCantina_JUEGOS_trilero_round_,
			"step": _MCampaignCantina_JUEGOS_trilero_step, "acts": _MCampaignCantina_JUEGOS_trilero_acts,
			"next": func(): return JS.at([1.8, 2.6, 3.8, 5.5, 8, 12], min(5, MCampaignCantina.JUEGOS.trilero.get("n", NAN))),
			"pick": _MCampaignCantina_JUEGOS_trilero_pick, "tap": _MCampaignCantina_JUEGOS_trilero_tap, "draw": _MCampaignCantina_JUEGOS_trilero_draw,
		},
		botellas = {
			name = "Tiro a las botellas", sub = "Puntería", who = "El patio de atrás", icon = "bala",
			rules = [
				"Seis balas y ocho botellas en la tapia. La mira va y viene sola: tú decides cuándo.",
				"Cuatro botellas devuelven lo apostado, cinco lo doblan y seis lo cuadruplican.",
			],
			live = true, start = _MCampaignCantina_JUEGOS_botellas_start, mx = func(): return 150 + sin(MCampaignCantina.JUEGOS.botellas.get("u", NAN)) * 128,
			my = func(): return 74 + sin(MCampaignCantina.JUEGOS.botellas.get("u", NAN) * 2.7) * 15, step = _MCampaignCantina_JUEGOS_botellas_step,
			acts = _MCampaignCantina_JUEGOS_botellas_acts, tap = _MCampaignCantina_JUEGOS_botellas_tap, fire = _MCampaignCantina_JUEGOS_botellas_fire,
			draw = _MCampaignCantina_JUEGOS_botellas_draw,
		 },
		pulso = {
			name = "El pulso", sub = "Fuerza y oído", who = "Un minero sin prisa", icon = "mano",
			rules = [
				"Aprieta cuando la aguja cruce la franja clara: ése es el momento en que respira.",
				"A destiempo te gana él. Cuanto más cerca de tumbarlo, más estrecha la franja.",
			],
			live = true, start = _MCampaignCantina_JUEGOS_pulso_start, ancho = func(): return 0.13 - max(0, MCampaignCantina.JUEGOS.pulso.get("v", NAN)) * 0.075,
			pos = func(): return abs(JS.mod(MCampaignCantina.JUEGOS.pulso.get("u", NAN), 2) - 1), step = _MCampaignCantina_JUEGOS_pulso_step,
			tap = _MCampaignCantina_JUEGOS_pulso_tap, push = _MCampaignCantina_JUEGOS_pulso_push,
			acts = func(M = null): return [["Apretar", func(): return MCampaignCantina.JUEGOS.pulso.push.call(M), { icon = "mano", kind = "main" }]],
			draw = _MCampaignCantina_JUEGOS_pulso_draw,
		 },
		pianola = {
			name = "El piano de oído", sub = "Memoria", who = "El pianista", icon = "sonido",
			rules = [
				"Él toca y tú repites. Cada vez añade una nota.", "Con seis notas recuperas lo tuyo; con ocho lo doblas; con once, el pianista se quita el sombrero.",
			],
			live = true, cls = "four", KEY = [262, 330, 392, 494], NAME = ["Grave", "Media", "Alta", "Aguda"], start = _MCampaignCantina_JUEGOS_pianola_start,
			add = _MCampaignCantina_JUEGOS_pianola_add, hit = _MCampaignCantina_JUEGOS_pianola_hit, step = _MCampaignCantina_JUEGOS_pianola_step,
			press = _MCampaignCantina_JUEGOS_pianola_press, acts = _MCampaignCantina_JUEGOS_pianola_acts, tap = _MCampaignCantina_JUEGOS_pianola_tap,
			draw = _MCampaignCantina_JUEGOS_pianola_draw,
		 },
		escarabajos = {
			name = "Carrera de escarabajos", sub = "Apuesta y sopla", who = "Pascual, minero", icon = "estrella",
			rules = [
				"Cuatro escarabajos y una tabla. Los lentos pagan más, por algo será.",
				"Una vez por carrera puedes soplar. Al tuyo le da un empujón. O le da la vuelta.",
			],
			live = true, NAMES = ["Coronel", "La Viuda", "Medio Real", "Difunto"], cls = "four", start = _MCampaignCantina_JUEGOS_escarabajos_start,
			acts = _MCampaignCantina_JUEGOS_escarabajos_acts, step = _MCampaignCantina_JUEGOS_escarabajos_step, draw = _MCampaignCantina_JUEGOS_escarabajos_draw,
		 },
		ahorcado = {
			name = "El ahorcado", sub = "Letras", who = "El verdugo jubilado", icon = "soga",
			rules = ["Una palabra del valle y seis fallos. Él lleva la cuenta en la pared, por costumbre.", "Si la sacas sin fallar ninguna, paga triple."],
			cls = "letters",
			WORDS = [
				"SEPULTURERO", "HERRADURA", "CANTINA", "CAMPANARIO", "SILBATO", "PETACA", "VETA", "EXPEDIENTE", "FAROL", "MEDINA", "CARRETA", "ALGUACIL", "DINAMITA",
				"REVOLVER", "ESCOPETA", "CEMENTERIO", "TAHUR", "GOTERA", "ESPUELA", "CATACUMBA", "FUNDICION", "DESAGUE", "MAQUINISTA", "FALSARIO", "PACTO",
				"BUHONERA", "RELOJERO", "VIGILIA", "CAÑON", "COYOTE", "NOTARIO", "PISTOLERO", "BERMEJO", "CANARIO", "PATIBULO", "LAPIDA",
			],
			start = _MCampaignCantina_JUEGOS_ahorcado_start, acts = _MCampaignCantina_JUEGOS_ahorcado_acts, draw = _MCampaignCantina_JUEGOS_ahorcado_draw,
		 },
		navaja = {
			name = "La navaja", sub = "Pulso firme", who = "Micaela, a ratos", icon = "cartucho",
			rules = [
				"La mano en la mesa y la navaja entre los dedos, de ida y vuelta. Clava cuando esté en un hueco.",
				"Cada seis huecos sube lo que cobras, y la velocidad. Puedes dejarlo cuando quieras. Conservar los dedos es aparte.",
			],
			live = true, F = [92, 122, 150, 178, 208], G = [107, 136, 164, 193], start = _MCampaignCantina_JUEGOS_navaja_start,
			hoja = _MCampaignCantina_JUEGOS_navaja_hoja,
			paga = func(): return JS.at([0, 1.3, 2, 3, 4.5, 7, 10], min(6, floori(MCampaignCantina.JUEGOS.navaja.get("n", NAN) / 6.0))),
			step = _MCampaignCantina_JUEGOS_navaja_step, tap = _MCampaignCantina_JUEGOS_navaja_tap, stab = _MCampaignCantina_JUEGOS_navaja_stab,
			acts = _MCampaignCantina_JUEGOS_navaja_acts, draw = _MCampaignCantina_JUEGOS_navaja_draw,
		 },
		escalera = {
			name = "Más o menos", sub = "Cartas y valor", who = "Doña Virtudes", icon = "viaje",
			rules = [
				"Sale una carta. La siguiente, ¿es más alta o más baja? Si son iguales, sigue como si nada.",
				"Cada acierto sube el premio según lo difícil que fuera. Cobra cuando te tiemble la mano.",
			],
			start = _MCampaignCantina_JUEGOS_escalera_start, odds = _MCampaignCantina_JUEGOS_escalera_odds, go = _MCampaignCantina_JUEGOS_escalera_go,
			acts = _MCampaignCantina_JUEGOS_escalera_acts, draw = _MCampaignCantina_JUEGOS_escalera_draw,
		 },
	 }
	if not MDataHistoria.EXTRAS.get("cantina") != null:
		MDataHistoria.EXTRAS.cantina = []
	MDataHistoria.EXTRAS.get("cantina").append({ cond = "m_prologo", obj = "juegos mesa 14 15" })


static func _MCampaignCantina_JUEGOS_veintiuna_sum(h = null):
	var s = 0
	var a = 0
	for c in h:
		s += 10 if c.get("n", NAN) > 7 else c.get("n")
		if c.get("n") == 1:
			a += 1
	return s + 10 if a and s + 10 <= 21 else s

static func _MCampaignCantina_JUEGOS_veintiuna_start(M = null):
	MCampaignCantina.JUEGOS.veintiuna.d = M.deck()
	MCampaignCantina.JUEGOS.veintiuna.me = [MCampaignCantina.JUEGOS.veintiuna.get("d").pop_back(), MCampaignCantina.JUEGOS.veintiuna.get("d").pop_back()]
	MCampaignCantina.JUEGOS.veintiuna.it = [MCampaignCantina.JUEGOS.veintiuna.get("d").pop_back(), MCampaignCantina.JUEGOS.veintiuna.get("d").pop_back()]
	MCampaignCantina.JUEGOS.veintiuna.hide = true
	M.msg = "Tienes " + JS.s(MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("me"))) + "."
	if MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("me")) == 21:
		var _f = func():
			if not JS.eq(M.g, MCampaignCantina.JUEGOS.veintiuna):
				return
			MCampaignCantina.JUEGOS.veintiuna.hide = false
			M.end(1 if MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("it")) == 21 else 2.5, "Veintiuna de mano.")
		JS.setTimeout(_f, 60)

static func _MCampaignCantina_JUEGOS_veintiuna_acts(M = null):
	var _f = func():
		Sonido.play("papel")
		MCampaignCantina.JUEGOS.veintiuna.get("me").append(MCampaignCantina.JUEGOS.veintiuna.get("d").pop_back())
		var s = MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("me"))
		if s > 21:
			MCampaignCantina.JUEGOS.veintiuna.hide = false
			M.end(0, JS.s(s) + ". Te has pasado.")
		else:
			if s == 21:
				MCampaignCantina.JUEGOS.veintiuna.stand.call(M)
			else:
				M.pon("Tienes " + JS.s(s) + ".")
	var _f_icon = func():
		Campana.S.silver = Campana.S.get("silver") - M.bet
		M.bet *= 2
		M.keep = M.bet
		MCampaignCantina.JUEGOS.veintiuna.get("me").append(MCampaignCantina.JUEGOS.veintiuna.get("d").pop_back())
		if MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("me")) > 21:
			MCampaignCantina.JUEGOS.veintiuna.hide = false
			M.end(0, JS.s(MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("me"))) + ". Te has pasado, y doblado.")
		else:
			MCampaignCantina.JUEGOS.veintiuna.stand.call(M)
	return [
		["Carta", _f, { icon = "papel", kind = "main" }], ["Plantarse", func(): return MCampaignCantina.JUEGOS.veintiuna.stand.call(M), { icon = "mano" }],
		[
			"Doblar", _f_icon,
			{
				icon = "moneda",
				off = "Solo de salida" if MCampaignCantina.JUEGOS.veintiuna.get("me").size() > 2 else "No te llega para doblar" if Campana.S.get("silver", NAN) < M.bet else "",
			 },
		],
	]

static func _MCampaignCantina_JUEGOS_veintiuna_stand(M = null):
	MCampaignCantina.JUEGOS.veintiuna.hide = false
	while MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("it")) < 17:
		MCampaignCantina.JUEGOS.veintiuna.get("it").append(MCampaignCantina.JUEGOS.veintiuna.get("d").pop_back())
	var a = MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("me"))
	var b = MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("it"))
	M.end(2 if b > 21 or a > b else 1 if a == b else 0, "La casa se pasa con " + JS.s(b) + "." if b > 21 else "Tú, " + JS.s(a) + ". La casa, " + JS.s(b) + ".")

static func _MCampaignCantina_JUEGOS_veintiuna_draw(g = null, _x = null, _x2 = null):
	var _l = MCampaignCantina.JUEGOS.veintiuna.get("it")
	for i in _l.size():
		var c = _l[i]
		Mesa.card(g, 110 + i * 30, 16, c, i if MCampaignCantina.JUEGOS.veintiuna.get("hide") else MCampaignCantina.JUEGOS.veintiuna.get("hide"))
	var _l2 = MCampaignCantina.JUEGOS.veintiuna.get("me")
	for i2 in _l2.size():
		var c2 = _l2[i2]
		Mesa.card(g, 110 + i2 * 30, 92, c2)
	Pix.text(g, "CASA", 70, 32, MArtPalette.PAL.bone[2])
	Pix.text(g, "SEXTO", 70, 108, MArtPalette.PAL.bone[2])
	Pix.text(g, MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("me")), 70, 118, MArtPalette.PAL.ember[3], 2)
	Pix.text(g, "?" if MCampaignCantina.JUEGOS.veintiuna.get("hide") else MCampaignCantina.JUEGOS.veintiuna.sum.call(MCampaignCantina.JUEGOS.veintiuna.get("it")), 70, 42, MArtPalette.PAL.ember[3], 2)

static func _MCampaignCantina_JUEGOS_dados_hand(d = null):
	var c = [0, 0, 0, 0, 0, 0, 0]
	for n in d:
		JS.put(c, n, JS.at(c, n) + 1)
	var o = JS.ordena([6, 5, 4, 3, 2, 1].filter(func(n2 = null): return JS.at(c, n2)), func(a = null, b = null): return JS.at(c, b) - JS.at(c, a) if JS.at(c, b) - JS.at(c, a) else b - a)
	var m = JS.at(c, JS.at(o, 0))
	var n3 = JS.at(c, JS.at(o, 1)) if JS.at(o, 1) else 0
	var st = o.size() == 5 and JS.max_de(o.duplicate()) - JS.min_de(o.duplicate()) == 4
	var r = 7 if m == 5 else 6 if m == 4 else 5 if m == 3 and n3 == 2 else 4 if st else 3 if m == 3 else 2 if m == 2 and n3 == 2 else 1 if m == 2 else 0
	return { r = r, v = r * 100000 + JS.reduce(o, func(a2 = null, k = null, i = null): return a2 + k * pow(7, 4 - i), 0) }

static func _MCampaignCantina_JUEGOS_dados_start(M = null):
	MCampaignCantina.JUEGOS.dados.d = JS.hazte(5, M.roll)
	MCampaignCantina.JUEGOS.dados.k = [0, 0, 0, 0, 0]
	MCampaignCantina.JUEGOS.dados.h = null
	M.msg = "Elige los que te quedas."
	Sonido.play("casing")

static func _MCampaignCantina_JUEGOS_dados_acts(M = null):
	var _f2 = func(n = null, i = null):
		var _f = func():
			JS.put(MCampaignCantina.JUEGOS.dados.get("k"), i, JS.at(MCampaignCantina.JUEGOS.dados.get("k"), i) ^ 1)
			Sonido.play("uiMueve")
			M.fill()
		return [
			("Guardado" if JS.at(MCampaignCantina.JUEGOS.dados.get("k"), i) else "Dado") + ": " + JS.s(n), _f,
			{ id = "d" + JS.s(i), on = JS.at(MCampaignCantina.JUEGOS.dados.get("k"), i) },
		]
	var _f_on = func():
		MCampaignCantina.JUEGOS.dados.d = JS.mapea(MCampaignCantina.JUEGOS.dados.get("d"), func(n2 = null, i2 = null): return n2 if JS.at(MCampaignCantina.JUEGOS.dados.get("k"), i2) else M.roll())
		MCampaignCantina.JUEGOS.dados.k = [1, 1, 1, 1, 1]
		var h = JS.hazte(5, M.roll)
		var c = [0, 0, 0, 0, 0, 0, 0]
		for n3 in h:
			JS.put(c, n3, JS.at(c, n3) + 1)
		var best = c.find(JS.max_de(c.duplicate()))
		if MCampaignCantina.JUEGOS.dados.hand.call(h).get("r", NAN) < 4:
			h = h.map(func(n4 = null): return n4 if JS.at(c, n4) >= 2 and (n4 == best or JS.at(c, n4) == JS.at(c, best)) else M.roll())
		MCampaignCantina.JUEGOS.dados.h = h
		Sonido.play("casing")
		var a = MCampaignCantina.JUEGOS.dados.hand.call(MCampaignCantina.JUEGOS.dados.get("d"))
		var b = MCampaignCantina.JUEGOS.dados.hand.call(h)
		M.end((6 if a.get("r") == 7 else 2) if a.get("v", NAN) > b.get("v", NAN) else 1 if a.get("v") == b.get("v") else 0, "Tú, " + JS.at(MCampaignCantina.JUEGOS.dados.get("RANK"), a.get("r")) + ". Remedios, " + JS.at(MCampaignCantina.JUEGOS.dados.get("RANK"), b.get("r")) + ".")
		if a.get("r") == 7:
			Logros.did("repoquer")
	return JS.mapea(MCampaignCantina.JUEGOS.dados.get("d"), _f2) + [["Tirar", _f_on, { icon = "mano", kind = "main" }]]

static func _MCampaignCantina_JUEGOS_dados_tap(x = null, y = null, M = null):
	var i = floori((x - 70) / 34.0)
	if i >= 0 and i < 5 and y > 84 and y < 126:
		JS.put(MCampaignCantina.JUEGOS.dados.get("k"), i, JS.at(MCampaignCantina.JUEGOS.dados.get("k"), i) ^ 1)
		Sonido.play("uiMueve")
		M.fill()

static func _MCampaignCantina_JUEGOS_dados_draw(g = null, _x = null, _x2 = null):
	var _l = MCampaignCantina.JUEGOS.dados.get("d")
	for i in _l.size():
		var n = _l[i]
		Mesa.die(g, 72 + i * 34, 96 - (6 if JS.at(MCampaignCantina.JUEGOS.dados.get("k"), i) else 0), n, JS.at(MCampaignCantina.JUEGOS.dados.get("k"), i))
	for i2 in 5:
		Mesa.die(g, 72 + i2 * 34, 26, JS.at(MCampaignCantina.JUEGOS.dados.get("h"), i2) if MCampaignCantina.JUEGOS.dados.get("h") != null else 0, false, null if MCampaignCantina.JUEGOS.dados.get("h") != null else "#7d6a4c")
	Pix.text(g, "REMEDIOS", 20, 34, MArtPalette.PAL.bone[2])
	Pix.text(g, "SEXTO", 20, 104, MArtPalette.PAL.bone[2])

static func _MCampaignCantina_JUEGOS_mentiroso_start(M = null):
	MCampaignCantina.JUEGOS.mentiroso.a = JS.ordena(JS.hazte(5, M.roll))
	MCampaignCantina.JUEGOS.mentiroso.b = JS.ordena(JS.hazte(5, M.roll))
	MCampaignCantina.JUEGOS.mentiroso.bid = null
	MCampaignCantina.JUEGOS.mentiroso.n = 2
	MCampaignCantina.JUEGOS.mentiroso.f = 3
	MCampaignCantina.JUEGOS.mentiroso.up = false
	M.msg = "Empiezas tú. Di algo creíble."

static func _MCampaignCantina_JUEGOS_mentiroso_more(n = null, f = null):
	return not MCampaignCantina.JUEGOS.mentiroso.get("bid") != null or n > MCampaignCantina.JUEGOS.mentiroso.get("bid").get("n", NAN) or n == MCampaignCantina.JUEGOS.mentiroso.get("bid").get("n") and f > MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f", NAN)

static func _MCampaignCantina_JUEGOS_mentiroso_acts(M = null):
	var ok = MCampaignCantina.JUEGOS.mentiroso.more.call(MCampaignCantina.JUEGOS.mentiroso.get("n"), MCampaignCantina.JUEGOS.mentiroso.get("f"))
	var _f = func():
		MCampaignCantina.JUEGOS.mentiroso.n = max(1, MCampaignCantina.JUEGOS.mentiroso.get("n", NAN) - 1)
		M.fill()
	var _f_id = func():
		MCampaignCantina.JUEGOS.mentiroso.n = MCampaignCantina.JUEGOS.mentiroso.get("n", NAN) % 10 + 1
		M.fill()
	var _f_id2 = func():
		MCampaignCantina.JUEGOS.mentiroso.n = min(10, MCampaignCantina.JUEGOS.mentiroso.get("n", NAN) + 1)
		M.fill()
	var _f_id3 = func():
		MCampaignCantina.JUEGOS.mentiroso.f = 2 if MCampaignCantina.JUEGOS.mentiroso.get("f") == 6 else MCampaignCantina.JUEGOS.mentiroso.get("f", NAN) + 1
		M.fill()
	return [
		["Menos", _f, { id = "n-" }],
		[JS.s(MCampaignCantina.JUEGOS.mentiroso.get("n")) + (" dado" if MCampaignCantina.JUEGOS.mentiroso.get("n") == 1 else " dados"), _f_id, { id = "n" }],
		["Más", _f_id2, { id = "n+" }], ["de " + JS.s(MCampaignCantina.JUEGOS.mentiroso.get("f")), _f_id3, { id = "f", icon = "tambor" }],
		[
			"Decirlo", func(): return MCampaignCantina.JUEGOS.mentiroso.mine.call(M),
			{ icon = "hablar", kind = "main", id = "go", off = "" if ok else "Tienes que subir lo que ha dicho" },
		],
		[
			"Mentira", func(): return MCampaignCantina.JUEGOS.mentiroso.call.call(M, true),
			{ icon = "ojo", id = "no", off = "" if MCampaignCantina.JUEGOS.mentiroso.get("bid") != null else "Todavía no ha dicho nada" },
		],
	]

static func _MCampaignCantina_JUEGOS_mentiroso_mine(M = null):
	MCampaignCantina.JUEGOS.mentiroso.bid = { n = MCampaignCantina.JUEGOS.mentiroso.get("n"), f = MCampaignCantina.JUEGOS.mentiroso.get("f"), me = true }
	var need = MCampaignCantina.JUEGOS.mentiroso.get("n", NAN) - MCampaignCantina.JUEGOS.mentiroso.cnt.call(MCampaignCantina.JUEGOS.mentiroso.get("b"), MCampaignCantina.JUEGOS.mentiroso.get("f"))
	var p = MCampaignCantina.JUEGOS.mentiroso.odds.call(need)
	if need > 0 and p < 0.34 + JS.azar() * 0.16:
		return MCampaignCantina.JUEGOS.mentiroso.call.call(M, false)
	var best = null
	for f in range(2, 7):
		var n = MCampaignCantina.JUEGOS.mentiroso.get("bid").get("n")
		while n <= min(10, MCampaignCantina.JUEGOS.mentiroso.get("bid").get("n", NAN) + 1):
			if MCampaignCantina.JUEGOS.mentiroso.more.call(n, f):
				var q = MCampaignCantina.JUEGOS.mentiroso.odds.call(n - MCampaignCantina.JUEGOS.mentiroso.cnt.call(MCampaignCantina.JUEGOS.mentiroso.get("b"), f)) + JS.azar() * 0.18
				if not best != null or q > best.get("q", NAN):
					best = { n = n, f = f, q = q }
			n += 1
	if not best != null or best.get("q", NAN) < 0.3:
		return MCampaignCantina.JUEGOS.mentiroso.call.call(M, false)
	MCampaignCantina.JUEGOS.mentiroso.bid = { n = best.get("n"), f = best.get("f") }
	MCampaignCantina.JUEGOS.mentiroso.n = best.get("n") if best.get("f", NAN) < 6 else min(10, best.get("n", NAN) + 1)
	MCampaignCantina.JUEGOS.mentiroso.f = best.get("f", NAN) + 1 if best.get("f", NAN) < 6 else 2
	Sonido.play("casing")
	M.pon("Silvestre: «" + MCampaignCantina.JUEGOS.mentiroso.txt.call(best.get("n"), best.get("f")) + "».")

static func _MCampaignCantina_JUEGOS_mentiroso_odds(k = null):
	if k <= 0:
		return 1
	if k > 5:
		return 0
	var s = 0
	var C = [1, 5, 10, 10, 5, 1]
	for i in range(k, 6):
		s += JS.at(C, i) * pow(1 / 3.0, i) * pow(2 / 3.0, 5 - i)
	return s

static func _MCampaignCantina_JUEGOS_mentiroso_call(M = null, me = null):
	MCampaignCantina.JUEGOS.mentiroso.up = true
	var n = MCampaignCantina.JUEGOS.mentiroso.cnt.call(MCampaignCantina.JUEGOS.mentiroso.get("a"), MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f")) + MCampaignCantina.JUEGOS.mentiroso.cnt.call(MCampaignCantina.JUEGOS.mentiroso.get("b"), MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f"))
	var real = n >= MCampaignCantina.JUEGOS.mentiroso.get("bid").get("n", NAN)
	var win = not real if me else real
	M.end(2 if win else 0, ("Levantas. " if me else "Silvestre levanta. ") + ("Había " + JS.s(n) + " de " + JS.s(MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f")) + ", y se dijeron " + JS.s(MCampaignCantina.JUEGOS.mentiroso.get("bid").get("n")) + "."))
	if win and not me and MCampaignCantina.JUEGOS.mentiroso.cnt.call(MCampaignCantina.JUEGOS.mentiroso.get("a"), MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f")) == 0:
		Logros.did("farol")

static func _MCampaignCantina_JUEGOS_mentiroso_draw(g = null, _x = null, _x2 = null):
	var _l = MCampaignCantina.JUEGOS.mentiroso.get("a")
	for i in _l.size():
		var n = _l[i]
		Mesa.die(g, 72 + i * 34, 100, n, MCampaignCantina.JUEGOS.mentiroso.get("up") and (n == MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f") or n == 1))
	if MCampaignCantina.JUEGOS.mentiroso.get("up"):
		var _l2 = MCampaignCantina.JUEGOS.mentiroso.get("b")
		for i2 in _l2.size():
			var n2 = _l2[i2]
			Mesa.die(g, 72 + i2 * 34, 24, n2, n2 == MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f") or n2 == 1)
	else:
		MArtPixel.P(g, MArtPalette.PAL.ink, [118, 52, 124, 14, 178, 14, 184, 52])
		MArtPixel.P(g, MArtPalette.PAL.wood[2], [121, 50, 126, 16, 176, 16, 181, 50])
		MArtPixel.R(g, 122, 24, 58, 3, MArtPalette.PAL.wood[4])
	if MCampaignCantina.JUEGOS.mentiroso.get("bid") != null:
		Pix.mid(g, JS.s(MCampaignCantina.JUEGOS.mentiroso.get("bid").get("n")) + " × " + JS.s(MCampaignCantina.JUEGOS.mentiroso.get("bid").get("f")), 150, 68, MArtPalette.PAL.ember[4], 3)
		Pix.mid(g, "DICES TU" if MCampaignCantina.JUEGOS.mentiroso.get("bid").get("me") else "DICE EL", 150, 88, MArtPalette.PAL.bone[2])

static func _MCampaignCantina_JUEGOS_trilero_start(M = null):
	MCampaignCantina.JUEGOS.trilero.n = 0
	MCampaignCantina.JUEGOS.trilero.mul = 1
	MCampaignCantina.JUEGOS.trilero["round"].call(M)

static func _MCampaignCantina_JUEGOS_trilero_round_(M = null):
	MCampaignCantina.JUEGOS.trilero.o = [0, 1, 2]
	MCampaignCantina.JUEGOS.trilero.p = [0, 1, 2]
	MCampaignCantina.JUEGOS.trilero.ball = int(JS.azar() * 3)
	MCampaignCantina.JUEGOS.trilero.st = "show"
	MCampaignCantina.JUEGOS.trilero.t = 0
	MCampaignCantina.JUEGOS.trilero.left = 5 + MCampaignCantina.JUEGOS.trilero.get("n", NAN) * 2
	MCampaignCantina.JUEGOS.trilero.sp = max(0.11, 0.42 - MCampaignCantina.JUEGOS.trilero.get("n", NAN) * 0.055)
	MCampaignCantina.JUEGOS.trilero.sw = null
	M.msg = "Está ahí. Míralo bien."
	M.fill()

static func _MCampaignCantina_JUEGOS_trilero_step(dt = null, M = null):
	MCampaignCantina.JUEGOS.trilero.t = MCampaignCantina.JUEGOS.trilero.get("t") + dt
	if MCampaignCantina.JUEGOS.trilero.get("st") == "show" and MCampaignCantina.JUEGOS.trilero.get("t", NAN) > 1.1:
		MCampaignCantina.JUEGOS.trilero.st = "mix"
		MCampaignCantina.JUEGOS.trilero.t = 0
		M.pon("No parpadees.")
	if MCampaignCantina.JUEGOS.trilero.get("st") == "mix":
		if not MCampaignCantina.JUEGOS.trilero.get("sw") != null:
			var _t = MCampaignCantina.JUEGOS.trilero.get("left", NAN)
			MCampaignCantina.JUEGOS.trilero.left = MCampaignCantina.JUEGOS.trilero.get("left") - 1
			if _t <= 0:
				MCampaignCantina.JUEGOS.trilero.st = "ask"
				M.pon("¿Dónde está?")
				var _t2 = M.box.querySelector("button")
				if _t2 != null:
					_t2.focus({ preventScroll = true })
				return
			var a = int(JS.azar() * 3)
			var b = (a + 1 + int(JS.azar() * 2)) % 3
			MCampaignCantina.JUEGOS.trilero.sw = { a = a, b = b, t = 0, pa = JS.at(MCampaignCantina.JUEGOS.trilero.get("p"), a), pb = JS.at(MCampaignCantina.JUEGOS.trilero.get("p"), b) }
			Sonido.play("uiMueve")
		var w = MCampaignCantina.JUEGOS.trilero.get("sw")
		w.t = w.get("t") + dt / MCampaignCantina.JUEGOS.trilero.get("sp", NAN)
		var u = min(1, w.get("t", NAN))
		var e = u * u * (3 - 2 * u)
		JS.put(MCampaignCantina.JUEGOS.trilero.get("p"), w.get("a"), w.get("pa", NAN) + (w.get("pb", NAN) - w.get("pa", NAN)) * e)
		JS.put(MCampaignCantina.JUEGOS.trilero.get("p"), w.get("b"), w.get("pb", NAN) + (w.get("pa", NAN) - w.get("pb", NAN)) * e)
		if u >= 1:
			MCampaignCantina.JUEGOS.trilero.sw = null

static func _MCampaignCantina_JUEGOS_trilero_acts(M = null):
	if MCampaignCantina.JUEGOS.trilero.get("st") == "won":
		return [
			[
				"Seguir: paga " + JS.s(MCampaignCantina.JUEGOS.trilero.next.call()) + " a 1", func(): MCampaignCantina.JUEGOS.trilero["round"].call(M),
				{ icon = "ojo", kind = "main" },
			],
			["Cobrar", func(): return M.end(MCampaignCantina.JUEGOS.trilero.get("mul"), "Te levantas a tiempo."), { icon = "moneda" }],
		]
	return JS.mapea(["La izquierda", "La del medio", "La derecha"], func(t = null, i = null): return [t, func(): return JS.v(MCampaignCantina.JUEGOS.trilero.pick, [i, M]), { dis = MCampaignCantina.JUEGOS.trilero.get("st") != "ask", icon = "mano" }])

static func _MCampaignCantina_JUEGOS_trilero_pick(i = null, M = null):
	if MCampaignCantina.JUEGOS.trilero.get("st") != "ask":
		return
	var c = JS.busca_i(MCampaignCantina.JUEGOS.trilero.get("p"), func(q = null): return floori(q + 0.5) == i)
	MCampaignCantina.JUEGOS.trilero.up = c
	if c == MCampaignCantina.JUEGOS.trilero.get("ball"):
		MCampaignCantina.JUEGOS.trilero.mul = MCampaignCantina.JUEGOS.trilero.next.call()
		MCampaignCantina.JUEGOS.trilero.n = MCampaignCantina.JUEGOS.trilero.get("n") + 1
		MCampaignCantina.JUEGOS.trilero.st = "won"
		Sonido.play("learn")
		if MCampaignCantina.JUEGOS.trilero.get("n", NAN) >= 6:
			return M.end(MCampaignCantina.JUEGOS.trilero.get("mul"), "Se levanta, te mira y se va sin decir adiós.")
		M.pon("Ahí estaba. Él sonríe un poco menos.")
		var _t = M.box.querySelector("button")
		if _t != null:
			_t.focus({ preventScroll = true })
	else:
		MCampaignCantina.JUEGOS.trilero.st = "lost"
		M.end(0, "Nada. La bala estaba en otra, o en su manga.")

static func _MCampaignCantina_JUEGOS_trilero_tap(x = null, y = null, M = null):
	JS.v(MCampaignCantina.JUEGOS.trilero.pick, [MWorld.clamp(floori((x - 45) / 70.0), 0, 2), M])

static func _lift(i = null):
	return max(0, sin(min(1, MCampaignCantina.JUEGOS.trilero.get("t", NAN) / 0.9) * PI)) * 22 * int(i == MCampaignCantina.JUEGOS.trilero.get("ball")) if MCampaignCantina.JUEGOS.trilero.get("st") == "show" else 20 if MCampaignCantina.JUEGOS.trilero.get("st") == "won" and i == MCampaignCantina.JUEGOS.trilero.get("up") or MCampaignCantina.JUEGOS.trilero.get("st") == "lost" else 0

static func _MCampaignCantina_JUEGOS_trilero_draw(g = null, t = null, _x = null):
	var X = func(i = null): return 80 + JS.at(MCampaignCantina.JUEGOS.trilero.get("p"), i) * 70
	var w = MCampaignCantina.JUEGOS.trilero.get("sw")
	var lift = _lift
	var bx = X.call(MCampaignCantina.JUEGOS.trilero.get("ball"))
	if MCampaignCantina.JUEGOS.trilero.get("st") != "mix" and MCampaignCantina.JUEGOS.trilero.get("st") != "ask":
		MArtPixel.R(g, bx - 4, 92, 8, 5, MArtPalette.PAL.ink)
		MArtPixel.R(g, bx - 3, 93, 6, 3, MArtPalette.PAL.ember[3])
	for _d in JS.ordena([0, 1, 2].map(func(i = null): return { i = i, y = sin(min(1, w.get("t", NAN)) * PI) * (16 if i == w.get("a") else -14) if w != null and (i == w.get("a") or i == w.get("b")) else 0 }), func(a = null, b = null): return a.get("y", NAN) - b.get("y", NAN)):
		var i2 = _d.get("i")
		var y = _d.get("y")
		var x2 = X.call(i2)
		var Y = 98 + y - lift.call(i2)
		MArtPixel.P(g, MArtPalette.PAL.ink, [x2 - 19, Y, x2 - 17, Y - 14, x2 - 8, Y - 25, x2 + 8, Y - 25, x2 + 17, Y - 14, x2 + 19, Y])
		MArtPixel.P(g, MArtPalette.PAL.wood[3], [x2 - 17, Y - 1, x2 - 15, Y - 13, x2 - 7, Y - 23, x2 + 7, Y - 23, x2 + 15, Y - 13, x2 + 17, Y - 1])
		MArtPixel.L(g, x2, Y - 23, x2, Y - 2, 1, MArtPalette.PAL.wood[1])
		MArtPixel.L(g, x2 - 9, Y - 19, x2 - 11, Y - 3, 1, MArtPalette.PAL.wood[2])
		MArtPixel.L(g, x2 + 9, Y - 19, x2 + 11, Y - 3, 1, MArtPalette.PAL.wood[4])
	if MCampaignCantina.JUEGOS.trilero.get("n"):
		Pix.mid(g, "×" + JS.s(MCampaignCantina.JUEGOS.trilero.get("mul")), 150, 20, MArtPalette.PAL.ember[4], 3)

static func _MCampaignCantina_JUEGOS_botellas_start(M = null):
	MCampaignCantina.JUEGOS.botellas.b = JS.hazte(8, func(_n = null, i = null): return { x = 38 + i * 32, on = true, s = i % 3 })
	MCampaignCantina.JUEGOS.botellas.ammo = 6
	MCampaignCantina.JUEGOS.botellas.hit = 0
	MCampaignCantina.JUEGOS.botellas.u = 0
	MCampaignCantina.JUEGOS.botellas.fx = []
	MCampaignCantina.JUEGOS.botellas.dead = 0
	M.msg = "Cuando quieras."

static func _MCampaignCantina_JUEGOS_botellas_step(dt = null, M = null):
	MCampaignCantina.JUEGOS.botellas.u = MCampaignCantina.JUEGOS.botellas.get("u") + dt * (1.5 + (6 - MCampaignCantina.JUEGOS.botellas.get("ammo", NAN)) * 0.27)
	for f in MCampaignCantina.JUEGOS.botellas.get("fx"):
		f.t = f.get("t") - dt
		f.x = f.get("x") + f.get("vx", NAN) * dt
		f.y = f.get("y") + f.get("vy", NAN) * dt
		f.vy = f.get("vy") + 300 * dt
	MCampaignCantina.JUEGOS.botellas.fx = MCampaignCantina.JUEGOS.botellas.get("fx").filter(func(f2 = null): return f2.get("t", NAN) > 0)
	var _si = not MCampaignCantina.JUEGOS.botellas.get("ammo")
	if _si:
		MCampaignCantina.JUEGOS.botellas.dead = MCampaignCantina.JUEGOS.botellas.get("dead") + dt
		_si = MCampaignCantina.JUEGOS.botellas.get("dead") > 0.8
	if _si:
		var k = JS.at([0, 0, 0, 0, 1, 2, 4], MCampaignCantina.JUEGOS.botellas.get("hit"))
		M.end(k, JS.s(MCampaignCantina.JUEGOS.botellas.get("hit")) + " de 6.")
		if MCampaignCantina.JUEGOS.botellas.get("hit") == 6:
			Logros.did("seisbotellas")

static func _MCampaignCantina_JUEGOS_botellas_acts(M = null):
	return [[
		"Disparar", func(): return JS.v(MCampaignCantina.JUEGOS.botellas.fire, [M]),
		{ icon = "bala", kind = "main", dis = not MCampaignCantina.JUEGOS.botellas.get("ammo") },
	]]

static func _MCampaignCantina_JUEGOS_botellas_tap(x = null, y = null, M = null):
	JS.v(MCampaignCantina.JUEGOS.botellas.fire, [M])

static func _MCampaignCantina_JUEGOS_botellas_fire(M = null):
	if not MCampaignCantina.JUEGOS.botellas.get("ammo"):
		return
	MCampaignCantina.JUEGOS.botellas.ammo = MCampaignCantina.JUEGOS.botellas.get("ammo") - 1
	Sonido.play("shot")
	MCampaignCantina.JUEGOS.botellas.fl = 0.08
	var x = MCampaignCantina.JUEGOS.botellas.mx.call()
	var y = MCampaignCantina.JUEGOS.botellas.my.call()
	var q = JS.busca(MCampaignCantina.JUEGOS.botellas.get("b"), func(b = null): return b.get("on") and abs(b.get("x", NAN) - x) < 7 and y > 55 and y < 97)
	if q != null:
		q.on = false
		MCampaignCantina.JUEGOS.botellas.hit = MCampaignCantina.JUEGOS.botellas.get("hit") + 1
		Sonido.play("head")
		for i in 12:
			MCampaignCantina.JUEGOS.botellas.get("fx").append({
				x = q.get("x"), y = 80, vx = MWorld.rnd(-90, 90), vy = MWorld.rnd(-160, -20), t = MWorld.rnd(0.3, 0.8),
				c = JS.at(["#4d6a30", "#8a5a1c", "#5a7a8a"], q.get("s")),
			 })
	M.pon(JS.s(MCampaignCantina.JUEGOS.botellas.get("hit")) + " rotas. Te quedan " + JS.s(MCampaignCantina.JUEGOS.botellas.get("ammo")) + " balas." if MCampaignCantina.JUEGOS.botellas.get("ammo") else "Clic.")

static func _MCampaignCantina_JUEGOS_botellas_draw(g = null, t = null, _x = null):
	MArtPixel.R(g, 8, 8, 284, 90, "#3a2230")
	MArtPixel.R(g, 8, 60, 284, 38, "#5a322a")
	MArtPixel.D(g, 230, 40, 13, "#c9713c")
	MArtPixel.R(g, 8, 98, 284, 44, MArtPalette.PAL.earth[2])
	MArtPixel.R(g, 8, 98, 284, 4, MArtPalette.PAL.earth[4])
	for i in 18:
		MArtPixel.R(g, 8 + i * 16, 104 + i % 2 * 8, 15, 7, MArtPalette.PAL.earth[1])
	for b in MCampaignCantina.JUEGOS.botellas.get("b"):
		if b.get("on"):
			var C = JS.at(["#4d6a30", "#8a5a1c", "#5a7a8a"], b.get("s"))
			MArtPixel.R(g, b.get("x", NAN) - 5, 80, 10, 18, MArtPalette.PAL.ink)
			MArtPixel.R(g, b.get("x", NAN) - 3, 68, 6, 13, MArtPalette.PAL.ink)
			MArtPixel.R(g, b.get("x", NAN) - 4, 81, 8, 16, C)
			MArtPixel.R(g, b.get("x", NAN) - 2, 69, 4, 13, C)
			MArtPixel.R(g, b.get("x", NAN) - 3, 83, 2, 10, "#fff6")
	for f in MCampaignCantina.JUEGOS.botellas.get("fx"):
		MArtPixel.R(g, f.get("x"), f.get("y"), 2, 2, f.get("c"))
	var x2 = MCampaignCantina.JUEGOS.botellas.mx.call()
	var y = MCampaignCantina.JUEGOS.botellas.my.call()
	if MCampaignCantina.JUEGOS.botellas.get("fl", NAN) > 0:
		MCampaignCantina.JUEGOS.botellas.fl = MCampaignCantina.JUEGOS.botellas.get("fl") - 0.016
		MArtPixel.D(g, x2, y, 9, "#fff3cf")
	if MCampaignCantina.JUEGOS.botellas.get("ammo"):
		MArtPixel.O(g, x2, y, 9, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 3)
		MArtPixel.O(g, x2, y, 9, MArtPalette.PAL.crimson[4], 0, MArtPixel.TAU_, 1)
		MArtPixel.R(g, x2 - 12, y, 24, 1, MArtPalette.PAL.crimson[4])
		MArtPixel.R(g, x2, y - 12, 1, 24, MArtPalette.PAL.crimson[4])
	for i2 in 6:
		MArtPixel.R(g, 16 + i2 * 8, 128, 5, 9, MArtPalette.PAL.ember[3] if i2 < MCampaignCantina.JUEGOS.botellas.get("ammo", NAN) else MArtPalette.PAL.ink)

static func _MCampaignCantina_JUEGOS_pulso_start(M = null):
	MCampaignCantina.JUEGOS.pulso.v = 0
	MCampaignCantina.JUEGOS.pulso.u = 0
	MCampaignCantina.JUEGOS.pulso.z = 0.5
	MCampaignCantina.JUEGOS.pulso.sp = 0.8
	MCampaignCantina.JUEGOS.pulso.cool = 0
	M.msg = "Se escupe en la mano. Es buena señal o es mala."

static func _MCampaignCantina_JUEGOS_pulso_step(dt = null, M = null):
	MCampaignCantina.JUEGOS.pulso.u = MCampaignCantina.JUEGOS.pulso.get("u") + dt * MCampaignCantina.JUEGOS.pulso.get("sp", NAN) * 2
	MCampaignCantina.JUEGOS.pulso.cool = MCampaignCantina.JUEGOS.pulso.get("cool") - dt
	MCampaignCantina.JUEGOS.pulso.v = MCampaignCantina.JUEGOS.pulso.get("v") - dt * (0.05 + max(0, MCampaignCantina.JUEGOS.pulso.get("v", NAN)) * 0.05)
	if MCampaignCantina.JUEGOS.pulso.get("v", NAN) <= -1:
		M.end(0, "Tu mano da en la mesa. Él pide perdón.")

static func _MCampaignCantina_JUEGOS_pulso_tap(x = null, y = null, M = null):
	MCampaignCantina.JUEGOS.pulso.push.call(M)

static func _MCampaignCantina_JUEGOS_pulso_push(M = null):
	if MCampaignCantina.JUEGOS.pulso.get("cool", NAN) > 0:
		return
	MCampaignCantina.JUEGOS.pulso.cool = 0.16
	var d = abs(MCampaignCantina.JUEGOS.pulso.pos.call() - MCampaignCantina.JUEGOS.pulso.get("z", NAN))
	if d < MCampaignCantina.JUEGOS.pulso.ancho.call():
		var k = d < MCampaignCantina.JUEGOS.pulso.ancho.call() * 0.35
		MCampaignCantina.JUEGOS.pulso.v = MCampaignCantina.JUEGOS.pulso.get("v") + (0.34 if k else 0.22)
		Sonido.play("parry" if k else "thud")
		MCampaignCantina.JUEGOS.pulso.z = MWorld.rnd(0.18, 0.82)
		MCampaignCantina.JUEGOS.pulso.sp = min(1.7, MCampaignCantina.JUEGOS.pulso.get("sp", NAN) + 0.09)
		if MCampaignCantina.JUEGOS.pulso.get("v", NAN) >= 1:
			M.end(2, "Cruje la mesa, no el brazo. Ganas tú.")
			return
		M.pon("Justo ahí." if k else "Cede un poco.")
	else:
		MCampaignCantina.JUEGOS.pulso.v = MCampaignCantina.JUEGOS.pulso.get("v") - 0.24
		Sonido.play("clang")
		M.pon("A destiempo.")
		if MCampaignCantina.JUEGOS.pulso.get("v", NAN) <= -1:
			M.end(0, "Tu mano da en la mesa.")

static func _MCampaignCantina_JUEGOS_pulso_draw(g = null, t = null, _x = null):
	var a = -PI / 2.0 - MWorld.clamp(MCampaignCantina.JUEGOS.pulso.get("v"), -1, 1) * 1.15
	var X = 150
	var Y = 96
	var hx = X + cos(a) * 46
	var hy = Y + sin(a) * 46
	var sh = sin(t * 40) * 1
	MArtPixel.R(g, 60, 96, 180, 8, MArtPalette.PAL.ink)
	MArtPixel.R(g, 62, 97, 176, 5, MArtPalette.PAL.wood[3])
	MArtPixel.limb(g, MArtPalette.PAL.ink, X - 52, Y - 2, 17, hx, hy, 15)
	MArtPixel.limb(g, "#3f3130", X - 52, Y - 2, 13, hx, hy, 11)
	MArtPixel.limb(g, MArtPalette.PAL.ink, X + 52, Y - 2, 21, hx, hy, 17)
	MArtPixel.limb(g, "#8a5a3c", X + 52, Y - 2, 17, hx, hy, 13)
	MArtPixel.D(g, hx + sh, hy, 12, MArtPalette.PAL.ink)
	MArtPixel.D(g, hx - 3 + sh, hy, 8, "#c0a68a")
	MArtPixel.D(g, hx + 4 + sh, hy + 1, 8, "#a8704a")
	for i in 4:
		MArtPixel.R(g, hx - 7 + i * 4 + sh, hy - 4, 3, 2, MArtPalette.PAL.ink)
	var x0 = 50
	var w = 200
	MArtPixel.R(g, x0 - 2, 118, w + 4, 14, MArtPalette.PAL.ink)
	MArtPixel.R(g, x0, 120, w, 10, MArtPalette.PAL.wood[1])
	MArtPixel.R(g, x0 + (MCampaignCantina.JUEGOS.pulso.get("z", NAN) - MCampaignCantina.JUEGOS.pulso.ancho.call()) * w, 120, MCampaignCantina.JUEGOS.pulso.ancho.call() * 2 * w, 10, MArtPalette.PAL.ember[2])
	MArtPixel.R(g, x0 + (MCampaignCantina.JUEGOS.pulso.get("z", NAN) - MCampaignCantina.JUEGOS.pulso.ancho.call() * 0.35) * w, 120, MCampaignCantina.JUEGOS.pulso.ancho.call() * 0.7 * w, 10, MArtPalette.PAL.ember[4])
	MArtPixel.R(g, x0 + MCampaignCantina.JUEGOS.pulso.pos.call() * w - 1, 116, 3, 18, MArtPalette.PAL.bone[4])
	MArtPixel.R(g, 100, 18, 100, 6, MArtPalette.PAL.ink)
	MArtPixel.R(g, 150, 18, MWorld.clamp(MCampaignCantina.JUEGOS.pulso.get("v"), 0, 1) * 50, 6, MArtPalette.PAL.ember[3])
	MArtPixel.R(g, 150 + MWorld.clamp(MCampaignCantina.JUEGOS.pulso.get("v"), -1, 0) * 50, 18, -MWorld.clamp(MCampaignCantina.JUEGOS.pulso.get("v"), -1, 0) * 50, 6, MArtPalette.PAL.crimson[3])

static func _MCampaignCantina_JUEGOS_pianola_start(M = null):
	MCampaignCantina.JUEGOS.pianola.s = []
	MCampaignCantina.JUEGOS.pianola.add.call(M)

static func _MCampaignCantina_JUEGOS_pianola_add(M = null):
	MCampaignCantina.JUEGOS.pianola.get("s").append(int(JS.azar() * 4))
	MCampaignCantina.JUEGOS.pianola.st = "play"
	MCampaignCantina.JUEGOS.pianola.i = 0
	MCampaignCantina.JUEGOS.pianola.t = -0.5
	MCampaignCantina.JUEGOS.pianola.lit = -1
	M.msg = "Escucha."
	M.fill()

static func _MCampaignCantina_JUEGOS_pianola_hit(k = null):
	MCampaignCantina.JUEGOS.pianola.lit = k
	MCampaignCantina.JUEGOS.pianola.lt = 0.24
	Sonido.tone(JS.at(MCampaignCantina.JUEGOS.pianola.get("KEY"), k), 0.5, 0.2, "triangle", JS.at(MCampaignCantina.JUEGOS.pianola.get("KEY"), k))
	Sonido.tone(JS.at(MCampaignCantina.JUEGOS.pianola.get("KEY"), k) * 2, 0.3, 0.06, "sine", JS.at(MCampaignCantina.JUEGOS.pianola.get("KEY"), k) * 2)

static func _MCampaignCantina_JUEGOS_pianola_step(dt = null, M = null):
	var _si = MCampaignCantina.JUEGOS.pianola.get("lt", NAN) > 0
	if _si:
		MCampaignCantina.JUEGOS.pianola.lt = MCampaignCantina.JUEGOS.pianola.get("lt") - dt
		_si = MCampaignCantina.JUEGOS.pianola.get("lt") <= 0
	if _si:
		MCampaignCantina.JUEGOS.pianola.lit = -1
	if MCampaignCantina.JUEGOS.pianola.get("st") != "play":
		var _si2 = MCampaignCantina.JUEGOS.pianola.get("st") == "ok"
		if _si2:
			MCampaignCantina.JUEGOS.pianola.t = MCampaignCantina.JUEGOS.pianola.get("t") + dt
			_si2 = MCampaignCantina.JUEGOS.pianola.get("t") > 0.5
		if _si2:
			if MCampaignCantina.JUEGOS.pianola.get("s").size() >= 11:
				Logros.did("piano")
				return M.end(4, "El pianista se quita el sombrero. Debajo hay otro.")
			MCampaignCantina.JUEGOS.pianola.add.call(M)
		return
	MCampaignCantina.JUEGOS.pianola.t = MCampaignCantina.JUEGOS.pianola.get("t") + dt
	var gap = max(0.24, 0.52 - MCampaignCantina.JUEGOS.pianola.get("s").size() * 0.022)
	if MCampaignCantina.JUEGOS.pianola.get("t", NAN) >= gap:
		MCampaignCantina.JUEGOS.pianola.t = 0
		if MCampaignCantina.JUEGOS.pianola.get("i", NAN) < MCampaignCantina.JUEGOS.pianola.get("s").size():
			var _t = MCampaignCantina.JUEGOS.pianola.get("i", NAN)
			MCampaignCantina.JUEGOS.pianola.i = MCampaignCantina.JUEGOS.pianola.get("i") + 1
			MCampaignCantina.JUEGOS.pianola.hit.call(JS.at(MCampaignCantina.JUEGOS.pianola.get("s"), _t))
		else:
			MCampaignCantina.JUEGOS.pianola.st = "you"
			MCampaignCantina.JUEGOS.pianola.i = 0
			M.pon("Tú. " + JS.s(MCampaignCantina.JUEGOS.pianola.get("s").size()) + " " + ("nota" if MCampaignCantina.JUEGOS.pianola.get("s").size() == 1 else "notas") + ".")
			var _t2 = M.box.querySelector("button")
			if _t2 != null:
				_t2.focus({ preventScroll = true })

static func _MCampaignCantina_JUEGOS_pianola_press(k = null, M = null):
	if MCampaignCantina.JUEGOS.pianola.get("st") != "you":
		return
	MCampaignCantina.JUEGOS.pianola.hit.call(k)
	if JS.at(MCampaignCantina.JUEGOS.pianola.get("s"), MCampaignCantina.JUEGOS.pianola.get("i")) != k:
		var n = MCampaignCantina.JUEGOS.pianola.get("s").size() - 1
		return M.end(2 if n >= 8 else 1 if n >= 6 else 0, "Ésa no era. Has llegado a " + JS.s(n) + ".")
	MCampaignCantina.JUEGOS.pianola.i = MCampaignCantina.JUEGOS.pianola.get("i") + 1
	if MCampaignCantina.JUEGOS.pianola.get("i") >= MCampaignCantina.JUEGOS.pianola.get("s").size():
		MCampaignCantina.JUEGOS.pianola.st = "ok"
		MCampaignCantina.JUEGOS.pianola.t = 0
		if MCampaignCantina.JUEGOS.pianola.get("s").size() >= 8:
			M.msg = "Asiente sin mirarte."
		M.fill()

static func _MCampaignCantina_JUEGOS_pianola_acts(M = null):
	var n = MCampaignCantina.JUEGOS.pianola.get("s").size() - (1 if MCampaignCantina.JUEGOS.pianola.get("st") == "you" or MCampaignCantina.JUEGOS.pianola.get("st") == "play" else 0)
	var _f = func(t = null, i = null):
		return [
			t, func(): return JS.v(MCampaignCantina.JUEGOS.pianola.press, [i, M]),
			{
				id = "k" + JS.s(i), icon = "sonido", tone = JS.at(["rojo", "bronce", "oliva", "violeta"], i),
				dis = MCampaignCantina.JUEGOS.pianola.get("st") == "play",
			 },
		]
	return JS.mapea(MCampaignCantina.JUEGOS.pianola.get("NAME"), _f) + ([["Dejarlo aquí", func(): return M.end(2 if n >= 8 else 1, JS.s(n) + " notas. Está bien saber parar."), { icon = "moneda" }]] if n >= 6 and MCampaignCantina.JUEGOS.pianola.get("st") == "you" and MCampaignCantina.JUEGOS.pianola.get("i") == 0 else [])

static func _MCampaignCantina_JUEGOS_pianola_tap(x = null, y = null, M = null):
	if y > 60:
		JS.v(MCampaignCantina.JUEGOS.pianola.press, [MWorld.clamp(floori((x - 50) / 50.0), 0, 3), M])

static func _MCampaignCantina_JUEGOS_pianola_draw(g = null, t = null, _x = null):
	MArtPixel.R(g, 40, 26, 220, 104, MArtPalette.PAL.ink)
	MArtPixel.R(g, 43, 29, 214, 28, MArtPalette.PAL.wood[2])
	MArtPixel.R(g, 43, 29, 214, 2, MArtPalette.PAL.wood[4])
	for i in 4:
		var on = MCampaignCantina.JUEGOS.pianola.get("lit") == i
		var x2 = 50 + i * 50
		var C = JS.at([MArtPalette.PAL.crimson[4], MArtPalette.PAL.ember[3], "#8a9a4a", MArtPalette.PAL.violet[4]], i)
		MArtPixel.R(g, x2, 62 + (3 if on else 0), 48, 62, C if on else "#e9dcb4")
		MArtPixel.R(g, x2, 118 + (3 if on else 0), 48, 6, C if on else "#b9a878")
		if i < 3:
			MArtPixel.R(g, x2 + 38, 62, 22, 34, MArtPalette.PAL.ink)
		MArtPixel.R(g, x2 + 20, 106, 6, 6, C)
	Pix.mid(g, MCampaignCantina.JUEGOS.pianola.get("s").size(), 150, 38, MArtPalette.PAL.ember[4], 2)

static func _MCampaignCantina_JUEGOS_escarabajos_start(M = null):
	MCampaignCantina.JUEGOS.escarabajos.pay = [1.4, 1.8, 3, 8]
	MCampaignCantina.JUEGOS.escarabajos.v = [1, 0.97, 0.935, 0.899]
	var o = JS.ordena([0, 1, 2, 3], func(): return JS.azar() - 0.5)
	MCampaignCantina.JUEGOS.escarabajos.pay = o.map(func(i = null): return JS.at(MCampaignCantina.JUEGOS.escarabajos.get("pay"), i))
	MCampaignCantina.JUEGOS.escarabajos.v = o.map(func(i = null): return JS.at(MCampaignCantina.JUEGOS.escarabajos.get("v"), i))
	MCampaignCantina.JUEGOS.escarabajos.x = [0, 0, 0, 0]
	MCampaignCantina.JUEGOS.escarabajos.s = [0, 0, 0, 0]
	MCampaignCantina.JUEGOS.escarabajos.me = -1
	MCampaignCantina.JUEGOS.escarabajos.blow = 1
	MCampaignCantina.JUEGOS.escarabajos.flip = [0, 0, 0, 0]
	M.msg = "¿Cuál?"

static func _MCampaignCantina_JUEGOS_escarabajos_acts(M = null):
	if MCampaignCantina.JUEGOS.escarabajos.get("me", NAN) < 0:
		var _f2 = func(n = null, i = null):
			var _f = func():
				MCampaignCantina.JUEGOS.escarabajos.me = i
				Sonido.play("silbato")
				M.pon("Vas con " + n + ". Paga " + JS.s(JS.at(MCampaignCantina.JUEGOS.escarabajos.get("pay"), i)) + " a 1.")
				var _t = M.box.querySelector("button")
				if _t != null:
					_t.focus({ preventScroll = true })
			return [n, _f, { sub = "Paga " + JS.s(JS.at(MCampaignCantina.JUEGOS.escarabajos.get("pay"), i)) + " a 1", id = "b" + JS.s(i) }]
		return JS.mapea(MCampaignCantina.JUEGOS.escarabajos.get("NAMES"), _f2)
	var _f_id = func():
		if not MCampaignCantina.JUEGOS.escarabajos.get("blow"):
			return
		MCampaignCantina.JUEGOS.escarabajos.blow = 0
		Sonido.play("rasante")
		if JS.azar() < 0.72:
			JS.put(MCampaignCantina.JUEGOS.escarabajos.get("s"), MCampaignCantina.JUEGOS.escarabajos.get("me"), 0.75)
			M.pon("Le ha gustado.")
		else:
			JS.put(MCampaignCantina.JUEGOS.escarabajos.get("flip"), MCampaignCantina.JUEGOS.escarabajos.get("me"), 0.7)
			M.pon("Patas arriba.")
	return [["Soplar", _f_id, { icon = "gas", kind = "main", dis = not MCampaignCantina.JUEGOS.escarabajos.get("blow") }]]

static func _MCampaignCantina_JUEGOS_escarabajos_step(dt = null, M = null):
	if MCampaignCantina.JUEGOS.escarabajos.get("me", NAN) < 0:
		return
	for i in 4:
		if JS.at(MCampaignCantina.JUEGOS.escarabajos.get("flip"), i) > 0:
			JS.put(MCampaignCantina.JUEGOS.escarabajos.get("flip"), i, JS.at(MCampaignCantina.JUEGOS.escarabajos.get("flip"), i) - dt)
			continue
		JS.put(MCampaignCantina.JUEGOS.escarabajos.get("s"), i, max(0, JS.at(MCampaignCantina.JUEGOS.escarabajos.get("s"), i) - dt))
		MCampaignCantina.JUEGOS.escarabajos.n = MCampaignCantina.JUEGOS.escarabajos.get("n", 0) + dt
		var j = sin(MCampaignCantina.JUEGOS.escarabajos.get("n", NAN) * 1.7 + i * 2.1) * 0.22 + MWorld.rnd(-0.75, 0.75)
		JS.put(MCampaignCantina.JUEGOS.escarabajos.get("x"), i, JS.at(MCampaignCantina.JUEGOS.escarabajos.get("x"), i) + dt * 0.145 * JS.at(MCampaignCantina.JUEGOS.escarabajos.get("v"), i) * (1 + j) * (1.7 if JS.at(MCampaignCantina.JUEGOS.escarabajos.get("s"), i) > 0 else 1))
		if JS.azar() < dt * 0.05:
			JS.put(MCampaignCantina.JUEGOS.escarabajos.get("flip"), i, 0.5)
		if JS.at(MCampaignCantina.JUEGOS.escarabajos.get("x"), i) >= 1:
			var w = i == MCampaignCantina.JUEGOS.escarabajos.get("me")
			M.end(JS.at(MCampaignCantina.JUEGOS.escarabajos.get("pay"), i) if w else 0, "Gana " + JS.at(MCampaignCantina.JUEGOS.escarabajos.get("NAMES"), i) + ".")
			if w and JS.at(MCampaignCantina.JUEGOS.escarabajos.get("pay"), i) == 8:
				Logros.did("difunto")
			return

static func _MCampaignCantina_JUEGOS_escarabajos_draw(g = null, t = null, _x = null):
	for i in 4:
		var y = 20 + i * 30
		MArtPixel.R(g, 14, y, 272, 26, "#5a4030" if i % 2 else "#66493a")
		MArtPixel.R(g, 270, y, 3, 26, MArtPalette.PAL.bone[4])
		Pix.text(g, JS.at(MCampaignCantina.JUEGOS.escarabajos.get("NAMES"), i), 18, y + 3, MArtPalette.PAL.ember[4] if i == MCampaignCantina.JUEGOS.escarabajos.get("me") else MArtPalette.PAL.bone[1])
		var x2 = 22 + JS.at(MCampaignCantina.JUEGOS.escarabajos.get("x"), i) * 244
		var f = JS.at(MCampaignCantina.JUEGOS.escarabajos.get("flip"), i) > 0
		var C = JS.at([MArtPalette.PAL.crimson[2], "#3a2f55", "#9a6b22", "#39443a"], i)
		var b = sin(t * 24 + i * 2) * 2 * int(MCampaignCantina.JUEGOS.escarabajos.get("me", NAN) >= 0)
		for s in [-4, 0, 4]:
			MArtPixel.L(g, x2 + s, y + 17, x2 + s - 3 + b, y + (9 if f else 24), 1, MArtPalette.PAL.ink)
		MArtPixel.D(g, x2, y + 17, 7, MArtPalette.PAL.ink)
		MArtPixel.D(g, x2, y + 17, 5, MArtPalette.PAL.sand[2] if f else C)
		if not f:
			MArtPixel.R(g, x2, y + 12, 1, 9, MArtPalette.PAL.ink)
		MArtPixel.D(g, x2 + 7, y + 17, 3, MArtPalette.PAL.ink)

static func _MCampaignCantina_JUEGOS_ahorcado_start(M = null):
	MCampaignCantina.JUEGOS.ahorcado.w = Idioma.t(MWorld.pick(MCampaignCantina.JUEGOS.ahorcado.get("WORDS")))
	MCampaignCantina.JUEGOS.ahorcado.u = {}
	MCampaignCantina.JUEGOS.ahorcado.bad = 0
	M.msg = JS.s(MCampaignCantina.JUEGOS.ahorcado.get("w").length()) + " letras."

static func _MCampaignCantina_JUEGOS_ahorcado_acts(M = null):
	var _f2 = func(c = null):
		var _f = func():
			JS.mete(MCampaignCantina.JUEGOS.ahorcado.get("u"), c, true)
			if MCampaignCantina.JUEGOS.ahorcado.get("w").contains(c):
				Sonido.play("pluma")
				if JS.lista(MCampaignCantina.JUEGOS.ahorcado.get("w")).all(func(q = null): return MCampaignCantina.JUEGOS.ahorcado.get("u").has(q)):
					return M.end(2 if MCampaignCantina.JUEGOS.ahorcado.get("bad") else 3, (JS.g(MCampaignCantina.JUEGOS.ahorcado.get("w"), 0) + JS.trozo(MCampaignCantina.JUEGOS.ahorcado.get("w"), 1).to_lower()) + ". " + ("La sacas." if MCampaignCantina.JUEGOS.ahorcado.get("bad") else "A la primera."))
				M.pon("Está.")
			else:
				MCampaignCantina.JUEGOS.ahorcado.bad = MCampaignCantina.JUEGOS.ahorcado.get("bad") + 1
				Sonido.play("nope")
				if MCampaignCantina.JUEGOS.ahorcado.get("bad", NAN) >= 6:
					return M.end(0, "Era «" + MCampaignCantina.JUEGOS.ahorcado.get("w").to_lower() + "».")
				M.pon("La última." if MCampaignCantina.JUEGOS.ahorcado.get("bad") == 5 else "No está.")
		return [c, _f, { dis = MCampaignCantina.JUEGOS.ahorcado.get("u").has(c) }]
	return JS.lista("ABCDEFGHIJKLMNÑOPQRSTUVWXYZ").map(_f2)

static func _MCampaignCantina_JUEGOS_ahorcado_draw(g = null, _x = null, _x2 = null):
	var b = MCampaignCantina.JUEGOS.ahorcado.get("bad")
	var W = MArtPalette.PAL.wood
	MArtPixel.R(g, 20, 134, 90, 5, W[2])
	MArtPixel.R(g, 34, 20, 6, 116, W[3])
	MArtPixel.R(g, 34, 20, 60, 5, W[3])
	MArtPixel.L(g, 40, 42, 58, 24, 3, W[2])
	if b > 0:
		MArtPixel.L(g, 88, 25, 88, 40, 2, MArtPalette.PAL.sand[3])
	if b > 1:
		MArtPixel.D(g, 88, 48, 9, MArtPalette.PAL.ink)
		MArtPixel.D(g, 88, 48, 7, MArtPalette.PAL.bone[3])
		MArtPixel.P(g, MArtPalette.PAL.ink, [74, 42, 102, 42, 96, 39, 94, 31, 82, 31, 80, 39])
	if b > 2:
		MArtPixel.R(g, 85, 57, 7, 30, MArtPalette.PAL.bone[2])
	if b > 3:
		MArtPixel.L(g, 86, 60, 73, 76, 3, MArtPalette.PAL.bone[2])
	if b > 4:
		MArtPixel.L(g, 90, 60, 103, 76, 3, MArtPalette.PAL.bone[2])
	if b > 5:
		MArtPixel.L(g, 86, 86, 78, 110, 3, MArtPalette.PAL.bone[2])
		MArtPixel.L(g, 90, 86, 98, 110, 3, MArtPalette.PAL.bone[2])
	var n = MCampaignCantina.JUEGOS.ahorcado.get("w").length()
	var k = 13 if n > 9 else 16
	var x0 = 202 - n * k / 2.0
	var _l = JS.lista(MCampaignCantina.JUEGOS.ahorcado.get("w"))
	for i in _l.size():
		var c = _l[i]
		var x3 = x0 + i * k
		MArtPixel.R(g, x3, 88, k - 4, 2, MArtPalette.PAL.bone[3])
		if MCampaignCantina.JUEGOS.ahorcado.get("u").has(c) or b >= 6:
			Pix.text(g, c, x3 + (k - 10) / 2.0, 73, MArtPalette.PAL.bone[4] if MCampaignCantina.JUEGOS.ahorcado.get("u").has(c) else MArtPalette.PAL.crimson[4], 2)

static func _MCampaignCantina_JUEGOS_navaja_start(M = null):
	MCampaignCantina.JUEGOS.navaja.n = 0
	MCampaignCantina.JUEGOS.navaja.u = 0
	MCampaignCantina.JUEGOS.navaja.st = 0
	MCampaignCantina.JUEGOS.navaja.mark = []
	M.msg = "Respira."

static func _MCampaignCantina_JUEGOS_navaja_hoja():
	var p = abs(JS.mod(MCampaignCantina.JUEGOS.navaja.get("u", NAN), 2) - 1)
	return 78 + (1 - p) * 144

static func _MCampaignCantina_JUEGOS_navaja_step(dt = null, _x = null):
	MCampaignCantina.JUEGOS.navaja.u = MCampaignCantina.JUEGOS.navaja.get("u") + dt * (0.5 + floori(MCampaignCantina.JUEGOS.navaja.get("n", NAN) / 6.0) * 0.13)
	MCampaignCantina.JUEGOS.navaja.st = max(0, MCampaignCantina.JUEGOS.navaja.get("st", NAN) - dt)

static func _MCampaignCantina_JUEGOS_navaja_tap(x = null, y = null, M = null):
	MCampaignCantina.JUEGOS.navaja.stab.call(M)

static func _MCampaignCantina_JUEGOS_navaja_stab(M = null):
	if MCampaignCantina.JUEGOS.navaja.get("st", NAN) > 0:
		return
	MCampaignCantina.JUEGOS.navaja.st = 0.12
	var x = MCampaignCantina.JUEGOS.navaja.hoja.call()
	var i = JS.busca_i(MCampaignCantina.JUEGOS.navaja.get("F"), func(f = null): return abs(f - x) < 8)
	if i >= 0:
		MCampaignCantina.JUEGOS.navaja.cut = i
		Sonido.play("hurt")
		return M.end(0, JS.at(["El meñique", "El anular", "El corazón", "El índice", "El pulgar"], i) + ". Se veía venir.")
	if MCampaignCantina.JUEGOS.navaja.get("last") != null and abs(MCampaignCantina.JUEGOS.navaja.get("last", NAN) - MCampaignCantina.JUEGOS.navaja.get("u", NAN)) < 0.1:
		M.pon("Dos veces en el mismo hueco no vale.")
		return
	MCampaignCantina.JUEGOS.navaja.last = MCampaignCantina.JUEGOS.navaja.get("u")
	MCampaignCantina.JUEGOS.navaja.n = MCampaignCantina.JUEGOS.navaja.get("n") + 1
	Sonido.play("casing")
	MCampaignCantina.JUEGOS.navaja.get("mark").append(x)
	if MCampaignCantina.JUEGOS.navaja.get("n") == 36:
		Logros.did("navaja")
		return M.end(10, "Treinta y seis. La mesa está para tirarla y tu mano no.")
	M.pon(JS.s(MCampaignCantina.JUEGOS.navaja.get("n")) + ". Paga " + JS.cambia(JS.s(MCampaignCantina.JUEGOS.navaja.paga.call()), ".", ",") + " a 1." if MCampaignCantina.JUEGOS.navaja.get("n", NAN) % 6 == 0 else JS.s(MCampaignCantina.JUEGOS.navaja.get("n")) + ".")

static func _MCampaignCantina_JUEGOS_navaja_acts(M = null):
	return [
		["Clavar", func(): return MCampaignCantina.JUEGOS.navaja.stab.call(M), { icon = "cartucho", kind = "main" }],
		[
			"Dejarlo", func(): return M.end(MCampaignCantina.JUEGOS.navaja.paga.call(), JS.s(MCampaignCantina.JUEGOS.navaja.get("n")) + " huecos y cinco dedos."),
			{ icon = "moneda", off = "" if MCampaignCantina.JUEGOS.navaja.paga.call() else "Al menos seis huecos" },
		],
	]

static func _MCampaignCantina_JUEGOS_navaja_draw(g = null, _x = null, _x2 = null):
	MArtPixel.R(g, 60, 20, 180, 120, MArtPalette.PAL.wood[2])
	for i in 6:
		MArtPixel.R(g, 60, 20 + i * 20, 180, 1, MArtPalette.PAL.wood[1])
	for m in MCampaignCantina.JUEGOS.navaja.get("mark"):
		MArtPixel.R(g, m, 78, 1, 4, MArtPalette.PAL.ink)
	var S = MArtPalette.PAL.skin
	var H = [70, 50, 44, 52, 84]
	MArtPixel.P(g, MArtPalette.PAL.ink, [82, 142, 84, 108, 96, 98, 200, 98, 216, 108, 206, 142])
	var _l = MCampaignCantina.JUEGOS.navaja.get("F")
	for i2 in _l.size():
		var f = _l[i2]
		MArtPixel.R(g, f - 8, JS.at(H, i2), 16, 112 - JS.at(H, i2), MArtPalette.PAL.ink)
		MArtPixel.D(g, f, JS.at(H, i2), 8, MArtPalette.PAL.ink)
		MArtPixel.R(g, f - 6, JS.at(H, i2), 12, 112 - JS.at(H, i2), S[2])
		MArtPixel.D(g, f, JS.at(H, i2), 6, S[2])
		MArtPixel.R(g, f - 3, JS.at(H, i2) - 3, 6, 5, JS.at(S, 3) if JS.at(S, 3) else MArtPalette.PAL.bone[3])
		if MCampaignCantina.JUEGOS.navaja.get("cut") == i2:
			MArtPixel.R(g, f - 6, 74, 12, 3, MArtPalette.PAL.crimson[3])
			MArtPixel.R(g, f - 2, 76, 3, 20, MArtPalette.PAL.crimson[2])
	MArtPixel.P(g, S[2], [86, 142, 88, 110, 98, 102, 198, 102, 212, 110, 202, 142])
	var x3 = MCampaignCantina.JUEGOS.navaja.hoja.call()
	var y = 80 - (0 if MCampaignCantina.JUEGOS.navaja.get("st", NAN) > 0 else 26)
	MArtPixel.P(g, MArtPalette.PAL.ink, [x3 - 4, y - 30, x3 + 4, y - 30, x3 + 3, y - 4, x3, y + 3, x3 - 3, y - 4])
	MArtPixel.P(g, MArtPalette.PAL.steel[4], [x3 - 2, y - 29, x3 + 2, y - 29, x3 + 1, y - 5, x3, y, x3 - 1, y - 5])
	MArtPixel.R(g, x3 - 5, y - 44, 10, 16, MArtPalette.PAL.ink)
	MArtPixel.R(g, x3 - 3, y - 43, 6, 13, MArtPalette.PAL.wood[4])
	Pix.text(g, MCampaignCantina.JUEGOS.navaja.get("n"), 252, 26, MArtPalette.PAL.ember[4], 2)

static func _MCampaignCantina_JUEGOS_escalera_start(M = null):
	MCampaignCantina.JUEGOS.escalera.d = M.deck()
	MCampaignCantina.JUEGOS.escalera.c = [MCampaignCantina.JUEGOS.escalera.get("d").pop_back()]
	MCampaignCantina.JUEGOS.escalera.mul = 1
	MCampaignCantina.JUEGOS.escalera.n = 0
	M.msg = JS.at(M.NUM, JS.at(MCampaignCantina.JUEGOS.escalera.get("c"), 0).get("n")) + " de " + JS.at(M.SUIT, JS.at(MCampaignCantina.JUEGOS.escalera.get("c"), 0).get("s")) + ". ¿Y ahora?"

static func _MCampaignCantina_JUEGOS_escalera_odds(up = null):
	var n = JS.at(MCampaignCantina.JUEGOS.escalera.get("c"), MCampaignCantina.JUEGOS.escalera.get("c").size() - 1).get("n")
	var w = MCampaignCantina.JUEGOS.escalera.get("d").filter(func(c = null): return c.get("n", NAN) > n if up else c.get("n", NAN) < n).size()
	var l = MCampaignCantina.JUEGOS.escalera.get("d").filter(func(c2 = null): return c2.get("n", NAN) < n if up else c2.get("n", NAN) > n).size()
	return max(1, float(w + l) / w * 0.94) if w else 0

static func _MCampaignCantina_JUEGOS_escalera_go(up = null, M = null):
	var a = JS.at(MCampaignCantina.JUEGOS.escalera.get("c"), MCampaignCantina.JUEGOS.escalera.get("c").size() - 1)
	var k = MCampaignCantina.JUEGOS.escalera.odds.call(up)
	var b = MCampaignCantina.JUEGOS.escalera.get("d").pop_back()
	MCampaignCantina.JUEGOS.escalera.get("c").append(b)
	Sonido.play("papel")
	var name = JS.at(M.NUM, b.get("n")) + " de " + JS.at(M.SUIT, b.get("s")) + "."
	if a.get("n") == b.get("n"):
		return M.pon(name + " Igual. Otra.")
	if b.get("n", NAN) > a.get("n", NAN) if up else b.get("n", NAN) < a.get("n", NAN):
		MCampaignCantina.JUEGOS.escalera.mul = min(30, MCampaignCantina.JUEGOS.escalera.get("mul", NAN) * k)
		MCampaignCantina.JUEGOS.escalera.n = MCampaignCantina.JUEGOS.escalera.get("n") + 1
		if MCampaignCantina.JUEGOS.escalera.get("n", NAN) >= 10:
			Logros.did("diez")
			return M.end(MCampaignCantina.JUEGOS.escalera.get("mul"), name + " Diez seguidas. Doña Virtudes se santigua.")
		M.pon(name + " Llevas " + JS.cambia(JS.fijo(MCampaignCantina.JUEGOS.escalera.get("mul", NAN), 1), ".", ",") + " a 1.")
	else:
		M.end(0, name + " No.")

static func _f(up = null):
	var o = MCampaignCantina.JUEGOS.escalera.odds.call(up)
	return {
		sub = "×" + JS.cambia(JS.fijo(o, 1), ".", ",") if o else "", off = "" if o else "No quedan", id = "up" if up else "dn",
		icon = "viaje" if up else "atras",
	 }

static func _MCampaignCantina_JUEGOS_escalera_acts(M = null):
	var f = _f
	return [
		["Más alta", func(): return JS.v(MCampaignCantina.JUEGOS.escalera.go, [true, M]), f.call(true)],
		["Más baja", func(): return JS.v(MCampaignCantina.JUEGOS.escalera.go, [false, M]), f.call(false)],
		[
			"Cobrar", func(): return M.end(MCampaignCantina.JUEGOS.escalera.get("mul"), "Te levantas con lo puesto y algo más."),
			{ icon = "moneda", off = "" if MCampaignCantina.JUEGOS.escalera.get("n") else "Acierta una primero" },
		],
	]

static func _MCampaignCantina_JUEGOS_escalera_draw(g = null, _x = null, _x2 = null):
	var L = MCampaignCantina.JUEGOS.escalera.get("c").slice(-8)
	for i in L.size():
		var c = L[i]
		Mesa.card(g, 24 + i * 32, 50 if i == L.size() - 1 else 58, c)
	if L.size() < 8:
		Mesa.card(g, 24 + L.size() * 32, 58, null, true)
	Pix.mid(g, "×" + JS.fijo(MCampaignCantina.JUEGOS.escalera.get("mul", NAN), 1), 150, 116, MArtPalette.PAL.ember[4], 3)

