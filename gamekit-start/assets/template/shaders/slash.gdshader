// The mark of a blow: an arc lying flat, sweeping from one side to the other. t 0..1, half = half the angle in radians, side = 1 or -1.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float t = 0.0; uniform float wide = 1.0; uniform float side = 1.0; uniform vec3 colour : source_color = vec3(1.0, 0.9, 0.7);
void fragment() {
	vec2 p = floor((UV * 2.0 - 1.0) * 44.0) / 44.0; float r = length(p), a = atan(p.x, p.y) * side / wide;      // +y of the card = straight ahead
	float head = mix(-0.6, 1.0, smoothstep(0.0, 0.40, t)), tail = mix(-1.0, 0.85, smoothstep(0.25, 1.0, t)), k = (a - tail) / max(head - tail, 0.01);
	float on = step(0.0, k) * step(k, 1.0) * step(abs(a), 1.0), thick = 0.34 * pow(clamp(k, 0.0, 1.0), 0.8) * (1.0 - pow(clamp(k, 0.0, 1.0), 7.0)) * (1.0 - 0.5 * t);      // a sickle: thin at both ends
	float in_ = step(0.94 - thick, r) * step(r, 0.94), rim = step(0.94 - thick * 0.38, r);
	ALBEDO = colour * mix(0.55, 1.5, rim); ALPHA = on * in_ * mix(0.38, 1.0, rim) * (1.0 - t * t);
}
