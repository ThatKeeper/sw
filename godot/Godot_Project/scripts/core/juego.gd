class_name Juego
extends RefCounted
## Reglas de la partida, comunes a la campaña y al modo Oleadas: oleadas, disparos, objetos, estilo y bucle principal.
# «Game» en js/game.js

static var mode = "title"
static var time = 0
static var wave = 0
static var kills = 0
static var styleV = 0
static var best = 0
static var skills = {}
static var god = false
static var recent = []
static var enemies = []
static var shots = []
static var souls = []
static var dummyBack = []
static var queue = []
static var cam
static var shakeV = 0
static var shakeOn = true
static var frozen = 0
static var slow = 0
static var camp = false
static var fighting = false
# camp: la partida en curso es la campaña (js/campaign/camp.js)
static var delayed = []
static var player
static var brk
static var spawnT
static var acc
static var seven
static var toldCrack
static var cap
static var deadT
static var soulN
static var lead
static var fpsMax
static var shown
static var last
static var rank:
	get:
		return _get_rank()


static func _arranca():
	cam = { x = 0, y = 0 }


static func _get_rank():
	var r = [0]
	for i in MGame.RANKS.size():
		var k = MGame.RANKS[i]
		if styleV >= k[0]:
			r[0] = i
	return r[0]

static func start(wave2 = 0):
	if wave2 == null:
		wave2 = 0
	Juego.camp = false
	Ojo.reset()
	Ojo.v = 0
	Juego.delayed = []
	Hud.boss = null
	Decor.arena()
	Pintor.skyFor(null)
	Sonido.scene()
	Mundo.build()
	FX.clear()
	VFX.clear()
	Juego.player = Jugador.new(31 * MWorld.T, 22 * MWorld.T)
	Juego.enemies = []
	Juego.shots = []
	Juego.souls = []
	Juego.dummyBack = []
	Juego.queue = []
	Juego.recent = []
	Juego.styleV = 0
	Juego.kills = 0
	Juego.slow = 0
	Juego.frozen = 0
	Juego.brk = 0
	Juego.spawnT = 0
	Juego.acc = 0
	Juego.skills = {}
	for i in range(1, wave2):
		if MGame.LEARN.get(str(i)) != null:
			skills[JS.at(MGame.LEARN.get(str(i)), 0)] = true
	player.gun.skill = 1 if skills.get("hands") else 0
	Juego.wave = 0
	Juego.fighting = false
	Juego.snapCam()
	Juego.setMode("play")
	Interfaz.hint("")
	Asist.fresh()
	if wave2 > 0:
		Juego.wave = wave2 - 1
		Juego.nextWave()
		return
	for _d in [[20, 22], [41, 18], [53, 22]]:
		var c = _d[0]
		var r = _d[1]
		enemies.append(Enemigo.new("dummy", c * MWorld.T, r * MWorld.T))
	Juego.toast("Practica con los muñecos", "Dispara a la campana cuando estés listo")

static func toTitle():
	# vuelve a la portada con la arena de fondo
	if Trial.on != null:
		Trial.restore()
		Campana.room = Salas.live(MRooms.ROOMS.get(JS.k(Campana.S.get("room"))))
		var S = Campana.S
		Almacen.guarda(Campana.key(Campana.slot), JS.json_txt(S))
		Nube.touch(Campana.slot)
	Dom.body.dataset.erase("mudo")
	Juego.camp = false
	Juego.fighting = false
	Ojo.reset()
	Hud.boss = null
	Juego.enemies = []
	Juego.shots = []
	Juego.souls = []
	Juego.delayed = []
	FX.clear()
	VFX.clear()
	Juego.shakeV = 0
	Covers.pon()
	Sonido.scene(null)
	Juego.setMode("title")
	Nube.back()

static func setMode(m = null):
	Juego.mode = m
	Wheel.on = false
	Dom.body.dataset.erase("wheel")
	Entrada.clear()
	Interfaz.mode(m)

static func togglePause():
	if mode == "play":
		Juego.setMode("pause")
	elif mode == "pause":
		Juego.setMode("play")
		Sonido.init()

static func toast(a = null, b = null):
	Interfaz.toast(a, b)

static func banner(a = null, b = null):
	Interfaz.toast(a, b)

static func freeze(t = null):
	Juego.frozen = max(frozen, Impacto.parada(t))

static func shake(n = null):
	if JS.t(shakeOn):
		Juego.shakeV = min(10, max(shakeV, n))

static func mouse():
	var k = JS.num(Vista.dpr) / Vista.s
	var _d = Encuadre.raton(Entrada.mx * k, Entrada.my * k)
	var x = _d[0]
	var y = _d[1]
	return { x = x + cam.get("x", NAN), y = y + cam.get("y", NAN) }

# Repetir la misma acción vale cada vez menos: se premia variar.
static func style(kind = null, pts = null):
	var rep = recent.filter(func(k = null): return k == kind).size()
	recent.append(kind)
	if recent.size() > 7:
		recent.pop_front()
	if fighting:
		Juego.styleV = min(460, styleV + pts * max(0.15, 1 - rep * 0.28))

static func gunSound(kind = null, fine = null):
	return { revolver = "fine" if fine else "shot", carabina = "carabina", recortada = "escopeta", fusil = "fusil" }.get(kind)

