class_name Mesa
extends RefCounted
## LA MESA DEL FONDO. Once maneras de perder plata en la cantina La Última. Todas se juegan con un botón o con pocos, igual con teclado, mando o dedo.
## Cada juego es un objeto: start(), acts() → botones, draw(g, t, dt) y, si se mueve solo, live. Al acabar llama a end(veces, texto): 0 pierde, 1 empata, 2 dobla…
# «Mesa» en js/campaign/cantina.js

static var W = 300
static var H = 150
static var id = null
static var g = null
static var bet = 10
static var on = false
static var msg = ""
static var over = null
static var keep = 0
static var BETS
static var BANK = 250
## En la web cada ronda usa una copia del juego (Object.create); aquí la ficha es la misma y hay que dejarla como estaba
static var _limpias := {}


# --- Utensilios ---
static var SUIT
static var NUM
static var live
static var base
static var t
static var c
static var x
static var box
static var say
static var bg
static var bank:
	get:
		return _get_bank()


static func _arranca():
	BETS = [5, 10, 25, 50]
	SUIT = ["oros", "copas", "espadas", "bastos"]
	NUM = ["", "As", "Dos", "Tres", "Cuatro", "Cinco", "Seis", "Siete", "Sota", "Caballo", "Rey"]


static func _get_bank():
	var S = Campana.S
	if S.get("banca") == null:
		S.banca = BANK
	return S.get("banca")


# --- La pantalla de siempre: lista a la izquierda, tapete a la derecha ---
static func view():
	Mesa.live = null
	if on:
		return Mesa.play()
	var c2 = Menus.ctx if Menus.ctx != null else {}
	var _f_rows = func(_p = null):
		var id2 = JS.at(_p, 0)
		var q = JS.at(_p, 1)
		return { id = id2, label = q.get("name"), sub = q.get("sub"), icon = q.get("icon"), tone = "bronce" if Perfil.n("gana:" + id2) else "hueso", q = q }
	var rows = JS.entradas(MCampaignCantina.JUEGOS).map(_f_rows)
	var _f_show = func(r = null):
		var _f = func(n = null):
			return Kit.btn("side", "Apostar " + JS.s(n), func(_x2 = null): return Mesa.begin(r.get("id"), n), {
				icon = "moneda", off = "No llevas tanta plata" if Campana.S.get("silver", NAN) < n else "La casa no puede cubrir eso" if bank < n else "",
				snd = "moneda",
			 })
		return [Kit.stamp(JS.g(r.get("q"), "who"), "bronce"), MUiKit.el("h3", "", JS.g(r.get("q"), "name"))] + JS.metodo(JS.g(r.get("q"), "rules"), "map", [func(s = null): return MUiKit.el("p", "", s)]) + [MUiKit.el("p", "ctx", "La casa se ha quedado sin plata. Vuelve cuando hayas descansado." if bank <= 0 else "Has ganado " + JS.s(Perfil.n("gana:" + JS.s(r.get("id")))) + " de " + JS.s(Perfil.n("juega:" + JS.s(r.get("id")))) + ". A la casa le quedan " + JS.s(bank) + " de plata."), JS.v(MUiKit.el, ["div", "bets"] + BETS.map(_f) + [Kit.btn("side", "Jugar por jugar", func(_x3 = null): return Mesa.begin(r.get("id"), 0), { icon = "mano" })])]
	return [Kit.split(rows, { sel = c2.get("sel") if JS.t(c2.get("sel")) else id, cls = "mesa", show = _f_show })]

static func begin(id2 = null, n = null):
	Mesa.id = id2
	Mesa._estrena.call(id2)
	Mesa.base = n
	Mesa.bet = n
	Mesa.on = true
	Mesa.over = null
	Mesa.keep = n
	Campana.S.silver = Campana.S.get("silver") - n
	Mesa.g = JS.hereda(MCampaignCantina.JUEGOS.get(JS.k(id2)))
	Mesa.msg = ""
	Mesa.t = 0
	Perfil.add("juega:" + JS.s(id2))
	Logros.did("juega", id2)
	JS.v(g.start, [Mesa])
	Campana.save()
	Menus.render()

