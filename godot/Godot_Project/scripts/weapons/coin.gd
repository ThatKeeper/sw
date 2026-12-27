class_name Coin
extends RefCounted
# «Coin» en js/especiales.js

static var last
static var told


static func _arranca():
	pass


static func start():
	var p = Juego.player
	p.coins = 4
	Sonido.play("moneda")
	Juego.toast("Cuatro monedas prestadas", Teclas.text("{Truco} lanza una. Dispárale en el aire"))
	Coin.bait()

static func bait():
	for _d in [[33, 0], [41, 0.4], [28, 0.9]]:
		var c = JS.at(_d, 0)
		var d = JS.at(_d, 1)
		var _f = func():
			if Campana.room != null and Campana.room.get("id") == "tunelesc":
				Juego.enemies.append(Enemigo.new("damned", c * MWorld.T + 8, (13 if c > 35 else 15) * MWorld.T, { alert = true, minion = true }))
		Juego.later(1.2 + d, _f)

static func toss(p = null):
	p.coins -= 1
	var up = p.aim
	Sonido.play("moneda")
	p.handT = 0.16
	Juego.shots.append({
		kind = "thrown", mine = true, x = p.x + p.face * 8, y = p.y - 24, vx = cos(up) * 120 + p.vx * 0.6, vy = min(-190, sin(up) * 150 - 190), grav = 0.55,
		life = 2.6,
	 })
	if p.coins == 0:
		Coin.last = true

# La bala que da en una moneda va donde quiere: a otra moneda si la hay; si no, al enemigo que más lo merece
static func hit(b = null, combo = 1):
	if combo == null:
		combo = 1
	b.life = 0
	if Juego.camp:
		Campana.pon("moneda_tirada")
	var x = b.get("x")
	var y = b.get("y")
	var next = JS.busca(Juego.shots, func(q = null): return q.get("kind") == "thrown" and q.get("life", NAN) > 0)
	Juego.freeze(0.07)
	Juego.slow = 0.25
	VFX.burst(x, y, 26, [MArtPalette.PAL.ember[3], "#ffffff"], 0.2, 9)
	Sonido.play("parry")
	if next != null:
		Special.line(x, y, next.get("x"), next.get("y"), 4)
		Juego.later(0.05, func(): return Coin.hit(next, combo + 1))
		return
	var _f_e = func(a = null, c = null):
		var _t = (1 if MEnemies.KINDS.get(JS.k(c.kind)).get("boss") else 0) - (1 if MEnemies.KINDS.get(JS.k(a.kind)).get("boss") else 0)
		return _t if _t else JS.hypot(a.x - x, a.y - y) - JS.hypot(c.x - x, c.y - y)
	var e = JS.at(JS.ordena(Juego.enemies.filter(func(e2 = null): return not e2.dead and not e2.asleep and not e2.rising > 0), _f_e), 0)
	VFX.word("+ RICOCHET" + (" ×" + JS.s(combo) if combo > 1 else ""), x, y - 16, true)
	if e:
		Special.line(x, y, e.x, e.y - e.h + 4, 5)
		var _t2 = sign(e.x - x)
		e.damage(70 * combo, { dir = _t2 if _t2 else 1, fine = true, x = e.x, y = e.y - e.h + 4, head = 1.6 })
		Sonido.play("fusil")
	if not told:
		Coin.told = true
		Juego.later(1.1, func(): return Interfaz.say("+ ESTILO. El infierno está lleno: aquí se hace cola"))
	if not Juego.player.coins and last:
		Coin.last = false
		Juego.later(2.2, func(): return Juego.toast("Se acabaron las monedas", "La humanidad ha muerto. La sangre es combustible. El valle está de reformas"))

