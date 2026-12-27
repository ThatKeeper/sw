class_name LienzoPantalla
extends Lienzo
## El mismo pincel que Lienzo, pero cada orden va directa a la tarjeta gráfica: es con lo que se dibuja la partida en cada fotograma.
## Pinta en la capa que diga «destino»; Compositor lo va cambiando (fondo, decorado, personajes, efectos, interfaz).

static var _mat := {}

var destino: RID ## lienzo o elemento padre
var _item: RID
var _usados: Array = []
var _libres: Array = []
var _modo := ""
var _xf_puesta := Transform2D()
var _orden := 0
var _suave := false
var ordenes := 0

func _notification(q: int) -> void:
	if q == NOTIFICATION_PREDELETE:
		for r in _usados: RenderingServer.free_rid(r)
		for r in _libres: RenderingServer.free_rid(r)

func talla(w: int, h: int) -> void:
	_an = w
	_al = h
	m = Transform2D()
	globalAlpha = 1.0
	globalCompositeOperation = "source-over"
var _an := 1
var _al := 1

static func _material(modo: String) -> RID:
	if _mat.has(modo): return _mat[modo].get_rid()
	var s := Shader.new()
	var mezcla: String = { "lighter": "blend_add", "multiply": "blend_mul", "destination-out": "blend_mix" }.get(modo, "blend_mix")
	s.code = "shader_type canvas_item; render_mode unshaded, %s;" % mezcla
	if modo == "multiply": s.code += " void fragment(){ COLOR = vec4(mix(vec3(1.0), COLOR.rgb, COLOR.a), 1.0); }"
	elif modo == "lighter": s.code += " void fragment(){ COLOR = COLOR; }"
	var t := ShaderMaterial.new()
	t.shader = s
	_mat[modo] = t
	return t.get_rid()

## Empieza un fotograma: todo lo del anterior se recicla
func empieza() -> void:
	for r in _usados:
		RenderingServer.canvas_item_clear(r)
		RenderingServer.canvas_item_set_parent(r, RID())
	for r in _copian: RenderingServer.canvas_item_set_copy_to_backbuffer(r, false, Rect2())
	_copian.clear()
	_libres.append_array(_usados)
	_usados.clear()
	_item = RID()
	_orden = 0
	ordenes = 0
	m = Transform2D()
	_pila.clear()
	globalAlpha = 1.0
	globalCompositeOperation = "source-over"
## Desde aquí se dibuja en otro sitio
func hacia(d: RID) -> void:
	destino = d
	_item = RID()

