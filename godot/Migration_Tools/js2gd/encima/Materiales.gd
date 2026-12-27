static func type(g = null, txt = null, x = null, y = null, _p = null):
	if _p == null: _p = {}
	txt = Idioma.t(JS.s(txt))
	var s: int = int(_p.get("size", 16))
	var font: String = _p.get("font", "Rye")
	var align: String = _p.get("align", "center")
	var weight: String = JS.s(_p.get("weight", ""))
	var tope: float = _p.get("max", 999)
	var F := func(n: int) -> String: return weight + " " + str(n) + "px \"" + font + "\", \"IM Fell English\", serif"
	while Letras.ancho(Letras.lee(F.call(s)), txt) > tope and s > 6: s -= 1
	var w := ceili(Letras.ancho(Letras.lee(F.call(s)), txt)) + 6
	var h := ceili(s * 1.6)
	var c: El = Dom.createElement("canvas")
	c.width = w
	c.height = h
	var q: Lienzo = c.getContext("2d")
	q.font = F.call(s)
	q.textBaseline = "middle"
	q.fillText(txt, 3, h / 2.0)
	var d := q.img.get_data()
	var k := Color.html(_p.get("col", "#2c1a13"))
	for i in range(0, d.size(), 4):
		if d[i + 3] > 105:
			d[i] = k.r8
			d[i + 1] = k.g8
			d[i + 2] = k.b8
			d[i + 3] = 255
		else: d[i + 3] = 0
	q.pon(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d))
	g.drawImage(c, floori((x - w / 2.0 if align == "center" else x - w if align == "right" else x) + 0.5), floori(y - h / 2.0 + 0.5))
	return w
