class_name Composicion
extends RefCounted
## COMPOSITOR. El juego dibuja por capas (fondo, decorado, personajes, efectos); aquí se recogen, se iluminan a la resolución del arte
## y se revelan en «pantalla», sobre la que después se pinta la interfaz de juego. Con el perfil Bajo no interviene: todo va directo a «pantalla».
## Es el equivalente de js/gfx/compositor.js. Cada pasada de WebGL es aquí un SubViewport; Godot los dibuja en el orden en que cuelgan.

static var on := false
static var dead := false
static var ms := 0.0
static var lit := 0
static var shocks := []
static var gusts := []

static var nodo: Node ## de aquí cuelgan las pasadas
static var capas := {} ## B, D, A, F: SubViewport
static var pantalla: SubViewport ## lo que se ve, a la resolución del arte
static var _raiz: Node2D
static var _revela: ColorRect
static var _p := {}
static var _orden := []
static var _w := 0
static var _h := 0
static var _negro: ImageTexture
static var _rejilla: ImageTexture
static var _rejilla_v := -1
static var _mapa: ImageTexture
static var _luces: ImageTexture
static var _lote := {}
static var _muros := ""
static var _tapasol := ""
static var _env := {}

static func context():
	return DisplayServer.get_name() != "headless"

## Monta los destinos. Se llama una vez, al arrancar
static func monta(padre: Node) -> void:
	nodo = Node.new()
	nodo.name = "Composicion"
	padre.add_child(nodo)
	var i := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	_negro = ImageTexture.create_from_image(i)
	_mapa = ImageTexture.create_from_image(Image.create_empty(1, 1, false, Image.FORMAT_RF))
	for k in ["B", "D", "A", "F"]: capas[k] = _capa("Capa" + k)
	# En orden: cada una solo lee de las anteriores
	for q in [["sil0", "silueta", false], ["sil1", "borrar", false], ["sil", "borrar", false], ["muros", "muros"], ["tapasol", "tapasol", false],
			["luz", "sol"], ["luzd", "sol_dir"], ["gi0", "rebote"], ["gi1", "borrar"], ["gi2", "borrar"], ["gi3", "borrar"], ["gi", "borrar"],
			["niebla", "niebla"], ["escena", "compo"], ["agua", "agua"],
			["b0", "umbral"], ["b1", "bajar"], ["b2", "bajar"], ["b3", "bajar"], ["s2", "subir"], ["s1", "subir"], ["s0", "subir"], ["rayos", "rayos"]]:
		var p := Pasada.nueva(q[1], q.size() < 3)
		p.name = q[0]
		_p[q[0]] = p
		_orden.append(p)
		nodo.add_child(p)
	for k in ["luz", "luzd"]: _lote[k] = _haz_lote(_p[k], "luz" if k == "luz" else "luz_dir")
	pantalla = _capa("Pantalla")
	pantalla.transparent_bg = false
	_revela = ColorRect.new()
	_revela.material = ShaderMaterial.new()
	_revela.material.shader = load("res://shaders/compo/final.gdshader")
	_revela.visible = false
	pantalla.add_child(_revela)
	_raiz = Node2D.new()
	pantalla.add_child(_raiz)
	Vista.G.hacia(_raiz.get_canvas_item())

static func _capa(n: String) -> SubViewport:
	var v := SubViewport.new()
	v.name = n
	v.disable_3d = true
	v.gui_disable_input = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	v.add_child(Node2D.new())
	nodo.add_child(v)
	return v

static func _haz_lote(p: Pasada, sombra: String) -> MultiMeshInstance2D:
	var m := MultiMesh.new()
	var malla := ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)])
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.mesh = malla
	m.transform_format = MultiMesh.TRANSFORM_2D
	m.instance_count = 48
	for i in 48: m.set_instance_transform_2d(i, Transform2D.IDENTITY)
	m.visible_instance_count = 0
	var n := MultiMeshInstance2D.new()
	n.multimesh = m
	n.material = ShaderMaterial.new()
	n.material.shader = load("res://shaders/compo/%s.gdshader" % sombra)
	p.add_child(n)
	return n

# ---- Recogida ----
static func begin() -> bool:
	if nodo == null: return false
	on = Perfiles.on and not dead and context()
	var w: int = Vista.artC.width
	var h: int = Vista.artC.height
	if w != _w or h != _h:
		_w = w
		_h = h
		for k in capas: capas[k].size = Vector2i(w, h)
		pantalla.size = Vector2i(w, h)
		_revela.size = Vector2(w, h)
		_revela.material.set_shader_parameter("uMia", Vector2(w, h))
	Vista.G.empieza()
	Vista.screenG.empieza()
	pantalla.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for k in capas: capas[k].render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	_revela.visible = on
	if on: _a("B")
	else:
		Vista.G.hacia(_raiz.get_canvas_item())
		for p in _orden: p.repasa()
	return on

