class_name MDataHistoria
extends RefCounted
## Guiones: escenas principales, lugares que se examinan y decisiones.
## Línea normal = habla el PNJ; '>…' = Sexto; '*…' = narración; '@id|…' = habla otro. {do}, {give}, {ask}, {if}, {cine}: ver campaign/dialogo.js
# Procede de js/data/historia.js

static var SCRIPTS
# Lugares que se examinan: etiqueta, condición para que aparezcan y guion
static var SPOTS
# Contenido que solo aparece en una sala cuando se cumple una condición
static var EXTRAS


static func _arranca():
	SCRIPTS = {
		prologo = [
			"*Tierra en la boca. Eso es lo primero.",
			"*Estás de pie junto a una tumba abierta. La forma del hueco es la tuya. A treinta pasos, cuesta abajo, hay otras cinco, muy juntas.",
			"*Llevas marca de soga, un revólver y un sombrero que alguien tuvo el detalle de enterrar contigo.",
			"*El cielo es color de latón. No es de día ni es de noche: es humo.", "*Al este hay un pueblo. Allí alguien sabrá por qué te pusieron aparte.",
		],
		tumbas = [
			"*Seis nichos de encargo. ABEL CUERVO. TOBÍAS RUELAS. NAZARIO LUNA. ELADIO PRIETO. ISMAEL VERA.",
			{
				"if": "f_nombre", "then": ["*El sexto ya no está en blanco. Alguien ha escrito tu nombre con carbón. La letra es de cura."],
				"else": ["*El sexto está rascado. No es odio de un día: quien lo hizo volvió varias veces."],
			},
		],
		durmiente = [
			"*La pared está tibia y es violeta. Late, o eso parece: es el agua de los tubos.",
			"*Es veta. Kilómetros. Todo lo que sostiene en pie a los de abajo sale de aquí.",
			{
				"if": "f_final", "then": [{"if": "fin_alba", "then": ["*Está fría."], "else": ["*Sigue tibia. Es tu trabajo que lo siga."]}],
				"else": [">Una piedra.", "*Una piedra. Lo demás lo pusieron los hombres."],
			},
		],
		cuervo_intro = [
			{ who = "cuervo" }, "*Está sentado en el escalón del cadalso, engrasando un revólver que ya brillaba. No levanta la vista.",
			"Seis años he tenido para pensar qué te diría. Y ahora me sobran las palabras.", ">No sé quién eres.", "Qué cómodo.",
			{ ask = [
				["¿Qué te hice?", ["Tú a mí, nada. A Grillo, que tenía diecisiete años, le pusiste precio."]],
				["No he venido a pelear", ["No. Tú nunca vienes a pelear. Tú te vas por la noche y luego hay papeles."]],
			] },
			"«O salíamos todos, o no salía ninguno.» ¿Te suena? Lo tallé yo. Tú sujetabas la vela.",
			"Tengo seis balas, Sexto. Una por cada uno. La tuya la he guardado para el final.",
		],
		cuervo_fin = [
			{ who = "cuervo" }, "*Cuervo se sienta contra el poste, muy despacio, como quien vuelve del trabajo.",
			"Leí tu firma. ¿Sabes lo que me costó? Le dije al de los manguitos que era mentira. Se lo dije tres veces.", ">¿Qué firma?",
			"Tan bien hecha. Hasta la erre torcida.",
			"*Quiere decir algo más. Se queda mirando un punto a tu lado, como si allí hubiera otra persona: la que él conocía.",
			"La llave es de la mina. Baja. Lo apuntan todo. Míralo tú y luego dime que no.",
			"*Antes de cerrar los ojos mira hacia arriba, al travesaño más alto. Allí guardaba su truco.",
			"*Abel Cuervo cierra los ojos. No los vuelve a abrir. No ha dicho que te perdone, porque no te perdona.", { cine = "acto1" },
			{ do = _MDataHistoria_SCRIPTS_cuervo_fin_do },
		],
		horror_intro = [
			{ who = "horror" }, "*La pared se despega. Son ciento trece hombres a los que el derrumbe dejó sin sitio donde acabar cada uno.",
			"TURNO SEIS. PASAMOS LISTA.", "ORTIZ. PRESENTE. LUNA, M. PRESENTE. ULLOA. PRESENTE. ULLOA. PRESENTE. ULLOA.", ">Ulloa. El turno ha terminado.",
			"EL TURNO NO TERMINA. NO HA SONADO EL SILBATO.", "*Todas las caras se vuelven hacia ti a la vez. Ninguna está enfadada. Eso es lo peor.",
		],
		horror_fin = [
			{ who = "horror" }, "*La masa se afloja. Durante un instante hay un hombre dentro, con una lista en la mano.",
			"Ciento trece. Están todos. Oiga... ¿Usted no era de los que nos trajeron la nómina?", ">Creo que sí.",
			"Se la gastaron en zapatos. Todos en zapatos. Qué risa nos dio.",
			"*Ulloa se lleva dos dedos a la boca y silba el fin del turno. Le sale flojo. Basta.",
			"*No se han ido: se han sentado. Mientras corra la veta volverán a levantarse. Pero hoy descansan.",
			"*En el hueco queda una lágrima de veta limpia. Al tocarla, ves lo que otros recuerdan.",
			"*En Santa Vela guardaban el libro de entierros. Un contrato dice cuándo firmó un hombre. Un entierro dice cuándo dejó de poder.",
		],
		custodio_intro = [
			{ who = "custodio" },
			"*Bajo el rosetón hay un hombre enorme arrodillado. Donde debería tener la cabeza tiene una campana. Entre los brazos, un libro.",
			"*No habla. Dentro de la campana, algo respira. Se oye rascar por dentro: tres veces, como quien llama.", ">Vengo por el libro.",
			"*La campana dice que no. Despacio. El bronce chirría.",
			{ ask = [
				["Usted lo vendió", ["*Los brazos aprietan el libro. Por debajo del borde de bronce cae una gota. No es aceite."]],
				["No le han dejado ni confesarse", ["*Se queda quieto un momento muy largo. Luego se levanta. Alguien le ordenó que se levantara siempre."]],
			] },
		],
		custodio_fin = [
			{ who = "custodio" }, "*La campana se raja de arriba abajo. Dentro hay un viejo muy pequeño, con seis años de silencio en la garganta.",
			"El tejado... Era por el tejado.",
			"*Empuja el libro hacia ti con dos dedos. No pide nada. Se apaga como una vela: primero la llama, después el humo, y luego el olor.",
			"@lujan|No lo abra de rodillas. Ya ha estado bastante tiempo tumbado.",
			"*Hay un cura en la puerta. Viejo, vivo, con una campana de mano. Es la misma que oías a lo lejos.",
		],
		registro = [
			"*Libro de entierros de Santa Vela. Año de 1871. La página de junio está más gastada que las demás.",
			"*«28 de junio. Abel Cuervo. Tobías Ruelas. Nazario Luna. Eladio Prieto. Ismael Vera, de diecisiete años. Juntos.»",
			"*«28 de junio. El sexto. Aparte.»", ">Veintiocho de junio.",
			{
				"if": "%d_contrato|d_contrato|jefe_prieto",
				"then": ["*El contrato lleva fecha del tres de julio. «Firmado en presencia del oficial.»", ">El tres de julio yo llevaba cinco días aquí debajo."],
				"else": ["*Si alguna vez encuentras un papel firmado por ti, ya sabes hasta qué día pudo ser tuyo."],
			},
			"*No es una prueba de inocencia. Es algo más pequeño y más duro: una fecha que no cabe.",
			"@lujan|Yo no le he dicho nada. Que conste. Lo ha leído usted.", ">¿Quién necesitaba que yo firmara?",
			"@lujan|Los que tienen el otro libro. La Dirección no está en el valle. Está al final de la vía que nadie usa.", { do = "f_registro" },
			{ cine = "acto2" },
		],
		final = [
			"*La Compuerta Maestra. A un lado, el lago entero del valle. Al otro, la mina.",
			"*Una rueda. Hacia la izquierda, abre. Hacia la derecha, queda como está.",
			{"if": "expedientes_todos", "then": ["*Has leído todos los papeles. No hay ninguno que te diga lo que tienes que hacer. Es un alivio."]},
			{"if": "cain_libre", "then": ["*Caín Pike espera arriba con dos caballos. Dijo que hasta que oyera el agua o hasta que oyera el silbato."]},
			"*Si la abres, se apagan los hornos. El Turno se acuesta, la Estación Siete queda debajo y tú te quedas con la veta que lleves dentro. Nadie sabe cuánta es.",
			"*Si la dejas, hay veta y hay tiempo. Tiempo para buscar bien. Los de abajo ficharán mañana a las seis.",
			{ ask = [["Abrir: que se inunde", "fin_alba"], ["Dejarla cerrada: necesito tiempo", "fin_vigilia"], ["Todavía no", []]] },
		],
		fin_alba = [">O salimos todos.", "*La rueda pesa lo que pesa un lago.", { do = func(): return Finale.run("fin_alba") }],
		fin_vigilia = [">Solo hasta que la encuentre.", "*Sueltas la rueda. En algún despacho, alguien moja la pluma.", { do = func(): return Finale.run("fin_vigilia") }],
		nombre = [
			"*Cinco estatuas arrodilladas, muy juntas. La sexta está en el rincón, de cara a la pared.",
			"*En las cinco peanas, nombres. En la sexta, con carbón de cura: el tuyo.",
			"*Lo lees en voz baja. No vuelve todo. Vuelve una carreta de noche, una niña medio dormida y tu propia voz prometiendo algo.", ">Tuve una hija.",
			"*Y vuelve otra cosa: que no se lo dijiste a ninguno de los cinco.", { do = "f_nombre" },
		],
		campana = [
			"*La campana ciega. No tiene cuerda. Está llena de agujeros de bala: así es como la tocaban.", "*Apoyas el cañón contra el bronce y disparas.",
			{ do = _MDataHistoria_SCRIPTS_campana_do }, "*El sonido baja por la mina y sale por el valle. Lejos, una campana de mano contesta. Una vez.",
			{ do = "f_campana" },
		],
		dibujo = [
			{ do = _MDataHistoria_SCRIPTS_dibujo_do },
			{
				"if": "#b_dibujo>=3",
				"then": ["*Una carreta, una mujer con trenza y una niña mirando hacia atrás. En la esquina, muy pequeño, un hombre que no se mueve."],
				"else": ["*Un dibujo a carbón, de niña: una casa, un caballo con cinco patas y un hombre con sombrero. El hombre no tiene cara."],
			},
		],
		nombreturno = [
			{ do = _MDataHistoria_SCRIPTS_nombreturno_do },
			{
				"if": "#q_nombre>=3", "then": ["*Una chapa de latón: LUNA, M. PICADOR. Con ésta están todas las que quedaban."],
				"else": ["*Una chapa de fichar, de latón, con un nombre y un agujero. Alguien la ha frotado hasta sacarle brillo."],
			},
		],
		pozo = [
			"*Un hombre sentado contra la pared de la cisterna, con las manos en el agua que ya no hay.",
			"*Lleva una alianza y una cantimplora grabada: TOMÁS. En el barro, a su lado, unas huellas pequeñas y una cuerda cortada.",
			"*No se cayó. Bajó a buscar agua para el pueblo, y alguien, arriba, cortó la cuerda cuando los muertos empezaron a subir por ella.",
			{ do = "q_pozo" },
		],
		jaula = ["*Una jaula de canario, abierta y vacía. La percha está gastada de tanto usarla.", { do = "q_jaula" }],
		canario = [
			"*Un canario amarillo sobre una viga. Es lo único amarillo que no es humo.",
			"*Dejas la jaula abierta en el suelo. El pájaro la mira, te mira y entra él solo, con mucha dignidad.", { do = "q_canario" },
		],
		cuadernos = [
			"*Los cuadernos originales de la Estación Siete. Nombres, dosis, horas de la muerte. Varias por persona.",
			"*Reuel quiere que se los lleves. Con esto alguien podría volver a empezar.", { do = "q_cuadernos" },
		],
		mecha = [
			"*Dejas la mecha encajada en la prensa rota y te apartas. Tres segundos. Dos.", { do = _MDataHistoria_SCRIPTS_mecha_do },
			"*La prensa deja de moverse por primera vez en seis años. Chispa lo habrá oído desde arriba.",
		],
		confesion1 = [
			"*Una voz sale de la tumba, educada, como de ventanilla.",
			"«Fui el juez que firmó las seis sentencias. No leí la causa. Me fijé en que el sello estuviera derecho.»",
			{ ask = [
				["Te absuelvo", [{ do = _MDataHistoria_SCRIPTS_confesion1_ask_do }, "«Gracias. No me lo creo, pero gracias.»"]],
				["Que te pese", [{ do = _MDataHistoria_SCRIPTS_confesion1_ask_do_2 }, "«Me parece justo.» Y suena a que se lo parece."]],
			] },
		],
		confesion2 = [
			"*La losa tiembla cuando te acercas.", "«Yo hice la cuerda. Seis varas. Me dijeron que era para una campana. Olía a mentira y la trencé igual.»",
			{ ask = [
				["Te absuelvo", [{ do = _MDataHistoria_SCRIPTS_confesion2_ask_do }, "«Entonces ya puedo soltarla.»"]],
				["Que te pese", [{ do = _MDataHistoria_SCRIPTS_confesion2_ask_do_2 }, "«Pesa. Pesa seis varas.»"]],
			] },
		],
		confesion3 = [
			"*En el confesionario hay alguien. Se oye respirar.",
			"«Yo era hermano de esta casa. Sostuve la escalera cuando le pusieron la campana al prior. Dije que era por su bien.»",
			{ ask = [
				["Te absuelvo", [{ do = _MDataHistoria_SCRIPTS_confesion3_ask_do }, "«Dígaselo a él, si lo ve.»"]],
				["Que te pese", [{ do = _MDataHistoria_SCRIPTS_confesion3_ask_do_2 }, "«Sí. Alguien tenía que decirlo.»"]],
			] },
		],
		duelo = [
			"*Tres sombreros colgados de un árbol seco. Un cartel: «EL DUELO DE LOS MUERTOS. Uno a uno. Sin testigos».",
			{ ask = [["Descolgar los sombreros", [{ do = func(): return Campana.duel() }]], ["Dejarlos donde están", []]] },
		],
		salcedo_rinde = [
			{ who = "salcedo" }, "¡Basta! ¡Basta! Ya está. Tuco era el listo, y mira.",
			"Yo solo llevaba los caballos. Déjame ir y no me vuelves a ver. Te lo juro por mi madre, que está ahí arriba, buscándome.",
			{ ask = [
				[
					"Vete. No vuelvas",
					[
						{ do = _MDataHistoria_SCRIPTS_salcedo_rinde_ask_do }, "No... no te vas a arrepentir.",
						"*Nacho Salcedo corre como quien no ha corrido nunca hacia ningún sitio bueno.",
					],
				],
				["Barragán te quiere muerto", [{ do = _MDataHistoria_SCRIPTS_salcedo_rinde_ask_do_2 }, "*No se tapa la cara. Eso se lo reconoces."]],
			] },
		],
	 }
	SPOTS = {
		q_pozo = { label = "Examinar", script = "pozo", art = "cuerpo" },
		q_jaula = {"label": "Recoger la jaula", "script": "jaula", "art": "jaula", "when": "q_canario_a"},
		q_canario = {"label": "Dejar la jaula", "script": "canario", "art": "canario", "when": "q_jaula"},
		q_cuadernos = { label = "Coger los cuadernos", script = "cuadernos", art = "libros" },
		q_mecha = {"label": "Colocar la mecha", "script": "mecha", "art": "brillo", "when": "q_mecha_on"},
		q_duelo = { label = "Mirar los sombreros", script = "duelo", art = "sombreros" },
		f_nombre = { label = "Leer el nombre", script = "nombre", art = "brillo" },
		f_campana = { label = "Tañer la campana", script = "campana", art = "brillo" },
		f_registro = { label = "Abrir el libro de entierros", script = "registro", art = "libros" },
		f_final = { label = "Poner las manos en la rueda", script = "final", art = "brillo" },
	 }
	_paso_13178()
	_paso_13293()
	_paso_13412()
	EXTRAS = {
		canon = [{ cond = "q_salcedo&!elite_salcedo1", foe = "pistolero 30 17 salcedo1" }],
		tuneles = [{ cond = "q_salcedo&!q_salcedo2", foe = "pistolero 50 15 salcedo2" }],
		trituradora = [{ cond = "q_mecha_on&!q_mecha_ok", obj = "spot q_mecha 48 15" }],
		ultima = [{ cond = "q_caravana_fin", obj = "npc elias 104 15" }, { cond = "jefe_cuervo", obj = "npc coplero 62 15" }],
		candil = [{ cond = "m_canario", obj = "spot canario_feliz 41 15" }], nave = [{ cond = "jefe_custodio&!f_libros", obj = "npc lujan 53 15" }],
		ermita = [{ cond = "f_libros", obj = "npc lujan 33 15" }],
	 }
	SPOTS.canario_feliz = { label = "Escuchar al canario", script = "canariofeliz", art = "canario" }
	SCRIPTS.canariofeliz = ["*Canta tres notas. Las mismas tres. A Campo Candil le parecen un concierto."]


