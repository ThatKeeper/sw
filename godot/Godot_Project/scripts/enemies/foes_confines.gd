class_name MFoesConfines
extends RefCounted
## Los tres enemigos de los Confines. Mismo contrato que foes.js: ficha en KINDS y método de IA con el mismo nombre.
# Procede de js/foes-confines.js



static func _arranca():
	JS.asigna(MEnemies.KINDS, [{
		coyote = { w = 20, h = 14, hp = 26, speed = 158, souls = 1, silver = 0, name = "Coyote de ceniza" },
		recaudador = { w = 12, h = 27, hp = 62, speed = 92, souls = 3, silver = 14, name = "Recaudador de la Compañía", human = 1, onDie = _onDie },
		sereno = { w = 13, h = 28, hp = 88, speed = 46, souls = 5, silver = 9, undead = 1, name = "Sereno" },
	 }])


static func _onDie(e = null, _x = null):
	if e.loot:
		Campana.S.silver = Campana.S.get("silver") + e.loot * 2
		Interfaz.say(("Recuperas lo embargado, con intereses: " + JS.s(e.loot * 2)) + " de plata")
		e.loot = 0
	return true

