class_name Movimientos
extends RefCounted
## LOS DIEZ JEFES DE LA LEALTAD. Comparten un repertorio (Moves) y cada uno tiene su partitura (SCORE): qué sabe hacer en cada
## fase, a qué distancia y cuánto se queda descubierto después. El Falsario usa el repertorio de los demás: por eso está escrito así.
## might: cuánto más duelen los golpes mientras dura su pelea (lo aplica Player.hurt)
# «Moves» en js/boss-seis.js



static func _arranca():
	pass


static func start(e = null, k = null, o = null):
	if o == null:
		o = {}
	e.mv = JS.une([{"k": k, "tell": 0.5, "rest": 0.5, "cd": 0.35, "p0": "wind", "p1": "lunge"}, JS.dic(o)])
	var m = e.mv
	if e.plus:
		Bravo.tune(m)
	e.n = 0
	e.hitDone = false
	e.go("aim" if m.get("aimed") else "windup")
	e.pose = m.get("p0")
	e.aim = atan2(Juego.player.y - 13 - (e.y - 18), Juego.player.x - e.x)
	if m.get("word"):
		VFX.word(m.get("word"), e.x, e.y - e.h - 12)
	Sonido.play("warn")
	return 0

static func act(e = null, m = null):
	e.go("act")
	e.pose = m.get("p1")

static func end(e = null):
	e.vx *= 0.3
	e.go("open")
	e.pose = e.mv.get("p2") if e.mv.get("p2") else "rest"
	e.under = false
	return 0

static func run(e = null, dt = null, p = null, dx = null, dy = null, ad = null):
	var m = e.mv
	if not m != null:
		return
	if e.st == "move":
		e.pose = null
		e.mv = null
		e.under = false
		return
	if e.st == "open":
		if e.t > m.get("rest", NAN):
			var n = m.get("then")
			e.go("move")
			e.pose = null
			e.mv = null
			e.cd = m.get("cd")
			if n != null:
				return Movimientos.start(e, n.get("k"), n)
		return 0
	if e.st == "windup" or e.st == "aim":
		if e.t < m.get("tell", NAN) - 0.14:
			e.dir = 1 if dx > 0 else -1
			e.aim = atan2(p.y - 13 - (e.y - 18), dx)
		if e.t > m.get("tell", NAN):
			Movimientos.act(e, m)
		return 0
	return JS.metodo(Movimientos, m.get("k"), [e, dt, p, dx, dy, ad, m])

static func every(e = null, m = null, f = null):
	var k = floori(e.t / (m.get("gap") if m.get("gap") else 0.1))
	if k >= e.n and e.n < m.get("n", NAN):
		var _t = e.n
		e.n += 1
		f.call(_t)
	return e.n >= m.get("n", NAN) and e.t > m.get("n", NAN) * (m.get("gap") if m.get("gap") else 0.1)

static func fx(e = null, m = null):
	if m.get("sfx") != "":
		Sonido.play(m.get("sfx") if m.get("sfx") else "eshot")
	if not m.get("shot") != null or m.get("shot").get("kind") == "lead":
		VFX.muzzle(e, e.aim, 18)

