shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «niebla» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uL : filter_linear, repeat_disable;
uniform sampler2D uGrid : filter_linear, repeat_disable;
 uniform vec2 uInv;
uniform vec2 uCam;
uniform vec2 uWorld;
 uniform float uScale;
uniform float uT;
uniform float uDen;
uniform float uWind;
uniform float uPaso;
 uniform vec3 uCol;
uniform vec3 uAmb;
 uniform vec4 uGust[4];
 uniform int uOct;

void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 p=FC/uScale,w=p+uCam; float push=0.; for(int i=0;i<4;i++){ if(uGust[i].z<=0.) continue; vec2 d=w-uGust[i].xy; float r=length(d),R=uGust[i].z; float k=exp(-r*r/(R*R))*uGust[i].w; push+=k; w-=d/max(r,1.)*k*30.; }
 vec2 q=w*vec2(.0062,.0125)+vec2(-uPaso*uWind*.05,uT*.012); float n=uOct>3?fbm(q+fbm(q*1.7+uT*.03)*.7):noise(q)*.65+noise(q*2.3+4.)*.35;
 vec2 g=w/32./uWorld; float low=texture(uGrid,g+vec2(0.,1.6)/uWorld).g*.55+texture(uGrid,g+vec2(0.,3.2)/uWorld).g*.3; // se posa cerca del suelo
 float k=smoothstep(.34,.95,n+low*.42)*uDen*(1.-min(push,.95))*(1.-texture(uGrid,g).g*.8); vec3 L=texture(uL,FC*uInv).rgb; o=vec4(uCol*(uAmb*.7+L*1.3)*k,k);  COLOR=o; }