static func _a(k: String) -> void: Vista.G.hacia(capas[k].get_child(0).get_canvas_item())

## Termina la capa k: lo que se dibuje a continuación va a la siguiente
static func layer(k):
	if not on: return
	match k:
		"B": _a("D")
		"D": _a("A")
		"A": _a("F")
		"F": Vista.G.hacia(_raiz.get_canvas_item())

static func sleep():
	on = false
	_muros = ""
	_tapasol = ""

static func shock(x = 0, y = 0, k = 1):
	if VFX.calm: return
	if shocks.size() > 2: shocks.pop_front()
	shocks.append({ x = x * MArtPixel.A, y = y * MArtPixel.A, t = 0.0, k = k * Perfiles.power })
static func gust(x = 0, y = 0, r = 1):
	if gusts.size() > 3: gusts.pop_front()
	gusts.append({ x = x * MArtPixel.A, y = y * MArtPixel.A, r = r, t = 0.0 })
static func tick(dt):
	for s in shocks: s.t += dt
	shocks = shocks.filter(func(s): return s.t < 0.38)
	for s in gusts: s.t += dt
	gusts = gusts.filter(func(s): return s.t < 2.4)
static func clear():
	shocks = []
	gusts = []

# ---- Fotograma ----
static func _v3(a, k := 1.0) -> Vector3: return Vector3(a[0], a[1], a[2]) * k
static func _pide(n: String, w: float, h: float, u: Dictionary, una := false) -> Texture2D:
	var p: Pasada = _p[n]
	var t := p.talla(w, h)
	u["uInv"] = Vector2.ONE / t
	return p.pide(u, una)
static func _inv(n: String) -> Vector2: return Vector2.ONE / Vector2(_p[n].size)

