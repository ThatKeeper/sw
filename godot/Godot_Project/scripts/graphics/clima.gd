class_name Clima
extends RefCounted
## CLIMA QUE SE VE. Las reglas del tiempo (quién te ve, quién acierta, dónde cae el rayo) siguen en Cielo, que decide QUÉ tiempo hace.
## Aquí se decide CÓMO se ve: valores continuos que suben y bajan despacio, con rachas y variantes, y que leen los demás sistemas:
## el viento (Ambiente, Motas, Destrozos), la niebla y la luz (Luces, Compo), las salpicaduras, los charcos y los relámpagos.
# «Clima» en js/gfx/clima.js

# Valores de llegada por tiempo: agua, arena, niebla, nube, tensión eléctrica, viento
static var TIEMPO
# Lo que cada región pone siempre de su parte, haga el tiempo que haga
static var REGION
# Salas con su propio aire
static var SALA
# cuánto tarda cada uno en llegar, en segundos
static var CLAVES
static var RITMO
static var agua = 0
static var arena = 0
static var bruma = 0
static var nube = 0
static var rayo = 0
static var ceniza = 0
static var seco = 0
static var viento = 0
static var base = 0.1
static var sentido = 1
static var mojado = 0
static var paso = 0
static var t = 0
static var destello = 0
static var rayoX = 0.5
static var ecos = []
static var sala = null
static var fuera = false
static var golpe = null
static var cols = null
static var cv = -1
static var charcos = []
static var sal
static var si = 0
static var rodadoras = []
static var lejos = []
static var rafaga
static var espera
static var resto
static var gotas
static var nivel:
	get:
		return _get_nivel()
static var k:
	get:
		return _get_k()
static var sonido:
	get:
		return _get_sonido()
static var fuerza:
	get:
		return _get_fuerza()


static func _arranca():
	TIEMPO = {
		raso = { viento = 0.55 }, polvareda = { arena = 0.85, viento = 2.5, nube = 0.35 }, lluvia = { agua = 0.62, viento = 1, nube = 0.85, rayo = 0.12 },
		niebla = { bruma = 1, viento = 0.28, nube = 0.3 }, tormenta = { arena = 0.18, viento = 2, nube = 1, rayo = 1, seco = 0.5 },
	 }
	REGION = {
		polvo = { seco = 0.6 }, pueblo = { seco = 0.35 }, linde = { seco = 0.8, ceniza = 0.5 }, ruina = { seco = 0.4 }, consagrada = { ceniza = 0.55 },
		huerto = { ceniza = 0.3 }, noche = { seco = 0.2 },
	 }
	SALA = {
		canon = { viento = 0.5, seco = 0.3 }, canonbermejo = { viento = 0.6, seco = 0.3 }, viaducto = { viento = 0.9 }, puente = { viento = 0.9 },
		acantilado = { viento = 0.7 }, tormenta = { viento = 0.6, nube = 0.35, rayo = 0.3 }, mesa = { viento = 0.5 }, salar = { seco = 0.4, arena = 0.08 },
		ruinasfuerte = { viento = 0.4 }, observatorio = { viento = 0.6 }, chimeneamenor = { ceniza = 0.7 }, tejados = { viento = 0.6 },
		camposanto = { bruma = 0.22 }, bosque = { bruma = 0.2 }, lago = { bruma = 0.18 }, arroyo = { bruma = 0.12 }, cactal = { seco = 0.3 },
	 }
	CLAVES = ["agua", "arena", "bruma", "nube", "rayo", "ceniza", "seco"]
	RITMO = { agua = 5, arena = 6, bruma = 9, nube = 4, rayo = 4, ceniza = 8, seco = 8, viento = 5 }
	sal = JS.hazte(72, func(): return { t = 9 })


# 0 solo el tono, 1 media, 2 todo. Con movimiento reducido, menos aún
static func _get_nivel():
	return Perfiles.now.get("cl") if Perfiles.now != null else 1

static func _get_k():
	return JS.at([0, 0.6, 1], nivel) * max(0.25, min(1, JS.num(FX.keep))) * (0.45 if VFX.calm else 1)

