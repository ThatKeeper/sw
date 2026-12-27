class_name MDataMisiones
extends RefCounted
## Misiones. El progreso se deduce de las banderas: la etapa actual es la primera sin cumplir. No hay estado aparte que pueda desajustarse.
## steps: [texto, sala objetivo, condición cumplida]. reward usa Camp.give.
# Procede de js/data/misiones.js

static var MISSIONS


static func _arranca():
	MISSIONS = [
		{
			id = "historia", main = true, title = "La Lealtad", from = "Seis Tumbas", start = "!prologo",
			steps = [
				["Averigua quién te enterró aparte. Habla con el sepulturero.", "seis", "sabe_cipriano|q_colgados"],
				["Busca a la sheriff Barragán en Última Agua.", "ultima", "q_colgados|w_recortada|jefe_cuervo"],
				["Consigue la recortada en la Mina Vieja de San Telmo.", "santelmo", "w_recortada"],
				["Asalta el campamento de los Colgados y baja la pasarela.", "campamento", "f_puente"],
				["Encuentra a Abel Cuervo en el Patíbulo. Dice que te conoce.", "patibulo", "jefe_cuervo"],
				["El ascensor de la mina va por contrapeso de agua. Baja por el Arroyo Seco y abre las tres compuertas del Valle Hundido.", "arroyo", "#t_comp>=3"],
				["Tobías Ruelas guarda el camino de la presa, en su polvorín.", "polvorin", "jefe_ruelas"],
				["Suelta el agua en la Presa Ventura.", "presa", "f_presa"], ["Abre la Boca de la Mina con la llave de Cuervo.", "boca", "f_boca"],
				["Baja y busca supervivientes. Dicen que hay luz en Campo Candil.", "candil", "sabe_brigida|h_lazo|h_mascara"],
				["Consigue una soga en Las Vetas.", "vetas", "h_lazo"], ["Consigue una máscara en Los Barracones.", "barracones", "h_mascara"],
				["Cruza la Estación Siete y abre su compuerta.", "estacion7", "f_estacion"],
				["Nazario Luna no deja pasar a nadie. Está en El Tajo, bajo la Cámara de Extracción.", "tajo", "jefe_luna"],
				["Abre la compuerta de la veta, al fondo del Tajo.", "tajo", "f_veta"],
				[
					"La Antesala exige una ficha de salida. Rompe los tres sellos de la Caja Fuerte de Villa Ventura, bajo el Pozo Hondo.", "villa",
					"#t_sello>=3|k_ficha",
				],
				["Detrás de la Caja está la Sala de Firmas. Y en la Sala de Firmas, Eladio Prieto.", "firmas", "jefe_prieto"],
				["Coge la ficha de salida que guardaba Prieto.", "firmas", "k_ficha"], ["Ficha en la Antesala de la Veta.", "criptaveta", "f_ficha"],
				["Baja al Estómago y termina el turno.", "estomago", "jefe_horror"],
				[
					"Santa Vela guardaba el libro de entierros. Sube por el montacargas de los monjes, más allá de la Raíz Profunda.", "montacargas",
					"sabe_clara|w_fusil",
				],
				["Consigue el fusil del osario.", "osario", "w_fusil"], ["Tañe la campana ciega, en lo alto del campanario.", "campanario", "f_campana"],
				["Lee tu nombre, bajo el Pozo de las Ánimas.", "sala6", "f_nombre"],
				[
					"La nave no se abre fuera de hora. Pon en marcha los tres relojes de la Hora Parada, más allá de las Criptas y las Ánimas.", "observatorio",
					"#t_hora>=3",
				],
				["Mueve la aguja en la Cúpula.", "cupula", "f_hora"], ["Abre la nave de Santa Vela.", "scriptorium", "f_nave"],
				["Quítale el libro a El Custodio.", "nave", "jefe_custodio"], ["Lee el libro de entierros.", "nave", "f_registro"],
				["La Dirección General solo se abre con el sello del propietario. Baja a las Bóvedas, bajo Las Turbinas, y pídeselo.", "despacho", "k_sello"],
				["Toma la vía que nadie usa: la Línea Muerta, detrás del Andén Cero.", "apeadero", "desc:apeadero:r_apeadero|#t_aguja>=1|jefe_grillo"],
				["Cambia las dos agujas: la Torre de Señales y el Viaducto.", "senales", "#t_aguja>=2"],
				["Grillo está en las Cuadras de la Compañía. Alguien tiene que decírselo.", "cuadras", "jefe_grillo"],
				["Entra en la Dirección General por la Estación Terminal.", "terminal", "f_direccion"],
				["Busca los Libros Mayores, en el sótano de Dirección.", "librosmayores", "f_libros"],
				["Lucía cruzó la Linde Roja. Coyote sabrá por dónde: búscala en la Posta del Bermejo.", "posta", "sabe_coyote|jefe_rosaura"],
				["La Viuda espera en el Fuerte Medina.", "ruinasfuerte", "jefe_rosaura"], ["Llama a la casa del tejado azul.", "casalucia", "e_mesa"],
				["Hay huellas en el vado del Bermejo.", "vado", "f_vado"],
				[
					"La veta que te sostiene no cruza el agua limpia. Baja al Desagüe, bajo el Lago de la Presa.", "aliviadero",
					"desc:aliviadero:r_aliviadero|amb_reparto",
				],
				["Llega a la oficina de Cifuentes, el Falsario.", "antefirma", "e_carta|jefe_falsario"],
				["Enfréntate al que firmó por todos.", "maestra", "jefe_falsario"], ["Decide qué hacer con la Compuerta Maestra.", "maestra", "f_final"],
			],
		 },
		{
			id = "prologo", title = "La noche del 24 de junio", from = "El Escondite", start = "prologo|m_prologo",
			steps = [
				["Habla con los cinco, si no puedes dormir.", "escondite", "#pro_>=2|m_prologo"],
				["La carreta espera al final de la vereda. Pasa por la cuadra.", "vereda", "pro_carreta|m_prologo"],
				["Vuelve al escondite. Avísalos.", "escondite", "m_prologo"],
			],
			reward = [],
		 },
		{
			id = "salcedo", title = "Los hermanos Salcedo", from = "Sheriff Barragán", start = "q_salcedo",
			steps = [
				["Encuentra a Tuco Salcedo en el Cañón Rojo.", "canon", "q_salcedo1"],
				["Encuentra a Nacho Salcedo en los túneles de contrabando.", "tuneles", "q_salcedo2"], ["Cuéntaselo a Barragán.", "ultima", "q_salcedo_fin"],
			],
			reward = ["plata:200", "almas:10"],
		 },
		{
			id = "pozo", title = "Lo que pasó en el pozo", from = "Remedios", start = "q_pozo_a",
			steps = [["Busca a Tomás en la cisterna, bajo la plaza.", "cisterna", "q_pozo"], ["Dile a Remedios lo que has visto. O no.", "cantina", "q_pozo_fin"]],
			reward = ["vida"],
		 },
		{
			id = "caravana", title = "Un día de retraso", from = "Elías", start = "q_caravana|sabe_baltasar",
			steps = [
				["Encuentra a Elías al fondo del Cañón Rojo.", "caravana", "q_caravana"], ["Defiende la caravana.", "caravana", "amb_caravana"],
				["Habla con Elías.", "caravana", "q_caravana_fin"], ["Cuéntaselo a Baltasar en Última Agua.", "ultima", "m_caravana_fin2"],
			],
			reward = ["plata:120", "pieza"],
		 },
		{
			id = "dibujos", title = "Dibujos al viento", from = "Nela", start = "sabe_nela|#b_dibujo>=1", count = ["b_dibujo", 3],
			steps = [
				["Recoge los tres dibujos de Nela: en el Arroyo Seco, en los túneles de contrabando y en el Camposanto.", "", "#b_dibujo>=3"],
				["Llévaselos a Nela.", "ultima", "m_dibujos_fin"],
			],
			reward = ["ojo", "almas:30"],
		 },
		{
			id = "campana", title = "Tres toques", from = "Cipriano", start = "q_campana",
			steps = [["Dispara a la campana de Seis Tumbas y aguanta tres toques.", "seis", "q_campana_ok"], ["Habla con Cipriano.", "", "m_campana_fin"]],
			reward = ["plata:150", "vida"],
		 },
		{
			id = "nombres", title = "Los nombres del turno", from = "Brígida", start = "sabe_brigida", count = ["q_nombre", 3],
			steps = [
				["Encuentra tres chapas de fichar del turno: Vagonetas, Estación Siete y Barracones.", "", "#q_nombre>=3"],
				["Llévaselas a Brígida.", "candil", "m_nombres_fin"],
			],
			reward = ["petaca", "almas:25"],
		 },
		{
			id = "cuadernos", title = "Letra pequeña", from = "Octavio Reuel", start = "sabe_octavio|q_cuadernos",
			steps = [
				["Recupera los cuadernos en la Cámara de Extracción.", "extraccion", "q_cuadernos"],
				["Decide qué hacer con ellos delante de Reuel.", "candil", "q_cuadernos_fin"],
			],
			reward = ["almas:40", "ojo"],
		 },
		{
			id = "mecha", title = "Mecha corta", from = "Chispa", start = "sabe_chispa",
			steps = [
				["Pídele una mecha a Chispa y llévala a la Trituradora antes de que se consuma.", "trituradora", "q_mecha_ok"],
				["Vuelve con Chispa.", "candil", "m_mecha_fin"],
			],
			reward = ["pieza", "plata:90"],
		 },
		{
			id = "canario", title = "Lunes", from = "Hilario", start = "q_canario_a",
			steps = [
				["Encuentra la jaula en el Pozo Hondo.", "pozohondo", "q_jaula"], ["Lleva la jaula al canario, en la Galería Inundada.", "inundada", "q_canario"],
				["Vuelve con Hilario.", "candil", "m_canario_fin"],
			],
			reward = ["vida", "almas:15"],
		 },
		{
			id = "caza", title = "Cabezas con nombre", from = "Fausto", start = "q_caza",
			steps = [
				["El Coloso de San Telmo.", "santelmo", "elite_coloso"], ["Soga Medina, en Las Vetas.", "vetas", "elite_soga"],
				["El Capataz Ruiz, en Los Barracones.", "barracones", "elite_capataz"], ["Un Heraldo, en la Sala de los Seis Nombres.", "sala6", "elite_heraldo"],
				["Cobra lo de Fausto.", "candil", "m_caza_fin"],
			],
			reward = ["plata:260", "pieza"],
		 },
		{
			id = "confesiones", title = "Lo que no dijeron", from = "Doña Virtudes", start = "q_velas|#q_confesion>=1", count = ["q_confesion", 3],
			steps = [
				["Escucha al muerto del Cementerio de la Frontera.", "cementerio", "q_confesion1"],
				["Escucha al muerto de las Criptas de los Fundadores.", "criptas", "q_confesion2"],
				["Escucha al muerto de la Capilla Hundida.", "capilla", "q_confesion3"], ["Vuelve con doña Virtudes, en la ermita.", "ermita", "m_confesiones_fin"],
			],
			reward = ["petaca", "almas:20"],
		 },
		{
			id = "duelo", title = "Uno a uno", from = "Un cartel en el Bosque Seco", start = "q_duelo",
			steps = [["Gana el duelo de los muertos.", "bosque", "q_duelo"]], reward = ["almas:20"],
		 },
		{
			id = "cartas", title = "Sin echar", from = "Una carta entre dos tablas", start = "#q_carta>=1", count = ["q_carta", 8],
			steps = [
				[
					"Encuentra las ocho cartas que escribiste a Lucía: el Escondite (dos), la Turbina Primera, el Drenaje, la Fosa, el Correo Interno, el Bermejal y la cabaña de los Pike.",
					"", "#q_carta>=8",
				],
				["Déjalas donde alguien pueda encontrarlas: la mesa de la casa del tejado azul.", "casalucia", "m_cartas_fin"],
			],
			reward = ["vida", "solera", "almas:80"],
		 },
		{
			id = "pacto", title = "Los que quedan", from = "Los Libros Mayores", start = "f_libros",
			steps = [
				["Cuéntaselo a Paz Ruelas, en Villa Ventura.", "villa", "pacto_paz"],
				["Cuéntaselo a Anselmo Prieto, en las Bóvedas.", "antedespacho", "pacto_contable"],
				["Cuéntaselo a Brígida, en Campo Candil.", "candil", "pacto_brigida"], ["Habla con el padre Luján, en la ermita.", "ermita", "pacto_lujan"],
			],
			reward = ["pieza", "solera", "almas:120"],
		 },
		{
			id = "cain", title = "El que lleva los caballos", from = "Caín Pike", start = "sabe_cain",
			steps = [["La Viuda paga a los Pike. Ve al Fuerte Medina.", "ruinasfuerte", "jefe_rosaura"], ["Habla con Caín en la Posta.", "posta", "m_cain_fin"]],
			reward = ["ojo", "plata:200"],
		 },
		{
			id = "jonas", title = "Nunca a medias", from = "Micaela Pike", start = "sabe_micaela|visto_jonas",
			steps = [["Jonás Pike espera en la Mesa.", "mesa", "jefe_jonas"]], reward = ["almas:60"],
		 },
		{
			id = "faroles", title = "Vía libre", from = "Benita, guardagujas", start = "q_faroles|#q_farol>=1", count = ["q_farol", 4],
			steps = [
				["Enciende los cuatro faroles: el Túnel, el Convoy, el Barranco y la Sima de las Huellas, en la Linde.", "", "#q_farol>=4"],
				["Díselo a Benita, en el apeadero.", "apeadero", "m_faroles_fin"],
				["El maquinista del 12:06 ficha en el Dormitorio.", "dormitorio", "jefe_maquinista"],
			],
			reward = ["pieza", "plata:300", "almas:60"],
		 },
		{
			id = "firmas", title = "Buena mano", from = "Un cartón firmado", start = "#q_firma>=1", count = ["q_firma", 3],
			steps = [
				["Reúne los tres cartones de ensayo, en la Dirección General: el Archivo Muerto, la Sala de Espera y la Imprenta.", "", "#q_firma>=3"],
				["La Sala Cero está detrás de la Estación Siete.", "estacion7", "jefe_sujeto"], ["Dile a Reuel lo que te ha dicho ella.", "candil", "m_firmas_fin"],
			],
			reward = ["ojo", "solera", "almas:90"],
		 },
		{
			id = "papeles", title = "El Sexto de los papeles", from = "Todos los papeles", start = "verdad_entera",
			steps = [["Lo has leído todo. En el Escondite hay alguien sentado a la mesa.", "escondite", "jefe_traidor"]], reward = ["almas:200"],
		 },
	]
	Missions._arranca()


