class_name Rutina
extends RefCounted
## RUTINAS. Los vecinos no son postes: dan sus vueltas, descansan de noche, se arriman cuando llueve y se esconden si oyen un tiro.
## Cambia dónde están dentro de la sala, nunca lo que dicen ni si están: un encargo no se queda sin su gente. Los dos vecinos sin encargo
## bajan a la cantina por la noche (NPC.at, abajo), que es donde baja todo el mundo.
# «Rutina» en js/campaign/rutina.js

# su sitio es parte de lo que son
static var QUIETOS
static var list = []
static var susto_ = 0
static var radio:
	get:
		return _get_radio()


static func _arranca():
	QUIETOS = JS.conjunto(["pianista", "tahur", "doctor", "esperador", "velas", "sombra", "campanero", "jinete", "coyote", "coyote2", "noctambulo"])


static func _get_radio():
	var f = Cielo.phase
	return 26 if not Cielo.out and not Campana.room.get("inside") else 8 if Cielo.wet else { dia = 38, tarde = 26, alba = 20, noche = 9 }.get(f)

static func entra():
	Rutina.list = []
	for o in Mundo.objs:
		if o.get("k") == "npc" and not o.get("off") and MDataGente.NPC.get(o.get("id")) != null and not JS.prueba(JS.re("^p_", ""), o.get("id")):
			o.casa = o.get("x")
			o.ritmo = 0
			o.pausa = MWorld.rnd(1, 6)
			if not QUIETOS.has(o.get("id")):
				list.append(o)

static func tick(dt = null):
	var p = Juego.player
	for o in list:
		var near = abs(p.x - o.get("x", NAN)) < 58 and abs(p.y - o.get("y", NAN)) < 30
		o.anda = 0
		if o.get("dentro", NAN) > 0:
			o.dentro = o.get("dentro") - dt
			if o.get("dentro") <= 0:
				o.off = false
				o.x = o.get("puerta")
				o.susto = 0
				VFX.word("¿Ya?", o.get("x"), o.get("y", NAN) - 44)
			continue
		if o.get("susto", NAN) > 0:
			o.susto = o.get("susto") - dt
			var D = o.get("huye")
			if JS.t(D) and abs(JS.g(D, "x") - o.get("x", NAN)) > 6:
				var s = sign(JS.g(D, "x") - o.get("x", NAN))
				var nx = o.get("x", NAN) + s * 120 * dt
				if Rutina.libre(o, nx, true):
					o.x = nx
					o.anda = 2
					o.mira = s
				else:
					o.huye = null
			elif JS.t(D):
				o.off = true
				o.puerta = JS.g(D, "x")
				o.dentro = MWorld.rnd(7, 11)
				if JS.eq(Campana.near, o):
					Campana.near = null
				Sonido.place(o.get("x"), o.get("y"), func(): return Sonido.play("swing"))
			continue
		if near:
			o.meta = null
			o.pausa = MWorld.rnd(1.5, 4)
			continue
		if o.get("meta") == null or o.get("meta") == null:
			o.pausa = o.get("pausa") - dt
			if o.get("pausa") > 0:
				continue
			o.meta = o.get("casa", NAN) + MWorld.rnd(-1, 1) * radio
			if abs(o.get("x", NAN) - o.get("casa", NAN)) > radio + 20:
				o.meta = o.get("casa")
		var d = o.get("meta", NAN) - o.get("x", NAN)
		var s2 = sign(d)
		if abs(d) < 2 or not Rutina.libre(o, o.get("x", NAN) + s2 * 3):
			o.meta = null
			o.pausa = MWorld.rnd(2.5, 8) * (2 if Cielo.phase == "noche" else 1)
			continue
		o.x = o.get("x") + s2 * (46 if MDataGente.NPC.get(o.get("id")).get("look").get("dog") else 21) * dt
		o.mira = s2
		o.anda = 1

static func libre(o = null, x = null, prisa = null):
	var r = floori(float(o.get("y", NAN)) / MWorld.T)
	var c = floori(float(x + sign(x - o.get("x", NAN)) * 7) / MWorld.T)
	return not JS.at(MWorld.SOLID, Mundo.at(c, r - 1)) and not JS.at(MWorld.SOLID, Mundo.at(c, r - 2)) and (JS.at(MWorld.SOLID, Mundo.at(c, r)) or Mundo.isPlat(c, r)) and not Mundo.gas.any(func(g = null): return x > g.get("x0", NAN) and x < g.get("x1", NAN)) and (prisa or not Mundo.objs.any(func(q = null): return not JS.eq(q, o) and (q.get("k") == "npc" and not q.get("off") or q.get("k") == "rest") and abs(q.get("x", NAN) - x) < 16 and abs(q.get("x", NAN) - x) < abs(q.get("x", NAN) - o.get("x", NAN))))

# Un tiro en el pueblo: el que tiene puerta cerca se mete, el que no se encoge
static func susto(x = null, y = null):
	if not Campana.room != null or not list.size():
		return
	for o in list:
		if o.get("dentro", NAN) > 0 or abs(o.get("x", NAN) - x) > 260 or abs(o.get("y", NAN) - y) > 90:
			continue
		var first = not o.get("susto", NAN) > 0
		o.susto = 3.5
		if not first:
			continue
		var D = JS.at(JS.ordena(Mundo.objs.filter(func(q = null): return q.get("k") == "door" and abs(q.get("y", NAN) - o.get("y", NAN)) < 4 and abs(q.get("x", NAN) - o.get("x", NAN)) < 330), func(a = null, b = null): return abs(a.get("x", NAN) - o.get("x", NAN)) - abs(b.get("x", NAN) - o.get("x", NAN))), 0) if Campana.room.get("town") else Campana.room.get("town")
		o.huye = D if JS.t(D) else null
		if JS.azar() < 0.4:
			VFX.word("¡Adentro!" if JS.t(D) else "¡Ay!", o.get("x"), o.get("y", NAN) - 44)

# Para el dibujo: [fotograma, hacia dónde mira, cuánto se encoge]
static func pose(o = null, t = null, p = null):
	var near = abs(p.x - o.get("x", NAN)) < 70
	return [
		floori(t * (5 * o.get("anda", NAN) if o.get("anda") else 1.6) + (o.get("casa") if o.get("casa") else o.get("x"))) % 2,
		o.get("mira") if o.get("anda") else (1 if JS.gt(p.x, o.get("x")) else -1) if near else (o.get("mira") if o.get("mira") else (1 if o.get("id").length() % 2 else -1)),
		0.16 if o.get("susto", NAN) > 0 and not o.get("anda") else 0,
	]