static func later(t = null, fn = null):
	delayed.append({ t = t, fn = fn })

# Un disparo de cualquier arma. Los números salen de WEAPON; las mejoras de la campaña los modifican aquí.
static func shoot(p = null, _p = null):
	var fine = JS.g(_p, "fine")
	var fanning = JS.g(_p, "fanning")
	var both = JS.g(_p, "both")
	var burst = JS.g(_p, "burst")
	var g = p.gun
	var W = MConfig.WEAPON.get(g.kind)
	var M = g.mods
	var C = camp
	var up = func(id = null): return C and Campana.up(id)
	var dmg = W.get("fine") if fine else W.get("live")
	if C:
		dmg *= 1 + Campana.S.get("temple", 0) * TEMPLE.dmg
	if M.get("estriado") != null:
		dmg *= 1.2
	if up.call("pulso") and p.hp < p.maxHp * 0.4:
		dmg *= 1.35
	if up.call("desenfunde") and p.fresh > 0:
		dmg *= 1.6
		p.fresh = 0
	if up.call("ultima") and g.loaded == 0:
		dmg *= 1.7
	var _si = up.call("septima")
	if _si:
		Juego.seven = ((seven if seven else 0) + 1) % 7
		_si = seven == 0
	if _si:
		dmg *= 2
		Sonido.play("soul", 5)
	if burst:
		dmg *= 0.9
	if C and g.kind == "revolver" and g.loaded == 0 and Exped.done("pacto"):
		dmg *= 1.6
	var n = W.get("pellets", NAN) * (2 if both else 1) + (3 if M.get("postas") != null else 0)
	var spread = W.get("spread", NAN) * (1.25 if both else 1)
	var base = p.aim + (MWorld.rnd(-0.075, 0.075) if fanning else 0)
	var hits = {}
	var end = null
	for i in n:
		var a = base + ((float(i) / (n - 1) - 0.5) * 2 * spread + MWorld.rnd(-0.03, 0.03) if n > 1 else MWorld.rnd(-W.get("spread", NAN), W.get("spread")) if W.get("spread") else 0)
		end = Juego.trace(p, a, W, { fine = fine, dmg = dmg, pierce = W.get("pierce"), hits = hits, mira = M.get("mira") })
		if n == 1:
			Contra.rebota(p, end, a, W, { fine = fine, dmg = dmg, pierce = W.get("pierce"), hits = hits, mira = M.get("mira") })
		var dx = cos(a)
		var dy = sin(a)
		var near = min(W.get("reach", NAN) - 12, end.get("d", NAN))
		FX.line(p.sx + dx * near, p.sy + dy * near, end.get("x"), end.get("y"), MArtPalette.PAL.ember[3] if fine else MArtPalette.PAL.bone[4], 3 if fine or W.get("pierce") else 1, 0.12 if fine else 0.07)
		Destrozos.ray(p.sx, p.sy, end.get("x"), end.get("y"), 2 if W.get("pierce") or fine else 0.7 if n > 1 else 1)
		Entorno.ray(p.sx, p.sy, end.get("x"), end.get("y"), 2 if W.get("pierce") or fine else 0.5 if n > 1 else 1)
		Impactos.splash(p.sx, p.sy, end.get("x"), end.get("y"))
		if n > 1 and i != n >> 1 and end.get("tile") != null:
			Impactos.hit(end.get("x"), end.get("y"), a, end.get("tile"), 0.45)
		if n == 1 or i == n >> 1:
			VFX.shot(p, a, end, fine if fine else n > 1)
	for e in hits:
		var k = hits[e]
		Sonido.play("hit" if JS.g(k, "clean") else "clang")
		if JS.g(k, "clean"):
			Juego.style("hit", 3)
		if fine and (up.call("brasa") or M.get("brasero") != null) and not JS.g(e, "dead") and not JS.g(e, "burn"):
			JS.put(e, "burn", 2.2)
		if W.get("push", NAN) > 1.5 and not MEnemies.KINDS.get(JS.k(JS.g(e, "kind"))).get("heavy") and not JS.g(e, "dead"):
			JS.put(e, "vx", JS.g(k, "dir") * 110 * W.get("push", NAN) * max(0.15, abs(cos(base))))
			JS.put(e, "vy", -110)
			JS.put(e, "ground", false)
	p.muzzle = 0.045
	p.kick = 1
	Sonido.play(Juego.gunSound(g.kind, fine))
	Juego.shake((1.45 if fine else 1) * W.get("shake", NAN))
	if C:
		Sentidos.ruido(p.x, p.y, 430 if g.kind == "fusil" else 390 if g.kind == "recortada" else 310 if g.kind == "carabina" else 290, "tiro")
		Habitos.nota(g.kind, 2 if both else 1)
	# el retroceso también sirve para moverse
	Feats.recoil(p, base, W, { both = both, burst = burst, up = up.call("retroceso") })