static func _paso_13178():
	for i in [1, 2, 6]:
		SPOTS["b_dibujo" + JS.s(i)] = { label = "Recoger el dibujo", script = "dibujo", art = "papel" }

static func _paso_13293():
	for i in [1, 5, 6]:
		SPOTS["q_nombre" + JS.s(i)] = { label = "Recoger la chapa", script = "nombreturno", art = "chapa" }

static func _paso_13412():
	for i in range(1, 4):
		SPOTS["q_confesion" + JS.s(i)] = { label = "Escuchar", script = "confesion" + JS.s(i), art = "alma" }

static func _MDataHistoria_SCRIPTS_cuervo_fin_do():
	# --- Cuervo ---
	Campana.pon("viaje")
	Juego.toast("Los descansos se reconocen", "Ya puedes viajar entre ellos")

static func _MDataHistoria_SCRIPTS_campana_do():
	# --- El Turno ---
	# --- El Custodio ---
	# --- Compuerta Maestra: la decisión ---
	Sonido.play("bell")
	Sonido.play("fusil")
	Juego.shake(8)
	VFX.ringOut(Juego.player.x, Juego.player.y - 50, 420, MArtPalette.PAL.ember[4])

static func _MDataHistoria_SCRIPTS_dibujo_do():
	# --- Secundarias: objetos y decisiones ---
	Campana.pon(Campana.said.get("id"))
	Sonido.play("papel")

