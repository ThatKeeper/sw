static func skyBase(w = null, h = null):
	var b = skyMap
	if b != null and b.w == w and b.h == h: return b
	var W: int = w
	var alto: int = h
	var sx := W * 0.66
	var sy := alto * 0.27
	var H := alto * 0.66
	var B: Array = MArtScenery.BAYER
	var fila := func(y: int) -> Array:
		var v0 := PackedFloat32Array()
		var v1 := PackedFloat32Array()
		v0.resize(W)
		v1.resize(W)
		var dy := y - sy
		var u := y / H
		var base := pow(minf(1, u), 0.95) * 6.3 + 0.5
		var n0 := sin(y * 0.031) * 2.2
		var raya := 1.0 if (y >> 1) % 3 else 0.35
		var fb := (y & 3) * 4
		for x in W:
			var dx := x - sx
			var r := sqrt(dx * dx + dy * dy)
			var sun := maxf(0, 1 - r / (alto * 0.5))
			var v := base + sun * 2.4
			var k := sun
			if r > 60 and sin(atan2(dy, dx) * 64 + sin(r * 0.02) * 0.6) > 0.55:
				var f := maxf(0, 1 - r / (alto * 0.95))
				v += 0.55 * f
				k += 0.35 * f
			if u < 0.85: # nubes a rayas
				var cl := sin(x * 0.006 + n0) + sin(x * 0.017 + y * 0.05) * 0.6 + sin(y * 0.11 + x * 0.002) * 0.9
				if cl > 0.9: v -= minf(1.5, (cl - 0.9) * 1.5) * raya
			v0[x] = v + B[fb + (x & 3)] / 16.0
			v1[x] = k
		return [v0, v1]
	Scenery.skyMap = { w = w, h = h, f = Hornos.filas(alto, fila) }
	return skyMap

static func sky(w = null, h = null, pal = null, heat = null, sun = false):
	var F: Array = skyBase(w, h).f
	var cols := PackedByteArray()
	for q in pal:
		var k := Color.html(q)
		cols.append_array([k.r8, k.g8, k.b8, 255])
	var W: int = w
	var calor := float(heat)
	var tonos := cols.to_int32_array()
	var c := Hornos.lamina(W, h, func(y: int) -> PackedByteArray:
		var v0: PackedFloat32Array = F[y][0]
		var v1: PackedFloat32Array = F[y][1]
		var d := PackedInt32Array()
		d.resize(W)
		for x in W: d[x] = tonos[clampi(int(v0[x] + v1[x] * calor), 0, 7)]
		return d.to_byte_array())
	var g = c.getContext("2d")
	var sx = w * 0.66
	var sy = h * 0.27
	if sun:
		MArtPixel.star(g, pal[6], sx, sy, 54, 84, 26, 3)
		MArtPixel.D(g, sx, sy, 52, pal[7])
		MArtPixel.D(g, sx, sy, 47, "#ffffff")
		return c
	var hot = MArtPalette.PAL.ember if heat else [0, 0, MArtPalette.PAL.sand[3], MArtPalette.PAL.sand[4], MArtPalette.PAL.sand[5]]
	var hr = MArtPixel.seeded(9)
	MArtPixel.D(g, sx, sy, 40, hot[2] if heat else pal[6])
	MArtPixel.D(g, sx, sy, 36, hot[3] if heat else pal[7])
	MArtPixel.D(g, sx + 4, sy - 5, 26, hot[3 if heat else 4])
	for i in 46: # el humo pasa por delante
		var y = sy - 46 + i * 2
		var n = 40 + hr.call() * 90
		var x = sx - n * (0.3 + hr.call() * 0.5)
		if i % 5 < 3 or i > 24:
			g.globalAlpha = 0.35 + hr.call() * 0.5
			MArtPixel.R(g, x, y, n, 1 + (1 if hr.call() < 0.4 else 0), pal[4 if i > 24 else 5])
	g.globalAlpha = 1
	return c

## Banda de niebla tramada
static func niebla() -> El:
	var W: int = MArtScenery.SW
	var B: Array = MArtScenery.BAYER
	var k := Color.html(MArtPalette.PAL.sand[2])
	var tono := PackedByteArray([k.r8, k.g8, k.b8, 130]).decode_s32(0)
	return Hornos.lamina(W, 110, func(y: int) -> PackedByteArray:
		var d := PackedInt32Array()
		d.resize(W)
		var t := TAU / W
		var s := sin(y / 110.0 * PI)
		for x in W:
			var n := sin(x * t * 3 + y * 0.05) + sin(x * t * 7 - y * 0.03) * 0.7 + sin(x * t * 17) * 0.3
			if s * (0.55 + n * 0.28) * 16 > B[(y & 3) * 4 + (x & 3)] + 2: d[x] = tono
		return d.to_byte_array())