# Qué suena: el tiempo que pesa más ahora mismo
static func _get_sonido():
	return "raso" if not fuera else "lluvia" if agua > 0.08 else "polvareda" if arena > 0.35 else "tormenta" if rayo > 0.5 else "niebla" if bruma > 0.5 else "raso"

static func _get_fuerza():
	return MWorld.clamp(agua * 1.5, 0.35, 1.9) if agua > 0.08 else MWorld.clamp(arena, 0.4, 1.3) if arena > 0.35 else 1

# Un suceso cambia el aire un rato: Clima.evento({ arena: 0.4, viento: 1.5 }, 3)
static func evento(o = null, s = null):
	Clima.golpe = {"o": o, "t": s, "max": s}

# Racha lenta e irregular, de 0 a 1: ninguna lluvia es igual todo el tiempo
static func racha(p = null):
	var t2 = t
	var s = p + (Campana.S.get("cielo").get("n", 0) if Campana.S != null and Campana.S.get("cielo") != null else 0) * 7.3
	return MWorld.clamp(0.5 + sin(t2 * 0.11 + s) * 0.3 + sin(t2 * 0.047 + s * 2.1) * 0.25 + sin(t2 * 0.31 + s * 0.7) * 0.12, 0, 1)

static func meta():
	var out = Cielo.out if Juego.camp else false
	var name = JS.busca(MDataBiomas.BIOME.keys(), func(k2 = null): return JS.eq(MDataBiomas.BIOME.get(k2), Decor.biome)) if Decor.biome != null else "polvo"
	var m = { agua = 0, arena = 0, bruma = 0, nube = 0, rayo = 0, ceniza = 0, seco = 0, viento = 0.08 }
	var _f_sum = func(o = null, k2 = 1):
		if k2 == null:
			k2 = 1
		if o != null:
			for q in JS.claves(o):
				m[q] = m.get(q, 0) + o.get(q, NAN) * k2
	var sum = _f_sum
	if not Juego.camp:
		m.viento = 0.55
		m.seco = 0.4
		return m
	if not out:
		return m
	# la misma tirada decide si viene fuerte o floja
	var W = "raso" if Cielo.quiet else Cielo.weather
	var n = JS.mod(Campana.S.get("cielo").get("r", NAN) * 997, 1) if Campana.S != null and Campana.S.get("cielo") != null else 0.5
	m.viento = 0
	sum.call(TIEMPO.get(W))
	sum.call(REGION.get(JS.k(name)))
	sum.call(SALA.get(Campana.room.get("id")))
	var r = Clima.racha(1)
	var fza = 0.55 + n * 0.6
	m.agua = JS.num(m.get("agua")) * MWorld.clamp(fza * (0.55 + r * 0.85), 0.25, 1.6)
	m.arena = JS.num(m.get("arena")) * (0.7 + r * 0.45)
	m.bruma = m.get("bruma") * (0.75 + r * 0.35)
	m.ceniza = JS.num(m.get("ceniza")) * (0.6 + r * 0.6)
	if JS.gt(m.get("agua"), 0.6):
		m.rayo = m.get("rayo") + (JS.num(m.get("agua")) - 0.6) * 1.2
		m.viento = m.get("viento") + (JS.num(m.get("agua")) - 0.5) * 1.5
		m.bruma = m.get("bruma") + 0.2
	if JS.gt(m.get("agua"), 0):
		m.seco = 0
	# en los duelos se levanta aire
	if Campana.boss != null and Campana.boss.get("on"):
		m.viento = m.get("viento") + 0.7
		m.seco = m.get("seco") + 0.2
	return m

