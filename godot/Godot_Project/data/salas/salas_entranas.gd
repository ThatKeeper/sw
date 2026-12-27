class_name MDataSalasEntranas
extends RefCounted
## ZONA 2: LAS ENTRAÑAS
# Procede de js/data/salas-entranas.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "ascensor", zone = "entranas", biome = "entranas", x = 16, y = 2, w = 2, h = 1, ex = "U1 R0 D0", name = "Ascensor de la Compañía",
			ops = "P 45 5 50;P 52 9 57;P 38 10 43;P 32 12 36;X 7 14 9 14;P 4 10 8", foes = "miner 34 15;miner 6 15",
			obj = "rest r_ascensor 26 15;doc d_ascensor 41 10;sign s_ascensor 21 15",
			d = "elevator 47 15;beam 12 15;beam 30 15;beam 58 15;cart 8 15;lamp 28 8;lamp 54 6;wheel 34 6",
		 },
		{
			id = "candil", zone = "entranas", biome = "candil", x = 18, y = 2, w = 3, h = 1, ex = "L0 R0 D1", name = "Campo Candil", town = true,
			ops = "P 14 11 26;P 34 9 44;P 28 13 32;P 56 11 70;P 74 8 82;R 86 13 90 14", foes = "",
			obj = "rest r_candil 52 15;npc brigida 38 15;npc octavio 64 11;npc chispa 78 15;npc fausto 22 11;npc mercader 31 15;npc minero1 12 15;npc minera2 58 15;npc nino 42 15;sign s_anden 88 13",
			d = "tent 12 15;tent 36 15;tent 60 15;tent 74 15;fire 45 15;lamp 10 9;lamp 20 7;lamp 30 9;lamp 39 5;lamp 50 7;lamp 63 7;lamp 78 4;lamp 86 8;beam 27 15;beam 71 15;crates 84 15;banner 34 15;shrine 47 9",
		 },
		{
			id = "anden", zone = "entranas", biome = "entranas", x = 21, y = 2, w = 1, h = 1, ex = "L0", name = "Andén Cero", ops = "G f_registro 24 2 25 14",
			foes = "", obj = "sign s_linea 21 15;door apeadero 29 15", d = "rail 8 15;rail 20 15;train 15 15;lamp 6 8;lamp 18 7;clock 11 7;skeleton 9 15",
		 },
		{
			id = "pozo", zone = "entranas", biome = "entranas", x = 16, y = 3, w = 1, h = 4, ex = "U0 L0 L1 L2 L3 R0 R1 R2 R3", name = "Pozo Maestro",
			ops = "P 13 5 18;P 7 9 11;P 20 9 24;P 7 13 9;P 22 13 24;P 8 30 12;P 19 26 23;P 8 22 12;P 19 19 23;P 8 48 12;P 19 44 23;P 8 40 12;P 19 37 23;G h_lazo 5 54 26 54;H 15 63;H 10 57;H 21 51;H 15 46",
			foes = "stalker 21 26;digger 14 69", obj = "sign s_pozo_maestro 3 51;sign s_lazo 7 69",
			d = "cable 15 2;cable 17 2;lamp 3 11;lamp 28 11;lamp 3 29;lamp 28 29;lamp 3 47;lamp 28 47;lamp 15 66;wheel 15 3;crystal 26 69",
		 },
		{
			id = "galeria", zone = "entranas", biome = "entranas", x = 13, y = 3, w = 3, h = 1, ex = "L0 R0", name = "Galería Primera",
			ops = "R 20 13 27 14;P 30 10 38;R 44 12 52 14;P 56 9 62;X 70 14 71 14;X 71 13;B 66 15;P 78 11 84",
			foes = "miner 24 13;miner 60 15;digger 74 15;miner 82 11",
			amb = {
				id = "amb_galeria", from = 28, to = 56, waves = ["miner 34 15;miner 54 15", "digger 40 15;miner 48 12"], say = "El turno no ha terminado",
				prize = "w_carabina",
			 },
			obj = "item w_carabina 48 12 amb_galeria",
			d = "beam 14 15;beam 29 15;beam 42 15;beam 55 15;beam 76 15;cart 36 15;rail 32 15;rail 60 15;crystal 22 13;lamp 18 8;lamp 47 7;lamp 74 7;skeleton 47 12",
		 },
		{
			id = "vagonetas", zone = "entranas", biome = "entranas", x = 11, y = 3, w = 2, h = 2, ex = "U0 R0 R1", name = "Laberinto de Vagonetas",
			ops = "R 42 15 58 17;P 13 5 18;P 22 9 28;P 33 12 39;R 4 14 12 16;P 14 11 18;P 28 30 34;P 38 26 44;P 28 22 34;P 36 18 40;P 16 26 22;P 6 23 11;P 14 19 20;B 24 33;S 46 32 50",
			foes = "miner 46 15;digger 18 33;miner 40 26;stalker 30 33;miner 8 14", obj = "lever f_eco 9 14;spot q_nombre1 20 33",
			d = "rail 8 33;rail 34 33;rail 46 15;cart 14 33;cart 54 33;cart 50 15;beam 26 33;beam 44 33;crystal 10 33;crystal 38 33;lamp 11 9;lamp 30 18;lamp 52 10;lamp 20 28;lamp 56 28",
		 },
		{
			id = "vetas", zone = "entranas", biome = "entranas", x = 13, y = 4, w = 3, h = 1, ex = "L0 R0", name = "Las Vetas",
			ops = "O 20 15 28 16;P 22 12 26;O 58 15 72 16;P 60 12 63;P 67 11 70;R 34 13 48 14;P 38 9 44;K 78 6 78 9;R 78 10 90 10;R 78 5 90 5;P 73 13 76;B 50 15;H 82 13",
			foes = "digger 32 15;stalker 24 15;stalker 65 15;miner 84 15",
			amb = { id = "amb_vetas", from = 33, to = 50, waves = ["hunter 47 13 soga"], say = "Soga Medina cobra por cabeza", prize = "h_lazo" },
			obj = "item h_lazo 41 13 amb_vetas;chest c_vetas 86 10 vida",
			d = "crystal 8 15;crystal 14 15;crystal 32 15;crystal 52 15;crystal 74 15;crystal 88 15;crystal 44 13;lamp 41 6;lamp 10 9;lamp 88 13;skeleton 36 13;beam 54 15",
		 },
		{
			id = "trituradora", zone = "entranas", biome = "fundicion", x = 17, y = 3, w = 2, h = 1, ex = "L0 R0", name = "La Trituradora",
			ops = "V 12 4 2 15 2.6 0;V 22 4 2 15 2.6 1.3;V 40 4 2 13 2.2 0.6;V 50 4 2 15 2.2 1.7;R 34 13 46 14;P 30 10 33",
			foes = "digger 30 15;miner 37 13;miner 58 15", obj = "",
			d = "machine 8 15;machine 18 15;machine 56 15;pipe 6 3;pipe 28 3;lamp 30 7;lamp 57 9;gear 34 5;gear 47 5",
		 },
		{
			id = "fundicion", zone = "entranas", biome = "fundicion", x = 19, y = 3, w = 2, h = 2, ex = "U0 L0 L1 R0 R1", name = "Fundición Ventura",
			ops = "P 13 5 18;P 6 9 11;P 20 12 25;R 5 15 10 17;O 14 33 50 34;P 16 30 20;P 24 27 29;P 33 23 38;P 25 20 29;P 14 18 21;P 34 30 38;P 42 28 47;P 42 20 47;R 50 17 61 19;V 30 3 21 33 3 0",
			foes = "heavy 56 33;miner 35 23;experiment 55 17;miner 8 33", obj = "chest c_fundicion 58 17 petaca",
			d = "machine 54 33;machine 6 33;crucible 30 17;crucible 46 17;pipe 40 3;pipe 8 21;gear 24 8;gear 38 7;lamp 8 12;lamp 56 13;lamp 56 28;chain 27 2;chain 44 2",
		 },
		{
			id = "inundada", zone = "entranas", biome = "entranas", x = 17, y = 4, w = 2, h = 1, ex = "L0 R0", name = "Galería Inundada",
			ops = "O 10 15 53 16;P 11 12 14;P 18 10 21;P 25 12 28;P 32 9 35;P 39 11 42;P 46 12 49;P 31 5 36;H 27 7",
			foes = "stalker 27 15;wraith 40 9;stalker 44 15", obj = "chest c_inundada 34 5 ojo;spot q_canario 57 15",
			d = "beam 8 15;beam 22 17;beam 38 17;beam 54 15;crystal 5 15;crystal 60 15;lamp 7 8;lamp 34 3;lamp 58 8;pipe 14 3",
		 },
		{
			id = "estacion7", zone = "entranas", biome = "lab", x = 17, y = 5, w = 3, h = 1, ex = "L0 R0", name = "Estación Siete",
			ops = "N 24 2 66 14;R 30 12 38 14;P 42 9 48;R 54 12 62 14;P 14 11 19;G f_estacion 86 2 87 14;P 72 10 78;V 48 3 2 15 2.8 0;H 45 5;R 66 2 66 9",
			foes = "experiment 34 12;experiment 58 12;miner 76 15;experiment 46 15",
			obj = "doc d_estacion2 45 9;lever f_estacion 75 10;rest r_estacion 7 15;sign s_gas 21 15;spot q_nombre5 58 12;door salacero 92 15 sala_cero",
			d = "tank 26 15;tank 34 12;tank 58 12;tank 50 15;tank 80 15;desk 14 15;desk 70 15;pipe 24 3;pipe 44 3;pipe 64 3;lamp 10 6;lamp 36 6;lamp 56 6;lamp 82 6;clock 16 7",
		 },
		{
			id = "extraccion", zone = "entranas", biome = "lab", x = 20, y = 5, w = 2, h = 1, ex = "L0 D0", name = "Cámara de Extracción",
			ops = "R 30 13 42 14;P 46 10 52;G f_veta 14 14 17 14;P 24 10 28;P 33 8 39", foes = "experiment 36 13;abom 50 15",
			obj = "spot q_cuadernos 58 15;doc d_extraccion 36 8;door tajo 54 15;sign s_extraccion 20 15",
			d = "tank 32 13;tank 40 13;machine 54 15;heartvein 36 13;pipe 20 3;pipe 48 3;lamp 8 7;lamp 28 6;lamp 56 7;desk 58 15",
		 },
		{
			id = "barracones", zone = "entranas", biome = "entranas", x = 13, y = 5, w = 3, h = 1, ex = "L0 R0 D1", name = "Los Barracones",
			ops = "P 60 11 72;P 62 7 70;P 30 11 42;P 32 7 40;X 24 14 25 14;P 14 11 20;R 78 13 84 14",
			foes = "miner 66 15;miner 66 11;digger 38 15;experiment 34 11;miner 56 15",
			amb = {
				id = "amb_barracones", from = 5, to = 20, waves = ["miner 12 15;miner 24 15;miner 18 11", "heavy 26 15 capataz"], say = "El capataz pasa lista",
				prize = "h_mascara",
			 },
			obj = "item h_mascara 6 15 amb_barracones;doc d_barracones 36 7;spot q_nombre6 66 7",
			d = "bunk 62 15;bunk 68 15;bunk 32 15;bunk 38 15;bunk 63 11;bunk 34 11;table 74 15;beam 28 15;beam 44 15;beam 58 15;beam 75 15;lamp 16 7;lamp 36 4;lamp 52 8;lamp 66 4;lamp 81 8;skeleton 81 13",
		 },
		{
			id = "pozohondo", zone = "entranas", biome = "entranas", x = 13, y = 6, w = 3, h = 1, ex = "L0 U1 R0 D1", name = "Pozo Hondo",
			ops = "N 2 2 42 14;P 45 5 50;P 52 9 57;P 38 11 44;O 14 15 30 16;P 17 12 20;P 24 11 27;P 66 11 72;R 74 13 82 14;P 5 10 9",
			foes = "stalker 22 15;experiment 34 15;digger 64 15;abom 76 13", obj = "spot q_jaula 5 15;doc d_pozohondo 69 11",
			d = "crystal 10 15;crystal 34 15;crystal 60 15;crystal 86 15;root 20 2;root 34 2;lamp 47 9;lamp 70 7;skeleton 12 15;beam 60 15;beam 88 15",
		 },
		{
			id = "criptaveta", zone = "entranas", biome = "entranas", x = 17, y = 6, w = 2, h = 1, ex = "L0 R0", name = "Antesala de la Veta",
			ops = "R 24 13 34 14;P 38 11 44;G f_ficha 52 2 53 14;G f_veta 58 2 59 14", foes = "damned 30 13;damned 40 15",
			obj = "lock f_ficha 48 15 k_ficha;rest r_veta 12 15;doc d_criptaveta 29 13;sign s_veta 45 15",
			d = "crystal 6 15;crystal 18 15;crystal 26 13;crystal 38 15;crystal 50 15;candles 16 15;candles 44 15;heartvein 30 13;lamp 10 8;lamp 43 7;coffin 20 15;coffin 52 15",
		 },
		{
			id = "estomago", zone = "entranas", biome = "entranas", x = 19, y = 6, w = 3, h = 1, ex = "L0 R0 U1", name = "El Estómago",
			ops = "P 26 11 33;P 62 11 69;P 43 9 52", foes = "", boss = { id = "horror", c = 72, r = 15, from = 22, to = 74 }, obj = "item h_abismo 48 15 horror",
			d = "heartvein 20 15;heartvein 76 15;crystal 12 15;crystal 84 15;crystal 36 15;crystal 60 15;bones 30 15;bones 56 15;skeleton 40 15;root 24 2;root 70 2;lamp 8 8;lamp 88 8",
		 },
		{
			id = "raizprofunda", zone = "entranas", biome = "entranas", x = 22, y = 6, w = 2, h = 1, ex = "L0 U0 D1", name = "Raíz Profunda",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;R 36 13 42 14;P 44 10 49;P 51 7 57;E 26 7 35;P 36 5 40", foes = "wraith 40 13;damned 50 15",
			obj = "rest r_raiz 6 15;doc d_raiz 54 7;eyewall durmiente 58 15",
			d = "crystal 28 15;crystal 46 15;root 30 2;root 44 2;root 56 2;lamp 10 7;heartvein 40 13;bones 34 15",
		 },
	])


