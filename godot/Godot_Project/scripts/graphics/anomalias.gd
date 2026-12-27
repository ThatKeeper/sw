class_name Anomalias
extends RefCounted
## ANOMALÍAS. Lo que pasa cerca de la veta y en la Estación Siete cuando nadie lo mira de frente: nada de magia, solo cosas que no encajan.
## Casi todo el rato es una zona quieta que apenas tiembla. De vez en cuando, y nunca en plena pelea, ocurre UN suceso corto y se va.
## No toca reglas: ni la mira, ni los enemigos, ni el mapa saben que esto existe.
# «Anomalias» en js/gfx/anomalias.js

# k: cuánto se nota · estacion: juego de luces, niebla y sucesos propio · cada: segundos entre sucesos [mínimo, máximo]
static var SALA
# Qué puede pasar y cuánto dura. Los de la estación se repiten más de la cuenta, que es justo de lo que se trata
static var SUCESO
static var SUELTO
static var SIETE
static var src = null
static var cfg = null
static var zonas = []
static var ondas = []
static var t = 0
static var k = 0
static var aire = 1
static var ahora = null
static var espera = 6
static var motas = []
static var paso = []
static var pt = 0
static var luz = 1
static var capaX = 0
static var capaY = 0
static var ultimo = ""
static var pelea
static var env
static var lento
static var cuerpo
static var nivel:
	get:
		return _get_nivel()
static var viva:
	get:
		return _get_viva()
static var niebla:
	get:
		return _get_niebla()


static func _arranca():
	SALA = {
		estacion7 = { k = 1, estacion = 1, niebla = 1.5, cada = [7, 15] }, extraccion = { k = 0.9, estacion = 1, niebla = 1.3, cada = [8, 17] },
		salacero = { k = 0.8, estacion = 1, niebla = 1.1, cada = [9, 18] }, criptaveta = { k = 0.6, cada = [12, 26] },
		estomago = { k = 0.6, cada = [12, 26] }, pozohondo = { k = 0.45, cada = [16, 34] }, raizprofunda = { k = 0.6, cada = [12, 26] },
		vetas = { k = 0.35, cada = [20, 40] }, animas = { k = 0.4, cada = [16, 34] }, sala6 = { k = 0.4, cada = [16, 34] },
		eco = { k = 0.35, cada = [18, 36] }, fosacomun = { k = 0.3, cada = [20, 44] },
	 }
	SUCESO = { quieto = 2.6, contra = 2.2, sombra = 5, flota = 3.4, capa = 1.8, apagon = 1.7, corte = 0.32, eco = 2.4, rompe = 0.45 }
	SUELTO = ["quieto", "contra", "sombra", "flota", "capa", "quieto"]
	SIETE = ["quieto", "apagon", "eco", "corte", "sombra", "eco", "flota", "capa", "rompe", "contra"]


static func _get_nivel():
	return Perfiles.now.get("an") if Perfiles.now != null else 0

static func _get_viva():
	return not not cfg != null and JS.gt(nivel, 0)

static func _get_niebla():
	return cfg.get("niebla", NAN) * min(1, k + 0.2) if viva and cfg.get("niebla") else 0

