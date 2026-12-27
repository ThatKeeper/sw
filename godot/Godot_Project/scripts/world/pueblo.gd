class_name Pueblo
extends RefCounted
## SEIS TUMBAS CRECE. El cementerio del principio se va llenando de vivos según a quién ayudes: cada favor grande trae a alguien o algo.
## Nadie avisa ni sale en ninguna lista de tareas; el censo del poste lleva la cuenta.
## [id, bandera, columna, fila, nombre, lo que cuenta el censo, pista mientras no está]
# «Pueblo» en js/campaign/pueblo.js

# [favores, nombre del sitio, cuántos viven, regalo la primera vez que se llega]
static var STAGES
static var got:
	get:
		return _get_got()
static var n:
	get:
		return _get_n()
static var stage:
	get:
		return _get_stage()


static func _arranca():
	STAGES = [
		[0, "Seis Tumbas", "seis muertos y uno que no"], [3, "Seis Tumbas, tres casas", "más vivos que tumbas", "plata:120"],
		[6, "Seis Tumbas, aldea", "gente que ya se saluda", "solera"], [10, "Seis Tumbas, pueblo", "los suficientes para discutir por el nombre", "petaca"],
	]


static func _get_got():
	return MCampaignPueblo.VECINDAD.filter(func(v = null): return Campana.one(JS.at(v, 1))) if Campana.S != null else []

static func _get_n():
	return got.size()

static func _get_stage():
	var k = [0]
	for i in STAGES.size():
		var s = STAGES[i]
		if n >= s[0]:
			k[0] = i
	return k[0]

static func has_(id = null):
	var v = JS.busca(MCampaignPueblo.VECINDAD, func(q = null): return JS.at(q, 0) == id)
	return Campana.one(JS.at(v, 1))

# Al entrar: nombre nuevo y, si ha crecido, alguien lo celebra
static func enter():
	var S = Campana.S
	var k = stage
	if not k or Trial.on != null:
		return
	var F = S.get("flags")
	for i in range(1, k + 1):
		var i_c = [i]
		if not F.get("censo" + JS.s(i_c[0])):
			F["censo" + JS.s(i_c[0])] = true
			var st = JS.at(STAGES, i_c[0])
			var _f = func():
				var g = Campana.give(JS.at(st, 3), "censo" + JS.s(i_c[0]))
				Interfaz.news("El censo ha cambiado", st[1], JS.at(g, 0))
				Sonido.play("mision")
				if i_c[0] == 3:
					F["panuelo:verde"] = true
				Campana.save()
			Juego.later(1.2, _f)

static func name(r = null):
	return JS.at(STAGES, stage)[1] if JS.g(r, "id") == "seis" and n else JS.g(r, "name")

# Fonda: un plato y un trago por descanso
static func eat():
	var F = Campana.S
	var p = Juego.player
	if F.get("comido") == Pueblo.day():
		return Dialogo.push("Ya has comido hoy. Deja algo para los que tienen hambre de verdad.")
	F.comido = Pueblo.day()
	p.heal(999)
	Campana.give("trago", "fonda")
	Dialogo.push("*Es un guiso marrón. No preguntas. Está tan bueno que tampoco preguntas después.")
	Logros.did("guiso")

static func day():
	return (JS.s(floori(float(JS.num(Campana.S.get("time"))) / (Cielo.HOUR * 24))) + "|") + JS.s(Campana.S.get("slept", 0))

