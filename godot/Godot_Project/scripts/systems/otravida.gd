class_name MCampaignOtravida
extends RefCounted
## OTRA VUELTA. Al acabar la historia, Sexto puede volver a tumbarse en la sexta tumba y salir otra vez con las armas puestas.
## Los muertos han tenido tiempo de cambiar de sitio, los jefes pelean con su versión brava y hay quien jura que ya te conoce.
## LOS VOTOS son lo que se promete no hacer, y lo que se recibe a cambio. Solo existen aquí.
# Procede de js/campaign/otravida.js

static var VOTOS
# Lo que llevan encima los muertos de otra vuelta: contorno de color y una mala costumbre
static var RASGOS
# Los que notan algo. Se dice una vez por vuelta, antes que cualquier otra cosa. «antes:x» es lo que pasó en la vuelta anterior.
static var ECOS


static func _arranca():
	VOTOS = [
		["seco", "Ley seca", "La petaca se queda vacía. Ni en las velas se llena.", "Tus golpes hacen un 35 % más de daño.", "petaca", "bronce"],
		["cristal", "Huesos de cristal", "La mitad de salud máxima.", "Tus golpes hacen un 50 % más de daño.", "herradura", "rojo"],
		["ciego", "Párpado cosido", "Sin Ojo Muerto.", "Un tiro en la cabeza vale un 60 % más, y los muertos se rinden antes.", "ojo", "violeta"],
		["espuela", "Espuelas colgadas", "El dash tarda el doble en volver.", "Cada muerto te lo devuelve entero, y corres más.", "bota", "bronce"],
		["pobreza", "Voto de pobreza", "Los muertos no llevan plata.", "Dejan el doble de almas.", "alma", "violeta"],
		["una", "Una sola palabra", "Solo puedes disparar el revólver.", "El revólver hace un 70 % más de daño.", "tambor", "acero"],
		["silencio", "Voto de silencio", "Nada en pantalla: ni salud, ni balas, ni avisos.", "Un 60 % más de almas y de plata.", "mano", "hueso"],
		["luto", "Luto riguroso", "Siempre es de noche.", "Te ven menos, y el primer golpe por sorpresa vale por tres.", "vela", "gris"],
		["mecha", "Mecha corta", "Todo el que muere, revienta. A ti también te toca.", "Las explosiones les hacen el doble de daño.", "fuego", "rojo"],
		["sangre", "Sangre por pólvora", "Las almas no te curan.", "Te cura pegar de cerca, y rematar te deja casi nuevo.", "cartucho", "rojo"],
		["deuda", "Pagaré a la muerte", "Si caes, pierdes toda la plata que lleves.", "Ganas el doble de plata.", "moneda", "bronce"],
		["jauria", "Jauría", "Los enemigos van un 25 % más deprisa.", "El estilo sube solo y cada muerto recarga una bala.", "calavera", "rojo"],
	]
	RASGOS = {
		mecha = {
			col = "#d9702c", name = "de mecha corta",
			die = func(e = null): Juego.shots.append({ kind = "dyn", x = e.x, y = e.y - 10, vx = 0, vy = -140, grav = 0.8, fuse = 0.75, bounce = 0.3, life = 3, dmg = 14 }),
		 },
		duro = { col = "#b9bab4", name = "de los duros", hp = 1.7 }, veloz = { col = "#f0c860", name = "con prisa", fast = 0.38, hp = 0.85 },
		doble = { col = "#a363bb", name = "mal enterrado", die = _MCampaignOtravida_RASGOS_doble_die },
		espina = { col = "#7a8f3a", name = "de mala sangre", die = _MCampaignOtravida_RASGOS_espina_die },
	 }
	Otra._arranca()
	MDataHistoria.SCRIPTS.otravuelta = [
		"*Tierra en la boca. Otra vez. Ya sabes a qué sabe.", "*La misma luna. La misma pala apoyada en la misma cruz. El mismo frío en los mismos dedos.",
		">Otra vez.", "*En la cadera pesa algo que aquella noche no estaba. Alguien se ha olvidado de quitártelo.", ">Bueno. Esta vez no pregunto quién soy.",
	]
	ECOS = {
		sepulturero = [
			"Buenas noches, Sexto.", "*No te ha preguntado el nombre.", ">¿Nos conocemos?",
			"No. Pero tengo esta tumba muy vista. Y a ti, saliendo de ella, también. No me hagas caso: duermo poco.",
		],
		nela = [
			"Tú ya me contaste un cuento. Uno muy largo.", ">No creo.", "Salía una niña con un reloj. Al final no sé qué pasaba, porque me dormí. ¿Me lo acabas?",
		],
		remedios = [
			"Lo de siempre, ¿no?", ">Es la primera vez que entro.", "*Remedios mira el vaso que acaba de servir. Es lo que habrías pedido.",
			"Pues se me ha ido la mano sola.",
		],
		barragan = [{
			"if": "antes:fin_alba",
			"then": [
				"Anoche soñé que se hacía de noche. Así, sin más. A su hora.", ">Eso pasa todos los días.",
				"Aquí no. Aquí llevamos años con el silbato en lugar del sol. Pero en el sueño se apagaba todo y nadie se asustaba.",
			],
			"else": ["Anoche soñé que alguien se quedaba abajo contando gente. Y le salía uno de más.", ">¿Quién?", "El que contaba."],
		}],
		tahur = ["Contigo no juego. Me ganaste ayer.", ">Ayer estaba muerto.", "Ya. Por eso digo que tienes suerte."],
		quiroga = ["Esa pieza la he montado yo.", ">Imposible.", "Forastero, uno conoce sus propios tornillos. Lo que no conozco es el día en que lo hice."],
		doctor = ["Usted tiene cicatrices más viejas que usted.", ">Me lo han dicho.", "Se lo he dicho yo. Creo."],
		perro = ["*Domingo te huele, da dos vueltas y se sienta en tu pie izquierdo. No lo hace con nadie. No lo había hecho nunca. Lo hace todas las veces."],
		brigida = [{
			"if": "antes:m_nombres",
			"then": [
				"Tengo la sensación de haber leído ya esa lista. En voz alta. Con todos delante.", ">¿Y qué pasaba?",
				"Que se sentaban. Uno por uno. Qué tontería, ¿verdad?",
			],
			"else": ["Alguien tendría que leer los nombres del Turno. Llevo tiempo pensando que ya era tarde y no sé por qué lo pienso."],
		}],
		chispa = ["¡Tú! Tú sabes hacer lo de tirar la dinamita y salir volando.", ">¿Quién te ha dicho eso?", "Nadie. Se te nota en las cejas."],
		octavio = [{
			"if": "antes:cuadernos_dados", "then": ["He empezado a escribir nombres en vez de números. No recuerdo haberlo decidido."],
			"else": ["Hay una página en mi cuaderno con mi letra. Pone: «Ya ha estado aquí». Tiene fecha de mañana."],
		}],
		salcedo = [{
			"if": "antes:salcedo_libre", "then": ["No sé por qué, pero contigo se me quitan las ganas de disparar. Es malísimo para el negocio."],
			"else": ["Oye. Una cosa rara. ¿Tú y yo hemos acabado mal alguna vez?", ">Todavía no.", "Vale. Vale. Es que he bajado la mano al verte y no me gusta."],
		}],
		cain = [{
			"if": "antes:cain_libre", "then": ["He soñado con dos caballos. En uno iba yo. No te digo quién iba en el otro porque no iba nadie, y era lo bueno."],
			"else": ["Si vienes a repetirlo, ahórratelo. No sé el qué. Pero ahórratelo."],
		}],
		clara = ["La última vez que vino, encendió una vela y no dijo por quién.", ">No había venido.", "Pues la vela está ahí. Y sigue encendida."],
		paz = ["Mis alumnos han dibujado hoy todos lo mismo. Un hombre saliendo de un agujero. Les he puesto un diez y me he ido a llorar al patio."],
		lujan = ["Hijo, yo te he enterrado.", ">Hace seis años.", "*Luján se queda callado un momento de más.", "Sí. Eso. Hace seis años."],
		coyote = [
			"Tú ya has dado esta vuelta.", ">…",
			"No pongas esa cara. Los coyotes también damos vueltas antes de tumbarnos. La diferencia es que nosotros luego dormimos.",
		],
		vecino1 = ["Ese de ahí es el que… No, nada. Que tiene cara de haber salvado algo. O de haberlo roto."],
		coplero = ["Tengo una copla sobre ti y no la he escrito yo. Le falta el final. Me da que cada vez es otro."],
		ciego = ["Pisas como quien ya sabe dónde está el escalón."],
	 }


static func _MCampaignOtravida_RASGOS_doble_die(e = null):
	# [id, nombre, lo que quita, lo que da, icono, tono]
	var q = Enemigo.new("wraith", e.x, e.y - 20, { alert = true, minion = true, hp = 16 })
	var _f = func():
		Juego.enemies.append(q)
		VFX.vanish(q)
	Juego.later(0.35, _f)

static func _MCampaignOtravida_RASGOS_espina_die(e = null):
	for i in 7:
		var a = PI + i * PI / 6.0
		Juego.shots.append({ kind = "acid", x = e.x + cos(a) * 8, y = e.y - 16 + sin(a) * 8, vx = cos(a) * 150, vy = sin(a) * 190, grav = 0.4, life = 3, dmg = 9 })
	Sonido.play("escupe")

