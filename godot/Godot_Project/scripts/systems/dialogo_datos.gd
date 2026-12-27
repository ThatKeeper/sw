class_name MCampaignDialogo
extends RefCounted
## Diálogos: recorre un guion (lista de pasos) y lo muestra en #talk. La partida se detiene mientras tanto.
# Procede de js/campaign/dialogo.js



static func _arranca():
	Dialogo._arranca()
	Vecinos._arranca()
	Finale._arranca()


