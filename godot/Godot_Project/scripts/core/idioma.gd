class_name Idioma
extends RefCounted
## Español o inglés. El texto en español es la clave: lo que no tenga traducción se queda como está.

static var _nada := {}
static func es() -> bool: return TranslationServer.get_locale().begins_with("es")
static func t(x: String) -> String:
	if es() or x == "": return x
	return TranslationServer.translate(x)
static func cambia() -> void: pass
