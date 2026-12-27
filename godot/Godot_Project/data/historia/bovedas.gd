class_name MDataBovedas
extends RefCounted
## LAS BÓVEDAS DE VENTURA: descenso opcional bajo Las Turbinas, abierto al acabar con El Turno.
## Papeles, gente, encargos y guiones. Las salas están en salas-confines.js y el jefe en js/boss-ventura.js.
# Procede de js/data/bovedas.js



static func _arranca():
	JS.asigna(MDataTextos.SIGNS, [{ s_descenso = [
		"*BÓVEDAS PARTICULARES DE D. EVARISTO VENTURA. Solo accionistas.",
		{
			"if": "jefe_horror", "then": ["*La trampilla del suelo está abierta. Los contrapesos eran ciento trece y ya no pesan."],
			"else": ["*Una trampilla en el suelo, trabada por un contrapeso enorme. El cartel lo explica: «Sujeta por el Turno». Mientras el Turno siga en su puesto, no se moverá."],
		},
	] }])
	JS.asigna(MDataTextos.DOCS, [{
		d_biblioteca2 = [
			"Deuda traspasada", "entranas",
			"Julián Medina, guardia de la nómina robada el 2 de mayo de 1871. Falta en caja: 4.100 pesos. Responsable: el citado Medina, por estar delante. Fallecido el 14 de mayo, en custodia.",
			"La deuda no fallece. Se traspasa a la viuda, Rosaura, y a la hija, por este orden. La hija causa baja en julio. Se traspasa entera a la viuda.",
		],
		d_tesoro = [
			"Testamento de don Evaristo", "entranas", "Lego todo lo que tengo al cargo. El cargo lo ocupará quien firme como yo.",
			"Está firmado cuatro veces. Las cuatro firmas son iguales, y ése es el problema: nadie firma cuatro veces igual.",
		],
	 }])
	JS.asigna(MDataHistoria.SPOTS, [{
		q_anillo = { label = "Coger el anillo", script = "anillo", art = "brillo" },
		q_contratos = { label = "Abrir la última caja", script = "contratos", art = "brillo" },
	 }])
	JS.asigna(MDataHistoria.SCRIPTS, [{
		anillo = MDataConfines.pickUp("*Un anillo de oro, abollado, medio hundido en la veta. Por dentro pone: «Mercedes: todo lo mío es tuyo».", "*La veta ha crecido alrededor sin llegar a tocarlo. Ha habido que romper piedra para sacarlo."),
		contratos = [
			{ do = _do }, "*La última caja no guarda oro. Guarda papel: miles de contratos, atados por pueblos con cinta verde.",
			"*Está el de Ramiro, el de Juanito y el de Gabriel Ortega. Está el de Octavio Reuel. Está el de ciento trece hombres en una sola hoja.",
			"*Y al fondo, un sobre: «Expediente 6-S. Original en Dirección General, por la Línea Muerta. Para consultarlo se requiere el sello del propietario».",
			"*El sello está en la mesa. Nadie lo está usando.",
			{ ask = [
				[
					"Quemarlos todos",
					[
						{ do = "contratos_quemados" }, "*Arden sin humo. Cada hoja hace, al prender, el ruido de alguien que se sienta después de un día muy largo.",
						"*El de Fermín Ortega es el último. Tarda un poco más que los otros.", { do = "m_contratos_fin" },
					],
				],
				[
					"Llevárselos a sus dueños",
					[
						{ do = "contratos_guardado" }, "*Te llevas los del valle atados con su cinta. Pesan más que un muerto y ocupan menos.",
						"*Hay gente que querrá verlo arder con sus propios ojos.", { do = "m_contratos_fin" },
					],
				],
			] },
		],
		ventura_intro = [
			{ who = "ventura" }, "*Detrás del escritorio hay un hombre inmenso. Tiene una caja fuerte donde los demás tienen el vientre. Está contando.",
			"Siéntese. No, ahí no, que está vendida.", ">Evaristo Ventura.",
			"Propietario. Bajé a comprobar un ruido y resultó que era una oportunidad. ¿Viene por lo del Turno? Ciento trece empleados. ¿Sabe lo que cuesta despedir a ciento trece empleados? Nada. Por eso me ofende tanto.",
			{ ask = [
				["Usted falsificó mi firma", ["¿Yo? Yo no sé ni cómo se llama usted. Yo firmo lo que me traen. A veces me lo traen ya firmado, y es un descanso."]],
				[
					"El turno se acaba, don Evaristo",
					[
						"El turno es mío. Tengo el recibo.",
						"Si se acaba, vence todo. Todos los sueldos, todos los años, todos los muertos, de golpe. ¿Usted ha visto alguna vez una factura así?",
					],
				],
			] },
			"Voy a embargarle las armas. Una por una. Si le quito la que lleva en la mano, saque otra; si no tiene otra, haber ahorrado.",
		],
		ventura_fin = [
			{ who = "ventura" }, "*La puerta de la caja se queda abierta. Dentro no hay nada. Una estantería y una moneda de cuarenta que no es suya.",
			"No puede ser. Lo contaba todos los días. Lo contaba...",
			"*Encima de la mesa hay una pila de órdenes con su firma. La tinta de la última está fresca. Él lleva días sin levantarse.",
			">¿Quién firma por usted?", "Alguien de Personal. No me acuerdo de la cara.",
			"*Ventura mete la mano en el hueco, hasta el hombro, buscando. Sigue buscando cuando ya no queda brazo.",
			"*Detrás del despacho, un cerrojo que nunca se había movido se mueve.",
		],
	 }])
	JS.asigna(MDataGente.NPC, [{
		crisanto = {
			name = "Crisanto, mayordomo", look = { coat = "negro", hat = "nada", beard = 1, thin = 1 },
			say = [
				["m_contratos", ["He abierto todas las puertas. Todas. Luego me he sentado en un sillón de los buenos. No sabía que rechinaban."]],
				[
					"jefe_ventura&!cris_libre",
					[
						"He oído el golpe. Le confieso que he seguido puliendo la cuchara. Es la costumbre.", ">Ya no tiene a quién servir.",
						"No. ¿Verdad? Qué cosa tan rara de llevar en los hombros. Tenga, esto era de las propinas. Seis años de propinas de gente que no se iba.",
						{ give = "plata:120" }, { do = "cris_libre" },
					],
				],
				[
					"!sabe_crisanto",
					[
						"¿A quién anuncio?", ">A nadie.",
						"Excelente. Es el nombre que más se repite en el libro de visitas. El señor recibe al fondo, por el Montacargas de Caudales. La señora no recibe: está en la capilla, por la biblioteca y el invernadero.",
						"Un consejo, si me lo permite. Los papeles del señor persiguen a las visitas. Si uno le alcanza, el arma que lleve en la mano deja de ser suya un ratito. Las otras, no.",
						{ do = "sabe_crisanto" },
					],
				],
				["", ["Al comedor, derecho. No se siente a la mesa. Luego se ofenden y se levantan todos."]],
			],
		 },
		mercedes = {
			name = "Mercedes de Ventura", look = { coat = "verde", skirt = 1, hair = "mono", prop = "vela" },
			say = [
				[
					"m_anillo&jefe_ventura",
					[
						"He notado que ya no estaba. Fue como cuando deja de sonar algo que llevabas años sin oír.",
						"Voy a subir a ver un pozo. Me han dicho que vuelve a ser de todos.",
					],
				],
				[
					"m_anillo",
					[{
						"if": "anillo_ortega", "then": ["Casilda Ortega. Pagará el agua de dos inviernos. Dígale que no es caridad: es el cambio."],
						"else": ["Lo llevo colgado, no puesto. Hay una diferencia y me ha costado treinta años encontrarla."],
					}],
				],
				[
					"q_anillo",
					[
						"Eso lo tiré yo. Lo tiré muy lejos.", "*Lo coge con dos dedos, como se coge una avispa muerta.",
						"Seis años entre la veta y ni se ha rayado. Era bueno. Yo siempre pensé que era falso. ¿Qué hace una con esto?",
						{ ask = [
							[
								"Véndalo y pague el agua de los Ortega",
								[
									{ do = "anillo_ortega" },
									"Los cuarenta pesos. Sí. Yo servía el café mientras Fermín firmaba. Le puse dos terrones. Me pareció que con eso ya ayudaba.",
									{ do = "m_anillo_fin" },
								],
							],
							["Quédeselo, para acordarse", [{ do = "anillo_mercedes" }, "Para acordarme. No de él. De la que dijo que sí.", { do = "m_anillo_fin" }]],
						] },
					],
				],
				[
					"!sabe_mercedes",
					[
						"Si viene a rezar, hay sitio. Si viene a cobrar, la puerta por la que ha entrado sirve también al revés.", ">¿Es usted su mujer?",
						"Soy la primera cosa que compró. Fui barata: un pozo y una promesa. Aquí abajo la capilla es mía; es la única habitación que no tiene caja.",
						"Tiré el anillo a la Veta Madre, más abajo del montacargas. Desde entonces él cuenta más despacio, como si le faltara un número. Me gustaría volver a verlo. Una vez. Para estar segura.",
						{ do = "sabe_mercedes" },
					],
				],
				["", ["La Veta Madre, al fondo del montacargas. Brilla mucho todo lo demás. Lo que no brille, eso es."]],
			],
		 },
		contable = {
			name = "Anselmo Prieto, contable", look = { coat = "gris", hat = "nada", glasses = 1, thin = 1, beard = 1 },
			say = [
				["m_contratos", ["He hecho la suma final. Da cero. Nunca me había dado cero. Es precioso, es redondo."]],
				["jefe_ventura", ["La última caja está detrás de su despacho. Yo no tengo llave. Usted, por lo visto, tampoco la ha necesitado."]],
				[
					"!sabe_contable",
					[
						"Chist. Si pierdo la cuenta tengo que empezar desde agosto.", ">¿Qué cuenta?",
						"Lo que se debe. A todos. Si el turno terminara, vencería entero. Por eso se pararon los relojes. En contabilidad lo llamamos «coste compartido»: lo comparten todos menos nosotros.",
						"Tuve un hermano en este oficio. Eladio. Le dio por mirar para quién sumaba. Está en la Sala de Firmas, detrás de la Caja. O estaba. No me dejan preguntar.",
						"Los contratos están en la última caja, detrás del despacho. Mientras existan, arriba nadie causa baja: siguen en plantilla.",
						"El señor lleva la caja en el cuerpo. Es dura por fuera. Pero después de cada esfuerzo la abre para comprobar que sigue lleno. Ahí. Yo no le he dicho nada.",
						{ do = "sabe_contable" },
					],
				],
				["", ["Cuando la abre, cuenta hasta dos y pico y la cierra. Llevo años cronometrándolo. Uno tiene que tener algo."]],
			],
		 },
	 }])
	MDataGente.NPC.get("abuelo").get("say").push_front([
		"m_contratos&!abuelo_papel",
		[
			"*Don Fermín tiene la mano abierta sobre la mesa. La mira.", "Se me ha ido la tinta de los dedos. Seis años lavándome y se ha ido hoy, sola.",
			{
				"if": "contratos_guardado", "then": ["Me lo ha traído. Ahora lo quemo yo. Con su permiso. Con el mío, quería decir."],
				"else": ["Los ha quemado todos. El mío también. Gracias. No me lo merecía, y gracias."],
			},
			{ do = "abuelo_papel" },
		],
	])
	MDataMisiones.MISSIONS.append_array([{
		id = "anillo", title = "La primera compra", from = "Mercedes de Ventura", start = "sabe_mercedes|q_anillo",
		steps = [
			["Encuentra el anillo en la Veta Madre, al fondo del montacargas.", "vetamadre", "q_anillo"],
			["Llévaselo a Mercedes, en su capilla.", "capillaprivada", "m_anillo_fin"],
		],
		reward = ["vida", "almas:60"],
	 }, {
		id = "contratos", title = "Coste compartido", from = "El contable", start = "sabe_crisanto|sabe_contable|jefe_ventura",
		steps = [
			["Baja por las bóvedas hasta el despacho de don Evaristo y haz que rinda cuentas.", "despacho", "jefe_ventura"],
			["Abre la última caja, detrás del despacho, y decide qué hacer con los contratos.", "tesoro", "m_contratos_fin"],
		],
		reward = ["pieza", "almas:80"],
	 }])
	JS.asigna(MDataMejoras.ELITES, [{ pareja = { name = "La pareja de baile", hp = 1.6, plata = 110, almas = 18 } }])


static func _do():
	Campana.pon("q_contratos")
	Sonido.play("gate")

