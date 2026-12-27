class_name Sentidos
extends RefCounted
## SENTIDOS. Lo que saben los enemigos y lo que hacen con ello: oyen, dudan, van a mirar, pierden el rastro, se cubren, rodean, tocan la alarma,
## se asustan y corren a contarlo. Los métodos de foes*.js siguen mandando en cada pelea; esto decide cuándo y desde dónde.
## Persona: cada clase, en números de 0 a 1. valor: se echa encima cuando recargas; cautela: busca parapeto; olfato: tiempo que sigue el rastro;
## equipo: avisa y toca la alarma; miedo: vida por debajo de la que huye si se queda solo; alto: le gusta disparar desde arriba; oido: alcance
# «Sentidos» en js/sentidos.js

static var TIRADOR
static var GOLPEAN
static var gritoT


static func _arranca():
	TIRADOR = JS.conjunto(["gunner", "bandit", "pistolero", "hunter", "guarda"])
	GOLPEAN = JS.conjunto(["raider", "bandit", "experiment", "recaudador", "guarda", "miner", "damned"])


# Quién usa todo esto: los que andan, en la campaña, fuera de emboscadas, jefes y revanchas
static func libre(e = null):
	return Juego.camp and not not MSentidos.PERSONA.get(JS.k(e.kind)) != null and not e.minion and not e.amb and not (Campana.boss != null and Campana.boss.get("on")) and not Trial.on != null and not Campana.amb != null

# ---- Ver ----
# De cerca se nota siempre. De lejos hace falta un momento: menos si corres, más si te arrastras, estás quieto o te da la espalda
static func nota(e = null, dt = null):
	var p = Juego.player
	var d = JS.hypot(p.x - e.x, p.y - e.y)
	if p.dead or abs(p.y - e.y) > 120:
		e.duda = max(0, (e.duda if e.duda else 0) - dt * 0.6)
		return false
	var back = (p.x - e.x) * e.dir < 0 and abs(p.x - e.x) > 12
	var hush = p.slide > 0 or abs(p.vx) < 30 and p.ground
	var R = MConfig.CFG.sense * Otra.sense * Cielo.sense * (0.76 if Velada.es("tizne") else 1) * (1.35 if e.cauto else 1)
	if d < (34 if back and hush else 70):
		return true
	if d < R and Mundo.sees(e.x, e.y - e.h + 6, p.x, p.y - min(16, Feats.tall(p) - 2)):
		if not Sentidos.libre(e):
			return true
		var near = 1 - d / R
		e.duda = (e.duda if e.duda else 0) + dt * (1.8 + near * 5) * (0.5 if hush else 1.7 if p.dashT > 0 or abs(p.vx) > 200 else 1) * (0.35 if back else 1)
		if e.duda > 0.45 and not e.dudo:
			e.dudo = true
			VFX.word("¿?", e.x, e.y - e.h - 6)
		if e.duda >= 1:
			return true
		if e.duda > 0.6 and not back:
			e.oye = { x = p.x, y = p.y, t = 3 }
	else:
		e.duda = max(0, (e.duda if e.duda else 0) - dt * 0.45)
	if not e.duda > 0:
		e.dudo = false
	return false

static func despierta(e = null):
	e.busca = null
	e.oye = null
	e.duda = 0
	e.visto = { x = Juego.player.x, y = Juego.player.y, t = 0 }
	e.sinVer = 0

# ---- Oír ----
# Un ruido llega entero con línea recta y a poco más de la mitad con pared por medio. La tormenta y la lluvia lo tapan
static func ruido(x = null, y = null, r = null, que = null):
	if not Juego.camp:
		return
	if que != "tiro" and Velada.es("tizne"):
		r *= 0.6
	r *= 0.7 if Cielo.out and (Cielo.weather == "tormenta" or Cielo.weather == "lluvia") else 1
	if que == "tiro":
		Rutina.susto(x, y)
	for e in Juego.enemies:
		if e.alert or e.dead or e.asleep or e.rising > 0 or JS.eq(e.kind, "dummy"):
			continue
		var P = MSentidos.PERSONA.get(JS.k(e.kind))
		var d = JS.hypot(e.x - x, e.y - y)
		var k = r * (P.get("oido") if P != null else 0.8)
		if d > k:
			continue
		var clear = Mundo.sees(x, y - 14, e.x, e.y - e.h / 2.0)
		if not clear and d > k * 0.6:
			continue
		if not P != null or not Sentidos.libre(e) or clear and d < 90 and que != "golpe":
			if P != null or d < k * 0.7:
				e.wake()
			continue
		var err = d * 0.12
		if not e.oye != null:
			VFX.word("¿?", e.x, e.y - e.h - 6)
			e.idle = 0
		e.oye = { x = x + MWorld.rnd(-err, err), y = y, t = 4 + P.get("olfato", NAN) * 5, w = MWorld.rnd(0.15, 0.5) }
		e.dir = 1 if JS.gt(x, e.x) else -1

