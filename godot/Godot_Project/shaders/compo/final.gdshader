shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «final» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uS : filter_linear, repeat_disable;
uniform sampler2D uG : filter_linear, repeat_disable;
uniform sampler2D uR : filter_linear, repeat_disable;
 uniform vec2 uSize;
uniform vec2 uCam;
 uniform vec4 uWarp[6];
uniform vec4 uGri[4];
uniform vec4 uCorte;
 uniform vec3 uShadow;
uniform vec3 uHigh;
 uniform float uT;
uniform float uBloom;
uniform float uRays;
uniform float uDof;
uniform float uExpo;
uniform float uSat;
uniform float uCon;
uniform float uAces;
uniform float uVig;
uniform float uCa;
uniform float uHit;
uniform float uWarps;
uniform float uHurt;
uniform float uGris;
 uniform int uPq;
uniform int uTaps;

vec3 aces(vec3 x){ return clamp(x*(2.51*x+.03)/(x*(2.43*x+.59)+.14),0.,1.); }
vec4 at(vec2 f){ return texelFetch(uS,ivec2(clamp(f,vec2(0.),uSize-1.)),0); }
void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; vec2 f=FC,v=f/uSize,q=f;
 for(int i=0;i<6;i++){ if(float(i)>=uWarps) break; vec4 w=uWarp[i]; vec2 d=f+uCam-w.xy; float r=length(d); if(w.w>0.){ float k=1.-abs(r-w.z)/26.; if(k>0.) q-=d/max(r,1.)*k*w.w*7.; } else { float k=smoothstep(34.,6.,abs(d.x))*smoothstep(-150.,-20.,d.y)*smoothstep(12.,-10.,d.y); q.x+=sin(f.y*.34-uT*9.+w.x)*k*(-w.w)*1.6; } }
  // Anomalías: el espacio respira alrededor de un punto, se corre una franja o se descolocan trozos
 float raro=0.; for(int i=0;i<4;i++){ if(float(i)>=uGris) break; vec4 g=uGri[i]; vec2 d=f+uCam-g.xy; float r=length(d); if(r<g.z){ float k=1.-r/g.z; k*=k*g.w; q+=vec2(sin(d.y*.085+uT*1.25)+sin(d.y*.23-uT*.7)*.5,cos(d.x*.07-uT*1.05))*k*9.-d*k*.22*sin(uT*.55+g.x); raro=max(raro,k); } }
 if(uCorte.x!=0.&&abs(f.y-uCorte.y)<uCorte.z){ q.x+=uCorte.x*(.55+hash(vec2(floor(f.y*.5),floor(uT*20.)))*.9); raro=.6; }
 if(uCorte.w>0.){ vec2 z=floor(f/vec2(46.,20.)); float n=floor(uT*14.); if(hash(z+n)>.9){ q+=vec2(hash(z+n+3.)-.5,hash(z+n+7.)-.5)*vec2(34.,8.)*uCorte.w; raro=.5; } }
 vec4 s=at(floor(q)+.5); vec3 c=s.rgb; float ca=raro*.55+uCa+uHit*.9*(uPq>1?1.:0.); if(ca>.05){ vec2 e=(v-.5)*ca*5.; c.r=at(q+e).r; c.b=at(q-e).b; }
 if(uDof>.01){ float n=1.; for(int i=0;i<uTaps;i++){ float g=float(i)*2.39996,r=sqrt((float(i)+.5)/float(uTaps)); vec4 z=at(q+vec2(cos(g),sin(g))*r*uDof*6.); float k=smoothstep(.12,.7,min(z.a,s.a+.15))*smoothstep(.1,.35,s.a); c+=z.rgb*k; n+=k; } c/=n; }
 c+=texture(uG,v).rgb*uBloom+texture(uR,v).rgb*uRays;
 c*=uExpo; if(uPq>0){ vec3 t=aces(c*.82+.0022)*1.06; c=mix(min(c,vec3(1.)),t,uAces); } c=srgb(clamp(c,0.,1.));
 if(uPq>1){ float l=lum(c); c=mix(vec3(l),c,uSat); c=(c-.42)*uCon+.42; c+=uShadow*(1.-smoothstep(0.,.42,l))*.55; c*=mix(vec3(1.),uHigh,smoothstep(.35,.95,l)*.7); }
 if(uHit>.01){ float l=lum(c); c=mix(c,vec3(smoothstep(.12,.7,l))*vec3(1.05,.98,.9),uHit*.22); } if(uHurt>.01) c=mix(c,vec3(lum(c))*vec3(1.1,.75,.7),uHurt*.45);
 vec2 z=(v-.5)*vec2(1.06,1.18); float vg=smoothstep(.36,.92,length(z)); c*=1.-vg*uVig*.78; c+=(bayer(f)-.5)/160.; o=vec4(clamp(c,0.,1.),1.);  COLOR=o; }
