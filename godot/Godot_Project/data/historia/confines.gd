class_name MDataConfines
extends RefCounted
## LOS CONFINES: gente, guiones, encargos y papeles del Valle Hundido, Villa Ventura y La Hora Parada.
## Se carga el último de js/data y solo añade entradas a las tablas que ya existen.
# Procede de js/data/confines.js

static var LOCKS


static func _arranca():
	LOCKS = {
		f_boca = {
			open = "La llave gira y el agua levanta el ascensor",
			shut = [{
				"if": "k_mina",
				"then": [
					"*La llave de Cuervo encaja, pero detrás de la reja no hay ascensor: solo un cable flojo y un contrapeso vacío.",
					"*Un cartel: «Funciona con agua de la Presa Ventura. Si no hay agua, no hay mina. Si no hay mina, no hay sueldo».",
				],
				"else": ["*Una reja de la Compañía Ventura. La cerradura lleva grabado un cuervo."],
			}],
		 },
		f_ficha = {
			open = "Ficha 114. Salida registrada",
			shut = [
				"*Una máquina de fichar, de latón, todavía caliente. Tiene una ranura y una bombilla roja.",
				"*«EMPLEADO: INTRODUZCA SU FICHA DE SALIDA. LAS FICHAS SE CUSTODIAN EN LA CAJA DE VILLA VENTURA.»",
			],
		 },
		f_nave = {
			open = "Las hojas se abren solas, sin prisa",
			shut = [
				"*Tres huecos en la madera: una campana, un nombre y un reloj.",
				{"if": "f_campana", "then": ["*El de la campana vibra."], "else": ["*El de la campana está mudo. Habrá que tañer la campana ciega."]},
				{
					"if": "f_nombre", "then": ["*El del nombre ya no está en blanco."],
					"else": ["*El del nombre está en blanco. Aquí no entra nadie que no sepa decir quién es."],
				},
				{
					"if": "f_hora", "then": ["*El del reloj marca la hora de difuntos."],
					"else": ["*El del reloj marca las doce, como todos los de la Compañía. No es la hora."],
				},
			],
		 },
	 }
	JS.asigna(MDataTextos.LEVERS, [{
		t_comp1 = "Una compuerta se levanta. El agua se lo piensa", t_comp2 = "Una compuerta se levanta. El agua se lo piensa",
		t_comp3 = "Una compuerta se levanta. El agua se lo piensa", f_presa = "El agua baja hacia la mina. Se oye subir un ascensor",
		t_sello1 = "Un sello de lacre se parte en algún despacho", t_sello2 = "Un sello de lacre se parte en algún despacho",
		t_sello3 = "Un sello de lacre se parte en algún despacho", f_chimenea = "La trampilla de la chimenea se ha descorrido",
		t_hora1 = "Un reloj da un paso. Solo uno", t_hora2 = "Un reloj da un paso. Solo uno", t_hora3 = "Un reloj da un paso. Solo uno",
	 }])
	JS.asigna(MDataTextos.SIGNS, [{
		s_presa = ["*PRESA VENTURA. Turno de compuertas: una aquí arriba, otra en Las Compuertas y otra en el Molino. La del agua no baja si falta alguna."],
		s_tren = ["*Un poste de vía: «ÚLTIMA AGUA, 3 LEGUAS. LÍNEA MUERTA, 0»."],
		s_villa = ["*BIENVENIDO A VILLA VENTURA. Aquí todo es suyo mientras trabaje. Las farolas las paga usted."],
		s_oficinas = ["*VENTANILLA ÚNICA. Arriba, el sello de Dirección. Abajo, reclamaciones. La escalera de reclamaciones no tiene puerta de salida."],
		s_caja = ["*La Caja lleva tres sellos: uno en Las Turbinas, otro sobre el Lago Negro y el último en el despacho de Dirección. Sin los tres no se abre ni al dueño."],
		s_lazareto = ["*LAZARETO DE SANTA VELA. Se ruega no preguntar a los enfermos cuándo murieron. Están en ello."],
		s_acantilado = ["*Escalones tallados para monjes sin prisa. Al este, por arriba, el Puente de los Penitentes. Los garfios son de cuando subían campanas."],
		s_observatorio = ["*OBSERVATORIO. Servicio Horario de la Compañía Ventura. Tres relojes gobiernan la Cúpula: el del Huerto, el del Puente y el de la Galería del Sol. Los tres marcan las doce por orden de Dirección."],
	 }])
	# --- Papeles ---
	JS.asigna(MDataTextos.DOCS, [{
		d_acequia = [
			"Reparto de aguas", "polvo", "Lunes, Ortega. Martes, Ortega. Miércoles, la iglesia. Jueves, Ortega.",
			"Con tinta más nueva: «Lunes, Ventura. Martes, Ventura. Miércoles, Ventura. La iglesia está conforme». Al lado: «Y que venga alguien a tapar el pozo viejo, que hay gente mirando».",
		],
		d_casona = [
			"Contrato de compraventa", "polvo",
			"Evaristo Ventura adquiere el agua del valle por cuarenta pesos y tres empleos fijos para los hijos de la familia.",
			"Firma del cabeza de familia: Fermín Ortega. La tinta se ha corrido, como si el papel se hubiera mojado al firmarlo.",
		],
		d_presa = [
			"Carta del ingeniero de la presa", "polvo",
			"Don Evaristo: el muro aguanta. Lo que no aguanta es el valle. Había once casas abajo y me dijo usted que estaban vacías.",
			"No lo estaban. Me contestó usted que ya lo estarían. Le devuelvo el sueldo de julio.",
		],
		d_quebrada = [
			"Cruz de palo", "polvo", "«Gabriel Ortega, que quiso volver a pie.»",
			"La tierra de delante está removida desde dentro y luego alisada con la palma de la mano, con cuidado, por alguien que no quería dar trabajo.",
		],
		d_calderas = [
			"Tabla de combustible", "entranas", "Carbón: agotado en marzo. Madera: agotada en mayo. Mobiliario: agotado en junio.",
			"Agosto en adelante: veta. Al margen: «El humo no se va del valle. Consultado Dirección: mejor. Con el valle a oscuras nadie sabe a qué hora sale».",
		],
		d_oficinas2 = [
			"Memoria de Dirección", "entranas",
			"Pregunta el accionista si los trabajadores no protestan. Respuesta: protestaban. Desde que se paran los relojes a las doce no termina ningún turno, y un turno que no termina no se cobra.",
			"Desde agosto, además, buena parte de la plantilla ha dejado de comer. Es la mejor campaña de la historia de esta casa.",
		],
		d_caja = [
			"Libro mayor", "entranas", "Activo: una veta, un valle, ciento trece hombres sin gastos de manutención. Pasivo: ninguno, mientras nadie salga.",
			"Última línea: «Ficha 114, de salida. Hecha por error. Guardar bajo tres sellos. Que no la encuentre nadie que quiera irse».",
		],
		d_observatorio = [
			"Parte del Servicio Horario", "consagrada",
			"9 de agosto de 1871. Recibida orden de detener los tres relojes maestros a las doce. Motivo: «ajuste contable». Duración: «hasta nuevo aviso».",
			"Mientras den las doce sigue siendo el primer turno del día 7. El derrumbe ocurrió, por tanto, fuera de horario. No hay nada que indemnizar.",
			"He preguntado cuándo llegará el nuevo aviso. Me han dado un folleto.",
		],
		d_sacristia = [
			"Inventario de la sacristía", "consagrada",
			"Casullas, 9. Cálices, 4. Campanas, 2. Libro de entierros, tomo de 1871: vendido por el prior, once pesos y arreglo del tejado.",
			"Corrección, tres semanas después: «Campanas, 1. La otra la lleva puesta».",
		],
	 }])
	JS.asigna(MDataHistoria.SCRIPTS, [{
		marca1 = pickUp("*Un hierro de marcar con una R. El mango está envuelto en cuero para una mano grande.", "*Aquí abajo, entre las barricas, alguien durmió muchas noches con tal de no dormir en casa."),
		marca2 = pickUp("*Un hierro con una J. Es más corto que los demás: se lo hicieron a medida, para un crío.", "*Está limpio. En todo el matadero es lo único que está limpio."),
		marca3 = pickUp("*Un hierro con una G, clavado en la tierra como una cruz.", "*Gabriel llegó más lejos que ninguno. Desde aquí, si no fuera por el humo, se vería la luz de la cocina."),
		relo1 = pickUp("*Un reloj de bolsillo entre los dientes del molino. Las 12:00.", "*Al cogerlo, las aspas hacen un ruido parecido a dar las gracias."),
		relo2 = pickUp("*El reloj de la escuela. Los niños le han pintado cara. Está bostezando.", "*Las 12:00, la hora del recreo. Llevan seis años de recreo."),
		relo5 = pickUp("*Un reloj de arena. La arena está a medio caer, quieta en el aire del cuello.", "*Lo tumbas para llevártelo. No le importa."),
		bill1 = pickUp("*Billete número 1. «A nombre de: el maquinista.» Está sin picar. Ni siquiera él llegó a salir."),
		bill4 = pickUp("*Billete número 2, seco en medio de tanta agua. «A nombre de: madre e hijo.» El niño viajaba gratis."),
		bill5 = pickUp("*Billete número 3. «A nombre de:» y un espacio en blanco. El papel está tibio y tiene la forma de tu bolsillo."),
		rem1 = pickUp("*Llenas la cantimplora en el fondo de la presa. Es agua corriente. En este valle, eso es casi un milagro."),
		rem2 = pickUp("*Una esquirla de veta blanca, sin una sola hebra violeta. Es la veta antes de que la quemen: una piedra.", "*No pesa y no hace nada. Se agradece."),
		rem3 = pickUp("*Una flor que se abre y se cierra entre las filas de relojes. La cortas al abrirse.", "*Se cierra en tu mano. Luego, muy despacio, se vuelve a abrir."),
		hora = [
			"*La aguja maestra de la Compañía mide lo que un hombre tumbado. Apunta a las doce y la han clavado a la piedra con seis clavos.",
			"*Un cartelito de latón: «NO TOCAR. MIENTRAS DEN LAS DOCE, EL TURNO SIGUE ABIERTO».", ">Seis años pagando medio día.",
			"*Arrancas los clavos uno a uno. Empujas. No pasa nada. Empujas.", { do = _do }, "*Las doce y un minuto.",
			"*En todo el valle, a la vez, miles de relojes dan un paso. Lejos, un silbato se queda a medias: no sabe qué anunciar.", { do = "f_hora" },
		],
		marcas_vuelta = [
			{ who = "casilda" }, "*Casilda pone los tres hierros sobre la mesa, por orden de edad.",
			"R de Ramiro. G de Gabriel. J de Juanito, que no quiso que lo llamaran Juan hasta los doce. No llegó.",
			"Si los clavo en la entrada, volverán. Conocen la marca. Pero volverán como son ahora, y yo ya no sé si eso es volver.",
			{ ask = [
				[
					"Llámelos. Yo estaré aquí",
					[
						{ do = "marcas_arma" }, "Póngase en la puerta, entonces. Y no me los deje a medias. Si hay que acostarlos, que sea hoy y que sea bien.",
						"*Clava los hierros. El valle se queda callado un momento, como cuando alguien contiene la risa.",
					],
				],
				[
					"Entiérrelos. Déjelos ir",
					[
						{ do = "marcas_enterradas" }, "*Cava ella. No deja que la ayudes. Tres agujeros pequeños bajo el árbol.",
						"Ya está. Es raro. He tardado seis años en hacer algo de media hora.",
					],
				],
			] },
		],
	 }])
	_paso_9531()
	MDataHistoria.SPOTS.f_hora = { label = "Mover la aguja", script = "hora", art = "brillo" }
	# --- Gente ---
	JS.asigna(MDataGente.NPC, [{
		casilda = {
			name = "Casilda Ortega", look = { coat = "rojo", skirt = 1, hair = "trenza", apron = 1 },
			say = [
				["fin_alba", ["Se ha ido el humo. He visto lo sucia que está la cocina. Me he reído sola, que da miedo."]],
				[
					"m_hijos",
					[{
						"if": "marcas_arma",
						"then": ["Los oí llegar a los tres. Venían discutiendo, como siempre. Luego ya no.", "Gracias por estar en la puerta. Yo no habría podido abrir ni cerrar."],
						"else": ["Riego los tres agujeros. No va a salir nada. Es por tener algo que regar."],
					}],
				],
				[
					"amb_rancho&!m_hijos",
					[
						"Ya están. Los he tapado con la manta buena. Juanito cabía entero. Había crecido menos de lo que yo me acordaba.",
						"Esto era para la boda de Ramiro. Cójalo usted, que se irá de aquí algún día.", { do = "m_hijos_fin" },
					],
				],
				[
					"marcas_enterradas&!m_hijos",
					[
						"Me encuentro bien. No se lo diga a nadie, que da vergüenza.", "Tenga. Era para la boda de Ramiro. No va a haber boda, y está bien que no la haya.",
						{ do = "m_hijos_fin" },
					],
				],
				["marcas_arma", ["A la puerta. Ya vienen. Conozco los pasos."]], ["#q_marca>=3", [{ do = func(): return Dialogo.jump("marcas_vuelta") }]],
				[
					"!sabe_casilda",
					[
						"Si viene a comprar agua, llega seis años tarde. Si viene a venderla, también.", ">Necesito que baje agua a la mina.",
						"Mire qué bien. Primero se la llevan y ahora la devuelven.",
						"La presa de Ventura está al este, pasado el matadero. Tiene tres compuertas: una encima del muro, otra en Las Compuertas y otra en el Molino. Mis hijos las llevaban, una cada uno.",
						">¿Dónde están sus hijos?",
						"En el turno. Eso me dijeron. Cada uno llevaba su hierro de marcar, con su letra. Si encuentra los hierros, tráigamelos. A ellos no se lo pido. A ellos ya no sé si quiero verlos.",
						{ do = "sabe_casilda" },
					],
				],
				[
					"",
					["Ramiro bajaba mucho a la bodega. Juanito trabajaba en el matadero; le daban pena las reses. Gabriel echó a andar hacia casa por la Quebrada, más allá del tren."],
				],
			],
		 },
		abuelo = {
			name = "Don Fermín", look = { coat = "gris", hat = "paja", beard = 1, prop = "baston", thin = 1 },
			say = [
				[
					"elite_matarife&elite_presero&elite_cajero&elite_relojero&!m_jefecillos",
					[
						"¿Los cuatro? ¿El Matarife, el Presero, el Cajero y hasta el fraile?",
						"*Don Fermín saca una moneda negra, muy usada, y la deja sobre la mesa. Tarda en soltarla.",
						"Son los cuarenta pesos. Los del agua. No me los gasté nunca. Que sirvan para algo que no me dé vergüenza.", { do = "m_jefecillos_fin" },
					],
				],
				[
					"!q_jefecillos",
					[
						"Casilda no me habla. Me pone la sopa y no me habla. Tiene razón, y la sopa también está fría.",
						"Yo firmé. El agua, a cambio de tres empleos fijos. Fijos, decía el papel. No pone usted cara de saber lo fijos que eran.",
						{ ask = [
							[
								"¿Quién los empleó?",
								[
									"Los capataces de Ventura. Siguen en su puesto, como si alguien les pagara. El Matarife, aquí al lado. El Presero, en el fondo de la presa. El Cajero Mayor, en un pueblo que hay bajo la mina. Y un fraile que les vendía las horas, allá por Santa Vela.",
									"Yo ya no puedo con un cubo. Usted puede con cuatro hombres. Vaya si puede.", { do = "q_jefecillos" },
								],
							],
							[
								"Firmó usted",
								[
									"Sí. Con letra bien clara. He practicado mucho desde entonces y no se me ha olvidado.",
									"Los que los pusieron a trabajar siguen cobrando: el Matarife, el Presero, el Cajero Mayor y un fraile relojero. Si los borra a los cuatro, vuelva. No es perdón. Es orden.",
									{ do = "q_jefecillos" },
								],
							],
						] },
					],
				],
				["m_jefecillos", ["Hoy me ha dicho «coma». Una palabra. He repetido."]], ["", [{ do = _do_2 }]],
			],
		 },
		revisor = {
			name = "El revisor", look = { coat = "azul", hat = "copa", beard = 1, badge = 1, thin = 1 },
			say = [
				[
					"#q_bill>=3&!m_tren",
					[
						"El maquinista. Una madre con su hijo. Y éste. Éste no lleva nombre.", ">Creo que es mío.",
						"Eso creen todos. A veces aciertan. Reglamento en mano: si los pico, el 12:06 sale. Los que están aquí se van, y usted tiene plaza.",
						{ ask = [
							[
								"Pícalos todos menos el mío",
								[
									{ do = "tren_sale" }, "*Clic. Clic. En los asientos, tres sombras se incorporan y recogen un equipaje que no está.",
									"Me quedo con el último en depósito. No caduca. Lo he mirado.", "*El vagón no se mueve, pero durante un instante el paisaje sí.",
									{ do = "m_tren_fin" },
								],
							],
							[
								"Rómpelos. Que nadie tome ese tren",
								[
									{ do = "tren_roto" }, "*Los rompe en cuatro, con mucha pulcritud, y barre los trozos con el canto de la mano.",
									"Entonces siguen aquí. Bueno. Sentados, al menos. Y la próxima vez que silbe, sabrá usted a quién no llevar.", { do = "m_tren_fin" },
								],
							],
						] },
					],
				],
				[
					"m_tren",
					[
						{
							"if": "tren_sale", "then": ["Tres plazas libres. No sabe usted lo que descansa la vista."],
							"else": ["Siguen preguntando cuánto falta. Les digo que ya casi. No es mentira: siempre es ya casi."],
						},
						"Si va por el Andén Cero, no conteste al silbato.",
					],
				],
				[
					"!sabe_revisor",
					[
						"Billete.", ">No tengo.", "Pues siéntese hasta que lo tenga. Llevamos seis años de retraso, uno más no se nota.",
						"El 12:06 no puede llegar a ningún sitio mientras los relojes den las doce. Es una cuestión de reglamento. Hay tres billetes sin picar. Sin ellos no puedo ni llevarme a esta gente ni dejarla bajar.",
						"El primero está encima de este mismo vagón. Los otros los tiene el agua, o Dios. En ese orden.", { do = "sabe_revisor" },
					],
				],
				["", [{ do = _do_3 }]],
			],
		 },
		viajera = {
			name = "La viajera", look = { coat = "morado", skirt = 1, hat = "bombin", hair = "mono" },
			say = [
				["tren_sale", ["*El asiento está vacío y caliente. Hay un guante de encaje, y dentro del guante, una nota: «Gracias. Al final era un viaje corto»."]],
				[
					"!sabe_viajera",
					[
						"¿Falta mucho? Me espera mi hermana. En la estación. Con un sombrero igual que éste, por si no nos reconocemos.", ">¿En qué estación?",
						"La última. Dicen que la línea ya no pasa por allí. Que ahora termina en un sitio que no estaba en el mapa, y que hay luces en los andenes y nadie en las taquillas.",
						"Usted no va, ¿verdad? Se le nota. Todavía mira por la ventana como si el paisaje fuera a cambiar.", { do = "sabe_viajera" },
					],
				],
				["", ["Cuando silba, todos levantamos la cabeza. Es de mala educación y no podemos evitarlo."]],
			],
		 },
		paz = {
			name = "Paz Ruelas, maestra", look = { coat = "verde", skirt = 1, hair = "mono", glasses = 1 },
			say = [
				[
					"fin_alba",
					["Han crecido. Un dedo esta semana. Ha sido dejar el jarabe y dar el estirón. He tenido que coser todos los bajos y no he llorado hasta el tercero."],
				],
				[
					"m_escuela",
					[{
						"if": "alcalde_fuera", "then": ["Hemos votado. Treinta y un niños, a mano alzada. Ha salido que mañana no hay turno."],
						"else": ["El alcalde pasa por la escuela los jueves y se sienta al fondo. Le he puesto a copiar."],
					}],
				],
				[
					"escuela_hecho&!m_escuela",
					[
						{
							"if": "alcalde_fuera", "then": ["Se ha ido por el conducto, con la vara y sin sombrero. Los niños le han dicho adiós. Son niños."],
							"else": ["Ha firmado que los niños no trabajan. Le temblaba la letra. Es un cobarde, pero ahora es nuestro cobarde."],
						},
						"Tome. Lo guardaba para la fiesta de fin de curso. Ya no me hace falta esperar.", { do = "m_escuela_fin" },
					],
				],
				["#q_test>=3", ["Tres testimonios. Con eso basta. Dígaselo a él, en la puerta de la alcaldía. Si se lo digo yo, me sube el alquiler."]],
				[
					"!sabe_paz",
					[
						"Shh. Están en clase. Hoy tocan las provincias.", ">¿Cuántos años tienen?",
						"Los mismos que cuando empecé. Llevo seis cursos con el mismo curso. El pequeño ya sabe las provincias al revés.",
						"Los jueves les dan una cucharada de jarabe. Es violeta. Dicen que es para la tos. Un niño que no crece cabe siempre por la misma galería y gasta siempre los mismos zapatos. Alguien firmó el permiso. Sé quién fue. Lo sabemos todos. Pero nadie lo dice en voz alta, y yo no puedo acusar con un silencio.",
						{ ask = [
							[
								"Yo preguntaré",
								[
									{ do = "q_escuela" },
									"Al barbero, que lo oye todo. A Ludovico, en el economato, que lo apunta todo. Y si sube a Campo Candil, a Octavio Reuel, que por una vez lo vio todo.",
								],
							],
							[
								"No es asunto mío",
								[{ do = "q_escuela" }, "No. Es de treinta y un niños. Si cambia de idea: el barbero, Ludovico y, en Campo Candil, Octavio Reuel."],
							],
						] },
						{ do = "sabe_paz" },
					],
				],
				["", ["El barbero, Ludovico en el economato y Octavio Reuel en Campo Candil. Con que hablen los tres, ya no es un rumor: es un acta."]],
			],
		 },
		barbero = {
			name = "Benito, barbero", look = { coat = "claro", hat = "nada", apron = 1, beard = 1 },
			say = [
				[
					"q_escuela&!q_test1",
					[
						"¿Lo de los niños? Yo no sé nada. Incline la cabeza.", "*Te pone la navaja en el cuello, justo encima de la marca de la soga. Silba.",
						{ ask = [
							[
								"Usted lo afeita cada mañana",
								[
									"Cada mañana. Y cada mañana lo ensaya en el espejo: «fue por su bien, fue por su bien». Con la espuma puesta.",
									"Fue él. El alcalde Montero. Lo digo. Vaya, lo he dicho. No se ha hundido el techo.",
								],
							],
							[
								"Buen pulso",
								["El pulso es de no tener pulso. Mire, lo diré una vez y con la navaja en la mano, que me da valor: firmó Montero. El alcalde. Yo le prestaba la pluma."],
							],
						] },
						{ do = "q_test1" },
					],
				],
				["m_escuela", ["Hoy he cortado el pelo a los niños. Había pelo. ¡Les había crecido el pelo!"]],
				["", ["Aquí la barba no crece. Vienen igual. Se sientan, les paso la navaja por nada y se van más tranquilos. Es el mejor trabajo que he hecho."]],
			],
		 },
		alcalde = {
			name = "Alcalde Montero", look = { coat = "negro", hat = "copa", fat = 1, beard = 1, prop = "baston" }, at = { villa = "!alcalde_fuera" },
			say = [
				[
					"#q_test>=3&!escuela_hecho",
					[
						"Qué gusto recibir. Si es por la humedad, está previsto que no se arregle.", ">El barbero, el tendero y un médico dicen que firmó usted.",
						"*La sonrisa se le queda puesta, pero vacía, como un traje en una percha.",
						"Me dijeron que era por poco tiempo. Que era un jarabe, por el polvo de la mina. Y que si no firmaba, cerraban la escuela. Firmé treinta y un nombres. El último era el de mi hijo.",
						{ ask = [
							[
								"Lárguese de Villa Ventura",
								[
									{ do = "alcalde_fuera" }, "Sí. Sí, claro. ¿Por dónde se sale? Es curioso. Hice el plano yo mismo y no puse ninguna salida.", { do = "escuela_hecho" },
								],
							],
							[
								"Firme lo contrario",
								[
									{ do = "alcalde_firma" }, "*Escribe despacio, apretando mucho, como un niño. Pone los treinta y un nombres de memoria.",
									"Ya está. No arregla nada, ¿verdad?", ">No. Pero es lo contrario.", { do = "escuela_hecho" },
								],
							],
						] },
					],
				],
				["alcalde_firma", ["Voy a clase los jueves. Hoy he aprendido Soria."]],
				[
					"",
					[
						"¡Bienvenido! Villa Ventura: trescientas almas, ninguna queja. Bueno, trescientas y pico. Bueno, almas.",
						"Si busca la Caja, no está abierta al público. Tres sellos: Turbinas, Lago Negro y Dirección. ¿Por qué se lo digo? Nadie me pregunta nunca nada. Se me escapa.",
					],
				],
			],
		 },
		ludovico = {
			name = "Ludovico, tendero", look = { coat = "mostaza", hat = "bombin", apron = 1, glasses = 1, thin = 1 },
			say = [
				[
					"q_escuela&!q_test2",
					[
						"Chist. Aquí se apunta todo, hasta lo que se piensa cerca del mostrador.", "*Abre el cuaderno de fiados por una página marcada con un vale.",
						"Aquí. «Montero, alcalde. Treinta y un pares de zapatos de niño, talla única. Paga la Compañía.» ¿Quién compra zapatos para seis años en una sola talla, sin guardar ni un par más grande? Alguien que sabe que no van a crecer.",
						"Llévese la hoja. Diga que la arrancó una corriente de aire.", { do = "q_test2" }, { shop = "economato" },
					],
				],
				[
					"!sabe_ludovico",
					[
						"Buenas. Se paga en vales. ¿No tiene vales? Entonces en plata, que es más barato para usted y más peligroso para mí.", { do = "sabe_ludovico" },
						{ shop = "economato" },
					],
				],
				[
					"",
					[
						{
							"if": "m_escuela", "then": ["He quemado el cuaderno de fiados. Me debían todos. Ahora duermo de maravilla y no tengo un vale."],
							"else": ["Mire sin tocar, toque sin romper y rompa pagando."],
						},
						{ shop = "economato" },
					],
				],
			],
		 },
		angela = {
			name = "Sor Ángela", look = { coat = "azul", skirt = 1, hat = "toca", apron = 1, prop = "vela" },
			say = [
				["fin_alba", ["Se han ido casi todos. Dormidos. Les he cerrado los ojos y se han quedado cerrados. No sabe usted lo que es eso."]],
				[
					"#q_rem>=3&!m_cura",
					[
						"Agua que corre, veta sin quemar y una flor que sabe la hora. Lo ha traído todo.",
						"*Lo machaca en un mortero que ha usado para cosas peores. Sale un vaso. Uno.",
						"No alcanza para todos. Puedo dárselo a uno, y será su última noche. O diluirlo para los cuarenta, y dejará de dolerles, pero seguirán aquí.",
						{ ask = [
							[
								"Que uno pueda irse",
								[
									{ do = "cura_uno" }, "*La cama 3 no tiene nombre porque ya no lo recuerda. Bebe. Mira al techo como si fuera más alto.",
									"«Oh», dice. Y nada más. Sor Ángela le sujeta la mano hasta que deja de hacer falta.", { do = "m_cura_fin" },
								],
							],
							[
								"Que a nadie le duela",
								[
									{ do = "cura_todos" }, "*Cuarenta cucharadas. Tardáis lo que tardaría una tarde.",
									"*Poco a poco, cama a cama, el lazareto se queda en silencio. No es el silencio de los muertos. Es el de la gente que por fin está cómoda.",
									{ do = "m_cura_fin" },
								],
							],
						] },
					],
				],
				[
					"!sabe_angela",
					[
						"Pise flojo. No por ellos, que no duermen. Por mí, que lo echo de menos.",
						"Éste es el lazareto. Vinieron a morirse como todo el mundo, en una cama. Pero el agua del pozo lleva veta desde los hornos, y la veta no suelta. Ahí siguen, muriéndose. Con mucha paciencia.",
						">¿Se les puede ayudar?",
						"Hay una receta en los márgenes de un libro de horas. Agua de una presa que corra. Veta blanca, sin quemar; dicen que queda en un lago negro, bajo la mina. Y una flor del Huerto de los Relojes, aquí al lado.",
						{ do = "sabe_angela" },
					],
				],
				[
					"m_cura",
					[{
						"if": "cura_uno", "then": ["He hecho la cama 3 con sábanas limpias. Es la primera vez que hago una cama vacía."],
						"else": ["El soldado ha contado un chiste. Era malísimo. Se han reído los cuarenta."],
					}],
				],
				["", [{ do = _do_4 }]],
			],
		 },
		ciego = {
			name = "El ciego Matías", look = { coat = "marron", hat = "paja", beard = 1, prop = "baston" },
			say = [
				["fin_alba", ["No me diga nada. Lo he notado en la cara. Hace fresco. ¡Hace fresco!"]],
				[
					"f_hora&!ciego_hora",
					[
						"Ha sonado un tic. Uno. Llevo seis años con el oído puesto y ha sonado uno. ¿Ha sido usted?", ">He movido la aguja un minuto.",
						"Un minuto. Tenga, que era lo que iba a pagarle a quien me diera la hora.", { give = "almas:25" }, { do = "ciego_hora" },
					],
				],
				[
					"!sabe_ciego",
					[
						"¿De qué color está el cielo?",
						{ ask = [
							["De latón. Como siempre", ["Bien. Los demás me dicen «azul» para que no me ponga triste. Usted es de fiar."]],
							["Azul", ["Miente usted con mucha educación. Me cae bien, pero no le compraría un caballo."]],
						] },
						"Me quedé ciego atendiendo un horno. Me dijeron que no mirara la llama violeta. No me dijeron cuánto rato había que no mirarla.",
						"Oigo relojes hacia el este. Muchos. Todos callados a la vez, que hace un ruido espantoso.", { do = "sabe_ciego" },
					],
				],
				["", ["Los relojes callan todos igual, menos tres. Esos tres callan más fuerte."]],
			],
		 },
		soldado = {
			name = "El soldado de la cama 9", look = { coat = "azul", hat = "nada", thin = 1, beard = 1 },
			say = [
				["m_cura", ["Un cura, un minero y un relojero entran en un bar. Y siguen allí. ¿Lo coge? ¡Siguen allí!"]],
				[
					"",
					[
						"Me pegaron un tiro guardando la presa. El médico dijo que no pasaba de esa noche. Y aquí nadie sabe cuándo acaba esa noche.",
						"Los serenos de ahí fuera, los del farol. Si levantan la luz, van a dar la hora: córteles el gesto antes. Si la dan, los que estén a su lado se ponen como nuevos y a usted se le nubla el ojo bueno.",
						"Y los de chistera, los recaudadores, no se queden cerca. Si le quitan plata, corra detrás. Devuelven el doble. Es la única ventaja de la Compañía.",
					],
				],
			],
		 },
		gemelas = {
			name = "Las gemelas", look = { coat = "claro", child = 1, skirt = 1, hair = "trenza" },
			say = [
				[
					"!gemelas_ok",
					[
						"Somos dos. / Pero solo ves a una. / La otra está muy quieta detrás.",
						"Si aciertas te damos una cosa. ¿Qué es lo que cuanto más esperas, menos llega?",
						{ ask = [
							["La noche", ["¡Sí! / Hala, qué fácil. / Lo ha dicho sin pensar.", { give = "plata:60" }, { do = "gemelas_ok" }]],
							["La cena", ["No. / Pero casi. / Vuelve cuando sepas esperar."]], ["La muerte", ["Ésa ya ha venido. / Y se ha quedado. / No vale."]],
						] },
					],
				],
				[
					"",
					[{
						"if": "fin_alba", "then": ["Ahora sí que somos una. / No pasa nada. / Lo decidimos a suertes."],
						"else": ["Te hemos contado los pasos. / Son los mismos de ida que de vuelta. / Qué aburrido."],
					}],
				],
			],
		 },
		eusebio = {
			name = "Hermano Eusebio, relojero", look = { coat = "marron", hat = "capucha", glasses = 1, beard = 1, thin = 1 },
			say = [
				[
					"#q_relo>=3&!m_relojes",
					[
						"Tres. Los tres que perdí. El del molino, el de la escuela y el de arena.",
						"*Los pone en fila y les da cuerda con la uña. No andan. Los mira como un padre mira a sus hijos dormidos.",
						{ ask = [
							[
								"Devuélvaselos a sus dueños",
								[
									{ do = "relojes_dados" }, "Sí. Un reloj no es del que lo arregla. Les pondré una nota: «Parado, pero no roto». Que se la apliquen.",
									{ do = "m_relojes_fin" },
								],
							],
							[
								"Quédeselos. Usted sabe cuidarlos",
								[
									{ do = "relojes_celda" }, "Los tendré en hora para cuando haya hora. Y les hablaré. Se les oxida el muelle si nadie les habla.",
									{ do = "m_relojes_fin" },
								],
							],
						] },
					],
				],
				[
					"f_hora&!eusebio_hora",
					[
						"Las doce y uno. Lo he oído en todas las paredes.",
						"Yo juré a la Compañía que esa aguja no se movería. He roto mi juramento sin mover un dedo. Es la mejor manera.",
						"Vaya a la nave. La puerta ya sabe qué hora es.", { do = "eusebio_hora" },
					],
				],
				[
					"!sabe_eusebio",
					[
						"No me pregunte la hora. Es de mala educación y además no se la puedo dar: lo juré.", ">Quiero que dejen de ser las doce.",
						"*Mira la puerta. Mira el techo. Baja la voz.",
						"Tres relojes maestros mandan sobre todos los demás. La Compañía los paró a las doce para que el turno no acabara nunca. Uno está plantado, aquí mismo, en la rama más alta del huerto. Otro cuelga del Puente de los Penitentes. El tercero toma el sol en la Galería. Dé un paso con cada uno y la aguja de la Cúpula quedará suelta.",
						"El hermano mayor la guarda. Era buen compañero. Ahora es puntual, que es otra cosa.",
						"Y si encuentra relojes de bolsillo por ahí, tráigamelos. Perdí tres cuando nos mandaron pararlo todo. Uno se siente responsable.",
						{ do = "sabe_eusebio" },
					],
				],
				["", [{ do = _do_5 }]],
			],
		 },
	 }])
	# Entradas nuevas para gente que ya existía. Van delante: la primera condición cumplida manda
	MDataGente.NPC.octavio.say.push_front([
		"q_escuela&!q_test3",
		[
			"Paz. Todavía da clase. Claro que todavía da clase.",
			"Yo medía a los niños. Los jueves. La misma altura, el mismo peso. Redacté un informe diciendo que era un éxito.",
			"El alcalde Montero lo leyó en voz alta y lo firmó. Preguntó si les dolía. Le dije que no. No lo sabía. Ponga eso también: que no lo sabía y dije que no.",
			{ do = "q_test3" },
		],
	])
	JS.empalma(MDataGente.NPC.brigida.say, 1, 0, [[
		"k_ficha&!f_ficha",
		[
			"Una ficha de salida. Ciento catorce. Mi padre decía que existía y nos reíamos de él.",
			"Úsala en la Antesala, al fondo del Pozo Maestro. Y luego quédatela. Tú vas a salir.",
		],
	]])
	JS.empalma(MDataGente.NPC.barragan.say, 1, 0, [[
		"k_mina&f_presa&!f_boca",
		[
			"Se oye el agua. Hacía seis años que no se oía el agua. Me he sentado a escucharla como si fuera música.",
			"Ventura vendía el agua por cubos y la guardaba por lagos. La mina ya tiene ascensor. Baja y tráeme noticias. Las que sean.",
		],
	]])
	MDataGente.SHOPS.economato = {
		name = "Economato de Villa Ventura",
		items = [
			{ id = "eco_vida", name = "Herradura con recibo", txt = "+25 de salud máxima. Conserve el recibo.", cost = 320, give = "vida" },
			{ id = "eco_petaca", name = "Petaca reglamentaria", txt = "Un trago más entre descansos.", cost = 380, give = "petaca" },
			{ id = "eco_pieza", name = "Pieza de catálogo", txt = "Para montar una mejora en un arma.", cost = 240, give = "pieza" },
			{ id = "eco_almas", name = "Vale por 16 almas", txt = "+16 almas. Canjeable en el acto.", cost = 110, give = "almas:16", more = true },
		],
	 }
	MDataMisiones.MISSIONS.append_array([{
		id = "hijos", title = "Tres hierros", from = "Casilda Ortega", start = "sabe_casilda|#q_marca>=1", count = ["q_marca", 3],
		steps = [
			["Encuentra los hierros de marcar de los tres hermanos: la Bodega, el Matadero y la Quebrada.", "", "#q_marca>=3"],
			["Lleva los hierros a Casilda y decide con ella.", "rancho", "marcas_arma|marcas_enterradas"],
			["Quédate en la puerta del rancho hasta que lleguen.", "rancho", "amb_rancho|marcas_enterradas"], ["Habla con Casilda.", "rancho", "m_hijos_fin"],
		],
		reward = ["vida", "plata:150"],
	 }, {
		id = "jefecillos", title = "Empleo fijo", from = "Don Fermín", start = "q_jefecillos",
		steps = [
			["El Matarife, en el Matadero.", "matadero", "elite_matarife"], ["El Presero, en la Presa Ventura.", "presa", "elite_presero"],
			["El Cajero Mayor, en la Caja Fuerte de Villa Ventura.", "caja", "elite_cajero"],
			["El Hermano de las Horas, en la Cúpula.", "cupula", "elite_relojero"],
			["Vuelve con don Fermín, en la casa de los Ortega.", "rancho", "m_jefecillos_fin"],
		],
		reward = ["ojo", "plata:300", "almas:40"],
	 }, {
		id = "tren", title = "El 12:06", from = "El revisor", start = "sabe_revisor|#q_bill>=1", count = ["q_bill", 3],
		steps = [
			["Encuentra los tres billetes sin picar: sobre el tren, junto al Lago Negro y en el Puente de los Penitentes.", "", "#q_bill>=3"],
			["Llévaselos al revisor, en el convoy descarrilado.", "tren", "m_tren_fin"],
		],
		reward = ["petaca", "almas:45"],
	 }, {
		id = "escuela", title = "Talla única", from = "Paz Ruelas", start = "q_escuela", count = ["q_test", 3],
		steps = [
			["Reúne tres testimonios: el barbero, Ludovico y Octavio Reuel, en Campo Candil.", "", "#q_test>=3"],
			["Habla con el alcalde Montero.", "villa", "escuela_hecho"], ["Cuéntaselo a Paz.", "villa", "m_escuela_fin"],
		],
		reward = ["pieza", "almas:35"],
	 }, {
		id = "cura", title = "La cama 3", from = "Sor Ángela", start = "sabe_angela|#q_rem>=1", count = ["q_rem", 3],
		steps = [
			["Reúne agua de la Presa, veta blanca del Lago Negro y una flor del Huerto de los Relojes.", "", "#q_rem>=3"],
			["Llévaselo a sor Ángela, en el Lazareto.", "lazareto", "m_cura_fin"],
		],
		reward = ["vida", "almas:50"],
	 }, {
		id = "relojes", title = "Parados, pero no rotos", from = "Hermano Eusebio", start = "sabe_eusebio|#q_relo>=1", count = ["q_relo", 3],
		steps = [
			["Encuentra los tres relojes perdidos: el Molino, la escuela de Villa Ventura y la Galería del Sol.", "", "#q_relo>=3"],
			["Llévaselos a Eusebio, en el Huerto de los Relojes.", "huerto", "m_relojes_fin"],
		],
		reward = ["ojo", "pieza", "plata:180"],
	 }])


