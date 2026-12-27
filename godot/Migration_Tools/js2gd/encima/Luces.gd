static var _rayos := {} ## número de rayos -> [dx, dy, 1/|dx|, 1/|dy|] de cada uno
static var _muro := PackedByteArray() ## 1 donde la luz no pasa
static var _muro_v = null
static func cast(x = null, y = null, max_ = null, n2 = null, at = null):
	var MW: int = MWorld.MW
	var MH: int = MWorld.MH
	if _muro_v != V or _muro.size() != MW * MH:
		_muro_v = V
		_muro.resize(MW * MH)
		var g = Mundo.grid
		var solido = MWorld.SOLID
		for i in MW * MH: _muro[i] = 1 if solido[g[i]] and g[i] != MWorld.GATE else 0
	var muro := _muro
	var R = _rayos.get(n2)
	if R == null:
		R = PackedFloat64Array()
		for i in int(n2):
			var a: float = (i + 0.5) / n2 * TAU
			R.append_array([cos(a), sin(a), 1.0 / absf(cos(a)), 1.0 / absf(sin(a))])
		_rayos[n2] = R
	var rayos: PackedFloat64Array = R
	var Q: int = MArtScenery.Q
	var px := float(x)
	var py := float(y)
	var tope := float(max_)
	var c0 := floori(px / Q)
	var r0 := floori(py / Q)
	var dentro: bool = c0 >= 0 and r0 >= 0 and c0 < MW and r0 < MH and MWorld.SOLID[Mundo.grid[r0 * MW + c0]]
	var der := (c0 + 1) * Q - px
	var izq := px - c0 * Q
	var baj := (r0 + 1) * Q - py
	var sub := py - r0 * Q
	var total := MW * MH
	var fila := PackedFloat32Array()
	fila.resize(int(n2))
	for i in int(n2):
		var j := i * 4
		var ax := rayos[j + 2]
		var ay := rayos[j + 3]
		var ix := ax * Q
		var iy := ay * Q
		var sx := -1
		var tx := izq * ax
		if rayos[j] > 0.0:
			sx = 1
			tx = der * ax
		var sr := -MW
		var ty := sub * ay
		if rayos[j + 1] > 0.0:
			sr = MW
			ty = baj * ay
		var c := c0
		var f := r0 * MW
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
				f += sr
			if c < 0 or f < 0 or c >= MW or f >= total:
				d = tope
				break
			if muro[f + c]:
				if fuera: break
			else: fuera = true
		fila[i] = d if d < tope else tope
	var m = map
	for i in fila.size(): m[at + i] = fila[i]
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


static func tapa(q = null, x = null, y = null, max_ = null, n2 = null, at = null):
	var px := float(x)
	var py := float(y)
	var tope := float(max_)
	var n: int = n2
	var x0: float = q[0]
	var y0: float = q[1]
	var x1: float = q[2]
	var y1: float = q[3]
	if x0 - px > tope or px - x1 > tope or y0 - py > tope or py - y1 > tope or px > x0 - 4 and px < x1 + 4 and py > y0 - 4 and py < y1 + 4: return
	var c := atan2((y0 + y1) / 2.0 - py, (x0 + x1) / 2.0 - px)
	var half := 0.0
	for e in [Vector2(x0, y0), Vector2(x1, y0), Vector2(x0, y1), Vector2(x1, y1)]:
		var d := absf(atan2(e.y - py, e.x - px) - c)
		if d > PI: d = TAU - d
		half = maxf(half, d)
	var m = map
	var rayos: PackedFloat64Array = _rayos[n2]
	for j in range(floori((c - half) / TAU * n), ceili((c + half) / TAU * n) + 1):
		var i := posmod(j, n)
		var dx := rayos[i * 4]
		var dy := rayos[i * 4 + 1]
		if dx == 0.0: dx = 1.0e-6
		if dy == 0.0: dy = 1.0e-6
		var ax := (x0 - px) / dx
		var bx := (x1 - px) / dx
		var ay := (y0 - py) / dy
		var by := (y1 - py) / dy
		var near := maxf(minf(ax, bx), minf(ay, by))
		var far := minf(maxf(ax, bx), maxf(ay, by))
		if far > maxf(0.0, near): m[at + i] = minf(m[at + i], near + (far - near) * 0.35)
