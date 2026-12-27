class_name Dialogo
extends RefCounted
## Diálogos: recorre un guion (lista de pasos) y lo muestra en #talk. La partida se detiene mientras tanto.
# «Talk» en js/campaign/dialogo.js

static var q = []
static var who = null
static var then = null
static var full = ""
static var shown = 0
static var asking = null
static var speed = 1
static var plain = false
static var live
static var P
static var id
static var beat
static var wait
static var said


static func _arranca():
	pass


static func open(script = null, then2 = null, who2 = null):
	Dialogo.q = JS.lista(Pueblo.census() if JS.eq(script, "censo") else MDataHistoria.SCRIPTS.get(JS.k(script)) if JS.es_txt(script) else script)
	Dialogo.then = then2
	Dialogo.who = who2 if who2 else null
	Dialogo.asking = null
	Dialogo.live = true
	Juego.setMode("talk")
	Dialogo.next()

static func push(line = null):
	q.push_front(line)

static func jump(id2 = null):
	Dialogo.q = JS.lista(MDataHistoria.SCRIPTS.get(id2))

static func next():
	if not live:
		return
	while q.size():
		var s = q.pop_front()
		if JS.es_txt(s):
			return Dialogo.show(s)
		if JS.g(s, "who"):
			Dialogo.who = JS.g(s, "who")
		elif JS.g(s, "do"):
			if JS.g(s, "do") is Callable:
				JS.metodo(s, "do", [])
			else:
				Campana.pon(JS.g(s, "do"))
		elif JS.g(s, "give"):
			var g = Campana.give(JS.g(s, "give"), "dialogo_" + JS.s(who))
			Interfaz.say(JS.at(g, 0))
		elif JS.g(s, "cine"):
			var _f = func():
				Juego.setMode("talk")
				Dialogo.next()
			Cine.play(JS.g(s, "cine"), _f)
			return
		elif JS.g(s, "if") != null:
			JS.delante(q, JS.lista(JS.g(s, "then") if Campana.has_(JS.g(s, "if")) else (JS.g(s, "else") if JS.g(s, "else") != null else [])))
		elif JS.g(s, "shop"):
			Dialogo.close(false)
			return Menus.shop(JS.g(s, "shop"))
		elif JS.g(s, "ask") != null:
			return Dialogo.ask(JS.g(s, "ask"))
		if not live:
			return
	Dialogo.close(true)

static func close(back = null):
	Dialogo.live = false
	var t = then
	Dialogo.then = null
	if back and Juego.mode == "talk":
		Juego.setMode("play")
	Campana.save()
	if t:
		t.call()

static func show(s = null):
	s = Teclas.text(s)
	var who2 = MDataGente.NPC.get(JS.k(who)).get("name") if MDataGente.NPC.get(JS.k(who)) != null and who != "sign" else ""
	var kind = "npc"
	var m = JS.metodo(s, "match", [JS.re("^@(\\w+)\\|(.*)$", "s")])
	if m != null:
		who2 = MDataGente.NPC.get(JS.at(m, 1)).get("name")
		s = JS.at(m, 2)
	if JS.g(s, 0) == ">":
		who2 = "Sexto"
		kind = "me"
		s = JS.metodo(s, "slice", [1])
	elif JS.g(s, 0) == "*":
		who2 = "Letrero" if who == "sign" else ""
		kind = "narr"
		s = JS.metodo(s, "slice", [1])
	if kind == "npc" and not who2:
		kind = "narr"
	s = Idioma.t(s)
	Dialogo.full = s
	Dialogo.shown = 0
	var b = Dom.id("talk")
	b.dataset.kind = kind
	Interfaz.paint("talkWho", who2, 28, MArtPalette.PAL.crimson[4] if kind == "me" else MArtPalette.PAL.ember[3], MArtPalette.PAL.crimson[2] if kind == "me" else MArtPalette.PAL.sand[2])
	var _o = Dom.id("talkWho")
	_o.hidden = not who2
	Dom.id("talkAsk").replaceChildren()
	var _o2 = Dom.id("talkText")
	_o2.textContent = ""
	Dom.id("talkText").setAttribute("aria-label", s)
	var _o3 = Dom.id("talkMore")
	_o3.hidden = false
	Dialogo.asking = null
	Dialogo.portrait(who if kind == "npc" else "me" if kind == "me" else null)
	Retrato.abre(kind, s)
	Dialogo.dress("me" if kind == "me" else (JS.at(m, 1) if m != null else who) if kind == "npc" else null)

