class_name Artes
extends RefCounted
## MECANISMOS. Lo que se mueve en las salas y lo que se puede romper, soltar o hacer sonar: montacargas, grúas, vagonetas, pasarelas atadas y alarmas.
## Son objetos de sala (EXTRAS, al final): «tipo id col fila …». Todos sirven para moverse y para pelear, y ninguno abre un sitio al que no se pudiera llegar:
## los que ahorran camino se ganan arriba o esperan a la habilidad que ya pedía la sala.
## monta  id c r ancho fila2 periodo    montacargas entre dos filas, con parada en cada una
## grua   id c r ancho col2 periodo     plataforma colgada que va y viene
## vagon  id c r col2                   vagoneta en su vía: empújala a tiros o a culatazos y súbete
## puente id c r ancho                  pasarela recogida; se tira la cuerda y se queda puesta para siempre (bandera = id)
## alarma id c r                        campana de la Compañía: la tocan ellos si no la rompes o le cortas la cuerda antes
# «Artes» en js/campaign/mecanismos.js

static var KINDS


static func _arranca():
	KINDS = JS.conjunto(["monta", "grua", "vagon", "puente", "alarma"])


# Al cargar la sala: ficha de cada uno con sus números
static func monta():
	Mundo.moviles = []
	for o in Mundo.objs:
		if not KINDS.has(o.get("k")):
			continue
		var a = JS.mapea(o.get("arg"), JS.num)
		var c = float(o.get("x", NAN) - 8) / MWorld.T
		if o.get("k") == "monta" or o.get("k") == "grua":
			var v = o.get("k") == "monta"
			var m = {
				o = o, k = o.get("k"), v = v, x = c * MWorld.T, y = o.get("y"), w = JS.num(JS.at(a, 0)) * MWorld.T, a = o.get("y") if v else c * MWorld.T,
				b = JS.num(JS.at(a, 1)) * MWorld.T, per = JS.at(a, 2) if JS.t(JS.at(a, 2)) else 8, t = 0, dx = 0, dy = 0, wait = 0, to = 1, mov = false,
			 }
			o.m = m
			Mundo.moviles.append(m)
		if o.get("k") == "vagon":
			var m2 = {
				o = o, k = "vagon", x = o.get("x", NAN) - 17, y = o.get("y", NAN) - 15, w = 34, a = min(c, JS.num(JS.at(a, 0))) * MWorld.T,
				b = (max(c, JS.num(JS.at(a, 0))) + 1) * MWorld.T - 34, vel = 0, dx = 0, dy = 0, roll = 0, hit = {},
			 }
			o.m = m2
			Mundo.moviles.append(m2)
		if o.get("k") == "puente":
			o.w = JS.at(a, 0)
			o.caido = Campana.one(o.get("id"))
			o.y0 = 1 if o.get("caido") else 0
			if o.get("caido"):
				Mundo.fill(c, float(o.get("y", NAN)) / MWorld.T, JS.num(JS.mas(c, o.get("w"))) - 1, float(o.get("y", NAN)) / MWorld.T, MWorld.PLAT)
		if o.get("k") == "alarma":
			o.rota = Campana.one("rota:" + o.get("id"))

static func tick(dt = null):
	for m in Mundo.moviles:
		var x = m.get("x")
		var y = m.get("y")
		if m.get("k") == "vagon":
			Artes.rueda(m, dt)
		else:
			Artes.viaja(m, dt)
		m.dx = m.get("x", NAN) - x
		m.dy = m.get("y", NAN) - y
		Artes.lleva(m)
	for o in Mundo.objs:
		if o.get("k") == "puente" and o.get("caido") and o.get("y0", NAN) < 1:
			o.y0 = min(1, o.get("y0", NAN) + dt * 2.6)
		elif o.get("k") == "alarma" and o.get("suena", NAN) > 0:
			Artes.repica(o, dt)

