class_name Luces
extends RefCounted
## GESTOR DE LUCES. Reúne las que ya existen en el juego (faroles, fuegos, balas, almas, fogonazos), descarta las que no llegan a la pantalla,
## se queda con las más importantes y calcula hasta dónde ve cada una. Las sombras son mapas polares: una fila de distancias por luz.
# «Luces» en js/gfx/luces.js

static var tapas = []
static var V = ""
static var list = []
static var temp = []
static var libre_ = []
static var hex = {}
static var N = 48
static var row = 0
static var rows
static var map = null
static var fresh = []
static var n
static var owner
static var all
static var used
static var buf


static var _rayos := {} ## número de rayos -> [dx, dy, 1/|dx|, 1/|dy|] de cada uno
static var _muro := PackedByteArray() ## 1 donde la luz no pasa
static var _muro_v = null


static func _arranca():
	rows = {}



# Luz que nace y se apaga: disparos, impactos, explosiones. x, y en unidades de juego; r en píxeles de arte
static func spark(x = null, y = null, r = null, col = null, k = 1, life = 0.12, vol = 0, cono2 = 0):
	if k == null:
		k = 1
	if life == null:
		life = 0.12
	if vol == null:
		vol = 0
	if cono2 == null:
		cono2 = 0
	if not Perfiles.on or not Perfiles.now.get("luz") or not MArtPalette.ART.flash:
		return
	var _t = libre_.pop_back()
	var l = _t if _t != null else {}
	l.x = x * MArtPixel.A
	l.y = y * MArtPixel.A
	l.r = r
	l.col = col
	l.k = k * Perfiles.power
	l["max"] = life
	l.life = life
	l.vol = vol
	l.cono = cono2
	temp.append(l)
	if temp.size() > 40:
		libre_.append(temp.pop_front())

static func tick(dt = null):
	var n2 = 0
	for l in temp:
		l.life = l.get("life") - dt
		if l.get("life", NAN) > 0:
			var _t = n2
			n2 += 1
			var _k = _t
			JS.put(temp, _k, l)
		else:
			libre_.append(l)
	temp.resize(n2)

static func clear():
	temp.clear()


# Color de la paleta convertido en color de luz: mismo tono, a plena potencia y en escala lineal
static func tint(h = null):
	var c = hex.get(JS.k(h))
	if not c != null:
		var q = MArtPixel.rgb(h)
		var m = JS.max_de(q + [1])
		hex[JS.k(h)] = q.map(func(v = null): return 0.1 + 0.9 * pow(float(v) / m, 1.35))
		c = hex.get(JS.k(h))
	return c

