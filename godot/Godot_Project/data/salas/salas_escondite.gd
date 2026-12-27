class_name MDataSalasEscondite
extends RefCounted
## EL ESCONDITE. Las mismas salas se visitan dos veces: vivas, en el prólogo (variante "pro"), y en ruinas,
## cuando el lazo permite volver a subir la vereda. La variante se elige en Rooms.live con la bandera "prologo".
# Procede de js/data/salas-escondite.js



static func _arranca():
	MRooms.defRooms([
		{
			id = "vereda", zone = "polvo", biome = "ruina", x = 3, y = 1, w = 1, h = 1, ex = "L0 R0", name = "Vereda Vieja",
			ops = "R 9 5 19 14;R 13 0 15 1;G h_lazo 13 2 15 4;H 23 4;H 5 4", foes = "coyote 26 15", obj = "sign s_vereda 28 15",
			d = "deadtree 6 15;cross 25 15;bones 12 5;fence 3 15",
			pro = {
				ex = "L0", name = "La Vereda", biome = "noche", ops = "R 12 14 18 14;R 14 13 16 13", foes = "guarda 24 15",
				obj = "spot p_carreta 27 15;sign p_salta 5 15", d = "tree 6 15;fence 3 15;tree 21 15;wagon 28 15",
			 },
		 },
		{
			id = "cuadra", zone = "polvo", biome = "ruina", x = 2, y = 1, w = 1, h = 1, ex = "L0 R0 D0", name = "La Cuadra",
			ops = "P 6 10 12;P 20 10 26;P 13 6 19", foes = "raider 22 15;gunner 9 10", obj = "spot q_carta1 24 10;chest c_cuadra 16 6 vida",
			d = "fence 5 15;crates 25 15;beam 8 15;beam 24 15;bones 11 15;lamp 16 9",
			pro = {
				ex = "L0 R0", biome = "noche", ops = "P 6 10 12;P 20 10 26", foes = "", obj = "npc p_grillo 9 15;sign p_dispara 16 15",
				d = "fence 5 15;crates 25 15;beam 8 15;beam 24 15;lamp 16 9;wagon 21 15",
			 },
		 },
		{
			id = "escondite", zone = "polvo", biome = "ruina", x = 0, y = 1, w = 2, h = 1, ex = "R0 D0", name = "El Escondite",
			ops = "P 25 11 33;P 36 8 43;P 20 13 23", foes = "", boss = { id = "traidor", c = 48, r = 15, from = 20, to = 52, cond = "verdad_entera" },
			obj = "spot e_pacto 30 15;rest r_escondite 56 15;doc d_pacto 39 8",
			d = "table 30 15;bunk 10 15;bunk 24 15;window 38 6;crates 46 15;bones 21 15;skeleton 42 15;stairs 50 15;candles 33 15",
			pro = {
				ex = "R0",
				amb = {
					id = "pro_amb", cond = "pro_carreta", from = 30, to = 56, waves = ["guarda 24 15;guarda 58 15", "guarda 12 15;guarda 59 15;guarda 57 15"],
					say = "Han encontrado la vereda", done = func(): return Prologo.taken(),
				 },
				biome = "nocheint", ops = "P 25 11 33;P 36 8 43;P 20 13 23", foes = "",
				obj = "npc p_cuervo 38 15;npc p_ruelas 26 15;npc p_luna 9 15;npc p_prieto 32 15;spot e_pacto 20 15;sign p_mueve 46 15",
				d = "table 30 15;bunk 10 15;bunk 5 15;window 38 6;crates 46 15;stairs 50 15;candles 33 15;lampara 30 4;rack 40 7",
			 },
		 },
		{
			id = "bodegaesc", zone = "polvo", biome = "cueva", x = 0, y = 2, w = 2, h = 1, ex = "U0 R0", name = "Bodega del Escondite",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;R 34 12 42 14;P 46 9 52;K 26 2 27 14", foes = "damned 38 12;stalker 50 15;digger 22 15",
			obj = "spot q_carta2 49 9;chest c_bodegaesc 6 15 pieza", d = "crates 10 15;rack 21 8;lamp 16 9;lamp 48 6;root 30 2;coffin 38 12;crates 57 15",
		 },
		{
			id = "tunelesc", zone = "polvo", biome = "cueva", x = 2, y = 2, w = 2, h = 1, ex = "L0 U0", name = "Túnel de la Huida",
			ops = "P 13 5 18;P 20 9 25;P 8 12 13;R 36 13 44 14;S 46 14 50;Z 52 2 53 14;P 30 10 35", foes = "damned 40 13;stalker 28 15",
			obj = "chest c_tunelesc 58 15 ojo;spot q_moneda 61 15",
			d = "beam 10 15;beam 28 15;beam 45 15;lamp 16 9;lamp 38 8;skeleton 32 15;root 24 2;crystal 57 15",
		 },
	])