static func tick(dt = null):
	if cv != Materia.version:
		Clima.mapa()
	Clima.t += dt
	var m = Clima.meta()
	var out = not Juego.camp or Cielo.out
	var id = Campana.room.get("id") if Juego.camp and Campana.room != null else ""
	var snap = sala == null or not fuera and out
	if sala != id:
		Clima.sala = id
		Clima.rodadoras = []
		for s in sal:
			s.t = 9
	Clima.fuera = out
	if golpe != null:
		var g = golpe
		g.t = g.get("t") - dt
		var u = min(1, float(g.get("t", NAN)) / g.get("max", NAN) * 2, (g.get("max", NAN) - g.get("t", NAN)) * 4)
		for k2 in JS.claves(g.get("o")):
			m[k2] = m.get(k2, 0) + g.get("o").get(k2, NAN) * max(0, u)
		if g.get("t", NAN) <= 0:
			Clima.golpe = null
	for k3 in CLAVES:
		JS.put(Clima, k3, (m.get(k3) if out else 0) if snap or not out else MWorld.approach(JS.g(Clima, k3), m.get(k3), dt / RITMO.get(k3, NAN)))
	Clima.base = m.get("viento") if snap else base + (m.get("viento", NAN) - base) * min(1, dt / (0.5 if golpe != null else 2.2))
	var key = (Campana.S.get("cielo").get("n", 0) if Campana.S != null and Campana.S.get("cielo") != null else 0) * 5 + id.length()
	var want = 1 if key % 3 else -1
	Clima.sentido = want if snap else MWorld.approach(sentido, want, dt * 0.25)
	# Rachas: el viento respira y de vez en cuando empuja de verdad
	var t2 = t
	var g2 = pow(max(0, sin(t2 * 0.37 + sin(t2 * 0.13) * 2)), 4)
	var f = 0.62 + 0.26 * sin(t2 * 0.7) + 0.16 * sin(t2 * 1.9 + 1) + g2 * 0.6
	Clima.viento = base * f * sentido
	Clima.rafaga = g2
	Clima.paso += viento * dt * Anomalias.aire
	# La tierra tarda en mojarse y mucho más en secarse
	Clima.mojado = min(1, agua * 1.6) if snap else min(1, mojado + dt * agua * 0.11) if agua > 0.05 else max(0, mojado - dt * (0.012 + abs(viento) * 0.006))
	if not out:
		Clima.mojado = 0
	Clima.destello = 0
	for e in ecos:
		e.t = e.get("t") + dt
		if e.get("t", NAN) >= 0:
			Clima.destello = max(destello, e.get("k", NAN) * max(0, 1 - e.get("t", NAN) / e.get("d", NAN)))
	Clima.ecos = ecos.filter(func(e2 = null): return e2.get("t", NAN) < e2.get("d", NAN))
	for l in lejos:
		l.t = l.get("t") + dt
	Clima.lejos = lejos.filter(func(l2 = null): return l2.get("t", NAN) < 0.22)
	var play = Juego.mode == "play" or Juego.mode == "title"
	if rayo > 0.08 and out and play and nivel:
		Clima.espera = (espera if espera != null else MArtPixel.vrnd(2, 6)) - dt * min(1.4, rayo)
		if espera <= 0:
			Clima.espera = MArtPixel.vrnd(5, 13)
			Clima.relampago(MArtPixel.vrnd(0.12, 0.88), MArtPixel.vrnd(0.3, 0.65))
	for s2 in sal:
		s2.t = s2.get("t") + dt
	if nivel and play:
		Clima.llueve(dt)
		Clima.levanta(dt)
		Clima.rueda(dt)

# ---- Relámpagos ----
# u: dónde de la pantalla, de 0 a 1; k: cerca (1) o lejos. Dos destellos, luz con dirección y el trueno, que tarda lo suyo
static func relampago(u = null, k2 = null, truena = true):
	if truena == null:
		truena = true
	var c = VFX.calm
	Clima.rayoX = u
	Clima.ecos = [{ t = 0, d = 0.5, k = k2 * 0.3 }] if c else [{ t = 0, d = 0.11, k = k2 }, { t = -0.15, d = 0.42, k = k2 * 0.75 }]
	if k2 < 0.95:
		var s = MArtPixel.seeded(int(MArtPixel.vr.call() * 1000000))
		var p = []
		var n = 13
		var x = 0
		for i in range(n + 1):
			p.append([x, float(i) / n])
			x += (s.call() - 0.5) * 34
		lejos.append({ t = 0, u = u, k = k2, p = p, r = [int(3 + s.call() * 5), (s.call() - 0.5) * 60] })
	if truena and Sonido.ctx:
		var d = (1 - k2) * 2.6
		Sonido.noise(1.9, 420, 0.32 * k2, "lowpass", 0.5, 45, d)
		Sonido.noise(0.5, 900, 0.16 * k2, "lowpass", 0.6, 90, d)
	if k2 > 0.55:
		if not Clima.golpe != null:
			Clima.golpe = {"o": { viento = 1.1 }, "t": 1.8, "max": 1.8}