static func play():
	var c2 = Dom.createElement("canvas")
	c2.className = "pix tapete"
	c2.width = W
	c2.height = H
	c2.setAttribute("role", "img")
	c2.setAttribute("aria-label", g.get("name"))
	Mesa.c = c2
	Mesa.x = c2.getContext("2d")
	x.imageSmoothingEnabled = false
	if g.get("tap"):
		var _f = func(e = null):
			if over != null:
				return
			var r = c2.getBoundingClientRect()
			JS.v(g.tap, [float(JS.g(e, "clientX") - r.get("left", NAN)) / r.get("width", NAN) * W, float(JS.g(e, "clientY") - JS.num(r.get("top"))) / r.get("height", NAN) * H, Mesa])
		c2.onpointerdown = _f
	Mesa.box = MUiKit.el("div", "acts")
	Mesa.say = MUiKit.el("p", "crupier")
	say.setAttribute("role", "status")
	Mesa.fill(true)
	Mesa.draw(0)
	return [MUiKit.el("div", "juego", MUiKit.el("p", "pot", Iconos.el("moneda", "bronce"), JS.s(keep) + " de plata en la mesa" if bet else "Sin apuesta"), c2, say, box)]


# Rehace los botones; conserva el foco si el botón sigue ahí
static func fill(first = null):
	if not box:
		return
	var was = Dom.activeElement.dataset.get("id") if Dom.activeElement and box.contains(Dom.activeElement) else null
	say.textContent = msg
	var _t
	if over != null:
		var _f_off = func():
			Mesa.on = false
			Menus.render()
		_t = [
		[
			"Otra ronda", func(): return Mesa.again(),
			{
				icon = "moneda", kind = "main",
				off = "No te queda para otra" if base > Campana.S.get("silver", NAN) else "La casa no puede cubrir eso" if base > bank else "",
			 },
		],
		["Cambiar de juego", _f_off, { icon = "atras" }],
	]
	else:
		_t = g.acts.call(Mesa)
	var A = _t
	box.className = "acts " + ("" if over != null else (g.get("cls") if g.get("cls") else ""))
	Kit.mute = true
	var _f = func(_p = null):
		var txt = JS.at(_p, 0)
		var fn = JS.at(_p, 1)
		var o = JS.at(_p, 2)
		if o == null:
			o = {}
		var b = Kit.btn(JS.g(o, "kind") if JS.g(o, "kind") else "side", txt, func(_x2 = null): fn.call(), JS.une([{"snd": ""}, JS.dic(o)]))
		b.dataset.id = JS.g(o, "id") if JS.g(o, "id") else txt
		if JS.g(o, "dis"):
			b.disabled = true
		return b
	JS.v(box.replaceChildren, A.map(_f).duplicate())
	var _t2 = JS.busca(box.children.duplicate(), func(q = null): return JS.eq(q.dataset.get("id"), was) and not q.disabled)
	var b = _t2 if _t2 else box.querySelector("button:not(:disabled)")
	if b and (first or was != null):
		b.focus({ preventScroll = true })
	Kit.mute = false

static func pon(txt = null):
	Mesa.msg = txt
	Mesa.fill()

static func again():
	var n = base
	Mesa.on = false
	Mesa.begin(id, n)
	Sonido.play("moneda")


