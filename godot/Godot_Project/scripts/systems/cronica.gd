class_name MCampaignCronica
extends RefCounted
## LA CRÓNICA. Une lo que pasa en la partida con lo que cuentan el cuaderno, los expedientes, los encargos y el mapa.
## No hay una segunda copia de nada: todo se deduce de las banderas. Solo se guarda cuándo se supo cada cosa (S.log), qué se ha leído (S.read) y el encargo que se sigue (S.track).
# Procede de js/campaign/cronica.js



static func _arranca():
	Chron._arranca()


