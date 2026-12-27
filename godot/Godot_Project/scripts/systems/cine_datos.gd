class_name MCampaignCine
extends RefCounted
## CINEMÁTICAS. Láminas en silueta con texto debajo. Cada escena es una lista de planos: { d: segundos, txt, art(g, t, u) },
## donde t es el tiempo dentro del plano y u va de 0 a 1. Se avanza con clic o E, y Escape salta la escena entera.
# Procede de js/campaign/cine.js

static var CW2 = 480
static var CH2 = 270
static var CINES
static var ROOM_CINE


static func _arranca():
	Kine._arranca()
	CINES = {
		robo = {
			theme = "escondite",
			shots = [
				{ d = 6, txt = "En 1871, la Compañía Ventura pagaba los sábados. Los sábados que pagaba.", art = _MCampaignCine_CINES_robo_shots_art },
				{
					d = 6.5, txt = "El 2 de mayo, seis hombres pararon el carro de la nómina. Cuatro mil cien pesos. No hubo que disparar.",
					art = _MCampaignCine_CINES_robo_shots_art_2,
				 },
				{
					d = 6.5, txt = "La repartieron esa misma noche, puerta por puerta, entre los ciento trece del Turno Seis. Casi todos se la gastaron en zapatos.",
					art = _MCampaignCine_CINES_robo_shots_art_3,
				 },
				{
					d = 7, txt = "Luego se escondieron, y uno de ellos talló una frase en la mesa. «O salíamos todos, o no salía ninguno.»",
					art = _MCampaignCine_CINES_robo_shots_art_4,
				 },
				{
					d = 6.5, txt = "La noche del 24 de junio, uno de los seis no podía dormir. Tenía una hija y no se lo había dicho a nadie.",
					art = _MCampaignCine_CINES_robo_shots_art_5,
				 },
			],
		 },
		carreta = {
			theme = "escondite",
			shots = [
				{
					d = 6, txt = "La carreta se fue cuesta abajo, sin farol. No dijo adiós. Ninguno de los dos supo cómo.", art = _MCampaignCine_CINES_carreta_shots_art,
				 },
				{ d = 5, txt = "Contaste hasta cien. Luego hasta otros cien. Luego oíste caballos.", art = _MCampaignCine_CINES_carreta_shots_art_2 },
			],
		 },
		horca = {
			theme = "cementerio",
			shots = [
				{ d = 5.5, txt = "No dio tiempo a salir todos. Así que no salió ninguno.", art = _MCampaignCine_CINES_horca_shots_art },
				{
					d = 7,
					txt = "Cuatro días después, un hombre con manguitos entró en el calabozo. A cinco de ellos les enseñó un papel firmado. No llevaba fecha. «Ya la pondrán», dijo.",
					art = _MCampaignCine_CINES_horca_shots_art_2,
				 },
				{ d = 5.5, txt = "Al sexto no le enseñaron nada. Se lo leyó a los otros cinco en la cara.", art = _MCampaignCine_CINES_horca_shots_art_3 },
				{ d = 6, txt = "28 de junio de 1871. Las doce en punto.", art = _MCampaignCine_CINES_horca_shots_art_4 },
				{
					d = 7, txt = "Esa noche alguien enterró a cinco juntos. Y a uno aparte, en alto, donde la tierra está seca.",
					art = _MCampaignCine_CINES_horca_shots_art_5,
				 },
				{
					d = 7, txt = "En agosto la mina se tragó un turno entero. La Compañía encendió los hornos y no volvió a apagarlos. El humo tapó el sol.",
					art = _MCampaignCine_CINES_horca_shots_art_6,
				 },
				{ d = 6.5, txt = "Seis años después, algo tibio y violeta llegó por debajo hasta la sexta tumba.", art = _MCampaignCine_CINES_horca_shots_art_7 },
			],
		 },
		acto1 = {
			theme = "entranas",
			shots = [
				{ d = 6, txt = "Abel Cuervo se quedó sentado contra el poste, con la bala que te guardaba en la mano.", art = _MCampaignCine_CINES_acto1_shots_art },
				{ d = 6, txt = "Seis años creyendo una cosa. La cosa tenía tu letra.", art = _MCampaignCine_CINES_acto1_shots_art_2 },
				{ d = 6, txt = "Debajo de la mina, muy abajo, seguía sonando el silbato de las seis.", art = _MCampaignCine_CINES_acto1_shots_art_3 },
			],
		 },
		bajada = {
			theme = "entranas",
			shots = [{
				d = 6.5, txt = "El ascensor es para doce. El 7 de agosto bajaron ciento trece, en diez viajes. En la casilla de subida hay una raya.",
				art = _MCampaignCine_CINES_bajada_shots_art,
			 }],
		 },
		santavela = {
			theme = "cementerio",
			shots = [{
				d = 6.5, txt = "Santa Vela apuntaba a todos los muertos del valle. Un año vendió el libro y se compró un tejado.",
				art = _MCampaignCine_CINES_santavela_shots_art,
			 }],
		 },
		acto2 = {
			theme = "cementerio",
			shots = [
				{
					d = 6, txt = "Dos papeles encima de la mesa de un muerto. Uno dice cuándo te enterraron. El otro dice cuándo firmaste.",
					art = _MCampaignCine_CINES_acto2_shots_art,
				 },
				{ d = 6, txt = "28 de junio. 3 de julio. Cinco días. Nadie firma desde ahí abajo.", art = _MCampaignCine_CINES_acto2_shots_art_2 },
				{ d = 6, txt = "En algún despacho hay un hombre que sabe hacer tu erre.", art = _MCampaignCine_CINES_acto2_shots_art_3 },
			],
		 },
		direccion = {
			theme = "direccion",
			shots = [{ d = 6.5, txt = "Buscabas una cara. Lo que hay es un edificio, y todo el mundo es amabilísimo.", art = _MCampaignCine_CINES_direccion_shots_art }],
		 },
		libros = {
			theme = "direccion",
			shots = [
				{ d = 6, txt = "«4 de julio. Por imitar una firma, doce pesos.»", art = _MCampaignCine_CINES_libros_shots_art },
				{
					d = 6.5, txt = "No os vendió nadie. Ni uno. Seis hombres murieron creyendo lo contrario porque salía más barato.",
					art = _MCampaignCine_CINES_libros_shots_art_2,
				 },
				{ d = 6, txt = "Y un reloj de niña. Eso sí lo hiciste tú.", art = _MCampaignCine_CINES_libros_shots_art_3 },
			],
		 },
		linde = {
			theme = "linde",
			shots = [{
				d = 6.5, txt = "Donde se acaba el humo hay una línea en el suelo. Al otro lado hace sol. Te pica en las manos.",
				art = _MCampaignCine_CINES_linde_shots_art,
			 }],
		 },
		vado = {
			theme = "linde",
			shots = [
				{
					d = 6.5, txt = "Está a nueve días de camino. Es la distancia más corta que ha habido nunca entre vosotros.",
					art = _MCampaignCine_CINES_vado_shots_art,
				 },
				{ d = 6, txt = "Mientras aquella mina siga abierta, eres de la mina.", art = _MCampaignCine_CINES_vado_shots_art_2 },
			],
		 },
		desague = {
			theme = "desague",
			shots = [{ d = 6, txt = "Toda el agua del valle pasa por aquí. Al lado hay una oficina con un perchero.", art = _MCampaignCine_CINES_desague_shots_art }],
		 },
		alba = {
			theme = "alba",
			shots = [
				{ d = 6.5, txt = "La rueda pesaba como pesan las cosas que se debían haber hecho antes. Giró.", art = _MCampaignCine_CINES_alba_shots_art },
				{
					d = 6.5, txt = "El agua bajó por las galerías buscando a cada uno. No los ahogó. Los apagó, como se apaga una lámpara al irse a la cama.",
					art = _MCampaignCine_CINES_alba_shots_art_2,
				 },
				{
					d = 7, txt = "Los hornos se apagaron uno a uno. Y una mañana, la primera en seis años, en Última Agua hubo que entornar los ojos.",
					art = _MCampaignCine_CINES_alba_shots_art_3,
				 },
				{
					d = 8, txt = "En la orilla del Bermejo, un hombre metió un pie en el agua. Le dolió. Se rio, porque le dolía. Y echó a andar.",
					art = _MCampaignCine_CINES_alba_shots_art_4,
				 },
			],
		 },
		vigilia = {
			theme = "pueblo",
			shots = [
				{
					d = 6.5, txt = "Dejaste la rueda como estaba. No es que fuera fácil. Es que era para siempre, y para siempre da tiempo a pensarlo.",
					art = _MCampaignCine_CINES_vigilia_shots_art,
				 },
				{
					d = 7, txt = "Los hornos siguen encendidos. Abajo suena un silbato y ciento trece hombres se levantan. Ahora sois ciento catorce.",
					art = _MCampaignCine_CINES_vigilia_shots_art_2,
				 },
				{
					d = 7, txt = "Los domingos subes a la linde y miras el sol desde este lado. Al otro lado alguien, algunas tardes, mira el humo.",
					art = _MCampaignCine_CINES_vigilia_shots_art_3,
				 },
			],
		 },
	 }
	ROOM_CINE = { ascensor = "bajada", camposanto = "santavela", vestibulo = "direccion", linde = "linde", aliviadero = "desague" }
	Cine._arranca()


