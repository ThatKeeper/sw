class_name MDataTextos
extends RefCounted
## Documentos y letreros. Cada documento: [título, zona, párrafos...]. El orden en el diario es el de este archivo.
## Los papeles de la Compañía llevan número, fecha y responsable; los de las personas, no.
# Procede de js/data/textos.js

static var DOCS
static var SIGNS
static var LEVERS


static func _arranca():
	DOCS = {
		d_lapida = [
			"Cinco lápidas y una", "polvo", "Cinco piedras juntas, tan pegadas que parecen una mesa. La sexta está a treinta pasos, sola, cuesta arriba.",
			"A la sexta le han rascado el nombre con una navaja, a conciencia. Debajo, con otra letra: «Este no. Este que se quede solo».",
		],
		d_soga = [
			"Albarán de soga", "polvo", "Compañía Ventura, Intendencia. 27 de junio de 1871. Cáñamo, seis varas. Concepto: «seis bajas».",
			"Al dorso: «Presupuestadas siete. Se ahorra una: la niña no ha aparecido».",
		],
		d_raices = [
			"Informe del agrimensor", "polvo",
			"No es un filón corriente. La veta sube hacia arriba, busca los sitios secos y mantiene caliente lo que toca. Un mulo muerto que quedó encima siguió dando vueltas a la noria hasta el jueves.",
			"Recomiendo no cavar. El señor Ventura me ha preguntado cuántos mulos.",
		],
		d_ascensor = [
			"Hoja de turnos", "entranas", "Turno 6, 7 de agosto de 1871. Bajan: 113. Suben: —",
			"En observaciones, con letra muy cuidada: «El turno no ha terminado. Descontar media jornada por retraso».",
		],
		d_estacion2 = [
			"Cuaderno de la Estación Siete, II", "entranas",
			"Mientras haya veta y haya faena, el difunto cumple. Si se le quita la herramienta, se queda quieto y mira. Si se le devuelve, sigue.",
			"Don Evaristo ha preguntado si cobran. Le he dicho que no lo piden. Ha dicho que entonces no entiende por qué no se ha hecho antes.",
		],
		d_extraccion = [
			"Expediente 6-S", "entranas",
			"Barrenero. Puntual. No bebe, no juega, no debe. Observación del oficial: «Hombre sin asidero. Un hombre que no debe nada es un problema de organización».",
			"Añadido el 20 de junio de 1871, con lápiz rojo: «Compra zapatos de niña. Talla veintinueve. Averiguar».",
		],
		d_barracones = [
			"Bajo un colchón", "entranas",
			"Seis de los nuestros le han quitado la nómina a la Compañía para devolvérnosla. Lo han dicho así: devolvérosla. Llevaba uno tanto tiempo sin oír esa palabra que no sabía qué cara poner.",
			"Si esto lo lee alguien: el dinero llegó. Lo repartió Nazario Luna, cama por cama, sin decir de quién venía.",
		],
		d_pozohondo = [
			"Placa de sondeo", "entranas", "PROFUNDIDAD: 1.113 varas. TEMPERATURA: la de un cuerpo. AGUA: ninguna.",
			"«Mantener seco. Con agua la veta se apaga y el personal se tumba.»",
		],
		d_criptaveta = [
			"Oración del minero", "entranas", "Señor del turno, que no se acabe la mecha. Señor del turno, que no se caiga el techo.",
			"Y si se cae, Señor del turno, que se caiga del todo. Que no nos dejen a medias.",
		],
		d_raiz = [
			"Lo que hay al fondo", "entranas", "He bajado hasta donde termina. Esperaba un demonio, o un ojo, o a Dios. No hay nadie.",
			"Es piedra. Lo digo por si alguien quiere echarle la culpa.",
		],
		d_capilla = [
			"Sermón que no se dijo", "consagrada",
			"«Hermanos: el jueves enterré a un hombre lejos de los otros, y os han dicho por qué. Lo que os han dicho está en un papel. Lo que yo sé, no.»",
			"Tachado de arriba abajo. Al margen: «Coyote tiene razón. Si hablo, la buscan».",
		],
		d_sala6 = [
			"Orden de sepultura", "consagrada",
			"Los nombrados Abel Cuervo, Tobías Ruelas, Nazario Luna, Eladio Prieto e Ismael Vera, juntos, por haberlo pedido.",
			"«El sexto, donde no moleste.» Y otra letra, la del cura: «El sexto, en alto y en seco. Que al menos no le entre agua».",
		],
		d_claustro = [
			"Capítulo del monasterio", "consagrada",
			"El prior ha vendido a la Compañía el libro de entierros. Dice que era un libro viejo y que el tejado costaba dinero. Hemos votado no preguntar más.",
			"Una semana después la Compañía pidió al prior que no comentara la venta. Le han puesto la campana por la cabeza. Era de nuestro propio campanario.",
		],
	 }
	SIGNS = {
		s_glosa = [
			"*Un libro encadenado al atril, abierto por una nota al margen.",
			"La nave se abre en la hora de difuntos y para quien venga con nombre. La hora la quitó la Compañía. Los nombres los compró el mes siguiente.",
			"Falta también que suene la campana. Nadie la toca, porque entonces habría que contar a quién se entierra.",
		],
		s_mover = [
			"*{KeyA} y {KeyD} para andar, {Space} para saltar. {ShiftLeft} es el quiebro: hacia donde pulses, incluso en el aire.",
			"*Debajo, con otra letra: «Salta antes de que el quiebro acabe y te llevas la carrera. En diagonal contra el suelo, más todavía».",
		],
		s_disparo = ["*{Mouse0} dispara. {KeyF} golpea con el arma. Si golpeas una bala enemiga en el momento justo, se la devuelves."],
		s_recarga = [
			"*{KeyR} abre el tambor. {KeyE} tira los casquillos. {Mouse2} mete una bala. {KeyR} cierra.",
			"*Cuando la aguja cruza la franja dorada, la bala entra fina: pega más y atraviesa.",
		],
		s_plataforma = ["*{KeyS} te deja caer de una plataforma. Los barriles revientan. La campana llama."],
		s_ojo = [
			"*OJO MUERTO. Con {KeyV} el mundo se frena. Dispara sobre cada blanco y vuelve a pulsar {KeyV}: el arma los cobra todos.",
			"*El ojo se llena matando, acertando a la cabeza, devolviendo balas y ejecutando.",
			"*{KeyG} bebe de la petaca. Beber lleva su tiempo y te clava al suelo: busca un hueco. Se rellena al descansar.",
		],
		s_cruce = [
			"*AL ESTE, Última Agua. AL SUR, nada bueno. ARRIBA, la horca. {KeyM} abre el mapa y {KeyJ} el cuaderno.",
			"*Debajo, a navaja: «Al oeste no hay nada. No busquéis».",
		],
		s_pozo = ["*«Se ruega no tirar monedas. Alguien las devuelve.»"],
		s_canon = ["*CAÑÓN ROJO. Al este, el campamento de los Colgados. Al fondo, la caravana y el Patíbulo. La grieta baja más de lo que parece."],
		s_cardenal = ["*Puerta Cardenal. El cerrojo está del otro lado."],
		s_eco = ["*Una reja en el suelo. El aire que sube huele a pólvora vieja y a carburo. Se abre desde abajo."],
		s_puente = ["*La pasarela del Patíbulo está recogida. Los Colgados la manejan desde su campamento, al norte."],
		s_ascensor = ["*ASCENSOR DE LA COMPAÑÍA. Capacidad: 12 hombres. Debajo: «24 si no respiran»."],
		s_anden = ["*Andén Cero, al este. El raíl está limpio y brillante. Es la única vía de la comarca que se usa."],
		s_linea = [
			"*LA LÍNEA MUERTA. SERVICIO INTERNO. Solo personal de Dirección.",
			{
				"if": "f_registro", "then": ["*La verja está abierta. Han venido a buscarte y han dejado el cartel puesto."],
				"else": ["*La verja está cerrada con el sello de la Compañía. Por aquí salen los papeles, no la gente."],
			},
		],
		s_pozo_maestro = ["*Pozo Maestro. Los garfios del techo sostenían las jaulas. Con una buena soga podrían sostenerte a ti."],
		s_lazo = ["*Los garfios suben hasta la segunda galería. {KeyC} lanza el lazo."],
		s_gas = ["*PELIGRO: GAS DE VETA. Máscara obligatoria para el personal vivo. Las guarda el capataz, en los Barracones."],
		s_extraccion = ["*Compuerta de la veta. La abre el picador de servicio, en El Tajo. Se baja por la chimenea, al este."],
		s_veta = ["*La reja se abre cuando corre la veta. La compuerta está en El Tajo, más allá de la Estación Siete."],
		s_catacumbas = ["*Hacia el norte, el camposanto. Hacia el este, los huesos. Las plataformas de luz solo aguantan mientras las mira un ojo muerto ({KeyV})."],
		s_sello = ["*Una tapia de sillería, maciza. Entre las juntas se cuela luz. Haría falta algo que atravesara la piedra."],
		s_camposanto = ["*Camposanto Alto. Al este, la ermita. Al oeste, el bosque y la Puerta Cardenal."],
		s_claustro = ["*Claustro de Santa Vela. Al este, el scriptorium y la nave. Arriba, la campana ciega."],
		s_rojo = [
			"*LA LINDE ROJA. Aquí termina la propiedad de la Compañía Ventura.",
			{
				"if": "f_libros", "then": ["*La verja está abierta y hay huellas de cuatro caballos. Uno va cojo."],
				"else": ["*La verja está cerrada. Al otro lado hay luz de otro color. No es humo."],
			},
		],
	 }
	LEVERS = {
		f_puente = "La pasarela del Patíbulo ha bajado", f_eco = "Lejos, una reja del suelo se ha abierto", f_estacion = "La compuerta del este está abierta",
		f_veta = "La veta corre: dos rejas se han abierto", f_cardenal = "La Puerta Cardenal está abierta: hay atajo al cementerio",
	 }


