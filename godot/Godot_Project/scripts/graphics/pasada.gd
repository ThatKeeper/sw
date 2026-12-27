class_name Pasada
extends SubViewport
## Una pasada de la composición: un sombreador que llena un destino. Se dibuja solo en los fotogramas en los que alguien la pide.

var mat: ShaderMaterial
var hoja: ColorRect
var _toca := false
var vez := -1 ## fotograma en el que se pidió

static func nueva(sombra: String, hdr := true) -> Pasada:
	var p := Pasada.new()
	p.name = sombra
	p.transparent_bg = true
	p.disable_3d = true
	p.gui_disable_input = true
	p.use_hdr_2d = hdr
	p.render_target_update_mode = SubViewport.UPDATE_DISABLED
	p.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	p.mat = ShaderMaterial.new()
	p.mat.shader = load("res://shaders/compo/%s.gdshader" % sombra)
	p.hoja = ColorRect.new()
	p.hoja.material = p.mat
	p.add_child(p.hoja)
	return p

func talla(w: float, h: float) -> Vector2:
	var t := Vector2i(maxi(2, roundi(w)), maxi(2, roundi(h)))
	if size != t:
		size = t
		hoja.size = t
		mat.set_shader_parameter("uMia", Vector2(t))
	return Vector2(t)

func pide(u: Dictionary, una_vez := false) -> Texture2D:
	for k in u: mat.set_shader_parameter(k, u[k])
	vez = Engine.get_process_frames()
	var q := SubViewport.UPDATE_ONCE if una_vez else SubViewport.UPDATE_ALWAYS
	if render_target_update_mode != q or una_vez: render_target_update_mode = q
	return get_texture()

## Lo que este fotograma no ha pedido nadie deja de gastar
func repasa() -> void:
	if vez != Engine.get_process_frames() and render_target_update_mode == SubViewport.UPDATE_ALWAYS:
		render_target_update_mode = SubViewport.UPDATE_DISABLED
