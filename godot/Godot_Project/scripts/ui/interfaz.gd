class_name Interfaz
extends RefCounted
## Textos de la partida (HTML), avisos, guía de recarga y arranque. El arma, la salud y la mira se dibujan en el lienzo (js/art/hud.js).
# «UI» en js/ui.js

static var cache = {}
static var goalMode = 1
static var goalAt = -99
static var hintTimer
static var placeAt
static var newsQ
static var newsOn
static var goalTold
static var jotAt
static var jots
static var coins
static var moneyAt
static var goalSeen
static var guideAt


static func _arranca():
	pass


static func pon(id = null, v = null):
	if not JS.eq(cache.get(id), v):
		cache[id] = v
		var _o = Dom.id(id)
		_o.textContent = v

static func cls(id = null, c = null, on = null):
	var k = (id + ".") + c
	if not JS.eq(cache.get(k), on):
		cache[k] = on
		Dom.id(id).classList.toggle(c, on)

static func mode(m = null):
	Dom.body.dataset.mode = m
	if Juego.camp and m != "title":
		Dom.body.dataset.camp = 1
	else:
		Dom.body.dataset.erase("camp")
	if m == "title":
		Portada.show()
	Dom.body.dataset.erase("opts")
	if m != "menu":
		Fogata.on = false
	Dom.id("caption").classList.remove("on")
	if m == "pause":
		var _o = Dom.id("restart")
		_o.hidden = not not Juego.camp
		var gu = Dom.id("guarda")
		if gu:
			gu.hidden = not Juego.camp or not not Trial.on != null
		var _o2 = Dom.id("retreat")
		_o2.hidden = not Juego.camp or Campana.one("prologo") and not Trial.on != null
		if Juego.camp:
			var _o3 = Dom.id("retreat").querySelector(".lbl")
			_o3.textContent = "Dejar la prueba" if Trial.on != null else "Volver a Seis Tumbas" if JS.eq(JS.g(Campana.exitTo, "room"), "seis") else "Volver a la última vela"
		var _o4 = Dom.id("pauseWhere")
		_o4.textContent = JS.une_txt(JS.llenos([Campana.room.get("name"), MCampaignCamp.ZONES.get(Campana.room.get("zone")), Cielo.text()]), ", ") if Juego.camp else "Modo Oleadas"
		if Asist.on:
			var _o5 = Dom.id("pauseWhere")
			_o5.textContent += ". Modo asistido"
		JS.v(Dom.id("pauseHelp").replaceChildren, Teclas.help().duplicate())
	if m == "dead" and Juego.camp:
		var _o6 = Dom.id("deadInfo")
		_o6.textContent = MWorld.pick([
			"La tierra ya te conoce. Te devuelve.", "Seis años de práctica y todavía duele.", "Vuelves a la última vela. Lo que llevabas, lo llevas.",
			"Nadie muere del todo. Es el problema, de hecho.",
		])
		var _o7 = Dom.id("retry").querySelector(".lbl")
		_o7.textContent = "Levantarse"
		var _o8 = Dom.id("retry")
		_o8.hidden = false
		var _o9 = Dom.id("again")
		_o9.hidden = true
		Dom.id("retry").focus({ preventScroll = true })
		return
	var _o10 = Dom.id("again")
	_o10.hidden = false
	if m == "dead":
		var _o11 = Dom.id("deadInfo")
		_o11.textContent = "Caíste en la oleada " + JS.s(Juego.wave) + ". Enemigos abatidos: " + JS.s(Juego.kills) + "." if Juego.wave else "La práctica también muerde: cuidado con los barriles."
		var _o12 = Dom.id("retry").querySelector(".lbl")
		_o12.textContent = "Repetir la oleada " + JS.s(Juego.wave)
		var _o13 = Dom.id("retry")
		_o13.hidden = not Juego.wave
	var b = { fin = "finGo", pause = "resume", dead = "retry" if Juego.wave else "again" }.get(m)
	if b:
		Dom.id(b).focus({ preventScroll = true })
	elif m != "menu" and m != "talk" and m != "title":
		if Dom.activeElement != null:
			Dom.activeElement.blur()

static func toast(a = null, b = ""):
	if b == null:
		b = ""
	Interfaz.paint("toastA", a, 34, MArtPalette.PAL.bone[4], MArtPalette.PAL.sand[3])
	var _o = Dom.id("toastB")
	_o.textContent = b
	var t = Dom.id("toast")
	t.classList.remove("on")
	t.classList.add("on")

