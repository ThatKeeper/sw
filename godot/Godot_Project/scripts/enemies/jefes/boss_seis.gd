class_name MBossSeis
extends RefCounted
## LOS DIEZ JEFES DE LA LEALTAD. Comparten un repertorio (Moves) y cada uno tiene su partitura (SCORE): qué sabe hacer en cada
## fase, a qué distancia y cuánto se queda descubierto después. El Falsario usa el repertorio de los demás: por eso está escrito así.
## might: cuánto más duelen los golpes mientras dura su pelea (lo aplica Player.hurt)
# Procede de js/boss-seis.js

static var TNT
static var INK
static var KNIFE
# SCORE[jefe] = { at: umbrales de fase, words: rótulos, near/far: distancia cómoda, dodge, set: [por fase: [movimiento, {números, min, max distancia}]] }
static var SCORE


static func _arranca():
	JS.asigna(MEnemies.KINDS, [{
		ruelas = {
			w = 13, h = 28, hp = 1700, might = 1, speed = 150, souls = 14, silver = 160, heavy = 1, boss = 1, human = 1, name = "Tobías Ruelas",
			guard = openGuard(1),
		 },
		luna = {
			w = 20, h = 36, hp = 2300, might = 1.1, speed = 74, souls = 16, silver = 160, heavy = 1, boss = 1, human = 1, name = "Nazario Luna",
			guard = openGuard(0.62, 1.7),
		 },
		prieto = {
			w = 13, h = 28, hp = 2300, might = 1.15, speed = 92, souls = 16, silver = 170, heavy = 1, boss = 1, human = 1, name = "Eladio Prieto",
			guard = openGuard(0.95),
		 },
		grillo = {
			w = 12, h = 25, hp = 2700, might = 1.2, speed = 196, souls = 18, silver = 0, heavy = 1, boss = 1, human = 1, name = "Ismael, el Grillo",
			guard = openGuard(1, 1.5),
		 },
		rosaura = {
			w = 15, h = 30, hp = 3200, might = 1.25, speed = 128, souls = 20, silver = 220, heavy = 1, boss = 1, human = 1, name = "Rosaura Vidal",
			guard = openGuard(0.9),
		 },
		jonas = {
			w = 18, h = 33, hp = 2800, might = 1.25, speed = 96, souls = 18, silver = 300, heavy = 1, boss = 1, human = 1, name = "Jonás Pike",
			guard = openGuard(0.8, 1.7),
		 },
		maquinista = {
			w = 22, h = 40, hp = 3400, might = 1.2, speed = 82, souls = 22, silver = 180, heavy = 1, boss = 1, undead = 0, name = "El Maquinista",
			guard = openGuard(0.6, 1.8),
		 },
		sujeto = {
			w = 20, h = 38, hp = 3600, might = 1.25, speed = 96, souls = 26, silver = 0, heavy = 1, boss = 1, name = "Sujeto Cero", guard = openGuard(0.75, 1.7),
		 },
		falsario = {
			w = 13, h = 27, hp = 5200, might = 1.45, speed = 120, souls = 34, silver = 0, heavy = 1, boss = 1, human = 1, name = "Cifuentes, el Falsario",
			guard = openGuard(0.85, 1.6),
		 },
		traidor = {
			w = 12, h = 27, hp = 4600, might = 1.5, speed = 172, souls = 30, silver = 6, heavy = 1, boss = 1, human = 1, name = "El Traidor",
			guard = openGuard(1, 1.5),
		 },
	 }])
	JS.asigna(MBosses.BOSSES, [{
		ruelas = { sub = "Lo que tenga gracia, arde", theme = "jefe_ruelas", flag = "jefe_ruelas", intro = "ruelas_intro", out = "ruelas_fin" },
		luna = { sub = "Cuida la compuerta. Nadie le ha dicho de quién", theme = "jefe_luna", flag = "jefe_luna", intro = "luna_intro", out = "luna_fin" },
		prieto = { sub = "Coteja, certifica y no duerme", theme = "jefe_prieto", flag = "jefe_prieto", intro = "prieto_intro", out = "prieto_fin" },
		grillo = { sub = "Diecisiete años, hace seis años", theme = "jefe_grillo", flag = "jefe_grillo", intro = "grillo_intro", out = "grillo_fin" },
		rosaura = { sub = "La Viuda. Había una plaza en aquella carreta", theme = "jefe_rosaura", flag = "jefe_rosaura", intro = "rosaura_intro", out = "rosaura_fin" },
		jonas = { sub = "No es personal", theme = "jefe1", flag = "jefe_jonas", intro = "jonas_intro", out = "jonas_fin" },
		maquinista = { sub = "El expreso de las doce", theme = "jefe_tren", flag = "jefe_maquinista", intro = "maquinista_intro", out = "maquinista_fin" },
		sujeto = { sub = "La primera voluntaria", theme = "jefe_sujeto", flag = "jefe_sujeto", intro = "sujeto_intro", out = "sujeto_fin" },
		falsario = { sub = "Oficial de segunda. Doce pesos por firma", theme = "jefe_falsario", flag = "jefe_falsario", intro = "falsario_intro", out = "falsario_fin" },
		traidor = { sub = "El Sexto que conocen todos", theme = "jefe_traidor", flag = "jefe_traidor", intro = "traidor_intro", out = "traidor_fin" },
	 }])
	Movimientos._arranca()
	TNT = { kind = "dyn", grav = 0.8, fuse = 1.25, bounce = 0.42, life = 4, dmg = 16 }
	INK = { kind = "tinta", home = 250, dmg = 11, life = 3 }
	KNIFE = { kind = "navaja", dmg = 12 }
	SCORE = {
		ruelas = {
			"at": [0.55], "words": [["MECHA CORTA", "«¿Te cuento otro?»"]], "near": 130, "far": 250, "dodge": 0.35,
			"set": [
				[
					["lob", { n = 2, gap = 0.22, w = 90, g = 0.8, tell = 0.45, p0 = "throw", p1 = "throw", shot = TNT }],
					["lob", { n = 3, gap = 0.16, w = 70, g = 0.8, tell = 0.6, rest = 0.9, p0 = "throw", p1 = "throw", shot = TNT }],
					["dash", {"v": 360, "time": 0.7, "drop": 1, "tell": 0.4, "rest": 0.8, "p0": "brace", "p1": "run", "max": 200}],
					["leap", {"tell": 0.25, "rest": 0.45, "p0": "crouch", "p1": "air", "max": 160}],
				],
				[
					["lob", { n = 5, gap = 0.12, w = 62, g = 0.8, tell = 0.55, rest = 1, p0 = "throw", p1 = "throw", shot = TNT }],
					["rain", { n = 8, gap = 0.17, w = 120, tell = 0.6, rest = 0.9, p0 = "scream", p1 = "scream", sfx = "whip", shot = JS.une([TNT, {"fuse": 1.1}]) }],
					["dash", { v = 400, time = 0.7, turns = 1, drop = 1, tell = 0.35, rest = 1, p0 = "brace", p1 = "run" }],
					[
						"leap",
						{
							"tell": 0.2, "rest": 0.4, "p0": "crouch", "p1": "air", "max": 170,
							"then": { k = "lob", n = 2, gap = 0.1, w = 60, g = 0.8, tell = 0.2, p0 = "throw", p1 = "throw", shot = TNT },
						},
					],
				],
			],
		},
		luna = {
			"at": [0.6, 0.28], "words": [["EL TURNO DE MATEO", "Pica más fuerte para que nadie tenga que cubrirlo"], ["SIN DESCANSO", "Ya no sabe parar"]],
			"near": 34, "far": 60,
			"set": [
				[
					["wave", {"n": 1, "tell": 0.62, "rest": 0.9, "p0": "slam", "p1": "slam2", "max": 190}],
					["cut", {"n": 2, "reach": 44, "dmg": 18, "tell": 0.5, "rest": 0.8, "max": 80}],
					["boom", {"n": 1, "gap": 0.1, "v": 400, "tell": 0.6, "rest": 1.5, "min": 110, "p0": "throw", "p1": "throw", "shot": { kind = "martillo", dmg = 17 }}],
					["leap", {"slam": 1, "up": 460, "tell": 0.45, "rest": 0.9, "min": 90, "p0": "crouch", "p1": "leap"}],
				],
				[
					["wave", {"n": 2, "tell": 0.58, "rest": 0.9, "p0": "slam", "p1": "slam2", "max": 220}],
					["cut", {"n": 3, "reach": 44, "dmg": 18, "tell": 0.45, "rest": 0.9, "max": 90}],
					["spikes", {"n": 11, "tell": 0.6, "rest": 0.8, "p0": "slam", "p1": "slam2", "min": 60}],
					["leap", { slam = 1, up = 460, tell = 0.4, rest = 0.8, p0 = "crouch", p1 = "leap" }],
					["boom", {"n": 2, "gap": 0.5, "v": 420, "tell": 0.5, "rest": 1.4, "min": 110, "p0": "throw", "p1": "throw", "shot": { kind = "martillo", dmg = 17 }}],
				],
				[
					["wave", { n = 4, gap = 0.36, v = 230, tell = 0.5, rest = 1.3, p0 = "slam", p1 = "slam2" }],
					["rain", { n = 10, gap = 0.13, w = 150, tell = 0.6, rest = 0.9, p0 = "slam", p1 = "slam2", sfx = "cava", shot = { kind = "brasa" } }],
					["spikes", { n = 12, both = 1, tell = 0.55, rest = 0.8, p0 = "slam", p1 = "slam2" }],
					[
						"leap",
						{
							slam = 1, up = 470, tell = 0.32, rest = 0.5, p0 = "crouch", p1 = "leap",
							then = { k = "wave", n = 2, tell = 0.35, rest = 1, p0 = "slam", p1 = "slam2" },
						 },
					],
				],
			],
		},
		prieto = {
			"at": [0.62, 0.3], "words": [["BORRÓN", "La tinta se levanta de la mesa"], ["COTEJO", "Firma, pasa, firma, pasa"]], "near": 110, "far": 230,
			"set": [
				[
					["shot", { n = 3, gap = 0.24, v = 190, spread = 0.5, tell = 0.55, rest = 0.7, p0 = "cast", p1 = "cast", sfx = "escupe", shot = INK }],
					[
						"blink",
						{
							tell = 0.22, cd = 0.1, p0 = "duck",
							then = { k = "fan", n = 5, spread = 0.2, v = 270, tell = 0.4, rest = 0.8, p0 = "cast", p1 = "cast", sfx = "pluma", shot = JS.une([KNIFE]) },
						 },
					],
					["rain", { n = 6, gap = 0.22, w = 70, tell = 0.5, rest = 0.7, p0 = "cast", p1 = "cast" }],
				],
				[
					["shot", { n = 5, gap = 0.18, v = 200, spread = 0.45, tell = 0.5, rest = 0.8, p0 = "cast", p1 = "cast", sfx = "escupe", shot = INK }],
					["pools", { n = 4, gap = 0.12, tell = 0.5, rest = 0.8, p0 = "throw", p1 = "throw" }],
					[
						"blink",
						{ tell = 0.2, cd = 0.1, p0 = "duck", then = { k = "ring", n = 10, tell = 0.45, rest = 0.9, p0 = "cast", p1 = "cast", shot = { kind = "tinta" } } },
					],
					["call", {"foe": "escribiente", "n": 1, "max": 2, "hp": 24, "tell": 0.7, "rest": 0.6, "p0": "scream", "p1": "scream"}],
				],
				[
					[
						"blink",
						{
							tell = 0.15, p0 = "duck",
							then = {
								k = "blink", tell = 0.12, p0 = "duck",
								then = { k = "fan", n = 7, spread = 0.17, v = 290, times = 2, tell = 0.38, rest = 1, p0 = "cast", p1 = "cast", sfx = "pluma", shot = JS.une([KNIFE]) },
							 },
						 },
					],
					["ring", { n = 12, times = 2, tell = 0.55, rest = 1, p0 = "cast", p1 = "cast", shot = { kind = "tinta" } }],
					["rain", { n = 12, gap = 0.12, w = 130, tell = 0.5, rest = 0.9, p0 = "cast", p1 = "cast" }],
					["shot", { n = 6, gap = 0.15, v = 210, spread = 0.4, tell = 0.45, rest = 0.9, p0 = "cast", p1 = "cast", sfx = "escupe", shot = INK }],
				],
			],
		},
		grillo = {
			"at": [0.66, 0.33], "words": [["LOS OCHO", "Los caballos de la cuadra se levantan todos a la vez"], ["A PELO", "Corre como quien no piensa volver"]],
			"near": 90, "far": 190, "dodge": 0.6,
			"set": [
				[
					["fan", { n = 3, spread = 0.16, v = 380, tell = 0.36, rest = 0.4, aimed = 1, p0 = "throw", p1 = "throw", sfx = "whip", shot = KNIFE }],
					["cut", {"n": 3, "v": 340, "reach": 28, "dmg": 11, "tell": 0.28, "rest": 0.6, "max": 110}],
					["leap", { up = 440, tell = 0.18, rest = 0.4, p0 = "crouch", p1 = "air", air = { n = 3, shot = JS.une([KNIFE]) } }],
					["boom", { n = 1, two = 1, gap = 0.1, tell = 0.4, rest = 0.7, p0 = "throw", p1 = "throw" }],
				],
				[
					["herd", { n = 2, tell = 0.7, rest = 0.6, p0 = "scream", p1 = "scream" }],
					["fan", { n = 5, spread = 0.14, v = 380, tell = 0.34, rest = 0.5, aimed = 1, p0 = "throw", p1 = "throw", sfx = "whip", shot = KNIFE }],
					["dash", { v = 460, time = 0.42, ghost = 1, dmg = 13, tell = 0.3, rest = 0.5, p0 = "brace", p1 = "run" }],
					["boom", { n = 2, two = 1, gap = 0.3, tell = 0.36, rest = 0.8, p0 = "throw", p1 = "throw" }],
				],
				[
					["herd", { n = 4, gap = 0.6, tell = 0.6, rest = 0.8, p0 = "scream", p1 = "scream" }],
					["dash", { v = 500, time = 0.4, turns = 2, ghost = 1, dmg = 13, tell = 0.28, rest = 0.9, p0 = "brace", p1 = "run" }],
					[
						"leap",
						{
							up = 460, tell = 0.14, rest = 0.2, p0 = "crouch", p1 = "air", air = { n = 5, shot = JS.une([KNIFE]) },
							then = { k = "cut", n = 3, v = 350, reach = 28, dmg = 11, tell = 0.24, rest = 0.8 },
						 },
					],
					["ring", { n = 10, v = 260, tell = 0.45, rest = 0.8, p0 = "crouch", p1 = "throw", sfx = "whip", shot = KNIFE }],
				],
			],
		},
		rosaura = {
			"at": [0.62, 0.3], "words": [["LUTO", "Los buitres la conocen"], ["UNA PLAZA", "«Había sitio»"]], "near": 170, "far": 300, "dodge": 0.3,
			"set": [
				[
					["shot", { n = 1, v = 640, aimed = 1, tell = 0.7, rest = 0.6, p0 = "aim", p1 = "aim", sfx = "fine", shot = { dmg = 20 } }],
					["shot", { n = 3, gap = 0.3, track = 1, v = 480, aimed = 1, tell = 0.55, rest = 0.7, p0 = "aim", p1 = "aim", shot = { dmg = 13 } }],
					["cut", {"n": 1, "v": 330, "reach": 48, "tell": 0.36, "rest": 0.6, "max": 90}],
					["dash", {"v": 390, "time": 0.6, "ghost": 1, "tell": 0.35, "rest": 0.5, "p0": "brace", "p1": "run", "max": 190}],
				],
				[
					["call", {"foe": "buitre", "n": 2, "max": 3, "tell": 0.7, "rest": 0.4, "p0": "scream", "p1": "scream"}],
					[
						"shot",
						{
							n = 1, v = 680, aimed = 1, tell = 0.55, rest = 0.1, p0 = "aim", p1 = "aim", sfx = "fine", shot = { dmg = 20 },
							then = { k = "shot", n = 1, v = 680, aimed = 1, tell = 0.45, rest = 0.7, p0 = "aim", p1 = "aim", sfx = "fine", shot = { dmg = 20 } },
						 },
					],
					["leap", { up = 440, tell = 0.24, rest = 0.4, p0 = "crouch", p1 = "air", air = { n = 3 } }],
					["fan", { n = 5, spread = 0.12, v = 400, aimed = 1, kick = 160, tell = 0.45, rest = 0.8, p0 = "aim", p1 = "aim", sfx = "escopeta" }],
				],
				[
					["herd", { n = 3, gap = 0.7, tell = 0.6, rest = 0.4, p0 = "scream", p1 = "scream" }],
					["rain", { n = 12, gap = 0.12, w = 140, tell = 0.55, rest = 0.8, p0 = "cast", p1 = "cast", sfx = "eshot", shot = { kind = "lead", vy = 120 } }],
					["shot", { n = 4, gap = 0.24, track = 1, v = 560, aimed = 1, tell = 0.5, rest = 1, p0 = "aim", p1 = "aim", sfx = "fine", shot = { dmg = 15 } }],
					["dash", { v = 460, time = 0.45, turns = 1, ghost = 1, tell = 0.3, rest = 0.6, p0 = "brace", p1 = "run" }],
				],
			],
		},
		jonas = {
			"at": [0.5], "words": [["CONTRATO CERRADO", "«Lo siento. No es personal. Lo repito porque es importante»"]], "near": 80, "far": 170,
			"set": [
				[
					["fan", { n = 5, spread = 0.11, v = 380, kick = 180, aimed = 1, tell = 0.52, rest = 0.9, p0 = "aim", p1 = "aim", sfx = "escopeta" }],
					["cut", {"n": 1, "v": 280, "reach": 36, "dmg": 18, "tell": 0.4, "rest": 0.6, "max": 74}],
					["lob", {"n": 1, "gap": 0.1, "g": 0.8, "tell": 0.45, "rest": 0.4, "p0": "throw", "p1": "throw", "min": 120, "shot": TNT}],
					["dash", {"v": 370, "time": 0.8, "crash": 1.6, "dmg": 19, "tell": 0.55, "rest": 0.7, "p0": "brace", "p1": "charge", "min": 100}],
				],
				[
					["fan", { n = 5, spread = 0.11, times = 2, v = 400, kick = 160, aimed = 1, tell = 0.48, rest = 1.1, p0 = "aim", p1 = "aim", sfx = "escopeta" }],
					["dash", { v = 420, time = 0.8, turns = 1, crash = 1.7, dmg = 19, tell = 0.45, rest = 0.7, p0 = "brace", p1 = "charge" }],
					["lob", { n = 3, gap = 0.14, w = 80, g = 0.8, tell = 0.45, rest = 0.6, p0 = "throw", p1 = "throw", shot = TNT }],
					[
						"leap",
						{
							slam = 1, tell = 0.34, rest = 0.7, p0 = "crouch", p1 = "air",
							then = { k = "fan", n = 7, spread = 0.13, v = 380, aimed = 1, tell = 0.3, rest = 1, p0 = "aim", p1 = "aim", sfx = "escopeta" },
						 },
					],
				],
			],
		},
		maquinista = {
			"at": [0.62, 0.3], "words": [["PRESIÓN", "La aguja pasa del rojo"], ["EXPRESO", "Sin paradas"]], "near": 60, "far": 140,
			"set": [
				[
					["dash", {"v": 420, "time": 1.2, "crash": 1.9, "dmg": 22, "tell": 0.8, "rest": 0.8, "p0": "brace", "p1": "charge", "min": 90}],
					["lob", { n = 5, gap = 0.12, w = 48, tell = 0.55, rest = 0.8, p0 = "throw", p1 = "throw", sfx = "escupe" }],
					["pillars", { n = 4, tell = 0.5, rest = 0.8, p0 = "cast", p1 = "cast" }],
					["cut", {"n": 1, "reach": 46, "dmg": 20, "tell": 0.5, "rest": 0.8, "max": 80}],
				],
				[
					["dash", { v = 460, time = 1.1, turns = 1, crash = 1.9, dmg = 22, tell = 0.7, rest = 0.8, p0 = "brace", p1 = "charge" }],
					["wave", { n = 2, tell = 0.55, rest = 0.8, p0 = "slam", p1 = "slam2" }],
					["rain", { n = 12, gap = 0.12, w = 130, tell = 0.5, rest = 0.8, p0 = "cast", p1 = "cast", sfx = "escupe", shot = { kind = "brasa" } }],
					["pillars", { n = 6, gap = 0.22, tell = 0.45, rest = 0.8, p0 = "cast", p1 = "cast" }],
				],
				[
					["dash", { v = 520, time = 1, turns = 3, crash = 2.1, dmg = 22, tell = 0.7, rest = 1.2, p0 = "brace", p1 = "charge" }],
					["lob", { n = 9, gap = 0.08, w = 40, tell = 0.5, rest = 0.8, p0 = "throw", p1 = "throw", sfx = "escupe" }],
					["pillars", { n = 8, gap = 0.19, tell = 0.4, rest = 0.9, p0 = "cast", p1 = "cast" }],
					["wave", { n = 3, v = 240, tell = 0.5, rest = 0.9, p0 = "slam", p1 = "slam2" }],
				],
			],
		},
		sujeto = {
			"at": [0.7, 0.4], "words": [["DÍAS MALOS", "La veta decide por ella"], ["¿HA CENADO?", "Ya no pregunta por su hijo. Lo llama"]], "near": 70,
			"far": 170,
			"set": [
				[
					["spikes", { n = 11, tell = 0.55, rest = 0.8, p0 = "slam", p1 = "slam2" }],
					["cut", {"n": 2, "reach": 58, "dmg": 17, "tell": 0.42, "rest": 0.7, "max": 100}],
					["pools", { n = 3, gap = 0.14, tell = 0.5, rest = 0.7, p0 = "throw", p1 = "throw" }],
					["ring", { n = 9, v = 150, tell = 0.6, rest = 0.8, p0 = "cast", p1 = "cast", shot = { kind = "" } }],
				],
				[
					["spikes", { n = 12, both = 1, tell = 0.5, rest = 0.8, p0 = "slam", p1 = "slam2" }],
					["blink", { tell = 0.25, p0 = "duck", cols = ["#633079", "#a363bb"], then = { k = "cut", n = 3, reach = 58, dmg = 16, tell = 0.34, rest = 0.9 } }],
					["call", {"foe": "damned", "n": 2, "max": 3, "tell": 0.7, "rest": 0.5, "p0": "scream", "p1": "scream"}],
					["ring", { n = 11, times = 2, v = 170, tell = 0.55, rest = 0.9, p0 = "cast", p1 = "cast", shot = { kind = "" } }],
				],
				[
					[
						"leap",
						{
							slam = 1, up = 480, tell = 0.3, rest = 0.2, p0 = "crouch", p1 = "air",
							then = { k = "spikes", n = 12, both = 1, tell = 0.4, rest = 1, p0 = "slam", p1 = "slam2" },
						 },
					],
					["ring", { n = 14, times = 3, gap = 0.45, v = 180, tell = 0.5, rest = 1.1, p0 = "scream", p1 = "scream", shot = { kind = "" } }],
					[
						"blink",
						{
							tell = 0.18, p0 = "duck", cols = ["#633079", "#a363bb"],
							then = { k = "blink", tell = 0.12, p0 = "duck", cols = ["#633079", "#a363bb"], then = { k = "cut", n = 3, reach = 60, dmg = 16, tell = 0.3, rest = 1 } },
						 },
					],
					["pools", { n = 6, gap = 0.1, tell = 0.45, rest = 0.8, p0 = "throw", p1 = "throw" }],
				],
			],
		},
		falsario = {
			"at": [0.7, 0.36], "words": [["POR PODER", "Firma con el nombre de los cinco"], ["CONFORME", "Ahora firma con el tuyo"]], "near": 120, "far": 240,
			"dodge": 0.2,
			"set": [
				[
					["shot", { n = 4, gap = 0.2, v = 190, spread = 0.5, tell = 0.5, rest = 0.8, p0 = "cast", p1 = "cast", sfx = "escupe", shot = INK }],
					["rain", { n = 8, gap = 0.18, w = 90, tell = 0.5, rest = 0.8, p0 = "cast", p1 = "cast" }],
					["call", {"foe": "escribiente", "n": 1, "max": 2, "hp": 30, "tell": 0.7, "rest": 0.6, "p0": "scream", "p1": "scream"}],
					["blink", { tell = 0.2, p0 = "duck", then = { k = "ring", n = 10, tell = 0.45, rest = 0.9, p0 = "cast", p1 = "cast", shot = { kind = "tinta" } } }],
				],
				[
					["fan", { word = "«Cuervo, A.»", n = 6, spread = 0.1, v = 360, aimed = 1, tell = 0.55, rest = 0.8, p0 = "aim", p1 = "aim" }],
					["lob", { word = "«Ruelas, T.»", n = 4, gap = 0.13, w = 70, g = 0.8, tell = 0.55, rest = 0.8, p0 = "throw", p1 = "throw", shot = TNT }],
					["wave", { word = "«Luna, N.»", n = 3, tell = 0.6, rest = 1, p0 = "slam", p1 = "slam2" }],
					[
						"shot",
						{ word = "«Prieto, E.»", n = 6, gap = 0.15, v = 210, spread = 0.4, tell = 0.5, rest = 0.8, p0 = "cast", p1 = "cast", sfx = "escupe", shot = INK },
					],
					["leap", { word = "«Ismael, s. a.»", up = 450, tell = 0.3, rest = 0.6, p0 = "crouch", p1 = "air", air = { n = 5, shot = JS.une([KNIFE]) } }],
				],
				[
					["shot", { word = "«Sexto»", n = 6, gap = 0.13, track = 1, v = 460, aimed = 1, tell = 0.5, rest = 0.9, p0 = "aim", p1 = "aim", shot = { dmg = 11 } }],
					[
						"dash",
						{
							v = 500, time = 0.32, turns = 2, ghost = 1, tell = 0.28, rest = 0.3, p0 = "brace", p1 = "run",
							then = { k = "fan", n = 7, spread = 0.1, v = 380, kick = 200, aimed = 1, tell = 0.34, rest = 1, p0 = "aim", p1 = "aim", sfx = "escopeta" },
						 },
					],
					["rain", { n = 16, gap = 0.1, w = 160, tell = 0.5, rest = 1, p0 = "cast", p1 = "cast" }],
					["ring", { n = 14, times = 2, tell = 0.5, rest = 1, p0 = "cast", p1 = "cast", shot = { kind = "tinta" } }],
					["blink", { tell = 0.15, p0 = "duck", then = { k = "wave", n = 2, v = 240, tell = 0.35, rest = 0.9, p0 = "slam", p1 = "slam2" } }],
				],
			],
		},
		traidor = {
			"at": [0.66, 0.33], "words": [["CONSTA", "Con fecha y testigo"], ["LO QUE DICEN DE TI", "Seis años de gente repitiendo lo mismo"]], "near": 100,
			"far": 210, "dodge": 0.7,
			"set": [
				[
					["shot", { n = 6, gap = 0.15, track = 1, v = 430, aimed = 1, tell = 0.42, rest = 0.8, p0 = "aim", p1 = "aim" }],
					[
						"fan",
						{"n": 6, "spread": 0.11, "v": 380, "kick": 210, "aimed": 1, "tell": 0.42, "rest": 0.8, "p0": "aim", "p1": "aim", "sfx": "escopeta", "max": 190},
					],
					["cut", {"n": 2, "v": 330, "reach": 32, "tell": 0.26, "rest": 0.4, "max": 80}],
					["shot", {"n": 1, "v": 720, "aimed": 1, "tell": 0.65, "rest": 0.7, "p0": "aim", "p1": "aim", "sfx": "fine", "min": 160, "shot": { dmg = 22 }}],
				],
				[
					["drink", { tell = 0.25, rest = 0.3, p0 = "duck", p1 = "reload" }],
					[
						"dash",
						{
							v = 480, time = 0.3, ghost = 1, dmg = 12, tell = 0.2, rest = 0.05, p0 = "brace", p1 = "run",
							then = {
								k = "fan", n = 6, spread = 0.11, times = 3, gap = 0.26, v = 390, kick = 130, aimed = 1, tell = 0.3, rest = 1.1, p0 = "aim", p1 = "aim",
								sfx = "escopeta",
							 },
						 },
					],
					["leap", { up = 440, tell = 0.16, rest = 0.4, p0 = "crouch", p1 = "air", air = { n = 4 } }],
					["shot", { n = 4, gap = 0.2, spread = 0.2, v = 480, aimed = 1, tell = 0.4, rest = 0.7, p0 = "aim", p1 = "aim" }],
				],
				[
					["shot", { n = 12, gap = 0.09, track = 1, v = 440, aimed = 1, tell = 0.5, rest = 1.2, p0 = "aim", p1 = "aim" }],
					[
						"shot",
						{
							n = 1, v = 760, aimed = 1, tell = 0.5, rest = 0.05, p0 = "aim", p1 = "aim", sfx = "fine", shot = { dmg = 22 },
							then = {
								k = "dash", v = 500, time = 0.3, ghost = 1, tell = 0.15, rest = 0.05, p0 = "brace", p1 = "run",
								then = { k = "cut", n = 3, v = 340, reach = 32, tell = 0.2, rest = 0.9 },
							 },
						 },
					],
					["drink", { tell = 0.25, rest = 0.3, p0 = "duck", p1 = "reload" }],
					["lob", { n = 3, gap = 0.12, w = 70, g = 0.8, tell = 0.4, rest = 0.6, p0 = "throw", p1 = "throw", shot = TNT }],
				],
			],
		},
	 }
	Seis._arranca()


static func openGuard(closed = 0.85, open = 1.6):
	if closed == null:
		closed = 0.85
	if open == null:
		open = 1.6
	var _f_name = func(e = null, n = null, o = null):
		var x = e.st == "open" or e.stun > 0
		return { n = JS.num(n) * (open if x else closed), clean = true, head = not o.get("melee") and not o.get("blast") and o.get("y", NAN) < e.y - e.h + 9 }
	return _f_name