# ---- Antes de verte ----
# Va a mirar de dónde ha venido el ruido, o rebusca donde te perdió. Devuelve velocidad, o nada si toca la ronda de siempre
static func calma(e = null, dt = null, p = null):
	if e.stun > 0 or not (e.oye != null or e.busca != null):
		return null
	if Sentidos.nota(e, dt):
		e.wake()
		return 0
	var o = e.oye if e.oye != null else e.busca
	var P = MSentidos.PERSONA.get(JS.k(e.kind))
	if not P != null:
		e.busca = null
		e.oye = null
		return null
	if o.get("w", NAN) > 0:
		o.w = o.get("w") - dt
		return 0
	o.t = o.get("t") - dt
	if o.get("t") <= 0:
		if e.oye != null:
			e.oye = null
		else:
			e.busca = null
		return null
	var dx = o.get("x", NAN) - e.x
	if abs(dx) < 14 or o.get("fin"):
		# ha llegado: mira a un lado y a otro, y si buscaba, prueba más allá
		# sigue las huellas mientras las haya
		if JS.eq(e.busca, o) and not o.get("fin"):
			var h = Huellas.sigue(e.x, e.y, o.get("h", 0))
			if h != null:
				o.h = h.get("t")
				if abs(h.get("x", NAN) - e.x) > 14:
					o.x = h.get("x")
					o.t = max(o.get("t", NAN), 1.6)
					if not o.get("rastro"):
						o.rastro = true
						VFX.word("Por aquí", e.x, e.y - e.h - 6)
					return 0
		o.fin = true
		o.giro = o.get("giro", 0.6) - dt
		if o.get("giro", NAN) <= 0:
			o.giro = MWorld.rnd(0.6, 1.1)
			e.dir = -e.dir
			if JS.eq(e.busca, o) and JS.azar() < 0.5:
				o.x = MWorld.clamp(e.x + e.dir * MWorld.rnd(50, 120), 3 * MWorld.T, MWorld.WORLD_W - 3 * MWorld.T)
				o.fin = false
		return 0
	e.dir = 1 if dx > 0 else -1
	if e.edge(e.dir):
		o.fin = true
		return 0
	if e.bumped:
		if o.get("salto", NAN) > 2:
			o.fin = true
		elif e.ground and e.hop <= 0:
			o.salto = o.get("salto", 0) + 1
	e.climb(dx, o.get("y", NAN) - e.y, 380)
	return e.dir * e.speed * (0.75 if JS.eq(e.busca, o) else 0.6)

