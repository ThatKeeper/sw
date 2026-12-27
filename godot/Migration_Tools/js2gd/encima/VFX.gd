static func cones(c = null, f = null, x = null, y = null, w = null, h = null, n = null):
	var W: int = c.W
	var H: int = c.H
	var m: float = JS.hypot(w, h) + 100
	var s = MArtPixel.seeded(f.seed * 100 + n)
	var g: Lienzo = c.q
	g.clearRect(0, 0, W, H)
	for i in 44:
		var a: float = i / 44.0 * TAU + s.call() * 0.12
		var d: float = h * (0.4 + s.call() * 0.22)
		var q: float = 0.008 + s.call() * 0.02
		MArtPixel.P(g, f.col, [x + cos(a) * d, y + sin(a) * d, x + cos(a - q) * m, y + sin(a - q) * m, x + cos(a + q) * m, y + sin(a + q) * m])

