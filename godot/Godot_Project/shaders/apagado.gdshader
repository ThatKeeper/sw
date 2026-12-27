shader_type canvas_item;
// Lo que no se puede tocar pierde color y luz: «saturate» y «brightness» de una hoja de estilo
render_mode unshaded;
uniform vec2 q = vec2(1.0);
void fragment() {
	vec3 c = COLOR.rgb;
	COLOR.rgb = clamp(mix(vec3(dot(c, vec3(0.213, 0.715, 0.072))), c, q.x), 0.0, 1.0) * q.y;
}
