class_name Pintor
extends RefCounted
## Composición del fotograma: decide el orden de las capas, el escalado y el registro visual
## (exploración / combate). El dibujo de cada cosa vive en js/art/.
# «Render» en js/render.js

static var mood = 0
static var t = 0
static var motes = []
static var v
static var dt
static var sky
static var skyKey
static var skies
static var edge
static var todo


static func _arranca():
	v = Actors.v


static func boot():
	Scenery.layers()
	Scenery.world()
	Pintor.resize()

static func resize():
	Vista.dpr = Dom.devicePixelRatio * Vista.res
	var dpr = Vista.dpr
	var dw = floori(Dom.innerWidth * dpr + 0.5)
	var dh = floori(Dom.innerHeight * dpr + 0.5)
	var css = Vista.cv.style
	Vista.s = max(2, floori(min(dw / 470.0, dh / 262.0) + 0.5))
	Vista.w = max(1, ceili(dw / Vista.s))
	Vista.h = max(1, ceili(dh / Vista.s))
	Vista.artC.width = Vista.w * MArtPixel.A
	var w = Vista.artC.width
	Vista.artC.height = Vista.h * MArtPixel.A
	var h = Vista.artC.height
	Vista.G.imageSmoothingEnabled = false
	# Escala entera cuando se puede. Si toca media escala (por ejemplo x1,5) se amplía al entero siguiente
	# sin suavizar y el navegador reduce el resultado: bordes limpios en vez de píxeles desiguales.
	# En el móvil amplía la propia pantalla, que no cuesta nada
	var k = 1 if Tactil.on else ceili(Vista.s / MArtPixel.A)
	Vista.cv.width = w * k
	Vista.cv.height = h * k
	Vista.screenG.imageSmoothingEnabled = false
	css.width = JS.s(Vista.w * Vista.s / dpr) + "px"
	css.height = JS.s(Vista.h * Vista.s / dpr) + "px"
	css.imageRendering = "auto" if fmod(Vista.s, MArtPixel.A) or Vista.res < 1 else "pixelated"
	Dom.documentElement.style.setProperty("--px", JS.s(Vista.s / dpr) + "px")
	Dom.documentElement.style.setProperty("--hp", JS.s(Vista.s / dpr / MArtPixel.A * Vista.hud) + "px")
	Fogata.resize()
	Pintor.skies = {}
	Pintor.skyFor(skyKey if skyKey else null)
	Pintor.edge = [Pintor.makeEdge(MArtPalette.PAL.ink, MArtPalette.ART.vignette), Pintor.makeEdge(MArtPalette.PAL.crimson[2], 0.1)]
	Pintor.motes = JS.hazte(MArtPalette.ART.dust, func(): return { x = MArtPixel.vr.call() * w, y = MArtPixel.vr.call() * h, z = MArtPixel.vrnd(0.3, 1.1), p = MArtPixel.vr.call() * 9 })


# Cielo de cada ambiente, en caché; bajo tierra basta con un fondo liso
static func skyFor(key = null):
	Pintor.skyKey = key
	var B = MDataBiomas.BIOME.get(JS.k(key)) if key else null
	var w = Vista.artC.width
	var h = Vista.artC.height
	var _t = B.get("sky") if B != null else B
	var _t2 = Campana.S if _t else _t
	var dawn = Campana.one("fin_alba") if JS.t(_t2) else _t2
	var id = "alba" if dawn else (key if B.get("sky") else "") if B != null else "base"
	if not id:
		Pintor.sky = null
		return
	var _f_bake = func():
		return [
			Scenery.sky(w, h, ["#2a1a2c", "#4a2a3a", "#7a3f42", "#ab5f45", "#d58a52", "#eeb36a", "#f7d695", "#fff0c4"], 0, true),
			Scenery.sky(w, h, MArtPalette.PAL.skyFight, 0.55),
		] if dawn else [
			Scenery.sky(w, h, B.get("calm") if B != null else MArtPalette.PAL.skyCalm, 0),
			Scenery.sky(w, h, B.get("fight") if B != null else MArtPalette.PAL.skyFight, 0.55),
		]
	var bake = _f_bake
	var _t3 = skies.get(JS.k(id))
	if not _t3 != null:
		skies[JS.k(id)] = bake.call()
		_t3 = skies.get(JS.k(id))
	Pintor.sky = _t3

