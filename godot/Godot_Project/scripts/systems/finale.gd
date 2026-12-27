class_name Finale
extends RefCounted
# «Finale» en js/campaign/dialogo.js



static func _arranca():
	pass


static func run(id = null):
	Dialogo.live = false
	Campana.pon(id)
	Campana.pon("f_final")
	Logros.did("final", id)
	Sonido.play("bell")
	Campana.save()
	Cine.play("alba" if id == "fin_alba" else "vigilia", func(): return Finale.show(id))

# El epílogo recuerda lo que se hizo: cada línea sale solo si pasó
static func show(id = null):
	Juego.setMode("fin")
	var alba = id == "fin_alba"
	var S = Campana.S
	var F = S.get("flags")
	var h = floori(JS.num(S.get("time")) / 3600.0)
	var m = floori(JS.num(S.get("time")) / 60.0) % 60
	var q = func(f = null): return Campana.has_(f)
	var t = [
		"El agua tardó cuatro horas en llegar arriba. Los hornos se fueron apagando uno a uno, como cuando se cierra una casa.",
		"A las seis no sonó el silbato. En Última Agua la gente salió a la calle a ver qué pasaba, y lo que pasaba era que se hacía de noche.",
		"En Campo Candil, Brígida leyó las chapas una a una. A cada nombre, alguien del Turno se sentaba en el suelo y no volvía a levantarse." if q.call("m_nombres") else "El Turno se fue sentando donde le pilló. Nadie supo decir los nombres. Alguien tendría que haberlos apuntado.",
	] if alba else [
		"No pasó nada. Ésa era la idea.",
		"A las seis sonó el silbato y el Turno fichó la entrada. Faltaba uno en la lista, y lo apuntaste tú, a lápiz: «Seis. Presente».",
		"Brígida sigue leyendo las chapas cada noche. A veces, desde abajo, una voz contesta «aquí»." if q.call("m_nombres") else "Abajo siguen picando. Con el tiempo se distingue quién es quién por el golpe.",
	]
	if q.call("jefe_traidor"):
		t.append("En el escondite quedan seis vasos en la mesa. Ninguno boca abajo.")
	elif q.call("m_pacto"):
		t.append("Los cinco están juntos, y hay sitio al lado. Lo has medido.")
	if F.get("salcedo_libre"):
		t.append("Nacho Salcedo abrió una fonda en el norte. Pone un plato de más, por si vuelve alguien.")
	if F.get("cuadernos_dados"):
		t.append("Octavio Reuel no ha vuelto a escribir un número de sujeto. Escribe nombres.")
	if F.get("tren_sale"):
		t.append("El 12:06 salió a su hora con tres plazas libres. Es la primera vez que va ligero.")
	if F.get("cain_libre"):
		t.append("Caín Pike cruzó la Linde con dos caballos. Uno iba sin jinete, por si acaso.")
	if F.get("m_dibujos"):
		t.append("Nela te hizo un retrato para que lo llevaras encima. Tiene cara. Le preguntaste de quién era y dijo que tuya, que ya iba siendo hora.")
	t.append("Tú cruzaste la Linde Roja hacia el este con la veta apagándose por dentro. No sabes cuántos días son. Sabes hacia dónde anda ella, y que lleva un reloj de menos." if alba else "Cada domingo subes a la Linde Roja y miras hacia el este. Tienes veta y tienes tiempo. Lo que no tienes es un día en que acabe.")
	t.append("En la Posta del Bermejo, Coyote encontró un papel clavado con una espina. Letra de catorce años: «Si pregunta uno de sombrero, que voy a Santa Rita. Que no corra.»" if alba else "Un domingo hay algo en la piedra sola: un dibujo. Un hombre de sombrero, por fin con cara. Detrás pone: «¿Sales tú o entro yo?»")
	var _f = func(s = null, i = null):
		var p = Dom.createElement("p")
		p.textContent = s
		p.style.animationDelay = JS.s(0.8 + i * 2.4) + "s"
		return p
	JS.v(Dom.id("finText").replaceChildren, JS.mapea(t, _f).duplicate())
	Interfaz.paint("finT", "Amanecer" if alba else "Vigilia", 54, MArtPalette.PAL.ember[3] if alba else MArtPalette.PAL.crimson[4], MArtPalette.PAL.ember[1] if alba else MArtPalette.PAL.crimson[2])
	var _o = Dom.id("finStats")
	_o.textContent = ("Tiempo: " + JS.s(h) + " h " + JS.s(m) + " min. Completado: " + JS.s(Campana.percent()) + " %. Muertes: " + JS.s(S.get("deaths")) + ".") + ("" if q.call("jefe_traidor") else " Hay seis vasos en el escondite. Alguien ha vuelto a la mesa." if q.call("verdad_entera") else " Quedan papeles por leer y una mesa por visitar.")
	Campana.save()
	Sonido.theme = "alba" if alba else "pueblo"

static func end():
	Juego.setMode("play")
	Pintor.skyFor(Campana.room.get("biome"))
	Campana.go("ultima", { obj = "r_ultima" })