# ---- Zonas: salen de lo que ya hay en la sala (vetas con pulso, tanques, máquinas) ----
static func build():
	Anomalias.src = Scenery.canvas
	Anomalias.ondas = []
	Anomalias.zonas = []
	Anomalias.ahora = null
	Anomalias.paso = []
	Anomalias.k = 0
	Anomalias.aire = 1
	Anomalias.capaY = 0
	Anomalias.capaX = 0
	var id = Mundo.room.get("id") if Juego.camp and Mundo.room != null else ""
	Anomalias.cfg = SALA.get(JS.k(id)) if SALA.get(JS.k(id)) != null else null
	var C = cfg
	var add = func(x = null, y = null, r = null, k2 = null, tipo = null): zonas.append({ x = x, y = y, r = r, k = k2, tipo = tipo, s = x * 0.037 + y * 0.011, cerca = 0 })
	for _d in Decor.hearts if Decor.hearts != null else []:
		var x = _d[0]
		var y = _d[1]
		add.call(x, y, 150, 1 if C != null else 0.4, "veta")
	if not C != null:
		return
	if C.get("estacion"):
		var ps = Salas.parse(Mundo.room.get("d"))
		var n = 0
		for p in ps:
			var x2 = JS.num(JS.at(p, 1)) * MArtScenery.Q + MArtScenery.Q / 2.0
			var y2 = JS.num(JS.at(p, 2)) * MArtScenery.Q
			if JS.at(p, 0) == "tank":
				add.call(x2, y2 - 44, 92, 0.55, "tanque")
			elif JS.at(p, 0) == "machine":
				add.call(x2, y2 - 50, 130, 0.8, "maquina")
			elif JS.at(p, 0) == "clock":
				add.call(x2, y2, 80, 0.7, "reloj")
			n += 1
			if n > 80:
				break
	if not zonas.size():
		var r = MArtPixel.seeded(JS.reduce(JS.lista(id), func(a = null, q = null): return JS.i32(a * 31 + q.unicode_at(0)), 3))
		var i = 0
		while i < 40 and zonas.size() < min(4, 1 + MWorld.MW / 34.0):
			var c = int(3 + r.call() * (MWorld.MW - 6))
			var f = int(3 + r.call() * (MWorld.MH - 6))
			if Mundo.at(c, f) == MWorld.AIR and Mundo.at(c, f + 1) == MWorld.AIR and Mundo.at(c, f - 1) == MWorld.AIR and zonas.all(func(q = null): return abs(q.get("x", NAN) - c * MArtScenery.Q) > 460):
				add.call(c * MArtScenery.Q + 16, f * MArtScenery.Q + 16, 110, 0.7, "hueco")
			i += 1
	var r2 = MArtPixel.seeded(77)
	var _f = func(_n = null, i2 = null):
		return {
			x = r2.call() * 4000, y = r2.call() * 4000, z = 0.4 + r2.call() * 0.8, p = r2.call() * 9, k = 1 if i2 % 9 == 0 else 2 if i2 % 3 == 0 else 0, vx = 0,
			vy = 0,
		 }
	Anomalias.motas = JS.hazte(64, _f)

# Un suceso del juego que deja la zona alterada un momento (alguien que se desvanece, un condenado que revienta, la campana...)
static func evento(tipo = null, x = null, y = null, s = 1, k2 = 0.6):
	if s == null:
		s = 1
	if k2 == null:
		k2 = 0.6
	if not nivel or VFX.calm:
		return
	if ondas.size() > 2:
		ondas.pop_front()
	ondas.append({ tipo = tipo, x = x * MArtPixel.A, y = y * MArtPixel.A, r = 130, t = 0, s = s, k = k2 })

static func provoca(n = null):
	Anomalias.ahora = { n = n, t = 0, d = SUCESO.get(n), u = MArtPixel.vr.call(), s = MArtPixel.vr.call() * 99, dir = 1 if MArtPixel.vr.call() < 0.5 else -1 }
	Anomalias.ultimo = n
	if n == "eco":
		ahora.i = max(0, paso.size() - 70)
	if n == "sombra":
		var p = Juego.player
		ahora.x = p.x * MArtPixel.A - ahora.get("dir", NAN) * 150
		ahora.y = p.y * MArtPixel.A
	if Sonido.ctx and cfg != null and cfg.get("estacion") and (n == "apagon" or n == "corte" or n == "rompe"):
		Sonido.noise(0.5, 95, 0.16, "lowpass", 2, 40)
		Sonido.noise(0.08, 3200, 0.025, "bandpass", 5, 2200, 0.05)

