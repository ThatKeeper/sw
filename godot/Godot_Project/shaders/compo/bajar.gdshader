shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «bajar» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uS : filter_linear, repeat_disable;
 uniform vec2 uInv;
  void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 v=FC*uInv,e=uInv*.5; o=texture(uS,v)*.5+(texture(uS,v+e)+texture(uS,v-e)+texture(uS,v+vec2(e.x,-e.y))+texture(uS,v+vec2(-e.x,e.y)))*.125;  COLOR=o; }
