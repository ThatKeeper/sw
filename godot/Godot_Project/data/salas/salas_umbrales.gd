class_name MDataSalasUmbrales
extends RefCounted
## UMBRALES. Salas nuevas de las tres regiones viejas: se ven pronto y se entra tarde, con la habilidad que falta.
# Procede de js/data/salas-umbrales.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "polvorin", zone = "polvo", biome = "polvorin", x = 2, y = 5, w = 2, h = 1, ex = "L0 R0", name = "El Polvorín de Ruelas",
			ops = "P 10 11 17;P 45 11 52;P 27 8 35", foes = "", boss = { id = "ruelas", c = 20, r = 15, from = 14, to = 56 },
			obj = "rest r_polvorin 59 15;doc d_ruelas 31 8 ruelas",
			d = "crates 6 15;crates 24 15;crates 40 15;beam 12 15;beam 34 15;beam 50 15;lamp 20 8;lamp 44 8;cart 30 15",
		 },
		{
			id = "noria", zone = "polvo", biome = "agua", x = 0, y = 5, w = 2, h = 1, ex = "R0 U0", name = "La Noria Seca",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;O 30 15 48 16;H 34 6;H 42 6;R 50 10 55 14;P 36 11 40", foes = "stalker 24 15;wraith 38 7;digger 57 15",
			obj = "chest c_noria 53 10 petaca;item a_recortada 4 15", d = "wheel 38 13;gear 28 5;pipe 48 3;lamp 16 9;lamp 53 7;root 10 2",
		 },
		{
			id = "turbinavieja", zone = "polvo", biome = "agua", x = 6, y = 5, w = 2, h = 1, ex = "L0 R0", name = "Turbina Primera",
			ops = "V 18 4 2 15 2.4 0;V 30 4 2 15 2.4 .8;V 42 4 2 15 2.4 1.6;P 22 10 27;P 34 10 39;R 48 12 54 14", foes = "miner 24 15;heavy 51 12;digger 36 15",
			obj = "spot q_carta3 37 10", d = "machine 10 15;gear 19 5;gear 31 5;gear 43 5;pipe 6 3;pipe 50 3;lamp 14 8;lamp 57 9;wheel 25 7",
		 },
		{
			id = "hondonada", zone = "polvo", biome = "cueva", x = 8, y = 5, w = 3, h = 1, ex = "L0 R0 D1", name = "La Hondonada",
			ops = "S 24 14 36;H 27 6;H 34 6;R 38 12 42 14;R 56 11 64 14;P 68 8 74;Z 80 2 81 14;P 50 12 54",
			foes = "hunter 60 11;coyote 20 15;gunner 71 8;abom 76 15", obj = "chest c_hondonada 72 8 pieza",
			d = "root 12 2;root 40 2;root 66 2;bones 30 15;skeleton 58 11;crystal 88 15;lamp 16 8;lamp 48 8;lamp 77 9",
		 },
		{
			id = "rioviejo", zone = "polvo", biome = "agua", x = 8, y = 6, w = 3, h = 1, ex = "U1", name = "El Río Viejo",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;O 8 15 30 16;E 24 11 29;E 16 9 21;P 8 7 13;O 62 15 80 16;P 64 12 67;P 70 10 73;P 76 12 80;R 84 12 90 14",
			foes = "wraith 22 6;stalker 52 15;stalker 78 12;wraith 70 6", obj = "chest c_rioviejo 10 7 vida;chest c_rioviejo2 87 12 ojo",
			d = "root 14 2;root 36 2;root 60 2;skeleton 40 15;lamp 47 9;lamp 87 8;crystal 5 15;crystal 82 15",
		 },
		{
			id = "respiradero", zone = "entranas", biome = "entranas", x = 11, y = 5, w = 2, h = 1, ex = "L0 R0", name = "El Respiradero",
			ops = "N 16 2 48 14;P 22 11 28;P 34 9 40;R 44 12 50 14", foes = "experiment 30 15;stalker 38 15;miner 47 12", obj = "item a_carabina 37 9",
			d = "pipe 12 3;pipe 30 3;gear 40 5;lamp 10 8;lamp 54 8;crystal 24 15;crystal 58 15;skeleton 20 15",
		 },
		{
			id = "tajo", zone = "entranas", biome = "entranas", x = 19, y = 7, w = 3, h = 1, ex = "L0 R0", name = "El Tajo",
			ops = "P 34 11 41;P 54 11 61;P 44 8 51", foes = "", boss = { id = "luna", c = 62, r = 15, from = 24, to = 74 },
			obj = "door extraccion 48 15;lever f_veta 82 15 luna;spot e_mateo 78 15 luna;rest r_tajo 8 15",
			d = "crystal 14 15;crystal 30 15;crystal 66 15;cart 26 15;rail 36 15;rail 60 15;beam 20 15;beam 40 15;beam 58 15;beam 76 15;lamp 10 8;lamp 48 5;lamp 84 8;skeleton 71 15",
		 },
		{
			id = "drenaje", zone = "entranas", biome = "agua", x = 15, y = 7, w = 4, h = 1, ex = "L0 R0", name = "Galería de Drenaje",
			ops = "O 14 15 40 16;P 14 12 17;P 21 10 25;P 29 9 33;P 36 11 39;R 46 13 54 14;K 60 2 61 14;O 72 15 96 16;H 76 6;H 84 6;H 92 6;P 98 12 103;R 108 13 116 14",
			foes = "stalker 50 13;wraith 28 6;stalker 64 15;wraith 86 9;abom 112 13;recaudador 120 15", obj = "chest c_drenaje 31 9 pieza;spot q_carta4 112 13",
			d = "pipe 8 3;pipe 44 3;pipe 100 3;root 26 2;root 80 2;lamp 10 8;lamp 50 8;lamp 66 8;lamp 104 8;machine 56 15",
		 },
		{
			id = "firmas", zone = "entranas", biome = "tinta", x = 22, y = 9, w = 2, h = 1, ex = "L0", name = "La Sala de Firmas",
			ops = "P 10 11 17;P 45 11 52;P 27 8 35", foes = "", boss = { id = "prieto", c = 44, r = 15, from = 14, to = 52 },
			obj = "item k_ficha 60 15 prieto;doc d_contrato 57 15 prieto",
			d = "desk 8 15;desk 18 15;desk 26 15;desk 36 15;desk 46 15;shelf 12 11;shelf 48 11;clock 31 4;lamp 14 6;lamp 48 6;poster 22 15",
		 },
		{
			id = "salacero", zone = "entranas", biome = "lab", x = 24, y = 9, w = 2, h = 1, ex = "", name = "Sala Cero", ops = "P 12 11 18;P 44 11 50;P 28 8 34",
			foes = "", boss = { id = "sujeto", c = 42, r = 15, from = 16, to = 54 }, obj = "door estacion7 6 15;doc d_sujeto 58 15 sujeto",
			d = "tank 14 15;tank 24 15;tank 40 15;tank 52 15;pipe 10 3;pipe 36 3;lamp 20 6;lamp 46 6;desk 57 15;machine 32 15",
		 },
		{
			id = "cristalera", zone = "entranas", biome = "entranas", x = 11, y = 6, w = 2, h = 1, ex = "R0", name = "La Cristalera",
			ops = "S 34 14 50;E 43 11 48;E 34 9 39;P 25 11 30;Z 19 2 20 14;P 9 10 15", foes = "wraith 40 5;abom 27 15;stalker 56 15;experiment 14 15",
			obj = "item a_fusil 6 15;chest c_cristalera 12 10 vida",
			d = "crystal 4 15;crystal 10 15;crystal 23 15;crystal 32 15;crystal 53 15;crystal 60 15;lamp 26 7;lamp 57 8;heartvein 8 15",
		 },
		{
			id = "chimeneamenor", zone = "entranas", biome = "fundicion", x = 21, y = 3, w = 1, h = 2, ex = "L0 L1", name = "Tiro Menor",
			ops = "P 16 30 21;P 24 27 28;H 22 21;H 12 17;P 6 19 9", foes = "heavy 22 33;gunner 26 27", obj = "chest c_tiro 27 27 petaca",
			d = "pipe 8 3;gear 24 10;gear 8 26;lamp 20 24;chain 14 2;crucible 14 33",
		 },
		{
			id = "letania", zone = "consagrada", biome = "catacumba", x = 27, y = 3, w = 3, h = 1, ex = "L0 R0", name = "Biblioteca de los Mudos",
			ops = "P 14 11 20;P 24 8 30;R 36 12 46 14;Z 52 2 53 14;P 60 11 66;P 70 8 76;G amb_letania 84 2 85 14", foes = "",
			amb = {
				id = "amb_letania", from = 56, to = 82,
				waves = ["damned 62 15;wraith 72 6;damned 78 15", "guardian 76 15;gunner 63 11;wraith 66 5", "abom 70 15;guardian 60 15"],
				say = "Aquí se castigaba hablar",
			 },
			obj = "doc d_silencio 41 12;chest c_letania 73 8 ojo",
			d = "shelf 10 15;shelf 18 15;shelf 30 15;shelf 40 12;shelf 58 15;shelf 66 15;desk 44 12;candles 26 8;candles 48 15;candles 80 15;lamp 16 7;lamp 62 7;statue 90 15",
		 },
		{
			id = "fosacomun", zone = "consagrada", biome = "catacumba", x = 27, y = 4, w = 3, h = 1, ex = "L0 R0", name = "Fosa de los Sin Apuntar",
			ops = "S 18 14 32;E 19 11 23;E 27 10 31;R 36 13 44 14;P 48 10 54;R 58 12 66 14;P 70 9 76;S 78 14 84;P 79 11 83",
			foes = "damned 40 13;wraith 26 6;abom 62 12;damned 72 15;guardian 88 15", obj = "spot q_carta5 73 9;spot e_fosa 62 12",
			d = "bones 12 15;bones 38 13;bones 50 15;bones 64 12;skeleton 46 15;niche 10 8;niche 34 7;niche 56 7;candles 42 13;candles 60 12;cross 40 13;lamp 50 6;lamp 76 5",
		 },
		{
			id = "celdas", zone = "consagrada", biome = "catacumba", x = 29, y = 5, w = 1, h = 1, ex = "L0 R0", name = "Celdas de Penitencia",
			ops = "K 14 2 15 14;P 20 10 25", foes = "guardian 22 15", obj = "", d = "niche 8 8;niche 24 7;candles 10 15;chain 18 2;bones 26 15;lamp 6 8",
		 },
		{
			id = "tejados", zone = "consagrada", biome = "consagrada", x = 31, y = -2, w = 3, h = 1, ex = "L0 D2", name = "Tejados de Santa Vela",
			ops = "R 8 13 20 14;S 22 14 34;H 26 6;H 33 6;R 36 12 46 14;P 50 9 56;R 60 13 72 14;P 82 10 90",
			foes = "gunner 16 13;wraith 28 5;guardian 42 12;gunner 53 9;wraith 66 6;guardian 88 15", obj = "chest c_tejados 87 10 vida",
			d = "cross 14 13;angel 40 12;cross 64 13;statue 70 13;banner 48 15;candles 86 15",
		 },
		{
			id = "desvan", zone = "consagrada", biome = "catacumba", x = 32, y = -1, w = 3, h = 1, ex = "U1", name = "Desván de las Campanas Viejas",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 20 12 30 14;P 12 9 18;R 66 12 76 14;P 80 9 86", foes = "",
			amb = {
				id = "amb_desvan", from = 14, to = 80,
				waves = ["wraith 30 7;wraith 64 7;guardian 24 12", "sereno 70 12;damned 60 15;damned 34 15", "guardian 72 12;guardian 26 12;wraith 48 4"],
				say = "Las campanas que ya no cuentan a nadie",
			 },
			obj = "chest c_desvan 84 9 petaca;npc campanero 6 15",
			d = "bigbell 24 5;bigbell 70 5;gear 40 5;beam 18 15;beam 60 15;beam 88 15;lamp 47 9;crates 34 15;candles 8 15",
		 },
	])