static func gather(cam = null, w = null, h = null, t = null):
	var L = list
	var now = Perfiles.now
	var title = Juego.mode == "title"
	var p = Juego.player
	var on = func(x = null, y = null, r = null): return JS.gt(x + r, JS.g(cam, "x")) and JS.lt(x - r, JS.g(cam, "x") + w) and JS.gt(y + r, JS.g(cam, "y")) and JS.lt(y - r, JS.g(cam, "y") + h)
	L.clear()
	var _f_add = func(x2 = null, y2 = null, r2 = null, col = null, k = null, o = null):
		if k > 0.02 and on.call(x2, y2, r2):
			var c = Luces.tint(col)
			L.append(JS.une([{"x": x2, "y": y2, "r": r2, "c": c, "k": k, "z": 0.55, "sh": 1, "vol": 0, "still": 0, "cono": 0}, o]))
	var add = _f_add
	var E = MArtPalette.PAL.ember
	var V2 = MArtPalette.PAL.violet
	# pantallas de chapa: alumbran hacia abajo
	var foco = ["hierro", "azulejo"].has(Decor.biome.get("style")) if Decor.biome != null else Decor.biome
	for l in JS.lista(Scenery.lamps):
		if JS.t(JS.g(l, "off")):
			continue
		var fl = 1 + sin(t * 9 + JS.num(JS.g(l, "i")) * 3) * 0.05 + sin(JS.num(JS.mas(t * 23, JS.g(l, "i")))) * 0.04
		var q = Anomalias.lampara(l, t)
		var k2 = 1.05 * fl * JS.num(JS.at(q, 0) if q != null else 1)
		var _t = JS.at(q, 1) if q != null else q
		var _t2 = _t if _t else JS.g(l, "col")
		var col2 = _t2 if JS.t(_t2) else E[2]
		var x3 = floori(JS.num(JS.mas(JS.g(l, "x"), JS.g(l, "dx") if JS.t(JS.g(l, "dx")) else 0)) * MArtPixel.A + 0.5)
		var y3 = floori(JS.num(JS.mas(JS.g(l, "y"), JS.g(l, "dy") if JS.t(JS.g(l, "dy")) else 0)) * MArtPixel.A + 0.5)
		var r3 = JS.num(JS.g(l, "r") if JS.t(JS.g(l, "r")) else 170) * 1.55
		if now.get("oc") and JS.g(l, "top") != null and foco:
			add.call(x3, y3, r3 * 1.45, col2, k2 * 1.25, { vol = 0.9, still = 1, cono = Luces.cono(PI / 2.0 - JS.num(JS.g(l, "dx") if JS.t(JS.g(l, "dx")) else 0) * 0.02, 0.62) })
			add.call(x3, y3, r3 * 0.6, col2, k2 * 0.6, { still = 1, vol = 0.3 })
		else:
			add.call(x3, y3, r3, col2, k2, { vol = 0.8, still = 1 })
	for _d in Decor.glows if Decor.glows != null else []:
		var x4 = _d[0]
		var y4 = _d[1]
		var r4 = _d[2]
		var col3 = _d[3]
		add.call(x4, y4, r4 * 1.7, col3, 0.8 + sin(t * 2.3 + x4) * 0.12, { vol = 0.4, still = 1 })
	for _d2 in Decor.fires if Decor.fires != null else []:
		var x5 = _d2[0]
		var y5 = _d2[1]
		add.call(x5 + sin(t * 17) * 1.5, y5 - 20, 280, E[2], 1.05 + sin(t * 13 + x5) * 0.14 + sin(t * 31) * 0.07, { vol = 0.9 })
	var last = null
	for _d3 in Decor.flames if Decor.flames != null else []:
		var x6 = _d3[0]
		var y6 = _d3[1]
		var q2 = _d3[2]
		if last != null and JS.hypot(x6 - JS.at(last, 0), y6 - JS.at(last, 1)) < 46:
			continue
		last = [x6, y6]
		add.call(x6, y6 - 8, 105, E[3], 0.55 + sin(t * 11 + q2) * 0.07, { sh = 1 if now.get("sh", NAN) > 2 else 0, still = 1 })
	for _d4 in Decor.hearts if Decor.hearts != null else []:
		var x7 = _d4[0]
		var y7 = _d4[1]
		add.call(x7, y7, 170, MArtPalette.PAL.crimson[4], 0.35 + pow(max(0, sin(t * 5)), 3) * 0.7, { still = 1 })
	var P = Materia.pools
	var hot = Materia.hot
	for q3 in P:
		var x0 = max(JS.g(q3, "x0"), JS.g(cam, "x") - 120)
		var x1 = min(JS.g(q3, "x1"), JS.g(cam, "x") + w + 120)
		var n2 = min(5, ceili((x1 - x0) / 190.0))
		for i in n2:
			add.call(floori(x0 + (x1 - x0) * (i + 0.5) / n2 + 0.5), JS.g(q3, "y") - 4, 190 if hot else 140, E[2] if hot else V2[3], (0.6 if hot else 0.4) + sin(t * 1.7 + i * 2 + JS.g(q3, "y")) * 0.08, { z = 0.35, vol = 0.6 if hot else 0.15 })
	if not title:
		for b in Juego.shots:
			if b.get("wait", NAN) > 0:
				continue
			var c2 = "#a4c24a" if b.get("kind") == "acid" else "#6a66d8" if b.get("kind") == "tinta" else E[2] if b.get("mine") or ["pillar", "holy", "coin", "dyn", "barreno", "brasa", "lead", "thrown"].has(b.get("kind")) else V2[3]
			add.call(b.get("x", NAN) * MArtPixel.A, b.get("y", NAN) * MArtPixel.A - (90 if b.get("kind") == "pillar" else 0), 340 if b.get("kind") == "pillar" else 70 if b.get("wave") else 120, c2, 1.6 if b.get("kind") == "pillar" else 0.85, { sh = 1 if b.get("kind") == "pillar" else 1 if now.get("sh", NAN) > 2 else 0, vol = 0.5 })
		for s in Juego.souls:
			add.call(s.get("x", NAN) * MArtPixel.A, s.get("y", NAN) * MArtPixel.A, 90, E[3], 0.6, { sh = 0 })
		for e in Juego.enemies:
			if e.dead or e.asleep:
				continue
			if e.burn > 0:
				add.call(e.x * MArtPixel.A, (e.y - e.h / 2.0) * MArtPixel.A, 130, E[2], 0.8 + sin(t * 27) * 0.15, { sh = 0 })
			if MEnemies.KINDS.get(JS.k(e.kind)).get("boss"):
				add.call(e.x * MArtPixel.A, (e.y - e.h) * MArtPixel.A, 260, MArtPalette.PAL.bone[3], 0.35, { sh = 0, z = 0.9 })
		for o2 in Mundo.objs:
			if Campana.one((("desc:" + Campana.room.get("id")) + ":") + o2.get("id")) if o2.get("k") == "rest" else o2.get("k") == "item" and Campana.active(o2):
				add.call(o2.get("x", NAN) * MArtPixel.A, o2.get("y", NAN) * MArtPixel.A - 20, 230 if o2.get("k") == "rest" else 120, JS.at(E, 2 if o2.get("k") == "rest" else 3), 0.75 + sin(t * 8 + o2.get("x", NAN)) * 0.07, { vol = 0.5 })
		for k3 in Mundo.barrels:
			if k3.get("on") and k3.get("fuse", NAN) > 0:
				add.call(k3.get("x", NAN) * MArtPixel.A, k3.get("y", NAN) * MArtPixel.A - 20, 150, E[3], 1.1, { sh = 0 })
		# el rastro de una bala fina alumbra a su paso
		for l2 in FX.lines:
			if l2.get("w", NAN) > 1:
				for u in [0.35, 0.75]:
					add.call((l2.get("x0", NAN) + (l2.get("x1", NAN) - l2.get("x0", NAN)) * u) * MArtPixel.A, (l2.get("y0", NAN) + (l2.get("y1", NAN) - l2.get("y0", NAN)) * u) * MArtPixel.A, 110, l2.get("col"), 0.7 * l2.get("life", NAN) / l2.get("max", NAN), { sh = 0 })
		Estelas.lights(add)
	Destrozos.lights(add)
	Ambiente.lights(add)
	Anomalias.lights(add)
	for f in Luz.flashes:
		add.call(f.get("x"), f.get("y"), f.get("r", NAN) * 1.75, f.get("col") if f.get("col") else E[3], min(1.25, f.get("life", NAN) / f.get("max", NAN) * 1.5) * 1.15 * MArtPalette.ART.flash * Perfiles.power, { vol = 0.7, top = 2 })
	for f2 in temp:
		add.call(f2.get("x"), f2.get("y"), f2.get("r"), f2.get("col"), f2.get("k", NAN) * f2.get("life", NAN) / f2.get("max", NAN), { sh = 1 if f2.get("r", NAN) > 100 else 0, vol = f2.get("vol"), top = 1, cono = f2.get("cono") })
	# El forastero nunca se queda del todo a oscuras: un resplandor suave, sin sombra, que no delata de dónde sale
	var dark = Decor.biome.get("dark") if Decor.biome != null else 0
	if p and dark:
		add.call(p.x * MArtPixel.A, p.y * MArtPixel.A - 34, 300, MArtPalette.PAL.bone[4], 0.2 + dark * 0.55, { sh = 0, z = 1.2, top = 3 })
	if L.size() > now.get("lights", NAN):
		var cx = JS.g(cam, "x") + w / 2.0
		var cy = JS.g(cam, "y") + h / 2.0
		for l3 in L:
			l3.w = l3.get("top", 0) * 9 + l3.get("k", NAN) * l3.get("r", NAN) / (120 + JS.hypot(l3.get("x", NAN) - cx, l3.get("y", NAN) - cy) * 0.6)
		JS.ordena(L, func(a = null, b2 = null): return b2.get("w", NAN) - a.get("w", NAN))
		L.resize(now.get("lights"))
	return L


