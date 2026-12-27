shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «agua» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uS : filter_linear, repeat_disable;
uniform sampler2D uL0 : filter_linear, repeat_disable;
uniform sampler2D uGrid : filter_linear, repeat_disable;
 uniform vec2 uSize;
uniform vec2 uCam;
uniform vec2 uWorld;
 uniform vec4 uPool[8];
 uniform int uPools;
uniform int uWetOn;
 uniform float uT;
uniform float uHot;
uniform float uGloss;
uniform float uWet;
 uniform vec3 uCau;

float cau(vec2 p){ vec2 q=p*.055; float k=0.; for(int i=0;i<3;i++){ float t=uT*(.5+float(i)*.17); q+=vec2(sin(q.y*1.7+t),cos(q.x*1.9-t*1.1))*.55; k+=abs(sin(q.x*1.6+q.y*1.2+float(i)*2.)); } return pow(1.-k/3.,3.2)*3.4; }
void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 f=FC,w=f+uCam; vec4 s=texelFetch(uS,ivec2(f),0); vec3 c=s.rgb; bool hit=false;
 for(int i=0;i<uPools;i++){ vec4 q=uPool[i]; if(w.x<q.x-70.||w.x>q.y+70.) continue; float dy=w.y-q.z; bool in_=w.x>=q.x&&w.x<q.y;
  if(in_&&dy>0.&&w.y<q.w){ float rip=sin(w.y*.55-uT*2.6+sin(w.x*.05+uT)*2.)*(1.+dy*.055)+sin(w.x*.11+uT*1.8)*.8; vec2 m=vec2(f.x+rip,q.z-uCam.y-dy*1.25-2.); float k=exp(-dy*.028)*(uHot>.5?.14:.52); if(m.y>=0.&&m.x>=0.&&m.x<uSize.x){ vec3 r=texelFetch(uS,ivec2(m),0).rgb; k*=.55+.45*step(.35,fract(w.y*.125+sin(w.x*.03+uT*.7)*.6)); c=c*(1.-k*.75)+r*k; } float cr=smoothstep(.93,1.,sin(w.x*.09+uT*1.4)*sin(w.x*.037-uT*.9+w.y*.4)); c+=texture(uL0,f/uSize).rgb*cr*.22; hit=true; }
  else if(uHot<.5&&s.a<.9){ float side=in_?0.:min(abs(w.x-q.x),abs(w.x-q.y)); float up=dy<0.?-dy:dy*.6; float k=(1.-smoothstep(10.,95.,up+side*1.3))*(1.-s.a*.4); if(k>0.) c+=c*uCau*cau(w+vec2(0.,uT*3.))*k*1.5+uCau*cau(w)*k*.012; }
 }
 if(uWetOn>0&&!hit){ vec2 cell=floor(w/32.); ivec2 W=ivec2(uWorld)-1; vec4 g=texelFetch(uGrid,clamp(ivec2(cell),ivec2(0),W),0),up=texelFetch(uGrid,clamp(ivec2(cell)-ivec2(0,1),ivec2(0),W),0); float dy=fract(w.y/32.)*32.; if(g.g>.5&&up.g<.5&&up.b<.5&&cell.y>0.&&s.a>.2){ float pud=mix(uGloss,1.,uWet*smoothstep(.42,.62,noise(vec2(w.x*.017,cell.y*3.)))); float k=pud*(1.-smoothstep(3.,26.,dy))*smoothstep(0.,3.,dy)*.5; vec2 m=vec2(f.x+sin(w.y*.9+uT*3.*uWet)*uWet*1.4,f.y-dy*2.-1.); if(m.y>=0.&&k>.01){ vec3 r=texelFetch(uS,ivec2(m),0).rgb; c=c*(1.-k*.35)+r*k; } } }
 o=vec4(c,s.a);  COLOR=o; }
