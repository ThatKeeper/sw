class_name MCampaignLogros
extends RefCounted
## LAS MUESCAS. Sexto hace una marca en la culata por cada cosa que merece recordarse: las grandes, las difíciles, las ridículas y las que no
## son de aquí. Son del jugador y no de la partida: viven en Perfil (js/cuenta.js) y siguen ahí al empezar de nuevo.
## [id, nombre, cómo se hace, icono, estante, secreta, prueba]. Con prueba se mira sola de vez en cuando; sin ella, la da did().
# Procede de js/campaign/logros.js

static var MUESCAS


static func _arranca():
	MUESCAS = _MCampaignLogros_MUESCAS.call()
	Logros._arranca()
	Crono._arranca()


static func _f():
	var t = Perfil.n("t:historia")
	return t > 0 and t < 21600

static func _f_2():
	var d = JS.fecha()
	return d.getMinutes() == 6 and d.getHours() % 12 == 0

static func _f_3():
	var d = JS.fecha()
	return d.getMonth() == 5 and d.getDate() == 24

static func _MCampaignLogros_MUESCAS():
	var f = func(q = null): return func(): return Campana.has_(q)
	var n = func(k = null, v = null): return func(): return Perfil.n(k) >= v
	var all = func(L = null, k = null): return func(): return JS.metodo(L, "every", [func(i = null): return Perfil.n(k + i) > 0])
	var L = []
	var _f_put = func(cat = null, ...rows: Array):
		for _d in rows:
			var id = JS.at(_d, 0)
			var name = JS.at(_d, 1)
			var how = JS.at(_d, 2)
			var icon = JS.at(_d, 3)
			var test = JS.at(_d, 4)
			var secret = JS.at(_d, 5)
			L.append({ id = id, name = name, how = how, icon = icon, cat = cat, test = test, secret = secret })
	var put = _f_put
	put.call("historia", ["prologo", "La última noche", "Sal de la sexta tumba.", "soga", f.call("m_prologo")], ["cuervo", "El primero en la mesa", "Gana a Cuervo.", "calavera", f.call("jefe_cuervo")], [
		"cinco", "Los cinco", "Vuelve a encontrarte con todos los que se sentaban contigo.", "vela",
		f.call("jefe_cuervo&jefe_ruelas&jefe_luna&jefe_prieto&jefe_grillo"),
	], [
		"catorce", "Catorce cruces", "Gana a todos los jefes en una misma partida.", "campana", func(): return Rematch.list().size() >= Rematch.ORDER.size(),
	], ["nombres", "Pasar lista", "Devuelve sus nombres a los del Turno.", "pluma", f.call("m_nombres")], ["perdon", "No todo se arregla a tiros", "Deja marchar a Nacho Salcedo y a Caín Pike.", "mano", f.call("salcedo_libre&cain_libre")], ["aldea", "Seis tumbas y tres casas", "Haz que alguien se quede a vivir en Seis Tumbas.", "puerta", func(): return Pueblo.stage >= 1], ["pueblo", "Ya no cabe el nombre", "Haz de Seis Tumbas un pueblo.", "lugar", func(): return Pueblo.stage >= 3], [
		"archivo", "Lo que quedó por escrito", "Encuentra todos los papeles del valle.", "carpeta",
		func(): return Campana.S.get("docs").size() >= MDataTextos.DOCS.keys().size(),
	], ["final", "Que no corra", "Decide qué pasa con el valle.", "viaje", f.call("f_final")], ["dos", "Las dos respuestas", "Decide las dos cosas, en dos vidas distintas.", "papel", n.call("finales", 2)], ["vuelta", "La misma noche", "Vuelve a tumbarte en la sexta tumba.", "atras", n.call("vuelta", 1)])
	put.call("mano", [
		"bravo", "También sabían eso", "Gana a la versión brava de un jefe en la revancha.", "estrella",
		func(): return Rematch.ORDER.any(func(k = null): return Perfil.n("bravo:" + k)),
	], ["paseillo", "El paseíllo", "Gana a los catorce seguidos, con el reloj en marcha.", "mecanismo", n.call("seguidos", 14)], ["panteon", "Sitio para uno más", "Termina el Panteón de Seis Tumbas.", "campana", func(): return Perfil.n("t:run:panteon") > 0], ["intacto", "Ni un rasguño", "Gana a un jefe sin que te toque.", "herradura", n.call("intactos", 1)], ["intacto5", "Fantasma", "Gana a cinco jefes distintos sin que te toquen.", "alma", n.call("intactos", 5)], ["mana", "Lo que recuerdan las piernas", "Termina una sala de maña.", "bota", n.call("caras", 1)], ["mana8", "La colección completa", "Consigue los ocho cilindros.", "sonido", n.call("caras", 8)], ["limpia", "A la primera", "Termina una sala de maña sin caerte ni una vez.", "viaje", n.call("limpias", 1)], ["oro", "Espuela de oro", "Gana la espuela de oro en una sala de maña.", "estrella", n.call("oros", 1)], ["oro8", "Ocho espuelas", "Gana la espuela de oro en todas.", "bota", n.call("oros", 8)], ["promesa", "Hombre de palabra", "Termina una vuelta con un voto jurado.", "sello", n.call("votado", 1)], ["promesas", "Penitencia", "Termina una vuelta con tres votos a la vez.", "soga", n.call("votado", 3)], ["prisa", "El de las 12:06", "Termina la historia en menos de seis horas.", "mecanismo", _f], ["mil", "Mil y uno", "Devuelve a la tierra a mil muertos.", "calavera", n.call("muertos", 1000)])
	put.call("risa", ["muere", "La costumbre", "Muérete. Otra vez.", "calavera", n.call("caidas:total", 1)], ["muere50", "Cliente habitual", "Muérete cincuenta veces.", "vela", n.call("caidas:total", 50)], ["pinchos", "Acerico", "Cáete cien veces en las salas de maña.", "aviso", n.call("caidas", 100)], [
		"once", "De mesa en mesa", "Juega a todo lo que hay en la cantina.", "mano",
		func(): return MCampaignCantina.JUEGOS.keys().all(func(k = null): return Perfil.n("juega:" + k) > 0),
	], ["banca", "Se cierra la caja", "Deja a la casa sin un peso.", "moneda", n.call("banca", 1)], ["limpio", "Los bolsillos por fuera", "Pierde en la mesa la última plata que llevabas.", "moneda", n.call("limpio", 1)], ["dedos", "Cinco dedos", "Llega a treinta y seis en la navaja.", "cartucho", n.call("g:navaja", 1)], ["oido", "Debajo hay otro", "Haz que el pianista se quite el sombrero.", "sonido", n.call("g:piano", 1)], ["difunto", "Todos al Difunto", "Gana la carrera con el escarabajo que nadie quiere.", "moneda", n.call("g:difunto", 1)], ["farol", "Cara de tahúr", "Gana al mentiroso con una mentira entera.", "hablar", n.call("g:farol", 1), 1], ["guiso", "No preguntes", "Come en la fonda de Elías.", "petaca", n.call("guiso", 1)], ["perro", "El mejor momento del día", "Saluda a Domingo diez veces.", "mano", n.call("perro", 10)], ["siesta", "Cinco minutos más", "Quédate dormido junto al fuego veinte veces.", "vela", n.call("esperas", 20)], ["rico", "Rico y muerto", "Lleva encima tres mil de plata.", "moneda", func(): return Campana.S.get("silver", NAN) >= 3000])
	put.call("raras", [
		"cielo", "Mirar para arriba", "Encuentra las doce señales que solo salen con cierto cielo.", "ojo",
		func(): return MCampaignCielo.SENALES.keys().all(func(k = null): return Campana.one(k)), 1,
	], ["fresa", "Con calma", "Asusta a una fresa.", "aviso", n.call("fresahuye", 1), 1], ["guino", "Esto no es de aquí", "Encuentra algo que se ha caído de otro sitio.", "lupa", n.call("guinos", 1), 1], ["guino9", "Objetos perdidos", "Encuentra nueve cosas que no son del valle.", "alforja", n.call("guinos", 9), 1], ["guinos", "Buen gusto", "Encuéntralas todas.", "estrella", func(): return Perfil.n("guinos") >= MCampaignGuinos.GUINOS.size(), 1], ["moneda", "+ESTILO", "Acierta a una moneda en el aire.", "moneda", f.call("moneda_tirada"), 1], ["seises", "Alguien contesta", "Escribe un número en la portada.", "tecla", func(): return Secret.on, 1], ["hora", "Puntual", "Estate jugando a las 12:06, de día o de noche.", "mecanismo", _f_2, 1], ["junio", "Aniversario", "Juega un 24 de junio.", "campana", _f_3, 1], [
		"trapos", "Fondo de armario", "Consigue todos los pañuelos.", "persona",
		func(): return MCampaignGuinos.PANUELOS.all(func(p = null): return Panuelos.has_(p[0])),
	])
	return L