# ---- Sombras ----
# Distancia a la primera pared en cada dirección, saltando de casilla en casilla. Las luces quietas se calculan una sola vez
static func shadow(l = null, n2 = null):
	var x = floori(l.get("x", NAN) + 0.5)
	var y = floori(l.get("y", NAN) + 0.5)
	var key = (((JS.s(x) + ",") + JS.s(y)) + ",") + JS.s(floori(l.get("r", NAN) + 0.5)) if l.get("still") else ""
	var q = rows.get(key) if key else key
	if JS.t(q) and JS.g(q, "v") == V and JS.g(q, "n") == n2:
		return JS.g(q, "row")
	if not map != null or n != n2:
		Luces.n = n2
		Luces.map = JS.f32(n2 * N)
		rows.clear()
		Luces.owner = []
		Luces.row = 0
		Luces.all = true
	var row2 = JS.g(q, "row") if JS.t(q) else -1
	if row2 < 0:
		var i = 0
		while i < N:
			Luces.row = (row + 1) % N
			row2 = row
			if not used.has(row2):
				break
			i += 1
		var old = JS.at(owner, row2)
		if old:
			rows.erase(old)
		JS.put(owner, row2, key)
	if key:
		JS.mete(rows, key, { row = row2, v = V, n = n2 })
	Luces.cast(x, y, l.get("r"), n2, row2 * n2)
	fresh.append(row2)
	return row2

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