# ---- Durante la pelea ----
# Cosas que se hacen en lugar del método propio. true: ya ha decidido (e.mando es la velocidad, o null si va por el aire)
static func fuera(e = null, dt = null, p = null, dx = null, dy = null, ad = null):
	if e.salta:
		if e.ground and e.vy >= 0:
			e.salta = false
			return false
		e.mando = null
		return true
	if e.st != "move" or not e.ground:
		return false
	if not Sentidos.libre(e):
		e.mision = null
		e.huye = null
		return false
	var P = MSentidos.PERSONA.get(JS.k(e.kind))
	var face = 1 if dx > 0 else -1
	# ¿Te sigue viendo?
	e.miraT = (e.miraT if e.miraT != null else MWorld.rnd(0, 0.2)) - dt
	if e.miraT <= 0:
		e.miraT = 0.2
		e.ve = ad < 420 and Mundo.sees(e.x, e.y - e.h + 6, p.x, p.y - 14)
		if e.ve:
			e.visto = { x = p.x, y = p.y }
	e.sinVer = 0 if e.ve else (e.sinVer if e.sinVer else 0) + dt
	# Se ha quedado solo y malherido: sale corriendo por la puerta más cercana y lo cuenta
	if not e.huye != null and P.get("miedo") and not e.sinMiedo and not e.tag and e.hp < e.maxHp * P.get("miedo", NAN) and not e.broken > 0:
		if Juego.enemies.any(func(q = null): return q != e and not q.dead and q.alert and JS.hypot(q.x - e.x, q.y - e.y) < 260):
			e.sinMiedo = false
		else:
			e.huye = { t = 6 }
			Sonido.place(e.x, e.y, func(): return Sonido.foe(e.kind, "dolor"))
			if MEnemies.KINDS.get(JS.k(e.kind)).get("human"):
				VFX.word("¡Yo me voy!", e.x, e.y - e.h - 8)
	if e.huye != null:
		var _t2 = e.huye.get("s")
		if not _t2:
			var _t = Sentidos.puerta(e, p)
			e.huye.s = _t if _t else -face
			_t2 = e.huye.get("s")
		var s = _t2
		e.huye.t = e.huye.get("t") - dt
		if JS.lt(e.x, 22) or JS.gt(e.x, MWorld.WORLD_W - 22):
			Memoria.huye(e)
			e.mando = 0
			return true
		if e.huye.get("t", NAN) <= 0 or e.edge(s, 14) or e.wall and e.bumped and e.hop > 0:
			e.huye = null
			e.sinMiedo = true
			return false
		e.dir = s
		e.climb(s * 200, 0, 400)
		e.mando = s * e.speed * 1.55
		return true
	# La alarma: uno solo, y se le ve ir
	if P.get("equipo", NAN) >= 0.6 and MEnemies.KINDS.get(JS.k(e.kind)).get("human") and not e.mision != null and ad > 70:
		var o = Artes.alarma(e)
		if o != null:
			e.mision = o
			o.va = e
			VFX.word("¡A la campana!", e.x, e.y - e.h - 8)
	if e.mision != null:
		var o2 = e.mision
		var d = o2.get("x", NAN) - e.x
		if o2.get("rota") or o2.get("sonada") or abs(d) < 60 and ad < 40:
			o2.va = null
			e.mision = null
			return false
		e.dir = 1 if d > 0 else -1
		if abs(d) < 9:
			o2.toca = o2.get("toca", 0) + dt
			e.mando = 0
			if o2.get("toca", NAN) > 0.8:
				Artes.suena(o2, e)
				e.mision = null
			return true
		if e.edge(e.dir):
			o2.va = null
			o2.lejos = true
			e.mision = null
			return false
		e.climb(d, 0, 390)
		e.mando = e.dir * e.speed * 1.4
		return true
	# Te ha perdido: sigue hasta el último sitio donde te vio y rebusca
	if e.sinVer > 1.6 and ad > 130 and e.visto != null and not e.cubre != null:
		var v = e.visto
		var d2 = v.get("x", NAN) - e.x
		if e.sinVer > 2.5 + P.get("olfato", NAN) * 5:
			e.alert = false
			e.busca = { x = v.get("x"), y = v.get("y"), t = 7 + P.get("olfato", NAN) * 8 }
			e.home = e.x
			VFX.word("…", e.x, e.y - e.h - 6)
			return false
		if abs(d2) > 16:
			e.dir = 1 if d2 > 0 else -1
			if not e.edge(e.dir):
				e.climb(d2, v.get("y", NAN) - e.y, 400)
				e.mando = e.dir * e.speed
				return true
	# Parapeto: con el arma vacía de ánimo y tu cañón encima, detrás de algo
	var shooter = TIRADOR.has(e.kind)
	if shooter and e.cubre != null:
		var c = e.cubre
		c.t = c.get("t") - dt
		if c.get("t", NAN) <= 0 or ad < 50:
			e.cubre = null
			return false
		var d3 = c.get("x", NAN) - e.x
		if abs(d3) < 5:
			e.dir = face
			e.mando = 0
			return true
		e.dir = 1 if d3 > 0 else -1
		e.mando = e.dir * e.speed * 1.2
		return true
	var _si = shooter and P.get("cautela") and e.cd > 0.55 and e.ve
	if _si:
		e.cubreT = (e.cubreT if e.cubreT else MWorld.rnd(0, 1)) - dt
		_si = e.cubreT <= 0
	if _si:
		e.cubreT = MWorld.rnd(1, 1.8)
		var at = atan2(e.y - 14 - (p.y - 14), e.x - p.x)
		var aimed = abs(atan2(sin(at - p.aim), cos(at - p.aim))) < 0.3
		if aimed and JS.azar() < P.get("cautela", NAN):
			var x = Sentidos.parapeto(e, p)
			if x != null:
				e.cubre = { x = x, t = min(2.2, e.cd + 0.6) }
				e.mando = 0
				return true
	# Demasiados encima a la vez: el que sobra guarda la distancia. Y si puede, salta al otro lado
	if GOLPEAN.has(e.kind) and ad < 130 and abs(dy) < 26:
		var near = 0
		var same = 0
		for q2 in Juego.enemies:
			if q2 != e and not q2.dead and q2.alert and not q2.stun > 0 and abs(q2.y - p.y) < 30:
				var qd = q2.x - p.x
				if abs(qd) < 74 and (Contra.golpea(q2) or q2.st == "windup"):
					near += 1
				if qd * -dx > 0 and abs(qd) < ad:
					same += 1
		var _si2 = P.get("rodea") and same > 0 and ad > 34
		if _si2:
			e.rodeaT = (e.rodeaT if e.rodeaT != null else MWorld.rnd(0.4, 1.6)) - dt
			_si2 = e.rodeaT <= 0
		if _si2:
			e.rodeaT = MWorld.rnd(2.4, 4.5) / P.get("rodea", NAN)
			var to = p.x + face * 46
			var c2 = floori(float(to) / MWorld.T)
			var r = floori(float(e.y) / MWorld.T)
			var ok = not Mundo.solidPx(to, e.y - 8) and [0, 1].any(func(i = null): return JS.at(MWorld.SOLID, Mundo.at(c2, r + i)) or Mundo.isPlat(c2, r + i)) and not Mundo.solidPx(e.x, e.y - e.h - 40)
			if ok:
				e.salta = true
				e.dir = face
				e.vy = -395
				e.vx = (to - e.x) / 0.72
				e.ground = false
				Sonido.place(e.x, e.y, func(): return Sonido.play("jump"))
				VFX.puff(e.x, e.y, 4, -face)
				e.mando = null
				return true
		if near >= 2 and ad < 78:
			e.dir = face
			var back = not e.edge(-face) and not e.wall
			e.mando = -face * e.speed * 0.7 if ad < 60 and back else 0
			return true
	# Tirador sin altura: sube a lo primero que tenga encima
	var _si3 = shooter and P.get("alto") and dy > -20 and ad > 80 and e.hop <= 0
	if _si3:
		e.altoT = (e.altoT if e.altoT != null else MWorld.rnd(0.5, 2)) - dt
		_si3 = e.altoT <= 0
	if _si3:
		e.altoT = MWorld.rnd(1.6, 3)
		if JS.azar() < P.get("alto", NAN):
			var c3 = floori(float(e.x) / MWorld.T)
			var r2 = floori(float(e.y) / MWorld.T)
			for i2 in range(2, 6):
				if Mundo.isPlat(c3, r2 - i2):
					e.vy = -405
					e.hop = 1
					break
	# arriba se está bien
	if shooter and P.get("alto") and dy > 30 and e.onPlat and e.ve:
		e.hop = max(e.hop, 0.1)
	return false

