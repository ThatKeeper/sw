static func makeEdge(col = null, size = null):
	# viñeta de tinta con borde de pincel irregular
	var w: int = Vista.artC.width
	var h: int = Vista.artC.height
	var k := Color.html(col)
	var tono := PackedByteArray([k.r8, k.g8, k.b8, 255]).decode_s32(0)
	var m: float = h * size
	var B: Array = MArtScenery.BAYER
	var tope := m + 13.0
	return Hornos.lamina(w, h, func(y: int) -> PackedByteArray:
		var d := PackedInt32Array()
		d.resize(w)
		var ey := minf(y * 1.2, (h - y) * 1.2)
		for x in w:
			var e := minf(minf(x, w - x), ey)
			if e > tope: continue
			var n := sin(x * 0.03 + y * 0.011) * 5 + sin(y * 0.047 - x * 0.013) * 5 + sin((x + y) * 0.2) * 1.5
			if (1 - (e + n) / m) * 24 > B[(y & 3) * 4 + (x & 3)] + 1: d[x] = tono
		return d.to_byte_array())
