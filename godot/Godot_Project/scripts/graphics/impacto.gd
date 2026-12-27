class_name Impacto
extends RefCounted
## PEGADA. Cuánto se para el tiempo con cada golpe y los fotogramas de impacto: un instante de silueta y tinta que dice «esto ha dolido».
## La parada congela la simulación entera (física, relojes y enemigos a la vez) y nunca se come una tecla: Input guarda lo pulsado hasta el paso siguiente.
# «Impacto» en js/gfx/impacto.js

# Segundos de parada. Por encima quedan los que ya pedía cada golpe del juego: ejecución, contra, jefe...
static var PARADA
static var TOPE = 0.25
static var CUPO = 0.34
static var gasto = 0
static var ultimo = 0
static var cuadro = null
static var reposo = 0
static var graba = null
static var tapa = null
# ---- Fotogramas de impacto ----
# fondo, suelo, tú, ellos, segundos
static var MARCO
static var fuerza:
	get:
		return _get_fuerza()
static var modo:
	get:
		return _get_modo()


static func _arranca():
	PARADA = { roce = 0.007, chapa = 0.016, golpe = 0.034, cabeza = 0.042, tope = 0.028 }
	MARCO = {
		negro = ["#0b070b", "#2a1216", MArtPalette.PAL.bone[4], MArtPalette.PAL.crimson[4], 0.075],
		rojo = [MArtPalette.PAL.crimson[2], "#12080b", MArtPalette.PAL.bone[4], "#12080b", 0.12],
		claro = [MArtPalette.PAL.ember[3], "#1c0c0c", "#1c0c0c", "#3a1412", 0.055],
		hueso = [MArtPalette.PAL.bone[3], "#1a1216", "#1a1216", MArtPalette.PAL.crimson[2], 0.06],
	 }


static func _get_fuerza():
	return Perfiles.v.get("hf", 100) / 100.0

static func _get_modo():
	return 0 if VFX.calm else Perfiles.v.get("im", 1)

# Todas las paradas del juego pasan por aquí: intensidad elegida, tope y un cupo que se rellena solo, para que una racha no trabe los mandos
static func parada(t = null):
	t = min(TOPE, t * fuerza)
	if t < 0.1:
		t = min(t, max(0, CUPO - gasto))
	Impacto.gasto += max(0, t - Juego.frozen)
	return t

# Un golpe a un enemigo: más cuanto más le quita, más si es de los grandes, y las ráfagas no se amontonan
static func da(e = null, n = null, o = null, clean = null, head = null):
	if o.get("blast") or o.get("eye"):
		return
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	var P = PARADA
	var _t = e.maxHp if e.maxHp else K.get("hp")
	var r = float(JS.num(n)) / (_t if _t else 60)
	var t = Pintor.t
	if not clean:
		if t - ultimo > 0.12:
			Impacto.ultimo = t
			Juego.freeze(P.get("chapa"))
		return
	var s = P.get("cabeza") if head else P.get("golpe") if o.get("melee") else MWorld.clamp(P.get("roce", NAN) + r * 0.04, P.get("roce"), P.get("tope"))
	if K.get("heavy"):
		s *= 1.2
	if K.get("boss"):
		s *= 0.55
	if JS.eq(e.kind, "dummy"):
		s *= 0.5
	if t - ultimo < 0.09 and not head:
		return
	Impacto.ultimo = t
	Juego.freeze(s)
	if head or r > 0.45 or o.get("melee"):
		var a = o.get("a") if o.get("a") != null else (0 if o.get("dir", NAN) > 0 else PI)
		var x = o.get("x", e.x)
		var y = o.get("y") if o.get("y") != null else e.y - e.h / 2.0
		Luces.spark(x, y, 190 if head else 130, MArtPalette.PAL.crimson[4] if head else MArtPalette.PAL.bone[4], 0.8, 0.1)
		if r > 0.45 or head:
			Tiron.kick(a + PI, "", 0.5)
		if head and r > 0.7 and K.get("hp", NAN) > 50:
			Impacto.marco("negro", x, y, { quien = e, k = 0.7 })

static func marco(k = null, x = null, y = null, _p = null):
	if _p == null:
		_p = {}
	var quien = JS.g(_p, "quien")
	if quien == null:
		quien = null
	var cuerpo = JS.g(_p, "cuerpo")
	if cuerpo == null:
		cuerpo = null
	var force = JS.g(_p, "force")
	if force == null:
		force = false
	if not modo or Juego.mode != "play" and not force:
		return
	if reposo > 0 and not force:
		return
	if JS.lt(x, Juego.cam.get("x", NAN) - 30) or JS.gt(x, Juego.cam.get("x", NAN) + Vista.w + 30):
		return
	var M = MARCO.get(k)
	Impacto.cuadro = {
		"M": M, "k": k, "x": x * MArtPixel.A, "y": y * MArtPixel.A, "quien": quien, "cuerpo": cuerpo, "t": JS.num(JS.at(M, 4)) * (1 if modo > 1 else 0.6),
		"n": 0, "seed": int(MArtPixel.vr.call() * 100000),
	}
	# nunca más de un destello por segundo
	Impacto.reposo = 1.6 if force else 1.1

