extends SceneTree
func _init():
	var i := Image.create_empty(256,1,false,Image.FORMAT_RGBA8); var mal := 0; var mal2 := 0
	for k in 256:
		i.fill_rect(Rect2i(k,0,1,1), Color8(k,k,k)); if i.get_data()[k*4] != k: mal += 1
		i.fill_rect(Rect2i(k,0,1,1), Color.html("#%02x%02x%02x" % [k,k,k])); if i.get_data()[k*4] != k: mal2 += 1
	print("mal ",mal," ",mal2); quit()