# --- Lugares y objetos ---
static func pickUp(...lines: Array):
	var _f_do = func():
		Campana.pon(Campana.said.get("id"))
		Sonido.play("moneda")
	return [{ do = _f_do }] + lines

static func _paso_9531():
	for _d in [
		["marca", [1, 2, 3], "Coger el hierro", "chapa"], ["relo", [1, 2, 5], "Coger el reloj", "chapa"], ["bill", [1, 4, 5], "Recoger el billete", "papel"],
		["rem", [1, 2, 3], "Recoger", "brillo"],
	]:
		var p = _d[0]
		var ns = _d[1]
		var label = _d[2]
		var art = _d[3]
		for i in ns:
			MDataHistoria.SPOTS[("q_" + p) + JS.s(i)] = { label = label, script = p + JS.s(i), art = art }

static func _do():
	Sonido.play("bell")
	Juego.shake(7)
	VFX.ringOut(Juego.player.x, Juego.player.y - 40, 380, MArtPalette.PAL.ember[4])

static func _do_2():
	var n = ["matarife", "presero", "cajero", "relojero"].filter(func(k = null): return Campana.has_("elite_" + k)).size()
	Dialogo.push("Van " + JS.s(n) + " de cuatro. Los apunto en el mismo papel que firmé. Por detrás." if n else "El Matarife, el Presero, el Cajero Mayor y el fraile relojero. Los nombres de verdad no los sé. Ellos tampoco.")

