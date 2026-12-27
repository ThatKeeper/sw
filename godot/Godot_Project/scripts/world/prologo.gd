class_name Prologo
extends RefCounted
## EL PRÓLOGO: la noche del 24 de junio de 1871. Se juega con la bandera "prologo" puesta, que elige la variante viva
## de las tres salas del Escondite (r.pro). Al acabar se borra todo rastro mecánico y empieza la historia, seis años después.
# «Prologo» en js/campaign/prologo.js



static func _arranca():
	pass


static func begin():
	var S = Campana.S
	S.get("flags").prologo = true
	S.room = "escondite"
	S.rest = { room = "escondite", id = "pro" }
	Campana.room = null
	Campana.load("escondite", { x = 40 * MWorld.T, y = 15 * MWorld.T })
	Campana.trans = { out = false, t = 0.6 }
	var _f_t = func():
		Interfaz.place("El Escondite", "24 de junio de 1871, de noche")
		Campana.save()
		Juego.later(3.4, func(): return Interfaz.say("El pulgar izquierdo anda. Toca el aviso para hablar" if Tactil.on else Teclas.text("{KeyA} y {KeyD} para andar. {KeyE} para hablar")))
	Cine.play("robo", _f_t)

# Los guardias llegan: en cuanto cae el último, no quedan balas para tantos
static func taken():
	if not Campana.one("prologo"):
		return
	Campana.say([
		{ who = "p_cuervo" }, "@p_grillo|¡Hay más! ¡Hay muchos más!", "Juntos. Espalda con espalda.",
		"@p_ruelas|Alguien ha dado la dirección, ¿no? Digo yo. Esto no lo encuentra uno paseando.",
		"*Nadie contesta. Nadie mira a nadie. Es la última vez que no lo hacen.", ">Abel, tengo que decirte una cosa.", "Luego.",
	], func(): return Cine.play("horca", func(): return Prologo.wake()))

static func wake():
	var S = Campana.S
	var F = S.get("flags")
	var keep = ["pro_carreta", "pro_grillo", "pro_luna", "pro_prieto", "pro_ruelas", "pro_cuervo"].filter(func(k = null): return F.get(k))
	var slot = Campana.slot
	var fresh = Campana.blank()
	for k2 in keep:
		fresh.get("flags")[k2] = true
	for k3 in F:
		if k3.begins_with("mana:"):
			fresh.get("flags")[k3] = true
	fresh.get("flags").m_prologo = true
	fresh.time = S.get("time")
	fresh.easy = S.get("easy")
	fresh.deaths = S.get("deaths")
	fresh.uid = S.get("uid")
	for id in ["escondite", "cuadra", "vereda"]:
		fresh.get("seen").erase(id)
	Campana.dead = {}
	Campana.S = fresh
	Campana.slot = slot
	Campana.room = null
	Juego.player = Jugador.new(0, 0)
	Campana.gear(true)
	Juego.player.hp = Campana.maxHp
	if Missions.sync:
		Missions.sync()
	Campana.load("seis", { x = 31 * MWorld.T, y = 22 * MWorld.T })
	Campana.trans = { out = false, t = 0.8 }
	Campana.say("prologo")

static func skip():
	if Campana.one("prologo"):
		if Dialogo.live:
			Dialogo.live = false
		Juego.setMode("play")
		Prologo.wake()

