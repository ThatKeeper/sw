static func aplica(g = null, w = null, h = null):
	# drawImage de artC sobre sí mismo: LienzoPantalla lo resuelve copiando lo ya pintado
	if z <= 1:
		return
	var o = Encuadre.ancla(w, h)
	g.setTransform(1, 0, 0, 1, 0, 0)
	g.drawImage(Vista.artC, floori(o[0] + 0.5), floori(o[1] + 0.5), floori(w / z + 0.5), floori(h / z + 0.5), 0, 0, w, h)