static func _f(_p = null):
	var i = JS.at(_p, 0)
	return not Campana.has_("q_bill" + i)

static func _do_3():
	var L = [["1", "uno en el techo de un vagón de este convoy"], ["4", "uno junto a un lago negro"], ["5", "uno en un puente muy alto, en tierra de monjes"]].filter(_f).map(func(q = null): return q[1])
	Dialogo.push(("Me faltan " + JS.une_txt(L, ", ")) + ". No corra. Bueno, corra.")

static func _f_2(_p = null):
	var i = JS.at(_p, 0)
	return not Campana.has_("q_rem" + i)

static func _do_4():
	var L = [
		["1", "el agua de la Presa Ventura, en el valle"], ["2", "la veta blanca del Lago Negro, bajo la mina"],
		["3", "la flor del Huerto de los Relojes, al este"],
	].filter(_f_2).map(func(q = null): return q[1])
	Dialogo.push(("Falta " + JS.une_txt(L, ", y ")) + ". No hay prisa. Ése es justo el problema.")

static func _f_3(_p = null):
	var i = JS.at(_p, 0)
	return not Campana.has_("q_relo" + i)

static func _do_5():
	var L = [["1", "el del Molino, en el valle"], ["2", "el de la escuela de Villa Ventura"], ["5", "el de arena, en la Galería del Sol"]].filter(_f_3).map(func(q = null): return q[1])
	Dialogo.push(("Me faltan " + JS.une_txt(L, ", ")) + ". No sé si están rotos. Yo tampoco sé si lo estoy." if L.size() else "Tic, dijo. Un tic entero. Voy a tardar años en olvidarlo, si es que ahora hay años.")