# --- Dibujo: detrás de los personajes ---
static func draw(g = null, o = null, x = null, y = null, t = null):
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.steel
	var E = MArtPalette.PAL.ember
	var B = MArtPalette.PAL.bone
	var I = MArtPalette.PAL.ink
	var N = Cielo.dusk > 0.5
	var big = func(k = null, w = null, h = null, fn = null): return Things.put2(g, "pueblo_" + k, x, y, w, h, fn)
	match o.get("id"):
		"fonda":
			var _f = func(q = null):
				MArtPixel.R(q, -62, -70, 6, 70, I)
				MArtPixel.R(q, 56, -70, 6, 70, I)
				MArtPixel.R(q, -60, -70, 3, 70, W[3])
				MArtPixel.R(q, 58, -70, 3, 70, W[3])
				for i in 8:
					MArtPixel.P(q, B[3] if i % 2 else MArtPalette.PAL.crimson[2], [-66 + i * 17, -84, -49 + i * 17, -84, -49 + i * 17, -62 + i % 2 * 3, -66 + i * 17, -62 + i % 2 * 3])
				MArtPixel.R(q, -68, -88, 138, 5, I)
				MArtPixel.R(q, -52, -30, 74, 30, I)
				MArtPixel.R(q, -50, -28, 70, 26, W[2])
				for i2 in 5:
					MArtPixel.R(q, -50 + i2 * 14, -28, 1, 26, W[1])
				MArtPixel.R(q, -56, -33, 82, 6, I)
				MArtPixel.R(q, -54, -32, 78, 3, W[4])
				MArtPixel.P(q, I, [30, -8, 28, -26, 54, -26, 52, -8])
				MArtPixel.P(q, S[1], [32, -10, 31, -24, 51, -24, 50, -10])
				MArtPixel.R(q, 29, -28, 24, 3, S[3])
				MArtPixel.R(q, -40, -40, 8, 8, B[2])
				MArtPixel.R(q, -26, -38, 10, 5, S[3])
			big.call("fonda", 150, 96, _f)
			for i3 in 3:
				var u = fmod(t * 0.4 + i3 / 3.0, 1)
				g.globalAlpha = 0.4 * (1 - u)
				MArtPixel.D(g, x + 41 + sin(u * 6 + i3) * 4, y - 30 - u * 30, 3 + u * 5, B[2])
			g.globalAlpha = 1
			MArtPixel.R(g, x + 34, y - 7, 14, 4, JS.at(E, 1 + floori(t * 8) % 3))
			return
		"pozo":
			var _f2 = func(q2 = null):
				MArtPixel.P(q2, I, [-26, 0, -28, -26, 28, -26, 26, 0])
				for j in 3:
					for i4 in 5:
						MArtPixel.R(q2, -24 + i4 * 10 + j % 2 * 4, -24 + j * 8, 8, 6, S[2] if j % 2 else S[3])
				MArtPixel.R(q2, -26, -29, 52, 5, S[4])
				MArtPixel.R(q2, -22, -70, 5, 44, W[2])
				MArtPixel.R(q2, 17, -70, 5, 44, W[2])
				MArtPixel.P(q2, I, [-34, -66, 0, -88, 34, -66])
				MArtPixel.P(q2, W[3], [-29, -68, 0, -85, 29, -68])
				MArtPixel.L(q2, 0, -68, 0, -36, 1, MArtPalette.PAL.sand[4])
				MArtPixel.R(q2, -6, -40, 12, 11, W[4])
				MArtPixel.R(q2, -6, -38, 12, 2, S[3])
				MArtPixel.R(q2, -4, -41, 8, 2, "#6fb0c0")
			return big.call("pozo", 80, 90, _f2)
		"muro":
			var _f3 = func(q3 = null):
				MArtPixel.R(q3, -48, -74, 5, 74, I)
				MArtPixel.R(q3, 43, -74, 5, 74, I)
				MArtPixel.R(q3, -52, -74, 104, 52, I)
				MArtPixel.R(q3, -50, -72, 100, 48, W[2])
				for i5 in range(1, 4):
					MArtPixel.R(q3, -50, -72 + i5 * 12, 100, 1, W[1])
				var _l = [[-44, -68], [-20, -66], [6, -69], [30, -67], [-32, -46], [-6, -45], [18, -47]]
				for i6 in _l.size():
					var _d = _l[i6]
					var a = _d[0]
					var b = _d[1]
					MArtPixel.R(q3, a, b, 17, 19, JS.at(B, 3 + i6 % 2))
					MArtPixel.D(q3, a + 8, b + 6, 3, "#3a2a22" if i6 % 3 else MArtPalette.PAL.crimson[3])
					MArtPixel.R(q3, a + 3, b + 3, 11, 2, "#3a2a22")
					MArtPixel.L(q3, a + 8, b + 9, a + 8, b + 14, 2, "#3a2a22")
					MArtPixel.L(q3, a + 8, b + 14, a + 5, b + 17, 1, "#3a2a22")
					MArtPixel.L(q3, a + 8, b + 14, a + 11, b + 17, 1, "#3a2a22")
					MArtPixel.R(q3, a + 8, b, 2, 2, MArtPalette.PAL.crimson[4])
			return big.call("muro", 120, 90, _f3)
		"jaula":
			var _f4 = func(q4 = null):
				MArtPixel.L(q4, 0, -58, 0, -40, 2, S[2])
				MArtPixel.O(q4, 0, -28, 12, S[3], PI, MArtPixel.TAU_, 2)
				for i7 in range(-12, 13, 6):
					MArtPixel.R(q4, i7, -28, 1, 20, S[3])
				MArtPixel.R(q4, -13, -8, 27, 3, S[2])
			big.call("jaula", 40, 60, _f4)
			var hop = 3 if sin(t * 3.1) > 0.8 else 0
			MArtPixel.D(g, x, y - 13 - hop, 4, E[3])
			MArtPixel.D(g, x + 3, y - 17 - hop, 2.5, E[4])
			if sin(t * 3.1) > 0.93:
				MArtPixel.L(g, x + 8, y - 22, x + 11, y - 26, 1, B[4])
			return
		"reloj":
			var _f5 = func(q5 = null):
				MArtPixel.R(q5, -5, -30, 10, 30, I)
				MArtPixel.R(q5, -3, -30, 6, 30, W[3])
				MArtPixel.D(q5, 0, -52, 26, I)
				MArtPixel.D(q5, 0, -52, 23, W[3])
				MArtPixel.D(q5, 0, -52, 19, B[4])
				for i8 in 12:
					var a2 = i8 * MArtPixel.TAU_ / 12.0
					MArtPixel.R(q5, cos(a2) * 16 - 1, -52 + sin(a2) * 16 - 1, 2, 2, I)
			big.call("reloj", 70, 90, _f5)
			var h2 = Campana.S.get("hora") if JS.t(Campana.S.get("hora")) else 0
			var a3 = JS.num(h2) / 12.0 * MArtPixel.TAU_ - PI / 2.0
			var m = JS.mod(JS.num(h2), 1) * MArtPixel.TAU_ - PI / 2.0
			MArtPixel.L(g, x, y - 52, x + cos(a3) * 9, y - 52 + sin(a3) * 9, 3, I)
			MArtPixel.L(g, x, y - 52, x + cos(m) * 15, y - 52 + sin(m) * 15, 2, MArtPalette.PAL.crimson[2])
			return
		"escuela":
			var _f6 = func(q6 = null):
				MArtPixel.L(q6, -30, 0, -20, -66, 5, I)
				MArtPixel.L(q6, 30, 0, 20, -66, 5, I)
				MArtPixel.L(q6, -30, 0, -20, -66, 3, W[3])
				MArtPixel.L(q6, 30, 0, 20, -66, 3, W[3])
				MArtPixel.R(q6, -42, -66, 84, 46, I)
				MArtPixel.R(q6, -40, -64, 80, 42, W[4])
				MArtPixel.R(q6, -36, -60, 72, 34, "#1d2a26")
				var c = "#c9d0c0"
				for _d2 in [[-30, -54, 26], [-30, -47, 34], [-30, -40, 20], [8, -54, 20]]:
					var a4 = _d2[0]
					var b2 = _d2[1]
					var w2 = _d2[2]
					for i9 in range(0, w2, 5):
						MArtPixel.L(q6, a4 + i9, b2, a4 + i9 + 3, b2 + (3 if i9 % 2 else -2), 1, c)
				MArtPixel.D(q6, 20, -38, 5, c)
				MArtPixel.D(q6, 20, -38, 4, "#1d2a26")
				MArtPixel.L(q6, 20, -33, 20, -29, 1, c)
			return big.call("escuela", 110, 80, _f6)
		"lista":
			var _f7 = func(q7 = null):
				MArtPixel.P(q7, I, [-24, 0, -26, -84, 0, -94, 26, -84, 24, 0])
				MArtPixel.P(q7, W[2], [-21, 0, -23, -82, 0, -91, 23, -82, 21, 0])
				MArtPixel.R(q7, -21, -80, 42, 2, W[4])
				var r = MArtPixel.seeded(113)
				for j2 in 17:
					MArtPixel.R(q7, -18, -75 + j2 * 4, 6 + r.call() * 9, 1, B[3])
					MArtPixel.R(q7, 1, -75 + j2 * 4, 6 + r.call() * 10, 1, B[3])
				MArtPixel.D(q7, 0, -84, 2, MArtPalette.PAL.crimson[3])
			return big.call("lista", 90, 100, _f7)
		"caballo":
			var b3 = 2 if sin(t * 1.4) > 0.5 else 0
			var _f8 = func(q8 = null):
				var C = ["#1b1212", "#3a2820", "#54392b", "#704e39"]
				for _d3 in [[-24, 1], [-16, 2], [16, 1], [24, 2]]:
					var a5 = _d3[0]
					var k2 = _d3[1]
					MArtPixel.R(q8, a5 - 1, -32, 8, 32, I)
					MArtPixel.R(q8, a5, -32, 6, 30, JS.at(C, k2))
					MArtPixel.R(q8, a5, -3, 6, 3, I)
				MArtPixel.P(q8, I, [-34, -30, -36, -50, -24, -56, 22, -54, 32, -44, 30, -28])
				MArtPixel.P(q8, C[2], [-32, -31, -33, -49, -23, -53, 21, -52, 29, -43, 27, -30])
				MArtPixel.P(q8, C[3], [-28, -48, 18, -50, 24, -46, -28, -44])
				var h3 = b3 * 3
				MArtPixel.P(q8, I, [18, -46, 30, -72 + h3, 40, -78 + h3, 56, -62 + h3, 52, -54 + h3, 42, -58 + h3, 34, -38])
				MArtPixel.P(q8, C[2], [21, -46, 32, -70 + h3, 40, -75 + h3, 53, -62 + h3, 50, -57 + h3, 41, -61 + h3, 32, -40])
				MArtPixel.P(q8, I, [20, -52, 28, -74 + h3, 37, -80 + h3, 32, -66 + h3])
				MArtPixel.R(q8, 42, -69 + h3, 2, 2, B[4])
				MArtPixel.P(q8, I, [-34, -50, -46, -44, -48, -18, -42, -20, -38, -40])
				MArtPixel.P(q8, MArtPalette.PAL.crimson[1], [-10, -54, 10, -54, 13, -40, -13, -40])
				MArtPixel.P(q8, W[3], [-9, -58, 9, -60, 12, -52, -11, -52])
			big.call("caballo" + JS.s(b3), 120, 90, _f8)
			return
		"tejado":
			var _f9 = func(q9 = null):
				for a6 in [-14, 10]:
					MArtPixel.L(q9, a6, 0, a6 + 6, -110, 5, I)
					MArtPixel.L(q9, a6, 0, a6 + 6, -110, 3, W[4])
				for i10 in 9:
					MArtPixel.R(q9, -13 + i10 * 0.6, -12 - i10 * 11, 27, 3, W[3])
				MArtPixel.R(q9, 18, -9, 22, 9, I)
				MArtPixel.R(q9, 20, -7, 18, 6, W[2])
				MArtPixel.L(q9, 22, -9, 32, -14, 2, S[3])
			return big.call("tejado", 90, 120, _f9)
		"cohetes":
			var _f10 = func(q10 = null):
				MArtPixel.R(q10, -40, -50, 80, 50, I)
				MArtPixel.R(q10, -38, -48, 76, 48, W[1])
				for i11 in 7:
					MArtPixel.R(q10, -38 + i11 * 11, -48, 1, 48, W[0])
				MArtPixel.P(q10, I, [-48, -48, 0, -72, 48, -48])
				MArtPixel.P(q10, W[3], [-43, -50, 0, -69, 43, -50])
				MArtPixel.R(q10, -12, -34, 24, 34, I)
				for _d4 in [[0, -32], [1, -24], [2, 20], [3, 28]]:
					var i12 = _d4[0]
					var a7 = _d4[1]
					MArtPixel.R(q10, a7, -28, 6, 22, MArtPalette.PAL.crimson[2] if i12 % 2 else E[1])
					MArtPixel.P(q10, B[3], [a7 - 1, -28, a7 + 3, -35, a7 + 7, -28])
					MArtPixel.L(q10, a7 + 3, -6, a7 + 3, 0, 1, W[4])
			big.call("cohetes", 110, 80, _f10)
			if N:
				for i13 in 3:
					var u2 = fmod(t * 0.22 + i13 / 3.0, 1)
					var k3 = floori(t * 0.22 + i13 / 3.0) + i13 * 7
					var X = x + sin(k3 * 12.9) * 110
					var Y = y - 210 - abs(sin(k3 * 7.3)) * 60
					var C2 = JS.at([MArtPalette.PAL.crimson[4], E[4], MArtPalette.PAL.violet[4], "#9fd0a0"], k3 % 4)
					if u2 < 0.35:
						var v = u2 / 0.35
						MArtPixel.L(g, x + (X - x) * v, y - 60 + (Y - y + 60) * v, x + (X - x) * v, y - 52 + (Y - y + 60) * v, 1, E[4])
					else:
						var v2 = (u2 - 0.35) / 0.65
						g.globalAlpha = 1 - v2
						for j3 in 14:
							var a8 = j3 * MArtPixel.TAU_ / 14.0
							MArtPixel.R(g, X + cos(a8) * v2 * 44, Y + sin(a8) * v2 * 44 + v2 * v2 * 20, 2, 2, C2)
						g.globalAlpha = 1
			return
		"anden":
			var _f11 = func(q11 = null):
				MArtPixel.R(q11, -44, -16, 60, 4, I)
				MArtPixel.R(q11, -43, -15, 58, 3, W[4])
				MArtPixel.R(q11, -40, -12, 4, 12, W[2])
				MArtPixel.R(q11, 8, -12, 4, 12, W[2])
				MArtPixel.R(q11, -44, -30, 60, 9, I)
				MArtPixel.R(q11, -43, -29, 58, 6, W[3])
				MArtPixel.R(q11, 34, -92, 4, 92, I)
				MArtPixel.R(q11, 35, -92, 2, 92, S[3])
				MArtPixel.R(q11, 22, -84, 30, 17, I)
				MArtPixel.R(q11, 24, -82, 26, 13, B[3])
				var n2 = "#3a2a22"
				for _d5 in [
					[27, -79, 1, 7], [31, -79, 4, 1], [34, -79, 1, 3], [31, -76, 4, 1], [31, -76, 1, 4], [31, -73, 4, 1], [37, -78, 1, 1], [37, -74, 1, 1],
					[40, -79, 1, 7], [43, -79, 1, 7], [43, -76, 4, 1], [46, -76, 1, 4], [40, -79, 3, 1], [40, -73, 3, 1],
				]:
					var a9 = _d5[0]
					var b4 = _d5[1]
					var w3 = _d5[2]
					var h4 = _d5[3]
					MArtPixel.R(q11, a9, b4, w3, h4, n2)
			big.call("anden", 120, 110, _f11)
			if N:
				Luz.halo(g, x + 36, y - 95, 64, E[2], 0.5)
			MArtPixel.D(g, x + 36, y - 95, 4, E[4] if N else S[2])
			return
		"farolillos":
			var x0 = x - 210
			var x1 = x + 210
			for i14 in 9:
				var u3 = i14 / 8.0
				var X2 = x0 + (x1 - x0) * u3
				var Y2 = y - 118 + sin(u3 * PI) * 34 + sin(t * 1.3 + i14) * 1.5
				if i14 < 8:
					var v3 = (i14 + 1) / 8.0
					MArtPixel.L(g, X2, Y2, x0 + (x1 - x0) * v3, y - 118 + sin(v3 * PI) * 34 + sin(t * 1.3 + i14 + 1) * 1.5, 1, I)
				var C3 = JS.at([MArtPalette.PAL.crimson[3], E[3], "#8a9a4a"], i14 % 3)
				if N:
					Luz.halo(g, X2, Y2 + 9, 32, E[2], 0.55)
				MArtPixel.D(g, X2, Y2 + 9, 6, I)
				MArtPixel.D(g, X2, Y2 + 9, 5, C3 if N else MArtPalette.PAL.crimson[1])
				MArtPixel.R(g, X2 - 2, Y2 + 7, 4, 4, E[4] if N else C3)
			return

static func census():
	if not Campana.S != null:
		return []
	var st = JS.at(STAGES, stage)
	return [{ who = "sign" }, "*" + st[1].to_upper() + ". Viven aquí: " + st[2] + "."] + (got.map(func(v = null): return "*" + JS.s(JS.at(v, 4)) + ". " + JS.s(JS.at(v, 5))) if n else ["*Debajo no hay nada escrito. Hay sitio."]) + (["*Al pie, a lápiz: «Quedan " + JS.s(MCampaignPueblo.VECINDAD.size() - n) + " huecos». Y una nota: «" + JS.s(JS.at(MWorld.pick(MCampaignPueblo.VECINDAD.filter(func(v = null): return not Campana.one(JS.at(v, 1)))), 6)) + "»"] if n < MCampaignPueblo.VECINDAD.size() else ["*Al pie, a lápiz: «Completo. Las tumbas también»."])

