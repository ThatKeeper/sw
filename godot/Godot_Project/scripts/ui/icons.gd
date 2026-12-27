class_name ICONS
extends RefCounted
## ICONOS. Grabados pequeños de 24x24 píxeles dibujados con las mismas primitivas que el resto del juego.
## Icons.el('candado', 'bronce') devuelve un lienzo para el HTML; Icons.put(g, ...) lo pinta en el HUD.
# «ICONS» en js/ui/iconos.js



static func _arranca():
	pass


static func _arranca_MUiTactil():
	pass


static func hablar(g = null, a = null, b = null):
	MArtPixel.P(g, a, [2, 4, 22, 4, 22, 16, 12, 16, 7, 22, 7, 16, 2, 16])
	for x in [6, 11, 16]:
		MArtPixel.R(g, x, 9, 3, 3, b)

static func puerta(g = null, a = null, b = null):
	MArtPixel.R(g, 5, 2, 14, 20, b)
	MArtPixel.R(g, 7, 4, 10, 18, a)
	MArtPixel.R(g, 11, 4, 1, 18, b)
	MArtPixel.R(g, 14, 12, 2, 3, b)
	MArtPixel.R(g, 2, 22, 20, 2, a)

static func cofre(g = null, a = null, b = null):
	MArtPixel.P(g, a, [3, 11, 5, 5, 19, 5, 21, 11])
	MArtPixel.R(g, 3, 12, 18, 9, a)
	MArtPixel.R(g, 3, 12, 18, 1, b)
	MArtPixel.R(g, 10, 10, 4, 6, b)
	MArtPixel.R(g, 11, 12, 2, 2, a)
	for x in [5, 18]:
		MArtPixel.R(g, x, 6, 1, 15, b)

static func papel(g = null, a = null, b = null):
	MArtPixel.P(g, a, [5, 2, 16, 2, 20, 6, 20, 22, 5, 22])
	MArtPixel.P(g, b, [16, 2, 16, 6, 20, 6])
	for y in [9, 12, 15, 18]:
		MArtPixel.R(g, 8, y, 6 if y == 18 else 9, 1, b)

static func palanca(g = null, a = null, b = null):
	MArtPixel.R(g, 4, 18, 16, 4, a)
	MArtPixel.R(g, 4, 21, 16, 1, b)
	MArtPixel.L(g, 11, 17, 17, 6, 3, a)
	MArtPixel.D(g, 18, 5, 3.4, b)
	MArtPixel.D(g, 18, 5, 2, a)

static func candado(g = null, a = null, b = null):
	MArtPixel.O(g, 12, 9, 5.5, a, PI, MArtPixel.TAU_, 3)
	MArtPixel.R(g, 5, 10, 14, 12, a)
	MArtPixel.R(g, 5, 20, 14, 2, b)
	MArtPixel.D(g, 12, 15, 2, b)
	MArtPixel.R(g, 11, 15, 2, 4, b)

static func abierto(g = null, a = null, b = null):
	MArtPixel.O(g, 8, 9, 5.5, a, PI, MArtPixel.TAU_, 3)
	MArtPixel.R(g, 8, 10, 13, 12, a)
	MArtPixel.R(g, 8, 20, 13, 2, b)
	MArtPixel.D(g, 14, 15, 2, b)

static func llave(g = null, a = null, b = null):
	MArtPixel.O(g, 7, 7, 4, a, 0, MArtPixel.TAU_, 3)
	MArtPixel.L(g, 10, 10, 20, 20, 3, a)
	MArtPixel.L(g, 16, 16, 19, 13, 2, a)
	MArtPixel.L(g, 19, 19, 22, 16, 2, b)

static func fuego(g = null, a = null, b = null):
	MArtPixel.P(g, a, [12, 1, 17, 9, 19, 14, 16, 20, 8, 20, 5, 14, 8, 10, 9, 12])
	MArtPixel.P(g, b, [12, 11, 15, 16, 13, 20, 10, 20, 9, 16])
	MArtPixel.R(g, 3, 21, 18, 2, a)

static func vela(g = null, a = null, b = null):
	MArtPixel.P(g, a, [12, 1, 15, 6, 12, 9, 9, 6])
	MArtPixel.R(g, 8, 10, 8, 12, a)
	MArtPixel.R(g, 13, 10, 3, 12, b)
	MArtPixel.R(g, 5, 22, 14, 1, a)

