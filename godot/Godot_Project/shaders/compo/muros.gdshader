shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «muros» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uGrid : filter_linear, repeat_disable;
 uniform vec2 uWorld;
  float gs(vec2 w){ return texture(uGrid,w/32./uWorld).g; }
void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 w=FC*8.; float a=(gs(w+vec2(0,22))+gs(w-vec2(0,22))+gs(w+vec2(22,0))+gs(w-vec2(22,0)))*.25,o1=max(gs(w-vec2(0,14)),max(gs(w+vec2(14,0)),gs(w-vec2(14,0)))),o2=gs(w-vec2(0,34))+gs(w+vec2(0,20));
 o=vec4(vec2(gs(w+vec2(7,0))-gs(w-vec2(7,0)),gs(w+vec2(0,7))-gs(w-vec2(0,7)))*.5+.5,mix(.8,1.,1.-smoothstep(.55,1.,a)*.8),1.-o1*.34-o2*.12);  COLOR=o; }