static func tick(dt = null):
	if not JS.eq(src, Scenery.canvas):
		Anomalias.build()
	Anomalias.t += dt
	for o in ondas:
		o.t = o.get("t") + dt
	Anomalias.ondas = ondas.filter(func(o2 = null): return o2.get("t", NAN) < o2.get("s", NAN))
	if not viva:
		Anomalias.k = 0
		Anomalias.aire = 1
		Anomalias.luz = 1
		Anomalias.capaY = 0
		Anomalias.capaX = 0
		Anomalias.ahora = null
		return
	var play = Juego.mode == "play"
	var pelea2 = Juego.fighting or Juego.enemies.any(func(e = null): return not e.dead and not e.asleep and e.alert and abs(e.x - Juego.player.x) < 260)
	var p = Juego.player
	var C = cfg
	Anomalias.pelea = pelea2
	Anomalias.k = MWorld.approach(k, C.get("k", NAN) * (0.35 if pelea2 else 1) * (1 if JS.gt(nivel, 1) else 0.6), dt * 0.7)
	for z in zonas:
		z.cerca = MWorld.approach(z.get("cerca"), MWorld.clamp(1.25 - JS.hypot(p.x * MArtPixel.A - z.get("x", NAN), (p.y - 14) * MArtPixel.A - z.get("y", NAN)) / 330.0, 0, 1) if p else 0, dt * 0.9)
	# Sucesos: uno cada vez, espaciados, nunca dos iguales seguidos
	var e = ahora
	if e != null:
		e.t = e.get("t") + dt
		if e.get("t") >= e.get("d", NAN) or pelea2 and e.get("t", NAN) > 0.2:
			Anomalias.ahora = null
	else:
		var _si = play and not pelea2
		if _si:
			Anomalias.espera -= dt
			_si = espera <= 0
		if _si:
			Anomalias.espera = JS.v(MArtPixel.vrnd, C.get("cada").duplicate())
			var L = (SIETE if C.get("estacion") else SUELTO).filter(func(n = null): return n != ultimo or n == "eco")
			if VFX.calm:
				L = ["quieto", "sombra", "contra"]
			elif JS.lt(nivel, 2):
				L = L.filter(func(n = null): return n != "corte" and n != "rompe")
			if paso.size() < 60:
				L = L.filter(func(n = null): return n != "eco")
			Anomalias.provoca(MArtPixel.vpick(L))
	var n = ahora.get("n") if ahora != null else ""
	var u = float(ahora.get("t", NAN)) / ahora.get("d", NAN) if ahora != null else 0
	var env2 = min(1, u * 5, (1 - u) * 4) if ahora != null else 0
	Anomalias.env = env2
	Anomalias.aire = 1 - env2 if n == "quieto" else 1 - env2 * 1.8 if n == "contra" else 1
	Anomalias.luz = 1 - env2 * (0.82 + 0.18 * sin(t * 7)) if n == "apagon" else 1
	var cx = Juego.cam.get("x", NAN) * MArtPixel.A
	var cy = Juego.cam.get("y", NAN) * MArtPixel.A
	var w = Vista.w * MArtPixel.A
	# el fondo llega tarde, y durante un suceso se va por su cuenta
	Anomalias.lento = cx if lento == null or abs(lento - cx) > w else lento + (cx - lento) * min(1, dt * 2.2)
	Anomalias.capaX = MWorld.clamp((lento - cx) * 0.1, -9, 9) * k + (sin(u * PI) * 16 * ahora.get("dir", NAN) if n == "capa" else 0)
	Anomalias.capaY = sin(u * MArtPixel.TAU_) * 4 if n == "capa" else 0
	# Lo que queda de tus pasos
	var _si2 = play and p and not p.dead
	if _si2:
		Anomalias.pt -= dt
		_si2 = pt <= 0
	if _si2:
		Anomalias.pt = 0.05
		if cuerpo != null:
			paso.append([p.x, p.y, cuerpo])
			if paso.size() > 130:
				paso.pop_front()
	Anomalias.polvo(dt)

static func huella(c = null):
	Anomalias.cuerpo = c

# Partículas suspendidas: cuelgan del aire de la sala, no de la cámara. Unas suben, otras se paran, las encendidas huyen o se acercan
static func polvo(dt = null):
	var w = Vista.w * MArtPixel.A + 80
	var h = Vista.h * MArtPixel.A + 80
	var cx = Juego.cam.get("x", NAN) * MArtPixel.A - 40
	var cy = Juego.cam.get("y", NAN) * MArtPixel.A - 40
	var p = Juego.player
	var px = p.x * MArtPixel.A
	var py = p.y * MArtPixel.A - 26
	var t2 = t
	var a = aire
	for m in motas:
		var ax = sin(t2 * 0.21 + m.get("p", NAN)) * 3
		var ay = -15 * m.get("z", NAN) if m.get("k") == 2 else cos(t2 * 0.17 + m.get("p", NAN) * 2) * 2
		var dx = m.get("x", NAN) - px
		var dy = m.get("y", NAN) - py
		var _t = JS.hypot(dx, dy)
		var d = _t if _t else 1
		if m.get("k") == 1:
			var f = 26 if d < 150 else -9 if d < 300 else 0
			ax += dx / d * f
			ay += dy / d * f
		elif d < 60:
			ax += p.vx * 0.12
		m.vx = m.get("vx") + (ax - m.get("vx", NAN)) * min(1, dt * 1.4)
		m.vy = m.get("vy") + (ay - m.get("vy", NAN)) * min(1, dt * 1.4)
		m.x = m.get("x") + m.get("vx", NAN) * dt * a
		m.y = m.get("y") + m.get("vy", NAN) * dt * a
		m.X = cx + fmod(fmod(m.get("x", NAN) - cx, w) + w, w)
		m.Y = cy + fmod(fmod(m.get("y", NAN) - cy, h) + h, h)
		m.x = m.get("X")
		m.y = m.get("Y")