func _pon() -> RID:
	if not _item.is_valid() or _modo != globalCompositeOperation or _suave != imageSmoothingEnabled:
		if _libres.is_empty(): _item = RenderingServer.canvas_item_create()
		else: _item = _libres.pop_back()
		_usados.append(_item)
		RenderingServer.canvas_item_set_parent(_item, destino)
		_orden += 1
		RenderingServer.canvas_item_set_draw_index(_item, _orden)
		_modo = globalCompositeOperation
		_suave = imageSmoothingEnabled
		RenderingServer.canvas_item_set_material(_item, RID() if _modo == "source-over" else _material(_modo))
		RenderingServer.canvas_item_set_default_texture_filter(_item, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR if _suave else RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
		_xf_puesta = Transform2D()
	if _xf_puesta != m:
		RenderingServer.canvas_item_add_set_transform(_item, m)
		_xf_puesta = m
	ordenes += 1
	return _item

func fillRect(x, y, w, h) -> void:
	var c: Color
	if fillStyle is String:
		c = _colores[fillStyle] if _colores.has(fillStyle) else color(fillStyle)
	else:
		var i: Image = fillStyle.pinta(Rect2i(0, 0, int(w), int(h)))
		RenderingServer.canvas_item_add_texture_rect(_pon(), Rect2(x, y, w, h), ImageTexture.create_from_image(i).get_rid(), false, Color(1, 1, 1, globalAlpha))
		return
	if globalAlpha < 1.0: c.a *= globalAlpha
	if c.a > 0.0: RenderingServer.canvas_item_add_rect(_pon(), Rect2(x, y, w, h), c)

func clearRect(_x, _y, _w, _h) -> void: pass

func drawImage(c, a, b, w = null, h = null, x = null, y = null, dw = null, dh = null) -> void:
	if c == null: return
	if c == Vista.artC:
		if self == Vista.G: _espejo(Rect2(a, b, w, h), Rect2(x, y, dw, dh))
		else: RenderingServer.canvas_item_add_texture_rect(_pon(), Rect2(a, b, w, h), Composicion.pantalla.get_texture().get_rid(), false)
		return
	var t: Texture2D = c.textura()
	if t == null: return
	var k := Color(1, 1, 1, globalAlpha)
	if x != null:
		var q := Rect2(x, y, dw, dh)
		if dw == 0 or dh == 0 or w == 0 or h == 0: return
		RenderingServer.canvas_item_add_texture_rect_region(_pon(), q, t.get_rid(), Rect2(a, b, w, h), k, false, false)
	else: RenderingServer.canvas_item_add_texture_rect(_pon(), Rect2(a, b, c.width if w == null else w, c.height if h == null else h), t.get_rid(), false, k)

func directo() -> Image: return null
func textura() -> Texture2D: return null
func fillText(t, x, y, _max = null) -> void:
	var f := Letras.lee(font)
	var c := color(fillStyle)
	c.a *= globalAlpha
	var w := Letras.ancho(f, str(t))
	if textAlign == "center": x -= w / 2.0
	elif textAlign == "right" or textAlign == "end": x -= w
	match textBaseline:
		"middle": y += Letras.medio(f)
		"top", "hanging": y += Letras.alto(f)
		"bottom": y -= Letras.bajo(f)
	f.f.draw_string(_pon(), Vector2(x, y), str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, f.z, c)
## Polígono suelto (abanicos, rayos)
func poligono(p: PackedVector2Array, c: Color) -> void:
	c.a *= globalAlpha
	RenderingServer.canvas_item_add_polygon(_pon(), p, PackedColorArray([c]))

## Enseña un dibujo a través de un círculo tramado, como si lo alumbraran
static var _asoma: ShaderMaterial
func asoma(c: El, x: int, y: int, r: int, k: float) -> void:
	if _asoma == null:
		_asoma = ShaderMaterial.new()
		_asoma.shader = load("res://shaders/asoma.gdshader")
	var L = c.brillo
	_asoma.set_shader_parameter("por", L[0] if L else Vector3.ONE)
	_asoma.set_shader_parameter("mas", L[1] if L else Vector3.ZERO)
	var i := _otro(_asoma.get_rid())
	var t := c.textura()
	var z := Vector2(t.get_size())
	var a := Vector2(x, y)
	var b := a + Vector2(r, r) * 2.0
	var q: float = r / 256.0
	RenderingServer.canvas_item_add_polygon(i, PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]), PackedColorArray([Color(0, 0, q, k), Color(1, 0, q, k), Color(1, 1, q, k), Color(0, 1, q, k)]), PackedVector2Array([a / z, Vector2(b.x, a.y) / z, b / z, Vector2(a.x, b.y) / z]), t.get_rid())
	_item = RID()
## Un elemento aparte con su propio material
func _otro(mat: RID) -> RID:
	_item = RID()
	var i := _pon()
	RenderingServer.canvas_item_set_material(i, mat)
	return i

## Un trozo de lo ya pintado, llevado a otro sitio: temblores del aire y acercamientos
static var _reflejo: ShaderMaterial
func _espejo(de: Rect2, a: Rect2) -> void:
	if _reflejo == null:
		_reflejo = ShaderMaterial.new()
		_reflejo.shader = Shader.new()
		_reflejo.shader.code = "shader_type canvas_item; render_mode unshaded, blend_disabled; uniform sampler2D pantalla : hint_screen_texture, filter_nearest, repeat_disable; void fragment(){ COLOR = vec4(textureLod(pantalla, UV, 0.0).rgb, 1.0); }"
	var i := _otro(_reflejo.get_rid())
	var z := Vector2(Vista.artC.width, Vista.artC.height)
	RenderingServer.canvas_item_set_copy_to_backbuffer(i, true, Rect2())
	_copian.append(i)
	RenderingServer.canvas_item_add_polygon(i, PackedVector2Array([a.position, Vector2(a.end.x, a.position.y), a.end, Vector2(a.position.x, a.end.y)]), PackedColorArray([Color.WHITE]),
		PackedVector2Array([de.position / z, Vector2(de.end.x, de.position.y) / z, de.end / z, Vector2(de.position.x, de.end.y) / z]), Composicion._negro.get_rid())
	_item = RID()
var _copian := []
