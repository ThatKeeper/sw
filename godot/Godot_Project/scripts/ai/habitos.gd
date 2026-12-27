class_name Habitos
extends RefCounted
# «Habitos» en js/sentidos.js

static var v = {}
static var tiros = []
static var sabe = null
# Qué clase de respuesta es cada movimiento, tanto en SCORE como en los estados de los cuatro primeros
static var CLASE
static var was


static func _arranca():
	CLASE = {
		dash = "acerca", leap = "acerca", blink = "acerca", boom = "acerca", chargeUp = "acerca", dive = "acerca", leapUp = "acerca", wave = "barre",
		spikes = "barre", slamUp = "barre", rain = "cae", lob = "cae", pillars = "cae", pools = "cae", throwUp = "cae", castUp = "cae", shot = "recto",
		fan = "recto", aim = "recto", tollUp = "recto", ring = "corta", cut = "corta", swingUp = "corta",
	 }


static func clear():
	Habitos.v = {}
	Habitos.tiros = []
	Habitos.sabe = null
	Habitos.was = null

static func nota(k = null, n = 1):
	if n == null:
		n = 1
	v[k] = min(8, v.get(k, 0) + n)
	if MConfig.WEAPON.get(k) != null:
		tiros.append(k)
		if tiros.size() > 26:
			tiros.pop_front()
		Habitos.aire()

static func tick(dt = null):
	var p = Juego.player
	var _t = was
	if not _t != null:
		Habitos.was = {}
		_t = was
	var w = _t
	for k in v:
		v[k] = v.get(k) * pow(0.93, dt)
	if p.dashT > 0 and not w.get("dash"):
		Habitos.nota("dash")
	if not p.ground and w.get("ground") and p.vy < -100:
		Habitos.nota("salto")
	if p.whipT > 0 and not w.get("whip"):
		Habitos.nota("culata", 0.6)
	if p.gun.state == "open" and not w.get("open"):
		Habitos.nota("recarga", 1.5)
	w.dash = p.dashT > 0
	w.ground = p.ground
	w.whip = p.whipT > 0
	w.open = p.gun.state == "open"
	var B = Campana.boss
	if B != null and B.get("on") and not B.get("e").dead:
		var d = abs(p.x - B.get("e").x)
		var _t2 = v.get("lejos" if d > 190 else "cerca" if d < 70 else "medio")
		var _k = "lejos" if d > 190 else "cerca" if d < 70 else "medio"
		v[_k] = min(8, JS.num(JS.mas(_t2 if JS.t(_t2) else 0, dt * 1.2)))
		if abs(p.vx) < 20:
			v.quieto = min(8, JS.num(JS.mas(v.get("quieto") if v.get("quieto") else 0, dt * 1.4)))

static func es(k = null, n = 3):
	if n == null:
		n = 3
	return MWorld.clamp((v.get(k, 0) - n * 0.5) / n, 0, 1)

static func peso(k = null, o = null, ad = null):
	var c = CLASE.get(JS.k(k))
	var w = 1
	if JS.eq(k, "castUp") and Campana.boss != null and JS.eq(Campana.boss.get("e").kind, "cuervo"):
		c = "recto"
	var e = func(q = null): return Habitos.es(q)
	if c == "acerca":
		w += 1.4 * e.call("lejos") + 0.8 * e.call("recarga") - 0.5 * e.call("cerca")
	if c == "corta":
		w += 1.3 * e.call("cerca") - 0.6 * e.call("lejos")
	if c == "barre":
		w += 0.9 * e.call("culata") + 0.7 * e.call("quieto") - 0.7 * e.call("salto")
	if c == "cae":
		w += 0.9 * e.call("dash") + 0.9 * e.call("quieto") + 0.6 * e.call("culata")
	if c == "recto":
		w += 0.9 * e.call("salto") + 0.4 * e.call("lejos") - 0.7 * e.call("culata")
	return MWorld.clamp(w, 0.3, 3)

static func elige(L = null, f = null):
	var all = [0]
	var _f_W = func(q = null):
		var w = f.call(q)
		all[0] += w
		return w
	var W = L.map(_f_W)
	var k = JS.azar() * all[0]
	for i in L.size():
		k -= JS.at(W, i)
		if k < 0:
			return L[i]
	return JS.at(L, L.size() - 1)

# Contra quien siempre esquiva al primer parpadeo: a veces aguanta el golpe un instante más. Se ve: el aviso suena dos veces
static func finta(e = null):
	var m = e.mv
	if not m != null or JS.eq(m.get("k"), "blink") or JS.eq(m.get("k"), "drink") or JS.azar() > 0.4 * Habitos.es("dash", 4):
		return
	var t = m.get("tell")
	m.tell = m.get("tell") + 0.2
	var _f = func():
		if JS.eq(e.mv, m) and not e.dead:
			Sonido.play("warn")
			VFX.burst(e.x + e.dir * 5, e.y - e.h + 6, 12, ["#ffffff", MArtPalette.PAL.ember[4]], 0.14, 8)
	Juego.later(t * 0.75, _f)

# El arma de siempre: si más de siete de cada diez tiros son de la misma y llevas otra, le resbala un poco hasta que cambies
static func aire():
	var B = Campana.boss if Juego.camp else Juego.camp
	var L = tiros
	if not JS.t(B) or not JS.g(B, "on") or Juego.player.guns.keys().size() < 2:
		Habitos.sabe = null
		return
	var n = {}
	for k in L:
		n[k] = n.get(k, 0) + 1
	var top = JS.at(JS.ordena(n.keys(), func(a = null, b = null): return n.get(b, NAN) - n.get(a, NAN)), 0)
	var share = float(n.get(top, NAN)) / L.size()
	if sabe and float(n.get(JS.k(sabe), 0)) / L.size() < 0.5:
		Habitos.sabe = null
	if not sabe and L.size() >= 22 and share > 0.72:
		Habitos.sabe = top
		L.clear()
		var N = MConfig.WEAPON.get(top).get("name") if MConfig.WEAPON.get(top).get("name") else top
		Interfaz.say(JS.s(MEnemies.KINDS.get(JS.k(JS.g(B, "e").kind)).get("name")) + " le ha cogido el aire: " + N + ". Cambia de arma")
		Sonido.play("warn")

static func freno(e = null, o = null):
	return 0.8 if sabe and o.get("arma") == sabe and MEnemies.KINDS.get(JS.k(e.kind)).get("boss") else 1