static func makeEdge(col = null, size = null):
	# viñeta de tinta con borde de pincel irregular
	var w: int = Vista.artC.width
	var h: int = Vista.artC.height
	var k := Color.html(col)
	var tono := PackedByteArray([k.r8, k.g8, k.b8, 255]).decode_s32(0)
	var m: float = h * size
	var B: Array = MArtScenery.BAYER
	var tope := m + 13.0
	return Hornos.lamina(w, h, func(y: int) -> PackedByteArray:
		var d := PackedInt32Array()
		d.resize(w)
		var ey := minf(y * 1.2, (h - y) * 1.2)
		for x in w:
			var e := minf(minf(x, w - x), ey)
			if e > tope: continue
			var n := sin(x * 0.03 + y * 0.011) * 5 + sin(y * 0.047 - x * 0.013) * 5 + sin((x + y) * 0.2) * 1.5
			if (1 - (e + n) / m) * 24 > B[(y & 3) * 4 + (x & 3)] + 1: d[x] = tono
		return d.to_byte_array())


# Durante la portada se hornean por adelantado poses y rótulos, unos milisegundos por fotograma,
# para que nada tenga que dibujarse por primera vez en mitad de un combate
static func warm():
	if not todo != null:
		Pintor.todo = []
		var q = todo
		var _f_foe = func(kind = null, o = null, line = null):
			for dir in [1, -1]:
				var _f = func():
					var _d = Foes.frame(JS.une([{"kind": kind, "x": 0, "vx": 0, "ground": true, "st": "move", "stun": 0, "anim": 0, "t": 0, "dir": dir}, o]), o.get("time", 0))
					var k = JS.at(_d, 0)
					var fn = JS.at(_d, 1)
					Sprites.dame(k, dir, fn, { line = MArtPalette.PAL.crimson[4] } if line else {})
				q.append(_f)
		var foe = _f_foe
		var _f_hero = func(a = null, f = null, sway = null):
			for d in [1, -1]:
				q.append(func(): return Sprites.dame(((("h" + a) + JS.s(f)) + ",") + JS.s(sway), d, func(g = null): return Forastero.draw(g, { a = a, f = f, sway = sway })))
		var hero = _f_hero
		for f2 in 10:
			for s in [2, 1, 3, -2]:
				hero.call("run", f2, s)
		for f3 in 6:
			hero.call("idle", f3, 0)
		for f4 in 3:
			for s2 in [0, 1, 2]:
				hero.call("air", f4, s2)
		hero.call("dash", 0, 3)
		hero.call("dash", 1, 3)
		hero.call("hurt", 0, -2)
		for a2 in MArtCharacters.MANAS:
			for f5 in range(MArtCharacters.MANAS.get(a2).size()):
				hero.call(a2, f5, 0 if ["kick", "slam", "stomp", "back", "dive"].has(a2) else 3)
		for s3 in [0, 1, 2]:
			hero.call("land", 0, s3)
		for f6 in 8:
			hero.call("spin", f6, 0)
		for k2 in ["raider", "gunner", "brute"]:
			for i in 8:
				foe.call(k2, { vx = 50, anim = (i + 0.5) * MArtPixel.TAU_ / 8.0 })
			for i2 in 4:
				foe.call(k2, { time = i2 / 4.0 + 0.01 })
			foe.call(k2, { ground = false })
			foe.call(k2, { stun = 1 })
		foe.call("raider", { st = "windup" }, true)
		foe.call("raider", { st = "lunge" })
		foe.call("brute", { st = "slamUp" }, true)
		foe.call("brute", { st = "chargeUp" }, true)
		for i3 in 4:
			foe.call("raider", { st = "rest", time = i3 / 4.0 + 0.01 })
			foe.call("brute", { st = "charge", time = (i3 + 0.5) / 14.0 })
		for n in range(-5, 6):
			var n_c = [n]
			for dir2 in [1, -1]:
				var _f_time = func():
					var f7 = Foes.gunner
					Sprites.dame("gaim0," + JS.s(n_c[0]), dir2, func(g2 = null): return f7.call(g2, "aim", 0, n_c[0] * 0.12))
				q.append(_f_time)
		for _d2 in VFX.vocabulary:
			var w = _d2[0]
			var big = _d2[1]
			for t2 in VFX.tilts:
				q.append(func(): return VFX.lettering(w, big, t2))
	var t0 = JS.ahora()
	while todo.size() and JS.ahora() - t0 < 5:
		JS.c(todo.pop_front(), [])


