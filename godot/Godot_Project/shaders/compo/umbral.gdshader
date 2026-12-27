shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «umbral» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uS : filter_linear, repeat_disable;
 uniform vec2 uInv;
  void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 v=FC*uInv; vec3 c=vec3(0.); for(int i=0;i<4;i++){ vec3 s=min(texture(uS,v+uInv*.25*(vec2(float(i&1),float(i>>1))*2.-1.)).rgb,vec3(4.)); float l=max(s.r,max(s.g,s.b)); c+=s*smoothstep(.78,1.5,l); } o=vec4(c*.25,1.);  COLOR=o; }