static func _MDataHistoria_SCRIPTS_nombreturno_do():
	Campana.pon(Campana.said.get("id"))
	Sonido.play("moneda")

static func _MDataHistoria_SCRIPTS_mecha_do():
	Campana.timer = null
	Campana.pon("q_mecha_ok")
	Juego.shake(8)
	Sonido.play("boom")
	VFX.explosion(Juego.player.x + 40, Juego.player.y - 20, 60)

static func _MDataHistoria_SCRIPTS_confesion1_ask_do():
	Campana.pon("q_confesion1")
	Campana.pon("abs1")

static func _MDataHistoria_SCRIPTS_confesion1_ask_do_2():
	Campana.pon("q_confesion1")
	Campana.pon("con1")

static func _MDataHistoria_SCRIPTS_confesion2_ask_do():
	Campana.pon("q_confesion2")
	Campana.pon("abs2")

static func _MDataHistoria_SCRIPTS_confesion2_ask_do_2():
	Campana.pon("q_confesion2")
	Campana.pon("con2")

static func _MDataHistoria_SCRIPTS_confesion3_ask_do():
	Campana.pon("q_confesion3")
	Campana.pon("abs3")

static func _MDataHistoria_SCRIPTS_confesion3_ask_do_2():
	Campana.pon("q_confesion3")
	Campana.pon("con3")

static func _MDataHistoria_SCRIPTS_salcedo_rinde_ask_do():
	var e = Campana.said
	Campana.pon("salcedo_libre")
	Campana.pon("q_salcedo2")
	e.broken = 0
	e.dead = true
	VFX.vanish(e)

static func _MDataHistoria_SCRIPTS_salcedo_rinde_ask_do_2():
	Campana.pon("salcedo_muerto")
	var e = Campana.said
	JS.metodo(e, "damage", [9999, { dir = 1, fine = true, y = e.get("y") - e.get("h") }])

