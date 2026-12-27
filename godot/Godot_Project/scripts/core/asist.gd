class_name Asist
extends RefCounted
## MODO ASISTIDO. Mitad Celeste (ritmo, dashes, saltos, invencible), mitad Dead Cells (daño, trampas, ventanas, levantarse).
## Opts le entrega los valores; el resto del juego pregunta aquí. Apagado, cada pregunta responde lo mismo que si esto no existiera.
# «Asist» en js/asistido.js

static var on = false
static var v = {}
static var used = 0
static var aimT = 0
static var NOTE = "Este juego está hecho para que cueste. Si te cuesta de más, o solo quieres saber cómo acaba, aquí mandas tú: enciéndelo, apágalo y retócalo cuando quieras, también en mitad de una pelea. La historia y los finales son los mismos, y nadie lleva la cuenta."
static var HEAD
static var LIST
static var speed:
	get:
		return _get_speed()
static var slow:
	get:
		return _get_slow()
static var god:
	get:
		return _get_god()
static var wide:
	get:
		return _get_wide()
static var seek:
	get:
		return _get_seek()
static var flask:
	get:
		return _get_flask()
static var map:
	get:
		return _get_map()
static var jumps:
	get:
		return _get_jumps()
static var dash:
	get:
		return _get_dash()
static var lives:
	get:
		return _get_lives()


static func _arranca():
	HEAD = { xv = "El ritmo", xd = "Los golpes", xr = "Las armas", xf = "El viaje" }
	LIST = [
		["xo", "asist", "Modo asistido", "on", false, "asist", "Pone en marcha lo que elijas aquí abajo. Vale para todas tus partidas."],
		[
			"xv", "asist", "Velocidad del juego", "sel", 1, [[1, "100 %"], [0.9, "90 %"], [0.8, "80 %"], [0.7, "70 %"], [0.6, "60 %"], [0.5, "50 %"]],
			"Todo va más despacio, tú también. Hay más tiempo para leer lo que viene.",
		],
		[
			"xe", "asist", "Velocidad de los enemigos", "sel", 1, [[1, "100 %"], [0.85, "85 %"], [0.7, "70 %"], [0.55, "55 %"]],
			"Solo ellos y sus balas. Tú te mueves como siempre.",
		],
		["xs", "asist", "Dashes", "sel", 0, [[0, "Los que tengas"], [1, "Siempre dos"], [2, "Sin límite"]]],
		[
			"xt", "asist", "Parar el tiempo al apuntar el dash", "on", false, "asist-xt",
			"Mantén el dash para detenerlo todo y elegir la dirección. Suéltalo para salir.",
		],
		[
			"xj", "asist", "Saltos sin límite en el aire", "on", false, "asist-xj",
			"Llega a sitios antes de tiempo. Si te quedas encerrado, desde la pausa se vuelve a la última vela.",
		],
		[
			"xd", "asist", "Daño que recibes", "sel", 1, [[1, "100 %"], [0.8, "80 %"], [0.6, "60 %"], [0.4, "40 %"], [0.2, "20 %"]],
			"De los enemigos y de sus balas.",
		],
		[
			"xp", "asist", "Daño de las trampas", "sel", 1, [[1, "100 %"], [0.5, "50 %"], [0, "Ninguno"]],
			"Púas, prensas, gas, ácido e inundaciones. Las púas te devuelven atrás igual.",
		],
		["xh", "asist", "Salud de los enemigos", "sel", 1, [[1, "100 %"], [0.75, "75 %"], [0.5, "50 %"], [0.25, "25 %"]], "Los jefes también."],
		[
			"xc", "asist", "Levantarse al caer", "sel", 0, [[0, "Nunca"], [1, "Una vez"], [3, "Tres veces"], [99, "Siempre"]],
			"Sigues donde estabas con media salud. La cuenta empieza de nuevo en cada vela y en cada oleada.",
		],
		["xi", "asist", "Invencible", "on", false, "asist-xi", "Nada te hace daño. Ni las púas."],
		[
			"xr", "asist", "Bala fina al recargar", "sel", 0, [[0, "Con buen pulso"], [1, "Franja más ancha"], [2, "Siempre"]],
			"Con «Siempre» tampoco se te cae ninguna.",
		],
		["xw", "asist", "Devolver balas con más margen", "on", false, "asist-xw", "El culatazo las desvía durante más tiempo y desde más lejos."],
		["xa", "asist", "El arma busca al enemigo", "on", false, "asist-xa", "Basta con apuntar hacia su lado."],
		["xf", "asist", "Petaca sin fondo", "on", false, "asist-xf", "Beber no la gasta."],
		["xm", "asist", "Mapa completo", "on", false, "asist-xm", "Enseña todas las salas, hayas pasado o no."],
	]


# --- Lo que pregunta el juego ---
static func _get_speed():
	return v.get("xv") if on else 1

static func _get_slow():
	return v.get("xe") if on else 1

static func _get_god():
	return v.get("xi") if on else on

static func _get_wide():
	return v.get("xw") if on else on

static func _get_seek():
	return v.get("xa") if on else on

static func _get_flask():
	return v.get("xf") if on else on

static func _get_map():
	return v.get("xm") if on else on

static func _get_jumps():
	return v.get("xj") if on else on

static func _get_dash():
	return v.get("xs") if on else 0

static func _get_lives():
	return v.get("xc") if on else 0

static func wound(n = null, trap = null):
	var k = (v.get("xp") if trap else v.get("xd")) if on else 1
	return n if JS.eq(k, 1) else ceili(n * JS.num(k))