# veces: por cuánto se multiplica lo apostado
static func end(k = null, txt = null):
	if over != null:
		return
	Mesa.keep = 0
	var S = Campana.S
	var n = floori(bet * k + 0.5)
	var net = n - bet
	var pay = bet + min(net, bank) if net > 0 else n
	S.silver = S.get("silver") + pay
	S.banca = MWorld.clamp(bank - (pay - bet), 0, 5000)
	Mesa.over = { k = k, net = pay - bet }
	var won = k > 1
	if won:
		Perfil.add("gana:" + JS.s(id))
		Perfil.add("plataganada", max(0, pay - bet))
	Sonido.play("moneda" if won else "papel" if k == 1 else "nope")
	if won:
		Sonido.play("learn")
	Logros.did("mesa", { id = id, won = won, k = k, net = pay - bet, bank = S.get("banca") })
	Perfil.save()
	Campana.save()
	var sum = "" if not bet else " Ganas " + JS.s(pay - bet) + "." if pay > bet else " Recuperas lo tuyo." if pay == bet else " Pierdes " + JS.s(bet - pay) + "."
	Mesa.pon(txt + sum)
	if Juego.mode == "menu":
		var _t = box.querySelector("button")
		if _t != null:
			_t.focus({ preventScroll = true })
	var _t2 = Dom.id("menuPurse").firstChild
	if _t2 != null:
		_t2.replaceWith(Kit.stat("moneda", "bronce", JS.s(S.get("silver")) + " de plata"))


# Levantarse a mitad: lo que hay en la mesa se queda en la mesa
static func quit():
	if not on:
		return
	if not over != null and bet:
		Interfaz.say("Lo que había en la mesa se queda en la mesa")
	Mesa.on = false
	Mesa.g = null
	Mesa.over = null

static func draw(dt = null):
	if not on or not c or not x:
		return
	Mesa.t += dt
	var g2 = x
	var W2 = W
	var H2 = H
	Mesa.cloth(g2, W2, H2)
	if not over != null and g.get("step"):
		JS.v(g.step, [dt, Mesa])
	if g != null:
		JS.v(g.draw, [g2, t, Mesa])

static func cloth(g2 = null, W2 = null, H2 = null):
	if not bg:
		var _d = MArtPixel.mkCanvas(W2, H2)
		var c2 = _d[0]
		var q = _d[1]
		var r = MArtPixel.seeded(8)
		MArtPixel.R(q, 0, 0, W2, H2, MArtPalette.PAL.wood[1])
		MArtPixel.R(q, 6, 6, W2 - 12, H2 - 12, MArtPalette.PAL.ink)
		MArtPixel.R(q, 8, 8, W2 - 16, H2 - 16, "#1f3326")
		for i in 700:
			MArtPixel.R(q, 8 + r.call() * (W2 - 18), 8 + r.call() * (H2 - 17), 2, 1, "#1a2c20" if r.call() < 0.5 else "#264030")
		MArtPixel.D(q, 40, 30, 11, "#182a1e")
		MArtPixel.D(q, 40, 30, 9, "#1f3326")
		MArtPixel.R(q, 220, 110, 20, 3, "#2a1b16")
		Mesa.bg = c2
	g2.drawImage(bg, 0, 0)

static func deck():
	var d = []
	for s in 4:
		for n in range(1, 11):
			d.append({ s = s, n = n })
	var i = d.size() - 1
	while i > 0:
		var j = int(JS.azar() * (i + 1))
		var _d = [JS.at(d, j), JS.at(d, i)]
		JS.put(d, i, _d[0])
		JS.put(d, j, _d[1])
		i -= 1
	return d