static func trace(p = null, a = null, W = null, _p = null):
	var fine = JS.g(_p, "fine")
	var dmg = JS.g(_p, "dmg")
	var pierce = JS.g(_p, "pierce")
	var hits = JS.g(_p, "hits")
	var mira = JS.g(_p, "mira")
	var dx = cos(a)
	var dy = sin(a)
	var side = 1 if dx > 0 else -1
	var seen = {}
	var _f_end = func(x = null, y = null):
		for e in enemies:
			if e.dead or e.rising > 0 or e.under or e.asleep or seen.has(e) or abs(x - e.x) > e.w / 2.0 + 2 or y > e.y + 1 or y < e.y - e.h - 2:
				continue
			JS.mete(seen, e, true)
			var d = JS.hypot(x - p.get("sx"), y - p.get("sy"))
			var close = d < W.get("stop", NAN) if W.get("stop") else W.get("stop")
			var headish = y < e.y - e.h + 9
			var far = 0.55 if W.get("pellets", NAN) > 1 and d > 90 else 1
			var K = MEnemies.KINDS.get(JS.k(e.kind))
			var M = p.get("gun").mods
			var extra = (1.3 if JS.t(M.get("plata")) and (K.get("undead") or K.get("ghost")) else 1) * (1.4 if M.get("alza") != null and d > 160 else 1) * (1.4 if M.get("punta") != null and (K.get("heavy") or K.get("boss")) else 1)
			var clean = e.damage(dmg * far * extra, {
				dir = side, fine = fine, x = x, y = y, head = W.get("head", NAN) * (1.35 if JS.t(mira) else 1), pierce = pierce,
				stop = close if close else (headish if pierce else pierce), a = a, arma = p.get("gun").kind,
			 })
			if clean == null:
				continue
			JS.mete(hits, e, { clean = clean, dir = side })
			if not (fine or pierce) or MEnemies.KINDS.get(JS.k(e.kind)).get("heavy"):
				return true
		for b in Mundo.barrels:
			if b.get("on") and abs(x - b.get("x", NAN)) < 8 and y < b.get("y", NAN) and y > b.get("y", NAN) - 17:
				b.fuse = 0.001
				return true
		if camp and Artes.tiro(x, y, side, W):
			return true
		if shots.size() and Contra.tiraBala(x, y, shots) != null and not (fine or pierce):
			return true
		for b2 in shots:
			if b2.get("kind") == "dyn" and JS.hypot(x - b2.get("x", NAN), y - b2.get("y", NAN)) < 9:
				b2.fuse = 0.001
				return true
			if b2.get("kind") == "barreno" and JS.hypot(x - b2.get("x", NAN), y - b2.get("y", NAN)) < 13:
				b2.shot = true
				b2.fuse = 0.001
				return true
			if b2.get("kind") == "thrown" and b2.get("life", NAN) > 0 and JS.hypot(x - b2.get("x", NAN), y - b2.get("y", NAN)) < 12:
				Coin.hit(b2)
				return true
		if not Mundo.arena:
			return false
		var bell = Mundo.bell
		var tg = Mundo.target
		if JS.hypot(x - bell.get("x", NAN), y - bell.get("y", NAN)) < bell.get("r", NAN) + 1:
			Juego.ringBell(side)
			return true
		if not tg.get("hit") and JS.hypot(x - tg.get("x", NAN), y - tg.get("y", NAN)) < tg.get("r", NAN) + 1:
			Mundo.openGate()
			VFX.burst(tg.get("x"), tg.get("y"), 34, [MArtPalette.PAL.crimson[4], MArtPalette.PAL.ember[4]], 0.16, 10)
			VFX.word("¡CLING!", tg.get("x"), tg.get("y", NAN) - 10)
			return true
		return false
	var end = Mundo.ray(p.get("sx"), p.get("sy"), dx, dy, W.get("range"), _f_end)
	if camp and end.get("tile"):
		var c = floori(float(end.get("x", NAN)) / MWorld.T)
		var r = floori(float(end.get("y", NAN)) / MWorld.T)
		if (end.get("tile") == MWorld.CRACK or end.get("tile") == MWorld.PLANKS) and W.get("pellets", NAN) > 1 and end.get("d", NAN) < 120:
			Campana.breakTile(c, r)
		elif end.get("tile") == MWorld.SEAL and pierce:
			Campana.breakTile(c, r)
		elif (end.get("tile") == MWorld.CRACK or end.get("tile") == MWorld.SEAL) and not toldCrack:
			Juego.toldCrack = true
			Interfaz.say("Tapia maciza: hace falta algo que atraviese la piedra" if end.get("tile") == MWorld.SEAL else "La roca está agrietada: hace falta algo más bruto")
	return end

# La aureola del guardián devuelve la bala
static func bounce(e = null, o = null):
	var p = player
	var a = atan2(p.y - 14 - o.get("y", NAN), p.x - o.get("x", NAN)) + MWorld.rnd(-0.2, 0.2)
	if shots.size() < 60:
		shots.append({ kind = "holy", x = o.get("x", NAN) + cos(a) * 14, y = o.get("y"), vx = cos(a) * 240, vy = sin(a) * 240, life = 2, dmg = 8 })