# en vez de quitarles salud, tus golpes cuentan más: vale igual para los que ya están heridos
static func bite(n = null):
	return float(JS.num(n)) / v.get("xh", NAN) if on else n

# --- Opciones ---
static func apply(o = null):
	Asist.on = o.get("xo")
	for r in LIST:
		v[JS.k(JS.at(r, 0))] = o.get(JS.k(JS.at(r, 0)))
	MConfig.CFG.gun.slack = 0.17 if on and JS.eq(o.get("xr"), 1) else 0
	MConfig.CFG.gun.sure = on and JS.eq(o.get("xr"), 2)
	for r2 in LIST:
		if not JS.eq(JS.at(r2, 0), "xo"):
			var q = Dom.id(Opciones.id(r2))
			q.disabled = not o.get("xo")
			q.closest(".opt").classList.toggle("off", not o.get("xo"))

static func lay(f = null):
	f.prepend(MUiKit.el("p", "dim asistnote", NOTE))
	for k in HEAD:
		MAsistido.de_la(f, Opciones.id(Opciones.row(k))).before(MUiKit.el("h4", "", HEAD.get(k)))

# Las partidas viejas guardaban «Recibir menos daño» cada una por su lado. Ahora es una fila de esta tabla
static func adopt(S = null):
	if not S.get("easy"):
		return
	S.easy = false
	if not on:
		for r in LIST:
			var q = Dom.id(Opciones.id(r))
			if JS.eq(JS.at(r, 3), "on"):
				q.checked = JS.at(r, 4)
			else:
				q.value = JS.at(r, 4)
		var _o = Dom.id("asist")
		_o.checked = true
	if JS.gt(v.get("xd"), 0.6) or not on:
		var _o2 = Dom.id(Opciones.id(Opciones.row("xd")))
		_o2.value = 0.6
	Opciones.apply()
	Opciones.save()
	Interfaz.news("Modo asistido", "Recibir menos daño ha cambiado de sitio", "Sigue encendido. Ahora está en Opciones, en «Asistido», con más cosas")

# --- En marcha ---
static func fresh():
	Asist.used = 0

static func rise(p = null):
	# caer y seguir
	if JS.ge(used, lives):
		return false
	Asist.used += 1
	var left = lives - used
	p.hp = ceili(p.maxHp / 2.0)
	p.inv = 2.4
	p.vy = -190
	Juego.slow = 0.7
	Sonido.play("bell")
	Sonido.play("learn")
	VFX.ringOut(p.x, p.y - 14, 60, MArtPalette.PAL.ember[3])
	VFX.concentrate(p.x, p.y - 14, 0.4, MArtPalette.PAL.ember[1])
	for b in Juego.shots:
		if not b.get("mine") and JS.hypot(b.get("x", NAN) - p.x, b.get("y", NAN) - p.y) < 90:
			b.life = 0
	var till = "hasta la próxima vela" if Juego.camp else "en esta oleada"
	Juego.toast("Arriba", "Todavía no" if JS.gt(lives, 9) else "Te " + ("quedan " + JS.s(left) if left > 1 else "queda una") + " más " + till if left else "La próxima va en serio")
	return true

# Devuelve true mientras el mundo espera a que elijas hacia dónde
static func hold(dt = null):
	var p = Juego.player
	var I = Entrada
	var key = JS.busca(["ShiftLeft", "ShiftRight"], func(c = null): return I.down.get(c) if I.hit.get(c) else I.hit.get(c))
	if not on or not v.get("xt") or not key or p.dead or Ojo.on or Wheel.on or p.dashes < 1 or p.dashT > 0 or p.roped > 0 or p.duel > 0 or p.still > 0:
		Asist.aimT = 0
		return false
	Asist.aimT += dt
	if aimT > 1.4:
		Asist.aimT = 0
		return false
	# con el tiempo parado sirven para apuntar, no para saltar al soltar
	for c2 in ["KeyW", "ArrowUp", "KeyS", "ArrowDown"]:
		I.hit[c2] = false
	return true

static func draw(g = null, cam = null):
	# la flecha del dash
	if not aimT > 0:
		return
	var p = Juego.player
	var I = Entrada
	var dx = int(I.held("KeyD", "ArrowRight")) - int(I.held("KeyA", "ArrowLeft"))
	var dy = int(I.held("KeyS", "ArrowDown")) - int(I.held("KeyW", "ArrowUp"))
	if not dx and not dy:
		dx = p.face
	var n = JS.hypot(dx, dy)
	dx = dx / n
	dy = dy / n
	var x = p.x * MArtPixel.A - cam.get("x", NAN)
	var y = (p.y - 14) * MArtPixel.A - cam.get("y", NAN)
	var r0 = 20 * MArtPixel.A
	var r1 = 46 * MArtPixel.A
	var k = 7 * MArtPixel.A
	for _d in [[MArtPalette.PAL.ink, 7], [MArtPalette.PAL.ember[3], 3]]:
		var c = _d[0]
		var w = _d[1]
		var e = 3 if w > 4 else 0
		MArtPixel.L(g, x + dx * r0, y + dy * r0, x + dx * r1, y + dy * r1, w, c)
		MArtPixel.P(g, c, [
			x + dx * (r1 + k + e * 2), y + dy * (r1 + k + e * 2), x + dx * (r1 - e) - dy * (k + e), y + dy * (r1 - e) + dx * (k + e),
			x + dx * (r1 - e) + dy * (k + e), y + dy * (r1 - e) - dx * (k + e),
		])

