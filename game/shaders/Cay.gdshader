shader_type spatial;
varying vec2 p;
float hash(vec2 a){
 vec3 p3=fract(a.xyx*.1031);
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 q){
 vec2 i=floor(q),f=fract(q); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex(){p=VERTEX.xz;}
void fragment(){
 float n=noise(p*.48)+noise(p*1.8)*.28+noise(p*6.)*.095;
 float edge=length(p)+1.4*n;
 float path=abs(p.y-.32*p.x-1.4*sin(.48*p.x))+abs(p.x)*.23;
 float grass=path+n*3.2+sin(p.y*.9);
 vec3 sand=mix(vec3(.56,.18,.052),vec3(1.,.63,.235),.64*n+.17*step(.92,n));
 vec3 turf=mix(vec3(.035,.31,.20),vec3(.31,.69,.065),.54*n+.15*step(.86,n));
 vec3 c=mix(sand,turf,smoothstep(5.35,5.48,grass));
 c=mix(c,vec3(.98,.68,.34),smoothstep(11.35,11.43,edge));
 c*=.92+noise(p*25.)*.11;
 if(edge>12.38){
  float wave=noise(p*vec2(.6,2.)+TIME*.24);
  float d=edge+.19*sin(TIME*2.+p.x)+wave*.18;
  c=mix(vec3(.04,.88,.76),vec3(.015,.15,.42),smoothstep(12.4,18.,d));
  c+=.095*step(.62,wave)+.27*step(.84,wave);
  if(d<12.77 || abs(d-13.1)<.047 || abs(d-14.25-.36*sin(TIME))<.032)c=vec3(.76,1.,.92);
 }
 ALBEDO=c*vec3(.78,.83,.89);
 ROUGHNESS=1.;
}
