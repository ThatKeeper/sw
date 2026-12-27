class_name Retrato
extends RefCounted
# «Retrato» en js/campaign/encuadre.js

static var t = 0
static var gesto = ""
static var id = null
static var yo
static var key


static func _arranca():
	pass


# De lo que se está diciendo sale el gesto; los guiones no llevan anotaciones
static func lee(s = null):
	return "grito" if JS.prueba(JS.re("¡", ""), s) else "risa" if JS.prueba(JS.re("\\bja,? ja", "i"), s) else "duda" if JS.prueba(JS.re("…|\\.\\.\\.", ""), s) else "pregunta" if JS.prueba(JS.re("\\?", ""), s) else "pena" if JS.prueba(JS.re("muert|tumba|perd[ií]|llor|nunca|hijo", "i"), s) else ""

static func abre(kind = null, s = null):
	Retrato.gesto = Retrato.lee(s)
	Retrato.t = 0
	Retrato.yo = kind == "me"
	var b = Dom.id("talk")
	var o = Dom.id("talkOtro")
	var other = Dialogo.who if kind == "me" else "me" if kind == "npc" else null
	var ok = (other == "me" if other == "me" else Vecinos.face(other)) if other else other
	b.dataset.gesto = gesto
	o.hidden = not JS.t(ok)
	if JS.t(ok) and not JS.eq(o.dataset.get("id"), other):
		o.dataset.id = other
		Retrato.pinta(o, other, 0, 0, "")

static func pinta(c = null, id2 = null, f = null, dy = null, gesto2 = null):
	var spr = Vecinos.face(id2)
	if not spr != null:
		return
	if c.width != 96:
		c.height = 96
		c.width = 96
	var g = c.getContext("2d")
	g.imageSmoothingEnabled = false
	g.clearRect(0, 0, 96, 96)
	var tilt = { duda = 0.06, pregunta = -0.07, pena = 0.05, risa = -0.04 }.get(gesto2, 0)
	var z = 1.12 if gesto2 == "grito" else 1
	g.save()
	g.translate(48, 96)
	g.rotate(tilt)
	g.scale(z, z)
	g.translate(-48, -96 + dy)
	g.drawImage(spr.get("c"), spr.get("x"), spr.get("y"), 48, 48, 0, 0, 96, 96)
	g.restore()
	if gesto2 == "pena" or gesto2 == "duda":
		g.globalAlpha = 0.22
		g.globalCompositeOperation = "source-atop"
		MArtPixel.R(g, 0, 0, 96, 96, "#1c2348")
		g.globalCompositeOperation = "source-over"
		g.globalAlpha = 1

static func tick(dt = null):
	var c = Dom.id("talkFace")
	var id2 = c.dataset.get("id")
	if c.hidden or not JS.t(id2):
		return
	Retrato.t += dt
	var hablando = JS.lt(Dialogo.shown, JS.len(Dialogo.full)) and not Dialogo.wait > 0
	var calm = VFX.calm
	var beat = floori(t * 9) % 2 if hablando else 0
	var breath = floori(t * 1.3) % 2
	var dy = 0 if calm else -beat * 2 * (2 if gesto == "grito" else 1) if hablando else breath
	var key2 = JS.une_txt([id2, beat, dy, gesto, hablando], ",")
	if key2 == key:
		return
	Retrato.key = key2
	Retrato.pinta(c, id2, 0, dy, gesto)

# Señal sobre la cabeza del que tiene la palabra
static func marca(g = null, cam = null, t2 = null):
	if Juego.mode != "talk" or JS.eq(Dialogo.full, "") or not Juego.camp:
		return
	var me = JS.eq(Dom.id("talk").dataset.get("kind"), "me")
	var o = Juego.player if me else JS.busca(Mundo.objs, func(o2 = null): return o2.get("k") == "npc" and o2.get("id") == Dialogo.who and not o2.get("off"))
	if not o != null or JS.eq(Dom.id("talk").dataset.get("kind"), "narr"):
		return
	var L = {} if me else MDataGente.NPC.get(o.get("id")).get("look")
	var x = floori(o.get("x") * MArtPixel.A - cam.get("x", NAN) + 0.5)
	var y = floori(o.get("y") * MArtPixel.A - cam.get("y", NAN) - (58 if L.get("child") or L.get("dog") else 78) + 0.5)
	var n = floori(t2 * 6) % 3 if JS.lt(Dialogo.shown, JS.len(Dialogo.full)) else 2
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 13, y - 13, x + 13, y - 13, x + 13, y + 1, x + 4, y + 1, x, y + 7, x - 4, y + 1, x - 13, y + 1])
	MArtPixel.P(g, MArtPalette.PAL.crimson[3] if me else MArtPalette.PAL.bone[4], [x - 11, y - 11, x + 11, y - 11, x + 11, y - 1, x + 3, y - 1, x, y + 4, x - 3, y - 1, x - 11, y - 1])
	for i in range(n + 1):
		MArtPixel.R(g, x - 7 + i * 6, y - 7, 3, 3, MArtPalette.PAL.ink)