# Montacargas y grúa: arrancan suaves, paran suaves y esperan arriba y abajo. El montacargas solo se mueve si alguien va encima o lo llama
static func viaja(m = null, dt = null):
	if m.get("wait", NAN) > 0:
		m.wait = m.get("wait") - dt
		return
	if m.get("v") and not m.get("mov"):
		if Artes.encima(m, Juego.player):
			m.quieto = m.get("quieto", 0) + dt
			if m.get("quieto", NAN) > 0.45:
				Artes.arranca(m)
		else:
			m.quieto = 0
		return
	m.t = MWorld.clamp(m.get("t", NAN) + m.get("to", NAN) * dt / JS.num(m.get("per")), 0, 1)
	var u = m.get("t", NAN) * m.get("t", NAN) * (3 - 2 * m.get("t", NAN))
	var at = m.get("a", NAN) + (m.get("b", NAN) - m.get("a", NAN)) * u
	var p = Juego.player
	if m.get("v") and Artes.encima(m, p) and at < m.get("y", NAN) and Mundo.boxHits(p.x - p.w / 2.0, at - p.h, p.x + p.w / 2.0, at - 1):
		m.t = m.get("t") - m.get("to", NAN) * dt / JS.num(m.get("per"))
		return
	if m.get("v"):
		m.y = at
	else:
		m.x = at
	m.crujeT = m.get("crujeT", 0) - dt
	if m.get("crujeT") <= 0:
		m.crujeT = 0.42
		Sonido.place(m.get("x", NAN) + m.get("w", NAN) / 2.0, m.get("y"), func(): return Sonido.play("cadena"), 0.35)
	if m.get("t", NAN) <= 0 or m.get("t", NAN) >= 1:
		m.to = -m.get("to", NAN)
		m.mov = false
		m.quieto = -1
		m.wait = 0.6 if m.get("v") else 1.1
		Sonido.place(m.get("x"), m.get("y"), func(): return Sonido.play("thud"), 0.6)
		if not m.get("v"):
			m.mov = true

static func arranca(m = null):
	if m.get("mov"):
		return
	m.mov = true
	m.quieto = 0
	Sonido.place(m.get("x"), m.get("y"), func(): return Sonido.play("palanca"))

static func llama(o = null):
	Artes.arranca(o.get("m"))

# Vagoneta: rueda hasta que se cansa, atropella al que pille y rebota en el tope
static func rueda(m = null, dt = null):
	if abs(m.get("vel", NAN)) < 4:
		m.vel = 0
		return
	m.vel = m.get("vel") * pow(0.72, dt)
	m.x = m.get("x") + m.get("vel", NAN) * dt
	m.roll = m.get("roll") + m.get("vel", NAN) * dt
	if m.get("x", NAN) < m.get("a", NAN) or m.get("x", NAN) > m.get("b", NAN):
		m.x = MWorld.clamp(m.get("x"), m.get("a"), m.get("b"))
		if abs(m.get("vel", NAN)) > 90:
			Sonido.place(m.get("x"), m.get("y"), func(): return Sonido.play("clang"))
			Juego.shake(3)
			VFX.quake(m.get("x", NAN) + m.get("w", NAN) / 2.0, m.get("y", NAN) + 15, 20, 0.12)
		m.vel = m.get("vel") * -0.35
	var s = abs(m.get("vel", NAN))
	var d = sign(m.get("vel", NAN))
	var front = m.get("x", NAN) + m.get("w", NAN) if d > 0 else m.get("x")
	var base = m.get("y", NAN) + 15
	if s > 40 and JS.azar() < dt * s * 0.12:
		FX.add(front - d * 26, base, -d * MWorld.rnd(20, 90), MWorld.rnd(-70, -10), 0.3, MArtPalette.PAL.ember[4], 1, 300)
	m.crujeT = m.get("crujeT", 0) - dt
	if m.get("crujeT") <= 0:
		m.crujeT = MWorld.clamp(26.0 / s, 0.1, 0.5)
		Sonido.place(front, base, func(): return Sonido.play("paso", 3), min(1, s / 200.0))
	if s < 85:
		return
	for e in Juego.enemies:
		if not e.dead and not e.asleep and not e.under and not e.rising > 0 and not JS.gt(m.get("hit").get(e), Juego.time) and JS.gt(e.y, m.get("y", NAN) + 3) and e.y - e.h < base and abs(e.x - (m.get("x", NAN) + m.get("w", NAN) / 2.0)) < m.get("w", NAN) / 2.0 + e.w / 2.0:
			JS.mete(m.get("hit"), e, Juego.time + 0.8)
			e.damage(20 + s * 0.12, { dir = d, blast = true, x = front, y = e.y - 8 })
			if not e.dead and not MEnemies.KINDS.get(JS.k(e.kind)).get("heavy"):
				e.vx = m.get("vel", NAN) * 1.1
				e.vy = -170
			elif MEnemies.KINDS.get(JS.k(e.kind)).get("heavy"):
				m.vel = m.get("vel") * 0.35
			Juego.style("vagoneta", 26)
			Sonido.play("thud")
	for k in Mundo.barrels:
		if k.get("on") and not k.get("fuse") and k.get("y", NAN) > m.get("y", NAN) and abs(k.get("x", NAN) - front) < 12:
			k.fuse = 0.001
			m.vel = m.get("vel") * -0.4
	var p = Juego.player
	if s > 130 and not Artes.encima(m, p) and JS.gt(p.y, m.get("y", NAN) + 3) and p.y - p.h < base and abs(p.x - (m.get("x", NAN) + m.get("w", NAN) / 2.0)) < m.get("w", NAN) / 2.0 + 4:
		p.hurt(10, p.x - d)

