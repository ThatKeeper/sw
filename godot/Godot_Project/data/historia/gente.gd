class_name MDataGente
extends RefCounted
## Personajes. look: ver Folk.draw (art/gente.js). at: condición de presencia por sala. say: la primera entrada cuya condición se cumple.
# Procede de js/data/gente.js

static var NPC
# Tiendas: cada artículo una vez salvo 'more'. give usa Camp.give
static var SHOPS


static func _arranca():
	NPC = {
		"sepulturero": {
			name = "Cipriano, sepulturero", look = { coat = "gris", hat = "copa", beard = 1, prop = "pala", thin = 1 },
			at = { seis = "!sabe_cipriano|jefe_cuervo" },
			say = [
				[
					"!sabe_cipriano",
					[
						"Otro que sale. Y éste con seis años de retraso.", ">¿Quién está enterrado aquí?",
						"Ahí abajo, cinco. Salieron en agosto del setenta y uno, todos la misma noche. Usted no. Yo pensé: mira, uno que sabe descansar.",
						">¿Por qué estoy aparte?",
						"Porque el cura lo quiso así. Vino de noche, con una campanilla, y cavó él. No me dejó ayudar. Lloraba mucho para ser un entierro barato.",
						{ ask = [
							["¿Y mi nombre?", ["Lo rasparon los otros cinco al salir. Por turnos. Se pasaban la navaja."]],
							["¿Quién pagó?", ["La Compañía. Siempre paga la Compañía. Pagó siete y usó seis."]],
						] },
						"Vaya a Última Agua, al este. Pregunte por Barragán. Y descanse donde haya una vela: los muertos respetan las velas.", { do = "sabe_cipriano" },
					],
				],
				[
					"q_campana&!q_campana_ok",
					["Tres toques. Dispare a la campana y aguante lo que salga.", "Yo miro desde aquí. Alguien tendrá que apuntar los nombres."],
				],
				[
					"q_campana_ok&!m_campana",
					["Los he contado. Todos los que faltaban de enero. Se han vuelto a acostar y esta vez han cerrado la tapa.", { do = "m_campana_fin" }],
				],
				["f_libros", ["Me han dicho que era usted inocente. Lo siento. Aquí abajo le habría venido bien a alguien saberlo."]],
				["", ["He dejado su tumba abierta. No por nada. Por si quiere volver a tener dónde."]],
			],
		 },
		"barragan": {
			name = "Sheriff Inés Barragán", look = { coat = "marron", hat = "vaquero", badge = 1, hair = "trenza", gun = 1 },
			say = [
				[
					"f_final",
					[{
						"if": "fin_alba",
						"then": [
							"Anoche hubo estrellas. Se me había olvidado que eran tantas. He dormido en el porche como una cría.",
							"Los de la cárcel se han sentado y no se han vuelto a levantar. He escrito sus nombres. Alguien tendrá que hacerlo con todos.",
							"Vete ya. Es de día, Sexto. Aprovecha, que ahora se acaba.",
						],
						"else": [
							"Los hornos siguen. He visto el humo esta mañana. Bueno, «esta mañana».", ">Necesitaba tiempo.",
							"Ya. Eso mismo decía el papel que me colgaron en la puerta: «disculpen, necesitamos tiempo».",
						],
					}],
				],
				[
					"f_libros&!f_vado",
					[
						"Ha pasado gente armada hacia la Linde. Una mujer de rojo y tres hermanos con cara de encargo. Preguntaban por una niña.", ">Por mi hija.",
						"Hace seis años firmé un papel que decía que tú no tenías ninguna. Me lo pusieron delante y lo firmé. Corre.",
					],
				],
				[
					"!q_colgados",
					[
						"Quieto ahí. Las manos donde las vea. ¿Vivo o muerto?", ">Todavía no lo sé.", "Al menos eres sincero. Los otros dicen todos que vivos.",
						"Inés Barragán. Lo que queda de la ley, que es un porche. Al otro lado del cañón acampan los Colgados: gente que la Compañía ahorcó y que no se quedó quieta. Los manda Abel Cuervo.",
						">No me suena.",
						"Pues tú a él sí. Lleva seis años preguntando a todo el que pasa por un hombre con esa marca y ese sombrero. No pregunta con cariño.",
						"Lleva al cuello la llave de la mina. Si buscas quién eras, está escrito ahí abajo: esa gente lo apunta todo.",
						"Su campamento está cerrado a piedra y rifle. En San Telmo, bajo los túneles, un barrenero dejó una recortada que abre la roca. Entra por el pozo del pueblo.",
						{ do = "q_colgados" },
					],
				],
				[
					"!q_salcedo&w_recortada",
					[
						"Ya que vas armado. Los hermanos Salcedo venden vivos a la Compañía. Tuco ronda el cañón y Nacho los túneles.",
						"Doscientos en plata por los dos. No pregunto en qué estado.",
						{ ask = [
							["Los encontraré", [{ do = "q_salcedo" }, "Nacho es el que llora. No dejes que te convenza. O sí. Ya me contarás."]],
							["Ahora no", ["Sigue en pie. Ellos también."]],
						] },
					],
				],
				[
					"#q_salcedo1>=1&q_salcedo2&!m_salcedo",
					[
						{
							"if": "salcedo_libre",
							"then": [
								"He oído que Nacho pasó por aquí corriendo hacia el norte. Descalzo.", ">Lo dejé ir.",
								"Ya. Te descuento la mitad. La otra mitad... te la guardo como un favor.",
							],
							"else": ["Los dos. Bien. No voy a decir que duerma mejor, porque aquí con esta luz no duerme nadie."],
						},
						{ do = "q_salcedo_fin" },
					],
				],
				[
					"jefe_cuervo&!f_boca",
					[
						"Se ha muerto. Cuervo se ha muerto de verdad. ¿Tú sabes lo que significa eso? Que se puede.", ">Decía que los vendí.",
						"Yo leí ese papel. Lo clavaron en mi puerta. Estaba muy bien escrito, y eso es lo que nunca me gustó.",
						"La Boca de la Mina está al este del cañón, bajando por la caravana y el Patíbulo. La llave abre la reja, pero el ascensor va por contrapeso de agua y no queda agua.",
						">¿Y dónde está?",
						"Donde la guardó Ventura: en la presa, bajo el Arroyo Seco. Tres compuertas y una palanca. En el rancho Ortega vive Casilda; ella sabe quién las manejaba. Y ojo con el fondo: allí se oyen barrenos. Y risas.",
					],
				],
				[
					"jefe_horror&!f_registro",
					[
						"Desde ayer no se oye el pico. Medio pueblo llora y el otro medio no sabe por qué.",
						"Si subes a Santa Vela, busca al padre Luján. Vivo, lo que se dice vivo. Es el único que no me ha mentido nunca: se calla.",
					],
				],
				[
					"w_recortada&!f_puente",
					["Con esa recortada puedes entrar en el campamento por la pared de roca del oeste. Hay una palanca que baja la pasarela del Patíbulo."],
				],
				[
					"f_puente&!jefe_cuervo",
					["La pasarela está bajada. Cuervo te espera al fondo del cañón, más allá de la caravana. Cuéntale las balas: son seis, como las tuyas."],
				],
				["", ["San Telmo. Baja por el pozo del pueblo, sigue los túneles hacia el este y mira abajo."]],
			],
		 },
		"nela": {
			name = "Nela", look = { coat = "azul", hair = "trenza", thin = 1, skirt = 1 },
			say = [
				[
					"fin_alba",
					[
						"¿Has visto la sombra que hago? Es larguísima. Catorce años y no sabía que yo era tan alta.",
						"Si la encuentras, dile que aprendí a silbar. Ella sabía y yo no, y me daba mucha rabia.",
					],
				],
				["fin_vigilia", ["¿Y no vas a ir?", ">Voy a ir.", "Ya. Es que huele igual que ayer."]],
				[
					"!sabe_nela",
					[
						"Ese sombrero lo he visto yo. Pintado.", ">¿Pintado?",
						"Tenía una amiga que dibujaba. Lucía. Teníamos ocho años las dos. Una noche se fue y no volvió, y mi abuelo me dijo que no preguntara por ella ni en voz baja.",
						"Escondía los dibujos donde nadie miraba: debajo del cruce, por los túneles, y uno me dijo que lo iba a mandar muy lejos, a donde los curas. Yo no puedo bajar. ¿Me los traes?",
						">¿Cuántos años tendría ahora?", "Los mismos que yo. Catorce.", "*Lo dice como si fuera poco.", { do = "sabe_nela" },
					],
				],
				[
					"#b_dibujo>=3&!m_dibujos",
					[
						"¡Son los tres! Mira, éste es el caballo de Grillo. Tenía cuatro patas, pero ella decía que corriendo se le veían cinco.",
						"*Mira un buen rato al hombre sin cara y luego te mira a ti.",
						"Nunca le ponía la cara. Decía que su padre le había pedido que no se la enseñara a nadie.", "Quédatelo tú. A mí ya me vale con acordarme.",
						{ do = "m_dibujos_fin" },
					],
				],
				[
					"f_nombre&!lucia_verdad",
					[
						"Eres su padre.", ">Sí.", "Ha pasado tanto tiempo que igual le gusta otra cosa. Dibujar, digo. A mí me gustaba coser y ahora lo odio.",
						"*No lo dice para hacer daño. Lo dice para que no te lleves un susto.", { do = "lucia_verdad" },
					],
				],
				["#b_dibujo>=1", ["Ya tienes alguno. Debajo del cruce, en los túneles y con los curas."]],
				["", ["Aquí de pequeñas jugábamos a adivinar dónde estaba el sol. Ganaba siempre ella. Yo creo que hacía trampas."]],
			],
		 },
		"baltasar": {
			name = "Baltasar, tendero", look = { coat = "verde", hat = "nada", apron = 1, fat = 1, beard = 1 },
			say = [
				[
					"q_caravana_fin&!m_caravana_fin2",
					[
						"¡Elías! ¡Has traído a mi hermano! Bueno, casi todo mi hermano. Le falta el sombrero.",
						"Toma. Y desde hoy, precios de familia. De familia que se lleva bien.", { do = "m_caravana_fin2" },
					],
				],
				[
					"!sabe_baltasar",
					[
						"Pase, pase, que vivo o muerto el dinero es redondo. Baltasar, para servirle.",
						"Tenía un hermano que venía en caravana. Salió hace seis años y le faltaba un día. Si pasa por el fondo del cañón, mire si le falta todavía.",
						{ do = "sabe_baltasar" }, { shop = "baltasar" },
					],
				],
				[
					"",
					[
						{"if": "fin_alba", "then": ["¡Con sol la fruta madura! ¡Y se pudre! ¡Qué maravilla!"], "else": ["¿Plata por cosas o cosas por plata?"]},
						{ shop = "baltasar" },
					],
				],
			],
		 },
		"cipriano": {
			name = "Cipriano, sepulturero", look = { coat = "gris", hat = "copa", beard = 1, prop = "pala", thin = 1 },
			at = { ultima = "sabe_cipriano&!jefe_cuervo" },
			say = [
				[
					"!q_campana",
					[
						"He venido a por clavos y me he quedado por no ir.",
						"En Seis Tumbas la campana lleva seis años sin sonar. Si alguien la tocara tres veces, los que andan perdidos por la llanura irían a casa. A golpes, pero irían.",
						{ ask = [
							["La tocaré", [{ do = "q_campana" }, "Tres veces. Entre toque y toque, respire."]],
							["Tóquela usted", ["Yo ya los enterré una vez. Que los convenza otro."]],
						] },
					],
				],
				["q_campana_ok&!m_campana", ["Desde aquí se ha oído. Tres toques, y luego nada. Qué bonito es nada.", { do = "m_campana_fin" }]],
				["", ["Hay dos clases de personas: las que cavan y las que caben."]],
			],
		 },
		"vecino1": {
			name = "Anselmo, vecino", look = { coat = "marron", hat = "paja", beard = 1 },
			say = [
				["fin_alba", ["He visto una estrella. Le he quitado el sombrero."]], ["fin_vigilia", ["Uno se acostumbra a todo. Es lo malo que tenemos."]],
				["f_libros", ["Han quitado el cartel de la puerta de la sheriff. El de usted. Debajo la madera está más clara."]],
				["jefe_horror", ["¿Ha notado que el suelo ya no ronronea?"]],
				["jefe_cuervo", ["Mi primo era uno de los Colgados. Ha vuelto a casa. No habla. Barre."]],
				[
					"",
					[
						"Llevo desde el setenta y uno esperando a que se vaya el humo para tender la ropa.",
						"Usted se parece a uno de un cartel. No se lo digo a nadie, ¿eh? Aquí no preguntamos.",
					],
				],
			],
		 },
		"vecina2": {
			name = "Amparo, vecina", look = { coat = "azul", skirt = 1, hair = "mono" },
			say = [
				["fin_alba", ["Mi marido se durmió ayer. De los de no despertar. Me cogió la mano y todo. Gracias."]],
				["fin_vigilia", ["Mi marido se ha ido a trabajar esta mañana. Muerto y todo. Le he puesto el almuerzo por si acaso."]],
				["m_pozo", ["Remedios ha cerrado un rato el bar. En seis años no lo había hecho nunca."]],
				["jefe_cuervo", ["Dicen que Cuervo murió sentado. Mejor. Colgado ya había muerto."]],
				[
					"",
					[
						"Mi marido murió en marzo y en abril la Compañía me mandó una carta: que gracias, que seguía contento en su puesto.",
						"Le dije a mi cuñada que era un error. Ella recibió otra igual.",
					],
				],
			],
		 },
		"perro": {
			name = "Domingo, perro", look = { dog = 1 },
			say = [[
				"",
				[
					"*Domingo te huele la mano. Duda. Luego decide que hueles a persona.", "*Mueve la cola dos veces. Es el mejor momento del día, sea la hora que sea.",
				],
			]],
		 },
		"remedios": {
			name = "Remedios", look = { coat = "rojo", skirt = 1, hair = "mono", apron = 1 },
			say = [
				[
					"q_pozo&!m_pozo",
					[
						"Has bajado a la cisterna. Se te nota en las botas.",
						{ ask = [
							[
								"Tomás bajó a por agua para todos. Le cortaron la cuerda",
								[
									{ do = "pozo_verdad" }, "*Remedios seca un vaso que ya está seco.", "¿Quién?", ">No lo sé. Alguien con miedo.",
									"Entonces fuimos todos. Gracias por no adornarlo.", { do = "q_pozo_fin" },
								],
							],
							[
								"Se durmió. No sufrió",
								[
									{ do = "pozo_mentira" }, "*Te mira mucho rato.", "Mientes mejor que él. Él siempre se tocaba la oreja.", "Gracias. Voy a creérmelo. Me hace falta.",
									{ do = "q_pozo_fin" },
								],
							],
						] },
					],
				],
				[
					"!sabe_remedios",
					[
						"Aquí se sirve whisky, consejo y silencio. El silencio va por cuenta de la casa.",
						"Mi marido, Tomás, bajó a la cisterna a buscar el agua y no ha subido. Vivo o muerto, tendría que haber subido. Aquí suben todos.",
						{ ask = [
							["Iré a mirar", [{ do = "q_pozo_a" }, "Se baja por el pozo de la plaza. Si lo encuentras, no me lo traigas. Tráeme lo que pasó."]],
							["Lo siento", ["Todos lo sienten. Nadie baja.", { do = "q_pozo_a" }]],
						] },
						{ do = "sabe_remedios" },
					],
				],
				["pozo_verdad", ["He puesto su nombre en la puerta. El de verdad, no el de héroe."]],
				["pozo_mentira", ["Anoche soñé con él. No me tocaba la oreja. Bueno, ya me entiendes."]],
				["f_boca", ["Los de la mina venían al salir el turno. Ahora no sale. Si ves a Brígida, dile que todavía le guardo la mesa."]],
				["", ["Se baja por el pozo de la plaza. No hay prisa. Aquí no hay prisa nunca."]],
			],
		 },
		"doctor": {
			name = "Doctor Salas", look = { coat = "negro", hat = "bombin", glasses = 1, thin = 1 },
			say = [
				["fin_alba", ["He firmado cuarenta certificados desde anoche. Es la primera vez en seis años que no me los devuelve nadie."]],
				["h_mascara", ["¿Esa máscara es de Ventura? No respire muy hondo. El filtro también lo hicieron con gente."]],
				[
					"",
					[
						"Le tomo el pulso a todo el que entra. Es una costumbre. Usted tiene uno. Raro, limpio, como de alguien que ha dormido bien. Los demás que vuelven no tienen.",
						{ ask = [
							["¿Y eso es malo?", ["No he estudiado para eso. Descanse cuando pueda y beba de la petaca antes de necesitarla, no después."]],
							["Buenas tardes", ["Si usted lo dice."]],
						] },
					],
				],
			],
		 },
		"tahur": {
			name = "Silvestre, tahúr", look = { coat = "morado", hat = "bombin", beard = 1 },
			say = [[
				"",
				[
					"Carta alta contra carta alta. Veinte de plata. La casa no hace trampas; las hago yo.",
					{ ask = [["Jugar 20 de plata", [{ do = func(): return Vecinos.bet() }]], ["Hoy no", ["Mañana será igual de tarde. Ya vendrá."]]] },
				],
			]],
		 },
		"pianista": {
			name = "El pianista", look = { coat = "negro", hat = "bombin", thin = 1, back = 1 },
			say = [
				["fin_alba", ["*Está tocando otra canción. Es un nocturno. Llora y no pierde el compás."]],
				["", ["*No se da la vuelta. Toca la misma pieza desde que empezó el humo. Dice que la acaba cuando amanezca."]],
			],
		 },
		"quiroga": {
			name = "Quiroga, armero", look = { coat = "marron", hat = "nada", apron = 1, glasses = 1, beard = 1 },
			say = [
				[
					"f_libros&!quiroga_verdad",
					[
						"Ya lo sabe. Se le nota en cómo ha entrado.", ">Un reloj de niña.",
						"Vino usted la noche del veinticuatro. Quería seis balas y no tenía con qué. Me dejó el reloj y me dijo: «lo recojo el lunes».",
						"A la mañana siguiente vinieron los de la Compañía a cobrar el alquiler. Lo tenía en el mostrador. Lo miraron, leyeron la tapa y se fueron sin cobrar. Yo creí que había tenido suerte.",
						"*Se quita las gafas. No llora: las limpia.", "Nadie me preguntó nada. Yo no dije nada. Eso es lo que pasó. No hay más, y mire que lo he buscado.",
						{ do = "quiroga_verdad" }, { give = "almas:20" }, { shop = "armero" },
					],
				],
				[
					"!sabe_quiroga",
					[
						"No me lo enseñe. Ya lo conozco: seis cámaras, muelle de Toledo, gatillo pesado. Lo hice yo.", ">¿Para quién?",
						"*Mira el mostrador. Mira un sitio concreto del mostrador.", "Para uno que pagaba. Traiga piezas de armero y plata y se lo dejo hablando.",
						{ do = "sabe_quiroga" }, { shop = "armero" },
					],
				],
				["", ["Las armas no matan. Matan las balas. Las armas solo señalan.", { shop = "armero" }]],
			],
		 },
		"coplero": {
			name = "El coplero", look = { coat = "rojo", hat = "vaquero", prop = "guitarra", thin = 1 },
			at = { campamento = "!jefe_cuervo", ultima = "jefe_cuervo" },
			say = [
				["fin_alba", ["«Se fue por la Linde Roja, sin saber si le esperaban...» La estoy acabando. ¿Cómo rimas «Lucía»?", ">Con «todavía»."]],
				["fin_vigilia", ["«Dijo que era por un tiempo, y el tiempo fichó a las seis...» Es triste, pero vende."]],
				[
					"f_libros",
					[
						"He tenido que cambiar una copla entera. Se llamaba «El vendido». Ahora se llama «Doce pesos».", "Es peor. La gente prefería la otra: tenía un malo.",
					],
				],
				["jefe_horror", ["«Ciento trece se sentaron cuando silbó el capataz...» Ésa se la he dado a los de abajo. No cobro por ésa."]],
				["jefe_cuervo", ["«Cuervo contaba hasta seis, y el otro también contaba...» Ahora me dan de comer por cantarla. Antes me daban por callarme."]],
				[
					"",
					[
						"No dispares, soy el coplero. Los bandidos no matan al coplero: luego no sale su canción.", "«Eran seis en el cadalso, cinco miraban a uno...»",
						">¿Y el otro?", "El otro no miraba a nadie. No me sale la rima.",
					],
				],
			],
		 },
		"elias": {
			name = "Elías", look = { coat = "verde", hat = "nada", fat = 1 }, at = { caravana = "!q_caravana_fin", ultima = "q_caravana_fin" },
			say = [
				["q_caravana_fin", ["Baltasar dice que vendo mal. Yo digo que él compra peor. Qué gusto discutir otra vez."]],
				[
					"amb_caravana",
					[
						"¡Se han ido! ¡Seis años dando vueltas a la carreta y se han ido!", "Voy a Última Agua. Andando. Dile a Baltasar que llego tarde.",
						{ do = "q_caravana_fin" },
					],
				],
				[
					"!q_caravana",
					[
						"¡Al suelo! No... no dispares, estoy vivo. Creo. Elías, comerciante.",
						"Llevan seis años rondando la carreta. Si me muevo, atacan. Si no me muevo, esperan.",
						{ ask = [
							["Yo me quedo contigo", [{ do = "q_caravana" }, "¡Pues espalda contra espalda! ¡Ya vienen! ¡Siempre vienen cuando alguien habla!"]],
							["Aguanta un poco más", ["Un poco más. Claro. ¿Qué son seis años?"]],
						] },
					],
				],
				["", ["¡Que vienen!"]],
			],
		 },
		"brigida": {
			name = "Brígida Ortiz", look = { coat = "marron", hat = "minero", hair = "trenza", prop = "pico" },
			say = [
				[
					"f_final",
					[{
						"if": "fin_alba", "then": ["Subí antes que el agua. Había sol. Me quedé sentada en la boca de la mina como una tonta, mirándome las manos."],
						"else": ["Mi padre ha fichado hoy a las seis. Lo he oído. Tenía que haberme despedido ayer."],
					}],
				],
				[
					"!sabe_brigida",
					[
						"Alto. Enséñame la lengua. Los de la veta la tienen violeta.", "*Se queda mirándote la cara más de lo que hace falta.", "Tú trajiste la nómina.",
						">No lo sé.",
						"Yo sí. Unos zapatos marrones, del treinta y seis. Los llevo puestos. Aquí dicen que luego vendiste a los otros cinco. No sé qué hacer con las dos cosas a la vez, así que te daré sopa.",
						"Más abajo está el Turno Seis. Ciento trece hombres que la Compañía no deja terminar. Mi padre está dentro.",
						"La veta que los levanta se maneja más allá de la Estación Siete. Ciérrales el paso y baja al Estómago. Con que descansen un rato me vale.",
						"No vas a cruzar la estación sin máscara, ni el pozo sin soga. Mira en los Barracones y en las Vetas. En la Galería Primera hay una carabina que fue de mi padre.",
						"Y si ves chapas de fichar por el suelo, tráemelas. Faltan tres. Quiero decir esos nombres como es debido.", { do = "sabe_brigida" },
					],
				],
				[
					"#q_nombre>=3&!m_nombres",
					[
						"Las chapas. Las has traído todas.",
						"*Las cuelga una a una de un clavo. Dice cada nombre en voz alta. En algún sitio, muy abajo, un pico se detiene.",
						"Luna, M. Mateo. El hermano de Nazario. Nazario está en El Tajo, picando. Si te lo encuentras, dile que Mateo ya tiene clavo.",
						"Los mineros que queden por ahí ya no se levantarán dos veces. Se acuerdan de quiénes eran.", { do = "q_turno_paz" }, { do = "m_nombres_fin" },
					],
				],
				[
					"jefe_horror",
					[
						"No se oye el pico. Seis años oyéndolo y ahora no puedo dormir del silencio.", ">Ulloa silbó. Están sentados.",
						"Sentados. Mi padre no se sentaba ni para comer. Bien. Bien.",
						"Desde la Raíz Profunda sube un montacargas viejo a las catacumbas de Santa Vela. Allí apuntaban los entierros. Los de verdad.",
					],
				],
				[
					"f_veta",
					[
						"La reja de la Antesala está abierta, la galería más honda, al final del Pozo Maestro. Pero hay una segunda, la de fichar: nadie baja a la veta sin ficha de salida.",
						"Las fichas están en Villa Ventura, el pueblo que la Compañía construyó debajo del Pozo Hondo. Con farolas. Con escuela. Yo nací allí. No te fíes de nadie que te llame «empleado».",
						"Cuando abran el pecho para respirar, dispara ahí.",
					],
				],
				[
					"f_estacion&!jefe_luna",
					[
						"La compuerta la guarda Nazario Luna. Picaba en el Turno, pero aquella semana no bajó: lo habían ahorcado. Se levantó, preguntó dónde hacía falta y allí sigue.",
						"Se baja por la chimenea, al este del Archivo, o por el montacargas de la Cámara de Extracción. No es mala persona. Eso no te va a ayudar.",
					],
				],
				["h_lazo&h_mascara", ["Soga y máscara. Ya puedes con la Estación Siete: tercera galería del Pozo, hacia el este."]],
				[
					"#q_nombre>=1",
					[
						"Una chapa del turno. Son tres las que faltan. Tráemelas y les digo el nombre como es debido.",
						"Los Barracones están en la tercera galería, al oeste. Las Vetas, en la segunda.",
					],
				],
				["", ["Los Barracones, tercera galería al oeste: la máscara. Las Vetas, segunda galería: una cazadora con una soga que te vendría muy bien."]],
			],
		 },
		"octavio": {
			name = "Octavio Reuel", look = { coat = "claro", hat = "nada", glasses = 1, thin = 1 },
			say = [
				[
					"q_cuadernos&!m_cuadernos",
					[
						"Los tiene. Mis cuadernos. Ahí está todo lo que hice. Con eso podría... deshacerlo. Quizá. Con tiempo.",
						{ ask = [
							[
								"Entregárselos",
								[
									{ do = "cuadernos_dados" }, "No le voy a dar las gracias. No sería apropiado.",
									"Tome esto. Lo destilé de la veta. Es lo único que hice que no grita.", { do = "q_cuadernos_fin" },
								],
							],
							[
								"Quemarlos delante de él",
								[
									{ do = "cuadernos_quemados" }, "*Arden en violeta. Reuel mira hasta que no queda nada.",
									"Sí. Eso es. Yo no habría sido capaz. Es curioso: pesa menos.", { do = "q_cuadernos_fin" },
								],
							],
						] },
					],
				],
				["cuadernos_dados", ["He conseguido que el sujeto 12 se duerma. Solo dormirse. Se llama Matilde. Antes no lo había escrito."]],
				["cuadernos_quemados", ["Ahora ayudo en la cocina. Mido la sal con mucha precisión."]],
				[
					"!sabe_octavio",
					[
						"No me mire así. Sí, trabajé en la Estación Siete. No, no dormía bien. Pero dormía, y eso es lo que no me perdono.",
						"Mis cuadernos siguen en la Cámara de Extracción. Tráigamelos. Ustedes entraron una noche de junio, los seis. Yo estaba allí, debajo de la mesa. Vieron a los muertos trabajando y el grande se quitó el sombrero. En nueve años no se me había ocurrido.",
						{ do = "sabe_octavio" },
					],
				],
				["", ["Los experimentos no siguen un patrón. Eso fue lo que más me gustó, entonces. Cuando griten, aléjese. Cuando se callen, también."]],
			],
		 },
		"chispa": {
			name = "Chispa", look = { coat = "naranja", hat = "minero", hair = "corto", goggles = 1, prop = "mecha" },
			say = [
				[
					"q_mecha_ok&!m_mecha",
					[
						"¡Lo he oído! ¡Lo he oído desde aquí! ¡Qué limpio! ¡Qué redondo!",
						"Toma, te lo has ganado. Y tráeme piezas, que con lo de Quiroga no compito, pero yo trabajo más cerca.", { do = "m_mecha_fin" }, { shop = "armero" },
					],
				],
				[
					"!sabe_chispa",
					[
						"¡Hola! No te acerques con eso. Ni con eso. Soy Chispa. Mecánica. Perdí un dedo, pero sé dónde está.",
						"La prensa grande de la Trituradora se ha tragado a tres de los nuestros. Con una mecha bien puesta no se traga a nadie más. El problema es que mi mecha no espera.",
						{ do = "sabe_chispa" },
					],
				],
				[
					"!m_mecha",
					[{ ask = [
						[
							"Dame la mecha",
							[{ do = _MDataGente_NPC_chispa_say_ask_do }, "¡Encendida! ¡Cien segundos! ¡Baja a la primera galería y cruza hacia el este! ¡No la mires, corre!"],
						],
						["¿Tienes piezas?", [{ shop = "armero" }]], ["Ahora no", ["Pues la mecha se guarda. ¡Es broma! No se puede guardar."]],
					] }],
				],
				["", ["¿Has visto algo que no haya explotado todavía? Tráemelo.", { shop = "armero" }]],
			],
		 },
		"fausto": {
			name = "Fausto, vendedor de cabezas", look = { coat = "negro", hat = "vaquero", beard = 1, prop = "cartel" },
			say = [
				[
					"elite_coloso&elite_soga&elite_capataz&elite_heraldo&!m_caza",
					["Los cuatro. Me dejas sin negocio. Toma, y no vuelvas en un tiempo: das mala imagen a los demás.", { do = "m_caza_fin" }],
				],
				[
					"!q_caza",
					[
						"Compro cabezas con nombre. Cuatro: el Coloso de San Telmo, Soga Medina en las Vetas, el Capataz Ruiz en los Barracones y un Heraldo en Santa Vela.",
						">¿Y para qué las quieres?", "Para que alguien se acuerde de que las cortaron. Si no hay recibo, no ha pasado.", { do = "q_caza" },
					],
				],
				["", [{ do = _MDataGente_NPC_fausto_say_do }]],
			],
		 },
		"mercader": {
			name = "La Buhonera", look = { coat = "morado", skirt = 1, hat = "capucha", fat = 1 },
			say = [
				["!sabe_mercader", ["Traigo cosas de arriba, de abajo y de al lado. Las de al lado son caras.", { do = "sabe_mercader" }, { shop = "mercader" }]],
				["", ["Toca lo que quieras. Si te toca ello a ti, ya es tuyo.", { shop = "mercader" }]],
			],
		 },
		"minero1": {
			name = "Pascual, minero", look = { coat = "gris", hat = "minero", beard = 1 },
			say = [
				["fin_alba", ["Mañana subo. Mañana. ¡Que hay mañana!"]], ["jefe_horror", ["Fiché la salida. La máquina lleva seis años rota, pero la fiché."]],
				[
					"", ["Yo era del turno seis. Llegué tarde. Le debo la vida a un botón de la camisa.", "Descontaron media jornada por el retraso. Me llegó la carta."],
				],
			],
		 },
		"minera2": {
			name = "Josefa, minera", look = { coat = "azul", hat = "minero", hair = "trenza", prop = "pico" },
			say = [
				["m_nombres", ["He oído decir su nombre a Brígida. Era mi hermano. Lo dijo bien, con la hache."]],
				["", ["Los corrompidos se levantan una vez. A la cabeza, o con la culata, o con dinamita. Como a los pesados del sindicato."]],
			],
		 },
		"nino": {
			name = "Hilario", look = { coat = "verde", child = 1, hat = "minero" },
			say = [
				[
					"q_canario&!m_canario",
					[
						"¡Es él! ¡Es Domingo! No, Domingo es el perro. ¡Es Lunes!", "*El canario canta tres notas. Medio campamento se asoma a escuchar.",
						{ do = "m_canario_fin" },
					],
				],
				[
					"!q_canario_a",
					[
						"Mi canario se quedó abajo, en la galería que se llenó de agua. Mi abuelo lo soltó para que se salvara, pero es tonto y se quedó.",
						"La jaula se la llevó el agua al Pozo Hondo. Sin jaula no viene. Es muy de su casa.", { do = "q_canario_a" },
					],
				],
				["m_canario", ["Canta cuando el aire es bueno. Y cuando es malo también, pero más bajito."]],
				["", ["La jaula, en el Pozo Hondo. Lunes, en la Galería Inundada. ¿Te lo dibujo?"]],
			],
		 },
		"clara": {
			name = "Hermana Clara", look = { coat = "negro", skirt = 1, hat = "toca" },
			say = [
				[
					"f_final",
					[{
						"if": "fin_alba",
						"then": [
							"Se han apagado todas las velas. No por muertos: por innecesarias. Se ve hasta el valle.",
							"El padre Luján ha tirado la campana al río. Luego ha ido a buscarla. Dice que se había acostumbrado.",
						],
						"else": ["Sigo encendiendo velas. Gasto treinta al día. Antes de los hornos gastaba dos."],
					}],
				],
				[
					"f_registro",
					["Lo ha leído. Se le ha quedado cara de martes.", "El padre Luján está fuera, con los perros. Si calla, no se lo tenga en cuenta: no es por usted."],
				],
				[
					"!sabe_clara",
					[
						"Una visita. Le pondría una vela, pero... mejor siéntese.", ">Busco el libro de entierros.",
						"Lo tiene el prior, en la nave. La Compañía se lo compró, y como hablaba demasiado le puso una campana por cabeza. Guarda el libro y no nos deja acercarnos.",
						"La puerta de la nave es antigua y tiene sus manías: que suene la campana ciega, que quien entre tenga nombre y que sea la hora de difuntos. La hora la paró la Compañía en el Observatorio; aquí ya solo valen sus silbatos. Los nombres están en las criptas de abajo, tras el pozo de las Ánimas. La campana, en el campanario, sobre el claustro.",
						">¿Y para llegar arriba?", "En el osario hay un fusil que atraviesa la piedra. Lo bendije yo. Me tembló un poco la mano.", { do = "sabe_clara" },
					],
				],
				["f_campana&f_nombre&f_hora", ["Las tres cosas. Ya se puede entrar. No sé si desearle suerte a usted o a él."]],
				[
					"f_campana&f_nombre",
					["La campana y el nombre. Falta la hora. Baje por las criptas o por el pozo de las Ánimas y siga hacia el este, hasta donde el acantilado. Tres relojes y una aguja."],
				],
				["f_nombre", ["Lo ha leído. Mucha gente vive toda la vida sin saber su nombre, y vive bien.", "Faltan la campana y la hora."]],
				[
					"f_campana",
					["La he sentido en los dientes. Falta el nombre, catacumbas abajo, por el pozo de las Ánimas. Y falta la hora, más allá del acantilado."],
				],
				["w_fusil", ["Con ese fusil puede atravesar las tapias del campanario. La campana se toca a tiros. Siempre fue así; por eso está ciega."]],
				["", ["El osario está al este de las catacumbas. El campanario, sobre el claustro."]],
			],
		 },
		"peregrino": {
			name = "Peregrino", look = { coat = "marron", hat = "capucha", prop = "baston", beard = 1, thin = 1 },
			say = [
				["fin_alba", ["Vine a pedir que se viera el sol. Ahora no sé a qué quedarme."]],
				["", ["Subí por el bosque. Los árboles me preguntaron por usted. Les dije que no lo conocía, por si acaso.", { shop = "peregrino" }]],
			],
		 },
		"velas": {
			name = "Doña Virtudes", look = { coat = "gris", skirt = 1, hat = "toca", prop = "vela" },
			say = [
				[
					"#q_confesion>=3&!m_confesiones",
					[
						"Tres confesiones. ¿Qué les ha dicho?",
						{
							"if": "#abs>=3", "then": ["Los ha absuelto a los tres. Qué mano tan ligera tiene, para tanto como carga."],
							"else": [{
								"if": "#con>=3", "then": ["A los tres les ha dejado el peso. Alguien tenía que hacerlo. Me alegro de no ser yo."],
								"else": ["A unos sí y a otros no. Eso es escuchar."],
							}],
						},
						"Tenga. Es la vela que no le prendía. Creo que ahora sí.", { do = "m_confesiones_fin" },
					],
				],
				[
					"!q_velas",
					[
						"Hay muertos que no se acuestan porque no han dicho lo suyo. La veta los sostiene, pero lo que pesa es eso. En el Cementerio, en las Criptas y en la Capilla Hundida.",
						"Yo ya no bajo escaleras. Escúchelos usted y dígales algo. Lo que le salga.", { do = "q_velas" },
					],
				],
				["", ["Cementerio de la Frontera, Criptas de los Fundadores, Capilla Hundida. Se los oye si uno se para."]],
			],
		 },
		"sombra": {
			name = "El gestor", look = { coat = "negro", hat = "bombin", thin = 1, glasses = 1 },
			say = [
				["fin_alba", ["Qué lástima. Tenía ya su mesa puesta. Con ventana.", "No se preocupe por la Compañía. Hay otras minas."]],
				["fin_vigilia", ["Enhorabuena. Le han puesto número. El primer mes no se cobra, pero eso ya lo sabe."]],
				[
					"f_libros",
					[
						"Me han dicho que ha estado leyendo. Le haré una pregunta de trabajo: ¿ha pensado en lo poco que costó?", ">Doce pesos.",
						"Y un reloj. Si alguna vez quiere tiempo para buscar a la chica, nosotros tenemos tiempo. Es casi lo único que nos sobra.",
					],
				],
				["f_nombre", ["Celebro que haya recuperado su nombre. Nosotros lo teníamos ya, por triplicado."]],
				[
					"",
					[
						"*Un hombre muy planchado, con un maletín. Es la única persona limpia en cien leguas.",
						"No se levante. Vengo de parte de Dirección. Tenemos una vacante para alguien con su resistencia.",
						{ ask = [["¿Qué clase de vacante?", ["Fija."]], ["No", ["No corre prisa. Aquí nada corre prisa."]]] },
					],
				],
			],
		 },
		"jinete": {
			name = "Rosaura Medina", look = { coat = "rojo", hat = "vaquero", hair = "trenza", gun = 1 }, at = { linde = "!f_libros" },
			say = [[
				"",
				[
					"Así que eres tú. Te imaginaba más alto. A todos los muertos los imagino más altos.", ">¿Nos conocemos?",
					"Conocías a mi marido. De vista: le apuntaste a la cara el dos de mayo, mientras tus amigos cargaban la nómina. No le hiciste nada. Lo demás se lo hizo la Compañía, por dejarse robar.",
					">Lo siento.", "No vengo por él. Vengo por una cosa que se me debe y que no llevas tú.",
					"Cuando abran esa verja la cobraré. No te lo tomes como algo personal. Es lo más personal que he hecho en mi vida.", { do = "sabe_viuda" },
				],
			]],
		 },
		"salcedo": { name = "Nacho Salcedo", look = { coat = "marron" }, say = [] }, "cuervo": { name = "Abel Cuervo", look = {}, say = [] },
		"horror": { name = "El Turno", look = {}, say = [] }, "custodio": { name = "El Custodio", look = {}, say = [] },
		"sign": { name = "Letrero", look = {}, say = [] },
	}
	SHOPS = {
		baltasar = {
			name = "Almacén de Baltasar",
			items = [
				{ id = "balt_mapa", name = "Mapa de Polvo de Sangre", txt = "Todas las salas de la región en el mapa.", cost = 90, give = "flag:mapa_polvo" },
				{ id = "balt_vida", name = "Herradura vieja", txt = "+25 de salud máxima.", cost = 160, give = "vida" },
				{"id": "balt_petaca", "name": "Petaca de Elías", "txt": "Un trago más entre descansos.", "cost": 180, "give": "petaca", "when": "m_caravana"},
				{ id = "balt_almas", name = "Frasco de almas", txt = "+10 almas. No pregunte de quién.", cost = 70, give = "almas:10", more = true },
			],
		 },
		mercader = {
			name = "El hatillo de la Buhonera",
			items = [
				{ id = "mer_mapa", name = "Mapa de Las Entrañas", txt = "Todas las salas de la región en el mapa.", cost = 90, give = "flag:mapa_entranas" },
				{ id = "mer_ojo", name = "Moneda de párpado", txt = "El Ojo Muerto guarda más almas.", cost = 200, give = "ojo" },
				{ id = "mer_pieza", name = "Pieza de armero", txt = "Para montar una mejora en un arma.", cost = 170, give = "pieza" },
				{ id = "mer_almas", name = "Farol de almas", txt = "+12 almas.", cost = 80, give = "almas:12", more = true },
			],
		 },
		peregrino = {
			name = "El zurrón del peregrino",
			items = [
				{ id = "per_mapa", name = "Mapa de Tierra Consagrada", txt = "Todas las salas de la región en el mapa.", cost = 110, give = "flag:mapa_consagrada" },
				{ id = "per_vida", name = "Herradura de peregrino", txt = "+25 de salud máxima.", cost = 220, give = "vida" },
				{ id = "per_almas", name = "Rosario de almas", txt = "+14 almas.", cost = 90, give = "almas:14", more = true },
			],
		 },
	 }


static func _fail():
	Campana.S.get("flags").q_mecha_on = false
	Sonido.play("boom")
	VFX.explosion(Juego.player.x, Juego.player.y - 14, 40)
	Juego.player.inv = 0
	Juego.player.hurt(30, Juego.player.x + 1)
	Juego.toast("Se acabó la mecha", "Chispa tendrá otra")

static func _MDataGente_NPC_chispa_say_ask_do():
	# --- Campo Candil ---
	Campana.pon("q_mecha_on")
	Campana.timer = { t = 100, label = "Mecha", fail = _fail }

static func _MDataGente_NPC_fausto_say_do():
	var n = ["coloso", "soga", "capataz", "heraldo"].filter(func(k = null): return Campana.has_("elite_" + k)).size()
	Dialogo.push("Ya te pagué. No abuses." if n == 4 else "Llevas " + JS.s(n) + " de cuatro. Tengo paciencia. Tengo toda la del mundo.")

