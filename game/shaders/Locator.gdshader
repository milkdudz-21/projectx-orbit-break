shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled;
stencil_mode read, compare_not_equal, 1;
void fragment() {
 float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
 float stripe = step(2.0, mod(FRAGCOORD.y, 4.0));
 ALBEDO = mix(vec3(.01,.45,.49), vec3(.17,1.,.82), rim);
 ALPHA = .12 + .19 * stripe + .3 * rim * rim;
}
