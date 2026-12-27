class_name Gente
extends RefCounted
## PERSONAJES NO JUGADORES. Un solo dibujante y una ficha por persona (look, en data/gente.js): así cada vecino
## tiene silueta propia sin repetir código. f: 0-3, respiración.
# «Gente» en js/art/gente.js



static func _arranca():
	pass


static func draw(g = null, k = null, f = null):
	if k.get("dog"):
		return Gente.dog(g, f)
	if k.get("shadow"):
		return Gente.shade(g, f)
	var C = MArtBestiario.DYE.get(JS.k(k.get("coat"))) if MArtBestiario.DYE.get(JS.k(k.get("coat"))) != null else MArtBestiario.DYE.marron
	var W = MArtPalette.PAL.wood
	var c = JS.at([0, 0, 1, 1], f)
	var w = 5 if k.get("fat") else -2 if k.get("thin") else 0
	var s = 0.72 if k.get("child") else 1
	var H = -12 if k.get("child") else 5 if k.get("thin") else 0
	var hip = -21 - H * 0.6 + c * 0.5
	var sy = -40 - H + c
	var hx = 3
	var hy = sy - 9 * (0.9 if k.get("child") else 1)
	var dress = k.get("skirt")
	if k.get("prop") == "pala":
		MArtPixel.L(g, -15, 0, -11, sy - 14, 3, W[4])
		MArtPixel.P(g, MArtPalette.PAL.steel[3], [-21, sy - 14, -21, sy - 28, -13, sy - 33, -4, sy - 28, -5, sy - 13])
	if k.get("prop") == "pico":
		MArtPixel.L(g, -14, 0, -10, sy - 10, 3, W[3])
		MArtPixel.P(g, MArtPalette.PAL.steel[3], [-24, sy - 6, -14, sy - 14, -2, sy - 13, 5, sy - 4, -6, sy - 9, -14, sy - 9])
	# piernas o falda
	if dress:
		MArtPixel.P(g, JS.at(C, 0), [-7 - w * 0.6, hip - 3, 8 + w * 0.6, hip - 4, 15 + w * 0.6, -3] + MArtCharacters.rag(14 + w * 0.6, -1, -14 - w * 0.6, -1, 7, 2, f) + [-14 - w * 0.6, -4])
		MArtPixel.P(g, JS.at(C, 1), [1, hip - 4, 8 + w * 0.6, hip - 4, 15 + w * 0.6, -3, 4, -2])
		for x in [-5, 4]:
			MArtPixel.L(g, x * 0.6, hip, x * 1.6, -4, 1, JS.at(C, 0))
	else:
		MArtCharacters.thinLeg(g, -3, hip, [-6, 0], 10 * s + H * 0.2, MArtPalette.PAL.earth[1], MArtPalette.PAL.earth[0], W[0], W[2], 6 + w * 0.4)
		MArtCharacters.thinLeg(g, 3, hip, [6, 0], 10 * s + H * 0.2, MArtPalette.PAL.earth[2], MArtPalette.PAL.earth[1], W[1], W[3], 6 + w * 0.4)
	Gente.arm(g, -5 - w * 0.5, sy + 4, -9 - w, hip + 2, JS.at(C, 0))
	MArtPixel.P(g, JS.at(C, 1), [-8 - w, sy, 5 + w * 0.4, sy - 2, 9 + w, sy + 6, 8 + w * 1.4, hip + (-2 if dress else 4), -8 - w * 1.2, hip + (-1 if dress else 6), -10 - w, sy + 8])
	MArtPixel.P(g, JS.at(C, 0), [-8 - w, sy, -3 - w, sy - 1, -4 - w, hip + (-1 if dress else 5), -8 - w * 1.2, hip + (-1 if dress else 6), -10 - w, sy + 8])
	MArtPixel.P(g, JS.at(C, 2), [3 + w * 0.4, sy - 1, 6 + w * 0.5, sy, 8 + w, hip, 5 + w, hip + 1])
	if not k.get("apron") and not dress:
		MArtPixel.P(g, MArtPalette.PAL.bone[1], [0, sy, 5, sy - 1, 3, sy + 10])
		MArtPixel.L(g, 2, sy + 10, 3 + w * 0.5, hip + 2, 1, JS.at(C, 0))
	if k.get("hat") == "toca" or k.get("coat") == "negro" and k.get("thin"):
		MArtPixel.R(g, 1, sy + 1, 3, 9, MArtPalette.PAL.bone[3])
	if k.get("apron"):
		MArtPixel.P(g, MArtPalette.PAL.bone[1], [-2, sy + 6, 7 + w * 0.6, sy + 5, 10 + w, hip + 12, 6, hip + 15, -4, hip + 14])
		MArtPixel.P(g, MArtPalette.PAL.bone[2], [3, sy + 6, 7 + w * 0.6, sy + 5, 10 + w, hip + 12, 5, hip + 12])
		MArtPixel.L(g, -8 - w, hip - 2, 9 + w, hip - 4, 1, W[3])
	else:
		MArtPixel.P(g, W[2], [-8 - w * 1.2, hip - 2, 8 + w * 1.3, hip - 4, 8 + w * 1.3, hip - 1, -8 - w * 1.2, hip + 2])
	if k.get("badge"):
		MArtPixel.star(g, MArtPalette.PAL.ember[3], 5, sy + 8, 2, 5, 5, 1)
		MArtPixel.D(g, 5, sy + 8, 1, W[2])
	if k.get("gun"):
		MArtPixel.P(g, W[3], [5, hip - 2, 9, hip - 3, 11, hip + 8, 7, hip + 9])
		MArtPixel.R(g, 8, hip - 6, 3, 5, MArtPalette.PAL.steel[3])
	# cabeza
	var Y = hy
	if k.get("back"):
		MArtPixel.D(g, hx - 1, Y - 2, 7, MArtPalette.PAL.earth[1])
	else:
		MArtPixel.P(g, MArtPalette.PAL.skin[1], [hx - 5, Y - 7, hx + 4, Y - 8, hx + 8, Y - 3, hx + 5, Y - 1, hx + 5, Y + 3, hx + 1, Y + 5, hx - 4, Y + 3])
		MArtPixel.P(g, MArtPalette.PAL.skin[2], [hx + 1, Y - 6, hx + 6, Y - 3, hx + 4, Y + 2, hx + 1, Y + 1])
		MArtPixel.R(g, hx + 3, Y - 4, 1, 2, MArtPalette.PAL.ink)
		MArtPixel.L(g, hx + 2, Y + 2, hx + 5, Y + 1, 1, MArtPalette.PAL.skin[0])
		if k.get("glasses"):
			MArtPixel.O(g, hx + 4, Y - 3, 2.5, MArtPalette.PAL.steel[4])
			MArtPixel.L(g, hx - 3, Y - 4, hx + 1, Y - 4, 1, MArtPalette.PAL.steel[3])
		if k.get("beard"):
			var B = MArtPalette.PAL.bone[2] if k.get("hat") == "copa" or k.get("hat") == "capucha" else MArtPalette.PAL.earth[2]
			MArtPixel.P(g, B, [hx - 4, Y, hx + 1, Y + 1, hx + 6, Y, hx + 6, Y + 5, hx + 1, Y + 11, hx - 4, Y + 6])
	var hair = MArtPalette.PAL.earth
	if k.get("hair") == "trenza":
		MArtPixel.P(g, hair[1], [hx - 7, Y - 8, hx + 4, Y - 9, hx + 1, Y - 5, hx - 3, Y - 3, hx - 4, Y + 4, hx - 8, Y])
		for i in 5:
			MArtPixel.D(g, hx - 6 - i * 0.6, Y + 4 + i * 4, 2.5 - i * 0.2, JS.at(hair, i % 2 + 1))
		MArtPixel.R(g, hx - 9, Y + 22, 4, 2, MArtPalette.PAL.crimson[2])
	elif k.get("hair") == "mono":
		MArtPixel.P(g, hair[2], [hx - 7, Y - 8, hx, Y - 11, hx + 6, Y - 7, hx, Y - 5, hx - 3, Y + 1, hx - 7, Y])
		MArtPixel.D(g, hx - 7, Y - 10, 4, hair[2])
		MArtPixel.R(g, hx - 9, Y - 13, 5, 1, hair[4])
	elif k.get("hair") == "corto" or k.get("hat") == "nada":
		MArtPixel.P(g, hair[2] if k.get("beard") or k.get("glasses") else hair[1], [hx - 7, Y - 7, hx - 2, Y - 11, hx + 5, Y - 9, hx + 5, Y - 6, hx - 1, Y - 5, hx - 4, Y + 1, hx - 7, Y - 1])
	Gente.hat(g, k, hx, Y, C)
	if k.get("goggles"):
		MArtPixel.R(g, hx - 6, Y - 8, 14, 2, W[1])
		MArtPixel.D(g, hx + 4, Y - 8, 3, MArtPalette.PAL.sand[2])
		MArtPixel.D(g, hx + 4, Y - 8, 1.5, MArtPalette.PAL.ember[4])
	# brazo delantero y lo que lleve
	var _t = {
		pala = [-11, sy + 14], pico = [-9, sy + 16], guitarra = [12, hip - 4], mecha = [15, sy + 6], cartel = [14, sy + 10], baston = [15, sy + 14],
		vela = [14, sy + 9],
	 }.get(JS.k(k.get("prop")))
	var hand = _t if _t != null else ([9 + w, hip] if k.get("apron") else [11 + w, hip + 1])
	if k.get("prop") == "guitarra":
		MArtPixel.D(g, 3, hip - 1, 9, W[3])
		MArtPixel.D(g, 12, hip - 6, 7, W[4])
		MArtPixel.D(g, 8, hip - 3, 3, MArtPalette.PAL.ink)
		MArtPixel.L(g, 14, hip - 8, 29, hip - 21, 3, W[2])
		MArtPixel.L(g, 2, hip, 29, hip - 21, 1, MArtPalette.PAL.bone[3])
	if k.get("prop") == "cartel":
		JS.v(Gente.arm, [g, 4 + w * 0.5, sy + 4] + hand + [JS.at(C, 2)])
		MArtPixel.P(g, MArtPalette.PAL.bone[3], [11, sy - 4, 26, sy - 5, 27, sy + 15, 12, sy + 16])
		MArtPixel.D(g, 19, sy + 5, 4, MArtPalette.PAL.earth[2])
		MArtPixel.R(g, 14, sy - 2, 10, 2, MArtPalette.PAL.crimson[2])
		MArtPixel.R(g, 14, sy + 11, 10, 1, MArtPalette.PAL.ink)
		return
	JS.v(Gente.arm, [g, 4 + w * 0.5, sy + 4] + hand + [JS.at(C, 2)])
	if k.get("prop") == "mecha":
		MArtPixel.limb(g, MArtPalette.PAL.crimson[2], 14, sy + 6, 5, 21, sy - 1, 5)
		MArtPixel.L(g, 22, sy - 2, 25, sy - 6, 1, MArtPalette.PAL.sand[4])
		MArtPixel.D(g, 25, sy - 7, 1 + f % 2, MArtPalette.PAL.ember[3])
	if k.get("prop") == "baston":
		MArtPixel.L(g, 15, 0, 15, sy - 6, 3, W[4])
		MArtPixel.O(g, 12, sy - 8, 4, W[4], 3.1, 6.3, 3)
	if k.get("prop") == "vela":
		MArtPixel.R(g, 13, sy + 1, 4, 8, MArtPalette.PAL.bone[3])
		MArtPixel.P(g, MArtPalette.PAL.ember[3], [13, sy, 15, sy - 6 - f % 2, 17, sy])

