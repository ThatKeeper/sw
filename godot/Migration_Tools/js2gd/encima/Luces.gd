static func cast(x = null, y = null, max_ = null, n2 = null, at = null):
	var g = Mundo.grid
	var m = map
	var Q: int = MArtScenery.Q
	var MW: int = MWorld.MW
	var MH: int = MWorld.MH
	var solido = MWorld.SOLID
	var px := float(x)
	var py := float(y)
	var tope := float(max_)
	var c0 := floori(px / Q)
	var r0 := floori(py / Q)
	var dentro: bool = c0 >= 0 and r0 >= 0 and c0 < MW and r0 < MH and solido[g[r0 * MW + c0]]
	for i in int(n2):
		var a: float = (i + 0.5) / n2 * TAU
		var dx := cos(a)
		var dy := sin(a)
		var sx := 1 if dx > 0 else -1
		var sy := 1 if dy > 0 else -1
		var ix := absf(1.0 / dx) * Q
		var iy := absf(1.0 / dy) * Q
		var c := c0
		var r := r0
		var tx := ((c + 1) * Q - px if dx > 0 else px - c * Q) / absf(dx)
		var ty := ((r + 1) * Q - py if dy > 0 else py - r * Q) / absf(dy)
		var d := 0.0
		var fuera := not dentro
		while d < tope:
			if tx < ty:
				d = tx
				tx += ix
				c += sx
			else:
				d = ty
				ty += iy
				r += sy
			if c < 0 or r < 0 or c >= MW or r >= MH:
				d = tope
				break
			var k: int = g[r * MW + c]
			if not solido[k] or k == MWorld.GATE: fuera = true
			elif fuera: break
		m[at + i] = minf(d, tope)
	if Perfiles.now.get("oc"):
		for q in tapas:
			Luces.tapa(q, x, y, max_, n2, at)

static func pack(cam = null):
	if buf == null:
		Luces.buf = JS.f32(N * 12)
	var o = buf
	var n2 = Perfiles.now.get("rays")
	var sh = Perfiles.now.get("sh")
	Luces.tapas = Destrozos.tapas() if Perfiles.now.get("oc") else []
	Luces.V = JS.s(Materia.version) + "|" + (JS.s(Destrozos.firma) if Perfiles.now.get("oc") else "")
	Luces.used = {}
	fresh.clear()
	Luces.all = false
	var cx: float = cam.x
	var cy: float = cam.y
	var i := 0
	for l in list:
		var fila = -1
		if sh and l.sh:
			fila = Luces.shadow(l, n2)
			used[fila] = true
		o[i] = l.x - cx
		o[i + 1] = l.y - cy
		o[i + 2] = l.r
		o[i + 3] = l.z
		for j in 3: o[i + 4 + j] = l.c[j] * l.k
		o[i + 7] = l.k
		o[i + 8] = fila
		o[i + 9] = l.cono if l.cono != null else 0
		o[i + 10] = l.vol if l.vol != null else 0
		o[i + 11] = fmod(l.x * 0.013 + l.y * 0.007, 6.28)
		i += 12
	return list.size()

