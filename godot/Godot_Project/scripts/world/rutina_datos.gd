class_name MCampaignRutina
extends RefCounted
## RUTINAS. Los vecinos no son postes: dan sus vueltas, descansan de noche, se arriman cuando llueve y se esconden si oyen un tiro.
## Cambia dónde están dentro de la sala, nunca lo que dicen ni si están: un encargo no se queda sin su gente. Los dos vecinos sin encargo
## bajan a la cantina por la noche (NPC.at, abajo), que es donde baja todo el mundo.
# Procede de js/campaign/rutina.js



static func _arranca():
	Rutina._arranca()
	_paso_3544()


static func _paso_3544():
	for _d in [["vecino1", 10], ["vecina2", 14]]:
		var id = _d[0]
		var c = _d[1]
		MDataGente.NPC.get(id).at = JS.une([MDataGente.NPC.get(id).get("at"), {"ultima": "!noche|fin_alba|fin_vigilia"}])
		if not MDataHistoria.EXTRAS.get("cantina") != null:
			MDataHistoria.EXTRAS.cantina = []
		MDataHistoria.EXTRAS.get("cantina").append({ cond = "noche&m_prologo&!fin_alba&!fin_vigilia", obj = "npc " + id + " " + JS.s(c) + " 15" })

