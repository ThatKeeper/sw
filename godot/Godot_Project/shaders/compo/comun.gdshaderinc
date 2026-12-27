vec3 lin(vec3 c){ return c*c*(c*.2848+.7152); }          // sRGB a lineal, aproximado y barato
vec3 srgb(vec3 c){ return pow(max(c,0.),vec3(1./2.2)); }
float lum(vec3 c){ return dot(c,vec3(.299,.587,.114)); }
float b2(vec2 a){ return fract(a.x*.5+a.y*a.y*.75); } float bayer(vec2 p){ p=mod(floor(p),4.); return b2(floor(p*.5))*.25+b2(mod(p,2.))+.03125; } // la misma trama 4x4 del dibujo, sin tabla
float hash(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ return noise(p)*.55+noise(p*2.03+7.1)*.29+noise(p*4.1+3.7)*.16; }
// Lo que brilla por sí mismo: ascua, violeta claro, carmesí vivo y blanco. Los ocres y el hueso, no
float emis(vec3 c){ float M=max(c.r,max(c.g,c.b)),m=min(c.r,min(c.g,c.b)),s=(M-m)/max(M,.001); return smoothstep(.72,.95,M)*max(smoothstep(.5,.75,s),smoothstep(.9,.99,m)); }