static func arm(g = null, x = null, y = null, hx = null, hy = null, c = null, _x2 = null):
	var _d = MArtPixel.joint(x, y, hx, hy, 11, -1)
	var ex = _d[0]
	var ey = _d[1]
	MArtPixel.limb(g, c, x, y, 6, ex, ey, 5)
	MArtPixel.limb(g, c, ex, ey, 5, hx, hy, 4)
	MArtPixel.D(g, hx, hy, 2.5, MArtPalette.PAL.skin[2])

static func hat(g = null, k = null, x = null, y = null, C = null, _x2 = null):
	var N = MArtBestiario.DYE.negro
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.sand
	match k.get("hat"):
		"copa":
			MArtPixel.P(g, N[1], [x - 7, y - 7, x - 7, y - 24, x + 7, y - 25, x + 6, y - 7])
			MArtPixel.P(g, N[2], [x + 2, y - 8, x + 3, y - 24, x + 7, y - 25, x + 6, y - 8])
			MArtPixel.R(g, x - 7, y - 11, 14, 3, MArtPalette.PAL.violet[2])
			MArtPixel.R(g, x - 12, y - 8, 25, 3, N[1])
		"vaquero":
			MArtPixel.P(g, W[2], [x - 8, y - 7, x - 6, y - 17, x - 1, y - 15, x + 4, y - 18, x + 8, y - 7])
			MArtPixel.R(g, x - 7, y - 10, 15, 2, JS.at(C, 2))
			MArtPixel.P(g, W[3], [x - 18, y - 9, x - 11, y - 6, x + 11, y - 7, x + 18, y - 10, x + 13, y - 4, x - 13, y - 4])
		"paja":
			MArtPixel.P(g, S[3], [x - 7, y - 7, x - 5, y - 15, x + 5, y - 15, x + 7, y - 7])
			MArtPixel.R(g, x - 7, y - 10, 14, 2, MArtPalette.PAL.crimson[2])
			MArtPixel.P(g, S[3], [x - 18, y - 6, x - 9, y - 8, x + 9, y - 8, x + 18, y - 6, x + 9, y - 4, x - 9, y - 4])
		"bombin":
			MArtPixel.P(g, N[1], [x - 7, y - 7, x - 6, y - 14, x, y - 17, x + 6, y - 14, x + 7, y - 7])
			MArtPixel.R(g, x - 11, y - 8, 22, 3, N[2])
		"minero":
			MArtPixel.P(g, S[1], [x - 9, y - 6, x - 6, y - 14, x, y - 17, x + 7, y - 14, x + 12, y - 6])
			MArtPixel.P(g, S[2], [x + 1, y - 16, x + 7, y - 13, x + 9, y - 8, x + 2, y - 8])
			MArtPixel.D(g, x + 8, y - 12, 3, MArtPalette.PAL.ink)
			MArtPixel.D(g, x + 8, y - 12, 2, MArtPalette.PAL.ember[3])
		"capucha":
			MArtPixel.P(g, JS.at(C, 0), [x - 10, y + 7, x - 9, y - 8, x - 2, y - 14, x + 6, y - 10, x + 8, y - 6, x - 1, y - 6, x - 4, y + 2, x - 3, y + 9])
			MArtPixel.P(g, JS.at(C, 1), [x - 9, y - 8, x - 2, y - 14, x + 6, y - 10, x + 8, y - 6, x - 1, y - 7])
		"toca":
			MArtPixel.P(g, N[0], [x - 10, y + 13, x - 9, y - 8, x - 2, y - 13, x + 6, y - 9, x + 2, y - 7, x - 4, y - 5, x - 4, y + 10])
			MArtPixel.P(g, MArtPalette.PAL.bone[3], [x - 5, y - 9, x + 5, y - 9, x + 6, y - 6, x - 3, y - 5, x - 3, y + 4, x + 2, y + 7, x - 5, y + 8])

