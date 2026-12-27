class_name MFoesLinea
extends RefCounted
## LA PLANTILLA DE LA COMPAÑÍA: guarda, fogonero y escribiente. Y el buitre, que es autónomo. Mismo contrato que foes.js
# Procede de js/foes-linea.js



static func _arranca():
	JS.asigna(MEnemies.KINDS, [{
		guarda = { w = 12, h = 27, hp = 42, speed = 84, souls = 2, silver = 6, name = "Guarda jurado", human = 1 },
		fogonero = { w = 18, h = 32, hp = 118, speed = 56, souls = 5, silver = 8, heavy = 1, undead = 1, name = "Fogonero" },
		escribiente = { w = 12, h = 26, hp = 48, speed = 62, souls = 3, silver = 9, name = "Escribiente", undead = 1 },
		buitre = { w = 18, h = 14, hp = 26, speed = 130, souls = 2, silver = 0, fly = 1, name = "Buitre de la linde" },
	 }])


