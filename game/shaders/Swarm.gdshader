shader_type spatial;
varying vec4 tint;
void vertex(){
 tint=INSTANCE_CUSTOM;
}
void fragment(){
 // Vertex alpha marks the colored carapace. The other parts retain their paint.
 vec3 base=mix(COLOR.rgb,tint.rgb,step(.9,COLOR.a));
 ALBEDO=base;
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 EMISSION=base*(.12+rim*.36)+vec3(1.,.65,.35)*tint.a;
}
void light(){
 float n=dot(NORMAL,LIGHT);
 DIFFUSE_LIGHT+=(.27*smoothstep(-.34,-.16,n)+.46*step(.15,n)+.27*step(.66,n))*ATTENUATION*LIGHT_COLOR/PI;
}