static func letrero(g = null, a = null, b = null):
	MArtPixel.R(g, 11, 10, 3, 13, b)
	MArtPixel.P(g, a, [2, 3, 17, 3, 22, 8, 17, 13, 2, 13])
	MArtPixel.R(g, 5, 6, 10, 1, b)
	MArtPixel.R(g, 5, 9, 8, 1, b)

static func ojo(g = null, a = null, b = null):
	MArtPixel.P(g, a, [1, 12, 7, 6, 17, 6, 23, 12, 17, 18, 7, 18])
	MArtPixel.D(g, 12, 12, 4.6, b)
	MArtPixel.D(g, 12, 12, 1.8, a)

static func lupa(g = null, a = null, b = null):
	MArtPixel.O(g, 10, 10, 6.5, a, 0, MArtPixel.TAU_, 3)
	MArtPixel.O(g, 10, 10, 3, b, 3.4, 5, 1)
	MArtPixel.L(g, 15, 15, 21, 21, 4, a)
	MArtPixel.L(g, 17, 18, 21, 22, 1, b)

static func mano(g = null, a = null, b = null):
	MArtPixel.P(g, a, [5, 12, 8, 11, 8, 4, 10, 3, 11, 9, 12, 2, 14, 2, 14, 9, 16, 4, 18, 5, 17, 12, 20, 11, 20, 14, 16, 22, 8, 22])
	MArtPixel.L(g, 9, 15, 16, 15, 1, b)

static func moneda(g = null, a = null, b = null):
	MArtPixel.D(g, 12, 12, 9.5, a)
	MArtPixel.O(g, 12, 12, 7, b, 0, MArtPixel.TAU_, 1)
	MArtPixel.R(g, 11, 6, 2, 12, b)
	MArtPixel.R(g, 9, 8, 6, 2, b)
	MArtPixel.R(g, 9, 14, 6, 2, b)

static func alma(g = null, a = null, b = null):
	MArtPixel.P(g, a, [12, 1, 17, 8, 16, 15, 12, 23, 8, 17, 7, 9])
	MArtPixel.D(g, 12, 11, 2.6, b)
	MArtPixel.L(g, 5, 15, 7, 20, 1, a)
	MArtPixel.L(g, 19, 14, 17, 20, 1, a)

static func pieza(g = null, a = null, b = null):
	for i in 8:
		var q = i * MArtPixel.TAU_ / 8.0
		MArtPixel.R(g, 12 + cos(q) * 8 - 2, 12 + sin(q) * 8 - 2, 4, 4, a)
	MArtPixel.D(g, 12, 12, 7.5, a)
	MArtPixel.D(g, 12, 12, 3, b)

static func herradura(g = null, a = null, b = null):
	MArtPixel.O(g, 12, 11, 8, a, PI * 0.8, PI * 2.2, 5)
	for q in [3.3, 4.1, 5.3, 6.1]:
		MArtPixel.R(g, 12 + cos(q) * 7, 11 + sin(q) * 7, 1, 1, b)
	MArtPixel.R(g, 3, 17, 5, 3, a)
	MArtPixel.R(g, 16, 17, 5, 3, a)

static func petaca(g = null, a = null, b = null):
	MArtPixel.R(g, 10, 1, 5, 4, b)
	MArtPixel.P(g, a, [8, 5, 16, 5, 20, 9, 20, 22, 5, 22, 5, 9])
	MArtPixel.R(g, 8, 11, 9, 7, b)
	MArtPixel.R(g, 9, 12, 7, 1, a)

static func bala(g = null, a = null, b = null):
	MArtPixel.P(g, a, [8, 9, 12, 1, 16, 9])
	MArtPixel.R(g, 8, 10, 8, 11, a)
	MArtPixel.R(g, 13, 10, 3, 11, b)
	MArtPixel.R(g, 7, 21, 10, 2, a)

static func tambor(g = null, a = null, b = null):
	MArtPixel.D(g, 12, 12, 10.5, a)
	for i in 6:
		var q = i * MArtPixel.TAU_ / 6.0 - 1.57
		MArtPixel.D(g, 12 + cos(q) * 6, 12 + sin(q) * 6, 2.2, b)
	MArtPixel.D(g, 12, 12, 1.5, b)

static func abrir(g = null, a = null, b = null):
	MArtPixel.L(g, 2, 5, 14, 5, 3, a)
	MArtPixel.L(g, 4, 9, 9, 14, 2, b)
	MArtPixel.D(g, 14, 15, 7, a)
	for i in 5:
		var q = i * MArtPixel.TAU_ / 5.0
		MArtPixel.D(g, 14 + cos(q) * 4, 15 + sin(q) * 4, 1.4, b)

