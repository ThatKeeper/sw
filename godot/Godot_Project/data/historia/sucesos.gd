class_name MDataSucesos
extends RefCounted
## SUCESOS. Lo que cambia para siempre porque tú pasaste por allí: aparece cuando se cumple la condición y ya no se va.
## Se leen como un sitio más. No dan nada ni abren nada: cuentan que alguien, en alguna parte, ha tomado nota.
# Procede de js/data/sucesos.js

static var SUCESOS


static func _arranca():
	SUCESOS = {
		s_pizarra = {
			sala = "apeadero", at = "35 15", cond = "jefe_maquinista", art = "papel", label = "Leer el horario",
			txt = [
				"*El horario de salidas, arrancado de la pared. Las han tachado todas.",
				"*Debajo, a lápiz, con letra de no haber escrito nunca un horario: «HOY NO PASA. MAÑANA TAMPOCO».", "*Han dibujado al lado un tren durmiendo.",
			],
		 },
		s_circular = {
			sala = "cochera", at = "40 33", cond = "#rota:>=2", art = "papel", label = "Leer la circular",
			txt = [
				"*Circular interna. «Se comunica la pérdida de varias campanas de aviso por impacto de bala.»",
				"*«El importe se descontará del jornal de quien las tenía que haber oído.»", ">¿Y si no las oyó nadie?",
				"*Hay una segunda hoja con la lista de los que no las oyeron.",
			],
		 },
		s_cartel = {
			sala = "ultima", at = "53 15", cond = "escapado", art = "papel", label = "Mirar el cartel",
			txt = [
				"*SE BUSCA. Un hombre alto, con sombrero y pañuelo rojo. Señas particulares: muerto.",
				"*El retrato no se te parece. Se parece a lo que recuerda alguien que corría.", ">Me han puesto bigote.",
			],
		 },
		s_puentes = {
			sala = "camino", at = "24 15", cond = "p_canon&p_observatorio", art = "papel", label = "Leer la nota",
			txt = [
				"*Una nota sujeta con tres clavos nuevos, de los de puente.",
				"*«Para el que va dejando caer puentes: gracias. Para el que venga detrás: están flojos. Pise por los lados.»",
			],
		 },
	 }
	_paso_1568()


static func _paso_1568():
	for id in SUCESOS:
		var s = SUCESOS[id]
		MDataHistoria.SCRIPTS[id] = s.get("txt") + [{ do = id }]
		MDataHistoria.SPOTS[id] = { label = s.get("label"), script = id, art = s.get("art") }
		if not MDataHistoria.EXTRAS.get(s.get("sala")) != null:
			MDataHistoria.EXTRAS[s.get("sala")] = []
		MDataHistoria.EXTRAS.get(s.get("sala")).append({ cond = s.get("cond") + "&!" + id + "&!prologo", obj = "spot " + id + " " + s.get("at") })