static func golpe(k = null):
	if Sonido.ctx:
		Sonido.noise(0.16 + k * 0.12, 210, 0.3 * k, "lowpass", 0.8, 38)

# Muertes: solo las que cuentan llevan fotograma
static func mata(e = null, o = null, exec = null, spr = null):
	var K = MEnemies.KINDS.get(JS.k(e.kind))
	if K.get("boss"):
		Impacto.marco("rojo", e.x, e.y - e.h / 2.0, { quien = e, cuerpo = [spr, e.x * MArtPixel.A, e.y * MArtPixel.A], force = true })
		Impacto.golpe(1)
	elif K.get("heavy") or o.get("exec") or e.lastHead and o.get("fine"):
		Impacto.marco("negro", e.x, e.y - e.h / 2.0, { quien = e, cuerpo = [spr, e.x * MArtPixel.A, e.y * MArtPixel.A] })
		Impacto.golpe(0.8)
	elif exec:
		Impacto.golpe(0.45)

static func tick(dt = null):
	Impacto.gasto = max(0, gasto - dt * 0.4)
	Impacto.reposo = max(0, reposo - dt)
	var c = cuadro
	var _si = c != null and c.get("n", NAN) > 0
	if _si:
		c.t = c.get("t") - dt
		_si = c.get("t") <= 0
	if _si:
		Impacto.cuadro = null

# Actors va dejando aquí cada figura que pinta mientras dura un fotograma
static func pose(c = null, x = null, y = null, o = null, who = null):
	if graba != null:
		graba.append([c, x, y, o.get("sq", 0), o.get("sink", 0), who])

static func empieza():
	Impacto.graba = [] if cuadro != null else null

static func draw(g = null, cam = null, w = null, h = null):
	var c = cuadro
	var L0 = graba
	Impacto.graba = null
	if not c != null or not L0 != null:
		return
	c.n = c.get("n") + 1
	var _d = c.get("M")
	var bg = JS.at(_d, 0)
	var floor_ = JS.at(_d, 1)
	var me = JS.at(_d, 2)
	var them = JS.at(_d, 3)
	var flip = modo > 1 and c.get("n") == 1
	var S = tapa
	if not S != null or not JS.eq(JS.at(S, 0).width, w) or not JS.eq(JS.at(S, 0).height, h):
		Impacto.tapa = MArtPixel.mkCanvas(w, h)
		S = tapa
	var q = JS.at(S, 1)
	# el sitio entero, de una sola tinta
	q.globalCompositeOperation = "copy"
	q.drawImage(Scenery.canvas, -cam.get("x", NAN), -cam.get("y", NAN))
	q.globalCompositeOperation = "source-in"
	q.fillStyle = bg if flip else floor_
	q.fillRect(0, 0, w, h)
	q.globalCompositeOperation = "source-over"
	g.save()
	g.setTransform(1, 0, 0, 1, 0, 0)
	MArtPixel.R(g, 0, 0, w, h, floor_ if flip else bg)
	var X = c.get("x", NAN) - cam.get("x", NAN)
	var Y = c.get("y", NAN) - cam.get("y", NAN)
	var s = MArtPixel.seeded(c.get("seed", NAN) + c.get("n", NAN))
	var m = w
	for i in 15:
		var a = s.call() * MArtPixel.TAU_
		var d = 34 + s.call() * 70
		var z = 0.012 + s.call() * 0.035
		MArtPixel.P(g, bg if flip else floor_, [X + cos(a) * d, Y + sin(a) * d, X + cos(a - z) * m, Y + sin(a - z) * m, X + cos(a + z) * m, Y + sin(a + z) * m])
	if not Juego.camp or Decor.biome != null and Decor.biome.get("sky") or Mundo.arena:
		g.drawImage(JS.at(S, 0), 0, 0)
	else:
		g.globalAlpha = 0.35
		g.drawImage(JS.at(S, 0), 0, 0)
		g.globalAlpha = 1
	g.setTransform(1, 0, 0, 1, -cam.get("x", NAN), -cam.get("y", NAN))
	var hit = MArtPalette.PAL.ember[4] if c.get("k") == "negro" else them
	if c.get("cuerpo") != null:
		JS.v(Actors.put, JS.lista(c.get("cuerpo")) + [{ flat = hit }])
	for _d2 in L0:
		var k = _d2[0]
		var x = _d2[1]
		var y = _d2[2]
		var sq = _d2[3]
		var sink = _d2[4]
		var who = _d2[5]
		Actors.put(k, x, y, { sq = sq, sink = sink, flat = me if who == Juego.player else hit if who == c.get("quien") else them })
	var p = Juego.player
	if p.hand != null and not p.dead:
		MArtActors.armSG.globalCompositeOperation = "source-in"
		MArtActors.armSG.fillStyle = me
		MArtActors.armSG.fillRect(0, 0, 200, 170)
		g.save()
		g.translate(floori(p.x * MArtPixel.A + 0.5), floori(p.y * MArtPixel.A + 0.5))
		if p.face < 0:
			g.scale(-1, 1)
		g.drawImage(MArtActors.armS, -100, -130)
		g.restore()
	Actors.shots()
	# las balas se siguen viendo siempre
	g.restore()

static func clear():
	Impacto.cuadro = null
	Impacto.gasto = 0
	Impacto.reposo = 0

