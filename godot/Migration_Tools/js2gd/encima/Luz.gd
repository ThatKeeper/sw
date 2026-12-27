static func disc(r = null, col = null):
	# círculo con caída en bandas y trama, para que la luz también sea pixel art
	var key := str(r) + str(col)
	var m: Dictionary = halos if col else masks
	if m.has(key): return m[key]
	var R := int(r)
	var W := ceili(r * 2)
	var k := Color.html(col) if col else Color.WHITE
	var B: Array = MArtScenery.BAYER
	var c := Hornos.lamina(W, W, func(y: int) -> PackedByteArray:
		var d := PackedByteArray()
		d.resize(W * 4)
		for x in W:
			var v: float = 1.0 - sqrt((x - R) * (x - R) + (y - R) * (y - R)) / r
			if v <= 0.0: continue
			d[x * 4] = k.r8
			d[x * 4 + 1] = k.g8
			d[x * 4 + 2] = k.b8
			d[x * 4 + 3] = int(mini(4, floori(v * 5 + B[(y & 3) * 4 + (x & 3)] / 16.0)) / 4.0 * 255)
		return d)
	m[key] = c
	return c

static func reveal(g = null, x = null, y = null, r = null, k = null):
	r = maxi(16, floori(r / 16.0 + 0.5) * 16)
	if r <= 256: g.asoma(Scenery.lit, floori(x - r + 0.5), floori(y - r + 0.5), r, k)

## Cómo se enciende el decorado bajo un farol: sobreexponer con un color (color-dodge) y sumarle otro. Por canal: mín(1, v · x + suma)
static func brillo(a, b) -> Array:
	var c := Color.html(a)
	var d := Color.html(b)
	return [Vector3(1.0 / (1.0 - c.r), 1.0 / (1.0 - c.g), 1.0 / (1.0 - c.b)), Vector3(d.r, d.g, d.b)]