# Con el método propio ya decidido: prisa si te pillan recargando y un quiebro si les disparas
static func tactica(e = null, want = null, dt = null, p = null, dx = null, dy = null, ad = null):
	var P = MSentidos.PERSONA.get(JS.k(e.kind))
	if not P != null or not Sentidos.libre(e):
		return want
	var g = p.gun
	var seco = g.state == "open" and g.loaded < 2
	if seco and ad < 280 and e.ve != false and P.get("valor", NAN) > 0.35:
		e.cd -= dt * P.get("valor", NAN)
		if not e.olio:
			e.olio = true
			if MEnemies.KINDS.get(JS.k(e.kind)).get("human") and P.get("valor", NAN) > 0.5 and Juego.time > (gritoT if gritoT else 0):
				Sentidos.gritoT = Juego.time + 6
				VFX.word("¡Está seco!", e.x, e.y - e.h - 8)
		if want and want * dx > 0:
			want = want * (1 + P.get("valor", NAN) * 0.4)
	elif not seco:
		e.olio = false
	if P.get("esquiva") and p.muzzle > 0.03 and e.st == "move" and e.ground and not e.quiebro > Juego.time and ad < 300:
		e.quiebro = Juego.time + 1.4
		if JS.azar() < P.get("esquiva", NAN):
			var s = -1 if e.edge(1, 40) else 1 if e.edge(-1, 40) else MWorld.pick([-1, 1])
			e.vy = -190
			e.vx = s * 170
			e.ground = false
			VFX.puff(e.x, e.y, 3, -s)
			return null
	return want

# Hueco a este lado o al otro donde no llega tu línea de tiro y se puede ir andando
static func parapeto(e = null, p = null):
	var r = floori(float(e.y) / MWorld.T)
	var away = 1 if JS.gt(e.x, p.x) else -1
	for s in [away, -away]:
		for i in range(1, 8):
			var x = e.x + s * i * MWorld.T
			var c = floori(float(x) / MWorld.T)
			if Mundo.solidPx(x, e.y - 6) or not (JS.at(MWorld.SOLID, Mundo.at(c, r)) or Mundo.isPlat(c, r)):
				break
			if abs(x - p.x) > 40 and not Mundo.sees(p.x, p.y - 14, x, e.y - 12):
				return x
	return null

static func puerta(e = null, p = null):
	var r = Mundo.room
	var y = floori(float(e.y - 6) / MWorld.T)
	if not r != null:
		return 0
	var _f_out = func(s = null):
		var c = 0 if s < 0 else MWorld.MW - 1
		return not JS.at(MWorld.SOLID, Mundo.at(c, y)) and not JS.at(MWorld.SOLID, Mundo.at(c, y - 1))
	var out = _f_out
	var L = out.call(-1) and JS.lt(e.x, p.x)
	var R0 = out.call(1) and JS.gt(e.x, p.x)
	return -1 if L else 1 if R0 else 0

