class_name MCampaignGuinos
extends RefCounted
## GUIÑOS. Cosas que se han caído de otros juegos y han rodado hasta el valle. Son un gracias a quien los hizo: aquí solo se quedan un rato.
## [id, sala, columna, fila, dibujo, cómo se llama aquí, de dónde viene (se dice en las muescas), texto, efecto]
# Procede de js/campaign/guinos.js

static var GUINOS
# PAÑUELOS. El rojo es el de siempre; los demás se ganan. [id, nombre, colores, de dónde sale]
static var PANUELOS


static func _arranca():
	GUINOS = [
		[
			"mascara", "claustro", 14, 33, "g_mascara", "Mirar la máscara", "Hollow Knight",
			[
				"*Una máscara blanca, pequeña, con dos cuernos y dos agujeros por ojos. Detrás no hay nadie. Delante tampoco.",
				"*Al lado hay un banco de hierro que no pega con nada. Te sientas. Se está mejor de lo que debería.", ">Quien te llevara bajó más que yo.",
			],
			_MCampaignGuinos_GUINOS,
		],
		[
			"fresa", "acantilado", 47, 33, "g_fresa", "Coger la fresa", "Celeste",
			["*Una fresa con alas. Ha dejado que te acercaras porque has venido despacio.", "*Sabe a frío y a llegar arriba.", ">Respira. Otro escalón."],
			_MCampaignGuinos_GUINOS_2,
		],
		[
			"cuello", "catacumbas", 26, 15, "g_cuello", "Examinar el cuerpo", "Dead Cells",
			[
				"*Un preso sin cabeza. Donde debería estar, arde una llama verde muy pequeña.",
				"*Te oye llegar. Se encoge de hombros, se levanta, hace un gesto feísimo con la mano y se va por donde ibas a ir tú.",
				"*Vuelve a los dos segundos. Está otra vez en el suelo, en el mismo sitio, con otra ropa.", ">Te entiendo.",
			],
		],
		[
			"hojas", "bosque", 20, 15, "g_estrella", "Tocar la luz", "Undertale",
			[
				"*El crujido de las hojas secas te llena de determinación.",
				"*Salud recuperada. Un perro blanco pequeño se ha llevado algo tuyo. No sabrías decir el qué.",
			],
			_MCampaignGuinos_GUINOS_3,
		],
		[
			"pala", "cementerio", 40, 15, "g_pala", "Coger la pala", "Shovel Knight",
			[
				"*Una pala azul con empuñadura de caballero, clavada en un montón de tierra que brilla.",
				"*Das un golpe. Salen joyas. Das otro. Salen más. Por algún motivo te apetece rebotar encima.", ">Por la palería.",
			],
			func(): return Campana.give("plata:45"),
		],
		[
			"taza", "cantina", 22, 14, "g_taza", "Mirar la taza", "Cuphead",
			[
				"*Una taza de porcelana con una pajita a rayas y un pantalón corto pintado. Está de pie ella sola.",
				"@remedios|Ésa la dejó en prenda uno que jugó a los dados con el diablo. Perdió. Venía con un hermano.",
				"*La taza levanta un dedo, te apunta y hace «pium».",
			],
		],
		[
			"chirivia", "rancho", 40, 15, "g_chirivia", "Abrir el paquete", "Stardew Valley",
			[
				"*Un paquete con lazo en medio del campo seco. Dentro hay quince semillas de chirivía y una nota.",
				"*«Para que empieces. — El alcalde». Este rancho no ha tenido alcalde nunca.",
				"*Plantas una. A la mañana siguiente seguirá sin haber nada, pero te acuestas a las dos de la madrugada con la sensación de haber hecho mucho.",
			],
		],
		[
			"cuenco", "puente", 12, 15, "g_cuenco", "Leer el cuenco", "Hades",
			[
				"*Un cuenco de perro con tres nombres grabados, uno al lado del otro. Los tres para el mismo perro.",
				"*Junto al cuenco, una espada roja apoyada. En la hoja: «No hay salida». Debajo, otra letra: «Ya veremos».",
				">Morir, volver a casa y discutir con la familia. Lo de volver a casa debe de estar bien.",
			],
		],
		[
			"capirote", "puerta", 20, 15, "g_capirote", "Tocar el capirote", "Blasphemous",
			[
				"*Un casco de hierro acabado en punta, retorcido como una espina. Pesa lo que pesa una culpa, que es más de lo que pesa un casco.",
				"*Dentro hay sangre. Recogida con cuidado, como para volver a ponérsela.", ">Penitente. Y callado. Nos habríamos llevado bien.",
			],
		],
		[
			"comodin", "casona", 9, 15, "g_comodin", "Dar la vuelta a la carta", "Balatro",
			[
				"*Un comodín sonriente. No es de esta baraja. No es de ninguna baraja.",
				"*Al darle la vuelta tiembla un poco y tu bolsa pesa más. Lo haces otra vez. Pesa más todavía.",
				"*Al cuarto intento se ríe y se queda quieto. Hay que saber cuándo ha acabado una ciega.",
			],
			func(): return Campana.give("plata:44"),
		],
		[
			"idolo", "tuneles", 37, 15, "g_idolo", "Coger el ídolo", "Spelunky",
			[
				"*Un ídolo de oro en un altar, solo, en el centro de una sala vacía. Lo pesas con la mano. Miras el techo. Miras el suelo.", ">No.", "*Lo coges.",
				"*Muy arriba, algo grande y redondo empieza a rodar.",
			],
			_MCampaignGuinos_GUINOS_4,
		],
		[
			"sello", "posta", 12, 15, "g_sello", "Mirar los papeles", "Papers, Please",
			[
				"*Un tampón, un libro de normas y una cola de huellas que llega hasta la puerta. No hay nadie en la cola.",
				"*Un pasaporte abierto: la foto no coincide con el peso. En rojo: DENEGADO. Debajo, a lápiz, muy pequeño: «lo siento».",
				"*Hoy han cambiado las normas. Lo pone en el libro. Mañana también.",
			],
		],
		[
			"nube", "mirador", 48, 15, "g_nube", "Sentarse al fuego", "Outer Wilds",
			[
				"*Una hoguera pequeña con un palo al lado. En la punta del palo hay una nube blanca y dulce. La tuestas.",
				"*Muy lejos, alguien toca un banjo. Más lejos, otro le contesta con una armónica. Miras el cielo por si acaso.",
				"*Tienes la impresión de que quedan veintidós minutos. No sabes para qué.",
			],
			_MCampaignGuinos_GUINOS_5,
		],
		[
			"armino", "casapike", 11, 15, "g_armino", "Levantar la carta", "Inscryption",
			[
				"*Una carta con un armiño. Levantas una esquina.", "*«Mal jugado», dice el armiño, sin mover la boca.", ">¿Qué juego?",
				"*«Ya lo sabrás. Si te ofrece un cuchillo, no lo cojas». El viejo Pike tose, y la carta vuelve a ser una carta.",
			],
		],
		[
			"ajo", "ermita", 7, 15, "g_ajo", "Coger la ristra", "Vampire Survivors",
			["*Una ristra de ajos. Te la cuelgas del cuello. A tu alrededor, a un palmo del suelo, el aire se pone de pie.", ">Solo tengo que andar."],
			_MCampaignGuinos_GUINOS_6,
		],
		[
			"balarma", "armeria", 9, 15, "g_balarma", "Coger el arma", "Enter the Gungeon",
			[
				"*Una pistola con forma de bala. Dentro, en vez de balas, lleva pistolas más pequeñas.",
				"@quiroga|Eso me lo trajo un cura. O una presa. O un perro. Venían de una mazmorra y querían matar el pasado.", ">¿Y lo mataron?",
				"@quiroga|No han vuelto a quejarse. O sí, y no nos acordamos.",
			],
		],
		[
			"gallo", "vereda", 8, 15, "g_gallo", "Coger la máscara", "Hotline Miami",
			[
				"*Una máscara de gallo, de goma. En algún sitio suena un teléfono. Aquí no hay teléfonos.",
				"*La máscara te mira. «¿Te gusta hacer daño a los demás?»", ">Me pagaban doce pesos.", "*«No te he preguntado eso».",
			],
		],
		[
			"corbata", "desvan", 14, 15, "g_corbata", "Descolgar la corbata", "Disco Elysium",
			[
				"*Una corbata horrible, colgada de una viga. Da vueltas despacio, aunque no hay viento.",
				"*«Bratan», dice la corbata. «Hoy tampoco te acuerdas de quién eres, ¿eh? Mejor. Bebe algo».", ">Me acuerdo.",
				"*«Eso dices siempre». Un silencio. «Alguien, en algún sitio, sigue queriendo que te vaya bien. No soy yo, que conste».",
			],
		],
	]
	Guinos._arranca()
	_paso_14091()
	PANUELOS = [
		["rojo", "El de siempre", [MArtPalette.PAL.crimson[2], MArtPalette.PAL.crimson[4]], ""],
		["oro", "Paño de oro", ["#a8701c", "#ffd060"], "El Panteón de Seis Tumbas"],
		["blanco", "Paño de amanecer", ["#9a8f78", "#f2e6c4"], "Las ocho salas de maña"],
		["verde", "Paño del pueblo", ["#3f5a26", "#8fb04a"], "Un pueblo donde había seis tumbas"],
		["rosa", "Paño de montaña", ["#a83a5a", "#ff8fa0"], "Una fresa con paciencia"],
		["azul", "Paño del cielo", ["#2c4a78", "#7ab0e0"], "Todas las señales del cielo"],
		["violeta", "Paño de vuelta", [MArtPalette.PAL.violet[2], MArtPalette.PAL.violet[4]], "Volver a tumbarse"],
		["negro", "Paño de luto", ["#1c1a24", "#4a4658"], "Acabar una vuelta con tres votos"],
	]
	Panuelos._arranca()