# Rótulos en píxeles sobre un lienzo; el texto queda accesible en aria-label
static func paint(id = null, txt = null, size = null, hi = null, low = null, th = 3):
	if th == null:
		th = 3
	var c = Dom.id(id)
	if JS.eq(c.dataset.get("txt"), JS.s(txt) + hi):
		return
	c.dataset.txt = JS.s(txt) + hi
	c.set_meta("rotulo", [id, txt, size, hi, low, th])
	c.setAttribute("aria-label", Idioma.t(JS.s(txt)))
	if not JS.t(txt):
		c.height = 1
		c.width = 1
		return
	var w = Rotulos.dame(txt, size, hi, { low = low, th = th })
	c.width = w.width
	c.height = w.height
	c.style.setProperty("--w", w.width)
	c.getContext("2d").drawImage(w, 0, 0)

# --- Campaña ---
static func say(s = null):
	Interfaz.hint(s)
	JS.clearTimeout(hintTimer)
	Interfaz.hintTimer = JS.setTimeout(func(): return Interfaz.hint(""), 1900)

static func replay(id = null):
	var t = Dom.id(id)
	t.classList.remove("on")
	t.classList.add("on")

static func place(a = null, b = null):
	Interfaz.paint("placeA", a, 36, MArtPalette.PAL.bone[4], MArtPalette.PAL.sand[3])
	var _o = Dom.id("placeB")
	_o.textContent = b
	Dom.id("toast").classList.remove("on")
	Interfaz.placeAt = JS.ahora()
	Interfaz.replay("place")

static func news(a = null, b = null, c = null):
	var _t = newsQ
	if not _t != null:
		Interfaz.newsQ = []
		_t = newsQ
	var q = _t
	q.append([a, b, c])
	if not newsOn:
		Interfaz.nextNews()

static func nextNews():
	var n = newsQ.pop_front()
	Interfaz.newsOn = not not n
	if not n:
		return
	var a = JS.at(n, 0)
	var b = JS.at(n, 1)
	var c = JS.at(n, 2)
	var fin = JS.prueba(JS.re("cumplid|cerrad", "i"), a)
	var file = JS.prueba(JS.re("xpediente", ""), a)
	Dom.id("news").replaceChildren(Iconos.el("sello" if fin else "carpeta" if file else "encargo", "sangre" if fin else "tinta"), MUiKit.el("div", "", MUiKit.el("b", "", a), MUiKit.el("span", "", b), MUiKit.el("small", "", c if c else "")))
	Dom.id("news").classList.toggle("fin", fin)
	if Juego.camp and Campana.S != null and Missions.text(Chron.track) == b:
		Interfaz.goalTold = b
	Interfaz.replay("news")
	Sonido.play("uiSello" if fin else "uiCarpeta" if file else "uiHoja")
	JS.setTimeout(func(): return Interfaz.nextNews(), 2600 if newsQ.size() else 4600)

# Lo que Sexto apunta sobre la marcha: una sola nota aunque lleguen varias cosas a la vez
static func jot(list = null):
	var L = list.filter(func(f = null): return not JS.eq(JS.at(f, 0), "misiones"))
	if not L.size():
		return
	var box = Dom.id("jot")
	var now = JS.ahora()
	if now - (jotAt if jotAt else -10000) > 4200:
		Interfaz.jots = []
	jots.append_array(L)
	Interfaz.jotAt = now
	var cut = JS.reves(jots.slice(-3))
	var more = jots.size() - cut.size()
	box.replaceChildren(Iconos.el("pluma", "hueso"), JS.v(MUiKit.el, ["div", "", MUiKit.el("b", "", "Expedientes" if jots.all(func(f = null): return JS.eq(JS.at(f, 0), "papeles")) else "Cuaderno", Kit.kbd("KeyN" if jots.all(func(f = null): return JS.eq(JS.at(f, 0), "papeles")) else "KeyJ"))] + cut.map(func(f = null): return MUiKit.el("span", "", JS.at(f, 1))) + [MUiKit.el("small", "", "y " + JS.s(more) + " más") if more > 0 else null]))
	Interfaz.replay("jot")
	Sonido.play("uiPluma")

static func weapon(k = null):
	Interfaz.say(MConfig.WEAPON.get(JS.k(k)).get("name"))

static func coin(n = null):
	Interfaz.coins = { n = (coins.get("n") if coins != null and Juego.time - coins.get("t", NAN) < 2 else 0) + n, t = Juego.time }

