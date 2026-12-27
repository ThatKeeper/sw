class_name Estilo
extends RefCounted
## Estilo puesto a mano en una pieza: manda sobre la hoja.

const RAPIDAS := ["transform", "opacity"]
var p := {}
var _e: WeakRef
var v := 0

func _init(e: El) -> void: _e = weakref(e)
func _get(n: StringName): return p.get(_nombre(n), "")
func _set(n: StringName, x) -> bool:
	if n == &"p" or n == &"v" or n == &"_e" or n == &"script": return false
	setProperty(_nombre(n), x)
	return true
static var _nn := {}
static func _nombre(n: StringName) -> String:
	if _nn.has(n): return _nn[n]
	var t := String(n)
	if t == "cssFloat": t = "float"
	_nn[n] = t.to_snake_case().replace("_", "-") if not t.contains("-") else t
	return _nn[n]
var cssText: String:
	get: return ""
	set(t):
		p = {}
		for d in t.split(";", false):
			var k := d.find(":")
			if k > 0: p[d.substr(0, k).strip_edges()] = d.substr(k + 1).strip_edges()
		_toca("")
func setProperty(n, x, _i = null) -> void:
	x = "" if x == null else JS.s(x)
	if p.get(n, "") == x: return
	if x == "": p.erase(n)
	else: p[n] = x
	_toca(n)
func removeProperty(n) -> void: setProperty(n, "")
func getPropertyValue(n) -> String: return p.get(n, "")
func _toca(n: String) -> void:
	v += 1
	var e = _e.get_ref()
	if e == null: return
	if n in RAPIDAS and e.cs: Dom.gira(e, n)
	else: e.sucio()
