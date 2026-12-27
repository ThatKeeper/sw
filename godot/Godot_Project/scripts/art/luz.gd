class_name Luz
extends RefCounted
## Luz por efectos individuales, sin filtros de pantalla completa.
## reveal(): muestra la copia iluminada del decorado a través de un círculo tramado (disparos, faroles, balas).
## halo(): resplandor aditivo para faroles y energía sobrenatural.
# «Light» en js/art/light.js

static var masks = {}
static var halos = {}
static var flashes = []
static var tmp


static func _arranca():
	pass


static func disc(r = null, col = null):
	# círculo con caída en bandas y trama, para que la luz también sea pixel art
	var key := str(r) + str(col)
	var m: Dictionary = halos if col else masks
	if m.has(key): return m[key]
	var R := int(r)
	var W := ceili(r * 2)
	var k := Color.html(col) if col else Color.WHITE
	var B: Array = MArtScenery.BAYER
	var c := Hornos.lamina(W, W, func(y: int) -> PackedByteArray:
		var d := PackedByteArray()
		d.resize(W * 4)
		for x in W:
			var v: float = 1.0 - sqrt((x - R) * (x - R) + (y - R) * (y - R)) / r
			if v <= 0.0: continue
			d[x * 4] = k.r8
			d[x * 4 + 1] = k.g8
			d[x * 4 + 2] = k.b8
			d[x * 4 + 3] = int(mini(4, floori(v * 5 + B[(y & 3) * 4 + (x & 3)] / 16.0)) / 4.0 * 255)
		return d)
	m[key] = c
	return c

static func reveal(g = null, x = null, y = null, r = null, k = null):
	r = maxi(16, floori(r / 16.0 + 0.5) * 16)
	if r <= 256: g.asoma(Scenery.lit, floori(x - r + 0.5), floori(y - r + 0.5), r, k)

static func halo(g = null, x = null, y = null, r = null, col = null, k = null):
	g.globalCompositeOperation = "lighter"
	g.globalAlpha = k
	g.drawImage(Luz.disc(r, col), floori(x - r + 0.5), floori(y - r + 0.5))
	g.globalAlpha = 1
	g.globalCompositeOperation = "source-over"

static func flash(x = null, y = null, r = null, life = 0.09, col = null):
	if life == null:
		life = 0.09
	if MArtPalette.ART.flash:
		flashes.append({"x": x * MArtPixel.A, "y": y * MArtPixel.A, "r": r, "life": life, "max": life, "col": col})

static func update(dt = null):
	for f in flashes:
		f.life = f.get("life") - dt
	Luz.flashes = flashes.filter(func(f2 = null): return f2.get("life", NAN) > 0)

static func draw(g = null, t = null, inside = null):
	# sobre el decorado y por debajo de los personajes
	if MArtPalette.ART.get("halos") == false:
		return
	for k in JS.lista(Scenery.lamps):
		var x = JS.num(JS.mas(JS.g(k, "x"), JS.g(k, "dx") if JS.t(JS.g(k, "dx")) else 0)) * MArtPixel.A
		var y = JS.num(JS.mas(JS.g(k, "y"), JS.g(k, "dy") if JS.t(JS.g(k, "dy")) else 0)) * MArtPixel.A
		var z = Anomalias.lampara(k, t)
		var f = JS.at(z, 0) if z != null else 1
		if inside.call(x, y, 60):
			Luz.halo(g, x, y, 32 + floori(JS.num(JS.g(k, "r")) / 32.0 + 0.5) * 8 if JS.t(JS.g(k, "r")) else 40, JS.g(k, "col") if JS.t(JS.g(k, "col")) else MArtPalette.PAL.ember[1], (0.34 + sin(t * 9 + JS.num(JS.g(k, "i")) * 3) * 0.05 + sin(JS.num(JS.mas(t * 23, JS.g(k, "i")))) * 0.04) * JS.num(f))
	for b in Juego.shots:
		if not b.get("wave") and b.get("kind") != "spike" and b.get("kind") != "pillar" and inside.call(b.get("x", NAN) * MArtPixel.A, b.get("y", NAN) * MArtPixel.A, 60):
			Luz.halo(g, b.get("x", NAN) * MArtPixel.A, b.get("y", NAN) * MArtPixel.A, 32, MArtPalette.PAL.ember[1] if b.get("mine") or b.get("kind") and b.get("kind") != "acid" else "#3d4a1e" if b.get("kind") else MArtPalette.PAL.violet[2], 0.6)
	for _d in Decor.glows if Decor.glows != null else []:
		var x2 = _d[0]
		var y2 = _d[1]
		var r = _d[2]
		var c = _d[3]
		if inside.call(x2, y2, 120):
			Luz.halo(g, x2, y2, min(128, floori(r / 8.0 + 0.5) * 8), c, 0.4 + sin(t * 2.3 + x2) * 0.06)
	for _d2 in Decor.fires if Decor.fires != null else []:
		var x3 = _d2[0]
		var y3 = _d2[1]
		if inside.call(x3, y3, 100):
			Luz.halo(g, x3, y3 - 16, 80, MArtPalette.PAL.ember[1], 0.45 + sin(t * 13 + x3) * 0.07)
	for s in Juego.souls:
		if inside.call(s.get("x", NAN) * MArtPixel.A, s.get("y", NAN) * MArtPixel.A, 40):
			Luz.halo(g, s.get("x", NAN) * MArtPixel.A, s.get("y", NAN) * MArtPixel.A, 24, MArtPalette.PAL.ember[1], 0.45)
	for f2 in flashes:
		Luz.reveal(g, f2.get("x"), f2.get("y"), f2.get("r", NAN) * (0.7 + 0.3 * f2.get("life", NAN) / f2.get("max", NAN)), min(1, f2.get("life", NAN) / f2.get("max", NAN) * 1.3) * MArtPalette.ART.flash * Perfiles.power)

## Cómo se enciende el decorado bajo un farol: sobreexponer con un color (color-dodge) y sumarle otro. Por canal: mín(1, v · x + suma)
static func brillo(a, b) -> Array:
	var c := Color.html(a)
	var d := Color.html(b)
	return [Vector3(1.0 / (1.0 - c.r), 1.0 / (1.0 - c.g), 1.0 / (1.0 - c.b)), Vector3(d.r, d.g, d.b)]