static func dog(g = null, f = null):
	var C = MArtPalette.PAL.sand
	var w = f % 2 * 3
	for _d in [[-11, 1], [-7, 2], [7, 1], [11, 2]]:
		var x = _d[0]
		var k = _d[1]
		MArtPixel.limb(g, JS.at(C, k - 1), x, -12, 5, x + (k - 1.5) * 2, -2, 4)
	MArtPixel.P(g, C[2], [-15, -18, -8, -22, 8, -21, 14, -17, 12, -9, -13, -10])
	MArtPixel.P(g, C[1], [-15, -18, -4, -16, 6, -11, -13, -10])
	MArtPixel.L(g, -14, -18, -22, -24 - w, 3, C[2])
	MArtPixel.P(g, C[2], [9, -20, 13, -29, 22, -28, 28, -23, 27, -20, 18, -18, 13, -14])
	MArtPixel.P(g, C[1], [12, -27, 11, -20, 16, -23])
	MArtPixel.R(g, 26, -24, 3, 2, MArtPalette.PAL.ink)
	MArtPixel.R(g, 20, -26, 2, 2, MArtPalette.PAL.ink)
	if w:
		MArtPixel.R(g, 22, -19, 2, 3, MArtPalette.PAL.crimson[3])

static func shade(g = null, f = null):
	var V = MArtPalette.PAL.violet
	var w = sin(f / 4.0 * MArtPixel.TAU_) * 2
	MArtPixel.P(g, "#0d0a14", [-9, -44, 7, -46, 11, -20, 9 + w, 0, 3, -5, -3 - w, 1, -8, -4, -13, 0, -12, -22])
	MArtPixel.P(g, V[1], [2, -45, 7, -46, 11, -20, 6, -12])
	MArtPixel.D(g, 2, -51, 7, "#0d0a14")
	MArtPixel.R(g, 4, -53, 2, 2, V[4])
	MArtPixel.P(g, "#0d0a14", [-6, -57, -5, -68, 0, -66, 5, -69, 9, -57])
	MArtPixel.P(g, V[1], [-16, -57, 19, -58, 14, -54, -11, -54])

