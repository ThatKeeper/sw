class_name MDataActo2
extends RefCounted
## LA LEALTAD. Lo que añade el nuevo canon: los cinco del pacto, la Línea Muerta, la Dirección General, la Linde Roja y el Desagüe.
## Papeles, letreros, lugares, guiones, gente y tiendas. Solo añade entradas a tablas que ya existen.
# Procede de js/data/acto2.js



static func _arranca():
	JS.asigna(MDataConfines.LOCKS, [{ f_direccion = {
		open = "El sello encaja. La verja se aparta como un empleado",
		shut = ["*Una verja con un hueco redondo para un sello de lacre. Debajo, una placa: «Solo entran los papeles del propietario y quien los traiga»."],
	 } }])
	JS.asigna(MDataTextos.LEVERS, [{ t_aguja1 = "Una aguja cambia de vía. A lo lejos, otra se lo piensa", t_aguja2 = "Una aguja cambia de vía. Se oye rodar algo pesado" }])
	JS.asigna(MDataMejoras.ITEMS, [{
		a_revolver = {
			name = "Giro de Quiroga", alt = "revolver",
			txt = "{Truco} con el tambor cerrado: Sexto hace girar el revólver y suelta una bala que rebota de enemigo en enemigo y en las paredes.",
		 },
		a_recortada = {
			name = "Triple ráfaga", alt = "recortada",
			txt = "{Truco} con la escopeta cerrada: tres descargas seguidas, avanzando. Gasta los dos cartuchos y te deja un momento al descubierto.",
		 },
		a_carabina = {
			name = "Lluvia de palanca", alt = "carabina",
			txt = "Mantén {Truco} con cuatro balas o más: Sexto dispara al ritmo de la palanca y las balas caen en abanico sobre todo lo que tenga delante.",
		 },
		a_fusil = {
			name = "Estaca de barreno", alt = "fusil",
			txt = "{Truco} con el cerrojo cerrado: clava un barreno donde apuntes. Revienta al medio segundo, y revienta más si le disparas tú.",
		 },
		k_sello = {
			name = "Sello del propietario",
			txt = "Lacre y bronce, una V. Con él firma la Compañía cuando no quiere que se vea la mano. Abre la Dirección General, al final de la Línea Muerta.",
		 },
	 }])
	JS.asigna(MDataTextos.SIGNS, [{
		s_vereda = [
			"*«CORTADO POR ORDEN». Alguien ha tachado ORDEN y ha escrito encima: MIEDO.",
			"*Hacia el oeste, una vereda sube entre rocas. En lo alto hay unos garfios de colgar carretas y una verja que solo se levanta tirando con una soga.",
		],
		p_mueve = [
			"*{KeyA} y {KeyD} para andar, {Space} para saltar, {ShiftLeft} para esquivar.", "*Es la letra de Ruelas: «Y para salir, por la puerta, animales».",
			"*Debajo contesta Grillo: «El que salta en mitad del quiebro sale antes que la puerta».",
		],
		p_dispara = [
			"*Un blanco de paja con una cara pintada. Alguien le ha puesto manguitos de escribiente.",
			"*Apunta con el ratón y dispara con {Mouse0}. {KeyR} abre el tambor, {KeyE} tira los casquillos, {Mouse2} mete una bala cada vez, y {KeyR} lo cierra.",
			"*Si la bala entra cuando la aguja cruza la franja dorada, entra fina.",
		],
		p_salta = [
			"*Un mojón con una flecha hecha a navaja y una huella de coyote. La carreta espera arriba.",
			"*{KeyF} da un culatazo. Devuelve balas, si se da a tiempo. {KeyH} echa un trago: cura, pero te deja quieto mientras bebes.",
		],
		s_apeadero = ["*APEADERO DE SERVICIO. Línea sin pasajeros. Los bultos viajan sentados; las personas, facturadas."],
		s_cochera = [
			"*COCHERAS. Al oeste, el Taller. Arriba y al este, el Convoy. Abajo y al este, Correo Interno.",
			"*Alguien ha escrito debajo: «Dos agujas. Una en la Torre de Señales, otra en el Viaducto. Y un chaval que no quiere que nadie pase».",
		],
		s_foso = ["*«LOS CABALLOS NO SON MATERIAL RODANTE.» Está tachado. Debajo: «A efectos contables, sí»."],
		s_terminal = ["*ESTACIÓN TERMINAL. DIRECCIÓN GENERAL. Se ruega a los señores viajeros que no lo sean."],
		s_vestibulo = [
			"*Directorio. Planta alta: Personal. Planta media: Contabilidad y Sala de Espera. Sótano: Imprenta, Tinta y LIBROS MAYORES.",
			"*Junto a «Propietario» hay una chapa atornillada encima de otra chapa, atornillada encima de otra.",
		],
		s_bermejal = ["*LA LINDE ROJA. Aquí acaba la Compañía. Hay un poste, y al otro lado del poste el cielo tiene color."],
		s_posta = ["*POSTA DEL BERMEJO. Agua, pienso y noticias. Las noticias se pagan aparte."],
	 }])
	# --- Papeles ---
	JS.asigna(MDataTextos.DOCS, [{
		d_pacto = [
			"Tabla de la mesa", "polvo",
			"Tallado a navaja en el revés de una tabla: «O salíamos todos, o no salía ninguno». Seis marcas debajo. La sexta es más honda.",
			"Alguien ha intentado lijarlo después. Se cansó en la palabra «todos».",
		],
		d_ruelas = [
			"Cartuchera de Tobías Ruelas", "polvo",
			"Por dentro lleva cosida una nota para su hermana: «Paz: si te dicen que nos vendió Sexto, ríete. Si te enseñan el papel, no te rías».",
			"«A mí me lo enseñaron. Llevo seis años sin que me haga gracia nada.»",
		],
		d_grillo = [
			"Caballo de madera", "linea",
			"Cinco patas. Está empezado y sin terminar. En la tripa, a lápiz: «Para la niña de la carreta. Nadie me dice de quién es».",
			"Hay otros treinta en la cuadra, cada uno un poco mejor que el anterior.",
		],
		d_prieto = [
			"Libreta de Eladio Prieto", "linea",
			"28 de junio. Me dan un papel y me piden que mire una firma. Miro la firma. La erre está torcida donde él la tuerce. Digo lo que veo: «Es la suya».",
			"Digo también que no lleva fecha. «Ya la pondrán.» Nueve años cuadrando columnas y me callo por un hueco.",
			"Los otros cuatro me están mirando. No me miran a mí: miran lo que acabo de decir.",
		],
		d_contrato = [
			"Contrato 6-S", "entranas",
			"El abajo firmante, conocido por Sexto, declara el paradero de sus cinco compañeros a cambio de «custodia y manutención de una menor».",
			"Firmado en presencia del oficial, a tres de julio de 1871. La firma es tuya. Hasta la erre torcida.", "No hay ninguna mancha. Tú siempre manchabas.",
		],
		d_firma1 = [
			"Hoja de ensayo", "linea", "La misma firma, cuarenta veces, de arriba abajo. Las diez primeras se parecen. Las diez últimas son la tuya.",
			"En el margen, la cuenta de las horas. En otra tinta: «Suficiente. Que pase a Contabilidad».",
		],
		d_doce = [
			"Libro de pagos, julio de 1871", "direccion", "4 de julio. Cifuentes, oficial de segunda. Por imitar una firma, doce pesos.",
			"Encima y debajo: un quintal de clavos, once pesos. Reparación de un tejado, once pesos.", "Una firma costaba un peso más que un tejado.",
		],
		d_reloj = [
			"Libro mayor, folio 113", "direccion",
			"26 de junio. Entregado por un informador de paso: un reloj de niña. Reconocido el grabado. Sirve para dar con la vereda.",
			"No hay nombre de informador. Hay un precio, y es el de un reloj empeñado: dos pesos.",
			"Nadie os vendió. Alguien quiso comer aquella semana y llevó un reloj a una ventanilla.",
		],
		d_sujeto = [
			"Expediente del Sujeto 0", "entranas",
			"Voluntaria. Nombre: Teodora Reuel. Fallecida el 3 de marzo de 1868. Se incorporó el 4. Preguntó si su hijo había cenado.",
			"Se le ha dicho que sí. Se recomienda continuar. Firmado: O. Reuel.",
		],
		d_silencio = [
			"Penitencia del hermano archivero", "consagrada",
			"Por haber dicho en el refectorio que faltaba un libro: tres meses sin hablar. Por haberlo dicho dos veces: siempre.",
			"Aprovecho para escribirlo una tercera. Faltaba el de entierros. Lo compró un hombre que contaba las tejas.",
		],
		d_carbon = [
			"Vale de carbonera", "linea",
			"Carbón para el convoy de papeles, veinte sacos. Carbón para la calefacción de los empleados: ninguno, por no constar que tengan frío.",
			"Al dorso, un chiste malo sobre un muerto y una estufa. Es el único papel de la casa con una risa.",
		],
		d_orden = [
			"Orden de turno de noche", "desague", "Si suena el agua, no abandonen el puesto. Si el agua llega al puesto, considérenla parte del puesto.",
			"La firma es de Evaristo Ventura. La fecha es de ayer. A Ventura no lo ha visto nadie en una ventana desde hace años.",
		],
		d_viuda = [
			"Deuda 2-M", "direccion",
			"Rosaura Medina, viuda de guardia. Abonó veinte pesos por una plaza de carreta para su hija Alba, de seis años. Noche del 24 de junio.",
			"La carreta salió con una sola niña. No era Alba. Alba causó baja el 9 de julio, de fiebres.",
			"Los veinte pesos no se devuelven: constan como plaza ocupada.",
		],
		d_pike = [
			"Contrato de búsqueda", "linde",
			"Se encarga a los hermanos Pike la localización de una menor. Paga: el doble de lo que diga la Compañía. Firma: la Viuda.",
			"En la esquina, con otra letra: «Jonás, son dos encargos sobre la misma cría. ¿Cobramos los dos?». Y debajo: «Cumplimos los dos».",
		],
		d_lucia = [
			"Cuaderno de Lucía", "linde", "Está lleno. Cuentas de semillas, palabras en dos idiomas, el dibujo de un puente que se puede hacer con lo que hay.",
			"«Coyote dice que tenía un reloj. Yo no me acuerdo del reloj. Me acuerdo de que él miraba hacia atrás y yo también, y de que nadie dijo adiós porque era tarde.»",
			"«No estoy esperando a nadie. Estoy ocupada.»",
		],
		d_coyote = [
			"Cuenta de Madre Coyote", "linde", "Rayas en la pared de la cueva. No son días: son las veces que preguntaron por la niña. Sesenta y dos.",
			"Al lado de cada raya, lo que contestó. Sesenta y dos veces la misma palabra: «¿Quién?».",
		],
	 }])
	JS.asigna(MDataHistoria.SCRIPTS, [{
		carta1 = letter(1, "*Una carta doblada en ocho, metida entre dos tablas. La letra es tuya.", "*«Lucía: hoy hemos hecho una cosa. No sé si está bien. Ha salido bien, que es distinto.»"),
		carta2 = letter(2, "*«Lucía: aquí hay uno al que llaman Grillo que talla caballos con cinco patas. No le he dicho que tengo una hija. No se lo he dicho a ninguno. Un día me van a preguntar por qué.»"),
		carta3 = letter(3, "*«Lucía: la nómina sigue el mismo camino que el agua. Hacia abajo. Cuervo dice que lo dejemos. Lo dice todas las noches y todas las mañanas es el primero en ensillar.»"),
		carta4 = letter(4, "*«Lucía: hemos visto lo que hacen con los muertos. Luna se quitó el sombrero. Yo pensé en ti y no me lo quité. Luego me dio vergüenza.»"),
		carta5 = letter(5, "*«Lucía: si me pasa algo, di que no me conoces. Practícalo. No es mentir: es no pagar.»"),
		carta6 = letter(6, "*Lleva un sello: RETENIDA. ENTREGAR A OFICIAL CIFUENTES, PARA MUESTRA DE LETRA.", "*«Lucía: he empeñado tu reloj. Era lo único que valía seis balas. Cuando lo entiendas te vas a enfadar, y tendrás razón, y ojalá estés viva para tenerla.»", ">De aquí aprendió la erre."),
		carta7 = letter(7, "*Clavada en un cactus, con una espina.", "*«Lucía: no sé escribir lo que quiero escribir. Coyote dice que contigo vaya a los hechos. Hecho: te voy a buscar una casa con tejado azul.»"),
		carta8 = letter(8, "*Debajo de una lata, en la cabaña de los Pike. Está abierta. Alguien la ha leído muchas veces: los dobleces están limpios.", "*«Lucía: vuelvo por los demás. Si no llego, no me esperes. Si llego, tampoco: ven tú a la puerta y échame la bronca.»"),
		p_carreta = [
			{ who = "coyote" }, "*Una carreta sin farol. Una mujer con trenza sujeta la mula. Detrás, entre mantas, una niña que finge dormir.",
			"Llegas tarde. Está bien. Hoy tarde es buena hora.", ">¿Hasta dónde?", "Hasta donde no conozcan tu nombre. ¿Se lo has dicho a los otros?", ">No.",
			"Mal hecho. Ellos habrían venido a empujar.", "*La niña abre un ojo.", "*«¿Tienes mi reloj?»", ">Lo he prestado.", "*«Mentira.»",
			{ ask = [
				["Es verdad. Te compraré otro", ["*«No quiero otro.» Se da la vuelta. A los dos segundos te coge el dedo meñique y no lo suelta."]],
				["No decir nada", ["*Le subes la manta hasta la barbilla. Ella la baja un dedo. Es un acuerdo."]],
			] },
			"Hay sitio para uno más, Sexto. Lo digo una vez.", "*Miras hacia el escondite. Hay luz. Hay cinco hombres dentro que creen que has salido a mear.",
			">Vuelvo por ellos. Mañana os alcanzamos.", "Claro.", "*Lo dice como se le dice a un niño que mañana será fiesta.", { do = "pro_carreta" },
			{ cine = "carreta" },
		],
		e_pacto = [{
			"if": "prologo",
			"then": [
				"*La mesa. Ruelas dice que le falta una pata; Cuervo dice que le sobran codos.",
				"*En el tablero hay algo tallado a navaja: «O salíamos todos, o no salía ninguno». Es de anoche: aún tiene serrín.", ">«Salíamos.» Está mal escrito.",
				"*Prieto levanta la vista: «Lo he dejado así. Queda como si ya hubiera pasado. Tranquiliza».",
			],
			"else": [
				"*La mesa sigue en pie. Hay seis platos. En cinco hay polvo; en el sexto, un plomo aplastado.", "*«O salíamos todos, o no salía ninguno.»",
				"*Pasas el dedo por las letras. Es la misma frase. Pesa otra cosa.", { do = "e_pacto" },
			],
		}],
		e_mateo = [
			"*Al fondo del Tajo hay una pared picada con mucho cuidado, a la altura de un hombre sentado.",
			"*Alguien ha tallado un banco en la piedra viva. Caben dos. En el respaldo: MATEO, y al lado un hueco sin nombre.", ">Nazario Luna.",
			"*Lo escribes tú, con la punta de una bala. Te sale torcido. Se lee.", { do = "e_mateo" },
		],
		e_caballo = [
			"*Treinta caballos de madera en fila, del peor al mejor. El último tiene cuatro patas.",
			"*Es bonito. No se parece en nada a los otros, y te das cuenta de que prefieres los otros.",
			{ ask = [
				[
					"Llevarte el primero, el de cinco patas",
					["*Cabe en el bolsillo de dentro, al lado del reloj que no está.", { do = "caballo_cinco" }, { do = "e_caballo" }],
				],
				["Dejarlos todos juntos", ["*Los pones en corro, mirando hacia dentro. Grillo los habría puesto así.", { do = "e_caballo" }]],
			] },
		],
		e_fosa = [
			"*Aquí abajo enterraban a los que no salían en ningún libro. No hay cruces. Hay números de plantilla.",
			"*Una losa más nueva que las demás, sin estrenar. «6-S. Reservada.»", ">Llegáis tarde.",
			"*Luján te enterró arriba, en seco, y no se lo dijo a nadie. Empiezas a entender por qué.", { do = "e_fosa" },
		],
		e_mirador = [
			"*Una piedra sola, plana, con dos hoyos gastados del tamaño de dos personas sentadas. Uno es más pequeño.",
			"*Desde aquí se ve todo el valle: una tapadera de humo color latón. Al otro lado, el cielo es rojo, y luego azul. Azul.",
			"*Alguien ha venido muchas tardes a mirar el humo.", { do = "e_mirador" },
		],
		e_deuda = [
			"*Detrás del fuerte hay dos tumbas bien cuidadas. JULIÁN MEDINA. ALBA MEDINA, SEIS AÑOS.",
			"*Entre las dos, un tercer hueco medido a lo largo de una mujer.",
			{
				"if": "%d_viuda",
				"then": [">Tú pagaste el sitio.", "*Es verdad. Y es verdad que no lo sabías. Las dos cosas caben en la misma tumba, y no la llenan."],
				"else": ["*Rosaura decía que se le debía algo. En algún despacho debe de haber un papel que diga cuánto."],
			},
			{ ask = [
				["Enterrarla con ellos", ["*Tardas lo que se tarda. La tierra roja se quita mal de las manos.", { do = "viuda_enterrada" }, { do = "e_deuda" }]],
				[
					"Dejar veinte pesos sobre la losa", [{ do = _do }, "*Veinte pesos. No arregla nada. Es lo que costaba.", { do = "viuda_pagada" }, { do = "e_deuda" }],
				],
			] },
		],
		e_huerto = [
			"*Un huerto en filas muy rectas. Tomates, judías, algo que no conoces y que está etiquetado: «PRUEBA 4. NO TOCAR».",
			"*La tierra está regada de esta mañana.", { do = "e_huerto" },
		],
		e_mesa = [
			"*Una mesa con un solo plato, fregado. Una silla apartada, de las que se dejan así cuando uno se va deprisa y piensa volver o cuando uno se va del todo.",
			"*Debajo del plato, una nota: «Coyote: me voy yo. No me ha asustado nadie. He visto el humo desde la piedra y quiero ver el mar. Riega la prueba 4».",
			"*Tiene fecha de hace nueve días.", ">Catorce años.",
			"*Llegas nueve días tarde a tu hija y seis años tarde a todo lo demás. Es, con diferencia, lo más cerca que has estado.", { do = "e_mesa" },
		],
		e_pared = [
			"*Rayas de lápiz en el marco de la puerta, con fechas. 1871. 1872. 1873. La última te llega a la barbilla.",
			"*Te pones al lado. Es una tontería y la haces.",
			{
				"if": "caballo_cinco",
				"then": [
					"*En el alféizar hay un caballo de madera con cinco patas, muy gastado. Dejas el otro junto a él.",
					"*Ahora son dos. Se tienen de pie el uno al otro.",
				],
			},
			{ do = "e_pared" },
		],
		e_oficina = [
			"*La oficina del oficial de segunda. Un perchero, una taza, un cojín para la espalda. Manguitos limpios, doblados.",
			"*En la pared, enmarcado, su único mérito: «Por su buena mano». Lo firma Evaristo Ventura. Es la misma letra que la de la firma de al lado, y la de al lado.",
			">Se lo firmó él mismo.", { do = "e_oficina" },
		],
		e_carta = [
			"*Bajo un cristal, bien conservada, una carta. Es la muestra de la que lo aprendió todo. Tiene marcas de compás encima de la erre.",
			"*Es tuya. La dejaste sobre la mesa del escondite la noche del 24 de junio, para los cinco. No llegó a leerla ninguno.",
			"*«He sacado a mi hija. Os lo tenía que haber dicho y no me atreví. Vuelvo a las cuatro. O salíamos todos, o no salía ninguno: si no he vuelto, es que me han cogido volviendo.»",
			"*«Perdonad el reloj. Era suyo.»", ">Estaba escrito.", "*Lo tuvieron desde el primer día. No la perdieron. La usaron.", { do = "e_carta" },
		],
		f_libros = [
			{ who = "sign" }, "*Los Libros Mayores. Veintiocho tomos. Alguien los ha escrito enteros con la misma mano y con cuarenta letras distintas.",
			"*Dos apuntes, en dos tomos separados por seis años de polvo.", "*«4 de julio. Por imitar una firma, doce pesos.»",
			"*«26 de junio. Un reloj de niña.»", ">No nos vendió nadie.",
			"*Nadie. Ni Cuervo, ni Ruelas, ni Luna, ni Prieto, ni Grillo. Ni tú. Seis años enteros de odio por doce pesos y un hueco sin fecha.",
			"*Y luego está lo otro. El reloj lo empeñaste tú. Sin decirlo. Eso también está apuntado.",
			"*Al margen del segundo apunte, una dirección: «La menor cruzó la Linde Roja. Interesados: la Viuda Medina, hermanos Pike».", { do = "f_libros" },
			{ cine = "libros" },
		],
		f_vado = [
			"*El vado del Bermejo. Agua clara, por la rodilla. Al otro lado, huellas de una bota del treinta y seis. No son de hoy.",
			"*Das un paso. El agua te sube por la pierna y la pierna deja de estar.",
			"*No duele. Es peor: es como olvidarla. La veta que te tiene en pie no cruza agua limpia.", ">Un poco más.",
			"*Otro paso. Caes de rodillas. En el reflejo no hay nadie de rodillas.", "@coyote|Por ahí no. No mientras aquella mina siga abierta tirando de ti.",
			">Está ahí mismo.", "@coyote|Está a nueve días. Y no te está esperando. Eso es bueno, Sexto. Lo hicimos bien.",
			"@coyote|Hay una compuerta en el fondo de la presa. Si la abres, lo que te sujeta se acaba. Quizá te dé para cruzar. Quizá no. Lo que no te voy a decir es qué hacer.",
			{ do = "f_vado" }, { cine = "vado" },
		],
		farol = [
			{ do = _do_2 },
			{
				"if": "#q_farol>=4",
				"then": ["*El último farol. Los cuatro dan la misma luz: verde, de vía libre. En algún sitio, un maquinista se está poniendo la gorra."],
				"else": ["*Un farol de señales apagado. Al levantarlo se enciende solo, en verde. Pesa como si llevara a alguien dentro."],
			},
		],
		firma1 = MDataConfines.pickUp("*Un cartón con una firma ajena, perfecta: «Juez Anselmo Rivas». Debajo, a lápiz: «Prueba. No me la han pagado»."),
		firma2 = MDataConfines.pickUp("*Otro cartón. «Prior de Santa Vela.» El trazo tiembla donde temblaba el prior. Hasta el miedo sabe copiar."),
		firma3 = MDataConfines.pickUp("*El tercero: «O. Reuel, director de la Estación Siete». Y grapada, una llave de laboratorio con una etiqueta: SALA CERO.", "*«Autorizo el cierre definitivo.» Reuel nunca lo firmó. Lo firmó Cifuentes, y nadie volvió a entrar. Tampoco a sacar a nadie.", { do = "sala_cero" }),
		moneda = [
			"*Una moneda en el suelo del túnel. No es de la Compañía. Tiene una V por un lado y una marca de bala por el otro.",
			"*Dentro del cofre de al lado hay una nota: «Tírala al aire. Dispárale. No preguntes».", ">¿A la moneda?", "*«A LA MONEDA.»",
			{ do = func(): return Coin.start() },
		],
		ruelas_intro = [
			{ who = "ruelas" }, "*Un hombre flaco sentado encima de un barril de pólvora, balanceando las piernas. Se está riendo de algo que no has dicho.",
			"¡El de la firma bonita! Pasa, pasa. No enciendas nada. O enciéndelo.", ">Tobías.",
			"¡Se acuerda del nombre! Cuervo decía que ni eso. Oye, un chiste: van seis a la horca y uno ha cobrado. ¿Lo pillas? Yo tardé.",
			{ ask = [
				["No os vendí", ["No, si el papel también lo decía muy serio."]],
				["Paz pregunta por ti", ["*Deja de balancear las piernas.", "Eso no vale. Eso es trampa."]],
			] },
			"Yo no me enfado, Sexto. Yo vuelo cosas. Es más sano.",
		],
		ruelas_fin = [
			{ who = "ruelas" }, "*Ruelas mira la mecha corta que tiene en la mano, apagada, y se ríe de verdad por primera vez.",
			"Se ha mojado. Seis años cuidando la pólvora y se moja hoy.",
			"Oye. Una cosa. La noche aquella saliste. Yo te oí. Pensé: va a mear. Y luego pensé: pues tarda.", ">Fui a sacar a mi hija.", "*Tarda un momento.",
			"¿Tienes una hija?", ">Sí.", "Qué cabrón. Le habría hecho petardos.",
			"*Se queda con la sonrisa puesta. No te cree del todo. Se le nota que le gustaría.",
		],
		luna_intro = [
			{ who = "luna" }, "*Un hombre grande pica una pared donde ya no hay nada que picar. No para cuando entras.", "Cuidado con la cabeza. Ahí baja.",
			">Nazario.", "Sexto. Pensé que vendrías con ellos. Con los que mandan.", ">No mando nada.",
			"Ya. Yo tampoco. A mí me dijeron que si paraba yo, bajaba Mateo a cubrirme el hueco. Así que no paro.", ">Mateo está muerto, Nazario.",
			"Sí. Trabaja aquí al lado.", "*Se escupe en las manos.",
			"No tengo nada contra ti. Te lo digo para que lo sepas. Pero detrás está la compuerta, y no pasa nadie.",
		],
		luna_fin = [
			{ who = "luna" }, "*Luna apoya el pico en la pared. Con cuidado, para que no se caiga.", "¿Ya?", ">Ya.", "Es que no ha sonado.",
			"*Buscas algo que decir. No eres bueno en esto. Nunca lo has sido.", ">Lo oí yo. Desde arriba. Sonó.", "Ah.",
			"*Se sienta. Tiene las manos abiertas encima de las rodillas y las mira como si se las acabaran de devolver.",
			"El papel, Sexto... Yo no sé leer. Dije que sí con la cabeza porque los otros se estaban poniendo tristes.",
		],
		prieto_intro = [
			{ who = "prieto" }, "*Cinco mesas y un solo escribiente. Tiene las manos negras hasta el codo y firma, pasa, firma, pasa.",
			"Un momento. Si levanto la pluma tengo que justificar el borrón.", ">Eladio.",
			"Reconocí tu letra. Quiero que sepas que lo hice bien. Miré la presión, el arranque, la erre. Me lo pidieron como profesional.",
			{ ask = [
				["¿Y qué viste?", ["Que era tuya. No dije que fueras culpable. Dije que era tuya. Vi cómo se les ponía la cara y no supe añadir nada."]],
				["Era falsa", ["No. No, no, no. Entonces los maté yo con una frase."]],
			] },
			"Siéntate. Firma esto. Lo comparo otra vez. Seis años llevo pidiéndola: una muestra reciente.",
			"*La tinta se levanta del tintero como un perro al que han llamado.",
		],
		prieto_fin = [
			{ who = "prieto" }, "*Se quita los manguitos. Debajo, los brazos están blancos, casi nuevos.",
			"Cuando me lo enseñaron no llevaba fecha. Lo dije. «Ya la pondrán.» Un escribiente no discute un hueco.", ">¿Qué fecha pusieron?",
			"Está ahí. Yo ya no miro papeles.", "*Se le caen las gafas y no las busca.", "No les pedí perdón. Estábamos en la escalera y pensé: luego.",
			"*En el bolsillo lleva una ficha de latón. La 114. Se la guardó para quien viniera a por ella, porque alguien tendría que venir.",
		],
		grillo_intro = [
			{ who = "grillo" }, "*La cuadra huele a paja limpia. Hay ocho caballos muertos, cepillados, con mantas. Un chaval le habla al oído al último.",
			"Chist. Se ha dormido. No duermen, pero le da por hacerlo.", ">Grillo.", "Ismael. Grillo me llamabais vosotros.",
			"*Se da la vuelta. Diecisiete años. Seis años con diecisiete años.",
			"Yo no me lo creí. Lo del papel. Hasta la trampilla no me lo creí. Pensaba: ahora viene y lo explica. Miré a la puerta todo el rato.",
			">Venía. Me tenían en la fila de al lado.", "¿Y por qué no lo dijiste?", "*No tienes respuesta. Buscas, y no hay.",
			"Le hice un caballo a tu hija y nadie me dijo que era tu hija.",
		],
		grillo_fin = [
			{ who = "grillo" }, "*Grillo está sentado en la paja con la cabeza de un caballo en el regazo.", "¿Le gustó?", ">¿El qué?", "El caballo.",
			">Se lo llevó. Durmió con él.", "Tenía cinco patas.", ">Dijo que así corría más.",
			"*Es mentira. O no. No te acuerdas. Es la primera mentira de tu vida que te sale bien.",
			"*Grillo sonríe mirando a la puerta. Luego ya solo mira a la puerta.",
		],
		jonas_intro = [
			{ who = "jonas" }, "*Un hombre muy ancho limpia una escopeta sentado junto a una horca vacía. Se levanta con educación.",
			"Jonás Pike. No es personal. Nunca he dejado un encargo a medias y no voy a empezar con usted.",
			{"if": "cain_libre", "then": ["Mi hermano se ha ido. Dejó el sombrero. Eso se lo cobro a usted."]}, ">¿A quién busca?",
			"A una niña. La paga la Viuda. Usted estorba, así que lo hago gratis.",
		],
		jonas_fin = [
			{ who = "jonas" }, "A medias.", "*Se mira las manos, sinceramente perplejo.", "Lo he dejado a medias.", ">Pasa.", "A mí no.",
			"*Se tumba solo, se coloca el sombrero y se muere con mucho orden.",
		],
		maquinista_intro = [
			{ who = "maquinista" }, "*Cuatro faroles verdes. En la vía del dormitorio, donde no hay vía, un hombre de hierro y hollín se cala la gorra.",
			"Vía libre. Por fin. Seis años con la caldera encendida y los papeles en regla.", ">¿Adónde va el tren?", "A la hora.",
			{"if": "tren_sale", "then": ["Llevo tres pasajeros suyos. Preguntan mucho."]}, "Apártese del borde. No es una amenaza: es el reglamento.",
		],
		maquinista_fin = [
			{ who = "maquinista" }, "*La caldera baja de tono, como un animal grande que se echa.", "Llegamos. ¿Lo oye? Eso es una estación.",
			"*No se oye nada. Se quita la gorra y te la enseña por dentro: hay un horario. Todas las casillas dicen «hoy».",
		],
		sujeto_intro = [
			{ who = "sujeto" },
			"*Al fondo de la sala hay una cama hecha. Muy bien hecha. La mujer que la hizo está de pie al lado, con nueve años de veta encima.",
			"¿Ha cenado mi hijo?", ">¿Quién es su hijo?", "Es médico. Come mal cuando trabaja. Me puse yo la primera para que viera que no dolía.",
			"*Le crece algo por la espalda que no es suyo y ella lo aparta como quien se aparta el pelo.", "No se acerque mucho. Tengo días.",
		],
		sujeto_fin = [{ who = "sujeto" }, "Dígale que no me dolió.", ">¿Le dolió?", "*Se arregla el delantal.", "Dígale que no me dolió."],
		rosaura_intro = [
			{ who = "rosaura" }, "*Una mujer de luto a caballo entre dos muros caídos. Lleva un vestido de niña atado a la silla, como una bandera.",
			"Había una plaza en aquella carreta. La pagué yo. Veinte pesos, contados.", ">No lo sabía.",
			"Ya. Nadie sabe nada nunca. Mi hija tenía seis años y la tuya ocho, y había un sitio.",
			{ ask = [
				["Lo siento", ["Eso no se come. Eso no baja la fiebre."]],
				["La plaza la vendió la Compañía", ["Y la ocupó la tuya. ¿O no?", "*O sí. Eso es lo malo."]],
				["¿Qué quieres de Lucía?", ["Mirarla. Quiero mirarla y ver si merecía la pena. Luego ya veré qué hago con las manos."]],
			] },
			"Baja la mirada, Sexto. Aquí no eres el único al que enterraron a medias.",
		],
		rosaura_fin = [
			{ who = "rosaura" }, "*Rosaura está sentada contra el muro. El caballo le huele el pelo.", "¿Cómo es?", ">No lo sé. No la he visto.",
			"*Se echa a reír, y es una risa limpia, de antes.", "Seis años... Seis años los dos, y no la hemos visto ninguno.",
			"Se fue sola. Encontré la casa vacía hace una semana. No se lo dije a los Pike. No sé por qué no se lo dije.",
			"*Te pone en la mano el vestido, doblado. No explica para qué. Tú tampoco preguntas.",
		],
		falsario_intro = [
			{ who = "falsario" },
			"*Un hombre pequeño, con manguitos, sentado a una mesa delante de la rueda más grande que has visto. Levanta un dedo: que esperes.",
			"*Termina la línea. Seca la pluma. Levanta la vista.", "Dígame.", ">Cifuentes.", "Oficial de segunda. ¿Trae cita?", ">Imitaste mi firma.",
			"*Piensa. Lo piensa de verdad, con amabilidad.", "Es posible. ¿De qué año?",
			{ ask = [
				["28 de junio de 1871. Seis hombres", ["Seis... Ah, sería una partida pequeña. No caigo. ¿Quiere que lo mire?"]],
				["Doce pesos", ["Eso sí. Doce pesos. Me compré este cojín."]],
			] },
			"Don Evaristo lleva años sin firmar. Alguien tiene que hacerlo. Al principio pedía permiso; luego me lo firmaba.",
			{"if": "jefe_ventura", "then": ["Me han dicho que ha causado baja. No se nota, ¿verdad? Yo tampoco lo he notado."]},
			"Usted tiene una erre muy bonita. ¿Se lo habían dicho? Haga el favor de apartarse de la rueda: no consta que esté autorizado.",
		],
		falsario_fin = [
			{ who = "falsario" }, "*Cifuentes está en el suelo buscando la pluma. La tiene en la mano.",
			"Si es por lo suyo, se puede rectificar. Hago otro papel. Pongo que no. ¿Quiere que ponga que no?", ">¿Y ellos?", "¿Quiénes?",
			"*Lo dice sin maldad. Es la pregunta más limpia que te han hecho en seis años.",
			">Abel Cuervo. Tobías Ruelas. Nazario Luna. Eladio Prieto. Ismael Vera.", "Espere, espere, que lo apunto. ¿Vera con uve?",
			"*Moja la pluma en su propia tinta y se queda así, con la mano levantada, esperando a que se lo confirmes.", "*Con uve.",
		],
		traidor_intro = [
			{ who = "traidor" }, "*En la mesa del escondite hay un hombre sentado de espaldas. Lleva tu sombrero. Está limpio.",
			"Has tardado. He firmado por ti mientras tanto.", ">No eres nadie.",
			"Soy el que conocen. Pregunta en el pueblo: ¿quién vendió a los cinco? Te describen a mí. Yo tengo contrato, fecha y testigo. ¿Tú qué tienes?",
			{ ask = [["Una hija que no me espera", ["Eso lo tengo yo también. Consta."]], ["Cinco nombres", ["*Por primera vez no contesta enseguida."]]] },
			"No soy un muerto, Sexto. Soy lo que queda cuando seis años de gente repiten lo mismo.",
		],
		traidor_fin = [
			{ who = "traidor" }, "*El otro Sexto se mira la mano. La tinta le corre por los dedos. Debajo no hay dedos.", "Mancha. Mira... Mancha.",
			">Yo siempre manchaba.", "*Queda un sombrero encima de la mesa. Lo pones en el sexto plato, boca arriba.",
			"*Nadie lo va a saber. Lo sabes tú, y eran cinco los que faltaban por saberlo.", { do = "verdad_dicha" },
		],
	 }])
	JS.asigna(MDataHistoria.SPOTS, [{
		p_carreta = S2("Hablar con Coyote", "p_carreta", "alma"), e_pacto = S2("Mirar la mesa", "e_pacto", "papel"),
		e_mateo = S2("Mirar la pared", "e_mateo"), e_caballo = S2("Mirar los caballos", "e_caballo"), e_fosa = S2("Leer la losa", "e_fosa"),
		e_mirador = S2("Sentarse", "e_mirador"), e_deuda = S2("Mirar las tumbas", "e_deuda"), e_huerto = S2("Mirar el huerto", "e_huerto"),
		e_mesa = S2("Mirar la mesa", "e_mesa", "papel"), e_pared = S2("Mirar las rayas", "e_pared"), e_oficina = S2("Mirar el despacho", "e_oficina"),
		e_carta = S2("Leer la carta", "e_carta", "papel"), q_moneda = S2("Coger la moneda", "moneda", "chapa"),
		f_libros = S2("Abrir los Libros Mayores", "f_libros", "libros"), f_vado = S2("Cruzar el vado", "f_vado"),
	 }])
	_paso_29819()
	_paso_29914()
	_paso_30009()
	# --- Gente ---
	JS.asigna(MDataGente.NPC, [{
		p_cuervo = {
			name = "Abel Cuervo", look = { coat = "negro", hat = "vaquero", gun = 1, beard = 1 },
			say = [
				["pro_carreta", ["¿Has oído eso? Hay luces en la vereda. Muchas.", "¡Arriba todos! ¡Han dado con la vereda!"]],
				[
					"!pro_cuervo",
					[
						"Estás pálido.", ">Es la vela.",
						"Mañana cruzamos. Los seis, por el paso del norte. He contado los caballos tres veces y siguen siendo seis. Da gusto cuando algo cuadra.",
						">Abel. Si uno se retrasara...", "Se le espera.", ">¿Y si no viene?", "*Cuervo te mira como si hubieras hablado en otro idioma.",
						"Se le espera, Sexto. Es fácil. Es lo único fácil que hay.", { do = "pro_cuervo" },
					],
				],
				["", ["Ve a dar una vuelta, si no puedes dormir. Pero vuelve."]],
			],
		 },
		p_ruelas = {
			name = "Tobías Ruelas", look = { coat = "naranja", hat = "nada", thin = 1, prop = "mecha" },
			say = [
				[
					"!pro_ruelas",
					[
						"¿Sabes qué voy a hacer yo con mi parte? Nada. Mi parte se la llevó una viuda de Las Vetas que tenía cinco críos y un perro. Me dio un beso. El perro.",
						">Hay que dormir.", "Dormir es para los que tienen casa. Mi hermana Paz tiene casa. Bueno, la tiene la Compañía con mi hermana dentro.",
						{ do = "pro_ruelas" },
					],
				],
				["", ["Si oyes un ruido fuerte, soy yo. Si no lo oyes, también."]],
			],
		 },
		p_luna = {
			name = "Nazario Luna", look = { coat = "gris", hat = "minero", fat = 1, beard = 1 },
			say = [
				[
					"!pro_luna",
					[
						"He hecho sopa. No está buena. Hay mucha.", ">Gracias, Nazario.",
						"Mi hermano entra el lunes de turno. Tengo que estar de vuelta para cubrirle si le duele la espalda. Le duele siempre la espalda.",
						"*Te sirve sin preguntar. Se sirve él el último y se queda con menos.", { do = "pro_luna" },
					],
				],
				["", ["Come algo, hombre."]],
			],
		 },
		p_prieto = {
			name = "Eladio Prieto", look = { coat = "azul", hat = "nada", glasses = 1, thin = 1, beard = 1 },
			say = [
				[
					"!pro_prieto",
					[
						"Cuatro mil cien pesos, repartidos entre ciento trece. Treinta y seis pesos con veintiocho por cabeza. He redondeado a favor de ellos.",
						">¿No sobra nada?", "Me sobra una hoja. No sé qué hacer con una hoja en blanco, nunca me había pasado.",
						"Fírmame aquí, anda. Que quede algo de los seis. Con la erre esa tuya que parece que se cae.", "*Firmas. Manchas. Siempre manchas.",
						{ do = "pro_prieto" },
					],
				],
				["", ["Sexto. Gracias por no preguntar por qué tardé nueve años en hacer una cuenta decente."]],
			],
		 },
		p_grillo = {
			name = "Grillo", look = { coat = "verde", hat = "paja", hair = "corto", thin = 1 },
			say = [
				["pro_carreta", ["¡Sexto! ¡Vienen por la vereda! ¡Corre, avisa a Cuervo! ¡Yo me quedo con los caballos!"]],
				[
					"!pro_grillo",
					[
						"¿Te toca guardia? ¡Mira! He hecho un caballo.", "*Tiene cinco patas.", ">Le sobra una.",
						"Es la de repuesto. Vino una mujer con trenza preguntando por ti, con una carreta. Había una niña. Le he dado uno a ella. ¿Quién es?",
						"*Podrías decírselo. Tiene diecisiete años y una cara en la que se ve todo.", ">Nadie. Gente de paso.", "Ah. Pues le ha gustado mucho a nadie.",
						"Practica un poco con el de paja, si quieres. No se queja.", { do = "pro_grillo" },
					],
				],
				["", ["La carreta está arriba, en la vereda. Han dicho que no hacían falta luces."]],
			],
		 },
		lujan = {
			name = "Padre Luján", look = { coat = "negro", hat = "nada", beard = 1, prop = "baston", skirt = 1 },
			at = { seis = "jefe_custodio|f_registro", nave = "jefe_custodio&!f_libros", ermita = "f_libros" },
			say = [
				[
					"f_final&lujan_verdad",
					[{
						"if": "fin_alba", "then": ["Seis campanadas he dado esta mañana. Por los seis. Por fin salían las cuentas."],
						"else": ["Toco una vez al día, por usted. No sé en qué columna ponerlo."],
					}],
				],
				[
					"f_vado&lujan_verdad",
					["Volvió. Ya. Es lo que hace usted siempre, volver. No es un reproche. Ojalá fuera un pecado y supiera qué penitencia ponerle."],
				],
				[
					"f_libros",
					[
						"Entonces ya lo ha leído todo. Puedo hablar.",
						"Los trajeron de noche, en un carro de cal. Cinco venían cogidos de la mano. Nadie los puso así. A usted lo traían aparte, por contrato.",
						"Los enterré como venían. Y a usted en alto, en seco, donde no llega el agua ni la veta. Pensé: a éste que no lo hagan trabajar.",
						">¿Por qué no me lo dijo?", "Porque me lo pidió una mujer. Si usted sabía lo de la niña, la buscaría. Y si la buscaba usted, la encontrarían ellos.",
						"*Mira la campana de mano.", "La hemos tenido viva a base de callarnos. No es la clase de milagro que uno cuenta.", { do = "lujan_verdad" },
					],
				],
				[
					"f_registro",
					[
						"La Dirección está al final de la vía que nadie usa. Baje al Andén Cero. La verja no tiene cerradura por este lado porque a nadie se le ocurrió que alguien quisiera entrar.",
						{"if": "!k_sello", "then": ["Pedirán un sello. El del propietario. Está donde esté el propietario: debajo de Villa Ventura, en sus Bóvedas."]},
					],
				],
				["", ["Una campanada por cada entierro mal contado. Llevo unas cuantas.", "Ábralo usted. Yo lo escribí; no me toca leerlo."]],
			],
		 },
		coyote = {
			name = "Madre Coyote", look = { coat = "marron", skirt = 1, hair = "trenza", prop = "baston" },
			say = [
				[
					"f_final",
					[{"if": "fin_alba", "then": ["Mira hacia allá. ¿Ves algo que antes no estaba? El valle."], "else": ["Sigue el humo. Bueno. Yo sigo aquí también."]}],
				],
				["jefe_rosaura", ["La casa está al este del fuerte. El tejado es azul. Eso te lo prometiste tú solo, en una carta; yo solo puse la pintura."]],
				[
					"!sabe_coyote",
					[
						"Tardaste.", ">Seis años.", "Nueve días. Lo otro no cuenta, estabas enterrado.",
						"*No te abraza. Te quita una brizna de paja del hombro y se la guarda.", ">¿Dónde está?", "No.", ">Coyote.",
						"He dicho «¿quién?» sesenta y dos veces. No voy a estropearlo por ti a la sesenta y tres.",
						"Pero te digo una cosa: la Viuda está en el Fuerte Medina y los Pike cobran de ella. Si tú has llegado hasta aquí, ellos también saben. Quítalos de en medio y hablamos.",
						{ do = "sabe_coyote" },
					],
				],
				["", ["La Viuda dice la verdad, por cierto. Había una plaza pagada. Yo no lo supe hasta después. Lo que hizo con esa verdad ya es cosa suya."]],
			],
		 },
		coyote2 = {
			name = "Madre Coyote", look = { coat = "marron", skirt = 1, hair = "trenza", prop = "baston" },
			say = [
				[
					"f_vado",
					["El agua del valle baja toda por el Aliviadero, bajo el lago de la Presa. Por ahí se llega a la Compuerta.", "Vete ya. Yo riego la prueba 4."],
				],
				[
					"e_mesa",
					[
						"Se fue ella. Yo dormía. Dormía, Sexto: seis años con un ojo abierto y la noche que se va, duermo.", ">¿Estaba enfadada?",
						"Estaba lista. No es lo mismo. Ve al vado, si quieres. Hay huellas.",
					],
				],
				["!sabe_coyote2", ["Es aquí. Entra sin llamar, que no hay nadie.", ">¿Cómo que no hay nadie?", "Entra.", { do = "sabe_coyote2" }]],
				["", ["Mira lo que quieras. No desordenes. Lo dejó ordenado para que no lo tocáramos."]],
			],
		 },
		guardagujas = {
			name = "Benita, guardagujas", look = { coat = "azul", hat = "copa", hair = "corto", badge = 1, prop = "vela" },
			say = [
				["fin_alba", ["Ha entrado una franja de sol por el túnel. Le he dado paso."]],
				[
					"#q_farol>=4&!m_faroles_fin",
					[
						"Los cuatro en verde. No sabe lo que ha hecho. Yo tampoco, y llevo aquí treinta años.",
						"Si se encienden los cuatro, el maquinista del 12:06 ficha en el dormitorio. Vaya con cuidado: ese hombre no sabe parar.", { do = "m_faroles_fin" },
					],
				],
				[
					"!sabe_benita",
					[
						"¡Alto! ¿Es usted un bulto o una persona?", ">¿Qué diferencia hay?", "El bulto lleva etiqueta.",
						"Esta vía va a la Dirección. Solo la usan los papeles. Entra uno cada noche y no sale ninguno; no sé dónde los meten.",
						"Hay dos agujas mal puestas: una en la Torre de Señales y otra en el Viaducto. Y en las Cuadras hay un chico que no deja pasar a nadie. Le trae agua a los caballos. No beben. Se la trae igual.",
						{ do = "sabe_benita" }, { shop = "guardagujas" },
					],
				],
				[
					"",
					[
						"Cuatro faroles se me apagaron el día del derrumbe. Túnel, Convoy, Barranco y uno que se llevó un cazador más allá de la Linde. Si los enciende, el 12:06 tendrá vía.",
						{ do = "q_faroles" }, { shop = "guardagujas" },
					],
				],
			],
		 },
		tornero = {
			name = "Maese Zenón, tornero", look = { coat = "naranja", apron = 1, hat = "nada", beard = 1, fat = 1, goggles = 1 },
			say = [
				[
					"!sabe_tornero",
					[
						"¿Sabe lo que me piden? Ruedas. Para un tren que no gasta ruedas. Las hago, las guardan, y me piden más.", ">¿Y las piezas de arma?",
						"Eso lo hago para no volverme loco. Mire: con {Truco} se pueden hacer cosas que Quiroga no ha soñado. Yo le grabé el tambor a ese revólver suyo para que girara. Si encuentra lo que falta, ya verá.",
						{ do = "sabe_tornero" }, { shop = "tornero" },
					],
				],
				["", ["Cuidado con la prensa. Me cae bien, pero no distingue.", { shop = "tornero" }]],
			],
		 },
		perdidos = {
			name = "Encargado de Objetos Perdidos", look = { coat = "gris", hat = "bombin", thin = 1, glasses = 1 },
			say = [
				[
					"!sabe_perdidos",
					[
						"¿Qué ha perdido?", ">Seis años.", "Color y tamaño.", "*Lo apunta. Busca de verdad en tres estanterías.",
						"No ha entrado nada así. Tenemos un paraguas, una pierna de madera y una fe. La fe no la ha reclamado nadie.", { do = "sabe_perdidos" },
					],
				],
				["", ["Reviso el correo antes de guardarlo. Había unas cartas a una niña. Las mandaba alguien que no ponía remite. Ponía «ya sabes»."]],
			],
		 },
		maquinas = {
			name = "Gaspar, fogonero jubilado", look = { coat = "mostaza", hat = "minero", beard = 1, thin = 1 },
			say = [
				["jefe_maquinista", ["Se ha ido a la hora. El único de esta casa que ha llegado puntual a algo."]],
				["m_faroles_fin", ["¿Lo oye? Es la caldera. Yo me voy a poner detrás de aquella litera."]],
				[
					"",
					[
						"Duermo aquí por costumbre. No me despiertan los trenes: me despierta que no pasen.",
						"Si Benita consigue sus cuatro faroles, a esa litera de ahí vendrá su dueño. Y pedirá explicaciones.",
					],
				],
			],
		 },
		portero = {
			name = "El portero", look = { coat = "rojo", hat = "copa", beard = 1, badge = 1, fat = 1 },
			say = [
				["f_libros", ["¿Ya ha acabado con los libros? Nadie los devuelve tan pronto."]],
				[
					"!sabe_portero",
					[
						"Buenos días. ¿A quién viene a ver?", ">A don Evaristo.", "Está reunido.", ">¿Con quién?",
						"Consigo. No es de mi incumbencia. ¿A la persona que firma por él, quizá?", ">¿Quién firma por él?",
						"*Se da cuenta de que ha dicho algo. Se nota en que se le endereza la gorra sola.",
						"Los libros están en el sótano. Se baja por Contabilidad y se sale por la Imprenta. Yo no le he visto. Lo pondré en el parte: «No he visto a nadie, con sombrero».",
						{ do = "sabe_portero" }, { shop = "portero" },
					],
				],
				["", ["Tengo planos, para las visitas que no han existido.", { shop = "portero" }]],
			],
		 },
		gestorjefe = {
			name = "El gestor", look = { coat = "negro", hat = "bombin", thin = 1, glasses = 1 },
			say = [
				[
					"f_libros",
					[
						"Lo ha leído. Bien. No le voy a decir que lo siento, porque no estaba en ese negociado.",
						"La oferta sigue en pie. Barrenero mayor. Jornada partida. Si algún día se cansa de tener razón.",
					],
				],
				[
					"!sabe_gestorjefe",
					[
						"Usted otra vez. Siéntese, está en su expediente.", ">¿Quién redactó mi contrato?",
						"El modelo es el corriente: delación con carga familiar. Lo usamos bastante. La firma no es de aquí, es de abajo. Un oficial de segunda. No recuerdo el nombre, y él tampoco recordará el suyo de usted. Es lo bonito de esto: aquí no le odia nadie.",
						{ do = "sabe_gestorjefe" },
					],
				],
				["", ["Aquí no le odia nadie. Piénselo. ¿En cuántos sitios puede decir lo mismo?"]],
			],
		 },
		esperador = {
			name = "Don Aurelio, número 7", look = { coat = "claro", hat = "bombin", beard = 1, prop = "baston" },
			say = [
				["fin_alba", ["¡Han dicho mi número! ¡El siete! Me he levantado y no había nadie en la ventanilla. Me he ido a casa. ¿Se imagina? Me he ido."]],
				[
					"",
					[
						"Tengo el siete. Van por el cinco. Iban por el cinco cuando me senté, en el setenta y dos.",
						"Vengo por un error en mi partida de defunción. Pone que estoy vivo.",
					],
				],
			],
		 },
		cain = {
			name = "Caín Pike", look = { coat = "mostaza", hat = "vaquero", gun = 1, thin = 1, hair = "corto" },
			say = [
				[
					"jefe_rosaura&!cain_libre",
					[
						"He oído que la Viuda ya no paga.", ">Ya no hay a quién encontrar.",
						"Encontré una carta suya, en casa. De la cría no: para la cría. La leí unas... la leí. No le digas a Jonás que sé leer tan bien.",
						{ ask = [
							[
								"Vete de aquí, Caín",
								[
									{ do = "cain_libre" }, "¿Así, sin más?", ">Nadie te espera. Es una ventaja.",
									"Tengo dos caballos. Si alguna vez necesitas uno, hago señales de humo. Ja. De humo. En este valle.", { do = "m_cain_fin" }, { do = "cain_fuera" },
								],
							],
							[
								"Quédate con tu hermano",
								[
									{ do = "cain_queda" }, "Ya. Es lo que haría cualquiera con un hermano.", "*Se cala el sombrero de Jonás, que le queda grande.", { do = "m_cain_fin" },
									{ do = "cain_fuera" },
								],
							],
						] },
					],
				],
				[
					"!sabe_cain",
					[
						"Quieto. O no. Bah, yo hoy libro.", ">Tú eres un Pike.",
						"El pequeño. Jonás es el que cumple, Micaela es la que encuentra. Yo llevo los caballos y digo que sí.", ">¿Y a qué estás diciendo que sí?",
						"*Se mira las botas.", "A una niña de catorce años. Dicho en voz alta suena fatal, ¿eh?", { do = "sabe_cain" },
					],
				],
				["", ["Cuando se acabe esto me voy al mar. No sé dónde está. Dicen que huele."]],
			],
		 },
		postera = {
			name = "Doña Engracia, de la posta", look = { coat = "verde", skirt = 1, hair = "mono", apron = 1, fat = 1 },
			say = [
				[
					"!sabe_postera",
					[
						"¿Del valle? Pase, pase. No se siente en lo claro, que tizna.",
						"Aquí hay sol. Al principio los que vienen de allí lloran. Es por los ojos. Eso dicen.", { do = "sabe_postera" }, { shop = "postera" },
					],
				],
				[
					"e_mesa",
					[
						"¿La chica del tejado azul? Me compró una cantimplora, unas botas buenas y un mapa. Regateó como una mayor. Me dejó en menos de la mitad y encima le di las gracias.",
						{ shop = "postera" },
					],
				],
				["", ["Al norte, la Mesa de los Pike. Al este, el Fuerte. Por debajo, la cueva. Y no beba del salar.", { shop = "postera" }]],
			],
		 },
		micaela = {
			name = "Micaela Pike", look = { coat = "rojo", hat = "vaquero", hair = "trenza", gun = 1 },
			say = [
				[
					"!sabe_micaela",
					[
						"Pisas con el talón de fuera. Llevas desde la Hondonada pisando con el talón de fuera.", ">¿Me has seguido?",
						"Me aburría. Las huellas de la chica se acaban en el vado. Se lo he dicho a Jonás: se acabó. Pero a Jonás no se le acaban las cosas.",
						"*Baja el arma y se aparta del camino.", "Es mi hermano. No me pidas que mire.", { do = "sabe_micaela" },
					],
				],
				["", ["Está ahí arriba. No lo hagas durar."]],
			],
		 },
		viejopike = {
			name = "El viejo Pike", look = { coat = "marron", hat = "nada", beard = 1, thin = 1, prop = "baston" },
			say = [
				["cain_libre", ["El pequeño se ha ido. Por fin me ha salido uno listo."]],
				[
					"jefe_jonas", ["Ha acabado Jonás, ¿no? Se oyó. Era buen chico. Era terrible, y era buen chico.", ">Lo siento.", "No lo sienta. Acérqueme la manta."],
				],
				[
					"",
					[
						"Tres hijos. Al mayor le enseñé a no dejar nada a medias. Tenía que haberle enseñado a dejar algo.",
						"El pequeño lee por las noches una carta que no es suya. Se cree que no lo veo. Está encima de la lata.",
					],
				],
			],
		 },
		campanero = {
			name = "Hermano Tello, campanero", look = { coat = "marron", hat = "capucha", prop = "baston", fat = 1 }, at = { desvan = "amb_desvan" },
			say = [
				[
					"!sabe_tello",
					[
						"¿Eh? ¡Hable alto! ¡Treinta años de campanas!", ">¡QUE SI ESTÁ BIEN!", "¡Las tres y media!",
						"Tenga, lea esto, que yo hablando no me aclaro. La campana del prior la fundí yo. Me dijeron que era para la torre. Tomé las medidas de la torre y me dijeron: más pequeña. Más. Más. Hasta que me di cuenta de lo que estaba midiendo.",
						{ do = "sabe_tello" },
					],
				],
				["", ["¡Las tres y media!"]],
			],
		 },
	 }])
	JS.asigna(MDataGente.SHOPS, [{
		guardagujas = {
			name = "La garita de Benita",
			items = [
				TRAGO("ben_trago", 45),
				{ id = "ben_mapa", name = "Plano de La Línea Muerta", txt = "Todas las salas de la región en el mapa.", cost = 150, give = "flag:mapa_linea" },
				{ id = "ben_vida", name = "Herradura de vía", txt = "+25 de salud máxima.", cost = 320, give = "vida" },
				{ id = "ben_almas", name = "Farol ciego", txt = "+18 almas.", cost = 110, give = "almas:18", more = true },
			],
		 },
		tornero = {
			name = "El banco de Zenón",
			items = [
				TRAGO("zen_trago", 45), { id = "zen_pieza", name = "Pieza torneada", txt = "Para montar una mejora en un arma.", cost = 280, give = "pieza" },
				{"id": "zen_pieza2", "name": "Pieza torneada, otra", "txt": "Para montar una mejora en un arma.", "cost": 380, "give": "pieza", "when": "f_libros"},
			],
		 },
		portero = {
			name = "La portería",
			items = [
				TRAGO("por_trago", 50),
				{
					id = "por_mapa", name = "Plano de Dirección", txt = "Todas las salas de la Dirección General en el mapa.", cost = 170, give = "flag:mapa_direccion",
				 },
				SOLERA("por_solera", "Coñac de Dirección", "Cada trago cura 10 más, para siempre.", 360),
				{ id = "por_almas", name = "Almas en depósito", txt = "+20 almas.", cost = 120, give = "almas:20", more = true },
			],
		 },
		postera = {
			name = "La posta del Bermejo",
			items = [
				TRAGO("pos_trago", 50),
				{ id = "pos_mapa", name = "Mapa de La Linde Roja", txt = "Todas las salas de la región en el mapa.", cost = 180, give = "flag:mapa_linde" },
				{
					"id": "pos_desague", "name": "Croquis del Desagüe", "txt": "Lo dibujó un fontanero que salió corriendo.", "cost": 180, "give": "flag:mapa_desague",
					"when": "f_vado",
				},
				{ id = "pos_petaca", name = "Cantimplora de caravana", txt = "Un trago más entre descansos.", cost = 400, give = "petaca" },
				SOLERA("pos_solera", "Aguardiente de tuna", "Cada trago cura 10 más, para siempre.", 420),
				{ id = "pos_ojo", name = "Moneda de sol", txt = "El Ojo Muerto guarda más almas.", cost = 400, give = "ojo" },
			],
		 },
	 }])
	MDataGente.SHOPS.baltasar.items.push_front(TRAGO("balt_trago", 30))
	MDataGente.SHOPS.mercader.items.push_front(TRAGO("mer_trago", 35))
	MDataGente.SHOPS.peregrino.items.push_front(TRAGO("per_trago", 40))
	MDataGente.SHOPS.mercader.items.append(SOLERA("mer_solera", "Licor de raíz", "Cada trago cura 10 más, para siempre.", 210))
	MDataGente.SHOPS.peregrino.items.append(SOLERA("per_solera", "Vino de misa", "Cada trago cura 10 más, para siempre.", 280))
	tellPact("paz", "f_libros&jefe_ruelas", [
		">Tu hermano. Tobías.", "*Paz deja la tiza. La deja muy recta.", ">No nos vendió nadie. Era un papel falso. Se murió creyendo que fui yo.",
		"Me escribía riéndose. En la última carta no se reía. Pensé que estaba madurando.",
		"*Un niño pregunta si ya es recreo. Paz dice que sí. No es la hora. Dice que sí.", "Gracias por venir usted. Los otros mandan circulares.",
	])
	tellPact("contable", "f_libros&jefe_prieto", [
		">Eladio dijo la verdad. La firma parecía la mía. Lo que faltaba era la fecha.", "*Anselmo pasa las páginas hacia atrás. Julio. Junio. Se para.",
		"El apunte de los doce pesos lo pasé yo a limpio. «Por imitar una firma.» Me pareció caro. Eso fue lo que pensé, que era caro.",
		"No llegué a preguntar de quién.", "*Cierra el libro. Es el primer libro que le ves cerrar.",
	])
	tellPact("brigida", "f_libros&jefe_luna", [
		">Lo del papel era mentira. Quería decírselo a alguien que llevara puestos los zapatos.", "*Brígida se mira los pies. Marrones, del treinta y seis.",
		"Me quedan pequeños hace dos años. No me los quito.",
		"Nazario no se lo creyó nunca del todo, ¿sabe? Me lo dijo una vez, entre golpe y golpe: «Sexto no sabe escribir tanto».",
		"*Se ríe. Tú también, un poco. Suena oxidado en los dos.",
	])
	tellPact("lujan", "f_libros&lujan_verdad&#pacto_>=3", [
		">Se lo he dicho a los que quedaban.", "He oído menos campanas esta semana. Pensé que era yo.",
		"*Abre un libro pequeño, sin sello, hecho a mano. Seis nombres en la misma línea.",
		"El tomo de verdad. Éste no lo compró nadie porque no se lo ofrecí.", "Tenga la pluma. La sexta casilla está sin rellenar. Aquí sí puede manchar.",
		{ do = "m_pacto_fin" },
	])
	MDataHistoria.SPOTS.e_dejar = S2("Dejar las cartas", "dejarcartas", "papel")
	MDataHistoria.SCRIPTS.dejarcartas = [
		"*Pones las ocho cartas debajo del plato, en orden. La del 24 de junio la dejas abierta.",
		"*No esperas que las lea. Esperas que, si vuelve a por algo, no se encuentre la mesa vacía.", ">«Ven tú a la puerta y échame la bronca.»",
		{ do = "m_cartas_fin" },
	]
	if not MDataHistoria.EXTRAS.get("casalucia") != null:
		MDataHistoria.EXTRAS.casalucia = []
	MDataHistoria.EXTRAS.get("casalucia").append({ cond = "#q_carta>=8", obj = "spot e_dejar 20 15" })
	MDataGente.NPC.octavio.say.push_front([
		"jefe_sujeto&!m_firmas_fin",
		[
			">He estado en la Sala Cero.", "*Reuel deja la sal. La mide otra vez. La vuelve a dejar.",
			"Yo no la cerré. Vi la orden con mi firma y pensé: qué descanso, ya lo he decidido.", ">Me preguntó si habías cenado.", "...", ">Y que no le dolió.",
			"*Se quita las gafas. Sin gafas es mucho más joven y mucho más viejo.", "Siempre mintió fatal.", { do = "m_firmas_fin" },
		],
	])


