class_name MCampaignMenus
extends RefCounted
## MENÚS DE LA CAMPAÑA. Aquí está el marco común (abrir, cerrar, pestañas, teclado) y las pantallas de compra, aprendizaje, viaje y lectura.
## El cuaderno, los encargos, los expedientes y la alforja viven en js/ui/cuadernos.js; el mapa en js/ui/mapa.js; el descanso en js/ui/fogata.js.
# Procede de js/campaign/menus.js



static func _arranca():
	Menus._arranca()


# «El valle vendido»: rebaja en todas las tiendas
static func price(n = null):
	return floori(n * (0.75 if Exped.done("valle") else 1) + 0.5)

