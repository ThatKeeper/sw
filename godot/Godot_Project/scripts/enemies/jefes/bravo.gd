class_name Bravo
extends RefCounted
## LOS JEFES BRAVOS. La versión que pelea en el Panteón y en Otra vuelta: avisan menos, descansan menos, saben cosas nuevas
## y, cuando les queda poco, dejan de guardarse nada. Se enciende con e.plus; sin ella nada de esto se nota.
# «Bravo» en js/bravos.js

static var HP = 1.25
static var MIGHT = 1.15
static var FURY = 0.2
# [nombre, subtítulo, rótulo de la última fase, frase, [movimientos que se suman], [última fase: solo para los diez de SCORE]]
static var LIST
static var scores = {}


static func _arranca():
	LIST = {
		cuervo = [
			"Abel Cuervo, sin soga", "Seis años perfeccionando el mismo disparo", "SIN CONTAR", "Ya no te dice cuántas le quedan",
			[
				["fan", { n = 5, spread = 0.13, v = 380, aimed = 1, times = 2, gap = 0.3, tell = 0.42, rest = 0.4, p0 = "aim", p1 = "aim" }],
				[
					"dash",
					{
						v = 470, time = 0.34, ghost = 1, dmg = 14, tell = 0.26, rest = 0.1, p0 = "wind", p1 = "lunge",
						then = { k = "shot", n = 1, v = 640, aimed = 1, tell = 0.36, rest = 0.5, p0 = "aim", p1 = "aim", sfx = "fine", shot = { dmg = 18 } },
					 },
				],
			],
		],
		horror = [
			"El Turno Entero", "Hoy no falta nadie", "DOBLE JORNADA", "Los ciento trece a la vez",
			[
				["ring", { n = 14, times = 2, v = 170, tell = 0.6, rest = 0.8, p0 = "scream", p1 = "scream", shot = { kind = "acid", h = 40 } }],
				["rain", { n = 10, gap = 0.16, w = 130, tell = 0.55, rest = 0.7, p0 = "scream", p1 = "scream", sfx = "cava", shot = { kind = "brasa" } }],
				["herd", { n = 2, gap = 0.8, tell = 0.7, rest = 0.6, p0 = "scream", p1 = "scream" }],
			],
		],
		custodio = [
			"El Custodio, fuera de horas", "Ha dejado de apuntar", "MAITINES", "Todas las campanas son la misma",
			[
				["rain", { n = 12, gap = 0.13, w = 150, tell = 0.7, rest = 0.6, p0 = "cast", p1 = "cast", shot = { kind = "holy" } }],
				["wave", { n = 2, gap = 0.45, v = 230, tell = 0.7, rest = 0.6, p0 = "cast", p1 = "cast" }],
				["ring", { n = 16, times = 2, gap = 0.5, v = 150, tell = 0.75, rest = 0.8, p0 = "toll", p1 = "toll", shot = { kind = "holy", h = 50, d = 20 } }],
			],
		],
		ventura = [
			"Evaristo Ventura, con intereses", "Lo tuyo también era suyo", "EMBARGO GENERAL", "Se lo lleva todo. A ti también",
			[
				["rain", { n = 14, gap = 0.1, w = 150, tell = 0.6, rest = 0.9, p0 = "cast", p1 = "cast", sfx = "moneda", shot = { kind = "coin" } }],
				["pillars", { n = 5, gap = 0.24, tell = 0.6, rest = 0.9, p0 = "cast", p1 = "cast" }],
				[
					"fan", { n = 7, spread = 0.2, v = 250, tell = 0.6, rest = 0.9, p0 = "throw", p1 = "throw", sfx = "moneda", shot = { kind = "coin", h = 40, d = 22 } },
				],
			],
		],
		ruelas = [
			"Tobías Ruelas, con mecha nueva", "El chiste era largo", "EL FINAL DEL CHISTE", "«Y entonces va el barrenero y dice: ¡bum!»",
			[[
				"rain",
				{ n = 10, gap = 0.13, w = 150, tell = 0.5, rest = 0.6, p0 = "scream", p1 = "scream", sfx = "whip", shot = JS.une([MBossSeis.TNT, {"fuse": 1}]) },
			]],
			[
				["dash", { v = 440, time = 0.6, turns = 2, drop = 1, tell = 0.3, rest = 0.6, p0 = "brace", p1 = "run" }],
				["lob", { n = 8, gap = 0.09, w = 54, g = 0.8, tell = 0.45, rest = 0.8, p0 = "throw", p1 = "throw", shot = MBossSeis.TNT }],
				[
					"leap",
					{
						slam = 1, up = 460, tell = 0.2, rest = 0.1, p0 = "crouch", p1 = "air",
						then = { k = "ring", n = 8, v = 200, tell = 0.3, rest = 0.8, p0 = "scream", p1 = "scream", sfx = "whip", shot = { kind = "brasa" } },
					 },
				],
			],
		],
		luna = [
			"Nazario Luna, turno doble", "Pica por él y por su hermano", "LOS DOS PICOS", "El de Mateo también pesa",
			[["boom", {"n": 3, "gap": 0.34, "v": 430, "tell": 0.5, "rest": 0.9, "min": 90, "p0": "throw", "p1": "throw", "shot": { kind = "martillo", dmg = 17 }}]],
			[
				[
					"leap",
					{
						slam = 1, up = 480, tell = 0.26, rest = 0.1, p0 = "crouch", p1 = "leap",
						then = {
							k = "leap", slam = 1, up = 480, tell = 0.2, rest = 0.1, p0 = "crouch", p1 = "leap",
							then = { k = "wave", n = 3, gap = 0.34, v = 240, tell = 0.3, rest = 1, p0 = "slam", p1 = "slam2" },
						 },
					 },
				],
				["pillars", { n = 7, gap = 0.2, tell = 0.45, rest = 0.8, p0 = "slam", p1 = "slam2" }],
			],
		],
		prieto = [
			"Eladio Prieto, por triplicado", "Original, copia y copia de la copia", "ACUSE DE RECIBO", "Firma aquí, aquí y aquí",
			[["pillars", { n = 5, gap = 0.22, tell = 0.45, rest = 0.6, p0 = "cast", p1 = "cast" }]],
			[
				[
					"blink",
					{
						tell = 0.12, p0 = "duck",
						then = {
							k = "ring", n = 14, tell = 0.3, rest = 0.1, p0 = "cast", p1 = "cast", shot = { kind = "tinta" },
							then = {
								k = "blink", tell = 0.12, p0 = "duck",
								then = {
									k = "fan", n = 9, spread = 0.15, v = 300, times = 2, tell = 0.32, rest = 1, p0 = "cast", p1 = "cast", sfx = "pluma", shot = JS.une([MBossSeis.KNIFE]),
								 },
							 },
						 },
					 },
				],
				["shot", { n = 9, gap = 0.12, v = 215, spread = 0.4, tell = 0.4, rest = 0.9, p0 = "cast", p1 = "cast", sfx = "escupe", shot = MBossSeis.INK }],
			],
		],
		grillo = [
			"Ismael, que ya no es el Grillo", "Veintitrés años, por fin", "A CAMPO ABIERTO", "Nadie lo ha alcanzado nunca",
			[[
				"dash",
				{
					v = 520, time = 0.36, ghost = 1, dmg = 13, tell = 0.22, rest = 0.05, p0 = "brace", p1 = "run",
					then = { k = "fan", n = 5, spread = 0.16, v = 400, aimed = 1, tell = 0.24, rest = 0.5, p0 = "throw", p1 = "throw", sfx = "whip", shot = MBossSeis.KNIFE },
				 },
			]],
			[
				["herd", { n = 5, gap = 0.5, tell = 0.5, rest = 0.3, p0 = "scream", p1 = "scream" }],
				[
					"leap",
					{
						up = 460, tell = 0.12, rest = 0.05, p0 = "crouch", p1 = "air", air = { n = 5, shot = JS.une([MBossSeis.KNIFE]) },
						then = { k = "dash", v = 540, time = 0.36, turns = 2, ghost = 1, dmg = 13, tell = 0.18, rest = 0.8, p0 = "brace", p1 = "run" },
					 },
				],
			],
		],
		rosaura = [
			"Rosaura Vidal, de luto entero", "Ha traído la carreta", "LA PLAZA VACÍA", "«Siéntate. Ésta era la mía»",
			[["herd", { n = 2, gap = 0.6, tell = 0.5, rest = 0.2, p0 = "scream", p1 = "scream" }]],
			[
				["shot", { n = 5, gap = 0.22, track = 1, v = 620, aimed = 1, tell = 0.45, rest = 0.8, p0 = "aim", p1 = "aim", sfx = "fine", shot = { dmg = 15 } }],
				["call", {"foe": "buitre", "n": 3, "max": 4, "tell": 0.5, "rest": 0.1, "p0": "scream", "p1": "scream"}],
				[
					"leap",
					{
						up = 460, tell = 0.2, rest = 0.05, p0 = "crouch", p1 = "air", air = { n = 4 },
						then = { k = "dash", v = 480, time = 0.4, turns = 1, ghost = 1, tell = 0.2, rest = 0.7, p0 = "brace", p1 = "run" },
					 },
				],
			],
		],
		jonas = [
			"Jonás Pike, por cuenta propia", "Esta vez sí es personal", "SIN CONTRATO", "«Retiro lo dicho»",
			[["lob", { n = 4, gap = 0.12, w = 80, g = 0.8, tell = 0.4, rest = 0.5, p0 = "throw", p1 = "throw", shot = MBossSeis.TNT }]],
			[
				[
					"fan",
					{ n = 7, spread = 0.11, times = 3, gap = 0.3, v = 410, kick = 120, aimed = 1, tell = 0.42, rest = 1, p0 = "aim", p1 = "aim", sfx = "escopeta" },
				],
				["dash", { v = 450, time = 0.75, turns = 2, crash = 1.4, dmg = 19, drop = 1, tell = 0.36, rest = 0.7, p0 = "brace", p1 = "charge" }],
				[
					"leap",
					{
						slam = 1, tell = 0.26, rest = 0.1, p0 = "crouch", p1 = "air",
						then = { k = "fan", n = 9, spread = 0.13, v = 390, aimed = 1, tell = 0.24, rest = 0.9, p0 = "aim", p1 = "aim", sfx = "escopeta" },
					 },
				],
			],
		],
		maquinista = [
			"El Maquinista, sin frenos", "El freno era el fogonero", "VÍA MUERTA", "No hay estación. Nunca la hubo",
			[["wave", { n = 3, gap = 0.34, v = 250, tell = 0.5, rest = 0.6, p0 = "slam", p1 = "slam2" }]],
			[
				["dash", { v = 560, time = 0.95, turns = 4, crash = 1.8, dmg = 22, tell = 0.55, rest = 1, p0 = "brace", p1 = "charge" }],
				["pillars", { n = 10, gap = 0.16, tell = 0.35, rest = 0.8, p0 = "cast", p1 = "cast" }],
				["rain", { n = 18, gap = 0.08, w = 170, tell = 0.45, rest = 0.8, p0 = "cast", p1 = "cast", sfx = "escupe", shot = { kind = "brasa" } }],
			],
		],
		sujeto = [
			"Sujeto Cero, en un día malo", "No sabe que ya ha pasado", "MATEO", "Ha oído un nombre y no era",
			[["leap", { slam = 1, up = 480, tell = 0.28, rest = 0.5, p0 = "crouch", p1 = "air" }]],
			[
				[
					"blink",
					{
						tell = 0.12, p0 = "duck", cols = ["#633079", "#a363bb"],
						then = {
							k = "spikes", n = 13, both = 1, tell = 0.28, rest = 0.05, p0 = "slam", p1 = "slam2",
							then = { k = "cut", n = 3, reach = 60, dmg = 16, tell = 0.26, rest = 0.9 },
						 },
					 },
				],
				["ring", { n = 16, times = 3, gap = 0.4, v = 190, tell = 0.42, rest = 0.9, p0 = "scream", p1 = "scream", shot = { kind = "" } }],
				["call", {"foe": "damned", "n": 3, "max": 4, "tell": 0.5, "rest": 0.3, "p0": "scream", "p1": "scream"}],
			],
		],
		falsario = [
			"El Falsario, oficial de primera", "Le subieron a quince pesos", "FIRMA AUTÓGRAFA", "Por primera vez, la suya. No se la sabe",
			[["wave", { word = "«Pike, J.»", n = 2, v = 240, tell = 0.45, rest = 0.6, p0 = "slam", p1 = "slam2" }]],
			[
				["herd", { word = "«Vidal, R.»", n = 3, gap = 0.5, tell = 0.45, rest = 0.4, p0 = "scream", p1 = "scream" }],
				[
					"blink",
					{
						tell = 0.12, p0 = "duck",
						then = { k = "ring", n = 16, times = 2, gap = 0.34, tell = 0.3, rest = 0.9, p0 = "cast", p1 = "cast", shot = { kind = "tinta" } },
					 },
				],
				["shot", { word = "«¿…?»", n = 10, gap = 0.1, track = 1, v = 470, aimed = 1, tell = 0.42, rest = 0.9, p0 = "aim", p1 = "aim", shot = { dmg = 11 } }],
			],
		],
		traidor = [
			"El que nunca existió", "Seis años de rumores, todos a la vez", "SE DICE", "Y se seguirá diciendo",
			[["pillars", { n = 5, gap = 0.2, tell = 0.4, rest = 0.5, p0 = "duck", p1 = "reload" }]],
			[
				[
					"dash",
					{
						v = 520, time = 0.3, turns = 2, ghost = 1, dmg = 13, tell = 0.16, rest = 0.05, p0 = "brace", p1 = "run",
						then = {
							k = "fan", n = 7, spread = 0.11, times = 3, gap = 0.24, v = 400, kick = 130, aimed = 1, tell = 0.24, rest = 0.9, p0 = "aim", p1 = "aim",
							sfx = "escopeta",
						 },
					 },
				],
				["shot", { n = 14, gap = 0.075, track = 1, v = 460, aimed = 1, tell = 0.42, rest = 1, p0 = "aim", p1 = "aim" }],
				[
					"rain", { n = 8, gap = 0.12, w = 120, tell = 0.4, rest = 0.4, p0 = "throw", p1 = "throw", sfx = "whip", shot = JS.une([MBossSeis.TNT, {"fuse": 1}]) },
				],
			],
		],
	 }