static func empuja(m = null, dir = null, k = null):
	m.vel = MWorld.clamp(m.get("vel", NAN) + dir * k, -340, 340)
	m.get("hit").clear()

static func encima(m = null, e = null):
	return JS.eq(e.sobre, m) and not e.dead

# World.move: una plataforma que se mueve solo sostiene a quien le cae encima desde arriba
static func pisa(e = null, y0 = null):
	var hw = e.w / 2.0
	e.sobre = null
	if e.drop > 0 or e.noGrav:
		return
	for m in Mundo.moviles:
		if e.x + hw > m.get("x", NAN) and e.x - hw < m.get("x", NAN) + m.get("w", NAN) and JS.le(y0, m.get("y", NAN) + 5) and JS.ge(e.y, m.get("y", NAN) - 0.5) and e.vy >= 0 and not (e.ground and JS.lt(e.y, m.get("y", NAN) - 0.6)):
			e.y = m.get("y")
			e.fallV = e.fallV if e.ground else e.vy
			e.vy = 0
			e.ground = true
			e.onPlat = true
			e.sobre = m
			return

static func lleva(m = null):
	if not m.get("dx") and not m.get("dy"):
		return
	for e in [Juego.player] + Juego.enemies:
		if not JS.eq(e.sobre, m) or e.dead:
			continue
		var nx = e.x + m.get("dx", NAN)
		var hw = e.w / 2.0
		if m.get("dx") and not Mundo.boxHits(nx - hw, e.y - e.h + 1, nx + hw, e.y - 1):
			e.x = nx
		e.y = m.get("y")

# ---- Balas, culatazos y explosiones ----
static func tiro(x = null, y = null, dir = null, W = null):
	for o in Mundo.objs:
		if o.get("k") == "vagon":
			var m = o.get("m")
			if x > m.get("x", NAN) and x < m.get("x", NAN) + m.get("w", NAN) and y > m.get("y", NAN) and y < m.get("y", NAN) + 15:
				Artes.empuja(m, dir, 60 if W.get("pellets", NAN) > 1 else 230 if W.get("pierce") else 120)
				Sonido.play("clang")
				Luces.spark(x, y, 70, MArtPalette.PAL.ember[4], 0.7, 0.08)
				return true
		elif o.get("k") == "puente" and not o.get("caido"):
			if abs(x - o.get("x", NAN)) < 5 and y < o.get("y", NAN) - 4 and y > o.get("y", NAN) - 74:
				Artes.suelta(o)
				return true
		elif o.get("k") == "alarma" and not o.get("rota"):
			if abs(x - o.get("x", NAN)) < 7 and y < o.get("y", NAN) - 26 and y > o.get("y", NAN) - 44:
				Artes.rompe(o, true)
				return true
	return false