static func cerrar(g = null, a = null, b = null):
	MArtPixel.L(g, 2, 7, 22, 7, 3, a)
	MArtPixel.D(g, 11, 12, 6.5, a)
	for i in 5:
		var q = i * MArtPixel.TAU_ / 5.0
		MArtPixel.D(g, 11 + cos(q) * 3.6, 12 + sin(q) * 3.6, 1.3, b)
	MArtPixel.P(g, a, [19, 12, 23, 16, 15, 16])
	MArtPixel.R(g, 18, 16, 3, 6, a)

static func expulsar(g = null, a = null, b = null):
	for _d in [[3, 14], [9, 9], [15, 14]]:
		var x = _d[0]
		var y = _d[1]
		MArtPixel.R(g, x, y, 5, 8, a)
		MArtPixel.R(g, x, y + 6, 5, 1, b)
	MArtPixel.P(g, b, [12, 1, 16, 6, 8, 6])

static func cargar(g = null, a = null, b = null):
	MArtPixel.P(g, a, [9, 13, 12, 8, 15, 13])
	MArtPixel.R(g, 9, 14, 6, 8, a)
	MArtPixel.R(g, 9, 20, 6, 1, b)
	MArtPixel.P(g, b, [8, 1, 16, 1, 12, 7])

static func mecanismo(g = null, a = null, b = null):
	MArtPixel.L(g, 3, 6, 21, 6, 4, a)
	MArtPixel.O(g, 11, 13, 5.5, a, 0.1, PI, 2)
	MArtPixel.L(g, 5, 7, 5, 13, 2, a)
	MArtPixel.L(g, 17, 7, 17, 13, 2, a)
	MArtPixel.L(g, 17, 14, 21, 20, 2, b)

static func mapa(g = null, a = null, b = null):
	MArtPixel.P(g, a, [1, 5, 8, 2, 16, 5, 23, 2, 23, 19, 16, 22, 8, 19, 1, 22])
	MArtPixel.R(g, 8, 3, 1, 16, b)
	MArtPixel.R(g, 16, 5, 1, 17, b)
	for _d in [[4, 13], [6, 11], [10, 12], [13, 9]]:
		var x = _d[0]
		var y = _d[1]
		MArtPixel.R(g, x, y, 2, 1, b)
	MArtPixel.L(g, 18, 8, 20, 10, 1, b)
	MArtPixel.L(g, 20, 8, 18, 10, 1, b)

static func diario(g = null, a = null, b = null):
	MArtPixel.R(g, 4, 2, 17, 20, a)
	MArtPixel.R(g, 4, 2, 4, 20, b)
	MArtPixel.R(g, 10, 6, 8, 5, b)
	MArtPixel.R(g, 11, 7, 6, 3, a)
	MArtPixel.R(g, 15, 21, 3, 3, b)

static func encargo(g = null, a = null, b = null):
	MArtPixel.P(g, a, [4, 2, 20, 3, 19, 21, 5, 22])
	MArtPixel.star(g, b, 12, 11, 3, 6, 5, 0, -1.57)
	MArtPixel.R(g, 8, 18, 8, 1, b)
	MArtPixel.D(g, 12, 3, 1.5, b)

static func carpeta(g = null, a = null, b = null):
	MArtPixel.P(g, b, [2, 4, 9, 4, 11, 7, 22, 7, 22, 20, 2, 20])
	MArtPixel.P(g, a, [2, 9, 22, 9, 21, 21, 3, 21])
	MArtPixel.R(g, 13, 12, 6, 3, b)

static func alforja(g = null, a = null, b = null):
	MArtPixel.O(g, 12, 7, 5, b, PI, MArtPixel.TAU_, 2)
	MArtPixel.P(g, a, [3, 8, 21, 8, 22, 21, 2, 21])
	MArtPixel.P(g, b, [3, 8, 21, 8, 19, 14, 5, 14])
	MArtPixel.R(g, 11, 12, 3, 5, a)

static func engranaje(g = null, a = null, b = null):
	return ICONS.pieza(g, a, b)

static func sonido(g = null, a = null, b = null):
	MArtPixel.P(g, a, [2, 9, 7, 9, 13, 4, 13, 20, 7, 15, 2, 15])
	MArtPixel.O(g, 13, 12, 5, a, -0.9, 0.9, 2)
	MArtPixel.O(g, 13, 12, 9, b, -0.9, 0.9, 2)

