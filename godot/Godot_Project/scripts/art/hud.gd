class_name Hud
extends RefCounted
## HUD: hierro viejo, madera y tinta. A la izquierda el arma y el cuerpo; a la derecha, el reloj del Ojo Muerto.
# «Hud» en js/art/hud.js

# --- Todo lo fijo, a la escala elegida en Opciones ---
static var over = null
# --- Señales sobre las cosas del mundo: un dibujo por tipo, solo mientras quede algo que hacer ---
static var marks = true
static var SIGN
static var rot
static var boss
static var no
static var plate
static var rounds
static var off
static var jolt
static var drum
static var hp
static var numbers
static var bless
static var lid
static var was
static var ready
static var pv
static var spent
static var watch
static var cover
static var sheet
static var guide


static func _arranca():
	SIGN = {
		"npc": ["hablar", "hueso", 88], "chest": ["cofre", "bronce", 34], "doc": ["papel", "hueso", 34], "lever": ["palanca", "acero", 44],
		"lock": ["candado", "rojo", 62], "rest": ["vela", "bronce", 66], "door": ["puerta", "hueso", 68], "item": ["objeto", "bronce", 62],
		"sign": ["letrero", "hueso", 44], "tombs": ["lupa", "hueso", 82], "eyewall": ["ojo", "violeta", 90], "spot": ["lupa", "bronce", 46],
		"juegos": ["moneda", "bronce", 58],
	}


static func frame():
	# placa de madera con cantoneras de hierro, horneada una vez
	if plate:
		return plate
	var _d = MArtPixel.mkCanvas(130, 134)
	var c = _d[0]
	var g = _d[1]
	var r = MArtPixel.seeded(5)
	var W = MArtPalette.PAL.wood
	var S = MArtPalette.PAL.steel
	MArtPixel.P(g, MArtPalette.PAL.ink, [4, 9, 20, 5, 60, 8, 98, 4, 124, 9, 127, 40, 123, 82, 127, 124, 90, 129, 44, 126, 6, 130, 3, 90, 7, 50])
	MArtPixel.P(g, W[1], [7, 12, 22, 8, 60, 11, 98, 7, 121, 12, 124, 40, 120, 82, 124, 121, 90, 126, 44, 123, 9, 127, 6, 90, 10, 50])
	for y in [41, 80]:
		MArtPixel.L(g, 8, y, 121, y + 2, 1, W[0])
	for i in 46:
		var x = 10 + r.call() * 96
		var y2 = 14 + r.call() * 108
		MArtPixel.L(g, x, y2, x + 6 + r.call() * 14, y2 + r.call() * 2, 1, W[0] if r.call() < 0.6 else W[2])
	MArtPixel.L(g, 8, 12, 120, 11, 1, W[3])
	for _d2 in [[7, 11, 1, 1], [121, 11, -1, 1], [7, 124, 1, -1], [121, 122, -1, -1]]:
		var x2 = _d2[0]
		var y3 = _d2[1]
		var u = _d2[2]
		var v = _d2[3]
		MArtPixel.P(g, S[1], [x2, y3, x2 + 20 * u, y3, x2 + 14 * u, y3 + 6 * v, x2 + 6 * u, y3 + 14 * v, x2, y3 + 20 * v])
		MArtPixel.D(g, x2 + 6 * u, y3 + 6 * v, 2, S[3])
	MArtPixel.D(g, 64, 68, 50, MArtPalette.PAL.ink)
	MArtPixel.O(g, 64, 68, 50, W[2], 0, MArtPixel.TAU_, 1)
	Hud.plate = c
	return c

static func chamber(g = null, x = null, y = null, k = null, i = null, t = null):
	# una imagen por estado: vacía, viva, gastada, fina
	var _t = rounds
	if not _t != null:
		Hud.rounds = []
		_t = rounds
	var m = _t
	if not JS.at(m, k):
		var _d = MArtPixel.mkCanvas(26, 26)
		var c = _d[0]
		var q = _d[1]
		Hud.round_(q, 13, 13, k)
		JS.put(m, k, c)
	g.drawImage(JS.at(m, k), floori(x + 0.5) - 13, floori(y + 0.5) - 13)
	if k == MRevolver.FINE and floori(t * 3 + i) % 6 == 0:
		MArtPixel.star(g, "#ffffff", x + 5, y - 5, 1, 7, 4, i)

static func round_(g = null, x = null, y = null, k = null):
	MArtPixel.D(g, x, y, 11, MArtPalette.PAL.ink)
	MArtPixel.O(g, x, y, 11, MArtPalette.PAL.steel[4], 0.6, 2.4)
	if k == MRevolver.EMPTY:
		MArtPixel.D(g, x, y, 9, "#050203")
		MArtPixel.O(g, x, y, 8, MArtPalette.PAL.steel[1], 3.4, 5.2)
		return
	if k == MRevolver.SPENT:
		MArtPixel.D(g, x, y, 9, MArtPalette.PAL.wood[2])
		MArtPixel.O(g, x, y, 8, MArtPalette.PAL.wood[3], 3.6, 5.4)
		MArtPixel.D(g, x, y, 3, MArtPalette.PAL.ink)
		MArtPixel.L(g, x - 5, y + 3, x + 4, y - 4, 1, MArtPalette.PAL.ink)
		return
	var f = k == MRevolver.FINE
	MArtPixel.D(g, x, y, 10, MArtPalette.PAL.ember[4] if f else MArtPalette.PAL.sand[2])
	MArtPixel.D(g, x, y, 9, MArtPalette.PAL.ember[3] if f else MArtPalette.PAL.sand[3])
	MArtPixel.O(g, x, y, 7, MArtPalette.PAL.ember[2] if f else MArtPalette.PAL.sand[1])
	MArtPixel.O(g, x, y, 8, "#ffffff" if f else MArtPalette.PAL.sand[5], 4, 5.6, 2)
	MArtPixel.D(g, x, y, 3, "#ffffff" if f else MArtPalette.PAL.sand[1])
	MArtPixel.D(g, x, y, 1.5, MArtPalette.PAL.ember[2] if f else MArtPalette.PAL.ink)