static func ask(list = null):
	Dialogo.asking = list.filter(func(o = null): return not JS.t(JS.at(o, 2)) or Campana.has_(JS.at(o, 2)))
	var _o = Dom.id("talkMore")
	_o.hidden = true
	if JS.lt(shown, JS.len(full)):
		Dialogo.shown = JS.len(full)
		var _o2 = Dom.id("talkText")
		_o2.textContent = full
	var _f = func(o = null, i = null):
		var b = Dom.createElement("button")
		b.className = "k-link"
		b.append(MUiKit.el("kbd", "", JS.s(i + 1)), MUiKit.el("span", "lbl", JS.at(o, 0)))
		b.onclick = func(): return Dialogo.pick(i)
		return b
	JS.v(Dom.id("talkAsk").replaceChildren, JS.mapea(asking, _f).duplicate())
	Dom.id("talkAsk").firstChild.focus({ preventScroll = true })

static func pick(i = null):
	var o = JS.at(asking, i) if asking != null else asking
	if not o != null:
		return
	Dialogo.asking = null
	Sonido.play("marca", i)
	Dom.id("talkAsk").replaceChildren()
	var s = MDataHistoria.SCRIPTS.get(JS.k(JS.at(o, 1))) if JS.es_txt(JS.at(o, 1)) else JS.at(o, 1)
	JS.delante(q, JS.lista(s))
	Dialogo.next()

static func tap():
	if asking != null:
		return
	if JS.lt(shown, JS.len(full)):
		Dialogo.shown = JS.len(full)
		var _o = Dom.id("talkText")
		_o.textContent = full
	else:
		Dialogo.next()

static func update(dt = null):
	# letra a letra
	if Juego.mode != "talk" or JS.ge(shown, JS.len(full)):
		return
	var was = floori(shown)
	Dialogo.shown = min(JS.len(full), shown + dt * Dialogo.hold(dt))
	var n = floori(shown)
	if n == was:
		return
	var _o = Dom.id("talkText")
	_o.textContent = JS.metodo(full, "slice", [0, n])
	Dialogo.speak(was, n)

# Voz y letra de quien habla: tono, ritmo, canto y tipografía salen de js/data/voces.js
static func dress(id2 = null):
	Dialogo.P = JS.une([MDataVoces.VOZ_BASE, JS.dic(MDataVoces.VOCES.get(JS.k(id2)))]) if id2 else JS.une([MDataVoces.VOZ_BASE, {"cps": 62, "mute": true}])
	var P2 = P
	var t = Dom.id("talkText").style
	Dialogo.id = id2
	t.fontFamily = "" if JS.t(Dialogo.plain) or P2.get("font") == MDataVoces.VOZ_BASE.font else "\"v-" + P2.get("font") + "\", \"IM Fell English\", Georgia, serif"
	t.fontSize = "" if JS.t(Dialogo.plain) or P2.get("px") == 1 else JS.s(P2.get("px")) + "em"
	Dialogo.beat = 0
	Dialogo.wait = 0

static func hold(dt = null):
	if wait > 0 and JS.lt(Dialogo.speed, 9):
		Dialogo.wait -= dt
		return 0
	return P.get("cps", NAN) * JS.num(Dialogo.speed)

static func speak(from = null, to = null):
	# una sílaba por vocal; la frase sube en las preguntas, aprieta en los gritos y respira en las comas
	for i in range(from, to):
		var c = JS.g(full, i)
		var P2 = P
		if JS.prueba(JS.re("[.!?…]", ""), c) and not JS.prueba(JS.re("[.!?…]", ""), JS.g(full, i + 1) if JS.t(JS.g(full, i + 1)) else ""):
			Dialogo.wait = 0.16
		elif JS.prueba(JS.re("[,;:]", ""), c):
			Dialogo.wait = 0.08
		if P2.get("mute"):
			if JS.prueba(JS.re("\\S", ""), c) and i % 4 == 0:
				Sonido.play("pluma")
			continue
		var now = JS.ahora()
		if now < (said if said else 0) or JS.prueba(JS.re("[aeiouáéíóú]", "i"), JS.g(full, i - 1) if JS.t(JS.g(full, i - 1)) else ""):
			continue
		var rest = JS.metodo(full, "slice", [i])
		var stop = JS.metodo(rest, "search", [JS.re("[.!?…]", "")])
		var mark = JS.g(rest, stop)
		var end = 1 - stop / 14.0 if stop >= 0 and stop < 14 else 0
		var bend = 1 + sin(beat * 1.9 + JS.len(full)) * P2.get("sway", NAN) + (end * 0.24 if mark == "?" else 0.09 if mark == "!" else -end * 0.1)
		if Sonido.talk(id, c, bend):
			Dialogo.beat += 1
			Dialogo.said = now + 62

static func portrait(id2 = null):
	var c = Dom.id("talkFace")
	c.hidden = not id2
	if not id2:
		return
	if JS.eq(c.dataset.get("id"), id2):
		return
	c.dataset.id = id2
	c.width = 96
	c.height = 96
	var g = c.getContext("2d")
	g.imageSmoothingEnabled = false
	g.clearRect(0, 0, 96, 96)
	var spr = Vecinos.face(id2)
	if spr != null:
		g.drawImage(spr.get("c"), spr.get("x"), spr.get("y"), 48, 48, 0, 0, 96, 96)