# --- Lugares ---
static func letter(n = null, ...t: Array):
	return JS.v(MDataConfines.pickUp, t + [{"if": "#q_carta>=8", "then": ["*Son ocho. Las ordenas por fecha y te das cuenta de que las ocho dicen lo mismo."]}])

static func S2(label = null, script = null, art = "brillo", when_ = null):
	if art == null:
		art = "brillo"
	return {"label": label, "script": script, "art": art, "when": when_}

static func _paso_29819():
	for i in range(1, 9):
		MDataHistoria.SPOTS["q_carta" + JS.s(i)] = S2("Leer la carta", "carta" + JS.s(i), "papel")

static func _paso_29914():
	for i in range(1, 5):
		MDataHistoria.SPOTS["q_farol" + JS.s(i)] = S2("Encender el farol", "farol", "farol")

static func _paso_30009():
	for i in range(1, 4):
		MDataHistoria.SPOTS["q_firma" + JS.s(i)] = S2("Mirar el cartón", "firma" + JS.s(i), "papel")

# Compras nuevas. «trago» rellena una petaca; «solera» hace que cada trago cure más.
static func TRAGO(id = null, cost = null):
	return { id = id, name = "Un trago", txt = "Rellena una petaca vacía.", cost = cost, give = "trago", more = true }

static func SOLERA(id = null, name = null, txt = null, cost = null, when_ = null):
	return {"id": id, "name": name, "txt": txt, "cost": cost, "give": "solera", "when": when_}

# Lo que cambia en la gente que ya conocías cuando sabes la verdad: el pacto se cuenta a los que quedan
static func tellPact(id = null, cond = null, script = null):
	MDataGente.NPC.get(id).get("say").push_front([(cond + "&!pacto_") + id, script + [{ do = "pacto_" + id }]])
	return null

static func _do():
	# Cartas que Sexto escribió a Lucía entre el 2 de mayo y el 24 de junio, y no echó
	Campana.S.silver = max(0, Campana.S.get("silver", NAN) - 20)
	Sonido.play("moneda")

static func _do_2():
	Campana.pon(Campana.said.get("id"))
	Sonido.play("fusible")

