class_name MDataSalasConsagrada
extends RefCounted
## ZONA 3: TIERRA CONSAGRADA. Las plataformas "E" solo existen mientras el Ojo Muerto mira.
# Procede de js/data/salas-consagrada.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "montacargas", zone = "consagrada", biome = "catacumba", x = 22, y = 2, w = 1, h = 4, ex = "D0 R0 R2", name = "Montacargas de los Monjes",
			ops = "P 7 66 11;P 19 63 23;P 8 59 12;P 19 56 24;P 12 53 17;H 9 43;H 20 37;H 11 30;P 18 34 23;P 5 27 9;P 18 24 23;P 7 20 12;P 17 17 22;H 14 48",
			foes = "wraith 15 40;gunner 21 34;damned 28 51", obj = "rest r_montacargas 27 15",
			d = "cable 15 2;cable 17 2;wheel 15 3;candles 28 51;candles 26 15;lamp 4 62;lamp 27 46;lamp 5 33;lamp 26 21;lamp 4 13",
		 },
		{
			id = "catacumbas", zone = "consagrada", biome = "catacumba", x = 23, y = 2, w = 3, h = 1, ex = "L0 R0 U1", name = "Catacumbas del Norte",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 16 13 24 14;S 28 14 34;P 29 10 33;R 64 12 74 14;P 78 9 84;K 88 2 89 14",
			foes = "damned 20 13;damned 58 15;wraith 32 10;guardian 69 12", obj = "sign s_catacumbas 9 15",
			d = "niche 12 9;niche 18 8;niche 40 8;niche 60 8;niche 70 7;candles 10 15;candles 36 15;candles 60 15;candles 86 15;coffin 22 13;coffin 66 12;statue 74 12;lamp 47 10;lamp 80 5",
		 },
		{
			id = "osario", zone = "consagrada", biome = "catacumba", x = 26, y = 2, w = 2, h = 1, ex = "L0 R0 D0", name = "El Osario",
			ops = "P 22 11 28;P 32 8 39;R 44 13 52 14;P 6 10 10", foes = "",
			amb = {
				id = "amb_osario", from = 20, to = 54,
				waves = ["damned 26 15;damned 46 13;gunner 35 8", "damned 24 15;damned 50 13;wraith 36 6;damned 40 15", "guardian 50 13;gunner 25 11"],
				say = "Los huesos se cuentan solos", prize = "w_fusil",
			 },
			obj = "item w_fusil 36 8 amb_osario;rest r_osario 58 15",
			d = "niche 8 7;niche 20 7;niche 44 7;niche 54 7;bones 12 15;bones 24 15;bones 38 15;bones 30 15;candles 34 8;candles 46 13;statue 56 15;lamp 26 6;lamp 48 7",
		 },
		{
			id = "capilla", zone = "consagrada", biome = "catacumba", x = 28, y = 2, w = 2, h = 1, ex = "L0 U0", name = "Capilla Hundida",
			ops = "P 13 5 18;P 20 9 25;P 8 12 12;R 34 13 44 14;Z 50 2 51 14;E 28 6 34;P 36 5 42", foes = "guardian 40 13;wraith 28 9",
			obj = "doc d_capilla 38 13;spot q_confesion3 46 15;sign s_sello 47 15",
			d = "pew 24 15;pew 28 15;pew 32 15;altar 40 13;rose 40 7;candles 36 13;candles 44 13;statue 48 15;statue 20 15;lamp 6 8;lamp 56 8",
		 },
		{
			id = "criptas", zone = "consagrada", biome = "catacumba", x = 23, y = 4, w = 3, h = 1, ex = "L0 R0 D1", name = "Criptas de los Fundadores",
			ops = "S 18 14 30;P 19 11 22;P 26 10 29;R 36 12 45 14;P 50 9 56;S 60 14 72;E 61 11 65;P 68 11 71;R 76 13 84 14;K 40 6 40 7;P 59 12 60",
			foes = "damned 40 12;guardian 54 15;abom 80 13", obj = "spot q_confesion2 42 12",
			d = "niche 10 8;niche 36 7;niche 48 6;niche 78 7;coffin 38 12;coffin 78 13;statue 34 15;statue 74 15;candles 12 15;candles 44 12;candles 86 15;lamp 32 7;lamp 56 5;lamp 74 7",
		 },
		{
			id = "animas", zone = "consagrada", biome = "catacumba", x = 26, y = 3, w = 1, h = 3, ex = "U0 L1 L2 R0 R1 R2", name = "Pozo de las Ánimas",
			ops = "P 13 5 18;P 20 9 24;P 8 12 13;E 14 16 18;P 20 19 25;E 12 22 17;P 6 25 10;E 13 28 18;P 20 31 25;P 8 30 11;P 8 50 13;P 20 47 24;P 8 43 13;P 19 40 23;P 9 37 14;P 17 35 20;H 16 10;H 14 18;H 12 26",
			foes = "wraith 16 26;wraith 14 42;damned 20 51", obj = "",
			d = "niche 4 8;niche 24 14;niche 4 38;niche 24 44;candles 6 51;candles 26 51;lamp 22 7;lamp 8 22;lamp 23 28;lamp 11 41;chain 15 2",
		 },
		{
			id = "sala6", zone = "consagrada", biome = "catacumba", x = 27, y = 5, w = 2, h = 1, ex = "L0 R0", name = "Sala de los Seis Nombres",
			ops = "R 24 13 34 14;R 46 12 60 14;P 38 10 43", foes = "",
			amb = {
				id = "amb_sala6", from = 16, to = 50, waves = ["guardian 34 13 heraldo;wraith 30 8", "abom 40 15;damned 28 13"],
				say = "Los heraldos guardan el sexto nombre",
			 },
			obj = "spot f_nombre 54 12 amb_sala6;tombs seis 50 12;doc d_sala6 28 13",
			d = "statue 24 13;statue 34 13;candles 27 13;candles 31 13;candles 48 12;candles 58 12;niche 12 8;niche 40 7;rose 54 6;lamp 8 8;lamp 44 7",
		 },
		{
			id = "camposanto", zone = "consagrada", biome = "consagrada", x = 23, y = 0, w = 3, h = 2, ex = "L0 R0 D1", name = "Camposanto Alto",
			ops = "R 5 15 24 18;R 70 15 90 18;P 25 15 34;P 60 15 69;R 40 17 54 19;P 36 13 39;P 28 29 34;P 20 25 26;P 28 21 34;P 58 29 64;P 66 25 72;P 58 21 64;R 6 31 16 32;R 80 31 88 32;E 38 9 46;P 48 6 54;B 50 33",
			foes = "damned 20 15;gunner 30 21;guardian 47 17;damned 76 15;wraith 60 26;damned 36 33;gunner 84 31",
			obj = "sign s_camposanto 52 33;spot b_dibujo6 10 31",
			d = "mausoleum 14 15;grave 9 15;grave 20 15;cross 24 15;angel 47 17;grave 42 17;grave 52 17;grave 74 15;cross 80 15;mausoleum 84 15;deadtree 18 33;deadtree 60 33;deadtree 78 33;grave 24 33;grave 30 33;cross 38 33;grave 56 33;grave 66 33;cross 72 33;fence 8 31",
		 },
		{
			id = "bosque", zone = "consagrada", biome = "consagrada", x = 20, y = 0, w = 3, h = 1, ex = "L0 R0", name = "Bosque Seco",
			ops = "P 14 11 20;P 24 8 30;R 34 12 42 14;P 46 9 52;P 56 6 62;R 66 13 76 14;S 78 14 84;P 79 10 83;P 6 8 11",
			foes = "wraith 28 8;abom 50 15;gunner 59 6;damned 70 13;wraith 74 9", obj = "chest c_bosque 60 6 vida;spot q_duelo 88 15",
			d = "deadtree 6 15;deadtree 14 15;deadtree 22 15;deadtree 30 15;deadtree 38 12;deadtree 48 15;deadtree 56 15;deadtree 64 15;deadtree 72 13;deadtree 86 15;deadtree 92 15;cross 28 15;grave 52 15;bones 60 15",
		 },
		{
			id = "puerta", zone = "consagrada", biome = "consagrada", x = 18, y = 0, w = 2, h = 1, ex = "L0 R0", name = "Puerta Cardenal",
			ops = "R 24 12 34 14;P 38 9 44;P 12 11 18", foes = "guardian 30 12;gunner 41 9;damned 48 15", obj = "lever f_cardenal 8 15",
			d = "arch 4 15;angel 14 15;angel 46 15;deadtree 20 15;deadtree 54 15;grave 28 12;cross 36 15;fence 40 15",
		 },
		{
			id = "ermita", zone = "consagrada", biome = "consagrada", x = 26, y = 0, w = 2, h = 1, ex = "L0 R0", name = "Ermita de las Velas", town = true,
			ops = "P 20 10 34;P 22 6 32;P 36 12 40", foes = "",
			obj = "rest r_ermita 44 15;npc clara 27 15;npc peregrino 38 15;npc velas 21 15;npc sombra 52 15;chest c_ermita 24 6 petaca",
			d = "church 19 15 16;candles 17 15;candles 37 15;candles 42 15;candles 47 15;candles 24 10;fence 48 15;deadtree 56 15;deadtree 8 15;grave 54 15;angel 12 15",
		 },
		{
			id = "claustro", zone = "consagrada", biome = "consagrada", x = 28, y = 0, w = 2, h = 2, ex = "L0 R0 R1 D0", name = "Claustro de Santa Vela",
			ops = "R 5 15 12 17;R 50 15 58 17;P 13 15 22;P 26 13 36;P 40 15 49;P 20 29 26;P 28 25 34;P 20 21 26;P 28 18 32;P 40 29 46;R 48 31 58 32;B 36 33;E 27 9 35;P 28 5 34",
			foes = "guardian 30 33;damned 44 15;wraith 32 20;guardian 53 31;gunner 31 25",
			obj = "doc d_claustro 56 15;sign s_claustro 55 31;rest r_claustro 8 33",
			d = "arcade 6 33;arcade 22 33;arcade 38 33;angel 31 33;statue 10 15;statue 54 15;well 40 33;candles 26 33;candles 52 31;rose 31 2;deadtree 12 33",
		 },
		{
			id = "campanario", zone = "consagrada", biome = "catacumba", x = 30, y = -2, w = 1, h = 3, ex = "L2 R0", name = "Campanario Ciego",
			ops = "P 6 48 11;P 18 45 23;P 8 41 13;P 20 38 25;E 12 35 17;P 5 32 10;Z 16 26 17 30;R 11 26 26 26;R 26 27 28 27;A 26 26 28 26;P 12 31 15;P 18 30 22;P 24 29 27;P 21 23 25;P 10 20 16;P 20 17 25;E 12 14 17;P 6 11 11;P 13 8 21;H 15 44;H 8 37;H 15 18",
			foes = "wraith 15 40;gunner 23 38;guardian 20 26;wraith 14 16", obj = "spot f_campana 17 8",
			d = "chain 15 2;chain 19 2;bigbell 17 3;gear 8 14;gear 22 34;candles 8 51;candles 26 51;lamp 4 45;lamp 27 40;lamp 4 28;lamp 26 20;lamp 5 8",
		 },
		{
			id = "scriptorium", zone = "consagrada", biome = "catacumba", x = 30, y = 1, w = 2, h = 1, ex = "L0 R0 D0", name = "Scriptorium",
			ops = "R 18 13 26 14;P 30 10 38;P 42 12 46;G f_nave 56 2 57 14;P 20 8 26", foes = "wraith 34 8;guardian 44 15;abom 28 15",
			obj = "sign s_glosa 34 10;lock f_nave 53 15 nave;rest r_nave 48 15",
			d = "shelf 10 15;shelf 14 15;shelf 28 15;shelf 34 15;desk 22 13;desk 40 15;candles 12 15;candles 24 13;candles 50 15;lamp 16 7;lamp 40 6;arch 55 15;rose 46 6",
		 },
		{
			id = "nave", zone = "consagrada", biome = "catacumba", x = 32, y = 1, w = 3, h = 1, ex = "L0 R0", name = "Nave de Santa Vela",
			ops = "P 24 11 31;P 64 11 71;P 44 8 51", foes = "", boss = { id = "custodio", c = 60, r = 15, from = 24, to = 70 },
			obj = "spot f_registro 48 15 custodio",
			d = "column 12 15;column 22 15;column 34 15;column 60 15;column 72 15;column 84 15;pew 26 15;pew 30 15;pew 38 15;pew 56 15;pew 66 15;rose 48 5;candles 18 15;candles 42 15;candles 53 15;candles 78 15;altar 48 15;lamp 17 7;lamp 78 7",
		 },
		{
			id = "linde", zone = "consagrada", biome = "consagrada", x = 35, y = 1, w = 2, h = 1, ex = "L0 R0", name = "La Linde Roja",
			ops = "R 20 13 30 14;P 34 11 40;G f_libros 54 0 55 14", foes = "", obj = "sign s_rojo 50 15;npc jinete 44 15",
			d = "arch 53 15;deadtree 10 15;deadtree 36 15;cross 18 15;skeleton 40 15;banner 48 15;grave 32 15",
		 },
	])