# Partitura ampliada: lo de siempre, más lo nuevo en cada fase, más una fase final propia
static func score(k = null):
	var S = MBossSeis.SCORE.get(JS.k(k))
	var L = LIST.get(JS.k(k))
	var _t = scores.get(JS.k(k))
	if not _t != null:
		scores[JS.k(k)] = JS.une([JS.dic(S), {"at": S.get("at") + [FURY], "words": S.get("words") + [[JS.at(L, 2), JS.at(L, 3)]], "set": S.get("set").map(func(s = null): return s + JS.lista(JS.at(L, 4))) + [JS.en(S.get("set"), -1).slice(0, 2) + JS.lista(JS.at(L, 5))]}])
		_t = scores.get(JS.k(k))
	return _t

static func tune(m = null):
	m.tell = max(0.15, m.get("tell", NAN) * 0.84)
	m.rest = m.get("rest") * 0.74
	m.cd = m.get("cd") * 0.6
	if m.get("v"):
		m.v = m.get("v") * 1.06

static func make(e = null):
	e.plus = true
	e.maxHp = floori(e.maxHp * HP + 0.5)
	e.hp = e.maxHp

static func name(e = null):
	return LIST.get(JS.k(e.kind)).slice(0, 2) if e.plus else [MEnemies.KINDS.get(JS.k(e.kind)).get("name"), MBosses.BOSSES.get(JS.k(e.kind)).get("sub")]

