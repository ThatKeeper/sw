class_name Clases
extends RefCounted

var l: Array = []
var _e: WeakRef

func _init(e: El) -> void: _e = weakref(e)
func _toca() -> void:
	var e = _e.get_ref()
	if e: e.sucio()
func pon(v: String) -> void:
	var n := Array(v.split(" ", false))
	if n != l:
		l = n
		_toca()
func add(...a: Array) -> void:
	for c in a: if c and not l.has(c):
		l.append(c)
		_toca()
func remove(...a: Array) -> void:
	for c in a: if l.has(c):
		l.erase(c)
		var e = _e.get_ref()
		if e: e.reinicia = true
		_toca()
func contains(c) -> bool: return l.has(c)
func toggle(c, v = null) -> bool:
	var q: bool = not l.has(c) if v == null else JS.t(v)
	if q: add(c)
	else: remove(c)
	return q
