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

## Los letreros pintados; se rehacen al cambiar de idioma
static func rotulos() -> void:
	for k in ["logo1", "logo2", "pauseT", "deadT"]: Dom.id(k).dataset.txt = ""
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