static func blast(x = null, y = null, rad = null, dmg = null, mine = false):
	if mine == null:
		mine = false
	# explosión genérica: dinamita y barriles comparten reglas
	Sonido.play("boom")
	Juego.shake(8)
	VFX.explosion(x, y, rad)
	if camp:
		Sentidos.ruido(x, y, 480, "boom")
	for e in enemies:
		if not e.dead and JS.hypot(e.x - x, e.y - e.h / 2.0 - y) < rad:
			e.damage(dmg, { dir = -1 if JS.lt(e.x, x) else 1, blast = true })
	if not mine and JS.hypot(player.x - x, player.y - 12 - y) < rad * 0.66:
		player.hurt(20, x)
	if mine:
		Feats.blown(x, y, rad, true)
	if camp:
		Artes.golpe(x, y, rad * 0.7, 0, 260)
	for o in Mundo.barrels:
		if o.get("on") and not o.get("fuse") and JS.hypot(o.get("x", NAN) - x, o.get("y", NAN) - y) < rad:
			o.fuse = 0.12
	if camp:
		Campana.blastTiles(x, y, rad)

static func ghostBlast(x = null, y = null):
	Anomalias.evento("hueco", x, y, 1.4, 0.8)
	Ambiente.gust(x, y, 90, 0.7)
	VFX.burst(x, y, 60, [MArtPalette.PAL.violet[3], MArtPalette.PAL.violet[4]], 0.2, 12)
	VFX.ringOut(x, y, 46, MArtPalette.PAL.violet[4])
	Sonido.play("boom")
	Juego.shake(4)
	var p = player
	if JS.hypot(p.x - x, p.y - 12 - y) < 42:
		p.hurt(14, x)
	for e in enemies:
		if not e.dead and JS.hypot(e.x - x, e.y - 12 - y) < 42:
			e.damage(28, { dir = -1 if JS.lt(e.x, x) else 1, blast = true })

static func pillar(x = null, y = null, delay = null):
	shots.append({ kind = "pillar", x = MWorld.clamp(x, 20, MWorld.WORLD_W - 20), y = y, vx = 0, vy = 0, wait = delay, life = delay + 0.35, dmg = 15 })

static func spike(x = null, y = null, delay = null):
	if x < 24 or x > MWorld.WORLD_W - 24 or not JS.at(MWorld.SOLID, Mundo.at(floori(float(x) / MWorld.T), floori(float(y + 4) / MWorld.T))):
		return
	shots.append({ kind = "spike", x = x, y = y, vx = 0, vy = 0, wait = delay + 0.18, life = delay + 0.55, dmg = 13 })

static func ringBell(side = null):
	var b = Mundo.bell
	b.swing = side
	Sonido.play("bell")
	VFX.bell(b, fighting and b.get("cd", NAN) <= 0)
	if camp and not fighting and not Campana.bell():
		return
	if not fighting:
		if wave == 0:
			Juego.nextWave()
			b.cd = 6
		else:
			Juego.brk = min(brk, 0.01)
		return
	if b.get("cd", NAN) > 0:
		return
	b.cd = 14
	Juego.shake(4)
	Juego.style("bell", 24)
	for e in enemies:
		if not e.rising > 0 and JS.hypot(e.x - b.get("x", NAN), e.y - b.get("y", NAN)) < 330:
			e.stun = 1.8
			e.go("move")

static func explode(b = null):
	b.on = false
	b.fuse = 0
	var x = b.get("x")
	var y = b.get("y", NAN) - 8
	var rad = 64
	Destrozos.barrel(b.get("x"), b.get("y"))
	if camp:
		Artes.golpe(x, y, 46, 0, 260)
	Sonido.play("boom")
	Juego.shake(9)
	Juego.freeze(0.05)
	VFX.explosion(x, y, rad)
	if camp:
		Sentidos.ruido(x, y, 480, "boom")
	for e in enemies:
		if not e.dead and JS.hypot(e.x - x, e.y - e.h / 2.0 - y) < rad:
			e.damage(MConfig.CFG.dmg.barrel, { dir = -1 if JS.lt(e.x, x) else 1, blast = true })
			Juego.style("barrel", 16)
	if JS.hypot(player.x - x, player.y - 12 - y) < 42:
		player.hurt(16, x)
		Feats.blown(x, y, rad * 0.7)
	for o in Mundo.barrels:
		if not JS.eq(o, b) and o.get("on") and not o.get("fuse") and JS.hypot(o.get("x", NAN) - x, o.get("y", NAN) - y) < rad:
			o.fuse = 0.12
	if Mundo.arena and JS.hypot(68 * MWorld.T - x, 20 * MWorld.T - y) < rad:
		Mundo.breakPlanks()
	if camp:
		Campana.blastTiles(x, y, rad)

static func hotBrass(p = null, n = null):
	# los casquillos calientes aturden a quien esté encima
	for e in enemies:
		if e.dead or e.rising > 0 or MEnemies.KINDS.get(JS.k(e.kind)).get("heavy") or JS.eq(e.kind, "dummy") or e.under or e.asleep or JS.hypot(e.x - p.x, e.y - p.y) > 36:
			continue
		e.damage(n, { dir = -1 if JS.lt(e.x, p.x) else 1, y = e.y })
		e.stun = max(e.stun, 0.35)
		if e.st != "lunge":
			e.go("move")
		Juego.style("brass", 14)