static func gun(g = null, t = null, AH = null, AW = null):
	var p = Juego.player
	var q = p.gun
	if q.kind != "revolver":
		Hud.long(g, t, AH, p, q)
		return Hud.embargo(g, p, AH)
	var st = q.state
	var cx = 72
	var cy = AH - 74 - floori(p.kick * 7 + 0.5)
	var S = MArtPalette.PAL.steel
	g.drawImage(Hud.frame(), cx - 64, cy - 68)
	var want = -q.idx * MArtPixel.TAU_ / 6.0
	Hud.rot = rot if rot != null else want
	var d = fmod(want - rot, MArtPixel.TAU_)
	if d > PI:
		d -= MArtPixel.TAU_
	if d < -PI:
		d += MArtPixel.TAU_
	Hud.rot = Hud.rot + d * 0.3
	var goal = 0 if st == "closed" or st == "closing" else 5 if st == "latched" else 26
	Hud.off = (off if off != null else 0) + (goal - (off if off != null else 0)) * 0.42
	Hud.jolt = (jolt if jolt else 0) * 0.82
	var x = floori(cx + off + sin(t * 90) * jolt * 2 + 0.5)
	var y = cy
	# martillo y seguro
	var hm = 0 if q.cool > 0.1 else -7
	MArtPixel.P(g, MArtPalette.PAL.ink, [cx - 9, cy - 48, cx - 7, cy - 62 + hm, cx + 5, cy - 66 + hm, cx + 11, cy - 60 + hm, cx + 8, cy - 48])
	MArtPixel.P(g, S[3], [cx - 6, cy - 50, cx - 4, cy - 60 + hm, cx + 5, cy - 63 + hm, cx + 8, cy - 59 + hm, cx + 5, cy - 50])
	if st != "closed":
		MArtPixel.L(g, cx - 30, cy, x, cy, 9, MArtPalette.PAL.ink)
		MArtPixel.L(g, cx - 30, cy, x, cy, 5, S[2])
	# tambor de hierro grabado
	if not drum:
		var _d = MArtPixel.mkCanvas(96, 96)
		var c = _d[0]
		var q2 = _d[1]
		MArtPixel.D(q2, 48, 48, 46, MArtPalette.PAL.ink)
		MArtPixel.D(q2, 48, 48, 43, S[1])
		MArtPixel.D(q2, 48, 47, 41, S[2])
		MArtPixel.D(q2, 49, 46, 36, S[3])
		MArtPixel.O(q2, 48, 48, 41, S[4], 4.2, 6.1, 2)
		MArtPixel.O(q2, 48, 48, 37, S[1])
		Hud.drum = c
	g.drawImage(drum, x - 48, y - 48)
	for i in 6:
		var a = rot + (i + 0.5) * MArtPixel.TAU_ / 6.0 - PI / 2.0
		var c2 = cos(a)
		var s = sin(a)
		MArtPixel.D(g, x + c2 * 43, y + s * 43, 7, MArtPalette.PAL.ink)
		MArtPixel.O(g, x + c2 * 43, y + s * 43, 7, S[2])
		for k in 3:
			MArtPixel.L(g, x + c2 * 32 - s * (k * 3 - 3), y + s * 32 + c2 * (k * 3 - 3), x + c2 * 28 - s * (k * 3 - 3), y + s * 28 + c2 * (k * 3 - 3), 1, S[1])
	for i2 in 6:
		var a2 = rot + i2 * MArtPixel.TAU_ / 6.0 - PI / 2.0
		Hud.chamber(g, x + cos(a2) * 24, y + sin(a2) * 24, JS.at(q.ch, i2), i2, t)
	var ej = q.ejectT > 0
	if ej:
		MArtPixel.star(g, MArtPalette.PAL.ember[3], x, y, 9, 22, 8, 3)
	MArtPixel.D(g, x, y, 8, MArtPalette.PAL.ink)
	MArtPixel.D(g, x, y, 6, MArtPalette.PAL.ember[4] if ej else S[2])
	MArtPixel.D(g, x + 1, y - 1, 3, "#ffffff" if ej else S[4])
	if st == "closed":
		MArtPixel.P(g, MArtPalette.PAL.ink, [cx - 5, cy - 50, cx + 5, cy - 50, cx + 3, cy - 40, cx - 3, cy - 40])
		MArtPixel.P(g, MArtPalette.PAL.ember[3], [cx - 3, cy - 50, cx + 3, cy - 50, cx, cy - 42])
	if st == "open":
		# ritmo: la aguja debe estar en la franja dorada al cargar
		var full = q.seatEnd * 1.45
		var k2 = func(v = null): return -PI / 2.0 + v / full * MArtPixel.TAU_
		var r = 52
		if q.fumbleT > 0:
			MArtPixel.O(g, x, y, r, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 5)
			MArtPixel.O(g, x, y, r + 1, MArtPalette.PAL.crimson[4], k2.call(0), k2.call(0) + q.fumbleT / MConfig.CFG.gun.fumble * MArtPixel.TAU_, 3)
		elif q.since < full:
			MArtPixel.O(g, x, y, r, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 5)
			MArtPixel.O(g, x + 1, y + 1, r, MArtPalette.PAL.sand[1], 0, MArtPixel.TAU_, 2)
			MArtPixel.O(g, x, y, r, MArtPalette.PAL.ember[3], k2.call(q.seatMin), k2.call(q.seatEnd), 5)
			var a3 = k2.call(q.since)
			var c3 = cos(a3)
			var s2 = sin(a3)
			MArtPixel.L(g, x + c3 * 43, y + s2 * 43, x + c3 * 60, y + s2 * 60, 5, MArtPalette.PAL.ink)
			MArtPixel.L(g, x + c3 * 44, y + s2 * 44, x + c3 * 59, y + s2 * 59, 3, "#ffffff")
	Hud.embargo(g, p, AH)

static func embargo(g = null, p = null, AH = null):
	# arma confiscada: aspa roja y lo que falta para recuperarla
	var m = p.embargo
	if m != null and m.get("k") == p.gun.kind:
		MArtPixel.O(g, 72, AH - 74, 56, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 9)
		MArtPixel.O(g, 72, AH - 74, 56, MArtPalette.PAL.crimson[4], -PI / 2.0, -PI / 2.0 + MArtPixel.TAU_ * m.get("t", NAN) / m.get("max", NAN), 5)
		MArtPixel.L(g, 34, AH - 112, 110, AH - 36, 9, MArtPalette.PAL.ink)
		MArtPixel.L(g, 34, AH - 112, 110, AH - 36, 5, MArtPalette.PAL.crimson[4])


