class_name MCampaignPueblo
extends RefCounted
## SEIS TUMBAS CRECE. El cementerio del principio se va llenando de vivos según a quién ayudes: cada favor grande trae a alguien o algo.
## Nadie avisa ni sale en ninguna lista de tareas; el censo del poste lleva la cuenta.
## [id, bandera, columna, fila, nombre, lo que cuenta el censo, pista mientras no está]
# Procede de js/campaign/pueblo.js

static var VECINDAD


static func _arranca():
	VECINDAD = [
		[
			"fonda", "m_caravana", 13, 22, "La fonda de Elías", "Una carreta sin ruedas, dos bancos y una olla. Da de comer a quien no pregunte de qué es.",
			"Alguien que esperaba en una caravana.",
		],
		[
			"pozo", "m_pozo", 22, 22, "El pozo", "Agua de verdad, de la que no se cobra. Hay quien viene solo a mirarla.",
			"Falta agua. Alguien debería mirar qué le pasa a la cisterna.",
		],
		[
			"muro", "m_dibujos", 29, 22, "La pared de Nela", "Nela ha clavado sus dibujos en un tablón. En todos sales tú. En ninguno sales igual.",
			"Una niña ha perdido unos dibujos.",
		],
		[
			"jaula", "m_canario", 34, 18, "El canario", "Canta antes que el silbato. Los del pueblo han decidido hacerle caso a él.",
			"Un minero echa de menos a su canario.",
		],
		[
			"reloj", "m_relojes", 39, 14, "El reloj", "Lo ha montado Eusebio con lo que sobraba de otros. Va bien. Nadie se fía.",
			"A un relojero le faltan relojes.",
		],
		[
			"escuela", "m_cuadernos", 51, 22, "La escuela de Octavio", "Una pizarra al aire libre. La primera lección es escribir el propio nombre.",
			"Alguien perdió unos cuadernos llenos de números.",
		],
		[
			"lista", "m_nombres", 57, 22, "La tabla de los nombres",
			"Los nombres del Turno, a cuchillo, uno debajo de otro. Se pasa la mano por encima al llegar.", "Hay chapas con nombre tiradas por la mina.",
		],
		[
			"caballo", "cain_libre", 26, 22, "El caballo sin jinete", "Vino solo desde el sur con la silla puesta. No deja que lo monte nadie y tampoco se va.",
			"Un preso de la Linde pide poco.",
		],
		[
			"tejado", "salcedo_libre", 6, 22, "El tejado de Nacho", "Nacho Salcedo está de paso camino del norte. Lleva días de paso. Ha arreglado tres goteras.",
			"Perdonar a quien no lo merece también trae gente.",
		],
		[
			"cohetes", "m_mecha", 64, 17, "El cobertizo de Chispa", "Pólvora para cuando haya algo que celebrar. De noche, a veces, decide ella que lo hay.",
			"A alguien le falta quien coloque una mecha.",
		],
		[
			"anden", "tren_sale", 71, 17, "La parada", "Un banco, un farol y un cartel con una hora: 12:06. Todavía no pasa ningún tren. La gente espera igual.",
			"Un tren que nunca ha salido a su hora.",
		],
		[
			"farolillos", "m_campana", 38, 18, "Los farolillos",
			"Los colgaron la noche en que la campana dejó de llamar a nadie. Se encienden solos al oscurecer.", "El sepulturero querría que la campana callara.",
		],
	]
	Pueblo._arranca()
	MDataHistoria.EXTRAS.seis = JS.lista(MDataHistoria.EXTRAS.get("seis") if JS.t(MDataHistoria.EXTRAS.get("seis")) else []) + VECINDAD.map(func(v = null): return { cond = JS.at(v, 1), obj = "vecindad " + JS.s(JS.at(v, 0)) + " " + JS.s(JS.at(v, 2)) + " " + JS.s(JS.at(v, 3)) }) + [{ cond = "m_prologo", obj = "spot censo 44 24" }, { cond = "m_caravana", obj = "npc s_elias 11 22" }, { cond = "salcedo_libre", obj = "npc s_nacho 4 22" }, { cond = "m_cuadernos", obj = "npc s_alumna 54 22" }, { cond = "m_nombres", obj = "npc s_viuda 56 22" }, { cond = "m_mecha", obj = "npc s_chispa 61 17" }, { cond = "tren_sale", obj = "npc s_viajero 69 17" }, { cond = "m_pozo", obj = "npc s_aguador 24 22" }, { cond = "m_dibujos", obj = "npc s_nela 31 22" }]
	MDataHistoria.SPOTS.censo = { label = "Leer el censo", art = "papel", script = "censo" }
	MDataHistoria.SCRIPTS.censo = []
	JS.asigna(MDataGente.NPC, [{
		s_elias = {
			name = "Elías, fondista", look = { coat = "marron", apron = 1, beard = 1, hat = "paja" },
			say = [
				[
					"m_caravana",
					[
						"Siéntese donde haya sitio. Esto era una carreta de muertos y ahora es un comedor. No se lo digo a los clientes.",
						{ ask = [
							["Comer algo", [{ do = func(): return Pueblo.eat() }]],
							["¿Por qué aquí?", ["Porque usted salió de ese agujero de ahí, me dijeron. Y pensé: si de aquí se puede salir, también se puede venir."]],
							["Nada", ["Pues a mandar."]],
						] },
					],
				],
				["", ["..."]],
			],
		 },
		s_nacho = {
			name = "Nacho Salcedo", look = { coat = "gris", hat = "vaquero", thin = 1 },
			say = [
				["censo3", ["Me iba el martes. Luego se ha caído un canalón. Aquí siempre se está cayendo algo.", "No me mire así. Me voy el martes."]],
				["", ["Estoy de paso. Voy al norte. A abrir una fonda, creo. Mientras tanto arreglo tejados: es como disparar, pero al revés. Se tapa el agujero."]],
			],
		 },
		s_alumna = {
			name = "Pilar, alumna", look = { coat = "verde", hair = "trenza", skirt = 1, thin = 1 },
			say = [[
				"",
				[
					"Ya sé poner mi nombre. Tiene cinco letras. En la mina era el 340.",
					"Don Octavio llora cuando lo escribo bien. Lo escribo bien todas las veces, a ver.",
				],
			]],
		 },
		s_viuda = {
			name = "Consuelo", look = { coat = "negro", hat = "toca", skirt = 1 },
			say = [[
				"",
				[
					"El mío es el cuarto empezando por abajo. Le he traído flores y luego no sabía dónde ponerlas, porque no está aquí. Está en una lista.",
					"Es mucho mejor que no estar en ninguna.",
				],
			]],
		 },
		s_chispa = {
			name = "Fermín, aprendiz", look = { coat = "rojo", goggles = 1, thin = 1, prop = "mecha" },
			say = [
				["noche", ["¿Ha visto el verde? El verde es difícil. El verde me costó una ceja."]],
				[
					"",
					[
						"Chispa me ha dejado al cargo. Me ha dicho: «No toques nada». Llevo tres días sin saber qué hacer con las manos.",
						"Venga de noche. De noche algo tocaré.",
					],
				],
			],
		 },
		s_viajero = {
			name = "Un viajero", look = { coat = "azul", hat = "bombin", beard = 1 },
			say = [["", ["Espero el de las 12:06.", ">Aquí no hay vía.", "Ya. Pero hay parada. Por algo se empieza."]]],
		 },
		s_aguador = {
			name = "Tomasa, aguadora", look = { coat = "azul", apron = 1, skirt = 1, hair = "mono" },
			say = [
				["lluvia", ["Llueve sobre un pozo lleno. Qué despilfarro. Qué maravilla."]],
				[
					"",
					[
						"No, no se paga. Ya sé que cuesta creérselo. La primera semana la gente dejaba monedas en el brocal, por miedo.",
						"Se las devolví. Una por una. Fue un trabajo horrible.",
					],
				],
			],
		 },
		s_nela = {
			name = "Nela", look = { coat = "azul", hair = "trenza", thin = 1, skirt = 1 },
			say = [
				["m_dibujos&censo3", ["Me quedo sin pared. ¿Puedes ayudar a menos gente?"]],
				[
					"",
					[
						"Aquí hay más sitio para clavar cosas. Allí el alguacil dice que las paredes son del pueblo.", ">Y éstas, ¿de quién son?",
						"De los muertos. Les he preguntado y no han dicho que no.",
					],
				],
			],
		 },
	 }])
	JS.asigna(MCampaignCielo.TIEMPO, [{
		s_elias = { noche = ["De noche la olla sigue puesta. Es la única luz del camino, y me gusta que se diga."] },
		s_nacho = { lluvia = ["¿Oye? No se oye nada. Ninguna gota dentro. Míreme: míreme la cara de tonto que se me pone."] },
	 }])


