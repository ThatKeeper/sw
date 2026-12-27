class_name Pistas
extends RefCounted
## Lo que se oye, también a la vista: rótulos de sonido y flechas hacia lo que suena fuera de la pantalla.
static var captions = false
static var arrows = false
static var pings: Array = []
static var _ultimo := ""
static var _cuando := 0
static var on := { "bell": "Suena una campana", "gate": "Una reja se mueve", "crack": "La roca se parte", "warn": "Alguien prepara un ataque", "boom": "Explosión", "slam": "Golpe pesado", "rise": "Algo sale de la tierra", "grito": "Un grito", "parry": "Bala devuelta", "ojo": "El mundo se frena", "ojofin": "El mundo vuelve a su paso", "tos": "Toses: hay gas", "cadena": "Cadenas", "cava": "Algo cava", "coro": "Voces cantando", "palanca": "Un mecanismo", "puerta": "Una puerta", "cofre": "Un cofre se abre" }

static func caption(t: String) -> void:
	var ya := Time.get_ticks_msec()
	if t == _ultimo and ya - _cuando < 1800: return
	_ultimo = t
	_cuando = ya
	var b := Dom.getElementById("caption")
	b.textContent = "[" + Idioma.t(t) + "]"
	b.classList.remove("on")
	b.reinicia = true
	b.classList.add("on")

static func ping(x, y) -> void:
	if Juego.mode != "play": return
	var sx: float = x - Juego.cam.x
	var sy: float = y - Juego.cam.y
	if sx > 0 and sx < Vista.w and sy > 0 and sy < Vista.h: return
	for q in pings:
		if Vector2(q.x - x, q.y - y).length() < 70:
			q.x = x
			q.y = y
			q.t = 0.9
			return
	if pings.size() < 6: pings.append({ x = x, y = y, t = 0.9 })

static func draw(g, cam, w, h, dt) -> void:
	for p in pings: p.t -= dt
	pings = pings.filter(func(p): return p.t > 0)
	for p in pings:
		var x: float = p.x * MArtPixel.A - cam.x
		var y: float = p.y * MArtPixel.A - cam.y
		var px := clampf(x, 30, w - 30)
		var py := clampf(y, 50, h - 50)
		var a := atan2(y - py, x - px)
		g.globalAlpha = minf(1, p.t * 2)
		for i in 3:
			MArtPixel.O(g, px, py, 7 + i * 6, MArtPalette.PAL.ink, a - 0.6, a + 0.6, 4)
			MArtPixel.O(g, px, py, 7 + i * 6, MArtPalette.PAL.ember[2 if i else 4], a - 0.55, a + 0.55, 2)
		g.globalAlpha = 1.0
