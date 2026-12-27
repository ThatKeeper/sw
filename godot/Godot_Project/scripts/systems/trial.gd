class_name Trial
extends RefCounted
## PRUEBAS. Una prueba es un paréntesis: la partida se guarda en un cajón, se juega con una copia y, al acabar, se devuelve tal cual.
## Lo usan la revancha de jefes y las salas de maña. Nada de lo que pase dentro (muertes, plata, banderas) cuenta fuera, salvo el premio.
# «Trial» en js/campaign/prueba.js

static var on = null


static func _arranca():
	pass


# o: { kind, id, name, begin(), lost(), label(), back }
static func open(o = null):
	if on != null:
		return
	Campana.leave()
	Campana.save()
	Menus.base = null
	Menus.ctx = null
	Fogata.on = false
	Trial.on = JS.une([{"t": 0, "falls": 0}, o, {"keep": JS.json_txt(Campana.S), "dead": Campana.dead, "real": 0}])
	Campana.S = JS.json_lee(on.get("keep"))
	Campana.dead = {}
	Campana.timer = null
	Trial.fresh()
	Juego.setMode("play")
	on.begin.call()

static func fresh():
	Juego.player = Jugador.new(0, 0)
	Campana.gear(true)
	Campana.refresh()
	Ojo.v = Ojo.max_
	Juego.styleV = 0
	Juego.acc = 0
	Juego.frozen = 0
	Juego.slow = Juego.frozen
	Juego.delayed = []

# Copia de la partida, sin decirle nada a nadie: también vale para salir a la portada a mitad
static func restore():
	var o = on
	if not o != null:
		return null
	Trial.on = null
	if o.get("kind") == "cara":
		MRooms.ROOMS.erase(JS.k(o.get("id")))
	Campana.S = JS.json_lee(o.get("keep"))
	Campana.S.time = JS.num(Campana.S.get("time")) + o.get("real", NAN)
	Campana.dead = o.get("dead")
	Campana.timer = null
	Campana.amb = null
	Campana.boss = null
	Campana.room = null
	Juego.fighting = false
	Hud.boss = null
	Interfaz.boss(null)
	Trial.fresh()
	Campana.S.flasks = Campana.maxFlasks
	return o

# Fin de la prueba: vuelve a la vela de la que se salió y enseña el resultado
static func close(res = null):
	var o = Trial.restore()
	if not o != null:
		return
	var S = Campana.S
	Juego.setMode("play")
	Campana.load(JS.g(S.get("rest"), "room"), { obj = JS.g(S.get("rest"), "id") })
	Campana.trans = { out = false, t = 0.4 }
	if res != null and res.get("prize"):
		res.prize.call()
	Campana.save()
	Logros.look()
	Menus.base = "rest"
	Menus.open(o.get("back"), { sel = o.get("sel") if JS.t(o.get("sel")) else o.get("id"), res = res if res != null else null })

static func clock(dt = null):
	var o = on
	o.real = o.get("real") + dt
	if not o.get("hold"):
		o.t = o.get("t") + dt

static func time(t = null, fine = true):
	if fine == null:
		fine = true
	var m = floori(JS.num(t) / 60.0)
	var s = JS.num(t) - m * 60
	var h = floori(m / 60.0)
	return (JS.s((JS.s(h) + ":") + JS.relleno(JS.s(m % 60), 2, "0") if h else m) + ":") + (JS.cambia(JS.relleno(JS.fijo(s, 2), 5, "0"), ".", ",") if fine else JS.relleno(JS.s(floori(s)), 2, "0"))

