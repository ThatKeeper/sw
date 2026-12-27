class_name MBossVentura
extends RefCounted
## CUARTO JEFE, opcional. EVARISTO VENTURA lleva la caja fuerte en el cuerpo: dura cerrada, blanda cuando la abre para contar.
## Sus contratos te persiguen y, si te alcanzan, te embargan el arma que lleves en la mano (Player.embargo): hay que cambiar.
# Procede de js/boss-ventura.js



static func _arranca():
	JS.asigna(MEnemies.KINDS, [{ ventura = { w = 44, h = 62, hp = 2100, speed = 66, souls = 24, silver = 400, heavy = 1, boss = 1, big = 1, name = "Evaristo Ventura", guard = _guard } }])
	MBosses.BOSSES.ventura = { sub = "Propietario de las doce en punto", theme = "jefe4", flag = "jefe_ventura", intro = "ventura_intro", out = "ventura_fin" }


static func _guard(e = null, n = null, o = null):
	var open = e.st == "open" or e.stun > 0
	return { n = JS.num(n) * (1.7 if open else 0.5), clean = open or not not o.get("fine") or not not o.get("pierce"), head = false }