static func frame(cam, t):
	var t0 := Time.get_ticks_usec()
	var N: Dictionary = Perfiles.now
	var X: Array = Perfiles.color
	var w := _w
	var h := _h
	Luces.ambient(_env)
	var E := _env
	var size := Vector2(w, h)
	var cm := Vector2(cam.x, cam.y)
	var world := Vector2(MWorld.MW, MWorld.MH)
	var B = capas.B.get_texture()
	var D = capas.D.get_texture()
	var A = capas.A.get_texture()
	if Materia.sync() or _rejilla_v != Materia.version:
		_rejilla_v = Materia.version
		_rejilla = ImageTexture.create_from_image(Image.create_from_data(MWorld.MW, MWorld.MH, false, Image.FORMAT_RGBA8, Materia.texels()))
	# 1. Siluetas borrosas: relieve inflado, sombra y contacto de los personajes
	var sw := maxf(2, roundf(w / 3.0))
	var sh := maxf(2, roundf(h / 3.0))
	var sil := _pide("sil0", sw, sh, { uD = D, uA = A })
	sil = _pide("sil1", sw, sh, { uS = sil, uDir = Vector2(1.0 / sw, 0) })
	sil = _pide("sil", sw, sh, { uS = sil, uDir = Vector2(0, 1.0 / sh) })
	# Lo que depende solo de las paredes, una vez por sala
	var room := "%s,%s,%s" % [Materia.version, MWorld.MW, MWorld.MH]
	var mur: Texture2D = _negro
	if N.nm or N.ao:
		mur = _p.muros.get_texture()
		if _muros != room:
			_muros = room
			_pide("muros", MWorld.MW * 4, MWorld.MH * 4, { uGrid = _rejilla, uWorld = world }, true)
	# 2. Luces
	var L0: Texture2D = _negro
	var L1: Texture2D = _negro
	var gi: Texture2D = _negro
	lit = 0
	if N.luz:
		var a := roundf(atan2(E.sunAt[1] - h * 0.95, E.sunAt[0] - w * 0.5) * 100) / 100.0
		var dir := Vector2(cos(a), sin(a))
		var tapa: Texture2D = _negro
		if E.sun > 0.02 and N.sh:
			var sk := "%s,%s,%s" % [room, a, N.sh]
			tapa = _p.tapasol.get_texture()
			if _tapasol != sk:
				_tapasol = sk
				_pide("tapasol", MWorld.MW * 4, MWorld.MH * 4, { uGrid = _rejilla, uWorld = world, uDir = dir, uSteps = 14 if N.sh > 1 else 8 }, true)
		Luces.gather(cam, w, h, t)
		lit = Luces.pack(cam)
		_sube_luces()
		var W := maxf(2, roundf(w * N.scale))
		var H := maxf(2, roundf(h * N.scale))
		var sol := _v3(E.sunCol, E.sun * 0.62) if E.sun > 0.02 else Vector3.ZERO
		var us := { uTapa = tapa, uCam = cm, uWorld = world, uDir = dir, uSun = sol, uScale = W / w }
		var ul := { uSize = size, uLuces = _luces, uMap = _mapa, uRays = float(Luces.n if Luces.n else 1), uT = t, uTaps = [1, 3, 5, 9][N.sh], uMia = Vector2(W, H) }
		L0 = _pide("luz", W, H, us)
		_pon_lote("luz", ul)
		if N.nm or N.mt:
			L1 = _pide("luzd", W, H, us)
			_pon_lote("luzd", ul)
		if N.gi:
			var gw := maxf(2, roundf(w / 8.0))
			var gh := maxf(2, roundf(h / 8.0))
			gi = _pide("gi0", gw, gh, { uL = L0, uD = D, uA = A })
			gi = _pide("gi1", gw, gh, { uS = gi, uDir = Vector2(1.0 / gw, 0) })
			gi = _pide("gi2", gw, gh, { uS = gi, uDir = Vector2(0, 1.0 / gh) })
			gi = _pide("gi3", gw, gh, { uS = gi, uDir = Vector2(2.2 / gw, 0) })
			gi = _pide("gi", gw, gh, { uS = gi, uDir = Vector2(0, 2.2 / gh) })
	# 3. Niebla
	var fog: Texture2D = _negro
	if N.fo:
		var col: Array = MArtPixel.rgb(Decor.biome.fog if Decor.biome else MArtPalette.PAL.sand[2]).map(func(v): return pow(v / 255.0, 1.6))
		var g := PackedVector4Array()
		for q in gusts: g.append(Vector4(q.x, q.y, q.r * (0.5 + q.t * 0.7), maxf(0, 1 - q.t / 2.4) * 1.3))
		g.resize(4)
		fog = _pide("niebla", w / 4.0, h / 4.0, { uL = L0, uGrid = _rejilla, uCam = cm, uWorld = world, uScale = roundf(w / 4.0) / w, uT = t,
			uDen = minf(0.85, X[5] * 0.62 + E.get("fogW", 0) * 0.25), uWind = 1.0, uPaso = t + Clima.paso * 1.6, uCol = _v3(col), uAmb = _v3(E.amb), uGust = g, uOct = 5 if N.fo > 1 else 2 })
	# 4. Composición con materiales
	var talk: float = Perfiles.focus if N.df else 0.0
	var amb := _v3(E.amb, 1 - minf(0.26, E.sun * 0.34)) if N.luz else Vector3.ONE
	var mt: PackedFloat32Array = Materia.table()
	var tab := PackedVector4Array()
	for i in 11: tab.append(Vector4(mt[i * 4], mt[i * 4 + 1], mt[i * 4 + 2], mt[i * 4 + 3]))
	var hot := 1.0 if Materia.hot else 0.0
	var cur := _pide("escena", w, h, { uB = B, uD = D, uA = A, uF = capas.F.get_texture(), uL0 = L0, uL1 = L1, uGi = gi, uSil = sil, uGrid = _rejilla, uFog = fog, uMur = mur,
		uSize = size, uCam = cm, uWorld = world, uAmb = amb, uSun = _v3(E.sunCol, E.sun), uMat = tab, uT = t, uHot = hot, uBand = 14.0 if N.luz > 2 else 9.0,
		uDofBg = 0.85 if N.df > 1 and not Juego.fighting else 0.0, uLowF = 0.62, uWall = 0.2 if E.sun or (Decor.biome and Decor.biome.get("sky")) else 0.62,
		uLit = 1 if N.luz else 0, uNm = int(bool(N.nm)), uMt = int(bool(N.mt)), uAo = int(bool(N.ao)), uGiOn = int(bool(N.gi)), uSh = N.sh, uFo = N.fo })
	# 5. Agua, suelos pulidos y charcos
	if N.rf:
		var pools := []
		for q in Materia.pools:
			if q.x1 > cam.x - 80 and q.x0 < cam.x + w + 80 and q.y < cam.y + h + 90 and q.y1 > cam.y and pools.size() < 7: pools.append(q)
		if Mundo.flood > 0: pools.append({ x0 = 2 * MArtScenery.Q, x1 = MWorld.WORLD_W * MArtPixel.A - 2 * MArtScenery.Q, y = 15 * MArtScenery.Q - 5 * Mundo.flood, y1 = 17 * MArtScenery.Q })
		var gloss: float = Materia.FISICO[Materia.suelo][3] if N.rf > 1 else 0.0
		var wet: float = E.wet if N.rf > 1 else 0.0
		if pools or gloss > 0.1 or wet > 0.02:
			var a := PackedVector4Array()
			for q in pools: a.append(Vector4(q.x0, q.x1, q.y, q.y1))
			a.resize(8)
			var c = Luces.tint(MArtPalette.PAL.ember[2] if Materia.hot else Decor.biome.vein[4] if Decor.biome and Decor.biome.get("vein") else MArtPalette.PAL.violet[4])
			cur = _pide("agua", w, h, { uS = cur, uL0 = L0, uGrid = _rejilla, uSize = size, uCam = cm, uWorld = world, uPool = a, uPools = pools.size(),
				uWetOn = int(gloss > 0.1 or wet > 0.02), uT = t, uHot = hot, uGloss = gloss, uWet = wet, uCau = _v3(c) })
	# 6. Resplandor en cascada
	var glow: Texture2D = _negro
	if N.bl > 0:
		var n: int = N.levels
		var baja := []
		var src := cur
		for i in n:
			src = _pide("b%d" % i, w >> i + 1, h >> i + 1, { uS = src })
			baja.append(src)
		for i in range(n - 2, -1, -1):
			src = _pide("s%d" % i, w >> i + 1, h >> i + 1, { uS = src, uMas = baja[i], uE = _inv("b%d" % (i + 1)), uK = 0.72 })
		glow = src
	# 7. Rayos
	var rays: Texture2D = _negro
	var rk := 0.0
	if N.gr and E.sun > 0.05:
		rays = _pide("rayos", w / 4.0, h / 4.0, { uB = B, uSil = sil, uAt = Vector2(E.sunAt[0] / float(w), E.sunAt[1] / float(h)), uCol = _v3(E.sunCol), uAsp = float(w) / h, uN = 36 if N.luz > 3 else 22 })
		rk = 0.55 * minf(1, E.sun * 1.4) * Perfiles.power
	# 8. Revelado
	var wr := PackedVector4Array()
	if N.pq > 1 and not VFX.calm:
		for s in shocks:
			var k: float = s.t / 0.38
			wr.append(Vector4(s.x, s.y, 20 + k * 230, (1 - k) * s.k))
		for q in Decor.fires if Decor.fires else []:
			if wr.size() < 6 and q[0] > cam.x - 60 and q[0] < cam.x + w + 60 and q[1] > cam.y - 10 and q[1] < cam.y + h + 160: wr.append(Vector4(q[0], q[1], 0, -0.8))
	var nw := wr.size()
	wr.resize(6)
	var gr := PackedVector4Array()
	for q in Anomalias.grietas(cam, w, h): gr.append(Vector4(q[0], q[1], q[2], q[3]))
	var ng := gr.size()
	gr.resize(4)
	var p = Juego.player
	var low := clampf(1 - p.hp / 28.0, 0, 1) if p and Juego.mode == "play" and not p.dead else 0.0
	var som := _v3(MArtPixel.rgb(X[0]), 1 / 255.0)
	som -= Vector3.ONE * (som.x + som.y + som.z) / 3.0 * 0.8
	var ct = Anomalias.corte(h)
	var u := { uS = cur, uG = glow, uR = rays, uSize = size, uCam = cm, uWarp = wr, uWarps = float(nw), uGri = gr, uGris = float(ng), uCorte = Vector4(ct[0], ct[1], ct[2], ct[3]) if ct else Vector4.ZERO,
		uShadow = som, uHigh = _v3(MArtPixel.rgb(X[1]), 1 / 255.0), uT = t, uBloom = N.bl * 0.95, uRays = rk, uDof = talk * (1.0 if N.df > 1 else 0.7), uExpo = X[4] * 1.12 if N.pq else 1.0, uSat = X[2], uCon = X[3],
		uAces = 0.6, uVig = N.vg if N.pq else 0.0, uCa = 0.55 if N.ca else 0.0, uHit = Perfiles.hit * (1 if N.pq > 1 else 0), uHurt = low if N.pq > 1 else 0.0, uPq = N.pq, uTaps = 20 if N.df > 1 else 12 }
	for k in u: _revela.material.set_shader_parameter(k, u[k])
	for q in _orden: q.repasa()
	ms = (Time.get_ticks_usec() - t0) / 1000.0

static func _pon_lote(k: String, u: Dictionary) -> void:
	var n: MultiMeshInstance2D = _lote[k]
	n.multimesh.visible_instance_count = lit
	for q in u: n.material.set_shader_parameter(q, u[q])

static func _sube_luces() -> void:
	var b: PackedFloat32Array = Luces.buf
	var i := Image.create_from_data(3, Luces.N, false, Image.FORMAT_RGBAF, b.slice(0, Luces.N * 12).to_byte_array())
	if _luces: _luces.update(i)
	else: _luces = ImageTexture.create_from_image(i)
	if Luces.map == null or not (Luces.all or Luces.fresh.size()): return
	var m := Image.create_from_data(Luces.n, Luces.N, false, Image.FORMAT_RF, (Luces.map as PackedFloat32Array).to_byte_array())
	if _mapa.get_size() == Vector2(m.get_size()): _mapa.update(m)
	else: _mapa.set_image(m)
