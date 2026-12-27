class_name MUi
extends RefCounted
## Textos de la partida (HTML), avisos, guía de recarga y arranque. El arma, la salud y la mira se dibujan en el lienzo (js/art/hud.js).
# Procede de js/ui.js



static func _arranca():
	Interfaz._arranca()
	_paso_13378()
	_paso_13423()
	_paso_13498()
	_paso_13539()
	_paso_13618()
	_paso_13720()
	_paso_13816()
	_paso_13861()
	_paso_13909()
	JS.addEventListener("beforeunload", func(): return Campana.save())
	JS.addEventListener("pagehide", func(): return Campana.save())
	_paso_14089()


static func pieza(id = null):
	return Dom.getElementById(id)

static func _paso_13378():
	var _o = Dom.id("menuBack")
	_o.onclick = func(): return Menus.close()

static func _paso_13423():
	var _o = Dom.id("talk")
	_o.onclick = _f

static func _paso_13498():
	var _o = Dom.id("finGo")
	_o.onclick = func(): return Finale.end()

static func _paso_13539():
	var _o = Dom.id("quit")
	_o.onclick = _f_2

static func _paso_13618():
	var _o = Dom.id("restart")
	_o.onclick = _f_3
	var _o2 = Dom.id("again")
	_o2.onclick = Dom.id("restart").onclick
	var _o3 = Dom.id("play")
	_o3.onclick = Dom.id("again").onclick

static func _paso_13720():
	var _o = Dom.id("retry")
	_o.onclick = _f_4

static func _paso_13816():
	var _o = Dom.id("retreat")
	_o.onclick = func(): return Campana.retreat()

static func _paso_13861():
	var _o = Dom.id("resume")
	_o.onclick = func(): return Juego.togglePause()

static func _paso_13909():
	var _t = JS.num(Almacen.lee("seis-tumbas-mejor"))
	Juego.best = _t if _t else 0

static func _paso_14089():
	if Juego.best:
		var _o = Dom.id("best")
		_o.textContent = "Tu mejor marca: oleada " + JS.s(Juego.best)

## Arranque: carga los dibujos, levanta el mundo y pone la portada. Cede un fotograma entre tareas para que la barra de carga avance.
static func boot():
	Recursos.load()
	Materiales.boot()
	Mundo.build()
	Juego.player = Jugador.new(33 * MWorld.T - 24, 22 * MWorld.T)
	Tactil.boot()
	Nube.boot()
	Opciones.load()
	Pintor.boot()
	Covers.pon()
	Sonido.theme = Sonido.menu
	rotulos()
	for b in Dom.querySelectorAll("[data-icon]"):
		b.prepend(Iconos.el(b.dataset.get("icon"), b.dataset.get("tone") if b.dataset.get("tone") else "bronce"))
	Dom.body.classList.add("ready")
	Interfaz.mode("title")
	JS.requestAnimationFrame(func(t = null): return Juego.loop(t))
	Nube.start()

static func _f(e = null):
	if not JS.metodo(JS.g(e, "target"), "closest", ["button"]):
		Dialogo.tap()

static func _f_2():
	if Juego.camp:
		Campana.save()
	Juego.toTitle()

static func _f_3():
	Sonido.init()
	Juego.start(0)

static func _f_4():
	Sonido.init()
	if Juego.camp:
		Campana.respawn()
	else:
		Juego.start(Juego.wave)

## Los letreros pintados; se rehacen al cambiar de idioma
static func rotulos() -> void:
	Interfaz.paint("logo1", "DEADWOOD", 74, MArtPalette.PAL.bone[4], MArtPalette.PAL.sand[3], 4)
	Interfaz.paint("logo2", "GOSPEL", 74, MArtPalette.PAL.bone[4], MArtPalette.PAL.crimson[3], 4)
	Interfaz.paint("pauseT", "Pausa", 40, MArtPalette.PAL.bone[4], MArtPalette.PAL.sand[3])
	Interfaz.paint("deadT", "Has caído", 48, MArtPalette.PAL.crimson[4], MArtPalette.PAL.crimson[2])
	for c in Dom.querySelectorAll("canvas[data-word]"):
		var w = Rotulos.dame(c.dataset.get("word"), 40, MArtPalette.PAL.bone[4], { low = MArtPalette.PAL.sand[3], th = 3 })
		c.width = w.width
		c.height = w.height
		c.style.setProperty("--w", w.width)
		c.setAttribute("role", "img")
		c.setAttribute("aria-label", c.dataset.get("word"))
		c.getContext("2d").drawImage(w, 0, 0)

## La ventana cambia de tamaño
static func mide() -> void:
	if not Dom.body.classList.contains("ready") or not Dom.innerWidth or not Dom.innerHeight:
		return
	Pintor.resize()
	if Juego.mode != "title":
		Juego.snapCam()
	else:
		Covers.resize()