# Rayo de los que hacen daño: lo decide Cielo.storm
static func cae(x = null, y = null):
	Clima.relampago(MWorld.clamp(float(x - Juego.cam.get("x", NAN)) / Vista.w, 0, 1), 1, false)
	Luces.spark(x, y - 30, 420, "#cfd8ff", 1.8, 0.3, 1)
	Impactos.quemado(x, y)
	Motas.fan(1, 18, x, y - 4, -PI / 2.0, 1.1, 320, 0.7, ["#cfd8ff", MArtPalette.PAL.ember[4]], 2.2)
	Entorno.temblor(x, y, 90, 0.8)
	Ambiente.gust(x, y, 160, 1)

# ---- Dónde da el cielo ----
# Por columna, la primera casilla que para la lluvia; y los tramos llanos donde se hace charco
static func mapa():
	Clima.cv = Materia.version
	Clima.cols = JS.i32a(MWorld.MW)
	var c = cols
	Clima.charcos = []
	var P = charcos
	var x = 0
	while x < MWorld.MW:
		var y = 0
		while y < MWorld.MH:
			var t2 = Mundo.at(x, y)
			if JS.at(MWorld.SOLID, t2) or t2 == MWorld.PLAT or t2 == MWorld.OOZE:
				break
			y += 1
		JS.put(c, x, y)
		x += 1
	if Decor.biome != null and not Decor.biome.get("sky"):
		return
	var r = MArtPixel.seeded(JS.reduce(JS.lista(Mundo.room.get("id") if Mundo.room != null else "arena"), func(a = null, q = null): return JS.i32(a * 31 + q.unicode_at(0)), 5))
	var x2 = 1
	while x2 < MWorld.MW - 1:
		var y2 = JS.at(c, x2)
		var e = x2
		while e < MWorld.MW - 1 and JS.at(c, e) == y2 and Mundo.at(e, y2) == MWorld.ROCK:
			e += 1
		if e - x2 >= 3:
			var a = x2 + r.call() * 2
			while a + 1.6 < e:
				var w = min(e - a - 0.3, 1.3 + r.call() * 2.6)
				P.append({ x = a * MWorld.T, w = w * MWorld.T, y = y2 * MWorld.T, s = 0.25 + r.call() * 0.6 })
				a += 3 + r.call() * 6
		x2 = max(x2, e - 1)
		x2 += 1

static func suelo(x = null):
	var c = floori(float(x) / MWorld.T)
	return -1 if c < 0 or c >= MWorld.MW or not cols != null else JS.at(cols, c)

static func cubierto(x = null, y = null):
	var r = Clima.suelo(x)
	return r >= 0 and y > r * MWorld.T + 2

# ---- Lluvia que toca el suelo ----
static func llueve(dt = null):
	if agua < 0.04:
		return
	var n = agua * 95 * k * dt + (resto if resto else 0)
	var cam = Juego.cam
	Clima.resto = JS.mod(n, 1)
	n = floori(n)
	while n > 0:
		var x = cam.get("x", NAN) + MArtPixel.vr.call() * Vista.w
		var r = Clima.suelo(x)
		if r < 0 or r >= MWorld.MH:
			n -= 1
			continue
		var y = r * MWorld.T
		if y < cam.get("y", NAN) or y > cam.get("y", NAN) + Vista.h:
			n -= 1
			continue
		Clima.si = (si + 1) % sal.size()
		var s = JS.at(sal, si)
		var ch = 1 if Mundo.at(floori(x / MWorld.T), r) == MWorld.OOZE else 1 if mojado > 0.3 and charcos.any(func(q = null): return JS.g(q, "y") == y and JS.gt(x, JS.g(q, "x")) and JS.lt(x, JS.g(q, "x") + JS.g(q, "w"))) else 0
		s.x = x
		s.y = y + (2.5 if ch and Mundo.at(floori(x / MWorld.T), r) == MWorld.OOZE else 0)
		s.t = 0
		s.ch = ch
		s.k = 0.6 + MArtPixel.vr.call() * 0.6
		if MArtPixel.vr.call() < 0.3:
			Motas.fan(4, 2, x, y - 1, -PI / 2.0, 0.9, 60 + agua * 30, 0.3, ["#8d99b4", "#aab4c8"], 1.1)
		n -= 1
	# también da en los cuerpos
	for e in [Juego.player] + Juego.enemies:
		if e and not e.dead and not e.under and MArtPixel.vr.call() < dt * 26 * agua * k and not Clima.cubierto(e.x, e.y - e.h):
			Motas.fan(4, 2, e.x + MArtPixel.vrnd(-e.w / 2.0, e.w / 2.0), e.y - e.h, -PI / 2.0, 1.2, 55, 0.25, ["#8d99b4", "#aab4c8"], 1)

