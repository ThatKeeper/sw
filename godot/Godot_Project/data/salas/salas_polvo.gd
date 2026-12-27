class_name MDataSalasPolvo
extends RefCounted
## ZONA 1: POLVO DE SANGRE. Lenguaje de ops en docs/ARQUITECTURA.md. Filas: el suelo de la celda n está en 18n+15.
# Procede de js/data/salas-polvo.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "seis", zone = "polvo", biome = "polvo", arena = true, x = 0, y = 0, w = 2, h = 1, ex = "R0", name = "Seis Tumbas",
			obj = "rest r_seis 46 22;sign s_mover 9 22;sign s_disparo 18 22;sign s_recarga 24 20;sign s_plataforma 44 24;doc d_lapida 51 22;sign s_ojo 63 17;npc sepulturero 48 22;npc lujan 58 22",
			foes = "dummy 20 22;dummy 41 18;dummy 53 22",
		 },
		{
			id = "camino", zone = "polvo", biome = "polvo", x = 2, y = 0, w = 2, h = 1, ex = "L0 R0", name = "Camino del Ahorcado",
			ops = "R 14 14 23 14;R 17 13 21 13;P 26 11 31;P 32 7 36;X 35 14 36 14;X 36 13;R 44 13 53 14;P 46 9 51;B 40 15;B 57 15",
			foes = "bandit 38 15;bandit 49 13;raider 57 15", obj = "",
			d = "gallows 19 13;tree 8 15;wagon 40 15;grave 26 15;cactus 60 15;cross 33 15;poster 46 13",
		 },
		{
			id = "cruce", zone = "polvo", biome = "polvo", x = 4, y = 0, w = 2, h = 2, ex = "L0 L1 R0 R1 D1", name = "Cruce de la Soga",
			ops = "R 5 15 12 18;R 50 15 58 18;P 13 15 26;P 35 15 49;P 14 29 18;P 20 25 24;P 12 21 17;P 20 18 23;R 0 18 10 28;A 2 22 9 27;K 10 22 10 27;R 28 31 36 32;R 40 30 44 32;X 58 32;B 33 31;P 44 25 50;P 52 21 57",
			foes = "gunner 21 25;raider 40 30;bandit 53 15;raider 24 33;bandit 32 31", obj = "rest r_cruce 8 15;sign s_cruce 10 15;doc d_soga 55 33",
			d = "gallows 31 31;gallows 46 33;tree 53 15;cross 18 33;cross 22 33;grave 12 33;bones 26 33;cactus 38 33",
		 },
		{
			id = "ultima", zone = "polvo", biome = "pueblo", x = 6, y = 0, w = 4, h = 1, ex = "L0 R0 D1", name = "Última Agua", town = true,
			ops = "P 20 11 30;P 52 11 62;P 78 10 92;P 81 6 88;P 100 11 109;P 66 12 70;X 112 14;X 113 14;X 113 13", foes = "",
			obj = "rest r_ultima 66 15;door cantina 25 15;door armeria 57 15;npc barragan 86 15;npc nela 71 15;npc baltasar 97 15;npc cipriano 117 15;npc vecino1 38 15;npc vecina2 76 15;npc perro 34 15;sign s_pozo 50 15",
			d = "house 19 15 13 CANTINA;house 51 15 13 ARMERÍA;house 77 15 16 ALGUACILÍA;house 99 15 11 ;well 47 15;tower 40 15;tent 95 15;grave 114 15;grave 119 15;tree 121 15;post 10 15;post 72 15;fence 104 15",
		 },
		{
			id = "cantina", zone = "polvo", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "Cantina La Última", town = true,
			ops = "P 4 9 12;P 13 12 15;R 22 14 28 14", foes = "", obj = "door ultima 16 15;npc remedios 25 14;npc doctor 7 15;npc tahur 11 15;npc pianista 19 15",
			d = "bar 22 15;table 7 15;table 12 15;window 5 6;window 26 6;lampara 16 3;stairs 13 15;piano 19 15",
		 },
		{
			id = "armeria", zone = "polvo", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "Armería Quiroga", town = true,
			ops = "R 20 14 27 14;P 5 9 11", foes = "", obj = "door ultima 13 15;npc quiroga 23 14",
			d = "bar 20 15;rack 6 14;rack 24 8;window 14 6;forge 28 15;lampara 14 3",
		 },
		{
			id = "canon", zone = "polvo", biome = "polvo", x = 10, y = 0, w = 2, h = 2, ex = "L0 R0 L1 R1 D0", name = "Cañón Rojo",
			ops = "R 5 15 9 17;R 50 15 58 17;R 26 17 36 32;A 26 29 36 32;P 11 19 16;P 19 23 24;P 9 27 14;P 18 30 22;P 18 18 23;P 40 16 45;P 40 29 45;P 48 25 53;P 40 21 45;A 28 20 34 24;K 26 20 27 24;R 0 18 4 28;R 58 18 63 28;S 28 33 28;A 28 33 28 33;R 28 33 28 33;B 48 33;B 34 17",
			foes = "bandit 31 17;gunner 50 25;pistolero 54 15;raider 44 33;bandit 22 23;raider 12 33", obj = "sign s_canon 7 15",
			d = "cactus 47 33;bones 20 33;tree 54 15;cross 30 17;rail 8 33;cart 52 33",
		 },
		{
			id = "campamento", zone = "polvo", biome = "polvo", x = 12, y = 0, w = 3, h = 1, ex = "L0 R0", name = "Campamento de los Colgados",
			ops = "K 9 0 10 14;P 20 11 26;P 22 7 27;X 32 14 34 14;X 33 13;R 42 13 51 14;P 43 9 49;X 57 14;P 60 11 67;P 70 8 76;B 30 15;B 54 15;B 69 15;G amb_campamento 88 0 89 14",
			foes = "",
			amb = {
				id = "amb_campamento", from = 18, to = 80,
				waves = ["bandit 30 15;bandit 45 13;pistolero 60 15", "bandit 64 11;bandit 23 11;heavy 72 15", "pistolero 24 15;bandit 46 9;bandit 73 8;pistolero 70 15"],
				say = "Los Colgados te esperaban",
			 },
			obj = "lever f_puente 73 8;npc coplero 5 15;rest r_camp 92 15",
			d = "tent 28 15;tent 38 15;tent 63 15;fire 53 15;wagon 80 15;gallows 47 13;banner 20 15;banner 84 15;poster 60 15",
		 },
		{
			id = "cementerio", zone = "polvo", biome = "polvo", x = 15, y = 0, w = 3, h = 1, ex = "L0 R0 D1", name = "Cementerio de la Frontera",
			ops = "R 20 13 28 14;P 34 10 41;P 52 11 58;R 62 12 73 14;P 64 8 70;P 74 5 79;G f_cardenal 90 0 91 14;B 60 15",
			foes = "raider 25 13;gunner 37 10;raider 55 15;raider 68 12;damned 80 15",
			obj = "chest c_cementerio 77 5 ojo;sign s_cardenal 86 15;spot q_confesion1 67 12",
			d = "grave 12 15;grave 16 15;cross 22 13;grave 26 13;tree 31 15;grave 36 15;cross 40 15;mausoleum 43 15;grave 57 15;grave 64 12;cross 71 12;tree 76 15;arch 88 15;fence 8 15;fence 54 15",
		 },
		{
			id = "arroyo", zone = "polvo", biome = "cueva", x = 4, y = 3, w = 2, h = 1, ex = "U1 L0 R0", name = "Cauce Enterrado",
			ops = "P 45 5 50;P 51 9 56;P 38 11 43;R 16 12 24 14;S 30 14 35;P 31 10 34;P 26 9 29;K 9 2 9 14;X 20 11",
			foes = "raider 22 12;miner 40 15;digger 56 15", obj = "chest c_arroyo 4 15 petaca;spot b_dibujo1 60 15",
			d = "bones 40 15;skeleton 58 15;root 24 2;root 52 2;coffin 13 15;lamp 47 12;lamp 14 8",
		 },
		{
			id = "raices", zone = "polvo", biome = "cueva", x = 4, y = 2, w = 2, h = 1, ex = "U1 R0 D1", name = "Las Raíces",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;S 20 14 26;P 21 10 25;R 4 11 13 14;P 14 8 18;X 8 10", foes = "raider 34 15;raider 56 15;stalker 30 15",
			obj = "doc d_raices 11 11", d = "root 20 2;root 34 2;root 44 2;bones 30 15;lamp 47 8;lamp 11 7;coffin 53 15",
		 },
		{
			id = "cripta", zone = "polvo", biome = "cueva", x = 6, y = 2, w = 2, h = 1, ex = "L0", name = "Cripta de los Seis",
			ops = "K 8 2 9 14;R 20 13 28 14;R 40 13 48 14;P 31 10 37;P 50 9 55;B 34 15", foes = "damned 26 13;damned 44 13;gunner 53 9",
			obj = "chest c_cripta 56 15 vida;tombs seis 58 15",
			d = "coffin 21 13;coffin 41 13;statue 34 15;candles 30 15;candles 38 15;cross 53 15;lamp 24 8;lamp 44 8",
		 },
		{
			id = "cisterna", zone = "polvo", biome = "cueva", x = 6, y = 1, w = 2, h = 1, ex = "L0 R0 U1", name = "Cisterna de Última Agua",
			ops = "O 18 15 34 16;P 20 12 23;P 26 10 29;P 32 12 35;P 45 5 50;P 52 9 56;P 40 9 44;P 44 12 47;R 6 11 12 11;P 13 13 15",
			foes = "raider 40 15;stalker 27 15", obj = "spot q_pozo 38 15", d = "pipe 6 3;pipe 36 3;root 27 2;bones 57 15;lamp 47 9;lamp 15 6",
		 },
		{
			id = "tuneles", zone = "polvo", biome = "cueva", x = 8, y = 1, w = 2, h = 1, ex = "L0 R0", name = "Túneles de Contrabando",
			ops = "R 12 13 20 14;P 24 10 31;X 33 14 34 14;X 34 13;K 42 2 43 14;P 48 11 54;B 38 15;P 13 9 17",
			foes = "bandit 18 13;bandit 28 10;bandit 36 15;pistolero 52 15", obj = "spot b_dibujo2 58 15",
			d = "crates 26 15;crates 56 15;beam 10 15;beam 22 15;beam 40 15;beam 54 15;lamp 16 8;lamp 36 8;lamp 51 6",
		 },
		{
			id = "santelmo", zone = "polvo", biome = "cueva", x = 8, y = 2, w = 3, h = 1, ex = "U2 R0", name = "Mina Vieja de San Telmo",
			ops = "P 77 5 82;P 70 9 75;P 83 11 88;R 52 12 62 14;P 41 10 47;P 63 8 67;X 36 14;P 11 11 17;P 22 10 28;K 90 2 91 14;B 56 12;B 74 15",
			foes = "raider 72 15;miner 58 12;bandit 44 10;miner 46 15",
			amb = { id = "amb_santelmo", from = 5, to = 28, waves = ["brute 20 15 coloso"], say = "El Coloso de San Telmo" },
			obj = "item w_recortada 5 15;rest r_santelmo 85 15",
			d = "beam 12 15;beam 30 15;beam 48 15;beam 68 15;beam 86 15;cart 40 15;rail 34 15;rail 66 15;skeleton 4 15;lamp 9 6;lamp 32 8;lamp 57 7;lamp 79 9",
		 },
		{
			id = "eco", zone = "polvo", biome = "cueva", x = 11, y = 2, w = 2, h = 1, ex = "L0 R0 D0", name = "Galería del Eco",
			ops = "G f_eco 14 14 17 14;P 22 10 27;R 31 12 38 14;P 42 9 48;S 40 14 44;P 6 10 10", foes = "stalker 26 15;miner 35 12;stalker 50 15",
			obj = "sign s_eco 11 15", d = "beam 20 15;beam 52 15;crystal 34 12;crystal 58 15;crystal 8 15;lamp 34 7;bones 28 15",
		 },
		{
			id = "nido", zone = "polvo", biome = "cueva", x = 13, y = 2, w = 2, h = 1, ex = "L0", name = "El Nido",
			ops = "P 14 11 20;P 26 8 34;P 41 11 47;B 30 15", foes = "",
			amb = {
				id = "amb_nido", from = 10, to = 56,
				waves = ["stalker 20 15;stalker 40 15", "stalker 16 15;stalker 30 15;stalker 46 15", "digger 44 15;stalker 24 15;stalker 34 15"],
				say = "Algo respira en el techo", prize = "c_nido",
			 },
			obj = "", d = "bones 16 15;bones 24 15;bones 38 15;skeleton 50 15;root 22 2;root 40 2;crystal 4 15",
		 },
		{
			id = "caravana", zone = "polvo", biome = "polvo", x = 12, y = 1, w = 2, h = 1, ex = "L0 R0", name = "La Caravana Perdida",
			ops = "R 20 13 28 14;P 33 10 40;X 45 14 46 14;X 45 13;B 30 15;P 50 9 55;G f_puente 58 0 59 14", foes = "raider 24 13;hunter 48 15;gunner 36 10",
			amb = {
				id = "amb_caravana", cond = "q_caravana", from = 26, to = 46,
				waves = ["raider 16 15;raider 52 15", "gunner 37 10;raider 14 15;bandit 52 15", "raider 14 15;pistolero 52 15;raider 50 15"],
				say = "Aguanta junto a la caravana",
			 },
			obj = "npc elias 36 15;sign s_puente 55 15", d = "wagon 33 15;wagon 40 15;bones 26 15;skeleton 30 15;cactus 12 15;tree 8 15;arch 57 15",
		 },
		{
			id = "patibulo", zone = "polvo", biome = "polvo", x = 14, y = 1, w = 2, h = 1, ex = "L0 R0", name = "El Patíbulo",
			ops = "P 14 11 20;P 43 11 49;P 28 9 35;P 51 5 54", foes = "", boss = { id = "cuervo", c = 46, r = 15, from = 16, to = 52 },
			obj = "item h_salto 32 15 cuervo;item a_revolver 52 5 cuervo",
			d = "gallows 31 15;gallows 12 15;gallows 52 15;cross 22 15;cross 40 15;tree 57 15;banner 6 15",
		 },
		{
			id = "boca", zone = "polvo", biome = "cueva", x = 16, y = 1, w = 2, h = 1, ex = "L0 U0 D1", name = "Boca de la Mina",
			ops = "P 7 11 12;P 19 8 23;P 13 5 18;G f_boca 38 2 39 14;P 52 11 56", foes = "miner 28 15;miner 56 15",
			obj = "lock f_boca 35 15 k_mina&f_presa;rest r_boca 26 15",
			d = "arch 38 15;beam 10 15;beam 24 15;beam 50 15;cart 58 15;rail 40 15;rail 54 15;lamp 30 8;lamp 44 8;crystal 60 15",
		 },
	])


