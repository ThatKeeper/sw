class_name Covers
extends RefCounted
## LOS FONDOS DE LA PORTADA. Diez, uno por tramo de la historia: el menú enseña el sitio al que has llegado, con su cielo,
## su música y lo que flota en el aire. Sale de la última partida guardada. x, y: casillas donde espera el pistolero.
# «Covers» en js/art/portadas.js

static var LIST
static var cur = null
static var bits = []
static var force = ""


static func _arranca():
	LIST = [
		{
			id = "horca", name = "La horca", music = "portada", air = "rayos",
			line = "Junio de 1871. Seis nombres en una mesa. Uno de ellos es el tuyo, y todavía no lo sabes.",
		 },
		{
			"id": "noche", "name": "La última noche", "room": "vereda", "pro": 1, "x": 24, "y": 15, "music": "menu_noche", "air": "luciernagas",
			"when": "prologo",
		},
		{"id": "tumbas", "name": "Seis tumbas", "room": "cementerio", "x": 44, "y": 15, "music": "cementerio", "air": "humo", "when": "m_prologo"},
		{"id": "mina", "name": "El Turno Seis", "room": "candil", "x": 40, "y": 15, "music": "menu_mina", "air": "ascuas", "when": "jefe_cuervo"},
		{"id": "vela", "name": "Santa Vela", "room": "camposanto", "x": 46, "y": 33, "music": "menu_vela", "air": "ceniza", "when": "jefe_horror"},
		{"id": "via", "name": "La vía que nadie usa", "room": "viaducto", "x": 47, "y": 11, "music": "linea", "air": "vapor", "when": "f_registro"},
		{
			"id": "despacho", "name": "Dirección General", "room": "vestibulo", "x": 48, "y": 15, "music": "menu_tinta", "air": "papeles", "when": "f_direccion",
		},
		{"id": "linde", "name": "La linde", "room": "mirador", "x": 34, "y": 15, "music": "menu_linde", "air": "sol", "when": "f_libros"},
		{"id": "agua", "name": "La compuerta", "room": "aliviadero", "x": 16, "y": 33, "music": "desague", "air": "gotas", "when": "f_vado"},
		{
			"id": "alba", "name": "Amanecer", "room": "ultima", "x": 66, "y": 15, "music": "alba", "air": "sol", "when": "fin_alba",
			"sky": ["#2a1a2c", "#4a2a3a", "#7a3f42", "#ab5f45", "#d58a52", "#eeb36a", "#f7d695", "#fff0c4"],
		},
		{"id": "vigilia", "name": "Vigilia", "room": "candil", "x": 58, "y": 15, "music": "candil", "air": "humo", "when": "fin_vigilia"},
	]


static func pick():
	if force:
		return JS.busca(LIST, func(c = null): return c.get("id") == force)
	var L = Portada.last()
	var F = L.get("S").get("flags") if L != null else L
	if not F != null:
		return JS.at(LIST, 0)
	if F.get("f_final") != null:
		return JS.busca(LIST, func(c = null): return c.get("id") == ("alba" if F.get("fin_alba") != null else "vigilia"))
	var best = JS.at(LIST, 1 if JS.t(F.get("prologo")) else 2)
	for c2 in LIST:
		if c2.get("when") and F.get(JS.k(c2.get("when"))) and not JS.prueba(JS.re("^fin_", ""), c2.get("when")) and not (c2.get("id") == "noche" and not JS.t(F.get("prologo"))):
			best = c2
	return best

# Prepara el mundo de la portada; la arena de siempre es un fondo más
static func pon():
	Covers.cur = Covers.pick()
	var c = cur
	Covers.bits = []
	Sonido.menu = c.get("music")
	if not c.get("room"):
		Decor.arena()
		Mundo.build()
		Pintor.skyFor(null)
		Juego.player = Jugador.new(33 * MWorld.T - 24, 22 * MWorld.T)
		return
	var r0 = MRooms.ROOMS.get(JS.k(c.get("room")))
	var r = JS.asigna({}, [r0, r0.get("pro"), { boss = null, amb = null, exits = null }]) if c.get("pro") else r0
	Salas.build(r, func(_x = null): return true)
	Mundo.objs = []
	Mundo.barrels = []
	Mundo.gas = []
	Mundo.hooks = []
	Mundo.flood = 0
	Decor.room(r)
	Pintor.skyFor(r.get("biome"))
	if c.get("sky") != null:
		Pintor.sky = [Scenery.sky(Vista.artC.width, Vista.artC.height, c.get("sky"), 0, true), Scenery.sky(Vista.artC.width, Vista.artC.height, c.get("sky"), 0, true)]
	Juego.player = Jugador.new(c.get("x", NAN) * MWorld.T, c.get("y", NAN) * MWorld.T)

static func resize():
	if Juego.mode == "title" and cur != null and cur.get("room"):
		var p = Juego.player
		Covers.pon()
		Juego.player.x = p.x

