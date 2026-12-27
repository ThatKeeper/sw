shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «subir» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uS : filter_linear, repeat_disable;
 uniform vec2 uInv;
uniform vec2 uE;
 uniform float uK;
uniform sampler2D uMas : filter_linear, repeat_disable;
  void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 v=FC*uInv; vec2 e=uE*.5; vec4 c=texture(uS,v+e)+texture(uS,v-e)+texture(uS,v+vec2(e.x,-e.y))+texture(uS,v+vec2(-e.x,e.y)); o=vec4(c.rgb*.25*uK,1.);  o.rgb+=texture(uMas,v).rgb; COLOR=o; }