static func tecla(g = null, a = null, b = null):
	MArtPixel.R(g, 3, 5, 18, 15, b)
	MArtPixel.R(g, 4, 4, 16, 13, a)
	MArtPixel.R(g, 8, 7, 8, 2, b)
	MArtPixel.R(g, 8, 7, 2, 7, b)

static func pantalla(g = null, a = null, b = null):
	MArtPixel.R(g, 2, 3, 20, 14, a)
	MArtPixel.R(g, 4, 5, 16, 10, b)
	MArtPixel.R(g, 10, 17, 4, 3, a)
	MArtPixel.R(g, 7, 20, 10, 2, a)
	MArtPixel.L(g, 6, 12, 12, 7, 1, a)

static func persona(g = null, a = null, b = null):
	MArtPixel.P(g, a, [2, 9, 8, 7, 9, 2, 15, 2, 16, 7, 22, 9, 16, 10, 8, 10])
	MArtPixel.R(g, 9, 11, 6, 5, b)
	MArtPixel.P(g, a, [4, 23, 7, 17, 17, 17, 20, 23])

static func sello(g = null, a = null, b = null):
	for i in 10:
		var q = i * MArtPixel.TAU_ / 10.0
		MArtPixel.D(g, 12 + cos(q) * 8, 12 + sin(q) * 8, 2.6, a)
	MArtPixel.D(g, 12, 12, 8, a)
	MArtPixel.O(g, 12, 12, 6, b, 0, MArtPixel.TAU_, 1)
	MArtPixel.R(g, 9, 8, 2, 8, b)
	MArtPixel.R(g, 13, 8, 2, 8, b)
	MArtPixel.R(g, 9, 11, 6, 2, b)

static func lugar(g = null, a = null, b = null):
	MArtPixel.P(g, a, [12, 23, 5, 11, 6, 5, 12, 1, 18, 5, 19, 11])
	MArtPixel.D(g, 12, 9, 3, b)

static func suceso(g = null, a = null, b = null):
	MArtPixel.D(g, 12, 13, 9.5, a)
	MArtPixel.D(g, 12, 13, 7, b)
	MArtPixel.R(g, 11, 1, 3, 4, a)
	MArtPixel.L(g, 12, 13, 12, 8, 2, a)
	MArtPixel.R(g, 11, 12, 2, 2, a)

static func objeto(g = null, a = null, b = null):
	MArtPixel.P(g, a, [12, 2, 22, 7, 22, 17, 12, 23, 2, 17, 2, 7])
	MArtPixel.L(g, 2, 7, 12, 12, 1, b)
	MArtPixel.L(g, 22, 7, 12, 12, 1, b)
	MArtPixel.L(g, 12, 12, 12, 22, 1, b)

static func estrella(g = null, a = null, b = null):
	MArtPixel.star(g, a, 12, 12, 5, 11, 5, 0, -1.57)
	MArtPixel.D(g, 12, 12, 2.5, b)

static func viaje(g = null, a = null, b = null):
	for i in 5:
		MArtPixel.R(g, 4 - i * 0.4 + i, 3 + i * 4, 16 - i * 0.6, 2, b)
	MArtPixel.L(g, 8, 1, 5, 23, 2, a)
	MArtPixel.L(g, 16, 1, 19, 23, 2, a)

static func calavera(g = null, a = null, b = null):
	MArtPixel.P(g, a, [3, 9, 7, 3, 17, 3, 21, 9, 21, 14, 17, 17, 17, 22, 7, 22, 7, 17, 3, 14])
	MArtPixel.D(g, 8, 11, 2.4, b)
	MArtPixel.D(g, 16, 11, 2.4, b)
	MArtPixel.R(g, 11, 15, 2, 2, b)
	MArtPixel.R(g, 10, 19, 1, 3, b)
	MArtPixel.R(g, 13, 19, 1, 3, b)

static func campana(g = null, a = null, b = null):
	MArtPixel.P(g, a, [10, 2, 14, 2, 18, 8, 19, 16, 22, 19, 2, 19, 5, 16, 6, 8])
	MArtPixel.R(g, 4, 17, 16, 1, b)
	MArtPixel.D(g, 12, 21, 2.2, a)

static func soga(g = null, a = null, b = null):
	MArtPixel.R(g, 11, 0, 3, 10, a)
	for y in [2, 5, 8]:
		MArtPixel.R(g, 11, y, 3, 1, b)
	MArtPixel.R(g, 9, 9, 6, 4, a)
	MArtPixel.R(g, 9, 11, 6, 1, b)
	MArtPixel.O(g, 12, 17, 5, a, 0, MArtPixel.TAU_, 2)

