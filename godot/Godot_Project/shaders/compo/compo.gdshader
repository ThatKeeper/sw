shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Sale de «compo» en js/gfx/sombreadores.js (Migration_Tools/sombreadores.js)
#include "comun.gdshaderinc"
uniform vec2 uMia; // tamaño de este destino
uniform sampler2D uB : filter_linear, repeat_disable;
uniform sampler2D uD : filter_linear, repeat_disable;
uniform sampler2D uA : filter_linear, repeat_disable;
uniform sampler2D uF : filter_linear, repeat_disable;
uniform sampler2D uL0 : filter_linear, repeat_disable;
uniform sampler2D uL1 : filter_linear, repeat_disable;
uniform sampler2D uGi : filter_linear, repeat_disable;
uniform sampler2D uSil : filter_linear, repeat_disable;
uniform sampler2D uGrid : filter_linear, repeat_disable;
uniform sampler2D uFog : filter_linear, repeat_disable;
uniform sampler2D uMur : filter_linear, repeat_disable;
 uniform vec2 uSize;
uniform vec2 uCam;
uniform vec2 uWorld;
 uniform vec3 uAmb;
uniform vec3 uSun;
 uniform vec4 uMat[11];
 uniform float uT;
uniform float uGloss;
uniform float uHot;
uniform float uBand;
uniform float uDofBg;
uniform float uLowF;
uniform float uWall;
 uniform int uLit;
uniform int uNm;
uniform int uMt;
uniform int uAo;
uniform int uGiOn;
uniform int uSh;
uniform int uFo;

