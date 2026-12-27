extends SceneTree
## Guardado de punta a punta: partidas, copias, archivos rotos, versiones viejas y opciones
var mal := 0
const K := "seis-tumbas-partida-1"
const D := "user://prueba_guarda/"
func ok(b: bool, t: String) -> void:
	print("  bien  " if b else "  MAL   ", t)
	if not b: mal += 1
func limpia() -> void:
	DirAccess.make_dir_recursive_absolute(D + "datos")
	for f in DirAccess.get_files_at(D + "datos"): DirAccess.remove_absolute(D + "datos/" + f)
	Almacen._mem.clear()
	Almacen.recuperado.clear()
func envejece(r: String) -> void: ## como si hubieran pasado diez minutos
	var t := FileAccess.get_file_as_string(r)
	var c = JSON.parse_string(t.get_slice("\n", 0))
	c.fecha = Time.get_datetime_string_from_unix_time(int(Time.get_unix_time_from_system()) - 600)
	var f := FileAccess.open(r, FileAccess.WRITE)
	f.store_string(JSON.stringify(c) + "\n" + t.substr(t.find("\n") + 1))
func _initialize() -> void:
	Almacen.dir = D
	limpia()
	change_scene_to_file("res://scenes/principal.tscn")
	_va.call_deferred()
func _va() -> void:
	while Principal.yo == null or not Principal.yo._en_marcha: await process_frame
	Sonido.quiet = true
	Cine.off = true
	Idioma.pon("es")
	var S = Campana.blank()
	S.flags.m_prologo = true
	S.at = { obj = "r_seis" }
	Campana.start(1, S)
	if Juego.mode == "talk": Dialogo.close(true)
	Campana.trans = null
	Juego.setMode("play")
	var k = Campana.key(1)
	var r := Almacen._ruta(k)
	Secret.warp("fundicion")
	Campana.S.silver = 321
	Campana.S.flags.w_recortada = true
	Campana.S.docs.append(MDataTextos.DOCS.keys()[0])
	Campana.save()
	ok(FileAccess.file_exists(r), "la partida se escribe en " + r)
	Almacen._mem.clear()
	var L = Campana.read(1)
	ok(L != null and L.silver == 321 and L.flags.w_recortada and L.seen.has("fundicion") and L.docs.size() == 1, "se vuelve a leer con plata, armas, salas y papeles")
	# copias sucesivas
	for i in 7:
		if FileAccess.file_exists(r + ".1"): envejece(r + ".1")
		Campana.S.silver = 1000 + i
		Campana.save()
	var n := 0
	for i in 9: if FileAccess.file_exists(r + ".%d" % (i + 1)): n += 1
	ok(n == Almacen.COPIAS, "quedan %d copias" % n)
	Almacen._mem.clear()
	ok(Campana.read(1).silver == 1006, "manda la última")
	# rota
	for roto in ["", "basura", FileAccess.get_file_as_string(r).left(200), FileAccess.get_file_as_string(r).replace("1006", "9999")]:
		var bien := FileAccess.get_file_as_string(r)
		var f := FileAccess.open(r, FileAccess.WRITE)
		f.store_string(roto)
		f.close()
		Almacen._mem.clear()
		Almacen.recuperado.clear()
		var q = Campana.read(1)
		ok(q != null and q.silver == 1005 and Almacen.recuperado.size() == 1, "archivo dañado (%d letras): se recupera la copia anterior" % roto.length())
		f = FileAccess.open(r, FileAccess.WRITE)
		f.store_string(bien)
		f.close()
	Almacen._mem.clear()
	# restaurar a mano
	var C := Almacen.copias(k)
	ok(C.size() >= 4 and JSON.parse_string(C[2].datos).silver == 1003, "la lista de copias va de nueva a vieja")
	ok(Almacen.restaura(k, C[2].i) and Campana.read(1).silver == 1003, "se vuelve a una copia")
	ok(Almacen.copias(k).any(func(c): return JSON.parse_string(c.datos).silver == 1006), "y lo que había sigue entre las copias")
	# con los botones de la portada y de la pausa
	Juego.setMode("title")
	Portada.slots()
	var fila = Dom.querySelectorAll("#title button").filter(func(b): return b.textContent.strip_edges() == "Copias")
	ok(fila.size() == 1, "la ranura enseña «Copias»")
	if fila.size():
		fila[0].click()
		var lista = Dom.querySelector(".copias")
		ok(not lista.hidden, "«Copias» despliega la lista")
		var antes = Campana.read(1).silver
		lista.querySelectorAll("button")[0].click()
		ok(Campana.read(1).silver != antes, "tocar una copia la recupera (%s → %s)" % [antes, Campana.read(1).silver])
	Campana.start(1, Campana.read(1))
	if Juego.mode == "talk": Dialogo.close(true)
	Campana.trans = null
	Campana.S.silver = 1003
	Juego.setMode("pause")
	ok(not Dom.id("guarda").hidden, "la pausa enseña «Guardar partida»")
	Dom.id("guarda").click()
	Almacen._mem.clear()
	ok(Campana.read(1).silver == 1003, "«Guardar partida» escribe en disco")
	# versión anterior del formato
	var v1 := JSON.stringify(Campana.read(1)).replace("1003", "777")
	var viejo := Marshalls.utf8_to_base64(v1)
	var f := FileAccess.open(r, FileAccess.WRITE)
	f.store_string(JSON.stringify({ formato = 1, suma = viejo.md5_text() }) + "\n" + viejo)
	f.close()
	Almacen._mem.clear()
	ok(Campana.read(1).silver == 777, "se lee el formato 1 y se pone al día")
	# de una versión futura: ni se rompe ni se pisa la partida buena de las copias
	f = FileAccess.open(r, FileAccess.WRITE)
	f.store_string(JSON.stringify({ formato = 99, suma = v1.md5_text() }) + "\n" + v1)
	f.close()
	Almacen._mem.clear()
	ok(Campana.read(1) != null, "un archivo de una versión posterior no deja sin partida")
	# partida vieja de contenido: le faltan campos
	var pobre := { v = 1, room = "seis", flags = { m_prologo = true }, seen = { seis = true }, time = 10 }
	Almacen._mem.clear()
	Almacen.guarda(k, JSON.stringify(pobre))
	var P = Campana.read(1)
	print("   campos ", P.keys().size() if P else 0)
	if P:
		Campana.start(1, P)
		Campana.trans = null
		for i in 30: await process_frame
		ok(Juego.camp and Campana.room != null, "una partida con campos de menos se completa y se juega")
	else: ok(false, "una partida con campos de menos se completa")
	Campana.wipe(1)
	Almacen._mem.clear()
	ok(Campana.read(1) == null and not FileAccess.file_exists(r), "borrar una ranura la vacía")
	# opciones y teclas
	Dom.id("mus").value = 12
	Dom.id("contrast").checked = true
	Teclas.pon("KeyF", "KeyX")
	Opciones.apply()
	Opciones.save()
	Almacen._mem.clear()
	Teclas.reset()
	Opciones.load()
	ok(int(Opciones.now.m) == 12 and Opciones.now.co and Teclas.phys("KeyF") == "KeyX", "opciones y teclas cambiadas se conservan")
	print("guarda: ", "BIEN" if mal == 0 else "MAL %d" % mal)
	Principal.yo.sale(mal)
