class_name Cielo
extends RefCounted
## EL CIELO. La hora corre sola (un día entero son 28 minutos de juego) y cada zona tiene su tiempo. A oscuras te ven peor y se levanta
## quien de día no puede; la lluvia borra los pasos y saca huellas del barro; la polvareda ciega a todos por igual. Bajo techo no cambia nada.
# «Cielo» en js/campaign/cielo.js

# segundos de juego por hora
static var HOUR = 70
static var FLAGS
# Qué puede caer en cada ambiente: [tiempo, peso]
static var CLIMA
static var WORD
static var drops = []
static var flash = 0
static var wait = 8
static var told
static var hiss
static var hissW
static var hissK
static var stars
static var S:
	get:
		return _get_S()
static var out:
	get:
		return _get_out()
static var quiet:
	get:
		return _get_quiet()
static var hour:
	get:
		return _get_hour()
static var phase:
	get:
		return _get_phase()
static var weather:
	get:
		return _get_weather()
static var dusk:
	get:
		return _get_dusk()
static var sense:
	get:
		return _get_sense()
static var aim:
	get:
		return _get_aim()
static var wet:
	get:
		return _get_wet()


static func _arranca():
	FLAGS = { noche = 1, dia = 1, alba = 1, tarde = 1, lluvia = 1, polvareda = 1, niebla = 1, tormenta = 1, raso = 1 }
	CLIMA = {
		polvo = [["raso", 5], ["polvareda", 3], ["lluvia", 2]], pueblo = [["raso", 5], ["polvareda", 2], ["lluvia", 3]],
		consagrada = [["raso", 3], ["niebla", 3], ["lluvia", 3], ["tormenta", 1]], huerto = [["raso", 3], ["lluvia", 4], ["niebla", 2]],
		ruina = [["raso", 3], ["niebla", 3], ["lluvia", 2]], noche = [["raso", 1]], linde = [["raso", 4], ["polvareda", 4], ["tormenta", 2]],
	 }
	WORD = {
		noche = "de noche", dia = "de día", alba = "amaneciendo", tarde = "atardeciendo", lluvia = "llueve", polvareda = "polvareda", niebla = "niebla",
		tormenta = "tormenta seca", raso = "",
	 }


# --- Estado ---
static func _get_S():
	return Campana.S

static func _get_out():
	var r = Campana.room
	return not not (Juego.camp and r != null and not r.get("inside") and Salas.sky(r))

static func _get_quiet():
	return not Juego.camp or not Campana.S != null or not not Trial.on != null or not not JS.t(Campana.S.get("flags").get("prologo"))

static func _get_hour():
	return 12 if quiet else 1 if Otra.has_("luto") else S.get("hora", 9)

static func _get_phase():
	var h = hour
	return "noche" if JS.lt(h, 5.5) or JS.ge(h, 20.5) else "alba" if JS.lt(h, 8) else "dia" if JS.lt(h, 17.5) else "tarde"

static func _get_weather():
	if quiet or not out:
		return "raso"
	var L = CLIMA.get(Campana.room.get("biome")) if CLIMA.get(Campana.room.get("biome")) != null else [["raso", 1]]
	var all = JS.reduce(L, func(a = null, q = null): return a + q[1], 0)
	var k = (S.get("cielo").get("r") if S.get("cielo") != null else 0) * all
	for q in L:
		k -= q[1]
		if k < 0:
			return q[0]
	return JS.at(L, 0)[0]

# Cuánto de noche es, de 0 a 1, para teñir
static func _get_dusk():
	var h = hour
	return 1 if JS.lt(h, 5) or JS.ge(h, 21) else 1 - (JS.num(h) - 5) / 3.0 if JS.lt(h, 8) else 0 if JS.lt(h, 17.5) else (JS.num(h) - 17.5) / 3.5

# --- Lo que cambia en la pelea ---
static func _get_sense():
	if not out or quiet:
		return 1
	var _t = { lluvia = 0.78, polvareda = 0.55, niebla = 0.6, tormenta = 0.85 }.get(weather)
	return { noche = 0.72, alba = 0.9, tarde = 0.9, dia = 1 }.get(phase, NAN) * (_t if _t else 1)