static func nextWave():
	Asist.fresh()
	Juego.wave += 1
	Juego.fighting = true
	Juego.enemies = []
	Juego.dummyBack = []
	var list = JS.at(MGame.WAVES, wave - 1)
	if not list != null:
		list = []
		var i = 0
		while i < wave * 2 + 5:
			list.append("brute" if i % 5 == 2 else "gunner" if i % 2 else "raider")
			i += 1
	Juego.queue = list.duplicate()
	Juego.spawnT = 0.4
	Juego.cap = min(9, 4 + wave)
	var _t = {"1": "Los muertos oyen la campana", "3": "El coloso para las balas de frente: rodéalo o espera a que falle"}.get(str(wave))
	Juego.toast("Oleada " + JS.s(wave), _t if _t else "")

static func spawn(kind = null):
	var p = player
	var _f_far = func(s = null):
		var d = JS.hypot(s.get("x", NAN) - p.x, s.get("y", NAN) - p.y)
		return d > 120 and d < 460
	var far = Mundo.spawns.filter(_f_far)
	var s2 = MWorld.pick(far if far.size() else Mundo.spawns)
	enemies.append(Enemigo.new(kind, s2.get("x", NAN) + MWorld.rnd(-8, 8), s2.get("y")))

static func runWaves(dt = null):
	if camp and not Mundo.arena:
		return
	if not fighting:
		if wave == 0:
			for d in dummyBack:
				d.t = d.get("t") - dt
				if d.get("t") <= 0:
					enemies.append(Enemigo.new("dummy", d.get("x"), d.get("y")))
			Juego.dummyBack = dummyBack.filter(func(d2 = null): return d2.get("t", NAN) > 0)
		else:
			var _si = brk > 0
			if _si:
				Juego.brk -= dt
				_si = brk <= 0
			if _si:
				Juego.nextWave()
		return
	Juego.spawnT -= dt
	if queue.size() and spawnT <= 0 and enemies.size() < cap:
		Juego.spawn(queue.pop_front())
		Juego.spawnT = MWorld.rnd(0.5, 1.3)
	if queue.size() or enemies.size() or player.dead:
		return
	Juego.fighting = false
	Juego.brk = 8
	Juego.slow = 0.5
	Mundo.refill()
	Scenery.clean(0.5)
	if camp:
		return Campana.waveDone(wave)
	if wave > best:
		Juego.best = wave
		Almacen.guarda("seis-tumbas-mejor", best)
	var l = MGame.LEARN.get(str(wave))
	if l != null and not skills.get(JS.at(l, 0)):
		skills[JS.at(l, 0)] = true
		if JS.at(l, 0) == "hands":
			player.gun.skill = 1
		Sonido.play("learn")
		Juego.toast("Aprendes: " + JS.at(l, 1), JS.at(l, 2))
	else:
		Juego.toast("Oleada superada", "Has completado la demo. A partir de aquí no hay final" if wave == 5 else "")

static func lose():
	Juego.slow = 1.1
	Juego.deadT = 0.9
	var p = player
	VFX.ink(p.x, p.y - 14, 0, 26, MArtPalette.PAL.ink, 1.6)
	VFX.ink(p.x, p.y - 14, 0, 14, MArtPalette.PAL.crimson[3], 1.4)
	VFX.concentrate(p.x, p.y - 14, 0.35, MArtPalette.PAL.crimson[1])

static func step(dt = null):
	if camp and Campana.busy(dt):
		return
	if frozen > 0:
		Juego.frozen -= dt
		return
	if Asist.hold(dt):
		return
	if slow > 0:
		Juego.slow -= dt
		dt *= 0.35
	Wheel.update(dt)
	if Wheel.on:
		dt *= MConfig.CFG.radial
	Ojo.update(dt)
	var real = dt
	var slow2 = Ojo.on or Ojo.firing > 0
	var pd = dt
	if slow2:
		dt *= MConfig.CFG.eye.world
		pd *= MConfig.CFG.eye.hero
	Juego.time += dt
	var p = player
	if not p.dead:
		p.update(pd)
	else:
		p.vy = min(MConfig.CFG.maxFall, p.vy + MConfig.CFG.gravity * dt)
		p.vx = p.vx * pow(0.05, dt)
		p.hurtT = 0
		p.flash = 0
		Mundo.move(p, dt)
		Juego.deadT -= dt
		if deadT <= 0:
			return Trial.on.lost.call() if Trial.on != null else Juego.setMode("dead")
	# una interacción puede haber abierto un menú
	if mode != "play":
		return
	p.muzzle = max(0, (p.muzzle if p.muzzle else 0) - dt)
	for e in enemies:
		if not e.dead and not Secret.still:
			Sonido.from = e
			e.update(dt * Asist.slow * (Otra.speed * Cielo.pace(e) if Juego.camp else 1))
			Sonido.from = null
	Juego.enemies = enemies.filter(func(e2 = null): return not e2.dead)
	if delayed.size():
		for d in delayed:
			d.t = d.get("t") - dt
		var due = delayed.filter(func(d2 = null): return d2.get("t", NAN) <= 0)
		if due.size():
			Juego.delayed = delayed.filter(func(d2 = null): return d2.get("t", NAN) > 0)
			for d2 in due:
				d2.fn.call()
	Mundo.update(dt)
	Juego.updateShots(dt)
	Juego.updateSouls(dt)
	FX.update(dt)
	Juego.runWaves(dt)
	if camp:
		Campana.update(dt, real)
	if mode != "play":
		return
	Juego.styleV = max(0, styleV - dt * (5 + rank * 3.2))
	Juego.moveCam(real)