static func _paso_14091():
	for _d in GUINOS:
		var id = JS.at(_d, 0)
		var room = JS.at(_d, 1)
		var c = JS.at(_d, 2)
		var r = JS.at(_d, 3)
		var art = JS.at(_d, 4)
		var label = JS.at(_d, 5)
		var de = JS.at(_d, 6)
		var txt = JS.at(_d, 7)
		var fx = JS.at(_d, 8)
		var k = "z_" + JS.s(id)
		MDataHistoria.SPOTS[k] = { label = label, art = art, script = k }
		if not MDataHistoria.EXTRAS.get(JS.k(room)) != null:
			MDataHistoria.EXTRAS[JS.k(room)] = []
		MDataHistoria.EXTRAS.get(JS.k(room)).append({ cond = "!guino:" + JS.s(id), obj = "spot " + k + " " + JS.s(c) + " " + JS.s(r) })
		var _f_do = func():
			Campana.S.get("flags")["guino:" + JS.s(id)] = true
			Campana.pon(k)
			if JS.t(fx):
				fx.call()
			var n = Guinos.got.size()
			Interfaz.news("Esto no es de aquí", de, JS.s(n) + " de " + JS.s(GUINOS.size()))
			Logros.did("guino", id)
			Logros.look()
		MDataHistoria.SCRIPTS[k] = JS.lista(txt) + [{ do = _f_do }]

static func _MCampaignGuinos_GUINOS():
	Juego.player.heal(999)
	Campana.save()

static func _MCampaignGuinos_GUINOS_2():
	Campana.S.get("flags")["panuelo:rosa"] = true

static func _MCampaignGuinos_GUINOS_3():
	Juego.player.heal(999)

static func _f():
	Juego.shake(8)
	Sonido.play("slam")
	for d in [-90, 90]:
		var _f = func():
			var e = Enemigo.new("coyote", MWorld.clamp(Juego.player.x + d, 40, MWorld.WORLD_W - 40), Juego.player.y, { alert = true, minion = true })
			Juego.enemies.append(e)
			VFX.vanish(e)
		Juego.later(0.5, _f)

static func _MCampaignGuinos_GUINOS_4():
	Campana.give("plata:60")
	Juego.later(0.6, _f)

static func _MCampaignGuinos_GUINOS_5():
	Juego.player.heal(999)

static func _MCampaignGuinos_GUINOS_6():
	Guinos.garlic = 45