static func boss(e = null, name = null, sub = null):
	Hud.boss = { e = e, name = name, sub = sub, v = 0 } if e else null
	if e:
		Dom.id("place").classList.remove("on")
		Interfaz.toast("", sub)

# Con quién, con qué o adónde: la frase cambia con el objeto, igual que el dibujo
static func verb(o = null):
	var t = Campana.label(o)
	if o.get("k") == "npc":
		return ["Saludar" if MDataGente.NPC.get(o.get("id")).get("look").get("dog") else t, JS.at(JS.corta(MDataGente.NPC.get(o.get("id")).get("name"), ","), 0)]
	if o.get("k") == "door":
		return [t, MRooms.ROOMS.get(o.get("id")).get("name")]
	if o.get("k") == "lock":
		return ["Abrir", ""] if Campana.has_(JS.at(o.get("arg"), 0)) else ["Mirar", "Cerrado"]
	if o.get("k") == "doc":
		return ["Releer", JS.at(MDataTextos.DOCS.get(o.get("id")), 0)] if Campana.S.get("docs").has(o.get("id")) else [t, ""]
	if o.get("k") == "juegos":
		return [t, "La mesa del fondo"]
	return [t, ""]

static func camp():
	var S = Campana.S
	var near = null if Ojo.on else Campana.near
	var o = (((near.get("id") + near.get("k")) + JS.s(Mando.on)) + JS.s(Tactil.on)) + JS.s(Interfaz.verb(near)) if near != null else ""
	var b = Dom.id("prompt")
	if cache.get("prompt") != o:
		cache.prompt = o
		b.className = "play-only"
		if near != null:
			var _d = Hud.sign_(near)
			var ic = _d[0]
			var tone = _d[1]
			var _d2 = Interfaz.verb(near)
			var v = JS.at(_d2, 0)
			var what = JS.at(_d2, 1)
			b.replaceChildren(Iconos.el(ic, tone), Kit.kbd("KeyE"), MUiKit.el("span", "", MUiKit.el("b", "", v), MUiKit.el("small", "", what) if JS.t(what) else what))
			b.dataset.kind = tone
			b.className = "play-only on"
	if near != null and Tactil.on:
		b.style.transform = ""
	elif near != null:
		var k = Vista.s / JS.num(Vista.dpr)
		var up = float(JS.num(Hud.sign_(near)[2])) / MArtPixel.A
		var w = b.offsetWidth / 2.0
		var x = MWorld.clamp((near.get("x", NAN) - Juego.cam.get("x", NAN)) * k, w + 12, Dom.innerWidth - w - 12)
		var y = MWorld.clamp((near.get("y", NAN) - Juego.cam.get("y", NAN) - up) * k, 90, Dom.innerHeight - 40)
		b.style.transform = "translate(" + JS.s(floori(x + 0.5)) + "px, " + JS.s(floori(y + 0.5)) + "px) translate(-50%, -100%)"
	# Bolsa: sale al cobrar, al pagar y en los sitios donde se gasta
	var key = (JS.s(S.get("silver")) + "|") + JS.s(S.get("souls"))
	if cache.get("money") != key:
		if cache.get("money") != null:
			Interfaz.moneyAt = Juego.time
		cache.money = key
		var _o = Dom.id("silver")
		_o.textContent = S.get("silver")
		var _o2 = Dom.id("souls")
		_o2.textContent = S.get("souls")
	var c = "+" + JS.s(coins.get("n")) if coins != null and Juego.time - coins.get("t", NAN) < 2.5 else ""
	Interfaz.pon("gain", c)
	Interfaz.cls("purse", "on", Juego.time - (moneyAt if moneyAt != null else -99) < 5 or not not Campana.room.get("town") or not not Campana.room.get("inside"))
	Interfaz.pon("timer", Trial.on.label.call() if Trial.on != null else (Campana.timer.get("label") + ": ") + JS.s(ceili(Campana.timer.get("t", NAN))) if Campana.timer != null else "")
	Interfaz.pon("crono", Crono.text)
	Interfaz.pon("split", Crono.cut)
	Interfaz.cls("split", "late", not Crono.ahead)
	Interfaz.cls("timer", "late", not not Campana.timer != null and Campana.timer.get("t", NAN) < 10)
	# Encargo que se sigue: aparece al cambiar o al llegar a otro sitio y se retira solo
	var m = Chron.track
	var g = "" if Missions.done(m) else Missions.text(m)
	if cache.get("goal") != g + m.get("id"):
		cache.goal = g + m.get("id")
		Interfaz.goalSeen = Juego.time
		JS.v(Dom.id("goal").replaceChildren, ([Iconos.el("estrella" if m.get("main") else "encargo", "bronce"), MUiKit.el("div", "", MUiKit.el("b", "", m.get("title")), MUiKit.el("span", "", g))] if g else []).duplicate())
	if goalAt > (goalSeen if goalSeen != null else -99) + 40:
		Interfaz.goalSeen = goalAt
	if goalSeen > Juego.time or Dom.id("place").classList.contains("on") and JS.ahora() - placeAt < 3300:
		Interfaz.goalSeen = Juego.time
	var f = not not Juego.fighting
	Interfaz.cls("goal", "on", not not g and not f and goalMode > 0 and (goalMode == 2 or Juego.time - goalSeen < 7 and Juego.time > goalSeen and not (newsOn and goalTold == g)))
	if not JS.eq(cache.get("fight"), f):
		cache.fight = f
		if f:
			Dom.body.dataset.fight = 1
		else:
			Dom.body.dataset.erase("fight")