static func updateShots(real = null):
	var p = player
	for b in shots:
		var dt = real if b.get("mine") else real * Asist.slow * Trastorno.paso(b.get("x"), b.get("y"))
		b.life = b.get("life") - dt
		if b.get("kind") == "barreno":
			Special.tick(b, dt)
			continue
		if b.get("home") and not b.get("mine") and not p.dead:
			var a = atan2(p.y - 14 - b.get("y", NAN), p.x - b.get("x", NAN))
			var v = JS.hypot(b.get("vx", NAN), b.get("vy", NAN))
			b.vx = b.get("vx") + cos(a) * b.get("home", NAN) * dt
			b.vy = b.get("vy") + sin(a) * b.get("home", NAN) * dt
			var _t = JS.hypot(b.get("vx", NAN), b.get("vy", NAN))
			var n = _t if _t else 1
			b.vx = b.get("vx") * (v / n)
			b.vy = b.get("vy") * (v / n)
		if b.get("busca"):
			Contra.guia(b, dt)
		if b.get("grav"):
			b.vy = b.get("vy") + MConfig.CFG.gravity * b.get("grav", NAN) * dt
		if b.get("ax"):
			b.vx = b.get("vx") + b.get("ax", NAN) * dt
			b.vy = b.get("vy") + b.get("ay", NAN) * dt
		b.x = b.get("x") + b.get("vx", NAN) * dt
		b.y = b.get("y") + b.get("vy", NAN) * dt
		if b.get("kind") == "pillar" or b.get("kind") == "spike":
			# peligros anunciados que brotan en un punto fijo
			if b.get("wait", NAN) > 0:
				b.wait = b.get("wait") - dt
				if b.get("wait") <= 0:
					Sonido.play("rayo" if b.get("kind") == "pillar" else "pua")
					if b.get("kind") == "pillar":
						Juego.shake(1.5)
				continue
			if abs(p.x - b.get("x", NAN)) < 14 and JS.gt(p.y, b.get("y", NAN) - 150) and p.y - p.h < b.get("y", NAN) if b.get("kind") == "pillar" else abs(p.x - b.get("x", NAN)) < 12 and JS.gt(p.y, b.get("y", NAN) - 30) and p.y - p.h < b.get("y", NAN):
				p.hurt(b.get("dmg"), b.get("x", NAN) + (-1 if JS.gt(p.x, b.get("x")) else 1))
			continue
		if b.get("kind") == "dyn":
			# rebota y revienta; un tiro la adelanta
			b.fuse = b.get("fuse") - dt * (0.7 if Cielo.wet and not b.get("mine") else 1)
			if JS.azar() < dt * 40:
				FX.add(b.get("x"), b.get("y", NAN) - 4, MWorld.rnd(-20, 20), -40, 0.3, MArtPalette.PAL.ember[3], 2, 0)
			if b.get("fuse", NAN) <= 0:
				b.life = 0
				Juego.blast(b.get("x"), b.get("y"), 58, 60, b.get("mine"))
				continue
			if Mundo.solidPx(b.get("x"), b.get("y", NAN) + 3) or b.get("vy", NAN) > 0 and Mundo.isPlat(floori(float(b.get("x", NAN)) / MWorld.T), floori(float(b.get("y", NAN) + 3) / MWorld.T)):
				b.y = b.get("y") - b.get("vy", NAN) * dt
				b.vy = 0 if abs(b.get("vy", NAN)) < 50 else -b.get("vy", NAN) * b.get("bounce", NAN)
				b.vx = b.get("vx") * 0.6
			if Mundo.solidPx(b.get("x", NAN) + sign(b.get("vx", NAN)) * 3, b.get("y")):
				b.x = b.get("x") - b.get("vx", NAN) * dt
				b.vx = b.get("vx") * -0.5
			if not b.get("mine"):
				continue
		if b.get("kind") == "thrown":
			if Mundo.solidPx(b.get("x"), b.get("y")):
				b.life = 0
				Sonido.play("moneda")
			continue
		if b.get("wave"):
			# onda de choque: corre por el suelo, se salta
			if Mundo.solidPx(b.get("x"), b.get("y")) or not Mundo.solidPx(b.get("x"), b.get("y", NAN) + 8) and not Mundo.isPlat(floori(float(b.get("x", NAN)) / MWorld.T), floori(float(b.get("y", NAN) + 8) / MWorld.T)):
				b.life = 0
			if JS.azar() < dt * 60:
				FX.add(b.get("x"), b.get("y", NAN) + 4, MWorld.rnd(-20, 20), MWorld.rnd(-130, -50), 0.35, MWorld.pick(["#bd9355", "#4d3120"]), 3, 400)
			if abs(b.get("x", NAN) - p.x) < 11 and JS.gt(p.y, b.get("y", NAN) - 6) and p.y - p.h < b.get("y", NAN):
				p.hurt(b.get("dmg"), b.get("x", NAN) - b.get("vx", NAN))
			continue
		# ellos también saben para qué sirve un barril
		if b.get("kind") == "lead" and not b.get("mine") and b.get("from") and MEnemies.KINDS.get(JS.k(b.get("from").kind)).get("human"):
			var k = JS.busca(Mundo.barrels, func(k2 = null): return k2.get("on") and not k2.get("fuse") and abs(b.get("x", NAN) - k2.get("x", NAN)) < 8 and b.get("y", NAN) < k2.get("y", NAN) and b.get("y", NAN) > k2.get("y", NAN) - 17)
			if k != null:
				k.fuse = 0.001
				b.life = 0
				continue
		if Mundo.solidPx(b.get("x"), b.get("y")):
			b.life = 0
			Luces.spark(b.get("x"), b.get("y"), 90, Estelas.tone(b)[1], 0.7, 0.12)
			var lead2 = b.get("kind") == "lead"
			VFX.burst(b.get("x"), b.get("y"), 9 if lead2 else 13, ["#7a8f3a", "#c4d66a"] if b.get("kind") == "acid" else [MArtPalette.PAL.sand[4], MArtPalette.PAL.bone[4]] if lead2 else [MArtPalette.PAL.ember[3], MArtPalette.PAL.ember[4]] if b.get("kind") == "holy" or b.get("kind") == "coin" else [MArtPalette.PAL.violet[3], MArtPalette.PAL.violet[4]], 0.1, 6)
			if b.get("kind") == "acid":
				Juego.pool(b.get("x"), b.get("y"))
			continue
		if b.get("mine"):
			for e in enemies:
				if not e.dead and not e.under and not e.asleep and not e.rising > 0 and abs(b.get("x", NAN) - e.x) < e.w / 2.0 + 5 and JS.lt(b.get("y"), e.y) and b.get("y", NAN) > e.y - e.h - 4:
					if b.get("kind") == "dyn":
						b.fuse = 0.001
						break
					if e.damage(b.get("golpe") if b.get("golpe") else MConfig.CFG.dmg.parry, { dir = sign(b.get("vx", NAN)), fine = true, x = b.get("x"), y = b.get("y") }) == null:
						continue
					Sonido.play("hit")
					Juego.freeze(0.05)
					b.life = 0
					Contra.acierta(b, e)
					break
			for k3 in Mundo.barrels:
				if k3.get("on") and abs(b.get("x", NAN) - k3.get("x", NAN)) < 12 and b.get("y", NAN) < k3.get("y", NAN) and b.get("y", NAN) > k3.get("y", NAN) - 18:
					k3.fuse = 0.001
					b.life = 0
		elif abs(b.get("x", NAN) - p.x) < 7 and JS.lt(b.get("y"), p.y) and b.get("y", NAN) > p.y - Feats.tall(p) and not p.dead:
			if p.dashT > 0 and not b.get("dodged"):
				b.dodged = true
				Juego.style("dodge", 10)
				Ojo.gain("dodge")
			if p.hurt(b.get("dmg"), b.get("x", NAN) - b.get("vx", NAN)):
				b.life = 0
				if b.get("kind") == "contrato" and not p.dead:
					p.embargo = {"k": p.gun.kind, "t": 5, "max": 5}
					Sonido.play("gate")
					VFX.word("¡EMBARGO!", p.x, p.y - 40)
	Juego.shots = shots.filter(func(b2 = null): return b2.get("life", NAN) > 0)