# ---- Lo que preguntan los demás ----
# Un péndulo cerca de una zona no cuelga recto; en 'quieto' se queda como esté
static func tuerce(x = null, y = null):
	if not viva:
		return 0
	var r = 0
	for z in zonas:
		var d = JS.hypot(z.get("x", NAN) - x, z.get("y", NAN) - y)
		if d < z.get("r", NAN) * 2:
			r += sin(t * 0.43 + z.get("s", NAN)) * 0.3 * k * z.get("k", NAN) * (1 - d / z.get("r", NAN) / 2.0) * sign(z.get("x", NAN) - x if z.get("x", NAN) - x else 1)
	return MWorld.clamp(r, -0.35, 0.35)

# Cacharros que se separan un dedo del suelo
static func flota(q = null):
	var e = ahora
	if not e != null or e.get("n") != "flota" or not viva or q.get("d").get("h", NAN) > 15:
		return 0
	var s = sin(q.get("x", NAN) * 7.7 + e.get("s", NAN))
	return 0 if s < -0.1 else floori(env * (7 + s * 10) + sin(t * 1.7 + q.get("x", NAN)) * 1.5 * env + 0.5)

# Faroles de la estación: color enfermo y tubos que no terminan de encender. Devuelve [fuerza, color]
static func lampara(l = null, t2 = null):
	if not viva:
		return null
	var C = cfg
	JS.put(l, "apaga", 0)
	if not C.get("estacion"):
		return [luz, null] if luz < 1 else null
	var s = JS.num(JS.g(l, "i")) * 12.9 + 3
	var mala = sin(s * 78.2) > 0.1
	var k2 = luz
	if mala:
		var q = sin(t2 * 0.9 + s) + sin(t2 * 2.3 + s * 2)
		if q > 0.75:
			k2 *= 0.95 if sin(t2 * 37 + s) > 0.1 or VFX.calm else 0.3
	var p = Juego.player
	var d = JS.hypot(p.x - JS.num(JS.g(l, "x")), p.y - JS.num(JS.g(l, "y"))) if p else 999
	if JS.mod(JS.num(JS.g(l, "i")), 3) == 1 and d < 78:
		k2 *= 0.35 + d / 120.0
	JS.put(l, "apaga", 1 - k2)
	# una de cada tres baja cuando te pones debajo
	return [k2, "#d8b088" if JS.mod(JS.num(JS.g(l, "i")), 4) == 2 else "#b4cfa0"]

