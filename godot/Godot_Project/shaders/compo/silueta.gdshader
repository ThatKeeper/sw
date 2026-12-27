shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «silueta» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uD : filter_linear, repeat_disable;
uniform sampler2D uA : filter_linear, repeat_disable;
 uniform vec2 uInv;
  void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 v=FC*uInv,e=uInv*.25; float a=0.,d=0.; for(int i=0;i<4;i++){ vec2 q=v+e*(vec2(float(i&1),float(i>>1))*2.-1.); a+=texture(uA,q).a; d+=texture(uD,q).a; } o=vec4(a*.25,d*.25,0.,1.);  COLOR=o; }
