class_name MDataBiomas
extends RefCounted
## Identidad de cada ambiente: cielo o cueva, paletas de roca, capas de fondo, niebla, luz y música.
## rock: 5 tonos de sombra a luz; crust: canto iluminado; bg: tres capas [relleno, filo]; dark: 0..1 cuánto pesa la penumbra.
# Procede de js/data/biomas.js

static var BIOME


static func _arranca():
	BIOME = {
		polvo = {
			sky = true, theme = "polvo", amb = "viento", style = "tierra", rock = MArtPalette.PAL.earth,
			crust = [MArtPalette.PAL.sand[1], MArtPalette.PAL.sand[2], MArtPalette.PAL.sand[4]], back = "original", calm = MArtPalette.PAL.skyCalm,
			fight = MArtPalette.PAL.skyFight, fog = MArtPalette.PAL.sand[2], dark = 0, mote = MArtPalette.PAL.sand,
		 },
		pueblo = {
			sky = true, theme = "ultima", amb = "viento", style = "tierra", rock = MArtPalette.PAL.earth,
			crust = [MArtPalette.PAL.sand[1], MArtPalette.PAL.sand[2], MArtPalette.PAL.sand[4]], back = "original",
			calm = ["#130b10", "#23131a", "#3a2023", "#5a322a", "#834c30", "#ab6e3c", "#cf944e", "#ecc078"], fight = MArtPalette.PAL.skyFight,
			fog = MArtPalette.PAL.sand[2], dark = 0, mote = MArtPalette.PAL.sand,
		 },
		cueva = {
			theme = "polvo_cueva", amb = "cueva", style = "tierra", rock = MArtPalette.PAL.earth,
			crust = [MArtPalette.PAL.earth[3], MArtPalette.PAL.earth[4], MArtPalette.PAL.sand[2]], back = "cueva",
			bg = [["#382318", "#4a2f1e"], ["#281914", "#38231a"], ["#1b1110", "#2a1a15"]], fog = "#4d3120", dark = 0.34, mote = MArtPalette.PAL.sand,
		 },
		interior = {
			theme = "polvo_ruina", amb = "", style = "tablas", rock = MArtPalette.PAL.wood,
			crust = [MArtPalette.PAL.wood[3], MArtPalette.PAL.wood[4], MArtPalette.PAL.wood[5]], back = "cueva", flat = true,
			bg = [["#1b0f0d", "#2d1b14"], ["#160c0b", "#241510"], ["#110909", "#1c100d"]], fog = "#2d1b14", dark = 0.1, mote = MArtPalette.PAL.sand,
		 },
		entranas = {
			theme = "entranas", amb = "cueva", style = "veta", rock = ["#0f0d14", "#191621", "#252030", "#383044", "#524a5c"],
			crust = ["#383044", "#625a6b", "#918a92"], vein = MArtPalette.PAL.violet, back = "mina",
			bg = [["#382c49", "#4a3a5e"], ["#282036", "#382c49"], ["#1b1626", "#2a2238"]], fog = "#371b49", dark = 0.45, mote = MArtPalette.PAL.violet,
		 },
		candil = {
			theme = "candil", amb = "cueva", style = "veta", rock = ["#120e12", "#1e171b", "#2c2226", "#433235", "#5f4a45"],
			crust = ["#5f4a45", "#8a6438", "#dcb978"], vein = MArtPalette.PAL.ember, back = "mina",
			bg = [["#46302a", "#5f4232"], ["#312220", "#453028"], ["#201617", "#322220"]], fog = "#6b1f0f", dark = 0.22, mote = MArtPalette.PAL.ember,
		 },
		fundicion = {
			theme = "fundicion", amb = "horno", style = "hierro", rock = ["#120b0c", "#201314", "#31201d", "#4a302a", "#6b4636"],
			crust = ["#6b4636", "#8f5a38", "#d38a48"], vein = MArtPalette.PAL.ember, back = "mina",
			bg = [["#3a1711", "#5c2413"], ["#26100f", "#3d1812"], ["#170b0c", "#26100f"]], fog = "#b8400f", dark = 0.22, mote = MArtPalette.PAL.ember,
		 },
		lab = {
			theme = "lab", amb = "maquina", style = "azulejo", flat = true, rock = ["#0d1215", "#172024", "#243136", "#38484b", "#566866"],
			crust = ["#566866", "#7f9288", "#b9c7b4"], vein = MArtPalette.PAL.violet, back = "mina",
			bg = [["#1a2629", "#273739"], ["#131c1f", "#1d292c"], ["#0d1416", "#162022"]], fog = "#38484b", dark = 0.32, mote = MArtPalette.PAL.violet,
		 },
		consagrada = {
			sky = true, theme = "consagrada", amb = "viento", style = "ceniza", rock = ["#0e1014", "#181b21", "#252a31", "#39414a", "#58616a"],
			crust = ["#58616a", "#8b9191", "#cfd0be"], back = "consagrada",
			calm = ["#080b12", "#0e1520", "#172430", "#263a45", "#3d545a", "#5f756f", "#8c9a86", "#bdbf9f"],
			fight = ["#0a0710", "#180b1a", "#2c1026", "#48162f", "#651d35", "#83303b", "#a04a47", "#c0715a"],
			bg = [["#33474e", "#4a6064"], ["#22313a", "#33464d"], ["#141d25", "#212e36"]], fog = "#8c9a86", dark = 0.05, mote = ["#58616a", "#8b9191", "#cfd0be"],
		 },
		catacumba = {
			theme = "catacumba", amb = "cueva", style = "sillar", rock = ["#0c0f12", "#161b1f", "#222a2e", "#354044", "#525f5f"],
			crust = ["#525f5f", "#83907f", "#c4c5a4"], back = "cripta", flat = true,
			bg = [["#2b3b41", "#3c4f55"], ["#1f2b30", "#2d3c42"], ["#151d22", "#222d33"]], fog = "#3d545a", dark = 0.38, mote = ["#58616a", "#8b9191", "#cfd0be"],
		 },
		agua = {
			theme = "agua", amb = "cueva", style = "veta", rock = ["#0b1214", "#121d20", "#1c2c2f", "#2c4244", "#43605c"],
			crust = ["#2c4244", "#4f7068", "#8fae98"], vein = ["#0e1f22", "#1d4a48", "#2f7a70", "#66b59c", "#c2ecd0"], back = "cueva",
			bg = [["#25403f", "#345654"], ["#1a2d2f", "#264041"], ["#111f22", "#1a2d30"]], fog = "#2c5552", dark = 0.4, mote = ["#2f7a70", "#66b59c", "#c2ecd0"],
		 },
		villa = {
			theme = "villa", amb = "maquina", style = "veta", rock = ["#101218", "#191d26", "#262c38", "#3a4252", "#566074"],
			crust = ["#3a4252", "#66718a", "#a9b3c0"], vein = MArtPalette.PAL.bone, back = "mina",
			bg = [["#343c50", "#465068"], ["#252b3a", "#343c50"], ["#181c28", "#252b3a"]], fog = "#3a4252", dark = 0.28, mote = MArtPalette.PAL.bone,
		 },
		huerto = {
			sky = true, theme = "huerto", amb = "viento", style = "ceniza", rock = ["#120f10", "#1f1a19", "#302824", "#4a3e34", "#6b5b48"],
			crust = ["#6b5b48", "#9a8560", "#dcc890"], back = "consagrada",
			calm = ["#160d14", "#25151e", "#3b2228", "#593434", "#7e4d3f", "#a56f4e", "#c99a66", "#ecce94"],
			fight = ["#0a0710", "#180b1a", "#2c1026", "#48162f", "#651d35", "#83303b", "#a04a47", "#c0715a"],
			bg = [["#5d4238", "#7a5a48"], ["#3f2c2a", "#5a4038"], ["#26191b", "#3a2828"]], fog = "#a56f4e", dark = 0.05, mote = MArtPalette.PAL.sand,
		 },
		reloj = {
			theme = "reloj", amb = "maquina", style = "sillar", rock = ["#120d0a", "#201711", "#33261a", "#4f3c26", "#735a36"],
			crust = ["#735a36", "#a4824a", "#e6cc88"], back = "cripta", flat = true,
			bg = [["#3d2e20", "#57432c"], ["#2a1f17", "#3d2e20"], ["#1a130f", "#2a1f17"]], fog = "#6b4e2a", dark = 0.32, mote = MArtPalette.PAL.sand,
		 },
		boveda = {
			theme = "boveda", amb = "maquina", style = "sillar", flat = true, rock = ["#0c0e0c", "#151a16", "#202822", "#35412f", "#5a6340"],
			crust = ["#5a6340", "#a48a42", "#f0d489"], back = "cripta", bg = [["#26352c", "#36483a"], ["#1b2620", "#28362c"], ["#121a16", "#1d2822"]],
			fog = "#3a4a34", dark = 0.28, mote = MArtPalette.PAL.sand,
		 },
		huertohondo = {
			theme = "huertohondo", amb = "cueva", style = "veta", rock = ["#0c120d", "#151f16", "#213022", "#365034", "#587548"],
			crust = ["#365034", "#64864c", "#b8cf86"], vein = ["#14261a", "#28502c", "#4b8a42", "#8fc46a", "#dcf0b0"], back = "cueva",
			bg = [["#2f4a32", "#426344"], ["#203324", "#2f4a32"], ["#152218", "#203324"]], fog = "#365034", dark = 0.34, mote = ["#4b8a42", "#8fc46a", "#dcf0b0"],
		 },
		noche = {
			sky = true, theme = "escondite", amb = "viento", style = "tierra", rock = ["#0b0d18", "#141829", "#20263d", "#323b58", "#4c5878"],
			crust = ["#323b58", "#5c6b8e", "#a9b9cc"], back = "original",
			calm = ["#05070f", "#090d1b", "#0f162a", "#17213c", "#22304f", "#334663", "#4d647c", "#738c98"],
			fight = ["#0a0710", "#180b1a", "#2c1026", "#48162f", "#651d35", "#83303b", "#a04a47", "#c0715a"],
			bg = [["#22304f", "#33466a"], ["#151e35", "#22304f"], ["#0c1222", "#151e35"]], fog = "#334663", dark = 0.12, mote = ["#5c6b8e", "#a9b9cc", "#e4ead8"],
		 },
		nocheint = {
			theme = "escondite", amb = "", style = "tablas", rock = ["#120b0d", "#20131a", "#332026", "#4d3230", "#6e4a3c"],
			crust = ["#4d3230", "#80583e", "#d8a860"], back = "cueva", flat = true, bg = [["#2a1c22", "#43302f"], ["#1f151b", "#322324"], ["#150e13", "#231820"]],
			fog = "#6b3f22", dark = 0.24, mote = MArtPalette.PAL.ember,
		 },
		ruina = {
			sky = true, theme = "ruina", amb = "viento", style = "tablas", rock = ["#100c0e", "#1d1719", "#2f2626", "#473a35", "#665548"],
			crust = ["#473a35", "#7c6650", "#b9a27a"], back = "original",
			calm = ["#0f0b0f", "#1b1518", "#2e2322", "#48362c", "#665038", "#866c48", "#a68a5c", "#c9b07c"], fight = MArtPalette.PAL.skyFight,
			bg = [["#3a2d28", "#54423a"], ["#271f1e", "#3a2d28"], ["#181315", "#271f1e"]], fog = "#866c48", dark = 0.08, mote = MArtPalette.PAL.sand,
		 },
		polvorin = {
			theme = "polvorin", amb = "cueva", style = "tierra", rock = ["#160c08", "#281610", "#42241a", "#643a26", "#8c5836"],
			crust = ["#643a26", "#a86c34", "#f0b850"], back = "mina", bg = [["#54301c", "#74452a"], ["#3a2014", "#54301c"], ["#22130d", "#3a2014"]],
			fog = "#a8541c", dark = 0.3, mote = MArtPalette.PAL.ember,
		 },
		tinta = {
			theme = "tinta", amb = "maquina", style = "tablas", flat = true, rock = ["#08090e", "#10121b", "#1b1f2c", "#2b3142", "#454d60"],
			crust = ["#2b3142", "#6a7080", "#d6cfb6"], back = "mina", bg = [["#3a3c44", "#55565a"], ["#25272f", "#3a3c44"], ["#14161d", "#25272f"]],
			fog = "#2b3142", dark = 0.3, mote = MArtPalette.PAL.bone,
		 },
		linea = {
			theme = "linea", amb = "maquina", style = "hierro", rock = ["#0a0f12", "#121a1f", "#1e2a30", "#304048", "#4c6068"],
			crust = ["#304048", "#6e8488", "#d8b45c"], vein = MArtPalette.PAL.ember, back = "mina",
			bg = [["#24383e", "#365058"], ["#18272c", "#24383e"], ["#0f191d", "#18272c"]], fog = "#3c5a60", dark = 0.42, mote = ["#6e8488", "#b8c4b8", "#f0d489"],
		 },
		direccion = {
			theme = "direccion", amb = "maquina", style = "sillar", flat = true, rock = ["#120a0c", "#201216", "#341c22", "#502c30", "#744442"],
			crust = ["#502c30", "#96644c", "#e8c88c"], back = "cripta", bg = [["#4a2a2c", "#66403c"], ["#331c20", "#4a2a2c"], ["#201216", "#331c20"]],
			fog = "#74302c", dark = 0.26, mote = MArtPalette.PAL.sand,
		 },
		linde = {
			sky = true, theme = "linde", amb = "viento", style = "tierra", rock = ["#180608", "#2c0c0e", "#4a1614", "#742820", "#a24632"],
			crust = ["#742820", "#c86440", "#f8b878"], back = "original",
			calm = ["#1a0a1c", "#34122a", "#5a1c34", "#8a2c34", "#b84834", "#dc7040", "#f0a058", "#fcd894"],
			fight = ["#12060c", "#280a14", "#4a101a", "#781a1c", "#a42c20", "#cc4c28", "#e87c3c", "#f8b468"],
			bg = [["#8a3430", "#ac4c38"], ["#5c1f26", "#7c2e2c"], ["#34121c", "#541c24"]], fog = "#dc7040", dark = 0, mote = ["#c86440", "#f0a058", "#fcd894"],
		 },
		cuevaroja = {
			theme = "cuevaroja", amb = "cueva", style = "veta", rock = ["#14070a", "#260d10", "#401818", "#642a22", "#8c4632"],
			crust = ["#642a22", "#a8603c", "#f0b078"], vein = MArtPalette.PAL.crimson, back = "cueva",
			bg = [["#5a2420", "#7a362a"], ["#3c1618", "#5a2420"], ["#240c10", "#3c1618"]], fog = "#8a3424", dark = 0.36, mote = ["#c86440", "#f0a058", "#fcd894"],
		 },
		desague = {
			theme = "desague", amb = "maquina", style = "hierro", rock = ["#060d12", "#0c1a22", "#142c38", "#224654", "#3a6876"],
			crust = ["#224654", "#54909a", "#b4e0dc"], vein = MArtPalette.PAL.violet, back = "mina",
			bg = [["#1a4450", "#285e6a"], ["#103038", "#1a4450"], ["#0a1e24", "#103038"]], fog = "#1f5a68", dark = 0.36, mote = ["#54909a", "#b4e0dc", "#c08cf0"],
		 },
	 }


