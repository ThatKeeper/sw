class_name Guinos
extends RefCounted
## GUIÑOS. Cosas que se han caído de otros juegos y han rodado hasta el valle. Son un gracias a quien los hizo: aquí solo se quedan un rato.
## [id, sala, columna, fila, dibujo, cómo se llama aquí, de dónde viene (se dice en las muescas), texto, efecto]
# «Guinos» en js/campaign/guinos.js

static var garlic = 0
static var left = 0
static var gt
static var got:
	get:
		return _get_got()


static func _arranca():
	pass


static func _get_got():
	return MCampaignGuinos.GUINOS.filter(func(q = null): return Campana.S.get("flags").get("guino:" + JS.s(JS.at(q, 0))) if Campana.S != null else Campana.S)

static func tick(dt = null):
	var p = Juego.player
	var r = Campana.room
	if not r != null or p.dead:
		return
	if garlic > 0:
		Guinos.garlic -= dt
		Guinos.gt = (gt if gt else 0) - dt
		if gt <= 0:
			Guinos.gt = 0.45
			for e in Juego.enemies:
				if not e.dead and not e.asleep and JS.hypot(e.x - p.x, e.y - p.y) < 62:
					var _t = sign(e.x - p.x)
					e.damage(5, { dir = _t if _t else 1, melee = true, x = e.x, y = e.y - 14 })
		if garlic <= 0:
			Interfaz.say("Los ajos se han secado")
	if r.get("id") == "acantilado":
		var o = JS.busca(Mundo.objs, func(o2 = null): return o2.get("id") == "z_fresa")
		if o != null and not o.get("gone") and not o.get("off") and not Campana.S.get("flags").get("guino:fresa") and p.dashT > 0 and JS.hypot(o.get("x", NAN) - p.x, o.get("y", NAN) - p.y) < 230:
			o.gone = 1
			o.t0 = Juego.time
			Interfaz.say("La fresa se ha asustado. No le gustan las prisas")
			Sonido.play("jump2")
			Logros.did("fresahuye")

