class_name MCampaignCaras
extends RefCounted
## SALAS DE MAÑA. Lo que recuerdan las piernas cuando Sexto se duerme junto a la vela: ocho sitios que no están en ningún mapa, cada uno
## hecho alrededor de una sola maña. Al tocar un pincho se empieza otra vez, al instante. Al final hay un cilindro de fonógrafo con una canción.
## Cada sala: need = lo que hay que llevar; oro = tiempo que da la espuela de oro; tema = la canción del cilindro. ops, como en js/rooms.js
# Procede de js/campaign/caras.js

static var CARAS


static func _arranca():
	CARAS = [
		{
			id = "cara_inercia", name = "La zancada", mana = "inercia", biome = "cueva", zone = "polvo", w = 3, h = 1, need = "", oro = 9, tema = "polvo",
			at = [5, 15], meta = [92, 15], hint = "Dash y, a mitad, salto. No lo dejes acabar.",
			ops = "S 14 15 28;S 38 15 54;R 66 12 67 14;S 68 15 87;P 76 11 78", d = "bones 34 15;lantern 9 15;lantern 63 15",
			txt = "Había una zanja en Medina que solo saltaban los perros y tú.",
		 },
		{
			id = "cara_rasante", name = "A ras de tierra", mana = "rasante", biome = "entranas", zone = "entranas", w = 3, h = 1, need = "", oro = 7,
			tema = "entranas", at = [4, 15], meta = [92, 15], hint = "Dash en diagonal contra el suelo y salto al rozarlo. El techo no perdona otra cosa.",
			ops = "R 10 2 88 10;S 17 15 29;S 36 15 49;S 56 15 69;S 75 15 87", d = "rail 4 15;lantern 32 15;lantern 53 15;lantern 72 15",
			txt = "La galería baja. Quien levantaba la cabeza volvía con menos cabeza.",
		 },
		{
			id = "cara_coz", name = "La pared contesta", mana = "coz", biome = "fundicion", zone = "entranas", w = 1, h = 3, need = "", oro = 14,
			tema = "fundicion", at = [5, 51], meta = [6, 15], hint = "En el aire, pegado a una pared, dispárale. Luego, a la de enfrente. Recarga en el rellano.",
			ops = "R 2 2 29 50;A 2 45 19 50;A 15 30 19 44;A 15 25 27 29;A 23 13 27 24;A 4 9 27 14;S 12 51 19;S 23 30 27;S 11 15 17", d = "gear 7 48;lantern 4 51",
			txt = "Un tiro de chimenea. La única salida es convencer a las paredes.",
		 },
		{
			id = "cara_cuchillos", name = "Andar sobre cuchillos", mana = "pogo", biome = "catacumba", zone = "consagrada", w = 3, h = 1, need = "", oro = 10,
			tema = "catacumba", at = [5, 15], meta = [92, 15], hint = "En el aire, abajo y culatazo: los pinchos también sirven de escalón.",
			ops = "S 10 15 88;R 24 2 27 8;R 33 13 34 17;R 45 2 47 9;R 54 11 55 17;R 66 2 72 9;R 80 12 80 17", d = "candles 6 15;candles 92 15",
			txt = "Las monjas lo llamaban penitencia. Los niños del Turno lo llamaban jugar.",
		 },
		{
			id = "cara_plomada", name = "Ancla y muelle", mana = "rebote", biome = "polvorin", zone = "polvo", w = 3, h = 2, need = "w_recortada&h_salto",
			oro = 12, tema = "polvorin", at = [5, 16], meta = [90, 14], hint = "Escopeta hacia abajo mientras caes. Al clavarte, salta.",
			ops = "R 2 16 9 32;R 24 23 26 32;R 42 20 44 32;R 42 2 44 12;R 62 17 64 32;R 62 2 64 9;R 82 14 93 32;S 27 33 30;S 38 33 41;S 45 33 49;S 57 33 61;S 65 33 69;S 77 33 81",
			d = "keg 14 33;keg 34 33;lantern 53 33;lantern 73 33", txt = "Todo lo que cae fuerte quiere volver a subir. Lo decía Fausto antes de caer.",
		 },
		{
			id = "cara_lazo", name = "Hilo de araña", mana = "honda", biome = "reloj", zone = "consagrada", w = 3, h = 2, need = "h_lazo&h_salto", oro = 11,
			tema = "reloj", at = [5, 22], meta = [91, 20], hint = "Lánzate con el lazo y suéltalo con un salto antes de llegar.",
			ops = "R 2 22 8 32;S 9 33 87;H 17 15;H 28 13;R 34 2 36 14;R 34 24 36 32;H 42 19;H 53 12;R 60 2 62 11;R 60 22 62 32;H 68 16;H 78 12;R 88 20 93 32",
			d = "gear 20 6;gear 48 7;clock 5 20", txt = "Lucía cruzaba el barranco del Bermejo así, por no dar la vuelta. No lo contó nunca. Tú la veías.",
		 },
		{
			id = "cara_prensas", name = "El martillo de las tres", mana = "derrape", biome = "linea", zone = "linea", w = 3, h = 1, need = "", oro = 8.5,
			tema = "linea", at = [4, 15], meta = [92, 15], hint = "Cuando tiemblan, ya es tarde. Cuando suben, es tuya.",
			ops = "R 8 2 90 8;V 14 3 9 15 2.2 0;V 21 3 9 15 2.2 0.5;V 28 3 9 15 2.2 1;S 33 15 41;V 36 3 9 15 2.2 0.3;S 47 15 58;R 52 13 53 17;V 51 4 9 13 2.2 1.1;V 63 3 9 15 1.8 0;V 67 3 9 15 1.8 0.35;V 71 3 9 15 1.8 0.7;V 75 3 9 15 1.8 1.05;S 80 15 87",
			d = "rail 4 15;lantern 45 15;lantern 60 15", txt = "La Línea Muerta no para. Se aprende a pasar entre un golpe y el siguiente.",
		 },
		{
			id = "cara_sexto", name = "El que no se quedó abajo", mana = "todas", biome = "direccion", zone = "direccion", w = 4, h = 2,
			need = "w_recortada&h_salto&h_lazo", last = true, oro = 20, tema = "escondite", at = [5, 33], meta = [122, 12],
			hint = "Todo lo que sabes, una vez cada cosa.",
			ops = "S 14 33 31;R 36 25 38 32;S 39 33 57;R 45 24 46 32;H 52 20;R 58 21 62 32;R 58 2 62 14;S 63 33 90;H 70 15;H 82 14;R 91 22 95 32;R 94 2 96 15;S 96 33 103;R 104 16 106 32;R 104 2 106 10;S 107 33 116;R 117 12 125 32",
			d = "lantern 9 33;lantern 34 33;lantern 60 21;lantern 93 22",
			txt = "Una plaza en la carreta, quince pasos hasta la puerta y nadie detrás. Esta vez, corre.",
		 },
	]
	Caras._arranca()


