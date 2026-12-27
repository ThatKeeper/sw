shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «borrar» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uS : filter_linear, repeat_disable;
 uniform vec2 uInv;
uniform vec2 uDir;
  void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 v=FC*uInv; o=texture(uS,v)*.227; o+=(texture(uS,v+uDir*1.385)+texture(uS,v-uDir*1.385))*.316; o+=(texture(uS,v+uDir*3.23)+texture(uS,v-uDir*3.23))*.0705;  COLOR=o; }
