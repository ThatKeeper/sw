shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «rebote» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uL : filter_linear, repeat_disable;
uniform sampler2D uD : filter_linear, repeat_disable;
uniform sampler2D uA : filter_linear, repeat_disable;
 uniform vec2 uInv;
  void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 v=FC*uInv; vec4 d=texture(uD,v),a=texture(uA,v); vec3 c=lin(d.rgb)*(1.-a.a)+lin(a.rgb); o=vec4(texture(uL,v).rgb*(c*1.6+.05),1.);  COLOR=o; }
