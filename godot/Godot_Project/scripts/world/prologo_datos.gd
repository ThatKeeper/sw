class_name MCampaignPrologo
extends RefCounted
## EL PRÓLOGO: la noche del 24 de junio de 1871. Se juega con la bandera "prologo" puesta, que elige la variante viva
## de las tres salas del Escondite (r.pro). Al acabar se borra todo rastro mecánico y empieza la historia, seis años después.
# Procede de js/campaign/prologo.js



static func _arranca():
	Prologo._arranca()
	if not MDataHistoria.EXTRAS.get("vereda") != null:
		MDataHistoria.EXTRAS.vereda = []
	MDataHistoria.EXTRAS.get("vereda").append({ cond = "prologo&pro_carreta", foe = "guarda 9 15" })
	if not MDataHistoria.EXTRAS.get("cuadra") != null:
		MDataHistoria.EXTRAS.cuadra = []
	MDataHistoria.EXTRAS.get("cuadra").append({ cond = "prologo&pro_carreta", foe = "guarda 21 15;guarda 14 15" })
	if not MDataHistoria.EXTRAS.get("cuadra") != null:
		MDataHistoria.EXTRAS.cuadra = []
	MDataHistoria.EXTRAS.get("cuadra").append({ cond = "prologo&!pro_carreta", foe = "dummy 20 15" })