vec4 px(sampler2D s,ivec2 p){ return texelFetch(s,clamp(p,ivec2(0),ivec2(uSize)-1),0); }
float hD(ivec2 p){ return sqrt(lum(px(uD,p).rgb)); } float hA(ivec2 p){ return sqrt(lum(px(uA,p).rgb)); }
vec3 band(vec3 c,float b){ float l=max(c.r,max(c.g,c.b)); if(l<.004) return c; float q=(floor(l*uBand+b*.95)+.02)/uBand; return c*mix(1.,q/l,.75); }
void fragment(){ vec2 FC=floor(UV*uMia)+.5; vec4 o; ivec2 p=ivec2(FC); vec2 f=FC,v=f/uSize,w=f+uCam; float by=bayer(f+floor(uCam));
 vec4 d=texelFetch(uD,p,0),a=texelFetch(uA,p,0),e=texelFetch(uF,p,0),fg=uFo>0?texture(uFog,v):vec4(0.); bool tapaA=a.a>.998,tapaD=tapaA||d.a>.998; // lo que queda tapado del todo no se calcula
 vec4 L=texture(uL0,v),D=texture(uL1,v); vec3 gi=uGiOn>0?texture(uGi,v).rgb*.85:vec3(0.); vec3 Lc=band(L.rgb,by); vec3 ld=D.w>.0005?D.xyz/D.w:vec3(0.,-.3,1.); vec3 l=normalize(ld+vec3(0.,0.,.02)); float spread=clamp(length(ld),.0,1.);
 vec2 cell=floor(w/32.); ivec4 id=ivec4(texelFetch(uGrid,clamp(ivec2(cell),ivec2(0),ivec2(uWorld)-1),0)*255.+.5); bool rock=id.g>0; vec4 m=uMat[min(id.r,10)];
 // --- fondo: recibe poca luz, para que no compita ---
 vec3 col=vec3(0.); float depth=1.; if(!tapaD){ vec3 b;
  if(uDofBg>.01){ vec2 q=vec2(uDofBg*.8)/uSize; b=(texture(uB,v+q).rgb+texture(uB,v-q).rgb+texture(uB,v+vec2(q.x,-q.y)).rgb+texture(uB,v+vec2(-q.x,q.y)).rgb)*.25; } else b=texelFetch(uB,p,0).rgb;
  col=lin(b); if(uLit>0) col=col*(uAmb+Lc*uWall+gi*.4); col=col*(1.-fg.a*.9)+fg.rgb*.9; }
 // --- decorado ---
 bool luce=uLit>0&&max(L.r,max(L.g,L.b))>.002;
 if(d.a>.003&&!tapaA){ vec4 mu=texture(uMur,w/32./uWorld); vec3 alb=lin(d.rgb/d.a); vec3 N=vec3(0.,0.,1.); float hue=max(d.r,max(d.g,d.b))-min(d.r,min(d.g,d.b));
  if(uNm>0){ float hx=hD(p+ivec2(1,0))-hD(p-ivec2(1,0)),hy=hD(p+ivec2(0,1))-hD(p-ivec2(0,1)); vec2 mac=mu.xy*2.-1.; float gr=(noise(w*.23)-.5)*.35; N=normalize(vec3(-vec2(hx,hy)*2.1*m.z-mac*(rock?.85:0.)+vec2(gr,gr*.6)*m.x,1.)); }
  vec3 lit=vec3(1.); if(uLit>0||uAo>0){ float ao=1.;
   if(uAo>0){ ao=rock?mu.z:mu.w; ao*=1.-texture(uSil,v+vec2(0.,-3.)/uSize).r*.28; }
   float am=1.+(uNm>0?dot(N,normalize(vec3(-.25,-.7,.66)))/.66-1.:0.)*.38; lit=uAmb*ao*am+gi*ao;
   if(luce){ float rel=uNm>0?clamp(dot(N,l)/max(l.z,.3),0.,2.1):1.; rel=mix(1.,rel,.8*spread);
    float shd=0.; if(uSh>1){ vec2 q=l.xy*(1./max(l.z,.35)); shd=max(texture(uSil,v+q*7./uSize).r,max(texture(uSil,v+q*17./uSize).r*.75,texture(uSil,v+q*30./uSize).r*.45)); shd*=1.-a.a; }
    lit+=Lc*rel*(1.-shd*.72)*mix(1.,ao,.5); lit*=1.-shd*.14; }
   if(uMt>0&&luce){ float steel=m.y>.4?1.:(1.-smoothstep(.04,.16,hue))*smoothstep(.3,.62,max(d.r,max(d.g,d.b)))*.55; vec3 H=normalize(l+vec3(0.,0.,1.)); float sp=pow(max(dot(N,H),0.),mix(56.,6.,m.x))*mix(m.y,max(m.y,.6),steel); vec3 sc=mix(vec3(1.),alb*2.2+.15,m.y>.4?.6:.2); alb+=Lc*sc*sp*.5/max(vec3(.35),lit);
    float flesh=smoothstep(.12,.3,d.r-max(d.g,d.b))*smoothstep(.14,.4,d.r); alb+=alb*vec3(1.,.18,.12)*Lc*flesh*.35; } }
  if(id.r==9){ float e9=uHot>.5?.6:.18; alb*=1.+e9*smoothstep(.25,.7,max(d.r,max(d.g,d.b))); lit=max(lit,vec3(uHot>.5?1.05:.62)); }
  float em=emis(d.rgb/d.a)*smoothstep(.35,1.1,lum(Lc)); vec3 c=alb*lit*(1.-em)+alb*em*1.9; float k=d.a; c=c*(1.-fg.a*.42)+fg.rgb*.42; col=mix(col,c,k); depth=mix(depth,.38,k); }
 col+=Lc*L.a*.10*(uFo>0?1.4:1.);
 // --- personajes: conservan siempre un suelo de luz para leerse ---
 if(a.a>.003){ vec3 s=a.rgb/a.a,alb=lin(s); vec3 N=vec3(0.,0.,1.); float sil=texture(uSil,v).r; vec2 gA=vec2(texture(uSil,v+vec2(5,0)/uSize).r-texture(uSil,v-vec2(5,0)/uSize).r,texture(uSil,v+vec2(0,5)/uSize).r-texture(uSil,v-vec2(0,5)/uSize).r);
  if(uNm>0){ vec2 q=vec2(hA(p+ivec2(1,0))-hA(p-ivec2(1,0)),hA(p+ivec2(0,1))-hA(p-ivec2(0,1))); N=normalize(vec3(-gA*2.3-q*.7,1.)); }
  vec3 lit=vec3(1.); if(uLit>0){ float rel=uNm>0?clamp(dot(N,l)/max(l.z,.35),0.,2.):1.; vec3 fl=max(uAmb,vec3(uLowF)); lit=fl*(uNm>0?1.+dot(N.xy,vec2(-.2,-.5))*.3:1.)+Lc*.62*mix(1.,rel,.75*spread)+gi*.7;
   if(uMt>0){ float cloth=smoothstep(.1,.28,s.r-max(s.g,s.b))*smoothstep(.2,.45,s.r); lit+=Lc*vec3(1.,.42,.3)*cloth*(1.-sil)*.5; // la luz atraviesa piel y pañuelo por los bordes
    float fr=pow(1.-clamp(N.z,0.,1.),1.6)*max(dot(normalize(N.xy+1e-4),l.xy),0.); float out1=1.-px(uA,p+ivec2(round(normalize(l.xy+1e-4)*3.))).a; vec3 rim=(Lc*.75+uSun*.25)*(fr*1.1+out1*.55*step(.02,length(l.xy))); alb+=rim*(alb*.8+.045)/max(vec3(.4),lit);
    float hue=max(s.r,max(s.g,s.b))-min(s.r,min(s.g,s.b)); float steel=(1.-smoothstep(.03,.12,hue))*smoothstep(.32,.6,s.g); alb+=Lc*steel*pow(max(dot(N,normalize(l+vec3(0,0,1))),0.),18.)*.35; } }
  float em=emis(s); vec3 c=alb*mix(lit,vec3(1.45),em); c=c*(1.-fg.a*.22)+fg.rgb*.22; col=mix(col,c,a.a); depth*=1.-a.a; }
 // --- efectos: lo que arde manda luz; lo demás recibe la del lugar ---
 if(e.a>.003){ vec3 s=e.rgb/e.a,c=lin(s); float em=emis(s); vec3 lit=uLit>0?clamp(uAmb+Lc*.8+gi,vec3(.62),vec3(1.4)):vec3(1.); c*=mix(lit,vec3(1.7),em); col=mix(col,c,e.a); depth*=1.-e.a; }
 o=vec4(col,depth);  COLOR=o; }
