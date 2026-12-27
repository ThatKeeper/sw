class_name MGfxCombate
extends RefCounted
## COMBATE VISUAL: qué deja cada bala según dónde pega, el tirón de cámara de cada arma y las estelas del forastero.
## Solo mira y dibuja: la puntería usa la cámara sin tirón, y ninguna regla, daño ni tiempo cambia aquí.
# Procede de js/gfx/combate.js



static func _arranca():
	Impactos._arranca()
	Tiron._arranca()
	Estelas._arranca()


