class_name MCampaignMecanismos
extends RefCounted
## MECANISMOS. Lo que se mueve en las salas y lo que se puede romper, soltar o hacer sonar: montacargas, grúas, vagonetas, pasarelas atadas y alarmas.
## Son objetos de sala (EXTRAS, al final): «tipo id col fila …». Todos sirven para moverse y para pelear, y ninguno abre un sitio al que no se pudiera llegar:
## los que ahorran camino se ganan arriba o esperan a la habilidad que ya pedía la sala.
## monta  id c r ancho fila2 periodo    montacargas entre dos filas, con parada en cada una
## grua   id c r ancho col2 periodo     plataforma colgada que va y viene
## vagon  id c r col2                   vagoneta en su vía: empújala a tiros o a culatazos y súbete
## puente id c r ancho                  pasarela recogida; se tira la cuerda y se queda puesta para siempre (bandera = id)
## alarma id c r                        campana de la Compañía: la tocan ellos si no la rompes o le cortas la cuerda antes
# Procede de js/campaign/mecanismos.js

# ---- Dónde están ----
static var ARTES


static func _arranca():
	JS.asigna(MCampaignCamp.PROMPTS, [{ alarma = "Cortar la cuerda", monta = "Llamar al montacargas" }])
	Artes._arranca()
	ARTES = {
		montacargas = ["h_lazo", "monta m_monjes 14 66 4 21 9"], pozo = ["h_salto", "monta m_pozo 14 50 4 8 9"],
		senales = ["t_aguja1", "monta m_senales 24 51 4 13 8"], cochera = ["", "grua g_cochera 28 19 4 46 7;vagon v_cochera 14 33 50;alarma a_cochera 40 15"],
		vagonetas = ["", "vagon v_lab 12 33 40"], tunelvia = ["", "vagon v_tunel 10 15 26;alarma a_tunel 80 15"], canon = ["", "puente p_canon 10 15 8"],
		observatorio = ["", "puente p_observatorio 27 15 11"], apeadero = ["", "alarma a_apeadero 48 15"], carbonera = ["", "vagon v_carbon 44 15 60"],
		oficinas = ["", "alarma a_oficinas 24 33"], presa = ["", "alarma a_presa 10 15"],
		personal = ["", "alarma a_personal 26 33;grua g_personal 30 15 3 37 6"], canonbermejo = ["", "alarma a_bermejo 48 33"],
	 }
	_paso_14720()


static func _paso_14720():
	for k in ARTES:
		if not MDataHistoria.EXTRAS.get(k) != null:
			MDataHistoria.EXTRAS[k] = []
		MDataHistoria.EXTRAS.get(k).append({ cond = JS.at(ARTES.get(k), 0) + "&!prologo" if JS.at(ARTES.get(k), 0) else "!prologo", obj = JS.at(ARTES.get(k), 1) })