static func pool(x = null, y = null):
	# charco de ácido: molesta el sitio unos segundos
	if camp:
		Campana.pools.append({ x = x, y = floori(float(y) / MWorld.T) * MWorld.T, t = 3.2 })
		if Campana.pools.size() > 14:
			Campana.pools.pop_front()

static func updateSouls(dt = null):
	# curan, pero hay que acercarse a por ellas
	var p = player
	for s in souls:
		s.t = s.get("t") - dt
		var dx = p.x - s.get("x", NAN)
		var dy = p.y - 14 - s.get("y", NAN)
		var _t = JS.hypot(dx, dy)
		var d = _t if _t else 1
		var pull = (230 if Campana.up("iman") else 120) if camp else 82
		if d < pull and s.get("t", NAN) < 6.7 and not p.dead:
			s.vx = s.get("vx") + float(dx) / d * 1500 * dt
			s.vy = s.get("vy") + float(dy) / d * 1500 * dt
			s.vx = s.get("vx") * (1 - 4 * dt)
			s.vy = s.get("vy") * (1 - 4 * dt)
		else:
			s.vx = s.get("vx") * (1 - 3 * dt)
			s.vy = s.get("vy", NAN) * (1 - 3 * dt) + sin(time * 4 + s.get("x", NAN)) * 40 * dt
		var nx = s.get("x", NAN) + s.get("vx", NAN) * dt
		var ny = s.get("y", NAN) + s.get("vy", NAN) * dt
		if not Mundo.solidPx(nx, s.get("y")):
			s.x = nx
		if not Mundo.solidPx(s.get("x"), ny):
			s.y = ny
		if d < 12 and not p.dead:
			s.t = 0
			if not Otra.has_("sangre"):
				p.heal((MConfig.CFG.soul.iman if Campana.up("iman") else MConfig.CFG.soul.camp) if camp else MConfig.CFG.soul.arena)
			if camp:
				Campana.S.souls = JS.num(Campana.S.get("souls")) + 1
				if Campana.up("luto") and not Ojo.on:
					Ojo.v = min(Ojo.max_, JS.num(JS.mas(Ojo.v, 2)))
			Juego.soulN = ((soulN if soulN else 0) + 1) % 6
			Sonido.play("soul", soulN)
			VFX.streaks(p.x, p.y - 14, -PI / 2.0, 0.8, 3, 24, MArtPalette.PAL.ember[3], 0.14, false)
	Juego.souls = souls.filter(func(s2 = null): return s2.get("t", NAN) > 0)