# cuánto yerran ellos
static func _get_aim():
	return { polvareda = 0.13, niebla = 0.06, lluvia = 0.03 }.get(weather, 0) if out and not quiet else 0

static func _get_wet():
	return out and not quiet and weather == "lluvia"

static func is_(f = null):
	return JS.eq(f, phase) or JS.eq(f, weather)

static func tick(dt = null):
	# reloj de la partida
	var S2 = S
	if quiet or S2.get("hora") == null:
		if S2 != null and not Trial.on != null and S2.get("hora") == null:
			S2.hora = 9
			S2.cielo = { r = 0, t = 200, n = 0 }
		return
	var was = phase
	S2.hora = JS.mod(JS.num(JS.mas(S2.get("hora"), dt / HOUR)), 24)
	var _t = S2.get("cielo")
	if not _t != null:
		S2.cielo = { r = 0, t = 200, n = 0 }
		_t = S2.get("cielo")
	var c = _t
	c.t = c.get("t") - dt
	if c.get("t", NAN) <= 0:
		Cielo.roll()
	if out and was != phase and Juego.mode == "play" and not Juego.fighting and not Otra.has_("luto"):
		Interfaz.say({ noche = "Ha caído la noche", alba = "Empieza a clarear", dia = "Ya es de día", tarde = "El sol se va" }.get(phase))

static func roll():
	var c = S.get("cielo")
	c.r = JS.azar()
	c.n = c.get("n", 0) + 1
	c.t = MWorld.rnd(210, 420)

# «de noche, llueve», para el rótulo del sitio y la pausa
static func text():
	if quiet or not out:
		return ""
	var w = WORD.get(weather)
	return JS.s(WORD.get(phase)) + (", " + JS.s(w) if w else "")

static func pace(e = null):
	if not out or quiet:
		return 1
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	if K.get("boss"):
		return 1
	return 0.93 if weather == "lluvia" and not K.get("fly") and not K.get("ghost") else 1.08 if phase == "noche" and K.get("undead") else 1

# Quién sale con este tiempo. Los de siempre conservan su número de orden para seguir muertos; los de más van al final
static func foes(r = null, list = null):
	if quiet or r.get("inside") or r.get("town") or r.get("arena") or not Salas.sky(r) or list.size() < 2:
		return list
	var n = phase == "noche"
	var w = weather
	var _f_L = func(f = null):
		if JS.at(f, 3):
			return f
		if n and JS.at(f, 0) == "bandit":
			return ["sereno"] + f.slice(1)
		if w == "lluvia" and JS.at(f, 0) == "coyote":
			return ["digger"] + f.slice(1)
		return f
	var L = list.map(_f_L)
	var at = func(i = null): return JS.at(list, (i * 7 + r.get("id").length()) % list.size())
	var ground = func(f2 = null): return f2 != null and not MEnemies.KINDS.get(JS.at(f2, 0)).get("fly") and not MEnemies.KINDS.get(JS.at(f2, 0)).get("ghost")
	var _f_put = func(k = null, i2 = null, dx = null):
		var f2 = at.call(i2)
		if ground.call(f2):
			L.append([k, JS.num(JS.at(f2, 1)) + dx, JS.at(f2, 2)])
	var put = _f_put
	if n:
		put.call("raider", 0, 2)
		put.call("wraith", 1, -2)
	if w == "polvareda":
		put.call("coyote", 1, 1)
		put.call("coyote", 2, -2)
	if w == "niebla":
		put.call("damned", 2, 2)
	if w == "tormenta":
		put.call("wraith", 0, 0)
	return L

