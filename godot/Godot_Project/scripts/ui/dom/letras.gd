class_name Letras
extends RefCounted
## Tipografías. «v-kalam» es assets/fuentes/kalam.woff2; si falta un signo se busca en las de reserva.

const DIR := "res://assets/fuentes/"
const NOMBRES := { "Rye": "rye", "IM Fell English": "im-fell-english", "Georgia": "im-fell-english", "serif": "im-fell-english", "sans-serif": "zilla-slab", "monospace": "special-elite", "Courier New": "special-elite", "cursive": "kalam" }
static var _f := {}
static var _l := {}
static var _w := {}

static func fuente(familia: String, peso := 400, cursiva := false) -> Font:
	var k := familia + str(peso) + str(cursiva)
	if _f.has(k): return _f[k]
	var lista: Array[Font] = []
	for n in familia.split(","):
		n = n.strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
		var a: String = NOMBRES.get(n, n.trim_prefix("v-"))
		var q = _abre(a)
		if q and not q in lista: lista.append(q)
	for a in ["im-fell-english", "zilla-slab", "special-elite"]:
		var q = _abre(a)
		if q and not q in lista: lista.append(q)
	var r: Font = lista[0] if lista else ThemeDB.fallback_font
	var v := FontVariation.new()
	v.base_font = r
	var resto: Array[Font] = []
	resto.assign(lista.slice(1))
	resto.append(ThemeDB.fallback_font)
	v.fallbacks = resto
	if peso >= 600: v.variation_embolden = 0.7
	if cursiva: v.variation_transform = Transform2D(Vector2(1, 0.2), Vector2(0, 1), Vector2.ZERO)
	_f[k] = v
	return v
static func _abre(a: String):
	var d := DIR + a + ".woff2"
	return load(d) if ResourceLoader.exists(d) else null

static func ancho_t(c: Computo, t: String) -> float:
	var f := c.fuente()
	var z := c.cuerpo_i()
	var q = _w.get(f)
	if q == null: q = _w.get_or_add(f, {})
	q = q.get_or_add(z, {})
	var r = q.get(t)
	if r == null:
		if q.size() > 6000: q.clear()
		r = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
		q[t] = r
	return r

# ---- Letra de los lienzos: «700 34px Rye, serif» ----
static func lee(t: String) -> Dictionary:
	if _l.has(t): return _l[t]
	var i := t.find("px")
	var a := t.substr(0, i).split(" ", false)
	var r := { z = maxi(1, int(a[-1].to_float() + 0.5)), f = fuente(t.substr(i + 2).strip_edges(), 700 if "bold" in a or "700" in a else 400, "italic" in a) }
	_l[t] = r
	return r
static func ancho(f: Dictionary, t: String) -> float: return f.f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, f.z).x
static func alto(f: Dictionary) -> float: return f.f.get_ascent(f.z)
static func bajo(f: Dictionary) -> float: return f.f.get_descent(f.z)
static func medio(f: Dictionary) -> float: return (f.f.get_ascent(f.z) - f.f.get_descent(f.z)) / 2.0

## Escribe sobre una imagen, letra a letra, sacando cada una del atlas de la fuente
static func pinta(img: Image, f: Dictionary, t: String, m: Transform2D, p: Vector2, c: Color) -> void:
	var ts := TextServerManager.get_primary_interface()
	var s := ts.create_shaped_text()
	ts.shaped_text_add_string(s, t, f.f.get_rids(), f.z, f.f.get_opentype_features())
	var x := m.origin.x + p.x * m.x.x
	var y := m.origin.y + p.y * m.y.y
	for g in ts.shaped_text_get_glyphs(s):
		if g.font_rid.is_valid() and g.index:
			var z := Vector2i(f.z, 0)
			ts.font_render_glyph(g.font_rid, z, g.index)
			var r: Rect2 = ts.font_get_glyph_uv_rect(g.font_rid, z, g.index)
			var n: int = ts.font_get_glyph_texture_idx(g.font_rid, z, g.index)
			if n >= 0 and r.size.x > 0:
				var at: Image = ts.font_get_texture_image(g.font_rid, z, n)
				var q := at.get_region(Rect2i(r))
				if q.get_format() != Image.FORMAT_RGBA8: q.convert(Image.FORMAT_RGBA8)
				var d := q.get_data()
				for i in range(0, d.size(), 4):
					d[i] = c.r8
					d[i + 1] = c.g8
					d[i + 2] = c.b8
					d[i + 3] = int(d[i + 3] * c.a)
				q = Image.create_from_data(q.get_width(), q.get_height(), false, Image.FORMAT_RGBA8, d)
				var o: Vector2 = ts.font_get_glyph_offset(g.font_rid, z, g.index)
				var tam: Vector2 = ts.font_get_glyph_size(g.font_rid, z, g.index)
				if Vector2i(tam) != q.get_size() and tam.x >= 1 and tam.y >= 1: q.resize(int(tam.x), int(tam.y), Image.INTERPOLATE_BILINEAR)
				img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(floori(x + g.offset.x + o.x + 0.5), floori(y + g.offset.y + o.y + 0.5)))
		x += g.advance * g.repeat
	ts.free_rid(s)