static func camTarget():
	var p = player
	var k = JS.num(Vista.dpr) / Vista.s
	var lx = (Entrada.mx * k - Vista.w / 2.0) * 0.24
	var ly = (Entrada.my * k - Vista.h / 2.0) * 0.3
	var v = abs(p.vx) - 220
	# con mucha carrera la cámara se adelanta
	Juego.lead = (lead if lead else 0) + ((sign(p.vx) * min(110, v * 0.3) if v > 0 else 0) - (lead if lead else 0)) * 0.03
	var cx = p.x + MWorld.clamp(lx, -70, 70) + lead - Vista.w / 2.0
	var cy = p.y - 24 + MWorld.clamp(ly, -60, 60) - Vista.h / 2.0
	if camp and not Mundo.arena:
		# en las salas la cámara no enseña lo que hay fuera
		var _d = Encuadre.desvio(p)
		var ex = JS.at(_d, 0)
		var ey = JS.at(_d, 1)
		cx += ex
		cy += ey
		if Campana.focus != null:
			cx = Campana.focus.get("x", NAN) - Vista.w / 2.0
			cy = Campana.focus.get("y", NAN) - Vista.h / 2.0
		var top = -70 if Salas.sky(Mundo.room) else 0
		return {
			x = (MWorld.WORLD_W - Vista.w) / 2.0 if Vista.w >= MWorld.WORLD_W else MWorld.clamp(cx, 0, MWorld.WORLD_W - Vista.w),
			y = float(MWorld.WORLD_H - Vista.h) / (1 if top else 2) if Vista.h >= MWorld.WORLD_H else MWorld.clamp(cy, top, MWorld.WORLD_H - Vista.h),
		 }
	return {
		x = (MWorld.WORLD_W - Vista.w) / 2.0 if Vista.w >= MWorld.WORLD_W else MWorld.clamp(cx, 0, MWorld.WORLD_W - Vista.w),
		y = min(cy, MWorld.WORLD_H - Vista.h),
	 }

static func snapCam():
	var c = Juego.camTarget()
	cam.x = c.get("x")
	cam.y = c.get("y")

static func moveCam(dt = null):
	var c = Juego.camTarget()
	var k = 1 - pow(0.0015, dt)
	cam.x = cam.get("x") + (c.get("x", NAN) - cam.get("x", NAN)) * k
	cam.y = cam.get("y") + (c.get("y", NAN) - cam.get("y", NAN)) * k
	Juego.shakeV = max(0, shakeV - dt * 26)

static func loop(now = null):
	JS.requestAnimationFrame(func(t = null): return Juego.loop(t))
	if fpsMax and now - (shown if shown else 0) < 1000.0 / fpsMax - 2:
		return
	Juego.shown = now
	var raw = now - (last if last != null else now)
	var dt = min(0.05, max(0, raw) / 1000.0)
	Juego.last = now
	Sonido.heat = 1 if mode == "play" and fighting or mode == "debug" and Secret.hot else 0
	if camp:
		Campana.clock(dt, mode)
	Nube.tick()
	if mode == "play":
		Juego.acc += dt * Secret.speed * JS.num(Asist.speed)
		while acc >= MGame.STEP and mode == "play":
			Secret.step(MGame.STEP)
			Juego.step(MGame.STEP)
			Secret.after()
			Juego.acc -= MGame.STEP
	elif mode == "title":
		Juego.time += dt
		# el pistolero espera junto a la zanja mientras la cámara respira
		Mundo.update(dt)
		cam.x = player.x - Vista.w * (0.56 if Vista.w > 330 else 0.5) + sin(time * 0.25) * 5
		cam.y = MWorld.WORLD_H - Vista.h - 8 if Mundo.arena else MWorld.clamp(player.y - Vista.h * 0.72, 0, max(0, MWorld.WORLD_H - Vista.h))
		if not Mundo.arena:
			cam.x = MWorld.clamp(cam.get("x"), 0, max(0, MWorld.WORLD_W - Vista.w))
	if mode == "talk":
		Juego.time += dt
		Dialogo.update(dt)
		Retrato.tick(dt)
	if mode == "cine":
		Juego.time += dt
		Cine.update(dt)
	Perfiles.measure(raw)
	Mando.poll(dt)
	Tactil.poll(dt)
	if Fogata.on and JS.eq(Menus.tab, "rest") and mode == "menu":
		Fogata.draw(dt)
	if Mesa.on and JS.eq(Menus.tab, "mesa") and mode == "menu":
		Mesa.draw(dt)
	Pintor.tick(dt)
	Pintor.frame()
	Interfaz.update()