static func _MCampaignCine_CINES_robo_shots_art(g = null, t = null, _x = null):
	Kine.sky(g, Kine.LATON)
	Kine.hills(g, 176, 18, "#4a3320", 1, t * 4)
	Kine.hills(g, 200, 10, "#2a1b13", 3, t * 8)
	Kine.mine(g, 300, 214, 1.25, "#120a0a")
	Kine.smoke(g, 385, 140, t, 7, "#2c1f1a")
	MArtPixel.R(g, 0, 212, CW2, 60, "#2c1d15")
	for i in 11:
		Kine.man(g, 30 + i * 24 + t * 3, 236 + i % 3 * 5, 38 + i % 2 * 3, { lean = 3, walk = t * 2.4 + i, hat = i % 3 == 0, c = "#07050a" })

static func _MCampaignCine_CINES_robo_shots_art_2(g = null, t = null, _x = null):
	Kine.sky(g, Kine.ROJO, sin(t * 0.3) * 8)
	Kine.sun(g, 330, 104, 26, "#ffb93e", "#ee7a22")
	Kine.hills(g, 170, 26, "#5a1a17", 2, t * 20)
	Kine.hills(g, 200, 8, "#24090d", 5, t * 60)
	MArtPixel.R(g, 0, 206, CW2, 64, "#2a0c10")
	Kine.wagon(g, 366, 216, 0.9, t * 3)
	Kine.horse(g, 442, 216, 0.75, t)
	for i in 6:
		Kine.rider(g, 36 + i * 44 + sin(t * 0.8 + i) * 5 + t * 5, 226 + i % 2 * 9, 0.62, t + i * 0.7, "#07050a")
	for i2 in 30:
		var x2 = CW2 - JS.mod(t * 190 + i2 * 57, CW2 + 40)
		g.globalAlpha = 0.4
		MArtPixel.D(g, x2, 226 + i2 % 5 * 6, 3 + i2 % 4, "#6d2a1d")
	g.globalAlpha = 1