static func hint(s = null):
	Interfaz.pon("hint", s)

static func gunEvent(ev = null):
	# explica solo los errores, junto con una sacudida del tambor
	var _t = { carabina = "Sin balas: {Mouse2} para cargar", recortada = "Sin cartuchos: ábrela con {KeyR}", fusil = "Sin balas: mantén {KeyR} y pulsa {KeyE}" }.get(Juego.player.gun.kind)
	var m = {
		needBolt = "Mantén {KeyR} para abrir el cerrojo", jam = "Demasiado pronto: la palanca se ha trabado", fumble = "Demasiado rápido: se cayó la bala",
		blocked = "Hay casquillos dentro: expúlsalos con {KeyE}", needOpen = "El tambor está cerrado: ábrelo con {KeyR}",
		dry = _t if _t else "Sin balas: abre el tambor con {KeyR}",
	 }.get(ev)
	if not m:
		return
	Hud.jolt = 4
	Interfaz.guideAt = Juego.time
	if ev == "fumble" or ev == "jam":
		Mando.buzz(0.5, 70)
	Interfaz.hint(Teclas.text(m))
	JS.clearTimeout(hintTimer)
	Interfaz.hintTimer = JS.setTimeout(func(): return Interfaz.hint(""), 1100)

# Guía de recarga: cuatro casillas en columna, en el orden en que se hacen. Cada arma pone sus dibujos y sus verbos.
# [dibujo, verbo, tecla, se puede, es lo que toca, avance de 0 a 1, cuenta]
static func steps(g = null):
	var K = g.kind
	var open = g.state == "open"
	var half = g.state == "opening"
	var shut = g.state == "closed"
	var E = g.count(MRevolver.EMPTY)
	var S = g.count(MRevolver.SPENT)
	var full = g.loaded == g.cap
	var n = JS.s(g.loaded) + " de " + JS.s(g.cap)
	var seat = 0 if g.fumbleT > 0 else MWorld.clamp(g.since / g.seatEnd, 0, 1)
	var sw = g.t / MConfig.CFG.gun.swing if half else 1 if open else 0
	var cl = g.t / MConfig.CFG.gun.swing if g.state == "closing" else 0
	if K == "carabina":
		var L = MConfig.WEAPON.carabina.lever
		return [
			null, ["mecanismo", "Palanca", "KeyE", g.lever > 0, not not g.inLever, MWorld.clamp(g.leverT / L, 0, 1) if g.lever > 0 else 0, ""],
			["cargar", "Cargar", "Mouse2", E > 0, E > 0 and g.loaded < 3, seat, n], null,
		]
	if K == "recortada":
		return [
			["abrir", "Quebrar", "KeyR", shut, shut and not g.loaded, sw, ""], null,
			["cartucho", "Cargar", "Mouse2", open and E > 0, open and E > 0, seat if open else 0, n], ["cerrar", "Cerrar", "KeyR", open, open and full, cl, ""],
		]
	if K == "fusil":
		return [
			["cerrojo", "Mantener", "KeyR", not open, not open and g.nextLive() < 0, 1 if open else 0, ""],
			[
				"peine", "Peine entero", "KeyE", open and E > 0, open and g.loaded < 3 and not g.clipT, 1 - g.clipT / MConfig.WEAPON.fusil.clip if g.clipT > 0 else 0,
				"",
			],
			["cargar", "Una bala", "Mouse2", open and E > 0, false, seat if open else 0, n],
			["cerrar", "Soltar", "KeyR", open, not not g.inBolt and not g.busy, MWorld.clamp(g.t / g.W[0], 0, 1) if open and not g.busy else 0, ""],
		]
	return [
		["abrir", "Soltar" if g.state == "latched" else "Abrir", "KeyR", shut or g.state == "latched", shut and not g.loaded or g.state == "latched", sw, ""],
		["expulsar", "Expulsar", "KeyE", open and S > 0, open and S > 0, 1 - g.ejectT / MConfig.CFG.gun.eject if g.ejectT > 0 else 0, JS.s(S) if S else ""],
		["cargar", "Cargar", "Mouse2", open and E > 0, open and E > 0 and not S, seat if open else 0, n],
		["cerrar", "Cerrar", "KeyR", open, open and full, cl, ""],
	]