# Polvo que el viento arranca del suelo seco, arena a ras de tierra y matas rodadoras
static func levanta(dt = null):
	var v = abs(viento)
	var k2 = (seco * 0.5 + arena * 1.6) * max(0, v - 0.35) * (1 - mojado)
	if k2 <= 0.02 or not fuera:
		return
	var K = Entorno.polvo()
	var cam = Juego.cam
	var n = k2 * 26 * k * dt + MArtPixel.vr.call()
	while n > 1:
		var x = cam.get("x", NAN) + MArtPixel.vr.call() * Vista.w
		var r = Clima.suelo(x)
		if r < 1 or r >= MWorld.MH:
			n -= 1
			continue
		Motas.add(2, x, r * MWorld.T - MArtPixel.vrnd(1, 5), viento * MArtPixel.vrnd(20, 52), MArtPixel.vrnd(-22, -3), MArtPixel.vrnd(0.5, 1.1), MArtPixel.vpick(K), MArtPixel.vrnd(1.6, 3.6))
		n -= 1

static func rueda(dt = null):
	var L = rodadoras
	var st = Decor.biome.get("style") if Decor.biome != null else "tierra"
	var v = viento
	if st == "tierra" and fuera and mojado < 0.2 and abs(v) > 0.5 and L.size() < 2 and nivel and Entorno.on and MArtPixel.vr.call() < dt * 0.05 * abs(v):
		var s = -14 if v > 0 else Vista.w + 14
		var x = Juego.cam.get("x", NAN) + s
		var r = Clima.suelo(x)
		if x > 4 and x < MWorld.WORLD_W - 4 and r > 1 and r < MWorld.MH:
			L.append({ x = x, y = r * MWorld.T - 20, vx = v * 50, vy = 0, a = 0, r = MArtPixel.vrnd(5, 8) })
	for q in L:
		q.vx = q.get("vx") + ((v * 78 - q.get("vx", NAN)) * dt * 0.9 + Ambiente.push(q.get("x"), q.get("y")) * 60 * dt)
		q.vy = min(420, q.get("vy", NAN) + 520 * dt - max(0, Ambiente.push(q.get("x"), q.get("y"))) * 300 * dt)
		var nx = q.get("x", NAN) + q.get("vx", NAN) * dt
		var ny = q.get("y", NAN) + q.get("vy", NAN) * dt
		if Mundo.solidPx(nx + sign(q.get("vx", NAN)) * q.get("r", NAN), q.get("y", NAN) - 3):
			q.vx = q.get("vx") * -0.3
			q.vy = -190
		else:
			q.x = nx
		if Mundo.solidPx(q.get("x"), ny + q.get("r", NAN)) or q.get("vy", NAN) > 0 and Mundo.isPlat(floori(float(q.get("x", NAN)) / MWorld.T), floori((ny + q.get("r", NAN)) / MWorld.T)) and floori((q.get("y", NAN) + q.get("r", NAN) - 0.1) / MWorld.T) < floori((ny + q.get("r", NAN)) / MWorld.T):
			if q.get("vy", NAN) > 60:
				Motas.fan(2, 2, q.get("x"), q.get("y", NAN) + q.get("r", NAN), -1.57, 1, 26, 0.5, Entorno.polvo(), 2.2)
			q.vy = -q.get("vy", NAN) * 0.55 - 26 * abs(v) if q.get("vy", NAN) > 40 else 0
		else:
			q.y = ny
		q.a = q.get("a") + q.get("vx", NAN) * dt / q.get("r", NAN)
	Clima.rodadoras = L.filter(func(q2 = null): return q2.get("x", NAN) > Juego.cam.get("x", NAN) - 60 and q2.get("x", NAN) < Juego.cam.get("x", NAN) + Vista.w + 60 and q2.get("x", NAN) > -20 and q2.get("x", NAN) < MWorld.WORLD_W + 20 and q2.get("y", NAN) < MWorld.WORLD_H + 40)