static func lights(add = null):
	if not viva:
		return
	var t2 = t
	var K = k
	var est = cfg.get("estacion")
	for z in zonas:
		var v = sin(t2 * 0.8 + z.get("s", NAN)) * 0.5 + 0.5
		var w = sin(t2 * 0.31 + z.get("s", NAN) * 3)
		if z.get("tipo") == "tanque":
			add.call(z.get("x"), z.get("y"), 150, "#8fbf9a", K * (0.16 + v * 0.16 + z.get("cerca", NAN) * (0.5 if w > 0 else -0.3)), { sh = 0, z = 0.3, vol = 0.5 })
		elif z.get("tipo") == "reloj":
			add.call(z.get("x"), z.get("y"), 90, MArtPalette.PAL.bone[3], K * z.get("cerca", NAN) * 0.35, { sh = 0 })
		else:
			add.call(z.get("x", NAN) + sin(t2 * 0.5 + z.get("s", NAN)) * 30, z.get("y", NAN) + cos(t2 * 0.37 + z.get("s", NAN)) * 22, 190, "#9ab8a0" if est else MArtPalette.PAL.violet[3], K * z.get("k", NAN) * (0.2 + v * 0.22 + z.get("cerca", NAN) * 0.35), { sh = 0, z = 0.25, vol = 0.4 })
	# Contraluz que sale de donde no hay lámpara: por detrás de la pared, a ras de suelo, y se cuela en parte por todo
	var p = Juego.player
	var e = ahora
	if p and not p.dead:
		var near = JS.reduce(zonas, func(a = null, z2 = null): return max(a, z2.get("cerca", NAN) * z2.get("k", NAN)), 0)
		var g = K * near * (0.35 + 0.25 * sin(t2 * 1.1))
		if g > 0.03:
			add.call(p.x * MArtPixel.A + sin(t2 * 0.23) * 90, p.y * MArtPixel.A + 58, 180, "#bcd8b4" if est else MArtPalette.PAL.violet[4], g, { sh = 0, z = 0.12 })
		if e != null and e.get("n") == "apagon":
			add.call(p.x * MArtPixel.A - e.get("dir", NAN) * 190, p.y * MArtPixel.A - 30, 330, "#c8dcc0", env * 0.55 * (1 if sin(t2 * 31) > -0.3 or VFX.calm else 0.35), { sh = 0, z = 0.15 })
	for m in motas:
		if m.get("k") == 1 and m.get("p", NAN) < 3.4:
			add.call(m.get("X"), m.get("Y"), 40, "#c8e0b8" if est else MArtPalette.PAL.violet[4], 0.35 * K, { sh = 0 })

# Tinte de la luz general, en lineal
static func tinte(c = null):
	if not viva:
		return
	var k2 = k
	if cfg.get("estacion"):
		JS.put(c, 0, JS.at(c, 0) * (1 - 0.2 * k2))
		JS.put(c, 1, JS.at(c, 1) * (1 + 0.02 * k2))
		JS.put(c, 2, JS.at(c, 2) * (1 - 0.09 * k2))
	var l = 0.6 + 0.4 * luz
	for i in 3:
		JS.put(c, i, JS.at(c, i) * l)