# Dirección y media abertura (radianes) en un solo número: el sombreador los separa
static func cono(a = null, half = null):
	return 1 + floori(fmod(fmod(a / MArtPixel.TAU_, 1) + 1, 1) * 1023 + 0.5) + min(0.99, half / PI)


# Un bulto (x0, y0, x1, y1 en píxeles de arte) recorta los rayos que lo cruzan. Se le entra un poco para que su cara iluminada se vea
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


# Datos por luz para el dibujo en lote: posición, radio, altura / color, fuerza / fila de sombra, blandura, volumen, semilla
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


# ---- Luz general: ambiente, cielo y sol o luna ----
static func ambient(o = null):
	var B = Decor.biome
	var bright = Secret.bright
	var k = Cielo.dusk if Cielo.out and not Cielo.quiet else 0
	var C = Clima
	var _f_mul = func(c = null, h = null, a = null):
		var q = MArtPixel.rgb(h)
		for i in 3:
			JS.put(c, i, JS.at(c, i) * pow(1 + (JS.at(q, i) / 255.0 - 1) * min(1, a), 2))
	var mul = _f_mul
	var c = [1, 1, 1]
	var dark = 0 if bright or not B != null else B.get("dark")
	# la misma tinta que el velo pintado, en escala lineal
	if not bright:
		if dark:
			var f = MArtPixel.rgb(JS.at(B.get("bg"), 0)[1] if B.get("bg") != null else MArtPalette.PAL.night)
			var m = JS.max_de(f.duplicate())
			for i in 3:
				JS.put(c, i, 1 - min(0.6, dark * 1.2) * (1 - float(JS.at(f, i)) / m * 0.35))
		if k:
			mul.call(c, "#3b4272", k * 0.62)
		mul.call(c, "#76809a", max(0, C.nube - C.arena) * 0.58)
		mul.call(c, "#d49a5c", C.arena * 0.46)
	var fl = C.destello * 0.4
	JS.put(c, 0, JS.at(c, 0) + fl * 0.86)
	JS.put(c, 1, JS.at(c, 1) + fl * 0.92)
	JS.put(c, 2, JS.at(c, 2) + fl * 1.15)
	Anomalias.tinte(c)
	JS.put(o, "amb", c)
	JS.put(o, "dark", dark)
	var sky = not not Pintor.sky != null
	var w = Vista.artC.width
	var h = Vista.artC.height
	var wet = max(0.18, 1 - C.nube * 0.78 - C.bruma * 0.42 - C.arena * 0.25)
	JS.put(o, "wet", C.mojado)
	JS.put(o, "fogW", C.bruma * 1.6 + C.arena * 1.35 + C.agua * 1 + Anomalias.niebla)
	# El relámpago es, por un instante, el sol de la sala: viene de donde ha caído y proyecta sombras duras
	if sky and not bright and C.destello > 0.04:
		JS.put(o, "sun", C.destello * 1.5)
		JS.put(o, "sunCol", [0.74, 0.82, 1.2])
		JS.put(o, "sunAt", [w * C.rayoX, h * 0.04])
		return o
	if not sky or bright:
		JS.put(o, "sun", 0)
		JS.put(o, "sunCol", [0, 0, 0])
		JS.put(o, "sunAt", [w * 0.66, h * 0.27])
		return o
	if k > 0.6:
		var a = JS.mod(JS.num(JS.mas(Cielo.hour, 6)), 24) / 12.0
		JS.put(o, "sunAt", [w * (0.08 + a * 0.9), h * (0.32 - sin(MWorld.clamp(a, 0, 1) * PI) * 0.18)])
		JS.put(o, "sunCol", [0.34, 0.42, 0.62])
		JS.put(o, "sun", 0.55 * wet * (k - 0.6) * 2.5)
	else:
		var pal = B.get("calm") if B != null else MArtPalette.PAL.skyCalm
		var a2 = MArtPixel.rgb(JS.at(pal, 7))
		var b = MArtPixel.rgb(MArtPalette.PAL.ember[2])
		var m2 = JS.max_de(a2.duplicate())
		var f2 = Pintor.mood * 0.6
		JS.put(o, "sunAt", [w * 0.66, h * 0.27])
		JS.put(o, "sunCol", JS.mapea(a2, func(v = null, i2 = null): return pow(float(v) / m2 * (1 - f2) + JS.at(b, i2) / 238.0 * f2, 1.6)))
		JS.put(o, "sun", (1 - k / 0.6) * wet * 0.8)
	return o