# Reloj visual: sigue avanzando durante el microparón de los impactos
static func tick(dt2 = null):
	var m = Juego.mode
	var fight = m == "play" and Juego.fighting
	if m == "pause" or m == "dead" or m == "debug":
		return
	Pintor.warm()
	Pintor.t += dt2
	Pintor.dt = dt2
	Pintor.mood = MWorld.approach(mood, 1 if fight else 0, dt2 * (MArtPalette.ART.moodIn if fight else MArtPalette.ART.moodOut))
	VFX.update(dt2)
	Actors.tick(dt2, Juego.player)
	Encuadre.tick(dt2)
	Orquesta.tick(dt2)
	Huellas.tick(dt2)
	Secretos.tick(dt2)
	if Juego.mode == "play":
		Trastorno.tick(dt2)
	var k = MConfig.CFG.eye.world if Ojo.on or Ojo.firing > 0 else 1
	var q = dt2 * k
	Perfiles.tick(dt2)
	Clima.tick(q)
	Luces.tick(q)
	Composicion.tick(q)
	Ambiente.tick(q)
	Entorno.tick(q)
	Anomalias.tick(q)
	Impacto.tick(dt2)
	Motas.tick(q)
	Destrozos.tick(q)
	Estelas.tick(q)
	Tiron.tick(dt2)

static func parallax(cam = null, w = null, h = null):
	cam = [cam]
	var lx = Anomalias.capaX
	var ly = Anomalias.capaY
	# junto a una anomalía el fondo va a su aire
	if lx or ly:
		cam[0] = { x = cam[0].get("x", NAN) + lx, y = cam[0].get("y", NAN) + ly }
	var base = (MWorld.WORLD_H - Vista.h) * MArtPixel.A
	var _f_tile = func(c = null, x = null, y = null):
		var i = -JS.mod(JS.mod(x, MArtScenery.SW) + MArtScenery.SW, MArtScenery.SW)
		while i < w:
			Vista.G.drawImage(c, floori(i + 0.5), floori(y + 0.5))
			i += MArtScenery.SW
	var tile = _f_tile
	var B = Decor.biome
	if not sky != null:
		MArtPixel.R(Vista.G, 0, 0, w, h, JS.at(B.get("bg"), 0)[0])
	elif mood < 1:
		Vista.G.drawImage(JS.at(sky, 0), 0, 0)
	if sky != null and mood > 0:
		Vista.G.globalAlpha = mood
		Vista.G.drawImage(JS.at(sky, 1), 0, 0)
		Vista.G.globalAlpha = 1
	if Juego.camp:
		Cielo.sky(Vista.G, w, h, t)
	if JS.t(JS.g(JS.g(Scenery.layer, 0), 3)):
		# galerías: se repiten también en vertical
		for _d in JS.lista(Scenery.layer):
			var c2 = JS.at(_d, 0)
			var k = JS.at(_d, 1)
			var cw = JS.g(c2, "width")
			var ch = JS.g(c2, "height")
			var x0 = JS.mod(-(JS.mod(cam[0].get("x", NAN) * JS.num(k), cw) + cw), cw)
			var y0 = JS.mod(-(JS.mod(cam[0].get("y", NAN) * JS.num(k), ch) + ch), ch)
			var y2 = y0
			while y2 < h:
				var x2 = x0
				while x2 < w:
					Vista.G.drawImage(c2, floori(x2 + 0.5), floori(y2 + 0.5))
					x2 += cw
				y2 += ch
		return
	var _f = func(_p = null, i2 = null):
		var c3 = JS.at(_p, 0)
		var k2 = JS.at(_p, 1)
		var col = JS.at(_p, 2)
		var y3 = h - 660 - (cam[0].get("y", NAN) - base) * JS.num(k2) * 0.6
		var x3 = cam[0].get("x", NAN) * JS.num(k2) + 40
		tile.call(c3, x3, y3)
		if y3 + 640 < h:
			MArtPixel.R(Vista.G, 0, y3 + 640, w, h - y3 - 640, col)
		if i2 < 2:
			Vista.G.globalAlpha = MArtPalette.ART.fog * (1 - mood * 0.45)
			tile.call(Scenery.fog, x3 * 1.25 + t * (6 + i2 * 5) + i2 * 700, y3 + 352 + i2 * 62)
			Vista.G.globalAlpha = 1
			return
		for _d2 in JS.lista(Scenery.smoke):
			var sx = JS.at(_d2, 0)
			var sy = JS.at(_d2, 1)
			# chimeneas: en el pueblo queda alguien, o algo
			var px = JS.mod(JS.mod(JS.num(sx) - x3, MArtScenery.SW) + MArtScenery.SW, MArtScenery.SW)
			if px > w + 20:
				continue
			for j in 7:
				var u = fmod(t * 0.13 + j / 7.0, 1)
				MArtPixel.D(Vista.G, px + u * 34 + sin(u * 6 + j) * 5, JS.num(JS.mas(y3, sy)) - u * 80, 3 + u * 9 * (1 - u * 0.5), JS.at(MArtPalette.PAL.layers.mid, 0 if u < 0.5 else 1))
	JS.metodo(Scenery.layer, "forEach", [_f])