# ---- Dibujo ----
static func gota(z = null, s = null, c = null):
	var k2 = (((JS.s(z) + ",") + JS.s(s)) + ",") + c
	var _t = gotas
	if not _t != null:
		Clima.gotas = {}
		_t = gotas
	var m = _t
	if not m.get(k2):
		var l = JS.at([8, 13, 19], z)
		var _d = MArtPixel.mkCanvas(abs(s) + 3, l + 1)
		var cv2 = _d[0]
		var g = _d[1]
		for i in l:
			MArtPixel.R(g, (0 if s > 0 else -s) + float(s * i) / l, i, 2 if z > 1 and i > l * 0.4 else 1, 1, c + "66" if i < l * 0.35 else c)
		m[k2] = cv2
	return m.get(k2)

# Detrás del decorado: lejanía que se borra, cortina de lluvia y el rayo entre las nubes
static func fondo(g = null, cam = null, w = null, h = null):
	if not fuera or not Juego.camp:
		return
	var t2 = t
	for l in lejos:
		if l.get("t", NAN) > 0.07 and l.get("t", NAN) < 0.13:
			continue
		var x = l.get("u", NAN) * w
		var H = h * (0.4 + l.get("k", NAN) * 0.2)
		for i in range(1, l.get("p").size()):
			var _d = JS.at(l.get("p"), i - 1)
			var a = _d[0]
			var b = _d[1]
			var _d2 = l.get("p")[i]
			var c = _d2[0]
			var d = _d2[1]
			MArtPixel.L(g, x + a, b * H, x + c, d * H, 3 if l.get("k", NAN) > 0.5 else 2, "#8a92c8")
			MArtPixel.L(g, x + a, b * H, x + c, d * H, 1, "#f2f4ff")
			if i == l.get("r")[0]:
				MArtPixel.L(g, x + a, b * H, x + a + l.get("r")[1], b * H + 46, 1, "#c4caf0")
	var far = min(0.72, arena * 0.62 + bruma * 0.4 + agua * 0.16)
	if far > 0.02:
		var c2 = "#b98350" if arena > bruma else "#8c94a6"
		g.globalAlpha = far * 0.55
		MArtPixel.R(g, 0, 0, w, h, c2)
		g.globalAlpha = far * 0.6
		for i2 in 4:
			var x2 = fmod(fmod(i2 * 377 + paso * 90 - cam.get("x", NAN) * 0.3, w + 480) + w + 480, w + 480) - 240
			g.drawImage(Luz.disc(240, c2), x2 - 240, h * (0.35 + i2 % 3 * 0.17) - 240)
		g.globalAlpha = 1
	if agua > 0.03 and nivel:
		Clima.cortina(g, cam, w, h, 0, int(agua * 150 * k), 0.45)

static func cortina(g = null, cam = null, w = null, h = null, z = null, n = null, par = null):
	var c = JS.at(["#4e5a72", "#7d89a4", "#aab4c8"], z)
	var v = JS.at([560, 820, 1060], z)
	var s = MWorld.clamp(floori(viento * JS.at([3, 5, 7], z) + 0.5), -14, 14)
	var im = Clima.gota(z, s, c)
	var sl = float(s) / JS.at([8, 13, 19], z)
	var t2 = t
	var W = w + 60
	var H = h + 40
	for i in n:
		var Y = fmod(fmod(i * 53.7 * (z + 1.3) + t2 * v * (0.85 + fmod(i * 0.618, 1) * 0.3) - cam.get("y", NAN) * par, H) + H, H)
		var x = fmod(fmod(i * 97.3 + Y * sl - cam.get("x", NAN) * par, W) + W, W) - 30
		var y = Y - 20
		if par == 1:
			var r = Clima.suelo((x + cam.get("x", NAN)) / MArtPixel.A)
			if r >= 0 and y + cam.get("y", NAN) > r * MArtScenery.Q - 8:
				continue
		g.drawImage(im, floori(x + 0.5), floori(y + 0.5))

