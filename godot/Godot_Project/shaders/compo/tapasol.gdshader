shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «tapasol» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uGrid : filter_linear, repeat_disable;
 uniform vec2 uWorld;
uniform vec2 uDir;
 uniform int uSteps;
  float gs(vec2 p){ return texture(uGrid,p/32./uWorld).g; }
void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 w=FC*8.; float k=0.,L=float(uSteps)*11.+16.; for(int i=0;i<uSteps*2;i++){ float s=(float(i)+.5)*5.5+16.; vec2 q=w+uDir*s; if(q.y<0.||q.x<0.||q.x>uWorld.x*32.) break; k=max(k,smoothstep(.45,.85,gs(q))*(1.-s/L*.75)); } o=vec4(k);  COLOR=o; }