# --- Constantes: salud, espuelas (dash) y petacas ---
static func vitals(g = null, p = null, AH = null, camp = null):
	var x = 178
	var y = AH - 28
	var w = floori(p.maxHp * 1.5 + 0.5)
	var low = p.hp < 30
	Hud.hp = (hp if hp != null else p.hp) + (p.hp - (hp if hp != null else p.hp)) * 0.08
	var B = MArtPalette.PAL.crimson[4] if low else MArtPalette.PAL.bone[3]
	var beat = max(0, sin(Juego.time * 7)) if low and not VFX.calm else 0
	# calavera
	g.drawImage(Iconos.outlined("calavera", "rojo" if low else "hueso"), x - 30, y - 8 - floori(beat * 2 + 0.5))
	MArtPixel.P(g, MArtPalette.PAL.ink, [x - 3, y - 2, x + w * 0.3, y - 4, x + w * 0.7, y - 2, x + w + 4, y - 4, x + w + 3, y + 13, x + w * 0.5, y + 12, x - 2, y + 14])
	MArtPixel.R(g, x, y, w, 10, MArtPalette.PAL.crimson[0])
	var h = ceili(p.hp * 1.5)
	var s = max(0, floori(hp * 1.5 + 0.5))
	if s > h:
		MArtPixel.R(g, x, y, s, 10, MArtPalette.PAL.bone[3])
	MArtPixel.R(g, x, y, h, 10, MArtPalette.PAL.crimson[4] if low else MArtPalette.PAL.crimson[3])
	MArtPixel.R(g, x, y + 6, h, 4, MArtPalette.PAL.crimson[2])
	MArtPixel.R(g, x, y + 1, h, 1, MArtPalette.PAL.crimson[4])
	if h > 3:
		MArtPixel.P(g, MArtPalette.PAL.crimson[0], [x + h - 4, y, x + h, y, x + h, y + 10, x + h - 2, y + 7, x + h - 1, y + 4])
	for i in range(38, w, 38):
		MArtPixel.R(g, x + i, y, 1, 10, MArtPalette.PAL.ink)
	if numbers:
		var c = Rotulos.dame(JS.s(ceili(p.hp)) + " de " + JS.s(p.maxHp), 15, MArtPalette.PAL.bone[4], { th = 2 })
		g.drawImage(c, x + w + 10, y - 4)
	for i2 in p.maxDash:
		var v = MWorld.clamp(p.dashes - i2, 0, 1)
		var cx = x + 8 + i2 * 22
		var cy = y - 14
		MArtPixel.star(g, MArtPalette.PAL.ink, cx, cy, 6, 11, 7, 2)
		MArtPixel.star(g, MArtPalette.PAL.sand[4] if v >= 1 else MArtPalette.PAL.wood[2], cx, cy, 4, 8, 7, 2)
		if v < 1:
			MArtPixel.O(g, cx, cy, 6, MArtPalette.PAL.sand[3], -1.57, -1.57 + v * MArtPixel.TAU_, 2)
		MArtPixel.D(g, cx, cy, 2, MArtPalette.PAL.ink)
	if camp:
		var n = Campana.maxFlasks
		for i3 in n:
			var a = x + p.maxDash * 22 + 14 + i3 * 16
			var b = y - 13
			var f = i3 < Campana.S.get("flasks", NAN)
			MArtPixel.P(g, MArtPalette.PAL.ink, [a - 7, b + 9, a - 7, b - 3, a - 3, b - 6, a - 3, b - 11, a + 4, b - 11, a + 4, b - 6, a + 8, b - 3, a + 8, b + 9])
			MArtPixel.P(g, MArtPalette.PAL.ember[1] if f else MArtPalette.PAL.steel[1], [a - 5, b + 7, a - 5, b - 2, a - 1, b - 5, a + 2, b - 5, a + 6, b - 2, a + 6, b + 7])
			if f:
				MArtPixel.R(g, a - 4, b - 1, 2, 7, MArtPalette.PAL.ember[3])
			MArtPixel.R(g, a - 1, b - 9, 3, 3, MArtPalette.PAL.wood[4])


# --- Efectos que duran: una fila de chapas sobre el arma, con lo que les queda alrededor ---
static func effects(g = null, p = null, AH = null):
	var L = []
	if p.embargo != null:
		L.append(["candado", "rojo", float(p.embargo.get("t", NAN)) / p.embargo.get("max", NAN)])
	if p.roped > 0:
		L.append(["soga", "rojo", p.roped])
	if p.duel > 0:
		L.append(["campana", "bronce", 1])
	if Juego.camp and Campana.gasIn:
		L.append(["gas", "oliva", 1])
	if Mundo.flood > 0:
		L.append(["aviso", "acero", Mundo.flood])
	if p.blessT > 0:
		Hud.bless = max(bless if bless else 0, p.blessT)
		L.append(["bendicion", "bronce", float(p.blessT) / bless])
	else:
		Hud.bless = 0
	if p.drinking:
		L.append(["petaca", "bronce", 1 - p.flaskT / p.flaskMax])
	if p.coins > 0:
		L.append(["moneda", "bronce", p.coins / 4.0])
	if Juego.camp and Special.own(p.gun.kind):
		var c = Special.cd.get(p.gun.kind, 0)
		L.append(["tambor" if c > 0 else "estrella", "hueso" if c > 0 else "bronce", 1 - float(c) / (Special.max_ if Special.max_ else 5) if c > 0 else 1])
	for i in L.size():
		var _d = L[i]
		var ic = JS.at(_d, 0)
		var tone = JS.at(_d, 1)
		var v = JS.at(_d, 2)
		var x = 30 + i * 40
		var y = AH - 164
		MArtPixel.D(g, x, y, 18, MArtPalette.PAL.ink)
		MArtPixel.D(g, x, y, 15, MArtPalette.PAL.wood[0])
		MArtPixel.O(g, x, y, 15, MArtPalette.PAL.steel[2], 0, MArtPixel.TAU_, 2)
		MArtPixel.O(g, x, y, 15, MArtPalette.PAL.crimson[4] if JS.eq(tone, "rojo") else "#93a35a" if JS.eq(tone, "oliva") else MArtPalette.PAL.ember[3], -1.571, -1.571 + MArtPixel.TAU_ * MWorld.clamp(v, 0.02, 1), 3)
		g.drawImage(Iconos.dame(ic, tone), x - 12, y - 12)


# Las otras armas: la misma placa de madera, con su propio mecanismo grabado
static func shell(g = null, x = null, y = null, c = null, w = 9, h = 26, hull = false):
	if w == null:
		w = 9
	if h == null:
		h = 26
	if hull == null:
		hull = false
	MArtPixel.R(g, x - 1, y - 1, w + 2, h + 2, MArtPalette.PAL.ink)
	if c == MRevolver.EMPTY:
		MArtPixel.R(g, x, y, w, h, "#0b0708")
		MArtPixel.R(g, x, y, w, 1, MArtPalette.PAL.steel[1])
		return
	var f = c == MRevolver.FINE
	var sp = c == MRevolver.SPENT
	var C = ([MArtPalette.PAL.wood[1], MArtPalette.PAL.wood[2]] if sp else [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[4]] if f else [MArtPalette.PAL.crimson[2], MArtPalette.PAL.crimson[4]]) if hull else [MArtPalette.PAL.wood[2], MArtPalette.PAL.wood[3]] if sp else [MArtPalette.PAL.ember[2], MArtPalette.PAL.ember[4]] if f else [MArtPalette.PAL.sand[2], MArtPalette.PAL.sand[4]]
	MArtPixel.R(g, x, y, w, h, C[0])
	MArtPixel.R(g, x + 1, y, 2, h, C[1])
	MArtPixel.R(g, x, y + h - 6, w, 6, MArtPalette.PAL.sand[3] if hull else C[0])
	MArtPixel.R(g, x, y + h - 2, w, 2, JS.at(MArtPalette.PAL.sand, 5 if f else 1))
	if not hull and not sp:
		MArtPixel.P(g, "#ffffff" if f else MArtPalette.PAL.bone[2], [x, y + 8, x + 1, y + 2, x + w / 2.0, y - 3, x + w - 1, y + 2, x + w, y + 8])