static func gas(g = null, a = null, b = null):
	MArtPixel.D(g, 8, 14, 5, a)
	MArtPixel.D(g, 15, 12, 6, a)
	MArtPixel.D(g, 12, 18, 4, a)
	MArtPixel.D(g, 14, 11, 2, b)
	MArtPixel.D(g, 8, 15, 1.5, b)

static func bendicion(g = null, a = null, b = null):
	MArtPixel.R(g, 10, 2, 4, 20, a)
	MArtPixel.R(g, 5, 7, 14, 4, a)
	MArtPixel.R(g, 11, 3, 1, 18, b)

static func bota(g = null, a = null, b = null):
	MArtPixel.star(g, a, 12, 12, 5, 10, 8, 0)
	MArtPixel.D(g, 12, 12, 2.5, b)

static func atras(g = null, a = null, _x = null):
	MArtPixel.P(g, a, [3, 12, 12, 4, 12, 9, 21, 9, 21, 15, 12, 15, 12, 20])

static func pluma(g = null, a = null, b = null):
	MArtPixel.P(g, a, [21, 2, 20, 9, 9, 17, 7, 15, 13, 5])
	MArtPixel.L(g, 18, 5, 4, 21, 1, b)
	MArtPixel.R(g, 3, 21, 3, 2, a)

static func cartucho(g = null, a = null, b = null):
	MArtPixel.R(g, 7, 2, 10, 14, a)
	MArtPixel.R(g, 7, 16, 10, 6, b)
	MArtPixel.R(g, 9, 2, 2, 14, b)

static func cerrojo(g = null, a = null, b = null):
	MArtPixel.R(g, 2, 9, 16, 6, a)
	MArtPixel.R(g, 2, 13, 16, 1, b)
	MArtPixel.L(g, 14, 12, 19, 19, 2, a)
	MArtPixel.D(g, 20, 20, 2.6, a)

static func aviso(g = null, a = null, b = null):
	MArtPixel.P(g, a, [12, 1, 23, 21, 1, 21])
	MArtPixel.R(g, 11, 8, 3, 7, b)
	MArtPixel.R(g, 11, 17, 3, 2, b)

static func mando(g = null, a = null, b = null):
	MArtPixel.P(g, a, [5, 7, 19, 7, 23, 18, 20, 20, 16, 15, 8, 15, 4, 20, 1, 18])
	MArtPixel.R(g, 6, 9, 1, 4, b)
	MArtPixel.R(g, 5, 10, 3, 1, b)
	MArtPixel.D(g, 17, 11, 1.5, b)

# --- de js/ui/tactil.js ---
# PANTALLA TÁCTIL. Una palanca que nace bajo el pulgar izquierdo y botones de hierro bajo el derecho.
# No añade reglas: pulsa las mismas acciones que el teclado (js/input.js) y apunta por quien juega cuando no arrastra el dedo.
# Un dedo puede resbalar de un botón a otro sin levantarse: de saltar a dash y de dash a saltar.

static func mira(g = null, a = null, b = null):
	MArtPixel.O(g, 12, 12, 8, a, 0, MArtPixel.TAU_, 2)
	for _d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
		var x = _d[0]
		var y = _d[1]
		MArtPixel.L(g, 12 + x * 5, 12 + y * 5, 12 + x * 11, 12 + y * 11, 2, a)
	MArtPixel.D(g, 12, 12, 1.6, b)

static func salto(g = null, a = null, b = null):
	MArtPixel.P(g, a, [12, 1, 21, 11, 15, 11, 15, 16, 9, 16, 9, 11, 3, 11])
	MArtPixel.R(g, 5, 19, 14, 3, b)

static func quiebro(g = null, a = null, b = null):
	for x in [2, 9]:
		MArtPixel.P(g, a, [x, 4, x + 5, 4, x + 12, 12, x + 5, 20, x, 20, x + 6, 12])
	MArtPixel.R(g, 0, 11, 5, 2, b)

static func culata(g = null, a = null, b = null):
	MArtPixel.P(g, b, [2, 14, 9, 9, 13, 13, 7, 21, 3, 21])
	MArtPixel.P(g, a, [9, 9, 20, 3, 22, 6, 13, 13])
	MArtPixel.star(g, a, 19, 16, 1.5, 5, 5, 0.4)

static func pausa(g = null, a = null, b = null):
	for x in [6, 14]:
		MArtPixel.R(g, x, 4, 5, 16, a)
		MArtPixel.R(g, x, 18, 5, 2, b)

