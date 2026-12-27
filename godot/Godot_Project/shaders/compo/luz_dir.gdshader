shader_type canvas_item;
render_mode unshaded, blend_add;
// Sale de «luz» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uSize;
uniform vec2 uMia;
uniform sampler2D uLuces : filter_nearest, repeat_disable;
varying vec2 vP;
varying flat vec4 vA;
varying flat vec4 vB;
varying flat vec4 vC;
 uniform sampler2D uMap : filter_nearest, repeat_disable;
 uniform float uRays;
uniform float uT;
 uniform int uTaps;

float tapa(float s,int row,int n,float r,float pen){ float fl=floor(s); int i0=((int(fl)%n)+n)%n,i1=i0+1==n?0:i0+1; float m=mix(texelFetch(uMap,ivec2(i0,row),0).r,texelFetch(uMap,ivec2(i1,row),0).r,s-fl); return 1.-smoothstep(m+9.,m+20.+pen,r); }
void vertex(){ vA=texelFetch(uLuces,ivec2(0,INSTANCE_ID),0); vB=texelFetch(uLuces,ivec2(1,INSTANCE_ID),0); vC=texelFetch(uLuces,ivec2(2,INSTANCE_ID),0); vP=vA.xy+VERTEX*vA.z; VERTEX=vP/uSize*uMia; }
void fragment(){ vec4 o0,o1;  vec2 d=vP-vA.xy; float r=length(d),q=r/vA.z; if(q>=.97) discard; float f=1.-q*q,at=f*f/(1.+5.*q*q),sh=1.,ang=atan(d.y,d.x)/TAU;
 if(vC.y>.5){ float a=abs(fract(ang-(floor(vC.y)-1.)/1023.+.5)-.5)*2.,hf=fract(vC.y); at*=(1.-smoothstep(hf*.72,hf*1.2,a))*(1.-smoothstep(0.,14.,14.-r)*.5); if(at<=.002) discard; } // foco: dirección y abertura van en un solo número
 if(vC.x>=0.){ int row=int(vC.x),n=int(uRays); float u=fract(ang)*uRays-.5; float w=(1.2+r*.011)*uRays/256.,pen=6.+r*.05,k=float(uTaps);
  // Tres tanteos: si coinciden, el píxel está del todo a la luz o a la sombra y sobra el resto. Solo la penumbra paga la cuenta entera
  float a=tapa(u-w,row,n,r,pen),b=tapa(u,row,n,r,pen),c=tapa(u+w,row,n,r,pen); sh=(a+b+c)/3.;
  if(uTaps>3&&max(a,max(b,c))-min(a,min(b,c))>.02){ sh=0.; float j=(hash((vP/uSize*uMia))-.5)*.9; for(int i=0;i<uTaps;i++) sh+=tapa(u+((float(i)+.5+j)/k-.5)*2.*w,row,n,r,pen); sh/=k; }
  if(sh<=0.) discard; }
 float haz=vC.z<=0.?0.:.55+.45*noise(vec2(ang*46.,uT*.35+vC.w))*(.6+.8*noise(vec2(ang*17.-uT*.2,vC.w*3.)));
 o0=vec4(vB.rgb*at*sh,vC.z*vB.w*at*sh*haz); float w=lum(vB.rgb)*at*sh; vec3 l=normalize(vec3(-d/vA.z*1.35,vA.w*.62+.08)); o1=vec4(l*w,w);  float al=max(sqrt(o1.w),.03); COLOR=vec4(o1.rgb/al,al); }
