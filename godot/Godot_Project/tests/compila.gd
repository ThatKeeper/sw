extends SceneTree
## Carga todos los guiones y dice cuáles no compilan
func _init() -> void:
	var mal := 0
	var n := 0
	for p in _todos("res://scripts"):
		n += 1
		var s = load(p)
		if s == null or not s.can_instantiate() and not s.is_abstract(): 
			mal += 1
			print("MAL ", p)
	print("guiones ", n, " mal ", mal)
	quit(1 if mal else 0)
func _todos(d: String) -> Array:
	var r := []
	for f in DirAccess.get_files_at(d): if f.ends_with(".gd"): r.append(d + "/" + f)
	for x in DirAccess.get_directories_at(d): r.append_array(_todos(d + "/" + x))
	return r
