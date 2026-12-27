class_name MDataSalasLinea
extends RefCounted
## LA LÍNEA MUERTA y LA DIRECCIÓN GENERAL. La vía que nadie usa y el edificio donde acaban los papeles.
# Procede de js/data/salas-linea.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "apeadero", zone = "linea", biome = "linea", x = 26, y = 8, w = 2, h = 1, ex = "R0", name = "Apeadero de Servicio",
			ops = "R 16 13 34 14;P 40 11 46;P 50 9 56", foes = "guarda 44 15;guarda 54 15",
			obj = "door anden 5 15;rest r_apeadero 11 15;sign s_apeadero 14 15;npc guardagujas 24 13",
			d = "rail 8 15;rail 40 15;rail 56 15;lamp 8 9;lamp 26 8;lamp 48 6;clock 20 7;post 36 15;crates 30 13;window 26 8",
		 },
		{
			id = "tunelvia", zone = "linea", biome = "linea", x = 28, y = 8, w = 3, h = 1, ex = "L0 R0", name = "Túnel de Vía Única",
			ops = "V 18 3 6 15 2.8 0;V 46 3 6 15 2.8 1.4;V 74 3 6 15 2.8 .7;R 28 12 36 14;P 38 9 43;R 56 12 64 14;P 66 9 71;B 32 11;B 86 15",
			foes = "fogonero 24 15;guarda 34 12;fogonero 52 15;gunner 60 12;guarda 82 15", obj = "spot q_farol1 69 9",
			d = "rail 8 15;rail 24 15;rail 42 15;rail 68 15;rail 88 15;beam 14 15;beam 38 15;beam 66 15;beam 90 15;lamp 12 8;lamp 33 8;lamp 61 8;lamp 84 8;pipe 24 3;pipe 60 3",
		 },
		{
			id = "cochera", zone = "linea", biome = "linea", x = 31, y = 8, w = 2, h = 2, ex = "L0 R0 L1 R1", name = "Las Cocheras",
			ops = "R 5 15 20 17;R 44 15 58 17;P 21 15 27;P 37 15 43;P 26 12 38;P 28 30 36;P 18 27 25;P 28 23 34;P 38 27 45;P 20 19 26",
			foes = "guarda 14 15;fogonero 50 15;guarda 24 33;fogonero 40 33;gunner 32 23", obj = "rest r_cochera 10 33;sign s_cochera 55 33",
			d = "train 20 33;coach 40 33;coach 52 33 1;rail 10 33;rail 32 33;gear 32 5;wheel 14 24;chain 30 2;chain 46 2;lamp 12 9;lamp 50 9;lamp 32 19;lamp 54 27;crates 56 15",
		 },
		{
			id = "taller", zone = "linea", biome = "fundicion", x = 29, y = 9, w = 2, h = 1, ex = "L0 R0", name = "Taller de Reparaciones",
			ops = "V 22 4 2 15 2.2 0;V 40 4 2 15 2.2 1.1;R 26 12 36 14;P 44 10 50;P 14 10 19", foes = "fogonero 30 12;heavy 54 15;miner 18 15",
			obj = "npc tornero 32 12;chest c_taller 47 10 pieza",
			d = "machine 8 15;machine 52 15;gear 22 5;gear 41 5;crucible 34 12;rack 46 7;pipe 28 3;lamp 14 7;lamp 56 9",
		 },
		{
			id = "carbonera", zone = "linea", biome = "linea", x = 27, y = 9, w = 2, h = 1, ex = "R0 D1", name = "La Carbonera",
			ops = "R 8 10 18 14;R 18 13 26 14;P 28 10 36;K 5 6 6 9;P 4 10 7;N 2 11 7 14", foes = "digger 40 15;stalker 30 15;fogonero 50 15;digger 22 13",
			obj = "doc d_carbon 12 10;chest c_carbonera 4 10 vida",
			d = "cart 24 13;cart 54 15;crates 14 10;beam 28 15;beam 40 15;lamp 16 6;lamp 34 6;lamp 56 9;rail 36 15",
		 },
		{
			id = "convoy", zone = "linea", biome = "linea", x = 33, y = 8, w = 3, h = 1, ex = "L0 R0", name = "El Convoy de los Papeles",
			ops = "R 14 12 26 14;R 30 12 42 14;R 46 12 58 14;R 62 12 74 14;P 18 8 24;P 34 8 40;P 50 8 56;P 66 8 72;S 27 14 29;S 43 14 45;S 59 14 61", foes = "",
			amb = {
				id = "amb_convoy", from = 24, to = 74,
				waves = ["guarda 36 12;guarda 52 12;gunner 38 8", "fogonero 66 12;fogonero 34 12;hunter 54 8", "guarda 48 12;recaudador 68 12;heavy 40 12;gunner 68 8"],
				say = "Los papeles viajan con escolta",
			 },
			obj = "spot q_farol2 69 8;doc d_firma1 53 8",
			d = "coach 20 12;coach 36 12;coach 52 12;coach 68 12;rail 8 15;rail 82 15;lamp 10 8;lamp 86 8;crates 24 12;crates 58 12",
		 },
		{
			id = "senales", zone = "linea", biome = "linea", x = 36, y = 8, w = 1, h = 3, ex = "L0 R0 L1 L2", name = "Torre de Señales",
			ops = "P 14 48 20;P 6 45 12;P 16 41 23;P 8 37 13;P 6 33 11;P 16 30 22;P 8 27 13;P 17 23 23;P 9 19 14;P 14 15 20;P 22 12 27;P 13 9 18;H 14 34",
			foes = "gunner 20 41;guarda 10 27;gunner 18 23;wraith 16 34", obj = "lever t_aguja1 15 9",
			d = "gear 16 4;gear 26 22;chain 4 2;cable 15 18;clock 24 30;lamp 5 12;lamp 26 9;lamp 5 30;lamp 27 38;lamp 8 48;post 26 51",
		 },
		{
			id = "correo", zone = "linea", biome = "tinta", x = 33, y = 9, w = 2, h = 1, ex = "L0 R0", name = "Correo Interno",
			ops = "R 14 12 24 14;P 28 9 34;R 38 12 50 14;P 52 9 57", foes = "escribiente 20 12;escribiente 44 12;recaudador 32 15;escribiente 54 9",
			obj = "spot q_carta6 31 9", d = "shelf 8 15;shelf 18 12;shelf 30 15;shelf 42 12;desk 46 12;desk 22 12;clock 34 4;lamp 12 7;lamp 38 7;lamp 58 8",
		 },
		{
			id = "almacenmuerto", zone = "linea", biome = "linea", x = 35, y = 9, w = 1, h = 1, ex = "L0 R0", name = "Objetos Perdidos",
			ops = "P 8 11 14;P 18 11 24;P 13 8 19", foes = "stalker 22 15", obj = "npc perdidos 16 15;chest c_perdidos 16 8 petaca",
			d = "crates 6 15;crates 10 11;crates 26 15;rack 21 8;coffin 12 15;clock 26 6;lamp 16 5",
		 },
		{
			id = "barranco", zone = "linea", biome = "linea", x = 27, y = 10, w = 3, h = 1, ex = "U1 R0", name = "Barranco del Descarrilo",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;S 14 14 28;H 18 6;H 25 6;P 6 11 11;R 64 12 74 14;P 78 9 84",
			foes = "coyote 56 15;hunter 68 12;abom 40 15;gunner 81 9", obj = "chest c_barranco 8 11 ojo;spot q_farol3 82 9",
			d = "train 60 15;coach 36 15;skeleton 48 15;bones 66 12;rail 86 15;root 20 2;root 60 2;lamp 47 9;lamp 8 7;lamp 90 8",
		 },
		{
			id = "viaducto", zone = "linea", biome = "linea", x = 30, y = 10, w = 3, h = 1, ex = "L0 R0", name = "Viaducto Ventura",
			ops = "S 16 14 78;R 24 11 30 14;R 44 11 50 14;R 64 11 70 14;H 19 5;H 37 5;H 57 5;H 75 5;P 34 11 38;P 54 10 58;P 74 11 78",
			foes = "gunner 27 11;wraith 40 6;guarda 47 11;wraith 60 6;gunner 67 11", obj = "lever t_aguja2 56 10",
			d = "column 26 11;column 46 11;column 66 11;rail 8 15;rail 86 15;banner 27 11;banner 67 11;lamp 10 8;lamp 47 7;lamp 86 8;chain 34 2;chain 60 2",
		 },
		{
			id = "cuadras", zone = "linea", biome = "linea", x = 33, y = 10, w = 2, h = 1, ex = "L0 R0", name = "Las Cuadras de la Compañía",
			ops = "P 12 11 19;P 44 11 51;P 27 8 36", foes = "", boss = { id = "grillo", c = 44, r = 15, from = 16, to = 50 },
			obj = "spot e_caballo 32 8 grillo;doc d_grillo 58 15 grillo",
			d = "fence 8 15;fence 22 15;fence 38 15;fence 52 15;crates 14 15;crates 48 15;beam 10 15;beam 54 15;lamp 16 7;lamp 32 4;lamp 48 7;rack 6 15",
		 },
		{
			id = "foso", zone = "linea", biome = "linea", x = 35, y = 10, w = 1, h = 1, ex = "L0 R0", name = "Foso de Carros", ops = "P 10 11 16", foes = "",
			obj = "rest r_foso 15 15;sign s_foso 20 15", d = "cart 8 15;cart 25 15;wheel 24 9;lamp 13 7;crates 5 15",
		 },
		{
			id = "dormitorio", zone = "linea", biome = "linea", x = 37, y = 8, w = 2, h = 1, ex = "L0 R0", name = "Dormitorio de Maquinistas",
			ops = "P 10 10 24;P 40 10 54;P 28 7 36;G #t_aguja>=2&jefe_grillo 4 2 5 14", foes = "",
			boss = { id = "maquinista", c = 44, r = 15, from = 14, to = 52, cond = "m_faroles_fin" }, obj = "npc maquinas 32 15;chest c_maquinista 32 7 pieza",
			d = "bunk 10 15;bunk 18 15;bunk 42 15;bunk 50 15;bunk 12 10;bunk 46 10;clock 32 3;lamp 16 6;lamp 48 6;table 28 15",
		 },
		{
			id = "terminal", zone = "linea", biome = "linea", x = 39, y = 8, w = 2, h = 1, ex = "L0 D1", name = "Estación Terminal",
			ops = "R 16 13 38 14;P 22 9 32;G f_direccion 46 14 49 14", foes = "guarda 34 13;recaudador 28 13",
			obj = "rest r_terminal 42 15;sign s_terminal 40 15;lock f_direccion 55 15 k_sello",
			d = "rail 8 15;clock 27 5;lamp 12 9;lamp 36 7;lamp 58 9;banner 20 13;banner 34 13;pew 24 13;pew 30 13;arch 48 15;train 10 15",
		 },
		{
			id = "vestibulo", zone = "direccion", biome = "direccion", x = 39, y = 9, w = 3, h = 1, ex = "U1 L0 R0 D1", name = "Vestíbulo de Dirección",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 10 13 26 14;R 68 13 84 14", foes = "escribiente 18 13;recaudador 60 15;escribiente 76 13",
			obj = "rest r_vestibulo 34 15;npc portero 60 15;sign s_vestibulo 40 15",
			d = "column 8 15;column 28 15;column 66 15;column 88 15;statue 18 13;statue 76 13;clock 47 9;desk 58 15;banner 24 13;banner 70 13;lamp 14 7;lamp 32 8;lamp 62 8;lamp 80 7",
		 },
		{
			id = "archivomuerto", zone = "direccion", biome = "direccion", x = 37, y = 9, w = 2, h = 1, ex = "R0 D0", name = "Archivo Muerto",
			ops = "R 24 11 30 14;P 34 8 40;R 44 11 50 14;P 18 12 21", foes = "escribiente 27 11;wraith 38 5;escribiente 47 11;experiment 55 15",
			obj = "doc d_prieto 37 8;spot q_firma1 28 11",
			d = "shelf 8 15;shelf 12 15;shelf 22 15;shelf 34 15;shelf 40 15;shelf 54 15;shelf 58 15;lamp 10 7;lamp 27 6;lamp 47 6;desk 46 11",
		 },
		{
			id = "personal", zone = "direccion", biome = "direccion", x = 42, y = 9, w = 2, h = 2, ex = "L0 L1 D1", name = "Negociado de Personal",
			ops = "R 5 15 22 17;P 23 15 29;P 34 18 41;P 26 22 32;P 36 26 43;P 26 30 33;R 46 15 58 17;P 41 15 45;P 48 29 54",
			foes = "recaudador 14 15;escribiente 52 15;escribiente 39 26;heavy 18 33;escribiente 50 29", obj = "doc d_viuda 54 15;npc gestorjefe 56 33",
			d = "desk 10 15;desk 18 15;desk 50 15;desk 12 33;desk 24 33;desk 40 33;shelf 56 15;shelf 6 33;clock 32 4;lamp 14 8;lamp 52 8;lamp 30 25;lamp 16 26;poster 20 15",
		 },
		{
			id = "contabilidad", zone = "direccion", biome = "direccion", x = 40, y = 10, w = 2, h = 1, ex = "U0 L0 R0", name = "Contabilidad",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;R 32 12 44 14;P 46 9 52", foes = "",
			amb = {
				id = "amb_contabilidad", from = 26, to = 54,
				waves = [
					"escribiente 36 12;recaudador 50 15;escribiente 48 9", "escribiente 30 15;escribiente 42 12;heavy 54 15",
					"recaudador 34 12;recaudador 52 15;escribiente 50 9;escribiente 28 15",
				],
				say = "No le cuadran las cuentas a nadie",
			 },
			obj = "doc d_doce 38 12", d = "desk 34 12;desk 42 12;desk 28 15;desk 54 15;shelf 24 15;shelf 58 15;lamp 16 9;lamp 38 7;lamp 56 8",
		 },
		{
			id = "esperas", zone = "direccion", biome = "direccion", x = 37, y = 10, w = 3, h = 1, ex = "U0 R0 D1", name = "Sala de Espera",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;P 34 11 42;P 54 11 62;R 70 13 82 14", foes = "damned 36 15;damned 58 15;damned 76 13;recaudador 88 15",
			obj = "npc esperador 30 15;spot q_firma2 58 11",
			d = "pew 26 15;pew 30 15;pew 36 15;pew 40 15;pew 54 15;pew 58 15;pew 62 15;clock 48 5;clock 74 5;lamp 16 9;lamp 38 7;lamp 58 7;lamp 86 8;poster 44 15",
		 },
		{
			id = "tinteros", zone = "direccion", biome = "tinta", x = 37, y = 11, w = 3, h = 1, ex = "U1 R0", name = "Pozos de Tinta",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;O 8 15 34 16;P 28 12 33;P 20 10 24;P 10 9 15;O 60 15 84 16;P 62 12 66;P 70 10 74;P 78 12 83",
			foes = "wraith 22 6;escribiente 13 9;stalker 48 15;wraith 72 6", obj = "chest c_tinteros 11 9 vida",
			d = "pipe 8 3;pipe 36 3;pipe 66 3;tank 40 15;tank 56 15;lamp 12 5;lamp 47 9;lamp 72 6;lamp 90 8",
		 },
		{
			id = "imprenta", zone = "direccion", biome = "tinta", x = 40, y = 11, w = 3, h = 1, ex = "L0 R0 D1", name = "La Imprenta",
			ops = "V 14 5 2 15 2 0;V 24 5 2 15 2 .5;V 34 5 2 15 2 1;V 62 5 2 15 2 1.5;V 72 5 2 15 2 .3;V 82 5 2 15 2 .8;R 50 12 58 14;P 18 10 21;P 28 10 31",
			foes = "fogonero 30 15;escribiente 54 12;fogonero 68 15;escribiente 78 15", obj = "spot q_firma3 30 10;chest c_imprenta 56 12 ojo",
			d = "machine 10 15;machine 28 15;machine 44 15;machine 66 15;machine 88 15;gear 15 6;gear 35 6;gear 63 6;gear 83 6;pipe 20 3;pipe 50 3;lamp 54 7",
		 },
		{
			id = "jefatura", zone = "direccion", biome = "direccion", x = 43, y = 11, w = 2, h = 1, ex = "L0 U0", name = "Jefatura de Negociado",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;R 34 12 46 14;P 50 9 56", foes = "heavy 40 12;escribiente 53 9;recaudador 28 15",
			obj = "chest c_jefatura 55 9 pieza", d = "desk 38 12;shelf 44 12;clock 40 5;lamp 16 9;lamp 48 7;column 30 15;column 58 15;banner 34 12",
		 },
		{
			id = "librosmayores", zone = "direccion", biome = "direccion", x = 40, y = 12, w = 3, h = 1, ex = "U1", name = "Sala de los Libros Mayores",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 6 12 20 14;P 24 10 30;R 74 12 88 14", foes = "",
			amb = {
				id = "amb_libros", from = 24, to = 74,
				waves = [
					"escribiente 30 15;escribiente 66 15;recaudador 58 15", "heavy 36 15;escribiente 27 10;escribiente 70 15",
					"recaudador 30 15;recaudador 64 15;abom 48 15",
				],
				say = "Los libros no se prestan",
			 },
			obj = "spot f_libros 80 12 amb_libros;doc d_reloj 14 12",
			d = "shelf 8 12;shelf 18 12;shelf 26 15;shelf 34 15;shelf 60 15;shelf 68 15;shelf 76 12;shelf 86 12;desk 80 12;candles 78 12;candles 84 12;clock 47 9;lamp 13 7;lamp 32 8;lamp 64 8;column 22 15;column 72 15",
		 },
	])


