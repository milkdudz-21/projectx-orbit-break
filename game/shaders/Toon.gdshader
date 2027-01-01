shader_type spatial;
uniform vec4 tint : source_color = vec4(0.3,0.65,1.0,1.0);
void fragment(){
 ALBEDO = tint.rgb;
 EMISSION = tint.rgb * (0.13 + 1.3 * pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0));
}
void light(){
 float n = dot(NORMAL,LIGHT);
 float band = 0.18 + 0.42*step(0.15,n) + 0.4*step(0.65,n);
 DIFFUSE_LIGHT += band * ATTENUATION * LIGHT_COLOR / PI;
}