static func card(g2 = null, x2 = null, y = null, c2 = null, back = null):
	x2 = x2
	y = y
	MArtPixel.R(g2, x2 - 1, y - 1, 28, 40, MArtPalette.PAL.ink)
	if back:
		MArtPixel.R(g2, x2, y, 26, 38, MArtPalette.PAL.crimson[1])
		for i in 5:
			for j in 7:
				if (i + j) % 2:
					MArtPixel.R(g2, x2 + 3 + i * 4, y + 4 + j * 4, 4, 4, MArtPalette.PAL.crimson[2])
		return
	MArtPixel.R(g2, x2, y, 26, 38, MArtPalette.PAL.bone[4])
	MArtPixel.R(g2, x2 + 1, y + 1, 24, 36, "#f2e6c4")
	var C = JS.at(["#c98a1c", "#a81d2a", "#35506e", "#4d6a30"], c2.get("s"))
	var k = c2.get("n")
	Pix.text(g2, "A" if k == 1 else JS.s(k) if k < 8 else JS.g("SCR", k - 8), x2 + 3, y + 3, C)
	var _f_m = func(a = null, b = null):
		if c2.get("s") == 0:
			MArtPixel.D(g2, a, b, 3, C)
			MArtPixel.D(g2, a, b, 1, "#f2e6c4")
		elif c2.get("s") == 1:
			MArtPixel.P(g2, C, [a - 3, b - 3, a + 4, b - 3, a + 2, b + 1, a - 1, b + 1])
			MArtPixel.R(g2, a, b, 1, 4, C)
			MArtPixel.R(g2, a - 2, b + 3, 5, 1, C)
		elif c2.get("s") == 2:
			MArtPixel.R(g2, a, b - 4, 1, 8, C)
			MArtPixel.R(g2, a - 2, b + 1, 5, 1, C)
		else:
			MArtPixel.L(g2, a - 2, b + 3, a + 2, b - 3, 2, C)
	var m = _f_m
	if k > 7:
		MArtPixel.R(g2, x2 + 8, y + 10, 13, 22, C)
		MArtPixel.D(g2, x2 + 14, y + 13, 4, "#d8a070")
		MArtPixel.R(g2, x2 + 10, y + 7, 9, 3, "#c98a1c" if k == 10 else MArtPalette.PAL.ink)
		if k == 9:
			MArtPixel.R(g2, x2 + 9, y + 26, 12, 3, MArtPalette.PAL.wood[3])
		m.call(x2 + 20, y + 32)
	else:
		var q = JS.at([
			[], [[0, 0]], [[0, -9], [0, 9]], [[0, -10], [0, 0], [0, 10]], [[-5, -7], [5, -7], [-5, 7], [5, 7]], [[-5, -8], [5, -8], [0, 0], [-5, 8], [5, 8]],
			[[-5, -9], [5, -9], [-5, 0], [5, 0], [-5, 9], [5, 9]], [[-5, -9], [5, -9], [-5, 0], [5, 0], [-5, 9], [5, 9], [0, -4]],
		], k)
		for _d in q:
			var a2 = _d[0]
			var b2 = _d[1]
			m.call(x2 + 14 + a2, y + 21 + b2)

static func die(g2 = null, x2 = null, y = null, n = null, on2 = null, tint = null):
	x2 = x2
	y = y
	MArtPixel.R(g2, x2 - 1, y - 1, 24, 24, MArtPalette.PAL.ember[3] if on2 else MArtPalette.PAL.ink)
	MArtPixel.R(g2, x2, y, 22, 22, tint if tint else "#e9dcb4")
	MArtPixel.R(g2, x2, y + 19, 22, 3, "#0004" if tint else "#b9a878")
	if not n:
		return Pix.text(g2, "?", x2 + 9, y + 8, MArtPalette.PAL.ink)
	var p = {
		"1": [[0, 0]], "2": [[-1, -1], [1, 1]], "3": [[-1, -1], [0, 0], [1, 1]], "4": [[-1, -1], [1, -1], [-1, 1], [1, 1]],
		"5": [[-1, -1], [1, -1], [0, 0], [-1, 1], [1, 1]], "6": [[-1, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [1, 1]],
	}.get(str(n))
	for _d in p:
		var a = _d[0]
		var b = _d[1]
		MArtPixel.R(g2, x2 + 9 + a * 6, y + 9 + b * 6, 4, 4, MArtPalette.PAL.crimson[3] if n == 1 else MArtPalette.PAL.ink)

static func roll():
	return int(1 + JS.azar() * 6)

static func _estrena(id2 = null):
	var k = JS.k(id2)
	var J: Dictionary = MCampaignCantina.JUEGOS.get(k)
	if not _limpias.has(k): _limpias[k] = J.duplicate(true)
	var L: Dictionary = _limpias[k]
	for c in J.keys():
		if not L.has(c): J.erase(c)
		elif not J[c] is Callable: J[c] = L[c].duplicate(true) if L[c] is Array or L[c] is Dictionary else L[c]
	return J