# Lo que flota: papeles, ceniza, ascuas, vapor, gotas, luciérnagas
static func air(g = null, w = null, h = null, t = null, dt = null):
	var k = cur.get("air") if cur != null else "rayos"
	var N = { papeles = 16, ceniza = 46, ascuas = 38, luciernagas = 22, gotas = 34, vapor = 14, humo = 16, sol = 18, rayos = 16 }.get(k)
	var B = MArtPalette.PAL.bone
	var E = MArtPalette.PAL.ember
	if k == "rayos" or k == "sol":
		g.globalCompositeOperation = "lighter"
		for i in 5:
			var x = w * (0.56 + i * 0.12) + sin(t * 0.13 + i) * 14
			g.globalAlpha = (0.075 if k == "sol" else 0.05) + sin(t * 0.4 + i * 2) * 0.02
			MArtPixel.P(g, E[3] if k == "sol" else E[2], [x, 0, x + 34, 0, x - 120, h, x - 210, h])
		g.globalCompositeOperation = "source-over"
		g.globalAlpha = 1
	for i2 in range(ceili(N)):
		var s = i2 * 173.3
		var v = i2 % 5
		g.globalAlpha = 1
		if k == "papeles":
			var y = fmod(t * (16 + v * 6) + s, h + 40) - 20
			var x2 = fmod(s * 1.9 + sin(t * 0.7 + i2) * 46, w + 40)
			var a = sin(t * 1.3 + i2) * 0.9
			var z = 5 + v
			MArtPixel.P(g, MArtPalette.PAL.ink, MArtPixel.spin([-z - 1, -z * 1.3 - 1, z + 1, -z * 1.3 - 1, z + 1, z * 1.3 + 1, -z - 1, z * 1.3 + 1], a, x2, y))
			MArtPixel.P(g, JS.at(B, 2 + i2 % 3), MArtPixel.spin([-z, -z * 1.3, z, -z * 1.3, z, z * 1.3, -z, z * 1.3], a, x2, y))
			for j in range(-1, 2):
				JS.v(MArtPixel.L, [g] + MArtPixel.spin([-z * 0.6, j * 4], a, x2, y) + MArtPixel.spin([z * 0.5, j * 4], a, x2, y) + [1, "#4d4a8c"])
		elif k == "ceniza":
			var y2 = fmod(t * (9 + v * 4) + s, h + 10)
			var x3 = fmod(s * 2.3 + sin(t * 0.5 + i2) * 26 - t * 5, w)
			MArtPixel.R(g, fmod(x3 + w, w), y2, 1 + int(i2 % 4 == 0), 1 + int(i2 % 4 == 0), "#cfd0be" if i2 % 3 else "#8b9191")
		elif k == "ascuas":
			var y3 = h - fmod(t * (14 + v * 7) + s, h + 20)
			var x4 = fmod(s * 2.1 + sin(t * 0.9 + i2) * 18, w)
			g.globalAlpha = MWorld.clamp(y3 / h + 0.15, 0, 1)
			MArtPixel.R(g, x4, y3, 2, 2, JS.at(E, 2 + i2 % 3))
		elif k == "luciernagas":
			var x5 = fmod(s * 2.7 + sin(t * 0.33 + i2) * 60, w)
			var y4 = h * 0.45 + fmod(s * 1.3, h * 0.5) + sin(t * 0.7 + i2 * 2) * 14
			var a2 = max(0, sin(t * 1.6 + i2 * 1.9))
			g.globalAlpha = a2 * 0.25
			MArtPixel.D(g, x5, y4, 5, "#d8e07a")
			g.globalAlpha = a2
			MArtPixel.R(g, x5, y4, 2, 2, "#f4f7b8")
		elif k == "gotas":
			var u = fmod(t * (0.5 + v * 0.13) + s, 1)
			var x6 = fmod(s * 3.1, w)
			MArtPixel.R(g, x6, u * u * h, 1, 6 + u * 8, "#b4e0dc")
			if u > 0.94:
				MArtPixel.R(g, x6 - 4, h - 12, 9, 1, "#b4e0dc")
		else:
			var W = (90 if k == "vapor" else 60) + i2 % 3 * 34
			var x7 = fmod(t * (9 + v * 5) + s, w + 260) - 130
			var y5 = h - 14 - i2 % 4 * (24 if k == "humo" else 15) + sin(t * 0.5 + i2) * 4
			g.globalAlpha = 0.13 if k == "vapor" else 0.1
			for j2 in 4:
				var _t = { vapor = "#b8c4b8", humo = "#6b5a4a", sol = "#ffd98a" }.get(k)
				MArtPixel.R(g, x7 - W * (0.5 - j2 * 0.09), y5 - j2 * 3, W * (1 - j2 * 0.18), 3, _t if _t else "#b08d5a")
	g.globalAlpha = 1