static func guide(g = null):
	var want = JS.gt(Hud.guide, 0) and (g.state != "closed" or g.loaded <= (1 if g.cap > 2 else 0) or g.lever > 0 or not Juego.camp and Juego.time < 20 or Juego.time - (guideAt if guideAt != null else -9) < 2)
	if g.state != "closed":
		Interfaz.guideAt = Juego.time
	Interfaz.cls("steps", "on", not not want)
	if not want:
		return
	var _l = Interfaz.steps(g)
	for i in _l.size():
		var s = _l[i]
		var id = "s" + JS.s(i + 1)
		var q = Dom.id(id)
		Interfaz.cls(id, "off", not s != null)
		if not s != null:
			continue
		var ic = JS.at(s, 0)
		var name = JS.at(s, 1)
		var code = JS.at(s, 2)
		var can = JS.at(s, 3)
		var now = JS.at(s, 4)
		var k = JS.at(s, 5)
		var n = JS.at(s, 6)
		var key = JS.une_txt([ic, name, code, now, Mando.on, can], ",")
		if not JS.eq(cache.get(id), key):
			cache[id] = key
			q.replaceChildren(Iconos.el("bala" if JS.eq(ic, "peine") else ic, "bronce" if now else "hueso" if can else "gris"), Kit.kbd(code), MUiKit.el("span", "lbl", name), MUiKit.el("b", "n"), MUiKit.el("i", "rail", MUiKit.el("i")))
			cache[id + "k"] = null
			cache[id + "n"] = null
		if not JS.eq(cache.get(id + "n"), n):
			cache[id + "n"] = n
			var _o = q.querySelector(".n")
			_o.textContent = n
		var w = floori(MWorld.clamp(k, 0, 1) * 20 + 0.5) * 5
		if not JS.eq(cache.get(id + "k"), w):
			cache[id + "k"] = w
			var _o2 = q.querySelector(".rail i").style
			_o2.width = JS.s(w) + "%"
		Interfaz.cls(id, "can", can)
		Interfaz.cls(id, "now", now)
	var hot = g.inRhythm and g.count(MRevolver.EMPTY) > 0
	Interfaz.cls("s3", "hot", not not hot)
	Interfaz.cls("s2", "hot", not not g.inLever)
	Interfaz.cls("s4", "hot", not not g.inBolt and not g.busy)

static func update():
	if Juego.mode == "title" or not Juego.player:
		return
	var g = Juego.player.gun
	Interfaz.guide(g)
	if cache.get("gunName") != g.kind + JS.s(g.loaded):
		cache.gunName = g.kind + JS.s(g.loaded)
		Dom.id("gunbox").setAttribute("aria-label", MConfig.WEAPON.get(g.kind).get("name") + ", " + JS.s(g.loaded) + " de " + JS.s(g.cap) + " balas")
	if Juego.camp:
		Interfaz.camp()
		Interfaz.pon("wave", "Toque " + JS.s(Juego.wave) + " de 3: quedan " + JS.s(Juego.enemies.size() + Juego.queue.size()) if Mundo.arena and Juego.fighting else "")
		return
	Interfaz.pon("wave", "Oleada " + JS.s(Juego.wave) + ": quedan " + JS.s(Juego.enemies.size() + Juego.queue.size()) if Juego.fighting else "Oleada " + JS.s(Juego.wave + 1) + " en " + JS.s(max(1, ceili(Juego.brk))) if Juego.wave else "Práctica")
	var top = Juego.rank == MGame.RANKS.size() - 1
	Interfaz.paint("rank", JS.at(MGame.RANKS, Juego.rank)[1], 26, MArtPalette.PAL.ember[4] if top else MArtPalette.PAL.bone[3], MArtPalette.PAL.ember[2] if top else MArtPalette.PAL.crimson[3], 2)