static func air(cam = null, w = null, h = null):
	# polvo en la calma, ascuas en el combate
	var dt2 = dt if dt else 0
	var aire = Anomalias.aire
	var v2 = Clima.viento * 26
	var soplo = Ambiente.gusts.size() > 0
	for m in motes:
		var hot = m.get("p", NAN) < mood * 5
		m.vx = m.get("vx", 0) * max(0, 1 - dt2 * 2.5)
		if soplo:
			m.vx = m.get("vx") + Ambiente.push((m.get("sx", NAN) + cam.get("x", NAN)) / MArtPixel.A, (m.get("sy", NAN) + cam.get("y", NAN)) / MArtPixel.A) * 420 * dt2
		m.x = m.get("x") + (((30 if hot else 4) + v2) * m.get("z", NAN) * aire + m.get("vx", NAN)) * dt2
		m.y = m.get("y") + (-34 * m.get("z", NAN) if hot else sin(t + m.get("p", NAN)) * 5) * dt2 * aire
		var x = fmod(fmod(m.get("x", NAN) - cam.get("x", NAN) * m.get("z", NAN) * 0.5, w) + w, w)
		var y = fmod(fmod(m.get("y", NAN) - cam.get("y", NAN) * m.get("z", NAN) * 0.5, h) + h, h)
		var s = 2 if m.get("z", NAN) > 0.8 else 1
		m.sx = x
		m.sy = y
		MArtPixel.R(Vista.G, x, y, s, s, JS.at(MArtPalette.PAL.ember, 1 + floori(t * 6 + m.get("p", NAN)) % 2) if hot else JS.at((Decor.biome.get("mote") if Decor.biome != null else MArtPalette.PAL.sand), 2 if m.get("z", NAN) > 0.7 else 1))

