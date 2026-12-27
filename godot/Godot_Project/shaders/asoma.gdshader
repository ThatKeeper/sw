shader_type canvas_item;
render_mode unshaded;
// Círculo de luz con caída en bandas y trama. COLOR: rg = sitio dentro del cuadrado, b = radio / 256, a = fuerza
uniform vec3 por = vec3(1.0);
uniform vec3 mas = vec3(0.0);
varying vec4 q;
const float B[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void vertex() { q = COLOR; }
void fragment() {
	float r = q.b * 256.0;
	vec2 p = floor(q.rg * r * 2.0);
	float v = 1.0 - length(p - vec2(r)) / r;
	ivec2 i = ivec2(p) % 4;
	float k = v <= 0.0 ? 0.0 : min(4.0, floor(v * 5.0 + B[i.y * 4 + i.x] / 16.0)) / 4.0;
	vec4 c = texture(TEXTURE, UV);
	COLOR = vec4(min(min(c.rgb * por, 1.0) + mas, 1.0), c.a * k * q.a);
}