static func golpe(x = null, y = null, r = null, dir = null, k = null):
	for o in Mundo.objs:
		if KINDS.has(o.get("k")):
			if o.get("k") == "vagon" and abs(o.get("m").get("x", NAN) + 17 - x) < r + 17 and abs(o.get("m").get("y", NAN) + 7 - y) < r + 8:
				if not o.get("m").get("golpeT", NAN) > Juego.time:
					o.get("m").golpeT = Juego.time + 0.2
					Artes.empuja(o.get("m"), dir if dir else (1 if JS.gt(o.get("m").get("x", NAN) + 17, x) else -1), k)
					Sonido.play("clang")
			elif o.get("k") == "puente" and not o.get("caido") and abs(o.get("x", NAN) - x) < r + 4 and JS.gt(y, o.get("y", NAN) - 80) and JS.lt(y, o.get("y", NAN) + 6):
				Artes.suelta(o)
			elif o.get("k") == "alarma" and not o.get("rota") and JS.hypot(o.get("x", NAN) - x, o.get("y", NAN) - 34 - y) < r + 6:
				Artes.rompe(o, true)

static func suelta(o = null):
	# cae la pasarela y ya no se vuelve a levantar
	o.caido = true
	Campana.pon(o.get("id"))
	var c = float(o.get("x", NAN) - 8) / MWorld.T
	var r = float(o.get("y", NAN)) / MWorld.T
	Mundo.fill(c, r, JS.num(JS.mas(c, o.get("w"))) - 1, r, MWorld.PLAT)
	Sonido.play("crack")
	var _f2 = func():
		Sonido.play("cadena")
		var _f = func():
			Sonido.play("slam")
			Juego.shake(5)
			for i in 6:
				VFX.puff(o.get("x", NAN) + i / 5.0 * (JS.num(o.get("w")) - 1) * MWorld.T, o.get("y"), 3)
		Juego.later(0.35, _f)
	Sonido.place(o.get("x", NAN) + JS.num(o.get("w")) * 8, o.get("y"), _f2)
	Interfaz.say("La pasarela cae y se queda puesta")
	Juego.style("arte", 12)

# ---- Alarmas ----
static func alarma(e = null):
	return JS.busca(Mundo.objs, func(o = null): return o.get("k") == "alarma" and not o.get("rota") and not o.get("sonada") and not o.get("va") and not o.get("lejos") and abs(o.get("x", NAN) - e.x) < 260 and abs(o.get("y", NAN) - e.y) < 24)

static func suena(o = null, e = null):
	o.sonada = true
	o.va = null
	o.suena = 2.6
	o.ref = 1.6
	o.zona = e.kind
	Interfaz.say("¡La campana! Vienen más")
	Sentidos.ruido(o.get("x"), o.get("y"), 900, "alarma")
	for q in Juego.enemies:
		if not q.dead and not q.asleep and not JS.eq(q.kind, "dummy") and MEnemies.KINDS.get(JS.k(q.kind)).get("human"):
			q.wake()

static func repica(o = null, dt = null):
	# la campana suena un rato y acude un refuerzo, una vez por visita
	o.suena = o.get("suena") - dt
	o.din = o.get("din", 0) - dt
	if o.get("din") <= 0:
		o.din = 0.32
		Sonido.place(o.get("x"), o.get("y"), func(): return Sonido.play("bell"), 0.6)
		VFX.ringOut(o.get("x"), o.get("y", NAN) - 34, 40, MArtPalette.PAL.ember[3])
	var _si = o.get("ref", NAN) > 0
	if _si:
		o.ref = o.get("ref") - dt
		_si = o.get("ref") <= 0
	if _si:
		Artes.refuerzo(o)

