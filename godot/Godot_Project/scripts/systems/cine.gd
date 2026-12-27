class_name Cine
extends RefCounted
# «Cine» en js/campaign/cine.js

static var on = null
static var off
static var i
static var back
static var g
static var shown
static var t
static var last


static func _arranca():
	pass


static func play(id = null, then = null):
	var c = MCampaignCine.CINES.get(JS.k(id))
	if not c != null or Cine.off:
		if then:
			then.call()
		return
	Cine.on = { id = id, shots = c.get("shots"), then = then }
	Cine.i = -1
	Cine.back = Juego.mode
	Entrada.clear()
	Juego.setMode("cine")
	if c.get("theme") and Sonido.scene:
		Sonido.scene({ theme = c.get("theme"), amb = "", raw = true })
	var k = Dom.id("cineArt")
	k.width = MCampaignCine.CW2
	k.height = MCampaignCine.CH2
	Cine.g = k.getContext("2d")
	g.imageSmoothingEnabled = false
	JS.v(Dom.id("cineKeys").replaceChildren, ([MUiKit.el("span", "", "Toca para seguir"), Kit.btn("side", "Saltar la escena", func(_x = null): return Cine.skip(), { snd = "uiAtras" })] if Tactil.on else [Teclas.text("{KeyE} seguir. Escape, saltar")]).duplicate())
	Cine.next()

static func next():
	if not on != null:
		return
	if i >= 0 and shown < Idioma.t(JS.at(on.get("shots"), i).get("txt")).length() and t > 0.15:
		Cine.shown = 10000
		Cine.paint()
		return
	Cine.i += 1
	if i >= on.get("shots").size():
		return Cine.end()
	Cine.t = 0
	Cine.shown = 0
	Cine.last = null
	var _o = Dom.id("cineText")
	_o.textContent = ""
	Dom.id("cineText").setAttribute("aria-label", Idioma.t(JS.at(on.get("shots"), i).get("txt")))

static func end():
	var o = on
	if not o != null:
		return
	Cine.on = null
	if Juego.camp and Campana.room != null:
		Sonido.scene(Campana.room)
	if Juego.mode == "cine":
		Juego.setMode("play")
	if o.get("then"):
		o.then.call()

static func skip():
	Cine.end()

static func key(c = null):
	if Juego.mode != "cine":
		return false
	if c == "Escape":
		Cine.skip()
	elif ["KeyE", "Enter", "Space", "Mouse0"].has(c):
		Cine.next()
	return true

static func paint():
	var s = JS.at(on.get("shots"), i)
	var n = min(Idioma.t(s.get("txt")).length(), floori(shown))
	if last != n:
		Cine.last = n
		var _o = Dom.id("cineText")
		_o.textContent = JS.trozo(Idioma.t(s.get("txt")), 0, n)

static func update(dt = null):
	if not on != null:
		return
	var s = JS.at(on.get("shots"), i)
	Cine.t += dt
	var was = floori(shown)
	Cine.shown += dt * 34
	if floori(shown) != was and was < Idioma.t(s.get("txt")).length() and was % 3 == 0:
		Sonido.play("pluma")
	Cine.paint()
	var g2 = g
	g2.setTransform(1, 0, 0, 1, 0, 0)
	g2.globalAlpha = 1
	JS.v(s.art, [g2, t, MWorld.clamp(float(t) / s.get("d", NAN), 0, 1)])
	g2.globalAlpha = 1
	if t < 0.7:
		Kine.dark(g2, 1 - t / 0.7)
	var left = s.get("d", NAN) + 0.6 - t
	if left < 0.6:
		Kine.dark(g2, 1 - left / 0.6)
	if left <= 0:
		Cine.shown = 10000
		Cine.next()