# Rayos: avisan en el suelo y no distinguen a nadie
static func storm(dt = null):
	Cielo.flash = max(0, flash - dt * 2.4)
	if not out or weather != "tormenta" or Juego.fighting and Campana.boss != null:
		return
	Cielo.wait -= dt
	if wait > 0:
		return
	Cielo.wait = MWorld.rnd(4, 9)
	var p = Juego.player
	var x = MWorld.clamp(p.x + MWorld.rnd(-190, 190), 40, MWorld.WORLD_W - 40)
	var g = Mundo.ray(x, 4, 0, 1, MWorld.WORLD_H)
	if g.get("tile") == null:
		return
	Juego.pillar(x, g.get("y"), 0.9)
	var _f = func():
		Cielo.flash = 1
		Clima.cae(x, g.get("y"))
		Sonido.play("rayo")
		Sonido.play("boom")
		Juego.shake(5)
		for e in Juego.enemies:
			if not e.dead and abs(e.x - x) < 18 and abs(e.y - g.get("y", NAN)) < 60:
				e.damage(45, { dir = 1, blast = true })
	Juego.later(0.9, _f)

# --- Esperar junto a la vela ---
static func until(h = null):
	var S2 = S
	var _t = JS.mod(JS.mod(JS.num(h) - JS.num(S2.get("hora")), 24) + 24, 24)
	var d = _t if _t else 24
	S2.hora = h
	S2.get("cielo").t = S2.get("cielo").get("t") - d * HOUR
	if S2.get("cielo").get("t", NAN) <= 0:
		Cielo.roll()
	S2.slept = S2.get("slept", 0) + 1
	Logros.did("espera")

static func view():
	var S2 = S
	var got = MCampaignCielo.SENALES.keys().filter(func(k = null): return Campana.one(k))
	var here = Campana.room.get("inside") if Campana.room.get("inside") else not Salas.sky(Campana.room)
	var _f_go = func(h = null, txt = null):
		var _f = func(_x = null):
			Cielo.until(h)
			Sonido.play("uiFuego")
			Campana.save()
			Interfaz.say(txt)
			Menus.render(true)
		return _f
	var go = _f_go
	var luto = Otra.has_("luto")
	var h = floori(JS.num(S2.get("hora")))
	var box = MArtPixel.mkCanvas(240, 74, true)
	var g = box[1]
	Cielo.dial(g, 240, 74, S2.get("hora"))
	var _f = func(_p = null):
		var k = JS.at(_p, 0)
		var t = JS.at(_p, 1)
		var i = JS.at(_p, 2)
		var s = JS.at(_p, 3)
		return Kit.btn("side", t, go.call(k, s), { icon = i, off = "Has hecho voto de luto: siempre es de noche" if luto else "", snd = "" })
	var _f_snd = func(_x = null):
		var w = weather
		for i2 in 24:
			Cielo.roll()
			if weather != w or here:
				break
		S2.hora = JS.mod(JS.num(JS.mas(S2.get("hora"), 1)), 24)
		Logros.did("espera")
		Campana.save()
		Menus.render(true)
	var _f_snd2 = func(_p2 = null):
		var k2 = JS.at(_p2, 0)
		var q = JS.at(_p2, 1)
		return MUiKit.el("li", "on" if got.has(k2) else "", Iconos.el("lupa" if got.has(k2) else "candado", "bronce" if got.has(k2) else "gris"), q.get("name") + ". " + MRooms.ROOMS.get(q.get("room")).get("name") + "." if got.has(k2) else q.get("hint"))
	return [MUiKit.el("div", "wait", Kit.frame(box[0], "land"), MUiKit.el("p", "lead", "Son las " + JS.s("una" if h == 1 else (h if h else "doce")) + (" " if h else " ") + ("de la madrugada" if h < 6 else "de la mañana" if h < 13 else "de la tarde" if h < 21 else "de la noche") + ", más o menos. " + ("Aquí abajo da igual." if here else ("Fuera: " + JS.s(WORD.get(weather))) + "." if WORD.get(weather) else "Cielo raso.")), JS.v(MUiKit.el, ["div", "waits"] + [
		[6.2, "Hasta que amanezca", "vela", "Has dormido algo. Poco"], [12, "Hasta mediodía", "estrella", "El sol está en lo alto"],
		[18.5, "Hasta la tarde", "soga", "Las sombras se alargan"], [22, "Hasta que anochezca", "ojo", "Ya no se ve el camino"],
	].map(_f) + [Kit.btn("side", "Hasta que cambie el tiempo", _f_snd, { icon = "gas", snd = "uiFuego" })]), MUiKit.el("h4", "", "Señales del cielo: " + JS.s(got.size()) + " de " + JS.s(MCampaignCielo.SENALES.keys().size())), JS.v(MUiKit.el, ["ul", "signs"] + JS.entradas(MCampaignCielo.SENALES).map(_f_snd2)))]

