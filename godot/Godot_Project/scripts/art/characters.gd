class_name MArtCharacters
extends RefCounted
## Personajes: ilustración gótica resuelta en píxeles. Todo se dibuja mirando a la derecha, pies en (0, 0),
## en píxeles de arte. Cada pose se hornea una vez; el estado del juego solo elige qué fotograma mostrar.
## Zancada: al avanzar la fase, el pie apoyado retrocede con el suelo (+len a -len) y vuelve por el aire hacia delante
# Procede de js/art/characters.js

# Poses de las mañas: [pie delantero, pie trasero, inclinación, cuánto baja el hombro, vuelo del faldón] por fotograma.
# Con sway negativo el cuerpo va hacia atrás: se dibuja la misma pose del revés
static var MANAS


static func _arranca():
	MANAS = {
		boost = [[[13, -14], [-17, -3], 8, 1, -8], [[17, -11], [-20, -5], 9, 2, -11], [[12, -8], [-14, -6], 6, 1, -8]],
		wave = [[[20, -5], [-22, -3], 13, 8, -8], [[22, -8], [-25, -7], 12, 6, -13], [[15, -9], [-17, -7], 8, 3, -10]],
		slide = [[[25, -3], [13, 0], -12, 17, 2], [[26, -2], [14, 0], -11, 18, 4]],
		kick = [[[21, -13], [16, -5], -10, 3, 2], [[13, -17], [5, -12], -4, -1, 8], [[7, -9], [-9, -4], 3, 0, -4]],
		dive = [[[9, -13], [-4, -17], 2, -1, -22], [[8, -12], [-5, -16], 2, -1, -26]],
		slam = [[[17, 0], [-16, 0], 5, 16, -16], [[16, 0], [-15, 0], 4, 14, -9], [[13, 0], [-12, 0], 2, 8, -2]],
		stomp = [[[4, 1], [-3, 1], 1, -2, 6], [[9, -14], [-2, -15], 3, 1, 9]], ram = [[[15, -3], [-19, 0], 15, 7, -8], [[18, 0], [-22, 0], 16, 8, -11]],
		back = [[[17, -9], [9, -3], -11, 2, 4], [[14, -12], [4, -5], -8, 0, 8]],
	 }
	Forastero._arranca()
	Foes._arranca()


static func step(ph = null, len_ = null, up = null):
	return [cos(ph) * len_, -max(0, -sin(ph)) * up]

static func bootShape(g = null, x = null, y = null, c = null, hi = null, spur = false):
	if spur == null:
		spur = false
	MArtPixel.P(g, c, [x - 4, y - 8, x + 2, y - 8, x + 3, y - 4, x + 8, y - 2, x + 8, y, x - 4, y])
	MArtPixel.R(g, x - 4, y - 8, 7, 2, hi)
	MArtPixel.R(g, x - 4, y - 1, 3, 1, MArtPalette.PAL.ink)
	if spur:
		MArtPixel.R(g, x - 7, y - 4, 3, 1, MArtPalette.PAL.steel[4])
		MArtPixel.R(g, x - 7, y - 5, 1, 3, MArtPalette.PAL.steel[4])

static func thinLeg(g = null, hx = null, hy = null, _p = null, l = null, c = null, c2 = null, bt = null, bh = null, w = 6, spur = false):
	var fx = JS.at(_p, 0)
	var fy = JS.at(_p, 1)
	if w == null:
		w = 6
	if spur == null:
		spur = false
	var _d = MArtPixel.joint(hx, hy, fx, fy - 6, l, 1)
	var kx = _d[0]
	var ky = _d[1]
	MArtPixel.limb(g, c, hx, hy, w + 1, kx, ky, w - 1)
	MArtPixel.limb(g, c2, kx, ky, w - 1, fx - 1, fy - 6, w - 2)
	bootShape(g, fx, fy, bt, bh, spur)

# Bajo rasgado: devuelve puntos en zigzag de (x0,y0) a (x1,y1)
static func rag(x0 = null, y0 = null, x1 = null, y1 = null, n = null, amp = null, ph = 0):
	if ph == null:
		ph = 0
	var p = []
	for i in range(n + 1):
		var t = float(i) / n
		p.append_array([x0 + (x1 - x0) * t, JS.mas(JS.mas(JS.mas(y0, (JS.num(y1) - JS.num(y0)) * t), amp if i % 2 else -amp * 0.4), sin(ph + i * 1.7) * 1.6)])
	return p

