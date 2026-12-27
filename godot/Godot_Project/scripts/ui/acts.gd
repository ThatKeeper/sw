class_name Acts
extends RefCounted
# «Acts» en js/portada.js

# [zona, nombre, texto, salas donde empezar, bandera que lo abre (y último paso de la historia que se da por cumplido), ordinal, icono]
static var KEY = "seis-tumbas-actos"
static var LIST
# Lo que da el camino de cada acto, además de la historia cumplida
static var GAINS
static var top


static func _arranca():
	LIST = [
		["noche", "La última noche", "La noche del 24 de junio. Los seis, el escondite y una carreta sin farol.", ["escondite"], "", "Prólogo", "vela"],
		["polvo", "Polvo de Sangre", "Sales de la sexta tumba y preguntas en el pueblo por qué te escupen.", ["seis"], "m_prologo", "Primero", "soga"],
		["entranas", "Las Entrañas", "Cuervo te enseñó tu firma. Dicen que el papel se escribió abajo.", ["candil"], "f_boca", "Segundo", "alma"],
		[
			"consagrada", "Tierra Consagrada", "El turno ha fichado la salida. En Santa Vela apuntaban las fechas.", ["montacargas", "catacumbas", "ermita"],
			"jefe_horror", "Tercero", "campana",
		],
		["linea", "La Línea Muerta", "Las dos fechas no cuadran. Alguien sabe hacer tu erre.", ["apeadero", "cochera"], "f_registro", "Cuarto", "engranaje"],
		[
			"linde", "Sol y Desagüe", "Doce pesos por una firma y un reloj de niña. Queda salir al sol y volver.", ["vestibulo", "terminal"], "f_libros",
			"Quinto", "estrella",
		],
	]
	GAINS = [
		[], ["m_prologo"], ["w_recortada", "k_mina", "h_salto", "sabe_cipriano", "visto_cuervo", "pieza:jefe_cuervo", "viaje", "desc:ultima:r_ultima"],
		[
			"sabe_brigida", "k_ficha", "h_lazo", "h_mascara", "h_abismo", "visto_horror", "pieza:jefe_horror", "jefe_ruelas", "jefe_luna", "jefe_prieto",
			"pieza:jefe_ruelas", "pieza:jefe_luna", "pieza:jefe_prieto", "a_revolver", "w_carabina",
		],
		["jefe_custodio", "w_fusil", "a_recortada", "k_sello", "f_registro"], ["jefe_grillo", "pieza:jefe_grillo", "a_carabina", "f_direccion", "f_libros"],
	]


static func max_():
	var n = 1
	var _t = Almacen.lee(KEY)
	n = MWorld.clamp(JS.entero(_t if _t else 1), 1, LIST.size())
	for s in [1, 2, 3]:
		var S = Campana.read(s)
		if S != null:
			n = max(n, Acts.reached(S.get("flags")))
	return n

static func reached(F = null):
	return 6 if F.get("f_libros") != null else 5 if F.get("f_registro") != null else 4 if F.get("jefe_horror") else 3 if F.get("jefe_cuervo") and F.get("f_boca") != null else 2 if F.get("m_prologo") else 1

static func note(F = null):
	var n = Acts.reached(F)
	if n > (top if top else 1):
		Acts.top = n
		var _t = Almacen.lee(KEY)
		if JS.entero(_t if _t else 1) < n:
			Almacen.guarda(KEY, n)

# Estado al empezar el acto n: la historia cumplida hasta ahí, con los objetos que da el camino
static func build(n = null):
	var S = Campana.blank()
	var F = S.get("flags")
	var A = JS.at(LIST, n - 1)
	var ids = JS.conjunto(JS.aplana(MRooms.ROOMS.values(), func(r = null): return Salas.parse(r.get("obj")).map(func(o = null): return JS.at(o, 1))))
	var _f_put = func(q = null):
		for f in JS.corta(JS.at(JS.corta(q, "|"), 0), "&"):
			if JS.g(f, 0) == "#":
				var _d = JS.corta(JS.trozo(f, 1), ">=")
				var k = JS.at(_d, 0)
				var v = JS.at(_d, 1)
				var i = 0
				for d in ids:
					if d and d.begins_with(k) and i < JS.num(v):
						F[d] = true
						i += 1
			elif JS.g(f, 0) == "%":
				if not S.get("docs").has(JS.trozo(f, 1)):
					S.get("docs").append(JS.trozo(f, 1))
			elif JS.g(f, 0) != "!":
				F[f] = true
	var put = _f_put
	F.m_prologo = true
	if n > 2:
		var steps = JS.busca(MDataMisiones.MISSIONS, func(m = null): return m.get("main")).get("steps")
		var end = JS.busca_i(steps, func(s = null): return JS.corta(JS.at(JS.corta(s[2], "|"), 0), "&").has(JS.at(A, 4)))
		for i2 in range(end + 1):
			put.call(JS.at(steps, i2)[2])
			if JS.at(steps, i2)[1]:
				S.get("seen")[JS.at(steps, i2)[1]] = 1
	for i3 in n:
		for f2 in JS.at(GAINS, i3):
			F[f2] = true
	if n > 2:
		for r in ["cripta", "cruce", "camino"]:
			S.get("seen")[r] = 1
		S.get("heard").barragan = 0
		S.get("heard").sepulturero = 0
	if n > 3:
		S.get("heard").brigida = 0
	if n > 4:
		S.upTrago = 0
	for id in JS.at(A, 3):
		var o = JS.busca(Salas.parse(MRooms.ROOMS.get(id).get("obj")), func(o2 = null): return JS.at(o2, 0) == "rest")
		if not o != null:
			continue
		S.room = id
		S.rest = { room = id, id = JS.at(o, 1) }
		S.at = { obj = JS.at(o, 1) }
		var _k = (("desc:" + id) + ":") + JS.at(o, 1)
		F[_k] = true
		S.get("seen")[id] = 1
		break
	S.atajo = true
	S.silver = JS.at([0, 0, 320, 650, 1000, 1300], n - 1)
	S.souls = JS.at([0, 0, 60, 160, 260, 340], n - 1)
	S["log"] = null
	return S

static func start(n = null):
	var slot = JS.busca([1, 2, 3], func(k = null): return not Campana.read(k) != null)
	if not slot:
		var _o = Dom.id("actNote")
		_o.textContent = "No queda ninguna ranura libre. Borra una partida para empezar por aquí."
		return Sonido.play("uiNo")
	Sonido.init()
	Sonido.play("learn")
	if n == 2:
		Campana.start(slot, null)
		Prologo.wake()
	else:
		Campana.start(slot, null if n == 1 else Acts.build(n))

static func render():
	var max_2 = Acts.max_()
	var _o = Dom.id("actNote")
	_o.textContent = "Empieza en una ranura libre. Tus otras partidas no cambian."
	var _f = func(_p = null, i = null):
		var z = JS.at(_p, 0)
		var name = JS.at(_p, 1)
		var txt = JS.at(_p, 2)
		var rooms = JS.at(_p, 3)
		var open = i < max_2
		var b = Kit.btn("act", name if open else "Por contar", func(_x = null): return Acts.start(i + 1), { sub = txt if open else "Se abre al llegar en cualquier partida", off = "" if open else "Todavía no has llegado hasta aquí", snd = "" })
		b.prepend(Kit.frame(Materiales.view(MRooms.ROOMS.get(JS.g(rooms, 0)), 96, 60) if open else Materiales.plate("candado", 96, 60), "land"))
		return b
	JS.v(Dom.id("acts").replaceChildren, JS.mapea(LIST, _f).duplicate())

