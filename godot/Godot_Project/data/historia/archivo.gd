class_name MDataArchivo
extends RefCounted
## EL ARCHIVO Y EL CUADERNO. Solo textos y condiciones: lo que se ve en cada momento lo decide js/campaign/cronica.js.
## Condiciones: banderas de la partida y, además, @sala (vista), ~persona (se ha hablado con ella) y %papel (leído).
## FICHAS: id: [clase, nombre, retrato, condición para abrirla, notas [[condición, texto]…], relacionadas, apunte a mano de Sexto]
## retrato: '=ID' cara de un personaje, '@sala' vista del lugar, o el nombre de un icono.
# Procede de js/data/archivo.js

static var CLASES
static var FICHAS
# EL CUADERNO: lo que Sexto apunta, en su letra. [clase, título, condición, texto, estampa, relacionadas]
static var APUNTES
static var APUNTE_CLASES
# ENCARGOS: contexto, gente y desenlaces. Los pasos y las recompensas siguen en MISSIONS. opt: objetivos que no hacen falta para cumplirlo
static var MISION_CLASES
static var MISION_INFO


static func _arranca():
	CLASES = {
		persona = ["Personas", "persona"], grupo = ["Organizaciones", "sello"], lugar = ["Lugares", "lugar"], suceso = ["Sucesos", "suceso"],
		objeto = ["Objetos", "objeto"],
	 }
	FICHAS = {
		sexto = [
			"persona", "El sexto hombre", "=me", "@seis",
			[
				["", "Varón, ahorcado. Enterrado aparte, a treinta pasos de los otros cinco. Nombre: rascado de la lápida."],
				["jefe_cuervo", "Según Abel Cuervo, vendió a sus compañeros por un papel firmado."], ["%d_contrato", "El papel existe. La firma es la suya."],
				["f_registro", "Lo enterraron el 28 de junio. El papel lleva fecha del 3 de julio."],
				["f_libros", "No los vendió. Los libros pagan doce pesos a quien imitó su letra."],
				["f_vado", "Lo sostiene la veta. Mientras la mina siga abierta no puede cruzar agua limpia."],
			],
			"pacto cuervo lucia contrato", "Llevo este papel encima y no me reconozco en él.",
		],
		cuervo = [
			"persona", "Abel Cuervo", "=cuervo", "visto_cuervo|q_colgados|~p_cuervo",
			[
				["", "Escolta de caudales. Quien le falla una vez, para él no ha existido nunca."],
				["visto_cuervo", "Manda a los Colgados desde el Patíbulo. Reconoció a Sexto antes de verle la cara."],
				["jefe_cuervo", "Leyó la firma y no la creyó. Se lo dijo tres veces al de los manguitos. A la cuarta ya no dijo nada."],
				["e_carta", "La carta que lo explicaba todo iba dirigida a él, entre otros. No llegó."],
			],
			"colgados sexto pacto", "Me guardaba la última bala. Lo tomo como un sitio en la mesa.",
		],
		ruelas = [
			"persona", "Tobías Ruelas", "=p_ruelas", "visto_ruelas|~p_ruelas|%d_ruelas",
			[
				["", "Dinamitero. Se ríe de lo que le da miedo para no tener que decir cómo se llama."],
				["jefe_ruelas", "Cayó en su polvorín, junto a la Presa. Se le había mojado la mecha."],
				["pacto_paz", "Su hermana Paz ya sabe que no hubo traidor. Mandó a los niños al recreo."],
			],
			"paz pacto presa", "Le habría hecho petardos a Lucía. Lo dijo y era verdad.",
		],
		luna = [
			"persona", "Nazario Luna", "=p_luna", "visto_luna|~p_luna",
			[
				["", "Picador del Turno Seis. Carga con lo de los demás porque es lo único que sabe hacer por ellos."],
				["visto_luna", "Seguía picando en El Tajo una pared ya vacía, para que no bajaran a su hermano a cubrirle el hueco."],
				["jefe_luna", "Se sentó cuando alguien le dijo que había sonado el silbato."], ["e_mateo", "Talló un banco en la piedra. Caben dos."],
			],
			"turno brigida pacto", "Su sopa era mala y había mucha. Daría lo que fuera por un plato.",
		],
		prieto = [
			"persona", "Eladio Prieto", "=p_prieto", "visto_prieto|~p_prieto|%d_prieto",
			[
				["", "Escribiente de nóminas. Nueve años cuadrando cuentas falsas y una noche cuadrando una verdadera."],
				["visto_prieto", "Le pidieron que comprobara una firma. Dijo lo que veía: «Es la suya»."],
				["jefe_prieto", "También vio que faltaba la fecha. Le dijeron que ya la pondrían."],
				["pacto_contable", "Su hermano Anselmo pasó a limpio el apunte de los doce pesos sin saber de quién era."],
			],
			"contable contrato pacto", "No mintió. Eso es lo que hicieron con él.",
		],
		grillo = [
			"persona", "Ismael Vera, «Grillo»", "=p_grillo", "visto_grillo|~p_grillo",
			[
				["", "Mozo de cuadra, diecisiete años. Talla caballos y les pone una pata de repuesto."],
				["visto_grillo", "Cuida ocho caballos muertos en las Cuadras de la Compañía. No se creyó el papel hasta la trampilla."],
				["jefe_grillo", "Preguntó si a la niña le había gustado el caballo."], ["e_pared", "El caballo seguía en la ventana de Lucía."],
			],
			"pacto lucia linea", "Miraba a la puerta. Todo el rato.",
		],
		cipriano = [
			"persona", "Cipriano, sepulturero", "=sepulturero", "~sepulturero|~cipriano",
			[
				["", "Cuida Seis Tumbas. Los ve salir y no se asusta. A Sexto lo esperaba desde hacía seis años."],
				["q_campana", "Dice que hay muertos en el cementerio que esperan tres toques de campana para volver a acostarse."],
				["m_campana", "Contó a los que se levantaron y a los que se volvieron a acostar. Le cuadran."],
			],
			"sexto seistumbas", "Ha dejado mi tumba abierta. Por si acaso, dice.",
		],
		barragan = [
			"persona", "Sheriff Inés Barragán", "=barragan", "~barragan",
			[
				["", "Autoridad en Última Agua. Pregunta a todo el que llega si está vivo o muerto, y apunta la respuesta."],
				["q_salcedo", "Busca a los hermanos Salcedo por vender vivos a la Compañía. Ofrece doscientos en plata."],
				["m_salcedo", "Asunto Salcedo cerrado y pagado."], ["f_presa", "Se sentó a escuchar volver el agua."],
			],
			"salcedo ultima compania", "Me apuntó con el rifle y con la mirada. La mirada pesaba más.",
		],
		nela = [
			"persona", "Nela", "=nela", "~nela",
			[
				["", "Catorce años. Vende carbón y dibuja con lo que le sobra. Conoció a una niña que dibujaba mejor."],
				["m_dibujos", "Guardaba tres dibujos de Lucía. Se le volaron y los echaba de menos por orden."],
				["f_nombre", "Se dio cuenta de quién era Sexto antes que nadie. Por el sombrero."],
			],
			"lucia ultima", "Tiene la edad que tendría ella. La que tiene ella.",
		],
		quiroga = [
			"persona", "Quiroga, armero", "=quiroga", "~quiroga",
			[
				["", "Fabricó el revólver de Sexto: seis cámaras y un gatillo pesado."],
				["quiroga_verdad", "En junio de 1871 aceptó un reloj de niña por seis balas. Luego lo empeñó para comer, sin saber que iban a reconocerlo."],
			],
			"sexto reloj ultima", "Reconoció el arma antes que a mí.",
		],
		baltasar = [
			"persona", "Baltasar y Elías", "=baltasar", "~baltasar|~elias",
			[
				["", "Hermanos y comerciantes. Baltasar atiende el almacén de Última Agua; Elías viene de camino."],
				["q_caravana", "Elías lleva seis años bajo su carreta, en el Cañón Rojo. Si se mueve, atacan."],
				["q_caravana_fin", "Elías ha llegado al pueblo. Le falta el sombrero."],
			],
			"ultima colgados", "Discuten como si no hubieran perdido un día.",
		],
		remedios = [
			"persona", "Remedios", "=remedios", "~remedios",
			[
				["", "Dueña de la cantina La Última. Su marido, Tomás, bajó a la cisterna y no subió."],
				["q_pozo", "Tomás no se cayó. Bajó a por agua y alguien cortó la cuerda desde arriba cuando empezaron a subir los muertos."],
				["pozo_verdad", "Sabe la verdad. Ha puesto el nombre de su marido en la puerta."],
				["pozo_mentira", "Cree que murió como un héroe. Sexto sabe que no fue así."],
			],
			"ultima", "Sirve el silencio por cuenta de la casa.",
		],
		coplero = [
			"persona", "El coplero", "=coplero", "~coplero",
			[
				["", "Canta lo que pasa. Los Colgados lo tenían de adorno: le daban de comer por callarse."], ["jefe_cuervo", "Ya tiene copla la muerte de Cuervo."],
				["jefe_horror", "Ha regalado a los de abajo la copla de los ciento trece. Por esa no cobra."],
			],
			"colgados cuervo", "",
		],
		salcedo = [
			"persona", "Los hermanos Salcedo", "=salcedo", "q_salcedo",
			[
				["", "Tuco y Nacho. Venden vivos a la Compañía. Tuco ronda el cañón; Nacho, los túneles."], ["q_salcedo1", "Tuco Salcedo, muerto en el Cañón Rojo."],
				["salcedo_libre", "Nacho se rindió y se le dejó marchar. Dijo que solo llevaba los caballos."],
				["salcedo_muerto", "Nacho Salcedo, muerto en los túneles de contrabando."],
			],
			"barragan compania", "",
		],
		casilda = [
			"persona", "Casilda Ortega", "=casilda", "~casilda",
			[
				["", "Lleva sola el Rancho Ortega. Tres hermanos empleados por Ventura; ninguno volvió a cenar."],
				["marcas_arma", "Clavó los tres hierros en la entrada para que sus hermanos supieran volver."],
				["marcas_enterradas", "Enterró los tres hierros. Dice que se encuentra bien y que le da vergüenza."],
			],
			"ortega fermin agua", "",
		],
		fermin = [
			"persona", "Don Fermín Ortega", "=abuelo", "~abuelo|%d_casona",
			[
				["", "Cabeza de la familia. Firmó la venta del agua por cuarenta pesos y tres empleos."],
				["m_jefecillos", "Encargó las cabezas de los cuatro capataces que se quedaron con lo suyo. Cobradas."],
				["abuelo_papel", "La tinta se le ha ido de los dedos."],
			],
			"ortega casilda agua", "",
		],
		revisor = [
			"persona", "El revisor", "=revisor", "~revisor",
			[
				["", "Sigue pidiendo el billete en un tren volcado. El 12:06 lleva seis años de retraso."],
				["m_tren", "Tiene los tres billetes. Aconseja no contestar al silbato en el Andén Cero."],
				["jefe_maquinista", "El 12:06 ha llegado. Nadie sabe adónde."],
			],
			"anden linea", "El tercer billete no llevaba nombre. Era de mi talla.",
		],
		brigida = [
			"persona", "Brígida Ortiz", "=brigida", "~brigida",
			[
				["", "Manda en Campo Candil. Mira la lengua a los que llegan: los de la veta la tienen violeta."],
				["sabe_brigida", "Lleva puestos unos zapatos del treinta y seis que salieron de la nómina robada."],
				["m_nombres", "Colgó de un clavo las chapas del turno y dijo cada nombre en voz alta."],
				["pacto_brigida", "Ya sabe que no hubo traidor. Dice que Luna nunca se lo creyó del todo."],
			],
			"candil turno luna", "",
		],
		reuel = [
			"persona", "Octavio Reuel", "=octavio", "~octavio|%d_estacion2",
			[
				["", "Médico de la Estación Siete. Escribía números de sujeto en lugar de nombres."],
				["q_cuadernos", "Sus cuadernos apuntan dosis y horas de la muerte. Varias por persona."],
				["q_test3", "Medía a los niños de Villa Ventura todos los jueves. Siempre la misma altura."],
				["cuadernos_dados", "Recuperó los cuadernos. Ahora escribe nombres."],
				["cuadernos_quemados", "Los cuadernos ardieron. Ayuda en la cocina y mide la sal con mucha precisión."],
				["%d_sujeto", "El Sujeto 0 era su madre. Se ofreció ella."],
			],
			"estacion compania montero veta", "",
		],
		teodora = [
			"persona", "Teodora Reuel", "=sujeto", "%d_sujeto|visto_sujeto",
			[
				["", "Sujeto 0 de la Estación Siete. Voluntaria."],
				["visto_sujeto", "Seguía en la Sala Cero, con la cama hecha, preguntando si su hijo había cenado."],
				["m_firmas", "Su hijo ya sabe lo que dijo. Dice que siempre mintió fatal."],
			],
			"reuel estacion", "Mi madre también habría sido la primera en tumbarse.",
		],
		chispa = [
			"persona", "Chispa", "=chispa", "~chispa",
			[
				["", "Mecánica de Campo Candil. Monta piezas en las armas. Perdió un dedo y sabe dónde está."],
				["q_mecha_ok", "Oyó pararse la prensa de la Trituradora desde el campamento."],
			],
			"candil", "",
		],
		fausto = [
			"persona", "Fausto", "=fausto", "~fausto",
			[
				["", "Compra cabezas con nombre. Paga en plata y no pregunta cómo."],
				["m_caza", "Se ha quedado sin negocio: las cuatro cabezas de su lista están cobradas."],
			],
			"candil", "",
		],
		hilario = [
			"persona", "Hilario", "=nino", "~nino",
			[
				["", "Niño de Campo Candil. Su abuelo soltó al canario Lunes para que se salvara."],
				["m_canario", "Lunes ha vuelto. Canta tres notas y el campamento se asoma a escuchar."],
			],
			"candil", "",
		],
		ulloa = [
			"persona", "Capataz Ulloa", "=horror", "%d_barracones|visto_horror",
			[
				["", "Capataz del turno seis. Bajó a por los suyos cuando todos subían. Dijo que no se iba sin el turno entero."],
				["visto_horror", "Pasa lista desde dentro de ciento doce hombres más."], ["jefe_horror", "Silbó el fin del turno. Le salió flojo. Bastó."],
			],
			"turno", "",
		],
		paz = [
			"persona", "Paz Ruelas, maestra", "=paz", "~paz",
			[
				["", "Da clase en Villa Ventura. Sus alumnos miden lo mismo que cuando empezó, hace seis cursos."],
				["escuela_hecho", "Reunió tres testimonios contra el alcalde sin moverse de la escuela."],
				["m_escuela", "Ha guardado los testimonios donde los niños no los vean."],
				["pacto_paz", "Es hermana de Tobías. Su última carta no hacía gracia, y no supo por qué."],
			],
			"villa montero ninos ruelas", "",
		],
		montero = [
			"persona", "Alcalde Montero", "=alcalde", "~alcalde",
			[
				["", "Alcalde de Villa Ventura. Trescientas almas, según él, y ninguna queja."],
				["escuela_hecho", "Firmó que treinta y un niños tomaran jarabe de veta. El último era su hijo."],
				["alcalde_firma", "Sigue en el cargo. Va a clase los jueves."], ["alcalde_fuera", "Ha dejado la alcaldía."],
			],
			"villa ninos ventura", "",
		],
		crisanto = [
			"persona", "Crisanto, mayordomo", "=crisanto", "~crisanto",
			[
				["", "Anuncia a las visitas en la casa de don Evaristo, bajo la mina. Hace mucho que nadie contesta."],
				["jefe_ventura", "Siguió puliendo la cuchara mientras su señor caía."],
			],
			"ventura mercedes", "",
		],
		mercedes = [
			"persona", "Mercedes de Ventura", "=mercedes", "~mercedes",
			[["", "Mujer de don Evaristo. Vive en su capilla y no reza por él."], ["m_anillo", "Tiró el anillo de boda a la Veta Madre. Volvió sin un rasguño."]],
			"ventura veta", "",
		],
		contable = [
			"persona", "Anselmo Prieto, contable", "=contable", "~contable",
			[
				["", "Suma lo que la Compañía debe a todos. Si pierde la cuenta, empieza otra vez desde agosto."], ["m_contratos", "Terminó la suma. Da cero."],
				["pacto_contable", "Pasó a limpio «por imitar una firma». Le pareció caro. No preguntó de quién."],
			],
			"ventura compania prieto", "",
		],
		ventura = [
			"persona", "Evaristo Ventura", "=ventura", "%d_raices|%d_extraccion|%d_casona|%d_presa|%d_estacion2|@ascensor",
			[
				["", "Dueño de la Compañía. Cuando el agrimensor recomendó no cavar, recomendó cavar más deprisa."],
				["%d_oficinas2", "Mandó parar los relojes a las doce. Un turno que no termina no se cobra."],
				["visto_ventura", "Bajó a comprobar un ruido y se quedó contando. Lleva una caja fuerte donde los demás tienen el vientre."],
				["jefe_ventura", "La caja estaba vacía. Encima de la mesa, su firma en órdenes que no había visto."],
			],
			"compania agua falsario", "",
		],
		gestor = [
			"persona", "El gestor", "=sombra", "~sombra|~gestorjefe",
			[
				["", "Agente de la Compañía. Ofrece a Sexto un puesto de barrenero mayor, con jornada partida."],
				["~gestorjefe", "Trabaja en Personal. Dice que el modelo de contrato «delación con carga familiar» se usa bastante."],
				["f_libros", "La oferta sigue en pie."],
			],
			"compania direccion", "Muy educado. Es lo que más miedo da.",
		],
		clara = [
			"persona", "Hermana Clara", "=clara", "~clara",
			[
				["", "Guarda la Ermita de las Velas. Gasta treinta al día desde que se encendieron los hornos."],
				["f_nombre", "Dice que mucha gente vive bien toda la vida sin saber su nombre."],
			],
			"santavela custodio ermita", "",
		],
		custodio = [
			"persona", "El Custodio", "=custodio", "%d_capilla|%d_claustro|~clara|visto_custodio",
			[
				["", "Prior de Santa Vela. Vendió el libro de entierros por once pesos y un tejado."],
				["%d_sacristia", "Le pusieron una campana por cabeza para que no volviera a contarlo."],
				["jefe_custodio", "Dentro había un viejo muy pequeño. Era por el tejado."],
			],
			"santavela registro lujan", "",
		],
		lujan = [
			"persona", "Padre Luján", "=lujan", "~lujan|jefe_custodio",
			[
				["", "Vivo, viejo y con una campana de mano. La toca una vez por cada entierro mal contado."],
				["f_registro", "Enterró a cinco juntos y a uno aparte. No lo explicó hasta que Sexto lo hubo leído."],
				["lujan_verdad", "Lo enterró en alto, en seco, para que no lo hicieran trabajar. Calló porque se lo pidió Coyote."],
				["m_pacto", "Guardaba un libro propio, sin sello. La sexta casilla ya está rellena."],
			],
			"registro coyote custodio", "Me acostó y me ha visto levantarme. Me trata como si hubiera vuelto tarde.",
		],
		virtudes = [
			"persona", "Doña Virtudes", "=velas", "~velas",
			[
				["", "Enciende velas por los muertos que no se acuestan porque no han dicho lo suyo."],
				["m_confesiones", "Las tres confesiones llegaron a sus oídos. La vela que no le prendía ha prendido."],
			],
			"ermita horca", "",
		],
		angela = [
			"persona", "Sor Ángela", "=angela", "~angela",
			[
				["", "Cuida del Lazareto. El pozo lleva veta y sus enfermos no terminan de morirse."],
				["m_cura", "Preparó un remedio con agua que corre, veta blanca y una flor."],
			],
			"lazareto", "",
		],
		matias = [
			"persona", "El ciego Matías", "=ciego", "~ciego",
			[
				["", "Perdió la vista atendiendo un horno. Oye callar los relojes, y dice que tres callan más fuerte."],
				["ciego_hora", "Oyó moverse la aguja de la Cúpula."],
			],
			"humareda eusebio", "",
		],
		eusebio = [
			"persona", "Hermano Eusebio", "=eusebio", "~eusebio",
			[
				["", "Relojero del monasterio. Juró a la Compañía no volver a dar la hora."],
				["m_relojes", "Volvió a tener en las manos los tres relojes que había perdido."], ["f_hora", "Oyó las doce y uno en todas las paredes."],
			],
			"santavela relojes observatorio", "",
		],
		benita = [
			"persona", "Benita, guardagujas", "=guardagujas", "~guardagujas",
			[
				["", "Lleva treinta años en el Apeadero de Servicio. Distingue bultos de personas por la etiqueta."],
				["m_faroles_fin", "Volvió a ver los cuatro faroles en verde."],
			],
			"linea revisor", "",
		],
		zenon = [
			"persona", "Maese Zenón", "=tornero", "~tornero",
			[["", "Tornero de la Compañía. Hace ruedas para un tren que no las gasta y piezas de arma para no volverse loco."]], "linea quiroga", "",
		],
		falsario = [
			"persona", "Cifuentes, el Falsario", "=falsario", "%d_firma1|%d_doce|e_oficina|visto_falsario",
			[
				["", "Oficial de segunda. Cobró doce pesos por imitar una firma."],
				["%d_orden", "Firma por Ventura desde hace años. Firma por todos. La Compañía es él."],
				["e_carta", "Aprendió la letra de Sexto en una carta que tenía que haber salvado a los seis."],
				["visto_falsario", "No se acuerda. No finge: no se acuerda."], ["jefe_falsario", "Quiso rectificar. Preguntó si Vera iba con uve."],
			],
			"contrato ventura direccion", "Había imaginado muchas caras. Ninguna con un cojín para la espalda.",
		],
		coyote = [
			"persona", "Madre Coyote", "=coyote", "~coyote|~p_coyote|pro_carreta",
			[
				["", "Conoce los caminos. La noche del 24 de junio se llevó a Lucía en una carreta sin farol."],
				["%d_coyote", "Le han preguntado sesenta y dos veces por la niña. Ha contestado sesenta y dos veces «¿quién?»."],
				["f_vado", "Dejó a Sexto delante de la decisión y no le dijo cuál tomar."],
			],
			"lucia lujan linde", "Me quitó una paja del hombro y se la guardó.",
		],
		lucia = [
			"persona", "Lucía", "encargo", "f_nombre|pro_carreta|#q_carta>=1",
			[
				["", "Hija de Sexto. Tenía ocho años y un reloj."], ["sabe_coyote", "Tiene catorce. Coyote no dice dónde."],
				["e_mesa", "Se fue por su cuenta nueve días antes de que llegara nadie. Quería ver el mar."],
				["%d_lucia", "«No estoy esperando a nadie. Estoy ocupada.»"],
			],
			"coyote reloj nela", "No tengo retrato. Mejor.",
		],
		rosaura = [
			"persona", "Rosaura Medina, «la Viuda»", "=jinete", "~jinete|%d_biblioteca2|visto_rosaura",
			[
				["", "De luto, a caballo. Su marido guardaba la nómina que robaron los seis."],
				["%d_viuda", "Pagó una plaza en la carreta para su hija Alba. La ocupó otra niña. Alba murió quince días después."],
				["jefe_rosaura", "Encontró la casa vacía y no se lo dijo a los Pike. No supo decir por qué."], ["viuda_enterrada", "Está enterrada entre los suyos."],
				["viuda_pagada", "En la losa hay veinte pesos. Nadie los ha tocado."],
			],
			"linde pikes lucia", "Tiene razón. No la tiene toda. Yo tampoco.",
		],
		pikes = [
			"persona", "Los hermanos Pike", "=cain", "~cain|~micaela|%d_pike|visto_jonas",
			[
				["", "Jonás cumple, Micaela encuentra y Caín lleva los caballos. Cobran de la Viuda."],
				["~micaela", "Micaela perdió las huellas en el vado y se alegró."], ["jefe_jonas", "Jonás dejó un encargo a medias por primera vez."],
				["cain_libre", "Caín se marchó buscando el mar."], ["cain_queda", "Caín se quedó, con el sombrero de su hermano."],
			],
			"rosaura linde", "",
		],
		pacto = [
			"grupo", "El pacto de los seis", "@escondite", "@escondite|visto_cuervo|%d_pacto",
			[
				["", "«O salíamos todos, o no salía ninguno.»"],
				["visto_cuervo", "Robaron la nómina el 2 de mayo de 1871 para devolvérsela al Turno Seis. Casi todos se la gastaron en zapatos."],
				["f_libros", "No hubo traidor. Hubo un reloj empeñado, una carta retenida y un oficial con buena mano."],
				["verdad_dicha", "El Sexto de los papeles ya no está sentado a la mesa."],
			],
			"cuervo ruelas luna prieto grillo", "La sexta marca es más honda. Apreté yo.",
		],
		colgados = [
			"grupo", "Los Colgados", "soga", "q_colgados|@campamento",
			[
				["", "Bandidos que han pasado por la horca y han vuelto. Acampan junto al Cañón Rojo."],
				["f_puente", "Controlaban la pasarela del Patíbulo desde su campamento."],
				["jefe_cuervo", "Sin Abel Cuervo se han ido desperdigando. Alguno ha vuelto a su casa."],
			],
			"cuervo patibulo", "",
		],
		compania = [
			"grupo", "Compañía Ventura", "pieza", "@boca|@ascensor|q_salcedo|%d_raices",
			[
				["", "Dueña de la mina, del agua y del pueblo que hay debajo."],
				["@estacion7", "En la Estación Siete hacía trabajar a los muertos. Los sujetos tenían número."],
				["%d_oficinas2", "Para ella siguen siendo las doce del 7 de agosto. Así no vence nada."],
				["@vestibulo", "La Dirección General está al final de una vía sin pasajeros. No hay nadie al mando: hay quien firma."],
				["jefe_falsario", "Sin nadie que firme, los papeles se han quedado en blanco."],
			],
			"ventura falsario veta villa", "",
		],
		turno = [
			"grupo", "El Turno Seis", "encargo", "%d_ascensor|%d_barracones|sabe_brigida",
			[
				["", "Bajaron ciento trece hombres el 7 de agosto de 1871. En la casilla de subida hay una raya."],
				["visto_horror", "Siguen abajo, juntos en una sola masa. Contestan cuando los nombran."],
				["jefe_horror", "Se han sentado. Mientras corra la veta, volverán a levantarse."], ["fin_alba", "Descansan."],
			],
			"ulloa brigida luna ficha", "",
		],
		santavela = [
			"grupo", "Hermanos de Santa Vela", "vela", "%d_soga|~clara|@claustro|%d_capilla",
			[
				["", "Orden de clausura. Guardaba los libros de entierros de todo el valle."],
				["%d_silencio", "Castigaron con silencio perpetuo al hermano que dijo que faltaba uno."],
				["q_confesion3", "Uno de los que sostuvo la escalera sigue en el confesionario de la Capilla Hundida."],
			],
			"custodio clara eusebio", "",
		],
		ortega = [
			"grupo", "La familia Ortega", "herradura", "~casilda|%d_acequia|%d_casona",
			[
				["", "Dueños del agua del valle hasta que Ventura la compró."],
				["%d_quebrada|q_marca3", "Gabriel quiso volver a pie. Lo enterraron en la Quebrada, y alguien alisó la tierra con la mano."],
				["#q_marca>=3", "Ramiro, Gabriel y Juanito. Cada uno dejó su hierro de marcar allí donde lo llevó el empleo."],
				["m_hijos", "Casilda ha despedido a los tres."],
			],
			"casilda fermin agua", "",
		],
		seistumbas = [
			"lugar", "Seis Tumbas", "@seis", "@seis",
			[
				["", "Cementerio pequeño al oeste de Última Agua. Cinco tumbas juntas y una aparte, abierta."],
				["%d_lapida", "El sexto nombre lo rascaron con una navaja."],
				["m_campana", "La campana sonó tres veces y los que se levantaron se volvieron a acostar."],
			],
			"sexto cipriano pacto", "",
		],
		escondite = [
			"lugar", "El Escondite", "@escondite", "@vereda|@escondite",
			[
				["", "Vereda arriba, detrás de unos garfios de colgar carretas. Aquí durmieron los seis."], ["e_pacto", "La mesa sigue en pie, con seis platos."],
				["jefe_traidor", "El sexto plato tiene un sombrero dentro."],
			],
			"pacto", "",
		],
		ultima = [
			"lugar", "Última Agua", "@ultima", "@ultima",
			[
				["", "El último pueblo antes del desierto. Quedan vivos, y algunos que lo parecen."],
				["@cantina&@armeria", "Cantina, armería, almacén y pozo. Lo demás está cerrado hasta que se vaya el humo."],
				["@cisterna", "Debajo de la plaza hay una cisterna. Se baja por el pozo."],
			],
			"barragan remedios quiroga", "",
		],
		patibulo = [
			"lugar", "El Patíbulo", "@patibulo", "@patibulo",
			[["", "Seis trampillas y seis cuerdas. Al otro lado de la pasarela de los Colgados."], ["jefe_cuervo", "Aquí cayó Abel Cuervo por segunda vez."]],
			"cuervo horca", "",
		],
		presa = [
			"lugar", "La Presa Ventura", "@presa", "@presa",
			[
				["", "El muro que dejó seco el valle. Su agua mueve el ascensor de la mina."],
				["%d_presa", "Había once casas debajo. A don Evaristo le dijeron que no estaban vacías."],
				["f_presa", "Las compuertas están abiertas. El agua corre."], ["@aliviadero", "Bajo el lago hay un aliviadero que nadie dibujó en los planos."],
			],
			"agua ruelas ortega", "",
		],
		anden = [
			"lugar", "Andén Cero", "@anden", "@anden",
			[
				["", "El raíl está limpio y nadie recuerda haberlo limpiado. Al final hay una verja sin cerradura."],
				["m_tren", "El revisor avisa: si silba, no contestes."], ["@apeadero", "Detrás empieza la Línea Muerta."],
			],
			"revisor linea", "",
		],
		candil = [
			"lugar", "Campo Candil", "@candil", "@candil",
			[
				["", "Campamento de los que bajaron y no quisieron subir solos. La única luz de Las Entrañas."],
				["m_nombres", "Las chapas del turno cuelgan a la entrada."],
			],
			"brigida chispa hilario", "",
		],
		estacion = [
			"lugar", "Estación Siete", "@estacion7", "@estacion7",
			[
				["", "Laboratorio de la Compañía, abierto en 1868. Camas con correas y muertos con número de plantilla."],
				["f_veta", "La compuerta de la veta está abierta."], ["@salacero", "Detrás había una sala cerrada por orden de Reuel. Reuel nunca firmó esa orden."],
			],
			"reuel veta teodora", "",
		],
		villa = [
			"lugar", "Villa Ventura", "@villa", "@villa",
			[
				["", "Un pueblo entero bajo la mina, con farolas, escuela y economato. Se paga en vales."],
				["k_ficha", "Detrás de su Caja Fuerte está la Sala de Firmas."], ["m_escuela", "Los niños ya saben por qué no crecen."],
			],
			"paz montero ninos ficha", "",
		],
		ermita = [
			"lugar", "Ermita de las Velas", "@ermita", "@ermita",
			[["", "Refugio de peregrinos en Tierra Consagrada. Las velas no se apagan mientras alguien las mira."]], "clara virtudes lujan", "",
		],
		lazareto = [
			"lugar", "El Lazareto", "@lazareto", "@lazareto",
			[
				["", "Hospital de los que se estaban muriendo. Con veta en el agua, nadie termina de hacerlo."],
				["m_cura", "Hay camas en las que por fin se duerme."],
			],
			"angela matias", "",
		],
		observatorio = [
			"lugar", "El Observatorio", "@observatorio", "@observatorio",
			[
				["", "Servicio Horario de la Compañía. Tres relojes maestros mandan sobre todos los del valle."],
				["f_hora", "La aguja de la Cúpula marca las doce y un minuto."],
			],
			"relojes eusebio", "",
		],
		linea = [
			"lugar", "La Línea Muerta", "@tunelvia", "@apeadero",
			[
				["", "Vía de servicio. Por ella viajan los papeles de la Compañía, de noche y con escolta."],
				["#t_aguja>=2", "Las dos agujas apuntan a la Dirección."], ["jefe_grillo", "En las Cuadras quedan ocho caballos con manta."],
			],
			"benita grillo direccion", "",
		],
		direccion = [
			"lugar", "La Dirección General", "@vestibulo", "@vestibulo",
			[
				["", "Un edificio entero bajo tierra. Personal arriba, Contabilidad en medio y los Libros Mayores en el sótano."],
				["f_libros", "Dos apuntes, seis años de polvo entre los dos."],
			],
			"gestor falsario linea", "",
		],
		linde = [
			"lugar", "La Linde Roja", "@linde", "@linde",
			[
				["", "Donde acaba el humo. Al otro lado el cielo tiene color."], ["@posta", "Hay una posta, una mesa, un fuerte y una casa con el tejado azul."],
				["f_vado", "Y un vado que Sexto no puede cruzar."],
			],
			"rosaura coyote pikes", "",
		],
		desague = [
			"lugar", "El Desagüe", "@aliviadero", "@aliviadero",
			[
				["", "Toda el agua del valle pasa por debajo de la presa. Al fondo hay una compuerta."],
				["e_oficina", "Y al lado de la compuerta, una oficina con un cojín."], ["f_final", "La rueda ya tiene respuesta."],
			],
			"falsario presa", "",
		],
		horca = [
			"suceso", "El 28 de junio", "soga", "%d_lapida|%d_soga|visto_cuervo|%d_extraccion",
			[
				["", "28 de junio de 1871, mediodía. Seis ahorcados a la misma hora."], ["jefe_cuervo", "Antes de subir, a cinco de ellos les enseñaron un papel."],
				["q_confesion1", "El juez que firmó las sentencias no leyó la causa."],
				["f_registro", "Esa misma noche, Luján enterró a cinco juntos y a uno aparte."],
			],
			"pacto lujan contrato", "",
		],
		humareda = [
			"suceso", "Seis años sin amanecer", "ojo", "%d_calderas|~ciego|@fundicion|~barragan",
			[
				["", "Desde agosto de 1871 una humareda color latón tapa el valle. No es de día ni es de noche."],
				["%d_calderas", "Sale de los hornos de la mina, que queman veta. A Dirección le parece mejor así."],
				["f_vado", "Si se inunda la mina, se apagan los hornos."], ["fin_alba", "Se ha ido el humo."], ["fin_vigilia", "Los hornos siguen encendidos."],
			],
			"compania veta relojes", "",
		],
		relojes = [
			"suceso", "Las doce en punto", "suceso", "%d_observatorio|%d_oficinas2|~eusebio",
			[
				["", "La Compañía mandó parar todos los relojes a las doce del 7 de agosto. Así el turno no acaba."],
				["f_hora", "Alguien ha adelantado la hora un minuto."],
			],
			"observatorio eusebio compania", "",
		],
		agua = [
			"suceso", "La compra del agua", "papel", "%d_casona|%d_acequia|~casilda",
			[
				["", "La Compañía compró el agua del valle a los Ortega."],
				["%d_casona", "Precio: cuarenta pesos y tres empleos fijos. La tinta de la firma está corrida."], ["f_presa", "El agua ha vuelto al cauce."],
			],
			"ortega fermin presa", "",
		],
		ninos = [
			"suceso", "Los treinta y uno", "encargo", "q_escuela",
			[["", "Los niños de Villa Ventura miden lo mismo desde hace seis años."], ["escuela_hecho", "Es un jarabe con veta. Hay un papel firmado."]],
			"paz montero reuel villa", "",
		],
		contrato = [
			"objeto", "El contrato 6-S", "papel", "jefe_cuervo|%d_contrato|%d_extraccion",
			[
				["", "Un papel con la firma de Sexto. Cuervo lo leyó antes de subir al cadalso."],
				["%d_contrato", "Fecha: 3 de julio de 1871. «Firmado en presencia del oficial.»"],
				["f_registro", "El 3 de julio el firmante llevaba cinco días enterrado."], ["e_carta", "La letra salió de una carta que nadie entregó."],
			],
			"falsario prieto registro", "No hay manchas. Yo siempre mancho.",
		],
		registro = [
			"objeto", "El libro de entierros", "papel", "f_registro|%d_sacristia",
			[["", "Tomo de 1871 de Santa Vela. El prior lo vendió a la Compañía."], ["f_registro", "«28 de junio. Cinco, juntos. El sexto, aparte.»"]],
			"lujan custodio contrato", "",
		],
		reloj = [
			"objeto", "Un reloj de niña", "moneda", "quiroga_verdad|%d_reloj|pro_carreta",
			[
				["", "De Lucía. Sexto lo cambió por seis balas sin decírselo a nadie."], ["%d_reloj", "Reconocieron el grabado. Con él dieron con la vereda."],
				["#q_carta>=6", "Se lo confesó a ella en una carta. La carta también la retuvieron."],
			],
			"quiroga lucia pacto", "Esto sí lo hice yo.",
		],
		veta = [
			"objeto", "La veta violeta", "alma", "%d_estacion2|%d_raices|@vetas",
			[
				["", "Mineral violeta, tibio. Mantiene en pie a un muerto mientras haya faena."],
				["%d_calderas", "Quemada en los hornos da el humo que tapa el sol."], ["%d_pozohondo|q_rem2", "El agua la apaga. Por eso secan las galerías."],
				["f_vado", "Es lo que sostiene a Sexto."],
			],
			"reuel compania estacion", "Una piedra. Lo demás lo pusieron los hombres.",
		],
		ficha = [
			"objeto", "La ficha 114", "moneda", "k_ficha|%d_caja",
			[
				["", "De latón. La Compañía hizo ciento trece de entrada y una de salida, por error."],
				["k_ficha", "Prieto se la había guardado en el bolsillo para quien viniera a por ella."],
				["f_ficha", "Usada en la Antesala de la Veta. Salida registrada."],
			],
			"turno prieto villa", "",
		],
	 }
	APUNTES = {
		salida = [
			"suceso", "Tierra en la boca", "@seis&!prologo",
			"He salido de una tumba. Era la mía: tenía la forma. Las otras cinco están juntas, cuesta abajo. A mí me pusieron aparte.", "@seis",
			"sexto seistumbas",
		],
		cipriano = [
			"gente", "El que cava", "~sepulturero|~cipriano",
			"El sepulturero no se ha sorprendido de verme. Me ha mandado al pueblo. Dice que la sheriff apunta a los que salen.", "=sepulturero",
			"cipriano m:historia",
		],
		hueco = [
			"nota", "Suena a hueco", "sabe_hueco",
			"Hay paredes que respiran. Se les va el polvo por las rendijas, silban si me arrimo y, si les doy con la culata, contestan.", "cartucho", "",
		],
		peso = [
			"nota", "Donde no peso", "siente_ligera|siente_lenta|siente_honda",
			"Cerca de la veta hay sitios donde caigo despacio, o donde todos van a paso de entierro menos yo. El polvo del aire avisa de dónde empieza y dónde acaba.",
			"cartucho", "",
		],
		alarmas = [
			"nota", "La campana corta", "#rota:>=1",
			"En los puestos hay campanas de aviso. Si alguien llega a la cuerda, viene más gente. Una bala la calla para siempre.", "cartucho", "",
		],
		grieta = [
			"nota", "Paredes flojas", "sabe_grieta", "La roca agrietada se rompe si el golpe es bastante fuerte. La recortada basta. La dinamita, sobra.",
			"cartucho", "",
		],
		ultima = [
			"lugar", "Última Agua", "@ultima", "Un pueblo bajo un techo de humo. No es de día ni de noche. La gente saluda con la cabeza y me mira el cuello.",
			"@ultima", "ultima barragan",
		],
		barragan = [
			"gente", "La sheriff", "~barragan",
			"Barragán me ha preguntado si estoy vivo. He dicho que no lo sé y le ha parecido bien. Me quiere lejos de su plaza y cerca de los Colgados.",
			"=barragan", "barragan colgados m:historia",
		],
		nela = [
			"gente", "Una chica con carbón", "~nela",
			"Nela conoció a una niña que dibujaba a un hombre con sombrero. Con mi sombrero. He dicho que hay muchos sombreros.", "=nela", "nela m:dibujos",
		],
		quiroga = [
			"pista", "El armero me conoce", "~quiroga",
			"Quiroga conocía mi revólver tornillo a tornillo. No ha querido decir con qué se lo pagué. Se ha limpiado las manos dos veces.", "=quiroga",
			"quiroga reloj",
		],
		recortada = [
			"nota", "Dos cañones", "w_recortada",
			"La recortada estaba en la mina vieja, con el Coloso encima. Para el que corre hacia mí, no hay nada mejor. Ni peor para mi hombro.", "cartucho", "",
		],
		cripta = [
			"pista", "Cinco nombres", "@cripta",
			"Cuervo, Ruelas, Luna, Prieto, Vera. Me suenan como suenan los de una mesa de cartas. El sexto nicho está en blanco.", "@cripta", "pacto",
		],
		tomas = [
			"pista", "La cuerda de la cisterna", "q_pozo",
			"El marido de Remedios no se cayó. Le cortaron la cuerda desde arriba. En este pueblo alguien lo sabe y sigue bebiendo en su bar.", "@cisterna",
			"remedios m:pozo",
		],
		cuervo = [
			"suceso", "Lo que dijo Cuervo", "jefe_cuervo",
			"Que los vendí. Que firmé un papel. Ojalá mintiera: no tenía cara de mentir. Pero dijo una cosa rara. Dijo que se lo enseñó un hombre con manguitos.",
			"=cuervo", "cuervo sexto contrato",
		],
		valle = [
			"lugar", "El valle seco", "@rancho",
			"Hay un rancho con la mesa puesta para cuatro y una sola mujer. Todo lo que aquí llevaba agua lleva ahora el nombre de Ventura.", "@rancho",
			"casilda ortega agua",
		],
		ruelas = [
			"suceso", "La risa de Ruelas", "jefe_ruelas",
			"Me oyó salir aquella noche. Pensó que iba a mear. No me ha creído, creo. Pero al final se reía con la boca y con los ojos.", "=ruelas", "ruelas paz",
		],
		presa = [
			"suceso", "El agua", "f_presa",
			"He soltado la presa. El ruido ha tardado en llegar al valle, como si no se acordara del camino. Con esa agua sube y baja el ascensor.", "@presa",
			"presa agua m:historia",
		],
		hierros = [
			"pista", "Tres hierros", "#q_marca>=3", "R, G y J. El de la J es corto, para la mano de un crío. Los llevo envueltos para que no hagan ruido.",
			"herradura", "ortega casilda m:hijos",
		],
		escondite = [
			"lugar", "La mesa", "e_pacto", "He vuelto al Escondite. Seis platos. Me he sentado en el mío un rato. Nadie ha dicho nada, y se notaba.",
			"@escondite", "escondite pacto",
		],
		bajada = [
			"suceso", "Abajo", "@ascensor", "El ascensor es para doce. He bajado solo y pesaba igual. En la hoja de turnos bajan ciento trece y no sube nadie.",
			"@ascensor", "turno compania",
		],
		candil = [
			"lugar", "Luz en la mina", "@candil", "Queda gente. Han colgado candiles y discuten sobre la sopa. Me han mirado la lengua antes que la cara.",
			"@candil", "candil brigida",
		],
		veta = [
			"pista", "Está tibia", "@vetas",
			"He puesto la mano en la veta. Está tibia. No quiere nada ni sabe nada. Es una piedra con la que alguien hace negocio.", "alma", "veta",
		],
		lazo = [
			"nota", "La soga de Medina", "h_lazo",
			"Ahora llevo un lazo. Se agarra a los garfios del techo y a los tobillos de los vivos. En la Vereda Vieja, junto al Cruce, había garfios.", "soga",
			"escondite",
		],
		mascara = [
			"nota", "Respirar", "h_mascara",
			"La máscara del capataz huele a caucho y a otra persona. Con ella el gas no quema. Hay pasillos que he dejado atrás por el aire.", "gas", "",
		],
		reuel = [
			"pista", "Los cuadernos", "q_cuadernos", "He leído media página de Reuel. Sujeto 12, hora de la muerte. Debajo, otra hora. Debajo, otra.", "papel",
			"reuel m:cuadernos",
		],
		luna = [
			"suceso", "Le dije que sonó", "jefe_luna",
			"Luna picaba para que no bajaran a su hermano. Su hermano llevaba seis años en la pared de al lado. Le dije que había sonado el silbato.", "=luna",
			"luna turno",
		],
		villa = [
			"lugar", "Un pueblo de empresa", "@villa",
			"Farolas encendidas, bandera, escuela. Los niños cantan las provincias. Llevan seis años con las mismas provincias.", "@villa", "villa paz montero",
		],
		ninos = [
			"pista", "Treinta y uno", "escuela_hecho",
			"El alcalde firmó por treinta y un niños. El último de la lista llevaba su apellido. No sé qué habría firmado yo.", "=alcalde",
			"ninos montero m:escuela",
		],
		prieto = [
			"suceso", "Es la suya", "jefe_prieto",
			"Prieto miró mi firma y dijo la verdad: que lo parecía. Le faltaba la fecha. Se lo dijo a ellos y no se lo dijo a los nuestros.", "=prieto",
			"prieto contrato",
		],
		contrato = [
			"pista", "Mi letra", "%d_contrato",
			"He leído el contrato. Es mi letra. La erre, el rabo de la equis. Llevo un rato firmando en la tierra para ver si me acuerdo de haberlo hecho.",
			"papel", "contrato sexto",
		],
		ficha = [
			"nota", "Número 114", "k_ficha", "Una ficha de salida, de latón. Hicieron una sola y la guardaron. Para que nadie supiera que se podía salir.",
			"moneda", "ficha turno",
		],
		turno = [
			"suceso", "Pasar lista", "jefe_horror",
			"Ulloa los tenía a todos contados. Ha silbado el fin del turno. Volverán a levantarse si la mina sigue. Hoy, no.", "=horror", "ulloa turno",
		],
		mirada = [
			"nota", "Lo que otros recuerdan", "h_abismo",
			"Desde el Estómago veo cosas a medias. Con el Ojo Muerto abierto, algunas de esas cosas me sostienen el peso.", "ojo", "",
		],
		monjes = [
			"lugar", "Tierra Consagrada", "@catacumbas|@camposanto|@ermita",
			"He subido por el montacargas de los monjes. Aquí llevaban la cuenta de los muertos. Quiero ver la mía.", "@camposanto", "santavela",
		],
		clara = [
			"pista", "Tres cosas para una puerta", "~clara",
			"Para abrir la nave hacen falta una campana, un nombre y una hora. El libro lo tiene el prior. El prior tiene una campana por cabeza.", "=clara",
			"clara custodio m:historia",
		],
		campana = [
			"suceso", "La campana ciega", "f_campana", "No tiene cuerda. Se toca a tiros. He disparado, y muy lejos ha contestado una campana pequeña. Una vez.",
			"campana", "lujan m:historia",
		],
		nombre = [
			"suceso", "Mi nombre", "f_nombre",
			"Lo he leído. No lo escribo aquí. Con el nombre ha venido una niña medio dormida en una carreta. Tuve una hija. No se lo dije a los otros.", "=me",
			"sexto lucia",
		],
		hora = [
			"suceso", "Un minuto", "f_hora", "Las doce y uno. He arrancado seis clavos de una aguja que pesaba más que yo. En todo el valle se ha oído un paso.",
			"suceso", "relojes observatorio",
		],
		registro = [
			"pista", "La fecha no cabe", "f_registro",
			"Me enterraron el 28 de junio. El contrato es del 3 de julio. He hecho la cuenta con los dedos tres veces. Cinco días. No se firma desde ahí abajo.",
			"papel", "registro contrato lujan",
		],
		casa = [
			"lugar", "La casa de debajo", "@recibidor",
			"Bajo las oficinas hay una mansión con las luces puestas. Un mayordomo me ha preguntado a quién anunciaba. A nadie, he dicho. Lo ha apuntado.",
			"@recibidor", "crisanto ventura m:contratos",
		],
		ventura = [
			"suceso", "La caja vacía", "jefe_ventura",
			"Llevaba la caja fuerte en el cuerpo y la contaba cada día. Dentro no había nada. Había órdenes con su firma que él no había visto. Alguien firma por él.",
			"=ventura", "ventura compania falsario",
		],
		linde = [
			"lugar", "Una mujer a caballo", "~jinete", "En la linde hay una mujer de luto. Me ha mirado como se mira una factura. No ha disparado.", "=jinete",
			"rosaura linde",
		],
		silbato = [
			"nota", "El 12:06", "m_tren",
			"El tercer billete iba en blanco y me venía bien. El revisor lo ha guardado sin decir nada. Si silba el tren, no contesto.", "@tren", "revisor anden",
		],
		linea = [
			"lugar", "La vía que nadie usa", "@apeadero", "Detrás del Andén Cero hay otra vía. Solo viajan papeles. Llevan escolta. Yo no la llevé nunca.",
			"@apeadero", "linea benita",
		],
		grillo = [
			"suceso", "Cinco patas", "jefe_grillo",
			"Me preguntó si le había gustado el caballo. Le dije que durmió con él. No sé si es verdad. Ha sido lo mejor que he dicho en mi vida.", "=grillo",
			"grillo lucia",
		],
		direccion = [
			"lugar", "Dirección General", "@vestibulo", "Busqué al que nos había hecho esto y encontré un edificio. Todos son amables. Nadie se acuerda.",
			"@vestibulo", "direccion gestor",
		],
		libros = [
			"suceso", "Doce pesos", "f_libros",
			"No nos vendió nadie. Un reloj que empeñé yo y una firma que copió otro. Tengo que decírselo a los que quedan. Ellos cinco ya no quedan.",
			"@librosmayores", "pacto falsario reloj m:pacto",
		],
		posta = [
			"lugar", "Un cielo con color", "@posta", "Al otro lado de la linde hay sol. Me ha picado en las manos. Coyote sigue viva. No quiere decirme dónde.",
			"@posta", "coyote linde",
		],
		cain = [
			"gente", "El pequeño de los Pike", "~cain", "Busca a mi hija por dinero y le da vergüenza. Es más de lo que puedo decir de la mayoría.", "=cain",
			"pikes m:cain",
		],
		rosaura = [
			"suceso", "Había un sitio", "jefe_rosaura",
			"Rosaura pagó una plaza para su niña y la ocupó la mía. Yo no lo sabía. Lo he dicho en voz alta, solo, para ver cómo suena. Suena a poco.",
			"=rosaura", "rosaura lucia",
		],
		casalucia = [
			"lugar", "El tejado azul", "e_mesa",
			"Se fue hace nueve días. Dejó la mesa recogida y una nota. Quiere ver el mar. No se ha llevado nada mío porque no había nada mío.", "@cabana",
			"lucia coyote",
		],
		vado = [
			"suceso", "No cruzo", "f_vado",
			"La pierna deja de estar. Mientras haya mina, soy de la mina. Coyote no me ha dicho qué hacer. Se lo agradezco y la maldigo.", "@vado",
			"veta lucia desague",
		],
		carta = [
			"pista", "La dejé encima de la mesa", "e_carta",
			"Escribí a los cinco. Decía lo de Lucía, decía lo del reloj, decía que volvía a las cuatro. De esa carta aprendieron a hacer mi firma.", "papel",
			"falsario pacto",
		],
		falsario = [
			"suceso", "Con uve", "jefe_falsario",
			"No se acordaba. Quería corregirlo. Me ofreció otro papel. He pensado en ese hombre cada minuto que llevo de pie y él no había pensado en mí ninguno.",
			"=falsario", "falsario",
		],
		moneda = [
			"nota", "Una moneda al aire", "moneda_tirada",
			"He tirado una moneda y le he disparado y la bala ha ido donde ha querido. No sé qué he hecho. Me ha dado muchísimo gusto.", "moneda", "",
		],
		papeles = ["suceso", "El otro", "jefe_traidor", "Llevaba mi sombrero y no manchaba. Le he dicho cinco nombres. No los tenía.", "=traidor", "pacto contrato"],
		alba = [
			"suceso", "Agua", "fin_alba",
			"He abierto la compuerta. Los hornos se han apagado uno a uno, como quien va cerrando una casa. Noto la mano más ligera. No sé cuánto me queda. Voy hacia el este.",
			"@maestra", "humareda turno",
		],
		vigilia = [
			"suceso", "Mañana a las seis", "fin_vigilia",
			"He dejado la rueda como estaba. Tengo tiempo. Me lo he repetido hasta que ha sonado el silbato y me he levantado a la vez que ellos.", "@maestra",
			"humareda turno",
		],
	 }
	APUNTE_CLASES = { suceso = ["Sucesos", "suceso"], pista = ["Pistas", "lupa"], gente = ["Gente", "persona"], lugar = ["Lugares", "lugar"], nota = ["Notas", "pluma"] }
	MISION_CLASES = { principal = ["Principal", "estrella"], encargo = ["Encargos", "encargo"], caso = ["Investigaciones", "lupa"], suceso = ["Sucesos", "suceso"] }
	MISION_INFO = {
		historia = {
			k = "principal",
			ctx = "Seis hombres robaron una nómina para devolverla. A los seis los ahorcaron. A cinco les enseñaron un papel que decía que el sexto los había vendido.",
			who = "sexto cuervo ruelas luna prieto grillo",
		 },
		prologo = { k = "principal", ctx = "Seis hombres, una mesa y una carreta sin farol. Lo que pase esta noche no lo sabe nadie todavía.", who = "pacto lucia" },
		salcedo = {
			k = "encargo", ctx = "Los Salcedo venden vivos a la Compañía. Barragán los quiere fuera de su valle.", who = "barragan salcedo",
			out = [["salcedo_libre", "Dejaste marchar a Nacho."], ["salcedo_muerto", "Los dos hermanos están muertos."]],
		 },
		pozo = {
			k = "caso", ctx = "Remedios lleva seis años sirviendo copas encima del sitio donde desapareció su marido.", who = "remedios",
			out = [["pozo_verdad", "Le contaste la verdad."], ["pozo_mentira", "Le contaste una muerte mejor."]],
		 },
		caravana = { k = "encargo", ctx = "Una carreta salió hacia Última Agua hace seis años. El hermano de Baltasar iba dentro.", who = "baltasar" },
		dibujos = { k = "encargo", ctx = "A Nela se le volaron tres dibujos. Son de una amiga de cuando tenía ocho años.", who = "nela lucia" },
		campana = { k = "suceso", ctx = "En Seis Tumbas hay muertos que esperan tres toques de campana para acostarse otra vez.", who = "cipriano" },
		nombres = {
			k = "encargo", ctx = "Brígida quiere las chapas de fichar del turno. Con ellas se pueden decir los nombres en voz alta.", who = "brigida ulloa luna",
		 },
		cuadernos = {
			k = "caso", ctx = "Los originales de la Estación Siete siguen en la Cámara de Extracción. Con ellos alguien podría curar, o volver a empezar.",
			who = "reuel", out = [["cuadernos_dados", "Se los devolviste a Reuel."], ["cuadernos_quemados", "Los quemaste delante de él."]],
		 },
		mecha = { k = "encargo", ctx = "La prensa de la Trituradora no se ha parado en seis años. Chispa tiene una mecha y muchas ganas.", who = "chispa" },
		canario = { k = "encargo", ctx = "El canario de Hilario se quedó en la galería que se llenó de agua.", who = "hilario" },
		caza = { k = "encargo", ctx = "Fausto compra cabezas con nombre. La lista tiene cuatro.", who = "fausto" },
		confesiones = { k = "caso", ctx = "Tres muertos no se acuestan porque no han dicho lo suyo. Alguien tiene que escucharlos.", who = "virtudes horca" },
		duelo = { k = "suceso", ctx = "Tres sombreros colgados de un árbol seco y un cartel: uno a uno, sin testigos.", who = "" },
		hijos = {
			k = "caso", ctx = "La Compañía dio empleo a los tres hermanos de Casilda. Ninguno volvió a cenar.", who = "casilda ortega",
			out = [["marcas_arma", "Los llamasteis a casa."], ["marcas_enterradas", "Enterrasteis los hierros."]],
		 },
		jefecillos = { k = "encargo", ctx = "Cuatro capataces cobraban por lo que Fermín firmó. Él quiere que dejen de cobrar.", who = "fermin" },
		tren = {
			k = "suceso", ctx = "El 12:06 descarriló con tres billetes sin picar. El revisor no deja que nadie baje hasta que aparezcan.", who = "revisor",
			out = [["tren_sale", "El tren sale."], ["tren_roto", "El tren se queda donde está."]],
		 },
		escuela = {
			k = "caso", ctx = "Los niños de Villa Ventura no crecen. La maestra quiere saber quién lo firmó.", who = "paz montero reuel ninos",
			out = [["alcalde_fuera", "Montero dejó la alcaldía."], ["alcalde_firma", "Montero sigue en el cargo, con condiciones."]],
		 },
		cura = {
			k = "encargo", ctx = "En el Lazareto nadie termina de morirse. Sor Ángela conoce un remedio y le faltan tres cosas.", who = "angela",
			out = [["cura_uno", "El remedio fue para una sola cama."], ["cura_todos", "El remedio se repartió entre todos."]],
		 },
		relojes = {
			k = "encargo", ctx = "El relojero del monasterio perdió tres relojes. No andan, pero no están rotos.", who = "eusebio",
			out = [["relojes_dados", "Los relojes volvieron con sus dueños, con una nota."], ["relojes_celda", "Eusebio los cuida en su celda."]],
		 },
		anillo = {
			k = "encargo", ctx = "Mercedes tiró su anillo de boda al fondo de la mina. Quiere volver a verlo una vez, para estar segura.",
			who = "mercedes ortega", out = [["anillo_ortega", "El anillo fue a parar a los Ortega."], ["anillo_mercedes", "El anillo volvió a Mercedes."]],
		 },
		contratos = {
			k = "caso", ctx = "Don Evaristo sigue abajo, en su despacho, contando. En la última caja guarda los contratos de todos.",
			who = "ventura crisanto contable", out = [["contratos_quemados", "Los contratos ardieron."], ["contratos_guardado", "Guardaste los contratos."]],
		 },
		cartas = { k = "caso", ctx = "Entre mayo y junio de 1871 escribiste ocho cartas a Lucía. No echaste ninguna.", who = "lucia reloj" },
		pacto = { k = "caso", ctx = "Los cinco murieron creyendo otra cosa. Quedan los que los querían.", who = "paz contable brigida lujan" },
		cain = {
			k = "encargo", ctx = "El pequeño de los Pike cobra por buscar a Lucía y no le gusta oírse decirlo.", who = "pikes",
			out = [["cain_libre", "Se fue a buscar el mar."], ["cain_queda", "Se quedó con el sombrero de Jonás."]],
		 },
		jonas = { k = "suceso", ctx = "Jonás Pike nunca ha dejado un encargo a medias.", who = "pikes" },
		faroles = { k = "suceso", ctx = "El día del derrumbe se apagaron cuatro faroles de señales. Sin ellos el 12:06 no tiene vía.", who = "benita revisor" },
		firmas = {
			k = "caso", ctx = "Alguien ensayaba firmas ajenas en cartones. Una de ellas cerró una sala con una persona dentro.", who = "falsario reuel teodora",
		 },
		papeles = { k = "suceso", ctx = "Has leído todo lo que se escribió sobre ti. Alguien se lo ha creído hasta tener cuerpo.", who = "pacto contrato" },
	 }


