shader_type spatial;
uniform vec4 tint:source_color = vec4(1.);
uniform float glow = 0.;
uniform bool foliage=false;
uniform vec2 focus=vec2(0.);
void vertex(){
 if(foliage){
  vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  vec2 offset=world.xz-focus;
  offset.y-=clamp(offset.y,0.,3.4);
  float open=smoothstep(.86,2.15,length(offset));
  VERTEX.y-=(world.y*(1.-open)*.95)/max(.01,length(MODEL_MATRIX[1].xyz));
 }
}
void fragment(){
 float rim = pow(1.-max(dot(NORMAL,VIEW),0.),3.);
 ALBEDO=tint.rgb;
 EMISSION=tint.rgb*(0.08+glow)+rim*(0.26*tint.rgb+vec3(.025,.04,.08));
}
void light(){
 float d=dot(NORMAL,LIGHT);
 float key=.28*smoothstep(-.28,-.16,d)+.46*smoothstep(.14,.21,d)+.26*smoothstep(.65,.72,d);
 DIFFUSE_LIGHT += key*ATTENUATION*LIGHT_COLOR/PI;
 float shine=dot(NORMAL,normalize(VIEW+LIGHT));
 SPECULAR_LIGHT += smoothstep(.96,.98,shine)*.075*ATTENUATION;
}