static func dial(g = null, x = null, y = null, w = null, k = null, a = null, b = null, hot = null):
	MArtPixel.R(g, x - 2, y - 2, w + 4, 11, MArtPalette.PAL.ink)
	MArtPixel.R(g, x, y, w, 7, MArtPalette.PAL.steel[1])
	MArtPixel.R(g, x + w * a, y, w * (b - a), 7, "#ffffff" if hot else MArtPalette.PAL.ember[3])
	if k >= 0 and k <= 1:
		MArtPixel.R(g, x + w * k - 2, y - 4, 5, 15, MArtPalette.PAL.ink)
		MArtPixel.R(g, x + w * k - 1, y - 3, 3, 13, "#ffffff")

static func long(g = null, t = null, AH = null, p = null, q = null):
	var cx = 72
	var cy = AH - 74 - floori(p.kick * 7 + 0.5)
	var S = MArtPalette.PAL.steel
	var W = MArtPalette.PAL.wood
	Hud.jolt = (jolt if jolt else 0) * 0.82
	var j = jolt
	var x = floori(cx + sin(t * 90) * j * 2 + 0.5)
	g.drawImage(Hud.frame(), cx - 64, cy - 68)
	if q.kind == "carabina":
		# tubo de balas y palanca
		var n = q.cap
		var w = 7 if n > 8 else 9
		var s = 9 if n > 8 else 12
		var x0 = x - n * s / 2.0
		MArtPixel.R(g, x0 - 5, cy - 40, n * s + 8, 40, MArtPalette.PAL.ink)
		MArtPixel.R(g, x0 - 3, cy - 38, n * s + 4, 36, S[1])
		MArtPixel.R(g, x0 - 3, cy - 38, n * s + 4, 1, S[4])
		for i in n:
			Hud.shell(g, x0 + i * s, cy - 33, JS.at(q.ch, i), w)
		MArtPixel.P(g, MArtPalette.PAL.ember[3], [x0 + 1, cy + 4, x0 + 9, cy + 4, x0 + 5, cy - 3])
		var lv = sin(min(1, q.leverT / 0.3) * PI) if q.lever > 0 else 0
		for _d in [[7, MArtPalette.PAL.ink], [4, MArtPalette.PAL.sand[3]]]:
			var d = _d[0]
			var c = _d[1]
			MArtPixel.L(g, x - 40, cy + 14, x + 16, cy + 14, d, c)
			MArtPixel.L(g, x + 14, cy + 14, x + 4, cy + 34 + lv * 10, d, c)
			MArtPixel.L(g, x + 4, cy + 34 + lv * 10, x - 28, cy + 30 + lv * 12, d, c)
		var _d2 = q.W
		var a = _d2[0]
		var b = _d2[1]
		var F = MConfig.WEAPON.carabina.lever
		if q.lever > 0:
			Hud.dial(g, cx - 44, cy + 48, 88, q.leverT / F, a / F, b / F, q.inLever)
		else:
			Hud.rhythm(g, cx, cy + 48, q)
	elif q.kind == "recortada":
		# dos cañones de frente
		var op = 1 if q.state == "open" else 0 if q.state == "closed" else 0.5
		var y = cy - 14 + op * 12
		for _d3 in [[0, -1], [1, 1]]:
			var i2 = _d3[0]
			var s2 = _d3[1]
			var a2 = x + s2 * 23
			MArtPixel.D(g, a2, y, 24, MArtPalette.PAL.ink)
			MArtPixel.D(g, a2, y, 22, S[2])
			MArtPixel.O(g, a2, y, 20, S[4], 3.6, 5.6, 2)
			MArtPixel.D(g, a2, y, 16, "#050203")
			var c2 = JS.at(q.ch, i2)
			if c2 != MRevolver.EMPTY:
				MArtPixel.D(g, a2, y, 14, MArtPalette.PAL.ember[2] if c2 == MRevolver.FINE else W[2] if c2 == MRevolver.SPENT else MArtPalette.PAL.crimson[2])
				MArtPixel.D(g, a2, y, 11, MArtPalette.PAL.ember[3] if c2 == MRevolver.FINE else W[1] if c2 == MRevolver.SPENT else MArtPalette.PAL.sand[3])
				MArtPixel.D(g, a2, y, 4, MArtPalette.PAL.ink if c2 == MRevolver.SPENT else MArtPalette.PAL.sand[1])
				if c2 == MRevolver.FINE:
					MArtPixel.star(g, "#ffffff", a2 + 5, y - 5, 1, 6, 4, i2)
		MArtPixel.R(g, x - 7, cy - 46, 14, 9, S[1])
		MArtPixel.R(g, x - 7, cy - 46, 14, 1, S[3])
		MArtPixel.P(g, W[2], [x - 34, cy + 22, x + 34, cy + 22, x + 26, cy + 40, x - 26, cy + 40])
		MArtPixel.L(g, x - 32, cy + 23, x + 32, cy + 23, 1, W[4])
		if op == 1:
			Hud.rhythm(g, cx, cy + 48, q)
		else:
			MArtPixel.R(g, x - 24, cy + 29, 48, 2, W[0])
	else:
		# peine vertical y cerrojo
		for i3 in range(1, q.cap):
			Hud.shell(g, x - 30 + i3 * 13, cy - 6, JS.at(q.ch, i3), 9, 30)
		MArtPixel.R(g, x - 50, cy - 42, 100, 24, MArtPalette.PAL.ink)
		MArtPixel.R(g, x - 48, cy - 40, 96, 20, S[2])
		MArtPixel.R(g, x - 48, cy - 40, 96, 1, S[4])
		MArtPixel.R(g, x - 30, cy - 36, 48, 13, MArtPalette.PAL.ink)
		var op2 = q.state == "open"
		var k = min(1, q.t / 0.08) * 26 if op2 else 0
		var c3 = JS.at(q.ch, 0)
		if c3 != MRevolver.EMPTY:
			var C = MArtPalette.PAL.ember if c3 == MRevolver.FINE else W if c3 == MRevolver.SPENT else MArtPalette.PAL.sand
			MArtPixel.R(g, x - 26, cy - 34, 34, 9, JS.at(C, 3 if c3 == MRevolver.FINE else 2))
			MArtPixel.R(g, x - 26, cy - 34, 34, 2, C[4])
			if c3 != MRevolver.SPENT:
				MArtPixel.P(g, "#ffffff" if c3 == MRevolver.FINE else MArtPalette.PAL.bone[2], [x + 8, cy - 34, x + 15, cy - 30, x + 8, cy - 25])
		MArtPixel.R(g, x - 34 - k, cy - 35, 14, 11, S[4])
		MArtPixel.L(g, x - 28 - k, cy - 30, x - 32 - k, cy - 12 - (30 if op2 else 0), 5, MArtPalette.PAL.ink)
		MArtPixel.L(g, x - 28 - k, cy - 30, x - 32 - k, cy - 12 - (30 if op2 else 0), 3, S[4])
		MArtPixel.D(g, x - 32 - k, cy - 11 - (32 if op2 else 0), 5, MArtPalette.PAL.ink)
		MArtPixel.D(g, x - 32 - k, cy - 11 - (32 if op2 else 0), 3, S[3])
		if q.clipT > 0:
			Hud.dial(g, cx - 44, cy + 48, 88, 1 - q.clipT / MConfig.WEAPON.fusil.clip, 0.96, 1)
		elif op2 and not q.busy:
			Hud.dial(g, cx - 44, cy + 48, 88, q.t / 0.5, q.W[0] / 0.5, JS.num(q.W[1]) / 0.5, q.inBolt)
		elif op2:
			Hud.rhythm(g, cx, cy + 48, q)