static func dial(g = null, w = null, h = null, hour2 = null):
	# el arco del día, dibujado a mano
	var C = ["#191629", "#2c2140", "#5a3346", "#a85a3c", "#d99a52", "#c9b58a", "#c9b58a", "#c9b58a", "#d99a52", "#a85a3c", "#4a2a40", "#191629"]
	for i in 12:
		MArtPixel.R(g, i * w / 12.0, 0, w / 12.0 + 1, h, JS.at(C, i))
	MArtPixel.R(g, 0, h - 14, w, 14, MArtPalette.PAL.ink)
	for x in range(0, w, 3):
		MArtPixel.R(g, x, h - 14 - abs(sin(x * 0.07) * 5 + sin(x * 0.019) * 7), 3, 14, MArtPalette.PAL.ink)
	var a = JS.num(hour2) / 24.0
	var x2 = a * w
	var day = JS.gt(hour2, 6) and JS.lt(hour2, 19)
	var y = h - 22 - sin(MWorld.clamp((JS.num(hour2) - 5) / 15.0, 0, 1) * PI) * 36 - (0 if day else 16)
	MArtPixel.D(g, x2, y, 8, MArtPalette.PAL.ink)
	MArtPixel.D(g, x2, y, 6, MArtPalette.PAL.ember[4] if day else MArtPalette.PAL.bone[4])
	if not day:
		MArtPixel.D(g, x2 + 3, y - 1, 5, JS.at(C, MWorld.clamp(int(a * 12), 0, 11)))
	for i2 in 24:
		MArtPixel.R(g, i2 * w / 24.0, h - 3, 1, 1 if i2 % 6 else 3, MArtPalette.PAL.bone[2])

# Lo que dice la gente del tiempo: solo cuando no tienen nada mejor que contar, y una vez por cambio
static func line(id = null):
	var Q = MCampaignCielo.TIEMPO.get(JS.k(id))
	if not Q != null or quiet or not Campana.room != null:
		return null
	var n = MDataGente.NPC.get(JS.k(id))
	var i = JS.busca_i(n.get("say"), func(s = null): return Campana.has_(JS.at(s, 0)))
	if i < 0 or Campana.S.get("heard").get(JS.k(id)) != i:
		return null
	var out2 = Campana.room.get("inside") if Campana.room.get("inside") else not out
	var k = weather if not out2 and Q.get(weather) != null else phase if Q.get(phase) != null else null
	if not k:
		return null
	var key = (JS.s(JS.mas(k, S.get("cielo").get("n") if S.get("cielo") != null else 0)) + "|") + JS.s(JS.ent(JS.num(S.get("hora")) / 6.0))
	var _t = told
	if not _t != null:
		Cielo.told = {}
		_t = told
	var T = _t
	if T.get(JS.k(id)) == key:
		return null
	return [{ do = func(): T[JS.k(id)] = key }] + JS.lista(Q.get(JS.k(k)))