# Sobre el decorado: suelo oscuro de agua, charcos que responden, salpicaduras
static func suelos(g = null, inside = null):
	var m = mojado
	if m > 0.02 and cols != null and fuera:
		var x0 = max(0, JS.ent(float(Juego.cam.get("x", NAN)) / MWorld.T))
		var x1 = min(MWorld.MW - 1, JS.ent(float(Juego.cam.get("x", NAN) + Vista.w) / MWorld.T + 1))
		for c in range(x0, floori(x1) + 1):
			var r = JS.at(cols, c)
			if r >= MWorld.MH or Mundo.at(c, r) == MWorld.OOZE or r < 1:
				continue
			var x = c * MArtScenery.Q
			var y = r * MArtScenery.Q
			var pl = Mundo.at(c, r) == MWorld.PLAT
			g.globalAlpha = m * 0.34
			MArtPixel.R(g, x, y, MArtScenery.Q, 8 if pl else 9, MArtPalette.PAL.night)
			if not pl:
				g.globalAlpha = m * 0.2
				MArtPixel.R(g, x, y + 9, MArtScenery.Q, 9, MArtPalette.PAL.night)
				g.globalAlpha = m * 0.1
				MArtPixel.R(g, x, y + 18, MArtScenery.Q, 10, MArtPalette.PAL.night)
			g.globalAlpha = m * 0.5
			for i in 3:
				if (c * 13 + i * 7) % 5 < 2:
					MArtPixel.R(g, x + (c * 11 + i * 9) % 26, y, 5, 1, "#8d99b4")
		g.globalAlpha = 1
		if nivel:
			for q in charcos:
				var u = MWorld.clamp((m - JS.g(q, "s") * 0.45) * 2, 0, 1)
				if u <= 0:
					continue
				var w = JS.g(q, "w") * MArtPixel.A * (0.45 + u * 0.55)
				var x2 = (JS.g(q, "x") + JS.g(q, "w") / 2.0) * MArtPixel.A - w / 2.0
				var y2 = JS.g(q, "y") * MArtPixel.A
				if not inside.call(x2 + w / 2.0, y2, w):
					continue
				g.globalAlpha = 0.8
				MArtPixel.R(g, x2, y2, w, 4, "#232c3c")
				MArtPixel.R(g, x2 + 3, y2 + 4, w - 6, 2, "#1a2130")
				g.globalAlpha = 0.6
				MArtPixel.R(g, x2 + 2, y2, w - 4, 1, "#7d89a4")
				var d = destello
				if d > 0.1:
					g.globalAlpha = min(1, d)
					MArtPixel.R(g, x2 + 1, y2, w - 2, 2, "#dfe4ff")
				MArtPixel.R(g, x2 + w * (0.3 + sin(t * 0.9 + JS.g(q, "x")) * 0.12), y2 + 1, w * 0.2, 1, "#aab4c8")
				g.globalAlpha = 1
	if not nivel:
		return
	for s in sal:
		if s.get("t", NAN) > 0.34:
			continue
		var x3 = s.get("x", NAN) * MArtPixel.A
		var y3 = s.get("y", NAN) * MArtPixel.A
		if not inside.call(x3, y3, 12):
			continue
		if s.get("ch"):
			var r2 = 2 + s.get("t", NAN) * 34 * s.get("k", NAN)
			g.globalAlpha = 1 - s.get("t", NAN) / 0.34
			MArtPixel.R(g, x3 - r2, y3 + 1, max(1, r2 * 0.5), 1, "#aab4c8")
			MArtPixel.R(g, x3 + r2 * 0.5, y3 + 1, max(1, r2 * 0.5), 1, "#aab4c8")
			if s.get("t", NAN) < 0.09:
				MArtPixel.R(g, x3, y3 - 5 * s.get("k", NAN), 1, 4, "#cfd8e8")
			g.globalAlpha = 1
		elif s.get("t", NAN) < 0.13:
			var u2 = s.get("t", NAN) / 0.13
			var d2 = 1 + u2 * 4 * s.get("k", NAN)
			var a = (1 - u2) * 4 * s.get("k", NAN)
			MArtPixel.R(g, x3 - d2, y3 - a - 1, 1, 1, "#aab4c8")
			MArtPixel.R(g, x3 + d2, y3 - a - 1, 1, 1, "#aab4c8")
			if u2 < 0.5:
				MArtPixel.R(g, x3, y3 - 2, 1, 2, "#8d99b4")
	for q2 in rodadoras:
		var x4 = q2.get("x", NAN) * MArtPixel.A
		var y4 = q2.get("y", NAN) * MArtPixel.A
		var r3 = q2.get("r", NAN) * MArtPixel.A
		for i2 in 9:
			var a2 = q2.get("a", NAN) + i2 * 0.7
			var b = q2.get("a", NAN) * 0.99 + i2 * 1.9 + 1
			MArtPixel.L(g, x4 + cos(a2) * r3, y4 + sin(a2) * r3, x4 + cos(b) * r3 * 0.8, y4 + sin(b) * r3 * 0.8, 1, "#6b4a2a" if i2 % 3 else "#a47a45")
		MArtPixel.O(g, x4, y4, r3, "#46301f", q2.get("a"), q2.get("a", NAN) + 4.6, 1)