# ---- Dibujo ----
# En el decorado: sombras sin dueño y el eco de tus propios pasos. Planas, sin contorno y muy por debajo de cualquier enemigo
static func fondo(g = null, inside = null):
	if not viva or Juego.mode == "title":
		return
	var e = ahora
	var p = Juego.player
	var K = k
	if e != null and e.get("n") == "sombra" and cuerpo != null:
		var u = float(e.get("t", NAN)) / e.get("d", NAN)
		var x = e.get("x", NAN) + e.get("dir", NAN) * u * 190
		var d = abs(x - p.x * MArtPixel.A)
		var a = env * 0.42 * MWorld.clamp(d / 70.0, 0.15, 1)
		var c = Anomalias.sil(floori(e.get("t", NAN) * 3) % 2 * 2)
		g.save()
		g.globalAlpha = a
		g.translate(floori(x + 0.5), floori(e.get("y", NAN) + 0.5))
		g.scale(e.get("dir", NAN) * 1.25, 1.5 + sin(e.get("t", NAN) * 0.9) * 0.12)
		g.drawImage(c, -JS.g(c, "ox"), -JS.g(c, "oy"))
		g.restore()
	if e != null and e.get("n") == "eco":
		var q = JS.at(paso, min(paso.size() - 1, e.get("i", NAN) + floori(e.get("t", NAN) / 0.05)))
		if q != null and JS.hypot(JS.num(JS.at(q, 0)) - p.x, JS.num(JS.at(q, 1)) - p.y) > 14:
			var c2 = Sprites.flat(JS.at(q, 2), "#8fa898")
			var x2 = floori(JS.num(JS.at(q, 0)) * MArtPixel.A + 0.5)
			var y = floori(JS.num(JS.at(q, 1)) * MArtPixel.A + 0.5)
			var a2 = env * 0.3
			var H = JS.g(c2, "height")
			g.globalAlpha = a2
			for i in range(0, H, 6):
				var o = floori(sin(i * 1.7 + floori(e.get("t", NAN) * 9)) * 2 + 0.5)
				if sin(i * 5.1 + floori(e.get("t", NAN) * 7)) > -0.55:
					g.drawImage(c2, 0, i, JS.g(c2, "width"), 5, x2 - JS.g(c2, "ox") + o, y - JS.g(c2, "oy") + i, JS.g(c2, "width"), 5)
			g.globalAlpha = 1
	# la sombra del forastero, que a veces no es la suya
	for z in zonas:
		if z.get("cerca", NAN) > 0.35 and cuerpo != null and p.ground and not pelea:
			var c3 = Anomalias.sil(floori(t * 0.6 + z.get("s", NAN)) % 4)
			var x3 = p.x * MArtPixel.A + sin(t * 0.35 + z.get("s", NAN)) * 34
			var y2 = p.y * MArtPixel.A
			g.save()
			g.globalAlpha = 0.2 * K * (z.get("cerca", NAN) - 0.35) / 0.65
			g.translate(floori(x3 + 0.5), floori(y2 + 0.5))
			g.scale(p.face * 1.05, 1.18)
			g.drawImage(c3, -JS.g(c3, "ox"), -JS.g(c3, "oy"))
			g.restore()
			break
	# humo que baja, da la vuelta y vuelve a entrar
	if JS.gt(FX.keep, 0.3):
		for z2 in zonas:
			if z2.get("tipo") == "reloj" or not inside.call(z2.get("x"), z2.get("y"), z2.get("r", NAN) + 30):
				continue
			var n = 3 if z2.get("tipo") == "tanque" else 6
			for i2 in n:
				var u2 = fmod(fmod(t * 0.07 * (-1 if aire < 0 else 1) + float(i2) / n + z2.get("s", NAN), 1) + 1, 1)
				var a3 = -u2 * MArtPixel.TAU_ * 0.8 + z2.get("s", NAN)
				var r = z2.get("r", NAN) * (0.75 - u2 * 0.62)
				g.globalAlpha = 0.16 * K * z2.get("k", NAN) * sin(u2 * PI)
				MArtPixel.D(g, z2.get("x", NAN) + cos(a3) * r, z2.get("y", NAN) + sin(a3) * r * 0.6, 7 + u2 * 9, "#46564e" if cfg.get("estacion") else "#3c3352")
			g.globalAlpha = 1

static func sil(i = null):
	return Sprites.flat(Sprites.dame(("hidle" + JS.s(i)) + ",0", 1, func(g = null): return Forastero.draw(g, { a = "idle", f = i, sway = 0 })), "#06080a")

static func aireo(g = null, inside = null):
	if not viva:
		return
	var n = JS.ent(motas.size() * min(1, JS.num(FX.keep)) * (0.5 + k * 0.5))
	for i in n:
		var m = JS.at(motas, i)
		if m.get("k") == 1 or m.get("X") == null:
			continue
		MArtPixel.R(g, m.get("X"), m.get("Y"), 2 if m.get("z", NAN) > 0.9 else 1, 2 if m.get("k") == 2 else 1, ("#9fb0a0" if m.get("z", NAN) > 0.8 else "#5c6c62") if cfg.get("estacion") else "#8d7ba0" if m.get("z", NAN) > 0.8 else "#524a5c")

static func brillo(g = null):
	if not viva:
		return
	for m in motas:
		if m.get("k") == 1 and m.get("X") != null and sin(t * 1.9 + m.get("p", NAN) * 3) > -0.5:
			var f = floori(t * 5 + m.get("p", NAN)) % 7
			MArtPixel.R(g, m.get("X"), m.get("Y"), 2 if f else 5, 4 if f == 3 else 1, "#d4e4c4" if cfg.get("estacion") else MArtPalette.PAL.violet[4])