# --- Dibujo ---
static func rain(on = null, k = 1):
	if k == null:
		k = 1
	# un hilo de ruido filtrado que sube y baja
	var c = Sonido.ctx
	if not c:
		return
	if not hiss != null:
		if not on:
			return
		var b = JS.metodo(c, "createBuffer", [1, JS.g(c, "sampleRate") * 2, JS.g(c, "sampleRate")])
		var d = JS.metodo(b, "getChannelData", [0])
		for i in range(ceili(JS.len(d))):
			JS.put(d, i, JS.azar() * 2 - 1)
		var s = JS.metodo(c, "createBufferSource", [])
		var f = JS.metodo(c, "createBiquadFilter", [])
		var g = JS.metodo(c, "createGain", [])
		JS.put(s, "buffer", b)
		JS.put(s, "loop", true)
		JS.put(f, "type", "bandpass")
		JS.put(JS.g(f, "frequency"), "value", 1800)
		JS.put(JS.g(f, "Q"), "value", 0.4)
		JS.put(JS.g(g, "gain"), "value", 0)
		JS.metodo(JS.metodo(JS.metodo(s, "connect", [f]), "connect", [g]), "connect", [Sonido.out])
		JS.metodo(s, "start", [])
		Cielo.hiss = { f = f, g = g }
	var w = hissW
	if w == on and abs((hissK if hissK else 1) - k) < 0.12:
		return
	Cielo.hissW = on
	Cielo.hissK = k
	var _t = { lluvia = [1900, 0.05], polvareda = [520, 0.06], tormenta = [380, 0.05], niebla = [240, 0.02] }.get(on)
	var _d = _t if _t != null else [600, 0]
	var fr = JS.at(_d, 0)
	var v = JS.at(_d, 1)
	JS.metodo(JS.g(hiss.get("f"), "frequency"), "setTargetAtTime", [fr, JS.g(c, "currentTime"), 0.4])
	JS.metodo(JS.g(hiss.get("g"), "gain"), "setTargetAtTime", [v * k, JS.g(c, "currentTime"), 0.7])

static func tone(g = null, w = null, h = null, col = null, a = null):
	if a <= 0:
		return
	g.globalCompositeOperation = "multiply"
	g.globalAlpha = min(1, a)
	MArtPixel.R(g, 0, 0, w, h, col)
	g.globalAlpha = 1
	g.globalCompositeOperation = "source-over"

static func sky(g = null, w = null, h = null, t = null):
	# detrás de las montañas: oscurece el cielo y saca luna y estrellas
	if not out or quiet:
		return
	var k = dusk
	var C = Clima
	var claro = 1 - min(1, C.nube + C.bruma)
	if phase == "alba" or phase == "tarde":
		Cielo.tone(g, w, h, "#e8906a", 0.45 * sin(k * PI))
	Cielo.tone(g, w, h, "#2a2f5c", k * 0.88)
	Cielo.tone(g, w, h, "#5d6478", max(0, C.nube - C.arena * 0.5) * 0.74)
	Cielo.tone(g, w, h, "#c98a4c", C.arena * 0.62)
	if k > 0.6 and claro > 0.3:
		if not stars != null:
			var r = MArtPixel.seeded(31)
			Cielo.stars = JS.hazte(90, func(): return [r.call(), r.call() * 0.55, r.call()])
		g.globalAlpha = (k - 0.6) * 2.2 * claro
		for _d in stars:
			var x = _d[0]
			var y = _d[1]
			var z = _d[2]
			if JS.gt(z, 0.25) or sin(t * 2 + z * 40) > 0:
				MArtPixel.R(g, x * w, int(y * h), 2 if JS.gt(z, 0.8) else 1, 2 if JS.gt(z, 0.8) else 1, "#dfcd9f" if JS.gt(z, 0.6) else "#8a8fb0")
		var a = JS.mod(JS.num(JS.mas(hour, 6)), 24) / 12.0
		var mx = w * (0.08 + a * 0.9)
		var my = h * (0.32 - sin(MWorld.clamp(a, 0, 1) * PI) * 0.18)
		MArtPixel.D(g, mx, my, 15, "#4a4d70")
		MArtPixel.D(g, mx, my, 13, "#e9ddb8")
		MArtPixel.D(g, mx - 4, my - 3, 3, "#cbbb90")
		MArtPixel.D(g, mx + 5, my + 4, 2, "#cbbb90")
		g.globalAlpha = 1

static func veil(g = null, w = null, h = null):
	# sobre el decorado, bajo los personajes: así se les sigue leyendo
	if not out or quiet:
		return
	var k = dusk
	var C = Clima
	Cielo.tone(g, w, h, "#3b4272", k * 0.62)
	Cielo.tone(g, w, h, "#76809a", max(0, C.nube - C.arena) * 0.55)
	Cielo.tone(g, w, h, "#d49a5c", C.arena * 0.46)

static func air(g = null, cam = null, w = null, h = null):
	Cielo.rain("raso" if Juego.mode == "title" else Clima.sonido, Clima.fuerza)
	# delante de todo
	if Juego.camp:
		Clima.aire(g, cam, w, h)