# Los cuatro primeros tienen cabeza propia: los movimientos nuevos se intercalan entre los suyos
static func own(e = null, f = null, dt = null, p = null, dx = null, dy = null, ad = null):
	var L = LIST.get(JS.k(e.kind))
	var saint = JS.eq(e.kind, "custodio")
	if e.mv != null:
		if saint:
			e.skipMove = true
			e.noGrav = true
			e.lift = MWorld.approach(e.lift if e.lift else 0, 0, 150 * dt)
			e.y = Salas.gap(Mundo.room, { side = "L", n = 0 }).get("floor", NAN) * MWorld.T - e.lift
		var r = Movimientos.run(e, dt, p, dx, dy, ad)
		if r != null:
			return null if saint else 0 if JS.eq(e.kind, "horror") else r
	if not e.fury and e.st == "move" and e.hp < e.maxHp * FURY:
		e.fury = true
		e.cd = 0.5
		Sonido.play("grito")
		Juego.shake(9)
		Juego.freeze(0.12)
		VFX.concentrate(e.x, e.y - e.h / 2.0, 0.6)
		Juego.banner(JS.at(L, 2), JS.at(L, 3))
	if e.st == "move" and e.cd <= 0 and e.ground != false and not (JS.eq(e.kind, "cuervo") and e.ammo <= 0) and JS.azar() < (0.55 if e.fury else 0.34):
		var m = MWorld.pick(JS.metodo(JS.at(L, 4), "filter", [func(q = null): return not JS.eq(q, e.lastNew)]))
		e.lastNew = m
		e.vx = 0
		return Movimientos.start(e, JS.at(m, 0), JS.at(m, 1))
	if e.st != "duel" and e.st != "open":
		e.t += dt * (0.24 if e.fury else 0.14)
	e.cd -= dt * (0.8 if e.fury else 0.4)
	return JS.metodo(e, f, [dt, p, dx, dy, ad])