static func rhythm(g = null, cx = null, y = null, q = null):
	var full = q.seatEnd * 1.45
	if q.fumbleT > 0:
		MArtPixel.R(g, cx - 46, y - 2, 92, 11, MArtPalette.PAL.ink)
		MArtPixel.R(g, cx - 44, y, 88 * q.fumbleT / MConfig.CFG.gun.fumble, 7, MArtPalette.PAL.crimson[4])
	elif q.since < full:
		Hud.dial(g, cx - 44, y, 88, q.since / full, q.seatMin / full, q.seatEnd / full, q.inRhythm)


# --- Ojo Muerto: el reloj de bolsillo del ahorcado. Tapa cerrada, sin carga; abierta, listo; esfera roja, el tiempo corre al revés ---
static func eye(g = null, t = null, AH = null, AW = null):
	var v = MWorld.clamp(float(JS.num(Ojo.v)) / Ojo.max_, 0, 1)
	var min_ = float(MConfig.CFG.eye["min"]) / Ojo.max_
	var ok = JS.ge(Ojo.v, MConfig.CFG.eye["min"])
	var on = Ojo.on or Ojo.firing > 0
	var dt = Pintor.dt if Pintor.dt else 0.016
	var S = MArtPalette.PAL.steel
	var M = MArtPalette.PAL.sand
	Hud.no = max(0, (no if no else 0) - dt)
	Hud.lid = MWorld.approach(lid if lid != null else 0, 1 if ok or on else 0, dt * 5)
	if ok and not was and Juego.fighting:
		Sonido.play("uiReloj")
		Hud.ready = 0.5
	Hud.was = ok
	Hud.ready = max(0, (ready if ready else 0) - dt)
	Hud.spent = 0.4 if v < (pv if pv != null else v) else max(0, (spent if spent else 0) - dt)
	Hud.pv = v
	var x = floori(AW - 62 + (sin(t * 70) * 3 if no > 0 else 0) + 0.5)
	var y = AH - 56
	var r = 34
	var k = lid
	var a0 = -PI / 2.0
	var C = MArtPalette.PAL.crimson if on else MArtPalette.PAL.violet if ok else S
	if not watch:
		var _d = MArtPixel.mkCanvas(96, 112)
		var c = _d[0]
		var q = _d[1]
		MArtPixel.O(q, 48, 13, 8, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 7)
		MArtPixel.O(q, 48, 13, 8, M[2], 0, MArtPixel.TAU_, 3)
		MArtPixel.R(q, 41, 19, 14, 9, MArtPalette.PAL.ink)
		MArtPixel.R(q, 43, 20, 10, 7, M[2])
		for i in 3:
			MArtPixel.R(q, 44 + i * 3, 20, 1, 7, M[0])
		MArtPixel.D(q, 48, 64, 41, MArtPalette.PAL.ink)
		MArtPixel.D(q, 48, 64, 39, M[1])
		MArtPixel.D(q, 48, 63, 37, M[2])
		MArtPixel.O(q, 48, 64, 38, M[4], 3.7, 5.6, 2)
		MArtPixel.D(q, 48, 64, 33, MArtPalette.PAL.ink)
		Hud.watch = c
		var _d2 = MArtPixel.mkCanvas(84, 84)
		var d = _d2[0]
		var e = _d2[1]
		MArtPixel.D(e, 42, 42, 39, MArtPalette.PAL.ink)
		MArtPixel.D(e, 42, 42, 37, M[1])
		MArtPixel.D(e, 42, 41, 35, M[2])
		MArtPixel.O(e, 42, 42, 32, M[0], 0, MArtPixel.TAU_, 1)
		MArtPixel.O(e, 42, 42, 35, M[4], 3.7, 5.6, 2)
		for i2 in 24:
			var a = i2 * MArtPixel.TAU_ / 24.0
			MArtPixel.L(e, 42 + cos(a) * 26, 42 + sin(a) * 26, 42 + cos(a) * 30, 42 + sin(a) * 30, 1, M[0])
		MArtPixel.P(e, M[0], [19, 42, 31, 32, 53, 32, 65, 42, 53, 52, 31, 52])
		MArtPixel.P(e, M[3], [23, 42, 32, 35, 52, 35, 61, 42, 52, 49, 32, 49])
		MArtPixel.L(e, 32, 32, 38, 54, 2, M[0])
		MArtPixel.L(e, 52, 32, 46, 54, 2, M[0])
		MArtPixel.D(e, 42, 42, 6, M[0])
		Hud.cover = d
	# tapa levantada detrás del reloj
	if k > 0.02:
		var h = floori(84 * k * 0.42 + 0.5)
		var Y = y - 40 - h
		MArtPixel.P(g, MArtPalette.PAL.ink, [x - 30, y - 28, x - 26, Y, x + 26, Y, x + 30, y - 28])
		MArtPixel.P(g, M[1], [x - 27, y - 28, x - 23, Y + 3, x + 23, Y + 3, x + 27, y - 28])
		MArtPixel.P(g, M[0], [x - 22, y - 30, x - 19, Y + 7, x + 19, Y + 7, x + 22, y - 30])
	g.drawImage(watch, x - 48, y - 64)
	MArtPixel.D(g, x, y, r - 2, MArtPalette.PAL.crimson[0] if on else MArtPalette.PAL.bone[2] if ok else S[1])
	MArtPixel.D(g, x, y, r - 9, "#1a0508" if on else MArtPalette.PAL.bone[3] if ok else S[2])
	for i3 in 12:
		var a2 = i3 * MArtPixel.TAU_ / 12.0
		var u = 4 if i3 % 3 else 7
		MArtPixel.L(g, x + cos(a2) * (r - 10), y + sin(a2) * (r - 10), x + cos(a2) * (r - 10 - u), y + sin(a2) * (r - 10 - u), 1 if i3 % 3 else 2, MArtPalette.PAL.crimson[4] if on else MArtPalette.PAL.ink)
	MArtPixel.O(g, x, y, r - 5, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 6)
	if v > 0.01:
		MArtPixel.O(g, x, y, r - 5, C[2], a0, a0 + v * MArtPixel.TAU_, 5)
		MArtPixel.O(g, x, y, r - 4, C[4], a0, a0 + v * MArtPixel.TAU_, 2)
	var a3 = a0 + min_ * MArtPixel.TAU_
	MArtPixel.L(g, x + cos(a3) * (r - 11), y + sin(a3) * (r - 11), x + cos(a3) * (r + 2), y + sin(a3) * (r + 2), 3, MArtPalette.PAL.ink)
	MArtPixel.L(g, x + cos(a3) * (r - 9), y + sin(a3) * (r - 9), x + cos(a3) * r, y + sin(a3) * r, 1, "#ffffff")
	var a4 = a0 + v * MArtPixel.TAU_
	var b = -t * 9 if on else a0 if ok else a0 + floori(t * 2) * MArtPixel.TAU_ / 24.0
	var ink = MArtPalette.PAL.ember[4] if on else MArtPalette.PAL.ink
	MArtPixel.L(g, x, y, x + cos(b) * 13, y + sin(b) * 13, 2, ink)
	MArtPixel.L(g, x - cos(a4) * 4, y - sin(a4) * 4, x + cos(a4) * 19, y + sin(a4) * 19, 3, ink)
	MArtPixel.D(g, x, y, 3, MArtPalette.PAL.crimson[4] if on else M[1])
	if on:
		var n = Juego.player.gun.loaded
		var m = Ojo.marks.size()
		for i4 in range(max(n, m)):
			var a5 = -2.6 + i4 * 0.36
			MArtPixel.D(g, x + cos(a5) * (r + 15), y + sin(a5) * (r + 15), 5, MArtPalette.PAL.ink)
			MArtPixel.D(g, x + cos(a5) * (r + 15), y + sin(a5) * (r + 15), 3, MArtPalette.PAL.crimson[4] if i4 < m else MArtPalette.PAL.steel[2])
	if k < 0.98:
		var h2 = floori(84 * (1 - k) + 0.5)
		g.drawImage(cover, 0, 0, 84, 84, x - 42, y - 42, 84, h2)
		if h2 > 70 and v > 0:
			MArtPixel.O(g, x, y, r + 5, MArtPalette.PAL.ink, a0, a0 + v / min_ * MArtPixel.TAU_, 5)
			MArtPixel.O(g, x, y, r + 5, S[4], a0, a0 + MWorld.clamp(v / min_, 0, 1) * MArtPixel.TAU_, 2)
	if no > 0:
		MArtPixel.O(g, x, y, r + 8, MArtPalette.PAL.crimson[4], 0, MArtPixel.TAU_, 3)
	if ready > 0:
		MArtPixel.star(g, MArtPalette.PAL.violet[4], x + 24, y - 26, 2, 6 + ready * 20, 4, 0)
	if not on and ok:
		var c2 = Rotulos.dame(Teclas.label("KeyV"), 16, MArtPalette.PAL.bone[4], { th = 2 })
		g.drawImage(c2, x - 46 - c2.width, y + 12)