static func _MCampaignCine_CINES_robo_shots_art_3(g = null, t = null, u = null):
	Kine.sky(g, Kine.NOCHE)
	Kine.stars(g, t)
	Kine.moon(g, 70, 46)
	for i in 5:
		Kine.house(g, 60 + i * 96, 214, 1.05, "#0c0a14", "#14111f", "#ffb93e" if i * 0.18 < u else "#1f1b2b")
	MArtPixel.R(g, 0, 213, CW2, 60, "#07060c")
	for i2 in 5:
		if i2 * 0.18 < u:
			Kine.lamp(g, 45 + i2 * 96, 193, 12, t)
			MArtPixel.R(g, 76 + i2 * 96, 208, 5, 5, "#d9a441")
	Kine.man(g, 20 + u * 440, 232, 46, { hat = true, coat = true, walk = t * 6 })
	Kine.man(g, -14 + u * 440, 236, 42, { walk = t * 6 + 2 })

static func _MCampaignCine_CINES_robo_shots_art_4(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0a0709")
	for i in 12:
		MArtPixel.R(g, i * 42, 0, 1, 220, "#1c1210")
	MArtPixel.R(g, 0, 40, CW2, 8, "#150d0c")
	g.globalAlpha = 1
	for k in range(5, 0, -1):
		g.globalAlpha = 0.09
		MArtPixel.D(g, 240, 156, k * 30 + sin(t * 8) * 2, "#ee7a22")
	g.globalAlpha = 1
	MArtPixel.R(g, 0, 222, CW2, 50, "#0d0808")
	var S = [[118, 1, { hat = true }], [166, 1, {}], [206, 1, { hat = true }], [276, -1, {}], [318, -1, { hat = true }], [366, -1, { hat = true, coat = true }]]
	for i2 in S.size():
		var _d = S[i2]
		var x2 = JS.at(_d, 0)
		var f = JS.at(_d, 1)
		var o = JS.at(_d, 2)
		Kine.man(g, x2, 226, 66, JS.une([{"sit": true, "f": f, "lean": sin(t * 0.9 + i2 * 2) * 1.2 + 2, "arms": "give" if i2 == 2 else ""}, JS.dic(o), {"c": JS.at(["#1a0f0e", "#140c0c"], i2 % 2)}]))
	Kine.table(g, 242, 226, 190, "#2d1a12")
	MArtPixel.R(g, 238, 186, 5, 14, "#dfcd9f")
	Kine.lamp(g, 240, 182, 22, t)

static func _MCampaignCine_CINES_robo_shots_art_5(g = null, t = null, _x = null):
	Kine.sky(g, Kine.NOCHE, t * 2)
	Kine.stars(g, t, 80, 150)
	Kine.moon(g, 360, 60, 22)
	Kine.hills(g, 190, 20, "#101227", 2)
	Kine.house(g, 120, 218, 1.4, "#07060c", "#0b0913", "#b8681f")
	Kine.lamp(g, 99, 189, 20, t)
	MArtPixel.R(g, 0, 216, CW2, 60, "#050409")
	Kine.man(g, 268, 232, 74, { hat = true, coat = true, lean = sin(t * 0.8) })
	for i in 6:
		MArtPixel.R(g, 285 + sin(t + i) * 3 + i, 172 - i * 6 - JS.mod(t * 2, 6), 3, 3, "#4b4a66")

static func _MCampaignCine_CINES_carreta_shots_art(g = null, t = null, _x = null):
	Kine.sky(g, Kine.NOCHE)
	Kine.stars(g, t, 90, 140)
	Kine.moon(g, 80, 50, 20)
	Kine.hills(g, 180, 24, "#12142a", 2, t * 6)
	Kine.hills(g, 210, 12, "#0a0a16", 5, t * 14)
	MArtPixel.R(g, 0, 224, CW2, 50, "#050409")
	var x2 = 200 + t * 22
	Kine.wagon(g, x2, 230 + sin(t * 6), 0.8, t)
	Kine.horse(g, x2 + 70, 230, 0.68, t * 0.7)
	Kine.man(g, x2 + 26, 208, 34, { sit = true, braid = true })
	Kine.man(g, x2 - 24, 206, 26, { sit = true, bun = true, f = -1, arms = "up" if t > 2.4 else "" })
	Kine.man(g, 90, 236, 78, { hat = true, coat = true })

static func _MCampaignCine_CINES_carreta_shots_art_2(g = null, t = null, u = null):
	Kine.sky(g, Kine.NOCHE)
	Kine.stars(g, t, 50)
	Kine.hills(g, 176, 30, "#101227", 4)
	for i in 16:
		var x = 470 - i * 15 - u * 60
		var y = 172 + sin(i * 1.3) * 9 + i * 1.5
		if i / 16.0 < u * 1.5:
			Kine.lamp(g, x, y, 8 + i % 3 * 2, t + i, "#ee7a22")
	MArtPixel.R(g, 0, 222, CW2, 60, "#050409")
	Kine.man(g, 120, 238, 96, { hat = true, coat = true, lean = 1 })

static func _MCampaignCine_CINES_horca_shots_art(g = null, t = null, u = null):
	Kine.sky(g, Kine.ROJO)
	MArtPixel.R(g, 0, 210, CW2, 60, "#0a0508")
	Kine.house(g, 240, 216, 1.7, "#0b0609", "#12080b")
	Kine.lamp(g, 206, 178, 40 + u * 30, t, "#ee7a22")
	Kine.smoke(g, 230, 130, t, 8, "#1c0b0e", 60)
	for i in 6:
		Kine.man(g, 170 + i * 28, 236, 52, { arms = "up", hat = i % 2 == 0 })
	for i2 in 10:
		var s = 1 if i2 < 5 else -1
		var x = 10 + i2 * 28 if i2 < 5 else 350 + (i2 - 5) * 28
		Kine.man(g, x, 250 + i2 % 2 * 6, 62, { hat = true, coat = true, f = s, arms = "gun" })

static func _MCampaignCine_CINES_horca_shots_art_2(g = null, t = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#1a1622")
	MArtPixel.P(g, "#3a3450", [330, 0, 400, 0, 250, 236, 120, 236])
	for i in 9:
		MArtPixel.R(g, 330 + i * 16, 0, 4, 236, "#06050a")
	MArtPixel.R(g, 0, 232, CW2, 40, "#07060a")
	for i2 in 5:
		Kine.man(g, 60 + i2 * 38, 238, 74 - i2 % 2 * 6, { lean = 3, arms = "back", hat = false, c = "#040308" })
	Kine.man(g, 296, 238, 72, { f = -1, arms = "give", c = "#040308" })
	MArtPixel.R(g, 262, 180, 16, 20, "#dfcd9f")
	for i3 in 4:
		MArtPixel.R(g, 264, 184 + i3 * 3, 10 - i3 % 2 * 3, 1, "#33241c")
	Kine.lamp(g, 270, 170, 18, t)

static func _MCampaignCine_CINES_horca_shots_art_3(g = null, t = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0b070a")
	for i in 5:
		var x = 60 + i * 90
		var b = sin(t * 0.7 + i) * 1.5
		MArtPixel.P(g, "#1a1013", [x - 34, 270, x - 26, 196 + b, x + 26, 196 + b, x + 34, 270])
		MArtPixel.D(g, x, 156 + b, 24, "#231519")
		MArtPixel.P(g, "#120a0d", [x - 26, 146 + b, x - 20, 126 + b, x + 20, 126 + b, x + 26, 146 + b])
		MArtPixel.R(g, x - 11, 154 + b, 7, 2, "#e53d34" if JS.gt(t, 1 + i * 0.5) else "#dfcd9f")
		MArtPixel.R(g, x + 5, 154 + b, 7, 2, "#e53d34" if JS.gt(t, 1 + i * 0.5) else "#dfcd9f")

static func _MCampaignCine_CINES_horca_shots_art_4(g = null, t = null):
	var d = max(0, t - 3.4)
	Kine.sky(g, ["#f7ecca", "#f7ecca", "#f7ecca"] if d > 0 and d < 0.12 else Kine.ALBA)
	Kine.sun(g, 240, 60, 24, "#fff0b4", "#ffb93e")
	Kine.hills(g, 186, 14, "#5e2a2e", 3)
	MArtPixel.R(g, 0, 216, CW2, 60, "#2c161b")
	Kine.gallows(g, 60, 222, 360, 6, d, t)
	for i in 18:
		Kine.man(g, 8 + i * 27, 266 + i % 3 * 4, 40, { hat = i % 3 > 0, dress = i % 4 == 1 })
	if d > 0 and d < 0.5:
		Kine.dark(g, 0.5 - d)

static func _MCampaignCine_CINES_horca_shots_art_5(g = null, t = null):
	Kine.sky(g, Kine.NOCHE)
	Kine.stars(g, t, 70)
	Kine.moon(g, 400, 46)
	MArtPixel.P(g, "#0d0e1d", [0, 214, 180, 206, 300, 176, 400, 168, 480, 172, 480, 270, 0, 270])
	for i in 5:
		var x = 40 + i * 28
		MArtPixel.R(g, x, 190 - i, 3, 22, "#04040a")
		MArtPixel.R(g, x - 5, 196 - i, 13, 3, "#04040a")
		MArtPixel.P(g, "#090a16", [x - 9, 214, x, 208, x + 12, 214])
	Kine.man(g, 350, 172, 56, { coat = true, dress = true, lean = 4, arms = "give" })
	var k = sin(t * 2.2)
	MArtPixel.L(g, 366, 146, 388, 168 + k * 6, 2, "#04040a")
	MArtPixel.P(g, "#04040a", [382, 164 + k * 6, 394, 164 + k * 6, 392, 176 + k * 6, 384, 176 + k * 6])
	MArtPixel.P(g, "#07070f", [396, 172, 412, 160, 432, 172])
	Kine.lamp(g, 338, 160, 14, t)

static func _MCampaignCine_CINES_horca_shots_art_6(g = null, t = null, u = null):
	Kine.sky(g, Kine.LATON)
	Kine.sun(g, 300, 70, 24, "#f2dfae", "#dcb978")
	Kine.hills(g, 184, 16, "#3a2619", 1)
	Kine.mine(g, 200, 220, 1.4, "#0d0708")
	MArtPixel.R(g, 0, 218, CW2, 60, "#0a0607")
	JS.put(g, "globalAlpha", 0.95)
	for i in 26:
		var k = MWorld.clamp(u * 2.2 - i * 0.045, 0, 1)
		if k > 0:
			MArtPixel.D(g, 290 + sin(i * 2.4 + t * 0.2) * 230 * k, 130 - i % 7 * 20 * k, 10 + k * 40, "#2a1c15" if i % 2 else "#1e1410")
	JS.put(g, "globalAlpha", 1)

static func _MCampaignCine_CINES_horca_shots_art_7(g = null, t = null, u = null):
	MArtPixel.R(g, 0, 0, CW2, 122, "#3a2a1c")
	Kine.hills(g, 120, 5, "#1c1210", 2)
	for i in 40:
		MArtPixel.D(g, i * 71 % CW2, 140 + i * 37 % 120, 2 + i % 3, "#2c1c17")
	for i2 in 6:
		var x = 40 + i2 * 80
		var y = 270
		for j in range(ceili(14 * u * 1.4)):
			var nx = x + (240 - x) * 0.13 + sin(j * 2 + i2) * 7
			var ny = y - 8
			MArtPixel.L(g, x, y, nx, ny, 3, "#633079")
			MArtPixel.L(g, x, y, nx, ny, 1, "#dfb4f0")
			x = nx
			y = ny
	var k = MWorld.clamp((t - 3.6) * 1.3, 0, 1)
	MArtPixel.limb(g, "#07050a", 240, 150, 15, 240, 124 - k * 42, 11)
	for i3 in range(-2, 3):
		MArtPixel.limb(g, "#07050a", 240 + i3 * 3, 124 - k * 42, 4, 240 + i3 * 7, 108 - k * 42 - (2 - abs(i3)) * 4, 3)
	if k < 0.1:
		MArtPixel.R(g, 0, 124, CW2, 20, "#1c1210")

static func _MCampaignCine_CINES_acto1_shots_art(g = null, t = null, _x = null):
	Kine.sky(g, Kine.LATON)
	Kine.hills(g, 190, 14, "#3a2619", 1)
	Kine.gallows(g, 230, 226, 210, 0, 0, t)
	MArtPixel.R(g, 0, 222, CW2, 60, "#0c0709")
	Kine.man(g, 212, 230, 64, { sit = true, hat = true, f = -1, lean = -3 })
	Kine.man(g, 110, 234, 78, { hat = true, coat = true })
	for i in 3:
		var u = fmod(t * 0.2 + i / 3.0, 1)
		MArtPixel.P(g, "#07050a", [300 - u * 260, 60 + i * 20, 308 - u * 260, 55 + i * 20 + sin(t * 8 + i) * 4, 316 - u * 260, 60 + i * 20, 308 - u * 260, 62 + i * 20])

static func _MCampaignCine_CINES_acto1_shots_art_2(g = null, t = null, u = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0d0809")
	Kine.paper(g, 130, 30, 220, 200, 9, min(1, u * 1.6), 3)
	if u > 0.55:
		Kine.sign_(g, 180, 190, min(1, (u - 0.55) * 3))

static func _MCampaignCine_CINES_acto1_shots_art_3(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#080508")
	MArtPixel.P(g, "#1a1013", [200, 0, 280, 0, 310, 270, 170, 270])
	for i in 9:
		MArtPixel.R(g, 196 - i * 2, JS.mod(i * 38 + t * 30, 300) - 20, 88 + i * 4, 4, "#2d1b14")
	MArtPixel.R(g, 238, 0, 3, 130, "#57545a")
	MArtPixel.P(g, "#07050a", [206, 130, 274, 130, 274, 190, 206, 190])
	Kine.lamp(g, 240, 150, 20, t)
	Kine.man(g, 240, 188, 48, { hat = true, coat = true, c = "#07050a" })
	for i2 in 12:
		Kine.lamp(g, 30 + i2 * 38, 250 + sin(i2 * 2) * 8, 5, t + i2, "#a363bb")

static func _MCampaignCine_CINES_bajada_shots_art(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0b0709")
	for i in 14:
		var y = JS.mod(i * 34 - t * 46, 340)
		MArtPixel.R(g, 60, y + 340 if y < -20 else y, 360, 5, "#1f1412")
	for x2 in [96, 376]:
		MArtPixel.R(g, x2, 0, 8, CH2, "#2d1b14")
	MArtPixel.R(g, 120, 30, 240, 8, "#57545a")
	MArtPixel.R(g, 120, 214, 240, 12, "#2e2c31")
	for x3 in [120, 354]:
		MArtPixel.R(g, x3, 30, 6, 190, "#2e2c31")
	Kine.lamp(g, 240, 60, 26, t)
	for i2 in 12:
		if sin(t * 0.7 + i2 * 3) > -0.4:
			g.globalAlpha = 0.35
			Kine.man(g, 142 + i2 * 18, 214, 62 + i2 % 3 * 5, { c = "#3a2a3e" })
	g.globalAlpha = 1
	Kine.man(g, 240, 214, 74, { hat = true, coat = true, c = "#060406" })

static func _MCampaignCine_CINES_santavela_shots_art(g = null, t = null, _x = null):
	Kine.sky(g, Kine.LATON, t * 2)
	Kine.hills(g, 200, 20, "#3a2a22", 2, t * 5)
	MArtPixel.P(g, "#0d0809", [150, 226, 150, 130, 200, 96, 250, 130, 250, 226])
	MArtPixel.P(g, "#0d0809", [252, 226, 252, 60, 270, 22, 288, 60, 288, 226])
	MArtPixel.R(g, 267, 8, 4, 18, "#0d0809")
	MArtPixel.R(g, 262, 12, 14, 3, "#0d0809")
	for i in 4:
		MArtPixel.R(g, 164 + i * 20, 160, 7, 20, "#b8681f")
	MArtPixel.P(g, "#0a0607", [0, 270, 0, 240, 150, 222, 330, 222, 480, 246, 480, 270])
	for i2 in 14:
		var x2 = 14 + i2 * 34
		MArtPixel.R(g, x2, 236 - abs(7 - i2), 3, 16, "#050304")
		MArtPixel.R(g, x2 - 4, 240 - abs(7 - i2), 11, 2, "#050304")
	Kine.man(g, 60 + t * 6, 262, 52, { hat = true, coat = true, walk = t * 3 })

static func _MCampaignCine_CINES_acto2_shots_art(g = null, t = null, u = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0d090b")
	Kine.paper(g, 40, 40, 180, 190, 11, min(1, u * 1.8), 5)
	Kine.paper(g, 260, 40, 180, 190, 8, min(1, u * 1.8), 8)
	if u > 0.4:
		MArtPixel.R(g, 60, 118, 134, 2, "#b71d2a")
		MArtPixel.R(g, 60, 134, 134, 2, "#b71d2a")
	if u > 0.62:
		MArtPixel.O(g, 340, 206, 26, "#b71d2a", 0, MArtPixel.TAU_, 2)

static func _MCampaignCine_CINES_acto2_shots_art_2(g = null, t = null, u = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0b0709")
	MArtPixel.P(g, "#17100e", [90, 60, 390, 60, 360, 250, 120, 250])
	Kine.man(g, 0, 0, 1)
	MArtPixel.P(g, "#07050a", [150, 190, 330, 184, 336, 214, 150, 220])
	MArtPixel.D(g, 160, 196, 15, "#07050a")
	MArtPixel.P(g, "#07050a", [130, 180, 176, 172, 174, 178, 132, 187])
	for i in 5:
		if u * 7 > i:
			MArtPixel.L(g, 214 + i * 14, 90, 212 + i * 14, 124, 3, "#b71d2a" if i == 4 else "#8f8b8c")

static func _MCampaignCine_CINES_acto2_shots_art_3(g = null, t = null, u = null):
	Kine.sky(g, Kine.TINTA)
	MArtPixel.P(g, "#0a0a18", [0, 200, 480, 200, 480, 270, 0, 270])
	Kine.man(g, 250, 214, 104, { sit = true, f = -1, lean = 5, arms = "give", c = "#05050d" })
	Kine.table(g, 190, 214, 150, "#0d0d20")
	Kine.lamp(g, 150, 156, 26, t, "#9d9ae0")
	MArtPixel.R(g, 148, 160, 4, 28, "#05050d")
	for i in 9:
		MArtPixel.R(g, 350 + i % 3 * 36, 40 + int(i / 3.0) * 46, 28, 36, "#4d4a8c" if i / 9.0 < u else "#161733")

static func _MCampaignCine_CINES_direccion_shots_art(g = null, t = null, _x = null):
	Kine.sky(g, Kine.TINTA)
	for k in 4:
		for i in 12:
			var s = 1 + k * 0.5
			var x2 = 240 + (i - 5.5) * 34 * s
			var y = 70 + k * 42
			MArtPixel.R(g, x2 - 12 * s, y, 24 * s, 3, "#05050d")
			Kine.man(g, x2, y + 20 * s, 28 * s, { sit = true, lean = sin(t * 3 + i + k) + 2, c = JS.at(["#1a1b3a", "#12132a", "#0b0c1c", "#05050d"], k) })
			if (i + k + floori(t * 2)) % 5 == 0:
				MArtPixel.R(g, x2 + 5 * s, y - 5 * s, 6 * s, 5 * s, "#b9b6e8")
	Kine.man(g, 240, 268, 78, { hat = true, coat = true, c = "#020208" })

static func _MCampaignCine_CINES_libros_shots_art(g = null, t = null, u = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0a0a14")
	Kine.paper(g, 110, 40, 260, 190, 12, min(1, u * 2), 11)
	MArtPixel.R(g, 118, 126, 236 * min(1, u * 2.4), 12, "#ffb93e55")
	for i in 12:
		if u * 16 > i + 3:
			MArtPixel.D(g, 128 + i * 20, 250, 7, "#07050a")
			MArtPixel.D(g, 128 + i * 20, 249, 6, "#d9a441")

static func _MCampaignCine_CINES_libros_shots_art_2(g = null, t = null, u = null):
	Kine.sky(g, Kine.ROJO)
	MArtPixel.R(g, 0, 218, CW2, 60, "#0a0508")
	var n = min(6, u * 9)
	for i in 6:
		g.globalAlpha = MWorld.clamp(1.1 - (u * 1.3 - i * 0.12), 0.18, 1) if i < 5 else 1
		Kine.man(g, 70 + i * 68, 232, 86, { hat = i != 1 and i != 3, coat = i == 0 or i == 5, c = "#07050a" })
	g.globalAlpha = 1

static func _MCampaignCine_CINES_libros_shots_art_3(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#0b0709")
	var x2 = 240
	var y = 130
	for k in range(4, 0, -1):
		g.globalAlpha = 0.08
		MArtPixel.D(g, x2, y, 60 + k * 18, "#ffb93e")
	g.globalAlpha = 1
	MArtPixel.D(g, x2, y, 60, "#2d1b14")
	MArtPixel.D(g, x2, y, 57, "#bd9355")
	MArtPixel.D(g, x2, y, 49, "#f7ecca")
	for i in 12:
		var a = i * MArtPixel.TAU_ / 12.0
		MArtPixel.L(g, x2 + cos(a) * 41, y + sin(a) * 41, x2 + cos(a) * 46, y + sin(a) * 46, 2, "#33241c")
	var j = floori(t) % 2 * 0.05
	MArtPixel.L(g, x2, y, x2 + sin(j) * 36, y - cos(j) * 36, 2, "#33241c")
	MArtPixel.L(g, x2, y, x2 + 1, y - 24, 3, "#33241c")
	MArtPixel.D(g, x2, y, 3, "#b71d2a")
	MArtPixel.R(g, x2 - 6, y - 74, 12, 14, "#bd9355")
	MArtPixel.O(g, x2, y - 82, 10, "#bd9355", 0, MArtPixel.TAU_, 3)

static func _MCampaignCine_CINES_linde_shots_art(g = null, t = null, _x = null):
	Kine.sky(g, Kine.AZUL, t * 2)
	Kine.sun(g, 370, 70, 24, "#fff6cf", "#ffd98a")
	Kine.hills(g, 176, 26, "#c06a45", 2, t * 5)
	Kine.hills(g, 206, 12, "#8c3f2e", 4, t * 10)
	MArtPixel.P(g, "#b5553a", [0, 270, 0, 232, 480, 226, 480, 270])
	for i in 26:
		var x2 = i * 23 % 190 - 30
		var y = i * 47 % 240
		g.globalAlpha = 0.8
		MArtPixel.D(g, x2 + sin(t * 0.4 + i) * 10, y, 26 + i % 4 * 6, "#6b4b2f" if i % 2 else "#4e3521")
	g.globalAlpha = 1
	Kine.man(g, 180 + t * 5, 246, 76, { hat = true, coat = true, walk = t * 2.4 })

static func _MCampaignCine_CINES_vado_shots_art(g = null, t = null, _x = null):
	Kine.sky(g, Kine.AZUL)
	Kine.sun(g, 400, 80, 18, "#fff6cf", "#ffd98a")
	Kine.hills(g, 150, 18, "#a8573d", 2)
	MArtPixel.P(g, "#7c3a2a", [240, 180, 480, 168, 480, 270, 240, 270])
	Kine.water(g, 196, t, "#3f6a8a", "#d6e6dc")
	Kine.man(g, 130, 236, 80, { hat = true, coat = true, kneel = true })
	for i in 9:
		MArtPixel.P(g, "#4c1f18", [300 + i * 19, 186 - i * 1.8, 306 + i * 19, 185 - i * 1.8, 306 + i * 19, 188 - i * 1.8, 300 + i * 19, 189 - i * 1.8])

static func _MCampaignCine_CINES_vado_shots_art_2(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#2e5573")
	Kine.water(g, 0, t, "#2e5573", "#7fa7b4")
	MArtPixel.P(g, "#07050a", [204, 60, 222, 30, 262, 30, 278, 60, 312, 68, 170, 68])
	MArtPixel.D(g, 240, 82, 30, "#07050a")
	MArtPixel.P(g, "#07050a", [150, 270, 180, 130, 300, 130, 330, 270])
	for i in 7:
		var x2 = 240 + (i - 3) * 14
		var y = 270
		for j in 12:
			var nx = x2 + sin(j * 1.7 + i + t) * 6
			var ny = y - 11
			MArtPixel.L(g, x2, y, nx, ny, 2, "#a363bb")
			x2 = nx
			y = ny
	for i2 in 12:
		MArtPixel.R(g, 0, JS.mod(i2 * 24 + t * 16, 270), CW2, 1, "#9fc2c6")

static func _MCampaignCine_CINES_desague_shots_art(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#081014")
	for k in 5:
		var r = 130 - k * 22
		MArtPixel.D(g, 240, 128, r, JS.at(["#0e1a20", "#122630", "#173542", "#1d4656", "#07090c"], k))
	Kine.water(g, 214, t, "#12303c", "#5f97a0")
	MArtPixel.R(g, 60, 100, 60, 110, "#050809")
	MArtPixel.R(g, 74, 130, 28, 80, "#c99a3f")
	Kine.lamp(g, 88, 150, 26, t)
	Kine.man(g, 90, 210, 54, { sit = true, c = "#050809" })
	Kine.man(g, 300, 236, 74, { hat = true, coat = true, f = -1, c = "#020404" })

static func _MCampaignCine_CINES_alba_shots_art(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#17303a")
	for i in 9:
		MArtPixel.R(g, i * 60, 0, 4, CH2, "#21454f")
	for i2 in 5:
		g.globalAlpha = 0.12
		MArtPixel.D(g, 230, 120, 60 + i2 * 26, "#6fa8a6")
	g.globalAlpha = 1
	MArtPixel.O(g, 230, 120, 62, "#8f8b8c", 0, MArtPixel.TAU_, 7)
	for i3 in 6:
		var a = t * 0.5 + i3 * MArtPixel.TAU_ / 6.0
		MArtPixel.L(g, 230, 120, 230 + cos(a) * 60, 120 + sin(a) * 60, 5, "#57545a")
	MArtPixel.D(g, 230, 120, 12, "#2e2c31")
	MArtPixel.R(g, 0, 226, CW2, 50, "#04090b")
	Kine.man(g, 170, 234, 100, { hat = true, coat = true, arms = "give", lean = 6, c = "#020404" })

static func _MCampaignCine_CINES_alba_shots_art_2(g = null, t = null, u = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#241a2c")
	for i in 6:
		MArtPixel.R(g, i * 90, 40, 8, 200, "#3a2620")
		MArtPixel.R(g, i * 90, 40, 96, 7, "#3a2620")
	var y = 250 - u * 90
	for i2 in 9:
		Kine.man(g, 40 + i2 * 50, 236, 60, { sit = true, f = 1 if i2 % 2 else -1, c = "#050308" })
		var lit = y > 200 - i2 * 2 and i2 / 9.0 > u - 0.35
		if lit:
			Kine.lamp(g, 48 + i2 * 50, 190, 10, t + i2, "#a363bb")
	g.globalAlpha = 0.72
	Kine.water(g, y, t, "#1d4656", "#8fc4c6")
	g.globalAlpha = 1

static func _MCampaignCine_CINES_alba_shots_art_3(g = null, t = null, u = null):
	Kine.sky(g, Kine.ALBA)
	Kine.sun(g, 240, 190 - u * 90, 34, "#fff0b4", "#ffb93e")
	Kine.hills(g, 200, 14, "#7a3f42", 1)
	g.globalAlpha = MWorld.clamp(1 - u * 1.3, 0, 1)
	for i in 24:
		Kine.puff(g, i * 53 % 480 + u * 60 * (1 if i % 2 else -1), i * 31 % 130 - 10, 34 + i % 3 * 8, "#4a2c2c" if i % 2 else "#5d3a33", "#9a6048")
	g.globalAlpha = 1
	for i2 in 5:
		Kine.house(g, 40 + i2 * 100, 226, 1, "#1c0f14", "#26141a")
	MArtPixel.R(g, 0, 225, CW2, 50, "#14090d")
	for i3 in 10:
		var x = 30 + i3 * 46
		Kine.man(g, x, 246, 42, { hat = i3 % 3 == 1, dress = i3 % 3 == 0, arms = "up" if u > 0.5 and i3 % 2 else "" })
		MArtPixel.P(g, "#0a0406", [x - 6, 247, x + 6, 247, x + (x - 240) * 0.3 + 5, 270, x + (x - 240) * 0.3 - 9, 270])

static func _MCampaignCine_CINES_alba_shots_art_4(g = null, t = null, u = null):
	Kine.sky(g, Kine.AZUL)
	Kine.sun(g, 380, 80, 22, "#fff6cf", "#ffd98a")
	Kine.hills(g, 156, 18, "#b56a48", 2)
	Kine.water(g, 200, t, "#3f7a94", "#e2efe0")
	MArtPixel.P(g, "#7c3a2a", [330, 206, 480, 188, 480, 270, 360, 270])
	Kine.man(g, 90 + u * 230, 240 - max(0, u - 0.8) * 60, 72, { hat = true, coat = true, walk = t * 2.6 })

static func _MCampaignCine_CINES_vigilia_shots_art(g = null, t = null, _x = null):
	MArtPixel.R(g, 0, 0, CW2, CH2, "#14262e")
	for i in 9:
		MArtPixel.R(g, i * 60, 0, 4, CH2, "#1c363f")
	for i2 in 4:
		g.globalAlpha = 0.1
		MArtPixel.D(g, 300, 110, 60 + i2 * 28, "#6fa8a6")
	g.globalAlpha = 1
	MArtPixel.O(g, 300, 110, 62, "#57545a", 0, MArtPixel.TAU_, 7)
	for i3 in 6:
		var a = i3 * MArtPixel.TAU_ / 6.0
		MArtPixel.L(g, 300, 110, 300 + cos(a) * 60, 110 + sin(a) * 60, 5, "#2e2c31")
	MArtPixel.R(g, 0, 226, CW2, 50, "#04090b")
	Kine.man(g, 150 - t * 5, 234, 92, { hat = true, coat = true, f = -1, walk = t * 2, c = "#020404" })

static func _MCampaignCine_CINES_vigilia_shots_art_2(g = null, t = null, _x = null):
	Kine.sky(g, Kine.LATON)
	Kine.mine(g, 330, 220, 1.2, "#0d0708")
	Kine.smoke(g, 412, 150, t, 10, "#241812", 70)
	MArtPixel.R(g, 0, 218, CW2, 60, "#0a0607")
	for i in 13:
		Kine.man(g, 10 + i * 26 + t * 4, 240, 48, { walk = t * 2.4 + i, lean = 3, hat = i == 12, coat = i == 12 })

static func _MCampaignCine_CINES_vigilia_shots_art_3(g = null, t = null, _x = null):
	Kine.sky(g, Kine.AZUL)
	Kine.hills(g, 180, 20, "#a8573d", 2)
	for i in 30:
		g.globalAlpha = 0.85
		Kine.puff(g, i * 29 % 200 - 30 + sin(t * 0.3 + i) * 8, i * 47 % 270, 28 + i % 3 * 8, "#5a4a42" if i % 2 else "#463833", "#8d7a68")
	g.globalAlpha = 1
	MArtPixel.P(g, "#5a2a1f", [0, 270, 0, 232, 480, 214, 480, 270])
	Kine.man(g, 120, 240, 74, { sit = true, hat = true, coat = true, c = "#07050a" })
	Kine.man(g, 410, 218, 40, { sit = true, bun = true, f = -1, c = "#3a1712" })

