extends SceneTree
## Arranque con marcas: qué paso se está dando
func _initialize():
	var n := Node2D.new()
	root.add_child(n)
	Dom.ventana_mide(1280, 720, 1)
	print("@monta"); Dom.monta(n.get_canvas_item())
	print("@vista"); Vista._arranca()
	for i in ArranqueDatos.PASOS:
		print("@", i); ArranqueDatos.paso(i)
	print("@recursos"); Recursos.load()
	print("@mat"); Materiales.boot()
	print("@mundo"); Mundo.build()
	print("@jug"); Juego.player = Jugador.new(33 * MWorld.T - 24, 22 * MWorld.T)
	print("@tac"); Tactil.boot()
	var c = Opciones.control(Opciones.row("xo")); print(c.outerHTML if "outerHTML" in c else c, c.children.size(), c.querySelector("input"), Opciones.id(Opciones.row("xo")))
	var ff = JS.v(MUiKit.el, ["fieldset", "", c]); print(ff.children.size(), ff.querySelector("#opt-xo"))
	print("@op"); Opciones.load()
	print("@pin"); Pintor.boot()
	print("@cov"); Covers.pon()
	print("@fin")
	quit()
