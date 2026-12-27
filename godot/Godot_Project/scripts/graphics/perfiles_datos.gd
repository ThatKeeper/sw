class_name MGfxPerfiles
extends RefCounted
## CONFIGURACIÓN GRÁFICA. Un único sitio con lo que cada sistema puede gastar. Las opciones (js/ui/ajustes.js) escriben en Gfx.v,
## y los demás módulos de js/gfx/ solo leen de aquí. Con todo apagado (perfil Bajo) no se crea ni una textura: dibuja el Canvas 2D de siempre.
# Procede de js/gfx/perfiles.js



static func _arranca():
	Perfiles._arranca()