# ---- Deformación de la imagen ----
# Zonas para el sombreador: x, y, radio, fuerza. Las más cercanas al centro primero, tres como mucho
static func grietas(cam = null, w = null, h = null):
	var L = []
	if not nivel or VFX.calm or Juego.mode != "play" and Juego.mode != "talk":
		return L
	var on = func(x = null, y = null, r = null): return x + r > cam.get("x", NAN) and x - r < cam.get("x", NAN) + w and y + r > cam.get("y", NAN) and y - r < cam.get("y", NAN) + h
	for o in ondas:
		var u = float(o.get("t", NAN)) / o.get("s", NAN)
		if on.call(o.get("x"), o.get("y"), o.get("r")):
			L.append([o.get("x"), o.get("y"), o.get("r", NAN) * (0.6 + u * 0.7), o.get("k", NAN) * (1 - u)])
	if viva:
		for z in zonas:
			if on.call(z.get("x"), z.get("y"), z.get("r")):
				var b = pow(max(0, sin(t * 0.45 + z.get("s", NAN))), 2)
				L.append([
					z.get("x"), z.get("y"), z.get("r"),
					k * z.get("k", NAN) * (0.12 + 0.3 * b + 0.45 * z.get("cerca", NAN)) * (0.3 if ahora != null and ahora.get("n") == "quieto" else 1),
				])
	if JS.gt(nivel, 1):
		for e in Juego.enemies:
			if L.size() < 4 and not e.dead and not e.under and not e.asleep and MEnemies.KINDS.get(JS.k(e.kind)).get("ghost") and on.call(e.x * MArtPixel.A, e.y * MArtPixel.A, 80):
				L.append([e.x * MArtPixel.A, (e.y - e.h / 2.0) * MArtPixel.A, 74, 0.26])
	return JS.ordena(L.filter(func(q = null): return JS.gt(JS.at(q, 3), 0.02)), func(a = null, b2 = null): return JS.at(b2, 3) - JS.at(a, 3)).slice(0, 4)

# Franja corrida, altura, grosor y trozos descolocados
static func corte(h = null):
	var e = ahora
	if not e != null or not viva or VFX.calm or e.get("n") != "corte" and e.get("n") != "rompe":
		return null
	var f = floori(e.get("t", NAN) * 16)
	return [env * k * 9 * e.get("dir", NAN), fmod(e.get("u", NAN) * 0.7 + 0.12 + f * 0.017, 1) * h, 9 + fmod(f * 7 + e.get("s", NAN), 16), 0] if e.get("n") == "corte" else [0, 0, 0, env * k]

# Lo mismo sin tarjeta gráfica: tiras del propio lienzo
static func plano(g = null, cam = null, w = null, h = null):
	if not nivel:
		return
	var c = Anomalias.corte(h)
	if c != null and JS.at(c, 0):
		var y = max(0, floori(JS.at(c, 1) - JS.at(c, 2) + 0.5))
		var H = min(h - y, floori(JS.at(c, 2) * 2 + 0.5))
		for i in range(0, H, 4):
			g.drawImage(Vista.artC, 0, y + i, w, min(4, H - i), floori(JS.at(c, 0) * (0.6 + sin(i * 1.3) * 0.5) + 0.5), y + i, w, min(4, H - i))
	if c != null and JS.at(c, 3):
		var s = MArtPixel.seeded(floori(t * 14))
		var i2 = 0
		while i2 < 7 * JS.at(c, 3):
			var x = int(s.call() * w)
			var y2 = int(s.call() * h)
			g.drawImage(Vista.artC, x, y2, min(60, w - x), min(22, h - y2), int(x + (s.call() - 0.5) * 18), y2, min(60, w - x), min(22, h - y2))
			i2 += 1
	var q = JS.at(Anomalias.grietas(cam, w, h), 0)
	if not q != null or Perfiles.v.get("q", NAN) < 1:
		return
	var X = JS.at(q, 0) - cam.get("x", NAN)
	var Y = JS.at(q, 1) - cam.get("y", NAN)
	var r = JS.at(q, 2)
	var i3 = -r
	while JS.lt(i3, r):
		var y3 = floori(Y + i3 + 0.5)
		var k2 = 1 - float(abs(i3)) / r
		var o = floori(sin(y3 * 0.09 + t * 1.7) * k2 * JS.at(q, 3) * 6 + 0.5)
		var W = sqrt(r * r - i3 * i3) * 0.8
		var x2 = max(0, floori(X - W + 0.5))
		var ww = min(w - x2, floori(W * 2 + 0.5))
		if o and ww > 4 and y3 >= 0 and y3 < h - 4:
			g.drawImage(Vista.artC, x2, y3, ww, 4, x2 + o, y3, ww, 4)
		i3 += 4

static func clear():
	Anomalias.src = null
	Anomalias.ondas = []
	Anomalias.ahora = null
	Anomalias.espera = MArtPixel.vrnd(4, 9)
	Anomalias.cuerpo = null
	Anomalias.lento = null

