class_name Principal
extends Node
## Lo primero que se pone en marcha. Monta la interfaz, prepara las tablas del juego paso a paso y luego lleva el compás:
## relojes, fotograma de partida, interfaz y presentación.

signal listo
static var yo: Principal
var _paso := 0
var _en_marcha := false
var escala := 1.0 ## píxeles de ventana por unidad de interfaz
var _lienzo: CanvasLayer
var _interfaz: Node2D
var _telon: CanvasLayer ## el dibujo de arranque, hasta que haya algo que enseñar
var _cuadros := 0
var _escena: Node2D ## la partida, ampliada a la ventana

func _ready() -> void:
	yo = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	_escena = Node2D.new()
	_escena.name = "Partida"
	add_child(_escena)
	_lienzo = CanvasLayer.new()
	_lienzo.layer = 10
	add_child(_lienzo)
	_interfaz = Node2D.new()
	_lienzo.add_child(_interfaz)
	get_window().size_changed.connect(_mide)
	_mide()
	Dom.monta(_interfaz.get_canvas_item())
	Vista._arranca()
	Composicion.monta(self)
	Sonido._arranca()
	Vista.screenG.hacia(_escena.get_canvas_item())
	_telon = CanvasLayer.new()
	_telon.layer = 100
	var fondo := ColorRect.new()
	fondo.color = ProjectSettings.get_setting("application/boot_splash/bg_color")
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dibujo := TextureRect.new()
	dibujo.texture = load("res://assets/icono/arranque.png")
	dibujo.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	dibujo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(dibujo)
	_telon.add_child(fondo)
	add_child(_telon)

var _alto := 0.0 ## para probar: puntos de alto
func _mide() -> void:
	var t := Vector2(get_window().size)
	if t.x < 8 or t.y < 8: return
	escala = 1.0
	if Navegador.tactil: # como un teléfono en el navegador: unos 400 puntos de alto en el móvil y hasta 760 en una tableta
		var pulgadas := minf(t.x, t.y) / maxf(72.0, DisplayServer.screen_get_dpi()) if _alto <= 0.0 else 0.0
		escala = maxf(1.0, minf(t.x, t.y) / (_alto if _alto > 0.0 else clampf(pulgadas * 150.0, 400.0, 760.0)))
	Equipo.bordes(escala)
	_interfaz.scale = Vector2.ONE * escala
	Dom.ventana_mide(t.x / escala, t.y / escala, escala)
	if _en_marcha:
		MUi.mide()
		Dom.ventana.dispatchEvent(Evento.new("resize"))

func _process(dt: float) -> void:
	if not _en_marcha:
		_arranca()
		return
	JS.late(dt)
	JS.cuadro()
	_encaja()
	Dom.cuadro()
	Sonido.cuadro(dt)
	if _telon:
		_cuadros += 1
		if _cuadros > 2:
			_telon.queue_free()
			_telon = null

## El lienzo de la partida mide un múltiplo entero del dibujo; aquí se ajusta al hueco de la ventana
func _encaja() -> void:
	var k: float = Vista.w * Vista.s / Vista.dpr * escala / maxf(1.0, Vista.cv.width)
	_escena.scale = Vector2(k, k)

func _arranca() -> void:
	var t := Time.get_ticks_msec()
	while _paso < ArranqueDatos.PASOS and Time.get_ticks_msec() - t < 30:
		ArranqueDatos.paso(_paso)
		_paso += 1
	if _paso < ArranqueDatos.PASOS: return
	print_verbose("tablas listas a los %d ms" % Time.get_ticks_msec())
	var t0 := Time.get_ticks_msec()
	Equipo.arranca()
	MUi.boot()
	Sonido.init()
	print_verbose("arranque: %d ms" % (Time.get_ticks_msec() - t0))
	_en_marcha = true
	JS.setTimeout(Equipo.avisa, 1500)
	listo.emit()

## Se va del juego. Todo lo guardado ya está en disco (cada escritura cierra su archivo), así que termina el proceso de golpe:
## Godot 4.7.2 corrompe su memoria al destruir las funciones anónimas de tantos guiones enlazados entre sí, y la salida normal acababa en un aviso de fallo.
func sale(codigo := 0) -> void:
	_en_marcha = false
	set_process(false)
	AudioServer.set_bus_mute(0, true)
	if codigo: printerr("salida ", codigo)
	print("adiós")
	if OS.get_name() in ["iOS", "Web"]: get_tree().quit(codigo)
	else: OS.kill(OS.get_process_id())

func _input(e: InputEvent) -> void:
	if _en_marcha: Entrada.suceso(e, escala)

func _notification(q: int) -> void:
	match q:
		NOTIFICATION_WM_CLOSE_REQUEST:
			if _en_marcha: Campana.save()
			sale()
		NOTIFICATION_APPLICATION_PAUSED: if _en_marcha: Entrada.se_va(true)
		NOTIFICATION_APPLICATION_RESUMED: if _en_marcha: Entrada.vuelve()
		NOTIFICATION_APPLICATION_FOCUS_OUT: if _en_marcha: Entrada.se_va(false)
		NOTIFICATION_WM_GO_BACK_REQUEST: if _en_marcha: Entrada.atras()
