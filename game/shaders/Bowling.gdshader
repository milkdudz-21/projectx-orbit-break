shader_type spatial;
uniform vec4 stripe:source_color=vec4(.16,1.,.82,1.);
varying vec3 sphere;
void vertex(){sphere=normalize(VERTEX);}
float socket(vec3 p,vec3 center,float r){
 return 1.-smoothstep(r-.012,r+.012,length(p-normalize(center)));
}
void fragment(){
 vec3 p=normalize(sphere);
 float filigree=sin(12.*p.x+sin(p.y*13.)*.9+3.*p.z+sin(8.*p.z));
 vec3 shell=mix(vec3(.021,.008,.105),vec3(.22,.035,.51),.46+.35*filigree+.14*p.y);
 float u=abs(p.x+.095*sin(p.z*5.));
 float band=1.-smoothstep(.044,.05,abs(u-.53));
 float edge=1.-smoothstep(.011,.016,abs(u-.63));
 float cap=smoothstep(.81,.83,u);
 float holes=socket(p,vec3(-.165,.75,.66),.135)+socket(p,vec3(.165,.75,.66),.135)+socket(p,vec3(0.,.44,.9),.155);
 float bezel=socket(p,vec3(-.165,.75,.66),.157)+socket(p,vec3(.165,.75,.66),.157)+socket(p,vec3(0.,.44,.9),.18);
 vec3 side=vec3(p.z,p.y,abs(p.x));
 holes+=socket(side,vec3(-.17,.14,1.),.12)+socket(side,vec3(.17,.14,1.),.12)+socket(side,vec3(0.,-.19,1.),.14);
 bezel+=socket(side,vec3(-.17,.14,1.),.145)+socket(side,vec3(.17,.14,1.),.145)+socket(side,vec3(0.,-.19,1.),.165);
 vec3 base=mix(shell,vec3(.92,.3,.028),cap);
 base=mix(base,stripe.rgb,band+edge);
 base=mix(base,vec3(.49,.32,.88),bezel);
 ALBEDO=mix(base,vec3(.004,.001,.016),holes);
 ROUGHNESS=.21+.75*holes;
 METALLIC=.19;
 float rim=pow(1.-max(dot(NORMAL,VIEW),0.),3.);
 EMISSION=stripe.rgb*(1.5*band+.6*edge+rim*.72)+.09*base;
}
