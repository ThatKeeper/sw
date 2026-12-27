class_name Exped
extends RefCounted
## LO QUE SE RECOGE. Solo hay tres cosas en el mundo y cada una sirve para algo:
## relicarios       un cofre por prueba superada; dentro, siempre una mejora permanente (vida, petaca u ojo). Nunca calderilla.
## papeles          expedientes de cuatro páginas. Cada uno cuenta una historia entera y, al cerrarlo, deja una ventaja propia.
## encargos         lo que te pide alguien. No aparece en el mundo hasta que te lo ha pedido.
## La plata y las almas se ganan peleando y cumpliendo encargos.
# «Exped» en js/data/expedientes.js



static func _arranca():
	pass


static func got(k = null):
	return MDataExpedientes.EXPEDIENTES.get(JS.k(k)).get("docs").filter(func(d = null): return Campana.S.get("docs").has(d)).size()

static func done(k = null):
	return not not Campana.S != null and Exped.got(k) == MDataExpedientes.EXPEDIENTES.get(JS.k(k)).get("docs").size()

# Al leer un papel: cuenta páginas y, con la última, entrega la ventaja
static func read(id = null):
	var k = MDataExpedientes.PAGE_OF.get(JS.k(id))
	var E = MDataExpedientes.EXPEDIENTES.get(JS.k(k))
	var n = Exped.got(k)
	if n < E.get("docs").size():
		return Interfaz.news("Expediente", E.get("name"), "Página " + JS.s(n) + " de " + JS.s(E.get("docs").size()))
	Interfaz.news("Expediente cerrado", E.get("name"), E.get("perk") + ". " + E.get("txt"))
	Sonido.play("mision")
	if MDataExpedientes.EXPEDIENTES.keys().all(func(q = null): return Exped.done(q)):
		Campana.pon("expedientes_todos")