static func frame():
	var w = Vista.artC.width
	var h = Vista.artC.height
	var mode = Juego.mode
	var title = mode == "title"
	var p = Juego.player
	var sh = Juego.shakeV * 0.6 * MArtPixel.A * Tiron.k
	var gl = Composicion.begin()
	Hud.over = null
	Impacto.empieza()
	var cam = {
		x = floori(Juego.cam.get("x", NAN) * MArtPixel.A + Tiron.x + MArtPixel.vrnd(-sh, sh) + 0.5),
		y = floori(Juego.cam.get("y", NAN) * MArtPixel.A + Tiron.y + MArtPixel.vrnd(-sh, sh) + 0.5),
	 }
	var inside = func(x = null, y = null, m = null): return JS.gt(x, cam.get("x", NAN) - m) and JS.lt(x, cam.get("x", NAN) + w + m) and JS.gt(y, cam.get("y", NAN) - m) and JS.lt(y, cam.get("y", NAN) + h + m)
	Vista.G.setTransform(1, 0, 0, 1, 0, 0)
	Pintor.parallax(cam, w, h)
	Clima.fondo(Vista.G, cam, w, h)
	Motas.view(cam, w, h)
	Composicion.layer("B")
	# Decorado, manchas, luz y objetos
	var sx = max(0, cam.get("x", NAN))
	var sy = max(0, cam.get("y", NAN))
	var sw = min(cam.get("x", NAN) + w, MWorld.WORLD_W * MArtPixel.A) - sx
	var hh = min(cam.get("y", NAN) + h, JS.g(Scenery.canvas, "height")) - sy
	Vista.G.translate(-cam.get("x", NAN), -cam.get("y", NAN))
	if hh > 0 and sw > 0:
		for c in [Scenery.canvas, JS.g(Scenery.stain, 0)]:
			Vista.G.drawImage(c, sx, sy, sw, hh, sx, sy, sw, hh)
	if not Perfiles.now.get("luz") or not Composicion.on:
		Luz.draw(Vista.G, t, inside)
	Ambiente.back(Vista.G, inside)
	Entorno.draw(Vista.G, inside)
	Anomalias.fondo(Vista.G, inside)
	if Mundo.arena:
		Scenery.props(Vista.G, Juego.time, inside)
	if Juego.camp:
		Things.draw(Vista.G, Juego.time, inside)
	Impactos.draw(Vista.G, inside)
	if Juego.camp:
		Huellas.draw(Vista.G, inside)
		Secretos.draw(Vista.G, inside)
	Clima.suelos(Vista.G, inside)
	Destrozos.draw(Vista.G, inside)
	Motas.draw(Vista.G, false, inside)
	VFX.draw(Vista.G, true)
	var lit = Composicion.on and Perfiles.now.get("luz", NAN) > 0
	var _f_dim = func(k = null):
		if lit or not Juego.camp and not title or not Decor.biome != null or Secret.bright:
			return
		Vista.G.setTransform(1, 0, 0, 1, 0, 0)
		Gloom.draw(Vista.G, cam, w, h, k)
		Vista.G.setTransform(1, 0, 0, 1, -cam.get("x", NAN), -cam.get("y", NAN))
	var dim = _f_dim
	dim.call(0.85)
	if Juego.camp and not title and not lit:
		Vista.G.setTransform(1, 0, 0, 1, 0, 0)
		Cielo.veil(Vista.G, w, h)
		Vista.G.setTransform(1, 0, 0, 1, -cam.get("x", NAN), -cam.get("y", NAN))
	Composicion.layer("D")
	# Personajes y efectos
	Estelas.draw()
	if not title:
		if not Composicion.on:
			Actors.souls()
		for e in Juego.enemies:
			if inside.call(e.x * MArtPixel.A, e.y * MArtPixel.A, 260 if MEnemies.KINDS.get(JS.k(e.kind)).get("big") else 130):
				Actors.enemy(e)
	Actors.player(p)
	Ambiente.life(Vista.G, inside)
	Anomalias.aireo(Vista.G, inside)
	# Con luz, el polvo del aire y la ceniza se iluminan; lo que arde va en su propia capa, que es la que resplandece
	if Composicion.on:
		Vista.G.setTransform(1, 0, 0, 1, 0, 0)
		Pintor.air(cam, w, h)
		Ambiente.flakes(Vista.G, cam, w, h)
		Vista.G.setTransform(1, 0, 0, 1, -cam.get("x", NAN), -cam.get("y", NAN))
		Composicion.layer("A")
		if not title:
			Actors.souls()
	if not title:
		Estelas.ribbons(Vista.G)
		Actors.shots()
	Actors.particles(inside)
	Motas.draw(Vista.G, true, inside)
	Ambiente.sparks(Vista.G, inside)
	Anomalias.brillo(Vista.G)
	if Juego.camp:
		Trastorno.draw(Vista.G, inside)
	if Juego.camp:
		Things.front(Vista.G, Juego.time, inside)
	dim.call(0.3)
	if Juego.camp and not title:
		Actors.marks(t)
	VFX.draw(Vista.G, false)
	# Pantalla: aire, viñeta e interfaz
	Vista.G.setTransform(1, 0, 0, 1, 0, 0)
	Ambiente.front(Vista.G, cam, w, h)
	if gl:
		Composicion.layer("F")
		if Composicion.on:
			Composicion.frame(cam, t)
	else:
		Pintor.air(cam, w, h)
		Ambiente.flakes(Vista.G, cam, w, h)
	if Juego.camp or Cielo.hissW:
		Cielo.air(Vista.G, cam, w, h)
	if not Composicion.on:
		Anomalias.plano(Vista.G, cam, w, h)
	Impacto.draw(Vista.G, cam, w, h)
	VFX.drawFocus(Vista.G, cam, w, h)
	var zoom = Encuadre.z > 1 and Juego.camp and not title
	if Juego.camp and mode == "talk":
		Retrato.marca(Vista.G, cam, Juego.time)
	if zoom:
		if mode == "play":
			if not Dom.body.dataset.get("bare"):
				Hud.world(Vista.G, cam, w, h)
			Hud.markers(Vista.G, cam, w, h)
			Asist.draw(Vista.G, cam)
		Encuadre.aplica(Vista.G, w, h)
	Vista.G.globalAlpha = min(1, (0.5 + mood * 0.4) * MArtPalette.ART.get("vig", 1))
	Vista.G.drawImage(JS.at(edge, 0), 0, 0)
	Vista.G.globalAlpha = 1
	if not title and mode != "dead":
		if p.hurtT > 0 or p.hp < 30:
			Vista.G.globalAlpha = 1 if p.hurtT > 0 else 0.55 + sin(t * 5) * 0.25
			Vista.G.drawImage(JS.at(edge, 1), 0, 0)
			Vista.G.globalAlpha = 1
		if Ojo.on or Ojo.firing:
			Vista.G.globalAlpha = 0.55
			Vista.G.drawImage(JS.at(edge, 1), 0, 0)
			Vista.G.globalAlpha = 1
		if (mode == "play" or mode == "debug") and not Dom.body.dataset.get("bare") and not Dom.body.dataset.get("mudo"):
			Hud.show(w, h)
	if title:
		Portada.fx(Vista.G, w, h, dt if dt else 0.016)
	if mode == "play":
		if not zoom:
			if Juego.camp and not Dom.body.dataset.get("bare"):
				Hud.world(Vista.G, cam, w, h)
			Hud.markers(Vista.G, cam, w, h)
		Pistas.draw(Vista.G, cam, w, h, dt if dt else 0.016)
		if not zoom:
			Asist.draw(Vista.G, cam)
		if Wheel.on:
			Wheel.draw(Vista.G, w, h)
		else:
			Hud.crosshair(Vista.G, t)
	if Juego.camp and Campana.shade > 0:
		Vista.G.globalAlpha = Campana.shade
		MArtPixel.R(Vista.G, 0, 0, w, h, MArtPalette.PAL.ink)
		Vista.G.globalAlpha = 1
	if Secret.boxes or Secret.solids or Secret.info:
		Secret.draw(Vista.G, cam, w, h, dt if dt else 0.016)
	Vista.screenG.drawImage(Vista.artC, 0, 0, Vista.cv.width, Vista.cv.height)
	if Hud.over:
		Vista.screenG.drawImage(Hud.over, 0, 0, Vista.cv.width, Vista.cv.height)
