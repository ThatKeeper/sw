class_name MDataMejoras
extends RefCounted
## Progresión: habilidades compradas con almas, piezas de armero, y qué es cada objeto importante.
## El efecto de cada habilidad vive donde ocurre (Camp.up('id')); aquí solo hay textos y precios.
# Procede de js/data/mejoras.js

static var BRANCHES
static var UPGRADES
static var MODS
static var ITEMS
static var ELITES


static func _arranca():
	BRANCHES = ["Manos", "Plomo", "Ojo", "Pellejo", "Espuelas", "Culata", "Tumba"]
	UPGRADES = {
		manos = { b = 0, cost = 20, name = "Manos de pistolero", txt = "La franja dorada de carga llega antes. Se carga más deprisa." },
		abanico = { b = 0, cost = 60, name = "Abanicado", txt = "Mantén el disparo del revólver para vaciar el tambor de golpe." },
		bendita = { b = 0, cost = 150, name = "Carga bendita", txt = "Tras una ejecución, durante 6 segundos toda bala entra fina." },
		pulso = { b = 0, cost = 340, name = "Pulso de difunto", txt = "Con menos del 40 % de salud, tus balas hacen un 35 % más de daño." },
		desenfunde = { b = 1, cost = 25, name = "Desenfunde", txt = "El primer tiro al cambiar de arma hace un 60 % más de daño." },
		brasa = { b = 1, cost = 85, name = "Plomo de brasa", txt = "Las balas finas prenden fuego a quien tocan." },
		ultima = { b = 1, cost = 170, name = "La última cuenta", txt = "La última bala del arma hace un 70 % más de daño." },
		hambriento = { b = 1, cost = 350, name = "Plomo hambriento", txt = "Quien muere por una bala fina suelta dos almas más." },
		ojo1 = { b = 2, cost = 25, name = "Párpado ancho", txt = "El Ojo Muerto guarda más almas (+30)." },
		ojo2 = { b = 2, cost = 75, name = "Ojo por ojo", txt = "Cada muerte con el Ojo Muerto devuelve parte de lo gastado." },
		ojo3 = { b = 2, cost = 170, name = "Vista de difunto", txt = "Los disparos del Ojo Muerto hacen un 25 % más de daño." },
		ojo4 = { b = 2, cost = 360, name = "Tercer párpado", txt = "El Ojo Muerto se llena solo, despacio, hasta la mitad." },
		cuero = { b = 3, cost = 30, name = "Piel de cuero", txt = "Recibes un 15 % menos de daño." },
		licor = { b = 3, cost = 70, name = "Licor de enterrador", txt = "Cada trago cura 15 más y se bebe un tercio más deprisa." },
		aguante = { b = 3, cost = 160, name = "Todavía no", txt = "Una vez por descanso, un golpe mortal te deja en pie." },
		costra = { b = 3, cost = 325, name = "Costra", txt = "Tras un golpe, tardas el doble en volver a ser herido." },
		espuela = { b = 4, cost = 60, name = "Segunda espuela", txt = "Dos dashes seguidos en vez de uno." },
		sombra = { b = 4, cost = 95, name = "Paso de sombra", txt = "Atravesar a un enemigo con el dash lo hiere y lo aturde." },
		retroceso = { b = 4, cost = 90, name = "Patada de mula", txt = "El retroceso en el aire te lanza un 50 % más." },
		galope = { b = 4, cost = 340, name = "Galope", txt = "El dash se recupera un 50 % más deprisa." },
		culata = { b = 5, cost = 25, name = "Culata herrada", txt = "Los culatazos hacen un 50 % más de daño." },
		reflejos = { b = 5, cost = 75, name = "Reflejos", txt = "Es más fácil devolver balas, y cada una mete dos finas en el revólver." },
		verdugo = { b = 5, cost = 145, name = "Mano firme", txt = "Los enemigos se rinden antes, y ejecutarlos recarga el arma." },
		sangria = { b = 5, cost = 325, name = "Sangría", txt = "Matar con la culata o ejecutar cura 4." },
		iman = { b = 6, cost = 20, name = "Voz de los tuyos", txt = "Las almas acuden desde lejos y curan un poco." },
		usura = { b = 6, cost = 60, name = "Monedas en los ojos", txt = "Los muertos sueltan un 40 % más de plata." },
		septima = { b = 6, cost = 180, name = "La séptima bala", txt = "Cada séptimo disparo hace el doble de daño." },
		luto = { b = 6, cost = 350, name = "Luto riguroso", txt = "Cada alma que recoges llena también el Ojo Muerto." },
	 }
	MODS = {
		gatillo = { gun = "revolver", cost = 160, name = "Gatillo limado", txt = "Dispara un tercio más rápido." },
		estriado = { gun = "revolver", cost = 250, name = "Cañón estriado", txt = "Cada bala hace un 20 % más de daño." },
		tubo = { gun = "carabina", cost = 220, name = "Tubo largo", txt = "Caben cuatro balas más." },
		palanca = { gun = "carabina", cost = 250, name = "Palanca engrasada", txt = "El ritmo de la palanca es mucho más fácil." },
		postas = { gun = "recortada", cost = 250, name = "Postas de iglesia", txt = "Tres postas más por disparo." },
		expulsor = { gun = "recortada", cost = 190, name = "Expulsor de muelle", txt = "Se abre y se cierra en la mitad de tiempo." },
		plata = { gun = "revolver", cost = 570, name = "Balas de plata", txt = "Hacen un 30 % más de daño a los muertos y a los espectros." },
		alza = { gun = "carabina", cost = 570, name = "Alza de cazador", txt = "A más de diez pasos, cada bala hace un 40 % más de daño." },
		brasero = { gun = "recortada", cost = 610, name = "Aliento de brasero", txt = "Las postas finas prenden fuego." },
		punta = { gun = "fusil", cost = 650, name = "Punta de barreno", txt = "Un 40 % más de daño a los enemigos pesados y a los jefes." },
		mira = { gun = "fusil", cost = 420, name = "Mira de agrimensor", txt = "Los tiros a la cabeza hacen un 35 % más de daño." },
		cerrojo = { gun = "fusil", cost = 420, name = "Cerrojo pulido", txt = "El punto dorado del cerrojo dura casi el doble." },
	 }
	ITEMS = {
		w_recortada = {
			name = "Escopeta recortada", gun = "recortada",
			txt = "Dos cañones. {KeyR} la quiebra y tira los casquillos; {KeyE} dispara los dos a la vez. De cerca corta cualquier ataque y revienta la roca agrietada.",
		 },
		w_carabina = {
			name = "Carabina de repetición", gun = "carabina",
			txt = "Ocho balas y se rellena en cualquier momento. Tras cada tiro, {KeyE} acciona la palanca: a ritmo, cada tercera deja una bala fina.",
		 },
		w_fusil = {
			name = "Fusil de cerrojo", gun = "fusil",
			txt = "Atraviesa enemigos y tapias. Mantén {KeyR} para abrir el cerrojo y suéltala en el punto dorado. Con el cerrojo abierto, {KeyE} mete un peine entero.",
		 },
		k_ficha = {
			name = "Ficha de salida",
			txt = "Latón, número 114. La Compañía hizo ciento trece y ésta. Prieto se la guardó para quien viniera. Abre la segunda reja de la Antesala de la Veta.",
		 },
		h_salto = { name = "Espuelas de Cuervo", txt = "Pulsa saltar otra vez en el aire. Las llevaba para no olvidar cómo se sube a un caballo." },
		h_lazo = { name = "Lazo de Soga Medina", txt = "{KeyC} se engancha a los garfios. También arrastra a los enemigos ligeros y te lleva hasta los pesados." },
		h_mascara = { name = "Máscara del capataz", txt = "El gas de la Compañía ya no te hiere." },
		h_abismo = {
			name = "Lágrima de veta",
			txt = "Lo que otros recuerdan, visto un momento. Con el Ojo Muerto abierto ({KeyV}), las plataformas espectrales sostienen tu peso.",
		 },
		k_mina = { name = "Llave de la Compañía", txt = "Abre la Boca de la Mina, al este del cañón. La llevaba Cuervo al cuello, tapándose la marca." },
	 }
	TEMPLE._arranca()
	ELITES = {
		coloso = { name = "El Coloso de San Telmo", hp = 2.1, plata = 60, almas = 8 }, soga = { name = "Soga Medina", hp = 3, plata = 80, almas = 10 },
		capataz = { name = "Capataz Ruiz", hp = 2, plata = 80, almas = 10 }, heraldo = { name = "Heraldo de Santa Vela", hp = 1.9, plata = 80, almas = 12 },
		salcedo1 = { name = "Tuco Salcedo", hp = 2.6, plata = 45, almas = 6 }, salcedo2 = { name = "Nacho Salcedo", hp = 2.6, plata = 45, almas = 6 },
		hijo = { name = "Ramiro Ortega, el mayor", hp = 1.5, plata = 50, almas = 10 }, matarife = { name = "El Matarife", hp = 1.8, plata = 90, almas = 12 },
		presero = { name = "El Presero", hp = 1.7, plata = 90, almas = 12 }, cajero = { name = "El Cajero Mayor", hp = 1.8, plata = 140, almas = 16 },
		relojero = { name = "El Hermano de las Horas", hp = 2, plata = 120, almas = 18 },
		difunto1 = { name = "Pistolero sin prisa", hp = 1.6, plata = 20, almas = 5 },
		difunto2 = { name = "Pistolero sin rostro", hp = 2, plata = 20, almas = 5 },
		difunto3 = { name = "Pistolero sin nombre", hp = 2.6, plata = 40, almas = 8 },
	 }


