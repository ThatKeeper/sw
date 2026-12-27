class_name MDataSalasLinde
extends RefCounted
## LA LINDE ROJA y EL DESAGÜE. Lo que hay más allá de la Compañía y el sitio donde se apaga.
# Procede de js/data/salas-linde.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "bermejal", zone = "linde", biome = "linde", x = 37, y = 1, w = 3, h = 1, ex = "L0 R0", name = "El Bermejal",
			ops = "R 16 13 28 14;P 32 10 38;R 44 12 56 14;P 60 9 66;R 70 13 80 14", foes = "coyote 24 13;pistolero 50 12;buitre 36 5;buitre 62 5;bandit 76 13",
			obj = "sign s_bermejal 8 15;spot q_carta7 63 9",
			d = "cactus 12 15;cactus 34 15;cactus 48 12;deadtree 24 13;bones 40 15;skeleton 58 15;cactus 74 13;tree 86 15;cross 66 15",
		 },
		{
			id = "posta", zone = "linde", biome = "linde", x = 40, y = 1, w = 2, h = 1, ex = "L0 R0 D0", name = "Posta del Bermejo", town = true,
			ops = "P 34 11 46;P 36 7 44;R 52 13 58 14", foes = "",
			obj = "rest r_posta 28 15;npc coyote 40 15;npc cain 48 15 !cain_fuera;npc postera 36 11;sign s_posta 24 15",
			d = "house 33 15 14 POSTA;tent 6 15;fence 50 15;fire 30 15;cactus 60 15;wagon 21 15;post 26 15;well 55 13",
		 },
		{
			id = "canonbermejo", zone = "linde", biome = "linde", x = 42, y = 0, w = 2, h = 3, ex = "L1 L2 R0 R1 R2", name = "Cañón del Bermejo",
			ops = "R 24 20 38 24;P 14 30 20;P 8 26 13;P 16 23 22;P 40 29 46;P 44 25 50;P 50 21 56;P 40 18 46;P 30 16 36;P 48 14 53;R 5 33 22 35;P 23 33 30;P 34 47 40;P 26 43 32;P 34 39 40;P 26 36 31;P 44 50 50;H 34 27;R 44 33 63 35",
			foes = "gunner 30 20;buitre 40 12;coyote 14 33;hunter 52 33;pistolero 30 51;buitre 20 40;bandit 46 51", obj = "chest c_canonbermejo 9 26 pieza",
			d = "cactus 34 20;bones 12 33;deadtree 56 33;skeleton 20 51;cactus 36 51;rail 50 51;cross 28 20;tree 10 51",
		 },
		{
			id = "mesa", zone = "linde", biome = "linde", x = 44, y = 0, w = 3, h = 1, ex = "L0 R0", name = "La Mesa de los Pike",
			ops = "R 5 13 20 14;P 26 11 34;P 62 11 70;P 44 8 52", foes = "", boss = { id = "jonas", c = 62, r = 15, from = 28, to = 74 },
			obj = "npc micaela 14 13 !jefe_jonas;chest c_mesa 48 8 vida",
			d = "tent 34 15;tent 74 15;fire 54 15;wagon 82 15;fence 26 15;banner 60 15;cactus 90 15;gallows 44 15",
		 },
		{
			id = "mirador", zone = "linde", biome = "linde", x = 47, y = 0, w = 2, h = 1, ex = "L0", name = "Mirador de la Piedra Sola",
			ops = "R 14 13 22 14;P 26 10 32", foes = "buitre 24 5;coyote 40 15", obj = "spot e_mirador 34 15;doc d_pike 29 10",
			d = "cactus 10 15;cross 30 15;skeleton 38 15;deadtree 54 15;bones 18 13",
		 },
		{
			id = "casapike", zone = "linde", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "Cabaña de los Pike", ops = "P 6 10 12", foes = "",
			obj = "door cactal 16 15;npc viejopike 24 15;spot q_carta8 9 10",
			d = "table 20 15;bunk 7 15;window 24 6;rack 12 9;lampara 16 3;stairs 13 15;fire 27 15",
		 },
		{
			id = "cactal", zone = "linde", biome = "linde", x = 44, y = 1, w = 3, h = 1, ex = "L0 R0", name = "El Cactal",
			ops = "S 20 14 28;P 22 11 26;R 32 12 42 14;S 46 14 56;P 49 10 53;R 60 13 72 14;P 76 10 82",
			foes = "raider 38 12;buitre 50 5;hunter 66 13;coyote 86 15;pistolero 79 10", obj = "door casapike 88 15",
			d = "cactus 8 15;cactus 14 15;cactus 34 12;cactus 40 12;cactus 58 15;cactus 64 13;cactus 74 15;house 83 15 11 PIKE;bones 30 15;tree 78 15",
		 },
		{
			id = "tormenta", zone = "linde", biome = "linde", x = 47, y = 1, w = 3, h = 1, ex = "L0 R0 D2", name = "Llano de la Tormenta",
			ops = "P 45 5 50;P 52 9 57;P 38 11 44;R 10 13 22 14;P 26 10 32;R 62 12 72 14;P 84 11 90", foes = "",
			amb = {
				id = "amb_tormenta", from = 14, to = 70,
				waves = ["bandit 20 13;pistolero 60 15;buitre 40 5", "coyote 30 15;coyote 60 15;hunter 66 12", "heavy 58 15;pistolero 26 10;buitre 50 4;buitre 24 5"],
				say = "Los primos de los Pike",
			 },
			obj = "", d = "deadtree 14 13;cross 34 15;bones 42 15;skeleton 60 15;cactus 76 15;wagon 80 15;lamp 47 9",
		 },
		{
			id = "ruinasfuerte", zone = "linde", biome = "linde", x = 50, y = 1, w = 3, h = 1, ex = "L0 R0", name = "Fuerte Medina",
			ops = "R 5 15 12 17;P 20 11 27;P 66 11 73;P 42 8 52", foes = "", boss = { id = "rosaura", c = 62, r = 15, from = 24, to = 72 },
			obj = "spot e_deuda 84 15 rosaura;rest r_fuerte 8 15",
			d = "tower 16 15;arch 80 15;fence 30 15;fence 60 15;banner 36 15;banner 58 15;wagon 46 15;deadtree 74 15;grave 88 15;grave 91 15",
		 },
		{
			id = "cabana", zone = "linde", biome = "linde", x = 53, y = 1, w = 2, h = 1, ex = "L0 R0", name = "La Casa del Tejado Azul", town = true,
			ops = "P 24 11 36", foes = "", obj = "door casalucia 30 15;npc coyote2 40 15;rest r_cabana 46 15;spot e_huerto 14 15",
			d = "house 23 15 15 ;fence 10 15;fence 18 15;tree 44 15;tree 8 15;well 50 15;tree 58 15",
		 },
		{
			id = "casalucia", zone = "linde", biome = "interior", inside = true, w = 1, h = 1, ex = "", name = "Cuarto de Lucía", town = true, ops = "P 5 11 11",
			foes = "", obj = "door cabana 16 15;spot e_mesa 22 15;doc d_lucia 8 11;spot e_pared 27 15",
			d = "table 22 15;bunk 7 15;window 14 6;window 24 6;shelf 28 15;lampara 18 3;stairs 13 15",
		 },
		{
			id = "vado", zone = "linde", biome = "linde", x = 55, y = 1, w = 2, h = 1, ex = "L0", name = "Vado del Bermejo", ops = "R 48 13 63 14", foes = "",
			obj = "spot f_vado 36 15", d = "tree 8 15;cross 20 15;fence 28 15;deadtree 44 15",
		 },
		{
			id = "cuevaroja", zone = "linde", biome = "cuevaroja", x = 40, y = 2, w = 2, h = 1, ex = "U0 R0", name = "Cueva de Coyote",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;R 34 13 44 14;P 48 10 54", foes = "stalker 30 15;coyote 40 13;digger 54 15", obj = "doc d_coyote 51 10",
			d = "crystal 26 15;bones 36 13;skeleton 48 15;fire 58 15;lamp 16 9;lamp 38 8;root 30 2",
		 },
		{
			id = "salar", zone = "linde", biome = "cuevaroja", x = 44, y = 2, w = 3, h = 1, ex = "L0 R0", name = "El Salar Hondo",
			ops = "O 14 15 30 16;H 18 6;H 26 6;R 34 12 42 14;S 46 14 60;E 48 11 52;E 55 9 59;R 64 12 74 14;Z 84 2 85 14",
			foes = "wraith 22 7;stalker 38 12;abom 70 12;wraith 54 5", obj = "chest c_salar 38 12 ojo;chest c_salar2 90 15 vida",
			d = "crystal 8 15;crystal 32 15;crystal 44 15;crystal 62 15;crystal 78 15;crystal 88 15;lamp 12 8;lamp 38 7;lamp 70 7;skeleton 80 15",
		 },
		{
			id = "simahuellas", zone = "linde", biome = "cuevaroja", x = 47, y = 2, w = 3, h = 1, ex = "L0 U2", name = "Sima de las Huellas",
			ops = "P 77 5 82;P 70 9 75;P 83 11 88;R 16 12 26 14;P 30 9 36;K 42 2 43 14;R 52 12 62 14",
			foes = "digger 22 12;hunter 56 12;stalker 34 15;coyote 66 15", obj = "chest c_sima 34 9 petaca;spot q_farol4 58 12",
			d = "root 20 2;root 60 2;bones 12 15;bones 48 15;crystal 38 15;skeleton 66 15;lamp 22 7;lamp 57 7;lamp 79 9",
		 },
		{
			id = "aliviadero", zone = "desague", biome = "desague", x = 4, y = 6, w = 1, h = 2, ex = "U0 L1", name = "El Aliviadero",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;P 18 16 23;P 7 20 13;P 18 24 23;P 9 28 15", foes = "stalker 21 24;guarda 22 33", obj = "rest r_aliviadero 9 33",
			d = "pipe 4 3;pipe 22 20;gear 26 14;lamp 11 8;lamp 21 12;lamp 10 16;lamp 21 20;lamp 12 24;chain 28 2",
		 },
		{
			id = "filtros", zone = "desague", biome = "desague", x = 1, y = 7, w = 3, h = 1, ex = "R0 L0", name = "Galería de Filtros",
			ops = "O 14 15 34 16;P 28 12 32;P 20 10 24;P 12 12 16;V 40 4 2 15 2.2 0;V 50 4 2 15 2.2 1.1;R 58 12 68 14;H 24 5",
			foes = "fogonero 46 15;wraith 26 7;heavy 62 12;guarda 76 15;escribiente 65 12", obj = "chest c_filtros 22 10 vida",
			d = "pipe 6 3;pipe 38 3;pipe 72 3;gear 42 5;gear 52 5;machine 84 15;lamp 10 8;lamp 36 8;lamp 63 7;lamp 88 8",
		 },
		{
			id = "pozoruedas", zone = "desague", biome = "desague", x = 0, y = 7, w = 1, h = 2, ex = "R0 R1", name = "Pozo de Ruedas",
			ops = "P 18 16 23;P 7 20 13;P 18 24 23;P 9 28 15", foes = "wraith 16 22;gunner 20 24;fogonero 12 33", obj = "",
			d = "wheel 10 10;gear 24 6;gear 6 26;wheel 24 28;chain 14 2;lamp 21 12;lamp 10 16;lamp 21 20",
		 },
		{
			id = "reparto", zone = "desague", biome = "desague", x = 1, y = 8, w = 3, h = 1, ex = "L0 R0", name = "Cámara de Reparto",
			ops = "R 14 12 24 14;P 28 9 34;R 42 12 54 14;P 58 9 64;R 72 12 82 14", foes = "",
			amb = {
				id = "amb_reparto", from = 14, to = 80,
				waves = [
					"guarda 30 15;escribiente 48 12;guarda 66 15", "fogonero 40 15;heavy 60 15;gunner 61 9",
					"recaudador 34 15;escribiente 48 12;escribiente 76 12;guarda 58 15", "guardian 56 15;abom 36 15;gunner 31 9",
				],
				say = "Última barrera del turno de noche",
			 },
			obj = "doc d_orden 48 12", d = "machine 8 15;machine 36 15;machine 66 15;pipe 14 3;pipe 48 3;pipe 78 3;wheel 48 6;lamp 19 7;lamp 60 6;lamp 78 7",
		 },
		{
			id = "antefirma", zone = "desague", biome = "tinta", x = 4, y = 8, w = 2, h = 1, ex = "L0 R0", name = "Oficina del Falsario",
			ops = "P 18 11 26;P 40 11 48", foes = "", obj = "rest r_antefirma 32 15;spot e_oficina 22 11;spot e_carta 44 11",
			d = "desk 20 15;desk 42 15;shelf 12 15;shelf 50 15;shelf 24 11;shelf 42 11;clock 32 5;lamp 14 7;lamp 32 9;lamp 54 7;window 32 9;candles 36 15",
		 },
		{
			id = "maestra", zone = "desague", biome = "desague", x = 6, y = 8, w = 3, h = 1, ex = "L0", name = "La Compuerta Maestra",
			ops = "P 24 11 32;P 62 11 70;P 43 8 52", foes = "", boss = { id = "falsario", c = 64, r = 15, from = 22, to = 74 },
			obj = "spot f_final 84 15 falsario",
			d = "wheel 84 9;pipe 6 3;pipe 40 3;pipe 72 3;machine 14 15;column 20 15;column 76 15;gear 30 5;gear 64 5;lamp 12 8;lamp 47 5;lamp 80 8;chain 48 2",
		 },
	])


