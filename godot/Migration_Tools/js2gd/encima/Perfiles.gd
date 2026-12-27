static func detect():
	# sin tarjeta gráfica de verdad, Bajo; en el móvil, Medio; en lo demás, Alto. El ajuste automático hace el resto
	Perfiles.gpu = RenderingServer.get_video_adapter_name()
	Perfiles.level = 0
	if not Composicion.context():
		return 0
	Perfiles.soft = RegEx.create_from_string("(?i)swiftshader|llvmpipe|softpipe|software|basic render").search(gpu) != null
	Perfiles.level = 0 if soft else 1 if Navegador.tactil or OS.get_processor_count() < 4 else 2
	return level