static func refuerzo(o = null):
	var _t = {
		linea = ["guarda", "guarda"], direccion = ["guarda", "recaudador"], linde = ["pistolero", "coyote"], polvo = ["bandit", "bandit"],
		entranas = ["recaudador", "guarda"], consagrada = ["sereno"], desague = ["guarda"],
	 }.get(Campana.room.get("zone"))
	var Z = _t if _t != null else ["bandit"]
	var p = Juego.player
	var _f2 = func(s = null):
		var c = 0 if s < 0 else MWorld.MW - 1
		var _f = func(i = null):
			var q = floori(float(o.get("y", NAN)) / MWorld.T) - 1 - i
			return not JS.at(MWorld.SOLID, Mundo.at(c, q))
		return [0, 1, 2].any(_f)
	var side = JS.at(JS.ordena([-1, 1].filter(_f2), func(a = null, b = null): return abs((0 if b < 0 else MWorld.WORLD_W) - p.x) - abs((0 if a < 0 else MWorld.WORLD_W) - p.x)), 0)
	for i2 in Z.size():
		var k = Z[i2]
		var x = (24 + i2 * 16 if side < 0 else MWorld.WORLD_W - 24 - i2 * 16) if side else o.get("x", NAN) + (20 if i2 else -20)
		var e = Enemigo.new(k, x, o.get("y"), { rising = 0, alert = true, minion = true, cd = 1 + i2 * 0.4 })
		if not Mundo.solidPx(x, o.get("y", NAN) - 8):
			Juego.enemies.append(e)
			VFX.vanish(e)

static func rompe(o = null, shot = null):
	o.rota = true
	o.suena = 0
	if o.get("va"):
		o.get("va").mision = null
		o.va = null
	Campana.pon("rota:" + o.get("id"))
	if shot:
		Sonido.play("bell")
		Sonido.play("crack")
		VFX.burst(o.get("x"), o.get("y", NAN) - 34, 22, [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]], 0.14, 9)
		Sentidos.ruido(o.get("x"), o.get("y"), 160, "golpe")
	else:
		Sonido.play("papel")
	Interfaz.say("La campana no volverá a sonar" if shot else "Cuerda cortada. Nadie se ha enterado")
	Juego.style("arte", 12)