static func reticle(g = null, t = null, w = null, h = null):
	# con el Ojo abierto, la pantalla es la esfera: escuadras grabadas y segundero
	if not Ojo.on and not Ojo.firing > 0:
		return
	var m = 16
	var C = MArtPalette.PAL.crimson[4]
	var n = floori(w / 26.0 + 0.5)
	var v = MWorld.clamp(float(JS.num(Ojo.v)) / Ojo.max_, 0, 1)
	var at = -1 if VFX.calm else floori(t * 24) % n
	for _d in [[m, m, 1, 1], [w - m, m, -1, 1], [m, h - m, 1, -1], [w - m, h - m, -1, -1]]:
		var x = _d[0]
		var y = _d[1]
		var u = _d[2]
		var k = _d[3]
		for _d2 in [[MArtPalette.PAL.ink, 7], [C, 3]]:
			var c = _d2[0]
			var d = _d2[1]
			MArtPixel.L(g, x, y, x + 70 * u, y, d, c)
			MArtPixel.L(g, x, y, x, y + 70 * k, d, c)
		MArtPixel.O(g, x + 20 * u, y + 20 * k, 9, C, 0, MArtPixel.TAU_, 1)
		MArtPixel.L(g, x + 6 * u, y + 20 * k, x + 34 * u, y + 20 * k, 1, C)
		MArtPixel.L(g, x + 20 * u, y + 6 * k, x + 20 * u, y + 34 * k, 1, C)
	for i in range(4, n - 3):
		var x2 = float(i * w) / n
		var len_ = 6 if i % 5 else 12
		var lit = abs(float(i) / n - 0.5) * 2 < v
		for _d3 in [[m - 4, 1], [h - m + 4, -1]]:
			var y2 = _d3[0]
			var k2 = _d3[1]
			MArtPixel.R(g, x2, y2 if k2 > 0 else y2 - len_, 4 if i == at else 2, len_, "#ffffff" if i == at else C if lit else MArtPalette.PAL.crimson[1])

static func show(w = null, h = null):
	# con el HUD ampliado se dibuja al final, directamente sobre la ventana: así no pierde nitidez
	if Vista.hud != 1: Hud.over = [floori(w / Vista.hud + 0.5), floori(h / Vista.hud + 0.5)]
	else: _pinta(Vista.G, w, h)

