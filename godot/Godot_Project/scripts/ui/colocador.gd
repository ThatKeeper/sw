class_name Colocador
extends RefCounted
## Mover y cambiar de tamaño los botones táctiles. Cada botón se guarda como distancia a su esquina en unidades de botón,
## así la misma disposición sirve en un teléfono y en una tableta.

static var caja: El = null
static var P := {}
static var n := 1
static var sel := ""
static var _dib := {}
static var _nota: El = null
static var _tira := {}

static func abre() -> void:
	n = maxi(1, int(Opciones.now.get("td", 0)))
	if caja == null: _monta()
	P = Equipo._fabrica.duplicate(true)
	if Equipo.actual == n: P = Tactil.PLACE.duplicate(true)
	else:
		Equipo.disposicion(n)
		P = Tactil.PLACE.duplicate(true)
	sel = ""
	Tactil.measure()
	Tactil.paint(Juego.player, Juego.player.gun) if Juego.player else null
	caja.classList.add("on")
	_pinta()

static func _monta() -> void:
	caja = El.new("div")
	caja.id = "coloca"
	var m := El.new("div")
	m.className = "mandos"
	_nota = El.new("p")
	m.append(_nota, Kit.btn("side", "Más pequeño", func(_e = null): _crece(-0.06), {}), Kit.btn("side", "Más grande", func(_e = null): _crece(0.06), {}),
		Kit.btn("side", "Como venían", func(_e = null): _deshaz(), { icon = "atras" }), Kit.btn("main", "Guardar", func(_e = null): _cierra(true), {}), Kit.btn("danger", "Cancelar", func(_e = null): _cierra(false), {}))
	for k in Tactil.PLACE:
		var c := El.new("canvas")
		c.width = 60
		c.height = 60
		_dib[k] = c
		caja.append(c)
	caja.append(m)
	Dom.body.append(caja)
	caja.addEventListener("pointerdown", func(e): _agarra(e))
	caja.addEventListener("pointermove", func(e): _mueve(e))
	Dom.ventana.addEventListener("pointerup", func(_e): _tira = {})
	Dom.body.addEventListener("pointerup", func(_e): _tira = {})

static func abierto() -> bool: return caja != null and caja.classList.contains("on")
static func atras() -> void: _cierra(false)

static func _pinta() -> void:
	_nota.textContent = "Disposición %d. Arrastra cada botón a su sitio y tócalo para cambiarle el tamaño." % n
	for k in _dib:
		var c: El = _dib[k]
		var g = c.getContext("2d")
		g.clearRect(0, 0, 60, 60)
		MArtPixel.D(g, 30, 30, 26, "#0b0608")
		MArtPixel.D(g, 30, 30, 24, "#6d4d37" if k != sel else "#b0322f")
		MArtPixel.O(g, 30, 30, 23, "#d9b25c" if k == sel else "#8a6748", 0, TAU, 2)
		g.drawImage(Iconos.outlined(P[k][3], "hueso"), 16, 16)
		var q: Array = _sitio(k)
		var d: float = q[2] * 60.0 / 26.0
		c.style.cssText = "left:%.1fpx;top:%.1fpx;width:%.1fpx;height:%.1fpx" % [q[0] - d / 2.0, q[1] - d / 2.0, d, d]
		c.dataset.k = k
		c.classList.toggle("sel", k == sel)

static func _marco() -> Array:
	var i: Dictionary = Tactil.in_
	return [i.l + 6.0, Tactil.W - i.r - 6.0, i.t + 6.0, Tactil.H - maxf(6.0, i.b * 0.6)]
static func _sitio(k: String) -> Array:
	var m := _marco()
	var U := float(Tactil.U)
	var q: Array = P[k]
	var izq: bool = (float(q[0]) < 0.0) != bool(Tactil.flip)
	var dx := absf(q[0]) * U
	return [m[0] + dx if izq else m[1] - dx, m[2] - q[1] * U if q[1] < 0 else m[3] - q[1] * U, q[2] * U]
static func _pon(k: String, x: float, y: float) -> void:
	var m := _marco()
	var U := float(Tactil.U)
	var r: float = P[k][2] * U
	x = clampf(x, m[0] + r * 0.6, m[1] - r * 0.6)
	y = clampf(y, m[2] + r * 0.6, m[3] - r * 0.6)
	var izq: bool = x < (m[0] + m[1]) / 2.0
	var dx: float = maxf(0.05, (x - m[0] if izq else m[1] - x) / U)
	P[k][0] = -dx if izq != bool(Tactil.flip) else dx
	P[k][1] = -maxf(0.05, (y - m[2]) / U) if y < (m[2] + m[3]) / 2.0 else maxf(0.05, (m[3] - y) / U)

static func _agarra(e) -> void:
	var k := ""
	var mejor := 1.25
	for q in P:
		var s := _sitio(q)
		var d := Vector2(e.clientX - s[0], e.clientY - s[1]).length() / float(s[2])
		if d < mejor:
			mejor = d
			k = q
	if k == "" or e.target.tag == "button" or e.target.closest(".mandos"): return
	sel = k
	var s: Array = _sitio(k)
	_tira = { k = k, d = Vector2(s[0] - e.clientX, s[1] - e.clientY) }
	_pinta()
static func _mueve(e) -> void:
	if _tira.is_empty(): return
	_pon(_tira.k, e.clientX + _tira.d.x, e.clientY + _tira.d.y)
	_pinta()
static func _crece(d: float) -> void:
	for k in ([sel] if sel else P.keys()): P[k][2] = clampf(P[k][2] + d, 0.28, 1.3)
	_pinta()
static func _deshaz() -> void:
	P = Equipo._fabrica.duplicate(true)
	_pinta()
static func _cierra(guarda: bool) -> void:
	caja.classList.remove("on")
	_tira = {}
	if guarda:
		Equipo.guarda_disposicion(n, P)
		var q = Dom.id(Opciones.id(Opciones.row("td")))
		q.value = n
		Opciones.apply()
		Opciones.save()
	else: Equipo.disposicion(int(Opciones.now.get("td", 0)))