# Delante de todo, fina y sin tapar: la lluvia de cerca respeta los techos
static func aire(g = null, cam = null, w = null, h = null):
	if not fuera or not Juego.camp:
		return
	var k2 = k
	if nivel:
		if agua > 0.03:
			Clima.cortina(g, cam, w, h, 1, int(agua * 190 * k2), 1)
			if agua > 0.45:
				Clima.cortina(g, cam, w, h, 2, int((agua - 0.45) * 130 * k2), 1)
		if arena > 0.03:
			var n = int(arena * 80 * k2)
			var _t = sign(sentido)
			var d = _t if _t else 1
			for i in n:
				var z = 0.5 + fmod(i * 0.37, 1)
				var x = fmod(fmod(i * 83.1 + paso * 230 * z - cam.get("x", NAN) * z, w + 60) + w + 60, w + 60) - 30
				var y = fmod(fmod(i * 41.9 + sin(t * 2 + i) * 14 - cam.get("y", NAN) * z, h) + h, h)
				MArtPixel.R(g, x, y, 3 + z * 4 * min(2.6, abs(viento)), 1, "#c99a62" if i % 3 else "#e6c48c")
			g.globalAlpha = 0.13 * min(1, arena)
			for i2 in 4:
				var x2 = JS.mod(JS.mod(i2 * 331 + paso * 110 - cam.get("x", NAN), w + 400) + w + 400, w + 400) - 200
				g.drawImage(Luz.disc(200, "#c98a4c"), x2 - 200, h * (0.2 + i2 * 0.2) - 200)
			g.globalAlpha = 1
		if bruma > 0.05:
			g.globalAlpha = 0.15 * min(1, bruma)
			for i3 in 8:
				var z2 = 0.7 + i3 % 3 * 0.2
				var x3 = fmod(fmod(i3 * 217 + (paso * 34 + t * 5) * z2 - cam.get("x", NAN) * z2, w + 480) + w + 480, w + 480) - 240
				var y2 = h * (0.46 + fmod(i3 * 0.37, 1) * 0.48)
				g.drawImage(Luz.disc(240, "#a9adb8"), x3 - 240, y2 - 240)
			g.globalAlpha = 1
	if destello > 0.03:
		g.globalAlpha = min(0.34, destello * (0.14 if Composicion.on and Perfiles.now.get("luz") else 0.42))
		MArtPixel.R(g, 0, 0, w, h, "#dfe4ff")
		g.globalAlpha = 1

static func clear():
	for s in sal:
		s.t = 9
	Clima.ecos = []
	Clima.lejos = []
	Clima.destello = 0
	Clima.rodadoras = []
	Clima.golpe = null