# ---- Dibujo ----
static func draw(g = null, t = null, inside = null):
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	var E = MArtPalette.PAL.ember
	for o in Mundo.objs:
		if not KINDS.has(o.get("k")):
			continue
		var x = floori(o.get("x", NAN) * MArtPixel.A + 0.5)
		var y = floori(o.get("y", NAN) * MArtPixel.A + 0.5)
		var m = o.get("m")
		if o.get("k") == "monta" or o.get("k") == "grua":
			var mx = floori(m.get("x", NAN) * MArtPixel.A + 0.5)
			var my = floori(m.get("y", NAN) * MArtPixel.A + 0.5)
			var w = m.get("w", NAN) * MArtPixel.A
			if m.get("v"):
				var top = min(m.get("a", NAN), m.get("b", NAN)) * MArtPixel.A - 90
				var bot = max(m.get("a", NAN), m.get("b", NAN)) * MArtPixel.A
				for q in [mx + 7, mx + w - 9]:
					MArtPixel.R(g, q, max(top, (Juego.cam.get("y", NAN) - 8) * MArtPixel.A), 2, min(my, (Juego.cam.get("y", NAN) + Vista.h + 8) * MArtPixel.A) - max(top, (Juego.cam.get("y", NAN) - 8) * MArtPixel.A), "#0b080a")
				MArtPixel.R(g, mx - 5, bot, w + 10, 3, S[1])
			else:
				var ry = my - 84
				MArtPixel.R(g, min(m.get("a", NAN), m.get("b", NAN)) * MArtPixel.A - 6, ry, abs(m.get("b", NAN) - m.get("a", NAN)) * MArtPixel.A + w + 12, 5, MArtPalette.PAL.ink)
				MArtPixel.R(g, min(m.get("a", NAN), m.get("b", NAN)) * MArtPixel.A - 6, ry + 1, abs(m.get("b", NAN) - m.get("a", NAN)) * MArtPixel.A + w + 12, 2, S[2])
				MArtPixel.D(g, mx + w / 2.0, ry + 5, 6, MArtPalette.PAL.ink)
				MArtPixel.D(g, mx + w / 2.0, ry + 5, 4, S[3])
				MArtPixel.L(g, mx + 6, my, mx + w / 2.0, ry + 6, 1, S[3])
				MArtPixel.L(g, mx + w - 6, my, mx + w / 2.0, ry + 6, 1, S[3])
			if not inside.call(mx + w / 2.0, my, w):
				continue
			MArtPixel.R(g, mx - 2, my - 1, w + 4, 11, MArtPalette.PAL.ink)
			MArtPixel.R(g, mx, my, w, 8, W[2])
			MArtPixel.R(g, mx, my, w, 2, W[4])
			for i in range(0, ceili(w), 13):
				MArtPixel.R(g, mx + i, my + 2, 1, 6, W[1])
			for q2 in [mx, mx + w - 5]:
				MArtPixel.R(g, q2, my, 5, 9, S[1])
				MArtPixel.R(g, q2, my, 5, 1, S[4])
			if m.get("v"):
				MArtPixel.R(g, mx + 2, my - 26, 2, 26, S[2])
				MArtPixel.R(g, mx + w - 4, my - 26, 2, 26, S[2])
				MArtPixel.R(g, mx + 2, my - 26, w - 4, 2, S[3])
				var on = m.get("mov")
				MArtPixel.R(g, mx + 4, my - 19, 5, 6, MArtPalette.PAL.ink)
				MArtPixel.R(g, mx + 5, my - 18, 3, 4, E[3] if on else S[1])
		elif o.get("k") == "vagon":
			var mx2 = floori(m.get("x", NAN) * MArtPixel.A + 0.5)
			var my2 = floori(m.get("y", NAN) * MArtPixel.A + 0.5)
			var w2 = m.get("w", NAN) * MArtPixel.A
			var a = m.get("roll", NAN) / 5.0
			MArtPixel.P(g, MArtPalette.PAL.ink, [mx2 - 1, my2 - 1, mx2 + w2 + 1, my2 - 1, mx2 + w2 - 7, my2 + 23, mx2 + 7, my2 + 23])
			MArtPixel.P(g, S[1], [mx2 + 1, my2 + 1, mx2 + w2 - 1, my2 + 1, mx2 + w2 - 8, my2 + 21, mx2 + 8, my2 + 21])
			MArtPixel.R(g, mx2 + 1, my2 + 1, w2 - 2, 2, S[4])
			MArtPixel.R(g, mx2 + 5, my2 + 10, w2 - 10, 2, S[2])
			for i2 in 4:
				MArtPixel.R(g, mx2 + 12 + i2 * 14, my2 + 5, 2, 2, S[3])
			for i3 in 7:
				MArtPixel.R(g, mx2 + 6 + i3 * 8, my2 - 3 - i3 * 5 % 4, 8, 4, "#2a2024" if i3 % 2 else "#3b2d30")
			for q3 in [mx2 + 16, mx2 + w2 - 16]:
				MArtPixel.D(g, q3, my2 + 24, 6, MArtPalette.PAL.ink)
				MArtPixel.D(g, q3, my2 + 24, 4, S[2])
				for j in [0, PI / 2.0]:
					MArtPixel.L(g, q3 - cos(a + j) * 4, my2 + 24 - sin(a + j) * 4, q3 + cos(a + j) * 4, my2 + 24 + sin(a + j) * 4, 1, S[4])
		elif o.get("k") == "puente":
			var w3 = JS.num(o.get("w")) * MArtScenery.Q
			var u = o.get("y0")
			var a2 = -PI / 2.0 * (1 - u * u)
			var n = JS.num(o.get("w")) * 2
			if u >= 1:
				for q4 in [x - 14, x - 16 + w3 - 4]:
					MArtPixel.R(g, q4, y - 22, 3, 22, MArtPalette.PAL.ink)
					MArtPixel.R(g, q4 + 1, y - 22, 1, 22, W[3])
				for i4 in 10:
					var v = i4 / 9.0
					MArtPixel.R(g, x - 13 + v * (w3 - 6), y - 21 + sin(v * PI) * 7, 4, 1, W[4])
				continue
			var x0 = x - 16
			for i5 in range(ceili(n)):
				var d = (i5 + 0.5) * w3 / n
				var px = x0 + cos(a2) * d
				var py = y + sin(a2) * d
				MArtPixel.R(g, px - 8, py - 8, 16, 16, MArtPalette.PAL.ink)
				MArtPixel.R(g, px - 6, py - 6, 12, 12, JS.at(W, 2 + i5 % 2))
				MArtPixel.R(g, px - 6, py - 6, 12, 2, W[4])
			if not o.get("caido"):
				MArtPixel.L(g, x, y - 148, x, y - 6, 4, MArtPalette.PAL.ink)
				MArtPixel.L(g, x, y - 148, x, y - 6, 2, MArtPalette.PAL.sand[4])
				var k = y - 56 + sin(t * 2) * 1
				MArtPixel.D(g, x, k, 5, MArtPalette.PAL.ink)
				MArtPixel.D(g, x, k, 3, MArtPalette.PAL.sand[5] if MArtPalette.PAL.sand[5] else MArtPalette.PAL.sand[4])
				if sin(t * 2.4) > 0.86:
					MArtPixel.R(g, x - 1, k - 2, 2, 2, "#ffffff")
		else:
			# alarma: poste, campana y cuerda
			MArtPixel.R(g, x - 3, y - 92, 6, 92, MArtPalette.PAL.ink)
			MArtPixel.R(g, x - 2, y - 92, 4, 92, W[2])
			MArtPixel.R(g, x - 2, y - 92, 1, 92, W[4])
			MArtPixel.R(g, x - 3, y - 92, 20, 5, MArtPalette.PAL.ink)
			MArtPixel.R(g, x - 2, y - 91, 18, 3, W[3])
			var s = sin(t * 38) * 5 if o.get("suena", NAN) > 0 else 0
			if o.get("rota"):
				MArtPixel.L(g, x + 11, y - 87, x + 13, y - 74, 1, MArtPalette.PAL.sand[3])
				continue
			var bx = x + 11 + s
			MArtPixel.P(g, MArtPalette.PAL.ink, [bx - 4, y - 86, bx + 4, y - 86, bx + 10, y - 66, bx - 10, y - 66])
			MArtPixel.P(g, E[2], [bx - 3, y - 84, bx + 3, y - 84, bx + 8, y - 68, bx - 8, y - 68])
			MArtPixel.P(g, E[4], [bx - 3, y - 84, bx - 1, y - 84, bx - 4, y - 68, bx - 7, y - 68])
			MArtPixel.R(g, bx - 2 - s * 0.6, y - 66, 4, 4, MArtPalette.PAL.ink)
			MArtPixel.L(g, x + 11, y - 64, x + 9, y - 26, 1, MArtPalette.PAL.sand[4])
			if o.get("suena", NAN) > 0:
				for d2 in [-1, 1]:
					MArtPixel.O(g, bx, y - 76, 16 + JS.mod(t * 40, 12), E[3], -0.6 if d2 > 0 else PI - 0.6, 0.6 if d2 > 0 else PI + 0.6, 1)

