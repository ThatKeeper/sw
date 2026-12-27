class_name MDataSalasConfines
extends RefCounted
## LOS CONFINES: la mitad honda de cada región. El Valle Hundido (Polvo), Villa Ventura (Entrañas) y La Hora Parada (Consagrada).
## Cada una tiene un cierre que se abre con tres palancas ("t_*") repartidas; las compuertas las cuentan: G #t_comp>=3
# Procede de js/data/salas-confines.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "acequia", zone = "polvo", biome = "agua", x = 2, y = 3, w = 2, h = 1, ex = "L0 R0", name = "Acequia Vieja",
			ops = "O 14 15 26 16;P 15 12 18;P 22 10 26;R 29 12 37 14;O 41 15 53 16;P 42 12 45;P 48 10 52;P 31 8 36",
			foes = "stalker 24 15;digger 33 12;coyote 57 15", obj = "doc d_acequia 34 12",
			d = "pipe 6 3;pipe 38 3;root 20 2;root 46 2;lamp 10 8;lamp 32 5;lamp 58 8;skeleton 36 12",
		 },
		{
			id = "rancho", zone = "polvo", biome = "polvo", x = 0, y = 3, w = 2, h = 1, ex = "R0 D1", name = "Rancho Ortega",
			ops = "P 9 11 22;P 26 12 30;P 33 9 38", foes = "",
			amb = {
				id = "amb_rancho", cond = "marcas_arma", from = 6, to = 44,
				waves = ["coyote 38 15;coyote 6 15;raider 30 15", "gunner 35 9;raider 8 15;coyote 40 15;bandit 42 15", "heavy 42 15 hijo;raider 10 15;coyote 6 15"],
				say = "Vuelven a casa los tres a la vez",
			 },
			obj = "door casona 16 15;npc casilda 25 15;rest r_rancho 31 15",
			d = "house 9 15 14 ORTEGA;tower 36 15;fence 28 15;fence 42 15;well 54 15;tree 58 15;grave 5 15;cactus 44 15;wagon 40 15",
		 },
		{
			id = "casona", zone = "polvo", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "Casa de los Ortega",
			ops = "P 4 10 10;P 13 12 16;R 24 14 28 14", foes = "", obj = "door rancho 15 15;npc abuelo 25 14;doc d_casona 21 15",
			d = "table 21 15;window 7 6;window 25 6;bunk 7 15;lampara 16 3;rack 12 9;stairs 13 15",
		 },
		{
			id = "bodega", zone = "polvo", biome = "cueva", x = 0, y = 4, w = 2, h = 1, ex = "U1 R0 D0", name = "Bodega del Rancho",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 6 12 16 14;P 20 10 26;P 29 12 34;X 28 14;B 36 15",
			foes = "raider 24 15;raider 34 15;stalker 20 15;raider 10 12", obj = "spot q_marca1 8 12",
			d = "crates 14 12;crates 40 15;crates 56 15;rack 31 9;lamp 22 6;lamp 47 8;root 10 2;coffin 18 15;beam 34 15",
		 },
		{
			id = "matadero", zone = "polvo", biome = "cueva", x = 2, y = 4, w = 2, h = 1, ex = "L0 R0", name = "El Matadero",
			ops = "V 10 4 2 15 2.6 0;V 54 4 2 15 2.6 1.3;P 20 11 26;P 38 11 44;P 28 8 36", foes = "",
			amb = {
				id = "amb_matadero", from = 18, to = 48,
				waves = ["raider 22 15;raider 44 15;coyote 34 15", "coyote 20 15;coyote 46 15;gunner 32 8", "heavy 40 15 matarife"],
				say = "Aquí nadie barre desde hace seis años",
			 },
			obj = "spot q_marca2 32 8 amb_matadero",
			d = "chain 18 2;chain 30 2;chain 42 2;bones 16 15;bones 24 15;bones 46 15;skeleton 36 15;table 28 15;lamp 24 6;lamp 40 6;beam 6 15;beam 58 15",
		 },
		{
			id = "presa", zone = "polvo", biome = "polvo", x = 4, y = 4, w = 2, h = 2, ex = "L0 L1 R0 R1 D0", name = "La Presa Ventura",
			ops = "R 0 15 18 18;R 46 15 63 18;P 22 13 28;P 34 13 40;P 26 9 36;P 19 19 26;P 28 23 34;P 38 19 45;P 20 27 26;P 36 28 42;R 46 19 63 22;G #t_comp>=3&jefe_ruelas 48 23 49 32;G f_vado 14 32 17 32;X 10 32",
			foes = "gunner 24 13;bandit 12 15;coyote 52 15;gunner 41 19",
			amb = {
				id = "amb_presa", from = 8, to = 42, waves = ["raider 10 33;raider 40 33;coyote 24 33", "brute 38 33 presero;gunner 23 27"],
				say = "El Presero sigue de turno",
			 },
			obj = "lever t_comp1 31 9;lever f_presa 58 33;sign s_presa 8 15;spot q_rem1 5 33;doc d_presa 54 15;rest r_presa 57 15",
			d = "gear 55 19;gear 12 22;wheel 20 21;pipe 48 20;pipe 6 24;skeleton 16 33;cart 32 33;cross 60 15;bones 26 33;tower 14 15;machine 54 33",
		 },
		{
			id = "compuertas", zone = "polvo", biome = "agua", x = 6, y = 4, w = 2, h = 1, ex = "L0 R0", name = "Las Compuertas",
			ops = "O 12 15 51 16;P 14 12 18;P 22 10 26;R 30 13 35 16;P 39 11 43;P 47 12 50;P 29 6 35;V 23 3 2 10 2.8 0;V 40 3 2 11 2.8 1.4;H 28 3",
			foes = "stalker 33 13;wraith 44 8;digger 57 15", obj = "lever t_comp2 33 6",
			d = "pipe 4 3;pipe 52 3;gear 24 4;gear 41 4;lamp 8 8;lamp 32 9;lamp 56 8;machine 6 15",
		 },
		{
			id = "molino", zone = "polvo", biome = "polvo", x = 6, y = 3, w = 2, h = 1, ex = "L0 R0", name = "El Molino sin Viento",
			ops = "P 14 12 20;R 24 11 40 14;P 27 7 32;P 34 3 39;P 44 12 50;P 46 8 52", foes = "coyote 12 15;coyote 52 15;pistolero 34 11;gunner 29 7",
			obj = "lever t_comp3 37 3;spot q_relo1 49 8", d = "wheel 32 4;tower 18 15;fence 8 15;tree 56 15;crates 38 11;bones 46 15;cactus 60 15",
		 },
		{
			id = "tren", zone = "polvo", biome = "polvo", x = 8, y = 3, w = 3, h = 1, ex = "L0 D1", name = "El Convoy Descarrilado",
			ops = "R 16 12 28 14;R 32 12 43 14;R 52 12 64 14;R 68 12 78 14;P 19 8 25;P 34 8 41;P 54 8 62;B 30 15;B 66 15", foes = "coyote 10 15;bandit 74 12",
			amb = {
				id = "amb_tren", from = 30, to = 64,
				waves = ["bandit 38 12;bandit 56 12;coyote 48 15", "pistolero 60 8;bandit 34 8;coyote 50 15;coyote 30 15", "hunter 58 12;pistolero 36 12"],
				say = "Asalto al convoy",
			 },
			obj = "spot q_bill1 22 8;door vagon 84 15;rest r_tren 90 15;chest c_tren 38 8 ojo;sign s_tren 6 15",
			d = "train 22 12;coach 37 12 1;coach 58 12 -1;coach 84 15;crates 75 12;rail 12 15;rail 48 15;rail 82 15;skeleton 77 12;bones 46 15;cactus 92 15",
		 },
		{
			id = "vagon", zone = "polvo", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "Vagón de Tercera", ops = "P 6 10 26", foes = "",
			obj = "door tren 6 15;npc revisor 18 15;npc viajera 25 15",
			d = "window 6 7;window 14 7;window 22 7;pew 10 15;pew 14 15;pew 22 15;pew 26 15;lampara 16 3",
		 },
		{
			id = "quebrada", zone = "polvo", biome = "cueva", x = 8, y = 4, w = 3, h = 1, ex = "U1 L0", name = "La Quebrada",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 8 12 20 14;S 24 14 33;P 25 10 31;R 62 12 74 14;P 65 8 71;K 80 2 81 14",
			foes = "hunter 68 12;coyote 40 15;coyote 56 15;gunner 28 10;digger 78 15", obj = "spot q_marca3 90 15;doc d_quebrada 14 12",
			d = "root 14 2;root 40 2;root 70 2;bones 36 15;skeleton 60 15;crystal 92 15;lamp 18 7;lamp 47 8;lamp 73 6;cross 12 12;cart 76 15",
		 },
		{
			id = "escalera", zone = "entranas", biome = "entranas", x = 14, y = 7, w = 1, h = 2, ex = "U0 R0 L1 R1", name = "Escalera de los Despedidos",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;P 18 16 23;P 7 20 13;P 18 24 23;P 9 28 15", foes = "stalker 22 24;recaudador 10 20;miner 22 33", obj = "",
			d = "chain 5 2;chain 27 2;lamp 11 8;lamp 21 12;lamp 10 16;lamp 21 20;lamp 12 24;skeleton 26 33;poster 9 20",
		 },
		{
			id = "calderas", zone = "entranas", biome = "fundicion", x = 12, y = 8, w = 2, h = 1, ex = "R0 D0", name = "Sala de Calderas",
			ops = "R 4 12 9 14;O 22 15 35 16;P 23 12 26;P 30 11 34;V 40 4 2 15 2.4 0;V 47 4 2 15 2.4 1.2;P 38 9 50;P 10 9 14",
			foes = "heavy 56 15;miner 44 9;digger 38 15", obj = "doc d_calderas 49 9",
			d = "machine 8 12;machine 52 15;crucible 28 14;pipe 16 3;pipe 44 3;gear 42 5;lamp 12 6;lamp 56 8;chain 36 2",
		 },
		{
			id = "turbinas", zone = "entranas", biome = "fundicion", x = 12, y = 9, w = 3, h = 1, ex = "U0 R0 D2", name = "Las Turbinas",
			ops = "P 13 5 18;P 20 9 25;P 8 12 12;R 32 12 44 14;V 35 3 2 12 2 0;V 40 3 2 12 2 1;O 48 15 64 16;P 50 12 53;P 56 10 60;P 66 12 70;P 72 8 80;H 68 5",
			foes = "experiment 28 15;miner 43 12;recaudador 73 15;stalker 58 10", obj = "lever t_sello1 78 8",
			d = "gear 30 6;gear 52 5;gear 62 4;wheel 86 7;machine 26 15;machine 84 15;pipe 8 3;pipe 70 3;lamp 23 6;lamp 76 5;crucible 46 14",
		 },
		{
			id = "lago", zone = "entranas", biome = "agua", x = 15, y = 9, w = 3, h = 1, ex = "L0 R0", name = "El Lago Negro",
			ops = "O 12 15 84 16;P 14 12 17;P 21 10 25;P 28 12 31;R 35 13 42 16;P 45 11 49;P 52 9 57;P 60 11 63;R 66 13 72 16;P 76 12 80;P 51 5 58;P 44 7 48",
			foes = "wraith 30 8;stalker 38 13;wraith 62 7;stalker 70 13", obj = "lever t_sello2 55 5;spot q_rem2 39 13;spot q_bill4 24 10;chest c_lago 57 5 vida",
			d = "crystal 8 15;crystal 40 13;crystal 71 13;crystal 90 15;root 18 2;root 48 2;root 78 2;lamp 23 7;lamp 38 9;lamp 69 9;skeleton 36 13",
		 },
		{
			id = "villa", zone = "entranas", biome = "villa", x = 15, y = 8, w = 3, h = 1, ex = "L0 R0", name = "Villa Ventura", town = true,
			ops = "P 11 11 23;P 39 11 53;P 65 11 79;P 42 6 50;P 26 12 32;P 56 12 62", foes = "",
			obj = "door economato 46 15;rest r_villa 34 15;npc paz 28 15;npc barbero 60 15;npc alcalde 72 15;spot q_relo2 46 6;sign s_villa 8 15",
			d = "house 11 15 13 ESCUELA;house 39 15 15 ECONOMATO;house 65 15 15 ALCALDÍA;clock 17 4;lamp 6 9;lamp 26 8;lamp 58 8;lamp 86 9;post 32 15;post 62 15;fence 84 15;banner 36 15",
		 },
		{
			id = "economato", zone = "entranas", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "El Economato", town = true,
			ops = "R 20 14 27 14;P 5 10 11;P 13 12 16", foes = "", obj = "door villa 13 15;npc ludovico 23 14",
			d = "bar 20 15;shelf 6 15;shelf 28 14;rack 24 8;window 14 6;lampara 16 3;stairs 13 15",
		 },
		{
			id = "oficinas", zone = "entranas", biome = "lab", x = 18, y = 8, w = 2, h = 2, ex = "L0 L1 R0 R1", name = "Oficinas de la Compañía",
			ops = "R 5 15 22 17;R 42 15 58 17;P 23 15 27;P 37 15 41;P 27 12 37;P 26 8 38;P 25 19 31;P 34 23 40;P 24 27 30;P 38 30 44;R 50 24 61 26;P 44 27 49",
			foes = "recaudador 14 15;recaudador 50 15;experiment 34 33;recaudador 20 33;heavy 46 33",
			obj = "lever t_sello3 32 8;doc d_oficinas2 53 24;sign s_oficinas 8 33",
			d = "desk 10 15;desk 18 15;desk 46 15;desk 54 15;desk 12 33;desk 26 33;shelf 52 33;shelf 57 33;clock 32 4;lamp 14 9;lamp 50 9;lamp 28 23;lamp 54 20;pipe 20 3",
		 },
		{
			id = "archivo", zone = "entranas", biome = "lab", x = 20, y = 8, w = 2, h = 1, ex = "L0 R0", name = "Archivo de Difuntos",
			ops = "R 14 12 22 14;P 25 9 33;R 38 12 48 14;P 51 8 58;P 35 5 46", foes = "recaudador 18 12;wraith 30 6;damned 43 12;recaudador 54 15", obj = "",
			d = "shelf 8 15;shelf 16 12;shelf 26 15;shelf 34 15;shelf 41 12;shelf 46 12;shelf 56 15;lamp 18 8;lamp 30 5;lamp 54 5;desk 30 15",
		 },
		{
			id = "caja", zone = "entranas", biome = "lab", x = 20, y = 9, w = 2, h = 1, ex = "L0 R0", name = "La Caja Fuerte",
			ops = "G #t_sello>=3 10 2 11 14;P 22 11 28;P 42 11 48;P 31 8 39", foes = "",
			amb = {
				id = "amb_caja", from = 18, to = 50,
				waves = ["recaudador 24 15;recaudador 46 15;miner 36 15", "experiment 26 15;recaudador 45 11;experiment 44 15", "guardian 38 15 cajero;recaudador 35 8"],
				say = "La Compañía no hace devoluciones",
			 },
			obj = "chest c_caja 35 8 ojo;doc d_caja 58 15;sign s_caja 6 15",
			d = "tank 16 15;machine 54 15;desk 20 15;crates 50 15;crates 58 15;gear 35 5;lamp 14 8;lamp 25 7;lamp 45 7;clock 57 6",
		 },
		{
			id = "chimenea", zone = "entranas", biome = "entranas", x = 22, y = 7, w = 2, h = 2, ex = "L0 L1 U1", name = "La Chimenea",
			ops = "P 45 5 50;R 2 8 61 9;A 20 8 23 9;G f_chimenea 20 8 23 9;P 18 12 25;P 9 16 16;P 20 20 27;P 31 24 37;P 22 28 28;H 34 17;R 44 28 56 30;P 38 27 42",
			foes = "wraith 30 20;stalker 24 28;damned 50 28", obj = "lever f_chimenea 12 8",
			d = "chain 30 10;chain 40 10;crystal 8 33;crystal 48 28;crystal 58 33;lamp 14 12;lamp 34 20;lamp 47 20;bones 40 33;skeleton 28 8",
		 },
		{
			id = "lavatorio", zone = "consagrada", biome = "catacumba", x = 23, y = 5, w = 3, h = 1, ex = "U1 R0 D2", name = "Lavatorio de los Difuntos",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 10 13 20 14;O 24 15 35 16;P 27 12 32;R 64 12 73 14;E 60 8 65;P 68 5 74",
			foes = "damned 16 13;sereno 56 15;damned 68 12;wraith 30 8", obj = "",
			d = "niche 12 8;niche 60 8;niche 84 8;column 22 15;column 60 15;coffin 16 13;coffin 70 12;candles 40 15;candles 74 15;lamp 18 7;lamp 47 8;lamp 86 8",
		 },
		{
			id = "lazareto", zone = "consagrada", biome = "catacumba", x = 24, y = 6, w = 3, h = 1, ex = "U1 R0", name = "El Lazareto", town = true,
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;P 10 11 22;P 66 11 78", foes = "",
			obj = "rest r_lazareto 60 15;npc angela 53 15;npc ciego 22 15;npc soldado 34 15;npc gemelas 72 15;sign s_lazareto 88 15",
			d = "bunk 14 15;bunk 20 15;bunk 28 15;bunk 36 15;bunk 68 15;bunk 76 15;candles 56 15;candles 64 15;altar 82 15;lamp 16 7;lamp 47 8;lamp 72 7;column 42 15;column 62 15",
		 },
		{
			id = "huerto", zone = "consagrada", biome = "huerto", x = 27, y = 6, w = 3, h = 1, ex = "L0 R0", name = "Huerto de los Relojes",
			ops = "R 14 13 24 14;P 27 10 33;R 38 12 52 14;P 43 8 49;P 57 11 63;P 65 7 72;S 76 14 83;P 77 10 82",
			foes = "sereno 32 15;damned 20 13;abom 60 15;gunner 68 7;coyote 86 15",
			obj = "door celda 46 12;lever t_hora1 70 7;spot q_rem3 46 8;chest c_huerto 91 15 vida",
			d = "deadtree 10 15;clock 18 9;deadtree 30 15;clock 36 10;church 40 12 12;deadtree 58 15;clock 62 7;deadtree 74 15;clock 80 7;deadtree 90 15;angel 26 15;fence 6 15",
		 },
		{
			id = "celda", zone = "consagrada", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "Celda del Relojero",
			ops = "P 5 11 11;R 22 14 27 14", foes = "", obj = "door huerto 15 15;npc eusebio 24 14",
			d = "clock 8 6;clock 14 5;clock 20 7;clock 26 6;gear 28 9;shelf 6 15;desk 24 14;candles 19 15;window 17 9",
		 },
		{
			id = "acantilado", zone = "consagrada", biome = "consagrada", x = 30, y = 4, w = 2, h = 3, ex = "L0 L1 L2 R0", name = "El Acantilado",
			ops = "P 16 25 22;P 22 19 28;P 10 16 14;P 14 47 20;P 24 43 30;P 14 39 20;R 4 36 10 38;P 14 33 20;P 24 29 30;P 34 31 39;R 44 33 61 35;P 40 26 46;P 30 22 36;P 40 18 46;R 50 15 58 17;H 38 24;H 26 34",
			foes = "gunner 27 43;wraith 34 40;coyote 40 51;guardian 52 33;gunner 33 22;wraith 44 14;damned 50 51",
			obj = "chest c_acantilado 6 36 ojo;sign s_acantilado 8 51",
			d = "deadtree 12 51;deadtree 56 51;cross 8 36;cross 16 33;grave 48 33;grave 56 33;angel 54 15;skeleton 30 51;bones 44 51;statue 60 33",
		 },
		{
			id = "puente", zone = "consagrada", biome = "consagrada", x = 32, y = 4, w = 3, h = 1, ex = "L0 R0", name = "Puente de los Penitentes",
			ops = "S 14 14 82 14;P 16 11 21;P 25 10 30;E 34 11 40;P 44 9 50;P 44 5 50;P 54 8 57;P 61 10 66;E 69 11 74;P 77 11 81;H 58 4",
			foes = "wraith 28 6;gunner 48 9;wraith 72 7;gunner 64 10", obj = "lever t_hora2 47 5;spot q_bill5 64 10",
			d = "statue 8 15;statue 88 15;cross 18 11;cross 63 10;chain 34 2;chain 70 2;arch 12 15;arch 84 15;skeleton 48 9",
		 },
		{
			id = "observatorio", zone = "consagrada", biome = "reloj", x = 35, y = 3, w = 2, h = 2, ex = "L0 L1 R0", name = "Observatorio de Luján",
			ops = "R 5 15 20 17;R 44 15 58 17;P 21 15 26;P 38 15 43;P 28 12 36;P 24 19 30;P 34 23 40;P 22 27 28;P 36 30 42;R 5 27 14 29;P 16 30 20",
			foes = "sereno 16 15;guardian 50 15;damned 30 33;sereno 24 33;wraith 36 19",
			obj = "rest r_observatorio 54 33;doc d_observatorio 11 27;sign s_observatorio 55 15",
			d = "gear 12 7;gear 32 6;gear 52 8;gear 46 24;wheel 20 23;clock 32 9;shelf 10 15;shelf 48 33;desk 42 33;candles 58 33;lamp 16 10;lamp 48 10;lamp 32 27;statue 20 33",
		 },
		{
			id = "cupula", zone = "consagrada", biome = "reloj", x = 37, y = 3, w = 2, h = 1, ex = "L0", name = "La Cúpula",
			ops = "G #t_hora>=3 7 2 8 14;P 20 11 26;P 44 11 50;P 31 8 39", foes = "",
			amb = {
				id = "amb_cupula", from = 16, to = 50,
				waves = ["damned 24 15;sereno 46 15;damned 40 15", "wraith 24 8;sereno 35 8;guardian 44 15", "guardian 40 15 relojero;sereno 24 15"],
				say = "No se toca la hora",
			 },
			obj = "spot f_hora 56 15 amb_cupula",
			d = "gear 20 6;gear 35 4;gear 50 6;clock 28 6;clock 42 6;column 14 15;column 52 15;candles 18 15;candles 48 15;lamp 12 8;lamp 57 8;machine 58 15",
		 },
		{
			id = "galeriasol", zone = "consagrada", biome = "reloj", x = 32, y = 3, w = 3, h = 1, ex = "L0 R0", name = "Galería del Sol Quieto",
			ops = "R 14 12 26 14;V 32 3 2 15 2.2 0;V 38 3 2 15 2.2 0.7;V 44 3 2 15 2.2 1.4;P 52 11 58;P 61 7 69;E 72 8 78;P 80 11 86",
			foes = "damned 20 12;sereno 50 15;wraith 64 4;guardian 78 15", obj = "lever t_hora3 65 7;spot q_relo5 75 8",
			d = "rose 20 6;rose 56 6;rose 88 6;column 10 15;column 28 15;column 50 15;column 70 15;column 90 15;gear 41 5;clock 65 4;candles 16 12;candles 60 15;lamp 26 7;lamp 74 5",
		 },
		{
			id = "sacristia", zone = "consagrada", biome = "catacumba", x = 30, y = 2, w = 2, h = 2, ex = "U0 L1 R1", name = "Sacristía Vieja",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;P 18 16 25;P 29 20 35;P 18 24 25;P 9 28 15;R 42 13 58 15;P 36 16 41",
			foes = "wraith 24 20;guardian 40 33;damned 50 13", obj = "doc d_sacristia 46 13",
			d = "shelf 6 33;shelf 14 33;shelf 48 13;altar 52 13;candles 44 13;candles 20 33;niche 40 26;niche 54 26;lamp 22 6;lamp 32 14;lamp 21 20;statue 56 33;coffin 30 33",
		 },
		{
			id = "descenso", zone = "entranas", biome = "boveda", x = 14, y = 10, w = 1, h = 2, ex = "U0 R1", name = "Pozo de Dividendos",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;R 2 18 29 19;A 14 18 17 19;G jefe_horror 14 18 17 19;P 13 14 18;P 13 22 18;P 20 26 25;P 8 29 13",
			foes = "recaudador 22 33", obj = "sign s_descenso 6 18",
			d = "chain 5 2;chain 27 2;lamp 10 8;lamp 23 14;lamp 16 26;statue 9 33;column 27 33;gear 25 5",
		 },
		{
			id = "recibidor", zone = "entranas", biome = "boveda", x = 15, y = 11, w = 3, h = 1, ex = "L0 R0", name = "Recibidor del Dueño",
			ops = "R 22 13 32 14;P 37 10 47;P 50 7 57;R 60 13 70 14;P 76 11 84", foes = "recaudador 28 13;guardian 46 15;recaudador 64 13;sereno 80 15",
			obj = "rest r_recibidor 8 15;npc crisanto 15 15",
			d = "statue 20 15;column 35 15;column 57 15;clock 42 5;rose 66 6;statue 73 15;column 90 15;lampara 16 3;lampara 46 3;lampara 80 3;banner 12 15",
		 },
		{
			id = "comedor", zone = "entranas", biome = "boveda", x = 18, y = 11, w = 2, h = 1, ex = "L0 R0", name = "El Comedor de los Accionistas",
			ops = "P 14 11 22;P 42 11 50;P 27 8 37", foes = "",
			amb = {
				id = "amb_comedor", from = 14, to = 50,
				waves = ["recaudador 20 15;recaudador 44 15;recaudador 32 8", "damned 18 15;experiment 32 15;damned 46 15", "guardian 22 15;guardian 44 15"],
				say = "Los accionistas se levantan de la mesa",
			 },
			obj = "",
			d = "table 18 15;table 24 15;table 30 15;table 36 15;table 42 15;table 48 15;lampara 20 3;lampara 44 3;column 8 15;column 56 15;window 32 5",
		 },
		{
			id = "biblioteca", zone = "entranas", biome = "boveda", x = 20, y = 11, w = 2, h = 2, ex = "L0 L1 R1", name = "Biblioteca de Contratos",
			ops = "R 2 15 18 17;P 24 13 28;P 32 11 37;E 40 9 46;E 48 7 53;P 56 8 61;P 20 18 26;P 28 22 34;P 36 26 42;P 26 30 32;R 48 20 61 22;P 43 23 47",
			foes = "sereno 12 15;wraith 36 7;damned 54 20;recaudador 40 33;sereno 16 33", obj = "doc d_biblioteca2 51 20",
			d = "shelf 6 15;shelf 11 15;shelf 8 33;shelf 13 33;shelf 22 33;shelf 50 33;shelf 55 33;shelf 56 20;desk 34 33;lampara 32 3;lamp 14 9;lamp 31 27;lamp 54 14",
		 },
		{
			id = "invernadero", zone = "entranas", biome = "huertohondo", x = 17, y = 12, w = 3, h = 1, ex = "L0 R0", name = "El Invernadero sin Sol",
			ops = "O 14 15 36 16;P 16 12 20;P 24 10 28;P 32 12 35;R 40 13 54 14;O 58 15 80 16;P 60 12 63;P 66 10 71;P 75 12 78;P 66 6 72;P 44 9 51",
			foes = "abom 48 13;stalker 26 10;wraith 68 7;stalker 77 12;digger 86 15", obj = "chest c_invernadero 69 6 vida",
			d = "tree 8 15;deadtree 42 13;tree 53 13;tree 88 15;root 18 2;root 34 2;root 60 2;root 82 2;crystal 12 15;crystal 56 15;lamp 26 6;lamp 76 7;heartvein 46 13",
		 },
		{
			id = "capillaprivada", zone = "entranas", biome = "boveda", x = 15, y = 12, w = 2, h = 1, ex = "R0", name = "Capilla de la Señora",
			ops = "R 8 13 22 14;P 28 11 36", foes = "", obj = "npc mercedes 16 13;rest r_capillaprivada 44 15",
			d = "altar 12 13;angel 20 13;rose 15 5;candles 9 13;candles 25 15;pew 32 15;pew 38 15;pew 50 15;lamp 28 7;lamp 48 7;column 56 15",
		 },
		{
			id = "baile", zone = "entranas", biome = "boveda", x = 22, y = 12, w = 3, h = 1, ex = "L0 D1", name = "Salón de Baile",
			ops = "P 12 11 22;P 26 8 36;P 60 8 70;P 74 11 84", foes = "",
			amb = {
				id = "amb_baile", from = 14, to = 84,
				waves = [
					"damned 30 15;damned 66 15;wraith 48 8", "sereno 24 15;raider 40 15;raider 56 15;sereno 72 15",
					"pistolero 31 8;pistolero 65 8;recaudador 38 15;recaudador 58 15", "abom 40 15 pareja;wraith 60 8;wraith 36 8",
				],
				say = "Suena un vals. Nadie ha dejado de bailarlo",
			 },
			obj = "",
			d = "piano 88 15;column 10 15;column 28 15;column 68 15;column 80 15;statue 20 15;statue 76 15;lampara 24 3;lampara 48 3;lampara 72 3;window 40 6;window 56 6",
		 },
		{
			id = "elevador", zone = "entranas", biome = "boveda", x = 23, y = 13, w = 1, h = 3, ex = "U0 L2", name = "Montacargas de Caudales",
			ops = "P 13 5 18;P 20 9 26;P 7 13 13;P 19 17 25;P 7 21 13;P 19 25 25;P 7 29 13;P 19 33 25;P 7 37 13;P 19 41 25;P 7 45 13;P 19 48 24;V 15 2 22 51 3.2 0",
			foes = "stalker 22 25;recaudador 10 29;wraith 20 37;stalker 10 45", obj = "chest c_elevador 27 51 petaca",
			d = "cable 14 2;cable 18 2;gear 5 10;gear 27 30;lamp 10 9;lamp 23 21;lamp 10 33;lamp 23 44;wheel 5 40;crates 24 51",
		 },
		{
			id = "vetamadre", zone = "entranas", biome = "entranas", x = 20, y = 15, w = 3, h = 1, ex = "L0 R0", name = "La Veta Madre",
			ops = "O 14 15 30 16;P 16 12 20;P 24 10 28;R 33 12 46 14;P 37 8 43;O 50 15 80 16;P 51 11 55;E 58 10 63;P 66 9 71;E 73 11 78;P 58 5 63;H 48 5",
			foes = "wraith 22 7;abom 40 12;wraith 60 6;experiment 86 15;stalker 68 9", obj = "spot q_anillo 40 8",
			d = "crystal 8 15;crystal 12 15;crystal 34 12;crystal 45 12;crystal 48 15;crystal 84 15;crystal 92 15;heartvein 43 12;heartvein 88 15;lamp 26 6;lamp 68 5;root 40 2;root 72 2",
		 },
		{
			id = "antedespacho", zone = "entranas", biome = "boveda", x = 18, y = 15, w = 2, h = 1, ex = "L0 R0", name = "Antedespacho", ops = "P 24 11 40",
			foes = "", obj = "rest r_antedespacho 48 15;npc contable 32 15",
			d = "desk 28 15;desk 36 15;shelf 20 15;shelf 42 15;clock 32 6;column 14 15;column 52 15;statue 10 15;lampara 32 3;pew 56 15",
		 },
		{
			id = "despacho", zone = "entranas", biome = "boveda", x = 15, y = 15, w = 3, h = 1, ex = "L0 R0", name = "Despacho de Don Evaristo",
			ops = "P 22 11 31;P 64 11 73;P 43 8 53", foes = "", boss = { id = "ventura", c = 38, r = 15, from = 22, to = 76 }, obj = "",
			d = "desk 38 15;column 12 15;column 34 15;column 60 15;column 84 15;statue 20 15;statue 76 15;banner 28 15;banner 68 15;clock 48 4;lampara 24 3;lampara 72 3;tank 88 15",
		 },
		{
			id = "tesoro", zone = "entranas", biome = "boveda", x = 13, y = 15, w = 2, h = 1, ex = "R0", name = "La Última Caja",
			ops = "R 14 13 26 14;P 32 10 40;P 44 7 52", foes = "", obj = "spot q_contratos 20 13 ventura;item k_sello 24 13 ventura;doc d_tesoro 36 10",
			d = "crates 6 15;crates 11 15;crates 30 15;tank 16 13;tank 24 13;statue 44 15;column 28 15;column 56 15;lamp 20 7;lamp 40 5",
		 },
	])


