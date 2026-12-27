extends SceneTree
## Las mismas pruebas de la recarga que tests/revolver.test.js: godot --headless -s tests/revolver.gd
var ev := []
var mal := 0
func _initialize():
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func ok(b: bool, q: String) -> void:
	print("  bien  " if b else "  MAL   ", q)
	if not b: mal += 1
func mk():
	ev = []
	var L := ev
	return Revolver.new(func(e, _d = null): L.append(str(e)))
func espera(g, s: float) -> void: for i in roundi(s * 120): g.update(1 / 120.0)
func fuego(g, n: int) -> void:
	for i in n:
		g.trigger()
		espera(g, 0.25)
func abre(g) -> void:
	g.latchPress()
	g.latchRelease()
	espera(g, 0.2)
func _va():
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Principal.yo.set_process(false)
	var V := MRevolver
	var g = mk()
	fuego(g, 7)
	ok(g.count(V.SPENT) == 6 and ev[-1] == "dry", "dispara seis y luego hace clic")
	g = mk()
	g.latchPress()
	espera(g, 0.5)
	var a: bool = g.state == "latched"
	g.latchRelease()
	espera(g, 0.2)
	ok(a and g.state == "open", "el seguro y la apertura son pasos distintos")
	g = mk()
	fuego(g, 4)
	abre(g)
	g.insert()
	a = ev[-1] == "blocked"
	g.eject()
	ok(a and g.count(V.LIVE) == 2 and g.count(V.EMPTY) == 4, "no se carga sobre casquillos; expulsar conserva las balas vivas")
	g = mk()
	fuego(g, 6)
	abre(g)
	g.eject()
	espera(g, 0.2)
	g.insert()
	espera(g, 0.5)
	g.insert()
	g.trigger()
	espera(g, 0.2)
	a = g.state == "closed" and g.loaded == 2
	fuego(g, 1)
	a = a and g.loaded == 1 and ev[-1] == "shot"
	abre(g)
	a = a and g.count(V.SPENT) == 1 and g.count(V.EMPTY) == 4
	g.insert()
	ok(a and g.loaded == 2, "recarga parcial, interrupción y continuación")
	g = mk()
	fuego(g, 6)
	abre(g)
	g.eject()
	espera(g, 0.2)
	g.insert()
	espera(g, 0.2)
	g.insert()
	a = g.count(V.FINE) == 1
	espera(g, 0.08)
	g.insert()
	a = a and ev[-1] == "fumble" and g.loaded == 2
	espera(g, 0.3)
	g.insert()
	ok(a and g.loaded == 3, "cargar a ritmo da balas finas; machacar las tira")
	g = mk()
	fuego(g, 6)
	g.latchPress()
	g.latchRelease()
	g.eject()
	espera(g, 0.2)
	a = g.count(V.EMPTY) == 6
	g = mk()
	fuego(g, 2)
	g.latchPress()
	g.eject()
	espera(g, 1)
	g.latchRelease()
	espera(g, 0.2)
	ok(a and g.count(V.SPENT) == 2, "las pulsaciones adelantadas se guardan y caducan")
	g = mk()
	abre(g)
	a = JS.t(g.slam()) and g.state == "closed"
	fuego(g, 1)
	ok(a and g.loaded == 5, "culatazo con el tambor abierto lo cierra al instante")
	g = mk()
	g.latchPress()
	g.trigger()
	ok(g.loaded == 5, "disparar con el seguro libre lo vuelve a cerrar y dispara")
	print("revolver: ", "BIEN" if mal == 0 else "%d MAL" % mal)
	Principal.yo.sale(mal)