static func sign_(o = null):
	# qué dibujo, color y altura le tocan a esto ahora mismo
	var _d = SIGN.get(o.get("k")) if SIGN.get(o.get("k")) != null else SIGN.get("spot")
	var ic = JS.at(_d, 0)
	var tone = JS.at(_d, 1)
	var y = JS.at(_d, 2)
	if o.get("k") == "lock" and Campana.has_(JS.at(o.get("arg"), 0)):
		return ["llave", "bronce", y]
	if o.get("k") == "npc":
		var L = MDataGente.NPC.get(o.get("id")).get("look")
		return ["mano" if L.get("dog") else ic, "bronce" if Vecinos.news(o.get("id")) else tone, 62 if L.get("child") or L.get("dog") else y]
	if o.get("k") == "spot" and JS.prueba(JS.re("^q_|^b_", ""), o.get("id")):
		return ["mano", "bronce", y]
	return [ic, tone, y]

static func todo(o = null):
	var _t = Campana.active(o)
	return (Vecinos.news(o.get("id")) and not MDataGente.NPC.get(o.get("id")).get("mute") if o.get("k") == "npc" else not Campana.S.get("docs").has(o.get("id")) if o.get("k") == "doc" else ["chest", "lever", "lock", "item", "spot"].has(o.get("k"))) if _t else _t

static func world(g = null, cam = null, w = null, h = null):
	if not marks or Juego.fighting or Ojo.on or not Mundo.objs != null:
		return
	var p = Juego.player
	for o in Mundo.objs:
		if JS.eq(o, Campana.near) or not Hud.todo(o):
			continue
		var d = JS.hypot(o.get("x", NAN) - p.x, o.get("y", NAN) - p.y)
		if d > 230 or not Mundo.sees(p.x, p.y - 16, o.get("x"), o.get("y", NAN) - 12):
			continue
		var _d = Hud.sign_(o)
		var ic = _d[0]
		var tone = _d[1]
		var up = _d[2]
		var x = floori(o.get("x", NAN) * MArtPixel.A - cam.get("x", NAN) + 0.5)
		var y = floori(o.get("y", NAN) * MArtPixel.A - cam.get("y", NAN) - JS.num(up) + (0 if VFX.calm else sin(Juego.time * 2.4 + o.get("x", NAN)) * 2) + 0.5)
		if x < 0 or x > w or y < 10 or y > h:
			continue
		g.globalAlpha = MWorld.clamp((230 - d) / 90.0, 0, 0.85)
		g.drawImage(Iconos.outlined(ic, tone), x - 13, y - 13)
		g.globalAlpha = 1

static func foe(g = null, t = null, AH = null, AW = null):
	# el jefe
	var B = boss
	if not B != null or B.get("e").dead:
		return
	var W = min(560, AW - 220)
	var X = floori((AW - W) / 2.0 + 0.5)
	var Y = 66 if AH - 116 > 200 else 40
	var k = MWorld.clamp(float(B.get("e").hp) / B.get("e").maxHp, 0, 1)
	B.v = min(1, B.get("v", NAN) + 0.02)
	B.s = max(k, B.get("s", 1) - 0.004)
	var q = min(B.get("v", NAN), k)
	MArtPixel.P(g, MArtPalette.PAL.ink, [X - 12, Y + 6, X - 2, Y - 5, X + W + 2, Y - 5, X + W + 12, Y + 6, X + W + 2, Y + 17, X - 2, Y + 17])
	MArtPixel.R(g, X, Y, W, 12, MArtPalette.PAL.crimson[0])
	MArtPixel.R(g, X, Y, W * min(B.get("v", NAN), B.get("s", NAN)), 12, MArtPalette.PAL.bone[3])
	MArtPixel.R(g, X, Y, W * q, 12, MArtPalette.PAL.crimson[3])
	MArtPixel.R(g, X, Y + 1, W * q, 2, MArtPalette.PAL.crimson[4])
	MArtPixel.R(g, X, Y + 8, W * q, 4, MArtPalette.PAL.crimson[2])
	var _t = { cuervo = [0.55], horror = [0.66, 0.33], custodio = [0.7, 0.35], ventura = [0.65, 0.3] }.get(JS.k(B.get("e").kind))
	for m in _t if _t != null else MBossSeis.SCORE.get(JS.k(B.get("e").kind)).get("at"):
		MArtPixel.R(g, X + W * m - 1, Y - 3, 3, 18, MArtPalette.PAL.ink)
		MArtPixel.star(g, MArtPalette.PAL.ember[3], X + W * m, Y + 6, 2, 6, 4, 1)
	var c = Rotulos.dame(B.get("name"), 24, MArtPalette.PAL.bone[4], { low = MArtPalette.PAL.sand[3], th = 2 })
	g.drawImage(c, floori((AW - c.width) / 2.0 + 0.5), Y - 36)

static func crosshair(g = null, t = null):
	# las seis cámaras también se leen junto a la mira
	if Juego.player.gun.kind != "revolver":
		return Hud.cross2(g, t)
	var q = Juego.player.gun
	var k = JS.num(Vista.dpr) / Vista.s * MArtPixel.A
	var x = floori(Entrada.mx * k + 0.5)
	var y = floori(Entrada.my * k + 0.5)
	var open = q.state != "closed"
	var r = 22 if open else 16
	var hot = q.inRhythm and q.loaded < 6
	MArtPixel.R(g, x - 2, y - 2, 5, 5, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 1, y - 1, 3, 3, "#ffffff")
	for i in 6:
		var a = i * MArtPixel.TAU_ / 6.0 - PI / 2.0
		var c = JS.at(q.ch, JS.mod(q.idx + i, 6))
		var px = x + cos(a) * r
		var py = y + sin(a) * r
		MArtPixel.D(g, px, py, 4, MArtPalette.PAL.ink)
		if c == MRevolver.EMPTY:
			MArtPixel.O(g, px, py, 2, "#ffffff" if hot else MArtPalette.PAL.steel[2])
		else:
			MArtPixel.D(g, px, py, 2 if c == MRevolver.SPENT else 2.5, MArtPalette.PAL.ember[3] if c == MRevolver.LIVE else "#ffffff" if c == MRevolver.FINE else MArtPalette.PAL.wood[3])
	if q.fumbleT > 0:
		MArtPixel.O(g, x, y, 30, MArtPalette.PAL.crimson[4], 0, MArtPixel.TAU_, 2)
	elif hot:
		MArtPixel.O(g, x, y, 30, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 4)
		MArtPixel.O(g, x + 1, y + 1, 30, MArtPalette.PAL.ember[3], 0, MArtPixel.TAU_, 2)