static func shot(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_over = func(i = null):
		if m.get("track"):
			e.aim = atan2(p.y - 13 - (e.y - 18), dx)
			e.dir = 1 if dx > 0 else -1
		e.throwShot(e.aim + m.get("spread", 0) * (i - (m.get("n", NAN) - 1) / 2.0), m.get("v") if m.get("v") else 400, JS.une([{"kind": "lead", "dmg": 12, "h": 18, "d": 18}, m.get("shot")]))
		Movimientos.fx(e, m)
	var over = Movimientos.every(e, m, _f_over)
	return Movimientos.end(e) if over else 0

static func fan(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_n = func(_x = null):
		if e.n > 0:
			e.aim = atan2(p.y - 13 - (e.y - 18), dx)
		for i in range(m.get("n")):
			e.throwShot(e.aim + (i - (m.get("n", NAN) - 1) / 2.0) * m.get("spread", NAN), m.get("v") if m.get("v") else 330, JS.une([{"kind": "lead", "dmg": 11, "h": 18, "d": 18}, m.get("shot")]))
		Movimientos.fx(e, m)
		e.vx -= cos(e.aim) * m.get("kick", 0)
	var over = Movimientos.every(e, JS.une([{"gap": 0.32}, JS.dic(m), {"n": m.get("times") if m.get("times") else 1}]), _f_n)
	return Movimientos.end(e) if over else 0

static func ring(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_n = func(k = null):
		for i in range(m.get("n")):
			e.throwShot(i * MArtPixel.TAU_ / m.get("n", NAN) + k * 0.2, m.get("v") if m.get("v") else 170, JS.une([{"kind": "tinta", "dmg": 12, "h": 24, "d": 16}, m.get("shot")]))
		Sonido.play(m.get("sfx") if m.get("sfx") else "escupe")
	var over = Movimientos.every(e, JS.une([{"gap": 0.4}, JS.dic(m), {"n": m.get("times") if m.get("times") else 1}]), _f_n)
	return Movimientos.end(e) if over else 0

static func lob(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_over = func(i = null):
		var t = m.get("air") if m.get("air") != null else MWorld.rnd(0.75, 1.05)
		var g = m.get("g") if m.get("g") else 0.6
		e.throwShot(0, 0, JS.une([{"kind": "brasa", "vx": (dx + (i - (m.get("n", NAN) - 1) / 2.0) * (m.get("w") if m.get("w") else 50) + MWorld.rnd(-10, 10)) / JS.num(t), "vy": float(dy + 24) / JS.num(t) - MConfig.CFG.gravity * g * JS.num(t) / 2.0, "grav": g, "h": 30, "d": 0, "dmg": 13}, m.get("shot")]))
		Sonido.play(m.get("sfx") if m.get("sfx") else "whip")
	var over = Movimientos.every(e, m, _f_over)
	return Movimientos.end(e) if over else 0

static func rain(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_over = func(i = null):
		var x = MWorld.clamp(p.x + p.vx * 0.3 + (1 if i % 2 else -1) * MWorld.rnd(0, m.get("w") if m.get("w") else 90) * (1 if i % 3 else 0), 3 * MWorld.T, MWorld.WORLD_W - 3 * MWorld.T)
		var up = min(190, Mundo.ray(x, p.y - 20, 0, -1, 200).get("d", NAN) - 12)
		if up > 40:
			Juego.shots.append(JS.une([{"kind": "sello", "x": x, "y": p.y - 20 - up, "vx": 0, "vy": 30, "grav": 0.32, "life": 3, "dmg": 13, "from": e}, m.get("shot")]))
		Sonido.play(m.get("sfx") if m.get("sfx") else "papel")
	var over = Movimientos.every(e, m, _f_over)
	return Movimientos.end(e) if over else 0

static func wave(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_gap = func(_x = null):
		var x2 = e.x + e.dir * (e.w + 10)
		e.dir = 1 if dx > 0 else -1
		Sonido.play("slam")
		Juego.shake(6)
		VFX.slamAt(x2, e.y)
		if abs(p.x - x2) < 30 and abs(p.y - e.y) < 34:
			p.hurt(17, e.x)
		for s in [-1, 1]:
			Juego.shots.append({
				wave = true, x = x2 + s * 12, y = e.y - 5, vx = s * (m.get("v") if m.get("v") else 200), vy = 0, life = m.get("life") if m.get("life") else 1.1,
				dmg = 13,
			 })
	var over = Movimientos.every(e, JS.une([{"gap": 0.42}, JS.dic(m)]), _f_gap)
	return Movimientos.end(e) if over else 0

static func spikes(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	for i in range(1, m.get("n") + 1):
		for s in [1, -1] if m.get("both") else [e.dir]:
			Juego.spike(e.x + s * (22 + i * 27), e.y, 0.075 * i)
	Sonido.play("cava")
	return Movimientos.end(e)

static func pillars(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_gap = func(i = null):
		Juego.pillar(p.x + p.vx * 0.32 * (i % 2), e.y, m.get("wait") if m.get("wait") else 0.62)
		Sonido.play("soul", i)
	var over = Movimientos.every(e, JS.une([{"gap": 0.26}, JS.dic(m)]), _f_gap)
	return Movimientos.end(e) if over else 0

static func pools(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_over = func(i = null):
		var t = 0.8
		e.throwShot(0, 0, {
			kind = "acid", vx = (dx + (i - (m.get("n", NAN) - 1) / 2.0) * 64) / t, vy = (dy + 24) / t - MConfig.CFG.gravity * 0.3 * t, grav = 0.6, h = 30, d = 0,
			dmg = 12,
		 })
		Sonido.play("escupe")
	var over = Movimientos.every(e, m, _f_over)
	return Movimientos.end(e) if over else 0

static func dash(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	if JS.azar() < dt * 50:
		if m.get("ghost"):
			VFX.ghost(e)
		else:
			FX.add(e.x - e.dir * 10, e.y, -e.dir * 60, MWorld.rnd(-80, -10), 0.35, m.get("col") if m.get("col") else MArtPalette.PAL.ember[3], 2, 300)
	if not e.hitDone and ad < e.w / 2.0 + 12 and abs(p.y - e.y) < e.h:
		e.hitDone = p.hurt(m.get("dmg") if m.get("dmg") else 17, e.x)
	if m.get("drop") and e.t > (e.n + 1) * 0.16:
		e.n += 1
		Juego.shots.append({ kind = "dyn", x = e.x, y = e.y - 8, vx = 0, vy = -60, grav = 0.8, fuse = 0.9, bounce = 0.3, life = 3, dmg = 14, from = e })
	var _t = e.bumped if e.bumped else JS.lt(e.x, 5 * MWorld.T) and e.dir < 0
	var wall = _t if _t else JS.gt(e.x, MWorld.WORLD_W - 5 * MWorld.T) and e.dir > 0
	if wall or e.t > (m.get("time") if m.get("time") else 0.6):
		if m.get("turns", NAN) > 0:
			m.turns = m.get("turns") - 1
			e.dir = 1 if dx > 0 else -1
			e.t = 0
			e.hitDone = false
			return e.dir * m.get("v", NAN)
		if wall and m.get("crash"):
			Sonido.play("slam")
			Juego.shake(8)
			e.mv.rest = m.get("crash")
		return Movimientos.end(e)
	e.vx = e.dir * (m.get("v") if m.get("v") else 380)
	return null

static func leap(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	if not e.n:
		e.n = 1
		e.vy = -(m.get("up") if m.get("up") else 430)
		e.vx = MWorld.clamp(dx * 1.35, -330, 330)
		e.ground = false
		Sonido.play("dash")
		return null
	e.dir = 1 if dx > 0 else -1
	if m.get("air") != null and e.t > 0.2 and e.n <= m.get("air").get("n", NAN) and e.t > 0.14 + e.n * 0.13:
		e.n += 1
		e.aim = atan2(p.y - 10 - (e.y - 18), dx)
		e.throwShot(e.aim, 360, JS.une([{"kind": "lead", "dmg": 12, "h": 18, "d": 16}, JS.dic(m.get("air").get("shot"))]))
		Sonido.play("eshot")
	if e.ground and e.t > 0.2:
		if m.get("slam"):
			Sonido.play("slam")
			Juego.shake(7)
			VFX.slamAt(e.x, e.y)
			if ad < 34 and abs(p.y - e.y) < 30:
				p.hurt(18, e.x)
			for s in [-1, 1]:
				Juego.shots.append({ wave = true, x = e.x + s * 14, y = e.y - 5, vx = s * 210, vy = 0, life = 1, dmg = 13 })
		return Movimientos.end(e)
	return null

static func cut(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	if e.t < 0.02:
		e.vx = e.dir * (m.get("v") if m.get("v") else 300)
		Sonido.play("whip")
	if not e.hitDone:
		e.hitDone = e.meleeHit(m.get("dmg") if m.get("dmg") else 15, m.get("reach") if m.get("reach") else 34, 34)
	if e.t > 0.2:
		e.n += 1
		if e.n < m.get("n", NAN):
			e.t = 0
			e.hitDone = false
			e.dir = 1 if dx > 0 else -1
			e.vx = e.dir * (m.get("v") if m.get("v") else 300)
			Sonido.play("whip")
			return null
		return Movimientos.end(e)
	return null

static func blink(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	e.under = e.t > 0.1
	if not e.n:
		e.n = 1
		VFX.puff(e.x, e.y - 14, 12, 0, m.get("cols") if m.get("cols") != null else ["#212349", "#4d4a8c"])
		Sonido.play("blink")
	if e.t > 0.4 and e.n == 1:
		e.n = 2
		var x = p.x + (-1 if JS.azar() < 0.5 else 1) * MWorld.rnd(90, 170)
		var c = MWorld.clamp(x, 6 * MWorld.T, MWorld.WORLD_W - 6 * MWorld.T)
		e.x = MWorld.clamp(2 * p.x - c, 6 * MWorld.T, MWorld.WORLD_W - 6 * MWorld.T) if abs(c - p.x) < 70 else c
		var B = Campana.boss
		if B != null:
			e.y = B.get("r", NAN) * MWorld.T - 1
			e.x = MWorld.clamp(e.x, (B.get("from", NAN) - 6) * MWorld.T, (B.get("to", NAN) + 1) * MWorld.T)
		e.vy = 0
		VFX.puff(e.x, e.y - 14, 12, 0, m.get("cols") if m.get("cols") != null else ["#212349", "#4d4a8c"])
	if e.t > 0.55:
		m.rest = 0.05
		e.dir = 1 if dx > 0 else -1
		return Movimientos.end(e)
	return 0

static func boom(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_over = func(i = null):
		for s in [-0.18, 0.12] if m.get("two") else [0]:
			var a = e.aim + s
			var v = m.get("v") if m.get("v") else 430
			e.throwShot(a, v, JS.une([{"kind": "navaja", "spin": true, "dmg": 13, "h": 18, "d": 16, "life": 1.9, "ax": -cos(a) * v * 1.25, "ay": -sin(a) * v * 1.25}, m.get("shot")]))
		Sonido.play("whip")
	var over = Movimientos.every(e, m, _f_over)
	return Movimientos.end(e) if over else 0

static func herd(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	var _f_gap = func(i = null):
		var s = -1 if i % 2 else 1
		var B = Campana.boss
		var x = max(3 * MWorld.T, p.x - 330) if s > 0 else min(MWorld.WORLD_W - 3 * MWorld.T, p.x + 330)
		Juego.shots.append({ wave = true, kind = "caballo", x = x, y = (B.get("r", NAN) * MWorld.T if B != null else e.y) - 5, vx = s * 330, vy = 0, life = 2.4, dmg = 16 })
		Sonido.play("galope")
	var over = Movimientos.every(e, JS.une([{"gap": 0.75}, JS.dic(m)]), _f_gap)
	return Movimientos.end(e) if over else 0

static func llama(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	if e.t < 0.1:
		return 0
	var have = Juego.enemies.filter(func(x = null): return x.minion and not x.dead).size()
	var i = 0
	while i < m.get("n", NAN) and have + i < (m.get("max") if m.get("max") else 3):
		var x = MWorld.clamp(p.x + (-1 if i % 2 else 1) * 150, 6 * MWorld.T, MWorld.WORLD_W - 6 * MWorld.T)
		Juego.enemies.append(Enemigo.new(m.get("foe"), x, e.y - (90 if MEnemies.KINDS.get(m.get("foe")).get("fly") else 0), { alert = true, minion = true, hp = m.get("hp") if m.get("hp") else 24 }))
		i += 1
	return Movimientos.end(e)

static func drink(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	if not e.n:
		e.n = 1
		e.was = e.hp
		VFX.word("Glu, glu", e.x, e.y - 40)
	if e.was - e.hp > 60:
		VFX.word("¡Eh!", e.x, e.y - 40, true)
		e.stun = 1.4
		return Movimientos.end(e)
	if e.t > 1.5:
		e.hp = min(e.maxHp, e.hp + e.maxHp * 0.07)
		Sonido.play("soul", 3)
		return Movimientos.end(e)
	return 0

static func flood(e = null, dt = null, p = null, dx = null, dy = null, ad = null, m = null):
	if not Mundo.flood:
		Mundo.flood = 0.01
	return Movimientos.end(e)

