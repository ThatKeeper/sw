extends SceneTree
## ¿Compilan todos los sombreadores? (necesita pantalla: godot --rendering-method gl_compatibility)
func _initialize():
	for f in DirAccess.get_files_at("res://shaders/compo"):
		if f.ends_with(".gdshader"):
			var s: Shader = load("res://shaders/compo/" + f)
			var m := ShaderMaterial.new()
			m.shader = s
			var u := s.get_shader_uniform_list()
			print(f, " ", u.size())
	quit()