static func cross2(g = null, t = null):
	# mira de las armas largas: munición en arco y tempo del mecanismo
	var q = Juego.player.gun
	var k = JS.num(Vista.dpr) / Vista.s * MArtPixel.A
	var x = floori(Entrada.mx * k + 0.5)
	var y = floori(Entrada.my * k + 0.5)
	var hot = q.inLever or q.inRhythm and q.loaded < q.cap if q.kind == "carabina" else q.inBolt and not q.busy or q.inRhythm and q.busy if q.kind == "fusil" else q.inRhythm and q.loaded < 2 and q.state == "open"
	if q.kind == "recortada":
		for i in 4:
			MArtPixel.O(g, x, y, 20, MArtPalette.PAL.ink, i * 1.571 + 0.4, i * 1.571 + 1.17, 4)
			MArtPixel.O(g, x, y, 20, "#ffffff", i * 1.571 + 0.45, i * 1.571 + 1.12, 2)
	else:
		for _d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
			var a = _d[0]
			var b = _d[1]
			var n = 16 if q.kind == "fusil" else 11
			MArtPixel.L(g, x + a * 5, y + b * 5, x + a * n, y + b * n, 4, MArtPalette.PAL.ink)
			MArtPixel.L(g, x + a * 6, y + b * 6, x + a * (n - 1), y + b * (n - 1), 2, "#ffffff")
	MArtPixel.R(g, x - 2, y - 2, 5, 5, MArtPalette.PAL.ink)
	MArtPixel.R(g, x - 1, y - 1, 3, 3, "#ffffff")
	var n2 = q.cap
	for i2 in n2:
		var c = JS.at(q.ch, i2)
		var px = x + (i2 - (n2 - 1) / 2.0) * 7
		var py = y + 30
		MArtPixel.R(g, px - 3, py - 4, 6, 9, MArtPalette.PAL.ink)
		MArtPixel.R(g, px - 2, py - 3, 4, 7, MArtPalette.PAL.ember[3] if c == MRevolver.LIVE else "#ffffff" if c == MRevolver.FINE else MArtPalette.PAL.wood[3] if c == MRevolver.SPENT else MArtPalette.PAL.steel[1])
	if q.fumbleT > 0:
		MArtPixel.O(g, x, y, 26, MArtPalette.PAL.crimson[4], 0, MArtPixel.TAU_, 2)
	elif hot:
		MArtPixel.O(g, x, y, 25, MArtPalette.PAL.ink, 0, MArtPixel.TAU_, 4)
		MArtPixel.O(g, x + 1, y + 1, 25, MArtPalette.PAL.ember[3], 0, MArtPixel.TAU_, 2)

static func markers(g = null, cam = null, w = null, h = null):
	# los últimos enemigos fuera de pantalla se señalan en el borde
	if not Juego.fighting or Juego.queue.size() or Juego.enemies.size() > 4:
		return
	for e in Juego.enemies:
		var x = e.x * MArtPixel.A - cam.get("x", NAN)
		var y = (e.y - e.h / 2.0) * MArtPixel.A - cam.get("y", NAN)
		if x > 0 and x < w and y > 0 and y < h:
			continue
		var px = MWorld.clamp(x, 24, w - 24)
		var py = MWorld.clamp(y, 60, h - 160)
		var a = atan2(y - py, x - px)
		MArtPixel.P(g, MArtPalette.PAL.ink, MArtPixel.spin([20, 0, 0, -11, 0, 11], a, px, py))
		MArtPixel.D(g, px, py, 10, MArtPalette.PAL.ink)
		MArtPixel.D(g, px, py, 7, MArtPalette.PAL.bone[3])
		MArtPixel.R(g, px - 4, py - 2, 3, 4, MArtPalette.PAL.ink)
		MArtPixel.R(g, px + 2, py - 2, 3, 4, MArtPalette.PAL.ink)
		MArtPixel.P(g, MArtPalette.PAL.crimson[4], MArtPixel.spin([17, 0, 10, -5, 10, 5], a, px, py))

static func encima() -> void:
	var g := Vista.screenG
	g.save()
	g.setTransform(float(Vista.cv.width) / over[0], 0, 0, float(Vista.cv.height) / over[1], 0, 0)
	_pinta(g, over[0], over[1])
	g.restore()

static func _pinta(g: LienzoPantalla, w: int, h: int) -> void:
	var p = Juego.player
	var t = Juego.time
	Hud.reticle(g, t, w, h)
	if Tactil.on:
		Tactil.hud(g, t, w, h)
		return
	_reusa(g, &"arma", _datos_arma(p, t, h), func(): Hud.gun(g, t, h, w))
	_reusa(g, &"salud", _datos_salud(p, h), func(): Hud.vitals(g, p, h, Juego.camp))
	Hud.effects(g, p, h)
	if Juego.camp:
		_reusa(g, &"reloj", _datos_reloj(t, w, h), func(): Hud.eye(g, t, h, w))
		Hud.foe(g, t, h, w)

## Dibuja una pieza, o reutiliza la del fotograma anterior si nada de lo que enseña ha cambiado (datos = null: se está moviendo)
static func _reusa(g: LienzoPantalla, n: StringName, datos, f: Callable) -> void:
	if datos == null: f.call()
	elif not g.bloque(n, datos):
		f.call()
		g.cierra()

static func _datos_arma(p, t: float, h: int):
	var q = p.gun
	if q.state != "closed" or p.embargo != null or q.ejectT > 0 or q.fumbleT > 0 or absf(jolt if jolt else 0.0) > 0.01: return null
	if q.kind == "revolver":
		var d := fposmod(-q.idx * TAU / 6.0 - (rot if rot != null else 99.0) + PI, TAU) - PI
		if absf(d) > 0.002 or absf(off if off != null else 9.0) > 0.4: return null
	elif q.lever > 0 or q.clipT > 0 or q.since < q.seatEnd * 1.45: return null
	return [q.kind, q.ch.duplicate(), q.cap, floori(p.kick * 7 + 0.5), q.cool > 0.1, h, floori(t * 3) if MRevolver.FINE in q.ch else 0]

static func _datos_salud(p, h: int):
	if hp == null or absf(hp - p.hp) > 0.05 or p.dashes != floorf(p.dashes): return null
	return [p.hp, p.maxHp, p.dashes, p.maxDash, h, numbers, floori(maxf(0, sin(Juego.time * 7)) * 2 + 0.5) if p.hp < 30 and not VFX.calm else 0, [Campana.maxFlasks, Campana.S.get("flasks")] if Juego.camp else null]

static func _datos_reloj(t: float, w: int, h: int):
	var ok: bool = JS.ge(Ojo.v, MConfig.CFG.eye["min"])
	var v := clampf(float(JS.num(Ojo.v)) / Ojo.max_, 0, 1)
	if Ojo.on or Ojo.firing > 0 or no != 0 or ready != 0 or spent != 0 or pv != v or was != ok or lid != (1 if ok else 0): return null
	return [v, ok, 0 if ok else floori(t * 2), w, h, Teclas.label("KeyV") if ok else ""]