static func draw(g = null, art = null, x = null, y = null, t = null, o = null):
	x = [x]
	y = [y]
	var I = MArtPalette.PAL.ink
	var B = MArtPalette.PAL.bone
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	var E = MArtPalette.PAL.ember
	var C = MArtPalette.PAL.crimson
	var put = func(fn = null): return Things.put(g, art, x[0], y[0], fn)
	match art:
		"g_mascara":
			var _f = func(q = null):
				MArtPixel.P(q, I, [-11, 0, -13, -12, -11, -19, -13, -31, -5, -21, 5, -21, 13, -31, 11, -19, 13, -12, 11, 0, 0, 3])
				MArtPixel.P(q, B[4], [-9, -1, -11, -12, -9, -18, -11, -27, -4, -19, 4, -19, 11, -27, 9, -18, 11, -12, 9, -1, 0, 1])
				MArtPixel.D(q, -4, -9, 3.4, I)
				MArtPixel.D(q, 5, -9, 3.4, I)
				MArtPixel.R(q, -36, -14, 18, 3, S[3])
				MArtPixel.R(q, -36, -22, 18, 2, S[2])
				MArtPixel.R(q, -35, -12, 2, 12, S[2])
				MArtPixel.R(q, -21, -12, 2, 12, S[2])
			return put.call(_f)
		"g_fresa":
			if o.get("gone"):
				var u = Juego.time - o.get("t0", NAN)
				if u > 3:
					return
				y[0] -= u * u * 90
				x[0] += sin(u * 9) * 8
			var a = y[0] - 26 + sin(t * 3) * 4
			var f = sin(t * (30 if o.get("gone") else 9)) * 7
			for s in [-1, 1]:
				MArtPixel.P(g, I, [x[0] + s * 6, a - 2, x[0] + s * 22, a - 9 - f, x[0] + s * 18, a + 3, x[0] + s * 7, a + 5])
				MArtPixel.P(g, B[4], [x[0] + s * 7, a - 1, x[0] + s * 19, a - 7 - f, x[0] + s * 16, a + 1, x[0] + s * 8, a + 3])
			MArtPixel.P(g, I, [x[0] - 9, a - 7, x[0] + 9, a - 7, x[0] + 8, a + 3, x[0], a + 13, x[0] - 8, a + 3])
			MArtPixel.P(g, C[3], [x[0] - 7, a - 5, x[0] + 7, a - 5, x[0] + 6, a + 2, x[0], a + 10, x[0] - 6, a + 2])
			for _d in [[-3, -1], [3, 0], [0, 4]]:
				var b = _d[0]
				var c = _d[1]
				MArtPixel.R(g, x[0] + b, a + c, 1, 2, E[4])
			MArtPixel.P(g, "#5b8a34", [x[0] - 8, a - 6, x[0] - 3, a - 11, x[0], a - 7, x[0] + 3, a - 11, x[0] + 8, a - 6])
			return
		"g_cuello":
			var _f2 = func(q2 = null):
				MArtPixel.P(q2, I, [-30, 0, -28, -9, -10, -13, 14, -11, 28, -4, 28, 0])
				MArtPixel.P(q2, "#5a4a34", [-22, -2, -20, -8, -6, -10, 12, -8, 14, -2])
				MArtPixel.L(q2, 12, -4, 26, -3, 4, "#3d3428")
				MArtPixel.R(q2, -14, -9, 3, 6, C[2])
			put.call(_f2)
			var f2 = sin(t * 11) * 2
			MArtPixel.P(g, "#2e7a3a", [x[0] - 32, y[0] - 2, x[0] - 27 + f2, y[0] - 15, x[0] - 21, y[0] - 3])
			MArtPixel.P(g, "#9be88a", [x[0] - 30, y[0] - 2, x[0] - 27 + f2 * 0.6, y[0] - 10, x[0] - 24, y[0] - 3])
			return
		"g_estrella":
			var k = 0.8 + sin(t * 4) * 0.2
			MArtPixel.star(g, E[3], x[0], y[0] - 18, 4 * k, 12 * k, 4, 0)
			MArtPixel.star(g, "#fff6d0", x[0], y[0] - 18, 2 * k, 7 * k, 4, 0)
			return
		"g_pala":
			var _f3 = func(q3 = null):
				MArtPixel.P(q3, I, [-16, 0, -9, -8, 8, -9, 16, 0])
				MArtPixel.P(q3, MArtPalette.PAL.earth[3], [-13, -1, -8, -6, 7, -7, 13, -1])
				MArtPixel.R(q3, -3, -34, 6, 28, I)
				MArtPixel.R(q3, -1, -33, 2, 26, W[4])
				MArtPixel.R(q3, -8, -38, 16, 5, I)
				MArtPixel.R(q3, -6, -37, 12, 3, "#3f6fb0")
				MArtPixel.P(q3, "#5a92d8", [-5, -13, 5, -13, 4, -5, 0, -2, -4, -5])
				MArtPixel.R(q3, -9, -4, 2, 2, "#7fd0e8")
				MArtPixel.R(q3, 8, -5, 2, 2, C[4])
			return put.call(_f3)
		"g_taza":
			var _f4 = func(q4 = null):
				MArtPixel.R(q4, -8, -20, 16, 13, I)
				MArtPixel.R(q4, -6, -18, 12, 10, B[4])
				MArtPixel.O(q4, 9, -13, 4, I, -1.6, 1.6, 3)
				MArtPixel.R(q4, 1, -29, 3, 10, C[4])
				MArtPixel.R(q4, 1, -26, 3, 2, B[4])
				MArtPixel.R(q4, 1, -21, 3, 2, B[4])
				MArtPixel.R(q4, -3, -15, 2, 4, I)
				MArtPixel.R(q4, 2, -15, 2, 4, I)
				MArtPixel.R(q4, -5, -8, 10, 4, C[3])
				MArtPixel.R(q4, -4, -4, 3, 4, I)
				MArtPixel.R(q4, 2, -4, 3, 4, I)
			return put.call(_f4)
		"g_chirivia":
			var _f5 = func(q5 = null):
				MArtPixel.R(q5, -12, -18, 24, 18, I)
				MArtPixel.R(q5, -10, -16, 20, 14, "#6d9a4a")
				MArtPixel.R(q5, -2, -16, 4, 14, C[4])
				MArtPixel.R(q5, -10, -10, 20, 3, C[4])
				MArtPixel.P(q5, C[4], [-7, -23, 0, -17, 7, -23, 5, -16, -5, -16])
			return put.call(_f5)
		"g_cuenco":
			var _f6 = func(q6 = null):
				MArtPixel.P(q6, I, [-16, 0, -19, -10, 13, -10, 10, 0])
				MArtPixel.P(q6, S[2], [-13, -2, -16, -8, 10, -8, 7, -2])
				for a2 in [-10, -4, 2]:
					MArtPixel.R(q6, a2, -6, 4, 2, E[3])
				MArtPixel.L(q6, 24, 0, 18, -40, 5, I)
				MArtPixel.L(q6, 24, -1, 18, -38, 3, C[3])
				MArtPixel.L(q6, 14, -30, 24, -33, 3, E[2])
			return put.call(_f6)
		"g_capirote":
			var _f7 = func(q7 = null):
				MArtPixel.P(q7, I, [-11, 0, -12, -16, -5, -30, 1, -48, 4, -30, 10, -16, 10, 0])
				MArtPixel.P(q7, S[3], [-9, -1, -10, -15, -3, -29, 1, -42, 2, -29, 8, -15, 8, -1])
				MArtPixel.P(q7, S[2], [1, -1, 1, -42, 2, -29, 8, -15, 8, -1])
				MArtPixel.R(q7, -7, -13, 13, 2, I)
				MArtPixel.L(q7, -9, -22, 6, -26, 1, S[1])
				MArtPixel.L(q7, -6, -30, 4, -34, 1, S[1])
				MArtPixel.R(q7, 2, -9, 2, 9, C[3])
			return put.call(_f7)
		"g_comodin":
			var a3 = sin(t * 3) * 2
			MArtPixel.R(g, x[0] - 10, y[0] - 32 + a3, 20, 30, I)
			MArtPixel.R(g, x[0] - 8, y[0] - 30 + a3, 16, 26, B[4])
			MArtPixel.P(g, C[3], [
				x[0] - 7, y[0] - 20 + a3, x[0] - 8, y[0] - 27 + a3, x[0] - 2, y[0] - 23 + a3, x[0], y[0] - 29 + a3, x[0] + 2, y[0] - 23 + a3, x[0] + 8,
				y[0] - 27 + a3, x[0] + 7, y[0] - 20 + a3,
			])
			MArtPixel.D(g, x[0], y[0] - 16 + a3, 4, "#f0c8a0")
			MArtPixel.R(g, x[0] - 2, y[0] - 17 + a3, 1, 2, I)
			MArtPixel.R(g, x[0] + 2, y[0] - 17 + a3, 1, 2, I)
			MArtPixel.R(g, x[0] - 2, y[0] - 14 + a3, 5, 1, C[4])
			MArtPixel.R(g, x[0] - 5, y[0] - 11 + a3, 10, 5, MArtPalette.PAL.violet[3])
			return
		"g_idolo":
			var _f8 = func(q8 = null):
				MArtPixel.R(q8, -14, -12, 28, 12, I)
				MArtPixel.R(q8, -12, -10, 24, 9, S[3])
				MArtPixel.R(q8, -8, -30, 16, 19, I)
				MArtPixel.R(q8, -6, -28, 12, 16, E[3])
				MArtPixel.R(q8, -4, -25, 3, 3, I)
				MArtPixel.R(q8, 2, -25, 3, 3, I)
				MArtPixel.R(q8, -3, -19, 7, 3, I)
				MArtPixel.R(q8, -6, -28, 2, 16, E[4])
			return put.call(_f8)
		"g_sello":
			var _f9 = func(q9 = null):
				MArtPixel.R(q9, -20, -7, 26, 7, I)
				MArtPixel.R(q9, -18, -5, 22, 4, "#8a3a2a")
				MArtPixel.R(q9, -15, -9, 20, 3, B[3])
				MArtPixel.R(q9, 9, -20, 12, 20, I)
				MArtPixel.R(q9, 11, -8, 8, 7, C[3])
				MArtPixel.R(q9, 13, -18, 4, 10, W[4])
			return put.call(_f9)
		"g_nube":
			var _f10 = func(q10 = null):
				for i in 5:
					MArtPixel.D(q10, -10 + i * 5, -2, 3, S[2])
				MArtPixel.L(q10, 14, 0, 30, -26, 2, W[4])
				MArtPixel.D(q10, 30, -28, 6, I)
				MArtPixel.D(q10, 30, -28, 4, B[4])
			put.call(_f10)
			MArtPixel.P(g, E[2], [x[0] - 8, y[0] - 3, x[0] - 3 + sin(t * 9) * 2, y[0] - 18, x[0] + 6, y[0] - 3])
			MArtPixel.P(g, E[4], [x[0] - 4, y[0] - 3, x[0], y[0] - 11 + sin(t * 13) * 2, x[0] + 3, y[0] - 3])
			return
		"g_armino":
			var _f11 = func(q11 = null):
				MArtPixel.R(q11, -12, -30, 24, 30, I)
				MArtPixel.R(q11, -10, -28, 20, 26, "#a5854e")
				MArtPixel.R(q11, -8, -21, 16, 13, "#6f5630")
				MArtPixel.P(q11, B[4], [-6, -9, -6, -15, -1, -20, 5, -18, 6, -9])
				MArtPixel.D(q11, -3, -17, 1, I)
				MArtPixel.D(q11, 2, -16, 1, I)
				MArtPixel.R(q11, -8, -26, 10, 2, I)
				MArtPixel.R(q11, -8, -6, 3, 3, C[3])
				MArtPixel.R(q11, 6, -6, 3, 3, I)
			return put.call(_f11)
		"g_ajo":
			var _f12 = func(q12 = null):
				MArtPixel.L(q12, 0, -46, 0, -8, 3, MArtPalette.PAL.sand[3])
				for i2 in 5:
					for s2 in [-1, 1]:
						MArtPixel.D(q12, s2 * 5, -10 - i2 * 7, 5, I)
						MArtPixel.D(q12, s2 * 5, -10 - i2 * 7, 3.5, B[4])
						MArtPixel.R(q12, s2 * 5, -13 - i2 * 7, 1, 5, B[2])
			return put.call(_f12)
		"g_balarma":
			var _f13 = func(q13 = null):
				MArtPixel.P(q13, I, [-20, -8, -20, -22, 6, -22, 18, -15, 6, -8])
				MArtPixel.P(q13, E[2], [-18, -10, -18, -20, 5, -20, 14, -15, 5, -10])
				MArtPixel.R(q13, -18, -20, 5, 10, W[4])
				MArtPixel.P(q13, I, [-16, -9, -6, -9, -9, 1, -18, 1])
				MArtPixel.P(q13, W[3], [-14, -9, -8, -9, -11, -1, -16, -1])
				MArtPixel.R(q13, 2, -17, 2, 2, I)
			return put.call(_f13)
		"g_gallo":
			var _f14 = func(q14 = null):
				MArtPixel.P(q14, I, [-11, 0, -12, -16, -5, -25, 6, -23, 10, -14, 17, -10, 9, -7, 8, 0])
				MArtPixel.P(q14, B[4], [-9, -1, -10, -15, -4, -22, 5, -21, 8, -13, 6, -1])
				MArtPixel.P(q14, C[4], [-9, -20, -8, -29, -3, -25, 0, -31, 3, -24, 7, -27, 6, -20])
				MArtPixel.P(q14, E[3], [8, -14, 15, -10, 8, -9])
				MArtPixel.P(q14, C[4], [6, -8, 10, -8, 9, -1, 6, -3])
				MArtPixel.D(q14, 1, -15, 2.4, I)
			return put.call(_f14)
		"g_corbata":
			var a4 = sin(t * 0.9) * 5
			MArtPixel.L(g, x[0], y[0] - 70, x[0], y[0] - 50, 1, MArtPalette.PAL.sand[2])
			MArtPixel.P(g, I, [x[0] - 5, y[0] - 52, x[0] + 5, y[0] - 52, x[0] + 9 + a4, y[0] - 18, x[0] + a4, y[0] - 10, x[0] - 9 + a4, y[0] - 18])
			MArtPixel.P(g, "#c05a2a", [x[0] - 3, y[0] - 50, x[0] + 3, y[0] - 50, x[0] + 6 + a4, y[0] - 19, x[0] + a4, y[0] - 13, x[0] - 6 + a4, y[0] - 19])
			for i3 in 4:
				MArtPixel.D(g, x[0] + a4 * i3 / 4.0 - 1, y[0] - 45 + i3 * 8, 2, JS.at(["#e8c850", "#3f8a7a", "#b03a6a", "#e8c850"], i3))
			return

