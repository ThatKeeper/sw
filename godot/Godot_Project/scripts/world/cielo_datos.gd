class_name MCampaignCielo
extends RefCounted
## EL CIELO. La hora corre sola (un día entero son 28 minutos de juego) y cada zona tiene su tiempo. A oscuras te ven peor y se levanta
## quien de día no puede; la lluvia borra los pasos y saca huellas del barro; la polvareda ciega a todos por igual. Bajo techo no cambia nada.
# Procede de js/campaign/cielo.js

# SEÑALES DEL CIELO. Cosas que solo se ven a cierta hora o con cierto tiempo. No hacen falta para nada: por eso están.
static var SENALES
static var TIEMPO


static func _arranca():
	Cielo._arranca()
	SENALES = {
		z_fuegos = {
			"room": "cementerio", "at": "50 15", "when": "noche", "art": "alma", "label": "Mirar las luces", "name": "Fuegos fatuos",
			"hint": "De noche, donde la frontera entierra a los suyos.",
			"txt": [
				"*Cinco luces pequeñas a la altura de la rodilla. Dan vueltas alrededor de un sitio donde no hay nada.",
				"*Te acercas y se apartan para hacerte hueco. Ahora son seis y una eres tú.",
			],
		},
		z_farol = {
			"room": "caravana", "at": "14 15", "when": "noche", "art": "farol", "label": "Coger el farol", "name": "El farol de la carreta",
			"hint": "De noche, donde una carreta no llegó.",
			"txt": [
				"*Un farol encendido en una carreta volcada hace años. Dentro no hay vela ni aceite.", ">¿Quién te enciende?",
				"*Se apaga. Era de mala educación preguntar.",
			],
		},
		z_sombra = {
			"room": "patibulo", "at": "24 15", "when": "tarde", "art": "brillo", "label": "Mirar la sombra", "name": "La sombra del patíbulo",
			"hint": "Al caer la tarde, bajo las sogas.",
			"txt": ["*El sol bajo alarga las sombras de las sogas por la tarima. Las cuentas.", "*En la viga hay cinco. En el suelo, seis."],
		},
		z_gallo = {
			"room": "ultima", "at": "44 15", "when": "alba", "art": "canario", "label": "Escuchar al gallo", "name": "El gallo de Última Agua",
			"hint": "Al amanecer, en el pueblo.",
			"txt": [
				"*Un gallo flaco subido a un cubo. Abre el pico y le sale el silbato del primer turno, clavado.",
				"*Alguien, en una casa, contesta «presente» sin despertarse.",
			],
		},
		z_roderas = {
			"room": "cruce", "at": "26 33", "when": "lluvia", "art": "chapa", "label": "Seguir las roderas", "name": "Las roderas del 24 de junio",
			"hint": "Cuando llueve, en un cruce de caminos.",
			"txt": [
				"*La lluvia ha sacado dos roderas del barro viejo. Una rueda tiene una mella: deja una muesca cada seis palmos.", ">Ésta la conozco. Iba sin farol.",
				"*Hacia el este, limpias. Hacia el oeste, con otras ocho encima. Los que venían detrás.",
			],
		},
		z_barro = {
			"room": "presa", "at": "20 33", "when": "lluvia", "art": "cuerpo", "label": "Mirar el barro", "name": "Lo que tapaba el cieno",
			"hint": "Cuando llueve, al pie de un muro que guarda agua.",
			"txt": [
				"*El agua se ha llevado una capa de cieno. Debajo hay un traje de la Compañía, vacío y bien abrochado.",
				"*En el bolsillo, un recibo: «Por no ver nada, tres pesos». Firmado sin nombre.",
			],
		},
		z_tinta = {
			"room": "claustro", "at": "20 33", "when": "lluvia", "art": "papel", "label": "Leer la pared", "name": "La pared del claustro",
			"hint": "Cuando llueve, entre las arcadas de Santa Vela.",
			"txt": [
				"*La cal se moja y se vuelve transparente. Debajo hay letra, de pared a pared. Son fechas de entierros.",
				"*Todas están repetidas. La segunda vez, con un día más.",
			],
		},
		z_botas = {
			"room": "canon", "at": "46 33", "when": "polvareda", "art": "cuerpo", "label": "Desenterrar", "name": "Las botas del cañón",
			"hint": "Con polvareda, en el fondo de un cañón.",
			"txt": [
				"*El viento ha comido medio metro de arena. Asoman dos botas nuevas, sin un solo paso dado.",
				"*En la suela, a navaja: «PARA CUANDO SALGAMOS». La letra es de Ruelas.",
			],
		},
		z_cartel = {
			"room": "bermejal", "at": "40 15", "when": "polvareda", "art": "libros", "label": "Quitarle el polvo", "name": "Un cartel de antes",
			"hint": "Con polvareda, en tierra roja.",
			"txt": [
				"*Un letrero tumbado que el viento destapa y tapa. Lo sujetas con la bota.",
				"*«AGUA. SÍRVASE». No pone precio. Tardas un rato en entender lo raro que es.",
			],
		},
		z_fila = {
			"room": "camposanto", "at": "66 15", "when": "niebla", "art": "alma", "label": "Quedarse quieto", "name": "La fila del camposanto",
			"hint": "Con niebla, en el cementerio alto.",
			"txt": [
				"*Pasan en fila, con la herramienta al hombro, sin hacer ruido. Los cuentas por costumbre. Ciento trece.",
				"*El último lleva la mano hacia atrás, como si tirase de alguien. Al pasar te mira y encoge los hombros.",
			],
		},
		z_eco = {
			"room": "acantilado", "at": "30 51", "when": "niebla", "art": "brillo", "label": "Gritar", "name": "El eco del acantilado",
			"hint": "Con niebla, al pie de una pared muy alta.",
			"txt": [">¡Eh!", "*La niebla tarda en contestar.", "*«¡Eh!», dice. Y luego, más bajo, con otra voz: «¿Quién va?»", ">Nadie.", "*«Ah, bueno»."],
		},
		z_vidrio = {
			"room": "tormenta", "at": "46 15", "when": "tormenta", "art": "brillo", "label": "Coger el vidrio", "name": "El rayo guardado",
			"hint": "En plena tormenta seca, donde se llama así.",
			"txt": [
				"*Un rayo ha caído en la arena y se ha quedado dentro. Es un tubo de vidrio retorcido, caliente, con forma de raíz.",
				"*Tiene la misma forma que la veta. Lo dejas donde está. Lo piensas mejor y te lo llevas.",
			],
		},
	 }
	_paso_16046()
	# De noche los vecinos se recogen, y donde se recogen es en la cantina
	if not MDataHistoria.EXTRAS.get("cantina") != null:
		MDataHistoria.EXTRAS.cantina = []
	MDataHistoria.EXTRAS.get("cantina").append({ cond = "noche&m_prologo", obj = "npc noctambulo 28 14" })
	MDataGente.NPC.noctambulo = {
		name = "Un noctámbulo", look = { coat = "gris", hat = "ala", beard = "larga" },
		say = [
			["lluvia", ["¿Llueve? Aquí dentro también, según dónde te sientes."]],
			[
				"",
				[
					"De día trabajo. De noche me acuerdo de que trabajo. Por eso vengo.",
					"Hay cosas que solo se ven a ciertas horas, forastero. El que madruga ve otras. Compara y verás.",
				],
			],
		],
	 }
	TIEMPO = {
		sepulturero = {
			lluvia = ["Con lluvia se cava mejor. Y se tapa peor."], noche = ["De noche suben más. No es que les guste: es que no les cuentan las horas."],
			polvareda = ["Este viento destapa tumbas. Me hace el trabajo al revés."], alba = ["Buenos días. Lo digo por decir algo."],
		 },
		nela = {
			lluvia = ["Si dibujas en el barro cuando llueve, se borra solo. No hay que arrepentirse."],
			noche = ["No se lo digas a Amparo, pero no tengo sueño. Es que los de las seis tumbas hacen ruido cuando se dan la vuelta."],
			polvareda = ["He metido arena en un bote. Es de hoy. Mañana será de ayer."],
			tarde = ["Mira qué sombra más larga tienes. Parece que se quiera ir sin ti."],
		 },
		barragan = {
			lluvia = ["Llueve y la gente saca los cubos. La Compañía ha pedido la lista de los cubos."],
			noche = ["De noche no respondo de los caminos. De día tampoco, pero se nota menos."], polvareda = ["Con este polvo no aciertan ni ellos. Aprovecha."],
		 },
		baltasar = {
			lluvia = ["Hoy no vendo agua. Entiéndame: hoy no la compra nadie."],
			noche = ["Está cerrado. Estoy abierto yo, pero la tienda está cerrada. Bueno, qué quiere."],
			polvareda = ["La polvareda la regalo. Llévese la que quiera."],
		 },
		cipriano = {
			lluvia = ["La lluvia no respeta fechas. Es lo único del valle que cae cuando quiere."],
			noche = ["Baja la voz. Hay gente durmiendo, y alguna despierta."],
		 },
		vecino1 = {
			lluvia = ["Agua del cielo. Gratis. Verás tú como le ponen nombre."], noche = ["Yo a estas horas no estoy aquí. Y tú tampoco me has visto."],
			alba = ["Silbato, café, silbato. En ese orden."],
		 },
		vecina2 = {
			lluvia = ["Nela está en la calle, ¿verdad? Mojándose. Contenta, ¿verdad?"],
			tarde = ["Cuando el sol se pone así de rojo mi madre decía que alguien había firmado algo."],
		 },
		coplero = { lluvia = ["Con lluvia la guitarra desafina. Yo también, así que vamos a juego."], noche = ["De noche salen mejor las tristes."] },
		remedios = {
			noche = ["De noche la cantina se llena de gente que no quiere dormir. Suelen tener motivos."],
			alba = ["O es muy tarde o es muy pronto. Te cobro lo mismo."],
		 },
		clara = {
			niebla = ["Con niebla no cierro la puerta. No vaya a ser que alguien la esté buscando."],
			lluvia = ["Las velas aguantan la lluvia. Lo que no aguantan es que se las mire mucho."], noche = ["De noche se ve cuántas faltan por encender."],
		 },
		velas = { niebla = ["La niebla me gasta la cera. No sé cómo lo hace."], noche = ["Una vela de noche vale por diez. Las cobro igual."] },
		coyote = {
			polvareda = ["La polvareda trae el sur. Hoy huele a pan. Hacía mucho."], noche = ["De noche oigo mejor. De día miro, y mirando se oye poco."],
			tormenta = ["No te pares debajo de nada alto. Tú eres lo más alto de aquí."],
		 },
		postera = {
			polvareda = ["Correo no hay. Hay arena, por si le sirve."], tormenta = ["Con tormenta la posta no sale. Sin tormenta tampoco: no quedan caballos."],
		 },
		sombra = { noche = ["A estas horas la oficina está abierta. La muerte no hace puente."] },
	 }


static func _paso_16046():
	for k in SENALES:
		var q = SENALES[k]
		MDataHistoria.SPOTS[k] = { label = q.get("label"), art = q.get("art"), script = k }
		if not MDataHistoria.EXTRAS.get(q.get("room")) != null:
			MDataHistoria.EXTRAS[q.get("room")] = []
		MDataHistoria.EXTRAS.get(q.get("room")).append({ cond = q.get("when") + "&!" + k + "&!prologo", obj = "spot " + k + " " + q.get("at") })
		var _f_do = func():
			Campana.pon(k)
			Campana.give("almas:12")
			var n = SENALES.keys().filter(func(z = null): return Campana.one(z)).size()
			var all = SENALES.keys().size()
			Interfaz.news("Señal del cielo", q.get("name"), JS.s(n) + " de " + JS.s(all))
			if n == all:
				Campana.give("ojo", "cielo")
				Juego.toast("El cielo ya no te esconde nada", "El Ojo Muerto guarda más almas")
			Logros.look()
		MDataHistoria.SCRIPTS[k] = q.get("txt") + [{ do = _f_do }]

