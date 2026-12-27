shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «sol» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uTapa : filter_linear, repeat_disable;
 uniform vec2 uCam;
uniform vec2 uWorld;
uniform vec2 uDir;
 uniform vec3 uSun;
 uniform float uScale;

void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o0,o1; vec2 d=uDir; float k=1.-texture(uTapa,(FC/uScale+uCam)/32./uWorld).r*.78; o0=vec4(uSun*k,0.); float l=lum(uSun)*k; o1=vec4(normalize(vec3(d,.62))*l,l);  COLOR=o0; }
