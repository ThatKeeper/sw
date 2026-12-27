// SOMBREADORES (GLSL ES 3.00). Todo se calcula en píxeles de arte, con la fila 0 arriba, y la luz se cuantiza con la misma trama
// de 4x4 que usa el dibujo a mano: así el relieve y los resplandores siguen siendo pixel art y no un filtro encima.
const Sombreadores = {
  vs: `#version 300 es
void main(){ vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2); gl_Position=vec4(p*2.-1.,0.,1.); }`,
  comun: `#version 300 es
precision highp float; precision highp int; precision highp sampler2D;
const float TAU=6.2831853;
vec3 lin(vec3 c){ return c*c*(c*.2848+.7152); }          // sRGB a lineal, aproximado y barato
vec3 srgb(vec3 c){ return pow(max(c,0.),vec3(1./2.2)); }
float lum(vec3 c){ return dot(c,vec3(.299,.587,.114)); }
float b2(vec2 a){ return fract(a.x*.5+a.y*a.y*.75); } float bayer(vec2 p){ p=mod(floor(p),4.); return b2(floor(p*.5))*.25+b2(mod(p,2.))+.03125; } // la misma trama 4x4 del dibujo, sin tabla
float hash(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ return noise(p)*.55+noise(p*2.03+7.1)*.29+noise(p*4.1+3.7)*.16; }
// Lo que brilla por sí mismo: ascua, violeta claro, carmesí vivo y blanco. Los ocres y el hueso, no
float emis(vec3 c){ float M=max(c.r,max(c.g,c.b)),m=min(c.r,min(c.g,c.b)),s=(M-m)/max(M,.001); return smoothstep(.72,.95,M)*max(smoothstep(.5,.75,s),smoothstep(.9,.99,m)); }
`,
  // Luces en lote. Salida 0: color y volumen. Salida 1: dirección media, para el relieve
  luzV: `#version 300 es
precision highp float; layout(location=0) in vec4 a; layout(location=1) in vec4 b; layout(location=2) in vec4 c; uniform vec2 uSize; out vec2 vP; flat out vec4 vA,vB,vC;
void main(){ vec2 q=vec2(gl_VertexID&1,gl_VertexID>>1)*2.-1.; vP=a.xy+q*a.z; vA=a; vB=b; vC=c; gl_Position=vec4(vP/uSize*2.-1.,0.,1.); }`,
  luz: `in vec2 vP; flat in vec4 vA,vB,vC; uniform sampler2D uMap; uniform float uRays,uT; uniform int uTaps; layout(location=0) out vec4 o0; layout(location=1) out vec4 o1;
float tapa(float s,int row,int n,float r,float pen){ float fl=floor(s); int i0=((int(fl)%n)+n)%n,i1=i0+1==n?0:i0+1; float m=mix(texelFetch(uMap,ivec2(i0,row),0).r,texelFetch(uMap,ivec2(i1,row),0).r,s-fl); return 1.-smoothstep(m+9.,m+20.+pen,r); }
void main(){ vec2 d=vP-vA.xy; float r=length(d),q=r/vA.z; if(q>=.97) discard; float f=1.-q*q,at=f*f/(1.+5.*q*q),sh=1.,ang=atan(d.y,d.x)/TAU;
 if(vC.y>.5){ float a=abs(fract(ang-(floor(vC.y)-1.)/1023.+.5)-.5)*2.,hf=fract(vC.y); at*=(1.-smoothstep(hf*.72,hf*1.2,a))*(1.-smoothstep(0.,14.,14.-r)*.5); if(at<=.002) discard; } // foco: dirección y abertura van en un solo número
 if(vC.x>=0.){ int row=int(vC.x),n=int(uRays); float u=fract(ang)*uRays-.5; float w=(1.2+r*.011)*uRays/256.,pen=6.+r*.05,k=float(uTaps);
  // Tres tanteos: si coinciden, el píxel está del todo a la luz o a la sombra y sobra el resto. Solo la penumbra paga la cuenta entera
  float a=tapa(u-w,row,n,r,pen),b=tapa(u,row,n,r,pen),c=tapa(u+w,row,n,r,pen); sh=(a+b+c)/3.;
  if(uTaps>3&&max(a,max(b,c))-min(a,min(b,c))>.02){ sh=0.; float j=(hash(gl_FragCoord.xy)-.5)*.9; for(int i=0;i<uTaps;i++) sh+=tapa(u+((float(i)+.5+j)/k-.5)*2.*w,row,n,r,pen); sh/=k; }
  if(sh<=0.) discard; }
 float haz=vC.z<=0.?0.:.55+.45*noise(vec2(ang*46.,uT*.35+vC.w))*(.6+.8*noise(vec2(ang*17.-uT*.2,vC.w*3.)));
 o0=vec4(vB.rgb*at*sh,vC.z*vB.w*at*sh*haz); float w=lum(vB.rgb)*at*sh; vec3 l=normalize(vec3(-d/vA.z*1.35,vA.w*.62+.08)); o1=vec4(l*w,w); }`,
  // Sol o luna: sombra direccional suave, marchando por la rejilla hacia el astro
  sol: `uniform sampler2D uTapa; uniform vec2 uCam,uWorld,uDir; uniform vec3 uSun; uniform float uScale; layout(location=0) out vec4 o0; layout(location=1) out vec4 o1;
void main(){ vec2 d=uDir; float k=1.-texture(uTapa,(gl_FragCoord.xy/uScale+uCam)/32./uWorld).r*.78; o0=vec4(uSun*k,0.); float l=lum(uSun)*k; o1=vec4(normalize(vec3(d,.62))*l,l); }`,
  // Lo que solo depende de las paredes se calcula una vez por sala, a cuatro puntos por casilla: hacia dónde mira la roca, sus rincones...
  muros: `uniform sampler2D uGrid; uniform vec2 uWorld; out vec4 o; float gs(vec2 w){ return texture(uGrid,w/32./uWorld).g; }
void main(){ vec2 w=gl_FragCoord.xy*8.; float a=(gs(w+vec2(0,22))+gs(w-vec2(0,22))+gs(w+vec2(22,0))+gs(w-vec2(22,0)))*.25,o1=max(gs(w-vec2(0,14)),max(gs(w+vec2(14,0)),gs(w-vec2(14,0)))),o2=gs(w-vec2(0,34))+gs(w+vec2(0,20));
 o=vec4(vec2(gs(w+vec2(7,0))-gs(w-vec2(7,0)),gs(w+vec2(0,7))-gs(w-vec2(0,7)))*.5+.5,mix(.8,1.,1.-smoothstep(.55,1.,a)*.8),1.-o1*.34-o2*.12); }`,
  // ...y la sombra que echan con el sol donde está
  tapasol: `uniform sampler2D uGrid; uniform vec2 uWorld,uDir; uniform int uSteps; out vec4 o; float gs(vec2 p){ return texture(uGrid,p/32./uWorld).g; }
void main(){ vec2 w=gl_FragCoord.xy*8.; float k=0.,L=float(uSteps)*11.+16.; for(int i=0;i<uSteps*2;i++){ float s=(float(i)+.5)*5.5+16.; vec2 q=w+uDir*s; if(q.y<0.||q.x<0.||q.x>uWorld.x*32.) break; k=max(k,smoothstep(.45,.85,gs(q))*(1.-s/L*.75)); } o=vec4(k); }`,
  // Escribe el rebote: lo que ilumina cada superficie tiñe a sus vecinas
  rebote: `uniform sampler2D uL,uD,uA; uniform vec2 uInv; out vec4 o; void main(){ vec2 v=gl_FragCoord.xy*uInv; vec4 d=texture(uD,v),a=texture(uA,v); vec3 c=lin(d.rgb)*(1.-a.a)+lin(a.rgb); o=vec4(texture(uL,v).rgb*(c*1.6+.05),1.); }`,
  borrar: `uniform sampler2D uS; uniform vec2 uInv,uDir; out vec4 o; void main(){ vec2 v=gl_FragCoord.xy*uInv; o=texture(uS,v)*.227; o+=(texture(uS,v+uDir*1.385)+texture(uS,v-uDir*1.385))*.316; o+=(texture(uS,v+uDir*3.23)+texture(uS,v-uDir*3.23))*.0705; }`,
  // Siluetas a baja resolución: r personajes, g decorado
  silueta: `uniform sampler2D uD,uA; uniform vec2 uInv; out vec4 o; void main(){ vec2 v=gl_FragCoord.xy*uInv,e=uInv*.25; float a=0.,d=0.; for(int i=0;i<4;i++){ vec2 q=v+e*(vec2(i&1,i>>1)*2.-1.); a+=texture(uA,q).a; d+=texture(uD,q).a; } o=vec4(a*.25,d*.25,0.,1.); }`,
  // Niebla con ruido procedural: se mueve con el viento, se aparta con las explosiones y coge el color de la luz que la atraviesa
  niebla: `uniform sampler2D uL,uGrid; uniform vec2 uInv,uCam,uWorld; uniform float uScale,uT,uDen,uWind,uPaso; uniform vec3 uCol,uAmb; uniform vec4 uGust[4]; uniform int uOct; out vec4 o;
void main(){ vec2 p=gl_FragCoord.xy/uScale,w=p+uCam; float push=0.; for(int i=0;i<4;i++){ if(uGust[i].z<=0.) continue; vec2 d=w-uGust[i].xy; float r=length(d),R=uGust[i].z; float k=exp(-r*r/(R*R))*uGust[i].w; push+=k; w-=d/max(r,1.)*k*30.; }
 vec2 q=w*vec2(.0062,.0125)+vec2(-uPaso*uWind*.05,uT*.012); float n=uOct>3?fbm(q+fbm(q*1.7+uT*.03)*.7):noise(q)*.65+noise(q*2.3+4.)*.35;
 vec2 g=w/32./uWorld; float low=texture(uGrid,g+vec2(0.,1.6)/uWorld).g*.55+texture(uGrid,g+vec2(0.,3.2)/uWorld).g*.3; // se posa cerca del suelo
 float k=smoothstep(.34,.95,n+low*.42)*uDen*(1.-min(push,.95))*(1.-texture(uGrid,g).g*.8); vec3 L=texture(uL,gl_FragCoord.xy*uInv).rgb; o=vec4(uCol*(uAmb*.7+L*1.3)*k,k); }`,
  // Composición: fondo, decorado, personajes y efectos, cada uno con su materia y su luz
  compo: `uniform sampler2D uB,uD,uA,uF,uL0,uL1,uGi,uSil,uGrid,uFog,uMur; uniform vec2 uSize,uCam,uWorld; uniform vec3 uAmb,uSun; uniform vec4 uMat[11]; uniform float uT,uGloss,uHot,uBand,uDofBg,uLowF,uWall; uniform int uLit,uNm,uMt,uAo,uGiOn,uSh,uFo; layout(location=0) out vec4 o;
vec4 px(sampler2D s,ivec2 p){ return texelFetch(s,clamp(p,ivec2(0),ivec2(uSize)-1),0); }
float hD(ivec2 p){ return sqrt(lum(px(uD,p).rgb)); } float hA(ivec2 p){ return sqrt(lum(px(uA,p).rgb)); }
vec3 band(vec3 c,float b){ float l=max(c.r,max(c.g,c.b)); if(l<.004) return c; float q=(floor(l*uBand+b*.95)+.02)/uBand; return c*mix(1.,q/l,.75); }
void main(){ ivec2 p=ivec2(gl_FragCoord.xy); vec2 f=gl_FragCoord.xy,v=f/uSize,w=f+uCam; float by=bayer(f+floor(uCam));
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
 o=vec4(col,depth); }`,
  // Agua y suelos: reflejo plano invertido sobre la superficie, ondas y cáusticas en lo que la rodea
  agua: `uniform sampler2D uS,uL0,uGrid; uniform vec2 uSize,uCam,uWorld; uniform vec4 uPool[8]; uniform int uPools,uWetOn; uniform float uT,uHot,uGloss,uWet; uniform vec3 uCau; out vec4 o;
float cau(vec2 p){ vec2 q=p*.055; float k=0.; for(int i=0;i<3;i++){ float t=uT*(.5+float(i)*.17); q+=vec2(sin(q.y*1.7+t),cos(q.x*1.9-t*1.1))*.55; k+=abs(sin(q.x*1.6+q.y*1.2+float(i)*2.)); } return pow(1.-k/3.,3.2)*3.4; }
void main(){ vec2 f=gl_FragCoord.xy,w=f+uCam; vec4 s=texelFetch(uS,ivec2(f),0); vec3 c=s.rgb; bool hit=false;
 for(int i=0;i<uPools;i++){ vec4 q=uPool[i]; if(w.x<q.x-70.||w.x>q.y+70.) continue; float dy=w.y-q.z; bool in_=w.x>=q.x&&w.x<q.y;
  if(in_&&dy>0.&&w.y<q.w){ float rip=sin(w.y*.55-uT*2.6+sin(w.x*.05+uT)*2.)*(1.+dy*.055)+sin(w.x*.11+uT*1.8)*.8; vec2 m=vec2(f.x+rip,q.z-uCam.y-dy*1.25-2.); float k=exp(-dy*.028)*(uHot>.5?.14:.52); if(m.y>=0.&&m.x>=0.&&m.x<uSize.x){ vec3 r=texelFetch(uS,ivec2(m),0).rgb; k*=.55+.45*step(.35,fract(w.y*.125+sin(w.x*.03+uT*.7)*.6)); c=c*(1.-k*.75)+r*k; } float cr=smoothstep(.93,1.,sin(w.x*.09+uT*1.4)*sin(w.x*.037-uT*.9+w.y*.4)); c+=texture(uL0,f/uSize).rgb*cr*.22; hit=true; }
  else if(uHot<.5&&s.a<.9){ float side=in_?0.:min(abs(w.x-q.x),abs(w.x-q.y)); float up=dy<0.?-dy:dy*.6; float k=(1.-smoothstep(10.,95.,up+side*1.3))*(1.-s.a*.4); if(k>0.) c+=c*uCau*cau(w+vec2(0.,uT*3.))*k*1.5+uCau*cau(w)*k*.012; }
 }
 if(uWetOn>0&&!hit){ vec2 cell=floor(w/32.); ivec2 W=ivec2(uWorld)-1; vec4 g=texelFetch(uGrid,clamp(ivec2(cell),ivec2(0),W),0),up=texelFetch(uGrid,clamp(ivec2(cell)-ivec2(0,1),ivec2(0),W),0); float dy=fract(w.y/32.)*32.; if(g.g>.5&&up.g<.5&&up.b<.5&&cell.y>0.&&s.a>.2){ float pud=mix(uGloss,1.,uWet*smoothstep(.42,.62,noise(vec2(w.x*.017,cell.y*3.)))); float k=pud*(1.-smoothstep(3.,26.,dy))*smoothstep(0.,3.,dy)*.5; vec2 m=vec2(f.x+sin(w.y*.9+uT*3.*uWet)*uWet*1.4,f.y-dy*2.-1.); if(m.y>=0.&&k>.01){ vec3 r=texelFetch(uS,ivec2(m),0).rgb; c=c*(1.-k*.35)+r*k; } } }
 o=vec4(c,s.a); }`,
  // Resplandor: solo pasa lo que supera el blanco del papel
  umbral: `uniform sampler2D uS; uniform vec2 uInv; out vec4 o; void main(){ vec2 v=gl_FragCoord.xy*uInv; vec3 c=vec3(0.); for(int i=0;i<4;i++){ vec3 s=min(texture(uS,v+uInv*.25*(vec2(i&1,i>>1)*2.-1.)).rgb,vec3(4.)); float l=max(s.r,max(s.g,s.b)); c+=s*smoothstep(.78,1.5,l); } o=vec4(c*.25,1.); }`,
  bajar: `uniform sampler2D uS; uniform vec2 uInv; out vec4 o; void main(){ vec2 v=gl_FragCoord.xy*uInv,e=uInv*.5; o=texture(uS,v)*.5+(texture(uS,v+e)+texture(uS,v-e)+texture(uS,v+vec2(e.x,-e.y))+texture(uS,v+vec2(-e.x,e.y)))*.125; }`,
  subir: `uniform sampler2D uS; uniform vec2 uInv,uE; uniform float uK; out vec4 o; void main(){ vec2 v=gl_FragCoord.xy*uInv; vec2 e=uE*.5; vec4 c=texture(uS,v+e)+texture(uS,v-e)+texture(uS,v+vec2(e.x,-e.y))+texture(uS,v+vec2(-e.x,e.y)); o=vec4(c.rgb*.25*uK,1.); }`,
  // Rayos del sol: barrido radial desde el astro sobre el cielo que queda a la vista
  rayos: `uniform sampler2D uB,uSil; uniform vec2 uInv,uAt; uniform vec3 uCol; uniform float uAsp; uniform int uN; out vec4 o;
void main(){ vec2 v=gl_FragCoord.xy*uInv,d=(uAt-v)/float(uN)*.92,q=v; float s=0.,k=1.,j=hash(gl_FragCoord.xy); q+=d*j; for(int i=0;i<uN;i++){ vec2 r=(q-uAt)*vec2(uAsp,1.); float near=smoothstep(.62,.0,length(r)); if(near>0.&&q.x>0.&&q.x<1.&&q.y>0.&&q.y<1.){ vec2 z=texture(uSil,q).rg; float t=near*(1.-smoothstep(.1,.6,z.g))*(1.-z.r)*k; if(t>.004) s+=t*smoothstep(.34,.9,lum(texture(uB,q).rgb)); } k*=.965; q+=d; } o=vec4(uCol*s/float(uN)*2.4,1.); }`,
  // Revelado final: foco, resplandor, tonos de película, color del lugar, viñeta
  final: `uniform sampler2D uS,uG,uR; uniform vec2 uSize,uCam; uniform vec4 uWarp[6],uGri[4],uCorte; uniform vec3 uShadow,uHigh; uniform float uT,uBloom,uRays,uDof,uExpo,uSat,uCon,uAces,uVig,uCa,uHit,uWarps,uHurt,uGris; uniform int uPq,uTaps; out vec4 o;
vec3 aces(vec3 x){ return clamp(x*(2.51*x+.03)/(x*(2.43*x+.59)+.14),0.,1.); }
vec4 at(vec2 f){ return texelFetch(uS,ivec2(clamp(f,vec2(0.),uSize-1.)),0); }
void main(){ vec2 f=vec2(gl_FragCoord.x,uSize.y-gl_FragCoord.y),v=f/uSize,q=f; 
 for(int i=0;i<6;i++){ if(float(i)>=uWarps) break; vec4 w=uWarp[i]; vec2 d=f+uCam-w.xy; float r=length(d); if(w.w>0.){ float k=1.-abs(r-w.z)/26.; if(k>0.) q-=d/max(r,1.)*k*w.w*7.; } else { float k=smoothstep(34.,6.,abs(d.x))*smoothstep(-150.,-20.,d.y)*smoothstep(12.,-10.,d.y); q.x+=sin(f.y*.34-uT*9.+w.x)*k*-w.w*1.6; } }
  // Anomalías: el espacio respira alrededor de un punto, se corre una franja o se descolocan trozos
 float raro=0.; for(int i=0;i<4;i++){ if(float(i)>=uGris) break; vec4 g=uGri[i]; vec2 d=f+uCam-g.xy; float r=length(d); if(r<g.z){ float k=1.-r/g.z; k*=k*g.w; q+=vec2(sin(d.y*.085+uT*1.25)+sin(d.y*.23-uT*.7)*.5,cos(d.x*.07-uT*1.05))*k*9.-d*k*.22*sin(uT*.55+g.x); raro=max(raro,k); } }
 if(uCorte.x!=0.&&abs(f.y-uCorte.y)<uCorte.z){ q.x+=uCorte.x*(.55+hash(vec2(floor(f.y*.5),floor(uT*20.)))*.9); raro=.6; }
 if(uCorte.w>0.){ vec2 z=floor(f/vec2(46.,20.)); float n=floor(uT*14.); if(hash(z+n)>.9){ q+=vec2(hash(z+n+3.)-.5,hash(z+n+7.)-.5)*vec2(34.,8.)*uCorte.w; raro=.5; } }
 vec4 s=at(floor(q)+.5); vec3 c=s.rgb; float ca=raro*.55+uCa+uHit*.9*float(uPq>1); if(ca>.05){ vec2 e=(v-.5)*ca*5.; c.r=at(q+e).r; c.b=at(q-e).b; }
 if(uDof>.01){ float n=1.; for(int i=0;i<uTaps;i++){ float g=float(i)*2.39996,r=sqrt((float(i)+.5)/float(uTaps)); vec4 z=at(q+vec2(cos(g),sin(g))*r*uDof*6.); float k=smoothstep(.12,.7,min(z.a,s.a+.15))*smoothstep(.1,.35,s.a); c+=z.rgb*k; n+=k; } c/=n; }
 c+=texture(uG,v).rgb*uBloom+texture(uR,v).rgb*uRays;
 c*=uExpo; if(uPq>0){ vec3 t=aces(c*.82+.0022)*1.06; c=mix(min(c,vec3(1.)),t,uAces); } c=srgb(clamp(c,0.,1.));
 if(uPq>1){ float l=lum(c); c=mix(vec3(l),c,uSat); c=(c-.42)*uCon+.42; c+=uShadow*(1.-smoothstep(0.,.42,l))*.55; c*=mix(vec3(1.),uHigh,smoothstep(.35,.95,l)*.7); }
 if(uHit>.01){ float l=lum(c); c=mix(c,vec3(smoothstep(.12,.7,l))*vec3(1.05,.98,.9),uHit*.22); } if(uHurt>.01) c=mix(c,vec3(lum(c))*vec3(1.1,.75,.7),uHurt*.45);
 vec2 z=(v-.5)*vec2(1.06,1.18); float vg=smoothstep(.36,.92,length(z)); c*=1.-vg*uVig*.78; c+=(bayer(f)-.5)/160.; o=vec4(clamp(c,0.,1.),1.); }`,
};
