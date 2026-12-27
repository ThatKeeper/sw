shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «rayos» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uB : filter_linear, repeat_disable;
uniform sampler2D uSil : filter_linear, repeat_disable;
 uniform vec2 uInv;
uniform vec2 uAt;
 uniform vec3 uCol;
 uniform float uAsp;
 uniform int uN;

void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 v=FC*uInv,d=(uAt-v)/float(uN)*.92,q=v; float s=0.,k=1.,j=hash(FC); q+=d*j; for(int i=0;i<uN;i++){ vec2 r=(q-uAt)*vec2(uAsp,1.); float near=smoothstep(.62,.0,length(r)); if(near>0.&&q.x>0.&&q.x<1.&&q.y>0.&&q.y<1.){ vec2 z=texture(uSil,q).rg; float t=near*(1.-smoothstep(.1,.6,z.g))*(1.-z.r)*k; if(t>.004) s+=t*smoothstep(.34,.9,lum(texture(uB,q).rgb)); } k*=.965; q+=d; } o=vec4(uCol*s/float(uN)*2.4,1.);  COLOR=o; }
