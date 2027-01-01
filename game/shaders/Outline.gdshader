shader_type spatial;
render_mode unshaded, cull_front;
void vertex(){ VERTEX += NORMAL * 0.025; }
void fragment(){ ALBEDO = vec3(0.009,0.005,0.025); }
