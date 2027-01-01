shader_type spatial;
render_mode unshaded,cull_front;
void vertex(){
 VERTEX+=NORMAL*0.033;
}
void fragment(){ ALBEDO=vec3(.009,.006,.028); }
