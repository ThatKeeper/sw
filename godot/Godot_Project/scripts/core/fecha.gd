class_name Fecha
extends RefCounted
## Una fecha con hora local. Se crea con milisegundos, o vacía para «ahora».

var ms := 0.0
var _d := {}
const MESES := ["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sept", "oct", "nov", "dic"]

func _init(a = null, _b = null, _c = null, _d2 = null, _e = null, _f = null) -> void:
	ms = float(a) if a is int or a is float else JS.reloj()
	var z: int = Time.get_time_zone_from_system().bias * 60
	_d = Time.get_datetime_dict_from_unix_time(int(ms / 1000.0) + z)
func getTime() -> float: return ms
func getHours() -> int: return _d.hour
func getMinutes() -> int: return _d.minute
func getSeconds() -> int: return _d.second
func getDate() -> int: return _d.day
func getMonth() -> int: return _d.month - 1
func getFullYear() -> int: return _d.year
func getDay() -> int: return _d.weekday
func toLocaleDateString(_l = null, _o = null) -> String:
	if Idioma.es(): return "%d %s" % [_d.day, MESES[_d.month - 1]]
	return "%s %d" % [["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][_d.month - 1], _d.day]
func toLocaleTimeString(_l = null, _o = null) -> String: return "%02d:%02d" % [_d.hour, _d.minute]
func toLocaleString(_l = null, _o = null) -> String: return toLocaleDateString() + ", " + toLocaleTimeString()
